# bac_a_sable.gd : la carte de TEST (« bac à sable »), à côté du vrai jeu.
# Chaque nouvelle fonction est d'abord mise ici et testée (à la main : F2 = village d'essai, puis sortie de droite ;
# et par les tests automatiques),
# puis seulement ensuite ajoutée au jeu. Elle contient un exemple de tout ce qui existe déjà :
# porte ouverte (intérieur), porte fermée, villageois qui parle, villageois qui se promène, panneau à lire,
# ruisseau + pont, lampadaire, arbre, sortie vers une autre zone (et retour).

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")
const LARGEUR := 30
const HAUTEUR := 20


func _init() -> void:
	nom_de_la_zone = "Bac à sable (test)"
	meteo = "village"                                  # Dehors : la météo marche ici aussi (décision du 08/12 ; F11 la force).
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
	var calque_eau: TileMapLayer = _couche("Eau")                         # Le calque de tuiles du ruisseau.
	var masques: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # On peint l'eau et ses berges arrondies.
	Terrain.animer_eau(calque_eau)                                        # On anime le courant et les reflets du ruisseau.
	super()
	# ESSAI (2026-12-05) : pont LARGE, tablier de 2 rangées (9 et 10) pour un chemin de 2 cases (bords à 9,5 et 11,5).
	# Les pieds du héros sont en BAS de sa case : marcher sur les rangées 9 et 10 = marcher au milieu du chemin.
	# (Version B « chemin rétréci à 1 case » abandonnée : le dessin du terrain ne fait pas de chemin de moins de 2 cases.)
	# Le pont est CENTRÉ sur le ruisseau (milieu de l'eau = colonne 21) : cases 18 à 23, il dépasse autant des deux côtés.
	var pont := Pont.poser(self, 9, 18, 23, 2)
	var tablier := pont.cases_tablier()
	for c in Terrain.cases_couvertes(masques, Terrain.COINS_EAU_BLOQUANTE):   # L'eau bloque, sauf le pont.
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
	# (le panneau de direction est posé à la fin, quand la sortie existe : son texte est calculé d'après elle)
	Decor.poser(self, "lampadaire", Vector2i(16, 9), 0)
	Decor.poser(self, "chene", Vector2i(26, 3), 0)        # Chêne décalé d'une case au nord pour dégager l'arène.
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
	ajouter_retour_village(self, VillageEssai.RETOUR_BAC, Vector2i.LEFT, Rect2i(0, 9, 1, 3))   # Sortie à gauche : retour au village d'essai.
	_animaux_et_panneau()                                 # ESSAI ANIMAUX + PANNEAU CALCULÉ (2026-12-06).
	_sac_et_coffres()                                     # ESSAI SAC (2026-12-06) : objets à ramasser, coffres, bibliothèque.
	_herbes()                                             # ESSAI MONDE VIVANT (2026-12-07) : herbes qui s'écartent (en bas à droite).


# ESSAI (2026-12-06) : des ANIMAUX vivants et un PANNEAU DE DIRECTION calculé.
# - En haut, au milieu : un petit poulailler (clôture 15 à 19, rangées 1 à 4, portail en bas) : 2 poules et le coq.
# - En bas à droite : un chat qui dort au soleil. En bas à gauche : des moineaux qui s'envolent quand on approche.
# - Le panneau (2, 12) montre la vraie direction de la sortie, de l'intérieur de test et de l'arène.
func _animaux_et_panneau() -> void:
	Decor.poser_enclos(self, Rect2i(15, 1, 5, 4), 1)                       # L'enclos (portail : cases 16 à 18, on passe en 17).
	var dedans := Rect2i(16, 3, 3, 1)                                      # La rangée dégagée du bas de l'enclos (évite la clôture du haut).
	Animal.placer(self, "poule", Vector2i(16, 3), dedans)                  # Deux poules...
	Animal.placer(self, "poule", Vector2i(18, 3), dedans)
	Animal.placer(self, "coq", Vector2i(17, 3), dedans)                    # ... et le coq (sans chevaucher la clôture haute).
	Animal.placer(self, "chat", Vector2i(17, 15), Rect2i(16, 14, 3, 3))    # Le chat, dans son coin de soleil (hors du ruisseau en x = 19).
	for c in [Vector2i(1, 14), Vector2i(2, 14), Vector2i(1, 15)]:          # Trois moineaux dans l'herbe (à gauche du puits).
		Animal.placer(self, "oiseau", c, Rect2i(1, 13, 2, 3))              # Enclos à gauche du puits pour ne pas le chevaucher.
	PanneauDirection.poser(self, Vector2i(2, 12), [["Intérieur de test", Vector2(6, 8)], ["Arène d'entraînement", Vector2(26, 8)]])   # Le panneau calculé.


# ESSAI MONDE VIVANT (2026-12-07) : un carré de HAUTES HERBES, en bas à droite (de l'autre côté du pont).
# Marche dedans : chaque touffe se penche loin du héros, puis se redresse en se balançant quand il part.
const HERBES_ESSAI := Rect2i(26, 12, 4, 3)                                  # Les cases 26 à 29, rangées 12 à 14.


func _herbes() -> void:   # Pose deux touffes serrées de hautes herbes sur chaque case libre du carré d'essai.
	for x: int in range(HERBES_ESSAI.position.x, HERBES_ESSAI.end.x):   # Pour chaque colonne du carré d'essai :
		for y: int in range(HERBES_ESSAI.position.y, HERBES_ESSAI.end.y):   # pour chaque rangée :
			var c: Vector2i = Vector2i(x, y)                            # la case où poser le duo de touffes,
			if not bords_en_cases().has_point(c) or not est_libre(c):   # on ne pose jamais sur un objet déjà présent ni hors carte :
				continue                                                # on passe à la case suivante.
			var v1: int = Decor.variante_melangee(c, 3)                 # dessin mélangé de la première touffe (0, 1 ou 2),
			var v2: int = 1 if v1 == 0 else (3 - v1)                    # dessin différent pour la deuxième touffe (1 ou 2).
			var sens: float = 1.0 if (x + y) % 2 == 0 else -1.0         # Alterne légèrement le décalage d'une case à l'autre.
			var d1: Decor = Decor.poser(self, "herbe_haute", c, 0)      # Pose la 1re touffe (Decor.poser garde son refus sur objet).
			if d1 != null and d1.dessin != null:                        # Si elle a bien été posée :
				d1.dessin.position += Vector2(-5.0 * sens, -5.0)        # on la décale d'un côté pour serrer les brins.
			var d2: Decor = Decor.poser(self, "herbe_haute", c, v2)     # Pose la 2e touffe sur la même case (2 fois plus serrée).
			if d2 != null and d2.dessin != null:                        # Si elle a bien été posée :
				d2.dessin.position += Vector2(5.0 * sens, 0.0)          # on la décale de l'autre côté pour densifier la touffe.


# ESSAI SAC (2026-12-06) : RAMASSER, COFFRES et BIBLIOTHÈQUE (comme Minecraft), en bas au milieu de la carte.
# - 5 objets par terre (ils brillent) : « [E] Ramasser » ; une fois pris, ils ne reviennent pas.
# - 2 coffres (« [E] Ouvrir ») et une bibliothèque (« [E] Fouiller ») avec 3 livres qu'on peut lire.
# - Le sac s'ouvre avec I ou Tab.
func _sac_et_coffres() -> void:
	Rangement.poser_coffre(self, Vector2i(14, 13), "coffre_vivres", [["pomme", 10], ["pain", 3], ["potion_soin", 2], ["pieces", 12], ["cle_rouillee", 1]], "Coffre d'essai (vivres)")
	Rangement.poser_bibliotheque(self, Vector2i(15, 13), "bibliotheque", [["livre_primordiaux", 1], ["livre_guilde", 1], ["livre_breches", 1]], "Bibliothèque d'essai")
	Rangement.poser_coffre(self, Vector2i(16, 13), "coffre_bazar", [["pomme", 16], ["plume", 5], ["trefle", 1], ["sauge", 4], ["fromage", 2]], "Coffre d'essai (bric-à-brac)")
	# ESSAI ÉQUIPEMENT (08/12) : de quoi habiller le héros (grand menu, Tab : le héros et ses 8 emplacements).
	Rangement.poser_coffre(self, Vector2i(17, 13), "coffre_equipement", [["epee_bois", 1], ["tunique", 1], ["pantalon", 1], ["bottes", 1], ["casque_cuir", 1], ["armure_cuir", 1], ["sacoche", 1], ["grand_sac", 1]], "Coffre d'essai (équipement)")
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(10, 12), "pomme")            # Une pomme...
	ObjetAuSol.poser_objet(self, "champignon", Vector2i(12, 13), "champignon")  # ... un cèpe,
	ObjetAuSol.poser_objet(self, "pain", Vector2i(10, 15), "pain")              # ... une miche de pain,
	ObjetAuSol.poser_objet(self, "potion_soin", Vector2i(6, 12), "potion")      # ... une potion,
	ObjetAuSol.poser_objet(self, Sac.PIECES, Vector2i(15, 16), "pieces", 5)     # ... et 5 pièces (elles vont au compteur).


# ESSAI COMBAT : l'ARÈNE D'ENTRAÎNEMENT. Un enclos (cases 24 à 29, rangées 5 à 8), portail en bas (on entre par la case 26),
# et 3 mannequins : on leur parle (E) pour lancer un combat (voir jeu/combat/).
func _arene() -> void:
	Decor.poser_enclos(self, Rect2i(24, 4, 6, 5), 1)                       # Clôture nord en y = 4 pour laisser la tête des mannequins libre.
	var panneau := Decor.poser(self, "panneau", Vector2i(28, 9), 1)       # Le panneau devant l'entrée.
	if panneau:
		panneau.texte_perso = "ARÈNE D'ENTRAÎNEMENT\nParle à un mannequin pour lancer un combat.\nGauche : facile · Milieu : boss (faible au Feu) · Droite : groupe de 3."
	_mannequin("Gobelin d'entraînement", Vector2i(25, 6), ["gobelin"], "gobelin", 1.0, Color.WHITE,
		"Un mannequin de gobelin. Combat FACILE : un seul gobelin (élément Plante).")
	_mannequin("Chef gobelin (boss)", Vector2i(26, 6), ["chef_gobelin"], "gobelin", 1.15, Color(1.0, 0.75, 0.65),
		"Le « boss » de l'arène : un chef gobelin, élément Plante. Sa faiblesse : le FEU (Lame ardente, ×2).")
	_mannequin("Meute d'entraînement", Vector2i(28, 6), ["loup", "gobelin", "loup"], "loup", 1.0, Color.WHITE,
		"Un GROUPE de 3 : deux loups (Ténèbres, faibles à la Lumière) et un gobelin. Les loups sont rapides !")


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


# Pose, au bord gauche d'un bac à sable, la sortie qui ramène au VILLAGE D'ESSAI (servie aussi aux autres bacs à sable).
# retour : la case d'arrivée dans le village ; regard : où l'on regarde en arrivant ; cases : les cases de la sortie.
static func ajouter_retour_village(z: Zone, retour: Vector2i, regard: Vector2i, cases: Rect2i) -> Sortie:
	var s := Sortie.new()                                 # Une nouvelle sortie...
	s.name = "VersVillageEssai"                           # (son nom)
	s.cases = cases                                       # (ses cases, au bord gauche)
	s.zone_cible = VillageEssai.CHEMIN                    # ... vers le village d'essai...
	s.case_arrivee = retour                               # ... on arrive à côté de la sortie qui mène ici...
	s.regard_arrivee = regard                             # ... en regardant vers le village.
	s.nom_destination = "Village d'essai"                 # (le nom dans le bandeau)
	z.add_child(s)                                        # Posée dans la carte.
	return s                                              # (renvoyée)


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
