# forets.gd : photographie les 3 maquettes de forêt (A calme, B Bois des Murmures, C Terres basses) pour le site des choix.
# Lancer : godot --path . res://outils/captures/forets.tscn   → captures/forets/*.png
extends Node

const DOSSIER := "res://captures/forets/"                    # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le héros, pour l'échelle.
const MAQUETTE := preload("res://outils/captures/foret_maquette.gd")      # La forêt d'essai.
const STYLES := [["calme", Vector2i(13, 11), 9.0], ["murmures", Vector2i(10, 10), 11.0], ["basses", Vector2i(12, 10), 7.5]]   # [allure, case du héros, heure]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	Horloge.en_pause = true                                  # L'heure ne bouge pas.
	var monde := Monde.new()
	add_child(monde)
	var premier := true
	for s in STYLES:
		Horloge.regler(s[2])                                 # L'heure de la scène (aube, jour...).
		var foret: Node = MAQUETTE.new()                     # La forêt de cette allure...
		foret.style = s[0]
		foret.heros_case = s[1]
		var scene := PackedScene.new()
		scene.pack(foret)                                    # ... mise en « scène » pour le monde.
		foret.free()
		if premier:
			monde.demarrer(scene, s[1], Vector2i.DOWN, HEROS)
			premier = false
		else:
			monde._installer(scene, s[1], Vector2i.DOWN)
		monde._maj_lumiere()
		for i in 20:                                         # Le temps que tout s'installe.
			await get_tree().process_frame
		monde.nom_du_lieu.visible = false                    # Sans le nom du lieu par-dessus.
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(DOSSIER + "foret_" + s[0] + ".png")
	get_tree().quit()
