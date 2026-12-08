@echo off
rem Envoyer_rapport.bat (collaborateur) : envoie TES rapports (RAPPORTS.md + images) a l'equipe.
rem Ecris dans RAPPORTS.md, partie "RAPPORT DE YANIS", ENREGISTRE le fichier (Ctrl+S), puis lance ce fichier.
cd /d "%~dp0"
rem 1) Un Git tout neuf n'a pas de nom : sans lui, le rapport ne peut pas etre enregistre (bug du 08/12).
git config user.name >nul 2>nul || git config user.name "Yanis"
git config user.email >nul 2>nul || git config user.email "yanis@testeur.odyssey"
rem 2) Enregistre le rapport et les images.
git add RAPPORTS.md rapports_medias
git diff --cached --quiet || goto enregistrer
git log origin/stable..HEAD --oneline | findstr . >nul && goto enregistrer
echo Rien de nouveau a envoyer : as-tu bien ENREGISTRE RAPPORTS.md (Ctrl+S) apres avoir ecrit ?
pause
exit /b 1
:enregistrer
git diff --cached --quiet || git commit -q -m "Rapport de Yanis" || (echo Le rapport n'a pas pu etre enregistre. Envoie une photo de ce message a Issouf. & pause & exit /b 1)
rem 3) Fusionne avec la derniere version (si Issouf a aussi ecrit dans RAPPORTS.md, les deux textes sont gardes).
git pull -q --no-rebase --no-edit origin stable
rem 4) Envoie sur une branche a part : "rapports-yanis". Claude la fusionne au debut de chaque seance.
git push -q origin HEAD:rapports-yanis && (echo Rapport envoye, merci !) || (echo Envoi impossible : Internet ? acces au depot ?)
pause
