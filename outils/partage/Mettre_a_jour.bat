@echo off
rem Mettre_a_jour.bat (testeur) : prend la derniere version STABLE et remet a jour tes boutons
rem (Jouer.bat, Envoyer_rapport.bat, le guide). Ton rapport n'est jamais efface.
cd /d "%~dp0"
rem (Lance depuis outils\partage ? On remonte au dossier du jeu.)
if exist "..\..\project.godot" cd /d "%~dp0..\.."
rem 1) Range d'abord ton rapport (ancienne version : RAPPORTS.md, a la racine), puis prend la derniere version stable.
git config user.name >nul 2>nul || git config user.name "testeur"
git config user.email >nul 2>nul || git config user.email "testeur@testeur.odyssey"
rem Le tableau commun (TABLEAU_EQUIPE.md et .html) est en lecture seule : on efface tes changements dedans.
git checkout -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html >nul 2>nul
git add rapports rapports_medias >nul 2>nul
git diff --cached --quiet || git commit -q -m "Rapport d'un testeur (brouillon)"
git pull -q --no-rebase --no-edit origin stable || (echo Mise a jour impossible : Internet ? & pause & exit /b 1)
rem 2) Qui es-tu ? (demande une seule fois, puis retenu)
call outils\partage\Mon_nom.bat
if not defined NOM (pause & exit /b 1)
rem 3) Remet a jour les boutons et le guide (copies du dossier outils\partage).
copy /y "outils\partage\Jouer.bat" "Jouer.bat" >nul
copy /y "outils\partage\Envoyer_rapport.bat" "Envoyer_rapport.bat" >nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul
echo Tout est a jour, %NOM% ! Ton rapport : rapports\%NOM%.md. Lance Jouer.bat pour jouer.
pause
