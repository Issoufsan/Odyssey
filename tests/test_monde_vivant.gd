# test_monde_vivant.gd : tests des 7 ajouts « village vivant » dans les blocs communs et à Valcreux.
# Vérifie : 1. fumée & braises (cheminées, forge, brasero), 2. vent (shader pixels nets, pied fixe, météo),
# 3. lampadaires (vitre allumée la nuit, halo centré), 4. bestioles (papillons/lucioles, pas sous la pluie),
# 5. herbes au passage des villageois, 6. moineaux sur la place, 7. lampadaires du pont décalés.

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"
const SCRIPT_FUMEE := preload("res://jeu/monde/fumee.gd")
const SCRIPT_BESTIOLES := preload("res://jeu/monde/bestioles.gd")


# ------------------------------------------------------------------ 1. FUMÉE & BRAISES

func test_fumee_cheminees_forge_et_brasero() -> void:
	var h_sauve := Horloge.heure
	var p_sauve := Horloge.en_pause
	Horloge.en_pause = true
	var z := creer_zone(20, 12)
	var m := Maison.new()                                          # Maison extérieure avec cheminée :
	m.position = Vector2(4 * 32, 8 * 32)
	m.largeur = 6
	m.a_cheminee = true
	z.add_child(m)
	var fumee_m := m.get_node_or_null("FumeeCheminee") as Node2D
	verifier(fumee_m != null, "La maison avec cheminée doit avoir un émetteur FumeeCheminee")
	verifier(fumee_m.get_parent() == m, "La fumée ne doit pas être dans Toit (sinon rect_toit casse)")
	var r_toit := m.rect_toit()                                    # Vérifie que rect_toit fonctionne toujours.
	verifier(r_toit.size.x > 0.0, "rect_toit doit rester valide")
	# Probabilité matin/soir nettement plus forte qu'en plein après-midi ou en pleine nuit, et pas toutes en même temps :
	var actives_matin := 0
	var actives_soir := 0
	var actives_midi := 0
	var actives_nuit := 0
	for i in 40:
		var g := 1000 + i * 73
		if SCRIPT_FUMEE.cheminee_active(8.0, g, 5.0):
			actives_matin += 1
		if SCRIPT_FUMEE.cheminee_active(19.0, g, 5.0):
			actives_soir += 1
		if SCRIPT_FUMEE.cheminee_active(13.0, g, 5.0):
			actives_midi += 1
		if SCRIPT_FUMEE.cheminee_active(2.0, g, 5.0):
			actives_nuit += 1
	verifier(actives_matin > actives_midi and actives_matin < 40, "Matin : certaines cheminées fument (%d/40 contre %d/40 à midi)" % [actives_matin, actives_midi])
	verifier(actives_soir > actives_nuit and actives_soir < 40, "Soir : certaines cheminées fument (%d/40 contre %d/40 la nuit)" % [actives_soir, actives_nuit])
	# Forge et brasero ont fumée + braises qui émettent des particules à l'écran :
	var forge := Decor.poser(z, "forge", Vector2i(10, 8))
	var brasero := Decor.poser(z, "brasero", Vector2i(14, 8))
	var f_forge := forge.get_node_or_null("FumeeForge") as Node2D
	var b_forge := forge.get_node_or_null("BraisesForge") as Node2D
	var f_brasero := brasero.get_node_or_null("FumeeBrasero") as Node2D
	var b_brasero := brasero.get_node_or_null("BraisesBrasero") as Node2D
	verifier(f_forge != null and b_forge != null, "La forge doit avoir fumée et braises")
	verifier(f_brasero != null and b_brasero != null, "Le brasero doit avoir fumée et braises")
	for i in 30:
		f_forge._process(0.05)
		b_forge._process(0.05)
		f_brasero._process(0.05)
		b_brasero._process(0.05)
	verifier(not f_forge._particules.is_empty(), "La fumée de forge doit émettre à l'écran")
	verifier(not b_forge._particules.is_empty(), "Les braises de forge doivent émettre à l'écran")
	verifier(not f_brasero._particules.is_empty() and not b_brasero._particules.is_empty(), "Le brasero doit émettre fumée et braises")
	# Hors écran : aucune particule créée :
	var hors := Decor.poser(z, "brasero", Vector2i(18, 8))
	hors.position = Vector2(5000, 5000)
	var f_hors := hors.get_node("FumeeBrasero") as Node2D
	for i in 20:
		f_hors._process(0.05)
	egal(f_hors._particules.size(), 0, "Une fumée hors écran ne doit pas s'animer")
	# Rien dans les intérieurs :
	var dedans := creer_zone(12, 10)
	dedans.exterieur = false
	var brasero_dedans := Decor.poser(dedans, "brasero", Vector2i(5, 5))
	egal(brasero_dedans.get_node_or_null("FumeeBrasero"), null, "Pas de fumée dans les intérieurs")
	Horloge.heure = h_sauve
	Horloge.en_pause = p_sauve


# ------------------------------------------------------------------ 2. VENT (SHADER PIXELS NETS)

func test_vent_shader_et_meteo() -> void:
	var f_sauve := Meteo.forcee
	var shader := load("res://jeu/monde/vent.gdshader") as Shader
	verifier(shader != null, "vent.gdshader doit se charger")
	var z := creer_zone(20, 12)
	z.meteo = "village"
	z.add_child(Meteo.new())
	var herbe := Decor.poser(z, "herbe_haute", Vector2i(3, 5))
	var fleur := Decor.poser(z, "fleurs_rouges", Vector2i(4, 5))
	var arbre := Decor.poser(z, "chene", Vector2i(7, 8))
	var linge := Decor.poser(z, "corde_a_linge", Vector2i(12, 5))
	var maison := Maison.new()
	maison.position = Vector2(14 * 32, 9 * 32)
	maison.a_enseigne = true
	maison.enseigne = "auberge"
	z.add_child(maison)
	verifier(herbe.dessin.material is ShaderMaterial, "L'herbe haute doit avoir le shader de vent")
	verifier(fleur.dessin.material is ShaderMaterial, "Les fleurs doivent avoir le shader de vent")
	verifier(arbre.dessin_haut.material is ShaderMaterial, "Le feuillage de l'arbre doit avoir le shader de vent")
	egal(arbre.dessin.material, null, "Le tronc (pied) de l'arbre doit rester fixe sans shader")
	egal(linge.dessin.material, null, "Les poteaux de la corde à linge doivent rester fixes")
	var calque_linge := linge.get_node_or_null("Calque") as Sprite2D
	verifier(calque_linge != null and calque_linge.material is ShaderMaterial, "Le linge suspendu doit avoir le shader de vent")
	egal(calque_linge.material.get_shader_parameter("fixe_haut"), 1.0, "Le linge doit être fixé par le haut")
	var ens := maison.get_node_or_null("Enseigne") as Sprite2D
	verifier(ens != null and ens.material is ShaderMaterial, "L'enseigne doit avoir le shader de vent")
	egal(ens.material.get_shader_parameter("fixe_haut"), 1.0, "L'enseigne doit être fixée par le haut")
	# Force du vent plus élevée par pluie et orage que par temps clair :
	var meteo := z.get_node("Meteo") as Meteo
	Meteo.forcee = "clair"
	meteo._process(Meteo.DUREE_FONDU + 0.5)
	var vent_clair := meteo.force_vent_decor()
	Meteo.forcee = "pluie"
	meteo._process(Meteo.DUREE_FONDU + 0.5)
	var vent_pluie := meteo.force_vent_decor()
	Meteo.forcee = "orage"
	meteo._process(Meteo.DUREE_FONDU + 0.5)
	var vent_orage := meteo.force_vent_decor()
	verifier(vent_pluie > vent_clair, "Le vent doit être plus fort sous la pluie (%.2f > %.2f)" % [vent_pluie, vent_clair])
	verifier(vent_orage > vent_pluie, "Le vent doit être encore plus fort pendant l'orage (%.2f > %.2f)" % [vent_orage, vent_pluie])
	verifier(is_equal_approx(herbe.dessin.material.get_shader_parameter("force_vent"), vent_orage), "Le shader doit recevoir la force du vent de Meteo")
	# La transparence du feuillage continue de marcher avec le shader :
	arbre.maj_transparence(Personnage.centre(Vector2i(7, 7)))
	arbre._process(1.0)
	verifier(is_equal_approx(arbre.dessin_haut.self_modulate.a, Decor.ALPHA_TRANSPARENT), "Le feuillage avec shader doit rester transparent derrière")
	# Pas de vent dans les intérieurs :
	var dedans := creer_zone(12, 10)
	dedans.exterieur = false
	var fleur_dedans := Decor.poser(dedans, "fleurs_jaunes", Vector2i(4, 4))
	egal(fleur_dedans.dessin.material, null, "Aucun vent dans les intérieurs")
	Meteo.forcee = f_sauve


# ------------------------------------------------------------------ 3. LAMPADAIRES (VITRE & HALO)

func test_lampadaire_vitre_et_halo_centres() -> void:
	var h_sauve := Horloge.heure
	Horloge.regler(12.0)                                           # Plein jour au départ.
	var z := creer_zone(14, 12)
	var lampe := Decor.poser(z, "lampadaire", Vector2i(5, 6))
	var vitre := lampe.dessin_haut.get_node_or_null("VitreAllumee") as Sprite2D
	var halo_vitre := lampe.dessin_haut.get_node_or_null("HaloVitre") as Node2D
	verifier(vitre != null, "Le lampadaire doit avoir une vitre lumineuse VitreAllumee")
	verifier(halo_vitre != null, "Le lampadaire doit avoir un halo centré sur la vitre")
	# Halo PointLight2D centré horizontalement sur la case (x = 16) :
	egal(lampe.lumiere.position.x, 16.0, "Le halo PointLight2D du lampadaire doit être centré horizontalement (x = 16)")
	egal(lampe.dessin_haut.position.x + halo_vitre.position.x, lampe.lumiere.position.x, "Le halo de vitre doit coïncider avec la lumière")
	# Vérifie que la région VITRE_LANTERNE contient de vrais pixels jaunes/clairs alignés :
	var img := (load(CatalogueDecors.VILLE) as Texture2D).get_image()
	var reg := img.get_region(Rect2i(Decor.VITRE_LANTERNE)).get_used_rect()
	verifier(reg.has_area() and reg.size.x >= 10, "La région de vitre allumée doit contenir le dessin de la lanterne")
	# Éteinte le jour, allumée et non assombrie la nuit :
	verifier(not vitre.visible, "La vitre du lampadaire doit être éteinte le jour")
	lampe.lumiere.allumer(true)
	verifier(vitre.visible and halo_vitre.visible, "La vitre et son halo doivent s'allumer la nuit")
	verifier(vitre.material is CanvasItemMaterial and vitre.material.light_mode == CanvasItemMaterial.LIGHT_MODE_UNSHADED, "La vitre allumée ne doit pas être assombrie par la nuit")
	Horloge.regler(h_sauve)


# ------------------------------------------------------------------ 4. BESTIOLES (PAPILLONS & LUCIOLES)

func test_bestioles_papillons_et_lucioles() -> void:
	var h_sauve := Horloge.heure
	var p_sauve := Horloge.en_pause
	var f_sauve := Meteo.forcee
	Horloge.en_pause = true
	Meteo.forcee = "clair"
	var z := creer_zone(20, 12)
	z.meteo = "village"
	var eau := TileMapLayer.new()
	eau.name = "Eau"
	eau.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	for x in range(8, 12):
		for y in range(4, 7):
			eau.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	z.add_child(eau)
	for x in range(2, 6):
		Decor.poser(z, "fleurs_bleues", Vector2i(x, 5))
	Decor.poser(z, "chene", Vector2i(14, 7))
	var bestioles := z.get_node_or_null("Bestioles") as Node2D
	verifier(bestioles != null, "Une zone extérieure doit créer automatiquement Bestioles")
	# Le jour sans pluie : papillons près des fleurs, aucune luciole :
	Horloge.regler(11.0)
	for i in 40:
		bestioles._process(0.1)
	verifier(bestioles.papillons.size() > 0 and bestioles.papillons.size() <= SCRIPT_BESTIOLES.MAX_PAPILLONS, "Des papillons doivent voler près des fleurs le jour (%d)" % bestioles.papillons.size())
	egal(bestioles.lucioles.size(), 0, "Aucune luciole en plein jour")
	# La nuit sans pluie : lucioles près de l'eau et des arbres, aucun papillon :
	Horloge.regler(23.0)
	for i in 40:
		bestioles._process(0.1)
	verifier(bestioles.lucioles.size() > 0 and bestioles.lucioles.size() <= SCRIPT_BESTIOLES.MAX_LUCIOLES, "Des lucioles doivent briller la nuit (%d)" % bestioles.lucioles.size())
	egal(bestioles.papillons.size(), 0, "Aucun papillon la nuit")
	# Sous la pluie : aucune bestiole :
	Meteo.forcee = "pluie"
	bestioles._process(0.1)
	egal(bestioles.lucioles.size(), 0, "Aucune luciole sous la pluie")
	Horloge.regler(11.0)
	bestioles._process(0.1)
	egal(bestioles.papillons.size(), 0, "Aucun papillon sous la pluie")
	# Intérieur : pas de Bestioles :
	var dedans := Zone.new()
	dedans.exterieur = false
	lanceur.add_child(dedans)
	egal(dedans.get_node_or_null("Bestioles"), null, "Aucune bestiole dans les intérieurs")
	Horloge.heure = h_sauve
	Horloge.en_pause = p_sauve
	Meteo.forcee = f_sauve


# ------------------------------------------------------------------ 5. HERBES AU PASSAGE DES VILLAGEOIS

func test_herbes_fremissent_au_passage_villageois() -> void:
	var z := creer_zone(16, 12)
	var herbe := Decor.poser(z, "herbe_haute", Vector2i(6, 5))
	var pnj := ajouter(z, Pnj.new(), Vector2i(5, 5)) as Pnj
	pnj.se_promene = false
	pnj.attente = 999.0
	z._process(0.016)
	egal(herbe.skew, 0.0, "Avant le passage du villageois : l'herbe est droite")
	verifier(pnj.tenter_pas(Vector2i.RIGHT), "Le villageois peut entrer dans l'herbe haute")
	for i in 12:
		pnj._process(1.0 / 60.0)
		z._process(1.0 / 60.0)
		herbe._process(1.0 / 60.0)
	verifier(absf(herbe.skew) > 0.05, "Quand le villageois traverse l'herbe haute, elle doit frémir/pencher (skew=%.3f)" % herbe.skew)
	while pnj.en_mouvement:
		pnj._process(1.0 / 60.0)
	verifier(pnj.tenter_pas(Vector2i.RIGHT), "Le villageois continue après la touffe")
	while pnj.en_mouvement:
		pnj._process(1.0 / 60.0)
		z._process(1.0 / 60.0)
		herbe._process(1.0 / 60.0)
	for i in 90:
		z._process(1.0 / 60.0)
		herbe._process(1.0 / 60.0)
	egal(herbe.skew, 0.0, "Après le départ du villageois, l'herbe se redresse")


# ------------------------------------------------------------------ 6 & 7. VALCREUX : MOINEAUX SUR LA PLACE & LAMPADAIRES DU PONT

func test_moineaux_sur_place_valcreux() -> void:
	Horloge.regler(12.0)
	var z: Zone = load(VALCREUX).instantiate()
	lanceur.add_child(z)
	var place_rect := Rect2i(25, 18, 15, 10)
	var moineaux := z.get_children().filter(func(n): return n is Animal and n.espece == "oiseau" and place_rect.has_point(n.case))
	verifier(moineaux.size() >= 2, "Il doit y avoir des moineaux sur la place de Valcreux (trouvé %d)" % moineaux.size())
	for o in moineaux:
		verifier(z.est_libre(o.case), "Un moineau sur la place ne doit pas bloquer sa case %s" % o.case)
	var oiseau := moineaux[0] as Animal
	verifier(oiseau.esp["action"].has(2), "L'action de picorage doit utiliser la pose penchée (colonne 2)")
	oiseau.envoler(oiseau.position - Vector2(20, 0))
	egal(oiseau.etat, "envol", "Le moineau doit s'envoler quand on approche")
	z.free()


func test_lampadaires_pont_valcreux_degages() -> void:
	var z: Zone = load(VALCREUX).instantiate()
	lanceur.add_child(z)
	verifier(z.est_libre(Vector2i(9, 16)), "L'ancienne case du lampadaire ouest du pont (9, 16) doit être libre")
	verifier(z.est_libre(Vector2i(21, 20)), "L'ancienne case du lampadaire est du pont (21, 20) doit être libre")
	var lampes := z.get_children().filter(func(n): return n is Decor and n.type == "lampadaire")
	var cases := lampes.map(func(l): return l.case_ancrage())
	verifier(cases.has(Vector2i(9, 17)), "Le lampadaire ouest du pont doit être décalé en (9, 17)")
	verifier(cases.has(Vector2i(20, 20)), "Le lampadaire est du pont doit être décalé en (20, 20)")
	z.free()


# Intégration complète dans Monde + Valcreux (matin, soir, nuit + pluie) et capture optionnelle si CAPTURE_DIR est défini.
func test_integration_monde_valcreux() -> void:
	var h_sauve := Horloge.heure
	var p_sauve := Horloge.en_pause
	var f_sauve := Meteo.forcee
	Horloge.en_pause = true
	Horloge.regler(8.0)
	Meteo.forcee = "clair"
	var capture_dir := OS.get_environment("CAPTURE_DIR")
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(VALCREUX, Vector2i(32, 24), Vector2i.UP, "res://assets/graphismes/lpc/personnages/hero1/standard")
	# En mode capture visuelle, on laisse défiler 10 s (ou 300 images à 30 Hz) par ambiance pour filmer les planches.
	var nb_images := 300 if capture_dir != "" else 15
	for i in nb_images:
		await arbre().process_frame
		if capture_dir != "" and i % 30 == 29:
			lanceur.get_viewport().get_texture().get_image().save_png("%s/matin_%02d.png" % [capture_dir, i / 30])
	var bestioles := monde.zone.get_node("Bestioles") as Node2D
	verifier(bestioles.papillons.size() > 0, "À 8 h sur la place, des papillons doivent voler")
	# Soir (19 h) devant la forge extérieure et les lampadaires :
	Horloge.regler(19.0)
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(monde.zone, Vector2i(33, 35), Vector2i.DOWN)
	for i in nb_images:
		await arbre().process_frame
		if capture_dir != "" and i % 30 == 29:
			lanceur.get_viewport().get_texture().get_image().save_png("%s/soir_%02d.png" % [capture_dir, i / 30])
	# Nuit (23 h) sous la pluie sur la place et près du pont :
	Horloge.regler(23.0)
	monde._allumer_eclairages(true)
	Meteo.forcee = "pluie"
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(monde.zone, Vector2i(34, 21), Vector2i.DOWN)
	for i in nb_images:
		await arbre().process_frame
		if capture_dir != "" and i % 30 == 29:
			lanceur.get_viewport().get_texture().get_image().save_png("%s/nuit_pluie_%02d.png" % [capture_dir, i / 30])
	egal(bestioles.papillons.size(), 0, "Aucun papillon la nuit sous la pluie")
	egal(bestioles.lucioles.size(), 0, "Aucune luciole sous la pluie")
	var lampe := monde.zone.get_children().filter(func(n): return n is Decor and n.type == "lampadaire")[0] as Decor
	verifier(lampe.vitre_allumee != null and lampe.vitre_allumee.visible, "La vitre du lampadaire doit briller la nuit à Valcreux")
	monde.free()
	Horloge.heure = h_sauve
	Horloge.en_pause = p_sauve
	Meteo.forcee = f_sauve

