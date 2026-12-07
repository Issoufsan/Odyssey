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
