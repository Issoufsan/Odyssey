@echo off
rem Verifier.bat : controles faits AVANT chaque bouton du testeur (appele par Jouer, Envoyer_rapport, Mettre_a_jour).
rem Il repare tout seul les problemes connus. S'il ne peut pas continuer : il explique et renvoie le code 1.
rem Tout est note dans journal_boutons.txt (a envoyer a Issouf si un bouton ne marche pas).
set "JOURNAL=%CD%\journal_boutons.txt"
echo.>>"%JOURNAL%"
echo ===== %DATE% %TIME% : %BOUTON% =====>>"%JOURNAL%"
rem 1) Git est-il installe ?
where git >nul 2>nul || (echo [ERREUR] Git n'est pas installe : https://git-scm.com/download/win & echo git absent>>"%JOURNAL%" & exit /b 1)
rem 2) Sommes-nous bien dans le dossier du jeu ?
if not exist "project.godot" (echo [ERREUR] Ce bouton doit etre dans le dossier du jeu, a cote de project.godot. & echo pas dans le dossier du jeu : %CD%>>"%JOURNAL%" & exit /b 1)
rem 3) Git refuse parfois un dossier cree par un autre compte Windows ("dubious ownership") : on l'autorise.
git rev-parse --git-dir >nul 2>nul || git config --global --add safe.directory "%CD:\=/%" >>"%JOURNAL%" 2>&1
git rev-parse --git-dir >nul 2>nul || (echo [ERREUR] Ce dossier n'est pas une copie Git du jeu : relance Installer.bat. & echo pas un depot git>>"%JOURNAL%" & exit /b 1)
rem 3b) Boutons qui se mettent a jour eux-memes (10/12) : si Jouer.bat ou Envoyer_rapport.bat de ce dossier
rem     est plus ancien que celui de outils\partage\windows, on le remplace, puis on le relance dans une nouvelle fenetre.
set "MON_BOUTON="
if /i "%BOUTON%"=="Jouer" set "MON_BOUTON=Jouer.bat"
if /i "%BOUTON%"=="Envoyer_rapport" set "MON_BOUTON=Envoyer_rapport.bat"
if not defined MON_BOUTON goto bouton_ok
if not exist "outils\partage\windows\%MON_BOUTON%" goto bouton_ok
fc /b "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul && goto bouton_ok
copy /y "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul
rem (Copie ratee : on continue avec l'ancien bouton, jamais de relance en boucle.)
fc /b "outils\partage\windows\%MON_BOUTON%" "%MON_BOUTON%" >nul 2>nul || goto bouton_ok
echo bouton %MON_BOUTON% mis a jour : relance>>"%JOURNAL%"
echo Ce bouton vient d'etre mis a jour : il se relance dans une nouvelle fenetre.
start "Odyssey" "%CD%\%MON_BOUTON%"
exit
:bouton_ok
rem 4) Une operation coupee en plein milieu (fenetre fermee, PC eteint) bloque Git : on l'annule.
if exist ".git\MERGE_HEAD" (echo Reparation : fusion interrompue annulee. & set "A_LIRE=1" & git merge --abort >>"%JOURNAL%" 2>&1)
if exist ".git\rebase-merge" (echo Reparation : operation interrompue annulee. & set "A_LIRE=1" & git rebase --abort >>"%JOURNAL%" 2>&1)
if exist ".git\rebase-apply" (echo Reparation : operation interrompue annulee. & set "A_LIRE=1" & git rebase --abort >>"%JOURNAL%" 2>&1)
if exist ".git\index.lock" (echo Reparation : verrou de Git oublie supprime. & set "A_LIRE=1" & del /f /q ".git\index.lock" >>"%JOURNAL%" 2>&1)
rem 5) Qui es-tu ? (demande une seule fois, puis retenu)
call outils\partage\windows\Mon_nom.bat
if not defined NOM (echo prenom non reconnu>>"%JOURNAL%" & exit /b 1)
echo testeur : %NOM%>>"%JOURNAL%"
rem 6) Le tableau commun est en lecture seule : on efface les changements faits dedans.
git checkout -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html >nul 2>nul
rem 7) Sur ton PC : seulement TON rapport, TES images et TES archives (ceux des autres restent sur GitHub ;
rem    et pas les fichiers de travail de l'equipe : feuille de route, decisions, bible, docs, outils, 09/12) ;
rem    le tableau commun TABLEAU_EQUIPE.html montre toujours les points de tout le monde).
set "FILTRE=%TEMP%\odyssey_filtre_%NOM%.txt"
> "%FILTRE%" echo /*
>>"%FILTRE%" echo !/rapports/*
>>"%FILTRE%" echo /rapports/%NOM%.md
>>"%FILTRE%" echo !/rapports_medias/*/
>>"%FILTRE%" echo /rapports_medias/%NOM%/
>>"%FILTRE%" echo !/archives/rapports/*
>>"%FILTRE%" echo /archives/rapports/%NOM%.md
>>"%FILTRE%" echo !/archives/*
>>"%FILTRE%" echo /archives/rapports/
>>"%FILTRE%" echo !/archives/rapports/*
>>"%FILTRE%" echo /archives/rapports/%NOM%.md
>>"%FILTRE%" echo !/A_VALIDER.md
>>"%FILTRE%" echo !/CLAUDE.md
>>"%FILTRE%" echo !/GEMINI.md
>>"%FILTRE%" echo !/FEUILLE_DE_ROUTE.md
>>"%FILTRE%" echo !/docs/
>>"%FILTRE%" echo !/bible/
>>"%FILTRE%" echo !/rapports_gemini/
>>"%FILTRE%" echo !/.claude/
>>"%FILTRE%" echo !/.agents/
>>"%FILTRE%" echo !/outils/*
>>"%FILTRE%" echo /outils/partage/
>>"%FILTRE%" echo /outils/choix_personnages/
fc /b "%FILTRE%" ".git\info\sparse-checkout" >nul 2>nul && goto filtre_ok
if not exist ".git\info" mkdir ".git\info"
copy /y "%FILTRE%" ".git\info\sparse-checkout" >nul
git config core.sparseCheckout true
git config core.sparseCheckoutCone false
git sparse-checkout reapply >>"%JOURNAL%" 2>&1 || git read-tree -mu HEAD >>"%JOURNAL%" 2>&1
echo filtre : seulement les fichiers de %NOM%>>"%JOURNAL%"
:filtre_ok
exit /b 0
