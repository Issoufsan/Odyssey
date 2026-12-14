# villages.gd : photographie les 3 plans de Valcreux en plus grand (village_maquette.gd) et la rivière sans pont, pour le site des choix.
# Lancer : godot --path . res://outils/captures/villages.tscn   → captures/villages/*.png et noms.json
extends Node

const DOSSIER := "res://captures/villages/"                   # Où vont les photos.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	Horloge.en_pause = true                                   # Plein jour.
	Horloge.regler(12.0)
	var noms := {}                                            # Les étiquettes de chaque plan.
	for p in ["A", "B", "C"]:
		var zone: Zone = load("res://outils/captures/village_maquette.gd").new()
		zone.plan = p
		await _photo(zone, "plan_" + p)
		noms[p] = zone.noms
		zone.get_parent().queue_free()
	var village: Zone = load("res://jeu/cartes/valcreux/valcreux.tscn").instantiate()   # La vraie carte...
	await _photo(village, "sans_pont", true)                  # ... sans son pont.
	FileAccess.open(DOSSIER + "noms.json", FileAccess.WRITE).store_string(JSON.stringify(noms))
	get_tree().quit()


# Une carte entière, vue de haut, dans une image à part.
func _photo(zone: Zone, nom: String, sans_pont := false) -> void:
	var vue := SubViewport.new()
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vue)
	vue.add_child(zone)
	if sans_pont:
		for n in zone.get_children():
			if n is Pont:
				n.visible = false
	vue.size = zone.bords_en_pixels().size
	var camera := Camera2D.new()                              # Une caméra fixée sur le coin haut-gauche.
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	vue.add_child(camera)
	camera.make_current()
	for i in 12:
		await get_tree().process_frame
	vue.get_texture().get_image().save_png(DOSSIER + nom + ".png")
