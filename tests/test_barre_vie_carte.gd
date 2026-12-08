# test_barre_vie_carte.gd : vérifie la petite barre de vie sur la carte (BarreVieCarte),
# sur Lysa (Compagnon) et sur les monstres (MonstreCarte), ainsi que la conservation des PV après combat.

extends TestBase

const BAC_COMPAGNONS := "res://jeu/essai/bac_a_sable_compagnons.tscn"   # Bac à sable des compagnons.
const BAC_COMBAT := "res://jeu/essai/bac_a_sable_combat.tscn"           # Bac à sable du combat.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"  # Apparence du héros de test.


# 1. Règles de base de BarreVieCarte : cachée à PV max, bonne largeur, bonnes couleurs (rouge <= 25 %), sans chiffres.
func test_barre_cachee_et_largeur_selon_pv() -> void:
	var barre := BarreVieCarte.new()                                    # Crée la petite barre de vie sur la carte.
	lanceur.add_child(barre)                                            # Ajoute à l'arbre pour exécuter _ready().
	egal(BarreVieCarte.LARGEUR, 20.0, "La largeur de la barre doit être de 20 pixels")
	egal(BarreVieCarte.HAUTEUR, 3.0, "La hauteur de la barre doit être de 3 pixels")
	egal(barre.get_child_count(), 0, "La barre ne doit contenir aucun texte ni chiffre")
	barre.definir(20, 20)                                               # Pleine forme : 20 / 20 PV.
	verifier(not barre.visible, "À PV max, la barre doit être cachée")
	barre.definir(15, 20)                                               # 75 % PV : blessé, au-dessus de la moitié.
	verifier(barre.visible, "Blessé (15 / 20), la barre doit être visible")
	egal(barre.largeur_remplie(), 15.0, "À 75 %, la largeur remplie doit être 15 px sur 20")
	egal(barre.couleur_actuelle(), Color(0.3, 0.85, 0.35), "Au-dessus de 50 %, la barre est verte")
	barre.definir(10, 20)                                               # 50 % PV : jaune.
	verifier(barre.visible, "Blessé (10 / 20), la barre doit être visible")
	egal(barre.largeur_remplie(), 10.0, "À 50 %, la largeur remplie doit être 10 px sur 20")
	egal(barre.couleur_actuelle(), Color(0.95, 0.8, 0.2), "À 50 %, la barre est jaune")
	barre.definir(4, 20)                                                # 20 % PV (sous 25 %) : rouge.
	verifier(barre.visible, "Blessé gravement (4 / 20), la barre doit être visible")
	egal(barre.largeur_remplie(), 4.0, "À 20 %, la largeur remplie doit être 4 px sur 20")
	egal(barre.couleur_actuelle(), Color(0.9, 0.25, 0.2), "Sous 25 %, la barre est rouge")
	barre.definir(5, 20)                                                # Pile 25 % PV : rouge aussi (règle de BarreVie).
	egal(barre.couleur_actuelle(), Color(0.9, 0.25, 0.2), "À 25 % ou moins, la barre est rouge")
	barre.definir(20, 20)                                               # Soigné au maximum :
	verifier(not barre.visible, "Une fois soignée à PV max, la barre doit se cacher")
	barre.free()                                                        # Nettoie le nœud de test.


# 2. Lysa dans le bac à sable compagnons : cachée au départ, visible au-dessus de sa tête quand blessée, touche 3 et R.
func test_barre_sur_lysa_bac_compagnons() -> void:
	Amitie.reinitialiser()                                              # Remet l'amitié à neuf.
	Emotes.reinitialiser()                                              # Remet les quêtes et marqueurs à neuf.
	var monde := Monde.new()                                            # Crée un monde de test.
	lanceur.add_child(monde)                                            # Ajoute le monde à l'arbre.
	monde.demarrer(BAC_COMPAGNONS, Vector2i(2, 11), Vector2i.UP, HEROS) # Démarre dans le bac à sable compagnons.
	await arbre().process_frame                                         # Laisse _ready() s'exécuter.
	var lysa := monde.zone.get("lysa") as Compagnon                     # Récupère Lysa dans le bac à sable.
	verifier(lysa != null and lysa.barre_vie != null, "Lysa doit avoir une barre de vie sur la carte")
	if lysa == null or lysa.barre_vie == null:                          # Garde de sécurité pour la suite du test.
		monde.free()
		return
	egal(lysa.pv, lysa.pv_max, "Lysa commence en pleine forme")
	verifier(not lysa.barre_vie.visible, "À PV max, la barre de Lysa est cachée")
	verifier(lysa.barre_vie.position.y < -20.0, "La barre de Lysa doit être placée au-dessus de sa tête")
	lysa.definir_pv(lysa.pv_max / 2)                                    # Blesse Lysa à 50 % de ses PV.
	verifier(lysa.barre_vie.visible, "Quand Lysa est blessée (50 %), sa barre est visible")
	egal(lysa.barre_vie.largeur_remplie(), 10.0, "À 50 % PV, la barre de Lysa fait 10 px")
	lysa.definir_pv(maxi(1, roundi(lysa.pv_max * 0.2)))                 # Blesse Lysa sous 25 % (20 %).
	verifier(lysa.barre_vie.visible, "Sous 25 %, la barre de Lysa reste visible")
	egal(lysa.barre_vie.largeur_remplie(), 4.0, "À 20 % PV, la barre de Lysa fait 4 px")
	egal(lysa.barre_vie.couleur_actuelle(), Color(0.9, 0.25, 0.2), "Sous 25 %, la barre de Lysa est rouge")
	lysa.soigner(lysa.pv_max)                                           # Soigne Lysa complètement.
	verifier(not lysa.barre_vie.visible, "Soignée à PV max, la barre de Lysa se cache de nouveau")
	var touche_3 := InputEventKey.new()                                 # Simule la touche 3 du bac à sable.
	touche_3.keycode = KEY_3
	touche_3.pressed = true
	monde.zone._unhandled_input(touche_3)                               # Passe de pleine forme à 70 % PV.
	verifier(lysa.pv < lysa.pv_max and lysa.barre_vie.visible, "La touche 3 blesse Lysa et montre sa barre")
	var touche_r := InputEventKey.new()                                 # Simule la touche R (réinitialiser).
	touche_r.keycode = KEY_R
	touche_r.pressed = true
	monde.zone._unhandled_input(touche_r)                               # Remet Lysa en pleine forme.
	egal(lysa.pv, lysa.pv_max, "La touche R remet les PV de Lysa au maximum")
	verifier(not lysa.barre_vie.visible, "La touche R cache de nouveau la barre de Lysa")
	monde.free()                                                        # Nettoie le monde de test.
	Amitie.reinitialiser()
	Emotes.reinitialiser()


# 3. Monstres sur la carte : cachée au départ, garde les PV de la fin du combat (fuite), rouge sous 25 %, cachée au retour.
func test_barre_sur_monstre_et_conservation_apres_combat() -> void:
	Progression.reinitialiser()                                         # Remet progression et monstres vaincus à zéro.
	EtatHeros.reinitialiser()                                           # Remet les PV du héros à neuf.
	var monde := Monde.new()                                            # Crée un monde de test.
	lanceur.add_child(monde)                                            # Ajoute le monde à l'arbre.
	monde.demarrer(BAC_COMBAT, Vector2i(1, 11), Vector2i.RIGHT, HEROS)  # Démarre dans le bac à sable combat.
	await arbre().process_frame                                         # Laisse les monstres s'initialiser.
	var slime := monde.zone.get_node_or_null("Slime") as MonstreCarte   # Récupère le Slime du bac à sable.
	verifier(slime != null and slime.barre_vie != null, "Le Slime doit avoir une barre de vie sur la carte")
	if slime == null or slime.barre_vie == null:                        # Garde de sécurité.
		monde.free()
		return
	egal(slime.pv, 20, "Le Slime commence avec 20 PV")
	egal(slime.pv_max, 20, "Le Slime a 20 PV max")
	verifier(not slime.barre_vie.visible, "À PV max, la barre du Slime est cachée")
	verifier(slime.barre_vie.position.y < slime.image.position.y, "La barre est au-dessus du Slime")
	# Combat réel puis fuite : le héros frappe une fois puis fuit au tour 2.
	var tours := [0]                                                    # Compteur de tours pour le choix auto.
	var frapper_puis_fuir := func(ecran: EcranCombat, c: Combattant) -> Dictionary:
		tours[0] += 1                                                   # Un tour de plus.
		if tours[0] == 1:                                               # 1er tour : frappe le slime sans le tuer.
			var cible: Combattant = ecran.ennemis[0]                    # Le slime adverse.
			return {"type": "attaque", "attaque": Attaque.creer("Coup précis", Elements.NEUTRE, 5, 100), "cible": cible}
		return {"type": "fuir", "reussite": true}                       # 2e tour : fuit avec les dégâts infligés.
	var opts := {"avantage": "avantage", "rapide": true, "choix_auto": frapper_puis_fuir, "pv_ennemis": slime.pv_groupe.duplicate()}
	var fin: String = await EcranCombat.lancer(monde, slime.groupe.duplicate(), opts)   # Lance le combat.
	egal(fin, "fuite", "Le combat de test se termine par une fuite")
	slime.apres_combat(fin, opts.get("pv_fin_ennemis", []))             # Transmet les PV restants au monstre de la carte.
	verifier(slime.pv < slime.pv_max and slime.pv > 0, "Après la fuite, le Slime garde ses PV blessés (%d / %d)" % [slime.pv, slime.pv_max])
	verifier(slime.barre_vie.visible, "Le Slime blessé après la fuite affiche sa barre sur la carte")
	var largeur_attendue := maxf(1.0, BarreVieCarte.LARGEUR * (float(slime.pv) / float(slime.pv_max)))
	verifier(is_equal_approx(slime.barre_vie.largeur_remplie(), largeur_attendue), "La largeur de la barre suit exactement les PV restants")
	# Vérifie le passage sous 25 % (rouge) et la réapparition à PV max.
	slime.definir_pv(4)                                                 # 4 / 20 = 20 % (< 25 %).
	egal(slime.barre_vie.largeur_remplie(), 4.0, "À 4 / 20 PV, la barre du Slime fait 4 px")
	egal(slime.barre_vie.couleur_actuelle(), Color(0.9, 0.25, 0.2), "Sous 25 %, la barre du Slime est rouge")
	slime.apres_combat("victoire")                                      # Vaincu : caché.
	Progression.monstres_vaincus.erase(slime.cle)                       # Simule les 6 h passées...
	slime._revenir()                                                    # ... pour le faire réapparaître.
	egal(slime.pv, slime.pv_max, "Un monstre qui réapparaît retrouve ses PV max")
	verifier(not slime.barre_vie.visible, "À sa réapparition, la barre du monstre est cachée")
	monde.free()                                                        # Nettoie le monde de test.
	Progression.reinitialiser()
	EtatHeros.reinitialiser()
