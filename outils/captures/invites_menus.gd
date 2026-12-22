# invites_menus.gd : prend les 4 captures des compagnons invités (Héros, refus, Système, Victoire).
extends Node

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Le bac à sable où Jin commence invité.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/"))   # Crée le dossier captures si besoin.
	get_window().size = Vector2i(1280, 800)                      # Même taille que l'écran d'Issouf.
	Sac.reinitialiser()                                          # Sac propre pour les captures.
	Sac.ajouter("casque_cuir")                                   # Un équipement pour montrer le refus sur Jin.
	Sac.ajouter("pomme")                                         # Un soin à côté dans le sac.
	var monde := Monde.new()                                     # Crée le monde.
	add_child(monde)
	await get_tree().create_timer(0.5).timeout                   # Laisse le monde se préparer.
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.LEFT, ApparenceHeros.par_defaut())   # Démarre au bac à sable.
	await get_tree().create_timer(0.8).timeout
	var sept := monde.zone.get_node_or_null("Sept")              # Retire Sept pour que l'équipe soit Héros + Lysa + Jin.
	if sept:
		monde.zone.remove_child(sept)
		sept.queue_free()
	var f1: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # 1. Onglet Héros avec Lysa et Jin invité.
	f1.choisir_personne("Jin")                                   # Montre Jin (bord turquoise vif).
	await _attendre_images(4)
	photo("invites_1")                                           # Capture 1 : Héros, Lysa + Jin invité, Jin montré.
	f1.utiliser(FenetreInventaire.BAS, 0)                        # 2. Tente d'équiper le casque sur Jin -> refus affiché.
	await _attendre_images(3)
	photo("invites_2")                                           # Capture 2 : le refus affiché.
	f1.fermer()
	await _attendre_images(3)
	var f3: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)   # 3. Onglet Système : Jin n'y est pas.
	await _attendre_images(4)
	photo("invites_3")                                           # Capture 3 : Système sans Jin.
	f3.fermer()
	await _attendre_images(3)
	var p_heros := Progression.progres("", 35)                   # 4. Fenêtre de victoire : Héros, Lysa, Jin invité.
	var p_lysa := Progression.progres("Lysa", 35)
	var p_jin := Progression.progres("Jin", 35)
	var couche := CanvasLayer.new()                              # Couche d'interface pour afficher la fenêtre de victoire.
	couche.layer = 110
	add_child(couche)
	var centre := CenterContainer.new()                          # Centre la fenêtre de victoire à l'écran.
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(centre)
	var f4 := FenetreVictoire.creer([p_heros, p_lysa, p_jin], 35, 12, {"pomme": 1})
	centre.add_child(f4)
	await get_tree().create_timer(1.1).timeout                   # Laisse les barres d'XP finir leur animation.
	photo("invites_4")                                           # Capture 4 : Victoire avec Jin sans barre d'XP.
	couche.queue_free()
	get_tree().quit()                                            # Fini.


# Attend quelques images (marche même quand l'arbre est en pause).
func _attendre_images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Enregistre l'image de l'écran.
func photo(nom: String) -> void:
	get_viewport().get_texture().get_image().save_png("res://captures/" + nom + ".png")
