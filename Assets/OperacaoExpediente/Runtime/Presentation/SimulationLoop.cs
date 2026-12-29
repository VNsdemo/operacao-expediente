using System;
using OperacaoExpediente.Application;
using OperacaoExpediente.Domain;
using UnityEngine;

namespace OperacaoExpediente.Presentation
{
    [DisallowMultipleComponent]
    public sealed class SimulationLoop : MonoBehaviour
    {
        [SerializeField, Min(0.01f)]
        private float tickDurationSeconds = 0.25f;

        private GameSimulation _simulation;

        public GameSimulation Simulation => _simulation;

        public SimulationSpeed Speed
        {
            get => _simulation == null ? SimulationSpeed.Normal : _simulation.Clock.Speed;
            set => EnsureSimulation().Clock.SetSpeed(value);
        }

        private void Awake()
        {
            EnsureSimulation();
        }

        private void Update()
        {
            EnsureSimulation().Advance(Time.unscaledDeltaTime);
        }

        public void RegisterSystem(ISimulationSystem system)
        {
            EnsureSimulation().RegisterSystem(system);
        }

        public bool UnregisterSystem(ISimulationSystem system)
        {
            return EnsureSimulation().UnregisterSystem(system);
        }

        private GameSimulation EnsureSimulation()
        {
            if (_simulation == null)
            {
                _simulation = new GameSimulation(new SimulationClock(tickDurationSeconds));
            }

            return _simulation;
        }

        private void OnValidate()
        {
            if (float.IsNaN(tickDurationSeconds) || float.IsInfinity(tickDurationSeconds) || tickDurationSeconds <= 0)
            {
                tickDurationSeconds = 0.25f;
            }
        }
    }
}
