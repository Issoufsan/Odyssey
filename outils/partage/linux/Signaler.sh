#!/bin/bash
# Signaler.sh (testeur, ESSAI des tickets GitHub du 09/12) : ouvre le formulaire « Signaler un bug » ou « Proposer une idee »
# sur GitHub, avec ton prenom et ta version deja remplis. Tu ecris, tu glisses ton image, tu cliques « Create ».

ICI="$(cd "$(dirname "$0")" && pwd)" # Le dossier du jeu (la ou est ce bouton).
cd "$ICI" || exit 1 # On s'y place.
[ -f "outils/partage/linux/Mon_nom.sh" ] || cd ../../.. # (Lance depuis outils/partage/linux : on remonte au dossier du jeu.)
source "outils/partage/linux/Mon_nom.sh" || exit 1 # Ton prenom (dans NOM, en minuscules).
VJEU=$(sed -n 's/^jeu=//p' VERSION.txt 2>/dev/null | tr -d '\r') # La version du jeu...
VMAJ=$(sed -n 's/^maj=//p' VERSION.txt 2>/dev/null | tr -d '\r') # ... et le numero de la mise a jour.
echo "Que veux-tu envoyer ?" # La question.
echo "  1 = un bug" # Premier choix.
echo "  2 = une idee" # Deuxieme choix.
read -r -p "Ton choix (1 ou 2) : " CHOIX # La reponse.
FORMULAIRE="bug.yml" # Par defaut : un bug.
[ "$CHOIX" = "2" ] && FORMULAIRE="idee.yml" # Ou une idee.
URL="https://github.com/Issoufsan/Odyssey/issues/new?template=$FORMULAIRE&testeur=${NOM^}&version=v${VJEU:-%3F}%20(mise%20a%20jour%20${VMAJ:-%3F})" # Le lien, champs pre-remplis.
xdg-open "$URL" >/dev/null 2>&1 || echo "Ouvre ce lien dans ton navigateur : $URL" # Ouvre le navigateur (sinon, affiche le lien).
