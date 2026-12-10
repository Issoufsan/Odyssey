@echo off
rem Envoyer_rapport.bat (testeur) : envoie TON rapport (rapports\<ton prenom>.md + tes images) a l'equipe.
rem Ecris dans ton fichier, ENREGISTRE-le (Ctrl+S), puis lance ce bouton. Il n'envoie rien d'autre.
title Odyssey - Envoyer mon rapport
cd /d "%~dp0"
set "BOUTON=Envoyer_rapport"
echo [1/5] Verifications...
call outils\partage\windows\Verifier.bat
if errorlevel 1 goto erreur
echo [2/5] Verification de tes images...
rem GitHub refuse les fichiers de plus de 100 Mo : on bloque a 90 Mo, avec une explication.
set "TROP_GROS="
for %%F in ("rapports_medias\%NOM%\*") do if %%~zF gtr 90000000 (echo      [TROP GROS] %%~nxF : plus de 90 Mo. Fais une video plus courte, ou une capture. & set "TROP_GROS=1")
if defined TROP_GROS goto erreur
rem Dossier des journaux generes par Godot sous Windows.
set "DOSSIER_LOGS=%APPDATA%\Godot\app_userdata\Odyssey\logs"
rem Dossier de destination dans les medias du testeur.
set "DOSSIER_JOURNAUX=rapports_medias\%NOM%\journaux"
rem Compteur des journaux d'erreurs joints lors de cet envoi.
set "NB_JOURNAUX=0"
rem Parcourt les fichiers .log si le dossier de Godot existe.
if exist "%DOSSIER_LOGS%\" (
  rem Verifie et copie chaque journal contenant ERROR ou crash.
  for %%F in ("%DOSSIER_LOGS%\*.log") do call :joindre_journal "%%~fF" "%%~nxF"
)
rem Affiche et note dans journal_boutons seulement si au moins un journal a ete joint.
if %NB_JOURNAUX% gtr 0 (
  rem Informe le testeur du nombre de journaux joints.
  echo Journaux d erreurs du jeu joints : %NB_JOURNAUX%
  rem Note le nombre de journaux joints dans journal_boutons.txt.
  >>"%JOURNAL%" echo journaux joints : %NB_JOURNAUX%
)
rem Le temps de jeu (compte par le jeu, seulement quand tu joues vraiment) : joint au rapport, pour le tableau.
if exist "%APPDATA%\Godot\app_userdata\Odyssey\temps_jeu.json" if not exist "rapports_medias\%NOM%\" mkdir "rapports_medias\%NOM%" >nul 2>nul
if exist "%APPDATA%\Godot\app_userdata\Odyssey\temps_jeu.json" copy /y "%APPDATA%\Godot\app_userdata\Odyssey\temps_jeu.json" "rapports_medias\%NOM%\temps_jeu.json" >nul 2>nul
echo [3/5] Enregistrement de ton rapport...
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" >>"%JOURNAL%" 2>&1
rem Deja envoye ? On compare avec ce qui est deja sur GitHub (ta branche, sinon la version stable).
set "BASE=origin/stable"
git rev-parse -q --verify origin/rapports-%NOM% >nul 2>nul && set "BASE=origin/rapports-%NOM%"
git diff --cached --quiet && (git log %BASE%..HEAD --oneline 2>nul | findstr . >nul || goto rien)
rem La version du jeu (VERSION.txt), notee dans l'envoi : on sait ainsi sur quelle version le testeur a joue.
set "VJEU=?"
set "VMAJ=?"
if exist VERSION.txt for /f "usebackq tokens=1,2 delims==" %%a in ("VERSION.txt") do (
  if "%%a"=="jeu" set "VJEU=%%b"
  if "%%a"=="maj" set "VMAJ=%%b"
)
git diff --cached --quiet || git commit -q -m "Rapport de %NOM% (v%VJEU%, mise a jour %VMAJ%)" >>"%JOURNAL%" 2>&1
if errorlevel 1 (echo [ERREUR] Le rapport n'a pas pu etre enregistre. & goto erreur)
rem Remet les autres fichiers comme a l'origine (ton rapport est deja enregistre, il ne risque rien).
git reset -q --hard HEAD >>"%JOURNAL%" 2>&1
echo [4/5] Connexion a GitHub...
git ls-remote -q origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (echo [ERREUR] GitHub ne repond pas : verifie Internet, et que tu es connecte a ton compte GitHub. Ton rapport est garde : relance ce bouton plus tard. & goto erreur)
rem Prend les reponses de l'equipe (dans ton fichier, les deux textes sont gardes).
rem (Sauf si la mise a jour est en attente : Acces.bat. Le rapport part quand meme.)
call outils\partage\windows\Acces.bat
if errorlevel 2 goto envoi
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1)
:envoi
echo [5/5] Envoi...
git push -q origin HEAD:rapports-%NOM% >>"%JOURNAL%" 2>&1
if errorlevel 1 (
  rem Le plus souvent : quelqu'un a envoye juste avant, ou la copie de GitHub a change. On reessaie une fois.
  git fetch -q origin >>"%JOURNAL%" 2>&1
  git merge -q --no-edit origin/rapports-%NOM% >>"%JOURNAL%" 2>&1 || git merge --abort >>"%JOURNAL%" 2>&1
  git push -q origin HEAD:rapports-%NOM% >>"%JOURNAL%" 2>&1
)
if errorlevel 1 (echo [ERREUR] Envoi refuse : as-tu accepte l'invitation GitHub ? Ton rapport est garde : relance ce bouton plus tard. & goto erreur)
echo.
echo Rapport envoye, merci %NOM% ! Tu verras les reponses dans ton fichier et dans TABLEAU_EQUIPE.html.
echo envoi reussi>>"%JOURNAL%"
pause
exit /b 0
:rien
echo.
echo Rien de nouveau a envoyer : as-tu bien ENREGISTRE rapports\%NOM%.md (Ctrl+S) apres avoir ecrit ?
pause
exit /b 1
:erreur
echo.
echo Si tu ne comprends pas le probleme : envoie a Issouf une photo de cette fenetre
echo ET le fichier journal_boutons.txt (dans ce dossier).
pause
exit /b 1

rem Sous-programme (appele plus haut) : joint un journal du jeu s'il contient une erreur.
:joindre_journal
rem Ignore le fichier s'il ne contient ni ERROR ni crash (insensible a la casse).
findstr /i /l "ERROR crash" "%~1" >nul 2>nul
rem Sort sans erreur si aucun mot-cle d'erreur n'est trouve.
if errorlevel 1 exit /b 0
rem Cree le dossier cible uniquement lorsqu'un journal d'erreur est a copier.
if not exist "%DOSSIER_JOURNAUX%\" mkdir "%DOSSIER_JOURNAUX%" >>"%JOURNAL%" 2>&1
rem Copie godot.log en derniere_partie.log en ecrasant l'ancien, et garde les autres s'ils n'existent pas encore.
if /i "%~2"=="godot.log" (
  rem Ecrase derniere_partie.log avec la derniere session Godot.
  copy /y "%~1" "%DOSSIER_JOURNAUX%\derniere_partie.log" >nul 2>nul && set /a NB_JOURNAUX+=1
) else (
  rem Copie le journal archive seulement s'il n'est pas deja present.
  if not exist "%DOSSIER_JOURNAUX%\%~2" copy "%~1" "%DOSSIER_JOURNAUX%\%~2" >nul 2>nul && set /a NB_JOURNAUX+=1
)
rem Termine le sous-programme sans erreur.
exit /b 0
