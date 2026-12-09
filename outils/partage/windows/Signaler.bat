@echo off
rem Signaler.bat (testeur, ESSAI des tickets GitHub du 09/12) : ouvre le formulaire "Signaler un bug" ou "Proposer une idee"
rem sur GitHub, avec ton prenom et ta version deja remplis. Tu ecris, tu glisses ton image, tu cliques "Create".
cd /d "%~dp0"
if not exist "outils\partage\windows\Mon_nom.bat" cd /d "%~dp0..\..\.."
call outils\partage\windows\Mon_nom.bat || (pause & exit /b 1)
rem La version du jeu (VERSION.txt).
set "VJEU=?"
set "VMAJ=?"
if exist VERSION.txt for /f "usebackq tokens=1,2 delims==" %%a in ("VERSION.txt") do (
  if "%%a"=="jeu" set "VJEU=%%b"
  if "%%a"=="maj" set "VMAJ=%%b"
)
rem Bug ou idee ?
choice /c 12 /n /m "Que veux-tu envoyer ? 1 = un bug, 2 = une idee : "
set "FORMULAIRE=bug.yml"
if errorlevel 2 set "FORMULAIRE=idee.yml"
rem Ouvre le formulaire dans le navigateur, prenom et version deja remplis.
start "" "https://github.com/Issoufsan/Odyssey/issues/new?template=%FORMULAIRE%&testeur=%NOM%&version=v%VJEU%%%20(mise%%20a%%20jour%%20%VMAJ%)"
