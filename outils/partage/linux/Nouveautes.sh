#!/bin/bash
# Nouveautes.sh : si une NOUVELLE version stable est arrivee depuis la derniere fois, et qu'elle apporte
# du nouveau POUR CE TESTEUR, l'affiche et attend Entree. Sinon : rien (10/12 : plusieurs mises a jour par jour).
# Du nouveau = le jeu ou outils/partage/NOUVEAUTES.txt a change ; ou l'equipe a repondu a son rapport ; ou le tableau a change.
# La derniere version vue est retenue par Git (git config odyssey.vu).
VU=$(git config odyssey.vu 2>/dev/null || true) # Derniere version deja montree au testeur.
ACTUELLE=$(git rev-parse origin/stable 2>/dev/null || true) # Version stable recuperee.
[ -n "$ACTUELLE" ] || { return 0 2>/dev/null || exit 0; } # Pas de version connue : rien a montrer.
[ "$VU" = "$ACTUELLE" ] && { return 0 2>/dev/null || exit 0; } # Deja vue : rien a montrer.
git config odyssey.vu "$ACTUELLE" # Retient qu'elle a ete vue.
TEXTE=1; RAPPORT=""; TABLEAU="" # Par defaut (premiere fois) : on montre tout.
NOM=$(git config odyssey.nom 2>/dev/null || true) # Le prenom du testeur.
if [ -n "$VU" ] && git cat-file -e "$VU" 2>/dev/null; then # La version deja vue est connue de Git.
	git diff --quiet "$VU" "$ACTUELLE" -- jeu assets addons project.godot outils/partage/NOUVEAUTES.txt 2>/dev/null && TEXTE="" # Jeu et nouveautes inchanges.
	[ -n "$NOM" ] && ! git diff --quiet "$VU" "$ACTUELLE" -- "rapports/$NOM.md" 2>/dev/null && RAPPORT=1 # L'equipe a repondu.
	git diff --quiet "$VU" "$ACTUELLE" -- TABLEAU_EQUIPE.md 2>/dev/null || TABLEAU=1 # Le tableau a change.
	[ -z "$TEXTE$RAPPORT$TABLEAU" ] && { return 0 2>/dev/null || exit 0; } # Rien de nouveau pour lui : rien a afficher.
fi
ecran_petit # Une page a part (10/12) : ecran propre.
echo "==================================================" # Cadre du haut.
if [ -n "$TEXTE" ]; then echo "       NOUVELLE VERSION D'ODYSSEY !"; else echo "       DU NOUVEAU POUR TOI"; fi # Titre.
echo "==================================================" # Cadre.
if [ -n "$TEXTE" ] && [ -f "outils/partage/NOUVEAUTES.txt" ]; then cat "outils/partage/NOUVEAUTES.txt"; echo ""; fi # Les nouveautes.
[ -n "$RAPPORT" ] && echo " *** TON RAPPORT A ETE LU : l'equipe t'a repondu (lignes avec une fleche) dans rapports/$NOM.md" # Le dire.
[ -n "$TABLEAU" ] && echo " *** LE TABLEAU DE L'EQUIPE A CHANGE : ouvre TABLEAU_EQUIPE.html" # Le dire.
echo "==================================================" # Cadre du bas.
ecran_suivant # Entree pour continuer, puis ecran propre.
return 0 2>/dev/null || exit 0 # Fin.
