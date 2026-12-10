#!/bin/sh
# gemini_compte.sh : quel compte Google utilise Gemini en ce moment, et son quota (10/12).
# Le compte PRINCIPAL d'Issouf (gros quota, celui qui fait le vrai travail) est le seul à suivre de près :
# son adresse est dans outils/gemini_compte_principal.txt (sur ce PC seulement, jamais sur GitHub : .gitignore).
# Les autres comptes = secondaires : petits quotas, pour remplacer le principal en attendant et alléger Claude.
# Quand c'est le principal, son quota et sa remise à zéro sont gardés dans outils/gemini_principal.txt (lu au démarrage).
cd "$(dirname "$0")/.." || exit 1                                                  # Le dossier du projet.
COMPTE=$(grep -h "authenticated successfully as" "$USERPROFILE/.gemini/antigravity-cli/cli.log" 2>/dev/null | tail -1 | sed 's/.* as //' | tr -d '\r')   # Le compte connecté.
PRINCIPAL=$(tr -d '\r\n ' < outils/gemini_compte_principal.txt 2>/dev/null)       # L'adresse du compte principal.
QUOTA=$(agy usage 2>/dev/null | grep "Gemini Models" | awk -F'	' '{print $3" (remise "$4" UTC)"}' | head -1)   # Ex. « 13% (remise 2026-12-15T22:37:47Z UTC) ».
if [ -n "$PRINCIPAL" ] && [ "$COMPTE" = "$PRINCIPAL" ]; then                      # C'est le principal ?
	echo "Gemini : compte PRINCIPAL, quota de la semaine $QUOTA"                  # Le dire.
	echo "$(date '+%d/%m %H:%M') : $QUOTA" > outils/gemini_principal.txt          # Garder son dernier état.
else
	echo "Gemini : compte SECONDAIRE (petit quota), $QUOTA"                       # Le dire.
	[ -f outils/gemini_principal.txt ] && echo "  Principal, dernier état vu le $(cat outils/gemini_principal.txt)"   # Et où en est le principal.
fi
