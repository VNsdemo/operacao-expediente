using System;
using System.IO;
using System.Linq;
using OperacaoExpediente.Presentation;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace OperacaoExpediente.Editor
{
    [InitializeOnLoad]
    public static class ProjectBootstrap
    {
        private const string Root = "Assets/OperacaoExpediente";
        private const string SettingsFolder = Root + "/Settings";
        private const string SceneFolder = Root + "/Scenes";
        private const string PipelinePath = SettingsFolder + "/FactoryUniversalRenderPipeline.asset";
        private const string RendererPath = SettingsFolder + "/FactoryUniversalRenderer.asset";
        private const string FloorMaterialPath = SettingsFolder + "/FactoryFloor.mat";
        private const string MainScenePath = SceneFolder + "/Factory.unity";

        static ProjectBootstrap()
        {
            UnityEditor.EditorApplication.delayCall += EnsureBaseProject;
        }

        [MenuItem("Operação Expediente/Preparar projeto base")]
        public static void EnsureBaseProject()
        {
            EnsureFolder("Assets/OperacaoExpediente");
            EnsureFolder(SettingsFolder);
            EnsureFolder(SceneFolder);

            EditorSettings.serializationMode = SerializationMode.ForceText;
            PlayerSettings.colorSpace = ColorSpace.Linear;
            PlayerSettings.companyName = "Operação Expediente";
            PlayerSettings.productName = "Operação Expediente";

            ConfigureUniversalRenderPipeline();
            ConfigureQualityDefaults();
            EnsureFactoryScene();

            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("Operação Expediente: configuração Unity 6.7 + URP pronta.");
        }

        [MenuItem("Operação Expediente/Build Windows x64")]
        public static void BuildWindows64()
        {
            EnsureBaseProject();

            var scenePaths = UnityEditor.EditorBuildSettings.scenes
                .Where(scene => scene.enabled)
                .Select(scene => scene.path)
                .ToArray();
            if (scenePaths.Length == 0)
            {
                throw new InvalidOperationException("Nenhuma cena habilitada foi encontrada nas configurações de build.");
            }

            var outputPath = Path.Combine(
                Directory.GetParent(UnityEngine.Application.dataPath).FullName,
                "Builds",
                "Windows",
                "OperacaoExpediente.exe");
            Directory.CreateDirectory(Path.GetDirectoryName(outputPath));

            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = scenePaths,
                locationPathName = outputPath,
                target = BuildTarget.StandaloneWindows64,
                options = BuildOptions.None
            });

            if (report.summary.result != UnityEditor.Build.Reporting.BuildResult.Succeeded)
            {
                throw new InvalidOperationException(
                    "Build Windows falhou: " + report.summary.result + ", " +
                    report.summary.totalErrors + " erro(s).");
            }

            Debug.Log("Build Windows criada em " + outputPath);
        }

        private static void ConfigureUniversalRenderPipeline()
        {
            var pipelineAsset = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(PipelinePath);
            if (pipelineAsset == null)
            {
                var rendererData = AssetDatabase.LoadAssetAtPath<UniversalRendererData>(RendererPath);
                if (rendererData == null)
                {
                    rendererData = ScriptableObject.CreateInstance<UniversalRendererData>();
                    rendererData.name = "Factory Universal Renderer";
                    AssetDatabase.CreateAsset(rendererData, RendererPath);
                }

                pipelineAsset = UniversalRenderPipelineAsset.Create(rendererData);
                pipelineAsset.name = "Factory Universal Render Pipeline";
                AssetDatabase.CreateAsset(pipelineAsset, PipelinePath);
            }

            GraphicsSettings.defaultRenderPipeline = pipelineAsset;
            QualitySettings.renderPipeline = pipelineAsset;
        }

        private static void ConfigureQualityDefaults()
        {
            QualitySettings.antiAliasing = 4;
            QualitySettings.shadowDistance = 55;
            QualitySettings.shadowResolution = ShadowResolution.High;
            RenderSettings.ambientMode = AmbientMode.Trilight;
            RenderSettings.ambientSkyColor = new Color(0.39f, 0.44f, 0.48f);
            RenderSettings.ambientEquatorColor = new Color(0.27f, 0.30f, 0.32f);
            RenderSettings.ambientGroundColor = new Color(0.12f, 0.13f, 0.14f);
            RenderSettings.reflectionIntensity = 0.25f;
        }

        private static void EnsureFactoryScene()
        {
            var isNewScene = !File.Exists(MainScenePath);
            var scene = isNewScene
                ? EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single)
                : EditorSceneManager.OpenScene(MainScenePath, OpenSceneMode.Single);

            if (isNewScene)
            {
                CreateCamera();
                CreateKeyLight();
                CreateNeutralFactoryFloor();
            }

            EnsureFactoryRuntimeHost(scene);

            if (!EditorSceneManager.SaveScene(scene, MainScenePath))
            {
                throw new IOException("Não foi possível salvar a cena inicial em " + MainScenePath);
            }

            AddSceneToBuildSettings();
        }

        private static void EnsureFactoryRuntimeHost(UnityEngine.SceneManagement.Scene scene)
        {
            GameObject simulationHost = null;
            foreach (var rootObject in scene.GetRootGameObjects())
            {
                if (rootObject.GetComponent<SimulationLoop>() != null)
                {
                    simulationHost = rootObject;
                    break;
                }
            }

            if (simulationHost == null)
            {
                simulationHost = new GameObject("Factory Simulation");
            }

            if (simulationHost.GetComponent<SimulationLoop>() == null)
            {
                simulationHost.AddComponent<SimulationLoop>();
            }

            if (simulationHost.GetComponent<FactoryRuntime>() == null)
            {
                simulationHost.AddComponent<FactoryRuntime>();
            }
        }

        private static void CreateCamera()
        {
            var cameraObject = new GameObject("Factory Camera");
            cameraObject.tag = "MainCamera";
            cameraObject.transform.position = new Vector3(17, 20, -18);
            cameraObject.transform.LookAt(Vector3.zero);

            var camera = cameraObject.AddComponent<Camera>();
            camera.clearFlags = CameraClearFlags.SolidColor;
            camera.backgroundColor = new Color(0.12f, 0.15f, 0.17f);
            camera.fieldOfView = 43;
            camera.nearClipPlane = 0.1f;
            camera.farClipPlane = 180;
            camera.allowHDR = true;
            camera.allowMSAA = true;
            cameraObject.AddComponent<AudioListener>();
        }

        private static void CreateKeyLight()
        {
            var lightObject = new GameObject("Factory Key Light");
            lightObject.transform.rotation = Quaternion.Euler(52, -28, 0);
            var light = lightObject.AddComponent<Light>();
            light.type = LightType.Directional;
            light.color = new Color(1.0f, 0.91f, 0.78f);
            light.intensity = 1.35f;
            light.shadows = LightShadows.Soft;
            light.shadowStrength = 0.72f;
        }

        private static void CreateNeutralFactoryFloor()
        {
            var floor = GameObject.CreatePrimitive(PrimitiveType.Plane);
            floor.name = "Neutral Factory Floor";
            floor.transform.localScale = new Vector3(4, 1, 4);
            var collider = floor.GetComponent<MeshCollider>();
            if (collider != null)
            {
                UnityEngine.Object.DestroyImmediate(collider);
            }

            var floorMaterial = AssetDatabase.LoadAssetAtPath<Material>(FloorMaterialPath);
            if (floorMaterial == null)
            {
                var shader = Shader.Find("Universal Render Pipeline/Lit");
                if (shader == null)
                {
                    throw new InvalidOperationException("O shader URP Lit não foi encontrado.");
                }

                floorMaterial = new Material(shader)
                {
                    name = "Neutral Factory Concrete"
                };
                floorMaterial.SetColor("_BaseColor", new Color(0.30f, 0.32f, 0.32f));
                floorMaterial.SetFloat("_Smoothness", 0.18f);
                AssetDatabase.CreateAsset(floorMaterial, FloorMaterialPath);
            }

            floor.GetComponent<MeshRenderer>().sharedMaterial = floorMaterial;
        }

        private static void AddSceneToBuildSettings()
        {
            var scenes = UnityEditor.EditorBuildSettings.scenes;
            if (scenes.Any(scene => scene.path == MainScenePath))
            {
                return;
            }

            var nextScenes = scenes.ToList();
            nextScenes.Add(new UnityEditor.EditorBuildSettingsScene(MainScenePath, true));
            UnityEditor.EditorBuildSettings.scenes = nextScenes.ToArray();
        }

        private static void EnsureFolder(string assetPath)
        {
            var segments = assetPath.Split('/');
            var currentPath = segments[0];
            for (var index = 1; index < segments.Length; index++)
            {
                var nextPath = currentPath + "/" + segments[index];
                if (!AssetDatabase.IsValidFolder(nextPath))
                {
                    AssetDatabase.CreateFolder(currentPath, segments[index]);
                }

                currentPath = nextPath;
            }
        }
    }
}
