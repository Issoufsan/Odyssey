# zone.gd : une carte du monde (un village, une route, une forêt...).
# Elle sait quelles cases sont bloquées (murs, arbres, eau) et qui occupe chaque case.
#
# Les cases bloquées viennent du calque "Obstacles" : toute tuile posée sur ce calque bloque.
# (Plus tard : des tuiles spéciales pour l'eau, les hautes herbes, les portes...)

class_name Zone
extends Node2D

const SCRIPT_BESTIOLES := preload("res://jeu/monde/bestioles.gd")   # Papillons et lucioles (preload sûr en headless).

@export var nom_de_la_zone := ""   # Le nom affiché en arrivant (ex : « Valcreux »).
@export var exterieur := true      # Dehors = lumière selon l'heure ; dedans = lumière fixe.
@export var lumiere_interieure := Color(1, 0.93, 0.82)   # La lumière d'un intérieur (bougies : un peu chaude).
@export var ombres := true          # Vrai = ombres (soleil dehors, ombres douces dedans ; voir ombres.gd). Partout depuis le 08/12 (« tout ce qui est posé a une ombre »).
@export var decor_combat := ""   # Le fond des combats ici : "prairie", "foret", "marais", "crypte" ("" = d'après « meteo » ; voir combat.gd).
@export var meteo := ""          # Le LIEU pour la météo (voir meteo.gd) : "village", "champs", "lisiere"... ("" = pas de météo).
@export var donjon := false      # Vrai = un DONJON : on ne sauvegarde librement que près d'un AUTEL (voir sauvegarde.gd).

var occupants := {}                # case -> qui l'occupe (personnage, objet...).
var sol: TileMapLayer              # Le calque du sol (donne la taille de la carte).
var obstacles: TileMapLayer        # Le calque des obstacles (bloquants).


func _enter_tree() -> void:
	add_to_group("zone")           # Les personnages retrouvent la carte grâce à ce groupe.


func _ready() -> void:
	sol = get_node_or_null("Sol")
	obstacles = get_node_or_null("Obstacles")
	# ORDRE D'AFFICHAGE :
	# - le sol est TOUJOURS dessous (z_index négatif) : il ne peut jamais recouvrir un personnage ;
	# - les personnages sont triés selon leur hauteur à l'écran ("Y-sort") : celui qui est plus bas
	#   (plus près de nous) est dessiné devant. Sans ça, un PNJ pouvait passer « sur » le héros.
	y_sort_enabled = true
	if sol:
		sol.z_index = -10
	if obstacles:
		obstacles.z_index = -9   # (rochers plats pour l'instant ; les objets hauts seront triés comme les persos)
	if ombres and Ombres.actives and get_node_or_null("Ombres") == null:   # Ombres demandées (et pas encore là) :
		add_child(Ombres.new())                                              #   un seul nœud dessine toutes les ombres.
	if meteo != "" and get_node_or_null("Meteo") == null:                 # Météo demandée (et pas encore là) :
		add_child(Meteo.new())                                               #   un seul nœud dessine la pluie, la brume, les feuilles.
	if exterieur and get_node_or_null("Bestioles") == null:                # Dehors : papillons le jour et lucioles la nuit.
		add_child(SCRIPT_BESTIOLES.new())
	child_entered_tree.connect(_sur_decor_herbe_change)                    # Met à jour l'index des hautes herbes...
	child_exiting_tree.connect(_sur_decor_herbe_change)                    # ... quand un décor arrive ou part.


# TRANSPARENCE AUTOMATIQUE : à chaque image, la carte prévient les objets proches du héros
# (maisons, arbres, puits...) de sa position : ceux qui le cachent deviennent à moitié transparents.
const PORTEE_TRANSPARENCE := 12 * 32          # Seuls les objets à moins de 12 cases du héros (rapide, même avec 400 objets).
var _heros: Node2D                            # Le héros, s'il est dans cette carte (retrouvé grâce au groupe "heros").
var _proches: Array[Node] = []                # Les objets prévenus à l'image précédente.
var _herbes_par_case := {}                    # case (Vector2i) -> Array[Decor] de touffes qui s'écartent.
var _a_recenser_herbes := true                # Vrai quand la carte des touffes d'herbe est à reconstruire.
var _herbes_passants: Array[Decor] = []       # Touffes touchées par des villageois à l'image précédente.


func _sur_decor_herbe_change(noeud: Node) -> void:
	if noeud is Decor:
		_a_recenser_herbes = true


# Construit l'index rapide case -> touffes d'herbe qui frémissent au passage.
func _recenser_herbes() -> void:
	_a_recenser_herbes = false
	_herbes_par_case.clear()
	for enfant in get_children():
		if not enfant.is_inside_tree() or enfant.is_queued_for_deletion():
			continue
		if enfant is Decor and (enfant as Decor).fiche.get("ecarte", false):
			var c := (enfant as Decor).case_ancrage()
			if not _herbes_par_case.has(c):
				_herbes_par_case[c] = []
			(_herbes_par_case[c] as Array).append(enfant)


# Fait frémir les herbes hautes traversées par les villageois visibles (en plus du héros).
func _maj_herbes_passants() -> void:
	if _a_recenser_herbes:
		_recenser_herbes()
	var nouvelles: Array[Decor] = []
	if not _herbes_par_case.is_empty():
		var rect_vue := _rect_visible()
		for enfant in get_children():
			if not (enfant is Personnage) or enfant == _heros or enfant.is_in_group("heros"):
				continue
			var perso := enfant as Personnage
			if not perso.visible or not perso.is_inside_tree():
				continue
			if not rect_vue.has_point(perso.global_position):        # Hors écran : on n'anime rien.
				continue
			var pos := perso.global_position
			for dx in range(-1, 2):                                  # Vérifie la case du PNJ et ses voisines immédiates.
				for dy in range(-1, 2):
					var c := perso.case + Vector2i(dx, dy)
					for touffe in _herbes_par_case.get(c, []):
						if is_instance_valid(touffe):
							(touffe as Decor).maj_passage_herbe(perso, pos)
							if not nouvelles.has(touffe):
								nouvelles.append(touffe)
	for ancienne in _herbes_passants:                                # Libère les touffes que les PNJ viennent de quitter.
		if is_instance_valid(ancienne) and not nouvelles.has(ancienne):
			for enfant in get_children():
				if enfant is Personnage and enfant != _heros and not enfant.is_in_group("heros"):
					ancienne.maj_passage_herbe(enfant, Vector2(-99999.0, -99999.0))
	_herbes_passants = nouvelles


# Rectangle visible à l'écran en pixels du monde (avec marge de 2 cases).
func _rect_visible() -> Rect2:
	var vp := get_viewport() if is_inside_tree() else null
	if vp == null:
		return Rect2(-100000, -100000, 200000, 200000)
	var t := vp.get_canvas_transform()
	var echelle := t.get_scale()
	if echelle.x <= 0.0 or echelle.y <= 0.0:
		return Rect2(-100000, -100000, 200000, 200000)
	var coin := t.affine_inverse() * Vector2.ZERO
	return Rect2(coin, vp.get_visible_rect().size / echelle).grow(64.0)


func _process(_delta: float) -> void:
	if _heros == null or not is_instance_valid(_heros) or _heros.get_parent() != self:  # Pas de héros connu ici :
		_heros = get_tree().get_first_node_in_group("heros") as Node2D                   #   on le cherche...
		if _heros == null or _heros.get_parent() != self:                                #   ... il n'est pas dans cette carte :
			_heros = null                                                                #   on l'oublie.
	_maj_herbes_passants()                                                               # Herbes traversées par les villageois (même sans héros en test).
	if _heros == null:
		return                                                                           # Sans héros : pas de transparence autour de lui.
	var ici := _heros.position                                    # Le héros, en pixels de la carte.
	var ou := _heros.global_position                              # Le héros, en pixels du monde (ce qu'attendent les objets).
	var portee2 := PORTEE_TRANSPARENCE * PORTEE_TRANSPARENCE      # La portée au carré (plus rapide à comparer).
	var anciens := _proches                                       # Les objets prévenus la dernière fois.
	_proches = []                                                 # La nouvelle liste.
	for enfant in get_children():                                 # Chaque objet de la carte...
		if enfant is Node2D and enfant.position.distance_squared_to(ici) < portee2 and enfant.has_method("maj_transparence"):
			enfant.maj_transparence(ou)                           # ... proche du héros : prévenu,
			_proches.append(enfant)                               # ... et noté.
	for enfant in anciens:                                        # Ceux qui étaient proches et ne le sont plus...
		if is_instance_valid(enfant) and not _proches.has(enfant):
			enfant.maj_transparence(ou)                           # ... prévenus une dernière fois (ils redeviennent opaques).


# Vrai si on peut marcher sur cette case.
func est_libre(c: Vector2i, qui: Node = null) -> bool:
	if not bords_en_cases().has_point(c):                     # Hors de la carte.
		return false
	if obstacles and obstacles.get_cell_source_id(c) != -1:  # Un obstacle posé là.
		return false
	var occupant = occupants.get(c)
	return occupant == null or occupant == qui                # Personne d'autre dessus.


func occuper(c: Vector2i, qui: Node) -> void:
	occupants[c] = qui


func liberer(c: Vector2i, qui: Node) -> void:
	if occupants.get(c) == qui:
		occupants.erase(c)


# Bloque les POINTES d'eau (#37) : les cases où l'eau ne touche qu'un coin, encore libres une fois toute la carte posée.
# Appelé en DERNIER par chaque carte : les décors, les habitants et les animaux gardent donc leur place.
# « permises » : les cases où l'on doit pouvoir marcher quand même (pont, gué, chemin...).
func bloquer_pointes_d_eau(permises: Array = []) -> void:
	var eau := get_node_or_null("Eau") as TileMapLayer         # Le calque de l'eau de la carte.
	if eau == null:                                           # Pas d'eau ici : rien à faire.
		return
	for c in eau.get_used_cells():                            # Chaque case qui montre de l'eau...
		if est_libre(c) and not permises.has(c):              # ... encore libre, et pas un passage :
			occuper(c, self)                                  # ... on ne marche plus dessus.


# Le rectangle de la carte, en cases.
func bords_en_cases() -> Rect2i:
	return sol.get_used_rect() if sol else Rect2i(0, 0, 40, 30)


# Le rectangle de la carte, en pixels.
func bords_en_pixels() -> Rect2i:
	var r := bords_en_cases()
	return Rect2i(r.position * Personnage.TAILLE_CASE, r.size * Personnage.TAILLE_CASE)


# La sortie posée sur cette case (ou null s'il n'y en a pas).
func sortie_a(c: Vector2i) -> Sortie:
	for enfant in get_children():
		if enfant is Sortie and enfant.contient(c):
			return enfant
	return null


# L'objet avec lequel on peut agir sur cette case (le dernier posé gagne : le pain sur la table), ou null.
func objet_interactif_a(c: Vector2i) -> Decor:
	var trouve: Decor = null
	for enfant in get_children():
		if enfant is Decor and enfant.est_interactif() and enfant.cases_couvertes().has(c):
			trouve = enfant
	return trouve
