#!/bin/sh
# gemini.sh : Claude confie une tâche à Gemini (CLI Antigravity « agy »), sans fenêtre.
# Utilisation : outils/gemini.sh "la tâche" [niveau] [mode]
#   niveau : rapide    = Hydrogen low    (lire, chercher, petite correction, textes)  [par défaut]
#            precis    = Hydrogen medium (bug ciblé, correction de tests, code répétitif)
#            gros      = Hydrogen high   (nouvelle fonction, gros remaniement) : à éviter, découper plutôt
#            (ou un nom exact de « agy models » ; mesuré le 14/12, même tâche : Hydrogen low 17 500 jetons, Neon low 33 300 → on garde Hydrogen)
#   ÉCONOMIE (10/12) : le niveau = la réflexion de Gemini (ses « thinking tokens ») ; avant, presque tout partait
#   en « high ». Une tâche = un seul but : chaque étape de Gemini relit toute la conversation (comme Claude sans /clear).
#   durée  : 4e argument facultatif, en minutes (par défaut : rapide 10, precis 25, gros 40, orchestre 60)
#   sorte  : 5e argument facultatif, la sorte de tâche (« id » de outils/odyssey_donnees/qui_fait_quoi.json, ex. maquettes) : sert aux coûts de la page « Qui fait quoi »
#   mode   : plan = lecture seule (analyse) ; accept-edits = peut modifier les fichiers (par défaut)
# Les règles permanentes de Gemini (son « system prompt ») sont dans GEMINI.md, chargé automatiquement :
# la tâche ne contient donc que BUT / FICHIERS / INTERDIT / FINI QUAND.
cd "$(dirname "$0")/.."                                  # on se place à la racine du projet
PROJET="$(python -c "import pathlib; print(pathlib.Path('.').resolve().as_posix())" | tr -d '\r')"   # dossier autorisé (son vrai nom sur le disque : projects ou Projects)
TACHE="$1"                                               # la tâche donnée par Claude
# DÉLAIS (décidés le 08/12 : ne pas attendre Gemini pour rien) : durée maximum selon le niveau.
case "${2:-rapide}" in                                   # niveau -> vrai nom du modèle et durée maximum (minutes)
	rapide)    MODELE="gemini-4-hydrogen-low"; DUREE=10 ;;
	precis)    MODELE="gemini-4-hydrogen-medium"; DUREE=20 ;;
	gros|orchestre) MODELE="gemini-4-hydrogen-high"; DUREE=30 ;;   # (Carbon et Orchestrator n'existent plus, 10/12.)
	*)         MODELE="$2"; DUREE=25 ;;                  # un nom exact donné tel quel
esac
DUREE="${4:-$DUREE}"                                     # 4e argument (facultatif) : une autre durée en minutes
TACHE="$TACHE

DÉLAI : tu as $DUREE minutes au total. Garde les 3 dernières pour ton compte rendu. Lance les tests et Godot au premier plan (jamais en arrière-plan à attendre). Délai presque fini : arrête-toi et dis ce qui est fait et ce qui reste."
# REPÈRE (23/12, format commun ../Bureau_IA/outils/FORMAT_GEMINI.md) : écrit à la fin de chaque ligne datée du journal, pour que l'app sépare les tâches faites en même temps.
REPERE="${GEMINI_REPERE:-#$(date +%d%m-%H%M%S)-$(tr -dc 'a-z0-9' < /dev/urandom | head -c 2)}"   # Donné par superviser.sh, sinon fabriqué ici.
# TITRE : une phrase simple pour Issouf (GEMINI_TITRE), sinon la première phrase du BUT, sans couper un accent en deux.
TITRE="${GEMINI_TITRE:-$(echo "$1" | grep -m1 . | sed 's/^ *BUT *: *//; s/\([.!?]\) .*/\1/' | head -c 200 | iconv -c -f UTF-8 -t UTF-8)}"
MODE="${3:-accept-edits}"                                # mode choisi (ou modifier les fichiers)
# Les permissions de cette séance seulement (jamais enregistrées) :
#  - bac à sable d'Antigravity : ses commandes ne peuvent écrire que dans le projet, sans réseau ;
#  - Godot peut tourner hors du bac à sable (il écrit ses réglages dans AppData) ;
#  - interdit : git commit, git push, git reset, git checkout, suppressions récursives.
REGLAGES="{\"enableTerminalSandbox\":true,\"toolPermission\":\"proceed-in-sandbox\",\"permissions\":{\"allow\":[\"read_file($PROJET)\",\"write_file($PROJET)\",\"command(regex:.*Godot_v4.*)\"],\"deny\":[\"command(regex:.*git +(commit|push|reset|checkout|rebase|clean|stash).*)\",\"command(regex:.*(rm +-rf|Remove-Item.*-Recurse).*)\"]}}"
# SUIVI EN DIRECT : chaque action de Gemini est écrite dans outils/gemini_journal.txt,
# et une fenêtre s'ouvre pour que l'utilisateur la suive (une seule fenêtre, même pour plusieurs tâches).
JOURNAL="outils/gemini_journal.txt"
# AGENT GEMINI (23/12) : GEMINI_AGENT=superviseur ou testeur → son propre journal, lu par l'app Bureau IA (docs/pour_bureau_ia.md).
SIGNAL=""                                                # Pas d'agent : pas de signal.
if [ -n "$GEMINI_AGENT" ]; then
	DOSSIER_AGENT="outils/agents_gemini/$GEMINI_AGENT"    # Le dossier de cet agent.
	mkdir -p "$DOSSIER_AGENT"                             # Créé la première fois.
	JOURNAL="$DOSSIER_AGENT/journal.txt"                  # Ses actions en direct, même format que le journal commun.
	SIGNAL="$DOSSIER_AGENT/g_$GEMINI_AGENT.log"           # Vide = il travaille ; rempli = il a fini.
	: > "$SIGNAL"                                         # Il commence.
fi
fin() {                                                  # Toujours lancée à la fin, même si la tâche est coupée.
	grep -F -- "$REPERE" "$JOURNAL" | grep -q "Fini (\|NON lanc\|GEMINI BLOQU" || echo "$(date +%H:%M:%S)  ■ Fini (ERREUR, tâche coupée)  $REPERE" >> "$JOURNAL"   # Sans ligne de fin, l'app la croirait en cours.
	[ -z "$SIGNAL" ] || echo "fini $(date +%H:%M:%S)" > "$SIGNAL"   # Agent : son signal « il a fini ».
}
trap fin EXIT                                            # À chaque sortie du script.
trap 'exit 1' HUP INT TERM                               # Arrêté de l'extérieur : passe aussi par « fin ».
echo "" >> "$JOURNAL"                                     # ligne vide entre deux tâches
echo "==== $(date +%H:%M:%S) TÂCHE ($MODELE, $MODE) $REPERE : $TITRE" >> "$JOURNAL"
if [ -z "$GEMINI_AGENT" ] && ! tasklist //v 2>/dev/null | grep -q "Suivi Gemini"; then   # pas encore de fenêtre de suivi ?
	# Start-Process (et pas « cmd start ») : sinon la fenêtre gardait la sortie du script ouverte et Claude attendait 10 minutes pour rien (14/12).
	powershell -NoProfile -Command "Start-Process powershell -ArgumentList '-NoExit','-ExecutionPolicy','Bypass','-File','outils/gemini_fenetre.ps1','$JOURNAL'"
fi
# QUOTA : Gemini n'est pas illimité. On regarde ce qui reste AVANT de lancer.
QUOTA=$(agy usage 2>/dev/null | grep "Gemini Models" | awk -F'	' '{print $2": "$3}' | tr '
' ' ')   # ex. « Weekly Limit Remaining: 82% Five Hour Limit Remaining: 32% »
echo "$(date +%H:%M:%S)  📊 Quota Gemini restant : $QUOTA  $REPERE" >> "$JOURNAL"
echo "$(date +%H:%M:%S)  👤 $(sh outils/gemini_compte.sh | head -1)  $REPERE" >> "$JOURNAL"   # Compte principal ou secondaire (10/12).
MINI=$(agy usage 2>/dev/null | grep "Gemini Models" | grep -o "[0-9]*%" | tr -d '%' | sort -n | head -1)   # le plus bas des deux
if [ -n "$MINI" ] && [ "$MINI" -lt 5 ]; then             # presque plus rien : on ne lance pas
	echo "$(date +%H:%M:%S)  🛑 QUOTA GEMINI PRESQUE ÉPUISÉ ($MINI %) : tâche NON lancée.  $REPERE" >> "$JOURNAL"
	echo "QUOTA_EPUISE : il reste $MINI % de quota Gemini ($QUOTA). Tâche non lancée."
	exit 2
fi
# Lancement : $DUREE minutes maximum (selon le niveau) ; le flux détaillé passe par gemini_suivi.py (journal, chien de garde, réponse finale)
# Codes de sortie : 0 fini ; 1 erreur (ou délai dépassé) ; 2 quota épuisé ; 3 Gemini bloqué (10 min sans signe de vie)
SANS_SLASH="--disable-slash-commands"                   # (Pas de commandes « / » dans une tâche.)
if [ "$MODE" = "plan" ]; then SANS_SLASH=""; fi          # Lecture seule : avec cette option, agy ignorait le mode plan et pouvait écrire (14/12).
agy -p "$TACHE" $SANS_SLASH --model "$MODELE" --mode "$MODE" --settings "$REGLAGES" --print-timeout "$((DUREE * 60))s" --sandbox --output-format stream-json 2>&1 | tee outils/gemini_flux_brut.jsonl | python outils/gemini_suivi.py "$JOURNAL" "$MODELE" "$REPERE"
CODE=$?                                                   # comment la tâche s'est terminée
# COÛT de chaque tâche, pour suivre les économies (10/12) : date, niveau, jetons lus, écrits, réflexion, relus (cache), quota après.
python -c "import json,sys,datetime
u={}
for l in open('outils/gemini_flux_brut.jsonl',encoding='utf-8',errors='ignore'):
    try: d=json.loads(l)
    except ValueError: continue
    if d.get('event')=='result': u=d.get('result',d).get('usage',{}) or d.get('usage',{})
print(';'.join([datetime.datetime.now().strftime('%d/%m %H:%M'),sys.argv[1]]+[str(u.get(k,'?')) for k in ('input_tokens','output_tokens','thinking_tokens','cache_read_tokens','total_tokens')]+[sys.argv[2]]))" "${2:-rapide}" "${5:-}" >> outils/gemini_couts.csv 2>/dev/null
echo "$(date +%H:%M:%S)  📊 Quota Gemini après la tâche : $(agy usage 2>/dev/null | grep "Gemini Models" | awk -F'	' '{print $2": "$3}' | tr '
' ' ')  $REPERE" >> "$JOURNAL"
exit $CODE
