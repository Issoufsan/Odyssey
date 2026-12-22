# points_compagnons.gd : photographie l'onglet Système pour Lysa (1 = automatiques, 2 = à la main avec 3 points) avec Sept présente et Jin absent.
extends Node

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Le bac à sable Compagnons.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/"))   # Crée le dossier captures si besoin.
	get_window().size = Vector2i(1280, 800)                      # Même forme que l'écran d'Issouf.
	Sac.reinitialiser()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	var monde := Monde.new()
	add_child(monde)
	await get_tree().create_timer(0.5).timeout                   # Le temps qu'il se prépare.
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.LEFT, ApparenceHeros.par_defaut())   # Le bac à sable.
	await get_tree().create_timer(0.8).timeout
	var jin := monde.zone.get_node_or_null("Jin")                # Jin est absent (attend à la Lisière) ; Sept et Lysa sont présentes.
	if jin:
		monde.zone.remove_child(jin)
		jin.queue_free()
	Equipe.etats = {"Jin": {"attend": true, "lieu": "lisiere"}}
	Progression.compagnon("Lysa")["niveau"] = 2                  # Lysa niveau 2, 12 XP, mode automatique.
	Progression.compagnon("Lysa")["xp"] = 12
	Progression.reinitialiser_points("Lysa")
	var lysa := monde.zone.get_node_or_null("Lysa") as Compagnon
	if lysa:
		lysa.actualiser_pv_max()
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	f._choisir_personne("Lysa")
	f.choix = 1                                                  # Agilité sélectionnée.
	f.remplir()
	await _attendre_images(4)
	photo("points_compagnons_1")                                 # Capture 1 : Lysa niveau 2, automatiques.
	Progression.regler_auto("Lysa", false)                       # Passe à la main avec 3 points à répartir.
	Progression.reinitialiser_points("Lysa")
	f.remplir()
	await _attendre_images(4)
	photo("points_compagnons_2")                                 # Capture 2 : Lysa niveau 2, à la main, 3 points à répartir.
	f.fermer()
	get_tree().quit()                                            # Fini.


# Attend quelques images (marche même quand l'arbre est en pause).
func _attendre_images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Enregistre l'image de l'écran.
func photo(nom: String) -> void:
	get_viewport().get_texture().get_image().save_png("res://captures/" + nom + ".png")
