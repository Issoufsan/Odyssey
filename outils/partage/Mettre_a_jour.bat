@echo off
rem Mettre_a_jour.bat (testeur) : prend la derniere version STABLE et remet a jour TOUS tes boutons.
rem Ton rapport n'est jamais efface.
title Odyssey - Mettre a jour
cd /d "%~dp0"
rem (Lance depuis outils\partage ? On remonte au dossier du jeu.)
if exist "..\..\project.godot" cd /d "%~dp0..\.."
set "BOUTON=Mettre_a_jour"
set "JOURNAL=%CD%\journal_boutons.txt"
where git >nul 2>nul || (echo [ERREUR] Git n'est pas installe : https://git-scm.com/download/win & goto erreur)
rem 1) Range ton rapport (anciennes et nouvelles versions), puis remet le reste comme a l'origine.
git config user.name >nul 2>nul || git config user.name "testeur"
git config user.email >nul 2>nul || git config user.email "testeur@testeur.odyssey"
if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1
if exist ".git\index.lock" del /f /q ".git\index.lock" >>"%JOURNAL%" 2>&1
git add rapports rapports_medias >>"%JOURNAL%" 2>&1
git diff --cached --quiet || git commit -q -m "Rapport d'un testeur (brouillon)" >>"%JOURNAL%" 2>&1
git reset -q --hard HEAD >>"%JOURNAL%" 2>&1
echo Mise a jour...
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (
  if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1
  echo [ERREUR] Mise a jour impossible : Internet ? acces GitHub ?
  goto erreur
)
rem 2) Controles et prenom (demande une seule fois).
call outils\partage\Verifier.bat
if errorlevel 1 goto erreur
rem 3) Remet a jour les boutons et le guide.
for %%B in (Jouer.bat Envoyer_rapport.bat LISEZ-MOI_TESTEUR.md) do copy /y "outils\partage\%%B" "%%B" >nul 2>nul
echo.
echo Tout est a jour, %NOM% ! Ton rapport : rapports\%NOM%.md. Lance Jouer.bat pour jouer.
pause
exit /b 0
:erreur
echo.
echo Si tu ne comprends pas le probleme : envoie a Issouf une photo de cette fenetre
echo ET le fichier journal_boutons.txt (dans ce dossier).
pause
exit /b 1
