#!/bin/bash
# Relancer_si_nouveau.sh (a charger avec source) : si le bouton en cours (MON_BOUTON) est plus ancien que celui de
# outils/partage/linux, on le remplace, on le dit, puis on le relance. Appele par Verifier.sh AVANT la mise a jour,
# et par Jouer.sh juste APRES (11/12 : sinon un bouton change n'agissait qu'au 2e lancement).
if [ -n "${MON_BOUTON:-}" ] && [ -f "outils/partage/linux/$MON_BOUTON" ] && ! cmp -s "outils/partage/linux/$MON_BOUTON" "$MON_BOUTON"; then # Plus ancien ?
	if cp -f "outils/partage/linux/$MON_BOUTON" "$MON_BOUTON" 2>/dev/null && cmp -s "outils/partage/linux/$MON_BOUTON" "$MON_BOUTON"; then # Copie reussie (sinon : on garde l'ancien, jamais de boucle).
		chmod +x "$MON_BOUTON" 2>/dev/null || true # Reste executable.
		echo "bouton $MON_BOUTON mis a jour : relance" >> "$JOURNAL" # Note dans le journal.
		echo "Mise a jour terminee : le jeu redemarre tout seul." # Le dire.
		exec bash "$PWD/$MON_BOUTON" # Relance le nouveau bouton (remplace celui-ci).
	fi
fi
