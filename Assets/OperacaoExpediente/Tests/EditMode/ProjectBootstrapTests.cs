using System.Linq;
using NUnit.Framework;
using OperacaoExpediente.Editor;
using UnityEditor;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace OperacaoExpediente.Tests
{
    public sealed class ProjectBootstrapTests
    {
        [Test]
        public void Bootstrap_AssignsUniversalRenderPipeline()
        {
            ProjectBootstrap.EnsureBaseProject();

            Assert.That(GraphicsSettings.defaultRenderPipeline, Is.InstanceOf<UniversalRenderPipelineAsset>());
        }

        [Test]
        public void Bootstrap_RegistersFactorySceneForBuild()
        {
            ProjectBootstrap.EnsureBaseProject();

            Assert.That(
                EditorBuildSettings.scenes.Any(scene =>
                    scene.enabled && scene.path == "Assets/OperacaoExpediente/Scenes/Factory.unity"),
                Is.True);
        }
    }
}
