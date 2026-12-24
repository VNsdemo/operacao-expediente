@echo off
setlocal EnableExtensions
chcp 65001 >nul
set "PROJECT=%~dp0"
set "LOGDIR=%PROJECT%logs"
set "FINALLOG=%LOGDIR%\DIAGNOSTICO_GODOT.txt"
set "GODOT="

if not exist "%LOGDIR%" mkdir "%LOGDIR%"

echo ============================================================
echo OPERACAO EXPEDIENTE - DIAGNOSTICO AUTOMATICO
echo ============================================================
echo.
echo Procurando o Godot aberto neste computador...

for /f "usebackq delims=" %%G in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "(Get-Process -Name 'Godot*' -ErrorAction SilentlyContinue ^| Select-Object -First 1 -ExpandProperty Path)" 2^>nul`) do set "GODOT=%%G"

if not defined GODOT (
  for /f "delims=" %%G in ('where godot.exe 2^>nul') do if not defined GODOT set "GODOT=%%G"
)
if not defined GODOT (
  for /f "delims=" %%G in ('where godot 2^>nul') do if not defined GODOT set "GODOT=%%G"
)

if not defined GODOT (
  echo Nao encontrei o executavel do Godot.
  echo Abra o Godot 4.8, deixe o projeto Operacao Expediente aberto e execute este arquivo novamente.
  echo.
  pause
  exit /b 2
)

echo Godot encontrado:
echo "%GODOT%"
echo.
echo O diagnostico vai importar o projeto e tentar iniciar a cena em modo de teste.
echo Nenhum script do projeto sera editado. Pode levar alguns segundos.
echo.

> "%FINALLOG%" echo DIAGNOSTICO OPERACAO EXPEDIENTE
>> "%FINALLOG%" echo Data: %DATE% %TIME%
>> "%FINALLOG%" echo Executavel: %GODOT%
>> "%FINALLOG%" echo Pasta do projeto: %PROJECT%
>> "%FINALLOG%" echo.

 echo [ETAPA 1] Importacao e verificacao do projeto... 
"%GODOT%" --headless --editor --path "%PROJECT%" --quit >> "%FINALLOG%" 2>&1
set "IMPORT_CODE=%ERRORLEVEL%"
>> "%FINALLOG%" echo.
>> "%FINALLOG%" echo Codigo de saida da importacao: %IMPORT_CODE%
>> "%FINALLOG%" echo.

 echo [ETAPA 2] Tentativa de iniciar a cena principal em modo headless... 
"%GODOT%" --headless --path "%PROJECT%" --quit-after 5 >> "%FINALLOG%" 2>&1
set "RUN_CODE=%ERRORLEVEL%"
>> "%FINALLOG%" echo.
>> "%FINALLOG%" echo Codigo de saida da inicializacao: %RUN_CODE%

 echo.
echo ============================================================
echo DIAGNOSTICO CONCLUIDO
echo ============================================================
echo Arquivo criado:
echo %FINALLOG%
echo.
echo Envie esse arquivo na conversa para que o erro possa ser analisado.
echo Nao precisa copiar ou editar o conteudo.
start "" notepad.exe "%FINALLOG%"
echo.
pause
exit /b 0
