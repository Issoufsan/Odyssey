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
echo [3/5] Enregistrement de ton rapport...
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" >>"%JOURNAL%" 2>&1
rem Deja envoye ? On compare avec ce qui est deja sur GitHub (ta branche, sinon la version stable).
set "BASE=origin/stable"
git rev-parse -q --verify origin/rapports-%NOM% >nul 2>nul && set "BASE=origin/rapports-%NOM%"
git diff --cached --quiet && (git log %BASE%..HEAD --oneline 2>nul | findstr . >nul || goto rien)
git diff --cached --quiet || git commit -q -m "Rapport de %NOM%" >>"%JOURNAL%" 2>&1
if errorlevel 1 (echo [ERREUR] Le rapport n'a pas pu etre enregistre. & goto erreur)
rem Remet les autres fichiers comme a l'origine (ton rapport est deja enregistre, il ne risque rien).
git reset -q --hard HEAD >>"%JOURNAL%" 2>&1
echo [4/5] Connexion a GitHub...
git ls-remote -q origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (echo [ERREUR] GitHub ne repond pas : verifie Internet, et que tu es connecte a ton compte GitHub. Ton rapport est garde : relance ce bouton plus tard. & goto erreur)
rem Prend les reponses de l'equipe (dans ton fichier, les deux textes sont gardes).
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 (if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1)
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
