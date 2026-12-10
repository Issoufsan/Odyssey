@echo off
rem Mon_nom.bat : trouve le prenom du testeur et le met dans NOM (en minuscules).
rem Les prenoms possibles = les fichiers du dossier rapports\ (un testeur ajoute par Issouf a son fichier).
rem Le prenom est demande UNE fois, puis retenu par Git (git config odyssey.nom).
set "NOM="
set "ESSAIS=0"
set "LISTE="
rem (Le compte cache temoin n'est pas affiche dans la liste.)
rem (Prenoms lus dans Git, pas sur le disque : chaque testeur n'a que SON fichier sur son PC.)
for /f "delims=" %%F in ('git ls-tree --name-only HEAD rapports/ 2^>nul') do if /i not "%%~nF"=="temoin" call set "LISTE=%%LISTE%% %%~nF"
rem 1) Deja retenu ?
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "NOM=%%N"
rem 2) Sinon, les anciens testeurs : Git connait deja leur prenom (ex. Yanis).
if not defined NOM for /f "delims=" %%N in ('git config user.name 2^>nul') do git cat-file -e "HEAD:rapports/%%N.md" 2>nul && set "NOM=%%N"
if defined NOM git cat-file -e "HEAD:rapports/%NOM%.md" 2>nul || set "NOM="
:demander
rem 3) Sinon, on le demande (5 essais maximum, pour ne jamais tourner en rond).
set /a ESSAIS+=1
if %ESSAIS% gtr 5 (echo [ERREUR] Prenom non reconnu. Si tu es un nouveau testeur, demande a Issouf de t'ajouter. & set "NOM=" & exit /b 1)
if not defined NOM set /p "NOM=Ton prenom : "
if not defined NOM goto demander
rem Met le prenom en minuscules (Denis -> denis), pour le nom du fichier et de la branche.
for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do call set "NOM=%%NOM:%%L=%%L%%"
rem Retire les espaces autour.
for /f "tokens=* delims= " %%N in ("%NOM%") do set "NOM=%%N"
git cat-file -e "HEAD:rapports/%NOM%.md" 2>nul || (echo Prenom inconnu. Prenoms prevus :%LISTE% & set "NOM=" & goto demander)
rem Retient le prenom, et donne un nom a Git (sinon il refuse d'enregistrer : bug du 08/12).
git config odyssey.nom %NOM%
git config user.name >nul 2>nul || git config user.name "%NOM%"
git config user.email >nul 2>nul || git config user.email "%NOM%@testeur.odyssey"
exit /b 0
