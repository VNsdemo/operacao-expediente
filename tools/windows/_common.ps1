$ErrorActionPreference = 'Stop'
function Get-OEProjectRoot {
    $root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
    if (-not (Test-Path (Join-Path $root 'project.godot'))) { throw "project.godot nao encontrado em $root" }
    return $root
}
function Get-OEGitExe {
    $cmd = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:ProgramFiles\Git\cmd\git.exe",
        "$env:ProgramFiles\Git\bin\git.exe",
        "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe"
    )
    foreach ($p in $candidates) { if (Test-Path $p) { return $p } }
    throw 'Git nao encontrado. Execute o assistente inicial novamente.'
}
function Get-OEGodotExe {
    $saved = Join-Path $env:LOCALAPPDATA 'OperacaoExpediente\godot_path.txt'
    if (Test-Path $saved) {
        $p = (Get-Content $saved -Raw).Trim()
        if ($p -and (Test-Path $p)) { return $p }
    }
    $cmd = Get-Command godot.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:ProgramFiles\Godot\Godot_v4.8-stable_win64.exe",
        "$env:ProgramFiles\Godot\Godot_v4.8-stable_win64_console.exe",
        "$env:LOCALAPPDATA\Programs\Godot\Godot_v4.8-stable_win64.exe",
        "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe"
    )
    foreach ($p in $candidates) { if (Test-Path $p) { return $p } }
    Add-Type -AssemblyName System.Windows.Forms
    $pick = New-Object System.Windows.Forms.OpenFileDialog
    $pick.Title = 'Localize o executavel do Godot 4.8 (Godot_v4.8-stable_win64.exe)'
    $pick.Filter = 'Executavel Godot (*.exe)|*.exe|Todos os arquivos (*.*)|*.*'
    if ($pick.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { throw 'Executavel do Godot nao selecionado.' }
    $p = $pick.FileName
    $dir = Join-Path $env:LOCALAPPDATA 'OperacaoExpediente'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Set-Content -Path $saved -Value $p -Encoding UTF8
    return $p
}
