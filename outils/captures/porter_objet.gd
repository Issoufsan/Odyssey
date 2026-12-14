# porter_objet.gd : filme le héros qui porte un seau dans les 4 sens (#16 : « l'objet ne suit pas le héros »).
# Produit captures/porter/planche.png. Lancement : godot --path . res://outils/captures/porter_objet.tscn

extends Node

const DOSSIER := "res://captures/porter/"                     # Où ranger la planche.
const CARTE := "res://jeu/essai/bac_a_sable_pousser.tscn"     # Le bac à sable pousser / porter.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	Horloge.en_pause = true                                   # Le plein jour, sans bouger.
	Horloge.regler(12.0)
	var monde := Monde.new()                                  # Le vrai monde, avec le héros par défaut.
	add_child(monde)
	monde.demarrer(CARTE, Vector2i(5, 13), Vector2i.DOWN, ApparenceHeros.par_defaut())   # Face au seau (5, 14).
	for i in 10:
		await get_tree().process_frame
	var vues: Array[Image] = []                               # Les images de la planche.
	monde.get_node("AideEssai").visible = false               # (le cadre d'aide cacherait le seau)
	monde.heros.interagir()                                   # Il soulève le seau.
	for sens in ["", "droite", "haut", "gauche", "bas"]:      # Debout, puis il marche dans les 4 sens.
		if sens != "":
			Input.action_press(sens)
		for k in 4:                                           # 4 images par sens, espacées.
			for i in 12:
				await get_tree().process_frame
			vues.append(_autour(monde.heros))
		if sens != "":
			Input.action_release(sens)
		while monde.heros.en_mouvement:                       # Il finit son pas.
			await get_tree().process_frame
	var planche := Image.create_empty(4 * 256, 5 * 256, false, Image.FORMAT_RGBA8)   # 4 colonnes, 5 lignes.
	for i in vues.size():
		planche.blit_rect(vues[i], Rect2i(0, 0, 256, 256), Vector2i(i % 4, i / 4) * 256)
	planche.save_png(DOSSIER + "planche.png")
	get_tree().quit()


# Un carré de 128 px du jeu autour du héros, agrandi en 256.
func _autour(h: Heros) -> Image:
	var img := get_viewport().get_texture().get_image()       # L'image affichée.
	var e := img.get_width() / 640.0                          # Pixels d'écran par pixel du jeu.
	var c := h.get_global_transform_with_canvas().origin * e  # Le héros à l'écran.
	var cote := int(128 * e)
	var r := img.get_region(Rect2i(clampi(int(c.x) - cote / 2, 0, img.get_width() - cote), clampi(int(c.y) - cote * 2 / 3, 0, img.get_height() - cote), cote, cote))
	r.convert(Image.FORMAT_RGBA8)
	r.resize(256, 256, Image.INTERPOLATE_NEAREST)
	return r
