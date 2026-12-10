@echo off
rem Ecran.bat : l'affichage des boutons des testeurs (couleurs, grand titre ODYSSEY), 10/12.
rem Appel : call outils\partage\windows\Ecran.bat <quoi> [texte]
rem   grand            : le grand titre et la bienvenue (premier lancement)
rem   petit            : le bandeau du haut : version du jeu, bonjour
rem   etape N texte    : une etape, ex. etape 1 "Verifications"
rem   ok texte         : tout va bien, en vert
rem   alerte texte     : a lire, en jaune ; le jeu attendra une touche avant de se lancer
rem   erreur texte     : un probleme, en rouge
rem   attendre texte   : attend une touche, avec ce message
rem   suivant          : fin d'une page (logo, nouveautes...) : attend une touche, puis ecran propre avec le bandeau
rem   afficher fichier : ecrit un texte UTF-8 ligne par ligne (type coupe parfois les lettres speciales : bug vu le 10/12)
rem Les textes a accents sont dans outils\partage\ecran\ : un .bat reste en lettres simples, plus sur.
if not defined ESC for /f %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"
chcp 65001 >nul
set "ECRAN=outils\partage\ecran"
goto %~1
:grand
cls
echo %ESC%[93m
call :afficher - "%ECRAN%\titre.txt"
echo %ESC%[0m
call :prenom
echo %ESC%[1m   Salut %PRENOM% !%ESC%[0m
call :afficher - "%ECRAN%\bienvenue.txt"
call :afficher - "%ECRAN%\barre.txt"
rem Page 1 (10/12) : le logo reste a l'ecran jusqu'a une touche, puis les etapes commencent sur un ecran propre.
call :attendre - "Appuie sur une touche pour commencer"
goto petit
:suivant
call :attendre - "Appuie sur une touche pour continuer"
goto petit
:petit
cls
call :prenom
set "JEU=?"
set "MAJ=?"
for /f "tokens=1,2 delims==" %%A in (VERSION.txt) do (
  if "%%A"=="jeu" set "JEU=%%B"
  if "%%A"=="maj" set "MAJ=%%B"
)
echo %ESC%[93m
call :afficher - "%ECRAN%\barre.txt"
echo      O  D  Y  S  S  E  Y%ESC%[0m%ESC%[90m           version %JEU%  -  mise a jour %MAJ%%ESC%[0m
echo      Salut %PRENOM% !
echo %ESC%[93m
call :afficher - "%ECRAN%\barre.txt"
echo %ESC%[0m
exit /b 0
:etape
echo %ESC%[96m  [%~2/4]%ESC%[0m %~3
exit /b 0
:ok
echo %ESC%[92m         OK%ESC%[0m  %~2
exit /b 0
:alerte
echo %ESC%[93m   /!\ %~2%ESC%[0m
set "A_LIRE=1"
exit /b 0
:erreur
echo %ESC%[91m   [ERREUR] %~2%ESC%[0m
exit /b 0
:attendre
echo.
echo %ESC%[93m   ^>^> %~2 ^<^<%ESC%[0m
pause >nul
exit /b 0
rem Un fichier texte, ligne par ligne (findstr /n numerote chaque ligne : les lignes vides sont gardees).
:afficher
for /f "tokens=1,* delims=:" %%A in ('findstr /n "^" "%~2"') do echo(%%B
exit /b 0
rem Le prenom avec une majuscule : abd devient Abd.
:prenom
set "PRENOM="
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "PRENOM=%%N"
if not defined PRENOM set "PRENOM=testeur" & exit /b 0
set "P1=%PRENOM:~0,1%"
for %%L in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do if /i "%P1%"=="%%L" set "P1=%%L"
set "PRENOM=%P1%%PRENOM:~1%"
exit /b 0
