using System;
using System.Collections.Generic;
using System.Linq;

namespace OperacaoExpediente.Domain
{
    public enum FactoryLocation
    {
        PaperStore,
        Press,
        Dispatch,
        StaffRoom
    }

    public enum EmployeeRole
    {
        Logistics,
        PressOperator
    }

    public enum EmployeeState
    {
        Idle,
        Travelling,
        Working
    }

    public enum EmployeeTaskType
    {
        None,
        DeliverPaper,
        OperatePress,
        DispatchOrder
    }

    public enum ProductionOrderStatus
    {
        Accepted,
        WaitingForPaper,
        PaperInTransit,
        Preparing,
        Printing,
        GoodsInTransit,
        Completed
    }

    public enum PressState
    {
        Idle,
        WaitingForOperator,
        Preparing,
        Printing,
        OutputReady
    }

    public readonly struct EmployeeTaskCompletion
    {
        public EmployeeTaskCompletion(EmployeeTaskType taskType, string orderId)
        {
            TaskType = taskType;
            OrderId = orderId;
        }

        public EmployeeTaskType TaskType { get; }
        public string OrderId { get; }
    }

    public sealed class EmployeeAgent
    {
        private double _travelRemaining;
        private double _workRemaining;

        public EmployeeAgent(string id, string displayName, EmployeeRole role, FactoryLocation location)
        {
            if (string.IsNullOrWhiteSpace(id))
            {
                throw new ArgumentException("Employee id is required.", nameof(id));
            }

            if (string.IsNullOrWhiteSpace(displayName))
            {
                throw new ArgumentException("Employee name is required.", nameof(displayName));
            }

            Id = id;
            DisplayName = displayName;
            Role = role;
            Location = location;
            State = EmployeeState.Idle;
        }

        public string Id { get; }
        public string DisplayName { get; }
        public EmployeeRole Role { get; }
        public FactoryLocation Location { get; private set; }
        public FactoryLocation Destination { get; private set; }
        public EmployeeState State { get; private set; }
        public EmployeeTaskType CurrentTask { get; private set; }
        public string CurrentOrderId { get; private set; }
        public bool IsAvailable => CurrentTask == EmployeeTaskType.None;
        public double TravelRemainingSeconds => _travelRemaining;
        public double WorkRemainingSeconds => _workRemaining;

        public void AssignTask(
            EmployeeTaskType taskType,
            string orderId,
            FactoryLocation destination,
            double travelSeconds,
            double workSeconds)
        {
            if (!IsAvailable)
            {
                throw new InvalidOperationException("An employee must be idle before receiving a task.");
            }

            if (string.IsNullOrWhiteSpace(orderId))
            {
                throw new ArgumentException("A task must belong to an order.", nameof(orderId));
            }

            ValidateDuration(travelSeconds, nameof(travelSeconds), allowPositiveInfinity: false);
            ValidateDuration(
                workSeconds,
                nameof(workSeconds),
                allowPositiveInfinity: taskType == EmployeeTaskType.OperatePress);
            ValidateRole(taskType);

            CurrentTask = taskType;
            CurrentOrderId = orderId;
            Destination = destination;
            _travelRemaining = travelSeconds;
            _workRemaining = workSeconds;
            State = travelSeconds > 0 ? EmployeeState.Travelling : EmployeeState.Working;
        }

        public bool Advance(double deltaSeconds, out EmployeeTaskCompletion completion)
        {
            if (double.IsNaN(deltaSeconds) || double.IsInfinity(deltaSeconds) || deltaSeconds < 0)
            {
                throw new ArgumentOutOfRangeException(nameof(deltaSeconds), "Elapsed time must be finite and non-negative.");
            }

            completion = default;
            if (IsAvailable)
            {
                return false;
            }

            var remaining = deltaSeconds;
            if (_travelRemaining > 0)
            {
                var travel = Math.Min(remaining, _travelRemaining);
                _travelRemaining -= travel;
                remaining -= travel;
                if (_travelRemaining <= 1e-9)
                {
                    _travelRemaining = 0;
                    Location = Destination;
                    State = EmployeeState.Working;
                }
            }

            if (_travelRemaining > 0 || double.IsPositiveInfinity(_workRemaining))
            {
                return false;
            }

            if (_workRemaining > 0)
            {
                _workRemaining -= Math.Min(remaining, _workRemaining);
            }

            if (_workRemaining > 1e-9)
            {
                return false;
            }

            completion = new EmployeeTaskCompletion(CurrentTask, CurrentOrderId);
            ClearTask();
            return true;
        }

        public void StopTask()
        {
            if (!IsAvailable)
            {
                ClearTask();
            }
        }

        private void ClearTask()
        {
            CurrentTask = EmployeeTaskType.None;
            CurrentOrderId = null;
            _travelRemaining = 0;
            _workRemaining = 0;
            State = EmployeeState.Idle;
        }

        private void ValidateRole(EmployeeTaskType taskType)
        {
            var valid =
                Role == EmployeeRole.Logistics &&
                (taskType == EmployeeTaskType.DeliverPaper || taskType == EmployeeTaskType.DispatchOrder) ||
                Role == EmployeeRole.PressOperator &&
                taskType == EmployeeTaskType.OperatePress;

            if (!valid)
            {
                throw new InvalidOperationException("The employee role cannot perform this task.");
            }
        }

        private static void ValidateDuration(double value, string parameterName, bool allowPositiveInfinity)
        {
            if (double.IsNaN(value) || value < 0 ||
                (double.IsInfinity(value) && !(allowPositiveInfinity && double.IsPositiveInfinity(value))))
            {
                throw new ArgumentOutOfRangeException(parameterName, "Duration must be finite and non-negative.");
            }
        }
    }

    public sealed class MaterialInventory
    {
        public MaterialInventory(int paperSheetsAtStock)
        {
            if (paperSheetsAtStock < 0)
            {
                throw new ArgumentOutOfRangeException(nameof(paperSheetsAtStock));
            }

            PaperSheetsAtStock = paperSheetsAtStock;
        }

        public int PaperSheetsAtStock { get; private set; }
        public int ReservedPaperSheets { get; private set; }
        public int PaperSheetsAtPress { get; private set; }
        public int AvailablePaperSheets => PaperSheetsAtStock - ReservedPaperSheets;

        public bool TryReservePaper(int quantity)
        {
            if (quantity <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(quantity));
            }

            if (AvailablePaperSheets < quantity)
            {
                return false;
            }

            ReservedPaperSheets = checked(ReservedPaperSheets + quantity);
            return true;
        }

        public void DeliverReservedPaper(int quantity)
        {
            if (quantity <= 0 || ReservedPaperSheets < quantity || PaperSheetsAtStock < quantity)
            {
                throw new InvalidOperationException("The requested paper is not reserved at stock.");
            }

            ReservedPaperSheets -= quantity;
            PaperSheetsAtStock -= quantity;
            PaperSheetsAtPress = checked(PaperSheetsAtPress + quantity);
        }

        public void ConsumePaperAtPress(int quantity)
        {
            if (quantity <= 0 || PaperSheetsAtPress < quantity)
            {
                throw new InvalidOperationException("The press does not hold enough paper to complete the order.");
            }

            PaperSheetsAtPress -= quantity;
        }

        public void RestockPaper(int quantity)
        {
            if (quantity <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(quantity));
            }

            PaperSheetsAtStock = checked(PaperSheetsAtStock + quantity);
        }
    }

    public sealed class ProductionOrder
    {
        public ProductionOrder(string id, string productName, int quantity, long unitRevenueCents)
        {
            if (string.IsNullOrWhiteSpace(id))
            {
                throw new ArgumentException("Order id is required.", nameof(id));
            }

            if (string.IsNullOrWhiteSpace(productName))
            {
                throw new ArgumentException("Product name is required.", nameof(productName));
            }

            if (quantity <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(quantity));
            }

            if (unitRevenueCents <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(unitRevenueCents));
            }

            Id = id;
            ProductName = productName;
            Quantity = quantity;
            UnitRevenueCents = unitRevenueCents;
            try
            {
                RevenueCents = checked((long)quantity * unitRevenueCents);
            }
            catch (OverflowException)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(unitRevenueCents),
                    "Order revenue exceeds the supported currency range.");
            }

            Status = ProductionOrderStatus.Accepted;
        }

        public string Id { get; }
        public string ProductName { get; }
        public int Quantity { get; }
        public long UnitRevenueCents { get; }
        public long RevenueCents { get; }
        public int UnitsPrinted { get; private set; }
        public ProductionOrderStatus Status { get; private set; }

        public void SetStatus(ProductionOrderStatus nextStatus)
        {
            var valid =
                Status == ProductionOrderStatus.Accepted &&
                (nextStatus == ProductionOrderStatus.WaitingForPaper || nextStatus == ProductionOrderStatus.PaperInTransit) ||
                Status == ProductionOrderStatus.WaitingForPaper && nextStatus == ProductionOrderStatus.PaperInTransit ||
                Status == ProductionOrderStatus.PaperInTransit && nextStatus == ProductionOrderStatus.Preparing ||
                Status == ProductionOrderStatus.Preparing && nextStatus == ProductionOrderStatus.Printing ||
                Status == ProductionOrderStatus.Printing && nextStatus == ProductionOrderStatus.GoodsInTransit ||
                Status == ProductionOrderStatus.GoodsInTransit && nextStatus == ProductionOrderStatus.Completed;

            if (!valid)
            {
                throw new InvalidOperationException("Invalid production order transition: " + Status + " -> " + nextStatus + ".");
            }

            Status = nextStatus;
        }

        public void RecordPrintedUnits(int quantity)
        {
            if (Status != ProductionOrderStatus.Printing || quantity <= 0 || UnitsPrinted + quantity > Quantity)
            {
                throw new InvalidOperationException("Printed quantity is invalid for this order.");
            }

            UnitsPrinted += quantity;
        }
    }

    public sealed class PrintingPress
    {
        private double _setupRemainingSeconds;
        private double _sheetProgress;

        public PrintingPress(string id, string displayName, double sheetsPerSecond, double setupSeconds, int maxSheetsPerOrder)
        {
            if (string.IsNullOrWhiteSpace(id))
            {
                throw new ArgumentException("Machine id is required.", nameof(id));
            }

            if (string.IsNullOrWhiteSpace(displayName))
            {
                throw new ArgumentException("Machine name is required.", nameof(displayName));
            }

            ValidatePositiveFinite(sheetsPerSecond, nameof(sheetsPerSecond));
            ValidateNonNegativeFinite(setupSeconds, nameof(setupSeconds));
            if (maxSheetsPerOrder <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(maxSheetsPerOrder));
            }

            Id = id;
            DisplayName = displayName;
            SheetsPerSecond = sheetsPerSecond;
            SetupSeconds = setupSeconds;
            MaxSheetsPerOrder = maxSheetsPerOrder;
            State = PressState.Idle;
        }

        public string Id { get; }
        public string DisplayName { get; }
        public double SheetsPerSecond { get; }
        public double SetupSeconds { get; }
        public int MaxSheetsPerOrder { get; }
        public PressState State { get; private set; }
        public string CurrentOrderId { get; private set; }
        public int PlannedSheets { get; private set; }
        public int PrintedSheets { get; private set; }

        public void QueueOrder(string orderId, int quantity)
        {
            if (State != PressState.Idle)
            {
                throw new InvalidOperationException("The press is not idle.");
            }

            if (string.IsNullOrWhiteSpace(orderId))
            {
                throw new ArgumentException("Order id is required.", nameof(orderId));
            }

            if (quantity <= 0 || quantity > MaxSheetsPerOrder)
            {
                throw new ArgumentOutOfRangeException(nameof(quantity), "Order exceeds this press capacity.");
            }

            CurrentOrderId = orderId;
            PlannedSheets = quantity;
            PrintedSheets = 0;
            _setupRemainingSeconds = SetupSeconds;
            _sheetProgress = 0;
            State = PressState.WaitingForOperator;
        }

        public void BeginSetup()
        {
            if (State != PressState.WaitingForOperator)
            {
                throw new InvalidOperationException("The press is not waiting for an operator.");
            }

            State = _setupRemainingSeconds > 0 ? PressState.Preparing : PressState.Printing;
        }

        public int Advance(double deltaSeconds)
        {
            ValidateNonNegativeFinite(deltaSeconds, nameof(deltaSeconds));
            var remaining = deltaSeconds;

            if (State == PressState.Preparing && remaining > 0)
            {
                var setupTime = Math.Min(remaining, _setupRemainingSeconds);
                _setupRemainingSeconds -= setupTime;
                remaining -= setupTime;
                if (_setupRemainingSeconds <= 1e-9)
                {
                    _setupRemainingSeconds = 0;
                    State = PressState.Printing;
                }
            }

            if (State != PressState.Printing || remaining <= 0)
            {
                return 0;
            }

            _sheetProgress += remaining * SheetsPerSecond;
            var availableSheets = (int)Math.Floor(_sheetProgress + 1e-9);
            var printedNow = Math.Min(availableSheets, PlannedSheets - PrintedSheets);
            PrintedSheets += printedNow;
            _sheetProgress -= printedNow;

            if (PrintedSheets >= PlannedSheets)
            {
                _sheetProgress = 0;
                State = PressState.OutputReady;
            }

            return printedNow;
        }

        public void ResetAfterDispatch()
        {
            if (State != PressState.OutputReady)
            {
                throw new InvalidOperationException("Finished goods are not ready for dispatch.");
            }

            State = PressState.Idle;
            CurrentOrderId = null;
            PlannedSheets = 0;
            PrintedSheets = 0;
            _setupRemainingSeconds = 0;
            _sheetProgress = 0;
        }

        private static void ValidatePositiveFinite(double value, string parameterName)
        {
            if (double.IsNaN(value) || double.IsInfinity(value) || value <= 0)
            {
                throw new ArgumentOutOfRangeException(parameterName);
            }
        }

        private static void ValidateNonNegativeFinite(double value, string parameterName)
        {
            if (double.IsNaN(value) || double.IsInfinity(value) || value < 0)
            {
                throw new ArgumentOutOfRangeException(parameterName);
            }
        }
    }

    public sealed class FactoryState
    {
        private readonly List<EmployeeAgent> _employees;
        private readonly List<ProductionOrder> _orders = new List<ProductionOrder>();
        private readonly IReadOnlyList<EmployeeAgent> _employeesView;
        private readonly IReadOnlyList<ProductionOrder> _ordersView;

        public FactoryState(long cashCents, MaterialInventory inventory, PrintingPress press, IEnumerable<EmployeeAgent> employees)
        {
            if (cashCents < 0)
            {
                throw new ArgumentOutOfRangeException(nameof(cashCents));
            }

            Inventory = inventory ?? throw new ArgumentNullException(nameof(inventory));
            Press = press ?? throw new ArgumentNullException(nameof(press));
            _employees = employees?.ToList() ?? throw new ArgumentNullException(nameof(employees));
            if (_employees.Count == 0 || _employees.Any(employee => employee == null))
            {
                throw new ArgumentException("A factory needs at least one employee.", nameof(employees));
            }

            if (_employees.Select(employee => employee.Id).Distinct(StringComparer.Ordinal).Count() != _employees.Count)
            {
                throw new ArgumentException("Employee ids must be unique.", nameof(employees));
            }

            if (!_employees.Any(employee => employee.Role == EmployeeRole.Logistics) ||
                !_employees.Any(employee => employee.Role == EmployeeRole.PressOperator))
            {
                throw new ArgumentException("The first production line needs logistics and press operator roles.", nameof(employees));
            }

            CashCents = cashCents;
            _employeesView = _employees.AsReadOnly();
            _ordersView = _orders.AsReadOnly();
        }

        public long CashCents { get; private set; }
        public MaterialInventory Inventory { get; }
        public PrintingPress Press { get; }
        public IReadOnlyList<EmployeeAgent> Employees => _employeesView;
        public IReadOnlyList<ProductionOrder> Orders => _ordersView;

        public void AddOrder(ProductionOrder order)
        {
            if (order == null)
            {
                throw new ArgumentNullException(nameof(order));
            }

            if (_orders.Any(existing => existing.Id == order.Id))
            {
                throw new InvalidOperationException("Order ids must be unique.");
            }

            _orders.Add(order);
        }

        public void AddRevenue(long revenueCents)
        {
            if (revenueCents <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(revenueCents));
            }

            CashCents = checked(CashCents + revenueCents);
        }

        public EmployeeAgent FindAvailableEmployee(EmployeeRole role)
        {
            return _employees.FirstOrDefault(employee => employee.Role == role && employee.IsAvailable);
        }

        public ProductionOrder FindOrder(string id)
        {
            return _orders.FirstOrDefault(order => order.Id == id);
        }
    }
}
