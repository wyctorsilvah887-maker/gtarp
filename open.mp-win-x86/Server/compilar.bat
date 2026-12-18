@echo off
REM Compila o gamemode gtarp e gera gamemodes\gtarp.amx
REM De dois cliques neste arquivo. Se aparecer "error", copie o texto e mande pro Claude.

cd /d "%~dp0gamemodes"
..\qawno\pawncc.exe gtarp.pwn -i..\qawno\include -d3 -ogtarp.amx

echo.
echo ------------------------------------------------------------
echo Se nao apareceu nenhuma linha com "error", deu certo!
echo Agora feche o servidor (se estiver aberto) e abra omp-server.exe
echo ------------------------------------------------------------
pause
