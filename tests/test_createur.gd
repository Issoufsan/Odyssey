# test_createur.gd : le CRÉATEUR DE PERSONNAGE (jeu/interface/createur_personnage.gd),
# son catalogue (jeu/personnages/catalogue_apparence.gd) et le look choisi (ApparenceHeros).
# On vérifie :
#   - chaque choix change bien le calque (ou la couleur) du dessin ;
#   - « Aléatoire » donne toujours une combinaison valide (et variée) ;
#   - le look choisi est EXACTEMENT celui du héros en jeu (même après un changement de carte) ;
#   - toutes les options, pour les deux corps, chargent sans erreur, découpées en images de 64 x 64 ;
#   - aucune image coupée ou vide ; les couleurs à remplacer existent vraiment dans chaque image ;
#   - l'écran : onglets, flèches, « Aléatoire », « Commencer ».

extends TestBase                                     # La base des tests (verifier, egal...).

const C := preload("res://jeu/personnages/catalogue_apparence.gd")   # Le catalogue (nom court).
const CORPS := ["masculin", "feminin"]               # Les deux corps.
const PRAIRIE := "res://jeu/essai/essai_prairie.tscn"   # Une petite carte d'essai pour le héros.
const BAC := "res://jeu/essai/bac_a_sable.tscn"      # Le bac à sable (où « Commencer » ramène).


# Un look avec un corps et un choix imposés (le reste : par défaut).
func _look(corps: String, id := "", numero := 0) -> ApparenceHeros:
	var a := ApparenceHeros.par_defaut()
	a.choix["corps"] = CORPS.find(corps)
	if id != "":
		a.choix[id] = numero
	a.valider()
	a.construire()
	return a


# Un dessin (Apparence) chargé avec un look, ajouté au jeu le temps du test.
func _dessin(look: ApparenceHeros) -> Apparence:
	var app := Apparence.new()
	app.set_process(false)
	lanceur.add_child(app)
	app.charger_heros(look)
	return app


# Le dossier d'image d'un calque affiché (ex : "res://.../hair/afro/adult").
func _dossier(calque: Sprite2D) -> String:
	return calque.texture.resource_path.get_base_dir()


# Les couleurs « cibles » posées sur un calque (vide s'il n'est pas recoloré).
func _cibles(calque: Sprite2D) -> Array:
	if calque.material == null:
		return []
	return Array((calque.material as ShaderMaterial).get_shader_parameter("cibles"))


# Ce qu'on voit du dessin : la liste (dossier, couleurs) de chaque calque, dans l'ordre.
func _empreinte(app: Apparence) -> Array:
	return app.calques.map(func(c): return [_dossier(c), _cibles(c)])


# ------------------------------------------------------------------ CHAQUE CHOIX CHANGE LE DESSIN

# Pour chaque catégorie et chaque option permise (pour chaque corps) : l'option est bien dessinée
# (ses calques sont là, ou ses couleurs sont posées sur les bons calques), et elle change le dessin.
func test_chaque_choix_change_le_calque() -> void:
	for corps in CORPS:
		for c in C.CATEGORIES:
			if c["id"] == "corps":
				continue
			var options: Array = c["options"]
			var empreintes := {}                                    # Empreinte du dessin → option (pour voir s'ils diffèrent).
			for i in options.size():
				var o: Dictionary = options[i]
				if not C.option_permise(o, corps):
					continue
				var look := _look(corps, c["id"], i)
				var app := _dessin(look)
				var dossiers := app.calques.map(_dossier)
				if o.has("calques"):                                # Une option à calques : chacun est affiché.
					for calque in o["calques"]:
						var attendu := C.chemin_pour(calque[0], corps)
						verifier(attendu in dossiers, "%s / %s / %s : calque %s absent" % [corps, c["nom"], o["nom"], attendu])
				else:                                               # Une couleur : posée sur les calques de cette matière.
					var nb := 0                                     # Combien de calques portent ces couleurs.
					for infos in look.calques:
						if _contient(infos["cibles"], o["couleurs"]):
							nb += 1
					var utilisee := _matiere_utilisee(look, c["id"])   # (Couleur de la cape sans cape : rien à voir.)
					verifier(not utilisee or nb > 0, "%s / %s / %s : couleur posée sur aucun calque" % [corps, c["nom"], o["nom"]])
				var e := str(_empreinte(app))
				if _matiere_utilisee(look, c["id"]) or o.has("calques"):
					verifier(not empreintes.has(e), "%s / %s : « %s » dessine pareil que « %s »" % [corps, c["nom"], o["nom"], empreintes.get(e, "")])
				empreintes[e] = o["nom"]
				app.free()


# Vrai si "liste" contient toutes les couleurs de "morceau", à la suite.
func _contient(liste: PackedColorArray, morceau: Array) -> bool:
	for debut in liste.size() - morceau.size() + 1:
		var pareil := true
		for k in morceau.size():
			if not liste[debut + k].is_equal_approx(morceau[k]):
				pareil = false
				break
		if pareil:
			return true
	return false


# Vrai si une catégorie de couleur sert à au moins un calque du look (ex : la couleur de la cape sans cape : non).
func _matiere_utilisee(look: ApparenceHeros, id: String) -> bool:
	for calque in C.CALQUES_FIXES + _calques_choisis(look):
		for m in String(calque[2]).split("+", false):
			if C.MATIERES[m][0] == id:
				return true
	return false


# Les calques venant des choix d'un look (sans les calques fixes).
func _calques_choisis(look: ApparenceHeros) -> Array:
	var liste := []
	for c in C.CATEGORIES:
		var o := look.option(c["id"])
		if o.has("calques"):
			liste.append_array(o["calques"])
	return liste


# Changer de corps change le corps, la tête et la forme des habits ; et une option réservée
# à l'autre corps (barbe, gilet, jupe droite) est remplacée par une option permise.
func test_changer_de_corps() -> void:
	var a := ApparenceHeros.par_defaut()
	a.choix["barbe"] = 4                                   # Barbe longue (masculin).
	a.construire()
	a.changer("corps", 1)                                  # → féminin.
	egal(a.corps(), "feminin", "Le corps devrait être féminin")
	egal(a.choix["barbe"], 0, "Corps féminin : la barbe devrait être retirée")
	var dossiers := a.calques.map(func(x): return x["dossier"])
	verifier(C.DOSSIER + "body/bodies/female" in dossiers, "Le corps féminin n'est pas dessiné")
	verifier(C.DOSSIER + "head/heads/human/female" in dossiers, "La tête féminine n'est pas dessinée")
	verifier(dossiers.any(func(d): return d.begins_with(C.DOSSIER + "legs/") and d.ends_with("/thin")), "Le bas du corps féminin devrait être « thin »")
	# En partant d'une option interdite, « changer » saute les options interdites.
	a.changer("barbe", 1)
	egal(a.choix["barbe"], 0, "Corps féminin : aucune barbe ne devrait être proposée")
	a.choix["bas"] = 8                                     # Jupe droite (féminin)...
	a.changer("corps", 1)                                  # ... → masculin.
	verifier(C.option_permise(a.option("bas"), "masculin"), "Corps masculin : la jupe droite devrait être remplacée")


# Une capuche cache les cheveux (sinon ils passent au travers) ; un bandana, non.
func test_capuche_cache_les_cheveux() -> void:
	var a := _look("feminin", "coiffure", 37)            # Très longs (2 calques).
	var cheveux := func(look): return look.calques.filter(func(x): return x["dossier"].contains("/hair/")).size()
	egal(cheveux.call(a), 2, "Sans chapeau : les 2 calques de cheveux")
	a.choix["tete"] = 3                                   # Capuche.
	a.construire()
	egal(cheveux.call(a), 0, "Capuche : plus aucun calque de cheveux")
	a.choix["tete"] = 1                                   # Bandana.
	a.construire()
	egal(cheveux.call(a), 2, "Bandana : les cheveux restent")


# ------------------------------------------------------------------ ALÉATOIRE

# « Aléatoire » : toujours une combinaison valide (rien à corriger, toutes les images existent),
# cohérente (pas de barbe pour un corps féminin), et variée.
func test_aleatoire_valide_et_varie() -> void:
	var hasard := RandomNumberGenerator.new()
	var differents := {}
	for graine in 300:
		hasard.seed = graine
		var a := ApparenceHeros.aleatoire(hasard)
		verifier(not a.copie().valider(), "Tirage %d : combinaison invalide %s" % [graine, str(a.choix)])
		for c in C.CATEGORIES:                             # Chaque catégorie a un choix.
			verifier(a.choix.has(c["id"]), "Tirage %d : pas de choix pour %s" % [graine, c["id"]])
		if a.corps() == "feminin":
			egal(a.choix["barbe"], 0, "Tirage %d : barbe sur un corps féminin" % graine)
			verifier(a.choix["coiffure"] != 0, "Tirage %d : corps féminin chauve" % graine)
		for infos in a.calques:                            # Toutes les images existent.
			verifier(ResourceLoader.exists(infos["dossier"] + "/walk.png"), "Tirage %d : image absente %s" % [graine, infos["dossier"]])
		differents[str(a.choix)] = true
	verifier(differents.size() >= 295, "Trop de tirages identiques (%d différents sur 300)" % differents.size())


# ------------------------------------------------------------------ LE LOOK EN JEU

# Le dessin d'un personnage est exactement celui du look : mêmes images, même ordre, mêmes couleurs.
func _verifier_dessin(app: Apparence, look: ApparenceHeros, quoi: String) -> void:
	egal(app.calques.size(), look.calques.size(), quoi + " : nombre de calques")
	for i in mini(app.calques.size(), look.calques.size()):
		var calque: Sprite2D = app.calques[i]
		egal(_dossier(calque), look.calques[i]["dossier"], "%s : calque %d" % [quoi, i])
		var cibles: PackedColorArray = look.calques[i]["cibles"]
		if cibles.is_empty():
			verifier(calque.material == null, "%s : calque %d ne devrait pas être recoloré" % [quoi, i])
		else:
			var posees := _cibles(calque)
			egal(posees.size(), cibles.size(), "%s : calque %d, nombre de couleurs" % [quoi, i])
			for k in mini(posees.size(), cibles.size()):
				verifier(Color(posees[k].x, posees[k].y, posees[k].z).is_equal_approx(Color(cibles[k].r, cibles[k].g, cibles[k].b)), "%s : calque %d, couleur %d" % [quoi, i, k])


# Le monde démarré avec un look : le héros a ce look ; il le garde en changeant de carte ;
# « habiller » lui en donne un autre (sans changer sa direction).
func test_look_du_heros_en_jeu() -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 42
	var look := ApparenceHeros.aleatoire(hasard)
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(PRAIRIE, Vector2i(10, 8), Vector2i.DOWN, look)
	_verifier_dessin(monde.heros.apparence, look, "Héros au départ")
	monde._installer(BAC, Vector2i(2, 10), Vector2i.RIGHT)          # Changement de carte (sans fondu).
	_verifier_dessin(monde.heros.apparence, look, "Héros dans le bac à sable")
	var autre := ApparenceHeros.aleatoire(hasard)
	monde.heros.habiller(autre)
	_verifier_dessin(monde.heros.apparence, autre, "Héros rhabillé")
	egal(monde.heros.apparence.ligne, 3, "Rhabillé : il devrait toujours regarder à droite")
	await arbre().process_frame                                     # (Les anciens calques disparaissent.)
	egal(monde.heros.apparence.get_child_count(), autre.calques.size(), "Rhabillé : il reste des anciens calques")


# Le look enregistré dans un fichier se recharge à l'identique.
func test_sauver_et_recharger() -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 7
	var look := ApparenceHeros.aleatoire(hasard)
	var fichier := "user://test_apparence_heros.tres"
	egal(look.sauver(fichier), OK, "Le look devrait s'enregistrer")
	var relu := ApparenceHeros.charger_fichier(fichier)
	verifier(relu != null, "Le look enregistré devrait se recharger")
	if relu:
		egal(relu.choix, look.choix, "Choix rechargés")
		egal(str(relu.calques), str(look.calques), "Calques rechargés")
	DirAccess.remove_absolute(fichier)


# ------------------------------------------------------------------ TOUTES LES IMAGES

# Toutes les options de toutes les catégories, pour les deux corps : chaque image existe,
# fait 9 x 4 images de 64 x 64, et le découpage du dessin est juste (hframes = largeur ÷ 64).
func test_toutes_les_options_chargent() -> void:
	var vus := {}
	for corps in CORPS:
		for c in C.CATEGORIES:
			var options: Array = c["options"]
			for i in options.size():
				if not C.option_permise(options[i], corps) or not options[i].has("calques"):
					continue
				var app := _dessin(_look(corps, c["id"], i))
				for calque in app.calques:
					var t := calque.texture
					var nom := _dossier(calque)
					if vus.has(nom):
						continue
					vus[nom] = true
					egal(t.get_size(), Vector2(576, 256), nom + " : taille de la planche")
					egal(calque.hframes, t.get_width() / 64, nom + " : nombre de colonnes")
					egal(calque.vframes, 4, nom + " : nombre de lignes (4 directions)")
					egal(Vector2i(t.get_width() / calque.hframes, t.get_height() / calque.vframes), Vector2i(64, 64), nom + " : découpage")
				app.free()
	verifier(vus.size() >= 100, "Trop peu d'images vérifiées (%d)" % vus.size())


# 60 looks au hasard : chaque image de marche (4 directions x 9 images) montre un personnage entier :
# assez de pixels visibles, rien collé au bord haut, gauche ou droit de l'image (sinon : coupé).
func test_aucune_image_coupee() -> void:
	var hasard := RandomNumberGenerator.new()
	var images := {}                                      # Dossier → Image (lue une seule fois).
	for graine in 60:
		hasard.seed = 1000 + graine
		var look := ApparenceHeros.aleatoire(hasard)
		var planches := []
		for infos in look.calques:
			var d: String = infos["dossier"]
			if not images.has(d):
				images[d] = (load(d + "/walk.png") as Texture2D).get_image()
			planches.append(images[d])
		for ligne in 4:
			for colonne in 9:
				var visibles := 0
				var au_bord := false
				for y in range(0, 64, 2):
					for x in range(0, 64, 2):
						var px := Vector2i(colonne * 64 + x, ligne * 64 + y)
						if planches.any(func(p): return p.get_pixelv(px).a > 0.5):
							visibles += 1
							if y == 0 or x == 0 or x == 62:
								au_bord = true
				verifier(visibles > 150, "Look %d, direction %d, image %d : presque vide (%d)" % [graine, ligne, colonne, visibles])
				verifier(not au_bord, "Look %d, direction %d, image %d : dessin collé au bord (coupé)" % [graine, ligne, colonne])


# Chaque calque recoloré contient vraiment au moins une couleur de base de sa matière
# (sinon : mauvaise matière, et la couleur choisie ne changerait rien).
func test_couleurs_de_base_presentes() -> void:
	var tous := C.CALQUES_FIXES.duplicate()
	for c in C.CATEGORIES:
		for o in c["options"]:
			if o.has("calques"):
				tous.append_array(o["calques"])
	var vus := {}
	for calque in tous:
		for corps in CORPS:
			var d := C.chemin_pour(calque[0], corps)
			if vus.has(d + calque[2]) or not ResourceLoader.exists(d + "/walk.png"):
				continue
			vus[d + calque[2]] = true
			var image := (load(d + "/walk.png") as Texture2D).get_image()
			for m in String(calque[2]).split("+", false):
				var base: Array = C.MATIERES[m][1]
				var trouvees := {}
				for y in range(0, image.get_height(), 1):
					for x in range(0, image.get_width(), 3):
						var p := image.get_pixel(x, y)
						if p.a > 0.1:
							for k in base.size():
								if Vector3(p.r, p.g, p.b).distance_to(Vector3(base[k].r, base[k].g, base[k].b)) < 0.035:
									trouvees[k] = true
					if trouvees.size() >= 2:
						break
				verifier(trouvees.size() >= 1, "%s : aucune couleur de base « %s »" % [d, m])


# ------------------------------------------------------------------ L'ÉCRAN DU CRÉATEUR

# L'écran : 4 onglets, des lignes « ◄ choix ► », les flèches changent le look (et l'aperçu),
# « Aléatoire » change tout, « Commencer » rend le look choisi.
func test_ecran_du_createur() -> void:
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()
	var depart := ApparenceHeros.par_defaut()
	createur.preparer(depart)
	lanceur.add_child(createur)
	egal(createur.boutons_onglets.size(), 4, "Nombre d'onglets")
	verifier(createur.lignes_categories.size() >= 4, "L'onglet Corps devrait avoir au moins 4 lignes")
	_verifier_dessin(createur.apercu, createur.look, "Aperçu au départ")
	verifier(createur.look != depart, "Le créateur devrait travailler sur une copie du look de départ")
	# Onglet « Cheveux », ligne « Coiffure », flèche droite → coiffure suivante.
	createur.choisir_onglet(1)
	egal(createur.lignes_categories[0]["id"], "coiffure", "1re ligne de l'onglet Cheveux")
	var avant: int = createur.look.choix["coiffure"]
	createur.ligne = 1
	var appui := InputEventAction.new()
	appui.action = "droite"
	appui.pressed = true
	createur._unhandled_input(appui)
	egal(createur.look.choix["coiffure"], (avant + 1) % C.COIFFURES.size(), "Flèche droite : coiffure suivante")
	_verifier_dessin(createur.apercu, createur.look, "Aperçu après la flèche")
	egal(createur.lignes_categories[0]["valeur"].text.split("   ")[0], createur.look.nom_option("coiffure"), "Le texte affiche la coiffure choisie")
	egal(depart.choix["coiffure"], 17, "Le look de départ ne doit pas changer")
	# Flèche bas jusqu'aux boutons, puis gauche/droite entre les boutons.
	createur.ligne = createur.lignes_categories.size() + 1
	createur.bouton_bas = CreateurPersonnage.BOUTON_COMMENCER
	var gauche := InputEventAction.new()
	gauche.action = "gauche"
	gauche.pressed = true
	createur._unhandled_input(gauche)
	egal(createur.bouton_bas, CreateurPersonnage.BOUTON_MARCHER, "Gauche sur les boutons : bouton « Marcher »")
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_MARCHER)
	verifier(createur.marche and createur.apercu.en_marche, "« Marcher » : l'aperçu devrait marcher sur place")
	# « Aléatoire ».
	var choix_avant := str(createur.look.choix)
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_ALEATOIRE)
	verifier(str(createur.look.choix) != choix_avant, "« Aléatoire » devrait changer le look")
	_verifier_dessin(createur.apercu, createur.look, "Aperçu après « Aléatoire »")
	# « Commencer » : le signal donne le look affiché.
	var recu := []
	createur.fini.connect(func(l): recu.append(l))
	var attendu := createur.look
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_COMMENCER)
	egal(recu.size(), 1, "« Commencer » devrait envoyer le look")
	if recu.size() == 1:
		verifier(recu[0] == attendu, "« Commencer » devrait envoyer le look affiché")
	await arbre().process_frame
	verifier(not is_instance_valid(createur), "« Commencer » devrait fermer l'écran")


# Un appui de touche (clavier), par sa place sur le clavier ; "ctrl" : avec la touche Ctrl.
func _touche(place: Key, ctrl := false, code := KEY_NONE) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = place
	e.keycode = code if code != KEY_NONE else place
	e.ctrl_pressed = ctrl
	e.pressed = true
	return e


# L'aperçu est IMMOBILE et de face (demande du 2026-12-05 : il tournait en boucle tout seul) ;
# on le tourne soi-même : flèches ◄ ► (souris), Q / D, gâchettes et boutons de tranche de la manette.
func test_apercu_immobile_et_tourne_a_la_main() -> void:
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()
	createur.preparer(ApparenceHeros.par_defaut())
	lanceur.add_child(createur)
	await arbre().process_frame
	egal(createur.DIRECTIONS[createur.direction], Vector2i.DOWN, "Au départ, l'aperçu est de face")
	var ligne_face: int = createur.apercu.ligne
	await arbre().create_timer(1.6).timeout              # 1,6 seconde sans rien toucher (avant : il tournait toutes les 1,4 s)...
	egal(createur.direction, 0, "Sans rien toucher, l'aperçu ne doit PAS tourner tout seul")
	egal(createur.apercu.ligne, ligne_face, "Sans rien toucher, le dessin reste de face")
	createur.tourner(1)                                  # Flèche ► (souris).
	egal(createur.DIRECTIONS[createur.direction], Vector2i.LEFT, "► : un quart de tour")
	await arbre().create_timer(1.6).timeout
	egal(createur.DIRECTIONS[createur.direction], Vector2i.LEFT, "Après ►, il reste tourné ainsi")
	var look_avant := str(createur.look.choix)
	var ligne_avant := createur.ligne
	createur._unhandled_input(_touche(KEY_A))            # Q (AZERTY) : vers la gauche.
	egal(createur.direction, 0, "Q : il tourne dans l'autre sens")
	createur._unhandled_input(_touche(KEY_D))            # D : vers la droite.
	egal(createur.direction, 1, "D : il tourne")
	egal(str(createur.look.choix), look_avant, "Q / D tournent l'aperçu sans changer le look")
	egal(createur.ligne, ligne_avant, "Q / D ne changent pas la ligne choisie")
	var rb := InputEventJoypadButton.new()               # Manette : bouton de tranche droit (RB).
	rb.button_index = JOY_BUTTON_RIGHT_SHOULDER
	rb.pressed = true
	createur._unhandled_input(rb)
	egal(createur.direction, 2, "RB : il tourne")
	var lt := InputEventJoypadMotion.new()               # Manette : gâchette gauche (LT), enfoncée puis tenue.
	lt.axis = JOY_AXIS_TRIGGER_LEFT
	lt.axis_value = 1.0
	createur._unhandled_input(lt)
	createur._unhandled_input(lt)                        # (Tenue : Godot renvoie la même valeur.)
	egal(createur.direction, 1, "LT : un SEUL quart de tour par appui")
	lt.axis_value = 0.0                                  # Relâchée puis ré-enfoncée : un autre quart de tour.
	createur._unhandled_input(lt)
	lt.axis_value = 1.0
	createur._unhandled_input(lt)
	egal(createur.direction, 0, "LT ré-enfoncée : encore un quart de tour")


# « Annuler » (et Ctrl+Z) : on revient au look d'avant, plusieurs pas en arrière (demande du 2026-12-05 :
# après « Aléatoire », impossible de revenir en arrière).
func test_annuler_revient_en_arriere() -> void:
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()
	createur.preparer(ApparenceHeros.par_defaut())
	lanceur.add_child(createur)
	egal(createur.BOUTONS_BAS[CreateurPersonnage.BOUTON_ANNULER], "Annuler", "Il y a un bouton « Annuler »")
	var etapes := [str(createur.look.choix)]             # Les looks successifs.
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_ALEATOIRE)
	etapes.append(str(createur.look.choix))
	createur.choisir_onglet(1)
	createur.changer("coiffure", 1)
	etapes.append(str(createur.look.choix))
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_ALEATOIRE)
	etapes.append(str(createur.look.choix))
	verifier(etapes[3] != etapes[2] and etapes[1] != etapes[0], "« Aléatoire » devrait changer le look")
	createur.activer_bouton_bas(CreateurPersonnage.BOUTON_ANNULER)   # Annuler le 2e « Aléatoire ».
	egal(str(createur.look.choix), etapes[2], "Annuler : retour au look d'avant le dernier « Aléatoire »")
	_verifier_dessin(createur.apercu, createur.look, "Aperçu après « Annuler »")
	createur._unhandled_input(_touche(KEY_W, true, KEY_Z))   # Ctrl+Z (Z en AZERTY = place du W en QWERTY).
	egal(str(createur.look.choix), etapes[1], "Ctrl+Z : encore un pas en arrière (avant la coiffure)")
	createur._unhandled_input(_touche(KEY_W, true, KEY_Z))
	egal(str(createur.look.choix), etapes[0], "Ctrl+Z : retour au tout premier look")
	_verifier_dessin(createur.apercu, createur.look, "Aperçu après Ctrl+Z")
	createur.annuler_modif()                             # Plus rien à annuler : rien ne change.
	egal(str(createur.look.choix), etapes[0], "Plus rien à annuler : le look ne bouge plus")
	verifier(createur.historique.is_empty(), "L'historique devrait être vide")
	verifier(createur.boutons_du_bas[CreateurPersonnage.BOUTON_ANNULER].modulate.a < 1.0, "« Annuler » devrait être pâle quand il n'y a rien à annuler")


# « Commencer » depuis le jeu (comme l'Atelier du créateur du village d'essai) : le héros du monde prend le look choisi.
func test_commencer_habille_le_heros() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(PRAIRIE, Vector2i(10, 8), Vector2i.DOWN, "res://assets/graphismes/lpc/personnages/hero1/standard")
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()
	createur.preparer(monde.heros.look)
	createur.fini.connect(func(l): monde.heros.habiller(l))
	lanceur.add_child(createur)
	createur.aleatoire()
	var choisi := createur.look
	createur.commencer()
	verifier(monde.heros.look == choisi, "Le héros devrait avoir le look choisi")
	_verifier_dessin(monde.heros.apparence, choisi, "Héros après « Commencer »")


# Appuyer sur Échap (action « menu ») quitte l'atelier sans valider, comme Retour arrière.
func test_echap_quitte_createur() -> void:
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()   # Ouvre un créateur tout neuf.
	createur.preparer(ApparenceHeros.par_defaut())       # Look de départ par défaut.
	lanceur.add_child(createur)                          # Ajoute l'écran à la scène de test.
	var annule_recu := []                                # Compte les signaux « annule » reçus.
	createur.annule.connect(func(): annule_recu.append(true))   # Enregistre l'annulation.
	createur._unhandled_input(_touche(KEY_ESCAPE))       # Simule l'appui sur la touche Échap.
	egal(annule_recu.size(), 1, "Échap devrait émettre le signal annule")   # Vérifie que le signal a bien été émis.
	await arbre().process_frame                          # Laisse Godot exécuter queue_free().
	verifier(not is_instance_valid(createur), "Échap devrait fermer l'écran")   # Vérifie que l'écran est fermé.


# ------------------------------------------------------------------ ANIMATIONS DE COMBAT (slash, hurt)

# La partie visible d'un calque à son image actuelle (dans le repère de sa planche découpée), ou un rectangle vide.
func _zone(calque: Sprite2D, images: Dictionary) -> Rect2:
	var chemin := calque.texture.resource_path
	if not images.has(chemin):
		images[chemin] = calque.texture.get_image()          # (Lue une seule fois.)
	var l := calque.texture.get_width() / calque.hframes
	var h := calque.texture.get_height() / calque.vframes
	var morceau: Image = images[chemin].get_region(Rect2i(calque.frame_coords.x * l, calque.frame_coords.y * h, l, h))
	return Rect2(morceau.get_used_rect())


# 30 looks au hasard : dans le coup d'épée (« slash », vers la droite) et la blessure (« hurt »), chaque calque
# est découpé en images de 64 × 64 et reste ALIGNÉ : sa partie visible touche ce qu'elle habille (la TÊTE pour
# les cheveux, yeux, nez, barbe, chapeau ; le CORPS pour les habits), et son milieu n'en est jamais à plus de
# 8 pixels (sinon : cheveux ou habits décalés).
func test_calques_de_combat_alignes() -> void:
	var hasard := RandomNumberGenerator.new()
	var images := {}
	var pire := 0.0                                           # Le plus grand décalage vu (pour le message).
	for graine in 30:
		hasard.seed = 500 + graine
		var look := ApparenceHeros.aleatoire(hasard)
		for anim in [["slash", 6, 3], ["hurt", 6, 0]]:        # [animation, nombre d'images, ligne « vers la droite »].
			var app := Apparence.new()
			app.set_process(false)
			lanceur.add_child(app)
			app.ligne = 0                                     # (Ligne 0 au chargement : « hurt » n'a qu'une ligne.)
			app.charger_heros(look, anim[0])
			app.ligne = anim[2]
			verifier(app.calques.size() >= look.calques.size() - 1, "Look %d, %s : calques manquants" % [graine, anim[0]])
			var corps_calque: Sprite2D = null
			var tete_calque: Sprite2D = null
			for calque in app.calques:
				egal(calque.texture.get_width() / calque.hframes, 64, "%s : découpage en largeur" % calque.texture.resource_path)
				egal(calque.hframes, anim[1], "%s : nombre d'images" % calque.texture.resource_path)
				if "/body/" in calque.texture.resource_path:
					corps_calque = calque
				elif "/head/heads/" in calque.texture.resource_path:
					tete_calque = calque
			verifier(corps_calque != null and tete_calque != null, "Look %d, %s : pas de calque du corps ou de la tête" % [graine, anim[0]])
			if corps_calque == null or tete_calque == null:
				app.free()
				continue
			for colonne in anim[1]:
				app._afficher(colonne)
				var corps := _zone(corps_calque, images)
				var tete := _zone(tete_calque, images)
				verifier(corps.size.x > 10 and tete.size.x > 6, "Look %d, %s, image %d : corps ou tête invisible" % [graine, anim[0], colonne])
				verifier(tete.intersects(corps.grow(2)), "Look %d, %s, image %d : la tête ne touche pas le corps" % [graine, anim[0], colonne])
				for calque in app.calques:
					var chemin := calque.texture.resource_path
					var sur_la_tete := ["/head/", "/eyes/", "/hair/", "/beards/", "/hat/", "/facial/"].any(func(m): return m in chemin)
					var repere := tete if sur_la_tete else corps   # Ce que ce calque habille.
					if calque == corps_calque or calque == tete_calque or "shadow" in chemin or "/cape/" in chemin:
						continue                                  # (L'ombre et la cape dépassent du corps : normal.)
					var z := _zone(calque, images)
					if z.size == Vector2.ZERO:
						continue                                  # (Calque vide sur cette image.)
					var ecart := absf(z.get_center().x - repere.get_center().x)
					if chemin.get_base_dir().ends_with("/bg"):
						ecart = 0.0                               # (Partie « derrière » : la queue de cheval pend dans le dos, c'est normal.)
					pire = maxf(pire, ecart)
					verifier(z.intersects(repere.grow(2)), "Look %d, %s, image %d : %s ne touche pas ce qu'il habille" % [graine, anim[0], colonne, chemin.get_base_dir()])
					verifier(ecart <= 8.0, "Look %d, %s, image %d : %s décalé de %.0f pixels" % [graine, anim[0], colonne, chemin.get_base_dir(), ecart])
			app.free()
	print("    (décalage maximum vu entre un calque et ce qu'il habille : %.1f pixels)" % pire)


# Le créateur est centré dans la fenêtre, suit Reglages.police et l'aide du bas ne déborde pas à droite en tres_grand.
func test_createur_centre_et_aide_dans_ecran() -> void:
	var ancienne := Reglages.taille_menus
	Reglages.changer_taille_menus("tres_grand")
	var fenetre := lanceur.get_window()
	var taille_avant := fenetre.size
	fenetre.size = Vector2i(768, 432)
	var c := CreateurPersonnage.new()
	lanceur.add_child(c)
	await lanceur.get_tree().process_frame
	await lanceur.get_tree().process_frame
	verifier(c.aide.position.x + c.aide.size.x <= 640.0, "L'aide du bas tient dans 640 px (fin = %.1f)" % (c.aide.position.x + c.aide.size.x))
	egal(c.contenu.position, Vector2(64, 36), "Le contenu du créateur est centré dans 768x432")
	c.free()
	fenetre.size = taille_avant
	await lanceur.get_tree().process_frame
	Reglages.changer_taille_menus(ancienne)


# L'écran de sommeil répond aux clics souris (flèches de l'heure, Dormir, passer).
func test_ecran_sommeil_souris() -> void:
	var s := EcranSommeil.ouvrir(lanceur)
	await lanceur.get_tree().process_frame
	var avant := s.heure
	s.btn_plus.emit_signal("pressed")
	egal(s.heure, posmod(avant + 1, 24), "Bouton + avance l'heure")
	s.btn_moins.emit_signal("pressed")
	egal(s.heure, avant, "Bouton - recule l'heure")
	var resultat := [-99]
	s.heure_choisie.connect(func(h): resultat[0] = h)
	var btn_dormir := s.boutons_choix.get_child(0) as Button
	btn_dormir.emit_signal("pressed")
	egal(resultat[0], avant, "Bouton Dormir valide l'heure")
	s.free()
