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
	# Sortie à droite, vers une autre zone (qui a un chemin de retour).
	var s := Sortie.new()
	s.name = "VersPrairie"
	s.cases = Rect2i(29, 9, 1, 3)
	s.zone_cible = "res://jeu/essai/essai_prairie.tscn"
	s.case_arrivee = Vector2i(1, 10)
	s.regard_arrivee = Vector2i.RIGHT
	s.nom_destination = "La Prairie (test)"
	add_child(s)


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
