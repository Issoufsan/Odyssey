#!/bin/sh
# gemini.sh : Claude confie une tâche à Gemini (CLI Antigravity « agy »), sans fenêtre.
# Utilisation : outils/gemini.sh "la tâche" [niveau] [mode]
#   niveau : rapide    = Hydrogen medium (lire, chercher, petite correction)       [par défaut]
#            precis    = Hydrogen high   (bug ciblé, correction de tests)
#            gros      = Carbon high     (nouvelle fonction, gros remaniement, sécurité)
#            orchestre = Orchestrator Neon (longue tâche multi-fichiers : Neon planifie, Hydrogen exécute)
#            (ou un nom exact de « agy models »)
#   durée  : 4e argument facultatif, en minutes (par défaut : rapide 10, precis 25, gros 40, orchestre 60)
#   mode   : plan = lecture seule (analyse) ; accept-edits = peut modifier les fichiers (par défaut)
# Les règles permanentes de Gemini (son « system prompt ») sont dans GEMINI.md, chargé automatiquement :
# la tâche ne contient donc que BUT / FICHIERS / INTERDIT / FINI QUAND.
cd "$(dirname "$0")/.."                                  # on se place à la racine du projet
PROJET="C:/Users/Sanogo/Desktop/Workspace/projects/Odyssey"   # dossier autorisé
TACHE="$1"                                               # la tâche donnée par Claude
# DÉLAIS (décidés le 08/12 : ne pas attendre Gemini pour rien) : durée maximum selon le niveau.
case "${2:-rapide}" in                                   # niveau -> vrai nom du modèle et durée maximum (minutes)
	rapide)    MODELE="gemini-4-hydrogen-medium"; DUREE=10 ;;
	precis)    MODELE="gemini-4-hydrogen-high"; DUREE=25 ;;
	gros)      MODELE="gemini-4-carbon-high"; DUREE=40 ;;
	orchestre) MODELE="gemini-pro-orchestrator-neon"; DUREE=60 ;;
	*)         MODELE="$2"; DUREE=25 ;;                  # un nom exact donné tel quel
esac
DUREE="${4:-$DUREE}"                                     # 4e argument (facultatif) : une autre durée en minutes
TACHE="$TACHE

DÉLAI : tu as $DUREE minutes au total. Garde les 3 dernières pour ton compte rendu. Lance les tests et Godot au premier plan (jamais en arrière-plan à attendre). Délai presque fini : arrête-toi et dis ce qui est fait et ce qui reste."
MODE="${3:-accept-edits}"                                # mode choisi (ou modifier les fichiers)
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
# QUOTA : Gemini n'est pas illimité. On regarde ce qui reste AVANT de lancer.
QUOTA=$(agy usage 2>/dev/null | grep "Gemini Models" | awk -F'	' '{print $2": "$3}' | tr '
' ' ')   # ex. « Weekly Limit Remaining: 82% Five Hour Limit Remaining: 32% »
echo "$(date +%H:%M:%S)  📊 Quota Gemini restant : $QUOTA" >> "$JOURNAL"
MINI=$(agy usage 2>/dev/null | grep "Gemini Models" | grep -o "[0-9]*%" | tr -d '%' | sort -n | head -1)   # le plus bas des deux
if [ -n "$MINI" ] && [ "$MINI" -lt 5 ]; then             # presque plus rien : on ne lance pas
	echo "$(date +%H:%M:%S)  🛑 QUOTA GEMINI PRESQUE ÉPUISÉ ($MINI %) : tâche NON lancée." >> "$JOURNAL"
	echo "QUOTA_EPUISE : il reste $MINI % de quota Gemini ($QUOTA). Tâche non lancée."
	exit 2
fi
# Lancement : $DUREE minutes maximum (selon le niveau) ; le flux détaillé passe par gemini_suivi.py (journal, chien de garde, réponse finale)
# Codes de sortie : 0 fini ; 1 erreur (ou délai dépassé) ; 2 quota épuisé ; 3 Gemini bloqué (10 min sans signe de vie)
agy -p "$TACHE" --model "$MODELE" --mode "$MODE" --settings "$REGLAGES" --print-timeout "$((DUREE * 60))s" --sandbox --output-format stream-json 2>&1 | tee outils/gemini_flux_brut.jsonl | python outils/gemini_suivi.py "$JOURNAL" "$MODELE"
CODE=$?                                                   # comment la tâche s'est terminée
echo "$(date +%H:%M:%S)  📊 Quota Gemini après la tâche : $(agy usage 2>/dev/null | grep "Gemini Models" | awk -F'	' '{print $2": "$3}' | tr '
' ' ')" >> "$JOURNAL"
exit $CODE
