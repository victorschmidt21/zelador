@echo off
cd /d "%~dp0"
call "%~dp0achar-godot.bat"
if errorlevel 1 exit /b 1
rem Registra arquivos novos ou alterados. Leva alguns segundos.
echo Preparando o projeto...
"%CONSOLE%" --headless --path . --import >nul 2>&1
"%CONSOLE%" --headless --fixed-fps 120 --path . res://testes/testes.tscn
pause
