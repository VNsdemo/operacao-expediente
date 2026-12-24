@echo off
setlocal
set "PROJECT=%~dp0"
where godot.exe >nul 2>nul
if %errorlevel%==0 (
  godot.exe --path "%PROJECT%"
  exit /b
)
where godot >nul 2>nul
if %errorlevel%==0 (
  godot --path "%PROJECT%"
  exit /b
)
echo Godot nao foi encontrado no PATH.
echo Abra project.godot com Godot 4.8 ou use Open_Project.bat.
pause
