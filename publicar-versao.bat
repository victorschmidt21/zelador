@echo off
cd /d "%~dp0"
call "%~dp0achar-godot.bat"
if errorlevel 1 exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0publicar-versao.ps1"
pause
