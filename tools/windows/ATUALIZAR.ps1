. (Join-Path $PSScriptRoot '_common.ps1')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$gitExe = Get-OEGitExe
Push-Location $root
try {
    if (-not (Test-Path (Join-Path $root '.git'))) { throw 'Esta pasta ainda nao esta conectada ao GitHub. Execute primeiro SETUP_GITHUB_OPERACAO_EXPEDIENTE.ps1.' }
    $changes = & $gitExe status --porcelain
    if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel verificar o estado do Git.' }
    if ($changes) { Write-Host 'Existem alteracoes locais ainda nao salvas no GitHub:' -ForegroundColor Yellow; $changes; throw 'Atualizacao interrompida para nao sobrescrever seu trabalho local.' }
    & $gitExe pull --ff-only origin main
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao atualizar. Envie o diagnostico para o assistente.' }
    Write-Host 'Projeto atualizado com sucesso.' -ForegroundColor Green
} finally { Pop-Location }
