@echo off
cd /d "%~dp0"
call "%~dp0achar-godot.bat"
if errorlevel 1 exit /b 1
rem Abre a versao do Switch no PC: mesma tela, mesma fisica, mesmos nomes de botoes.
rem Precisa de um controle ligado.
set ZELADOR_SWITCH=1
start "" "%GODOT%" --path . --resolution 1280x720
