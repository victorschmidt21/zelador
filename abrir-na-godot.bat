@echo off
cd /d "%~dp0"
set "GODOT=..\Godot\Godot_v4.7.2-stable_win64.exe"
set "CONSOLE=..\Godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" (
  echo Nao encontrei a Godot em %GODOT%
  pause
  exit /b 1
)
start "" "%GODOT%" --path . --editor
