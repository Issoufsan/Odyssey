# bac_a_sable.gd : la carte de TEST (« bac à sable »), à côté du vrai jeu.
# Chaque nouvelle fonction est d'abord mise ici et testée (à la main avec F2, et par les tests automatiques),
# puis seulement ensuite ajoutée au jeu. Elle contient un exemple de tout ce qui existe déjà :
# porte ouverte (intérieur), porte fermée, villageois qui parle, villageois qui se promène, panneau à lire,
# ruisseau + pont, lampadaire, arbre, sortie vers une autre zone (et retour).

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")
const LARGEUR := 30
const HAUTEUR := 20


func _init() -> void:
	nom_de_la_zone = "Bac à sable (test)"
	ombres = true                  # ESSAI (2026-12-05) : les ombres qui suivent l'heure (voir jeu/monde/ombres.gd).
	for nom in ["Sol", "Obstacles"]:
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	var terre := {}
	Terrain.chemin(terre, [Vector2(0, 10.5), Vector2(30, 10.5)], 2.0)      # Un chemin de 2 cases, de gauche à droite.
	var eau := {}
	Terrain.chemin(eau, [Vector2(21, -1), Vector2(21, 21)], 2.6)          # Un ruisseau du haut en bas.
	for p in eau.keys():
		terre.erase(p)
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	var masques := Terrain.peindre(_couche("Eau"), eau, Terrain.EAU)
	super()
	# ESSAI (2026-12-05) : pont LARGE, tablier de 2 rangées (9 et 10) pour un chemin de 2 cases (bords à 9,5 et 11,5).
	# Les pieds du héros sont en BAS de sa case : marcher sur les rangées 9 et 10 = marcher au milieu du chemin.
	# (Version B « chemin rétréci à 1 case » abandonnée : le dessin du terrain ne fait pas de chemin de moins de 2 cases.)
	# Le pont est CENTRÉ sur le ruisseau (milieu de l'eau = colonne 21) : cases 18 à 23, il dépasse autant des deux côtés.
	var pont := Pont.poser(self, 9, 18, 23, 2)
	var tablier := pont.cases_tablier()
	for c in Terrain.cases_couvertes(masques, 2):                         # L'eau bloque, sauf le pont.
		if not tablier.has(c):
			occuper(c, self)
	# Une maison où l'on peut entrer, une maison fermée.
	var ouverte := _maison(4, 8, 5, 2, true)
	ouverte.interieur = "res://jeu/essai/bac_a_sable_interieur.tscn"
	ouverte.nom_lieu = "Intérieur de test"
	_maison(11, 8, 4, 1, false)
	# Un villageois immobile qui parle, un autre qui se promène.
	_pnj("Testeur", "bram", Vector2i(8, 13), false, ["Bonjour ! Je sers à tester les dialogues.", "Appuie encore sur E pour la suite...", "Fin du test."])
	_pnj("Promeneuse", "mira", Vector2i(13, 15), true, ["Je me promène, et je m'arrête quand on me parle."])
	# Un panneau à lire, un lampadaire, un arbre.
	Decor.poser(self, "panneau", Vector2i(2, 12), 0)
	Decor.poser(self, "lampadaire", Vector2i(16, 9), 0)
	Decor.poser(self, "chene", Vector2i(26, 4), 0)
	# ESSAI OMBRES : un coin avec des objets de toutes les tailles, pour voir leurs ombres changer avec l'heure.
	Decor.poser(self, "puits", Vector2i(3, 17), 0)        # Un objet carré et haut (2 x 2 cases).
	Decor.poser(self, "sapin", Vector2i(7, 17), 0)        # Un très grand arbre fin.
	Decor.poser(self, "tonneaux", Vector2i(9, 17), 0)     # Un tas d'objets moyens.
	Decor.poser(self, "statue", Vector2i(12, 18), 0)      # Une statue.
	Decor.poser(self, "jeune_arbre", Vector2i(24, 17), 0) # Un petit arbre, de l'autre côté du ruisseau.
	Decor.poser(self, "pommier", Vector2i(27, 17), 0)     # Un pommier.
	Decor.poser(self, "tonneau", Vector2i(25, 14), 0)     # Un petit objet (moins de 40 px) : pas d'ombre de silhouette.
	_arene()                                              # ESSAI COMBAT (2026-12-06) : l'arène d'entraînement (en haut à droite).
	# Sortie à droite, vers une autre zone (qui a un chemin de retour).
	var s := Sortie.new()
	s.name = "VersPrairie"
	s.cases = Rect2i(29, 9, 1, 3)
	s.zone_cible = "res://jeu/essai/essai_prairie.tscn"
	s.case_arrivee = Vector2i(1, 10)
	s.regard_arrivee = Vector2i.RIGHT
	s.nom_destination = "La Prairie (test)"
	add_child(s)


# ESSAI COMBAT : l'ARÈNE D'ENTRAÎNEMENT. Un enclos (cases 24 à 29, rangées 5 à 8), portail en bas (on entre par la case 26),
# et 3 mannequins : on leur parle (E) pour lancer un combat (voir jeu/combat/).
func _arene() -> void:
	Decor.poser_enclos(self, Rect2i(24, 5, 6, 4), 1)                       # La clôture et son portail (cases 25 à 27). (En 23, le pont gênait le coin.)
	var panneau := Decor.poser(self, "panneau", Vector2i(28, 9), 1)       # Le panneau devant l'entrée.
	if panneau:
		panneau.texte_perso = "ARÈNE D'ENTRAÎNEMENT\nParle à un mannequin pour lancer un combat.\nGauche : facile · Milieu : boss (faible à la Flamme) · Droite : groupe de 3."
	_mannequin("Gobelin d'entraînement", Vector2i(25, 6), ["gobelin"], "gobelin", 1.0, Color.WHITE,
		"Un mannequin de gobelin. Combat FACILE : un seul gobelin (élément Sylve).")
	_mannequin("Chef gobelin (boss)", Vector2i(26, 6), ["chef_gobelin"], "gobelin", 1.15, Color(1.0, 0.75, 0.65),
		"Le « boss » de l'arène : un chef gobelin, élément Sylve. Sa faiblesse : la FLAMME (Lame ardente, ×2).")
	_mannequin("Meute d'entraînement", Vector2i(28, 6), ["loup", "gobelin", "loup"], "loup", 1.0, Color.WHITE,
		"Un GROUPE de 3 : deux loups (Ombre, faibles à la Lumière) et un gobelin. Les loups sont rapides !")


# Pose un mannequin d'entraînement : on lui parle, il présente le combat, puis demande « Combattre ? ».
func _mannequin(nom: String, c: Vector2i, liste: Array, dessin: String, taille: float, teinte: Color, texte: String) -> Mannequin:
	var m := Mannequin.new()
	m.name = nom
	m.nom_affiche = nom
	m.ennemis = liste                                     # Les ennemis du combat.
	m.dessin = dessin                                     # Son dessin sur la carte.
	m.taille = taille
	m.teinte = teinte
	m.repliques.assign([texte])                           # Ce qu'il dit quand on lui parle.
	m.retour_defaite = ["res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT]   # Défaite : réveil à l'entrée.
	m.regard = Vector2i.DOWN
	m.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(m)
	return m


func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10
	add_child(c)
	return c


func _maison(x: int, bas: int, largeur: int, porte: int, ouvrable: bool) -> Maison:
	var m := Maison.new()
	m.largeur = largeur
	m.porte_colonne = porte
	m.fenetres.assign([0, largeur - 1])
	m.porte_ouvrable = ouvrable
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE
	add_child(m)
	return m


func _pnj(nom: String, dessin: String, c: Vector2i, promene: bool, lignes: Array) -> Pnj:
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.se_promene = promene
	p.repliques.assign(lignes)
	p.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(p)
	return p
