# fumee.gd : panaches de fumée en pixels nets (cheminées, forge, braseros) et braises incandescentes.
# Chaque particule est dessinée par des carrés de pixels entiers (zéro flou), orientée selon le vent (Meteo).
# Rien ne tourne dans les intérieurs, ni quand l'objet est hors de l'écran (pour garder le jeu fluide).

class_name Fumee
extends Node2D

# ------------------------------------------------------------------ RÉGLAGES VISUELS
const Z_FUMEE := 115                                           # Devant les toits et décors, sous la pluie (150).
const MAX_PARTICULES := 24                                     # Plafond par émetteur pour rester très léger.
const COULEURS_FUMEE := [                                      # Gris doux des panaches (cheminée, brasero).
	Color(0.84, 0.85, 0.88, 0.68),                             # Clair et léger.
	Color(0.74, 0.76, 0.80, 0.62),                             # Gris moyen.
	Color(0.64, 0.66, 0.72, 0.56),                             # Un peu plus dense.
]
const COULEURS_FUMEE_FORGE := [                                # Suie chaude et grise de la forge.
	Color(0.46, 0.44, 0.46, 0.72),                             # Gris sombre de charbon.
	Color(0.58, 0.55, 0.56, 0.66),                             # Gris moyen.
	Color(0.70, 0.66, 0.64, 0.58),                             # Gris plus clair en montant.
]
const COULEURS_BRAISES := [                                    # Étincelles vives de la forge et des braseros.
	Color(1.00, 0.92, 0.42, 1.0),                              # Jaune incandescent.
	Color(1.00, 0.60, 0.16, 1.0),                              # Orange vif.
	Color(0.95, 0.34, 0.10, 0.95),                             # Rouge braise.
]

# ------------------------------------------------------------------ CONFIGURATION DE CET ÉMETTEUR
@export_enum("cheminee", "forge_fumee", "braises", "brasero") var mode := "cheminee"   # Type d'effet.
@export var graine := 0                                        # Graine propre à cet objet (évite la synchro entre maisons).

var _particules: Array[Dictionary] = []                        # Particules actives : {"pos", "vel", "age", "vie", "taille", "couleur"}.
var _hasard := RandomNumberGenerator.new()                     # Générateur local reproductible.
var _attente := 0.0                                            # Temps restant avant la prochaine particule.
var _temps := 0.0                                              # Horloge locale (pour les cycles allumé/pause des cheminées).
var _phase := 0.0                                              # Déphasage propre à cette cheminée (en secondes).
var _matiere_braise: CanvasItemMaterial                        # Matière non assombrie la nuit pour les braises.


func _init() -> void:
	z_index = Z_FUMEE                                          # Dessin au-dessus des toits et des arbres.
	z_as_relative = false                                      # Indépendant du parent (sinon le tri Y le déplacerait).


func _ready() -> void:
	if graine == 0:                                            # Si aucune graine n'a été fournie :
		graine = hash(global_position)                         #   on la déduit de sa position dans le monde.
	_hasard.seed = graine                                      # Initialise le hasard reproductible.
	_phase = float(posmod(graine, 1000)) * 0.037               # Décalage temporel entre cheminées (0 à 37 s).
	_attente = _hasard.randf_range(0.05, 0.45)                 # Premier souffle décalé.
	if mode == "braises":                                      # Les braises brillent même dans le noir :
		_matiere_braise = CanvasItemMaterial.new()             #   on utilise un rendu non assombri par la nuit.
		_matiere_braise.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = _matiere_braise


# Vrai si cet émetteur est dehors (jamais de fumée de toit dans un intérieur).
func _est_exterieur() -> bool:
	var n: Node = get_parent()                                 # On remonte jusqu'à la Zone parente.
	while n != null:
		if n is Zone:
			return (n as Zone).exterieur                       # Dehors = vrai, intérieur = faux.
		n = n.get_parent()
	return true                                                # Hors carte (test unitaire) : autorisé.


# Vrai si la source est dans ou tout près de la zone visible à l'écran.
func _visible_a_l_ecran() -> bool:
	if not is_inside_tree():                                   # Pas dans l'arbre : rien à dessiner.
		return false
	var vp := get_viewport()                                   # Fenêtre / caméra courante.
	if vp == null:
		return true
	var t := vp.get_canvas_transform()                         # Transformation caméra -> écran.
	var echelle := t.get_scale()                               # Facteur de zoom.
	if echelle.x <= 0.0 or echelle.y <= 0.0:
		return true
	var coin := t.affine_inverse() * Vector2.ZERO              # Coin haut-gauche visible dans le monde.
	var taille := vp.get_visible_rect().size / echelle         # Taille visible en pixels du monde.
	var vue := Rect2(coin, taille).grow(96.0)                  # Marge de 3 cases pour voir arriver la fumée.
	return vue.has_point(global_position)                      # Vrai si l'émetteur est à l'écran.


# Indique si cette cheminée fume à l'heure et à la graine données (surtout matin et soir, jamais toutes en même temps).
static func cheminee_active(heure: float, g: int, temps: float) -> bool:
	var h := fposmod(heure, 24.0)                              # Heure normalisée entre 0 et 24.
	var proba := 0.25                                          # Journée (milieu de journée) : quelques cheminées seulement.
	if (h >= 5.5 and h < 10.0) or (h >= 17.5 and h < 22.5):    # Matin et soir (repas, veillée) :
		proba = 0.72                                           #   la plupart des cheminées fument.
	elif h >= 22.5 or h < 5.5:                                 # Nuit profonde :
		proba = 0.12                                           #   rares feux qui couvent.
	var tranche := int(floor(temps / 28.0))                    # Cycle lent de 28 secondes par maison.
	var tirage := float(posmod(hash(Vector3i(g, tranche, int(h))), 100)) / 100.0   # Score stable par tranche.
	if tirage >= proba:                                        # Cette maison ne fume pas durant cette tranche.
		return false
	var dans_cycle := fmod(temps + float(posmod(g, 97)) * 0.29, 28.0)   # Décalage dans le cycle de 28 s.
	return dans_cycle < 18.0                                   # 18 s de panache, puis 10 s de pause.


# Renvoie la poussée horizontale du vent selon la météo de la zone (0 = calme, > 0 = vers la droite).
func _vent_horizontal() -> float:
	var arbre := get_tree() if is_inside_tree() else null      # Accès à l'arbre de scène.
	if arbre == null:
		return 4.0                                             # Brise légère par défaut.
	var m := arbre.get_first_node_in_group("meteo") as Meteo   # Nœud météo actif.
	if m == null:
		return 4.0                                             # Brise légère sans nœud météo.
	return 3.0 + 18.0 * m.force_vent_decor()                   # Plus fort par temps couvert, pluie ou orage.


func _process(delta: float) -> void:
	if not _est_exterieur():                                   # Jamais d'effet en intérieur :
		if not _particules.is_empty():
			_particules.clear()
			queue_redraw()
		return
	if not _visible_a_l_ecran():                               # Hors écran : on met en pause et on libère la liste.
		if not _particules.is_empty():
			_particules.clear()
			queue_redraw()
		return
	_temps += delta                                            # Avance l'horloge locale.
	var doit_emettre := true                                   # Forge et braseros brûlent en continu.
	if mode == "cheminee":                                     # Cheminées : seulement selon l'heure et le cycle.
		doit_emettre = cheminee_active(Horloge.heure, graine, _temps + _phase)
	if doit_emettre:
		_attente -= delta                                      # Compte à rebours avant la prochaine particule.
		while _attente <= 0.0 and _particules.size() < MAX_PARTICULES:
			_emettre()                                         # Crée une particule.
			_attente += _intervalle()                          # Calcule le prochain délai.
	var vent := _vent_horizontal()                             # Dérive horizontale due au vent.
	var i := _particules.size() - 1                            # Parcourt à l'envers pour supprimer les particules finies.
	while i >= 0:
		var p := _particules[i]
		p["age"] = float(p["age"]) + delta                     # Vieillit la particule.
		if float(p["age"]) >= float(p["vie"]):                 # Fin de vie :
			_particules.remove_at(i)                           #   on la retire.
			i -= 1
			continue
		var v: Vector2 = p["vel"]                              # Vitesse actuelle.
		if mode == "braises":                                  # Les braises sautillent légèrement avec le vent :
			v.x += sin(float(p["age"]) * 9.0 + float(p["phase"])) * 10.0 * delta + vent * 0.25 * delta
		else:                                                  # La fumée dérive doucement vers le côté du vent :
			v.x = lerpf(v.x, vent, minf(1.0, delta * 1.4))
		p["vel"] = v
		p["pos"] = (p["pos"] as Vector2) + v * delta           # Avance la position.
		i -= 1
	if not _particules.is_empty() or doit_emettre:             # Redessine s'il y a quelque chose à afficher.
		queue_redraw()


# Délai entre deux particules selon le type d'émetteur.
func _intervalle() -> float:
	match mode:
		"forge_fumee":
			return _hasard.randf_range(0.18, 0.34)             # Panache soutenu sur la cheminée de forge.
		"brasero":
			return _hasard.randf_range(0.28, 0.55)             # Fumée légère au-dessus des braseros.
		"braises":
			return _hasard.randf_range(0.14, 0.32)             # Étincelles régulières.
		_:
			return _hasard.randf_range(0.26, 0.48)             # Volutes calmes de cheminée de maison.


# Ajoute une nouvelle particule au point d'émission.
func _emettre() -> void:
	if mode == "braises":                                      # Petite étincelle vive qui monte vite et s'éteint :
		_particules.append({
			"pos": Vector2(_hasard.randf_range(-5.0, 5.0), _hasard.randf_range(-2.0, 2.0)),
			"vel": Vector2(_hasard.randf_range(-6.0, 6.0), _hasard.randf_range(-28.0, -16.0)),
			"age": 0.0,
			"vie": _hasard.randf_range(0.45, 0.95),
			"taille": 1 if _hasard.randf() < 0.65 else 2,      # 1x1 ou 2x2 px bien net.
			"phase": _hasard.randf() * TAU,
			"couleur": COULEURS_BRAISES[_hasard.randi_range(0, COULEURS_BRAISES.size() - 1)],
		})
		return
	var palette := COULEURS_FUMEE_FORGE if mode == "forge_fumee" else COULEURS_FUMEE
	var vitesse_y := _hasard.randf_range(-19.0, -13.0) if mode == "forge_fumee" else _hasard.randf_range(-15.0, -10.0)
	_particules.append({
		"pos": Vector2(_hasard.randf_range(-3.0, 3.0), _hasard.randf_range(-1.0, 1.0)),
		"vel": Vector2(_hasard.randf_range(-2.0, 2.0), vitesse_y),
		"age": 0.0,
		"vie": _hasard.randf_range(1.6, 2.5),
		"taille": 2 if mode == "brasero" else _hasard.randi_range(2, 3),
		"phase": _hasard.randf() * TAU,
		"couleur": palette[_hasard.randi_range(0, palette.size() - 1)],
	})


func _draw() -> void:
	for p in _particules:                                      # Chaque particule est un carré en pixels entiers.
		var ratio := clampf(float(p["age"]) / float(p["vie"]), 0.0, 1.0)
		var base: Color = p["couleur"]                         # Couleur d'origine.
		var c := Color(base.r, base.g, base.b, base.a * (1.0 - ratio * ratio))   # S'efface doucement à la fin.
		var taille := int(p["taille"])                         # Taille de départ (1, 2 ou 3 px).
		if mode != "braises" and ratio > 0.45:                 # Les volutes de fumée s'élargissent d'1 px en montant.
			taille += 1
		var coin := (p["pos"] as Vector2).floor()              # Coordonnées entières = zéro flou.
		draw_rect(Rect2(coin, Vector2(taille, taille)), c)     # Carré net de pixels.
