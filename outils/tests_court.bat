@echo off
rem tests_court.bat : lance les tests SANS rien afficher, puis seulement l'essentiel (10/12, pour economiser Gemini).
rem Tout le detail reste dans tests\sortie_complete.txt et tests\resultats.txt : a lire seulement en cas d'echec, avec une recherche.
rem   outils\tests_court.bat                 : tous les tests (a la fin de la tache)
rem   outils\tests_court.bat test_herbes     : un seul fichier de test (pendant le travail, plus rapide)
set "G=C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
cd /d "%~dp0.."
if "%~1"=="" ("%G%" --headless --path . res://tests/lanceur.tscn > tests\sortie_complete.txt 2>&1) else ("%G%" --headless --path . res://tests/lanceur.tscn -- %* > tests\sortie_complete.txt 2>&1)
rem Les echecs (avec leurs 2 lignes d'explication), les erreurs de script, et le resultat.
findstr /n /c:"CHEC" tests\resultats.txt
findstr /c:"SCRIPT ERROR" tests\sortie_complete.txt
findstr /c:"SULTAT" tests\resultats.txt
