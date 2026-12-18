# test_sauvegarde.gd : LA SAUVEGARDE (jeu/systemes/sauvegarde.gd), le MENU PAUSE et les AUTELS.
# On vérifie :
#   - les tests n'utilisent JAMAIS les vraies parties (dossier de test séparé) ;
#   - l'aller-retour complet : on change tout, on sauvegarde, on recharge : tout est identique ;
#   - l'écriture sûre (coupure avant le renommage, fichier abîmé → secours) ;
#   - les 3 emplacements, l'effacement, la plus récente ;
#   - la sauvegarde automatique au changement de zone (seulement avec une partie en cours) ;
#   - « Sauvegarder » grisé dans un donjon, sauf près d'un autel ; l'autel soigne et sauvegarde ; le point de retour ;
#   - le menu de départ : « Continuer » en premier, charger, effacer avec confirmation ;
#   - le menu pause : Échap, sauvegarder, retour au menu principal.

extends TestBase                                                        # La base des tests (verifier, egal...).

const BAC := "res://jeu/essai/bac_a_sable.tscn"                        # Un bac à sable pour tester la sauvegarde.
const DONJON := "res://jeu/cartes/valcreux/interieurs/chapelle.tscn"    # Une zone intérieure avec autel (marquée donjon en test).
const FICHIER_ABSENT := "user://test_sauvegarde_aucun_look.tres"        # Aucun look enregistré (le dessin de base).

var _avant := {}                                                        # L'état du jeu avant le test (rendu à la fin).
var _horloge := []                                                      # L'horloge avant le test.


# ------------------------------------------------------------------ OUTILS

# Avant chaque test : le dossier de TEST (vide), l'état du jeu noté pour le rendre ensuite.
func _preparer() -> void:
	Sauvegarde.dossier = Sauvegarde.DOSSIER_TESTS                       # Jamais les vraies parties.
	_vider_dossier()                                                    # Dossier de test vide.
	_avant = Sauvegarde.donnees_actuelles()                             # L'état du jeu d'avant...
	_horloge = [Horloge.heure, Horloge.jour, Horloge.en_pause]          # ... et l'horloge.
	Horloge.en_pause = true                                             # (le temps ne bouge pas pendant le test)
	Sauvegarde.emplacement_actif = 0                                    # Aucune partie en cours.
	Sauvegarde.dernier_autel = {}


# Après chaque test : tout comme avant (état du jeu, horloge, pause, dossier de test vide).
func _remettre() -> void:
	arbre().paused = false                                              # Plus de pause.
	Sauvegarde.simuler_coupure = false                                  # (plus de coupure simulée)
	if not _avant.is_empty():
		Sauvegarde.appliquer(_avant)                                    # L'état du jeu d'avant.
	Sauvegarde.emplacement_actif = 0                                    # Aucune partie en cours.
	Sauvegarde.dernier_autel = {}
	Horloge.heure = _horloge[0]                                         # L'horloge d'avant.
	Horloge.jour = _horloge[1]
	Horloge.en_pause = _horloge[2]
	_vider_dossier()                                                    # Le dossier de test, vide.


# Vide le dossier de test (et SEULEMENT lui).
func _vider_dossier() -> void:
	var d := Sauvegarde.DOSSIER_TESTS
	if not DirAccess.dir_exists_absolute(d):
		return
	for f in DirAccess.get_files_at(d):                                 # Chaque fichier du dossier de test...
		DirAccess.remove_absolute(d + f)                                # ... effacé.


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 4.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)
	while Time.get_ticks_msec() < fin:
		if condition.call():
			return true
		await arbre().process_frame
	return condition.call()


# Le jeu (scène de départ). avec_menu = faux : pas de menu, on démarre dans le bac à sable de la sauvegarde.
func _jeu(avec_menu := false) -> Node:
	var jeu: Node = load("res://jeu/jeu.tscn").instantiate()
	jeu.menu_au_demarrage = avec_menu
	jeu.fichier_apparence = FICHIER_ABSENT
	jeu.quitter_le_jeu = func(): pass
	if not avec_menu:                                                   # (sans menu : jeu.gd lancerait Valcreux ; on prend le bac à sable)
		jeu.set("menu_au_demarrage", true)
		lanceur.add_child(jeu)
		jeu.fermer_menu()
		jeu.lancer("village")
		jeu.monde.voyager(BAC, Vector2i(5, 11), Vector2i.RIGHT)
		await _attendre(func(): return _carte(jeu) == BAC and not jeu.monde.en_voyage)
		return jeu
	lanceur.add_child(jeu)
	await arbre().process_frame
	return jeu


# Le chemin de la carte affichée.
func _carte(jeu: Node) -> String:
	var monde: Monde = jeu.monde
	return monde.zone.scene_file_path if monde and monde.zone else ""


# Pose le héros sur une case (sans marcher).
func _placer(monde: Monde, c: Vector2i, regard: Vector2i) -> void:
	var h := monde.heros
	monde.zone.liberer(h.case, h)
	h.case = c
	h.position = Personnage.centre(c)
	h.regard = regard
	monde.zone.occuper(c, h)


# Des données comparables : sans la date ni la raison (elles changent forcément), passées par JSON comme dans le fichier.
func _comparable(d: Dictionary) -> String:
	var c: Dictionary = Sauvegarde._entiers(JSON.parse_string(JSON.stringify(d, "", true, true)))
	for cle in ["date", "date_texte", "raison", "duree_jeu"]:
		c.erase(cle)
	return JSON.stringify(c, "", true, true)


# Le numéro d'un choix (par son nom) dans la page affichée d'un menu.
func _numero(menu: MenuDepart, id: String) -> int:
	for i in menu.entrees.size():
		if menu.entrees[i]["id"] == id:
			return i
	return -1


# Simule l'appui d'une touche.
func _touche(touche: Key) -> void:
	var appui := InputEventKey.new()
	appui.keycode = touche
	appui.physical_keycode = touche
	appui.pressed = true
	lanceur.get_viewport().push_input(appui)


# ------------------------------------------------------------------ LES TESTS

# Les tests n'écrivent JAMAIS dans le dossier des vraies parties.
func test_jamais_les_vraies_parties() -> void:
	egal(Sauvegarde.dossier, Sauvegarde.DOSSIER_TESTS, "Lancés par le lanceur de tests, les tests n'utilisent pas le dossier de test")
	_preparer()
	var vraies_avant := DirAccess.get_files_at(Sauvegarde.DOSSIER) if DirAccess.dir_exists_absolute(Sauvegarde.DOSSIER) else PackedStringArray()
	var dates_avant := {}                                               # (la date de chaque vraie partie)
	for f in vraies_avant:
		dates_avant[f] = FileAccess.get_modified_time(Sauvegarde.DOSSIER + f)
	Sauvegarde.ecrire(Sauvegarde.chemin(1), Sauvegarde.donnees_actuelles())
	verifier(Sauvegarde.chemin(1).begins_with(Sauvegarde.DOSSIER_TESTS), "Le chemin d'une partie n'est pas dans le dossier de test")
	verifier(FileAccess.file_exists(Sauvegarde.DOSSIER_TESTS + "partie_1.json"), "La partie de test n'est pas écrite dans le dossier de test")
	for f in dates_avant:                                               # Les vraies parties n'ont pas bougé.
		egal(FileAccess.get_modified_time(Sauvegarde.DOSSIER + f), dates_avant[f], "Une vraie partie a été modifiée : " + f)
	_remettre()


# ALLER-RETOUR COMPLET : on change tout, on sauvegarde, on brouille tout, on recharge : tout est identique.
func test_aller_retour_complet() -> void:
	_preparer()
	var jeu: Node = await _jeu()
	var monde: Monde = jeu.monde
	verifier(_carte(jeu) == BAC, "Le bac à sable de la sauvegarde ne s'ouvre pas")
	if _carte(jeu) != BAC:
		jeu.free()
		_remettre()
		return
	var zone := monde.zone
	Sac.contenu.tout_vider(Sac.TAILLE_BESACE)                           # Le SAC : 3 pommes, 1 cèpe...
	Sac.ajouter("pomme", 3)
	Sac.ajouter("champignon", 1)
	EtatHeros.pieces = 42                                               # ... 42 pièces.
	var pain: ObjetAuSol = zone.get_node_or_null("Objet_pain")                 # Un OBJET AU SOL ramassé.
	verifier(pain != null, "Le pain n'est pas posé dans le bac à sable")
	if pain:
		pain.ramasser()
	var coffre: Rangement = null                                        # Le COFFRE : on change son contenu.
	for n in zone.get_children():
		if n is Rangement:
			coffre = n
			break
	verifier(coffre != null, "Aucun coffre trouvé dans le bac à sable")
	if coffre:
		coffre.inventaire().retirer("pomme", 1)
		coffre.inventaire().ajouter("gateau", 2)
	var quete: String = DonneesQuetes.QUETES.keys()[0]                  # Une QUÊTE commencée.
	Quetes.ajouter(quete)
	Emotes.souvenirs["test_souvenir"] = true                            # Un SOUVENIR.
	Amitie.regler("Léna", 8)                                            # Une AMITIÉ.
	EtatHeros.pv = 35                                                   # Les PV.
	Horloge.jour = 4                                                    # L'HEURE et le JOUR.
	Horloge.heure = 14.5
	Meteo.forcee = "pluie"                                              # La MÉTÉO.
	var look := ApparenceHeros.par_defaut()                             # L'APPARENCE.
	look.choix["coiffure"] = 5
	look.construire()
	monde.heros.habiller(look)
	_placer(monde, Vector2i(6, 12), Vector2i.LEFT)                      # La CASE et la DIRECTION.
	Sauvegarde.noter_autel(DONJON, Vector2i(3, 5), Vector2i.UP)         # Le dernier AUTEL.
	verifier(Sauvegarde.sauver(1), "La sauvegarde échoue")              # Tout est sauvegardé dans la partie 1...
	var avant := Sauvegarde.donnees_actuelles()                         # ... (ce qu'on doit retrouver).
	var texte := FileAccess.get_file_as_string(Sauvegarde.chemin(1))
	verifier(texte.contains("\"version\": 1") and texte.contains("\n\t"), "Le fichier n'est pas du JSON lisible avec un numéro de version")
	# On BROUILLE tout (comme une autre partie), puis on recharge la partie 1.
	Sauvegarde.nouvelle_partie(2)
	Sac.ajouter("pain", 5)
	Horloge.jour = 9
	Meteo.forcee = ""
	verifier(jeu.charger_partie(1), "Le chargement de la partie 1 échoue")
	await _attendre(func(): return jeu.monde != null and jeu.monde.zone != null)
	await arbre().process_frame
	monde = jeu.monde
	var apres := Sauvegarde.donnees_actuelles()
	egal(_comparable(apres), _comparable(avant), "Après le chargement, la partie n'est pas identique")
	egal(_carte(jeu), BAC, "Le héros n'est pas dans la bonne zone")
	egal(monde.heros.case, Vector2i(6, 12), "Le héros n'est pas sur la bonne case")
	egal(monde.heros.regard, Vector2i.LEFT, "Le héros ne regarde pas dans la bonne direction")
	verifier(monde.heros.look != null and monde.heros.look.choix.get("coiffure") == 5, "Le héros n'a pas son look")
	verifier(monde.zone.get_node_or_null("Objet_pain") == null, "Le pain ramassé est revenu au sol")
	verifier(monde.zone.get_node_or_null("Objet_pomme") != null, "La pomme jamais ramassée a disparu")
	var coffre_apres: Rangement = null
	for n in monde.zone.get_children():
		if n is Rangement:
			coffre_apres = n
			break
	verifier(coffre_apres != null, "Aucun coffre trouvé après chargement")
	if coffre_apres:
		egal(coffre_apres.inventaire().compter("gateau"), 2, "Le coffre n'a pas gardé son contenu")
		egal(coffre_apres.inventaire().compter("pomme"), 9, "Le coffre n'a pas gardé son contenu (pommes)")
	egal(Sac.compter("pomme"), 3, "Le sac n'est pas rechargé")
	egal(EtatHeros.pieces, 42, "Les pièces ne sont pas rechargées")
	egal(EtatHeros.pv, 35, "Les PV ne sont pas rechargés")
	verifier(Quetes.est_connue(quete), "La quête n'est pas rechargée")
	egal(Amitie.de("Léna"), 8, "L'amitié n'est pas rechargée")
	egal(Horloge.jour, 4, "Le jour n'est pas rechargé")
	verifier(absf(Horloge.heure - 14.5) < 0.001, "L'heure n'est pas rechargée")
	egal(Meteo.forcee, "pluie", "La météo n'est pas rechargée")
	egal(Sauvegarde.emplacement_actif, 1, "La partie chargée n'est pas la partie en cours")
	verifier(not FileAccess.file_exists(Sauvegarde.chemin(1, true)), "Le chargement re-sauvegarde tout de suite (automatique)")
	jeu.free()
	_remettre()


# ÉCRITURE SÛRE : une coupure avant le renommage ne touche pas l'ancienne partie ; un fichier abîmé → son secours.
func test_ecriture_sure() -> void:
	_preparer()
	var f := Sauvegarde.chemin(1)
	var d := Sauvegarde.donnees_actuelles()
	d["objets"]["pieces"] = 11                                          # La partie A (11 pièces)...
	verifier(Sauvegarde.ecrire(f, d), "L'écriture normale échoue")
	verifier(not FileAccess.file_exists(f + ".tmp"), "Le fichier temporaire reste après une écriture normale")
	d["objets"]["pieces"] = 22                                          # La partie B : le jeu « se coupe » avant le renommage.
	Sauvegarde.simuler_coupure = true
	verifier(not Sauvegarde.ecrire(f, d), "Une écriture coupée se dit réussie")
	Sauvegarde.simuler_coupure = false
	egal(int(Sauvegarde.lire(f).get("objets", {}).get("pieces", -1)), 11, "Une coupure pendant l'écriture a abîmé l'ancienne partie")
	d["objets"]["pieces"] = 33                                          # La partie C, écrite normalement (A devient le secours)...
	Sauvegarde.ecrire(f, d)
	var abime := FileAccess.open(f, FileAccess.WRITE)                   # ... puis le fichier est ABÎMÉ (à moitié écrit).
	abime.store_string("{\"version\": 1, \"objets\": {\"pi")
	abime.close()
	egal(int(Sauvegarde.lire(f).get("objets", {}).get("pieces", -1)), 11, "Un fichier abîmé n'est pas remplacé par son secours (.bak)")
	_remettre()


# Les 3 EMPLACEMENTS : chacun garde sa partie ; la plus récente ; l'automatique ; l'effacement.
func test_emplacements() -> void:
	_preparer()
	verifier(not Sauvegarde.existe_une_partie(), "Le dossier de test n'est pas vide au départ")
	for n in [1, 2, 3]:                                                 # Une partie par emplacement, n × 100 pièces.
		EtatHeros.pieces = n * 100
		verifier(Sauvegarde.sauver(n), "La sauvegarde dans l'emplacement %d échoue" % n)
	for n in [1, 2, 3]:
		egal(int(Sauvegarde.infos(n)["objets"]["pieces"]), n * 100, "L'emplacement %d n'a pas sa partie" % n)
	egal(Sauvegarde.plus_recente(), 3, "La plus récente n'est pas la dernière sauvegardée")
	EtatHeros.pieces = 777                                              # La sauvegarde AUTOMATIQUE de la partie 1...
	Sauvegarde.emplacement_actif = 1
	verifier(not Sauvegarde.auto("boss"), "Sauvegarde automatique sans monde : elle ne devrait rien faire")
	Sauvegarde.ecrire(Sauvegarde.chemin(1, true), Sauvegarde.donnees_actuelles("boss"))   # (écrite à la main : pas de monde ici)
	egal(int(Sauvegarde.infos(1)["objets"]["pieces"]), 777, "Les infos d'une partie ne prennent pas la sauvegarde la plus récente (automatique)")
	egal(int(Sauvegarde.lire(Sauvegarde.chemin(1))["objets"]["pieces"]), 100, "La sauvegarde automatique a écrasé celle du joueur")
	egal(Sauvegarde.plus_recente(), 1, "« Continuer » ne prend pas la partie sauvegardée en dernier")
	Sauvegarde.effacer(2)                                               # On efface la partie 2.
	verifier(Sauvegarde.infos(2).is_empty(), "La partie 2 n'est pas effacée")
	verifier(not FileAccess.file_exists(Sauvegarde.chemin(2) + ".bak"), "Le secours de la partie 2 reste après l'effacement")
	egal(int(Sauvegarde.infos(3)["objets"]["pieces"]), 300, "Effacer la partie 2 a touché la partie 3")
	_remettre()


# SAUVEGARDE AUTOMATIQUE au changement de zone : seulement avec une partie en cours.
func test_auto_au_changement_de_zone() -> void:
	_preparer()
	var jeu: Node = await _jeu()
	verifier(not FileAccess.file_exists(Sauvegarde.chemin(1, true)), "Sans partie en cours (village d'essai), une sauvegarde automatique est faite")
	Sauvegarde.sauver(1)                                                # La partie 1 est en cours...
	jeu.monde.voyager(DONJON, Vector2i(-1, -1), Vector2i.UP)            # ... on change de zone :
	await _attendre(func(): return _carte(jeu) == DONJON and not jeu.monde.en_voyage)
	var auto_ := Sauvegarde.lire(Sauvegarde.chemin(1, true))
	verifier(not auto_.is_empty(), "Pas de sauvegarde automatique au changement de zone")
	egal(str(auto_.get("zone", {}).get("chemin", "")), DONJON, "La sauvegarde automatique n'a pas la nouvelle zone")
	egal(str(auto_.get("raison", "")), "zone", "La sauvegarde automatique n'a pas la bonne raison")
	verifier(Sauvegarde.auto("boss"), "Sauvegarde.auto(\"boss\") ne marche pas")
	egal(str(Sauvegarde.lire(Sauvegarde.chemin(1, true)).get("raison", "")), "boss", "« Avant un boss » : mauvaise raison")
	jeu.free()
	_remettre()


# DONJON : « Sauvegarder » grisé, sauf près d'un autel. L'autel soigne, sauvegarde et devient le point de retour.
func test_donjon_et_autel() -> void:
	_preparer()
	var jeu: Node = await _jeu()
	var monde: Monde = jeu.monde
	verifier(Sauvegarde.peut_sauver_ici(), "Dehors (bac à sable), on ne peut pas sauvegarder")
	egal(Sauvegarde.point_de_retour()["zone"], Sauvegarde.MAISON_ALDREN, "Sans autel, le point de retour n'est pas la maison d'Aldren")
	monde.voyager(DONJON, Vector2i(-1, -1), Vector2i.UP)
	await _attendre(func(): return _carte(jeu) == DONJON and not monde.en_voyage)
	monde.zone.donjon = true
	verifier(monde.zone.donjon, "La zone n'est pas marquée donjon")
	verifier(not Sauvegarde.peut_sauver_ici(), "Dans un donjon, loin de l'autel, on peut sauvegarder")
	var pause := MenuDepart.ouvrir_pause(monde)                         # Le menu pause, loin de l'autel :
	await arbre().process_frame
	var i := _numero(pause, "sauvegarder")
	verifier(i >= 0 and not pause.entrees[i]["actif"] and pause.boutons[i].disabled, "Dans un donjon, « Sauvegarder » n'est pas grisé")
	verifier(i >= 0 and pause.entrees[i]["texte"].contains("autel"), "Le choix grisé ne dit pas qu'il faut un autel")
	pause.fermer()
	await arbre().process_frame
	var autel: Autel = monde.zone.get_children().filter(func(n): return n is Autel)[0]   # Près de l'autel :
	verifier(autel.dessin.light_mask & autel.lumiere.range_item_cull_mask == 0, "La lumière de l'autel éclaire sa propre statue (elle paraît délavée)")
	verifier(autel.lumiere.range_item_cull_mask & 1 != 0, "La lumière de l'autel n'éclaire plus le sol autour")
	_placer(monde, autel.case_ancrage() + Vector2i.DOWN, Vector2i.UP)
	verifier(Sauvegarde.peut_sauver_ici(), "Près de l'autel d'un donjon, on ne peut pas sauvegarder")
	pause = MenuDepart.ouvrir_pause(monde)
	await arbre().process_frame
	i = _numero(pause, "sauvegarder")
	verifier(i >= 0 and pause.entrees[i]["actif"], "Près de l'autel, « Sauvegarder » reste grisé")
	pause.fermer()
	await arbre().process_frame
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Prier", "L'autel ne propose pas « [E] Prier »")
	Sauvegarde.emplacement_actif = 2                                    # PRIER (partie 2 en cours) :
	EtatHeros.pv = 10
	autel.prier()
	egal(EtatHeros.pv, EtatHeros.pv_max(), "Prier ne soigne pas complètement")
	egal(str(Sauvegarde.lire(Sauvegarde.chemin(2)).get("raison", "")), "autel", "Prier ne sauvegarde pas la partie")
	egal(Sauvegarde.point_de_retour()["zone"], DONJON, "Le point de retour n'est pas l'autel utilisé")
	egal(Sauvegarde.point_de_retour()["case"], autel.case_ancrage() + Vector2i.DOWN, "Le point de retour n'est pas devant l'autel")
	await arbre().create_timer(0.4).timeout
	verifier(autel.priere > 0.1, "Pas d'effet de lumière quand on prie")
	jeu.free()
	_remettre()


# MENU DE DÉPART : sans partie, pas de « Continuer » ; avec une partie, « Continuer » en premier et il la charge.
func test_menu_depart_continuer() -> void:
	_preparer()
	var jeu: Node = await _jeu(true)
	var menu: MenuDepart = jeu.menu
	verifier(_numero(menu, "continuer") < 0, "« Continuer » sans aucune partie")
	verifier(not menu.entrees[_numero(menu, "charger")]["actif"], "« Charger » n'est pas grisé sans partie")
	egal(menu.entrees[menu.choix]["id"], "village", "En version développeur, « Village d'essai » n'est pas choisi d'avance")
	jeu.free()
	var d := Sauvegarde.donnees_actuelles()                             # Une partie 2 dans le bac à sable, case (7, 12).
	d["emplacement"] = 2
	d["zone"] = {"chemin": BAC, "nom": "Bac à sable", "donjon": false}
	d["heros"] = {"case": [7, 12], "regard": [0, -1]}
	d["horloge"] = {"heure": 9.25, "jour": 3}
	d["duree_jeu"] = 3900.0
	Sauvegarde.ecrire(Sauvegarde.chemin(2), d)
	jeu = await _jeu(true)
	menu = jeu.menu
	egal(menu.entrees[0]["id"], "continuer", "« Continuer » n'est pas le premier choix")
	verifier(menu.entrees[0]["texte"].contains("2"), "« Continuer » ne dit pas quelle partie")
	menu.activer(_numero(menu, "charger"))                              # La page « Charger » : 3 emplacements.
	egal(menu.page, "charger", "« Charger » n'ouvre pas sa page")
	var texte: String = menu.entrees[_numero(menu, "charger:2")]["texte"]
	verifier(texte.contains("Jour 3") and texte.contains("09:15") and texte.contains("1 h 05") and texte.contains("le "), "L'emplacement ne montre pas jour, heure, durée et date (« %s »)" % texte)
	verifier(not menu.entrees[_numero(menu, "charger:1")]["actif"], "Un emplacement vide peut être chargé")
	menu.revenir()
	menu.activer(_numero(menu, "continuer"))                            # « Continuer » :
	var ok: bool = await _attendre(func(): return _carte(jeu) == BAC)
	verifier(ok, "« Continuer » ne charge pas la partie")
	if ok:
		egal(jeu.monde.heros.case, Vector2i(7, 12), "« Continuer » : mauvaise case")
		egal(Sauvegarde.emplacement_actif, 2, "« Continuer » : la partie 2 n'est pas en cours")
		egal(Horloge.jour, 3, "« Continuer » : mauvais jour")
	jeu.free()
	jeu = await _jeu(true)                                              # EFFACER, avec confirmation.
	menu = jeu.menu
	menu.activer(_numero(menu, "charger"))
	menu.activer(_numero(menu, "effacer"))
	menu.activer(_numero(menu, "effacer:2"))
	egal(menu.page, "confirmer", "Effacer ne demande pas de confirmation")
	egal(menu.entrees[menu.choix]["id"], "non", "La confirmation n'est pas sur « Non » d'avance")
	verifier(not Sauvegarde.infos(2).is_empty(), "La partie est effacée avant la confirmation")
	menu.activer(_numero(menu, "oui"))
	verifier(Sauvegarde.infos(2).is_empty(), "« Oui » n'efface pas la partie")
	jeu.free()
	_remettre()


# Rapport du 08/12 : Échap dans la fenêtre du Système (C) la ferme SEULEMENT, sans ouvrir aussi le menu pause.
func test_echap_fenetre_stats_sans_pause() -> void:
	_preparer()
	var jeu: Node = await _jeu()                                        # Le jeu, une carte chargée.
	await arbre().process_frame
	FenetreStats.ouvrir(jeu.monde)                                      # La fenêtre du Système est ouverte...
	await arbre().process_frame
	_touche(KEY_ESCAPE)                                                 # ... Échap :
	for i in 5:                                                         # (quelques images, le temps que tout réagisse)
		await arbre().process_frame
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "Échap ne ferme pas la fenêtre du Système")
	verifier(arbre().get_nodes_in_group("menu_pause").is_empty(), "Échap dans la fenêtre du Système ouvre AUSSI le menu pause")
	verifier(not arbre().paused, "Le jeu reste en pause après avoir fermé la fenêtre du Système")
	for pause in arbre().get_nodes_in_group("menu_pause"):              # (ménage si le bug est là)
		pause.free()
	arbre().paused = false
	jeu.free()
	_remettre()


# MENU PAUSE : Échap l'ouvre (jeu en pause), « Sauvegarder » → emplacement, Échap le ferme, retour au menu principal.
func test_menu_pause() -> void:
	_preparer()
	var jeu: Node = await _jeu()
	await arbre().process_frame
	_touche(KEY_ESCAPE)                                                 # Échap :
	var ok: bool = await _attendre(func(): return not arbre().get_nodes_in_group("menu_pause").is_empty())
	verifier(ok, "Échap n'ouvre pas le menu pause")
	if not ok:
		jeu.free()
		_remettre()
		return
	var pause: MenuDepart = arbre().get_nodes_in_group("menu_pause")[0]
	verifier(arbre().paused, "Le jeu n'est pas en pause derrière le menu")
	egal(pause.entrees.map(func(e): return e["id"]), ["reprendre", "sauvegarder", "journal", "reglages", "menu_principal"], "Les choix du menu pause")
	pause.activer(_numero(pause, "sauvegarder"))
	egal(pause.page, "sauvegarder", "« Sauvegarder » n'ouvre pas les emplacements")
	pause.activer(_numero(pause, "sauver:3"))
	verifier(not Sauvegarde.infos(3).is_empty(), "Sauvegarder depuis le menu pause n'écrit pas la partie")
	verifier(pause.sous_titre.text.contains("sauvegardée"), "Pas de message « Partie sauvegardée »")
	_touche(KEY_ESCAPE)                                                 # Échap : on reprend.
	ok = await _attendre(func(): return arbre().get_nodes_in_group("menu_pause").is_empty() and not arbre().paused)
	verifier(ok, "Échap ne ferme pas le menu pause (ou le jeu reste en pause)")
	pause = MenuDepart.ouvrir_pause(jeu.monde)                          # Retour au menu principal (avec confirmation).
	await arbre().process_frame
	pause.activer(_numero(pause, "menu_principal"))
	egal(pause.page, "confirmer", "« Retour au menu principal » ne demande pas de confirmation")
	pause.activer(_numero(pause, "oui"))
	await arbre().process_frame
	verifier(jeu.monde == null and jeu.menu != null, "« Retour au menu principal » ne revient pas au menu de départ")
	verifier(not arbre().paused, "Le jeu reste en pause au menu principal")
	jeu.free()
	_remettre()


# RACCOURCI BAC À SABLE (F3..F10) pendant une partie : remet emplacement_actif à 0 (pas de sauvegarde auto).
func test_raccourci_bac_efface_partie_active() -> void:
	_preparer()                                                         # Dossier de test vide, état noté.
	var jeu: Node = await _jeu()                                        # Le jeu, dans le bac à sable.
	Sauvegarde.emplacement_actif = 1                                    # Une vraie partie est censée être en cours.
	_touche(KEY_F3)                                                     # F3 : on saute dans un autre bac à sable.
	await _attendre(func(): return _carte(jeu) == "res://jeu/essai/bac_a_sable.tscn" and not jeu.monde.en_voyage)
	egal(Sauvegarde.emplacement_actif, 0, "F3..F10 pendant une partie ne remet pas emplacement_actif à 0")
	verifier(not FileAccess.file_exists(Sauvegarde.chemin(1, true)), "F3..F10 écrit la sauvegarde automatique de la partie en cours")
	jeu.free()                                                          # On nettoie le jeu.
	_remettre()                                                         # On remet l'état d'avant.


# AUTEL SANS PARTIE : annuler avec Échap ne note pas l'autel ; sauvegarder sauve avec la raison « autel » et le note.
func test_autel_sans_partie_raison_et_annulation() -> void:
	_preparer()                                                         # Dossier de test vide, état noté.
	var jeu: Node = await _jeu()                                        # Le jeu, sans partie en cours.
	var monde: Monde = jeu.monde                                        # Le monde du jeu.
	monde.voyager(DONJON, Vector2i(-1, -1), Vector2i.UP)                # On va dans la chapelle (marquée donjon).
	await _attendre(func(): return _carte(jeu) == DONJON and not monde.en_voyage)
	monde.zone.donjon = true
	var autel: Autel = monde.zone.get_children().filter(func(n): return n is Autel)[0]   # L'autel de la chapelle.
	_placer(monde, autel.case_ancrage() + Vector2i.DOWN, Vector2i.UP)   # Le héros devant l'autel.
	Sauvegarde.emplacement_actif = 0                                    # Aucune partie en cours.
	Sauvegarde.dernier_autel = {}                                       # Aucun autel retenu.
	autel.prier()                                                       # Le héros prie à l'autel...
	monde.dialogue.fermer()                                             # ... le texte se ferme : le menu Sauvegarder s'ouvre.
	var ok: bool = await _attendre(func(): return not arbre().get_nodes_in_group("menu_pause").is_empty())
	verifier(ok, "Prier sans partie n'ouvre pas le menu Sauvegarder")
	_touche(KEY_ESCAPE)                                                 # On annule avec Échap.
	ok = await _attendre(func(): return arbre().get_nodes_in_group("menu_pause").is_empty())
	verifier(ok, "Échap ne ferme pas le menu Sauvegarder de l'autel")
	verifier(Sauvegarde.dernier_autel.is_empty(), "Annuler à l'autel avec Échap note quand même l'autel")
	autel.prier()                                                       # On prie à nouveau...
	monde.dialogue.fermer()                                             # ... le menu Sauvegarder s'ouvre.
	ok = await _attendre(func(): return not arbre().get_nodes_in_group("menu_pause").is_empty())
	verifier(ok, "Prier sans partie n'ouvre pas le menu Sauvegarder (2)")
	if ok:                                                              # Si le menu est bien ouvert :
		var pause: MenuDepart = arbre().get_nodes_in_group("menu_pause")[0]
		pause.activer(_numero(pause, "sauver:2"))                       # On choisit l'emplacement 2.
		await arbre().process_frame                                     # On laisse une image pour fermer le menu.
	egal(str(Sauvegarde.lire(Sauvegarde.chemin(2)).get("raison", "")), "autel", "Prier sans partie ne sauvegarde pas avec la raison autel")
	egal(Sauvegarde.point_de_retour()["zone"], DONJON, "Après sauvegarde à l'autel sans partie, le point de retour n'est pas l'autel")
	egal(Sauvegarde.point_de_retour()["case"], autel.case_ancrage() + Vector2i.DOWN, "Après sauvegarde à l'autel sans partie, la case de retour n'est pas devant l'autel")
	jeu.free()                                                          # On nettoie le jeu.
	_remettre()                                                         # On remet l'état d'avant.


# CHAPELLE DE VALCREUX : elle contient un Autel et on peut l'atteindre à pied depuis l'entrée.
func test_chapelle_contient_autel_atteignable() -> void:
	var chapelle: Interieur = load("res://jeu/cartes/valcreux/interieurs/chapelle.tscn").instantiate()   # On charge la chapelle de Valcreux.
	lanceur.add_child(chapelle)                                         # On l'ajoute au lanceur (elle se meuble).
	var autels := chapelle.get_children().filter(func(n): return n is Autel)   # On cherche les autels dans la chapelle.
	verifier(not autels.is_empty(), "La chapelle de Valcreux ne contient pas d'Autel")   # Il faut au moins un Autel.
	if not autels.is_empty():                                           # Si l'autel est bien là :
		var autel: Autel = autels[0]                                    # On prend l'autel.
		var case_autel: Vector2i = autel.case_ancrage()                 # Sa case sur la carte.
		var depart: Vector2i = chapelle.case_entree()                   # La case d'entrée du héros.
		var vues := {depart: true}                                      # Les cases atteignables depuis l'entrée.
		var file := [depart]                                            # La file des cases à explorer.
		while not file.is_empty():                                      # Parcours en largeur des cases libres.
			var c: Vector2i = file.pop_front()                          # Prochaine case à visiter.
			for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # Les 4 directions.
				var n: Vector2i = c + d                                 # Case voisine.
				if not vues.has(n) and chapelle.est_libre(n) and chapelle.sortie_a(n) == null:   # Libre et pas la porte :
					vues[n] = true                                      # On la note atteignable.
					file.append(n)                                      # On l'explorera ensuite.
		var atteignable := false                                        # Vrai si une case devant l'autel est atteignable.
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:   # On vérifie les 4 côtés de l'autel.
			if vues.has(case_autel + d):                                # Si cette case voisine est atteignable :
				atteignable = true                                      # L'autel est accessible.
		verifier(atteignable, "L'Autel de la chapelle de Valcreux n'est pas atteignable depuis l'entrée")   # L'autel doit être accessible.
	chapelle.free()                                                     # On nettoie la chapelle.
