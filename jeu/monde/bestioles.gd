# bestioles.gd : papillons le jour près des fleurs, lucioles la nuit près de l'eau et des arbres.
# Aucune bestiole sous la pluie ni dans les intérieurs. Peu nombreuses et animées uniquement à l'écran.

class_name Bestioles
extends Node2D

# ------------------------------------------------------------------ RÉGLAGES
const Z_BESTIOLES := 120                                       # Au-dessus des personnages et fleurs, sous la pluie (150).
const MAX_PAPILLONS := 6                                       # Peu de papillons à l'écran à la fois.
const MAX_LUCIOLES := 8                                        # Peu de lucioles à l'écran à la fois.
const ARBRES := ["chene", "jeune_arbre", "pommier", "sapin", "arbre_rond", "vieux_chene"]   # Types d'arbres repérés.
const COULEURS_PAPILLONS := [                                  # Couleurs douces et naturelles des ailes :
	Color(0.98, 0.85, 0.28),                                   #   jaune citron / bouton d'or,
	Color(0.45, 0.78, 0.98),                                   #   bleu azuré,
	Color(0.95, 0.52, 0.20),                                   #   orangé / vulcain,
	Color(0.98, 0.95, 0.86),                                   #   blanc crème / piéride.
]
const COULEUR_LUCIOLE := Color(0.92, 1.0, 0.45)                # Cœur vert-doré lumineux.
const COULEUR_HALO_LUCIOLE := Color(1.0, 0.88, 0.35)           # Halo chaud autour de la luciole.

# ------------------------------------------------------------------ ÉTAT
var zone: Zone                                                 # Carte parente.
var spots_fleurs: Array[Vector2] = []                          # Positions des fleurs de la carte.
var spots_nature: Array[Vector2] = []                          # Positions des arbres et de l'eau.
var papillons: Array[Dictionary] = []                          # Papillons actifs à l'écran.
var lucioles: Array[Dictionary] = []                           # Lucioles actives à l'écran.
var hasard := RandomNumberGenerator.new()                      # Hasard local reproductible.

var _a_recenser := true                                        # Vrai quand la liste des fleurs/arbres est à refaire.
var _temps := 0.0                                              # Horloge locale pour les pulsations et battements d'ailes.
var _avant_papillon := 0.2                                     # Délai avant d'ajouter un papillon.
var _avant_luciole := 0.2                                      # Délai avant d'ajouter une luciole.
var _calque_papillons: Node2D                                  # Calque normal (suit la lumière du jour).
var _calque_lucioles: Node2D                                   # Calque non assombri (les lucioles brillent la nuit).


func _init() -> void:
	name = "Bestioles"                                         # Nom fixe (retrouvé facilement par les tests).
	z_index = Z_BESTIOLES                                      # Dessin au-dessus des fleurs et persos.
	z_as_relative = false                                      # Indépendant du tri Y du parent.
	hasard.seed = 6363                                         # Graine fixe de départ.
	_calque_papillons = Node2D.new()                           # Sous-calque des papillons...
	_calque_papillons.name = "Papillons"
	_calque_papillons.draw.connect(_dessiner_papillons)
	add_child(_calque_papillons)
	_calque_lucioles = Node2D.new()                            # Sous-calque des lucioles (non assombri la nuit)...
	_calque_lucioles.name = "Lucioles"
	var mat_luciole := CanvasItemMaterial.new()
	mat_luciole.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_calque_lucioles.material = mat_luciole
	_calque_lucioles.draw.connect(_dessiner_lucioles)
	add_child(_calque_lucioles)


func _ready() -> void:
	zone = get_parent() as Zone                                # La carte parente.
	if zone != null:
		zone.child_entered_tree.connect(_sur_enfant_change)
		zone.child_exiting_tree.connect(_sur_enfant_change)


func _sur_enfant_change(noeud: Node) -> void:
	if noeud is Decor or noeud is TileMapLayer:                # Nouvelles fleurs, arbres ou eau : on recensera au prochain tour.
		_a_recenser = true


# Recense les fleurs, les arbres et l'eau de la carte.
func recenser() -> void:
	_a_recenser = false
	spots_fleurs.clear()
	spots_nature.clear()
	if zone == null or not zone.exterieur:                     # Rien dans les intérieurs.
		return
	for enfant in zone.get_children():                         # Parcours des décors (fleurs et arbres) :
		if not enfant.is_inside_tree() or enfant.is_queued_for_deletion():
			continue
		if enfant is Decor:
			var d := enfant as Decor
			if d.type.begins_with("fleurs_"):
				spots_fleurs.append(d.position + Vector2(16.0, -16.0))
			elif d.type in ARBRES:
				spots_nature.append(d.position + Vector2(16.0, -34.0))
	var eau := zone.get_node_or_null("Eau") as TileMapLayer    # Échantillon de cases d'eau (1 sur 3 pour rester léger) :
	if eau != null:
		for c in eau.get_used_cells():
			if posmod(c.x * 3 + c.y * 5, 3) == 0:
				spots_nature.append(Personnage.centre(c))


# Rectangle visible à l'écran, en coordonnées de la carte.
func vue() -> Rect2:
	if not is_inside_tree():
		return Rect2(0, 0, 640, 360)
	var vp := get_viewport()
	if vp == null:
		return Rect2(0, 0, 640, 360)
	var t := vp.get_canvas_transform()
	var echelle := t.get_scale()
	if echelle.x <= 0.0 or echelle.y <= 0.0:
		return Rect2(0, 0, 640, 360)
	var coin := t.affine_inverse() * Vector2.ZERO
	return Rect2(to_local(coin), vp.get_visible_rect().size / echelle)


# Vrai s'il pleut (pluie ou orage) sur cette carte.
func _il_pleut() -> bool:
	if zone == null or not zone.exterieur:
		return false
	if zone.meteo != "":
		return Meteo.il_pleut(zone.meteo)
	var m := zone.get_node_or_null("Meteo") as Meteo
	if m != null:
		return Meteo.il_pleut(m.lieu)
	return false


# Vrai le jour (heures où les papillons volent).
func _est_jour() -> bool:
	return Horloge.heure >= 6.5 and Horloge.heure < 20.0


# Vrai la nuit (heures où les lucioles brillent).
func _est_nuit() -> bool:
	return Horloge.est_nuit() or Horloge.heure >= 20.0 or Horloge.heure < 5.5


func _process(delta: float) -> void:
	if zone != null and not zone.exterieur:                    # Jamais de bestioles à l'intérieur :
		if not papillons.is_empty() or not lucioles.is_empty():
			papillons.clear()
			lucioles.clear()
			_calque_papillons.queue_redraw()
			_calque_lucioles.queue_redraw()
		return
	if _a_recenser:                                            # Met à jour la carte des fleurs, arbres et eau si besoin.
		recenser()
	_temps += delta
	var pluie := _il_pleut()                                   # Pluie ou orage : aucune bestiole ne sort.
	var rect_vue := vue().grow(32.0)                           # Zone visible à l'écran (+ petite marge).
	_maj_papillons(delta, pluie, rect_vue)                     # Papillons de jour.
	_maj_lucioles(delta, pluie, rect_vue)                      # Lucioles de nuit.
	if not papillons.is_empty():
		_calque_papillons.queue_redraw()
	if not lucioles.is_empty():
		_calque_lucioles.queue_redraw()


# Met à jour les papillons (actifs seulement le jour, sans pluie, et sur les fleurs visibles à l'écran).
func _maj_papillons(delta: float, pluie: bool, rect_vue: Rect2) -> void:
	var actif := not pluie and _est_jour() and not spots_fleurs.is_empty()
	if not actif:                                              # Nuit ou pluie : on fait disparaître rapidement.
		if not papillons.is_empty():
			papillons.clear()
			_calque_papillons.queue_redraw()
		return
	var visibles := spots_fleurs.filter(func(s: Vector2) -> bool: return rect_vue.has_point(s))
	var cible_nb := mini(MAX_PAPILLONS, maxi(0, (visibles.size() + 2) / 3))
	if not visibles.is_empty() and papillons.size() < cible_nb:
		_avant_papillon -= delta
		if _avant_papillon <= 0.0:
			_avant_papillon = hasard.randf_range(0.35, 0.9)
			var spot: Vector2 = visibles[hasard.randi_range(0, visibles.size() - 1)]
			papillons.append({
				"centre": spot,
				"pos": spot + Vector2(hasard.randf_range(-10.0, 10.0), hasard.randf_range(-8.0, 6.0)),
				"vel": Vector2(hasard.randf_range(-14.0, 14.0), hasard.randf_range(-10.0, 10.0)),
				"phase": hasard.randf() * TAU,
				"pose": 0.0,
				"couleur": COULEURS_PAPILLONS[hasard.randi_range(0, COULEURS_PAPILLONS.size() - 1)],
			})
	var marge_vue := rect_vue.grow(32.0)
	var i := papillons.size() - 1
	while i >= 0:
		var p := papillons[i]
		if not marge_vue.has_point(p["pos"]):                  # Sorti de l'écran : supprimé pour rester fluide.
			papillons.remove_at(i)
			i -= 1
			continue
		if float(p["pose"]) > 0.0:                             # Posé un instant sur une fleur :
			p["pose"] = float(p["pose"]) - delta
			p["phase"] = float(p["phase"]) + delta * 4.0       # Battement d'ailes très lent au repos.
			if float(p["pose"]) <= 0.0:
				p["vel"] = Vector2(hasard.randf_range(-16.0, 16.0), hasard.randf_range(-12.0, 12.0))
		else:                                                  # En vol : volette autour de son massif de fleurs.
			p["phase"] = float(p["phase"]) + delta * 15.0
			var vers_centre: Vector2 = (p["centre"] as Vector2) - (p["pos"] as Vector2)
			var v: Vector2 = p["vel"]
			v += vers_centre * (1.8 * delta)                   # Reste attiré par ses fleurs.
			v += Vector2(sin(_temps * 3.1 + float(p["phase"])) * 18.0, cos(_temps * 2.7 + float(p["phase"])) * 14.0) * delta
			if v.length() > 22.0:
				v = v.normalized() * 22.0
			p["vel"] = v
			p["pos"] = (p["pos"] as Vector2) + v * delta
			if vers_centre.length() < 8.0 and hasard.randf() < 0.45 * delta:
				p["pose"] = hasard.randf_range(0.7, 1.8)       # Se pose brièvement sur une fleur.
		i -= 1


# Met à jour les lucioles (actives seulement la nuit, sans pluie, près de l'eau et des arbres visibles).
func _maj_lucioles(delta: float, pluie: bool, rect_vue: Rect2) -> void:
	var actif := not pluie and _est_nuit() and not spots_nature.is_empty()
	if not actif:                                              # Jour ou pluie : aucune luciole.
		if not lucioles.is_empty():
			lucioles.clear()
			_calque_lucioles.queue_redraw()
		return
	var visibles := spots_nature.filter(func(s: Vector2) -> bool: return rect_vue.has_point(s))
	var cible_nb := mini(MAX_LUCIOLES, maxi(0, (visibles.size() + 1) / 2))
	if not visibles.is_empty() and lucioles.size() < cible_nb:
		_avant_luciole -= delta
		if _avant_luciole <= 0.0:
			_avant_luciole = hasard.randf_range(0.3, 0.85)
			var spot: Vector2 = visibles[hasard.randi_range(0, visibles.size() - 1)]
			lucioles.append({
				"centre": spot,
				"pos": spot + Vector2(hasard.randf_range(-16.0, 16.0), hasard.randf_range(-14.0, 14.0)),
				"vel": Vector2(hasard.randf_range(-8.0, 8.0), hasard.randf_range(-6.0, 6.0)),
				"phase": hasard.randf() * TAU,
				"rythme": hasard.randf_range(2.0, 3.2),
			})
	var marge_vue := rect_vue.grow(32.0)
	var i := lucioles.size() - 1
	while i >= 0:
		var l := lucioles[i]
		if not marge_vue.has_point(l["pos"]):                  # Sortie de l'écran : supprimée pour rester fluide.
			lucioles.remove_at(i)
			i -= 1
			continue
		var vers_centre: Vector2 = (l["centre"] as Vector2) - (l["pos"] as Vector2)
		var v: Vector2 = l["vel"]
		v += vers_centre * (0.9 * delta)
		v += Vector2(sin(_temps * 1.4 + float(l["phase"])) * 9.0, cos(_temps * 1.1 + float(l["phase"])) * 7.0) * delta
		if v.length() > 12.0:
			v = v.normalized() * 12.0
		l["vel"] = v
		l["pos"] = (l["pos"] as Vector2) + v * delta
		i -= 1


# Dessine chaque papillon en pixels nets (corps sombre + deux petites ailes qui battent).
func _dessiner_papillons() -> void:
	for p in papillons:
		var c: Color = p["couleur"]
		var pos := (p["pos"] as Vector2).floor()
		var ouvert := absf(sin(float(p["phase"])))             # 0 = ailes repliées, 1 = ailes ouvertes.
		_calque_papillons.draw_rect(Rect2(pos, Vector2(1, 2)), Color(0.16, 0.12, 0.10))   # Petit corps sombre.
		if ouvert > 0.45:                                      # Ailes ouvertes (2x2 px de chaque côté).
			_calque_papillons.draw_rect(Rect2(pos + Vector2(-2, -1), Vector2(2, 2)), c)
			_calque_papillons.draw_rect(Rect2(pos + Vector2(1, -1), Vector2(2, 2)), c)
			_calque_papillons.draw_rect(Rect2(pos + Vector2(-2, -1), Vector2(1, 1)), c.lightened(0.25))
			_calque_papillons.draw_rect(Rect2(pos + Vector2(2, -1), Vector2(1, 1)), c.lightened(0.25))
		else:                                                  # Ailes relevées (1x2 px de part et d'autre).
			_calque_papillons.draw_rect(Rect2(pos + Vector2(-1, -2), Vector2(1, 2)), c.darkened(0.12))
			_calque_papillons.draw_rect(Rect2(pos + Vector2(1, -2), Vector2(1, 2)), c.darkened(0.12))


# Dessine chaque luciole en pixels nets : halo doux doré + cœur brillant qui pulse doucement.
func _dessiner_lucioles() -> void:
	for l in lucioles:
		var pos := (l["pos"] as Vector2).floor()
		var onde := 0.5 + 0.5 * sin(_temps * float(l["rythme"]) + float(l["phase"]))
		var lueur := 0.22 + 0.78 * pow(onde, 1.5)              # Battement lumineux doux.
		_calque_lucioles.draw_rect(Rect2(pos + Vector2(-1, -1), Vector2(4, 4)), Color(COULEUR_HALO_LUCIOLE, 0.28 * lueur))
		_calque_lucioles.draw_rect(Rect2(pos, Vector2(2, 2)), Color(COULEUR_LUCIOLE, 0.95 * lueur))
		if lueur > 0.65:                                       # Petit éclat clair au sommet de la pulsation.
			_calque_lucioles.draw_rect(Rect2(pos, Vector2(1, 1)), Color(1.0, 1.0, 0.88, lueur))
