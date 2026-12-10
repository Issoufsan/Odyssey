#!/bin/bash
# Ecran.sh : l'affichage des boutons des testeurs (couleurs, grand titre ODYSSEY), 10/12. A charger avec « source ».
# ecran_grand : le grand titre et la bienvenue (premier lancement) ; ecran_petit : le bandeau du haut ;
# ecran_etape N texte ; ecran_ok texte ; ecran_alerte texte (le jeu attendra une touche) ; ecran_erreur texte ;
# ecran_attendre texte : attend Entree.
ECRAN="outils/partage/ecran" # Les textes et le dessin.
ecran_prenom() { local p; p=$(git config odyssey.nom 2>/dev/null || true); p=${p:-testeur}; echo "${p^}"; } # Abd (majuscule).
ecran_grand() { # Le grand titre (premier lancement).
	clear 2>/dev/null || true # Ecran propre.
	printf '\033[93m'; cat "$ECRAN/titre.txt"; printf '\033[0m\n' # Le titre, en or.
	printf '\033[1m   Salut %s !\033[0m\n' "$(ecran_prenom)" # Bonjour.
	cat "$ECRAN/bienvenue_linux.txt"; cat "$ECRAN/barre.txt" # La bienvenue.
	ecran_attendre "Appuie sur Entree pour commencer" # Page 1 (10/12) : le logo reste jusqu'a Entree.
	ecran_petit # Puis les etapes, sur un ecran propre.
}
ecran_petit() { # Le bandeau du haut, a chaque lancement.
	clear 2>/dev/null || true # Ecran propre.
	local jeu maj; jeu=$(sed -n 's/^jeu=//p' VERSION.txt 2>/dev/null | tr -d '\r'); maj=$(sed -n 's/^maj=//p' VERSION.txt 2>/dev/null | tr -d '\r') # La version.
	printf '\033[93m'; cat "$ECRAN/barre.txt" # Barre du haut.
	printf '     O  D  Y  S  S  E  Y\033[0m\033[90m           version %s  -  mise a jour %s\033[0m\n' "${jeu:-?}" "${maj:-?}" # Titre et version.
	printf '     Salut %s !\n\033[93m' "$(ecran_prenom)"; cat "$ECRAN/barre.txt"; printf '\033[0m\n' # Bonjour et barre du bas.
}
ecran_etape() { printf '\033[96m  [%s/4]\033[0m %s\n' "$1" "$2"; } # Une etape.
ecran_ok() { printf '\033[92m         OK\033[0m  %s\n' "$1"; } # Tout va bien.
ecran_alerte() { printf '\033[93m   /!\\ %s\033[0m\n' "$1"; A_LIRE=1; } # A lire : le jeu attendra.
ecran_erreur() { printf '\033[91m   [ERREUR] %s\033[0m\n' "$1"; } # Un probleme.
ecran_suivant() { ecran_attendre "Appuie sur Entree pour continuer"; ecran_petit; } # Fin d'une page (nouveautes...) : Entree, puis ecran propre.
ecran_attendre() { printf '\n\033[93m   >> %s <<\033[0m' "$1"; read -r _ || true; echo ""; } # Attend Entree.
