param(
    [string]$GodotPath
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

if (-not $GodotPath) {
    $command = Get-Command "godot.exe" -ErrorAction SilentlyContinue
    if ($command) {
        $GodotPath = $command.Source
    }
}

if (-not $GodotPath) {
    $candidate = Join-Path $env:USERPROFILE "Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
    if (Test-Path $candidate) {
        $GodotPath = $candidate
    }
}

if (-not $GodotPath -or -not (Test-Path $GodotPath)) {
    throw "Godot 4.8 não encontrado. Passe o caminho do executável como parâmetro."
}

$press = Join-Path $ProjectRoot "assets\3d\conveyor-works\press-machine.glb"
$belt = Join-Path $ProjectRoot "assets\3d\conveyor-works\belt-straight.glb"

if (-not (Test-Path $press) -or -not (Test-Path $belt)) {
    Write-Host "Preparando modelos 3D..." -ForegroundColor Cyan
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "bootstrap_assets.ps1")
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao baixar os assets do protótipo."
    }
}

Write-Host "Importando projeto no Godot..." -ForegroundColor Cyan
& $GodotPath --headless --editor --path $ProjectRoot --import --quit
if ($LASTEXITCODE -ne 0) {
    throw "Falha ao importar o projeto no Godot. Código: $LASTEXITCODE"
}

Write-Host "Abrindo Operação Expediente..." -ForegroundColor Green
& $GodotPath --path $ProjectRoot
if ($LASTEXITCODE -ne 0) {
    throw "O jogo encerrou com erro. Código: $LASTEXITCODE"
}
