# etape5.gd : les photos de l'étape du 15/12 (journal par lieu, dormir, ennemis) → captures/etape5/.
# Lancer : godot --path . res://outils/captures/etape5.tscn

extends Node

const DOSSIER := "res://captures/etape5/"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	Horloge.en_pause = true
	Horloge.regler(22.0)
	# --- Dormir, au bac à sable « intérieur ».
	var monde := Monde.new()
	add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_interieur.tscn", Vector2i(-1, -1), Vector2i.UP, ApparenceHeros.par_defaut())
	await _images(20)
	monde.dormir()
	await _images(5)
	await _photo("dormir_1_heure")
	var ecran := get_tree().get_first_node_in_group("ecran_sommeil") as EcranSommeil
	ecran.heure_choisie.emit(7)
	var vues := {}                                            # Une photo par étape (3 pour le ciel).
	var debut := Time.get_ticks_msec()
	while monde.en_voyage and Time.get_ticks_msec() - debut < 40000:
		await get_tree().process_frame
		if not is_instance_valid(ecran):
			continue
		var cle := ecran.etape + ("_" + ecran.titre.text if ecran.etape == "ciel" and int(ecran.titre.text) in [0, 4, 6] else "")
		if ecran.etape != "choix" and not vues.has(cle):
			vues[cle] = true
			if ecran.etape != "ciel":
				await _images(50)                             # (Le temps que le texte apparaisse.)
			await _photo("dormir_2_" + cle.replace(" ", ""))
	monde.free()
	# --- Le journal : vide, avec une quête, puis terminée.
	Horloge.regler(12.0)
	monde = Monde.new()
	add_child(monde)
	monde.demarrer("res://jeu/cartes/valcreux/valcreux.tscn", Vector2i(26, 22), Vector2i.DOWN, ApparenceHeros.par_defaut())
	await _images(20)
	for nom in ["journal_vide", "journal_quete", "journal_fini"]:
		if nom == "journal_quete":
			Quetes.ajouter("chapeau_lena")
		if nom == "journal_fini":
			Quetes.terminer("chapeau_lena")
		var j := GrandMenu.ouvrir_onglet(monde, GrandMenu.JOURNAL) as JournalQuetes
		if nom == "journal_fini":
			j.changer_onglet(j.TERMINEES)
		await _images(10)
		await _photo(nom)
		j.fermer()
		await _images(3)
	monde.free()
	# --- Les ennemis : image par image, le héros entre au milieu du bac à sable de combat.
	for cas in [["jour", 12.0, 1, Vector2i(9, 15)], ["gobelin", 12.0, 1, Vector2i(21, 12)], ["herbes", 12.0, 1, Vector2i(14, 14)], ["fuite", 12.0, 8, Vector2i(16, 8)], ["nuit", 23.0, 1, Vector2i(30, 17)]]:
		Progression.reinitialiser()
		Progression.niveau = cas[2]
		Horloge.regler(cas[1])
		monde = Monde.new()
		add_child(monde)
		monde.demarrer("res://jeu/essai/bac_a_sable_combat.tscn", cas[3], Vector2i.DOWN, ApparenceHeros.par_defaut())
		for m in monde.zone.get_children():
			if m is MonstreCarte:
				m.auto = false                                # (Pas d'écran de combat pendant le film.)
		for k in 5:
			await _images(28)
			await _photo("ennemis_%s_%d" % [cas[0], k])
		for m in monde.zone.get_children():
			if m is MonstreCarte:
				print(cas[0], " ", m.name, " ", m.etat, " ", m.case, " visible=", m.visible)
		monde.free()
	get_tree().quit()


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _photo(nom: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
