@echo off
rem Installer.bat : a lancer UNE fois par le testeur, dans le dossier ou il veut le jeu.
rem Il cree le dossier "Odyssey_Stable" (la version du jeu qui a passe tous les tests).
title Odyssey - Installation
cd /d "%~dp0"
set "DOSSIER=%~dp0Odyssey_Stable"
echo [1/4] Verifications...
where git >nul 2>nul || (echo [ERREUR] Git n'est pas installe : https://git-scm.com/download/win , puis relance ce fichier. & goto erreur)
if exist "%DOSSIER%\project.godot" (echo Le jeu est deja installe ici : ouvre le dossier Odyssey_Stable et lance Jouer.bat. & pause & exit /b 0)
if exist "%DOSSIER%" (echo [ERREUR] Un dossier Odyssey_Stable existe deja ici, mais il est incomplet : supprime-le, puis relance ce fichier. & goto erreur)
echo [2/4] Connexion a GitHub (une fenetre peut te demander de te connecter)...
git ls-remote -q https://github.com/Issoufsan/Odyssey.git stable >nul 2>nul || (echo [ERREUR] Acces refuse : as-tu accepte l'invitation GitHub par e-mail, et connecte ton compte ? Verifie aussi Internet. & goto erreur)
echo [3/4] Telechargement du jeu (quelques minutes)...
git clone -c core.longpaths=true --branch stable https://github.com/Issoufsan/Odyssey.git "%DOSSIER%" || (echo [ERREUR] Telechargement interrompu : supprime le dossier Odyssey_Stable, puis relance ce fichier. & goto erreur)
cd /d "%DOSSIER%"
echo [4/4] Ton prenom...
call outils\partage\windows\Mon_nom.bat
if not defined NOM goto erreur
for %%B in (Jouer.bat Envoyer_rapport.bat Mettre_a_jour.bat Mon_rapport.bat) do copy /y "outils\partage\windows\%%B" "%%B" >nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul 2>nul
echo.
rem Previent Issouf (mail) : un petit signal sur GitHub, la branche installe-<prenom> (effacee tout de suite apres).
git push -q origin HEAD:refs/heads/installe-%NOM% >nul 2>nul
echo Installe, %NOM% ! Ouvre le dossier Odyssey_Stable, lis LISEZ-MOI_TESTEUR.md, puis lance Jouer.bat.
pause
exit /b 0
:erreur
echo.
echo Si tu ne comprends pas le probleme : envoie une photo de cette fenetre a Issouf.
pause
exit /b 1
