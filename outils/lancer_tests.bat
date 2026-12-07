@echo off
chcp 65001 >nul
rem Lance tous les tests automatiques d'Odyssey. Le resultat s'affiche ici et va dans tests\resultats.txt.
title Tests d'Odyssey
echo Verification du jeu en cours, patiente quelques secondes...
echo.
set GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe
"%GODOT%" --headless --path "%~dp0.." --import >nul 2>&1
"%GODOT%" --headless --path "%~dp0.." res://tests/lanceur.tscn >nul 2>&1
type "%~dp0..\tests\resultats.txt"
echo.
echo.
pause
