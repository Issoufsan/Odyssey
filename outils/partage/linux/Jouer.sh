#!/bin/bash
# Jouer.sh (testeur) : met le jeu a jour avec la derniere version STABLE, puis le lance.
# Ne s'arrete jamais sans explication : en cas de souci, on joue avec la version deja la.
# Affichage (10/12) : grand titre au premier lancement, bandeau ensuite ; si quelque chose est a lire
# (nouveautes, mise a jour en attente, reparation...), le jeu attend Entree avant de se lancer.

ICI="$(cd "$(dirname "$0")" && pwd)" # Trouve le dossier du jeu contenant ce script.
cd "$ICI" || exit 1 # Se place dans le dossier du jeu.
BOUTON="Jouer" # Nom du bouton ecrit dans journal_boutons.txt.
A_LIRE="" # Quelque chose a lire avant de lancer le jeu ?
source "outils/partage/linux/Ecran.sh" # L'affichage (couleurs, grand titre).

erreur() { # Affiche le message d'erreur et attend avant de fermer.
	echo "" # Ligne vide pour aerer.
	echo "Le jeu n'a pas pu etre lance. Si tu ne comprends pas pourquoi : envoie a Issouf" # Explique quoi envoyer pour aider.
	echo "une photo de cette fenetre ET le fichier journal_boutons.txt (dans ce dossier)." # Demande aussi le journal local.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
	exit 1 # Quitte avec un code d'erreur.
}

if [ -z "$(git config odyssey.premier 2>/dev/null)" ]; then ecran_grand; else ecran_petit; fi # Premier lancement : le grand titre.
ecran_etape 1 "Verifications..." # Etape 1 : controles et reparations Git.
if ! source "outils/partage/linux/Verifier.sh"; then # Execute les verifications communes.
	erreur # Arrete si Verifier.sh echoue.
fi

ecran_etape 2 "Mise a jour du jeu..." # Etape 2 : recuperation de la derniere version stable.
# Range ton rapport (pour ne jamais le perdre), puis remet les autres fichiers comme a l'origine
# (Godot en modifie parfois tout seul, et ca bloquait la mise a jour).
git add "rapports/$NOM.md" "rapports_medias/$NOM" >> "$JOURNAL" 2>&1 || true # Prepare les modifications du rapport du testeur.
git diff --cached --quiet || git commit -q -m "Rapport de $NOM (brouillon)" >> "$JOURNAL" 2>&1 || true # Enregistre le brouillon localement.
git reset -q --hard HEAD >> "$JOURNAL" 2>&1 || true # Remet les autres fichiers du jeu dans leur etat propre.
if ! bash "outils/partage/linux/Acces.sh"; then # Mise a jour en attente ? (nouvelle version, aucun rapport pendant la precedente, 10/12)
	ecran_suivant # Le message est une page a lire : Entree pour continuer.
elif git pull -q --no-rebase --no-edit origin stable >> "$JOURNAL" 2>&1; then # Telecharge les nouveautes de la branche stable.
	ecran_ok "A jour." # Confirme que le jeu est a jour.
	source "outils/partage/linux/Relancer_si_nouveau.sh" # Jouer.sh a change avec cette mise a jour ? Il redemarre tout seul (11/12).
else
	[ -f ".git/MERGE_HEAD" ] && git merge --abort >> "$JOURNAL" 2>&1 # Annule une fusion inachevee.
	ecran_alerte "Pas de mise a jour cette fois : Internet ou GitHub ne repond pas. On joue avec la version actuelle." # Continue quand meme.
fi

# Remet a jour les autres boutons et le guide (Jouer.sh lui-meme : par Verifier.sh).
for FICHIER in Envoyer_rapport.sh Mettre_a_jour.sh LISEZ-MOI_TESTEUR.md EQUIPE.sh; do # Liste les fichiers a actualiser.
	SOURCE="outils/partage/linux/$FICHIER"; [ "$FICHIER" = "LISEZ-MOI_TESTEUR.md" ] && SOURCE="outils/partage/$FICHIER"; cp -f "$SOURCE" "$FICHIER" >/dev/null 2>&1 || true # Copie la version a jour a la racine.
done
chmod +x Envoyer_rapport.sh Mettre_a_jour.sh EQUIPE.sh >/dev/null 2>&1 || true # Garde les droits d'execution sur les scripts copies.
rm -f Mon_rapport.sh 2>/dev/null || true # L'ancien bouton (11/12), remplace par EQUIPE.sh.

source "outils/partage/linux/Nouveautes.sh" || true # Nouvelle version ? Ce qui a change pour toi (le jeu attendra Entree).
ecran_etape 3 "Recherche de Godot 4.7..." # Etape 3 : recherche de Godot sous Linux.
COMMANDE_GODOT=() # Tableau contenant la commande Godot trouvee.
if command -v godot >/dev/null 2>&1; then # Cherche d'abord la commande godot dans le PATH.
	COMMANDE_GODOT=("godot") # Utilise l'executable godot.
elif command -v godot4 >/dev/null 2>&1; then # Sinon cherche la commande godot4 dans le PATH.
	COMMANDE_GODOT=("godot4") # Utilise l'executable godot4.
elif command -v flatpak >/dev/null 2>&1 && flatpak info org.godotengine.Godot >/dev/null 2>&1; then # Sinon cherche le Flatpak officiel de Godot.
	COMMANDE_GODOT=("flatpak" "run" "org.godotengine.Godot") # Utilise Godot via Flatpak.
fi
if [ "${#COMMANDE_GODOT[@]}" -eq 0 ]; then # Si aucun Godot n'a ete trouve.
	ecran_erreur "Godot 4.7 introuvable. Installe Godot 4.7 depuis https://godotengine.org (commande godot ou godot4) ou via Flatpak : flatpak install flathub org.godotengine.Godot" # Explique comment installer Godot sous Linux.
	echo "godot introuvable" >> "$JOURNAL" # Note l'absence de Godot dans le journal.
	erreur # Arrete avec le message d'aide.
fi
ecran_ok "Godot trouve." # Godot est la.
echo "godot : ${COMMANDE_GODOT[*]}" >> "$JOURNAL" # Note dans le journal la commande Godot utilisee.

ecran_etape 4 "Preparation du jeu..." # Etape 4 : import des ressources.
if [ ! -d "$ICI/.godot/imported" ]; then # Si les ressources n'ont jamais ete importees ici.
	ecran_alerte "PREMIERE FOIS : preparation des images et des sons, 5 a 10 minutes. NE FERME PAS cette fenetre." # Previent que le premier import est long.
fi
"${COMMANDE_GODOT[@]}" --headless --path "$ICI" --editor --quit >> "$JOURNAL" 2>&1 || true # Prepare le jeu (sorties dans le journal).
ecran_ok "Pret !" # Tout est pret.
git config odyssey.premier oui # Le grand titre ne revient plus.
[ -n "$A_LIRE" ] && ecran_attendre "Tout est pret. Lis ce qui est au-dessus, puis appuie sur Entree pour lancer le jeu" # Le temps de lire.
echo "" # Ligne vide.
echo "  Lancement d'Odyssey. Bon jeu !" # Souhaite bon jeu au testeur.
nohup "${COMMANDE_GODOT[@]}" --path "$ICI" >/dev/null 2>&1 & # Lance le jeu detache du terminal.
sleep 3 # Laisse un court delai pour voir demarrer le jeu.
exit 0 # Termine le lanceur avec succes.
