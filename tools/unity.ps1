param(
    [Parameter(Position = 0)]
    [ValidateSet("bootstrap", "test", "build")]
    [string] $Action = "test"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$EditorVersion = "6000.7.1f1"
$EditorCandidates = @()

if ($env:UNITY_EDITOR) {
    $EditorCandidates += $env:UNITY_EDITOR
}

$EditorCandidates += @(
    (Join-Path $env:ProgramFiles "Unity\Hub\Editor\$EditorVersion\Editor\Unity.exe"),
    (Join-Path $env:LOCALAPPDATA "Unity\Hub\Editor\$EditorVersion\Editor\Unity.exe")
)

$UnityExecutable = $EditorCandidates |
    Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } |
    Select-Object -First 1

if (-not $UnityExecutable) {
    throw "Unity Editor $EditorVersion não foi encontrado. Instale essa versão pelo Unity Hub ou defina UNITY_EDITOR com o caminho completo de Unity.exe."
}

$LogDirectory = Join-Path $ProjectRoot "Artifacts\Logs"
New-Item -ItemType Directory -Force -Path $LogDirectory | Out-Null
$LogPath = Join-Path $LogDirectory "$Action.log"
$Arguments = @(
    "-batchmode",
    "-projectPath", $ProjectRoot,
    "-logFile", $LogPath
)

switch ($Action) {
    "bootstrap" {
        $Arguments += @(
            "-quit",
            "-executeMethod", "OperacaoExpediente.Editor.ProjectBootstrap.EnsureBaseProject"
        )
    }
    "test" {
        $ResultsPath = Join-Path $ProjectRoot "Artifacts\unity-editmode-results.xml"
        $Arguments += @(
            "-runTests",
            "-testPlatform", "EditMode",
            "-testResults", $ResultsPath
        )
    }
    "build" {
        $Arguments += @(
            "-quit",
            "-executeMethod", "OperacaoExpediente.Editor.ProjectBootstrap.BuildWindows64"
        )
    }
}

Write-Host "Executando Unity $EditorVersion ($Action)..."
& $UnityExecutable @Arguments
$UnityExitCode = $LASTEXITCODE
if ($UnityExitCode -ne 0) {
    throw "Unity terminou com código $UnityExitCode. Consulte $LogPath."
}

if ($Action -eq "bootstrap") {
    $ScenePath = Join-Path $ProjectRoot "Assets\OperacaoExpediente\Scenes\Factory.unity"
    if (-not (Test-Path -LiteralPath $ScenePath -PathType Leaf)) {
        throw "O bootstrap terminou sem criar a cena inicial. Consulte $LogPath."
    }
}
elseif ($Action -eq "test") {
    if (-not (Test-Path -LiteralPath $ResultsPath -PathType Leaf)) {
        throw "O Unity Test Framework não produziu o relatório esperado. Consulte $LogPath."
    }

    [xml] $TestResults = Get-Content -LiteralPath $ResultsPath -Raw
    $FailedCount = [int] $TestResults.'test-run'.failed
    if ($FailedCount -gt 0 -or $TestResults.'test-run'.result -eq "Failed") {
        throw "Unity Test Framework reportou $FailedCount teste(s) com falha. Consulte $ResultsPath."
    }

    Write-Host "Testes EditMode aprovados: $($TestResults.'test-run'.passed)."
}
else {
    Write-Host "Build Windows x64 concluída. Consulte a pasta Builds\Windows."
}
