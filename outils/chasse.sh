#!/bin/sh
# chasse.sh : Gemini cherche les bugs dans UNE seule zone du jeu (10/12 : moins cher qu'une chasse dans tout le jeu).
# Utilisation : sh outils/chasse.sh "Météo" [niveau]     (le nom d'une zone de docs/zones_de_test.md ; niveau par défaut : precis)
# Gemini suit le guide de la zone (comme un testeur), ne corrige rien, et écrit son rapport dans rapports_gemini/.
# Ensuite Claude relit le rapport, met chaque point au tableau (« Par » = Gemini) et fait ou confie les corrections.
cd "$(dirname "$0")/.." || exit 1                                          # Le dossier du projet.
ZONE="$1"                                                                  # La zone à fouiller.
[ -n "$ZONE" ] || { echo "Zones possibles :"; grep '^## ' docs/zones_de_test.md | sed 's/^## /  /'; exit 1; }
GUIDE=$(awk -v z="## $ZONE" '$0==z{dedans=1;next} /^## /{dedans=0} dedans' docs/zones_de_test.md)   # Le guide de cette zone.
[ -n "$GUIDE" ] || { echo "Zone inconnue : $ZONE"; grep '^## ' docs/zones_de_test.md | sed 's/^## /  /'; exit 1; }
NOM=$(echo "$ZONE" | tr 'A-Z ÉÈÀ' 'a-z_eea' | tr -cd 'a-z_')               # Nom de fichier simple (« Météo » → « mto »... suffisant).
RAPPORT="rapports_gemini/chasse_${NOM}_$(date +%Y-%m-%d).md"                # Où il écrit.
sh outils/gemini.sh "BUT : chasse aux bugs dans UNE SEULE zone du jeu : « $ZONE ». Ne corrige RIEN : tu cherches et tu rapportes.

GUIDE DE LA ZONE (ce qu'un testeur fait, et ce qu'il doit voir) :
$GUIDE

MÉTHODE (économe) :
1) Trouve le code de la zone à partir de « Y aller » (touche F : jeu/jeu.gd ; commande aller : jeu/interface/terminal_dev.gd), puis son bac à sable dans jeu/essai/. 6 fichiers au plus, lus par morceaux après une recherche.
2) Compare le code à « Tu dois voir » et à « C'est un bug si ». Cherche aussi : cas oubliés (nuit, pluie, sauvegarde puis chargement, sortir et revenir), textes faux, valeurs incohérentes.
3) Tests : outils\\tests_court.bat avec les fichiers de test de cette zone seulement (tests/test_*.gd qui en parlent).
4) Images : 3 au plus, si un doute visuel reste (captures filtrées : godot --path . res://outils/captures/captures.tscn -- <mot>).

FICHIERS : écris seulement $RAPPORT.
INTERDIT : modifier le jeu, les tests ou tout autre fichier.
FINI QUAND : $RAPPORT contient au plus 10 points, du plus grave au moins grave, chacun : 🔴/🟠/🟢, où (fichier:ligne ou endroit du jeu), ce qui est faux, la preuve (ligne de code, test ou image), la correction proposée en une ligne. Aucun bug trouvé : dis-le, avec ce que tu as vérifié." "${2:-precis}"
