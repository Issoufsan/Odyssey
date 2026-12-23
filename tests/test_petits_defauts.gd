# test_petits_defauts.gd : un test par petit défaut corrigé (points a à k).

extends TestBase


# Attend quelques images pour laisser les nœuds s'installer et se mettre à jour.
func _attendre(n := 2) -> void:
	for _i in n:                                                     # Boucle sur le nombre d'images demandé.
		await arbre().process_frame


# Point a : le cadre Compagnons et la pilule d'aide se cachent quand une fenêtre est ouverte, puis reviennent.
func test_a_aide_et_compagnons_caches_fenetre_ouverte() -> void:
	var bac: Node = load("res://jeu/essai/bac_a_sable_compagnons.tscn").instantiate()   # Charge le bac Compagnons.
	lanceur.add_child(bac)
	var aide := AideEssai.montrer(lanceur, bac)                      # Installe la pilule d'aide.
	await _attendre(2)
	aide._process(0.016)
	bac.cadre_compagnon._process(0.016)
	verifier(aide.fond.visible, "La pilule d'aide est visible au départ")
	verifier(bac.cadre_compagnon.fond.visible, "Le cadre Compagnons est visible au départ")
	var f := FenetreBoutique.ouvrir_boutique(lanceur, "odile")       # Ouvre une fenêtre modale (boutique).
	await _attendre(2)
	aide._process(0.016)
	bac.cadre_compagnon._process(0.016)
	verifier(not aide.fond.visible, "La pilule d'aide se cache quand une fenêtre est ouverte")
	verifier(not bac.cadre_compagnon.fond.visible, "Le cadre Compagnons se cache quand une fenêtre est ouverte")
	f.fermer()                                                       # Ferme la fenêtre.
	await _attendre(2)
	aide._process(0.016)
	bac.cadre_compagnon._process(0.016)
	verifier(aide.fond.visible, "La pilule d'aide revient après fermeture")
	verifier(bac.cadre_compagnon.fond.visible, "Le cadre Compagnons revient après fermeture")
	aide.queue_free()                                                # Nettoie la pilule.
	bac.queue_free()                                                 # Nettoie le bac.


# Point b : la carte du monde n'affiche pas « Tu es ici » dans une zone d'essai.
func test_b_carte_sans_tu_es_ici_en_zone_essai() -> void:
	var ic_avant := Decouvertes.ici                                  # Sauve le lieu actuel.
	Decouvertes.ici = "valcreux"                                     # Simule un reste de lieu.
	var bac: Node = load("res://jeu/essai/bac_a_sable_faim.tscn").instantiate()   # Ouvre une zone d'essai.
	lanceur.add_child(bac)
	var carte := FenetreCarte.new()                                  # Ouvre la carte du monde.
	lanceur.add_child(carte)
	await _attendre(2)
	egal(carte._label_ici.modulate.a, 0.0, "Pas de « Tu es ici » dans une zone d'essai")
	carte.queue_free()                                               # Nettoie la carte.
	bac.queue_free()                                                 # Nettoie le bac.
	Decouvertes.ici = ic_avant                                       # Restaure le lieu.


# Point c : au bac Compagnons, les compagnons n'arrivent pas empilés sur la même case ou colonne que le héros.
func test_c_compagnons_non_empiles_au_depart() -> void:
	var bac: Node = load("res://jeu/essai/bac_a_sable_compagnons.tscn").instantiate()   # Charge le bac Compagnons.
	lanceur.add_child(bac)
	await _attendre(1)
	var c_heros: Vector2i = bac.DEPART                               # Case de départ du héros.
	var c_lysa := Vector2i((bac.lysa.position / Personnage.TAILLE_CASE).round())
	var c_sept := Vector2i((bac.sept.position / Personnage.TAILLE_CASE).round())
	var c_jin := Vector2i((bac.jin.position / Personnage.TAILLE_CASE).round())
	verifier(c_lysa != c_heros and c_lysa.x != c_heros.x, "Lysa n'est pas empilée sur le héros")
	verifier(c_sept != c_heros and c_sept != c_lysa, "Sept est décalé du héros et de Lysa")
	verifier(c_jin != c_heros and c_jin != c_lysa and c_jin != c_sept and c_jin.x != c_lysa.x, "Jin est décalé des autres")
	bac.queue_free()                                                 # Nettoie le bac.


# Point d : « Donner » avec un sac vide affiche « Ton sac est vide. ».
func test_d_donner_sac_vide_affiche_message() -> void:
	var sauvegarde_sac := Sac.contenu.vers_donnees()                 # Sauve le contenu du sac.
	for i in Sac.contenu.cases.size():                               # Vide toutes les cases du sac.
		Sac.contenu.vider(i)
	var f := FenetreInventaire.choisir_cadeau(lanceur, "Lysa", func(_id): pass)   # Ouvre « Donner ».
	await _attendre(2)
	verifier(f.bulle_contenu.visible, "Le panneau de droite s'affiche même si le sac est vide")
	egal(f.bulle_texte.text, "Ton sac est vide.", "Le message « Ton sac est vide. » s'affiche")
	f.fermer()                                                       # Ferme la fenêtre.
	Sac.contenu.depuis_donnees(sauvegarde_sac)                     # Restaure le sac.


# Point e : un animal endormi ne fait pas de bruit quand on s'approche.
func test_e_animal_endormi_silencieux() -> void:
	var h_avant := Horloge.heure                                     # Sauve l'heure.
	Horloge.regler(12.0)                                             # Il fait jour.
	var z := creer_zone()                                            # Zone de test.
	lanceur.add_child(z)
	var heros := Heros.new()                                         # Ajoute un héros près du chat.
	heros.position = Vector2(100, 100)
	z.add_child(heros)
	var chat := Animal.placer(z, "chat", Vector2i(4, 3), Rect2i(1, 1, 5, 5))   # Pose un chat à côté.
	chat.position = Vector2(110, 100)
	chat.etat = "dort"                                               # Le chat dort.
	Sons.derniers_effets.clear()                                     # Vide l'historique des effets.
	for _i in 200:                                                   # Simule 200 appels (avec 5 % de chance, un réveillé crierait).
		Sons._animaux_proches(z)
	verifier(not ("chat" in Sons.derniers_effets), "Un chat endormi ne miaule pas")
	z.queue_free()                                                   # Nettoie la zone.
	Horloge.regler(h_avant)                                          # Restaure l'heure.


# Point f : le son de déplacement dans les menus est adouci autour de -16 dB.
func test_f_son_deplacement_menu_doux() -> void:
	var db: float = Sons.EFFETS["menu_deplacer"][0]                  # Volume du son de déplacement.
	verifier(db <= -15.0 and db >= -18.0, "menu_deplacer est doux (autour de -16 dB)")


# Point g : la musique du menu s'éteint en fondu (durée > 0) quand on entre dans le jeu.
func test_g_musique_menu_fondu_entree_jeu() -> void:
	Sons.auto = false
	Sons.situation = ["menu", "jour"]                                # On était sur le menu.
	Sons.fichier_musique = Sons.musique_de("menu", "jour")           # La musique du menu jouait.
	var z := creer_zone()                                            # On entre dans une zone de jeu.
	var heros := Heros.new()
	heros.zone = z
	z.add_child(heros)
	Sons.actualiser()                                                # Déclenche la transition musicale.
	verifier(Sons.duree_fondu >= Sons.DUREE_FONDU_MENU, "Quitter le menu lance un fondu sortant doux")
	verifier(Sons.fondu < 1.0, "Le fondu ne coupe pas instantanément")
	Sons.jouer_musique("", 0.0)                                      # Coupe la musique de test.
	Sons.auto = true
	z.queue_free()


# Point h : le créateur de personnage a les sons de menu et une musique calme (même pendant une cinématique où Sons.auto est coupé).
func test_h_createur_sons_et_musique_calme() -> void:
	Sons.auto = false                                                # Simule la cinématique d'ouverture (Sons.auto coupé).
	Sons.jouer_musique("", 0.0)                                      # Part du silence.
	var c := CreateurPersonnage.new()                                # Crée l'écran du créateur.
	lanceur.add_child(c)
	await _attendre(1)
	egal(Sons.situation_actuelle()[0], "createur", "Sons détecte le créateur pour sa musique calme")
	verifier(Sons.TABLE_MUSIQUES.has("createur"), "La table des musiques a une entrée pour le créateur")
	egal(Sons.fichier_musique, Sons.musique_de("createur", "jour"), "La musique calme démarre dès l'ouverture même si Sons.auto est faux")
	Sons.derniers_effets.clear()
	c.changer("peau", 1)                                             # Changer une option joue un son.
	verifier("menu_deplacer" in Sons.derniers_effets, "Changer une option joue menu_deplacer")
	c.queue_free()                                                   # Ferme le créateur.
	await _attendre(2)
	egal(Sons.fichier_musique, "", "La musique du créateur s'éteint en fondu à la fermeture")
	verifier(Sons.duree_fondu > 0.0, "La fermeture lance un fondu sortant (pas une coupure sèche)")
	Sons.jouer_musique("", 0.0)                                      # Nettoie l'audio du test.
	Sons.auto = true


# Point i : changer le volume Effets ou Voix joue un court son d'essai.
func test_i_reglage_volume_joue_son_essai() -> void:
	var v_effets: float = Reglages.volumes["Effets"]                 # Sauve les volumes.
	var v_voix: float = Reglages.volumes["Voix"]
	var m: Node = load("res://jeu/interface/menu_depart.tscn").instantiate()
	m.mode = "pause"                                                 # Ouvre le menu sur les réglages.
	m.page = "son"
	lanceur.add_child(m)
	await _attendre(1)
	Sons.derniers_effets.clear()
	var blips_avant := Sons.blips_joues
	m.changer_reglage("volume:Effets", -1)                           # Baisse le volume Effets.
	verifier("menu_valider" in Sons.derniers_effets, "Changer Effets joue un court son d'essai")
	m.changer_reglage("volume:Voix", -1)                             # Baisse le volume Voix.
	verifier(Sons.blips_joues > blips_avant, "Changer Voix joue un blip d'essai")
	Reglages.changer_volume("Effets", v_effets)                      # Restaure les volumes.
	Reglages.changer_volume("Voix", v_voix)
	m.fermer()
	arbre().paused = false                                           # S'assure que le jeu n'est plus en pause.


# Point j : la boutique joue un son léger à l'ouverture et à la fermeture.
func test_j_boutique_son_ouverture_fermeture() -> void:
	Sons.derniers_effets.clear()
	var f := FenetreBoutique.ouvrir_boutique(lanceur, "odile")       # Ouvre la boutique.
	await _attendre(1)
	verifier("sac_ouvrir" in Sons.derniers_effets, "La boutique joue un son à l'ouverture")
	Sons.derniers_effets.clear()
	f.fermer()                                                       # Ferme la boutique.
	verifier("sac_fermer" in Sons.derniers_effets, "La boutique joue un son à la fermeture")


# Point k : Entrée valide aussi dans le créateur de personnage (exactement comme E, sur chaque ligne, sans double validation).
func test_k_createur_entree_valide_comme_e() -> void:
	var c := CreateurPersonnage.new()                                # Ouvre le créateur.
	lanceur.add_child(c)
	await _attendre(1)
	c.ligne = 0                                                      # Ligne 0 (onglets) : Entrée passe à l'onglet suivant (comme E).
	var ev_entree := InputEventKey.new()
	ev_entree.keycode = KEY_ENTER
	ev_entree.pressed = true
	c._unhandled_input(ev_entree)
	egal(c.onglet, 1, "Entrée sur les onglets passe à l'onglet suivant sans double validation")
	c.ligne = 1                                                      # Ligne 1 (catégorie) : Entrée avance d'un choix (comme E).
	var id_cat: String = c.lignes_categories[0]["id"]
	var avant: int = c.look.choix[id_cat]
	c._unhandled_input(ev_entree)
	verifier(c.look.choix[id_cat] != avant, "Entrée sur une catégorie change l'option comme E")
	var fini_recu := [0]
	c.fini.connect(func(_look): fini_recu[0] += 1)                   # Compte les validations finales.
	c.ligne = c._nombre_lignes() + 1                                 # Place le curseur sur les boutons du bas.
	c.bouton_bas = CreateurPersonnage.BOUTON_COMMENCER               # Sélectionne « Commencer ».
	c._unhandled_input(ev_entree)
	egal(fini_recu[0], 1, "Entrée valide le bouton Commencer exactement une fois comme E")
	if is_instance_valid(c):                                         # Nettoie si encore présent.
		c.queue_free()
