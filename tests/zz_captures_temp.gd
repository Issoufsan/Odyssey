extends Node
const DOSSIER := "C:/Users/Sanogo/AppData/Local/Temp/claude/6130f382513777ab/3b60ed5e-fb21-4cd9-9e4d-b42a009c994e/scratchpad/sauvegarde/"
var jeu: Node
func _photo(nom: String) -> void:
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
func _vider() -> void:
	for f in DirAccess.get_files_at(Sauvegarde.DOSSIER_TESTS):
		DirAccess.remove_absolute(Sauvegarde.DOSSIER_TESTS + f)
func _jeu_bac(carte: String, case: Vector2i, regard: Vector2i) -> void:
	if jeu:
		jeu.free()
	jeu = load("res://jeu/jeu.tscn").instantiate()
	add_child(jeu)
	jeu.fermer_menu()
	jeu.lancer("village")
	jeu.monde.voyager(carte, case, regard)
	while jeu.monde.en_voyage:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
func _ready() -> void:
	var avant := [Reglages.taille_texte, Reglages.zoom]
	Sauvegarde.dossier = Sauvegarde.DOSSIER_TESTS
	_vider()
	Horloge.en_pause = true
	Horloge.heure = 15.0
	for taille in ["normal", "tres_grand"]:
		Reglages.changer_taille_texte(taille)
		_vider()
		# Parties d'exemple (dossier de test).
		await _jeu_bac("res://jeu/essai/bac_a_sable_sauvegarde.tscn", Vector2i(9, 9), Vector2i.UP)
		Sauvegarde.temps_de_jeu = 3900.0
		Sauvegarde.sauver(1)
		Horloge.jour = 3
		Sauvegarde.temps_de_jeu = 600.0
		Sauvegarde.sauver(3)
		print("APRES SAUVER ", DirAccess.get_files_at(Sauvegarde.DOSSIER_TESTS))
		Horloge.jour = 1
		# 1. Menu pause.
		var p := MenuDepart.ouvrir_pause(jeu.monde)
		await _photo("pause_" + taille)
		p.activer(1)
		await _photo("pause_sauvegarder_" + taille)
		p.fermer()
		# 2. Autel : prière.
		jeu.monde.zone.autel.effet_priere()
		await get_tree().create_timer(0.55).timeout
		await _photo("autel_priere_" + taille)
		await get_tree().create_timer(2.0).timeout
		await _photo("autel_" + taille)
		# 3. Crypte : Sauvegarder grisé.
		await _jeu_bac("res://jeu/essai/bac_a_sable_sauvegarde_donjon.tscn", Vector2i(9, 10), Vector2i.UP)
		p = MenuDepart.ouvrir_pause(jeu.monde)
		await _photo("crypte_pause_grise_" + taille)
		p.fermer()
		await _photo("crypte_" + taille)
		# 4. Chapelle de Valcreux.
		Horloge.heure = 15.0
		await _jeu_bac("res://jeu/cartes/valcreux/interieurs/chapelle.tscn", Vector2i(-1, -1), Vector2i.UP)
		await _photo("chapelle_" + taille)
		# 5. Menu de départ : principal et Charger.
		jeu.free()
		print("FICHIERS ", DirAccess.get_files_at(Sauvegarde.DOSSIER_TESTS), " ", Sauvegarde.dossier, " ", Sauvegarde.plus_recente())
		jeu = load("res://jeu/jeu.tscn").instantiate()
		add_child(jeu)
		await _photo("menu_depart_" + taille)
		jeu.menu.activer(jeu.menu.entrees.map(func(e): return e["id"]).find("charger"))
		await _photo("charger_" + taille)
		jeu.menu.activer(jeu.menu.entrees.map(func(e): return e["id"]).find("effacer"))
		jeu.menu.activer(jeu.menu.entrees.map(func(e): return e["id"]).find("effacer:1"))
		await _photo("effacer_confirmer_" + taille)
		jeu.free()
		jeu = null
	Reglages.changer_taille_texte(avant[0])
	Reglages.changer_zoom(avant[1])
	_vider()
	Sauvegarde.emplacement_actif = 0
	get_tree().quit()
