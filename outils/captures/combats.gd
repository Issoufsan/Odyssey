# combats.gd : photographie l'écran de combat dans chaque DÉCOR (prairie, forêt, marais, crypte) et chaque PLACEMENT
# (façon Pokémon, face à face, en groupe), pour le site des choix.
# Lancer : godot --path . res://outils/captures/combats.tscn   → captures/combats/*.png
extends Node

const DOSSIER := "res://captures/combats/"                   # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
# [nom de la photo, décor, placement, ennemis]
const PHOTOS := [
	["prairie_pokemon", "prairie", "pokemon", ["loup"]],
	["foret_groupe", "foret", "groupe", ["loup", "loup", "loup"]],
	["marais_pokemon", "marais", "pokemon", ["loup", "loup"]],
	["crypte_face", "crypte", "face_a_face", ["loup"]],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	for p in PHOTOS:
		var equipe: Array[Combattant] = [Progression.combattant()]          # Le héros...
		var adversaires: Array[Combattant] = []
		for id in p[3]:                                                      # ... contre ses ennemis.
			adversaires.append(Combattant.ennemi(id))
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.rapide = true                                                      # (pas d'attente ni de musique)
		e.preparer(equipe, adversaires, {"decor": p[1], "placement": p[2]}, HEROS)
		add_child(e)
		for i in 15:                                                         # Le temps que tout s'affiche.
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(DOSSIER + p[0] + ".png")
		e.queue_free()
		await get_tree().process_frame
	get_tree().quit()
