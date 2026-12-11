@echo off
rem EQUIPE.bat (testeur) : ouvre le site de l'equipe, TABLEAU_EQUIPE.html, dans Chrome s'il est installe, sinon Edge.
rem Son onglet Mes rapports ecrit dans rapports\<ton prenom>.md et rapports_medias\<ton prenom>\ ; ensuite lance Envoyer_rapport.bat.
cd /d "%~dp0"
rem Le site, dans le dossier du jeu.
set "PAGE=%~dp0TABLEAU_EQUIPE.html"
if not exist "%PAGE%" goto pas_de_page
rem Chrome installe pour tout le PC, ou pour ce compte seulement ?
set "CHROME="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined CHROME if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined CHROME if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"
rem Chrome trouve : on l'utilise. Sinon Edge, present sur tous les PC Windows.
if defined CHROME start "" "%CHROME%" "%PAGE%"
if not defined CHROME start "" msedge "%PAGE%"
exit /b 0
:pas_de_page
echo Le site de l'equipe est introuvable. Lance d'abord Mettre_a_jour.bat, puis recommence.
pause
exit /b 1
