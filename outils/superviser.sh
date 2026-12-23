#!/bin/sh
# superviser.sh : le SUPERVISEUR (Gemini) regarde le rendu d'UNE tâche finie et dit VALIDÉ ou REFUSÉ (23/12, demande d'Issouf).
# Utilisation : sh outils/superviser.sh <nom> "ce qui était demandé, et où le voir"
#   Exemple : sh outils/superviser.sh scene_sept "$(cat outils/g_scene_sept4.txt)"
#   3e argument (facultatif) : des mots du sujet ; ses anciens choix sont cherchés et donnés au superviseur (ex. "menu crypte").
# Code de sortie : 0 = validé ; 1 = refusé ou pas de verdict ; 2 et 3 = comme gemini.sh (quota, blocage).
cd "$(dirname "$0")/.." || exit 1                                          # Le dossier du projet.
NOM="$1"; DEMANDE="$2"                                                     # Le nom de la tâche et ce qui était demandé.
[ -n "$NOM" ] && [ -n "$DEMANDE" ] || { echo "Utilisation : sh outils/superviser.sh <nom> \"ce qui était demandé\""; exit 1; }
CHOIX=""                                                                   # Ses anciens choix sur ce sujet.
for MOT in $3; do CHOIX="$CHOIX
$(PYTHONIOENCODING=utf-8 python outils/anciens_choix.py "$MOT" 2>/dev/null | grep "^\[[0-9]" | sort -t/ -k2.1,2.2nr -k1.2,1.3nr | cut -c1-500 | head -8)"; done   # Un mot à la fois, du plus récent au plus ancien (mois, puis jour).
VERDICT="rapports_gemini/verdict_${NOM}.md"                                # Où il écrit son verdict.
rm -f "$VERDICT"                                                           # (l'ancien verdict de cette tâche ne compte plus)
GEMINI_REPERE="#$(date +%d%m-%H%M%S)-$(tr -dc 'a-z0-9' < /dev/urandom | head -c 2)"   # Le repère de la tâche, le même pour le verdict.
export GEMINI_REPERE                                                       # Lu par gemini.sh.
GEMINI_TITRE="Le superviseur vérifie : $NOM" GEMINI_AGENT=superviseur sh outils/gemini.sh "BUT : tu ES le superviseur : lis .agents/agents/odyssey-superviseur.md et suis-le. Juge le RENDU de cette tâche, qu'un autre vient de finir.

CE QUI ÉTAIT DEMANDÉ À L'AUTRE (ne le refais pas, vérifie-le) :
<<<
$DEMANDE
>>>

SES GOÛTS : lis docs/regles/gouts_issouf.md et juge avec ses yeux. SES ANCIENS CHOIX sur ce sujet (le plus récent gagne) :
<<<
${CHOIX:-aucun donné}
>>>

FICHIERS : écris seulement $VERDICT et tes parties outils/robot/parties/sup_${NOM}*.txt.
INTERDIT : corriger, modifier le jeu, les sites ou les tests ; python ; git.
FINI QUAND : $VERDICT commence par VERDICT : VALIDÉ ou VERDICT : REFUSÉ, avec le tableau et les corrections. 25 images au plus." precis accept-edits 20 tests
CODE=$?                                                                    # Comment la tâche s'est finie.
[ "$CODE" = "0" ] || exit "$CODE"                                          # Quota épuisé ou blocage : on le dit.
DIT=REFUSÉ; head -1 "$VERDICT" 2>/dev/null | grep -q "VALIDÉ" && DIT=VALIDÉ   # Sans verdict clair : refusé.
echo "$(date +%H:%M:%S)  ✅ verdict $DIT, écrit $VERDICT  $GEMINI_REPERE" >> outils/agents_gemini/superviseur/journal.txt   # L'app affiche « a dit VALIDÉ ».
[ "$DIT" = "VALIDÉ" ]                          # Validé (0), sinon refusé (1).
