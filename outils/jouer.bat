@echo off
rem jouer.bat : le ROBOT JOUEUR joue au vrai jeu et filme l'image ET le son (mode d'emploi : outils\robot\LISEZ-MOI.md).
rem   outils\jouer.bat menu      : joue outils\robot\parties\menu.txt ; tout arrive dans captures\robot\menu\
setlocal
set "G=C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
cd /d "%~dp0.."
if not exist "outils\robot\parties\%~1.txt" (echo Partie introuvable : outils\robot\parties\%~1.txt & exit /b 1)
set "S=captures\robot\%~1"
if exist "%S%" del /q "%S%\*.png" "%S%\*.jpg" "%S%\*.avi" "%S%\*.mp3" "%S%\*.mp4" "%S%\*.txt" 2>nul
if not exist "%S%" mkdir "%S%"
rem Un dossier du joueur A PART, vide a chaque partie : jamais les vraies sauvegardes.
set "APPDATA=%CD%\captures\robot_joueur\%~1"
if exist "%APPDATA%" rmdir /s /q "%APPDATA%"
mkdir "%APPDATA%"
"%G%" --path . --resolution 1280x720 --fixed-fps 30 --write-movie "%CD%\%S%\film.avi" res://outils/robot/robot.tscn -- "res://outils/robot/parties/%~1.txt" "res://captures/robot/%~1" > "%S%\sortie.txt" 2>&1
rem Le film devient des planches (12 images de 1 s chacune par planche) et un son leger.
ffmpeg -v error -y -i "%S%\film.avi" -vf "fps=1,scale=640:-1,tile=3x4:padding=4" "%S%\planche_%%02d.jpg"
ffmpeg -v error -y -i "%S%\film.avi" -vn -b:a 96k "%S%\son.mp3"
rem Une video legere, image ET son : c'est elle que le superviseur et le testeur regardent en mouvement.
ffmpeg -v error -y -i "%S%\film.avi" -c:v libx264 -preset veryfast -crf 24 -pix_fmt yuv420p -c:a aac -b:a 96k "%S%\video.mp4"
findstr /c:"ERROR" "%S%\sortie.txt"
echo FINI : %S% (planches, photos, son.mp3, journal.txt, sortie.txt)
