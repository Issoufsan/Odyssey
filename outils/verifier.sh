#!/bin/sh
# verifier.sh : TOUT vérifier d'un coup avant de donner le jeu à tester :
#   1. import des fichiers, 2. tous les tests, 3. toutes les captures (dossier captures/).
# Affiche le résumé : nombre de tests réussis, erreurs de script, nombre de photos.
cd "$(dirname "$0")/.."
G="/c/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$G" --headless --path . --import > /dev/null 2>&1
# Les photos se font PENDANT les tests (22/12) : les tests ont leurs propres dossiers du joueur, rien ne se gêne.
PHOTOS="$(mktemp)"                                            # Le bilan des photos, montré à la fin.
[ "$1" = "sans_captures" ] || "$G" --path . res://outils/captures/captures.tscn > "$PHOTOS" 2>&1 &
sh outils/tests_paralleles.sh                                 # TOUS les tests, en 6 groupes à la fois.
echo "Erreurs de script (tests) : $(grep -c 'SCRIPT ERROR' tests/sortie_complete.txt)"
wait                                                          # On attend la fin des photos.
[ "$1" = "sans_captures" ] || grep -E "CAPTURES|SCRIPT ERROR" "$PHOTOS" | sort | uniq -c
rm -f "$PHOTOS"
