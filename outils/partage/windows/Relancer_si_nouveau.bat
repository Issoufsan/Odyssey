@echo off
rem Relancer_si_nouveau.bat : si le bouton en cours, MON_BOUTON, est plus ancien que celui de outils\partage\windows,
rem on le remplace, on le dit, puis on le relance dans une nouvelle fenetre.
rem Appele par Verifier.bat AVANT la mise a jour, et par Jouer.bat juste APRES, 11/12 : sinon un bouton change
rem par la mise a jour n'agissait qu'au 2e lancement, par exemple EQUIPE.bat qui n'arrivait qu'au 2e Jouer.
if not defined MON_BOUTON exit /b 0
if not exist "outils\partage\windows\%MON_BOUTON%" exit /b 0
fc /b "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul && exit /b 0
copy /y "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul
rem Copie ratee : on continue avec l'ancien bouton, jamais de relance en boucle.
fc /b "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul || exit /b 0
echo bouton %MON_BOUTON% mis a jour : relance>>"%JOURNAL%"
echo.
echo Mise a jour terminee : le jeu redemarre tout seul dans une nouvelle fenetre.
start "Odyssey" "%CD%\%MON_BOUTON%"
exit
