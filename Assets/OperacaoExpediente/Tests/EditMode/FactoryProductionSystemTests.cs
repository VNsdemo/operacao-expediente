using System;
using System.Collections.Generic;
using NUnit.Framework;
using OperacaoExpediente.Application;
using OperacaoExpediente.Domain;

namespace OperacaoExpediente.Tests
{
    public sealed class FactoryProductionSystemTests
    {
        [Test]
        public void AcceptedOrder_UsesAutonomousWorkersAndCompletesProductionCycle()
        {
            var factory = FactorySetup.CreateStartingFactory();
            var production = new FactoryProductionSystem(factory);
            var simulation = CreateSimulation(production);
            var initialCash = factory.CashCents;
            var order = production.AcceptOrder("Folhetos promocionais", 10, 125);
            var observedStatuses = new HashSet<ProductionOrderStatus> { order.Status };

            AdvanceUntilCompleted(simulation, order, observedStatuses);

            Assert.That(order.UnitsPrinted, Is.EqualTo(10));
            Assert.That(order.Status, Is.EqualTo(ProductionOrderStatus.Completed));
            Assert.That(factory.CashCents, Is.EqualTo(initialCash + 1_250));
            Assert.That(factory.Inventory.PaperSheetsAtStock, Is.EqualTo(90));
            Assert.That(factory.Inventory.ReservedPaperSheets, Is.Zero);
            Assert.That(factory.Inventory.PaperSheetsAtPress, Is.Zero);
            Assert.That(factory.Press.State, Is.EqualTo(PressState.Idle));
            Assert.That(factory.Employees[0].Location, Is.EqualTo(FactoryLocation.Dispatch));
            Assert.That(factory.Employees[1].Location, Is.EqualTo(FactoryLocation.Press));
            Assert.That(factory.Employees[0].IsAvailable, Is.True);
            Assert.That(factory.Employees[1].IsAvailable, Is.True);
            CollectionAssert.IsSubsetOf(
                new[]
                {
                    ProductionOrderStatus.PaperInTransit,
                    ProductionOrderStatus.Preparing,
                    ProductionOrderStatus.Printing,
                    ProductionOrderStatus.GoodsInTransit,
                    ProductionOrderStatus.Completed
                },
                observedStatuses);
        }

        [Test]
        public void WaitingOrder_ResumesAfterPaperIsRestocked()
        {
            var factory = CreateFactory(paperSheets: 0);
            var production = new FactoryProductionSystem(factory);
            var simulation = CreateSimulation(production);
            var order = production.AcceptOrder("Cartões de visita", 5, 80);

            simulation.Advance(0.25);

            Assert.That(order.Status, Is.EqualTo(ProductionOrderStatus.WaitingForPaper));
            Assert.That(factory.Inventory.ReservedPaperSheets, Is.Zero);

            factory.Inventory.RestockPaper(5);
            AdvanceUntilCompleted(simulation, order, null);

            Assert.That(order.UnitsPrinted, Is.EqualTo(5));
            Assert.That(factory.CashCents, Is.EqualTo(250_400));
            Assert.That(factory.Inventory.PaperSheetsAtStock, Is.Zero);
        }

        [Test]
        public void ProductionSystem_CompletesQueuedOrdersInOrder()
        {
            var factory = FactorySetup.CreateStartingFactory();
            var production = new FactoryProductionSystem(factory);
            var simulation = CreateSimulation(production);
            var first = production.AcceptOrder("Cartões", 4, 100);
            var second = production.AcceptOrder("Etiquetas", 6, 75);

            AdvanceUntilCompleted(simulation, second, null);

            Assert.That(first.Status, Is.EqualTo(ProductionOrderStatus.Completed));
            Assert.That(second.Status, Is.EqualTo(ProductionOrderStatus.Completed));
            Assert.That(factory.CashCents, Is.EqualTo(250_850));
            Assert.That(factory.Inventory.PaperSheetsAtStock, Is.EqualTo(90));
        }

        [Test]
        public void AcceptOrder_RejectsQuantityBeyondPressCapacityBeforeReservingMaterials()
        {
            var factory = FactorySetup.CreateStartingFactory();
            var production = new FactoryProductionSystem(factory);

            Assert.Throws<ArgumentOutOfRangeException>(() =>
                production.AcceptOrder("Pedido grande", factory.Press.MaxSheetsPerOrder + 1, 10));

            Assert.That(factory.Orders, Is.Empty);
            Assert.That(factory.Inventory.ReservedPaperSheets, Is.Zero);
            Assert.That(factory.Press.State, Is.EqualTo(PressState.Idle));
        }

        [Test]
        public void AcceptOrder_RejectsRevenueOverflowBeforeAnyDispatch()
        {
            var factory = FactorySetup.CreateStartingFactory();
            var production = new FactoryProductionSystem(factory);

            Assert.Throws<ArgumentOutOfRangeException>(() =>
                production.AcceptOrder("Receita inválida", 2, long.MaxValue));

            var first = production.AcceptOrder("Receita limite", 1, long.MaxValue - factory.CashCents);
            Assert.Throws<ArgumentOutOfRangeException>(() =>
                production.AcceptOrder("Excede o limite", 1, 1));

            Assert.That(factory.Orders.Count, Is.EqualTo(1));
            Assert.That(factory.Orders[0], Is.SameAs(first));
        }

        private static FactoryState CreateFactory(int paperSheets)
        {
            return new FactoryState(
                250_000,
                new MaterialInventory(paperSheets),
                new PrintingPress("PRESS-TEST", "Test Press", 2, 0.75, 250),
                new[]
                {
                    new EmployeeAgent("EMP-LOG", "Lia", EmployeeRole.Logistics, FactoryLocation.PaperStore),
                    new EmployeeAgent("EMP-PRT", "Rafael", EmployeeRole.PressOperator, FactoryLocation.StaffRoom)
                });
        }

        private static GameSimulation CreateSimulation(FactoryProductionSystem production)
        {
            var simulation = new GameSimulation(new SimulationClock(0.25));
            simulation.RegisterSystem(production);
            return simulation;
        }

        private static void AdvanceUntilCompleted(
            GameSimulation simulation,
            ProductionOrder order,
            ISet<ProductionOrderStatus> observedStatuses)
        {
            const int maxSteps = 400;
            for (var step = 0; step < maxSteps && order.Status != ProductionOrderStatus.Completed; step++)
            {
                simulation.Advance(0.25);
                observedStatuses?.Add(order.Status);
            }

            Assert.That(order.Status, Is.EqualTo(ProductionOrderStatus.Completed), "Production did not finish within the simulation step limit.");
        }
    }
}
