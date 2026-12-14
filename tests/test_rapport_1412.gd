# test_rapport_1412.gd : les bugs des rapports d'Issouf du 10 au 14/12 (tickets #6, #13 à #18 et rapports du site).
# Chaque test échoue si on remet le bug.

extends TestBase

const IMAGE := 1.0 / 60.0                # La durée d'une image.
const HERO := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Un dessin simple pour le héros.


# Un héros dans une petite zone vide. case = où il est.
func _heros(c := Vector2i(5, 5)) -> Heros:
	_lacher_tout()
	return ajouter(creer_zone(20, 15), Heros.new(), c, HERO) as Heros


# Relâche toutes les touches (un test ne gêne pas le suivant).
func _lacher_tout() -> void:
	for a in ["haut", "bas", "gauche", "droite", "courir"]:
		Input.action_release(a)


# Fait vivre le héros n images.
func _vivre(h: Heros, n: int) -> void:
	for i in n:
		h._process(IMAGE)


# ZQSD : la DERNIÈRE touche appuyée gagne, dans les 4 sens (avant : Q battait D, jamais l'inverse).
func test_derniere_touche_gagne() -> void:
	var h := _heros()
	for paire in [["droite", "gauche"], ["gauche", "droite"], ["bas", "haut"], ["haut", "bas"]]:
		_lacher_tout()
		h.lire_direction()
		Input.action_press(paire[0])
		egal(h.lire_direction(), Heros.TOUCHES[paire[0]], "Première touche : %s" % paire[0])
		Input.action_press(paire[1])
		egal(h.lire_direction(), Heros.TOUCHES[paire[1]], "%s puis %s : la dernière doit gagner" % paire)
		Input.action_release(paire[1])
		egal(h.lire_direction(), Heros.TOUCHES[paire[0]], "%s relâchée : on revient à %s" % [paire[1], paire[0]])
	_lacher_tout()


# #15 : à l'arrêt, un appui court tourne le héros ; gardé appuyé, il marche.
func test_appui_court_tourne() -> void:
	var h := _heros()
	h.regard = Vector2i.DOWN
	Input.action_press("droite")
	_vivre(h, 3)                                                  # 3 images : un appui tout court.
	Input.action_release("droite")
	_vivre(h, 3)
	egal(h.regard, Vector2i.RIGHT, "Un appui court doit tourner le héros")
	egal(h.case, Vector2i(5, 5), "Un appui court ne doit pas le faire marcher")
	verifier(not h.en_mouvement, "Il ne doit pas être en train de marcher")
	Input.action_press("droite")                                  # Déjà tourné : il part tout de suite.
	_vivre(h, 2)
	verifier(h.en_mouvement, "Déjà tourné du bon côté : il marche sans attendre")
	_lacher_tout()
	_vivre(h, 60)
	Input.action_press("haut")                                    # Touche gardée : il se tourne puis marche.
	_vivre(h, 10)
	verifier(h.en_mouvement and h.regard == Vector2i.UP, "Touche gardée : il doit marcher vers le haut")
	_lacher_tout()


# #13 : Maj relâchée pendant que le jeu n'avait pas la main : le héros ne court plus tout seul.
func test_course_ne_reste_pas_enfoncee() -> void:
	var h := _heros()
	Input.action_press("courir")                                  # La touche est restée « enfoncée » pour le jeu...
	var ev := InputEventKey.new()                                 # ... et une autre touche arrive, SANS Maj.
	ev.physical_keycode = KEY_D
	ev.pressed = true
	h._input(ev)
	verifier(not Input.is_action_pressed("courir"), "Une touche sans Maj doit relâcher « courir »")
	Input.action_press("courir")
	ev.shift_pressed = true                                       # Avec Maj vraiment tenue : il court toujours.
	h._input(ev)
	verifier(Input.is_action_pressed("courir"), "Maj tenue : il doit continuer à courir")
	Input.action_press("droite")
	h._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)       # La fenêtre perd la main.
	verifier(not Input.is_action_pressed("courir") and not Input.is_action_pressed("droite"), "Fenêtre quittée : toutes les touches sont relâchées")
	_lacher_tout()


# #17 et #16 : épuisé en portant, il s'arrête ; l'objet porté se tourne et bouge avec lui.
func test_porter_fatigue_et_suit() -> void:
	var h := _heros()
	var seau := ObjetMobile.poser_mobile(h.zone, "seau", Vector2i(5, 6), "portable", "Seau")
	h.regard = Vector2i.DOWN
	verifier(h.interagir(), "Il doit soulever le seau")
	_vivre(h, 30)
	verifier(h.pousser_porter.porte == seau and not h.pousser_porter.en_geste(), "Le seau doit être porté")
	var places := {}                                              # Les places de l'objet pendant la marche.
	Input.action_press("droite")
	for i in 40:
		h._process(IMAGE)
		places[seau.position] = true
	verifier(places.size() >= 2, "L'objet porté doit bouger avec les pas")
	_lacher_tout()
	_vivre(h, 60)
	Input.action_press("gauche")
	_vivre(h, 10)
	verifier(seau.dessin.flip_h, "Tourné vers la gauche : l'objet se tourne aussi")
	_lacher_tout()
	_vivre(h, 60)
	h.endurance.valeur = 0.0                                      # Épuisé :
	h.endurance.epuise = true
	var avant := h.case
	Input.action_press("gauche")
	_vivre(h, 20)
	egal(h.case, avant, "Épuisé en portant : il ne doit plus marcher")
	verifier(not h.en_mouvement, "Épuisé en portant : il souffle sur place")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_FATIGUE, "Il doit le dire")
	_vivre(h, 180)                                                # Reposé (un tiers de la jauge) : il repart.
	verifier(h.case != avant or h.en_mouvement, "Reposé : il doit pouvoir repartir")
	_lacher_tout()


# #16 : l'objet porté suit le héros et se tourne avec lui dans les QUATRE sens (haut, droite, bas, gauche), à l'arrêt comme en marchant,
# et reste devant le héros, au-dessus de sa tête.
func test_porter_dans_les_quatre_sens() -> void:
	var h := _heros(Vector2i(8, 7))
	var seau := ObjetMobile.poser_mobile(h.zone, "seau", Vector2i(8, 8), "portable", "Seau")
	h.regard = Vector2i.DOWN
	verifier(h.interagir(), "Il doit soulever le seau")
	_vivre(h, 30)
	verifier(h.pousser_porter.porte == seau, "Le seau doit être porté")
	for sens in ["haut", "droite", "bas", "gauche", "haut", "gauche", "droite", "bas"]:
		var direction: Vector2i = Heros.TOUCHES[sens]
		_lacher_tout()
		_vivre(h, 40)                                             # À l'arrêt...
		Input.action_press(sens)                                  # ... un appui court : il se tourne seulement.
		_vivre(h, 3)
		Input.action_release(sens)
		_vivre(h, 4)
		egal(h.regard, direction, "%s : le héros doit se tourner" % sens)
		_verifier_objet_porte(h, seau, "%s, à l'arrêt" % sens)
		Input.action_press(sens)                                  # Puis il marche (touche gardée).
		for i in 25:
			h._process(IMAGE)
			_verifier_objet_porte(h, seau, "%s, en marchant" % sens)
	for paire in [["haut", "droite"], ["droite", "haut"], ["bas", "gauche"], ["gauche", "bas"]]:   # Il change de sens SANS s'arrêter.
		_lacher_tout()
		_vivre(h, 40)
		Input.action_press(paire[0])
		_vivre(h, 10)
		Input.action_press(paire[1])
		for i in 25:
			h._process(IMAGE)
			_verifier_objet_porte(h, seau, "%s puis %s, sans s'arrêter" % paire)
	_lacher_tout()


# L'objet porté est à sa place : au-dessus de la tête, un peu vers l'avant, tourné comme le héros, DEVANT lui (jamais caché derrière).
func _verifier_objet_porte(h: Heros, objet: ObjetMobile, quand: String) -> void:
	var p := objet.position
	verifier(absf(p.x - (-16.0 + 2.0 * h.regard.x)) < 0.01, "%s : l'objet doit suivre le héros côté droite/gauche (x = %s)" % [quand, p.x])
	verifier(p.y <= PousserPorter.HAUT_PORTE and p.y >= PousserPorter.HAUT_PORTE - 2.0, "%s : l'objet doit rester au-dessus de la tête (y = %s)" % [quand, p.y])
	egal(objet.dessin.flip_h, h.regard == Vector2i.LEFT, "%s : l'objet doit se tourner avec le héros" % quand)
	verifier(objet.z_index >= 0, "%s : l'objet ne doit pas passer derrière le héros" % quand)
	verifier(objet.get_parent() == h, "%s : l'objet est dans les bras du héros" % quand)


# #35 : le tas de caisses est UN dessin où la caisse du haut est POSÉE sur celles du bas (avant : elle flottait, puis chevauchait les autres).
# Règle : dans le dessin, un bord du bas (pixel plein sans rien dessous) n'existe qu'au sol, dans les derniers pixels (les pieds).
func test_tas_de_caisses_pose() -> void:
	var fiche: Dictionary = CatalogueDecors.fiche("caisses")
	verifier(fiche.get("calques", []).is_empty(), "Le tas de caisses est un seul dessin (pas une caisse collée par-dessus)")
	var region: Rect2 = CatalogueDecors.region_de("caisses", 0)
	var image := (load(fiche["image"]) as Texture2D).get_image()
	var flottantes := 0
	for x in int(region.size.x):
		for y in int(region.size.y) - 8:                         # (les 8 derniers pixels = les pieds : ils touchent le sol)
			var plein := image.get_pixel(int(region.position.x) + x, int(region.position.y) + y).a > 0.0
			var dessous := image.get_pixel(int(region.position.x) + x, int(region.position.y) + y + 1).a > 0.0
			if plein and not dessous:
				flottantes += 1
	egal(flottantes, 0, "Une caisse du tas flotte : un bord du bas sans rien dessous")
	verifier(region.size.y > 40.0, "Le tas fait bien deux caisses de haut")


# #18 : « course infinie » restait allumée sans que rien ne le dise : le petit affichage le rappelle.
func test_modes_de_test_visibles() -> void:
	var avant := [TerminalDev.sprint_infini, TerminalDev.force_infinie, TerminalDev.invincible]
	TerminalDev.sprint_infini = false
	TerminalDev.force_infinie = false
	TerminalDev.invincible = false
	egal(TerminalDev.modes_allumes(), "", "Aucun mode : aucun rappel")
	TerminalDev.sprint_infini = true
	var hud := Hud.new()
	lanceur.add_child(hud)
	hud._maj()
	verifier(hud.modes_test.visible and hud.modes_test.text.contains("course infinie"), "Course infinie allumée : l'écran doit le dire")
	TerminalDev.sprint_infini = false
	hud._maj()
	verifier(not hud.modes_test.visible, "Éteinte : le rappel disparaît")
	TerminalDev.sprint_infini = avant[0]
	TerminalDev.force_infinie = avant[1]
	TerminalDev.invincible = avant[2]


# Un animal devant le héros s'écarte, même dans un couloir sans issue (il échange alors sa place).
func test_animal_s_ecarte() -> void:
	var h := _heros()
	var poule := Animal.placer(h.zone, "poule", Vector2i(6, 5))
	verifier(h.tenter_pas(Vector2i.RIGHT), "La poule doit laisser passer le héros")
	verifier(poule.case != Vector2i(6, 5), "Elle doit avoir changé de case")
	_vivre(h, 60)
	for c in [Vector2i(7, 7), Vector2i(6, 6), Vector2i(6, 8)]:    # Un couloir fermé : (6, 7) n'a qu'une entrée, à gauche.
		h.zone.occuper(c, h.zone)
	var coq := Animal.placer(h.zone, "coq", Vector2i(6, 7))
	h.zone.liberer(h.case, h)
	h.case = Vector2i(5, 7)
	h.zone.occuper(h.case, h)
	verifier(h.tenter_pas(Vector2i.RIGHT), "Coincé, le coq doit échanger sa place avec le héros")
	_vivre(h, 60)
	egal(h.zone.occupants.get(Vector2i(5, 7)), coq, "Le coq doit avoir pris l'ancienne case du héros")
	egal(h.zone.occupants.get(Vector2i(6, 7)), h, "Le héros doit être à sa place")


# #14 : l'ombre de contact touche le VRAI bas du dessin et n'en dépasse que de quelques pixels.
func test_ombre_collee_a_l_objet() -> void:
	for type in ["sac", "seau", "banc", "caisse", "rocher"]:
		var fiche: Dictionary = CatalogueDecors.fiche(type)
		var region := CatalogueDecors.region_de(type, 0)
		var plein := Ombres.partie_visible(fiche["image"], region)
		var z := creer_zone()
		var d := Decor.poser(z, type, Vector2i(5, 5), 0)
		var c: Dictionary = Ombres.new()._contact_decor(d)
		var haut: float = c["centre"].y - minf(c["largeur"] * Ombres.CONTACT_HAUTEUR, Ombres.CONTACT_HAUTEUR_MAX) / 2.0
		var bas_dessin: float = d.position.y + d.coin_dessin(region).y + Ombres.bas_du_corps(fiche["image"], region)   # (le bas du corps : sans un caillou qui dépasse)
		verifier(haut < bas_dessin, "%s : l'ombre doit commencer derrière l'objet, pas dessous" % type)
		verifier(plein.end.y - Ombres.bas_du_corps(fiche["image"], region) <= Ombres.CAILLOU_HAUTEUR_MAX, "%s : le corps ne peut pas être plus haut que le bas du dessin de plus d'un caillou" % type)
	# La grande pierre : le petit caillou devant elle (5 rangées) ne doit pas décider du pied ; un pied long (panneau) reste le pied.
	var pierre: Dictionary = CatalogueDecors.fiche("rocher")
	var region_pierre := CatalogueDecors.region_de("rocher", 0)
	egal(Ombres.bas_du_corps(pierre["image"], region_pierre), 22.0, "Le pied de la pierre est le bas de son corps (rangée 21), pas son caillou")
	var panneau: Dictionary = CatalogueDecors.fiche("panneau")
	var region_panneau := CatalogueDecors.region_de("panneau", 0)
	egal(Ombres.bas_du_corps(panneau["image"], region_panneau), Ombres.partie_visible(panneau["image"], region_panneau).end.y, "Un pied long et fin (poteau) reste le pied")


# #6 : dans la liste (pancarte, juke-box), le choix avance à sa place ; la liste ne défile qu'au bord.
func test_liste_ne_saute_pas() -> void:
	var elements: Array = []
	for i in 15:
		elements.append(["Lieu %d" % i])
	var outil := preload("res://jeu/interface/cadre_liste.gd")
	var vue: Array = outil.lignes(elements, 0, 0, 9)
	verifier(vue[0].begins_with("►   Lieu 0"), "Le premier choix est marqué en haut")
	vue = outil.lignes(elements, 3, vue[1], 9)
	egal(vue[1], 0, "Choix 4 : la liste n'a pas bougé")
	egal(vue[0].split("\n")[3], "►   Lieu 3   ◄", "Le choix est marqué à sa place")
	vue = outil.lignes(elements, 14, vue[1], 9)
	egal(vue[1], 6, "Dernier choix : la liste a défilé juste ce qu'il faut")


# La fenêtre du sac ne change plus de taille quand le message du bas devient plus court ou plus long.
func test_sac_ne_saute_pas() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreInventaire = FenetreInventaire.ouvrir(monde)
	f._dire("Un message vraiment très long. ".repeat(20))          # (plus de 3 lignes : la place gagnée ne doit plus rétrécir)
	for i in 4:
		await arbre().process_frame
	var avant := [f.cadre.position, f.cadre.size, f.cadre.scale]
	f._dire("Oui.")
	for i in 4:
		await arbre().process_frame
	egal([f.cadre.position, f.cadre.size, f.cadre.scale], avant, "Un message court ne doit pas faire bouger le sac")
	f.fermer()
	arbre().paused = false


# Ce qu'on équipe se VOIT, même si le look du créateur a déjà une veste, un bas et des chaussures au même endroit.
func test_equipement_remplace_le_look() -> void:
	var look := ApparenceHeros.par_defaut()
	var veste := "res://assets/graphismes/lpc/personnages/createur/torso/armour/leather/male/walk.png"
	var chemise := "res://assets/graphismes/lpc/personnages/createur/torso/clothes/shortsleeve/tshirt/male/walk.png"
	Equipement.reinitialiser()
	verifier(look != null and not Apparence._est_remplace(veste), "Rien de porté : la veste du look reste visible")
	Equipement.cases.mettre(Equipement.case_de("corps"), Inventaire.pile("tunique", 1))
	verifier(Apparence._est_remplace(veste) and Apparence._est_remplace(chemise), "La tunique équipée remplace la veste et la chemise du look")
	Equipement.cases.mettre(Equipement.case_de("corps"), Inventaire.pile("armure_cuir", 1))
	verifier(Apparence._est_remplace(veste) and not Apparence._est_remplace(chemise), "L'armure remplace la veste, la chemise reste dessous")
	Equipement.reinitialiser()


# « Certaines bibliothèques ne sont pas accessibles » : dans chaque carte, le héros peut se mettre devant chaque rangement.
func test_rangements_accessibles() -> void:
	for dossier in ["res://jeu/cartes/valcreux/", "res://jeu/cartes/valcreux/interieurs/", "res://jeu/essai/"]:
		for f in DirAccess.get_files_at(dossier):
			if not f.ends_with(".tscn"):
				continue
			var z = load(dossier + f).instantiate()
			if not z is Zone:                                     # (un élément, pas une carte)
				z.free()
				continue
			lanceur.add_child(z)
			await arbre().process_frame
			var atteintes := _cases_atteintes(z)
			if f == "maison_aldren.tscn":                          # Chez Aldren, les DEUX bibliothèques se fouillent (#24).
				egal(z.get_children().filter(func(e): return e is Rangement and e.titre == "Les livres de Maître Aldren").size(), 2, "Les deux bibliothèques d'Aldren se fouillent")
			for r in z.get_children():
				if r is Rangement:
					var ok := false
					for c in r.cases_bloquees():
						for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
							ok = ok or atteintes.has(c + d)
					verifier(ok, "%s : %s (%s) est inaccessible" % [f, r.titre, r.case_ancrage()])
			z.free()


# Toutes les cases où l'on peut marcher depuis une sortie de la carte.
func _cases_atteintes(z: Zone) -> Dictionary:
	var vues := {}
	var a_voir: Array[Vector2i] = []
	for s in z.find_children("*", "", true, false):               # On part de devant chaque sortie.
		if s is Sortie:
			for x in range(s.cases.position.x - 1, s.cases.end.x + 1):
				for y in range(s.cases.position.y - 1, s.cases.end.y + 1):
					a_voir.append(Vector2i(x, y))
	while not a_voir.is_empty():
		var c: Vector2i = a_voir.pop_back()
		var qui = z.occupants.get(c)
		if vues.has(c) or not (z.est_libre(c) or (qui is Personnage or qui is Animal) and z.bords_en_cases().has_point(c)):
			continue
		vues[c] = true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			a_voir.append(c + d)
	return vues


# La place de Valcreux : la route du sud reste ouverte entre les deux maisons.
func test_route_de_valcreux_degagee() -> void:
	var z: Zone = load("res://jeu/cartes/valcreux/valcreux.tscn").instantiate()
	lanceur.add_child(z)
	await arbre().process_frame
	for y in range(23, 30):
		for x in [25, 26]:
			verifier(not z.occupants.get(Vector2i(x, y)) is Decor, "La route du sud est barrée en (%d, %d)" % [x, y])
	z.free()
