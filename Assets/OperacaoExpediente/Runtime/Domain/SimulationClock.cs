using System;

namespace OperacaoExpediente.Domain
{
    public enum SimulationSpeed
    {
        Paused = 0,
        Normal = 1,
        Fast = 2,
        VeryFast = 4
    }

    public readonly struct SimulationStep
    {
        public SimulationStep(long tick, double deltaSeconds)
        {
            Tick = tick;
            DeltaSeconds = deltaSeconds;
        }

        public long Tick { get; }
        public double DeltaSeconds { get; }
    }

    public sealed class SimulationClock
    {
        private readonly int _maxTicksPerAdvance;
        private double _accumulatedSeconds;

        public SimulationClock(double tickDurationSeconds = 0.25, int maxTicksPerAdvance = 64)
        {
            if (double.IsNaN(tickDurationSeconds) || double.IsInfinity(tickDurationSeconds) || tickDurationSeconds <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(tickDurationSeconds), "Tick duration must be a finite value greater than zero.");
            }

            if (maxTicksPerAdvance < 1)
            {
                throw new ArgumentOutOfRangeException(nameof(maxTicksPerAdvance), "At least one tick must be allowed per advance.");
            }

            TickDurationSeconds = tickDurationSeconds;
            _maxTicksPerAdvance = maxTicksPerAdvance;
            Speed = SimulationSpeed.Normal;
        }

        public double TickDurationSeconds { get; }
        public long CurrentTick { get; private set; }
        public double BacklogSeconds => _accumulatedSeconds;
        public SimulationSpeed Speed { get; private set; }

        public void SetSpeed(SimulationSpeed speed)
        {
            if (speed != SimulationSpeed.Paused &&
                speed != SimulationSpeed.Normal &&
                speed != SimulationSpeed.Fast &&
                speed != SimulationSpeed.VeryFast)
            {
                throw new ArgumentOutOfRangeException(nameof(speed), speed, "Unsupported simulation speed.");
            }

            Speed = speed;
        }

        public int Advance(double unscaledElapsedSeconds)
        {
            if (double.IsNaN(unscaledElapsedSeconds) ||
                double.IsInfinity(unscaledElapsedSeconds) ||
                unscaledElapsedSeconds < 0)
            {
                throw new ArgumentOutOfRangeException(nameof(unscaledElapsedSeconds), "Elapsed time must be a finite value greater than or equal to zero.");
            }

            if (Speed == SimulationSpeed.Paused || unscaledElapsedSeconds == 0)
            {
                return 0;
            }

            var multiplier = (int)Speed;
            var scaledElapsedSeconds = unscaledElapsedSeconds * multiplier;
            if (double.IsInfinity(scaledElapsedSeconds) || double.IsInfinity(_accumulatedSeconds + scaledElapsedSeconds))
            {
                throw new ArgumentOutOfRangeException(nameof(unscaledElapsedSeconds), "Elapsed time is too large for the simulation clock.");
            }

            _accumulatedSeconds += scaledElapsedSeconds;
            var ticksAdvanced = 0;
            var epsilon = TickDurationSeconds * 1e-10;

            while (_accumulatedSeconds + epsilon >= TickDurationSeconds && ticksAdvanced < _maxTicksPerAdvance)
            {
                _accumulatedSeconds -= TickDurationSeconds;
                if (_accumulatedSeconds < 0 && _accumulatedSeconds > -epsilon)
                {
                    _accumulatedSeconds = 0;
                }

                CurrentTick++;
                ticksAdvanced++;
            }

            return ticksAdvanced;
        }
    }
}
