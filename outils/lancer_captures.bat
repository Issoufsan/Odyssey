@echo off
rem Photographie tout le jeu (dossier captures). Pour verifier le rendu.
cd /d "%~dp0.."
"C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --path . res://outils/captures/captures.tscn
start "" captures
pause
