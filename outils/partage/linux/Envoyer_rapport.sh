#!/bin/bash
# Envoyer_rapport.sh (testeur) : envoie TON rapport (rapports/<ton prenom>.md + tes images) a l'equipe.
# Ecris dans ton fichier, ENREGISTRE-le (Ctrl+S), puis lance ce bouton. Il n'envoie rien d'autre.

ICI="$(cd "$(dirname "$0")" && pwd)" # Trouve le dossier du jeu contenant ce script.
cd "$ICI" || exit 1 # Se place dans le dossier du jeu.
BOUTON="Envoyer_rapport" # Nom du bouton ecrit dans journal_boutons.txt.

rien() { # Previent quand aucune modification n'est a envoyer.
	echo "" # Ligne vide pour aerer.
	echo "Rien de nouveau a envoyer : as-tu bien ENREGISTRE rapports/$NOM.md (Ctrl+S) apres avoir ecrit ?" # Rappelle d'enregistrer le fichier.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
	exit 1 # Quitte sans rien envoyer.
}

erreur() { # Affiche le message d'erreur et attend avant de fermer.
	echo "" # Ligne vide pour aerer.
	echo "Si tu ne comprends pas le probleme : envoie a Issouf une photo de cette fenetre" # Demande une capture de l'erreur.
	echo "ET le fichier journal_boutons.txt (dans ce dossier)." # Demande aussi le journal local.
	read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
	exit 1 # Quitte avec un code d'erreur.
}

echo "[1/5] Verifications..." # Etape 1 : controles et reparations Git.
if ! source "outils/partage/linux/Verifier.sh"; then # Execute les verifications communes.
	erreur # Arrete si Verifier.sh echoue.
fi

echo "[2/5] Verification de tes images..." # Etape 2 : controle de la taille des medias.
# GitHub refuse les fichiers de plus de 100 Mo : on bloque a 90 Mo, avec une explication.
TROP_GROS="" # Drapeau indiquant si un fichier depasse 90 Mo.
if [ -d "rapports_medias/$NOM" ]; then # Si le dossier de medias du testeur existe.
	for FICHIER in "rapports_medias/$NOM/"*; do # Parcourt chaque fichier de ce dossier.
		[ -f "$FICHIER" ] || continue # Ignore les sous-dossiers ou le motif vide.
		TAILLE=$(stat -c%s "$FICHIER" 2>/dev/null || wc -c < "$FICHIER") # Recupere la taille en octets.
		if [ "$TAILLE" -gt 90000000 ]; then # Verifie si la taille depasse 90 Mo.
			echo "     [TROP GROS] $(basename "$FICHIER") : plus de 90 Mo. Fais une video plus courte, ou une capture." # Explique quel fichier bloque.
			TROP_GROS="1" # Marque qu'au moins un fichier est trop gros.
		fi
	done
fi
if [ -n "$TROP_GROS" ]; then # Si un fichier est trop volumineux.
	erreur # Arrete l'envoi.
fi

DOSSIER_JOURNAUX="rapports_medias/$NOM/journaux" # Dossier cible pour les journaux d'erreurs du jeu.
NB_JOURNAUX=0 # Compteur des journaux d'erreurs copies lors de cet envoi.
for TEMPS in "$HOME/.local/share/godot/app_userdata/Odyssey/temps_jeu.json" "$HOME/.var/app/org.godotengine.Godot/data/godot/app_userdata/Odyssey/temps_jeu.json"; do # Le temps de jeu (compte par le jeu), joint au rapport.
	[ -f "$TEMPS" ] && mkdir -p "rapports_medias/$NOM" && cp -f "$TEMPS" "rapports_medias/$NOM/temps_jeu.json" # Copie le fichier trouve.
done
for DOSSIER_LOGS in "$HOME/.local/share/godot/app_userdata/Odyssey/logs" "$HOME/.var/app/org.godotengine.Godot/data/godot/app_userdata/Odyssey/logs"; do # Parcourt les dossiers de journaux Godot (natif puis Flatpak).
	[ -d "$DOSSIER_LOGS" ] || continue # Passe au dossier suivant si celui-ci est absent.
	for FICHIER_LOG in "$DOSSIER_LOGS/"*.log; do # Parcourt les fichiers .log du dossier.
		[ -f "$FICHIER_LOG" ] || continue # Ignore les sous-dossiers ou le motif non developpe.
		if grep -qiE 'ERROR|crash' "$FICHIER_LOG" 2>/dev/null; then # Verifie si le journal contient ERROR ou crash (insensible a la casse).
			mkdir -p "$DOSSIER_JOURNAUX" >> "$JOURNAL" 2>&1 || true # Cree le dossier cible seulement si un journal est a joindre.
			NOM_LOG=$(basename "$FICHIER_LOG") # Recupere le nom du fichier journal.
			if [ "$NOM_LOG" = "godot.log" ]; then # Pour le journal de la derniere session Godot.
				if cp -f "$FICHIER_LOG" "$DOSSIER_JOURNAUX/derniere_partie.log" 2>/dev/null; then # Copie en ecrasant derniere_partie.log.
					NB_JOURNAUX=$((NB_JOURNAUX + 1)) # Incremente le compteur de journaux joints.
				fi # Fin de la copie de godot.log.
			elif [ ! -e "$DOSSIER_JOURNAUX/$NOM_LOG" ]; then # Pour les autres journaux pas encore presents.
				if cp "$FICHIER_LOG" "$DOSSIER_JOURNAUX/$NOM_LOG" 2>/dev/null; then # Copie en gardant le nom d'origine.
					NB_JOURNAUX=$((NB_JOURNAUX + 1)) # Incremente le compteur de journaux joints.
				fi # Fin de la copie d'un autre journal.
			fi # Fin du choix selon le nom du journal.
		fi # Fin du test ERROR ou crash.
	done # Fin de la boucle sur les fichiers .log.
done # Fin de la boucle sur les dossiers logs de Godot.
if [ "$NB_JOURNAUX" -gt 0 ]; then # Si au moins un journal d'erreur a ete joint.
	echo "Journaux d erreurs du jeu joints : $NB_JOURNAUX" # Affiche le message court au testeur.
	echo "journaux joints : $NB_JOURNAUX" >> "$JOURNAL" # Note l'ajout dans journal_boutons.txt.
fi # Fin de l'affichage du bilan des journaux.

echo "[3/5] Enregistrement de ton rapport..." # Etape 3 : commit local du rapport.
git add "rapports/$NOM.md" "rapports_medias/$NOM" >> "$JOURNAL" 2>&1 || true # Ajoute le rapport et les medias du testeur.
# Deja envoye ? On compare avec ce qui est deja sur GitHub (ta branche, sinon la version stable).
BASE="origin/stable" # Branche de comparaison par defaut.
if git rev-parse -q --verify "origin/rapports-$NOM" >/dev/null 2>&1; then # Si la branche du testeur existe deja sur origin.
	BASE="origin/rapports-$NOM" # Compare plutot par rapport a sa branche.
fi
if git diff --cached --quiet && ! git log "$BASE..HEAD" --oneline 2>/dev/null | grep -q .; then # Si rien n'est modifie ni en attente d'envoi.
	rien # Informe le testeur et s'arrete.
fi
if ! git diff --cached --quiet; then # S'il y a des changements indexes a enregistrer.
	VJEU=$(sed -n 's/^jeu=//p' VERSION.txt 2>/dev/null | tr -d '\r'); VMAJ=$(sed -n 's/^maj=//p' VERSION.txt 2>/dev/null | tr -d '\r') # La version du jeu, notee dans l'envoi.
	if ! git commit -q -m "Rapport de $NOM (v${VJEU:-?}, mise a jour ${VMAJ:-?})" >> "$JOURNAL" 2>&1; then # Cree le commit du rapport (avec la version).
		echo "[ERREUR] Le rapport n'a pas pu etre enregistre." # Signale l'echec du commit.
		erreur # Arrete en erreur.
	fi
fi
# Remet les autres fichiers comme a l'origine (ton rapport est deja enregistre, il ne risque rien).
git reset -q --hard HEAD >> "$JOURNAL" 2>&1 || true # Nettoie les fichiers hors rapport.

echo "[4/5] Connexion a GitHub..." # Etape 4 : verification reseau et recuperation des reponses.
if ! git ls-remote -q origin stable >> "$JOURNAL" 2>&1; then # Verifie que GitHub repond.
	echo "[ERREUR] GitHub ne repond pas : verifie Internet, et que tu es connecte a ton compte GitHub. Ton rapport est garde : relance ce bouton plus tard." # Rassure et explique.
	erreur # Arrete en erreur.
fi
# Prend les reponses de l'equipe (dans ton fichier, les deux textes sont gardes).
if ! bash "outils/partage/linux/Acces.sh"; then # Mise a jour en attente (Acces.sh) : le rapport part quand meme, sans mettre a jour.
	true # Rien a faire.
elif ! git pull -q --no-rebase --no-edit origin stable >> "$JOURNAL" 2>&1; then # Recupere la branche stable.
	if [ -f ".git/MERGE_HEAD" ]; then # Si la fusion a echoue.
		git merge --abort >> "$JOURNAL" 2>&1 || true # Annule la fusion pour ne pas bloquer l'envoi.
	fi
fi

echo "[5/5] Envoi..." # Etape 5 : envoi sur la branche du testeur.
if ! git push -q origin "HEAD:rapports-$NOM" >> "$JOURNAL" 2>&1; then # Tente d'envoyer le rapport sur GitHub.
	# Le plus souvent : quelqu'un a envoye juste avant, ou la copie de GitHub a change. On reessaie une fois.
	git fetch -q origin >> "$JOURNAL" 2>&1 || true # Recupere l'etat distant.
	git merge -q --no-edit "origin/rapports-$NOM" >> "$JOURNAL" 2>&1 || git merge --abort >> "$JOURNAL" 2>&1 || true # Fusionne l'historique distant si possible.
	if ! git push -q origin "HEAD:rapports-$NOM" >> "$JOURNAL" 2>&1; then # Reessaie l'envoi apres mise a jour.
		echo "[ERREUR] Envoi refuse : as-tu accepte l'invitation GitHub ? Ton rapport est garde : relance ce bouton plus tard." # Explique l'echec d'envoi.
		erreur # Arrete en erreur.
	fi
fi

echo "" # Ligne vide avant la confirmation.
echo "Rapport envoye, merci $NOM ! Tu verras les reponses dans ton fichier et dans TABLEAU_EQUIPE.html." # Confirme l'envoi reussi.
echo "envoi reussi" >> "$JOURNAL" # Note la reussite dans le journal.
read -r -p "Appuie sur Entree pour continuer..." _ || true # Laisse le temps de lire.
exit 0 # Termine avec succes.
