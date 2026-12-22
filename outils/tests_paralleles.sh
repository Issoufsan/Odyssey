#!/bin/sh
# tests_paralleles.sh : lance TOUS les tests en 6 groupes à la fois (22/12), bien plus vite que tests_court.bat.
# Chaque groupe a son propre dossier du joueur (APPDATA) : ils ne se gênent pas et les réglages d'Issouf ne bougent pas.
cd "$(dirname "$0")/.."                                       # À la racine du projet.
G="/c/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
D="$(mktemp -d)"                                              # Un dossier temporaire pour cette fois.
for n in 0 1 2 3 4 5; do                                      # Un fichier de test sur six par groupe.
	mkdir -p "$D/$n"
	L="$(ls tests/test_*.gd | grep -v test_base | sed 's|tests/||;s|\.gd$||' | awk "NR%6==$n")"
	APPDATA="$(cygpath -w "$D/$n")" timeout 280 "$G" --headless --path . res://tests/lanceur.tscn -- $L > "$D/$n.txt" 2>&1 &
done
wait                                                          # On attend les six.
grep -hE "ÉCHEC|SCRIPT ERROR|Parse Error" -A3 "$D"/*.txt | cut -c1-260   # Les problèmes seulement.
grep -H "RÉSULTAT" "$D"/*.txt | sed 's|.*/||'                 # Six lignes attendues (une par groupe).
