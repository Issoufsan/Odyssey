# test_valcreux.gd : le village de départ. On vérifie qu'on peut tout atteindre à pied,
# que rien n'est posé n'importe où, et que la carte reste rapide.

extends TestBase

const DEPART := Vector2i(6, 16)   # Devant la maison d'Aldren (là où le jeu commence).
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le village.
const CARTES := [VALCREUX, "res://jeu/cartes/valcreux/lisiere.tscn", "res://jeu/cartes/valcreux/champs.tscn"]   # Les cartes construites (objets vérifiés sur chacune).


func _carte(chemin := VALCREUX) -> Zone:
	var z: Zone = load(chemin).instantiate()
	lanceur.add_child(z)
	return z


# Toutes les cases qu'on peut atteindre en marchant depuis une case (parcours « en largeur »).
func _atteignables(z: Zone, depart: Vector2i) -> Dictionary:
	var vues := {depart: true}
	var file := [depart]
	while not file.is_empty():
		var c: Vector2i = file.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if not vues.has(n) and (z.est_libre(n) or z.occupants.get(n) is Personnage):
				vues[n] = true
				file.append(n)
	return vues


func test_depart_libre() -> void:
	var z := _carte()
	verifier(z.est_libre(DEPART), "La case de départ du héros est bloquée")


# Depuis chez Aldren, on atteint : la porte de chaque bâtiment, et les 3 sorties (donc le pont marche).
func test_tout_est_accessible() -> void:
	var z := _carte()
	var ok := _atteignables(z, DEPART)
	var maisons := z.get_children().filter(func(n): return n is Maison)
	verifier(maisons.size() >= 12, "Il manque des maisons (%d)" % maisons.size())
	for m in maisons:
		verifier(ok.has(m.case_porte()), "Porte inaccessible : maison en %s (porte %s)" % [str(m.case_origine()), str(m.case_porte())])
	for s in z.get_children().filter(func(n): return n is Sortie):
		var une := false
		for x in range(s.cases.position.x, s.cases.end.x):
			for y in range(s.cases.position.y, s.cases.end.y):
				une = une or ok.has(Vector2i(x, y))
		verifier(une, "Sortie inaccessible : " + s.name)


# Aucune maison sur l'eau ou sur un chemin, et aucune case d'eau où l'on marche (sauf le pont).
func test_rien_de_mal_place() -> void:
	var z := _carte()
	for m in z.get_children().filter(func(n): return n is Maison):
		for c in m.cases_bloquees():
			verifier(not z.cases_eau.has(c), "Maison dans l'eau en %s" % str(c))
			verifier(z.cases_chemin.get(c, 0) != 15, "Maison en plein sur un chemin en %s" % str(c))
	for c in z.cases_eau:
		verifier(not z.est_libre(c) or z.cases_pont.has(c), "On peut marcher sur l'eau en %s" % str(c))
	verifier(not z.cases_pont.is_empty(), "Pas de pont")


# Village vivant : beaucoup de détails, des lumières pour la nuit.
func test_village_detaille() -> void:
	var z := _carte()
	var decors := z.get_children().filter(func(n): return n is Decor)
	verifier(decors.size() >= 300, "Pas assez de détails (%d décors)" % decors.size())
	var lumieres := arbre().get_nodes_in_group("eclairage_nuit").size()
	verifier(lumieres >= 20, "Pas assez de lumières pour la nuit (%d)" % lumieres)


# La carte se charge vite et une image coûte peu.
func test_rapide() -> void:
	var depart := Time.get_ticks_msec()
	var z := _carte()
	var chargement := Time.get_ticks_msec() - depart
	verifier(chargement < 3000, "Valcreux met %d ms à se construire" % chargement)
	print("    (Valcreux : construite en %d ms)" % chargement)


# ------------------------------------------------------------------ OBJETS QUI SE CHEVAUCHENT
# Bugs trouvés par l'agent vérificateur (captures) : lampadaire qui sort de la tête de la statue,
# lampadaire dans le mur de l'auberge, brasero posé sur un lampadaire, panneau dans un mur,
# torche cachée derrière un toit (on ne voyait que la flamme).

const SOLITAIRES := ["lampadaire", "statue", "brasero", "torche", "panneau", "puits", "tableau_quetes"]


# Le rectangle (en pixels de la carte) où un objet est dessiné.
func _rect_dessin(n: Node2D) -> Rect2:
	var r := Rect2()
	var premier := true
	for s in n.find_children("*", "Sprite2D", true, false):
		var sp := s as Sprite2D
		if not sp.visible or sp.texture == null:
			continue
		var g := n.get_parent() as Node2D
		var rr := (g.get_global_transform().affine_inverse() * sp.get_global_transform()) * sp.get_rect()
		r = rr if premier else r.merge(rr)
		premier = false
	return r.grow(-2)                                         # (2 px de marge : se toucher n'est pas chevaucher.)


# Deux objets ne bloquent jamais la même case (un objet posé DANS un autre, ou dans un mur).
func test_aucun_objet_dans_un_autre() -> void:
	for chemin in CARTES:                                     # Sur chaque carte construite.
		_aucun_objet_dans(chemin)


func _aucun_objet_dans(chemin: String) -> void:
	var z: Zone = _carte(chemin)
	var qui := {}
	var erreurs := []
	for n in z.get_children():
		if not (n is Decor or n is Maison):
			continue
		for c in n.cases_bloquees():
			if qui.has(c) and qui[c] != n:
				erreurs.append("%s et %s en %s" % [_nom(qui[c]), _nom(n), c])
			qui[c] = n
	verifier(erreurs.is_empty(), chemin.get_file() + " : objets l'un dans l'autre : " + ", ".join(erreurs.slice(0, 8)))
	z.free()


# Les objets « seuls » (lampadaires, statue, brasero, torches, panneaux...) ne sont jamais dessinés
# par-dessus un autre objet ou une maison.
func test_objets_seuls_bien_degages() -> void:
	for chemin in CARTES:                                     # Sur chaque carte construite.
		_objets_seuls_dans(chemin)


func _objets_seuls_dans(chemin: String) -> void:
	var z: Zone = _carte(chemin)
	var seuls := z.get_children().filter(func(n): return n is Decor and SOLITAIRES.has(n.type))
	var autres := z.get_children().filter(func(n): return (n is Decor and not n.type.begins_with("herbe") and not n.type.begins_with("fleur")) or n is Maison)
	var erreurs := []
	for a in seuls:
		var ra := _rect_dessin(a)
		for b in autres:
			if a == b or (b is Decor and seuls.find(b) < seuls.find(a) and seuls.has(b)):
				continue
			# Devant une maison, un lampadaire peut passer sur le mur (normal). DERRIÈRE, il est caché par le toit : interdit.
			if b is Maison and a.position.y >= b.position.y:
				continue
			if b is Decor and b.case_ancrage() == a.case_ancrage():   # Posé exprès dessus (la marmite sur le feu d'Ysolde).
				continue
			if ra.intersects(_rect_dessin(b)):
				erreurs.append("%s %s / %s" % [_nom(a), a.case_ancrage(), _nom(b)])
	verifier(erreurs.is_empty(), chemin.get_file() + " : objets dessinés l'un sur l'autre : " + ", ".join(erreurs.slice(0, 10)))
	z.free()


func _nom(n: Node) -> String:
	return n.type if n is Decor else "maison(%d,%d)" % [n.case_origine().x, n.case_origine().y]


# Ticket #37 : dans les 3 vraies cartes, on ne marche sur AUCUNE case qui montre de l'eau, sauf aux passages voulus.
func test_on_ne_marche_pas_sur_l_eau() -> void:
	for nom in ["valcreux", "champs", "lisiere"]:             # Le village, les champs, la lisière.
		var z := _carte("res://jeu/cartes/valcreux/%s.tscn" % nom)
		var permises: Array = z.cases_pont.keys() + z.cases_chemin.keys()   # Les ponts, le ponton et les chemins.
		if nom == "lisiere":
			permises += z.cases_gue                           # Les pierres du gué.
		if nom == "champs":
			permises += z.PASSAGES_EAU                        # Le pied du ponton et le bord du bief (voir champs.gd).
		var eau: TileMapLayer = z.get_node("Eau")             # Le calque de l'eau.
		verifier(eau.get_used_cells().size() > 20, "%s : pas d'eau (le test ne vérifie plus rien)" % nom)
		for c in eau.get_used_cells():                        # Chaque case qui montre de l'eau, même un seul coin :
			verifier(permises.has(c) or not z.est_libre(c), "%s : on marche sur l'eau en %s" % [nom, c])
		z.free()


# Ticket #36 : le pont de bois de Valcreux est dessiné 1 pixel plus haut sans changer ses cases.
func test_pont_decale_un_pixel_haut() -> void:
	var z := _carte()                                         # Charge le village de Valcreux.
	var ponts := z.get_children().filter(func(n): return n is Pont)   # Récupère les ponts de la carte.
	verifier(ponts.size() == 1, "Il doit y avoir exactement 1 pont à Valcreux")   # Vérifie qu'un seul pont existe.
	var pont: Pont = ponts[0]                                 # Le pont vers chez Maître Aldren.
	verifier(is_equal_approx(pont.position.y, -1.0), "Le pont doit être décalé de -1 px en y (trouvé %s)" % pont.position.y)   # Vérifie le décalage d'un pixel vers le haut.
	z.free()                                                  # Libère la scène de test.


# Chaque carte voisine ramène juste devant la sortie correspondante de Valcreux, sur une case libre.
func test_retours_vers_valcreux_pres_des_sorties() -> void:
	var val := _carte()                                       # Charge le village de Valcreux.
	var voisines := [                                         # Chaque carte voisine et sa sortie correspondante à Valcreux.
		["res://jeu/cartes/valcreux/lisiere.tscn", "VersLisiere"],
		["res://jeu/cartes/valcreux/champs.tscn", "VersChamps"],
		["res://jeu/essai/provisoire_route.tscn", "VersHautegarde"],
		["res://jeu/cartes/valcreux/provisoire_foret.tscn", "VersForetCalme"],
	]
	for paire in voisines:                                    # Parcourt chaque carte voisine.
		var chemin: String = paire[0]                         # Chemin de la scène voisine.
		var nom_sortie: String = paire[1]                     # Nom de la sortie de Valcreux vers cette voisine.
		var voisine := _carte(chemin)                         # Charge la carte voisine.
		var retours := voisine.get_children().filter(func(n): return n is Sortie and n.zone_cible == VALCREUX)   # Sortie(s) ramenant à Valcreux.
		verifier(retours.size() == 1, "%s : sortie vers Valcreux introuvable" % chemin.get_file())   # Vérifie qu'une sortie de retour existe.
		var retour: Sortie = retours[0]                       # La sortie de retour vers Valcreux.
		var sortie: Sortie = val.get_node_or_null(nom_sortie) # La sortie correspondante dans Valcreux.
		verifier(sortie != null, "Valcreux : sortie %s introuvable" % nom_sortie)   # Vérifie que la sortie existe à Valcreux.
		var arrivee: Vector2i = retour.case_arrivee           # Case d'arrivée à Valcreux depuis cette voisine.
		verifier(val.est_libre(arrivee), "%s : arrivée %s bloquée à Valcreux" % [chemin.get_file(), arrivee])   # Vérifie que la case d'arrivée est libre.
		verifier(not sortie.cases.has_point(arrivee), "%s : arrivée %s dans la sortie %s" % [chemin.get_file(), arrivee, nom_sortie])   # Vérifie qu'on n'arrive pas dans la sortie.
		var cx := clampi(arrivee.x, sortie.cases.position.x, sortie.cases.end.x - 1)   # Colonne la plus proche sur la sortie.
		var cy := clampi(arrivee.y, sortie.cases.position.y, sortie.cases.end.y - 1)   # Rangée la plus proche sur la sortie.
		var dist: int = abs(arrivee.x - cx) + abs(arrivee.y - cy)   # Distance en cases jusqu'à la sortie.
		verifier(dist >= 1 and dist <= 2, "%s : arrivée %s à %d cases de %s (attendu 1 ou 2)" % [chemin.get_file(), arrivee, dist, nom_sortie])   # Vérifie la proximité (1 ou 2 cases).
		voisine.free()                                        # Libère la carte voisine.
	val.free()                                                # Libère Valcreux.


# L'énigme derrière la boulangerie : les caisses existent, se poussent, et débloquent l'accès au coffre.
func test_enigme_caisses_et_objets_portables() -> void:
	var z := _carte()                                         # Charge le village de Valcreux.
	verifier(z.caisses.size() == 3, "Valcreux doit avoir 3 caisses de l'énigme (trouvé %d)" % z.caisses.size())   # Vérifie les 3 caisses.
	verifier(z.coffre_enigme != null, "Le coffre de l'énigme doit exister")   # Vérifie la présence du coffre.
	verifier(z.portables.size() == 3, "Valcreux doit avoir 3 objets portables (trouvé %d)" % z.portables.size())   # Vérifie les 3 portables.
	for obj in z.portables:                                   # Pour chaque objet portable :
		verifier(obj.portable(), "L'objet %s doit être portable" % obj.nom_objet)   # Vérifie qu'il est bien portable.
	var case_coffre: Vector2i = z.coffre_enigme.case_ancrage()   # Case du coffre caché.
	var avant := _atteignables(z, DEPART)                     # Cases atteignables depuis le départ avant de pousser.
	var touche_avant := false                                 # Vrai si une case voisine du coffre est déjà atteignable.
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # Les 4 côtés du coffre :
		if avant.has(case_coffre + d):                        #   si un côté est atteignable,
			touche_avant = true                               #   le coffre n'est pas caché.
	verifier(not touche_avant, "Le coffre en %s doit être bloqué avant de pousser les caisses" % case_coffre)   # Vérifie le blocage initial.
	var caisse_devant: ObjetMobile = z.caisses[0]             # La caisse située juste devant le coffre en (21, 7).
	verifier(caisse_devant.poussable(), "La caisse devant le coffre doit être poussable")   # Vérifie qu'elle est poussable.
	verifier(caisse_devant.glisser(Vector2i.LEFT), "La caisse devant le coffre doit pouvoir être poussée à gauche")   # Pousse la caisse.
	var apres := _atteignables(z, DEPART)                     # Cases atteignables après avoir poussé la caisse.
	var touche_apres := false                                 # Vrai si une case voisine du coffre est désormais atteignable.
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # Les 4 côtés du coffre :
		if apres.has(case_coffre + d):                        #   si un côté est atteignable,
			touche_apres = true                               #   on peut ouvrir le coffre.
	verifier(touche_apres, "Le coffre en %s doit être atteignable une fois la caisse poussée" % case_coffre)   # Vérifie l'accès débloqué.
	z.free()                                                  # Libère la carte de test.


# Depuis la place du village, chaque porte de maison et chaque sortie est atteignable par un chemin de cases libres.
func test_place_vers_portes_et_sorties() -> void:
	var z := _carte()                                         # Charge le village de Valcreux.
	var place_depart := Vector2i(31, 23)                      # Case libre sur la place, juste devant la fontaine.
	verifier(z.est_libre(place_depart), "La case de départ sur la place (%s) doit être libre" % place_depart)
	var ok := _atteignables(z, place_depart)                  # Toutes les cases atteignables à pied depuis la place.
	for m in z.get_children().filter(func(n): return n is Maison):   # Vérifie chaque porte de maison :
		verifier(ok.has(m.case_porte()), "Depuis la place, porte inaccessible : maison en %s (porte %s)" % [m.case_origine(), m.case_porte()])
	for s in z.get_children().filter(func(n): return n is Sortie):   # Vérifie chaque sortie du village :
		var une := false                                      # Vrai si au moins une case de la sortie est atteignable.
		for x in range(s.cases.position.x, s.cases.end.x):    # Parcourt les colonnes de la sortie.
			for y in range(s.cases.position.y, s.cases.end.y):   # Parcourt les rangées de la sortie.
				une = une or ok.has(Vector2i(x, y))           # Case atteinte depuis la place.
		verifier(une, "Depuis la place, sortie inaccessible : " + s.name)
	z.free()                                                  # Libère la carte de test.


# Les herbes hautes qui s'écartent sont au moins deux fois plus nombreuses et serrées, et l'herbe très haute bloque.
func test_herbes_hautes_denses() -> void:
	var z := _carte()                                         # Charge le village de Valcreux.
	var nb_herbe_haute := 0                                   # Compteur de touffes d'herbe haute traversables.
	var nb_herbe_dense := 0                                   # Compteur d'herbes très hautes bloquantes.
	for n in z.get_children():                                # Parcourt les nœuds de la carte :
		if n is Decor and n.type == "herbe_haute":            #   touffe d'herbe haute traversable :
			nb_herbe_haute += 1                               #   on la compte.
		elif n is Decor and n.type == "herbe_dense":          #   herbe très haute bloquante :
			nb_herbe_dense += 1                               #   on la compte,
			verifier(not z.est_libre(n.case_ancrage()), "herbe_dense en %s doit bloquer le passage" % n.case_ancrage())
			verifier(not n.fiche.get("ecarte", false), "herbe_dense ne doit pas s'écarter au passage")
	verifier(nb_herbe_haute >= 650, "Pas assez d'herbes hautes serrées (%d, attendu >= 650)" % nb_herbe_haute)
	verifier(nb_herbe_dense >= 40, "Pas assez d'herbes très hautes bloquantes (%d, attendu >= 40)" % nb_herbe_dense)
	z.free()                                                  # Libère la carte de test.
