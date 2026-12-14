# cadre_liste.gd : outil commun pour les fenêtres de liste à choix (Se rendre, Juke-box).
# Calcule une largeur fixe d'après tous les choix possibles, pour que le cadre ne saute jamais.

extends RefCounted      # Simple boîte à outils, sans nœud à placer dans l'arbre.


# Les lignes visibles d'une longue liste : le choix est marqué À SA PLACE (#6 : avant, il était recopié en grand en haut
# et toute la liste défilait). La liste ne défile que si le choix sort du bord. Renvoie [texte, première ligne visible].
static func lignes(elements: Array, choix: int, premiere: int, visibles: int) -> Array:
	var n := mini(visibles, elements.size())                                                               # Combien de lignes on montre.
	premiere = clampi(premiere, choix - n + 1, choix)                                                      # Le choix est toujours visible...
	premiere = clampi(premiere, 0, elements.size() - n)                                                    # ... sans dépasser les bouts.
	var textes: Array[String] = []
	for i in range(premiere, premiere + n):
		textes.append(("►   %s   ◄" if i == choix else "%s") % elements[i][0])
	return ["\n".join(textes), premiere]


# Calcule la largeur fixe nécessaire pour contenir le titre, l'aide et chaque choix sans déformer le cadre.
static func largeur_fixe(titre: Label, bas: Label, elements: Array, marge_titre := 0.0) -> float:
	var police: Font = titre.get_theme_font("font")                                                        # Police utilisée par les étiquettes.
	var max_l := police.get_string_size(titre.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(14)).x + marge_titre   # Largeur du titre (plus icônes éventuelles).
	max_l = maxf(max_l, police.get_string_size(bas.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x)            # Largeur de la ligne d'aide.
	for elem in elements:                                                                                  # Pour chaque élément de la liste ([nom, ...]) :
		var nom: String = str(elem[0])                                                                     # Nom affiché de l'élément.
		var l_choix := police.get_string_size("◄   %s   ►" % nom, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(12)).x   # Largeur en choix actif...
		var l_liste := police.get_string_size("» %s «" % nom, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x       # ... et dans les voisins.
		max_l = maxf(max_l, maxf(l_choix, l_liste))                                                        # Garde la plus grande largeur.
	return ceilf(max_l) + Reglages.taille_interface(12)                                                    # Arrondi avec petite marge de confort.
