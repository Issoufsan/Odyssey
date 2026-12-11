@echo off
rem Nouveautes.bat : si une NOUVELLE version stable est arrivee depuis la derniere fois, et qu'elle apporte
rem du nouveau POUR CE TESTEUR, l'affiche et attend une touche. Sinon : rien (10/12 : plusieurs mises a jour par jour).
rem Du nouveau = le jeu ou outils\partage\NOUVEAUTES.txt a change ; ou l'equipe a repondu a son rapport ; ou le tableau a change.
rem La derniere version vue est retenue par Git (git config odyssey.vu).
set "VU="
set "ACTUELLE="
for /f %%V in ('git config odyssey.vu 2^>nul') do set "VU=%%V"
for /f %%V in ('git rev-parse origin/stable 2^>nul') do set "ACTUELLE=%%V"
if not defined ACTUELLE exit /b 0
if "%VU%"=="%ACTUELLE%" exit /b 0
git config odyssey.vu %ACTUELLE%
set "TEXTE=1"
set "RAPPORT="
set "TABLEAU="
rem Premiere fois, ou version vue inconnue : on montre tout.
if not defined VU goto afficher
git cat-file -e %VU% 2>nul || goto afficher
git diff --quiet %VU% %ACTUELLE% -- jeu assets addons project.godot outils/partage/NOUVEAUTES.txt 2>nul && set "TEXTE="
set "NOM="
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "NOM=%%N"
rem L'equipe a repondu ? Seulement si le compteur reponses:N, en haut de son fichier, a AUGMENTE, 11/12.
rem Avant, n'importe quel changement du fichier le disait, meme sans reponse : faux message du 11/12.
set "R_AVANT="
set "R_APRES="
if defined NOM for /f "tokens=3 delims=: " %%R in ('git show "%VU%:rapports/%NOM%.md" 2^>nul ^| findstr /c:"<!-- reponses:"') do set "R_AVANT=%%R"
if defined NOM for /f "tokens=3 delims=: " %%R in ('git show "%ACTUELLE%:rapports/%NOM%.md" 2^>nul ^| findstr /c:"<!-- reponses:"') do set "R_APRES=%%R"
if defined R_AVANT if defined R_APRES if %R_APRES% gtr %R_AVANT% set "RAPPORT=1"
git diff --quiet %VU% %ACTUELLE% -- TABLEAU_EQUIPE.md 2>nul || set "TABLEAU=1"
rem Rien de nouveau pour lui : la mise a jour s'est faite sans rien afficher.
if not defined TEXTE if not defined RAPPORT if not defined TABLEAU exit /b 0
:afficher
rem Une page a part (10/12) : ecran propre, les nouveautes, puis une touche pour continuer.
call outils\partage\windows\Ecran.bat petit
echo ==================================================
if defined TEXTE echo        NOUVELLE VERSION D'ODYSSEY !
if not defined TEXTE echo        DU NOUVEAU POUR TOI
echo ==================================================
if defined TEXTE if exist "outils\partage\NOUVEAUTES.txt" call outils\partage\windows\Ecran.bat afficher "outils\partage\NOUVEAUTES.txt"
if defined TEXTE echo.
if defined RAPPORT echo  *** TON RAPPORT A ETE LU : l'equipe t'a repondu, lignes avec une fleche, dans rapports\%NOM%.md
if defined TABLEAU echo  *** LE TABLEAU DE L'EQUIPE A CHANGE : ouvre EQUIPE
echo ==================================================
call outils\partage\windows\Ecran.bat suivant
exit /b 0
