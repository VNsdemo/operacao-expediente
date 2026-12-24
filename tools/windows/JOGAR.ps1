. (Join-Path $PSScriptRoot '_common.ps1')
$root = Get-OEProjectRoot
$godot = Get-OEGodotExe
$version = (& $godot --version 2>&1 | Out-String).Trim()
Write-Host "Godot: $version" -ForegroundColor Cyan
if ($version -notmatch '^4\.8') { Write-Warning 'Este projeto foi preparado para Godot 4.8. Sua versao pode ser incompativel.' }
Write-Host 'Abrindo Operacao Expediente...' -ForegroundColor Green
$argsLine = '--path "' + $root + '"'
Start-Process -FilePath $godot -ArgumentList $argsLine -WorkingDirectory $root
