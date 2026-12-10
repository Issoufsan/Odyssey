@echo off
rem Jouer.bat (testeur) : met le jeu a jour avec la derniere version STABLE, puis le lance.
rem Ne s'arrete jamais sans explication : en cas de souci, on joue avec la version deja la.
title Odyssey - Jouer
cd /d "%~dp0"
set "BOUTON=Jouer"
echo [1/4] Verifications...
call outils\partage\windows\Verifier.bat
if errorlevel 1 goto erreur
echo [2/4] Mise a jour du jeu (derniere version stable)...
rem Range ton rapport (pour ne jamais le perdre), puis remet les autres fichiers comme a l'origine
rem (Godot en modifie parfois tout seul, et ca bloquait la mise a jour).
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" >>"%JOURNAL%" 2>&1
git diff --cached --quiet || git commit -q -m "Rapport de %NOM% (brouillon)" >>"%JOURNAL%" 2>&1
git reset -q --hard HEAD >>"%JOURNAL%" 2>&1
rem Mise a jour en attente ? (nouvelle version du jeu, aucun rapport pendant la precedente : Acces.bat, 10/12)
call outils\partage\windows\Acces.bat
if errorlevel 2 (
  echo Appuie sur une touche pour jouer a ta version actuelle...
  pause >nul
  goto apres_maj
)
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (
  if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1
  echo      Pas de mise a jour cette fois ^(Internet ? acces GitHub ?^). On joue avec la version actuelle.
) else (
  echo      A jour.
)
:apres_maj
rem Remet a jour les autres boutons et le guide (Jouer.bat lui-meme : avec Mettre_a_jour.bat).
for %%B in (Envoyer_rapport.bat Mettre_a_jour.bat) do copy /y "outils\partage\windows\%%B" "%%B" >nul 2>nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul 2>nul
rem Nouvelle version ? On montre ce qui a change, puis on attend une touche.
call outils\partage\windows\Nouveautes.bat
echo [3/4] Recherche de Godot 4.7...
set "GODOT="
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do for %%F in ("%%D\Godot_v4.7*_win64.exe") do set "GODOT=%%F"
if exist "%~dp0godot.exe" set "GODOT=%~dp0godot.exe"
if not defined GODOT (echo [ERREUR] Godot 4.7 introuvable. Installe-le : winget install GodotEngine.GodotEngine, ou mets godot.exe dans ce dossier. & echo godot introuvable>>"%JOURNAL%" & goto erreur)
echo godot : %GODOT%>>"%JOURNAL%"
echo [4/4] Preparation du jeu...
if not exist "%~dp0.godot\imported" (
  echo      PREMIERE FOIS : preparation des images et des sons, 5 a 10 minutes.
  echo      Des lignes vont defiler : c'est normal. NE FERME PAS cette fenetre.
  "%GODOT%" --headless --path "%~dp0." --editor --quit
) else (
  echo      Quelques secondes...
  "%GODOT%" --headless --path "%~dp0." --editor --quit >>"%JOURNAL%" 2>&1
)
echo Lancement d'Odyssey. Bon jeu, %NOM% !
start "" "%GODOT%" --path "%~dp0."
timeout /t 3 >nul
exit /b 0
:erreur
echo.
echo Le jeu n'a pas pu etre lance. Si tu ne comprends pas pourquoi : envoie a Issouf
echo une photo de cette fenetre ET le fichier journal_boutons.txt (dans ce dossier).
pause
exit /b 1
