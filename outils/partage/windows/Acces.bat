@echo off
rem Acces.bat : la mise a jour est-elle en attente pour ce testeur ? (decision du 10/12)
rem A chaque nouvelle version du jeu (0.2, 0.3...), ceux qui n'ont envoye AUCUN rapport pendant la version d'avant
rem sont dans outils/partage/acces.txt : prenom, version, empreinte de leur cle.
rem Issouf leur envoie un Mettre_a_jour.bat avec leur cle (ligne "rem CLE=...") : il remplace l'ancien, et c'est debloque.
rem Rend le code 2 si la mise a jour est en attente (et l'explique), 0 sinon. Le jeu actuel reste jouable.
setlocal
set "QUI="
for /f "delims=" %%N in ('git config odyssey.nom 2^>nul') do set "QUI=%%N"
if not defined QUI exit /b 0
rem 1) Une cle dans Mettre_a_jour.bat (envoye par Issouf) ? On la garde dans .git (jamais effacee par les mises a jour).
if exist "Mettre_a_jour.bat" for /f "tokens=2 delims==" %%C in ('findstr /b /c:"rem CLE=" "Mettre_a_jour.bat"') do (<nul set /p "=%%C">".git\odyssey_cle.txt")
rem 2) La liste de la derniere version stable (lue sur GitHub, sans l'installer).
git fetch -q origin stable >>"%JOURNAL%" 2>&1
set "VERSION="
set "EMPREINTE="
for /f "tokens=1-3" %%A in ('git show origin/stable:outils/partage/acces.txt 2^>nul') do if /i "%%A"=="%QUI%" (set "VERSION=%%B" & set "EMPREINTE=%%C")
if not defined EMPREINTE exit /b 0
rem 3) Sa cle est-elle la bonne ? On compare les empreintes : la cle elle-meme n'est jamais dans le jeu.
set "MIENNE="
if exist ".git\odyssey_cle.txt" for /f %%H in ('git hash-object --no-filters ".git\odyssey_cle.txt"') do set "MIENNE=%%H"
if /i "%MIENNE%"=="%EMPREINTE%" exit /b 0
echo acces : mise a jour %VERSION% en attente>>"%JOURNAL%"
echo.
echo ==================================================
echo   LA VERSION %VERSION% D'ODYSSEY EST SORTIE !
echo   Ta mise a jour est en attente : aucun rapport n'a ete envoye
echo   pendant la version precedente.
echo   Pour l'avoir : demande a Issouf ton fichier Mettre_a_jour.bat,
echo   remplace l'ancien par celui-ci dans ce dossier, puis lance-le.
echo   En attendant, tu peux jouer a ta version actuelle.
echo ==================================================
echo.
exit /b 2
