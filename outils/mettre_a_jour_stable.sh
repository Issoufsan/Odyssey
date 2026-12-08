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
echo "$(date '+%d/%m %H:%M') mise à jour → $VERSION ($LIGNE)" >> "$JOURNAL"
