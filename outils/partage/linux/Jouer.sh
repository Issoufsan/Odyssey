#!/bin/bash
# Jouer.sh (testeur) : met le jeu a jour avec la derniere version STABLE, puis le lance.
# Ne s'arrete jamais sans explication : en cas de souci, on joue avec la version deja la.

ICI="$(cd "$(dirname "$0")" && pwd)" # Trouve le dossier du jeu contenant ce script.
cd "$ICI" || exit 1 # Se place dans le dossier du jeu.
BOUTON="Jouer" # Nom du bouton ecrit dans journal_boutons.txt.

erreur() { # Affiche le message d'erreur et attend avant de fermer.
	echo "" # Ligne vide pour aerer.
	echo "Le jeu n'a pas pu etre lance. Si tu ne comprends pas pourquoi : envoie a Issouf" # Explique quoi envoyer pour aider.
	echo "une photo de cette fenetre ET le fichier journal_boutons.txt (dans ce dossier)." # Demande aussi le journal local.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
	exit 1 # Quitte avec un code d'erreur.
}

echo "[1/4] Verifications..." # Etape 1 : controles et reparations Git.
if ! source "outils/partage/linux/Verifier.sh"; then # Execute les verifications communes.
	erreur # Arrete si Verifier.sh echoue.
fi

echo "[2/4] Mise a jour du jeu (derniere version stable)..." # Etape 2 : recuperation de la derniere version stable.
# Range ton rapport (pour ne jamais le perdre), puis remet les autres fichiers comme a l'origine
# (Godot en modifie parfois tout seul, et ca bloquait la mise a jour).
git add "rapports/$NOM.md" "rapports_medias/$NOM" >> "$JOURNAL" 2>&1 || true # Prepare les modifications du rapport du testeur.
git diff --cached --quiet || git commit -q -m "Rapport de $NOM (brouillon)" >> "$JOURNAL" 2>&1 || true # Enregistre le brouillon localement.
git reset -q --hard HEAD >> "$JOURNAL" 2>&1 || true # Remet les autres fichiers du jeu dans leur etat propre.
if ! bash "outils/partage/linux/Acces.sh"; then # Mise a jour en attente ? (nouvelle version, aucun rapport pendant la precedente, 10/12)
	read -r -p "Appuie sur Entree pour jouer a ta version actuelle..." _ || true # Laisse le temps de lire.
elif ! git pull -q --no-rebase --no-edit origin stable >> "$JOURNAL" 2>&1; then # Telecharge les nouveautes de la branche stable.
	if [ -f ".git/MERGE_HEAD" ]; then # Si la mise a jour a laisse une fusion inachevee.
		git merge --abort >> "$JOURNAL" 2>&1 || true # Annule cette fusion.
	fi
	echo "     Pas de mise a jour cette fois (Internet ? acces GitHub ?). On joue avec la version actuelle." # Rassure le testeur et continue.
else
	echo "     A jour." # Confirme que le jeu est a jour.
fi

# Remet a jour les autres boutons et le guide (Jouer.sh lui-meme : avec Mettre_a_jour.sh).
for FICHIER in Envoyer_rapport.sh Mettre_a_jour.sh LISEZ-MOI_TESTEUR.md; do # Liste les fichiers a actualiser.
	SOURCE="outils/partage/linux/$FICHIER"; [ "$FICHIER" = "LISEZ-MOI_TESTEUR.md" ] && SOURCE="outils/partage/$FICHIER"; cp -f "$SOURCE" "$FICHIER" >/dev/null 2>&1 || true # Copie la version a jour a la racine.
done
chmod +x Envoyer_rapport.sh Mettre_a_jour.sh >/dev/null 2>&1 || true # Garde les droits d'execution sur les scripts copies.

source "outils/partage/linux/Nouveautes.sh" || true # Nouvelle version ? On montre ce qui a change.
echo "[3/4] Recherche de Godot 4.7..." # Etape 3 : recherche de Godot sous Linux.
COMMANDE_GODOT=() # Tableau contenant la commande Godot trouvee.
if command -v godot >/dev/null 2>&1; then # Cherche d'abord la commande godot dans le PATH.
	COMMANDE_GODOT=("godot") # Utilise l'executable godot.
elif command -v godot4 >/dev/null 2>&1; then # Sinon cherche la commande godot4 dans le PATH.
	COMMANDE_GODOT=("godot4") # Utilise l'executable godot4.
elif command -v flatpak >/dev/null 2>&1 && flatpak info org.godotengine.Godot >/dev/null 2>&1; then # Sinon cherche le Flatpak officiel de Godot.
	COMMANDE_GODOT=("flatpak" "run" "org.godotengine.Godot") # Utilise Godot via Flatpak.
fi

if [ "${#COMMANDE_GODOT[@]}" -eq 0 ]; then # Si aucun Godot n'a ete trouve.
	echo "[ERREUR] Godot 4.7 introuvable. Installe Godot 4.7 depuis https://godotengine.org (commande godot ou godot4) ou via Flatpak : flatpak install flathub org.godotengine.Godot" # Explique comment installer Godot sous Linux.
	echo "godot introuvable" >> "$JOURNAL" # Note l'absence de Godot dans le journal.
	erreur # Arrete avec le message d'aide.
fi
echo "godot : ${COMMANDE_GODOT[*]}" >> "$JOURNAL" # Note dans le journal la commande Godot utilisee.

echo "[4/4] Preparation du jeu..." # Etape 4 : import des ressources et lancement.
if [ ! -d "$ICI/.godot/imported" ]; then # Si les ressources n'ont jamais ete importees ici.
	echo "     PREMIERE FOIS : preparation des images et des sons, 5 a 10 minutes." # Previent que le premier import est long.
	echo "     Des lignes vont defiler : c'est normal. NE FERME PAS cette fenetre." # Rassure le testeur.
	"${COMMANDE_GODOT[@]}" --headless --path "$ICI" --editor --quit || true # Lance l'import complet en mode sans fenetre.
else
	echo "     Quelques secondes..." # Previent que la verification sera rapide.
	"${COMMANDE_GODOT[@]}" --headless --path "$ICI" --editor --quit >> "$JOURNAL" 2>&1 || true # Actualise rapidement le cache des scripts.
fi

echo "Lancement d'Odyssey. Bon jeu, $NOM !" # Souhaite bon jeu au testeur.
nohup "${COMMANDE_GODOT[@]}" --path "$ICI" >/dev/null 2>&1 & # Lance le jeu detache du terminal.
sleep 3 # Laisse un court delai pour voir demarrer le jeu.
exit 0 # Termine le lanceur avec succes.
