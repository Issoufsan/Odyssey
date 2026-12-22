# element_plaque.gd : prend les 3 captures de la 4e plaque « Élément » dans l'onglet Héros.
extends Node

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Le bac à sable avec Héros, Lysa, Sept et Jin.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/"))   # Crée le dossier captures si besoin.
	get_window().size = Vector2i(1280, 800)                      # Même taille que l'écran d'Issouf.
	Sac.reinitialiser()                                          # Sac propre pour les captures.
	var monde := Monde.new()                                     # Crée le monde.
	add_child(monde)
	await get_tree().create_timer(0.5).timeout                   # Laisse le monde se préparer.
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.LEFT, ApparenceHeros.par_defaut())   # Démarre au bac à sable.
	await get_tree().create_timer(0.8).timeout
	var sept := monde.zone.get_node_or_null("Sept")              # Retire Sept pour que l'équipe soit Héros + Lysa + Jin.
	if sept:
		monde.zone.remove_child(sept)
		sept.queue_free()
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # Ouvre l'onglet Héros.
	f.choisir_personne("Jin")                                    # 1. Jin (4 plaques : Élément = Feu).
	await _attendre_images(4)
	photo("element_1")
	f.choisir_personne("")                                       # 2. Héros (3 plaques).
	await _attendre_images(4)
	photo("element_2")
	f.choisir_personne("Lysa")                                   # 3. Lysa avec curseur sur la 4e plaque.
	f.curseur = [FenetreInventaire.POINTS, 3]
	f._maj()
	await _attendre_images(4)
	photo("element_3")
	f.fermer()
	get_tree().quit()                                            # Fini.


# Attend quelques images (marche même quand l'arbre est en pause).
func _attendre_images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Enregistre l'image de l'écran.
func photo(nom: String) -> void:
	get_viewport().get_texture().get_image().save_png("res://captures/" + nom + ".png")
