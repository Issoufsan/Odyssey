#!/bin/bash
# Verifier.sh : controles faits AVANT chaque bouton du testeur (appele par Jouer, Envoyer_rapport, Mettre_a_jour).
# Il repare tout seul les problemes connus. S'il ne peut pas continuer : il explique et renvoie le code 1.
# Tout est note dans journal_boutons.txt (a envoyer a Issouf si un bouton ne marche pas).

JOURNAL="$PWD/journal_boutons.txt" # Chemin du journal local dans le dossier du jeu.
printf '\n===== %s : %s =====\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${BOUTON:-Manuel}" >> "$JOURNAL" # Ajoute une entete datee dans le journal.

# 1) Git est-il installe ?
if ! command -v git >/dev/null 2>&1; then # Verifie la presence de la commande git.
	echo "[ERREUR] Git n'est pas installe : sudo apt install git (ou ton gestionnaire de paquets)." # Affiche la commande d'installation Linux.
	echo "git absent" >> "$JOURNAL" # Note l'absence de git dans le journal.
	return 1 2>/dev/null || exit 1 # Retourne une erreur au script appelant.
fi

# 2) Sommes-nous bien dans le dossier du jeu ?
if [ ! -f "project.godot" ]; then # Verifie que project.godot est present ici.
	echo "[ERREUR] Ce bouton doit etre dans le dossier du jeu, a cote de project.godot." # Explique ou doit se trouver le script.
	echo "pas dans le dossier du jeu : $PWD" >> "$JOURNAL" # Note le mauvais dossier dans le journal.
	return 1 2>/dev/null || exit 1 # Retourne une erreur au script appelant.
fi

# 3) Git refuse parfois un dossier cree par un autre compte ("dubious ownership") : on l'autorise.
git rev-parse --git-dir >/dev/null 2>&1 || git config --global --add safe.directory "$PWD" >> "$JOURNAL" 2>&1 || true # Autorise ce dossier si Git le bloque.
if ! git rev-parse --git-dir >/dev/null 2>&1; then # Verifie qu'il s'agit bien d'un depot Git valide.
	echo "[ERREUR] Ce dossier n'est pas une copie Git du jeu : relance Installer.sh." # Demande de reinstaller proprement.
	echo "pas un depot git" >> "$JOURNAL" # Note le probleme dans le journal.
	return 1 2>/dev/null || exit 1 # Retourne une erreur au script appelant.
fi

# 4) Une operation coupee en plein milieu (fenetre fermee, PC eteint) bloque Git : on l'annule.
if [ -f ".git/MERGE_HEAD" ]; then # Si une fusion Git est restee bloquee.
	echo "Reparation : fusion interrompue annulee." # Informe le testeur de la reparation.
	git merge --abort >> "$JOURNAL" 2>&1 || true # Annule la fusion interrompue.
fi
if [ -e ".git/rebase-merge" ]; then # Si un rebase interactif est reste bloque.
	echo "Reparation : operation interrompue annulee." # Informe le testeur de la reparation.
	git rebase --abort >> "$JOURNAL" 2>&1 || true # Annule le rebase bloque.
fi
if [ -e ".git/rebase-apply" ]; then # Si une application de patch Git est restee bloquee.
	echo "Reparation : operation interrompue annulee." # Informe le testeur de la reparation.
	git rebase --abort >> "$JOURNAL" 2>&1 || true # Annule l'operation bloquee.
fi
if [ -f ".git/index.lock" ]; then # Si un fichier verrou Git est reste apres un plantage.
	echo "Reparation : verrou de Git oublie supprime." # Informe le testeur de la reparation.
	rm -f ".git/index.lock" >> "$JOURNAL" 2>&1 || true # Supprime le verrou oublie.
fi

# 5) Qui es-tu ? (demande une seule fois, puis retenu)
source "outils/partage/linux/Mon_nom.sh" || true # Charge le prenom du testeur dans NOM.
if [ -z "${NOM:-}" ]; then # Si aucun prenom valide n'a ete obtenu.
	echo "prenom non reconnu" >> "$JOURNAL" # Note l'echec dans le journal.
	return 1 2>/dev/null || exit 1 # Retourne une erreur au script appelant.
fi
echo "testeur : $NOM" >> "$JOURNAL" # Note le prenom du testeur dans le journal.

# 6) Le tableau commun est en lecture seule : on efface les changements faits dedans.
git checkout -- TABLEAU_EQUIPE.md TABLEAU_EQUIPE.html >/dev/null 2>&1 || true # Remet le tableau commun a son etat d'origine.
return 0 2>/dev/null || exit 0 # Termine avec succes.
