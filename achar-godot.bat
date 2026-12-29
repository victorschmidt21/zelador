@echo off
rem Usado pelos outros .bat: descobre onde esta a Godot e guarda em GODOT e CONSOLE.
set "PASTA="
if exist "%~dp0..\Godot\Godot_v4.7.2-stable_win64_console.exe" set "PASTA=%~dp0..\Godot"
if not defined PASTA if exist "%USERPROFILE%\projetos\Godot\Godot_v4.7.2-stable_win64_console.exe" set "PASTA=%USERPROFILE%\projetos\Godot"
if not defined PASTA goto faltou
set "GODOT=%PASTA%\Godot_v4.7.2-stable_win64.exe"
set "CONSOLE=%PASTA%\Godot_v4.7.2-stable_win64_console.exe"
exit /b 0
:faltou
echo Nao encontrei a Godot 4.7.2. Ela deve estar em:
echo   %USERPROFILE%\projetos\Godot
echo Se voce abriu este arquivo de dentro de um .zip, extraia tudo antes.
pause
exit /b 1
