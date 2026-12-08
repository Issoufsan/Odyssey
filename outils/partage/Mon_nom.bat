@echo off
rem Mon_nom.bat : trouve le prenom du testeur et le met dans NOM (en minuscules : yanis, denis, nassim...).
rem Appele par les autres boutons (call outils\partage\Mon_nom.bat), depuis le dossier du jeu.
rem Le prenom est demande UNE fois, puis retenu par Git (git config odyssey.nom).
set "NOM="
set "ESSAIS=0"
rem 1) Deja retenu ?
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "NOM=%%N"
rem 2) Sinon, les anciens testeurs : Git connait deja leur prenom (ex. Yanis).
if not defined NOM for /f "delims=" %%N in ('git config user.name 2^>nul') do if exist "rapports\%%N.md" set "NOM=%%N"
:demander
rem 3) Sinon, on le demande (5 essais maximum, pour ne jamais tourner en rond).
set /a ESSAIS+=1
if %ESSAIS% gtr 5 (echo Prenom non reconnu : demande a Issouf. & set "NOM=" & exit /b 1)
if not defined NOM set /p "NOM=Ton prenom (yanis, denis ou nassim) : "
if not defined NOM goto demander
rem Met le prenom en minuscules (Denis -> denis), pour le nom du fichier et de la branche.
for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do call set "NOM=%%NOM:%%L=%%L%%"
rem Verifie qu'un fichier de rapport existe a ce nom (rapports\denis.md...).
if exist "rapports\" if not exist "rapports\%NOM%.md" (echo Pas de fichier rapports\%NOM%.md : verifie ton prenom. & set "NOM=" & goto demander)
rem Retient le prenom, et donne un nom a Git (sinon il refuse d'enregistrer).
git config odyssey.nom %NOM%
git config user.name >nul 2>nul || git config user.name "%NOM%"
git config user.email >nul 2>nul || git config user.email "%NOM%@testeur.odyssey"
