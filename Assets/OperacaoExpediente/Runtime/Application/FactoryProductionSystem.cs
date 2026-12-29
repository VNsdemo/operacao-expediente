using System;
using System.Collections.Generic;
using System.Linq;
using OperacaoExpediente.Domain;

namespace OperacaoExpediente.Application
{
    public sealed class FactoryProductionSystem : ISimulationSystem
    {
        private readonly FactoryState _factory;
        private readonly List<EmployeeTaskCompletion> _completedTasks = new List<EmployeeTaskCompletion>();
        private int _nextOrderNumber = 1;

        public FactoryProductionSystem(FactoryState factory)
        {
            _factory = factory ?? throw new ArgumentNullException(nameof(factory));
        }

        public FactoryState Factory => _factory;

        public ProductionOrder AcceptOrder(string productName, int quantity, long unitRevenueCents)
        {
            if (quantity > _factory.Press.MaxSheetsPerOrder)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(quantity),
                    "Order quantity exceeds the installed press capacity.");
            }

            var order = new ProductionOrder(
                "ORD-" + _nextOrderNumber.ToString("D4"),
                productName,
                quantity,
                unitRevenueCents);

            try
            {
                var queuedRevenue = order.RevenueCents;
                foreach (var queuedOrder in _factory.Orders)
                {
                    if (queuedOrder.Status != ProductionOrderStatus.Completed)
                    {
                        queuedRevenue = checked(queuedRevenue + queuedOrder.RevenueCents);
                    }
                }

                checked
                {
                    _ = _factory.CashCents + queuedRevenue;
                }
            }
            catch (OverflowException)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(unitRevenueCents),
                    "Queued orders would exceed the supported currency range.");
            }

            _nextOrderNumber++;
            _factory.AddOrder(order);
            return order;
        }

        public void Tick(SimulationStep step)
        {
            if (double.IsNaN(step.DeltaSeconds) || double.IsInfinity(step.DeltaSeconds) || step.DeltaSeconds < 0)
            {
                throw new ArgumentOutOfRangeException(nameof(step), "Simulation step must contain finite, non-negative time.");
            }

            _completedTasks.Clear();
            foreach (var employee in _factory.Employees)
            {
                if (employee.Advance(step.DeltaSeconds, out var completion))
                {
                    _completedTasks.Add(completion);
                }
            }

            for (var index = 0; index < _completedTasks.Count; index++)
            {
                CompleteEmployeeTask(_completedTasks[index]);
            }

            StartOperatorForPreparedOrder();
            AdvanceActiveOrder(step.DeltaSeconds);
            TryStartNextOrder();
        }

        private void CompleteEmployeeTask(EmployeeTaskCompletion completion)
        {
            var order = _factory.FindOrder(completion.OrderId);
            if (order == null)
            {
                throw new InvalidOperationException("An employee completed a task for a missing order.");
            }

            switch (completion.TaskType)
            {
                case EmployeeTaskType.DeliverPaper:
                    _factory.Inventory.DeliverReservedPaper(order.Quantity);
                    order.SetStatus(ProductionOrderStatus.Preparing);
                    break;

                case EmployeeTaskType.DispatchOrder:
                    _factory.Inventory.ConsumePaperAtPress(order.Quantity);
                    _factory.Press.ResetAfterDispatch();
                    _factory.AddRevenue(order.RevenueCents);
                    order.SetStatus(ProductionOrderStatus.Completed);
                    break;

                case EmployeeTaskType.OperatePress:
                    throw new InvalidOperationException("Press operation is an ongoing task and cannot finish by timer.");

                default:
                    throw new InvalidOperationException("Unexpected completed employee task: " + completion.TaskType + ".");
            }
        }

        private void StartOperatorForPreparedOrder()
        {
            if (_factory.Press.State != PressState.Idle)
            {
                return;
            }

            var order = _factory.Orders.FirstOrDefault(candidate => candidate.Status == ProductionOrderStatus.Preparing);
            if (order == null)
            {
                return;
            }

            var operatorAgent = _factory.FindAvailableEmployee(EmployeeRole.PressOperator);
            if (operatorAgent == null)
            {
                return;
            }

            _factory.Press.QueueOrder(order.Id, order.Quantity);
            operatorAgent.AssignTask(
                EmployeeTaskType.OperatePress,
                order.Id,
                FactoryLocation.Press,
                travelSeconds: operatorAgent.Location == FactoryLocation.Press ? 0 : 0.75,
                workSeconds: double.PositiveInfinity);
        }

        private void AdvanceActiveOrder(double deltaSeconds)
        {
            var press = _factory.Press;
            if (press.State != PressState.WaitingForOperator &&
                press.State != PressState.Preparing &&
                press.State != PressState.Printing &&
                press.State != PressState.OutputReady)
            {
                return;
            }

            var order = _factory.FindOrder(press.CurrentOrderId);
            if (order == null)
            {
                throw new InvalidOperationException("The press is assigned to a missing order.");
            }

            if (press.State == PressState.OutputReady)
            {
                var dispatchAlreadyAssigned = _factory.Employees.Any(employee =>
                    employee.CurrentTask == EmployeeTaskType.DispatchOrder &&
                    employee.CurrentOrderId == order.Id);
                if (dispatchAlreadyAssigned)
                {
                    return;
                }

                var dispatcher = _factory.FindAvailableEmployee(EmployeeRole.Logistics);
                if (dispatcher == null)
                {
                    return;
                }

                if (order.Status == ProductionOrderStatus.Printing)
                {
                    order.SetStatus(ProductionOrderStatus.GoodsInTransit);
                }

                var previousOperator = _factory.Employees.FirstOrDefault(employee =>
                    employee.Role == EmployeeRole.PressOperator &&
                    employee.CurrentTask == EmployeeTaskType.OperatePress &&
                    employee.CurrentOrderId == order.Id);
                previousOperator?.StopTask();
                dispatcher.AssignTask(
                    EmployeeTaskType.DispatchOrder,
                    order.Id,
                    FactoryLocation.Dispatch,
                    travelSeconds: 1.5,
                    workSeconds: 0.25);
                return;
            }

            var operatorAgent = _factory.Employees.FirstOrDefault(employee =>
                employee.Role == EmployeeRole.PressOperator &&
                employee.CurrentTask == EmployeeTaskType.OperatePress &&
                employee.CurrentOrderId == order.Id);

            if (operatorAgent == null || operatorAgent.State != EmployeeState.Working ||
                operatorAgent.Location != FactoryLocation.Press)
            {
                return;
            }

            if (press.State == PressState.WaitingForOperator)
            {
                press.BeginSetup();
                return;
            }

            var sheetsPrinted = press.Advance(deltaSeconds);
            if (press.State == PressState.Printing && order.Status == ProductionOrderStatus.Preparing)
            {
                order.SetStatus(ProductionOrderStatus.Printing);
            }

            if (sheetsPrinted > 0)
            {
                order.RecordPrintedUnits(sheetsPrinted);
            }

        }

        private void TryStartNextOrder()
        {
            if (_factory.Press.State != PressState.Idle)
            {
                return;
            }

            var order = _factory.Orders.FirstOrDefault(candidate =>
                candidate.Status == ProductionOrderStatus.Accepted ||
                candidate.Status == ProductionOrderStatus.WaitingForPaper);
            if (order == null)
            {
                return;
            }

            if (_factory.Inventory.AvailablePaperSheets < order.Quantity)
            {
                if (order.Status == ProductionOrderStatus.Accepted)
                {
                    order.SetStatus(ProductionOrderStatus.WaitingForPaper);
                }

                return;
            }

            var logisticsAgent = _factory.FindAvailableEmployee(EmployeeRole.Logistics);
            var operatorAgent = _factory.FindAvailableEmployee(EmployeeRole.PressOperator);
            if (logisticsAgent == null || operatorAgent == null)
            {
                return;
            }

            if (!_factory.Inventory.TryReservePaper(order.Quantity))
            {
                return;
            }

            order.SetStatus(ProductionOrderStatus.PaperInTransit);
            logisticsAgent.AssignTask(
                EmployeeTaskType.DeliverPaper,
                order.Id,
                FactoryLocation.Press,
                travelSeconds: 1.25,
                workSeconds: 0.5);
        }
    }

    public static class FactorySetup
    {
        public static FactoryState CreateStartingFactory()
        {
            return new FactoryState(
                cashCents: 250_000,
                inventory: new MaterialInventory(100),
                press: new PrintingPress(
                    id: "PRESS-01",
                    displayName: "Digital Press 01",
                    sheetsPerSecond: 2,
                    setupSeconds: 0.75,
                    maxSheetsPerOrder: 250),
                employees: new[]
                {
                    new EmployeeAgent("EMP-01", "Lia", EmployeeRole.Logistics, FactoryLocation.PaperStore),
                    new EmployeeAgent("EMP-02", "Rafael", EmployeeRole.PressOperator, FactoryLocation.StaffRoom)
                });
        }
    }
}
