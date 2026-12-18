#!/bin/sh
# demarrer.sh : la partie AUTOMATIQUE du début de séance (commande /demarrer, .claude/skills/demarrer/SKILL.md).
# Il affiche un résumé : état git, changements faits par Issouf, rapports des testeurs fusionnés,
# quota de Gemini, notes #* en attente, nouveaux journaux d'erreurs du jeu. Il ne modifie que par la fusion des rapports.
# Lancer : sh outils/demarrer.sh
cd "$(dirname "$0")/.." || exit 1                                  # Le dossier du projet.

echo "=== 1. GIT ==="                                              # Où en est-on ?
git log --oneline -5                                              # Les 5 derniers enregistrements.
echo "--- Fichiers changés hors enregistrement (souvent Issouf) :"
git status --short                                                # Ce qui n'est pas enregistré.
git diff --stat | tail -3                                         # Le résumé des changements.

echo "=== 2. RAPPORTS DES TESTEURS (fusion) ==="
AVANT=$(git rev-parse HEAD)                                       # Pour voir ce que la fusion a apporté.
sh outils/fusionner_rapports.sh 2>&1 | tail -8                    # Fusionne les branches rapports-<prénom>.
echo "--- Rapports arrivés depuis le début de ce script :"
git diff --stat "$AVANT" HEAD -- rapports/ rapports_medias/ | tail -15   # Les fichiers de testeurs qui ont changé.

echo "=== 3. GEMINI ==="
sh outils/gemini_compte.sh                                       # Quel compte Gemini (PRINCIPAL ou secondaire), son quota et sa remise à zéro (UTC : ajouter 1 h).
echo "Mode de travail : $(sed -n 's/.*"mode"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' outils/odyssey_donnees/mode.json 2>/dev/null)"   # Affiche le mode de travail actuel lu dans mode.json.

echo "=== 4. NOTES #* EN ATTENTE ==="
grep -rn "#\*" --include=*.md . 2>/dev/null \
  | grep -v -e "^./archives/" -e "^./CLAUDE.md" -e "^./docs/regles/" -e "^./docs/DECISIONS.md" -e "^./.agents/" -e "^./.claude/" \
  | grep -v -e "(ou \`#\*\` n'importe où)" -e "n'importe où avec \`#\*\`" -e "note \`#\*\` dans" \
  | cut -c1-200                                                   # Les notes d'Issouf pas encore traitées.

echo "=== 5. JOURNAUX D'ERREURS DES TESTEURS (7 derniers jours) ==="
find rapports_medias -path "*journaux*" -type f -mtime -7 2>/dev/null | head -20   # Chaque erreur = un point au tableau.

echo "=== 6. VERSION STABLE ==="
tail -2 outils/stable_journal.txt                                 # La dernière version donnée aux testeurs.

echo "=== À FAIRE ENSUITE (pas automatique) : bases des 3 sites, Drive, REPRISE (voir /demarrer) ==="
