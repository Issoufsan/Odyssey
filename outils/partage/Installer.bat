@echo off
rem Installer.bat : a lancer UNE fois par le collaborateur, dans le dossier ou il veut le jeu.
rem Il faut : Git (https://git-scm.com) et un acces au depot prive (invitation GitHub).
where git >nul 2>nul || (echo Git n'est pas installe : https://git-scm.com/download/win & pause & exit /b 1)
rem Copie la version STABLE (verifiee par les tests) dans le dossier "Odyssey_Collab".
git clone --branch stable https://github.com/Issoufsan/Odyssey.git "%~dp0Odyssey_Collab" || (echo Copie impossible : as-tu accepte l'invitation GitHub ? & pause & exit /b 1)
rem Place les deux boutons du collaborateur a la racine de sa copie.
copy /y "%~dp0Odyssey_Collab\outils\partage\Jouer.bat" "%~dp0Odyssey_Collab\Jouer.bat" >nul
copy /y "%~dp0Odyssey_Collab\outils\partage\Envoyer_rapport.bat" "%~dp0Odyssey_Collab\Envoyer_rapport.bat" >nul
copy /y "%~dp0Odyssey_Collab\outils\partage\LISEZ-MOI_TESTEUR.md" "%~dp0Odyssey_Collab\LISEZ-MOI_TESTEUR.md" >nul
copy /y "%~dp0Odyssey_Collab\outils\partage\Mettre_a_jour.bat" "%~dp0Odyssey_Collab\Mettre_a_jour.bat" >nul
echo Installe ! Ouvre le dossier Odyssey_Collab et lance Jouer.bat.
pause
