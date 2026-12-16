# compagnon.gd : filme Lysa qui suit le héros dans le bac à sable compagnons (marche, clôture à contourner, demi-tour, course, arrêt).
# Produit captures/compagnon/ : une planche de vignettes par moment, et une photo de Lysa assise.
# Lancement : godot --path . res://outils/captures/compagnon.tscn

extends Node

const DOSSIER := "res://captures/compagnon/"                          # Où ranger les photos.
const CARTE := "res://jeu/essai/bac_a_sable_compagnons.tscn"          # Le bac à sable des compagnons.
const COLONNES := 5                                                   # Vignettes par ligne.
const VIGNETTE := Vector2i(384, 256)                                  # Taille d'une vignette (12 x 8 cases, en pixels du jeu).

# Les moments filmés : [nom, touches gardées, secondes, secondes entre deux vignettes].
const MOMENTS := [
	["1_marche", ["droite"], 3.0, 0.2],
	["2_cloture", ["haut"], 1.2, 0.12],
	["3_cloture", ["droite"], 2.4, 0.16],
	["4_demi_tour", ["gauche"], 1.6, 0.1],
	["5_course", ["droite", "courir"], 1.6, 0.1],
	["6_arret", [], 3.0, 0.3],
	["8_fleurs", ["bas"], 0.5, 0.25],
	["9_fleurs", [], 6.0, 0.5],
]

var monde: Monde                                                      # Le vrai monde du jeu.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	Horloge.en_pause = true                                           # Plein jour tout le temps.
	Horloge.regler(12.0)
	monde = Monde.new()
	add_child(monde)
	monde.demarrer(CARTE, Vector2i(3, 11), Vector2i.RIGHT, ApparenceHeros.par_defaut())
	monde._maj_lumiere()
	await get_tree().create_timer(2.5).timeout                        # Lysa vient à côté du héros.
	for m in MOMENTS:
		await _filmer(m[0], m[1], m[2], m[3])
	await get_tree().create_timer(Compagnon.DELAI_ASSIS).timeout      # Le héros ne bouge plus : elle s'assoit.
	print("assise : ", monde.zone.lysa.assis)
	await _filmer("7_assise", [], 0.2, 0.3)
	get_tree().quit()


# Garde ces touches appuyées et range une vignette à intervalle régulier, centrée sur le héros.
func _filmer(nom: String, touches: Array, duree: float, pas: float) -> void:
	var vues: Array[Image] = []                                       # Les vignettes.
	for t in touches:
		Input.action_press(t)
	var fin := Time.get_ticks_msec() + int(duree * 1000)
	while Time.get_ticks_msec() < fin:
		await RenderingServer.frame_post_draw
		var ecran := get_viewport().get_texture().get_image()
		var echelle := get_viewport().get_canvas_transform().get_scale().x * ecran.get_width() / get_viewport().get_visible_rect().size.x
		var centre := Vector2i(get_viewport().get_canvas_transform() * monde.heros.position * (ecran.get_width() / get_viewport().get_visible_rect().size.x))
		var taille := Vector2i(VIGNETTE * echelle)
		var v := Image.create(taille.x, taille.y, false, ecran.get_format())
		v.blit_rect(ecran, Rect2i(centre - taille / 2, taille), Vector2i.ZERO)
		v.resize(VIGNETTE.x, VIGNETTE.y, Image.INTERPOLATE_NEAREST)
		vues.append(v)
		await get_tree().create_timer(pas).timeout
	for t in touches:
		Input.action_release(t)
	var planche := Image.create(VIGNETTE.x * mini(COLONNES, vues.size()), VIGNETTE.y * ceili(vues.size() / float(COLONNES)), false, vues[0].get_format())
	for i in vues.size():                                             # De gauche à droite, puis de haut en bas.
		planche.blit_rect(vues[i], Rect2i(Vector2i.ZERO, VIGNETTE), Vector2i(i % COLONNES, i / COLONNES) * VIGNETTE)
	planche.save_png(DOSSIER + nom + ".png")
