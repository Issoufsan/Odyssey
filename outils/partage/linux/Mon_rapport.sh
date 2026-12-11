#!/usr/bin/env bash
# Mon_rapport.sh (testeur) : ouvre la page pour ecrire ton rapport, dans Chrome, Chromium ou Edge.
# La page ecrit dans rapports/<ton prenom>.md et rapports_medias/<ton prenom>/ ; ensuite lance Envoyer_rapport.sh.
cd "$(dirname "$0")" || exit 1 # Va dans le dossier du jeu.
PAGE="$PWD/outils/partage/rapport/Mon_rapport.html" # La page, dans le dossier du jeu.
if [ ! -f "$PAGE" ]; then # Page absente : jeu pas a jour.
	echo "La page du rapport est introuvable. Lance d'abord Mettre_a_jour.sh, puis recommence." # Explication.
	exit 1 # Arret.
fi
for NAVIGATEUR in google-chrome google-chrome-stable chromium chromium-browser microsoft-edge; do # Les navigateurs qui savent ecrire des fichiers.
	if command -v "$NAVIGATEUR" >/dev/null 2>&1; then # Installe ?
		"$NAVIGATEUR" "$PAGE" >/dev/null 2>&1 & # On l'ouvre, sans bloquer le terminal.
		exit 0 # Fini.
	fi
done
echo "Chrome, Chromium ou Edge est conseille (la page ecrit ton rapport toute seule). Ouverture avec le navigateur par defaut." # Secours.
xdg-open "$PAGE" >/dev/null 2>&1 & # Navigateur par defaut : mode secours (copier le texte).
