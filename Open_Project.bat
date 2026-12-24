@echo off
setlocal
set "PROJECT=%~dp0"
where godot.exe >nul 2>nul
if %errorlevel%==0 (
  godot.exe --editor --path "%PROJECT%"
  exit /b
)
where godot >nul 2>nul
if %errorlevel%==0 (
  godot --editor --path "%PROJECT%"
  exit /b
)
echo Godot nao foi encontrado no PATH.
echo Baixe Godot 4.8 Standard para Windows x86_64 e abra project.godot.
pause
