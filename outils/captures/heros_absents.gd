# heros_absents.gd : photographie l'onglet Héros avec des compagnons absents (1 = héros seul + Lysa à Valcreux + Sept à la maison ; 2 = équipe de trois + Jin absent).
extends Node

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Le bac à sable Compagnons.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/"))   # Crée le dossier captures si besoin.
	get_window().size = Vector2i(1280, 800)                      # Même forme que l'écran d'Issouf.
	Sac.reinitialiser()
	Sac.ajouter("pomme")                                         # Un objet en case 0 ; la case 1 reste vide.
	var monde := Monde.new()
	add_child(monde)
	await get_tree().create_timer(0.5).timeout                   # Le temps qu'il se prépare.
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.LEFT, ApparenceHeros.par_defaut())   # Le bac à sable.
	await get_tree().create_timer(0.8).timeout
	var jin := monde.zone.get_node_or_null("Jin")                # Capture 2 : équipe de trois (héros, Lysa, Sept) + Jin absent.
	if jin:
		monde.zone.remove_child(jin)
		jin.queue_free()
	Equipe.etats = {"Jin": {"attend": true, "lieu": "lisiere"}}
	var f2: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f2.curseur = [FenetreInventaire.BAS, 1]                      # Case vide choisie pour montrer la fiche.
	f2._maj()
	await _attendre_images(4)
	photo("heros_absents_2")
	f2.fermer()
	await _attendre_images(2)
	for nom_c in ["Lysa", "Sept"]:                               # Capture 1 : le héros seul, Lysa à Valcreux, Sept à la maison.
		var n := monde.zone.get_node_or_null(nom_c)
		if n:
			monde.zone.remove_child(n)
			n.queue_free()
	Equipe.etats = {
		"Lysa": {"attend": true, "lieu": "valcreux"},
		"Sept": {"attend": true, "lieu": "maison"},
	}
	var f1: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f1.curseur = [FenetreInventaire.BAS, 1]                      # Case vide choisie pour montrer la fiche.
	f1._maj()
	await _attendre_images(4)
	photo("heros_absents_1")
	f1.fermer()
	get_tree().quit()                                            # Fini.


# Attend quelques images (marche même quand l'arbre est en pause).
func _attendre_images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Enregistre l'image de l'écran.
func photo(nom: String) -> void:
	get_viewport().get_texture().get_image().save_png("res://captures/" + nom + ".png")
