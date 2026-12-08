@echo off
rem Installer.bat : a lancer UNE fois par le testeur, dans le dossier ou il veut le jeu.
rem Il faut : Git (https://git-scm.com) et un acces au depot prive (invitation GitHub).
where git >nul 2>nul || (echo Git n'est pas installe : https://git-scm.com/download/win & pause & exit /b 1)
rem Copie la version STABLE (verifiee par les tests) dans le dossier "Odyssey_Collab".
git clone -c core.longpaths=true --branch stable https://github.com/Issoufsan/Odyssey.git "%~dp0Odyssey_Collab" || (echo Copie impossible : as-tu accepte l'invitation GitHub ? & pause & exit /b 1)
cd /d "%~dp0Odyssey_Collab"
rem Demande ton prenom une fois (il choisit ton fichier de rapport : rapports\<ton prenom>.md).
call outils\partage\Mon_nom.bat
if not defined NOM (pause & exit /b 1)
rem Place les boutons du testeur a la racine de sa copie.
copy /y "outils\partage\Jouer.bat" "Jouer.bat" >nul
copy /y "outils\partage\Envoyer_rapport.bat" "Envoyer_rapport.bat" >nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul
copy /y "outils\partage\Mettre_a_jour.bat" "Mettre_a_jour.bat" >nul
echo Installe, %NOM% ! Ouvre le dossier Odyssey_Collab, lis LISEZ-MOI_TESTEUR.md, puis lance Jouer.bat.
pause
