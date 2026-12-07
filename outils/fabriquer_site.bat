@echo off
rem Refait le site de suivi d'Odyssey (dossier site) puis l'ouvre dans le navigateur.
title Site d'Odyssey
echo Fabrication du site en cours...
python -X utf8 "%~dp0fabriquer_site.py"
if errorlevel 1 (
  echo Erreur : le site n'a pas pu etre fabrique. Python est-il installe ?
  pause
  exit /b 1
)
start "" "%~dp0..\archives\site\index.html"
