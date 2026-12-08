# bac_a_sable_horaires.gd : le BAC À SABLE des villageois avec horaires (F2 = village d'essai, puis le chemin du nord).
# Une petite carte d'essai : 3 maisons (Bram, la boulangerie d'Odile, Mira), une place avec un puits,
# un champ, et 3 villageois qui suivent leur emploi du temps (voir horaire.gd) + 1 promeneur SANS horaire.
# F12 avance l'heure de 2 h : on voit les villageois partir au travail, flâner, rentrer, dormir.
# (Essai seulement : les horaires iront dans Valcreux après validation.)

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const LARGEUR := 30                                                # Taille de la carte, en cases.
const HAUTEUR := 20
const PLACE := Vector2i(13, 14)                                    # Le milieu de la place du village.
const ETAL_ODILE := Vector2i(14, 9)                                # Là où Odile vend son pain (devant la boulangerie).
const CHAMP_BRAM := Vector2i(25, 15)                               # Là où Bram travaille (le champ, à droite).
const PUITS_MIRA := Vector2i(17, 16)                               # Là où Mira tire l'eau (à côté du puits).

# LES EMPLOIS DU TEMPS : [heure, lieu (case ou nom de maison), action].
const HORAIRE_ODILE := [
	[0.0, "Boulangerie", "dormir"],      # La nuit : elle dort (elle habite au-dessus de sa boulangerie).
	[6.0, ETAL_ODILE, "aller"],          # 6 h : elle vend son pain devant la boutique.
	[12.0, PLACE, "flaner"],             # Midi : une pause sur la place.
	[13.5, ETAL_ODILE, "aller"],         # 13 h 30 : retour à l'étal.
	[19.0, "Boulangerie", "entrer"],     # 19 h : elle rentre (éveillée).
	[21.0, "Boulangerie", "dormir"],     # 21 h : elle dort.
]
const HORAIRE_BRAM := [
	[0.0, "MaisonBram", "dormir"],       # La nuit : il dort chez lui.
	[6.5, PLACE, "flaner"],              # 6 h 30 : il traîne sur la place.
	[9.0, CHAMP_BRAM, "aller"],          # 9 h : il va au champ.
	[17.0, PLACE, "flaner"],             # 17 h : retour sur la place.
	[20.0, "MaisonBram", "dormir"],      # 20 h : au lit.
]
const HORAIRE_MIRA := [
	[0.0, "MaisonMira", "dormir"],       # La nuit : elle dort chez elle.
	[8.0, PUITS_MIRA, "aller"],          # 8 h : elle tire de l'eau au puits.
	[11.0, PLACE, "flaner"],             # 11 h : sur la place.
	[15.0, "Boulangerie", "entrer"],     # 15 h : elle achète du pain (elle entre dans la boulangerie).
	[16.0, PLACE, "flaner"],             # 16 h : de nouveau sur la place.
	[19.5, "MaisonMira", "entrer"],      # 19 h 30 : elle rentre chez elle.
	[22.0, "MaisonMira", "dormir"],      # 22 h : elle dort.
]


func _init() -> void:
	nom_de_la_zone = "Bac à sable : horaires (test)"   # Le nom affiché en arrivant.
	meteo = "village"                                  # Dehors : la météo marche ici aussi (décision du 08/12 ; F11 la force).
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11), Vector2(30, 11)], 2.0)                       # la grande rue (gauche-droite),
	for porte_x in [4.5, 12.5, 20.5]:                  # un petit chemin de chaque porte jusqu'à la rue,
		Terrain.chemin(terre, [Vector2(porte_x, 9), Vector2(porte_x, 11)], 1.4)
	Terrain.chemin(terre, [Vector2(13.5, 11), Vector2(13.5, 17)], 2.0)                  # le chemin de la place,
	Terrain.chemin(terre, [Vector2(10.5, 14.5), Vector2(19, 14.5)], 3.0)                # la place elle-même.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	super()                                            # La suite normale d'une zone (calques, tri...).
	# Les 3 maisons, AVANT les villageois (ils ont besoin de leurs portes). Toutes fermées (on frappe).
	_maison("MaisonBram", 3, 8, 4, 1, false, "")
	_maison("Boulangerie", 10, 8, 5, 2, true, "boulangerie")
	_maison("MaisonMira", 18, 8, 5, 2, false, "")
	# La place : un puits, un banc, un lampadaire. Le champ : des bottes de foin.
	Decor.poser(self, "puits", Vector2i(15, 16), 0)
	Decor.poser(self, "banc", Vector2i(9, 15), 0)
	Decor.poser(self, "lampadaire", Vector2i(10, 13), 0)
	Decor.poser(self, "botte_ronde", Vector2i(24, 17), 0)
	Decor.poser(self, "botte_ronde", Vector2i(27, 14), 0)
	Decor.poser(self, "caisse_legumes", Vector2i(26, 17), 0)
	Decor.poser(self, "tonneau", Vector2i(16, 9), 0)      # Le tonneau de l'étal d'Odile.
	# Les villageois AVEC horaire.
	_pnj("Odile", "lena", Vector2i(14, 9), HORAIRE_ODILE, ["Bonjour ! Le pain est tout chaud.", "Je vends de 6 h à 19 h, avec une pause à midi sur la place."])
	_pnj("Bram", "bram", Vector2i(13, 14), HORAIRE_BRAM, ["Salut ! Le matin je traîne sur la place, puis je vais au champ.", "Le soir, à 20 h, je rentre dormir."])
	_pnj("Mira", "mira", Vector2i(17, 16), HORAIRE_MIRA, ["Je tire l'eau du puits le matin.", "À 15 h, je vais acheter du pain chez Odile."])
	# Un villageois SANS horaire : il se promène au hasard, exactement comme avant.
	_pnj("Promeneur", "roland", Vector2i(6, 17), [], ["Moi, je n'ai pas d'horaire : je me promène, jour et nuit."])
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_HORAIRES, Vector2i.DOWN, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# Une couche de terrain (terre, eau...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Pose une maison : son nom (les horaires l'utilisent), la case du coin bas-gauche, sa largeur, la colonne de la porte.
func _maison(nom: String, x: int, bas: int, largeur: int, porte: int, avec_enseigne: bool, quelle_enseigne: String) -> Maison:
	var m := Maison.new()
	m.name = nom                                       # Le nom écrit dans les horaires (ex : "MaisonBram").
	m.largeur = largeur
	m.porte_colonne = porte
	m.fenetres.assign([0, largeur - 1])                # Une fenêtre à chaque bout.
	m.porte_ouvrable = false                           # Porte fermée : on frappe (« ... dort » la nuit).
	m.a_enseigne = avec_enseigne
	if avec_enseigne:
		m.enseigne = quelle_enseigne
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE
	add_child(m)
	return m


# Pose un villageois (avec ou sans horaire).
func _pnj(nom: String, dessin: String, c: Vector2i, son_horaire: Array, lignes: Array) -> Pnj:
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.horaire = son_horaire.duplicate(true)            # Sa copie de l'emploi du temps (vide = se promène).
	p.repliques.assign(lignes)
	p.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(p)
	return p
