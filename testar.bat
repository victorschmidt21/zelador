@echo off
cd /d "%~dp0"
set "GODOT=..\Godot\Godot_v4.7.2-stable_win64.exe"
set "CONSOLE=..\Godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" (
  echo Nao encontrei a Godot em %GODOT%
  pause
  exit /b 1
)
rem Registra arquivos novos ou alterados. Leva alguns segundos.
echo Preparando o projeto...
"%CONSOLE%" --headless --path . --import >nul 2>&1
"%CONSOLE%" --headless --fixed-fps 120 --path . res://testes/testes.tscn
pause
