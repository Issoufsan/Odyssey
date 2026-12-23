@echo off
rem tests_court.bat : lance les tests SANS rien afficher, puis seulement l'essentiel (10/12, pour economiser Gemini).
rem Tout le detail reste dans tests\sortie_complete.txt et tests\resultats.txt : a lire seulement en cas d'echec, avec une recherche.
rem   outils\tests_court.bat                 : tous les tests (a la fin de la tache)
rem   outils\tests_court.bat test_herbes     : un seul fichier de test (pendant le travail, plus rapide)
set "G=C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
cd /d "%~dp0.."
rem Chaque serie a SES fichiers (23/12 : Claude et Gemini testent en meme temps) ; a la fin, ils sont recopies sous les noms habituels.
rem (un dossier a elle, avec ses propres sauvegardes ; s'il existe deja, on tire un autre numero)
:numero
set "D=%CD%\captures\tests_%RANDOM%%RANDOM%"
mkdir "%D%" 2>nul || goto numero
set "RESULTATS_TESTS=%D%\resultats.txt"
set "SORTIE=%D%\sortie.txt"
set "APPDATA=%D%"
if "%~1"=="" ("%G%" --headless --path . res://tests/lanceur.tscn > "%SORTIE%" 2>&1) else ("%G%" --headless --path . res://tests/lanceur.tscn -- %* > "%SORTIE%" 2>&1)
rem Les echecs (avec leurs 2 lignes d'explication), les erreurs de script, et le resultat.
findstr /n /c:"CHEC" "%RESULTATS_TESTS%"
findstr /c:"SCRIPT ERROR" "%SORTIE%"
findstr /c:"SULTAT" "%RESULTATS_TESTS%"
copy /y "%RESULTATS_TESTS%" tests\resultats.txt >nul 2>&1
copy /y "%SORTIE%" tests\sortie_complete.txt >nul 2>&1
rmdir /s /q "%D%" >nul 2>&1
