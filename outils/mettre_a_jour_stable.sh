#!/bin/sh
# mettre_a_jour_stable.sh : met à jour la VERSION STABLE (dossier ../Odyssey_Stable, celle que l'utilisateur joue).
# Comme les vrais studios : on ne donne aux testeurs que des versions qui ont passé TOUS les tests.
# Claude le lance après chaque « git commit » d'une étape vérifiée (CLAUDE.md, liste de vérification, point 7).
# Règle : si le dernier passage des tests (tests/resultats.txt) a un seul échec, la version stable NE BOUGE PAS.
cd "$(dirname "$0")/.." || exit 1                              # Le dossier du projet.
STABLE="../Odyssey_Stable"                                    # La copie que l'utilisateur joue.
JOURNAL="outils/stable_journal.txt"                           # Ce qui s'est passé (date, version, raison).
[ -e "$STABLE/.git" ] || { echo "$(date '+%d/%m %H:%M') pas de dossier Odyssey_Stable" >> "$JOURNAL"; exit 0; }
LIGNE=$(grep "RÉSULTAT" tests/resultats.txt 2>/dev/null | tail -1)                     # « RÉSULTAT : 397 tests, 397 réussis, 0 échoués. »
case "$LIGNE" in
  *", 0 échoués"*) ;;                                         # Tous les tests réussis : on continue.
  *) echo "$(date '+%d/%m %H:%M') PAS mise à jour (tests : ${LIGNE:-aucun résultat})" >> "$JOURNAL"; exit 0 ;;
esac
VERSION=$(git rev-parse --short HEAD)                         # L'enregistrement à copier.
git -C "$STABLE" fetch -q "$(pwd)" HEAD || exit 1             # Prend la version directement dans ce dossier (pas besoin d'Internet).
git -C "$STABLE" reset -q --hard FETCH_HEAD                   # La copie stable devient exactement cette version (Jouer.bat et Mon_rapport.bat restent).
# Godot garde dans .godot/ la liste des scripts nommés (class_name) : git ne la met pas à jour.
# Sans ce passage, les nouveaux scripts sont « introuvables » et le jeu ne démarre pas (bug du 08/12).
GODOT="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --headless --path "$STABLE" --editor --quit > /dev/null 2>&1      # Refait la liste et importe les nouvelles images.
ERREURS=$("$GODOT" --headless --path "$STABLE" --quit-after 300 2>&1 | grep -c "SCRIPT ERROR")   # Le jeu démarre-t-il proprement ?
if [ "$ERREURS" != "0" ]; then
  echo "$(date '+%d/%m %H:%M') ⚠️ $VERSION copiée mais le jeu a $ERREURS erreurs au démarrage" >> "$JOURNAL"; exit 1
fi
# Les tests sont relancés DANS la copie stable (le fichier de résultats du dossier de travail peut venir d'un essai partiel de Gemini).
"$GODOT" --headless --path "$STABLE" res://tests/lanceur.tscn > /dev/null 2>&1
LIGNE=$(grep "RÉSULTAT" "$STABLE/tests/resultats.txt" 2>/dev/null | tail -1)
case "$LIGNE" in
  *", 0 échoués"*) ;;
  *) echo "$(date '+%d/%m %H:%M') ⚠️ $VERSION copiée mais tests de la copie : ${LIGNE:-aucun résultat}" >> "$JOURNAL"; exit 1 ;;
esac
echo "$(date '+%d/%m %H:%M') mise à jour → $VERSION ($LIGNE)" >> "$JOURNAL"
