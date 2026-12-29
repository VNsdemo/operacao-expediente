using System;
using System.Collections.Generic;
using NUnit.Framework;
using OperacaoExpediente.Application;
using OperacaoExpediente.Domain;

namespace OperacaoExpediente.Tests
{
    public sealed class GameSimulationTests
    {
        [Test]
        public void Advance_RunsSystemsInRegistrationOrderForEveryTick()
        {
            var simulation = new GameSimulation(new SimulationClock(0.25));
            var trace = new List<string>();
            simulation.RegisterSystem(new RecordingSystem("stock", trace));
            simulation.RegisterSystem(new RecordingSystem("production", trace));

            Assert.That(simulation.Advance(0.5), Is.EqualTo(2));
            Assert.That(trace, Is.EqualTo(new[]
            {
                "stock:1",
                "production:1",
                "stock:2",
                "production:2"
            }));
        }

        [Test]
        public void RegisterSystem_RejectsDuplicateInstance()
        {
            var simulation = new GameSimulation(new SimulationClock());
            var system = new RecordingSystem("stock", new List<string>());
            simulation.RegisterSystem(system);

            Assert.Throws<InvalidOperationException>(() => simulation.RegisterSystem(system));
            Assert.That(simulation.SystemCount, Is.EqualTo(1));
        }

        [Test]
        public void UnregisterSystem_RemovesOnlyTheSameInstance()
        {
            var simulation = new GameSimulation(new SimulationClock());
            var trace = new List<string>();
            var registered = new RecordingSystem("stock", trace);
            var other = new RecordingSystem("stock", trace);
            simulation.RegisterSystem(registered);

            Assert.That(simulation.UnregisterSystem(other), Is.False);
            Assert.That(simulation.UnregisterSystem(registered), Is.True);
            Assert.That(simulation.SystemCount, Is.Zero);
        }

        [Test]
        public void RegisterSystem_IsRejectedDuringATick()
        {
            var simulation = new GameSimulation(new SimulationClock());
            simulation.RegisterSystem(new RegisteringSystem(simulation));

            Assert.Throws<InvalidOperationException>(() => simulation.Advance(0.25));
            Assert.That(simulation.SystemCount, Is.EqualTo(1));
        }

        private sealed class RecordingSystem : ISimulationSystem
        {
            private readonly string _name;
            private readonly List<string> _trace;

            public RecordingSystem(string name, List<string> trace)
            {
                _name = name;
                _trace = trace;
            }

            public void Tick(SimulationStep step)
            {
                _trace.Add(_name + ":" + step.Tick);
            }
        }

        private sealed class RegisteringSystem : ISimulationSystem
        {
            private readonly GameSimulation _simulation;

            public RegisteringSystem(GameSimulation simulation)
            {
                _simulation = simulation;
            }

            public void Tick(SimulationStep step)
            {
                _simulation.RegisterSystem(this);
            }
        }
    }
}
