# test_invites_menus.gd : vérifie l'affichage et les règles des compagnons invités dans les menus (Héros, Système, Victoire).
extends TestBase

const CARTE := "res://jeu/essai/bac_a_sable_compagnons.tscn"     # Le bac à sable où Jin commence invité.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const B := FenetreInventaire.BAS                                 # Le sac.
const E := FenetreInventaire.EQUIP                               # Les emplacements d'équipement.
const REFUS_JIN := "Jin est un invité : il garde ses affaires."   # Message de refus attendu.

var _sac_avant := {}                                             # Sauvegarde du sac avant chaque test.
var _prog_avant := {}                                            # Sauvegarde de la progression avant chaque test.
var _invites_avant := {}                                         # Sauvegarde des invités avant chaque test.
var _etats_avant := {}                                           # Sauvegarde des états de l'équipe.
var _chef_avant := ""                                            # Sauvegarde du chef de l'équipe.
var _monde: Monde = null                                         # Le monde de test courant, nettoyé à la fin.


# Sauve Equipe, Progression et Sac avant un test.
func _sauver() -> void:
	_sac_avant = Sac.vers_donnees()                              # Copie le sac.
	_prog_avant = Progression.vers_donnees()                     # Copie la progression.
	_invites_avant = Equipe.invites.duplicate(true)              # Copie les invités.
	_etats_avant = Equipe.etats.duplicate(true)                  # Copie les états de l'équipe.
	_chef_avant = Equipe.chef                                    # Retient le chef.


# Remet Equipe, Progression et Sac comme avant à la fin d'un test.
func _restaurer(fenetre: Node = null) -> void:
	if fenetre and is_instance_valid(fenetre):                   # Ferme la fenêtre si elle est encore ouverte.
		if fenetre.has_method("fermer"):
			fenetre.fermer()
		else:
			fenetre.queue_free()
	if _monde and is_instance_valid(_monde):                       # Retire le monde de test pour ne pas polluer le suivant.
		_monde.queue_free()
		_monde = null
	arbre().paused = false                                       # Enlève la pause éventuelle.
	Sac.depuis_donnees(_sac_avant)                               # Remet le sac.
	Progression.depuis_donnees(_prog_avant)                      # Remet la progression.
	Equipe.invites = _invites_avant.duplicate(true)              # Remet les invités.
	Equipe.etats = _etats_avant.duplicate(true)                  # Remet les états.
	Equipe.chef = _chef_avant                                    # Remet le chef.


# Attend quelques images.
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Lance le bac à sable (Lysa permanente + Jin invité) avec ces objets dans le sac.
func _ouvrir_bac(objets: Array, sans_lysa := false) -> Array:
	_sauver()                                                    # Sauve l'état avant le test.
	Sac.reinitialiser()                                          # Vide le sac pour le test.
	Equipe.reinitialiser()                                       # Équipe propre avant de démarrer le bac à sable.
	for id in objets:                                            # Ajoute les objets demandés.
		Sac.ajouter(id)
	var monde := Monde.new()                                     # Crée le monde.
	_monde = monde
	lanceur.add_child(monde)
	monde.demarrer(CARTE, Vector2i(5, 11), Vector2i.LEFT, HEROS) # Démarre au bac à sable.
	await _images(4)
	var a_retirer := ["Sept", "Lysa"] if sans_lysa else ["Sept"]   # Retire Sept (place 3) et éventuellement Lysa.
	for nom_c in a_retirer:
		var c := monde.zone.get_node_or_null(nom_c)
		if c:
			monde.zone.remove_child(c)
			c.queue_free()
		Equipe.etats.erase(nom_c)                                # Pas de compagnon absent parasite.
	return [monde]


# 1. Bord turquoise pour l'invité (plus vif quand montré/choisi) et bord normal pour Lysa.
func test_bord_invite_et_permanent() -> void:
	var ctx := await _ouvrir_bac(["pomme"])
	var monde: Monde = ctx[0]
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images()
	var carte_lysa := _trouver_carte(f, "Lysa")                  # Carte de Lysa (permanente).
	var carte_jin := _trouver_carte(f, "Jin")                    # Carte de Jin (invité).
	verifier(carte_lysa != null and carte_jin != null, "Lysa et Jin doivent avoir une carte dans l'onglet Héros")
	var style_lysa := carte_lysa.get_theme_stylebox("panel") as StyleBoxFlat
	var style_jin := carte_jin.get_theme_stylebox("panel") as StyleBoxFlat
	egal(style_lysa.border_color, StyleMenu.BORD, "Lysa garde le bord normal quand elle n'est pas montrée")
	egal(style_jin.border_color, FenetreInventaire.BORD_INVITE, "Jin invité a le bord turquoise")
	verifier(not "Invité" in carte_jin.textes[0].text, "Aucun mot « Invité » ne doit apparaître sur la carte")
	f.choisir_personne("Jin")                                    # Montre Jin : son bord et son grand portrait deviennent turquoise vif.
	await _images()
	var style_jin_montre := carte_jin.get_theme_stylebox("panel") as StyleBoxFlat
	var style_portrait := f.place_heros.get_theme_stylebox("panel") as StyleBoxFlat
	verifier(style_jin_montre.border_color != style_jin.border_color, "Le bord de la carte change quand Jin est montré")
	egal(style_portrait.border_color, FenetreInventaire.BORD_INVITE, "Le grand portrait de Jin a aussi le bord turquoise")
	_restaurer(f)


# 2. Chaque façon d'équiper, enlever, échanger ou prendre un objet à un invité est refusée (souris et clavier).
func test_equipement_refuse_souris_et_clavier() -> void:
	var ctx := await _ouvrir_bac(["casque_cuir", "tunique_lin"])
	var monde: Monde = ctx[0]
	Equipement.cases_de("Jin").mettre(0, {"id": "capuche_cuir", "n": 1})   # Met un objet sur Jin pour tester le retrait/échange.
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f.choisir_personne("Jin")                                    # Se place sur Jin (invité).
	await _images()
	f.utiliser(B, 0)                                             # Clavier/clic droit : équiper depuis le sac -> refusé.
	egal(f.message.text, REFUS_JIN, "Équiper depuis le sac est refusé avec le bon message")
	verifier(Sac.contenu.pile_a(0) != null and Sac.contenu.pile_a(0)["id"] == "casque_cuir", "Le casque reste dans le sac")
	f.utiliser(E, 0)                                             # Clavier/clic droit : retirer un objet porté -> refusé.
	egal(f.message.text, REFUS_JIN, "Retirer un objet porté est refusé")
	verifier(Equipement.cases_de("Jin").pile_a(0) != null and Equipement.cases_de("Jin").pile_a(0)["id"] == "capuche_cuir", "L'objet porté reste en place")
	f.cliquer(E, 0)                                              # Clavier (E) : prendre l'objet porté -> refusé.
	egal(f.message.text, REFUS_JIN, "Prendre un objet porté avec E est refusé")
	verifier(f.main == null, "Rien n'est pris en main")
	f.cliquer(B, 0)                                              # Prend le casque du sac en main...
	verifier(f.main != null and f.main["id"] == "casque_cuir", "Le casque est bien en main")
	f.cliquer(E, 0)                                              # ... puis tente d'échanger sur Jin -> refusé.
	egal(f.message.text, REFUS_JIN, "Échanger avec un objet porté est refusé")
	verifier(f.main != null and f.main["id"] == "casque_cuir", "Le casque en main n'est ni perdu ni échangé")
	f.relacher(E, 1)                                             # Glisser-déposer souris vers une case vide d'équipement -> refusé.
	f.appuyer(B, 1)                                              # Appuie sur la tunique du sac pour glisser...
	f.relacher(E, 2)                                             # ... et relâche sur l'équipement de Jin -> refusé.
	egal(f.message.text, REFUS_JIN, "Glisser-déposer sur l'équipement de Jin est refusé")
	Equipement.cases_de("Jin").vider(0)                          # Nettoie l'objet de test.
	_restaurer(f)


# 3. Manger et potions soignent l'invité comme un permanent.
func test_soin_pomme_et_potion() -> void:
	var ctx := await _ouvrir_bac(["pomme", "potion_soin"])
	var monde: Monde = ctx[0]
	var jin: Compagnon = monde.zone.get_node("Jin")              # Récupère Jin sur la carte.
	jin.definir_pv(maxi(1, jin.pv_max - 15))                     # Blesse Jin pour pouvoir le soigner.
	var pv_depart := jin.pv
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f.choisir_personne("Jin")                                    # Montre Jin.
	await _images()
	f.utiliser(B, 0)                                             # Utilise la pomme sur Jin.
	verifier(jin.pv > pv_depart, "La pomme soigne l'invité")
	verifier(Sac.contenu.pile_a(0) == null, "La pomme est consommée")
	var pv_apres_pomme := jin.pv
	jin.definir_pv(maxi(1, jin.pv_max - 15))                     # Re-blesse si besoin pour tester la potion.
	var avant_potion := jin.pv
	f.utiliser(B, 1)                                             # Utilise la potion sur Jin.
	verifier(jin.pv > avant_potion or pv_apres_pomme == jin.pv_max, "La potion soigne l'invité")
	verifier(Sac.contenu.pile_a(1) == null, "La potion est consommée")
	_restaurer(f)


# 4. L'invité est absent de Système (présent comme absent), et héros + invité seul = pas de colonne Équipe.
func test_absent_de_systeme() -> void:
	var ctx := await _ouvrir_bac([], true)                       # Héros + Jin invité seul (sans Lysa).
	var monde: Monde = ctx[0]
	var fs1: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	verifier(fs1._colonne_equipe == null, "Héros + invité seul : aucune colonne Équipe dans Système")
	fs1.fermer()
	await _images()
	var jin := monde.zone.get_node_or_null("Jin")                # Rend Jin absent (en attente ailleurs).
	if jin:
		monde.zone.remove_child(jin)
		jin.queue_free()
	Equipe.etats["Jin"] = {"attend": true, "lieu": "lisiere"}    # Jin invité et absent.
	var fs2: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	verifier(fs2._colonne_equipe == null, "Jin invité absent : toujours aucune colonne Équipe dans Système")
	_restaurer(fs2)


# 5. Devenu permanent : bord normal, équipement autorisé, visible dans Système.
func test_devenu_permanent_normal() -> void:
	var ctx := await _ouvrir_bac(["casque_cuir"])
	var monde: Monde = ctx[0]
	Equipe.devenir_permanent("Jin")                              # Jin devient permanent.
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images()
	var carte_jin := _trouver_carte(f, "Jin")
	var style_jin := carte_jin.get_theme_stylebox("panel") as StyleBoxFlat
	egal(style_jin.border_color, StyleMenu.BORD, "Devenu permanent : bord normal dans l'onglet Héros")
	f.choisir_personne("Jin")
	f.utiliser(B, 0)                                             # Peut maintenant équiper le casque.
	verifier(Equipement.cases_de("Jin").pile_a(Equipement.case_de("tete")) != null, "Devenu permanent : peut équiper un casque")
	Equipement.cases_de("Jin").vider(Equipement.case_de("tete"))
	f.fermer()
	await _images()
	var fs: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	verifier(fs._colonne_equipe != null, "Devenu permanent : la colonne Équipe apparaît dans Système")
	var trouve_jin := false
	for entree in fs._cartes_equipe:
		if entree["qui"] == "Jin":
			trouve_jin = true
	verifier(trouve_jin, "Devenu permanent : Jin apparaît dans Système")
	_restaurer(fs)


# 6. Victoire : pas de barre ni de gain d'XP pour l'invité, sa fiche reste avec vie et niveau.
func test_victoire_sans_xp_pour_invite() -> void:
	_sauver()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Equipe.inviter("Jin", 3)                                     # Jin invité niveau 3.
	var p_heros := Progression.progres("", 50)
	var p_jin := Progression.progres("Jin", 50)                  # Renvoie "invite": true et 0 XP gagnée.
	verifier(bool(p_jin.get("invite", false)), "Progression.progres marque l'invité")
	egal(int(p_jin["xp"]), 0, "L'invité ne gagne pas d'XP")
	var fv := FenetreVictoire.creer([p_heros, p_jin], 50, 10, {})
	lanceur.add_child(fv)
	await _images()
	var fiches := fv.find_children("*", "PanelContainer", true, false)
	var nb_barres := fv.find_children("BarreXP", "", true, false).size()
	egal(nb_barres, 1, "Une seule barre d'XP (celle du héros, pas celle de l'invité)")
	verifier(fiches.size() >= 2, "La fiche de l'invité reste affichée")
	var labels := fv.find_children("*", "Label", true, false)
	var a_vie := false
	for l in labels:
		if l is Label and "Vie :" in l.text:
			a_vie = true
	verifier(a_vie, "La fiche de l'invité affiche sa vie")
	_restaurer(fv)


# 7. Fiche d'un objet à porter : ni aperçu ni « équiper » pour un invité, les deux présents pour Lysa.
func test_fiche_objet_invite_sans_equiper() -> void:
	var ctx := await _ouvrir_bac(["casque_cuir", "pomme"])         # Un équipement et un soin dans le sac.
	var monde: Monde = ctx[0]                                    # Le monde de test.
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # Ouvre l'onglet Héros.
	f.choisir_personne("Jin")                                    # Montre Jin (invité).
	f.curseur = [B, 0]                                           # Place le curseur sur le casque en cuir.
	await _images()                                              # Laisse la fiche et l'aide se mettre à jour.
	verifier(not f.titre_compare.visible, "Invité : pas de titre « Si tu l'équipes »")
	verifier(f.bulle_compare.visible, "Invité : la ligne de refus remplace la comparaison")
	egal(f.bulle_compare.text, REFUS_JIN, "Invité : le texte de refus est affiché à la place")
	verifier(f.ecarts.is_empty(), "Invité : pas d'écarts verts sur les plaques")
	verifier(not "équiper" in f.message.text, "Invité : pas de « Espace : équiper » dans l'aide")
	verifier("E : déplacer" in f.message.text, "Invité : l'aide garde « E : déplacer »")
	f.curseur = [B, 1]                                           # Passe sur la pomme (soin).
	await _images()                                              # Met à jour l'aide.
	verifier("utiliser" in f.message.text, "Invité : un soin garde « Espace : utiliser »")
	f.choisir_personne("Lysa")                                   # Montre Lysa (permanente).
	f.curseur = [B, 0]                                           # Revient sur le casque en cuir.
	await _images()                                              # Met à jour la fiche et l'aide pour Lysa.
	verifier(f.titre_compare.visible, "Lysa : « Si tu l'équipes » est affiché")
	verifier(f.bulle_compare.visible, "Lysa : la comparaison chiffrée est affichée")
	verifier(not f.ecarts.is_empty(), "Lysa : les écarts sur les plaques sont calculés")
	verifier("équiper" in f.message.text, "Lysa : « Espace : équiper » est dans l'aide")
	_restaurer(f)                                                # Restaure l'état avant le test.


# Trouve la CarteMembre d'une personne dans FenetreInventaire.
func _trouver_carte(f: FenetreInventaire, qui: String) -> FenetreInventaire.CarteMembre:
	for c in f.cartes_equipe:
		if c.qui == qui:
			return c
	return null
