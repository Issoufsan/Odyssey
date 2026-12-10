@echo off
rem RELAIS (09/12) : les boutons Windows sont maintenant dans outils\partage\windows\.
rem Les anciens boutons deja installes (Jouer.bat de Yanis) appellent encore ce fichier :
rem il met a jour leurs boutons Envoyer_rapport.bat et Mettre_a_jour.bat, puis fait les vraies verifications.
copy /y "outils\partage\windows\Envoyer_rapport.bat" "Envoyer_rapport.bat" >nul 2>nul
copy /y "outils\partage\windows\Mettre_a_jour.bat" "Mettre_a_jour.bat" >nul 2>nul
if exist "outils\partage\windows\Nouveautes.bat" call outils\partage\windows\Nouveautes.bat
rem (Ces anciens boutons ne savent pas attendre : on attend ici une touche si quelque chose est a lire.)
if defined A_LIRE pause
call outils\partage\windows\Verifier.bat
exit /b %ERRORLEVEL%
