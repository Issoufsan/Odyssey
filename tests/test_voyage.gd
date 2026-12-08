# test_voyage.gd : les passages d'une zone à l'autre (fondu, case d'arrivée, aucun bug d'aller-retour).

extends TestBase

const PRAIRIE := "res://jeu/essai/essai_prairie.tscn"
const BOIS := "res://jeu/essai/essai_bois.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"


func _monde(c := Vector2i(10, 8)) -> Monde:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(PRAIRIE, c, Vector2i.DOWN, HEROS)
	return monde


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 3.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)
	while Time.get_ticks_msec() < fin:
		if condition.call():
			return true
		await arbre().process_frame
	return condition.call()


# Le héros marche sur le bord droit de la prairie : il arrive dans le bois, sur la bonne case.
# Décision 2026-12-05 : sur une sortie, un bandeau montre la destination AVANT de partir, et on part avec E.
func test_sortie_avec_e_et_bandeau() -> void:
	var monde := _monde(Vector2i(28, 10))
	var h := monde.heros
	verifier(h.tenter_pas(Vector2i.RIGHT), "Le héros ne peut pas marcher vers la sortie")
	await _attendre(func(): return not h.en_mouvement)
	for i in 30:
		await arbre().process_frame
	verifier(monde.zone.nom_de_la_zone != "Bois d'essai" and not monde.en_voyage, "On part en marchant, sans appuyer sur E")
	h._maj_indice()
	verifier(monde.bandeau.visible, "Pas de bandeau sur la sortie")
	verifier("→" in monde.texte_du_bandeau.text and "[E]" in monde.texte_du_bandeau.text, "Bandeau incomplet : " + monde.texte_du_bandeau.text)
	verifier(h.interagir(), "E ne fait rien sur la sortie")
	var ok: bool = await _attendre(func(): return monde.zone.nom_de_la_zone == "Bois d'essai" and not monde.en_voyage)
	verifier(ok, "Le passage vers le bois ne s'est pas fait")
	egal(h.case, Vector2i(1, 8), "Mauvaise case d'arrivée")
	egal(h.regard, Vector2i.RIGHT, "Mauvaise direction à l'arrivée")
	egal(h.zone, monde.zone, "Le héros ne connaît pas sa nouvelle zone")
	egal(h.get_parent(), monde.zone, "Le héros n'est pas dans la nouvelle zone")
	egal(monde.zone.occupants.get(Vector2i(1, 8)), h, "La case d'arrivée n'est pas marquée occupée")
	egal(h.camera.limit_right, monde.zone.bords_en_pixels().end.x, "La caméra garde les bords de l'ancienne carte")
	egal(monde.voile.color.a, 0.0, "L'écran est resté noir")


# Pendant le fondu, le héros ne bouge pas, même si on appuie sur une flèche.
func test_heros_immobile_pendant_le_passage() -> void:
	var monde := _monde()
	monde.voyager(BOIS, Vector2i(5, 8), Vector2i.DOWN)
	await arbre().process_frame
	Input.action_press("droite")
	for i in 5:
		await arbre().process_frame
	verifier(not monde.heros.en_mouvement or monde.zone.nom_de_la_zone == "Bois d'essai", "Le héros bouge pendant le fondu")
	Input.action_release("droite")
	await _attendre(func(): return not monde.en_voyage)


# Deux demandes de passage en même temps = UN seul passage.
func test_pas_de_double_passage() -> void:
	var monde := _monde()
	var compte := [0]
	monde.zone_changee.connect(func(_z): compte[0] += 1)
	monde.voyager(BOIS, Vector2i(5, 8), Vector2i.DOWN)
	monde.voyager(PRAIRIE, Vector2i(3, 3), Vector2i.DOWN)
	await _attendre(func(): return not monde.en_voyage)
	await _attendre(func(): return false, 0.3)
	egal(compte[0], 1, "Nombre de changements de zone")
	egal(monde.zone.nom_de_la_zone, "Bois d'essai", "Mauvaise zone d'arrivée")


# 8 allers-retours : toujours UN seul héros, une seule zone, et la carte sait où il est.
func test_allers_retours() -> void:
	var monde := _monde()
	for i in 8:
		var cible := BOIS if i % 2 == 0 else PRAIRIE
		monde.voyager(cible, Vector2i(5, 8), Vector2i.UP)
		await _attendre(func(): return not monde.en_voyage)
	egal(arbre().get_nodes_in_group("heros").size(), 1, "Nombre de héros")
	egal(arbre().get_nodes_in_group("zone").size(), 1, "Nombre de zones chargées")
	egal(monde.zone.occupants.values().count(monde.heros), 1, "Le héros occupe plusieurs cases")


# Un long trajet affiche le nom du lieu, puis le cache.
func test_long_trajet() -> void:
	var monde := _monde()
	monde.voyager(BOIS, Vector2i(5, 8), Vector2i.DOWN, true, "Hautegarde")
	var vu: bool = await _attendre(func(): return monde.titre_trajet.visible)
	verifier(vu and "Hautegarde" in monde.titre_trajet.text, "Le nom du lieu ne s'affiche pas")
	await _attendre(func(): return not monde.en_voyage)
	verifier(not monde.titre_trajet.visible, "Le nom du lieu reste affiché")


# Dehors : lumière de l'heure. Dedans : lumière fixe du lieu.
func test_lumiere_dehors_dedans() -> void:
	var monde := _monde()
	monde._maj_lumiere()
	egal(monde.lumiere.color, Horloge.couleur(), "Dehors, la lumière ne suit pas l'heure")
	monde.zone.exterieur = false
	monde._maj_lumiere()
	egal(monde.lumiere.color, monde.zone.lumiere_interieure, "Dedans, la lumière n'est pas celle du lieu")


# La nuit, tout ce qui est dans le groupe "eclairage_nuit" s'allume (lanternes, fenêtres...).
func test_eclairages_de_nuit() -> void:
	var monde := _monde()
	var script := GDScript.new()
	script.source_code = "extends Node\nvar allume := false\nfunc allumer(oui): allume = oui\n"
	script.reload()
	var lanterne := Node.new()
	lanterne.set_script(script)
	lanterne.add_to_group("eclairage_nuit")
	monde.zone.add_child(lanterne)
	monde._allumer_eclairages(true)
	verifier(lanterne.allume, "La lanterne ne s'allume pas la nuit")
	monde._allumer_eclairages(false)
	verifier(not lanterne.allume, "La lanterne ne s'éteint pas le jour")


# TOUTES les sorties de TOUTES les zones du jeu mènent quelque part de valable :
# la zone cible existe, la case d'arrivée est dans la carte, libre, et n'est pas elle-même une sortie
# (sinon le héros repartirait aussitôt : boucle infinie).
func test_toutes_les_sorties_valides() -> void:
	var scenes := _scenes("res://jeu", [])
	var nb := 0
	for chemin in scenes:
		var zone: Node = load(chemin).instantiate()
		if not zone is Zone:
			zone.free()
			continue
		lanceur.add_child(zone)
		for s in zone.get_children():
			if not s is Sortie:
				continue
			nb += 1
			var nom := "%s > %s" % [chemin.get_file(), s.name]
			verifier(ResourceLoader.exists(s.zone_cible), nom + " : zone cible introuvable « %s »" % s.zone_cible)
			if not ResourceLoader.exists(s.zone_cible):
				continue
			var cible: Zone = load(s.zone_cible).instantiate()
			lanceur.add_child(cible)
			verifier(cible.bords_en_cases().has_point(s.case_arrivee), nom + " : case d'arrivée hors de la carte")
			verifier(cible.obstacles == null or cible.obstacles.get_cell_source_id(s.case_arrivee) == -1, nom + " : case d'arrivée sur un obstacle")
			verifier(cible.sortie_a(s.case_arrivee) == null, nom + " : case d'arrivée sur une sortie (boucle)")
			cible.free()
		zone.free()
	verifier(nb > 0, "Aucune sortie trouvée")


# Bug vu en jeu : par la sortie de droite de Valcreux, on ne pouvait plus revenir.
# Règle : toute sortie de A vers B a un chemin de retour (une sortie de B vers A, ou une maison de B qui mène à A).
func test_chaque_sortie_a_un_retour() -> void:
	for chemin in _scenes("res://jeu", []):
		var zone: Node = load(chemin).instantiate()
		if not zone is Zone:
			zone.free()
			continue
		lanceur.add_child(zone)
		for s in zone.get_children().filter(func(n): return n is Sortie):
			if not ResourceLoader.exists(s.zone_cible):
				continue
			var cible: Zone = load(s.zone_cible).instantiate()
			lanceur.add_child(cible)
			var retour := cible.get_children().any(func(n): return (n is Sortie and n.zone_cible == chemin) or (n is Maison and n.interieur == chemin))
			if s.zone_cible == VillageEssai.CHEMIN and chemin.begins_with("res://jeu/essai/"):   # Un bac à sable retiré du village d'essai (08/12) :
				retour = true                                    #   on y va par sa touche F ou le terminal ; sa sortie ramène quand même au village.
			verifier(retour, "%s > %s : aucun chemin de retour depuis %s" % [chemin.get_file(), s.name, s.zone_cible.get_file()])
			cible.free()
		zone.free()


# Chaque sortie dit où elle mène (le bandeau affiche ce nom AVANT de partir).
func test_chaque_sortie_a_une_destination() -> void:
	for chemin in _scenes("res://jeu", []):
		var zone: Node = load(chemin).instantiate()
		if zone is Zone:
			lanceur.add_child(zone)
			for s in zone.get_children().filter(func(n): return n is Sortie):
				verifier(s.nom_destination != "", "%s > %s : pas de nom de destination" % [chemin.get_file(), s.name])
		zone.free()


func _scenes(dossier: String, liste: Array) -> Array:
	for f in DirAccess.get_files_at(dossier):
		if f.ends_with(".tscn"):
			liste.append(dossier.path_join(f))
	for d in DirAccess.get_directories_at(dossier):
		_scenes(dossier.path_join(d), liste)
	return liste
