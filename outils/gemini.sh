#!/bin/sh
# gemini.sh : Claude confie une tâche à Gemini (CLI Antigravity « agy »), sans fenêtre.
# Utilisation : outils/gemini.sh "la tâche" [modèle] [mode]
#   modèle : par défaut gemini-4-hydrogen-medium (voir « agy models »)
#   mode   : plan = lecture seule (analyse) ; accept-edits = peut modifier les fichiers (par défaut)
# Gemini a le droit de : lire et écrire DANS le projet, lancer Godot (tests), git status/diff/log.
# Il n'a PAS le droit de : git commit, git push, ni rien en dehors du projet.
cd "$(dirname "$0")/.."                                  # on se place à la racine du projet
PROJET="C:/Users/Sanogo/Desktop/Workspace/projects/Odyssey"   # dossier autorisé
GODOT="C:/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
TACHE="$1"                                               # la tâche donnée par Claude
MODELE="${2:-gemini-4-hydrogen-medium}"                  # modèle choisi (ou celui par défaut)
MODE="${3:-accept-edits}"                                # mode choisi (ou modifier les fichiers)
# Les règles de base, ajoutées devant chaque tâche (Gemini ne lit pas CLAUDE.md tout seul)
REGLES="Tu travailles sur Odyssey, un RPG 2D Godot 4.7.2 en GDScript. Lis GEMINI.md à la racine avant de commencer. Ne fais JAMAIS de git commit ni de git push. Ne touche qu'aux fichiers autorisés par la tâche. À la fin, liste chaque fichier modifié et chaque test lancé, avec le résultat, en français. Pour lire et chercher, utilise de préférence tes outils de fichiers (lister, lire, chercher) plutôt que des commandes."
# Les permissions de cette séance seulement (jamais enregistrées) :
#  - bac à sable d'Antigravity : ses commandes ne peuvent écrire que dans le projet, sans réseau ;
#  - Godot peut tourner hors du bac à sable (il écrit ses réglages dans AppData) ;
#  - interdit : git commit, git push, git reset, git checkout, suppressions récursives.
REGLAGES="{\"enableTerminalSandbox\":true,\"toolPermission\":\"proceed-in-sandbox\",\"permissions\":{\"allow\":[\"read_file($PROJET)\",\"write_file($PROJET)\",\"command(regex:.*Godot_v4.*)\"],\"deny\":[\"command(regex:.*git +(commit|push|reset|checkout|rebase|clean|stash).*)\",\"command(regex:.*(rm +-rf|Remove-Item.*-Recurse).*)\"]}}"
# SUIVI EN DIRECT : chaque action de Gemini est écrite dans outils/gemini_journal.txt,
# et une fenêtre s'ouvre pour que l'utilisateur la suive (une seule fenêtre, même pour plusieurs tâches).
JOURNAL="outils/gemini_journal.txt"
echo "" >> "$JOURNAL"                                     # ligne vide entre deux tâches
echo "==== $(date +%H:%M:%S) TÂCHE ($MODELE, $MODE) : $(echo "$TACHE" | head -c 200)" >> "$JOURNAL"
if ! tasklist //v 2>/dev/null | grep -q "Suivi Gemini"; then   # pas encore de fenêtre de suivi ?
	cmd //c start "Suivi Gemini" powershell -NoExit -Command "\$Host.UI.RawUI.WindowTitle='Suivi Gemini'; [Console]::OutputEncoding=[Text.Encoding]::UTF8; Get-Content -Wait -Tail 40 -Encoding UTF8 '$JOURNAL'"
fi
# Lancement : 20 minutes maximum ; le flux détaillé passe par gemini_suivi.py (journal + réponse finale)
agy -p "$REGLES

TÂCHE :
$TACHE" --model "$MODELE" --mode "$MODE" --settings "$REGLAGES" --print-timeout 1200s --sandbox --output-format stream-json 2>&1 | python outils/gemini_suivi.py "$JOURNAL"
