@echo off
rem Mettre_a_jour.bat (testeur) : prend la derniere version STABLE et remet a jour TOUS tes boutons.
rem Ton rapport n'est jamais efface.
title Odyssey - Mettre a jour
cd /d "%~dp0"
rem (Lance depuis outils\partage\windows ? On remonte au dossier du jeu.)
if exist "..\..\..\project.godot" cd /d "%~dp0..\..\.."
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
rem Mise a jour en attente ? (Acces.bat, 10/12 ; la cle envoyee par Issouf est lue dans CE fichier)
if exist "outils\partage\windows\Acces.bat" call outils\partage\windows\Acces.bat
if errorlevel 2 goto fin
echo Mise a jour...
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (
  if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1
  echo [ERREUR] Mise a jour impossible : Internet ? acces GitHub ?
  goto erreur
)
rem 2) Controles et prenom (demande une seule fois).
call outils\partage\windows\Verifier.bat
if errorlevel 1 goto erreur
rem 3) Remet a jour les boutons et le guide.
for %%B in (Jouer.bat Envoyer_rapport.bat EQUIPE.bat) do copy /y "outils\partage\windows\%%B" "%%B" >nul 2>nul
rem L'ancien bouton Mon_rapport, 11/12, remplace par EQUIPE.
if exist "Mon_rapport.bat" del /f /q "Mon_rapport.bat" >nul 2>nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul 2>nul
echo.
echo Tout est a jour, %NOM% ! Ton rapport : rapports\%NOM%.md. Lance Jouer.bat pour jouer.
rem 4) Ancien nom du dossier (Odyssey_Collab) : on le renomme Odyssey_Stable, comme les nouvelles installations.
rem Un bouton ne peut pas renommer le dossier ou il tourne : une petite fenetre le fait juste apres sa fermeture.
for %%D in ("%CD%") do set "ICI=%%~nxD" & set "PARENT=%%~dpD"
if /i not "%ICI%"=="Odyssey_Collab" goto fin
if exist "%PARENT%Odyssey_Stable" goto fin
echo.
echo Le dossier du jeu va s'appeler Odyssey_Stable (au lieu de Odyssey_Collab).
echo Ferme le jeu et les fenetres ouvertes sur ce dossier, puis appuie sur une touche.
pause
echo renommage Odyssey_Collab -^> Odyssey_Stable>>"%JOURNAL%"
start "Odyssey" /min /d "%PARENT%" cmd /c "ping -n 3 127.0.0.1 >nul & ren Odyssey_Collab Odyssey_Stable"
exit /b 0
:fin
pause
exit /b 0
:erreur
echo.
echo Si tu ne comprends pas le probleme : envoie a Issouf une photo de cette fenetre
echo ET le fichier journal_boutons.txt (dans ce dossier).
pause
exit /b 1
