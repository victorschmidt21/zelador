@echo off
cd /d "%~dp0"
call "%~dp0achar-godot.bat"
if errorlevel 1 exit /b 1
if exist "addons\switch_exporter\templates\release" goto motor_ok
set "ZIP="
for %%Z in ("%USERPROFILE%\Downloads\switch_exporter*.zip") do set "ZIP=%%~fZ"
if not defined ZIP goto baixar
echo Achei o motor do Switch: %ZIP%
echo Extraindo...
powershell -NoProfile -Command "Expand-Archive -LiteralPath $env:ZIP -DestinationPath . -Force"
if exist "addons\switch_exporter\templates\release" goto motor_ok
echo Esse arquivo nao trouxe a pasta addons\switch_exporter. Baixe de novo.
:baixar
echo.
echo Falta o motor do Switch. Ele e baixado uma vez so.
echo Vou abrir a pagina no navegador. No fim dela, em Assets, clique no arquivo
echo que comeca com switch_exporter e termina em .zip. Deixe na pasta Downloads.
echo Depois, rode este arquivo de novo: ele extrai sozinho.
echo.
start "" "https://github.com/bavvtm/godot-platform-switch/releases/latest"
pause
exit /b 1
:motor_ok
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
rem A atualizacao dentro do jogo so aceita .pck feito para o mesmo motor.
if exist "%SAIDA%\motor.txt" del "%SAIDA%\motor.txt"
powershell -NoProfile -Command "(Get-FileHash 'addons\switch_exporter\templates\release' -Algorithm SHA256).Hash.ToLower()" > "%SAIDA%\motor.txt"
rem Copiar este args.txt zera o apontador: o console volta a abrir o .pck desta pasta.
> "%SAIDA%\args.txt" echo # usado pela atualizacao dentro do jogo
echo.
echo Pronto. Copie a pasta pronto\switch\o-zelador para a pasta switch do cartao SD.
echo Os quatro arquivos vao sempre juntos. Nao apague a pasta data do cartao.
if "%~1"=="quieto" exit /b 0
start "" "%CD%\pronto\switch"
pause
exit /b 0
:falhou
echo.
echo Nao saiu. O motivo esta em pronto\switch\geracao.txt
if "%~1"=="quieto" exit /b 1
start "" notepad "pronto\switch\geracao.txt"
pause
exit /b 1
