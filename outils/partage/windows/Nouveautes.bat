@echo off
rem Nouveautes.bat : si une NOUVELLE version stable est arrivee depuis la derniere fois,
rem affiche ses nouveautes (outils\partage\NOUVEAUTES.txt) et attend une touche. Sinon : rien.
rem La derniere version vue est retenue par Git (git config odyssey.vu).
set "VU="
set "ACTUELLE="
for /f %%V in ('git config odyssey.vu 2^>nul') do set "VU=%%V"
for /f %%V in ('git rev-parse origin/stable 2^>nul') do set "ACTUELLE=%%V"
if not defined ACTUELLE exit /b 0
if "%VU%"=="%ACTUELLE%" exit /b 0
git config odyssey.vu %ACTUELLE%
if not exist "outils\partage\NOUVEAUTES.txt" exit /b 0
chcp 65001 >nul
echo.
echo ==================================================
echo        NOUVELLE VERSION D'ODYSSEY !
echo ==================================================
type "outils\partage\NOUVEAUTES.txt"
echo.
echo ==================================================
echo Appuie sur une touche pour lancer le jeu...
pause >nul
exit /b 0
