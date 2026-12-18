# test_lampes_panneaux.gd : les LAMPES bien rangées et les PANNEAUX qui montrent la vraie direction
# (rapport du 2026-12-06, questions 10 et 11).
#   Lampes : chacune à 2 cases au plus d'un chemin ou d'une porte (jamais au milieu de nulle part) ;
#            sur la grand-rue de Valcreux, un lampadaire toutes les 8 à 10 cases, du même côté ;
#            les torches seulement devant un bâtiment de travail ; dans la Lisière (forêt), presque rien.
#   Panneaux : chaque flèche pointe vers le bon endroit (signe de la différence de position),
#              une seule flèche par direction, et chaque sortie de la carte est sur chaque panneau.

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"
const CARTES := [VALCREUX, "res://jeu/cartes/valcreux/champs.tscn", "res://jeu/cartes/valcreux/lisiere.tscn", "res://jeu/essai/bac_a_sable.tscn"]
const FLECHES := {"↑": Vector2i.UP, "←": Vector2i.LEFT, "→": Vector2i.RIGHT, "↓": Vector2i.DOWN}
# Les bâtiments de travail (les seuls qui ont droit à une torche) : nom du nœud, ou un mot de leur nom affiché.
const ATELIERS := ["Forge", "Moulin", "Ferme", "Grange"]
const ATELIERS_MOTS := ["Ysolde", "guérite"]


func _carte(chemin: String) -> Zone:
	var z: Zone = load(chemin).instantiate()
	lanceur.add_child(z)
	return z


func _lumieres(z: Zone, nom: String) -> Array:
	return z.get_children().filter(func(n): return n is Decor and n.type == nom)


# La plus petite distance (en cases, diagonale comprise) entre une case et une liste de cases.
func _distance(c: Vector2i, cases: Array) -> int:
	var mini := 999
	for d in cases:
		mini = mini(mini, maxi(absi(d.x - c.x), absi(d.y - c.y)))
	return mini


# Chaque lampadaire et chaque torche est à 2 cases au plus d'un chemin ou d'une porte.
func test_lampes_pres_d_un_chemin_ou_d_une_porte() -> void:
	for chemin in CARTES.slice(0, 3):
		var z := _carte(chemin)
		var reperes: Array = z.cases_chemin.keys()                  # Les cases de chemin...
		for m in z.get_children().filter(func(n): return n is Maison):
			reperes.append(m.case_porte())                          # ... et les portes.
		for l in _lumieres(z, "lampadaire") + _lumieres(z, "torche"):
			var d := _distance(l.case_ancrage(), reperes)
			verifier(d <= 2, "%s : %s en %s au milieu de nulle part (%d cases du chemin ou d'une porte le plus proche)" % [chemin.get_file(), l.type, l.case_ancrage(), d])
		z.free()


# Les torches : seulement devant un bâtiment de travail (forge, moulin, ferme, grange, herboriste, guérite).
func test_torches_aux_ateliers() -> void:
	for chemin in CARTES.slice(0, 3):
		var z := _carte(chemin)
		var portes := []                                            # Les portes des ateliers.
		for m in z.get_children().filter(func(n): return n is Maison):
			var atelier := ATELIERS.has(String(m.name))
			for mot in ATELIERS_MOTS:
				atelier = atelier or mot in m.nom_lieu or mot in m.texte_porte_fermee
			if atelier:
				portes.append(m.case_porte())
		for t in _lumieres(z, "torche"):
			verifier(_distance(t.case_ancrage(), portes) <= 2, "%s : torche en %s loin d'un bâtiment de travail" % [chemin.get_file(), t.case_ancrage()])
		z.free()


# Valcreux : tous les lampadaires prévus sont posés ; sur la grand-rue, un tous les 8 à 10 cases, du même côté.
func test_grand_rue_reguliere() -> void:
	var z := _carte(VALCREUX)
	var lampes := _lumieres(z, "lampadaire")
	egal(lampes.size(), z.LAMPES_ROUTE.size() + z.AUTRES_LAMPES.size(), "Un lampadaire prévu n'a pas pu être posé")
	var rue := Rect2i(32, 17, 42, 7)                                # La grand-rue (de la place vers la sortie est), ses deux bords.
	var xs := []
	var ys := {}
	for l in lampes:
		if rue.has_point(l.case_ancrage()):
			xs.append(l.case_ancrage().x)
			ys[l.case_ancrage().y] = true
	xs.sort()
	verifier(xs.size() >= 3, "Pas assez de lampadaires sur la grand-rue (%d)" % xs.size())
	egal(ys.size(), 1, "Les lampadaires de la grand-rue ne sont pas tous du même côté")
	for i in range(1, xs.size()):
		var ecart: int = xs[i] - xs[i - 1]
		verifier(ecart >= 8 and ecart <= 10, "Écart irrégulier sur la grand-rue : %d cases (entre x = %d et %d)" % [ecart, xs[i - 1], xs[i]])
	if xs.size() >= 1:
		verifier(xs[0] <= 35 and xs[-1] >= 65, "La grand-rue n'est pas éclairée d'un bout à l'autre (x de %d à %d)" % [xs[0], xs[-1]])
	verifier(_lumieres(z, "torche").size() <= 2, "Trop de torches dans le village")


# La Lisière est une forêt : pas de lampadaire, 2 torches au plus (aux maisons).
func test_lisiere_peu_eclairee() -> void:
	var z := _carte(CARTES[2])
	egal(_lumieres(z, "lampadaire").size(), 0, "Lampadaires dans la forêt de la Lisière")
	verifier(_lumieres(z, "torche").size() <= 2, "Trop de torches dans la Lisière (%d)" % _lumieres(z, "torche").size())


# Les panneaux : chaque flèche pointe vers le bon endroit ; une flèche par direction ; toutes les sorties y sont.
func test_panneaux_bonne_direction() -> void:
	for chemin in CARTES:
		var z := _carte(chemin)
		var panneaux := z.get_children().filter(func(n): return n is Decor and n.is_in_group("panneau_direction"))
		verifier(not panneaux.is_empty(), chemin.get_file() + " : aucun panneau de direction")
		var sorties := {}                                           # nom -> position (au milieu de la sortie), lue sur la carte.
		for s in z.get_children().filter(func(n): return n is Sortie):
			sorties[s.nom_destination] = Vector2(s.cases.position) + Vector2(s.cases.size - Vector2i.ONE) / 2.0
		for p in panneaux:
			var ici := Vector2(p.case_ancrage())
			var lieux := {}                                         # Les lieux de ce panneau (donnés par la carte).
			for c in p.get_meta("cibles", []):
				lieux[c[0]] = c[1]
			var vues := {}                                          # Les flèches déjà vues.
			var noms_vus := {}
			for ligne in p.texte().split("\n"):
				var fleche: String = ligne.substr(0, 1)
				verifier(FLECHES.has(fleche), "%s : ligne sans flèche « %s »" % [chemin.get_file(), ligne])
				if not FLECHES.has(fleche):
					continue
				verifier(not vues.has(fleche), "%s : deux fois la flèche %s sur le panneau %s" % [chemin.get_file(), fleche, p.case_ancrage()])
				vues[fleche] = true
				var sens: Vector2i = FLECHES[fleche]
				for nom: String in ligne.substr(2).split(", "):
					noms_vus[nom] = true
					var cible = sorties.get(nom, lieux.get(nom))     # D'abord une vraie sortie de la carte, sinon un lieu.
					verifier(cible != null, "%s : « %s » n'existe pas sur la carte" % [chemin.get_file(), nom])
					if cible == null:
						continue
					var ecart: Vector2 = cible - ici
					var le_long := ecart.x * sens.x + ecart.y * sens.y          # L'écart dans le sens de la flèche (doit être positif)...
					var de_cote := absf(ecart.x * sens.y) + absf(ecart.y * sens.x)   # ... et plus grand que l'écart de côté.
					verifier(le_long > 0 and le_long >= de_cote, "%s : panneau %s, « %s %s » pointe du mauvais côté (écart %s)" % [chemin.get_file(), p.case_ancrage(), fleche, nom, ecart])
			for nom in sorties:
				verifier(noms_vus.has(nom), "%s : le panneau %s n'indique pas la sortie « %s »" % [chemin.get_file(), p.case_ancrage(), nom])
		z.free()


# Le calcul lui-même, sur un exemple simple : un panneau au milieu, 4 endroits autour.
func test_calcul_des_fleches() -> void:
	var cibles := [["Nord", Vector2(10, 0)], ["Ouest", Vector2(0, 11)], ["Est", Vector2(20, 9)], ["Sud", Vector2(9, 20)], ["Est 2", Vector2(30, 14)]]
	var t := PanneauDirection.texte(Vector2(10, 10), cibles)
	egal(t, "↑ Nord\n← Ouest\n→ Est, Est 2\n↓ Sud", "Texte du panneau calculé")
