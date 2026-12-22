# heros_absents.gd : photographie l'onglet Héros avec Lysa seule et Jin absent (il ne doit pas se voir).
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
	for nom_c in ["Sept", "Jin"]:                                # Lysa reste seule avec le héros ; Jin est absent.
		var n := monde.zone.get_node_or_null(nom_c)
		if n:
			monde.zone.remove_child(n)
			n.queue_free()
	Equipe.etats = {"Jin": {"attend": true, "lieu": "lisiere"}}
	var f1: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f1.curseur = [FenetreInventaire.BAS, 1]                      # Case vide choisie pour vérifier qu'aucune liste d'absents n'apparaît.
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
