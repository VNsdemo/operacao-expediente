. (Join-Path $PSScriptRoot '_common.ps1')
$root = Get-OEProjectRoot
$godot = Get-OEGodotExe
$logs = Join-Path $root 'logs'
New-Item -ItemType Directory -Force -Path $logs | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$log = Join-Path $logs "DIAGNOSTICO-$stamp.txt"
$report = New-Object System.Collections.Generic.List[string]
$report.Add("Operacao Expediente - diagnostico $stamp")
$report.Add("Projeto: $root")
$version = (& $godot --version 2>&1 | Out-String).Trim()
$report.Add("Godot: $version")
Write-Host "Godot: $version" -ForegroundColor Cyan
Write-Host 'Validando importacao e scripts (modo headless)...' -ForegroundColor Cyan
$editorOutput = @(& $godot --headless --editor --path $root --quit 2>&1 | ForEach-Object { $_.ToString() })
$editorExit = $LASTEXITCODE
$report.Add('--- EDITOR / IMPORTACAO ---')
$report.AddRange([string[]]$editorOutput)
Write-Host 'Testando inicializacao do jogo...' -ForegroundColor Cyan
$gameOutput = @(& $godot --headless --path $root --quit-after 3 2>&1 | ForEach-Object { $_.ToString() })
$gameExit = $LASTEXITCODE
$report.Add('--- EXECUCAO DO JOGO ---')
$report.AddRange([string[]]$gameOutput)
$report.Add("Exit editor: $editorExit | Exit jogo: $gameExit")
$report | Set-Content -Path $log -Encoding UTF8
$hasErrors = ($editorExit -ne 0 -or $gameExit -ne 0 -or (($report -join "`n") -match 'SCRIPT ERROR|Parse Error|ERROR:'))
if ($hasErrors) {
    Write-Host 'Foram encontrados erros. Envie este arquivo para o assistente:' -ForegroundColor Yellow
    Write-Host $log
    exit 2
}
Write-Host 'Os comandos terminaram sem erro detectado. Isso nao substitui o teste visual, mas confirma a inicializacao headless.' -ForegroundColor Green
Write-Host "Log: $log"
