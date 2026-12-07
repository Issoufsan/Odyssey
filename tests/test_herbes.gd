# test_herbes.gd : LES HERBES QUI S'ÉCARTENT (jeu/monde/decor.gd, fiche « ecarte » de la touffe « herbe_haute »).
# On vérifie : la touffe se penche LOIN du héros quand il entre, reste penchée tant qu'il est dedans,
# puis se redresse (droite et au repos) après son départ. Un objet sans « ecarte » (tonneau) ne bouge jamais.

extends TestBase


# Fabrique un décor de ce type, posé dans l'arbre de test (sans carte), à la case (5, 5).
func _poser(type: String) -> Decor:
	var d := Decor.new()                                          # Un nouvel objet...
	d.type = type                                                 # ... de ce type,
	d.position = Vector2(5 * Decor.CASE, 6 * Decor.CASE)          # ... au coin bas-gauche de la case (5, 5).
	lanceur.add_child(d)                                                # Ajouté (cela le construit).
	return d


# Fait avancer le temps de l'objet de « secondes », par petits pas (comme des images de jeu).
func _attendre(d: Decor, secondes: float) -> void:
	var pas := 1.0 / 60.0                                         # Une image à 60 images par seconde.
	var t := 0.0
	while t < secondes:                                           # Tant que le temps voulu n'est pas écoulé :
		d._process(pas)                                           #   une image de plus.
		t += pas


# Le milieu de la case (5, 5) en pixels (là où le héros se tient quand il est sur la touffe).
func _milieu() -> Vector2:
	return Vector2(5.5 * Decor.CASE, 5.5 * Decor.CASE)


# Le héros arrive par la GAUCHE : la touffe penche vers la DROITE, reste penchée, puis se redresse après son départ.
func test_touffe_penche_loin_du_heros_puis_se_redresse() -> void:
	var d := _poser("herbe_haute")
	verifier(d.fiche.get("ecarte", false), "La touffe « herbe_haute » doit avoir « ecarte » dans le catalogue")
	d.maj_transparence(_milieu() + Vector2(-60, 0))               # Héros loin à gauche : rien.
	egal(d.skew, 0.0, "Héros loin : la touffe reste droite")
	d.maj_transparence(_milieu() + Vector2(-12, 0))               # Il entre par la gauche.
	verifier(d.heros_dedans, "Héros à 12 px : il est dans la touffe")
	_attendre(d, 0.3)                                             # Un peu de temps passe.
	verifier(d.skew > Decor.PENCHE_HERBE * 0.9, "Héros venu de gauche : la touffe penche à droite (skew positif), vu %s" % d.skew)
	_attendre(d, 1.0)                                             # Il reste dedans : elle reste penchée.
	verifier(d.skew > Decor.PENCHE_HERBE * 0.9, "Héros toujours dedans : la touffe reste penchée")
	d.maj_transparence(_milieu() + Vector2(40, 0))                # Il sort par la droite.
	verifier(not d.heros_dedans, "Héros à 40 px : il est sorti")
	_attendre(d, 0.1)
	verifier(absf(d.skew) < Decor.PENCHE_HERBE, "Après la sortie : la touffe commence à se redresser")
	_attendre(d, Decor.DUREE_BALANCE + 0.2)                       # Le balancement se calme.
	egal(d.skew, 0.0, "Après le balancement : la touffe est droite")
	egal(d.temps_herbe, -1.0, "Après le balancement : la touffe est au repos")
	d.free()


# Le héros arrive par la DROITE : la touffe penche vers la GAUCHE (skew négatif).
func test_touffe_penche_a_gauche_si_heros_a_droite() -> void:
	var d := _poser("herbe_haute")
	d.maj_transparence(_milieu() + Vector2(12, 0))                # Il entre par la droite.
	_attendre(d, 0.3)
	verifier(d.skew < -Decor.PENCHE_HERBE * 0.9, "Héros venu de droite : la touffe penche à gauche, vu %s" % d.skew)
	d.free()


# Un objet qui n'a pas « ecarte » (un tonneau) ne se penche jamais, même si le héros est dessus.
func test_tonneau_ne_bouge_pas() -> void:
	var d := _poser("tonneau")
	d.maj_transparence(_milieu())                                 # Héros pile dessus.
	_attendre(d, 0.3)
	egal(d.skew, 0.0, "Un tonneau ne se penche pas")
	verifier(not d.heros_dedans, "Un tonneau ne suit pas le héros")
	d.free()


# Les touffes du bac à sable (essai « monde vivant ») sont bien posées.
func test_touffes_du_bac_a_sable() -> void:
	var scene := load("res://jeu/essai/bac_a_sable.tscn") as PackedScene
	var carte := scene.instantiate()
	lanceur.add_child(carte)                                            # La carte se construit.
	var touffes := 0
	for enfant in carte.get_children():                           # On compte les touffes posées.
		if enfant is Decor and enfant.type == "herbe_haute":
			touffes += 1
	verifier(touffes >= 8, "Le bac à sable doit avoir au moins 8 touffes d'herbe, vu %d" % touffes)
	carte.free()


# Les hautes herbes MÉLANGENT 3 dessins (choix du 2026-12-07) : plusieurs dessins dans le bac à sable,
# et une case garde toujours le même dessin (sinon les captures changeraient à chaque fois).
func test_touffes_melangees() -> void:
	var scene := load("res://jeu/essai/bac_a_sable.tscn") as PackedScene
	var carte := scene.instantiate()
	lanceur.add_child(carte)                                            # La carte se construit.
	var dessins := {}                                                   # Les dessins vus (rectangle -> vrai).
	for enfant in carte.get_children():                                 # Chaque touffe :
		if enfant is Decor and enfant.type == "herbe_haute":
			dessins[enfant.dessin.region_rect] = true                   #   son dessin est noté.
	egal(dessins.size(), 3, "Le carré d'herbes du bac à sable doit montrer les 3 dessins")
	carte.free()
	var c := Vector2i(27, 13)                                           # Une case au hasard :
	egal(Decor.variante_melangee(c, 3), Decor.variante_melangee(c, 3), "Une case garde toujours le même dessin")


# DANS LA VRAIE CARTE (bug vu par l'utilisateur le 2026-12-07 : « l'herbe ne bouge pas ») :
# un vrai héros entre dans le carré d'herbes du bac à sable ; la carte prévient la touffe et elle se penche.
func test_touffe_penche_dans_la_vraie_carte() -> void:
	var carte := (load("res://jeu/essai/bac_a_sable.tscn") as PackedScene).instantiate() as Zone
	lanceur.add_child(carte)                                            # La carte se construit.
	var case_herbe := Vector2i(27, 13)                                  # Une case du carré d'herbes.
	var touffe: Decor = null
	for enfant in carte.get_children():                                 # La touffe de cette case.
		if enfant is Decor and enfant.type == "herbe_haute" and enfant.case_ancrage() == case_herbe:
			touffe = enfant
	verifier(touffe != null, "Il doit y avoir une touffe en %s" % case_herbe)
	var heros := Heros.new()                                            # Un vrai héros...
	carte.add_child(heros)
	heros.case = case_herbe - Vector2i(1, 0)                            # ... à gauche de la touffe,
	heros.position = Personnage.centre(heros.case)
	carte._process(1.0 / 60.0)                                          # (une image : la carte note le héros)
	heros.case = case_herbe                                             # ... puis il entre dedans.
	heros.position = Personnage.centre(case_herbe) - Vector2(8, 0)      # (en chemin, un peu à gauche du milieu)
	for i in 30:                                                        # Une demi-seconde de jeu :
		carte._process(1.0 / 60.0)                                      #   la carte prévient les objets proches,
		touffe._process(1.0 / 60.0)                                     #   la touffe s'anime.
	print("    (essai) skew=%s dedans=%s pos=%s global=%s" % [touffe.skew, touffe.heros_dedans, heros.position, heros.global_position])
	verifier(touffe.heros_dedans, "Le héros est dans la touffe")
	verifier(touffe.skew > Decor.PENCHE_HERBE * 0.9, "La touffe penche loin du héros, vu %s" % touffe.skew)
	carte.free()


# DEVANT / DERRIÈRE (bug du 2026-12-07, vidéo de l'utilisateur) : le héros qui sort d'une touffe vers le BAS
# passe devant elle (elle ne doit plus être dessinée sur son ventre) ; au milieu de la touffe, elle cache ses pieds.
func test_touffe_derriere_le_heros_qui_descend() -> void:
	var d := _poser("herbe_haute")
	d.maj_transparence(_milieu())                                 # Héros au milieu de la touffe :
	egal(d.z_index, 0, "Héros au milieu : la touffe est devant ses pieds (z normal)")
	d.maj_transparence(_milieu() + Vector2(0, 10))                # Il descend (plus bas que la touffe) :
	egal(d.z_index, Decor.Z_AU_SOL, "Héros plus bas : la touffe passe derrière lui")
	d.maj_transparence(_milieu() + Vector2(0, -10))               # Il remonte (plus haut) :
	egal(d.z_index, 0, "Héros plus haut : la touffe est devant lui")
	d.free()
