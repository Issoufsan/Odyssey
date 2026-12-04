#!/bin/sh
# verifier.sh : TOUT vérifier d'un coup avant de donner le jeu à tester :
#   1. import des fichiers, 2. tous les tests, 3. toutes les captures (dossier captures/).
# Affiche le résumé : nombre de tests réussis, erreurs de script, nombre de photos.
cd "$(dirname "$0")/.."
G="/c/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$G" --headless --path . --import > /dev/null 2>&1
"$G" --headless --path . res://tests/lanceur.tscn > tests/sortie_complete.txt 2>&1
grep -A3 "ÉCHEC" tests/sortie_complete.txt
grep "RÉSULTAT" tests/sortie_complete.txt
echo "Erreurs de script (tests) : $(grep -c 'SCRIPT ERROR' tests/sortie_complete.txt)"
[ "$1" = "sans_captures" ] && exit 0
"$G" --path . res://outils/captures/captures.tscn 2>&1 | grep -E "CAPTURES|SCRIPT ERROR" | sort | uniq -c
