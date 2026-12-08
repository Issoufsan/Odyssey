# foret_maquette.gd : une petite forêt fabriquée SEULEMENT pour les maquettes du site des choix (pas dans le jeu).
# Trois allures pour les forêts du chapitre 1 (choix de l'utilisateur : « maquettes sur le site » d'abord) :
#   "calme"    = A, la Forêt calme de Valcreux (étape 1) : clairière lumineuse, fleurs et herbes à cueillir ;
#   "murmures" = B, le Bois des Murmures (vers la Crypte) : sapins serrés, sentier étroit, souches et champignons ;
#   "basses"   = C, les Terres basses (étape 5) : mares, roseaux, arbres clairsemés, ruines.
# Photographiée par outils/captures/forets.gd (godot --path . res://outils/captures/forets.tscn).
extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC du dehors.
const LARGEUR := 30                                                  # Largeur en cases (un peu plus que l'écran).
const HAUTEUR := 18                                                  # Hauteur en cases.

@export var style := "calme"         # L'allure à fabriquer (voir plus haut).
var libre := {}                      # Les cases où l'on ne pose pas d'arbre (sentier, clairière, eau).
@export var heros_case := Vector2i(-9, -9)  # Où le héros sera posé pour la photo (on n'y sème rien).
var hasard := RandomNumberGenerator.new()   # Le hasard, toujours le même (même photo à chaque fois).


func _init() -> void:
	nom_de_la_zone = "Maquette de forêt"
	for nom in ["Sol", "Obstacles"]:                                 # Les deux calques attendus par zone.gd.
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	hasard.seed = 7                                                  # (même forêt à chaque photo)
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:                                                # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	match style:
		"murmures":
			_sol_murmures()
		"basses":
			_sol_basses()
		_:
			_sol_calme()
	super()                                                          # Calques, ombres.
	match style:
		"murmures":
			_decor_murmures()
		"basses":
			_decor_basses()
		_:
			_decor_calme()


# Peint un chemin de terre (et retient ses cases comme libres).
func _sentier(points: Array, largeur: float) -> void:
	var terre := {}
	Terrain.chemin(terre, points, largeur)
	for c in Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE):
		libre[c] = true


# Pose des arbres au hasard, environ un toutes les « pas » cases, hors des cases libres.
func _foret(noms: Array, pas: int, zone: Rect2i) -> void:
	for y in range(zone.position.y, zone.end.y, pas):
		for x in range(zone.position.x, zone.end.x, pas):
			var c := Vector2i(x + hasard.randi_range(0, pas - 1), y + hasard.randi_range(0, pas - 1))
			if _pres_du_libre(c, 1):                                 # (jamais sur le sentier ni juste au bord)
				continue
			Decor.poser(self, noms[hasard.randi() % noms.size()], c, 0)   # (refusé tout seul s'il touche un autre objet)


# Vrai si une case libre est à moins de « marge » cases.
func _pres_du_libre(c: Vector2i, marge: int) -> bool:
	for dx in range(-marge, marge + 1):
		for dy in range(-marge, marge + 1):
			if libre.has(c + Vector2i(dx, dy)):
				return true
	return false


# Sème de petites plantes (fleurs, champignons...) sur des cases encore vides.
func _semer(noms: Array, nombre: int) -> void:
	for i in nombre:
		var c := Vector2i(hasard.randi_range(1, LARGEUR - 2), hasard.randi_range(1, HAUTEUR - 2))
		if not libre.has(c) and c.distance_to(heros_case) > 1.5:  # (jamais sur le héros ni juste à côté)
			Decor.poser(self, noms[hasard.randi() % noms.size()], c, 0)


# ------------------------------------------------------------------ A. LA FORÊT CALME (aube, clairière)

func _sol_calme() -> void:
	_sentier(Terrain.courbe(Vector2(0, 12), Vector2(9, 11), Vector2(18, 7), Vector2(30, 8)), 2.0)   # Un large sentier.
	for x in range(10, 20):                                          # La clairière au milieu.
		for y in range(8, 14):
			libre[Vector2i(x, y)] = true


func _decor_calme() -> void:
	_foret(["chene", "arbre_rond", "jeune_arbre", "chene"], 3, Rect2i(0, 0, LARGEUR, HAUTEUR))   # Des arbres espacés.
	_semer(["fleurs_jaunes", "fleurs_blanches", "fleurs_bleues", "fleurs_roses", "buisson_rond"], 40)   # Beaucoup de fleurs.
	for c in [Vector2i(12, 10), Vector2i(15, 12), Vector2i(17, 9)]:  # Des herbes à cueillir dans la clairière (étape 1).
		ObjetAuSol.poser_objet(self, "sauge", c, "maquette_" + str(c))
	Decor.poser(self, "souche", Vector2i(14, 9), 0)                  # Une souche où s'asseoir.


# ------------------------------------------------------------------ B. LE BOIS DES MURMURES (dense, sombre)

func _sol_murmures() -> void:
	_sentier(Terrain.courbe(Vector2(0, 9), Vector2(8, 14), Vector2(20, 4), Vector2(30, 10)), 1.3)   # Un sentier étroit qui serpente.


func _decor_murmures() -> void:
	_foret(["sapin", "sapin", "chene", "vieux_chene"], 2, Rect2i(0, -2, LARGEUR, HAUTEUR + 2))   # Très serré.
	_semer(["buisson_feuillu", "champignons", "souche_petite", "fougere" if CatalogueDecors.DECORS.has("fougere") else "herbe_haute"], 50)
	Decor.poser(self, "pilier_lierre", Vector2i(21, 7), 0)           # Un vieux pilier couvert de lierre : la Crypte n'est pas loin.
	_voile(Color(0.02, 0.1, 0.05, 0.35))                             # Un voile vert sombre (la lumière passe mal sous les sapins).


# ------------------------------------------------------------------ C. LES TERRES BASSES (brume, mares)

func _sol_basses() -> void:
	var eau := {}
	Terrain.tache(eau, Vector2(8, 5), Vector2(4, 2.5), 3)            # Des mares...
	Terrain.tache(eau, Vector2(22, 13), Vector2(5, 3), 5)
	Terrain.tache(eau, Vector2(25, 3), Vector2(3, 2), 9)
	var calque_eau: TileMapLayer = _couche("Eau", -10)
	for c in Terrain.peindre(calque_eau, eau, Terrain.EAU):     # Les cases d'eau (et leur bord) : rien dessus.
		libre[c] = true
	for c in eau:
		libre[Vector2i(c)] = true
	Terrain.animer_eau(calque_eau)
	_sentier([Vector2(0, 10), Vector2(10, 10.5), Vector2(16, 8), Vector2(30, 8.5)], 1.6)   # Une digue de terre entre les mares.


func _decor_basses() -> void:
	_foret(["jeune_arbre", "souche", "rocher"], 5, Rect2i(0, 0, LARGEUR, HAUTEUR))   # Peu d'arbres : un pays ouvert.
	_semer(["herbe_haute", "cailloux", "souche_petite"], 30)
	for c in [Vector2i(5, 7), Vector2i(11, 6), Vector2i(18, 11), Vector2i(26, 11), Vector2i(23, 5)]:   # Roseaux au bord de l'eau.
		Decor.poser(self, "quenouilles", c, 0, true)
	Decor.poser(self, "pilier_brise", Vector2i(14, 13), 0)           # Une ruine dans la vase.
	_voile(Color(0.8, 0.84, 0.86, 0.32))                             # Une brume pâle (étape 5 : « dans la brume des bas-fonds »).


# Un nouveau calque de tuiles (sol peint : terre, eau), sous les personnages.
func _couche(nom: String, z: int) -> TileMapLayer:
	var couche := TileMapLayer.new()
	couche.name = nom
	couche.tile_set = TUILES
	couche.z_index = z
	add_child(couche)
	return couche


# Un voile de couleur sur tout l'écran (brume, pénombre), sous l'interface.
func _voile(couleur: Color) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 1                                                 # (au-dessus de la carte, sous la barre de vie)
	var v := ColorRect.new()
	v.color = couleur
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(v)
	add_child(couche)
