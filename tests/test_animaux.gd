# test_animaux.gd : les ANIMAUX vivants (monde/animal.gd), demandés le 2026-12-06
# (« les poules ne se déplacent pas, pas d'animation de coq qui marche, qui déploie les ailes ? »).
# On vérifie : ils bougent, restent dans leur enclos, ne marchent jamais sur un obstacle, s'animent,
# dorment la nuit, se laissent regarder, et les oiseaux s'envolent quand le héros approche.

extends TestBase

const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"        # Les champs (poules, coq, moineaux).
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"    # Le village (moutons, chat, moineaux).


# Fait vivre un animal pendant un certain temps (le test fait avancer le temps lui-même, par petits bouts).
func _vivre(a: Animal, secondes: float, a_chaque_image := Callable()) -> void:
	var t := 0.0                                                   # Le temps déjà passé.
	while t < secondes:                                            # Image par image...
		a._process(0.05)                                           # ... 1/20 de seconde de vie,
		if a_chaque_image.is_valid():                              # ... (une vérification à chaque image ?)
			a_chaque_image.call()
		t += 0.05


# Pose un animal dans une petite carte de test (le test le fait vivre lui-même).
func _animal(z: Zone, espece: String, c: Vector2i, enclos: Rect2i) -> Animal:
	var a := Animal.placer(z, espece, c, enclos)                   # Posé...
	if a:
		a.set_process(false)                                       # ... mais c'est le test qui le fait vivre.
	return a


# Chaque espèce : chaque image demandée existe bien dans sa planche (sinon on verrait un morceau vide ou d'un autre animal).
func test_images_dans_les_planches() -> void:
	for nom in Animal.ESPECES:                                     # Chaque espèce...
		var esp: Dictionary = Animal.ESPECES[nom]
		var cellule: int = esp["cellule"]
		for planche in [esp["image"], esp["image_action"]]:        # ... chacune de ses planches :
			var tex: Texture2D = load(planche)
			verifier(tex != null, "%s : planche introuvable %s" % [nom, planche])
			if tex == null:
				continue
			var lignes: Array = esp["lignes"].values() + esp.get("lignes_vol", {}).values() + [esp.get("ligne_action", 0)]
			var colonnes: int = maxi(esp["nb_images"], (esp["action"] as Array).max() + 1)
			for l in lignes:                                       # La plus basse ligne et la plus à droite colonne
				verifier((l + 1) * cellule <= tex.get_height(), "%s : ligne %d hors de la planche" % [nom, l])
			verifier(esp["colonne0"] + colonnes * cellule <= tex.get_width(), "%s : colonnes hors de la planche" % nom)


# Une poule se promène : elle change de case, reste TOUJOURS dans son enclos, ne marche jamais sur l'obstacle,
# et occupe toujours exactement UNE case (la sienne).
func test_poule_se_promene_dans_son_enclos() -> void:
	Horloge.regler(12.0)                                           # En plein jour.
	var z := creer_zone(12, 10, [Vector2i(4, 3)])                  # Une petite carte, un obstacle au milieu de l'enclos.
	var enclos := Rect2i(2, 2, 5, 3)                               # L'enclos : x 2 à 6, y 2 à 4.
	var poule := _animal(z, "poule", Vector2i(3, 3), enclos)
	verifier(poule != null, "La poule n'a pas été posée")
	if poule == null:
		return
	var vues := {}                                                 # Les cases où elle est passée.
	var regions := {}                                              # Les images affichées (animation).
	var erreurs := []
	var a_chaque_image := func() -> void:                          # Ce qu'on vérifie à chaque image :
		vues[poule.case] = true
		regions[poule.dessin.region_rect] = true
		var ici := Vector2i((poule.position / 32.0).floor())       # La case où elle est DESSINÉE.
		if not enclos.has_point(ici) or not enclos.has_point(poule.case):
			erreurs.append("hors de l'enclos en %s" % ici)
		if poule.case == Vector2i(4, 3) or ici == Vector2i(4, 3):
			erreurs.append("sur l'obstacle")
		var prises := z.occupants.keys().filter(func(c): return z.occupants[c] == poule)
		if prises.size() != 1 or prises[0] != poule.case:
			erreurs.append("occupe %s au lieu de %s" % [prises, poule.case])
	_vivre(poule, 120.0, a_chaque_image)                           # 2 minutes de vie.
	verifier(erreurs.is_empty(), "La poule : " + ", ".join(erreurs.slice(0, 5)))
	verifier(vues.size() >= 5, "La poule ne se promène pas assez (%d cases visitées en 2 minutes)" % vues.size())
	verifier(regions.size() >= 6, "La poule n'est pas animée (%d images différentes)" % regions.size())


# Le coq marche, picore ET bat des ailes ; il est plus grand et roux.
func test_coq_bat_des_ailes() -> void:
	Horloge.regler(12.0)
	var z := creer_zone(12, 10)
	var coq := _animal(z, "coq", Vector2i(4, 4), Rect2i(2, 2, 6, 5))
	var etats := {}                                                # Ce qu'il a fait.
	_vivre(coq, 180.0, func(): etats[coq.etat] = true)
	for e in ["marche", "action", "ailes", "pause"]:
		verifier(etats.has(e), "Le coq ne fait jamais : " + e)
	verifier(coq.corps.scale.y > 1.05, "Le coq n'est pas plus grand qu'une poule")
	verifier(coq.dessin.modulate != Color.WHITE, "Le coq n'est pas teinté (on le confondrait avec une poule)")


# La nuit, la poule et le mouton dorment (ils ne bougent plus, le « z » apparaît) ; le jour, ils se réveillent.
func test_dorment_la_nuit() -> void:
	var z := creer_zone(14, 10)
	Horloge.regler(23.0)                                           # La nuit.
	for espece in ["poule", "mouton"]:
		var a := _animal(z, espece, Vector2i(3 + (6 if espece == "mouton" else 0), 4), Rect2i(1, 1, 12, 8))
		a._choisir()                                               # Il choisit quoi faire... dormir.
		var depart := a.position
		_vivre(a, 30.0)
		egal(a.etat, "dort", espece + " ne dort pas la nuit")
		egal(a.position, depart, espece + " bouge en dormant")
		verifier(a.bulle_z.visible, espece + " : pas de « z » en dormant")
		Horloge.regler(9.0)                                        # Le matin...
		_vivre(a, 6.0)
		verifier(a.etat != "dort", espece + " ne se réveille pas le matin")
		Horloge.regler(23.0)
	Horloge.regler(12.0)


# On peut regarder un animal (« [E] Regarder ») : une phrase, et il se tourne vers le héros.
func test_regarder_un_animal() -> void:
	Horloge.regler(12.0)
	var z := creer_zone(12, 10)
	var poule := _animal(z, "poule", Vector2i(5, 4), Rect2i(5, 4, 1, 1))   # (elle reste sur sa case)
	var heros := ajouter(z, Heros.new(), Vector2i(3, 4)) as Heros   # Le héros, à gauche...
	heros.regard = Vector2i.RIGHT                                  # ... regarde vers la poule,
	heros.case = Vector2i(4, 4)                                    # ... juste à côté.
	heros.position = Personnage.centre(heros.case)
	var cible := heros.cible_devant()
	verifier(cible == poule, "Le héros ne voit pas la poule devant lui")
	egal(heros.verbe_action(poule), "Regarder", "Le verbe devant une poule")
	var phrase := poule.texte()
	verifier("poule" in phrase.to_lower(), "La phrase ne parle pas de la poule : " + phrase)
	egal(poule.regard, Vector2i.LEFT, "La poule ne se tourne pas vers le héros")


# Un oiseau s'envole quand le héros approche, disparaît, puis revient se poser quand le héros est loin.
func test_oiseau_s_envole() -> void:
	Horloge.regler(12.0)
	var z := creer_zone(30, 12)
	var oiseau := _animal(z, "oiseau", Vector2i(10, 5), Rect2i(8, 3, 5, 5))
	var heros := ajouter(z, Heros.new(), Vector2i(2, 5)) as Heros   # Le héros, loin.
	_vivre(oiseau, 3.0)
	verifier(oiseau.visible and oiseau.etat != "envol", "L'oiseau s'envole alors que le héros est loin")
	verifier(z.est_libre(oiseau.case), "Un oiseau ne doit pas bloquer le passage")
	heros.position = Personnage.centre(Vector2i(oiseau.case.x - 2, oiseau.case.y))   # Le héros s'approche (2 cases).
	_vivre(oiseau, 0.2)
	egal(oiseau.etat, "envol", "L'oiseau ne s'envole pas quand le héros approche")
	verifier(oiseau.position.x > Personnage.centre(oiseau.case).x - 1, "L'oiseau ne part pas du côté opposé au héros")
	_vivre(oiseau, 2.0)
	verifier(not oiseau.visible, "L'oiseau envolé ne disparaît pas")
	heros.position = Personnage.centre(Vector2i(28, 10))            # Le héros s'éloigne...
	_vivre(oiseau, 25.0)
	verifier(oiseau.visible, "L'oiseau ne revient pas quand le héros est loin")


# Dans le jeu : les champs ont des poules et un coq DANS le poulailler, Valcreux a 3 moutons dans leur enclos,
# un chat (qui dort au soleil la plupart du temps) et des moineaux.
func test_animaux_dans_le_jeu() -> void:
	var champs: Zone = load(CHAMPS).instantiate()
	lanceur.add_child(champs)
	var animaux := champs.get_children().filter(func(n): return n is Animal)
	var poules := animaux.filter(func(a): return a.espece == "poule")
	var coqs := animaux.filter(func(a): return a.espece == "coq")
	verifier(poules.size() >= 3, "Pas assez de poules dans les champs (%d)" % poules.size())
	egal(coqs.size(), 1, "Nombre de coqs dans les champs")
	var enclos: Rect2i = champs.POULAILLER
	var dedans := 0
	for a in poules + coqs:
		if enclos.has_point(a.case):
			dedans += 1
			verifier(a.enclos.position.x > enclos.position.x and a.enclos.end.x < enclos.end.x, "Une poule peut sortir par la clôture")
	verifier(dedans >= 3, "Pas assez de volailles dans le poulailler (%d)" % dedans)
	verifier(animaux.any(func(a): return a.espece == "oiseau"), "Pas de moineaux dans les champs")
	verifier(not champs.get_children().any(func(n): return n is Decor and not n is Animal and n.type == "poule"), "Il reste une poule immobile")
	var village: Zone = load(VALCREUX).instantiate()
	lanceur.add_child(village)
	var bestiaire := village.get_children().filter(func(n): return n is Animal)
	var moutons := bestiaire.filter(func(a): return a.espece == "mouton")
	egal(moutons.size(), 3, "Nombre de moutons de Bram")
	for m in moutons:
		verifier(Rect2i(34, 49, 12, 7).has_point(m.case), "Un mouton n'est pas dans l'enclos (%s)" % m.case)
	egal(bestiaire.filter(func(a): return a.espece == "chat").size(), 1, "Nombre de chats à Valcreux")
	verifier(bestiaire.any(func(a): return a.espece == "oiseau"), "Pas de moineaux à Valcreux")


# Le chat dort au soleil la plupart du temps (le jour).
func test_chat_dort_au_soleil() -> void:
	Horloge.regler(13.0)
	var z := creer_zone(12, 10)
	var chat := _animal(z, "chat", Vector2i(5, 5), Rect2i(3, 3, 5, 5))
	var dodo := [0]                                                # Le temps passé à dormir (dans un tableau : modifiable).
	_vivre(chat, 300.0, func(): if chat.etat == "dort": dodo[0] += 1)
	verifier(dodo[0] * 0.05 > 120.0, "Le chat ne dort presque pas au soleil (%d s sur 300)" % int(dodo[0] * 0.05))


# Chaque espèce au sol, dans ses 4 directions, debout (image 0) : les pattes doivent toucher le point PIED (à 2 px près).
func test_pattes_au_sol_toutes_especes() -> void:
	Horloge.regler(12.0)                                           # En plein jour (personne ne dort).
	var z := creer_zone(12, 10)                                    # Une petite carte vide.
	var directions := {                                            # Les 4 directions avec un nom lisible.
		"HAUT": Animal.HAUT,
		"BAS": Animal.BAS,
		"GAUCHE": Animal.GAUCHE,
		"DROITE": Animal.DROITE,
	}
	for nom in Animal.ESPECES:                                     # Pour chaque espèce...
		var a := _animal(z, nom, Vector2i(5, 5), Rect2i(1, 1, 10, 8))   # ... posée au sol.
		verifier(a != null, "%s : impossible à poser" % nom)
		if a == null:
			continue
		for nom_dir in directions:                                 # Dans chacune des 4 directions...
			a.etat = "pause"                                       # ... debout (image 0),
			a.regard = directions[nom_dir]                         # ... tournée dans cette direction,
			a._afficher()                                          # ... on met à jour l'image affichée.
			var img: Image = a.dessin.texture.get_image()          # On lit les pixels de la planche.
			var rect: Rect2 = a.dessin.region_rect                 # Le rectangle de l'image affichée.
			var rx := int(rect.position.x)                         # Coin haut-gauche en X.
			var ry := int(rect.position.y)                         # Coin haut-gauche en Y.
			var rw := int(rect.size.x)                             # Largeur de l'image.
			var rh := int(rect.size.y)                             # Hauteur de l'image.
			var bas_local := -1                                    # Dernière ligne avec un pixel visible.
			for py in range(rh - 1, -1, -1):                       # On part du bas de l'image vers le haut...
				for px in range(rw):                               # ... sur toute la largeur.
					if img.get_pixel(rx + px, ry + py).a > 0.5:    # Pixel visible trouvé :
						bas_local = py                             #   c'est le bas des pattes.
						break
				if bas_local != -1:                                # On s'arrête dès qu'on a la ligne la plus basse.
					break
			verifier(bas_local != -1, "%s (%s) : image vide" % [nom, nom_dir])
			if bas_local == -1:
				continue
			var y_pattes: float = a.corps.position.y + (a.dessin.position.y + float(bas_local)) * a.corps.scale.y   # Position Y des pattes.
			var ecart: float = absf(y_pattes - float(Animal.PIED)) # Écart au point PIED.
			verifier(ecart <= 2.0, "%s (%s) : pattes à %.1f px de PIED (bas=%d, dessin.y=%.1f)" % [nom, nom_dir, ecart, bas_local, a.dessin.position.y])
		z.liberer(a.case, a)                                       # Libère la case pour l'espèce suivante.
		a.queue_free()                                             # Nettoie l'animal de test.
