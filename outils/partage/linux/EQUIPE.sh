#!/usr/bin/env bash
# EQUIPE.sh (testeur) : ouvre le site de l'equipe (TABLEAU_EQUIPE.html), dans Chrome, Chromium ou Edge.
# Son onglet Mes rapports ecrit dans rapports/<ton prenom>.md et rapports_medias/<ton prenom>/ ; ensuite lance Envoyer_rapport.sh.
cd "$(dirname "$0")" || exit 1 # Va dans le dossier du jeu.
PAGE="$PWD/TABLEAU_EQUIPE.html" # Le site, dans le dossier du jeu.
if [ ! -f "$PAGE" ]; then # Page absente : jeu pas a jour.
	echo "Le site de l'equipe est introuvable. Lance d'abord Mettre_a_jour.sh, puis recommence." # Explication.
	exit 1 # Arret.
fi
for NAVIGATEUR in google-chrome google-chrome-stable chromium chromium-browser microsoft-edge; do # Les navigateurs qui savent ecrire des fichiers.
	if command -v "$NAVIGATEUR" >/dev/null 2>&1; then # Installe ?
		"$NAVIGATEUR" "$PAGE" >/dev/null 2>&1 & # On l'ouvre, sans bloquer le terminal.
		exit 0 # Fini.
	fi
done
echo "Chrome, Chromium ou Edge est conseille (l'onglet Mes rapports ecrit ton rapport tout seul). Ouverture avec le navigateur par defaut." # Secours.
xdg-open "$PAGE" >/dev/null 2>&1 & # Navigateur par defaut : mode secours (copier le texte).
