# test_lisiere.gd : La Lisière (au nord de Valcreux) et la cabane de la mère Ysolde.
# On vérifie : tout ce qui est visible s'atteint à pied, la clairière cachée s'atteint SEULEMENT par le gué,
# Willem et sa barrière bloquent la route du Bois (et Willem explique pourquoi), le ruisseau et le chemin
# se raccordent à Valcreux, la cabane d'Ysolde est un vrai intérieur, et les petits détails vivants marchent.

extends TestBase

const LISIERE := "res://jeu/cartes/valcreux/lisiere.tscn"     # La carte.
const CABANE := "res://jeu/cartes/valcreux/interieurs/cabane_ysolde.tscn"   # L'intérieur d'Ysolde.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le village.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.


# Charge la Lisière et l'ajoute au jeu.
func _carte() -> Zone:
	var z: Zone = load(LISIERE).instantiate()                 # La scène...
	lanceur.add_child(z)                                      # ... ajoutée (elle se construit).
	return z


# Toutes les cases qu'on peut atteindre en marchant depuis une case (parcours « en largeur »).
func _atteignables(z: Zone, depart: Vector2i) -> Dictionary:
	var vues := {depart: true}                                # Les cases déjà vues.
	var file := [depart]                                      # Les cases à explorer.
	while not file.is_empty():
		var c: Vector2i = file.pop_front()                    # La prochaine case...
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # ... et ses 4 voisines.
			var n: Vector2i = c + d
			if not vues.has(n) and (z.est_libre(n) or z.occupants.get(n) is Personnage):
				vues[n] = true
				file.append(n)
	return vues


# Vrai si au moins une des 4 voisines de la case est atteignable (pour parler, lire, frapper...).
func _a_cote(ok: Dictionary, c: Vector2i) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if ok.has(c + d):
			return true
	return false


# Depuis l'arrivée : la sortie, chaque porte, les PNJ, les objets à lire, les 2 secrets.
func test_tout_est_accessible() -> void:
	var z := _carte()
	verifier(z.est_libre(z.ARRIVEE), "La case d'arrivée est bloquée")
	var ok := _atteignables(z, z.ARRIVEE)
	var maisons := z.get_children().filter(func(n): return n is Maison)
	egal(maisons.size(), 3, "Nombre de bâtiments (cabane d'Ysolde, cabane d'Osric, guérite)")
	for m in maisons:
		verifier(ok.has(m.case_porte()), "Porte inaccessible : maison en %s" % str(m.case_origine()))
	var sortie: Sortie = z.get_node("VersValcreux")
	verifier(ok.has(Vector2i(30, 29)), "La sortie vers Valcreux est inaccessible")
	verifier(_a_cote(ok, z.willem.case), "On ne peut pas parler à Willem")
	verifier(_a_cote(ok, z.osric.case), "On ne peut pas parler à Osric")
	for d in z.get_children().filter(func(n): return n is Decor and n.est_interactif()):
		if d.type == "cloture_h":                             # (la barrière se lit depuis le chemin, devant elle)
			continue
		var une := false
		for c in d.cases_couvertes():
			une = une or _a_cote(ok, c)
		verifier(une, "Objet à regarder inaccessible : %s en %s" % [d.type, d.case_ancrage()])
	verifier(ok.has(Vector2i(3, 4)), "La clairière cachée est inaccessible (le gué ne marche pas)")
	verifier(ok.has(Vector2i(37, 10)), "L'arbre creux est inaccessible")
	verifier(sortie.case_arrivee == Vector2i(30, 2), "La sortie ne ramène pas juste sous la sortie nord de Valcreux")


# SECRET : la clairière cachée est fermée partout (forêt, eau), SAUF par le gué.
func test_clairiere_seulement_par_le_gue() -> void:
	var z := _carte()
	verifier(not z.cases_gue.is_empty(), "Pas de gué")
	for c in z.cases_gue:
		verifier(z.est_libre(c), "Une pierre du gué est bloquée en %s" % c)
		z.occuper(c, z)                                       # On enlève le gué...
	var ok := _atteignables(z, z.ARRIVEE)
	verifier(not ok.has(Vector2i(3, 4)), "On atteint la clairière sans passer par le gué")


# Willem et la barrière ferment la route du Bois des Murmures (en v0.1).
func test_willem_bloque_la_route() -> void:
	var z := _carte()
	var ok := _atteignables(z, z.ARRIVEE)
	for x in range(26, 36):                                   # Derrière la barrière : jamais atteint.
		for y in range(0, z.RANGEE_BARRIERE + 1):
			verifier(not ok.has(Vector2i(x, y)), "On passe derrière la barrière de Willem en (%d, %d)" % [x, y])
	verifier(z.get_children().filter(func(n): return n is Sortie).size() == 1, "Une sortie vers le Bois existe déjà (elle doit attendre la v0.3)")
	egal(z.willem.case, Vector2i(30, z.RANGEE_BARRIERE + 1), "Willem n'est pas devant sa barrière")
	verifier(not z.willem.se_promene, "Willem quitte son poste")


# Willem parle : il explique que la Crypte est une Brèche et qu'on n'y va qu'avec la Guilde.
func test_willem_parle() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(LISIERE, Vector2i(30, 7), Vector2i.UP, HEROS)   # Juste sous Willem, face à lui.
	await arbre().process_frame
	var h := monde.heros
	var w: Pnj = monde.zone.get_node("Willem")
	verifier(h.tenter_pas(Vector2i.UP), "Le héros ne peut pas s'approcher de Willem")
	for i in 60:
		await arbre().process_frame
	egal(h.cible_devant(), w, "Le héros ne voit pas Willem devant lui")
	verifier(h.interagir(), "E ne fait rien face à Willem")
	verifier(monde.dialogue.ouverte, "Willem ne parle pas")
	egal(monde.dialogue.nom.text, "Willem", "Mauvais nom affiché")
	var tout := " ".join(w.repliques)
	verifier("Brèche" in tout and "Guilde" in tout and "expédition" in tout, "Willem n'explique pas pourquoi la route est fermée")
	h.tenter_pas(Vector2i.UP)                                 # Il essaie de passer : bloqué.
	verifier(h.case.y > z_barriere(monde), "Le héros passe à travers Willem")


func z_barriere(monde: Monde) -> int:
	return monde.zone.RANGEE_BARRIERE


# Pas d'eau où l'on marche (sauf la passerelle et le gué) ; la passerelle est large et au milieu.
func test_ruisseau_et_passerelle() -> void:
	var z := _carte()
	for c in z.cases_eau:
		verifier(not z.est_libre(c) or z.cases_pont.has(c) or z.cases_gue.has(c), "On peut marcher sur l'eau en %s" % c)
	var ponts := z.get_children().filter(func(n): return n is Pont)
	egal(ponts.size(), 1, "Nombre de passerelles")
	if ponts.size() == 1:
		egal(ponts[0].largeur, 2, "La passerelle doit être large (chemin de 2 cases)")
		egal(ponts[0].rangee, 19, "La passerelle doit être sur les rangées 19 et 20 (plan)")
	for m in z.get_children().filter(func(n): return n is Maison):
		for c in m.cases_bloquees():
			verifier(not z.cases_eau.has(c), "Maison dans l'eau en %s" % c)


# Raccords avec Valcreux : le ruisseau sort en bas autour de x = 14, le chemin en x = 30 ; les sorties se répondent.
func test_raccords_avec_valcreux() -> void:
	var z := _carte()
	var bas: int = z.HAUTEUR - 1
	verifier(z.cases_eau.has(Vector2i(14, bas)), "Le ruisseau ne sort pas en x = 14 (comme il entre dans Valcreux)")
	egal(z.cases_chemin.get(Vector2i(30, bas), 0), 15, "Le chemin n'arrive pas en x = 30 en bas")
	var v: Zone = load(VALCREUX).instantiate()
	lanceur.add_child(v)
	var vers: Sortie = v.get_node("VersLisiere")
	egal(vers.zone_cible, LISIERE, "La sortie nord de Valcreux ne mène pas à la Lisière")
	egal(vers.case_arrivee, Vector2i(30, 27), "Mauvaise arrivée dans la Lisière")
	verifier(v.est_libre(Vector2i(30, 2)), "L'arrivée dans Valcreux (30, 2) est bloquée")


# La cabane d'Ysolde : un vrai intérieur (nom, pénombre, objets, lumières), dont la porte ramène dans la Lisière.
func test_cabane_ysolde() -> void:
	var c: Interieur = load(CABANE).instantiate()
	lanceur.add_child(c)
	verifier(not c.exterieur, "La cabane est marquée comme extérieure")
	egal(c.nom_de_la_zone, "Cabane de la mère Ysolde", "Mauvais nom")
	verifier(c.est_libre(c.case_entree()), "La case d'entrée est bloquée")
	var s := c.sortie_a(c.case_entree() + Vector2i.DOWN)
	verifier(s != null, "Pas de porte sous l'entrée")
	if s:
		egal(s.zone_cible, LISIERE, "La porte ne ramène pas dans la Lisière")
		egal(s.case_arrivee, Vector2i(6, 18), "La porte ne ramène pas devant la cabane")
	var decors := c.get_children().filter(func(n): return n is Decor)
	verifier(decors.size() >= 15, "Pas assez de détails (%d objets)" % decors.size())
	for type in ["alambic", "marmite", "herbes_sechees", "fioles", "cheminee"]:
		verifier(decors.any(func(d): return d.type == type), "Il manque : " + type)
	var a_lire := decors.filter(func(d): return d.est_interactif())
	verifier(a_lire.size() >= 8, "Pas assez d'objets à regarder (%d)" % a_lire.size())
	var haut := c.ici(0, -c.hauteur_mur)                      # Aucun meuble ne dépasse des murs.
	var dedans := Rect2i(haut, Vector2i(c.largeur, c.hauteur_mur + c.profondeur))
	for d in decors:
		for cc in d.cases_couvertes():
			verifier(dedans.has_point(cc), "« %s » dépasse des murs en %s" % [d.type, cc])
	var ysolde := c.get_node_or_null("Ysolde") as Pnj
	verifier(ysolde != null, "Ysolde n'est pas chez elle")
	var ok := _atteignables(c, c.case_entree())
	if ysolde:
		verifier(_a_cote(ok, ysolde.case), "On ne peut pas parler à Ysolde")
	var lumieres := c.find_children("*", "Lumiere", true, false)
	verifier(lumieres.size() >= 2, "Pas assez de lumières (%d)" % lumieres.size())
	var plancher := c.rect_plancher()
	var atteintes := 0
	for x in range(plancher.position.x, plancher.end.x):
		for y in range(plancher.position.y, plancher.end.y):
			if ok.has(Vector2i(x, y)):
				atteintes += 1
	verifier(atteintes >= plancher.size.x * plancher.size.y * 0.5, "Seulement %d cases atteignables" % atteintes)


# On entre chez Ysolde avec E, comme le joueur, et on ressort devant la cabane.
func test_entrer_chez_ysolde() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(LISIERE, Vector2i(6, 18), Vector2i.UP, HEROS)
	await arbre().process_frame
	verifier(monde.heros.interagir(), "E ne fait rien devant la porte d'Ysolde")
	var fin := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < fin and (monde.en_voyage or monde.zone.nom_de_la_zone != "Cabane de la mère Ysolde"):
		await arbre().process_frame
	egal(monde.zone.nom_de_la_zone, "Cabane de la mère Ysolde", "On n'entre pas chez Ysolde")


# Petits détails vivants : Osric parle autrement quand on a vu sa hache ; Ysolde, quand on a vu le cercle.
func test_petits_details_vivants() -> void:
	var script: GDScript = load("res://jeu/cartes/valcreux/lisiere.gd")
	script.souvenirs.clear()                                  # (on repart de zéro)
	var z := _carte()
	var avant: Array = z.osric.repliques_pour(null)
	var hache: Decor = z.get_children().filter(func(n): return n is Decor and "hache" in n.texte_perso)[0]
	verifier("Vieux Chêne" in " ".join(avant), "Osric ne parle pas de sa hache perdue")
	hache.texte()                                             # Le héros regarde la souche...
	var apres: Array = z.osric.repliques_pour(null)
	verifier(apres != avant and "Merci" in " ".join(apres), "Osric ne remarque pas qu'on a vu sa hache")
	var c: Interieur = load(CABANE).instantiate()
	lanceur.add_child(c)
	var ysolde: Pnj = c.get_node("Ysolde")
	var y_avant: Array = ysolde.repliques_pour(null)
	var cercle: Decor = z.get_children().filter(func(n): return n is Decor and n.type == "champignons" and "rond de Sylve" in n.texte_perso)[0]
	cercle.texte()                                            # Le héros regarde le cercle de champignons...
	verifier(ysolde.repliques_pour(null) != y_avant, "Ysolde ne remarque pas qu'on a vu le cercle")
	script.souvenirs.clear()


# La carte se construit vite.
func test_rapide() -> void:
	var depart := Time.get_ticks_msec()
	_carte()
	var duree := Time.get_ticks_msec() - depart
	verifier(duree < 3000, "La Lisière met %d ms à se construire" % duree)
	print("    (Lisière : construite en %d ms)" % duree)
