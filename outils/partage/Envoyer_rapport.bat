@echo off
rem Envoyer_rapport.bat (testeur) : envoie TON rapport (rapports\<ton prenom>.md + tes images) a l'equipe.
rem Ecris dans ton fichier rapports\<ton prenom>.md, ENREGISTRE-le (Ctrl+S), puis lance ce fichier.
cd /d "%~dp0"
rem 1) Qui es-tu ? (demande une seule fois, puis retenu)
call outils\partage\Mon_nom.bat
if not defined NOM (pause & exit /b 1)
rem Le tableau commun (TABLEAU_EQUIPE.md et .html) est en lecture seule : on efface tes changements dedans.
git checkout -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html >nul 2>nul
rem 2) Enregistre ton rapport et tes images (et rien d'autre).
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" 2>nul
git diff --cached --quiet || goto enregistrer
git log origin/stable..HEAD --oneline | findstr . >nul && goto enregistrer
echo Rien de nouveau a envoyer : as-tu bien ENREGISTRE rapports\%NOM%.md (Ctrl+S) apres avoir ecrit ?
pause
exit /b 1
:enregistrer
git diff --cached --quiet || git commit -q -m "Rapport de %NOM%" || (echo Le rapport n'a pas pu etre enregistre. Envoie une photo de ce message a Issouf. & pause & exit /b 1)
rem 3) Fusionne avec la derniere version (si l'equipe a repondu dans ton fichier, les deux textes sont gardes).
git pull -q --no-rebase --no-edit origin stable
rem 4) Envoie sur ta branche a toi : "rapports-<ton prenom>". Claude la fusionne au debut de chaque seance.
git push -q origin HEAD:rapports-%NOM% && (echo Rapport envoye, merci %NOM% !) || (echo Envoi impossible : Internet ? acces au depot ?)
pause
