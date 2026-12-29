using System;
using System.Collections.Generic;
using OperacaoExpediente.Domain;

namespace OperacaoExpediente.Application
{
    public interface ISimulationSystem
    {
        void Tick(SimulationStep step);
    }

    public sealed class GameSimulation
    {
        private readonly List<ISimulationSystem> _systems = new List<ISimulationSystem>();
        private bool _isStepping;

        public GameSimulation(SimulationClock clock)
        {
            Clock = clock ?? throw new ArgumentNullException(nameof(clock));
        }

        public SimulationClock Clock { get; }
        public int SystemCount => _systems.Count;

        public void RegisterSystem(ISimulationSystem system)
        {
            EnsureNotStepping();
            if (system == null)
            {
                throw new ArgumentNullException(nameof(system));
            }

            if (ContainsReference(system))
            {
                throw new InvalidOperationException("A simulation system can only be registered once.");
            }

            _systems.Add(system);
        }

        public bool UnregisterSystem(ISimulationSystem system)
        {
            EnsureNotStepping();
            if (system == null)
            {
                return false;
            }

            for (var index = 0; index < _systems.Count; index++)
            {
                if (!ReferenceEquals(_systems[index], system))
                {
                    continue;
                }

                _systems.RemoveAt(index);
                return true;
            }

            return false;
        }

        public int Advance(double unscaledElapsedSeconds)
        {
            var ticksAdvanced = Clock.Advance(unscaledElapsedSeconds);
            var firstTick = Clock.CurrentTick - ticksAdvanced + 1;

            for (var tickIndex = 0; tickIndex < ticksAdvanced; tickIndex++)
            {
                var step = new SimulationStep(firstTick + tickIndex, Clock.TickDurationSeconds);
                _isStepping = true;
                try
                {
                    for (var systemIndex = 0; systemIndex < _systems.Count; systemIndex++)
                    {
                        _systems[systemIndex].Tick(step);
                    }
                }
                finally
                {
                    _isStepping = false;
                }
            }

            return ticksAdvanced;
        }

        private bool ContainsReference(ISimulationSystem candidate)
        {
            for (var index = 0; index < _systems.Count; index++)
            {
                if (ReferenceEquals(_systems[index], candidate))
                {
                    return true;
                }
            }

            return false;
        }

        private void EnsureNotStepping()
        {
            if (_isStepping)
            {
                throw new InvalidOperationException("Simulation systems cannot be registered or removed during a simulation step.");
            }
        }
    }
}
