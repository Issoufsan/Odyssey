#!/bin/bash
# Nouveautes.sh : si une NOUVELLE version stable est arrivee depuis la derniere fois,
# affiche ses nouveautes (outils/partage/NOUVEAUTES.txt) et attend Entree. Sinon : rien.
# La derniere version vue est retenue par Git (git config odyssey.vu).
VU=$(git config odyssey.vu 2>/dev/null || true) # Derniere version deja montree au testeur.
ACTUELLE=$(git rev-parse origin/stable 2>/dev/null || true) # Version stable recuperee.
[ -n "$ACTUELLE" ] || { return 0 2>/dev/null || exit 0; } # Pas de version connue : rien a montrer.
[ "$VU" = "$ACTUELLE" ] && { return 0 2>/dev/null || exit 0; } # Deja vue : rien a montrer.
git config odyssey.vu "$ACTUELLE" # Retient qu'elle a ete montree.
[ -f "outils/partage/NOUVEAUTES.txt" ] || { return 0 2>/dev/null || exit 0; } # Pas de texte : rien a montrer.
echo "" # Ligne vide.
echo "==================================================" # Cadre du haut.
echo "       NOUVELLE VERSION D'ODYSSEY !" # Titre.
echo "==================================================" # Cadre.
cat "outils/partage/NOUVEAUTES.txt" # Affiche les nouveautes.
echo "" # Ligne vide.
echo "==================================================" # Cadre du bas.
read -r -p "Appuie sur Entree pour lancer le jeu..." _ || true # Attend le testeur.
return 0 2>/dev/null || exit 0 # Fin.
