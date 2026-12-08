# tirer_caisse.gd : filme image par image le héros qui tire une caisse dans les 4 sens, dans bac_a_sable_pousser.
# Produit dans captures/tirer/ : une planche contact par sens (toutes les images) + des images individuelles.
# Lancement : godot --path . res://outils/captures/tirer_caisse.tscn

extends Node

const DOSSIER := "res://captures/tirer/"                              # Où ranger les captures.
const CARTE := "res://jeu/essai/bac_a_sable_pousser.tscn"             # Le bac à sable pousser/porter.
const CASE_CAISSE := Vector2i(12, 7)                                  # Une caisse bien dégagée des 4 côtés.
const NB_IMAGES := 160                                                # Images max filmées par sens (effort + glisse + fin).
const COLONNES_PLANCHE := 10                                          # Nombre de vignettes par ligne sur une planche.

# Chaque sens à filmer : [nom, case du héros, regard vers la caisse, action pour reculer].
const ESSAIS := [
	["gauche", Vector2i(11, 7), Vector2i.RIGHT, "gauche"],
	["droite", Vector2i(13, 7), Vector2i.LEFT, "droite"],
	["haut", Vector2i(12, 6), Vector2i.DOWN, "haut"],
	["bas", Vector2i(12, 8), Vector2i.UP, "bas"],
]

var monde: Monde                                                      # Le vrai monde du jeu.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier de sortie.
	for f in DirAccess.get_files_at(DOSSIER):                         # Vide les anciennes captures.
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DOSSIER + f))
	Horloge.en_pause = true                                           # Garde le plein jour pendant tout le tournage.
	Horloge.regler(12.0)
	monde = Monde.new()                                               # Démarre le vrai monde avec le héros du créateur.
	add_child(monde)
	monde.demarrer(CARTE, ESSAIS[0][1], ESSAIS[0][2], ApparenceHeros.par_defaut())
	monde._maj_lumiere()
	_ajouter_grille(monde.zone)
	await _attendre_images(8)
	for i in ESSAIS.size():                                           # Filme les 4 sens un par un.
		var essai: Array = ESSAIS[i]
		if i > 0:                                                     # Réinstalle la carte pour remettre la caisse au centre.
			monde._installer(CARTE, essai[1], essai[2])
			monde._maj_lumiere()
			_ajouter_grille(monde.zone)
			await _attendre_images(6)
		await _filmer_un_sens(essai[0], essai[3])
	_relacher_tout()                                                  # Laisse les touches propres avant de quitter.
	get_tree().quit()


# Filme NB_IMAGES images pendant un tirage dans ce sens et sauve la planche + les images clés.
func _filmer_un_sens(nom: String, action_recul: String) -> void:
	monde.nom_du_lieu.visible = false                                 # Cache le bandeau du nom du lieu.
	var vignettes: Array[Image] = []                                  # Les vignettes recadrées autour du héros et de la caisse.
	var essai_depart := monde.heros.case                              # La case de départ avant le tirage.
	_relacher_tout()
	await _attendre_images(2)
	_envoyer_action("agripper", true)                                 # Le héros agrippe la caisse (F).
	await _attendre_images(1)
	_envoyer_action("agripper", false)                                # On relâche F tout de suite : la prise reste active.
	_envoyer_action(action_recul, true)                               # Il tire dans le sens opposé.
	var glisse_finie := false                                         # Pour repérer quand le recul est terminé.
	var apres_fin := 0                                                # Quelques images après l'arrêt.
	for f in NB_IMAGES:
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()           # L'image rendue à l'écran.
		var vignette := _recadrer_heros(img)                          # Gros plan autour du héros et de sa caisse.
		vignettes.append(vignette)
		if f % 4 == 0 or (not monde.heros.en_mouvement and glisse_finie and apres_fin <= 4):
			vignette.save_png(DOSSIER + "%s_f%02d.png" % [nom, f])    # Sauve aussi des images individuelles régulières.
		if f == 20:
			img.save_png(DOSSIER + "%s_ecran_f%02d.png" % [nom, f])   # Sauve un écran complet au milieu du tirage.
		if not glisse_finie and monde.heros.en_mouvement:             # Le pas de recul a commencé...
			pass
		elif not monde.heros.en_mouvement and f > 25 and monde.heros.case != essai_depart:   # ... et vient de se terminer :
			glisse_finie = true
			apres_fin += 1
			if apres_fin == 2:                                        # Relâche la flèche juste après la fin du pas.
				_envoyer_action(action_recul, false)
			if apres_fin >= 6:                                        # Quelques images après arrêt suffisent.
				break
	_sauver_planche(nom, vignettes)
	_relacher_tout()


# Recadre l'image autour du héros (en pixels d'écran) pour bien voir ses jambes, bras, visage et la caisse.
func _recadrer_heros(img: Image) -> Image:
	var echelle := float(img.get_width()) / 640.0                     # Échelle de la fenêtre par rapport au jeu (640x360).
	var centre := monde.heros.get_global_transform_with_canvas().origin * echelle   # Position du héros en pixels d'image.
	var cote := int(roundf(128.0 * echelle))                          # Carré de 128 px du jeu autour du héros.
	var x0 := clampi(int(roundf(centre.x)) - cote / 2, 0, maxi(0, img.get_width() - cote))
	var y0 := clampi(int(roundf(centre.y)) - cote / 2, 0, maxi(0, img.get_height() - cote))
	var rect := Rect2i(x0, y0, mini(cote, img.get_width()), mini(cote, img.get_height()))
	var coupe := img.get_region(rect)                                 # Découpe autour du héros.
	coupe.resize(256, 256, Image.INTERPOLATE_NEAREST)                 # Agrandit en pixels nets pour lecture facile.
	return coupe


# Assemble toutes les vignettes d'un sens sur une seule grande planche numérotée.
func _sauver_planche(nom: String, vignettes: Array[Image]) -> void:
	if vignettes.is_empty():
		return
	var taille := vignettes[0].get_width()                            # Taille d'une vignette (288x288).
	var cols := mini(COLONNES_PLANCHE, vignettes.size())
	var lignes := ceili(float(vignettes.size()) / float(COLONNES_PLANCHE))
	var planche := Image.create_empty(cols * taille, lignes * taille, false, Image.FORMAT_RGBA8)
	planche.fill(Color(0.12, 0.12, 0.14))
	for i in vignettes.size():
		var cx := (i % COLONNES_PLANCHE) * taille
		var cy := (i / COLONNES_PLANCHE) * taille
		planche.blit_rect(vignettes[i], Rect2i(0, 0, taille, taille), Vector2i(cx, cy))
	planche.save_png(DOSSIER + "planche_%s.png" % nom)


# Simule un appui ou un relâchement réel (met à jour Input ET déclenche _unhandled_input).
func _envoyer_action(nom_action: String, appuye: bool) -> void:
	if appuye:
		Input.action_press(nom_action)
	else:
		Input.action_release(nom_action)
	var ev := InputEventAction.new()                                  # Événement envoyé au système d'entrée.
	ev.action = nom_action
	ev.pressed = appuye
	Input.parse_input_event(ev)


# Relâche toutes les touches utilisées par le script.
func _relacher_tout() -> void:
	for a in ["haut", "bas", "gauche", "droite", "agripper"]:
		if Input.is_action_pressed(a):
			_envoyer_action(a, false)


# Attend un certain nombre d'images affichées.
func _attendre_images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Dessine une grille des cases (32x32 px) par-dessus la carte pour voir les déplacements case par case.
func _ajouter_grille(zone: Zone) -> void:
	var g := GrilleCases.new()                                        # Petit calque de grille.
	g.z_index = 100                                                   # Au-dessus du sol et des objets.
	g.taille = Vector2i(zone.LARGEUR, zone.HAUTEUR)
	zone.add_child(g)


class GrilleCases extends Node2D:
	var taille := Vector2i(30, 20)
	func _draw() -> void:
		var couleur := Color(1.0, 1.0, 1.0, 0.35)
		for x in taille.x + 1:
			draw_line(Vector2(x * 32, 0), Vector2(x * 32, taille.y * 32), couleur, 1.0)
		for y in taille.y + 1:
			draw_line(Vector2(0, y * 32), Vector2(taille.x * 32, y * 32), couleur, 1.0)
