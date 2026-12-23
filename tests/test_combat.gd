# test_combat.gd : le COMBAT tour par tour (jeu/combat/) et l'arène d'entraînement du bac à sable.
# On vérifie : les dégâts et les multiplicateurs des éléments (×2, ×0,5), l'ordre des tours selon la vitesse,
# la défense qui divise les dégâts, la victoire / la défaite / la fuite, la barre de vie qui glisse jusqu'à
# la bonne valeur, le poison, et le retour du héros à la même place sur la carte.
# Polissage : l'attaquant s'arrête DEVANT sa cible (sans la recouvrir), le vrai coup d'épée du héros créé,
# les cœurs (1 cœur = 20 PV) sur la fiche et sur la carte, la fiche qui tremble, « Le loup attaque ! ».

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const TIRAGE_NORMAL := {"precision": 1, "critique": 100, "variation": 1.0}   # Touche toujours, jamais critique, sans hasard.


# Un écran de combat en mode RAPIDE (sans attente), ajouté au jeu.
func _ecran(equipe: Array[Combattant], adversaires: Array[Combattant], auto: Callable, opts := {}) -> EcranCombat:
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
	e.rapide = true
	e.choix_auto = auto
	e.hasard_butin = opts.get("hasard", null)                 # Hasard fixé pour les pièces et le butin (si fourni).
	e.preparer(equipe, adversaires, opts, HEROS)
	lanceur.add_child(e)
	return e


# Choix automatique : le héros frappe le premier ennemi debout avec sa 1re attaque.
func _frapper(ecran: EcranCombat, c: Combattant) -> Dictionary:
	var cible = ecran.ennemis.filter(func(x): return x.est_vivant())[0]
	return {"type": "attaque", "attaque": c.attaques[0], "cible": cible}


func test_multiplicateurs_des_elements() -> void:
	egal(Elements.LISTE.size(), 7, "Il faut 7 éléments (un par Primordial)")
	egal(Elements.multiplicateur(Elements.FEU, Elements.PLANTE), 2.0, "Feu contre Plante doit faire ×2")
	egal(Elements.multiplicateur(Elements.PLANTE, Elements.FEU), 0.5, "Plante contre Feu doit faire ×0,5")
	egal(Elements.multiplicateur(Elements.EAU, Elements.FEU), 2.0, "Eau contre Feu doit faire ×2")
	egal(Elements.multiplicateur(Elements.LUMIERE, Elements.OMBRE), 2.0, "Lumière contre Ombre doit faire ×2")
	egal(Elements.multiplicateur(Elements.OMBRE, Elements.LUMIERE), 2.0, "Ombre contre Lumière doit faire ×2")
	egal(Elements.multiplicateur(Elements.FEU, Elements.FOUDRE), 1.0, "Feu contre Foudre doit faire ×1")
	egal(Elements.multiplicateur(Elements.NEUTRE, Elements.PLANTE), 1.0, "Une attaque Neutre fait toujours ×1")
	for e in Elements.LISTE:                                  # Chaque élément a au moins une force et une faiblesse.
		verifier(not Elements.FORT_CONTRE[e].is_empty(), "%s n'est fort contre rien" % e)
		verifier(not Elements.faiblesses(e).is_empty(), "%s n'a aucune faiblesse" % e)
		verifier(Elements.PRIMORDIAL.has(e) and Elements.COULEUR.has(e) and ResourceLoader.exists(Elements.ICONE[e]), "%s : Primordial, couleur ou icône manquant" % e)
		for d in Elements.FORT_CONTRE[e]:                     # Jamais fort ET faible contre le même élément.
			verifier(not d in Elements.FAIBLE_CONTRE[e], "%s est à la fois fort et faible contre %s" % [e, d])
	egal(Elements.texte_efficacite(2.0), "Super efficace !", "Texte du ×2")


func test_degats_et_elements() -> void:
	var heros := Combattant.heros_de_test()
	var gobelin := Combattant.ennemi("gobelin")              # Plante, défense 4, esprit 4, résistance 3.
	var loup := Combattant.ennemi("loup")                    # Ombre, défense 3, résistance 3.
	var epee: Attaque = heros.attaques[0]                    # Neutre, puissance 8.
	var flamme: Attaque = heros.attaques[1]                  # Feu, puissance 8.
	var aube: Attaque = heros.attaques[2]                    # Lumière, puissance 8.
	# Dégâts = (puissance + force ou esprit) × part reçue × élément. Part reçue = vie / (vie + 3 × défense), vie de référence 70 au niveau 4.
	egal(EcranCombat.calculer_degats(heros, gobelin, epee, TIRAGE_NORMAL)["degats"], 14, "Coup d'épée sur le gobelin : 16 × 70/82")   # Défense 4 : 16 × 70 / (70 + 12) = 13,7 → 14.
	var r := EcranCombat.calculer_degats(heros, gobelin, flamme, TIRAGE_NORMAL)
	egal(r["multiplicateur"], 2.0, "Lame ardente sur un gobelin (Plante) : multiplicateur")
	egal(r["degats"], 28, "Lame ardente sur le gobelin : 16 × 70/79 × 2")   # Feu ×2 sur Plante, résistance 3 : 28,4 → 28.
	egal(EcranCombat.calculer_degats(heros, loup, aube, TIRAGE_NORMAL)["degats"], 28, "Éclat d'aube sur le loup (Ombre) : 16 × 66,7/75,7 × 2")   # Lumière ×2 sur Ombre, résistance 3 : 28,2 → 28.
	var faible := EcranCombat.calculer_degats(gobelin, heros, Attaque.creer("Test", Elements.PLANTE, 10, 100), TIRAGE_NORMAL)
	egal(faible["degats"], 11, "Une attaque ×1 sur le héros (Neutre) : 14 × 73/97")   # Plante sur Neutre, résistance 8 : 10,6 → 11.
	var contre_flamme := Combattant.heros_de_test()
	contre_flamme.element = Elements.FEU
	egal(EcranCombat.calculer_degats(gobelin, contre_flamme, Attaque.creer("Ronces", Elements.PLANTE, 10, 100), TIRAGE_NORMAL)["degats"], 5, "Plante sur Feu : 10 × 0,5")   # Plante ×0,5 sur Feu : 10 × 0,5 = 5.
	var critique := EcranCombat.calculer_degats(heros, gobelin, epee, {"precision": 1, "critique": 1, "variation": 1.0})
	verifier(critique["critique"], "Le tirage de critique n'a pas donné de critique")
	egal(critique["degats"], 20, "Critique : 13,7 × 1,5")      # Coup critique ×1,5 : 13,66 × 1,5 = 20,5 → 20.
	var rate := EcranCombat.calculer_degats(heros, gobelin, epee, {"precision": 100})
	verifier(rate["rate"] and rate["degats"] == 0, "Un tirage au-dessus de la précision doit rater")
	var minimum := EcranCombat.calculer_degats(gobelin, heros, Attaque.creer("Chatouille", Elements.NEUTRE, 0, 100), {"precision": 1, "critique": 100, "variation": 0.9})
	verifier(minimum["degats"] >= 1, "Un coup qui touche fait toujours au moins 1")


# La défense réduit en pourcentage, par rapport à la vie : même un héros couvert d'objets épiques reçoit de vrais coups (17/12).
func test_defense_par_rapport_a_la_vie() -> void:
	egal(Progression.vie_reference(1), 60.0, "La vie de référence au niveau 1")
	egal(roundi(Progression.vie_reference(10)), 90, "La vie de référence au niveau 10")
	egal(Progression.part_recue(0, 1), 1.0, "Sans défense, on reçoit tout")
	egal(roundi(Progression.part_recue(5, 1) * 100), 80, "Défense 5 au niveau 1 : on reçoit 80 %")
	var heros := Combattant.heros_de_test()
	heros.niveau = 1
	heros.defense = 28                                        # Endurance 5, casque épique 9, armure épique 14.
	var lance: Attaque = Combattant.ennemi("gobelin").attaques[0]
	var degats: int = EcranCombat.calculer_degats(Combattant.ennemi("gobelin"), heros, lance, TIRAGE_NORMAL)["degats"]
	egal(degats, 6, "Coup de lance sur un héros en épique : 14 × 60/144 (l'ancienne règle donnait 1)")
	for defense in [10, 20, 40]:                              # Plus de défense = moins de dégâts, sans jamais tomber à 0.
		verifier(Progression.part_recue(defense * 2, 1) < Progression.part_recue(defense, 1), "Plus de défense doit mieux protéger")


func test_defendre_divise_les_degats() -> void:
	var heros := Combattant.heros_de_test()
	var gobelin := Combattant.ennemi("gobelin")
	var lance: Attaque = gobelin.attaques[0]                  # Neutre, puissance 7.
	var normal: int = EcranCombat.calculer_degats(gobelin, heros, lance, TIRAGE_NORMAL)["degats"]
	heros.en_defense = true
	var garde: int = EcranCombat.calculer_degats(gobelin, heros, lance, TIRAGE_NORMAL)["degats"]
	egal(normal, 11, "Coup de lance sur le héros : 14 × 73/97")  # Défense 8 : 10,6 → 11.
	egal(garde, 5, "En défense : 10,6 ÷ 2")                   # En garde, les dégâts sont divisés par 2 : 5,3 → 5.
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
	var loup := Combattant.ennemi("loup")                     # Vitesse 9.
	var gobelin := Combattant.ennemi("gobelin")               # Vitesse 6.
	var chef := Combattant.ennemi("chef_gobelin")             # Vitesse 5.
	var ordre := EcranCombat.ordre_des_tours([heros, gobelin, chef, loup])
	egal(ordre, [loup, heros, gobelin, chef], "Le plus rapide doit jouer en premier")
	var egalite := Combattant.ennemi("gobelin")
	egalite.vitesse = heros.vitesse
	egal(EcranCombat.ordre_des_tours([egalite, heros])[0], heros, "À vitesse égale, l'allié joue d'abord")
	loup.pv = 0
	verifier(not loup in EcranCombat.ordre_des_tours([heros, loup, gobelin]), "Un combattant à terre ne doit pas jouer")
	gobelin.vitesse = heros.vitesse + 20                      # Le chef de l'équipe passe devant les plus rapides...
	heros.chef = true
	egal(EcranCombat.ordre_des_tours([gobelin, heros], 1)[0], heros, "1er tour : le chef doit agir en premier")
	egal(EcranCombat.ordre_des_tours([gobelin, heros], 2)[0], gobelin, "Ensuite, l'Agilité décide")
	gobelin.vitesse = heros.vitesse - 2                       # (comme avant, pour la suite)
	heros.chef = false
	egal(EcranCombat.chance_de_fuite([heros], [gobelin]), 70, "Fuite : 60 % + 5 % par point de vitesse d'avance")
	egal(EcranCombat.chance_de_fuite([heros], [Combattant.ennemi("loup")]), 55, "Fuite contre un plus rapide : moins de chances")   # 60 + (8 - 9) × 5 = 55 %.


func test_victoire_xp_et_pieces() -> void:
	var heros := Combattant.heros_de_test()
	heros.force = 999                                         # Un coup = un ennemi à terre.
	heros.pv_max = 9999                                       # (Il peut rater un coup au hasard : il doit tenir jusqu'à la victoire.)
	heros.pv = 9999
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("loup"), Combattant.ennemi("gobelin"), Combattant.ennemi("loup")]
	var hasard := RandomNumberGenerator.new()                 # Générateur à graine fixe pour des pièces reproductibles.
	hasard.seed = 42                                          # Graine fixe donnée au combat.
	var temoin := RandomNumberGenerator.new()                 # Second générateur identique pour calculer l'attendu.
	temoin.seed = 42                                          # Même graine que le combat.
	var attendu_pieces := 0                                   # Somme attendue des pièces tirées dans l'ordre des chutes.
	for id in ["loup", "gobelin", "loup"]:                    # Chaque ennemi tire ses pièces puis son butin.
		attendu_pieces += DonneesMonstres.tirer_pieces(id, temoin)   # Pièces tirées avec la même graine.
		DonneesMonstres.tirer_butin(id, temoin)               # Avance le générateur comme _mettre_a_terre.
	var ecran := _ecran(equipe, adversaires, _frapper, {"hasard": hasard})   # Passe l'option hasard au combat.
	var fin: String = await ecran.deroulement()
	egal(fin, "victoire", "Tous les ennemis à terre : c'est une victoire")
	egal(ecran.xp_gagnee, 12 + 14 + 12, "XP gagnée = somme des XP des ennemis")   # Loup (12) + gobelin (14) + loup (12) = 38 XP.
	egal(ecran.pieces_gagnees, attendu_pieces, "Pièces gagnées = somme des pièces")   # Compare au tirage exact avec la même graine.
	var panneau := ecran.interface.get_node_or_null("Victoire")
	verifier(panneau != null, "Le panneau de victoire ne s'affiche pas")
	if panneau:
		verifier("38 XP" in panneau.find_child("Gains", true, false).text, "Le panneau n'affiche pas l'XP gagnée")   # Le panneau affiche bien 38 XP.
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
	egal(heros.pv, 60 - 6, "Le poison retire 1/10 de la vie à la fin du tour")
	egal(heros.effets.get("poison", 0), 1, "Le poison perd un tour")
	ecran._maj_fiche(heros)
	verifier(ecran.fiches[heros].ligne_effets.get_child_count() == 1, "L'icône du poison doit s'afficher sur la fiche")
	await ecran._effets_fin_de_tour(heros)
	verifier(not heros.effets.has("poison"), "Le poison doit s'arrêter après ses tours")


func test_barre_de_vie_glisse_jusqu_a_la_valeur() -> void:
	var c := Combattant.heros_de_test()                       # 60 PV (3 cœurs).
	var f := BarreVie.new()
	lanceur.add_child(f)
	f.preparer(c, true)
	egal(f.etiquette_valeur.text, "PV 60 / 60", "La fiche du héros doit écrire ses PV")
	f.definir_pv(30)
	f._process(0.05)
	verifier(f.pv_affiche < 60.0 and f.pv_affiche > 30.0, "La barre doit descendre EN DOUCEUR (pas d'un coup) : %s" % f.pv_affiche)
	for i in 120:
		f._process(1.0 / 60.0)
	egal(f.pv_affiche, 30.0, "La barre doit finir exactement à la nouvelle valeur")
	egal(f.etiquette_valeur.text, "PV 30 / 60", "Le texte des PV doit finir à la bonne valeur")
	egal(BarreVie.couleur(0.9), BarreVie.ROUGE_NORMAL, "Plus de la moitié : rouge normal")
	egal(BarreVie.couleur(0.35), BarreVie.ROUGE_NORMAL, "Entre 25 et 50 % : rouge normal")
	egal(BarreVie.couleur(0.1), BarreVie.ROUGE_DANGER, "Moins de 25 % : rouge sombre de danger")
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
		verifier(Elements.FEU in Elements.faiblesses(element), "Le boss doit être faible au Feu")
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


# ------------------------------------------------------------------ POLISSAGE DU COMBAT

# Vérifie qu'à l'instant du coup, l'attaquant est JUSTE DEVANT sa cible : les rectangles de leurs dessins
# se touchent presque (chevauchement de 4 pixels au plus, écart de 8 pixels au plus), et du bon côté.
func _verifier_devant(va: CombattantVisuel, vc: CombattantVisuel, quoi: String) -> void:
	var ra := va.rectangle()
	var rc := vc.rectangle()
	var chevauchement := minf(ra.end.x, rc.end.x) - maxf(ra.position.x, rc.position.x)   # > 0 : ils se recouvrent.
	verifier(chevauchement <= 4.0, "%s : l'attaquant recouvre sa cible de %.0f pixels (%s / %s)" % [quoi, chevauchement, ra, rc])
	verifier(chevauchement >= -8.0, "%s : l'attaquant s'arrête trop loin de sa cible (%.0f pixels)" % [quoi, -chevauchement])
	if va.donnees.est_allie:
		verifier(ra.get_center().x < rc.get_center().x, "%s : le héros doit être À GAUCHE de sa cible" % quoi)
	else:
		verifier(ra.get_center().x > rc.get_center().x, "%s : l'ennemi doit être À DROITE du héros" % quoi)


# Le calcul de la place d'attaque, pour chaque paire (sans attendre les animations) : héros normal et héros créé,
# contre le gobelin, le loup et le chef gobelin (plus grand), et chaque ennemi contre le héros.
func test_attaquant_s_arrete_devant_la_cible() -> void:
	for look in [null, ApparenceHeros.par_defaut()]:
		for id in ["gobelin", "loup", "chef_gobelin"]:
			var heros := Combattant.heros_de_test()
			var equipe: Array[Combattant] = [heros]
			var adversaires: Array[Combattant] = [Combattant.ennemi(id)]
			var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
			e.rapide = true
			e.preparer(equipe, adversaires, {}, HEROS, look)
			lanceur.add_child(e)
			var quel := "héros créé" if look else "héros"
			for paire in [[heros, adversaires[0]], [adversaires[0], heros]]:   # Le héros attaque, puis l'ennemi.
				var va: CombattantVisuel = e.visuels[paire[0]]
				var vc: CombattantVisuel = e.visuels[paire[1]]
				va.position = e.position_d_attaque(va, vc)    # Il arrive à sa place d'attaque...
				va.jouer("attaque", false)
				va.montrer_image(va.image_du_coup())   # ... et frappe.
				_verifier_devant(va, vc, "%s → %s" % [paire[0].nom if paire[0] != heros else quel, paire[1].nom if paire[1] != heros else quel])
				for c in e.fiches:                            # Aucune fiche ne cache l'attaquant ni sa cible.
					var fiche := Rect2(e.fiches[c].position, e.fiches[c].size)
					verifier(not fiche.intersects(va.rectangle().grow(-6)) and not fiche.intersects(vc.rectangle().grow(-6)), "La fiche de %s cache le combat (%s → %s)" % [c.nom, paire[0].nom, paire[1].nom])
				va.position = va.place
				va.jouer("attente", true)
			e.free()
	# Le chef gobelin est vraiment plus large qu'un gobelin : le héros s'arrête donc plus tôt devant lui.
	var places := []
	for id in ["gobelin", "chef_gobelin"]:
		var equipe: Array[Combattant] = [Combattant.heros_de_test()]
		var adversaires: Array[Combattant] = [Combattant.ennemi(id)]
		var e := _ecran(equipe, adversaires, _frapper)
		places.append(e.position_d_attaque(e.visuels[equipe[0]], e.visuels[adversaires[0]]).x)
		verifier(e.visuels[adversaires[0]].rectangle().size.x > 30.0, "%s : rectangle du dessin trop petit" % id)
		e.free()
	verifier(places[1] < places[0] - 3.0, "Devant le chef (plus large), le héros doit s'arrêter plus loin : %s" % [places])


# Le VRAI déroulement (avec les animations) : à l'instant où le coup porte, aucun ne recouvre l'autre.
func test_coup_reel_sans_se_recouvrir() -> void:
	for cas in [[null, "chef_gobelin", true], [null, "chef_gobelin", false], [ApparenceHeros.par_defaut(), "loup", true]]:
		var heros := Combattant.heros_de_test()
		var ennemi := Combattant.ennemi(cas[1])
		var equipe: Array[Combattant] = [heros]
		var adversaires: Array[Combattant] = [ennemi]
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.preparer(equipe, adversaires, {}, HEROS, cas[0])
		lanceur.add_child(e)
		var vus := []                                         # Ce qu'on a vu à l'instant du coup.
		e.coup_porte.connect(func(a, c):
			_verifier_devant(e.visuels[a], e.visuels[c], "Coup réel de %s sur %s" % [a.nom, c.nom])
			vus.append(e.visuels[a].anim))
		var attaquant: Combattant = heros if cas[2] else ennemi
		await e._attaquer(attaquant, attaquant.attaques[0], ennemi if cas[2] else heros)
		egal(vus, ["attaque"], "Le coup doit porter une fois, pendant l'animation d'attaque")
		if attaquant == heros:
			egal(e.visuels[heros].anim_corps, "walk" if cas[0] else "combat", "Après le coup, le héros doit être revenu en attente")
		egal(e.visuels[attaquant].position, e.visuels[attaquant].place, "L'attaquant doit revenir à sa place")
		e.free()


# Le héros CRÉÉ (Atelier du créateur, village d'essai F2) donne un vrai coup d'épée : les calques « slash » + l'épée, et il plie avec « hurt ».
func test_coup_d_epee_du_heros_cree() -> void:
	var look := ApparenceHeros.par_defaut()
	var heros := Combattant.heros_de_test()
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("gobelin")]
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
	e.rapide = true
	e.preparer(equipe, adversaires, {}, "", look)
	lanceur.add_child(e)
	var v: CombattantVisuel = e.visuels[heros]
	v.jouer("attaque", false)
	v.montrer_image(v.image_du_coup())
	egal(v.anim_corps, "slash", "Le héros créé doit jouer l'animation « slash » (pas la marche)")
	egal(v.corps.calques.size(), look.calques.size(), "Tous les calques du héros créé doivent avoir leur image « slash »")
	for calque in v.corps.calques:
		verifier(calque.texture.resource_path.ends_with("/slash.png"), "Calque sans coup d'épée : %s" % calque.texture.resource_path)
		egal(calque.frame_coords, Vector2i(v.image_du_coup(), 3), "Calque pas sur la bonne image : %s" % calque.texture.resource_path)
	verifier(v.epee_devant.visible and v.epee_derriere.visible, "L'épée doit se voir pendant le coup du héros créé")
	v.jouer("touche", false)
	egal(v.anim_corps, "hurt", "Touché, le héros créé doit plier (animation « hurt »)")
	verifier(v.corps.calques.size() >= look.calques.size() - 1, "Il manque des calques « hurt » (seul le visage peut manquer)")
	verifier(not v.epee_devant.visible, "L'épée ne doit pas se voir quand il est touché")
	v.jouer("attente", true)
	egal(v.anim_corps, "walk", "À l'attente, le héros créé est debout (image de marche)")


# La RÈGLE DES CŒURS : 1 cœur = 20 PV, 3 cœurs au départ, demi-cœurs arrondis au-dessus.
func test_regle_des_coeurs() -> void:
	EtatHeros.reinitialiser()
	egal(EtatHeros.pv_max(), 60, "3 cœurs au départ = 60 PV")
	egal(Combattant.heros_de_test().pv_max, 60, "Le héros de combat a 3 cœurs = 60 PV")
	egal(EtatHeros.demi_coeurs(60), 6, "60 PV = 6 demi-cœurs (3 cœurs pleins)")
	egal(EtatHeros.demi_coeurs(50), 5, "50 PV = 2 cœurs et demi")
	egal(EtatHeros.demi_coeurs(1), 1, "1 PV : on voit encore un demi-cœur")
	egal(EtatHeros.demi_coeurs(0), 0, "0 PV : aucun cœur")
	var b := BarreHeros.new()                                 # La barre de la carte (plus de rangée de cœurs, 08/12).
	lanceur.add_child(b)
	b.definir(60, 80)
	b.free()
	# La vie remonte doucement hors combat : 1 PV toutes les 3 secondes.
	EtatHeros.pv = 30
	EtatHeros.regenerer(9.5)
	egal(EtatHeros.pv, 33, "9,5 secondes de repos = 3 PV")
	EtatHeros.reinitialiser()


# Rouge partout (plus sombre sous 25 % pour le danger) ; la fiche tremble après un gros coup.
func test_fiche_avec_coeurs_et_tremblement() -> void:
	var heros := Combattant.heros_de_test()
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [Combattant.ennemi("chef_gobelin")]
	var e := _ecran(equipe, adversaires, _frapper)
	var f: BarreVie = e.fiches[heros]
	verifier(f.get("coeurs") == null, "Plus de cœurs sur la fiche du héros (la barre suffit)")
	egal(f.etiquette_valeur.text, "PV 60 / 60", "Le héros garde ses chiffres")
	verifier(not e.fiches[adversaires[0]].etiquette_valeur.visible, "Un ennemi n'a pas de chiffres (seulement sa barre)")
	egal(BarreVie.couleur(0.6), BarreVie.ROUGE_NORMAL, "Plus de la moitié : rouge normal")
	egal(BarreVie.couleur(0.4), BarreVie.ROUGE_NORMAL, "Entre 25 et 50 % : rouge normal")
	egal(BarreVie.couleur(0.22), BarreVie.ROUGE_DANGER, "Sous 25 % : rouge sombre de danger")
	var place := f.position
	e._encaisser(heros, {"rate": false, "degats": 25, "multiplicateur": 1.0, "critique": false}, Attaque.creer("Test", Elements.NEUTRE, 1, 100))
	verifier(f.tremble, "Un gros coup (25 PV sur 60) doit faire trembler la fiche")
	for i in 120:
		f._process(1.0 / 60.0)
	egal(f.etiquette_valeur.text, "PV 35 / 60", "Les chiffres suivent la barre")
	await arbre().create_timer(0.5).timeout
	egal(f.position, place, "Après avoir tremblé, la fiche revient à sa place")
	var f2: BarreVie = e.fiches[adversaires[0]]
	e._encaisser(adversaires[0], {"rate": false, "degats": 5, "multiplicateur": 1.0, "critique": false}, Attaque.creer("Test", Elements.NEUTRE, 1, 100))
	verifier(not f2.tremble, "Un petit coup (5 PV sur 75) ne fait pas trembler la fiche")


# Le tour d'un ennemi est annoncé (« Le loup attaque ! ») ; un coup raté écrit « Raté ! ».
func test_annonce_et_rate() -> void:
	egal(EcranCombat.nom_avec_article(Combattant.ennemi("loup")), "Le loup", "Nom avec article")
	egal(EcranCombat.nom_avec_article(Combattant.ennemi("chef_gobelin")), "Le chef gobelin", "Nom avec article (boss)")
	var heros := Combattant.heros_de_test()
	var loup := Combattant.ennemi("loup")
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [loup]
	var e := _ecran(equipe, adversaires, _frapper)
	await e._attaquer(loup, loup.attaques[0], heros)
	verifier("Le loup attaque !" in e.journal, "Le tour du loup doit être annoncé : « Le loup attaque ! » (%s)" % [e.journal])
	var annonce_loup: bool = e.bandeau.message.text.begins_with("Le loup : ") or e.bandeau.message.text == "Coup critique !"   # (un coup critique, au hasard, remplace la ligne)
	verifier(annonce_loup, "Le message de l'attaque du loup doit commencer par « Le loup : » (%s)" % e.bandeau.message.text)
	e._encaisser(heros, {"rate": true, "degats": 0, "multiplicateur": 1.0, "critique": false}, loup.attaques[0])
	var textes := e.interface.get_children().filter(func(n): return n is Label).map(func(n): return n.text)
	verifier("Raté !" in textes, "Un coup raté doit écrire « Raté ! » au-dessus de la cible")


# Sur la carte : « [E] Combattre » devant un mannequin, et le petit affichage (cœurs + pièces) en haut à gauche,
# caché pendant le combat, qui garde la vie perdue et les pièces gagnées.
func test_combattre_et_hud_sur_la_carte() -> void:
	EtatHeros.reinitialiser()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(26, 7), Vector2i.UP, HEROS)  # Devant le boss, dans l'arène.
	await arbre().process_frame
	var boss := monde.heros.cible_devant()
	egal(monde.heros.verbe_action(boss), "Combattre", "Devant un mannequin, l'action doit être « Combattre » (pas « Parler »)")
	var hud := monde.hud
	verifier(hud != null and hud.visible, "Le petit affichage (cœurs, pièces) doit se voir sur la carte")
	if hud == null:
		return
	verifier(hud.get_global_rect().position.x < 20 and hud.get_global_rect().position.y < 20, "Le petit affichage doit être en haut à gauche")
	egal(hud.vie.chiffres.text, "60 / 60", "Sur la carte : la barre de vie pleine au départ (décision du 08/12 : plus de cœurs)")
	egal(hud.vie.part(), 1.0, "La barre est pleine")
	egal(hud.texte_pieces.text, "0", "Sur la carte : 0 pièce au départ")
	verifier(monde.get_tree().get_nodes_in_group("monde").size() == 1 and monde.find_children("Hud", "", true, false).size() == 1, "Un seul petit affichage")
	var vu_pendant := [true]
	var gagner := func(e, c):                                 # Pendant le combat : l'affichage est caché.
		hud._process(0.0)
		vu_pendant[0] = hud.visible
		c.pv = 25                                             # (Le héros a perdu de la vie...)
		c.force = 999                                         # (... puis gagne d'un coup.)
		return _frapper(e, c)
	var hasard := RandomNumberGenerator.new()                 # Générateur à graine fixe pour les pièces du gobelin.
	hasard.seed = 42                                          # Graine fixe donnée au combat.
	var temoin := RandomNumberGenerator.new()                 # Second générateur identique pour calculer l'attendu.
	temoin.seed = 42                                          # Même graine que le combat.
	var pieces_gobelin := DonneesMonstres.tirer_pieces("gobelin", temoin)   # Pièces attendues pour un gobelin.
	var fin: String = await EcranCombat.lancer(monde, ["gobelin"], {"rapide": true, "choix_auto": gagner, "hasard": hasard})   # Lance le combat avec le hasard fixé.
	egal(fin, "victoire", "Le combat de test doit être gagné")
	verifier(not vu_pendant[0], "Le petit affichage doit être caché pendant le combat")
	hud._process(0.0)
	verifier(hud.visible, "Le petit affichage doit revenir après le combat")
	verifier(EtatHeros.pv <= 25, "Le héros garde la vie perdue en combat (%d)" % EtatHeros.pv)
	EtatHeros.pv = 25                                         # (Le gobelin a pu frapper avant de tomber : hasard. On fixe 25 PV...)
	hud._process(0.0)
	egal(hud.vie.chiffres.text, "25 / 60", "25 PV sur la carte : les chiffres suivent")   # (... pour vérifier l'affichage.)
	for i in 120:
		hud.vie._process(1.0 / 60.0)                          # (la barre glisse jusqu'à sa valeur)
	verifier(absf(hud.vie.part() - 25.0 / 60.0) < 0.01, "La barre a glissé jusqu'à 25 / 60")
	egal(hud.texte_pieces.text, str(pieces_gobelin), "Les pièces gagnées (%d pour un gobelin) s'affichent" % pieces_gobelin)   # Vérifie le nombre exact tiré avec la graine.
	EtatHeros.reinitialiser()


# Une touche appuyée (par sa touche physique) envoyée à l'écran de combat.
func _touche(ecran: EcranCombat, physique: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = physique
	ev.pressed = true
	ecran._input(ev)


# Bandeau du bas : les TYPES en losange à gauche (Z Sorts, D Arme, S Défense, Q Spéciale),
# E ouvre le type (ses attaques en liste au milieu), A revient, Tab = objets, Échap ×2 = fuir.
func test_menu_losange_et_liste() -> void:
	var heros := Combattant.heros_de_test()
	var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())
	var recu := []                                                       # Les actions envoyées par le menu.
	e.action_choisie.connect(func(a): recu.append(a))
	e._menu_principal(heros)
	egal(e.boutons.size(), 4, "Le losange a 4 cases")
	egal(e.boutons[e.choix].text, "Arme", "Le losange commence sur « Arme »")
	egal(e.boutons.map(func(b): return b.text), ["Sorts", "Arme", "Défense", "Spéciale"], "Les types : haut Sorts, droite Arme, bas Défense, gauche Spéciale")
	verifier(e.bandeau.detail.visible and e.bandeau.detail_titre.text == "Arme", "Le détail montre le type choisi")
	verifier(e.boutons[3].disabled, "Spéciale est grisée (aucune attaque spéciale pour l'instant)")
	verifier(e.boutons[1].position.x > e.boutons[3].position.x and e.boutons[0].position.y < e.boutons[2].position.y, "Les cases sont bien en losange")
	_touche(e, KEY_W)                                                    # Z (AZERTY) = haut : Sorts.
	egal(e.boutons[e.choix].text, "Sorts", "Z choisit la case du haut")
	verifier(recu.is_empty(), "Choisir une case ne lance rien (on ne lance pas en un appui)")
	_touche(e, KEY_E)                                                    # E : ouvre les Sorts.
	egal(e.type_ouvert, "Sorts", "E ouvre le type choisi")
	egal(e.boutons[0].text, "Lame ardente", "Les sorts s'affichent dans la liste")
	_touche(e, KEY_Q)                                                    # A (AZERTY) : retour aux types.
	egal(e.type_ouvert, "", "A revient aux types")
	_touche(e, KEY_D)                                                    # D = droite : Arme...
	_touche(e, KEY_E)                                                    # ... E : ses attaques...
	egal(e.boutons[0].text, "Coup d'épée", "Arme contient le coup d'épée")
	_touche(e, KEY_S)                                                    # #41 : dans la liste, S descend...
	egal(e.choix, 1, "S descend d'une ligne dans la liste des attaques")
	_touche(e, KEY_S)
	_touche(e, KEY_W)                                                    # ... et Z (AZERTY) remonte, d'une ligne à la fois.
	egal(e.choix, 1, "Z remonte d'une ligne dans la liste des attaques")
	_touche(e, KEY_D)                                                    # D ne choisit plus une attaque.
	egal(e.choix, 1, "D ne doit plus choisir une attaque dans la liste")
	_touche(e, KEY_W)
	egal(e.choix, 0, "Z revient sur la première attaque")
	egal(e.boutons[0].get_meta("lettre").text, "", "Une attaque n'a plus de touche écrite devant elle")
	verifier(e.boutons[1].disabled and e.boutons[1].text == "(vide)", "Les cases sans attaque sont vides et grisées")
	_touche(e, KEY_E)                                                    # ... E : attaque (un seul ennemi : pas de visée).
	egal(recu.size(), 1, "E sur une attaque la lance")
	if recu.size() == 1:
		egal(recu[0]["attaque"].nom, "Coup d'épée", "C'est bien le coup d'épée qui part")
	e._menu_principal(heros)
	_touche(e, KEY_ESCAPE)                                               # Échap une fois : on demande.
	egal(recu.size(), 1, "Un seul Échap ne fuit pas (confirmation)")
	verifier(e.bandeau.detail_titre.text == "Fuir ?", "Le détail demande « Fuir ? »")
	_touche(e, KEY_ESCAPE)                                               # Échap encore : on fuit.
	verifier(recu.size() == 2 and recu[1]["type"] == "fuir", "Deux Échap : fuir")
	e.actif = heros                                                      # Le bandeau des tours, en haut (choix du 08/12) :
	e.maj_ordre_des_tours()
	var noms: Array = e.bandeau_tours.get_children().map(func(n): return n.text)
	egal(noms, ["Tours :", heros.nom, "Loup"], "Le bandeau montre l'ordre des tours, à partir de celui qui joue")
	e.potions = 1
	e._menu_principal(heros)
	_touche(e, KEY_TAB)                                                  # Tab : les objets s'ouvrent, sans rien utiliser.
	verifier(recu.size() == 2 and e.type_ouvert == "Objets", "Tab ouvre les objets, sans boire la potion")
	_touche(e, KEY_E)                                                    # E : la potion choisie.
	verifier(recu.size() == 3 and recu[2]["type"] == "objet" and recu[2]["cible"] == heros, "E utilise la potion, pour le héros")
	e.free()


# Objets en combat, seul (#42, #44, #48) : Tab ouvre et referme, l'image de la potion, la vie gagnée ; sans potion, la liste s'ouvre quand même.
func test_objets_en_combat() -> void:
	var heros := Combattant.heros_de_test()
	heros.pv = heros.pv_max - 5                                          # Presque guéri : il ne peut gagner que 5 PV.
	var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())
	var recu := []
	e.action_choisie.connect(func(a): recu.append(a))
	e._menu_principal(heros)
	_touche(e, KEY_TAB)
	egal(e.boutons.map(func(b): return b.text), ["Potion de soin"], "Seul : la potion de soin, pas celle de relève")
	verifier(e.boutons[0].icon != null, "La potion a son image (#48)")
	var textes := _textes(e.bandeau.cases)
	verifier("+5" in textes and "%d / %d" % [heros.pv_max, heros.pv_max] in textes, "Le milieu montre la vie vraiment gagnée : %s" % [textes])
	verifier("PM" in textes, "Les PM restent visibles")
	verifier(not "Q D : changer" in textes, "Seul : personne d'autre à choisir")
	_touche(e, KEY_TAB)                                                  # #44 : Tab referme.
	egal(e.type_ouvert, "", "Tab referme les objets et revient au losange")
	egal(e.boutons.size(), 4, "Le losange est revenu")
	_touche(e, KEY_E)                                                    # Depuis la liste des attaques...
	_touche(e, KEY_TAB)
	_touche(e, KEY_Q)                                                    # ... A referme, et on retrouve la liste.
	egal(e.type_ouvert, "Arme", "A revient à la liste d'où l'on vient")
	e.potions = 0                                                        # Plus de potion :
	_touche(e, KEY_TAB)
	egal(e.type_ouvert, "Objets", "Sans potion, les objets s'ouvrent quand même (#42)")
	verifier(e.boutons[0].disabled, "La potion est grisée quand il n'y en a plus")
	_touche(e, KEY_E)
	verifier(recu.is_empty(), "E sur une potion grisée ne fait rien")
	e.free()


# Tous les textes affichés sous un nœud.
func _textes(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l): return l.text)


# Placement et décor (10/12) : toujours face à face (plus de placement façon Pokémon) ;
# le décor suit le lieu (forêt, marais, souterrain) ; chaque combattant reste dans l'écran.
func test_placement_et_decor_selon_la_situation() -> void:
	EcranCombat.essai_decor = ""
	EcranCombat.essai_placement = ""
	egal(EcranCombat.placement_auto(), "face_a_face", "Le placement normal n'est pas face à face")
	verifier(not EcranCombat.PLACEMENTS.has("pokemon"), "Le placement façon Pokémon existe encore")
	var duel := _ecran([Progression.combattant()] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable(), {})
	egal(duel.placement, "face_a_face", "En 1 contre 1, l'écran n'est pas face à face")
	var h_pieds: Vector2 = duel.places_allies()[0]               # Le héros et l'ennemi à la même hauteur : il le regarde en face.
	var l_pieds: Vector2 = EcranCombat.PLACEMENTS[duel.placement]["ennemis"][1][0]
	verifier(absf(h_pieds.y - l_pieds.y) < 8.0, "En 1 contre 1, le héros et l'ennemi ne sont pas face à face (%s / %s)" % [h_pieds, l_pieds])
	duel.queue_free()
	var zone := Zone.new()
	zone.meteo = "lisiere"
	egal(EcranCombat.decor_du_lieu(zone), "foret", "À la lisière, le combat n'est pas en forêt")
	zone.decor_combat = "crypte"                                 # La carte le dit elle-même : il passe avant la météo.
	egal(EcranCombat.decor_du_lieu(zone), "crypte", "Le décor donné par la carte n'est pas pris")
	zone.decor_combat = ""
	zone.meteo = "village"
	egal(EcranCombat.decor_du_lieu(zone), "prairie", "Au village, le combat n'est pas dans la prairie")
	zone.exterieur = false                                       # Dans une maison : des dalles, pas de l'herbe.
	egal(EcranCombat.decor_du_lieu(zone), "crypte", "Dans une maison, le combat n'est pas sur des dalles")
	zone.free()
	for p in EcranCombat.PLACEMENTS:                             # Tout le monde dans l'écran, jamais deux au même endroit.
		var pieds: Array = EcranCombat.PLACEMENTS[p]["allies"].duplicate()
		for n in [1, 2, 3]:
			pieds.append_array(EcranCombat.PLACEMENTS[p]["ennemis"][n])
			egal(EcranCombat.PLACEMENTS[p]["ennemis"][n].size(), n, "%s : pas %d places pour %d ennemis" % [p, n, n])
		for v in pieds:
			verifier(v.x > 40 and v.x < EcranCombat.LARGEUR - 40 and v.y > 120 and v.y < EcranCombat.HAUTEUR - 40, "%s : une place hors de l'écran %s" % [p, v])
	var chef: Array[Combattant] = [Combattant.ennemi("loup")]   # Un écran « boss » (lancer() le dit) : face à face.
	var e_chef := _ecran([Progression.combattant()] as Array[Combattant], chef, Callable(), {"boss": true})
	egal(e_chef.placement, "face_a_face", "Contre un chef, l'écran n'est pas face à face")
	e_chef.queue_free()
	var equipe: Array[Combattant] = [Progression.combattant()]   # Un vrai écran dans chaque décor : rien ne casse.
	for d in EcranCombat.DECORS:
		var adv: Array[Combattant] = [Combattant.ennemi("loup")]
		var e := _ecran(equipe, adv, Callable(), {"decor": d, "placement": "groupe"})
		egal(e.decor, d, "Le décor « %s » n'est pas pris" % d)
		egal(e.placement, "groupe", "Le placement imposé n'est pas pris")
		e.queue_free()


# Rapport de Yanis (point 13, 3e point à confirmer) : preuve qu'en combat le héros regarde déjà à droite
# vers l'ennemi (ligne 3 de la planche LPC), jamais vers le joueur (ligne 2), avec ou sans look du créateur.
func test_heros_regarde_l_ennemi_en_combat() -> void:
	for avec_look in [false, true]:                               # Teste le héros de base ET le look du créateur.
		var look: ApparenceHeros = ApparenceHeros.par_defaut() if avec_look else null
		var heros := Combattant.heros_de_test()
		var gobelin := Combattant.ennemi("gobelin")
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.rapide = true
		e.preparer([heros] as Array[Combattant], [gobelin] as Array[Combattant], {"decor": "prairie"}, "" if avec_look else HEROS, look)
		lanceur.add_child(e)
		var vh: CombattantVisuel = e.visuels[heros]
		var ve: CombattantVisuel = e.visuels[gobelin]
		verifier(vh.place.x < ve.place.x, "Le héros doit être à gauche et l'ennemi à droite")
		for anim in ["attente", "marche", "attaque"]:             # Sur toutes ces animations, ligne 3 = droite (vers l'ennemi).
			vh.jouer(anim, anim != "attaque")
			verifier(not vh.corps.calques.is_empty(), "Le héros doit avoir ses calques en « %s »" % anim)
			for calque in vh.corps.calques:
				egal(calque.frame_coords.y, 3, "En combat (%s, look=%s), le héros doit regarder à droite (ligne 3), pas vers le joueur (ligne 2)" % [anim, avec_look])
		e.free()


# Aperçu des attaques au survol/choix d'un type, et navigation à la souris dans le bandeau.
func test_bandeau_apercu_et_souris() -> void:
	var heros := Combattant.heros_de_test()                               # Héros de test avec épée et Lame ardente.
	var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())   # Écran 1 contre 1.
	var recu := []                                                        # Actions émises par le menu.
	e.action_choisie.connect(func(a): recu.append(a))                     # Enregistre chaque action choisie.
	e._menu_principal(heros)                                              # Ouvre le 1er menu (losange des types).
	_touche(e, KEY_W)                                                     # Z (AZERTY) : met le focus sur Sorts.
	egal(e.type_ouvert, "", "Choisir Sorts en aperçu n'ouvre pas le type")
	var attaques := e.bandeau.cases.get_children().filter(func(b): return b.get_meta("groupe") == "attaque")   # Cases d'attaque affichées en aperçu.
	var lame := attaques.filter(func(b): return b.text == "Lame ardente")   # Cherche la case « Lame ardente ».
	verifier(not lame.is_empty(), "L'aperçu de Sorts affiche « Lame ardente »")
	if not lame.is_empty():
		lame[0].pressed.emit()                                            # Clic sur la case d'attaque en aperçu.
	egal(e.type_ouvert, "Sorts", "Cliquer sur une attaque en aperçu ouvre son type")
	egal(recu.size(), 1, "Cliquer sur la case d'attaque lance l'attaque")
	if recu.size() == 1:
		egal(recu[0]["attaque"].nom, "Lame ardente", "C'est bien Lame ardente qui part")
	e._menu_attaques(heros, "Arme")                                       # Ouvre le menu Arme.
	var sorts := e.bandeau.cases.get_children().filter(func(b): return b.get_meta("groupe") == "type" and b.text == "Sorts")   # Case du type Sorts.
	verifier(not sorts.is_empty(), "La case du type Sorts est présente dans le bandeau")
	if not sorts.is_empty():
		sorts[0].pressed.emit()                                           # Clic sur le type Sorts depuis Arme.
	egal(e.type_ouvert, "Sorts", "Cliquer sur le type Sorts depuis Arme ouvre Sorts")
	e.free()


# La liste montre la même puissance contre tous les ennemis (elle ne dévoile pas une faiblesse) ; les dégâts prévus, eux, suivent la cible.
func test_puissance_fixe_dans_la_liste() -> void:
	var heros := Combattant.heros_de_test()                               # Son 2e sort, Éclat d'aube, est de Lumière.
	var loup := Combattant.ennemi("loup")                                 # Ombre : il craint la Lumière.
	var sanglier := Combattant.ennemi("sanglier")                         # Terre : il ne la craint pas.
	var textes := []                                                      # Ce qu'écrit la liste contre chacun.
	for adv in [loup, sanglier]:
		var e := _ecran([heros] as Array[Combattant], [adv] as Array[Combattant], Callable())
		textes.append(e.entrees_du_type(heros, "Sorts")[1]["puissance"])
		e.free()
	egal(textes[0], textes[1], "La puissance affichée ne change pas selon l'ennemi")
	var les_deux := _ecran([heros] as Array[Combattant], [loup, sanglier] as Array[Combattant], Callable())
	var aube: Attaque = heros.attaques[2]                                 # Éclat d'aube.
	verifier(les_deux.degats_prevus(heros, aube, loup) > les_deux.degats_prevus(heros, aube, sanglier), "Les dégâts prévus suivent la cible visée")
	les_deux.free()


# Contre un chef : « fuir » n'est pas proposé, et Échap le dit sans faire perdre le tour. Sinon, il est proposé.
func test_pas_de_fuite_contre_un_chef() -> void:
	for possible in [true, false]:
		var heros := Combattant.heros_de_test()
		var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("gorn")] as Array[Combattant], Callable(), {"fuite_possible": possible})
		var fuites := []
		e.action_choisie.connect(func(a): fuites.append(a["type"]))
		e._menu_principal(heros)
		egal(e.bandeau.touches.text.contains("fuir"), possible, "Aide du 1er menu (fuite possible : %s)" % possible)
		_touche(e, KEY_ESCAPE)
		_touche(e, KEY_ESCAPE)
		egal(fuites, ["fuir"] if possible else [], "Échap deux fois (fuite possible : %s)" % possible)
		e._menu_attaques(heros, "Sorts")
		egal(e.bandeau.touches.text.contains("fuir"), possible, "Aide de la liste (fuite possible : %s)" % possible)
		e.free()


# Flèches et lettres dans la liste des attaques : haut/bas défilent, S descend (#41), gauche et Q ne font rien, seul A revient aux types (#45).
func test_fleches_dans_la_liste() -> void:
	var heros := Combattant.heros_de_test()                               # Héros de test.
	var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())   # Écran 1 contre 1.
	e._menu_attaques(heros, "Sorts")                                      # Ouvre directement le type Sorts.
	egal(e.choix, 0, "La liste commence sur la case 0")
	_touche(e, KEY_DOWN)                                                  # Flèche bas : 0 -> 1.
	egal(e.choix, 1, "Flèche bas passe de la case 0 à 1")
	_touche(e, KEY_UP)                                                    # Flèche haut : 1 -> 0.
	egal(e.choix, 0, "Flèche haut revient à la case 0")
	_touche(e, KEY_UP)                                                    # Flèche haut depuis 0 : boucle à 3.
	egal(e.choix, 3, "Flèche haut encore va à la case 3")
	_touche(e, KEY_LEFT)                                                  # Flèche gauche, puis Q (la touche physique « A » des claviers QWERTY) : rien ne change.
	_touche(e, KEY_A)
	egal(e.type_ouvert, "Sorts", "Flèche gauche et Q restent dans la liste")
	egal(e.choix, 3, "Flèche gauche et Q ne changent pas le choix")
	_touche(e, KEY_Q)                                                     # A (touche physique « Q ») : retour aux types.
	egal(e.type_ouvert, "", "A revient aux types")
	e._menu_attaques(heros, "Sorts")                                      # Rouvre Sorts pour tester les lettres.
	_touche(e, KEY_S)                                                     # Lettre S : descend d'une ligne.
	egal(e.choix, 1, "La lettre S descend d'une ligne")
	e.free()


# Annuler la visée (A / KEY_Q) ramène dans le même type d'attaques que celui qui était ouvert.
func test_retour_de_la_visee() -> void:
	var heros := Combattant.heros_de_test()                               # Héros de test.
	var l1 := Combattant.ennemi("loup")                                   # Premier loup.
	var l2 := Combattant.ennemi("loup")                                   # Deuxième loup (déclenche la visée).
	var e := _ecran([heros] as Array[Combattant], [l1, l2] as Array[Combattant], Callable())   # Écran 1 contre 2.
	e._menu_attaques(heros, "Sorts")                                      # Ouvre le type Sorts.
	egal(e.boutons[0].text, "Lame ardente", "La 1re case de Sorts est Lame ardente")
	_touche(e, KEY_E)                                                     # Valide Lame ardente : ouvre la visée.
	verifier(e.visee, "Avec 2 loups, valider une attaque active la visée")
	var cible_courante: Combattant = e.cibles[e.cible]                    # La cible actuellement visée.
	verifier(e.fiches[cible_courante].choisie, "La fiche de la cible visée a choisie = true")
	_touche(e, KEY_Q)                                                     # A (AZERTY) : annule la visée.
	verifier(not e.visee, "A quitte la visée")
	egal(e.type_ouvert, "Sorts", "A depuis la visée revient dans le type Sorts")
	e.free()


# Tous les placements gardent les pieds des combattants au-dessus du bandeau du bas.
func test_pieds_au_dessus_du_bandeau() -> void:
	for nom_p in EcranCombat.PLACEMENTS:                                  # Parcourt chaque configuration de placement.
		var p: Dictionary = EcranCombat.PLACEMENTS[nom_p]                 # Données du placement.
		for pos in p["allies"]:                                           # Chaque position d'allié.
			verifier(pos.y < BandeauCombat.HAUT, "Allié %s au-dessus du bandeau (y=%.1f)" % [nom_p, pos.y])
		for nb in p["ennemis"]:                                           # Chaque effectif d'ennemis.
			for pos in p["ennemis"][nb]:                                  # Chaque position d'ennemi.
				verifier(pos.y < BandeauCombat.HAUT, "Ennemi %s (%d) au-dessus du bandeau (y=%.1f)" % [nom_p, nb, pos.y])
	var heros := Combattant.heros_de_test()                               # Héros de test pour mesurer le sprite.
	var e := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())   # Écran 1 contre 1.
	var vh: CombattantVisuel = e.visuels[heros]                           # Visuel du héros.
	vh.jouer("attente", true)                                             # Animation d'attente.
	var rect := vh.rectangle()                                            # Rectangle visible du corps.
	verifier(rect.end.y >= vh.place.y - 6.0 and rect.end.y <= vh.place.y + 4.0, "Le bas du rectangle (%.1f) est entre place.y - 6 et + 4 (%.1f)" % [rect.end.y, vh.place.y])
	e.free()


# La fenêtre de victoire : deux fiches (une montée de niveau), du butin, et tout tient dans 640x360 même en Très grand.
func test_fenetre_victoire_fiches_et_tres_grand() -> void:
	var ancienne := Reglages.taille_menus                                 # Mémorise la taille de texte d'origine.
	Reglages.changer_taille_menus("tres_grand")                           # Passe en « Très grand » pour vérifier l'encombrement.
	var progres := [
		{"qui": "", "niveau_avant": 2, "xp_avant": 42, "niveau": 3, "xp": 20},
		{"qui": "Lysa", "niveau_avant": 2, "xp_avant": 18, "niveau": 2, "xp": 46},
	]                                                                     # Deux fiches : le héros monte, Lysa non.
	var f := FenetreVictoire.creer(progres, 28, 14, {"potion_soin": 1, "pain": 1})   # Construit la fenêtre.
	lanceur.add_child(f)                                                  # L'ajoute à l'arbre pour calculer la mise en page.
	await lanceur.get_tree().process_frame                                # Laisse Godot calculer les tailles.
	f.reset_size()                                                        # Ajuste à sa taille minimale réelle.
	verifier(f.size.x <= EcranCombat.LARGEUR, "Largeur %.0f <= 640 en Très grand" % f.size.x)
	verifier(f.size.y <= EcranCombat.HAUTEUR, "Hauteur %.0f <= 360 en Très grand" % f.size.y)
	var gains: Label = f.find_child("Gains", true, false)                 # Le label des gains.
	verifier(gains != null and "28 XP" in gains.text, "Le label Gains affiche +28 XP")
	var barres := f.find_children("BarreXP", "", true, false)             # Les deux barres d'XP.
	egal(barres.size(), 2, "Une BarreXP par personnage")
	var textes := f.find_children("", "Label", true, false).map(func(l): return l.text)   # Tous les textes affichés.
	var tout := "\n".join(textes)                                         # Rassemblés pour vérifier leur présence.
	verifier("Niveau supérieur ! +3 points (touche C)" in tout, "Pastille du héros affichée")
	verifier("Nv 2 → 3" in tout, "Progression du héros affichée")
	verifier("+14 pièces" in tout, "Pièces affichées dans le butin")
	verifier("Quantité : x1" in tout, "Quantité d'objet affichée")
	verifier("E : continuer" in tout, "Indication de sortie affichée")
	f.free()                                                              # Nettoie la fenêtre.
	Reglages.changer_taille_menus(ancienne)                               # Restaure le réglage de texte.


# (1) Se cacher dans les hautes herbes fait perdre le poursuivant à 3 cases ou moins, sauf s'il est collé à 1 case.
func test_perdre_poursuivant_dans_les_herbes() -> void:
	Progression.reinitialiser()                                           # Remet la progression à zéro.
	Horloge.regler(12.0)                                                  # Il fait jour.
	var z := creer_zone()                                                 # Crée une carte de test.
	var hh := HautesHerbes.new()                                          # Ajoute une case de hautes herbes.
	hh.cases = {Vector2i(8, 5): true}                                     # La cachette est en (8, 5).
	z.add_child(hh)                                                       # Pose les hautes herbes sur la carte.
	var h := ajouter(z, Personnage.new(), Vector2i(8, 5))                 # Le héros se cache dans les herbes.
	h.add_to_group("heros")                                               # Reconnu comme héros.
	var m := MonstreCarte.new()                                           # Un monstre qui poursuit le héros.
	m.groupe = ["slime"]                                                  # Une gelée verte.
	m.auto = false                                                        # Pas de combat automatique pendant le test.
	ajouter(z, m, Vector2i(5, 5))                                         # Placé à 3 cases du héros.
	m.etat = "poursuivre"                                                 # Il est en train de poursuivre.
	m._regarder_le_heros(h)                                               # Il regarde le héros caché dans les herbes.
	egal(m.etat, "retour", "À 3 cases dans les hautes herbes, le poursuivant perd le héros")
	m.case = Vector2i(7, 5)                                               # Place le monstre juste collé au héros (1 case).
	m.etat = "poursuivre"                                                 # Il poursuit toujours.
	m._regarder_le_heros(h)                                               # Il regarde le héros tout près.
	egal(m.etat, "poursuivre", "Collé au héros (1 case), le poursuivant ne le perd pas")


# (2) Le gobelin guetteur ne réveille pas un allié étourdi ou en fuite.
func test_guetteur_ne_reveille_pas_etourdi_ou_fuite() -> void:
	Progression.reinitialiser()                                           # Remet la progression à zéro.
	Horloge.regler(12.0)                                                  # Il fait jour.
	var z := creer_zone()                                                 # Crée une carte de test.
	var h := ajouter(z, Personnage.new(), Vector2i(9, 5))                 # Le héros en vue du guetteur.
	h.add_to_group("heros")                                               # Reconnu comme héros.
	var guetteur := MonstreCarte.new()                                    # Un gobelin seul (guetteur).
	guetteur.groupe = ["gobelin"]                                         # Caractère guetteur.
	guetteur.regard = Vector2i.RIGHT                                      # Regarde vers le héros.
	guetteur.auto = false                                                 # Pas de combat automatique.
	ajouter(z, guetteur, Vector2i(5, 5))                                  # Placé en (5, 5).
	var etourdi := MonstreCarte.new()                                     # Un allié gobelin étourdi après une fuite.
	etourdi.groupe = ["gobelin"]                                          # Même sorte.
	etourdi.auto = false                                                  # Pas de combat automatique.
	ajouter(z, etourdi, Vector2i(6, 5))                                   # Tout près du guetteur.
	etourdi.etat = "etourdi"                                              # Il est étourdi.
	var fuyard := MonstreCarte.new()                                      # Un allié gobelin en fuite.
	fuyard.groupe = ["gobelin"]                                           # Même sorte.
	fuyard.auto = false                                                   # Pas de combat automatique.
	ajouter(z, fuyard, Vector2i(7, 5))                                    # Tout près du guetteur.
	fuyard.etat = "fuir"                                                  # Il est en fuite.
	guetteur._regarder_le_heros(h)                                        # Le guetteur voit le héros.
	egal(guetteur.etat, "poursuivre", "Sans allié actif, le guetteur attaque seul")
	egal(etourdi.etat, "etourdi", "L'allié étourdi n'est pas réveillé")
	egal(fuyard.etat, "fuir", "L'allié en fuite n'est pas réveillé")
	guetteur.etat = "prevenir"                                            # Cas où l'allié est devenu étourdi en chemin.
	guetteur.allie = etourdi                                              # Cible l'allié étourdi.
	guetteur._regarder_le_heros(h)                                        # Le guetteur arrive près de lui.
	egal(etourdi.etat, "etourdi", "Un guetteur en route ne réveille pas un allié devenu étourdi")
	egal(guetteur.etat, "poursuivre", "Le guetteur passe en poursuite")
	fuyard.alerter()                                                      # Appel direct sur un monstre en fuite.
	egal(fuyard.etat, "fuir", "alerter() ne réveille pas un monstre en fuite")


# (4) Le texte d'intro accorde l'article au genre du monstre.
func test_intro_accorde_article_genre() -> void:
	var heros := Combattant.heros_de_test()                               # Héros de test.
	var e_slime := _ecran([heros] as Array[Combattant], [Combattant.ennemi("slime")] as Array[Combattant], Callable())   # Gelée verte (féminin).
	egal(e_slime._intro_par_defaut(), "Une gelée verte apparaît !", "Intro féminine pour la gelée verte")
	e_slime.free()                                                        # Nettoie l'écran.
	var e_araignee := _ecran([heros] as Array[Combattant], [Combattant.ennemi("araignee")] as Array[Combattant], Callable())   # Araignée (féminin).
	egal(e_araignee._intro_par_defaut(), "Une araignée des bois apparaît !", "Intro féminine pour l'araignée")
	e_araignee.free()                                                     # Nettoie l'écran.
	var e_loup := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())   # Loup (masculin).
	egal(e_loup._intro_par_defaut(), "Un loup apparaît !", "Intro masculine pour le loup")
	e_loup.free()                                                         # Nettoie l'écran.


# (5) « Impossible de fuir ! » seulement contre un boss ; une fuite ratée au hasard dit « La fuite a échoué ! ».
func test_message_fuite_echouee_vs_boss() -> void:
	var heros := Combattant.heros_de_test()                               # Héros de test.
	var e_normal := _ecran([heros] as Array[Combattant], [Combattant.ennemi("loup")] as Array[Combattant], Callable())   # Combat normal.
	await e_normal._executer(heros, {"type": "fuir", "reussite": false})  # Tente de fuir et rate le tirage.
	verifier("La fuite a échoué !" in e_normal.journal, "Une fuite ratée au hasard affiche « La fuite a échoué ! »")
	verifier(not ("Impossible de fuir !" in e_normal.journal), "Une fuite ratée au hasard n'affiche pas « Impossible de fuir ! »")
	e_normal.free()                                                       # Nettoie l'écran.
	var e_boss := _ecran([heros] as Array[Combattant], [Combattant.ennemi("gorn")] as Array[Combattant], Callable(), {"fuite_possible": false})   # Boss.
	await e_boss._executer(heros, {"type": "fuir", "reussite": false})    # Tente de fuir contre un boss.
	verifier("Impossible de fuir !" in e_boss.journal, "Contre un boss, le message reste « Impossible de fuir ! »")
	e_boss.free()                                                         # Nettoie l'écran.


# (7) Comparer les heures de réapparition avec une marge flottante.
func test_reapparition_marge_flottante() -> void:
	Progression.reinitialiser()                                           # Remet la progression à zéro.
	Horloge.regler(12.0)                                                  # Il fait jour.
	var z := creer_zone()                                                 # Crée une carte de test.
	var m := MonstreCarte.new()                                           # Un monstre sur la carte.
	m.groupe = ["slime"]                                                  # Une gelée verte.
	ajouter(z, m, Vector2i(5, 5))                                         # Ajoute le monstre à la zone.
	Progression.monstres_vaincus[m.cle] = MonstreCarte.heure_absolue() - (MonstreCarte.HEURES_REAPPARITION - 0.00001)   # Simule 5,99999 h écoulées.
	verifier(not m.est_encore_vaincu(), "À 6 h à une erreur flottante près, le monstre réapparaît")
	Progression.monstres_vaincus[m.cle] = MonstreCarte.heure_absolue() - 5.0   # Simule 5 h écoulées.
	verifier(m.est_encore_vaincu(), "À 5 h écoulées, le monstre est encore vaincu")


# L'écran de combat s'adapte à 640x400 et 768x432 (bandeau, voile, fiches, clics, redimensionnement en cours de combat).
func test_ecran_combat_suit_taille_fenetre() -> void:
	var fenetre := lanceur.get_window()
	var taille_avant := fenetre.size
	var e := _ecran([Progression.combattant()] as Array[Combattant], [Combattant.ennemi("loup"), Combattant.ennemi("gobelin")] as Array[Combattant], Callable())
	lanceur.add_child(e)
	for cible_taille in [Vector2i(640, 400), Vector2i(768, 432)]:
		fenetre.size = cible_taille
		await lanceur.get_tree().process_frame
		await lanceur.get_tree().process_frame
		var vue := e.get_viewport().get_visible_rect().size
		egal(e.interface.size, vue, "Interface remplit tout l'écran (%s)" % vue)
		egal(e.voile.size, vue, "Voile remplit tout l'écran (%s)" % vue)
		egal(e.bandeau.size.x, vue.x, "Bandeau couvre toute la largeur (%s)" % vue)
		egal(e.bandeau.position.y, vue.y - e.bandeau.size.y, "Bandeau collé en bas (%s)" % vue)
		var f_ennemi: BarreVie = e.fiches[e.ennemis[0]]
		verifier(absf(f_ennemi.position.x + f_ennemi.size.x - (vue.x - EcranCombat.MARGE_FICHES)) <= 1.0, "Fiche ennemi collée à droite (%s)" % vue)
		e.cibles = e.ennemis.duplicate()
		egal(e._ennemi_sous(e.visuels[e.ennemis[0]].place), 0, "Clic juste sur l'ennemi en %s" % vue)
	fenetre.size = taille_avant
	await lanceur.get_tree().process_frame
	e.queue_free()


# La fenêtre de victoire reste à taille fixe (1, 2 et 3 combattants, montée, plusieurs objets) et la croix du combat ne se chevauche pas en tres_grand.
func test_fenetre_victoire_et_croix_tres_grand() -> void:
	var ancienne := Reglages.taille_menus
	Reglages.changer_taille_menus("tres_grand")
	for nb in [1, 2, 3]:
		var progres := [{"qui": "", "niveau_avant": 2, "xp_avant": 42, "niveau": 3, "xp": 20}]
		if nb >= 2:
			progres.append({"qui": "Lysa", "niveau_avant": 2, "xp_avant": 18, "niveau": 3, "xp": 10})
		if nb >= 3:
			progres.append({"qui": "Sept", "niveau_avant": 2, "xp_avant": 10, "niveau": 3, "xp": 5})
		var f := FenetreVictoire.creer(progres, 45, 25, {"potion_soin": 2, "pain": 3, "pomme": 1, "potion_mana": 1, "potion_releve": 1, "elixir": 1, "herbe_medicinale": 2}, {"pain": 1})
		lanceur.add_child(f)
		await lanceur.get_tree().process_frame
		f.reset_size()
		egal(f.size, Vector2(FenetreVictoire.LARGEUR_FENETRE, FenetreVictoire.HAUTEUR_FENETRE), "Victoire à taille fixe pour %d combattants en tres_grand" % nb)
		verifier(f.size.x <= EcranCombat.LARGEUR and f.size.y <= EcranCombat.HAUTEUR, "Victoire tient dans 640x360 pour %d combattants" % nb)
		f.free()
	var b := BandeauCombat.new()
	lanceur.add_child(b)
	var btns: Array[Button] = []
	for i in 4:
		btns.append(b.case_type(i, "Z", "Spéciale", EcranCombat.TYPES[i][1]))
	await lanceur.get_tree().process_frame
	for i in btns.size():
		for j in range(i + 1, btns.size()):
			var r1 := Rect2(btns[i].position, btns[i].size)
			var r2 := Rect2(btns[j].position, btns[j].size)
			verifier(not r1.intersects(r2), "Cases du losange %d et %d ne se chevauchent pas en tres_grand" % [i, j])
	b.free()
	Reglages.changer_taille_menus(ancienne)


