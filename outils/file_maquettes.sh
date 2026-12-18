#!/bin/sh
# file_maquettes.sh : donne à Gemini les maquettes de docs/FILE_MAQUETTES_CH1.txt, l'une après l'autre, sans pause (18/12, demande d'Issouf).
# Utilisation : sh outils/file_maquettes.sh [nombre en même temps, 2 par défaut]
cd "$(dirname "$0")/.." || exit 1                          # On travaille depuis la racine du projet.
FILE=docs/FILE_MAQUETTES_CH1.txt                           # La liste des maquettes.
PAR=${1:-2}                                                # Combien en même temps.
JOURNAL=outils/file_maquettes_journal.txt                  # Ce qui est lancé et fini (Claude le lit pour brancher les pages).
modele() {                                                 # Le fichier d'exemple à copier selon la sorte de page.
	case "$1" in
		lieu) echo "outils/choix_forets_1712.py et outils/choix_maquettes_1412b.py (page valcreux_plan)" ;;
		perso) echo "outils/choix_nains_1712.py (images de personnages fabriquées par Godot avec outils/choix_personnages/fabriquer_personnages.gd)" ;;
		monstre) echo "outils/choix_nains_1712.py et les sprites de monstres du jeu (cherche donnees_monstres.gd)" ;;
		*) echo "outils/choix_objets_ch1_1712.py" ;;
	esac
}
une() {                                                    # Lance UNE maquette et attend qu'elle finisse.
	id=$1; titre=$2; sorte=$3; quoi=$4
	echo "$(date '+%d/%m %H:%M') LANCÉE $id" >> "$JOURNAL"
	sh outils/gemini.sh "BUT : nouvelle page du site des choix « $titre » (id $id). Écris outils/choix_${id}_1812.py sur le modèle exact de $(modele "$sorte") : mêmes fonctions pages() et images(), même gabarit « import fabriquer_choix as f ». CE QU'IL FAUT MONTRER : $quoi. Lis seulement la partie citée de la bible (cherche son titre avec grep, lis 40 lignes). Images : les VRAIES images du jeu (assets/, sprites LPC, captures/) ; propositions A, B, C qu'on peut mélanger, chacune avec une légende courte. Règles d'Issouf : villages et cartes jamais vides (plantes et décor partout) ; grandes villes en 2 ou 3 cartes (quartiers) ; rues larges ; tout ce qui est « proposé par Claude » dans la bible est marqué ainsi sur la page. Commente chaque ligne en français. FICHIERS : outils/choix_${id}_1812.py et outils/choix_site/images/${id}/ seulement. INTERDIT : fabriquer_choix.py et tout autre fichier ; lancer python (refusé dans ton bac à sable, Claude le lancera). FINI QUAND : le fichier est écrit et pages() renvoie la page." precis accept-edits 25 maquettes > "outils/gemini_sortie_${id}.txt" 2>&1
	echo "$(date '+%d/%m %H:%M') FINIE $id (code $?)" >> "$JOURNAL"
}
grep -v '^#' "$FILE" | grep -v '^$' | while IFS='|' read -r id titre sorte quoi; do   # Chaque maquette de la liste...
	grep -q "LANCÉE $id\$" "$JOURNAL" 2>/dev/null && continue                          # ... déjà lancée : on passe.
	while [ "$(jobs -p | wc -l)" -ge "$PAR" ]; do sleep 20; done                       # On attend qu'une place se libère.
	une "$id" "$titre" "$sorte" "$quoi" &                                              # On la lance en arrière-plan.
	sleep 5                                                                            # Petit écart entre deux lancements.
done
wait                                                                                   # On attend les dernières.
echo "$(date '+%d/%m %H:%M') FILE TERMINÉE" >> "$JOURNAL"
