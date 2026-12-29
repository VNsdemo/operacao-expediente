using System;
using OperacaoExpediente.Application;
using OperacaoExpediente.Domain;
using UnityEngine;

namespace OperacaoExpediente.Presentation
{
    [DisallowMultipleComponent]
    [RequireComponent(typeof(SimulationLoop))]
    public sealed class FactoryRuntime : MonoBehaviour
    {
        private SimulationLoop _simulationLoop;
        private FactoryProductionSystem _productionSystem;

        public FactoryState Factory => _productionSystem?.Factory;
        public FactoryProductionSystem Production => _productionSystem;

        private void Awake()
        {
            _simulationLoop = GetComponent<SimulationLoop>();
            if (_simulationLoop == null)
            {
                throw new InvalidOperationException("FactoryRuntime requires a SimulationLoop on the same GameObject.");
            }

            _productionSystem = new FactoryProductionSystem(FactorySetup.CreateStartingFactory());
            _simulationLoop.RegisterSystem(_productionSystem);
        }

        private void OnDestroy()
        {
            if (_simulationLoop != null && _productionSystem != null)
            {
                _simulationLoop.UnregisterSystem(_productionSystem);
            }
        }

        public ProductionOrder AcceptOrder(string productName, int quantity, long unitRevenueCents)
        {
            if (_productionSystem == null)
            {
                throw new InvalidOperationException("The factory runtime is not initialized yet.");
            }

            return _productionSystem.AcceptOrder(productName, quantity, unitRevenueCents);
        }
    }
}
