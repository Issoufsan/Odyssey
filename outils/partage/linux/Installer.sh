#!/bin/bash
# Installer.sh : a lancer UNE fois par le testeur, dans le dossier ou il veut le jeu (bash Installer.sh).
# Il cree le dossier "Odyssey_Stable" (la version du jeu qui a passe tous les tests).

ICI="$(cd "$(dirname "$0")" && pwd)" # Trouve le dossier contenant ce script.
cd "$ICI" || exit 1 # Se place dans ce dossier.
DOSSIER="$ICI/Odyssey_Stable" # Chemin du dossier du jeu a creer.

erreur() { # Affiche le message d'aide en cas d'echec puis attend la touche Entree.
	echo "" # Ligne vide pour aerer l'affichage.
	echo "Si tu ne comprends pas le probleme : envoie une photo de cette fenetre a Issouf." # Indique quoi faire au testeur.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire le message.
	exit 1 # Quitte avec un code d'erreur.
}

echo "[1/4] Verifications..." # Etape 1 : controles de depart.
if ! command -v git >/dev/null 2>&1; then # Verifie si Git est installe sur la machine.
	echo "[ERREUR] Git n'est pas installe : sudo apt install git (ou ton gestionnaire de paquets), puis relance ce fichier." # Indique comment installer Git sous Linux.
	erreur # Termine en erreur.
fi
if [ -f "$DOSSIER/project.godot" ]; then # Verifie si le jeu est deja installe ici.
	echo "Le jeu est deja installe ici : ouvre le dossier Odyssey_Stable et lance bash Jouer.sh." # Indique comment lancer le jeu.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire le message.
	exit 0 # Termine sans erreur.
fi
if [ -e "$DOSSIER" ]; then # Si un dossier Odyssey_Stable existe deja mais sans project.godot.
	echo "[ERREUR] Un dossier Odyssey_Stable existe deja ici, mais il est incomplet : supprime-le, puis relance ce fichier." # Demande de nettoyer le dossier incomplet.
	erreur # Termine en erreur.
fi

echo "[2/4] Connexion a GitHub (une invite peut te demander de te connecter)..." # Etape 2 : test d'acces a GitHub.
if ! git ls-remote -q https://github.com/Issoufsan/Odyssey.git stable >/dev/null 2>&1; then # Teste la connexion a la branche stable sur GitHub.
	echo "[ERREUR] Acces refuse : as-tu accepte l'invitation GitHub (e-mail) et connecte ton compte ? Verifie aussi Internet." # Explique les causes probables.
	erreur # Termine en erreur.
fi

echo "[3/4] Telechargement du jeu (quelques minutes)..." # Etape 3 : clonage du depot.
if ! git clone --branch stable https://github.com/Issoufsan/Odyssey.git "$DOSSIER"; then # Clone la branche stable dans Odyssey_Stable.
	echo "[ERREUR] Telechargement interrompu : supprime le dossier Odyssey_Stable, puis relance ce fichier." # Explique comment reprendre proprement.
	erreur # Termine en erreur.
fi

cd "$DOSSIER" || erreur # Entre dans le dossier du jeu telecharge.
echo "[4/4] Ton prenom..." # Etape 4 : configuration du prenom du testeur.
source "outils/partage/linux/Mon_nom.sh" || true # Demande ou retrouve le prenom dans NOM.
if [ -z "${NOM:-}" ]; then # Verifie que le prenom a bien ete defini.
	erreur # Termine en erreur si aucun prenom valide.
fi

for FICHIER in Jouer.sh Envoyer_rapport.sh LISEZ-MOI_TESTEUR.md Mettre_a_jour.sh; do # Liste les fichiers a copier a la racine du jeu.
	SOURCE="outils/partage/linux/$FICHIER"; [ "$FICHIER" = "LISEZ-MOI_TESTEUR.md" ] && SOURCE="outils/partage/$FICHIER"; cp -f "$SOURCE" "$FICHIER" # Copie chaque fichier depuis outils/partage/.
done
chmod +x Jouer.sh Envoyer_rapport.sh Mettre_a_jour.sh outils/partage/linux/*.sh # Rend les scripts Linux executables.

echo "" # Ligne vide avant le message de fin.
echo "Installe, $NOM ! Ouvre le dossier Odyssey_Stable, lis LISEZ-MOI_TESTEUR.md, puis lance : bash Jouer.sh" # Confirme la fin de l'installation.
read -r -p "Appuie sur Entree pour continuer..." _ || true # Attend avant de fermer la fenetre.
exit 0 # Termine avec succes.
