@echo off
rem Mettre_a_jour.bat (testeur) : prend la derniere version STABLE et remet a jour tes boutons
rem (Jouer.bat, Envoyer_rapport.bat, le guide). Tes rapports ne sont jamais effaces.
cd /d "%~dp0"
rem (Lance depuis outils\partage ? On remonte au dossier du jeu.)
if exist "..\..\project.godot" cd /d "%~dp0..\.."
rem 1) Un Git tout neuf n'a pas de nom : on le regle (sinon rien ne peut etre enregistre).
git config user.name >nul 2>nul || git config user.name "Yanis"
git config user.email >nul 2>nul || git config user.email "yanis@testeur.odyssey"
rem 2) Range d'abord tes rapports, puis prend la derniere version stable.
git add RAPPORTS.md rapports_medias >nul 2>nul
git diff --cached --quiet || git commit -q -m "Rapport de Yanis (brouillon)"
git pull -q --no-rebase --no-edit origin stable || (echo Mise a jour impossible : Internet ? & pause & exit /b 1)
rem 3) Remet a jour les boutons et le guide (copies du dossier outils\partage).
copy /y "outils\partage\Jouer.bat" "Jouer.bat" >nul
copy /y "outils\partage\Envoyer_rapport.bat" "Envoyer_rapport.bat" >nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul
echo Tout est a jour ! Lance Jouer.bat pour jouer.
pause
