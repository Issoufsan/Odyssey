@echo off
rem Jouer.bat (testeur) : met le jeu a jour avec la derniere version STABLE, puis le lance.
cd /d "%~dp0"
rem 1) Qui es-tu ? (demande une seule fois, puis retenu)
call outils\partage\Mon_nom.bat
if not defined NOM (pause & exit /b 1)
rem Le tableau commun (TABLEAU_EQUIPE.md et .html) est en lecture seule : on efface tes changements dedans.
git checkout -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html >nul 2>nul
rem 2) Range d'abord ton rapport (sinon la mise a jour pourrait le bloquer).
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" >nul 2>nul
git commit -q -m "Rapport de %NOM% (brouillon)" >nul 2>nul
rem 3) Prend la derniere version stable ; ton fichier se fusionne tout seul (ton texte et les reponses sont gardes).
git pull -q --no-rebase --no-edit origin stable || echo (Pas de mise a jour : pas d'Internet ? On joue avec la version actuelle.)
rem 3b) Remet a jour les autres boutons et le guide (Jouer.bat lui-meme : avec Mettre_a_jour.bat).
copy /y "outils\partage\Envoyer_rapport.bat" "Envoyer_rapport.bat" >nul 2>nul
copy /y "outils\partage\Mettre_a_jour.bat" "Mettre_a_jour.bat" >nul 2>nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul 2>nul
rem 4) Cherche Godot 4.7 (installe avec : winget install GodotEngine.GodotEngine).
set "GODOT="
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do for %%F in ("%%D\Godot_v4.7*_win64.exe") do set "GODOT=%%F"
if exist "%~dp0godot.exe" set "GODOT=%~dp0godot.exe"
if not defined GODOT (echo Godot 4.7 introuvable. Installe-le : winget install GodotEngine.GodotEngine, ou mets godot.exe dans ce dossier. & pause & exit /b 1)
rem 5) Refait la liste des scripts de Godot (sinon une nouvelle version peut refuser de demarrer).
if not exist "%~dp0.godot\imported" echo PREMIERE FOIS : preparation des images et des sons (5 a 10 minutes). NE FERME PAS cette fenetre.
if exist "%~dp0.godot\imported" echo Preparation du jeu (quelques secondes)...
"%GODOT%" --headless --path "%~dp0." --editor --quit >nul 2>nul
rem 6) Lance le jeu.
start "" "%GODOT%" --path "%~dp0."
