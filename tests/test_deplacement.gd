# test_deplacement.gd : la fluidité et l'exactitude des déplacements.
# Bugs déjà rencontrés : saccades sur écran 165 Hz, arrêt d'une image entre deux cases, demi-pixels.

extends TestBase

const ECRANS := [30.0, 60.0, 75.0, 120.0, 144.0, 165.0, 240.0]   # Fréquences d'écran testées (images par seconde).


# Fait avancer un personnage d'une image de "dt" secondes (comme le ferait le jeu).
func _image(p: Personnage, dt: float) -> void:
	p._process(dt)
	p.apparence._process(dt)


# Un pas fait EXACTEMENT une case, à toutes les fréquences d'écran, et finit pile au centre.
func test_un_pas_arrive_pile_au_centre() -> void:
	for hz in ECRANS:
		var zone := creer_zone()
		var p := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
		p.attente = 999.0                           # Il ne bouge pas tout seul.
		verifier(p.tenter_pas(Vector2i.RIGHT), "Le pas ne commence pas (%d Hz)" % hz)
		var images := 0
		while p.en_mouvement and images < 1000:
			_image(p, 1.0 / hz)
			images += 1
		egal(p.case, Vector2i(6, 5), "Mauvaise case d'arrivée à %d Hz" % hz)
		egal(p.position, Personnage.centre(Vector2i(6, 5)), "Pas pile au centre à %d Hz" % hz)
		var attendu: float = 32.0 / p.vitesse * hz
		verifier(abs(images - attendu) <= 1.5, "Durée du pas anormale à %d Hz : %d images au lieu de ~%.1f" % [hz, images, attendu])
		zone.free()


# Pendant la marche, chaque image avance d'une quantité RÉGULIÈRE (pas d'image immobile, pas de saut).
func test_vitesse_reguliere_a_chaque_image() -> void:
	for e in [2.0, 3.0, 4.0]:                      # Écrans 1280, 1920 et 2560 px de large.
		Reglages.echelle_forcee = e
		_vitesse_reguliere(e)
	Reglages.echelle_forcee = 0.0


func _vitesse_reguliere(e: float) -> void:
	for hz in ECRANS:
		var zone := creer_zone(40, 5)
		var p := ajouter(zone, Pnj.new(), Vector2i(1, 2)) as Pnj
		p.attente = 999.0
		for i in 20:
			p.chemin.append(Vector2i.RIGHT)        # 20 cases tout droit, enchaînées.
		p.tenter_pas(p.chemin.pop_front())
		var avant := p.position
		var attendu: float = p.vitesse / hz * e          # Pixels d'écran par image, en théorie.
		var mini := 1e9
		var maxi := 0.0
		for i in int(hz * 2.0):                    # 2 secondes de marche.
			_image(p, 1.0 / hz)
			var d := (p.position - avant).length() * e
			avant = p.position
			if p.en_mouvement:
				mini = minf(mini, d)
				maxi = maxf(maxi, d)
		verifier(mini >= floorf(attendu) - 0.01 and mini > 0.0 or attendu < 1.0, "Écran x%d, %d Hz : une image a avancé de %.2f px d'écran seulement (attendu ~%.2f)" % [e, hz, mini, attendu])
		verifier(maxi <= ceilf(attendu) + 0.01, "Écran x%d, %d Hz : une image a sauté de %.2f px d'écran (attendu ~%.2f)" % [e, hz, maxi, attendu])
		zone.free()


# Une image qui dure longtemps (le jeu « rame » une fois) ne fait pas sauter de case ni sortir de la grille.
func test_image_tres_longue() -> void:
	var zone := creer_zone()
	var p := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	p.attente = 999.0
	p.tenter_pas(Vector2i.DOWN)
	_image(p, 0.5)                                 # Une demi-seconde d'un coup.
	egal(p.case, Vector2i(5, 6), "Après une longue image, mauvaise case")
	egal(p.position, Personnage.centre(Vector2i(5, 6)), "Après une longue image, pas au centre")


# La position est toujours alignée sur un pixel de l'écran (pas de demi-pixel qui tremble).
func test_position_alignee_sur_les_pixels_ecran() -> void:
	var e := 3.0
	Reglages.echelle_forcee = e
	var zone := creer_zone()
	var p := ajouter(zone, Pnj.new(), Vector2i(2, 2)) as Pnj
	p.attente = 999.0
	p.tenter_pas(Vector2i.RIGHT)
	for i in 40:
		_image(p, 1.0 / 165.0)
		var ecart := p.position.x * e - roundf(p.position.x * e)
		verifier(absf(ecart) < 0.001, "Position %.4f pas alignée sur un pixel d'écran" % p.position.x)
	Reglages.echelle_forcee = 0.0


# Le héros : en gardant une flèche appuyée, il enchaîne les cases SANS s'arrêter une seule image.
func test_heros_enchaine_sans_arret() -> void:
	var zone := creer_zone(40, 5)
	var h := ajouter(zone, Heros.new(), Vector2i(1, 2), "res://assets/graphismes/lpc/personnages/hero1/standard") as Heros
	h.regard = Vector2i.RIGHT                                    # (déjà tourné : sinon il se tourne d'abord, ticket #15)
	Input.action_press("droite")
	var arrets := 0
	h._process(1.0 / 165.0)
	for i in 300:
		h._process(1.0 / 165.0)
		if not h.en_mouvement:
			arrets += 1
	Input.action_release("droite")
	egal(arrets, 0, "Le héros s'est arrêté entre deux cases")
	verifier(h.case.x >= 6, "Le héros n'a pas assez avancé : case %s" % str(h.case))


# Le héros court plus vite avec la touche « courir », et s'arrête net quand on lâche.
func test_heros_course_et_arret() -> void:
	var zone := creer_zone(40, 5)
	var h := ajouter(zone, Heros.new(), Vector2i(1, 2), "res://assets/graphismes/lpc/personnages/hero1/standard") as Heros
	Input.action_press("droite")
	Input.action_press("courir")
	h._process(0.01)
	egal(h.vitesse, Heros.VITESSE_COURSE, "La course ne s'active pas")
	Input.action_release("courir")
	Input.action_release("droite")
	for i in 100:
		h._process(0.01)
	verifier(not h.en_mouvement, "Le héros ne s'arrête pas quand on lâche la touche")
	egal(h.position, Personnage.centre(h.case), "Le héros s'arrête hors du centre d'une case")


# Les jambes bougent pendant la marche, et le personnage est « debout » (image 0) à l'arrêt.
func test_animation_marche_et_arret() -> void:
	var zone := creer_zone()
	var p := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	p.attente = 999.0
	p.tenter_pas(Vector2i.LEFT)
	var images_vues := {}
	while p.en_mouvement:
		_image(p, 1.0 / 60.0)
		images_vues[p.apparence.calques[0].frame_coords.x] = true
	verifier(images_vues.size() >= 3, "Les jambes ne bougent presque pas pendant un pas (%d images)" % images_vues.size())
	egal(p.apparence.calques[0].frame_coords, Vector2i(0, 1), "À l'arrêt, pas debout tourné vers la gauche")

# 23/12 : en marchant tout droit, une rangée trop bas (ou trop haut), le héros se décale tout seul pour entrer sur le pont.
func test_entre_sur_le_pont_sans_buter() -> void:
	var zone := creer_zone()                                   # Une carte vide.
	var pont := Pont.poser(zone, 7, 8, 11, 2)                  # Un pont large (rangées 7 et 8), comme à Valcreux.
	for essai in [[Vector2i(7, 9), Vector2i.RIGHT, Vector2i(7, 8)], [Vector2i(7, 6), Vector2i.RIGHT, Vector2i(7, 7)], [Vector2i(12, 9), Vector2i.LEFT, Vector2i(12, 8)]]:
		var heros := Heros.new()                               # Un héros neuf à chaque essai.
		ajouter(zone, heros, essai[0], "res://assets/graphismes/lpc/personnages/hero1/standard")   # Devant le bout d'une rambarde.
		verifier(heros.tenter_pas(essai[1]), "Le héros bute sur la rambarde du pont depuis %s" % essai[0])
		egal(heros.case_visee, essai[2], "Il ne se met pas en face du pont")
		zone.liberer(essai[0], heros); zone.liberer(essai[2], heros)                                    # La place est rendue pour l'essai suivant.
		heros.queue_free()
	var longe := Heros.new()                                   # Au milieu du pont, contre la rambarde de devant :
	ajouter(zone, longe, Vector2i(9, 8), "res://assets/graphismes/lpc/personnages/hero1/standard")
	verifier(not longe.tenter_pas(Vector2i.DOWN), "Il traverse la rambarde")   # elle reste solide.
	verifier(pont.cases_tablier().has(longe.case), "Il est sorti du pont")
	longe.queue_free()
