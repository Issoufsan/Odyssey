# test_champs.gd : la zone « Champs et moulin » (au sud de Valcreux), le moulin de Bertrand et la ferme des Gaudin.
# On vérifie : tout ce qui est visible s'atteint à pied (portes, habitants, objets à regarder, secret, ponton),
# rien n'est mal placé (eau, chemins), le ruisseau et le chemin se raccordent à Valcreux, l'épouvantail porte
# le chapeau de Léna, et les deux intérieurs sont de vrais intérieurs dont la porte ramène dans les champs.

extends TestBase

const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"       # La carte.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le village.
const DOSSIER := "res://jeu/cartes/valcreux/interieurs/"      # Les intérieurs.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
# Chaque intérieur -> [la case des champs devant sa porte, son habitant, un mot de ses répliques].
const INTERIEURS := {
	"moulin": [Vector2i(15, 11), "Bertrand", "farine"],
	"ferme": [Vector2i(32, 21), "Margot Gaudin", "moutons"],
}


# Charge les champs et les ajoute au jeu.
func _carte() -> Zone:
	var z: Zone = load(CHAMPS).instantiate()                  # La scène...
	lanceur.add_child(z)                                      # ... ajoutée (elle se construit).
	return z


# Toutes les cases qu'on peut atteindre en marchant depuis une case (parcours « en largeur »).
func _atteignables(z: Zone, depart: Vector2i, sans_sorties := false) -> Dictionary:
	var vues := {depart: true}                                # Les cases déjà vues.
	var file := [depart]                                      # Les cases à explorer.
	while not file.is_empty():
		var c: Vector2i = file.pop_front()                    # La prochaine case...
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # ... et ses 4 voisines.
			var n: Vector2i = c + d
			if vues.has(n) or (sans_sorties and z.sortie_a(n) != null):   # (dans une pièce : on ne passe pas la porte)
				continue
			if z.est_libre(n) or z.occupants.get(n) is Personnage:
				vues[n] = true
				file.append(n)
	return vues


# Vrai si au moins une des 4 voisines de la case est atteignable (pour parler, regarder, frapper...).
func _a_cote(ok: Dictionary, c: Vector2i) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if ok.has(c + d):
			return true
	return false


# Depuis l'arrivée : la sortie, chaque porte, les habitants, chaque objet à regarder, le ponton, le secret.
func test_tout_est_accessible() -> void:
	var z := _carte()
	verifier(z.est_libre(z.ARRIVEE), "La case d'arrivée (19, 2) est bloquée")
	var ok := _atteignables(z, z.ARRIVEE)
	var maisons := z.get_children().filter(func(n): return n is Maison)
	egal(maisons.size(), 4, "Nombre de bâtiments (moulin, maison du meunier, ferme, grange)")
	for m in maisons:
		verifier(ok.has(m.case_porte()), "Porte inaccessible : bâtiment en %s" % str(m.case_origine()))
	verifier(ok.has(Vector2i(19, 0)), "La sortie vers Valcreux est inaccessible")
	for nom in ["Pia", "Gilles", "Le vieux Tobias"]:
		var p := z.get_node_or_null(nom) as Pnj
		verifier(p != null, "%s n'est pas dans les champs" % nom)
		if p:
			verifier(_a_cote(ok, p.case), "On ne peut pas parler à %s" % nom)
	for d in z.get_children().filter(func(n): return n is Decor and n.est_interactif()):
		var une := false
		for c in d.cases_couvertes():
			une = une or _a_cote(ok, c)
		verifier(une, "Objet à regarder inaccessible : %s en %s" % [d.type, d.case_ancrage()])
	for c in z.cases_pont:                                    # Le pont et le ponton : on y marche.
		verifier(ok.has(c) or z.occupants.get(c) is Personnage, "Case du pont ou du ponton inaccessible : %s" % c)


# Rien de mal placé : pas de bâtiment sur l'eau ou en plein sur un chemin, pas d'eau où l'on marche
# (sauf le pont et le ponton), le pont est LARGE (la route fait 2 cases).
func test_rien_de_mal_place() -> void:
	var z := _carte()
	for m in z.get_children().filter(func(n): return n is Maison):
		for c in m.cases_bloquees():
			verifier(not z.cases_eau.has(c), "Bâtiment dans l'eau en %s" % c)
			verifier(z.cases_chemin.get(c, 0) != 15, "Bâtiment en plein sur un chemin en %s" % c)
	for c in z.cases_eau:
		verifier(not z.est_libre(c) or z.cases_pont.has(c), "On peut marcher sur l'eau en %s" % c)
	var ponts := z.get_children().filter(func(n): return n is Pont)
	egal(ponts.size(), 1, "Nombre de ponts")
	if ponts.size() == 1:
		egal(ponts[0].largeur, 2, "Le pont doit être large (route de 2 cases)")
		egal(ponts[0].rangee, 15, "Le pont doit être sur les rangées 15 et 16 (la route passe en 16,5)")


# Raccords avec Valcreux : le ruisseau entre en haut autour de x = 9,5 (comme il sort du village),
# le chemin arrive en x = 19 ; les deux sorties se répondent, et les cases d'arrivée sont libres.
func test_raccords_avec_valcreux() -> void:
	var z := _carte()
	verifier(z.cases_eau.has(Vector2i(9, 0)) and z.cases_eau.has(Vector2i(10, 0)), "Le ruisseau n'entre pas en x = 9-10 (comme il sort de Valcreux)")
	egal(z.cases_chemin.get(Vector2i(19, 0), 0), 15, "Le chemin n'arrive pas en x = 19 en haut")
	var retour: Sortie = z.get_node("VersValcreux")
	egal(retour.zone_cible, VALCREUX, "La sortie nord ne mène pas à Valcreux")
	egal(retour.cases, Rect2i(17, 0, 6, 1), "La sortie nord n'est pas aux mêmes colonnes que la sortie sud de Valcreux")
	egal(retour.case_arrivee, Vector2i(19, 42), "Mauvaise arrivée dans Valcreux")
	var v: Zone = load(VALCREUX).instantiate()
	lanceur.add_child(v)
	var vers: Sortie = v.get_node("VersChamps")
	egal(vers.zone_cible, CHAMPS, "La sortie sud de Valcreux ne mène pas aux champs")
	egal(vers.case_arrivee, z.ARRIVEE, "Mauvaise arrivée dans les champs")
	verifier(v.est_libre(Vector2i(19, 42)), "L'arrivée dans Valcreux (19, 42) est bloquée")


# Une zone vivante : beaucoup de détails, et des lanternes pour la nuit.
func test_carte_detaillee() -> void:
	var z := _carte()
	var decors := z.get_children().filter(func(n): return n is Decor)
	verifier(decors.size() >= 250, "Pas assez de détails (%d décors)" % decors.size())
	for nom in ["roue_a_aubes", "ruche", "poulailler", "poule", "ble", "citrouille", "chou", "mais", "ponton", "lavoir", "meule_de_foin", "epouvantail", "pommier"]:
		verifier(decors.any(func(d): return d.type == nom), "Il manque : " + nom)
	var lumieres := decors.filter(func(d): return d.lumiere != null).size()
	verifier(lumieres >= 6, "Pas assez de lanternes pour la nuit (%d)" % lumieres)


# Petit détail vivant : le chapeau de Léna est sur l'épouvantail. On le voit depuis le portail du champ.
func test_chapeau_de_lena() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(CHAMPS, Vector2i(29, 14), Vector2i.UP, HEROS)   # Dans le portail, face à l'épouvantail.
	await arbre().process_frame
	var h := monde.heros
	var cible = h.cible_devant()
	verifier(cible is Decor and cible.type == "epouvantail", "Depuis le portail, on ne voit pas l'épouvantail")
	verifier(h.interagir(), "E ne fait rien face à l'épouvantail")
	verifier("Léna" in monde.dialogue.texte.text or "Léna" in (cible.texte() if cible is Decor else ""), "L'épouvantail ne parle pas du chapeau de Léna")


# Le secret : la pierre aux 7 glyphes, cachée derrière des buissons, se lit (on s'en approche par le nord).
func test_pierre_secrete() -> void:
	var z := _carte()
	var pierres := z.get_children().filter(func(n): return n is Decor and n.type == "menhir" and "Sept" in n.texte())
	egal(pierres.size(), 1, "Pas de pierre gravée de 7 glyphes")
	if pierres.size() == 1:
		var p: Decor = pierres[0]
		var ok := _atteignables(z, z.ARRIVEE)
		verifier(ok.has(p.case_ancrage() + Vector2i.UP), "On ne peut pas s'approcher de la pierre par le nord")
		verifier(not z.est_libre(p.case_ancrage() + Vector2i.RIGHT), "La pierre n'est pas cachée derrière les buissons (côté est)")


# On entre dans le moulin avec E, on y trouve Bertrand, et on ressort devant la porte du moulin.
func test_entrer_dans_le_moulin() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(CHAMPS, Vector2i(15, 11), Vector2i.UP, HEROS)   # Devant la porte du moulin.
	await arbre().process_frame
	var h := monde.heros
	h._dernier_etat = []
	h._maj_indice()
	verifier(monde.bandeau.visible and "Moulin de Bertrand" in monde.texte_du_bandeau.text, "Le nom du moulin n'est pas montré devant la porte")
	verifier(h.interagir(), "E ne fait rien devant la porte du moulin")
	var dedans: bool = await _attendre(func(): return monde.zone.nom_de_la_zone == "Moulin de Bertrand" and not monde.en_voyage)
	verifier(dedans, "On n'entre pas dans le moulin")
	verifier(monde.zone.get_node_or_null("Bertrand") is Pnj, "Bertrand n'est pas dans son moulin")
	h.regard = Vector2i.DOWN
	verifier(h.cible_devant() is Sortie, "Face à la porte du moulin, la sortie n'est pas proposée")
	h.interagir()
	var dehors: bool = await _attendre(func(): return monde.zone.nom_de_la_zone == "Champs et moulin" and not monde.en_voyage)
	verifier(dehors, "On ne ressort pas du moulin")
	egal(h.case, Vector2i(15, 11), "On ne ressort pas devant la porte du moulin")


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 3.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)
	while Time.get_ticks_msec() < fin:
		if condition.call():
			return true
		await arbre().process_frame
	return condition.call()


# Les deux intérieurs (moulin, ferme) : dedans, un nom, une pénombre, assez d'objets dans les murs, des lumières
# allumées même le jour, l'habitant qu'on peut atteindre, et la porte (juste sous l'entrée) qui ramène dans les champs.
func test_interieurs_moulin_et_ferme() -> void:
	var champs := _carte()
	for nom in INTERIEURS:
		var infos: Array = INTERIEURS[nom]
		var z: Interieur = load(DOSSIER + nom + ".tscn").instantiate()
		lanceur.add_child(z)
		verifier(not z.exterieur, "%s : marqué comme extérieur" % nom)
		verifier(z.nom_de_la_zone != "", "%s : pas de nom" % nom)
		verifier(z.lumiere_interieure.get_luminance() < 0.8, "%s : lumière trop forte" % nom)
		var entree := z.case_entree()
		verifier(z.est_libre(entree), "%s : la case d'entrée est bloquée" % nom)
		var s := z.sortie_a(entree + Vector2i.DOWN)               # La porte, juste sous l'entrée.
		verifier(s != null, "%s : pas de porte sous l'entrée" % nom)
		if s:
			egal(s.zone_cible, CHAMPS, "%s : la porte ne ramène pas dans les champs" % nom)
			egal(s.case_arrivee, infos[0], "%s : mauvaise case d'arrivée dehors" % nom)
			egal(s.regard_arrivee, Vector2i.DOWN, "%s : on ne regarde pas vers le bas en sortant" % nom)
		var maison = champs.get_children().filter(func(n): return n is Maison and n.interieur == DOSSIER + nom + ".tscn")
		verifier(maison.size() == 1 and maison[0].case_porte() == infos[0], "%s : la porte dehors n'est pas en %s" % [nom, infos[0]])
		var ok := _atteignables(z, entree, true)              # On peut marcher sur au moins 60 % du plancher.
		var plancher := z.rect_plancher()
		var atteintes := 0
		for c in ok:
			if plancher.has_point(c):
				atteintes += 1
			verifier(plancher.has_point(c), "%s : on marche hors du plancher en %s" % [nom, c])
		verifier(atteintes >= plancher.size.x * plancher.size.y * 0.6, "%s : seulement %d cases atteignables" % [nom, atteintes])
		var habitant := z.get_node_or_null(infos[1]) as Pnj
		verifier(habitant != null, "%s : %s n'est pas là" % [nom, infos[1]])
		if habitant:
			verifier(_a_cote(ok, habitant.case), "%s : on ne peut pas parler à %s" % [nom, infos[1]])
			verifier(infos[2] in " ".join(habitant.repliques), "%s : %s ne parle pas de son métier" % [nom, infos[1]])
		var haut := z.ici(0, -z.hauteur_mur)                  # Les meubles restent dans les murs.
		var dedans := Rect2i(haut, Vector2i(z.largeur, z.hauteur_mur + z.profondeur))
		var decors := z.get_children().filter(func(n): return n is Decor)
		verifier(decors.size() >= 15, "%s : pas assez de détails (%d objets)" % [nom, decors.size()])
		var a_regarder := 0
		for d in decors:
			for c in d.cases_couvertes():
				verifier(dedans.has_point(c), "%s : « %s » dépasse des murs en %s" % [nom, d.type, c])
			if d.est_interactif():
				a_regarder += 1
		verifier(a_regarder >= 5, "%s : pas assez d'objets à regarder (%d)" % [nom, a_regarder])
		var lumieres := z.find_children("*", "", true, false).filter(func(n): return n is Lumiere)   # Toutes les lumières (même celles des objets).
		verifier(lumieres.size() >= 2, "%s : pas assez de lumières" % nom)
		for l in lumieres:
			verifier(not l.nuit_seulement, "%s : une lumière s'éteint le jour" % nom)
		z.free()


# La carte se construit vite.
func test_rapide() -> void:
	var depart := Time.get_ticks_msec()
	var z := _carte()
	var duree := Time.get_ticks_msec() - depart
	verifier(duree < 3000, "Les champs mettent %d ms à se construire" % duree)
	print("    (Champs et moulin : construits en %d ms)" % duree)
	z.free()
