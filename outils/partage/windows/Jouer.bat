@echo off
rem Jouer.bat (testeur) : met le jeu a jour avec la derniere version STABLE, puis le lance.
rem Ne s'arrete jamais sans explication : en cas de souci, on joue avec la version deja la.
rem Affichage (10/12) : grand titre au premier lancement, bandeau ensuite ; si quelque chose est a lire
rem (alerte, reparation...), le jeu attend une touche avant de se lancer. Pages separees (10/12) : logo,
rem nouveautes et mise a jour en attente ont chacune leur page, une touche pour passer a la suite.
title Odyssey - Jouer
cd /d "%~dp0"
set "BOUTON=Jouer"
set "A_LIRE="
set "E=outils\partage\windows\Ecran.bat"
set "PREMIER="
for /f %%P in ('git config odyssey.premier 2^>nul') do set "PREMIER=%%P"
if not defined PREMIER call %E% grand
if defined PREMIER call %E% petit
call %E% etape 1 "Verifications..."
call outils\partage\windows\Verifier.bat
if errorlevel 1 goto erreur
call %E% etape 2 "Mise a jour du jeu..."
rem Range ton rapport (pour ne jamais le perdre), puis remet les autres fichiers comme a l'origine
rem (Godot en modifie parfois tout seul, et ca bloquait la mise a jour).
git add "rapports/%NOM%.md" "rapports_medias/%NOM%" >>"%JOURNAL%" 2>&1
git diff --cached --quiet || git commit -q -m "Rapport de %NOM% (brouillon)" >>"%JOURNAL%" 2>&1
git reset -q --hard HEAD >>"%JOURNAL%" 2>&1
rem Mise a jour en attente ? (nouvelle version du jeu, aucun rapport pendant la precedente : Acces.bat, 10/12)
call outils\partage\windows\Acces.bat
if errorlevel 2 goto maj_en_attente
git pull -q --no-rebase --no-edit origin stable >>"%JOURNAL%" 2>&1
if errorlevel 1 goto sans_internet
call %E% ok "A jour."
rem Le bouton Jouer a change avec cette mise a jour ? Il redemarre tout seul, 11/12.
call outils\partage\windows\Relancer_si_nouveau.bat
goto apres_maj
:maj_en_attente
rem Le message de Acces.bat est une page a lire : une touche pour continuer.
call %E% suivant
goto apres_maj
:sans_internet
if exist ".git\MERGE_HEAD" git merge --abort >>"%JOURNAL%" 2>&1
call %E% alerte "Pas de mise a jour cette fois : Internet ou GitHub ne repond pas. On joue avec la version actuelle."
:apres_maj
rem Remet a jour les autres boutons et le guide (Jouer.bat lui-meme : par Verifier.bat).
for %%B in (Envoyer_rapport.bat Mettre_a_jour.bat EQUIPE.bat) do copy /y "outils\partage\windows\%%B" "%%B" >nul 2>nul
rem L'ancien bouton Mon_rapport, 11/12, remplace par EQUIPE.
if exist "Mon_rapport.bat" del /f /q "Mon_rapport.bat" >nul 2>nul
copy /y "outils\partage\LISEZ-MOI_TESTEUR.md" "LISEZ-MOI_TESTEUR.md" >nul 2>nul
rem Nouvelle version ? Ce qui a change pour toi (le jeu attendra une touche).
call outils\partage\windows\Nouveautes.bat
call %E% etape 3 "Recherche de Godot 4.7..."
set "GODOT="
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do for %%F in ("%%D\Godot_v4.7*_win64.exe") do set "GODOT=%%F"
if exist "%~dp0godot.exe" set "GODOT=%~dp0godot.exe"
if not defined GODOT goto sans_godot
call %E% ok "Godot trouve."
echo godot : %GODOT%>>"%JOURNAL%"
call %E% etape 4 "Preparation du jeu..."
if exist "%~dp0.godot\imported" goto preparation_rapide
call %E% alerte "PREMIERE FOIS : preparation des images et des sons, 5 a 10 minutes. NE FERME PAS cette fenetre."
"%GODOT%" --headless --path "%~dp0." --editor --quit >>"%JOURNAL%" 2>&1
goto pret
:preparation_rapide
"%GODOT%" --headless --path "%~dp0." --editor --quit >>"%JOURNAL%" 2>&1
:pret
call %E% ok "Pret !"
git config odyssey.premier oui
rem Quelque chose a lire au-dessus ? On attend le testeur avant de lancer le jeu.
if defined A_LIRE call %E% attendre "Tout est pret. Lis ce qui est au-dessus, puis appuie sur une touche pour lancer le jeu"
echo.
echo   Lancement d'Odyssey. Bon jeu !
start "" "%GODOT%" --path "%~dp0."
timeout /t 3 >nul
exit /b 0
:sans_godot
call %E% erreur "Godot 4.7 introuvable. Installe-le : winget install GodotEngine.GodotEngine, ou mets godot.exe dans ce dossier."
echo godot introuvable>>"%JOURNAL%"
:erreur
echo.
echo Le jeu n'a pas pu etre lance. Si tu ne comprends pas pourquoi : envoie a Issouf
echo une photo de cette fenetre ET le fichier journal_boutons.txt, dans ce dossier.
pause
exit /b 1
