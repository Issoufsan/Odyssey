#!/bin/sh
# fusionner_rapports.sh : prend les rapports des collaborateurs (branches « rapports-<nom> » sur GitHub).
# Claude le lance au début de chaque séance. RAPPORTS.md se fusionne tout seul (.gitattributes : merge=union).
cd "$(dirname "$0")/.." || exit 1                                  # Le dossier du projet.
git fetch -q origin || { echo "Pas d'Internet : rien à fusionner."; exit 0; }   # Les branches de GitHub.
for B in $(git branch -r --format='%(refname:short)' | grep '^origin/rapports-'); do   # Chaque collaborateur.
  if git merge-base --is-ancestor "$B" HEAD; then continue; fi      # Déjà fusionnée : rien de neuf.
  AUTRES=$(git -c core.quotepath=false diff --name-only HEAD..."$B" | grep -v -e '^RAPPORTS.md$' -e '^rapports/' -e '^rapports_medias/')   # Fichiers touchés hors rapports ?
  [ -z "$AUTRES" ] || { echo "⚠️ $B touche d'autres fichiers ($AUTRES) : pas fusionnée, à regarder."; continue; }
  AVANT=$(git rev-parse HEAD)                                       # Pour remettre le tableau commun tel quel.
  git merge -q --no-ff --no-edit "$B" -m "Rapport d'un collaborateur ($B)" || { git merge --abort; echo "⚠️ $B : conflit, à regarder."; continue; }
  if ! git diff --quiet "$AVANT" HEAD -- RAPPORTS.md; then          # Le testeur a touché au tableau commun (lecture seule) :
    git checkout "$AVANT" -- RAPPORTS.md && git commit -q --amend --no-edit   # on garde NOTRE version.
    echo "ℹ️ $B : changements dans RAPPORTS.md ignorés (lecture seule)."
  fi
  echo "✅ $B fusionnée."
done
