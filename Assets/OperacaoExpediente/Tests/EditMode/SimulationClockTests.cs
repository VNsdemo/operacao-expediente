using System;
using NUnit.Framework;
using OperacaoExpediente.Domain;

namespace OperacaoExpediente.Tests
{
    public sealed class SimulationClockTests
    {
        [Test]
        public void Advance_CombinesElapsedTimeAcrossFrames()
        {
            var clock = new SimulationClock(0.25);

            Assert.That(clock.Advance(0.10), Is.Zero);
            Assert.That(clock.Advance(0.15), Is.EqualTo(1));
            Assert.That(clock.CurrentTick, Is.EqualTo(1));
        }

        [Test]
        public void Advance_AppliesSpeedMultiplier()
        {
            var clock = new SimulationClock(0.25);
            clock.SetSpeed(SimulationSpeed.Fast);

            Assert.That(clock.Advance(0.5), Is.EqualTo(4));
            Assert.That(clock.CurrentTick, Is.EqualTo(4));
        }

        [Test]
        public void Advance_DoesNotAccumulateWallTimeWhilePaused()
        {
            var clock = new SimulationClock(0.25);
            Assert.That(clock.Advance(0.1), Is.Zero);

            clock.SetSpeed(SimulationSpeed.Paused);
            Assert.That(clock.Advance(100), Is.Zero);
            clock.SetSpeed(SimulationSpeed.Normal);

            Assert.That(clock.Advance(0.15), Is.EqualTo(1));
            Assert.That(clock.CurrentTick, Is.EqualTo(1));
        }

        [Test]
        public void Advance_LimitsCatchUpAndKeepsRemainingBacklog()
        {
            var clock = new SimulationClock(0.25, maxTicksPerAdvance: 2);

            Assert.That(clock.Advance(1.25), Is.EqualTo(2));
            Assert.That(clock.CurrentTick, Is.EqualTo(2));
            Assert.That(clock.BacklogSeconds, Is.EqualTo(0.75).Within(1e-9));

            Assert.That(clock.Advance(0), Is.Zero);
            Assert.That(clock.Advance(0.25), Is.EqualTo(2));
            Assert.That(clock.BacklogSeconds, Is.EqualTo(0.5).Within(1e-9));
        }

        [Test]
        public void Constructor_RejectsInvalidTickDuration()
        {
            Assert.Throws<ArgumentOutOfRangeException>(() => new SimulationClock(0));
            Assert.Throws<ArgumentOutOfRangeException>(() => new SimulationClock(-0.1));
            Assert.Throws<ArgumentOutOfRangeException>(() => new SimulationClock(double.NaN));
            Assert.Throws<ArgumentOutOfRangeException>(() => new SimulationClock(double.PositiveInfinity));
        }

        [Test]
        public void Advance_RejectsInvalidElapsedTime()
        {
            var clock = new SimulationClock();

            Assert.Throws<ArgumentOutOfRangeException>(() => clock.Advance(-0.1));
            Assert.Throws<ArgumentOutOfRangeException>(() => clock.Advance(double.NaN));
            Assert.Throws<ArgumentOutOfRangeException>(() => clock.Advance(double.PositiveInfinity));
        }

        [Test]
        public void SetSpeed_RejectsUnknownValue()
        {
            var clock = new SimulationClock();

            Assert.Throws<ArgumentOutOfRangeException>(() => clock.SetSpeed((SimulationSpeed)3));
        }
    }
}
