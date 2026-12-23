# test_cinematique_outils.gd : tests des nouveaux outils cinéma de Cinematique et des 3 bugs d'ouverture.

extends TestBase

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
const DEPART := Vector2i(10, 8)                                          # La case de départ.

var _sauve := []                                                         # L'horloge d'avant le test.


# Crée un monde minimal avec le héros.
func _monde() -> Monde:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	Horloge.regler(12.0)
	var monde := Monde.new()
	lanceur.add_child(monde)
	var z := creer_zone(20, 16)
	for enfant in z.get_children():
		enfant.owner = z
	var ps := PackedScene.new()
	ps.pack(z)
	z.free()
	monde.demarrer(ps, DEPART, Vector2i.DOWN, HEROS)
	await arbre().process_frame
	await arbre().process_frame
	return monde


# Restaure l'horloge après le test.
func _remettre() -> void:
	Engine.time_scale = 1.0
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]


# 1. L'étape ["son", nom, volume, hauteur] joue l'effet sans bloquer.
func test_etape_son() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	Sons.derniers_effets.clear()
	var debut := Time.get_ticks_msec()
	await c.jouer([["son", "porte_ouvrir", 0.7, 1.1]])
	var duree := Time.get_ticks_msec() - debut
	verifier(Sons.derniers_effets.has("porte_ouvrir"), "L'effet porte_ouvrir doit être joué")
	verifier(duree < 1000, "L'étape son ne doit pas bloquer (%d ms)" % duree)
	monde.queue_free()
	_remettre()


# 2. L'étape ["musique", fichier, fondu] bloque le retour de la musique de zone pendant la scène, puis la restaure.
func test_etape_musique() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var ancienne_auto := Sons.auto
	Sons.auto = true
	Sons.actualiser()
	var musique_zone := Sons.fichier_musique
	var piste := Sons.musique_de("chapelle", "jour")
	var pendant := [""]
	await c.jouer([
		["musique", piste, 0.0],
		["attendre", 0.35],                                 # Laisse passer le cycle de 0,25 s de Sons._process.
		["appeler", func(): pendant[0] = Sons.fichier_musique],
	])
	egal(pendant[0], piste, "La musique de la zone ne doit pas revenir pendant la scène")
	egal(Sons.fichier_musique, musique_zone, "La musique de la zone doit revenir à la fin")
	Sons.auto = ancienne_auto
	monde.queue_free()
	_remettre()


# 3. L'étape ["bandes", montrer, duree] affiche 11 % haut et bas sous la boîte de dialogue et nettoie à la fin.
func test_etape_bandes() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var couche_pendant := [0]
	var haut_pendant := [0.0]
	var bas_pendant := [0.0]
	var lire_bandes := func():
		couche_pendant[0] = c.couche_bandes.layer
		haut_pendant[0] = c.bande_haut.anchor_bottom - c.bande_haut.anchor_top
		bas_pendant[0] = c.bande_bas.anchor_bottom - c.bande_bas.anchor_top
	await c.jouer([
		["bandes", true, 0.05],
		["appeler", lire_bandes],
	])
	await arbre().process_frame                             # Laisse queue_free() libérer la couche.
	verifier(couche_pendant[0] < monde.dialogue.layer, "La boîte de dialogue doit passer par-dessus les bandes")
	verifier(absf(haut_pendant[0] - 0.11) < 0.01, "La bande du haut doit faire 11 %% de l'écran")
	verifier(absf(bas_pendant[0] - 0.11) < 0.01, "La bande du bas doit faire 11 %% de l'écran")
	verifier(not is_instance_valid(c.couche_bandes), "Les bandes doivent être enlevées à la fin de la scène")
	monde.queue_free()
	_remettre()


# 4. L'étape ["gros_plan", qui, duree, options] crée le bandeau manga x6 et le nettoie après sortie.
func test_etape_gros_plan() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var nb_avant := c.couche_bandes.get_child_count() if c.couche_bandes else 0
	var a_eu_bandeau := [false]
	var echelle_ok := [false]
	var echelle_yeux_ligne := [false]
	c.jouer([
		["gros_plan", "heros", 0.2, {"regard": "gauche", "yeux": true}],
	])
	await arbre().process_frame
	for enfant in c.couche_bandes.get_children():
		if enfant is Control and enfant != c.bande_haut and enfant != c.bande_bas:
			a_eu_bandeau[0] = true
			for sous in enfant.get_children():
				if sous is Node2D and sous.scale == Vector2(9.0, 9.0):
					echelle_ok[0] = true
					if sous.get_child_count() > 0:
						var sp := sous.get_child(0) as Sprite2D
						if sp and sp.frame_coords.y == 1 and sp.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST:
							echelle_yeux_ligne[0] = true
	await c.finie
	verifier(a_eu_bandeau[0], "Le bandeau manga doit apparaître pendant gros_plan")
	verifier(echelle_ok[0], "Le visage doit être agrandi x6")
	verifier(echelle_yeux_ligne[0], "Le regard gauche doit utiliser la ligne 1 en pixels nets")
	egal(nb_avant, 0, "État initial propre")
	monde.queue_free()
	_remettre()


# 5. L'étape ["ombre", force, duree] active la vignette puis la remet à 0 à la fin.
func test_etape_ombre() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var visible_pendant := [false]
	var force_pendant := [0.0]
	var lire_ombre := func():
		visible_pendant[0] = c.ombre_vignette.visible
		force_pendant[0] = float((c.ombre_vignette.material as ShaderMaterial).get_shader_parameter("force"))
	await c.jouer([
		["ombre", 0.75, 0.05],
		["appeler", lire_ombre],
	])
	verifier(visible_pendant[0], "La vignette d'ombre doit être visible pendant l'étape")
	verifier(absf(force_pendant[0] - 0.75) < 0.05, "La force de la vignette doit atteindre 0.75")
	monde.queue_free()
	_remettre()


# 6. L'étape ["animer", qui, fonction, duree] appelle la fonction avec le personnage et attend duree.
func test_etape_animer() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var recu := [null]
	var debut := Time.get_ticks_msec()
	await c.jouer([
		["animer", "heros", func(p): recu[0] = p, 0.15],
	])
	var duree := Time.get_ticks_msec() - debut
	egal(recu[0], monde.heros, "animer doit passer le personnage ciblé à la fonction")
	verifier(duree >= 120, "animer doit attendre la durée demandée (%d ms)" % duree)
	monde.queue_free()
	_remettre()


# 7. Pendant une scène, les sons de BulleEmote sont joués à volume 0.5.
func test_bulle_emote_volume_en_scene() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var db_pendant := [0.0]
	var jouer_bulle := func():
		var b := BulleEmote.new("!")
		monde.heros.add_child(b)
		var idx := (Sons._prochain_lecteur - 1 + Sons.lecteurs_effets.size()) % Sons.lecteurs_effets.size()
		db_pendant[0] = Sons.lecteurs_effets[idx].volume_db
		b.queue_free()
	await c.jouer([
		["appeler", jouer_bulle],
	])
	var attendu := float(Sons.EFFETS["emote_exclamation"][0]) + linear_to_db(0.5)
	verifier(absf(db_pendant[0] - attendu) < 0.1, "En scène, le son d'emote doit être deux fois moins fort (-6 dB)")
	monde.queue_free()
	_remettre()


# 8. Bug 1 : Monde._allumer_eclairages hors arbre et Reglages.facteur_camera sur instance hors arbre ne plantent pas.
func test_bug1_eclairages_et_facteur_camera() -> void:
	var m := Monde.new()
	m._allumer_eclairages(true)                               # Hors de l'arbre : ne doit pas planter.
	m.free()
	var r_script := load("res://jeu/systemes/reglages.gd")
	var r: Node = r_script.new()                            # Instance hors de l'arbre : get_window() est null.
	var f: float = r.facteur_camera()
	egal(f, 1.0, "facteur_camera hors arbre doit retourner 1.0 sans erreur")
	r.free()


# 9. Bug 2 : nouvelle partie règle la nuit avant d'installer Valcreux (pas de musique de jour/oiseaux).
func test_bug2_ouverture_nuit_avant_valcreux() -> void:
	var sauve := [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	Horloge.regler(12.0)                                     # On part de midi.
	var j_script := load("res://jeu/jeu.gd")
	var j: Node = j_script.new()
	j.menu_au_demarrage = false
	lanceur.add_child(j)
	j.commencer_histoire()
	verifier(Horloge.est_nuit(), "L'horloge doit être réglée sur la nuit avant le prologue")
	if is_instance_valid(j.monde):
		var scene := j.monde.zone.get_node_or_null("SceneOuverture") as Cinematique
		if scene:
			scene.arreter()
	j.queue_free()
	await arbre().process_frame
	Horloge.heure = sauve[0]
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]


# 10. Bug 3 : « Partie sauvegardée » ne s'affiche pas pendant une scène, mais s'affiche juste après.
func test_bug3_sauvegarde_differee_pendant_scene() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var visible_pendant := [true]
	var tester_sauvegarde := func():
		Sauvegarde._icone.montrer(true, true)
		visible_pendant[0] = Sauvegarde._icone.cadre.visible
	await c.jouer([
		["appeler", tester_sauvegarde],
	])
	await arbre().process_frame
	verifier(not visible_pendant[0], "Partie sauvegardée ne doit pas s'afficher pendant la scène")
	verifier(Sauvegarde._icone.cadre.visible, "Partie sauvegardée doit s'afficher dès la fin de la scène")
	Sauvegarde._icone.cadre.visible = false
	monde.queue_free()
	_remettre()


# 11. L'éclair de flash passe sous les bandes noires (couche_effets < couche_bandes).
func test_flash_passe_sous_les_bandes() -> void:
	var monde := await _monde()
	var c := Cinematique.new()
	monde.zone.add_child(c)
	var couche_eclair := [999]
	var couche_bandes := [0]
	var lire := func():
		couche_eclair[0] = (c.eclair.get_parent() as CanvasLayer).layer
		couche_bandes[0] = c.couche_bandes.layer
	await c.jouer([
		["bandes", true, 0.0],
		["appeler", lire],
	])
	verifier(couche_eclair[0] < couche_bandes[0], "L'éclair (couche %d) doit passer sous les bandes noires (couche %d)" % [couche_eclair[0], couche_bandes[0]])
	monde.queue_free()
	_remettre()
