@echo off
rem Envoyer_rapport.bat (collaborateur) : envoie TES rapports (RAPPORTS.md + images) a l'equipe.
rem Ecris dans RAPPORTS.md, partie "RAPPORT DE YANIS", puis lance ce fichier.
cd /d "%~dp0"
git add RAPPORTS.md rapports_medias
git commit -q -m "Rapport du collaborateur (%USERNAME%)"
rem Fusionne avec la derniere version (si l'utilisateur a aussi ecrit dans RAPPORTS.md, les deux textes sont gardes).
git pull -q --no-rebase --no-edit origin stable
rem Envoie sur une branche a part : "rapports-yanis". Claude la fusionne au debut de chaque seance.
git push -q origin HEAD:rapports-yanis && (echo Rapport envoye, merci !) || (echo Envoi impossible : Internet ? acces au depot ?)
pause
