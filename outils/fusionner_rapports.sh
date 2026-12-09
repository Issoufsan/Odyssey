#!/bin/sh
# fusionner_rapports.sh : prend les rapports des collaborateurs (branches « rapports-<nom> » sur GitHub).
# Claude le lance au début de chaque séance. Le tableau commun (TABLEAU_EQUIPE.md) est à nous seuls (.gitattributes : merge=union).
cd "$(dirname "$0")/.." || exit 1                                  # Le dossier du projet.
git fetch -q origin || { echo "Pas d'Internet : rien à fusionner."; exit 0; }   # Les branches de GitHub.
for B in $(git branch -r --format='%(refname:short)' | grep '^origin/rapports-'); do   # Chaque collaborateur.
  if git merge-base --is-ancestor "$B" HEAD; then continue; fi      # Déjà fusionnée : rien de neuf.
  AUTRES=$(git -c core.quotepath=false diff --name-only HEAD..."$B" | grep -v -e '^RAPPORTS.md$' -e '^TABLEAU_EQUIPE\.' -e '^rapports/' -e '^rapports_medias/')   # Fichiers touchés hors rapports ?
  [ -z "$AUTRES" ] || { echo "⚠️ $B touche d'autres fichiers ($AUTRES) : pas fusionnée, à regarder."; continue; }
  AVANT=$(git rev-parse HEAD)                                       # Pour remettre le tableau commun tel quel.
  git merge -q --no-ff --no-edit "$B" -m "Rapport d'un collaborateur ($B)" || { git merge --abort; echo "⚠️ $B : conflit, à regarder."; continue; }
  if ! git diff --quiet "$AVANT" HEAD -- RAPPORTS.md TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html; then          # Le testeur a touché au tableau commun (lecture seule) :
    git checkout "$AVANT" -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html; git rm -q --cached --ignore-unmatch RAPPORTS.md; rm -f RAPPORTS.md   # on garde NOTRE version.
    git commit -q --amend --no-edit
    echo "ℹ️ $B : changements dans le tableau commun ignorés (lecture seule)."
  fi
  echo "✅ $B fusionnée."
done
