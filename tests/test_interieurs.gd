# test_interieurs.gd : les intérieurs des bâtiments de Valcreux (maison d'Aldren, boulangerie, auberge...).
# On vérifie : chaque intérieur se construit (dedans, avec un nom), l'entrée est libre, la porte ramène
# devant le bon bâtiment, on peut marcher jusqu'aux endroits importants, les murs bloquent,
# aucun meuble ne dépasse des murs, il y a des lumières, et tout se charge vite.

extends TestBase

const DOSSIER := "res://jeu/cartes/valcreux/interieurs/"   # Le dossier des intérieurs.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"  # Le village.

# Chaque intérieur -> la case de Valcreux devant sa porte.
const DEHORS := {
	"maison_aldren": Vector2i(6, 15),
	"boulangerie": Vector2i(21, 16),
	"auberge": Vector2i(34, 19),
	"chapelle": Vector2i(40, 15),
	"forge": Vector2i(33, 28),
	"echoppe": Vector2i(21, 28),
}

# Chaque intérieur -> les endroits importants à atteindre (en coordonnées de la pièce) : devant le comptoir, au bord du lit...
const ENDROITS := {
	"maison_aldren": [Vector2i(1, 1), Vector2i(5, 1), Vector2i(8, 5)],    # Entre les lits, devant la cheminée, près de la table.
	"boulangerie": [Vector2i(4, 4), Vector2i(4, 1)],                      # Devant le comptoir, derrière le comptoir.
	"auberge": [Vector2i(3, 4), Vector2i(3, 1), Vector2i(11, 1)],         # Devant le comptoir, derrière, devant la cheminée.
	"chapelle": [Vector2i(5, 2)],                                         # Devant l'autel.
	"forge": [Vector2i(3, 4), Vector2i(8, 6)],                            # Devant l'enclume, devant l'établi.
	"echoppe": [Vector2i(4, 4), Vector2i(4, 1)],                          # Devant le comptoir, derrière le comptoir.
}


# Charge un intérieur et l'ajoute au jeu.
func _interieur(nom: String) -> Interieur:
	var z: Interieur = load(DOSSIER + nom + ".tscn").instantiate()   # La scène...
	lanceur.add_child(z)                                             # ... ajoutée (elle se construit).
	return z


# Toutes les cases atteignables à pied depuis une case (on ne passe pas par la porte : on sortirait).
func _atteignables(z: Zone, depart: Vector2i) -> Dictionary:
	var vues := {depart: true}                                       # Les cases déjà vues.
	var file := [depart]                                             # Les cases à explorer.
	while not file.is_empty():
		var c: Vector2i = file.pop_front()                           # La prochaine case...
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:  # ... et ses 4 voisines.
			var n: Vector2i = c + d
			if not vues.has(n) and z.est_libre(n) and z.sortie_a(n) == null:  # Libre, et pas la porte :
				vues[n] = true                                       #   vue,
				file.append(n)                                       #   à explorer.
	return vues


# Chaque intérieur se construit : c'est un intérieur, avec un nom, une lumière tamisée.
func test_chaque_interieur_se_construit() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		verifier(z is Interieur, "%s : ce n'est pas un intérieur" % nom)
		verifier(not z.exterieur, "%s : marqué comme extérieur" % nom)
		verifier(z.nom_de_la_zone != "", "%s : pas de nom" % nom)
		verifier(z.lumiere_interieure.get_luminance() < 0.8, "%s : lumière trop forte (les bougies ne se verraient pas)" % nom)
		verifier(z.bords_en_cases().encloses(z.rect_piece()), "%s : la pièce dépasse de la carte" % nom)


# L'entrée est libre, et la porte juste en dessous ramène devant le bon bâtiment, en regardant vers le bas.
func test_entree_et_sortie() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		var entree := z.case_entree()                                # Là où le héros apparaît.
		verifier(z.est_libre(entree), "%s : la case d'entrée est bloquée" % nom)
		verifier(z.sortie_a(entree) == null, "%s : la case d'entrée est sur la sortie (boucle)" % nom)
		var sorties := z.get_children().filter(func(n): return n is Sortie)
		egal(sorties.size(), 1, "%s : nombre de sorties" % nom)
		var s := z.sortie_a(entree + Vector2i.DOWN)                  # La porte, juste sous l'entrée.
		verifier(s != null, "%s : pas de porte sous l'entrée" % nom)
		if s == null:
			continue
		egal(s.zone_cible, VALCREUX, "%s : la porte ne mène pas à Valcreux" % nom)
		egal(s.case_arrivee, DEHORS[nom], "%s : mauvaise case d'arrivée dehors" % nom)
		egal(s.regard_arrivee, Vector2i.DOWN, "%s : le héros ne regarde pas vers le bas en sortant" % nom)


# On peut marcher : au moins 60 % du plancher est atteignable depuis l'entrée, et les endroits importants aussi.
func test_tout_est_accessible() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		var ok := _atteignables(z, z.case_entree())                  # Les cases où l'on peut aller.
		var plancher := z.rect_plancher()
		var total := plancher.size.x * plancher.size.y               # Toutes les cases du plancher.
		var atteintes := 0
		for x in range(plancher.position.x, plancher.end.x):
			for y in range(plancher.position.y, plancher.end.y):
				if ok.has(Vector2i(x, y)):
					atteintes += 1
		verifier(atteintes >= total * 0.6, "%s : seulement %d cases sur %d atteignables" % [nom, atteintes, total])
		for e in ENDROITS[nom]:                                      # Les endroits importants.
			verifier(ok.has(z.ici(e.x, e.y)), "%s : endroit inaccessible %s" % [nom, str(e)])


# Les murs bloquent : on ne sort de la pièce que par la porte.
func test_les_murs_bloquent() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		var piece := z.rect_piece()
		for c in _atteignables(z, z.case_entree()):                  # Chaque case atteignable...
			verifier(z.rect_plancher().has_point(c), "%s : on marche hors du plancher en %s" % [nom, str(c)])
		for x in range(piece.position.x, piece.end.x):               # Le bord du haut et le mur du fond bloquent.
			verifier(not z.est_libre(Vector2i(x, piece.position.y)), "%s : le bord du haut ne bloque pas" % nom)
			verifier(not z.est_libre(Vector2i(x, z.ici(0, -1).y)), "%s : le mur du fond ne bloque pas" % nom)
		for y in range(piece.position.y, piece.end.y):               # Les côtés bloquent.
			verifier(not z.est_libre(Vector2i(piece.position.x, y)), "%s : le mur de gauche ne bloque pas" % nom)
			verifier(not z.est_libre(Vector2i(piece.end.x - 1, y)), "%s : le mur de droite ne bloque pas" % nom)


# Aucun meuble ne dépasse des murs (ses cases sont sur le plancher, ou sur le mur du fond pour les objets accrochés).
func test_meubles_dans_les_murs() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		var haut := z.ici(0, -z.hauteur_mur)                         # La première case du mur du fond.
		var dedans := Rect2i(haut, Vector2i(z.largeur, z.hauteur_mur + z.profondeur))  # Le mur du fond + le plancher.
		var decors := z.get_children().filter(func(n): return n is Decor)
		verifier(decors.size() >= 15, "%s : pas assez de détails (%d objets)" % [nom, decors.size()])
		for d in decors:
			for c in d.cases_couvertes():
				verifier(dedans.has_point(c), "%s : « %s » dépasse des murs en %s" % [nom, d.type, str(c)])


# Il y a au moins 2 lumières, allumées même le jour (on est dedans).
func test_lumieres() -> void:
	for nom in DEHORS:
		var z := _interieur(nom)
		var lumieres := _lumieres(z, [])                              # Toutes les lumières de la pièce.
		verifier(lumieres.size() >= 2, "%s : pas assez de lumières (%d)" % [nom, lumieres.size()])
		for l in lumieres:
			verifier(not l.nuit_seulement, "%s : une lumière s'éteint le jour" % nom)


# Toutes les lumières sous un nœud (même celles des objets : flammes, bougies...).
func _lumieres(n: Node, liste: Array) -> Array:
	for enfant in n.get_children():                                  # Chaque enfant...
		if enfant is Lumiere:                                        # ... qui est une lumière
			liste.append(enfant)                                     # ... est noté,
		_lumieres(enfant, liste)                                     # ... et on regarde aussi ses enfants.
	return liste


# Chaque intérieur se charge en moins d'une demi-seconde.
func test_rapide() -> void:
	for nom in DEHORS:
		var depart := Time.get_ticks_msec()
		var z := _interieur(nom)
		var duree := Time.get_ticks_msec() - depart
		verifier(duree < 500, "%s met %d ms à se construire" % [nom, duree])
		z.free()
