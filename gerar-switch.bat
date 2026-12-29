@echo off
cd /d "%~dp0"
set "CONSOLE=..\Godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%CONSOLE%" (
  echo Nao encontrei a Godot em %CONSOLE%
  pause
  exit /b 1
)
if not exist "addons\switch_exporter\templates\release" (
  echo Falta o motor do Switch. Ele e baixado uma vez so:
  echo.
  echo  1. Vou abrir a pagina no navegador. Baixe o arquivo switch_exporter-godot_4.7.2-stable.zip
  echo     ou de nome parecido, da versao mais nova.
  echo  2. Extraia aqui: %CD%
  echo     Deve aparecer a pasta addons\switch_exporter
  echo  3. Rode este arquivo de novo.
  echo.
  start "" "https://github.com/bavvtm/godot-platform-switch/releases/latest"
  pause
  exit /b 1
)
set "SAIDA=pronto\switch\o-zelador"
if not exist "%SAIDA%" mkdir "%SAIDA%"
if exist "%SAIDA%\o-zelador.nro" del "%SAIDA%\o-zelador.nro"
if exist "%SAIDA%\o-zelador.pck" del "%SAIDA%\o-zelador.pck"
rem Duas vezes: na primeira a Godot descobre o complemento, na segunda usa.
echo Preparando o projeto...
"%CONSOLE%" --headless --path . --import >nul 2>&1
"%CONSOLE%" --headless --path . --import >nul 2>&1
echo Gerando o jogo para o Switch...
"%CONSOLE%" --headless --path . --export-release "Nintendo Switch" "%SAIDA%\o-zelador.nro" > pronto\switch\geracao.txt 2>&1
if not exist "%SAIDA%\o-zelador.nro" goto falhou
if not exist "%SAIDA%\o-zelador.pck" goto falhou
echo.
echo Pronto. Copie a pasta pronto\switch\o-zelador para a pasta switch do cartao SD.
echo Os dois arquivos vao sempre juntos.
start "" "%CD%\pronto\switch"
pause
exit /b 0
:falhou
echo.
echo Nao saiu. O motivo esta em pronto\switch\geracao.txt
start "" notepad "pronto\switch\geracao.txt"
pause
exit /b 1
