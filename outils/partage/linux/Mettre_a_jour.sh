#!/bin/bash
# Mettre_a_jour.sh (testeur) : prend la derniere version STABLE et remet a jour TOUS tes boutons.
# Ton rapport n'est jamais efface.

ICI="$(cd "$(dirname "$0")" && pwd)" # Trouve le dossier contenant ce script.
cd "$ICI" || exit 1 # Se place dans ce dossier.
# (Lance depuis outils/partage/linux ? On remonte au dossier du jeu.)
if [ -f "../../../project.godot" ]; then # Verifie si le script a ete lance depuis outils/partage.
	cd "$ICI/../../.." || exit 1 # Remonte a la racine du jeu.
fi
BOUTON="Mettre_a_jour" # Nom du bouton ecrit dans journal_boutons.txt.
JOURNAL="$PWD/journal_boutons.txt" # Chemin du journal local.

erreur() { # Affiche le message d'erreur et attend avant de fermer.
	echo "" # Ligne vide pour aerer.
	echo "Si tu ne comprends pas le probleme : envoie a Issouf une photo de cette fenetre" # Demande une capture de l'erreur.
	echo "ET le fichier journal_boutons.txt (dans ce dossier)." # Demande aussi le journal local.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
	exit 1 # Quitte avec un code d'erreur.
}

if ! command -v git >/dev/null 2>&1; then # Verifie que Git est installe.
	echo "[ERREUR] Git n'est pas installe : sudo apt install git (ou ton gestionnaire de paquets)." # Indique comment installer Git sous Linux.
	erreur # Arrete en erreur.
fi

# 1) Range ton rapport (anciennes et nouvelles versions), puis remet le reste comme a l'origine.
git config user.name >/dev/null 2>&1 || git config user.name "testeur" # Assure qu'un nom Git existe pour le commit brouillon.
git config user.email >/dev/null 2>&1 || git config user.email "testeur@testeur.odyssey" # Assure qu'un e-mail Git existe.
if [ -f ".git/MERGE_HEAD" ]; then # Si une fusion est restee bloquee.
	git merge --abort >> "$JOURNAL" 2>&1 || true # Annule la fusion bloquee.
fi
if [ -f ".git/index.lock" ]; then # Si un verrou Git est reste apres un plantage.
	rm -f ".git/index.lock" >> "$JOURNAL" 2>&1 || true # Supprime le verrou oublie.
fi
git add rapports rapports_medias >> "$JOURNAL" 2>&1 || true # Ajoute tous les rapports et captures avant nettoyage.
git diff --cached --quiet || git commit -q -m "Rapport d'un testeur (brouillon)" >> "$JOURNAL" 2>&1 || true # Sauvegarde les changements de rapports.
git reset -q --hard HEAD >> "$JOURNAL" 2>&1 || true # Remet le reste du projet dans son etat d'origine.

if [ -f "outils/partage/linux/Acces.sh" ] && ! bash "outils/partage/linux/Acces.sh"; then # Mise a jour en attente ? (la cle envoyee par Issouf est lue dans CE fichier)
	read -r -p "Appuie sur Entree pour fermer..." _ || true # Laisse le temps de lire.
	exit 0 # Le jeu actuel reste jouable avec Jouer.sh.
fi
echo "Mise a jour..." # Informe le testeur que le telechargement commence.
if ! git pull -q --no-rebase --no-edit origin stable >> "$JOURNAL" 2>&1; then # Recupere la derniere version stable.
	if [ -f ".git/MERGE_HEAD" ]; then # Si la fusion a echoue.
		git merge --abort >> "$JOURNAL" 2>&1 || true # Annule la fusion.
	fi
	echo "[ERREUR] Mise a jour impossible : Internet ? acces GitHub ?" # Signale l'echec du telechargement.
	erreur # Arrete en erreur.
fi

# 2) Controles et prenom (demande une seule fois).
if ! source "outils/partage/linux/Verifier.sh"; then # Execute les verifications communes et retrouve NOM.
	erreur # Arrete si Verifier.sh echoue.
fi

# 3) Remet a jour les boutons et le guide.
for FICHIER in Jouer.sh Envoyer_rapport.sh LISEZ-MOI_TESTEUR.md EQUIPE.sh; do # Liste les fichiers a actualiser a la racine.
	SOURCE="outils/partage/linux/$FICHIER"; [ "$FICHIER" = "LISEZ-MOI_TESTEUR.md" ] && SOURCE="outils/partage/$FICHIER"; cp -f "$SOURCE" "$FICHIER" >/dev/null 2>&1 || true # Copie chaque fichier depuis outils/partage/.
done
chmod +x Jouer.sh Envoyer_rapport.sh EQUIPE.sh >/dev/null 2>&1 || true # Rend les scripts copies executables.
rm -f Mon_rapport.sh 2>/dev/null || true # L'ancien bouton (11/12), remplace par EQUIPE.sh.

echo "" # Ligne vide avant la confirmation.
echo "Tout est a jour, $NOM ! Ton rapport : rapports/$NOM.md. Lance bash Jouer.sh pour jouer." # Confirme que la mise a jour est finie.

# 4) Ancien nom du dossier (Odyssey_Collab) : on le renomme Odyssey_Stable, comme les nouvelles installations.
DOSSIER_ACTUEL=$(basename "$PWD") # Recupere le nom du dossier courant.
PARENT=$(dirname "$PWD") # Recupere le chemin du dossier parent.
if [ "$DOSSIER_ACTUEL" = "Odyssey_Collab" ] && [ ! -e "$PARENT/Odyssey_Stable" ]; then # Si on est encore dans Odyssey_Collab et que Odyssey_Stable n'existe pas.
	echo "" # Ligne vide pour aerer.
	echo "Le dossier du jeu va s'appeler Odyssey_Stable (au lieu de Odyssey_Collab)." # Previent du renommage.
	echo "Ferme le jeu et les fenetres ouvertes sur ce dossier, puis appuie sur Entree." # Demande de fermer le jeu avant renommage.
	read -r _ || true # Attend la confirmation du testeur.
	echo "renommage Odyssey_Collab -> Odyssey_Stable" >> "$JOURNAL" # Note le renommage dans le journal.
	(cd "$PARENT" && sleep 3 && mv Odyssey_Collab Odyssey_Stable) >/dev/null 2>&1 & # Renomme le dossier juste apres la fermeture du script.
	exit 0 # Quitte immediatement pour laisser le renommage se faire.
fi

read -r -p "Appuie sur Entree pour continuer..." _ || true # Attend avant de fermer la fenetre.
exit 0 # Termine avec succes.
