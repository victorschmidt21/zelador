@echo off
cd /d "%~dp0"
set "GODOT=..\Godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Nao encontrei a Godot em %GODOT%
  pause
  exit /b 1
)
rem Abre a versao do Switch no PC: mesma tela, mesma fisica, mesmos nomes de botoes.
rem Precisa de um controle ligado.
set ZELADOR_SWITCH=1
start "" "%GODOT%" --path . --resolution 1280x720
