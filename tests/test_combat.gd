# test_combat.gd : le COMBAT tour par tour (jeu/combat/) et l'arène d'entraînement du bac à sable.
# On vérifie : les dégâts et les multiplicateurs des éléments (×2, ×0,5), l'ordre des tours selon la vitesse,
# la défense qui divise les dégâts, la victoire / la défaite / la fuite, la barre de vie qui glisse jusqu'à
# la bonne valeur, le poison, et le retour du héros à la même place sur la carte.

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const TIRAGE_NORMAL := {"precision": 1, "critique": 100, "variation": 1.0}   # Touche toujours, jamais critique, sans hasard.


# Un écran de combat en mode RAPIDE (sans attente), ajouté au jeu.
func _ecran(equipe: Array[Combattant], adversaires: Array[Combattant], auto: Callable, opts := {}) -> EcranCombat:
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
	e.rapide = true
	e.choix_auto = auto
	e.preparer(equipe, adversaires, opts, HEROS)
	lanceur.add_child(e)
	return e


# Choix automatique : le héros frappe le premier ennemi debout avec sa 1re attaque.
func _frapper(ecran: EcranCombat, c: Combattant) -> Dictionary:
	var cible = ecran.ennemis.filter(func(x): return x.est_vivant())[0]
	return {"type": "attaque", "attaque": c.attaques[0], "cible": cible}


func test_multiplicateurs_des_elements() -> void:
	egal(Elements.LISTE.size(), 7, "Il faut 7 éléments (un par Primordial)")
	egal(Elements.multiplicateur(Elements.FLAMME, Elements.SYLVE), 2.0, "Flamme contre Sylve doit faire ×2")
	egal(Elements.multiplicateur(Elements.SYLVE, Elements.FLAMME), 0.5, "Sylve contre Flamme doit faire ×0,5")
	egal(Elements.multiplicateur(Elements.MAREE, Elements.FLAMME), 2.0, "Marée contre Flamme doit faire ×2")
	egal(Elements.multiplicateur(Elements.LUMIERE, Elements.OMBRE), 2.0, "Lumière contre Ombre doit faire ×2")
	egal(Elements.multiplicateur(Elements.OMBRE, Elements.LUMIERE), 2.0, "Ombre contre Lumière doit faire ×2")
	egal(Elements.multiplicateur(Elements.FLAMME, Elements.TEMPETE), 1.0, "Flamme contre Tempête doit faire ×1")
	egal(Elements.multiplicateur(Elements.NEUTRE, Elements.SYLVE), 1.0, "Une attaque Neutre fait toujours ×1")
	for e in Elements.LISTE:                                  # Chaque élément a au moins une force et une faiblesse.
		verifier(not Elements.FORT_CONTRE[e].is_empty(), "%s n'est fort contre rien" % e)
		verifier(not Elements.faiblesses(e).is_empty(), "%s n'a aucune faiblesse" % e)
		verifier(Elements.PRIMORDIAL.has(e) and Elements.COULEUR.has(e) and ResourceLoader.exists(Elements.ICONE[e]), "%s : Primordial, couleur ou icône manquant" % e)
		for d in Elements.FORT_CONTRE[e]:                     # Jamais fort ET faible contre le même élément.
			verifier(not d in Elements.FAIBLE_CONTRE[e], "%s est à la fois fort et faible contre %s" % [e, d])
	egal(Elements.texte_efficacite(2.0), "Super efficace !", "Texte du ×2")


func test_degats_et_elements() -> void:
	var heros := Combattant.heros_de_test()
	var gobelin := Combattant.ennemi("gobelin")              # Sylve, défense 4.
	var loup := Combattant.ennemi("loup")                    # Ombre, défense 3.
	var epee: Attaque = heros.attaques[0]                    # Neutre, puissance 10.
	var flamme: Attaque = heros.attaques[1]                  # Flamme, puissance 9.
	var aube: Attaque = heros.attaques[2]                    # Lumière, puissance 9.
	# Dégâts = (puissance + force - défense / 2) × élément.
	egal(EcranCombat.calculer_degats(heros, gobelin, epee, TIRAGE_NORMAL)["degats"], 17, "Coup d'épée sur le gobelin : 10 + 9 - 2")
	var r := EcranCombat.calculer_degats(heros, gobelin, flamme, TIRAGE_NORMAL)
	egal(r["multiplicateur"], 2.0, "Lame ardente sur un gobelin (Sylve) : multiplicateur")
	egal(r["degats"], 32, "Lame ardente sur le gobelin : (9 + 9 - 2) × 2")
	egal(EcranCombat.calculer_degats(heros, loup, aube, TIRAGE_NORMAL)["degats"], 33, "Éclat d'aube sur le loup (Ombre) : (9 + 9 - 1,5) × 2")
	var faible := EcranCombat.calculer_degats(gobelin, heros, Attaque.creer("Test", Elements.SYLVE, 10, 100), TIRAGE_NORMAL)
	egal(faible["degats"], 11, "Une attaque ×1 sur le héros (Neutre) : 10 + 4 - 3")
	var contre_flamme := Combattant.heros_de_test()
	contre_flamme.element = Elements.FLAMME
	egal(EcranCombat.calculer_degats(gobelin, contre_flamme, Attaque.creer("Ronces", Elements.SYLVE, 10, 100), TIRAGE_NORMAL)["degats"], 6, "Sylve sur Flamme : 11 × 0,5")
	var critique := EcranCombat.calculer_degats(heros, gobelin, epee, {"precision": 1, "critique": 1, "variation": 1.0})
	verifier(critique["critique"], "Le tirage de critique n'a pas donné de critique")
	egal(critique["degats"], 26, "Critique : 17 × 1,5 (arrondi)")
	var rate := EcranCombat.calculer_degats(heros, gobelin, epee, {"precision": 100})
	verifier(rate["rate"] and rate["degats"] == 0, "Un tirage au-dessus de la précision doit rater")
	var minimum := EcranCombat.calculer_degats(gobelin, heros, Attaque.creer("Chatouille", Elements.NEUTRE, 0, 100), {"precision": 1, "critique": 100, "variation": 0.9})
	verifier(minimum["degats"] >= 1, "Un coup qui touche fait toujours au moins 1")


func test_defendre_divise_les_degats() -> void:
	var heros := Combattant.heros_de_test()
	var gobelin := Combattant.ennemi("gobelin")
	var lance: Attaque = gobelin.attaques[0]                  # Neutre, puissance 8.
	var normal: int = EcranCombat.calculer_degats(gobelin, heros, lance, TIRAGE_NORMAL)["degats"]
	heros.en_defense = true
	var garde: int = EcranCombat.calculer_degats(gobelin, heros, lance, TIRAGE_NORMAL)["degats"]
	egal(normal, 9, "Coup de lance sur le héros : 8 + 4 - 3")
	egal(garde, 5, "En défense : 9 ÷ 2 (arrondi)")
	# Dans un vrai tour : la défense reste jusqu'au tour suivant du héros, puis s'en va.
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("gobelin")]
	heros.en_defense = false
	var tours := [0]
	var defendre_puis_frapper := func(e, c):                  # 1er tour : se défend ; ensuite : frappe.
		tours[0] += 1
		if tours[0] == 1:
			return {"type": "defendre"}
		verifier(not c.en_defense, "La défense doit s'arrêter au début du tour suivant du héros")
		c.force = 999
		return _frapper(e, c)
	var ecran := _ecran(equipe, adversaires, defendre_puis_frapper)
	ecran.fiches[heros].maj_effets({}, true)
	await ecran.deroulement()
	verifier(tours[0] >= 2, "Le héros n'a pas rejoué après s'être défendu")


func test_ordre_des_tours_selon_la_vitesse() -> void:
	var heros := Combattant.heros_de_test()                   # Vitesse 8.
	var loup := Combattant.ennemi("loup")                     # Vitesse 11.
	var gobelin := Combattant.ennemi("gobelin")               # Vitesse 6.
	var chef := Combattant.ennemi("chef_gobelin")             # Vitesse 5.
	var ordre := EcranCombat.ordre_des_tours([heros, gobelin, chef, loup])
	egal(ordre, [loup, heros, gobelin, chef], "Le plus rapide doit jouer en premier")
	var egalite := Combattant.ennemi("gobelin")
	egalite.vitesse = heros.vitesse
	egal(EcranCombat.ordre_des_tours([egalite, heros])[0], heros, "À vitesse égale, l'allié joue d'abord")
	loup.pv = 0
	verifier(not loup in EcranCombat.ordre_des_tours([heros, loup, gobelin]), "Un combattant à terre ne doit pas jouer")
	egal(EcranCombat.chance_de_fuite([heros], [gobelin]), 70, "Fuite : 60 % + 5 % par point de vitesse d'avance")
	egal(EcranCombat.chance_de_fuite([heros], [Combattant.ennemi("loup")]), 45, "Fuite contre un plus rapide : moins de chances")


func test_victoire_xp_et_pieces() -> void:
	var heros := Combattant.heros_de_test()
	heros.force = 999                                         # Un coup = un ennemi à terre.
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("loup"), Combattant.ennemi("gobelin"), Combattant.ennemi("loup")]
	var ecran := _ecran(equipe, adversaires, _frapper)
	var fin: String = await ecran.deroulement()
	egal(fin, "victoire", "Tous les ennemis à terre : c'est une victoire")
	egal(ecran.xp_gagnee, 10 + 12 + 10, "XP gagnée = somme des XP des ennemis")
	egal(ecran.pieces_gagnees, 3 + 5 + 3, "Pièces gagnées = somme des pièces")
	var panneau := ecran.interface.get_node_or_null("Victoire")
	verifier(panneau != null, "Le panneau de victoire ne s'affiche pas")
	if panneau:
		verifier("32 XP" in panneau.find_child("Gains", true, false).text, "Le panneau n'affiche pas l'XP gagnée")
	for e in adversaires:                                     # La barre de chaque ennemi finit à 0.
		var f: BarreVie = ecran.fiches[e]
		for i in 120:
			f._process(1.0 / 60.0)
		egal(f.pv_affiche, 0.0, "La barre de %s doit finir à 0" % e.nom)


func test_defaite() -> void:
	var heros := Combattant.heros_de_test()
	heros.pv = 1
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("chef_gobelin")]
	var ecran := _ecran(equipe, adversaires, func(_e, _c): return {"type": "defendre"})
	var fin: String = await ecran.deroulement()
	egal(fin, "defaite", "Le héros à terre : c'est une défaite")
	verifier("réveillez" in ecran.texte_voile.text, "L'écran de défaite doit dire « Vous vous réveillez... »")


func test_fuite_et_potion() -> void:
	var heros := Combattant.heros_de_test()
	heros.pv = 20
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("gobelin")]
	var tours := [0]
	var potion_puis_fuite := func(_e, _c):
		tours[0] += 1
		if tours[0] == 1:
			return {"type": "objet"}                          # 1er tour : une potion.
		return {"type": "fuir", "reussite": true}             # 2e tour : la fuite (réussie).
	var ecran := _ecran(equipe, adversaires, potion_puis_fuite)
	var pv_avant := heros.pv
	var fin: String = await ecran.deroulement()
	egal(fin, "fuite", "La fuite réussie doit finir le combat")
	egal(ecran.potions, 2, "La potion doit être utilisée")
	verifier(heros.pv > pv_avant - 20, "La potion n'a pas soigné")
	# Fuite impossible (ex : un boss) : le combat continue.
	var heros2 := Combattant.heros_de_test()
	var equipe2: Array[Combattant] = [heros2]
	var adversaires2: Array[Combattant] = [Combattant.ennemi("gobelin")]
	var essais := [0]
	var fuir_puis_frapper := func(e, c):                      # 1er tour : essaie de fuir ; ensuite : frappe.
		essais[0] += 1
		if essais[0] == 1:
			return {"type": "fuir", "reussite": true}
		c.force = 999
		return _frapper(e, c)
	var ecran2 := _ecran(equipe2, adversaires2, fuir_puis_frapper, {"fuite_possible": false})
	egal(await ecran2.deroulement(), "victoire", "Quand la fuite est impossible, le combat doit continuer")


func test_poison() -> void:
	var heros := Combattant.heros_de_test()
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("gobelin")]
	var ecran := _ecran(equipe, adversaires, _frapper)
	heros.effets["poison"] = 2
	await ecran._effets_fin_de_tour(heros)
	egal(heros.pv, 80 - 8, "Le poison retire 1/10 de la vie à la fin du tour")
	egal(heros.effets.get("poison", 0), 1, "Le poison perd un tour")
	ecran._maj_fiche(heros)
	verifier(ecran.fiches[heros].ligne_effets.get_child_count() == 1, "L'icône du poison doit s'afficher sur la fiche")
	await ecran._effets_fin_de_tour(heros)
	verifier(not heros.effets.has("poison"), "Le poison doit s'arrêter après ses tours")


func test_barre_de_vie_glisse_jusqu_a_la_valeur() -> void:
	var c := Combattant.heros_de_test()                       # 80 PV.
	var f := BarreVie.new()
	lanceur.add_child(f)
	f.preparer(c, true)
	egal(f.etiquette_valeur.text, "PV 80 / 80", "La fiche du héros doit écrire ses PV")
	f.definir_pv(30)
	f._process(0.05)
	verifier(f.pv_affiche < 80.0 and f.pv_affiche > 30.0, "La barre doit descendre EN DOUCEUR (pas d'un coup) : %s" % f.pv_affiche)
	for i in 120:
		f._process(1.0 / 60.0)
	egal(f.pv_affiche, 30.0, "La barre doit finir exactement à la nouvelle valeur")
	egal(f.etiquette_valeur.text, "PV 30 / 80", "Le texte des PV doit finir à la bonne valeur")
	egal(BarreVie.couleur(0.9), Color(0.3, 0.85, 0.35), "Plus de la moitié : vert")
	egal(BarreVie.couleur(0.35), Color(0.95, 0.8, 0.2), "Entre 20 et 50 % : jaune")
	egal(BarreVie.couleur(0.1), Color(0.9, 0.25, 0.2), "Moins de 20 % : rouge")
	f.definir_pv(-50)
	for i in 120:
		f._process(1.0 / 60.0)
	egal(f.pv_affiche, 0.0, "La barre ne descend jamais sous 0")


func test_arene_et_retour_a_la_meme_place() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(26, 7), Vector2i.UP, HEROS)  # Devant le boss, dans l'arène.
	await arbre().process_frame
	var mannequins := monde.zone.get_children().filter(func(n): return n is Mannequin)
	egal(mannequins.size(), 3, "L'arène doit avoir 3 mannequins")
	var boss := monde.heros.cible_devant()
	verifier(boss is Mannequin, "Le héros ne voit pas le mannequin du boss devant lui")
	if boss is Mannequin:
		egal(boss.ennemis, ["chef_gobelin"], "Le mannequin du milieu doit lancer le boss")
		var element: String = Combattant.ennemi("chef_gobelin").element
		verifier(Elements.FLAMME in Elements.faiblesses(element), "Le boss doit être faible à la Flamme")
		verifier(monde.heros.interagir(), "E ne fait rien face au mannequin")
		egal(monde.dialogue.nom.text, "Chef gobelin (boss)", "Mauvais nom dans le dialogue")
	var groupe := mannequins.filter(func(m): return m.ennemis.size() == 3)
	egal(groupe.size(), 1, "Il faut un mannequin « groupe de 3 »")
	monde.dialogue.fermer()                                   # Fin de la présentation...
	verifier(monde.dialogue.ouverte and monde.dialogue.choix == ["Combattre", "Plus tard"], "Le mannequin doit demander « Combattre / Plus tard »")
	monde.dialogue._choisir(1)                                # ... « Plus tard » : rien ne se passe.
	verifier(not monde.dialogue.ouverte and not monde.en_scene, "« Plus tard » ne doit pas lancer de combat")
	# Un combat gagné : le héros revient EXACTEMENT à sa place, tourné pareil, et peut de nouveau bouger.
	var h := monde.heros
	var position_avant := h.position
	var gagner := func(e, c):                                 # Le héros devient très fort et frappe.
		c.force = 999
		return _frapper(e, c)
	var fin: String = await EcranCombat.lancer(monde, ["gobelin"], {"rapide": true, "choix_auto": gagner})
	await arbre().process_frame
	egal(fin, "victoire", "Le combat de test doit être gagné")
	egal(h.case, Vector2i(26, 7), "Le héros doit revenir sur la même case")
	egal(h.position, position_avant, "Le héros doit revenir à la même position")
	egal(h.regard, Vector2i.UP, "Le héros doit garder sa direction")
	verifier(not monde.en_scene and not h.bloque(), "Le héros doit pouvoir bouger après le combat")
	egal(h.camera.zoom, Vector2.ONE, "La caméra de la carte doit revenir au zoom normal")
	verifier(monde.get_children().filter(func(n): return n is EcranCombat and not n.is_queued_for_deletion()).is_empty(), "L'écran de combat doit disparaître")
	# Une fuite : pareil.
	fin = await EcranCombat.lancer(monde, ["loup"], {"rapide": true, "choix_auto": func(_e, _c): return {"type": "fuir", "reussite": true}})
	egal(fin, "fuite", "La fuite doit marcher depuis la carte")
	egal(h.case, Vector2i(26, 7), "Après une fuite, le héros doit être sur la même case")
	# Une défaite : réveil à l'entrée du bac à sable.
	var perdre := func(_e, c):                                # Le héros n'a plus qu'1 PV et se défend.
		c.pv = 1
		return {"type": "defendre"}
	fin = await EcranCombat.lancer(monde, ["chef_gobelin"], {"rapide": true, "retour_defaite": [BAC, Vector2i(2, 10), Vector2i.RIGHT], "choix_auto": perdre})
	egal(fin, "defaite", "Le combat perdu doit être une défaite")
	egal(monde.heros.case, Vector2i(2, 10), "Après une défaite, le héros se réveille à l'entrée du bac à sable")
	verifier(monde.dialogue.ouverte and "réveillez" in monde.dialogue.texte.text, "Le message de réveil doit s'afficher")
	verifier(not monde.en_scene, "Après la défaite, le héros doit pouvoir rebouger")
