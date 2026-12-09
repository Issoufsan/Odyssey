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
rem Messages pour CE testeur : ce qui a change depuis la version deja vue (demande d'Issouf, 09/12).
if not defined VU goto :fin_perso
git cat-file -e %VU% 2>nul || goto :fin_perso
set "NOM="
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "NOM=%%N"
if not defined NOM goto :tableau
git diff --quiet %VU% %ACTUELLE% -- "rapports/%NOM%.md" 2>nul || echo  *** TON RAPPORT A ETE LU : l'equipe t'a repondu, lignes avec une fleche, dans rapports\%NOM%.md
:tableau
git diff --quiet %VU% %ACTUELLE% -- TABLEAU_EQUIPE.md 2>nul || echo  *** LE TABLEAU DE L'EQUIPE A CHANGE : ouvre TABLEAU_EQUIPE.html
:fin_perso
echo ==================================================
echo Appuie sur une touche pour lancer le jeu...
pause >nul
exit /b 0
