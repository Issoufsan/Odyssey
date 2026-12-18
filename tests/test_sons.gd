# test_sons.gd : le GESTIONNAIRE AUDIO (jeu/systemes/sons.gd), le juke-box et les volumes.
# En mode « headless » (sans carte son), on n'entend rien, mais tout doit marcher pareil :
# on vérifie donc les CHOIX (quelle musique, quel volume, quel bus), pas le son lui-même.

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"     # (des chemins de cartes, pour la table des musiques)
const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"
const AUBERGE := "res://jeu/cartes/valcreux/interieurs/auberge.tscn"


# Prépare un test : le gestionnaire ne suit plus le jeu tout seul (c'est le test qui appelle actualiser()).
func _debut() -> Array:
	Sons.auto = false                                              # (pas de changement tout seul pendant le test)
	Sons.musique_jukebox = ""                                      # (pas de juke-box)
	return [Horloge.heure, Horloge.en_pause]                       # L'heure d'avant (rendue à la fin).


# Remet tout comme avant le test.
func _fin(avant: Array) -> void:
	Horloge.regler(avant[0])                                       # L'heure d'avant...
	Horloge.en_pause = avant[1]
	Sons.musique_jukebox = ""                                      # ... pas de juke-box...
	Sons.ambiances_imposees.clear()                                # ... pas de météo...
	Sons.jouer_musique("", 0.0)                                    # ... silence...
	Sons.auto = true                                               # ... et le gestionnaire suit de nouveau le jeu.


# Une petite carte de test qui « se fait passer » pour une vraie carte (même nom de fichier).
func _carte(chemin := "", dehors := true) -> Zone:
	var z := creer_zone()                                          # Une carte d'herbe...
	z.scene_file_path = chemin                                     # ... avec le nom de fichier voulu...
	z.exterieur = dehors                                           # ... dehors ou dedans.
	return z


# ------------------------------------------------------------------ CHARGÉ, BUS, FICHIERS

# Le gestionnaire est chargé (autoload), avec ses 4 bus et ses lecteurs.
func test_gestionnaire_charge() -> void:
	var sons := arbre().root.get_node_or_null("Sons")              # L'autoload « Sons »...
	verifier(sons != null, "Le gestionnaire audio (autoload Sons) n'est pas chargé")
	for nom_bus in ["Musique", "Ambiance", "Effets", "Voix"]:      # ... ses 4 bus...
		verifier(AudioServer.get_bus_index(nom_bus) != -1, "Le bus « %s » n'existe pas" % nom_bus)
	egal(Sons.lecteurs_musique.size(), 2, "Il faut 2 lecteurs de musique (pour le fondu enchaîné)")
	if Sons.lecteurs_musique.size() == 2:                          # ... sur le bon bus...
		egal(Sons.lecteurs_musique[0].bus, &"Musique", "La musique ne passe pas par le bus Musique")
	egal(Sons.lecteur_voix.bus, &"Voix", "Les blips ne passent pas par le bus Voix")
	verifier(Sons.lecteurs_effets.all(func(l): return l.bus == &"Effets"), "Les effets ne passent pas par le bus Effets")


# Tous les fichiers cités (musiques, ambiances, effets, voix) existent : pas de faute de frappe.
func test_tous_les_fichiers_existent() -> void:
	for lieu in Sons.TABLE_MUSIQUES:                               # Les musiques de la table...
		for moment in ["jour", "nuit"]:
			var f := Sons.musique_de(lieu, moment)
			verifier(ResourceLoader.exists(f), "Musique introuvable (%s, %s) : %s" % [lieu, moment, f])
	for nom in Sons.AMBIANCES:                                     # ... les ambiances...
		verifier(ResourceLoader.exists(Sons.DOSSIER + Sons.AMBIANCES[nom][0]), "Ambiance introuvable : %s" % nom)
	for nom in Sons.EFFETS:                                        # ... les effets...
		for f in Sons.EFFETS[nom][1]:
			verifier(ResourceLoader.exists(Sons.DOSSIER + f), "Effet « %s » : fichier introuvable %s" % [nom, f])
	for timbre in Sons.TIMBRES + ["automaton", "principal"]:       # ... et les voix.
		verifier(ResourceLoader.exists(Sons.DOSSIER + Sons.DOSSIER_VOIX + timbre + "_blip_01.ogg"), "Voix introuvable : %s" % timbre)


# ------------------------------------------------------------------ LA BONNE MUSIQUE

# La musique dépend du lieu ET de l'heure (table « lieu → jour / nuit »).
func test_bonne_musique_par_zone_et_heure() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)                                      # À Valcreux...
	Horloge.regler(12.0)                                           # ... à midi :
	egal(Sons.situation_actuelle(), ["valcreux", "jour"], "Midi à Valcreux : mauvaise situation")
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Town theme"), "Valcreux le jour : pas le Town theme")
	Horloge.regler(23.0)                                           # ... à 23 h :
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Night Ambient 2"), "Valcreux la nuit : pas Night Ambient 2")
	z.free()
	z = _carte(CHAMPS)                                             # Dans les champs, la nuit :
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Night Ambient 3"), "Champs la nuit : mauvaise musique")
	Horloge.regler(10.0)                                           # ... le jour :
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Pleasant Creek"), "Champs le jour : mauvaise musique")
	z.free()
	z = _carte(AUBERGE, false)                                     # À l'auberge : sa musique de taverne.
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Tavern"), "Auberge : pas la musique de taverne")
	z.free()
	z = _carte("", false)                                          # Un intérieur quelconque :
	egal(Sons.situation_actuelle()[0], "interieur", "Un intérieur sans ligne doit prendre « interieur »")
	z.free()
	z = _carte("")                                                 # Un extérieur quelconque (bac à sable) :
	egal(Sons.situation_actuelle()[0], "defaut", "Un extérieur sans ligne doit prendre « defaut »")
	Sons.actualiser()                                              # Le gestionnaire choisit...
	egal(Sons.fichier_musique, Sons.musique_de("defaut", "jour"), "actualiser() ne lance pas la musique du lieu")
	egal(Sons.lecteur_musique().stream.resource_path if Sons.lecteur_musique().stream else "", Sons.musique_de("defaut", "jour"), "Le lecteur ne joue pas le bon morceau")
	z.free()
	_fin(avant)


# Combat, boss et menu de départ passent avant la musique du lieu.
func test_combat_boss_et_menu() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)                                      # À Valcreux...
	verifier(Sons.est_boss(["chef_gobelin"]), "Le chef gobelin doit lancer la musique de boss")
	verifier(not Sons.est_boss(["gobelin", "loup"]), "Un gobelin et un loup ne sont pas des boss")
	var ecran := EcranCombat.new()                                 # ... un combat commence :
	ecran.add_to_group("ecran_combat")
	lanceur.add_child(ecran)
	egal(Sons.situation_actuelle()[0], "combat", "En combat : pas la musique de combat")
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Normal Battle"), "Combat : pas le Normal Battle Theme")
	ecran.boss = true                                              # ... contre un boss :
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Boss Battle"), "Boss : pas le Boss Battle Theme")
	ecran.free()
	egal(Sons.situation_actuelle()[0], "valcreux", "Après le combat, on ne revient pas à la musique du lieu")
	var menu := Node.new()                                         # Le menu de départ ouvert :
	menu.add_to_group("menu_depart")
	lanceur.add_child(menu)
	verifier(Sons.musique_voulue(Sons.situation_actuelle()).contains("Main theme"), "Menu de départ : pas le Main theme")
	menu.free()
	z.free()
	_fin(avant)


# ------------------------------------------------------------------ LE FONDU ENCHAÎNÉ

# Le fondu : la nouvelle musique monte pendant que l'ancienne baisse, puis l'ancienne s'arrête.
func test_fondu_enchaine() -> void:
	var avant := _debut()
	var a := Sons.musique_de("valcreux", "jour")                   # Deux morceaux...
	var b := Sons.musique_de("valcreux", "nuit")
	Sons.jouer_musique(a, 0.0)                                     # Le 1er, tout de suite.
	var ancien := Sons.lecteur_musique()
	verifier(ancien.volume_db - Sons.VOLUME_MUSIQUE_DB > -1.0, "Sans fondu, la musique doit être tout de suite à plein volume")
	Sons.jouer_musique(b, 2.0)                                     # Le 2e, avec un fondu de 2 s.
	var nouveau := Sons.lecteur_musique()
	verifier(nouveau != ancien, "Le fondu doit utiliser l'autre lecteur")
	egal(nouveau.stream.resource_path if nouveau.stream else "", b, "Le nouveau lecteur ne joue pas la nouvelle musique")
	verifier(nouveau.volume_db - Sons.VOLUME_MUSIQUE_DB < -30.0, "Au début du fondu, la nouvelle musique doit être presque muette (%.1f dB)" % nouveau.volume_db)
	verifier(ancien.volume_db - Sons.VOLUME_MUSIQUE_DB > -1.0, "Au début du fondu, l'ancienne doit être encore forte (%.1f dB)" % ancien.volume_db)
	Sons.maj_fondu(1.0)                                            # À mi-chemin (1 s sur 2)...
	verifier(absf(db_to_linear(nouveau.volume_db - Sons.VOLUME_MUSIQUE_DB) - 0.5) < 0.05, "À mi-fondu, la nouvelle doit être à moitié (%.2f)" % db_to_linear(nouveau.volume_db - Sons.VOLUME_MUSIQUE_DB))
	verifier(absf(db_to_linear(ancien.volume_db - Sons.VOLUME_MUSIQUE_DB) - 0.5) < 0.05, "À mi-fondu, l'ancienne doit être à moitié (%.2f)" % db_to_linear(ancien.volume_db - Sons.VOLUME_MUSIQUE_DB))
	Sons.maj_fondu(1.5)                                            # Fini.
	verifier(nouveau.volume_db - Sons.VOLUME_MUSIQUE_DB > -1.0, "Après le fondu, la nouvelle doit être à plein volume")
	verifier(ancien.volume_db < -60.0 and not ancien.playing, "Après le fondu, l'ancienne doit être muette et arrêtée")
	_fin(avant)


# Le jour qui se lève (ou la nuit qui tombe) donne un fondu LONG ; un changement de lieu, un fondu court.
func test_fondu_jour_nuit_et_zone() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)
	Horloge.regler(12.0)                                           # Midi à Valcreux.
	Sons.actualiser()
	Horloge.regler(22.0)                                           # La nuit tombe...
	Sons.actualiser()
	verifier(Sons.fichier_musique.contains("Night Ambient 2"), "La nuit tombée, la musique de nuit ne se lance pas")
	egal(Sons.duree_fondu, Sons.DUREE_FONDU_HEURE, "Jour → nuit : le fondu doit être long")
	z.free()
	z = _carte(CHAMPS)                                             # On change de lieu...
	Sons.actualiser()
	egal(Sons.duree_fondu, Sons.DUREE_FONDU_ZONE, "Changement de lieu : le fondu doit être court")
	z.free()
	_fin(avant)


# ------------------------------------------------------------------ AMBIANCES

# Oiseaux le jour, grillons la nuit, rivière près de l'eau ; la météo (pluie) monte et redescend.
func test_ambiances() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)
	var heros := Node2D.new()                                      # Un faux héros au milieu de la carte...
	heros.add_to_group("heros")
	heros.position = Personnage.centre(Vector2i(5, 5))
	z.add_child(heros)
	Horloge.regler(12.0)                                           # Midi :
	Sons.actualiser()
	verifier(Sons.cibles_ambiance["oiseaux"] > 0.0, "Le jour : pas d'oiseaux")
	egal(Sons.cibles_ambiance["grillons"], 0.0, "Le jour : pas de grillons")
	egal(Sons.cibles_ambiance["riviere"], 0.0, "Pas d'eau près du héros : pas de rivière")
	Horloge.regler(23.0)                                           # 23 h :
	Sons.actualiser()
	verifier(Sons.cibles_ambiance["grillons"] > 0.0, "La nuit : pas de grillons")
	egal(Sons.cibles_ambiance["oiseaux"], 0.0, "La nuit : pas d'oiseaux")
	var eau := TileMapLayer.new()                                  # De l'eau à 2 cases du héros :
	eau.name = "Eau"
	eau.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	eau.set_cell(Vector2i(7, 5), 0, Vector2i(7, 12))
	z.add_child(eau)
	Sons.actualiser()
	verifier(Sons.cibles_ambiance["riviere"] > 0.5, "Près de l'eau : la rivière doit s'entendre (%.2f)" % Sons.cibles_ambiance["riviere"])
	Sons.jouer_ambiance("pluie")                                   # La météo demande la pluie...
	Sons.maj_ambiances(1.0)
	verifier(Sons.niveaux_ambiance.get("pluie", 0.0) > 0.0, "La pluie demandée ne monte pas")
	Sons.arreter_ambiance("pluie")                                 # ... puis l'arrête :
	Sons.maj_ambiances(5.0)
	egal(Sons.niveaux_ambiance.get("pluie", 0.0), 0.0, "La pluie arrêtée ne s'éteint pas")
	z.free()
	_fin(avant)


# ------------------------------------------------------------------ EFFETS ET PAS

# Un effet joue avec une petite variation de hauteur ; un effet inconnu ne plante pas.
func test_effets_variation_hauteur() -> void:
	var hauteurs := {}                                             # Les hauteurs obtenues.
	for i in 12:                                                   # 12 coups d'épée...
		Sons.jouer_effet("coup")
		var l: AudioStreamPlayer = Sons.lecteurs_effets[posmod(Sons._prochain_lecteur - 1, Sons.lecteurs_effets.size())]
		verifier(absf(l.pitch_scale - 1.0) <= Sons.VARIATION_HAUTEUR + 0.001, "Hauteur hors limites : %.3f" % l.pitch_scale)
		hauteurs[snappedf(l.pitch_scale, 0.001)] = true
	verifier(hauteurs.size() > 1, "Les effets ont toujours la même hauteur (pas de variation)")
	egal(Sons.derniers_effets.back(), "coup", "L'effet joué n'est pas noté")
	Sons.jouer_effet("effet_qui_n_existe_pas")                     # (juste un avertissement)


# Le son des pas dépend du sol : herbe, terre (chemin), bois (pont), intérieur.
func test_sol_des_pas() -> void:
	var z := creer_zone()                                          # De l'herbe...
	var terre := TileMapLayer.new()                                # ... avec un bout de chemin de terre...
	terre.name = "Terre"
	terre.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	terre.set_cell(Vector2i(3, 3), 0, Vector2i(16, 3))
	z.add_child(terre)
	egal(Sons.sol_a(z, Vector2i(1, 1)), "herbe", "Sur l'herbe : mauvais sol")
	egal(Sons.sol_a(z, Vector2i(3, 3)), "terre", "Sur le chemin : mauvais sol")
	Pont.poser(z, 8, 4, 9)                                         # ... et un pont (rangée 8, colonnes 4 à 9).
	egal(Sons.sol_a(z, Vector2i(6, 8)), "bois", "Sur le pont : mauvais sol")
	z.exterieur = false                                            # Dedans :
	egal(Sons.sol_a(z, Vector2i(1, 1)), "interieur", "Dedans : mauvais sol")


# ------------------------------------------------------------------ BLIPS DE VOIX

# Pendant que le texte s'écrit : des blips à la voix de celui qui parle ; rien pour un panneau.
func test_blips_pendant_le_dialogue() -> void:
	var boite := BoiteDialogue.new()                               # La boîte de dialogue...
	lanceur.add_child(boite)
	boite.set_process(false)                                       # (c'est le test qui fait avancer le temps)
	var avant := Sons.blips_joues
	boite.ouvrir(["Bonjour à toi, voyageur ! Belle journée, non ?"], "Mira")   # Mira parle...
	for i in 10:                                                   # ... le texte s'écrit (10 images de 0,05 s)...
		boite._process(0.05)
	verifier(Sons.blips_joues > avant, "Aucun blip pendant que Mira parle")
	egal(Sons.derniere_voix, Sons.voix_de("Mira"), "Le blip n'a pas la voix de Mira")
	boite.avancer()                                                # Tout le texte d'un coup...
	var apres := Sons.blips_joues
	boite._process(0.05)
	egal(Sons.blips_joues, apres, "Des blips continuent alors que le texte est déjà affiché")
	boite.fermer()
	avant = Sons.blips_joues
	boite.ouvrir(["Un panneau : pas de voix ici."])                # Un panneau (pas de nom)...
	for i in 10:
		boite._process(0.05)
	egal(Sons.blips_joues, avant, "Un panneau ne doit pas faire de blips")
	verifier(Sons.voix_de("Mira") != Sons.voix_de("Bram"), "Mira et Bram ont exactement la même voix")
	egal(Sons.voix_de("Mira"), Sons.voix_de("Mira"), "La voix de Mira change d'une fois à l'autre")


# ------------------------------------------------------------------ VOLUMES

# Les volumes des réglages sont appliqués aux bus (0 = coupé) ; le menu de départ les change.
func test_volumes_appliques_aux_bus() -> void:
	var sauve: Dictionary = Reglages.volumes.duplicate()           # Les volumes d'avant (rendus à la fin).
	Reglages.changer_volume("Musique", 0.5)                        # Musique à 50 %...
	var i := AudioServer.get_bus_index("Musique")
	verifier(absf(AudioServer.get_bus_volume_db(i) - linear_to_db(0.5)) < 0.1, "Le bus Musique n'est pas à 50 %% (%.1f dB)" % AudioServer.get_bus_volume_db(i))
	verifier(not AudioServer.is_bus_mute(i), "Le bus Musique ne doit pas être coupé à 50 %")
	Reglages.changer_volume("Effets", 0.0)                         # Effets à 0 : coupés.
	verifier(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effets")), "À 0 %, le bus Effets doit être coupé")
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # Le menu de départ...
	lanceur.add_child(menu)
	menu.afficher_page("son")                                      # ... page « Son » (ouverte depuis les réglages) :
	var ids: Array = menu.entrees.map(func(e): return e["id"])
	for nom_bus in Reglages.BUS_SON:                               # un curseur par volume.
		verifier(ids.has("volume:" + nom_bus), "Pas de réglage du volume « %s » dans le menu" % nom_bus)
	Reglages.changer_volume("Voix", 0.5)
	menu.changer_reglage("volume:Voix", 1)                         # Droite sur « Voix » : +10 %.
	verifier(is_equal_approx(Reglages.volumes["Voix"], 0.6), "Droite ne monte pas le volume des voix (%.2f)" % Reglages.volumes["Voix"])
	verifier(menu.boutons[ids.find("volume:Voix")].text.contains("60 %"), "Le menu n'affiche pas le nouveau volume")
	menu.revenir()                                                 # Retour depuis « Son » : on revient aux réglages...
	egal(menu.page, "reglages", "Retour depuis la page « Son » ne revient pas aux réglages")
	ids = menu.entrees.map(func(e): return e["id"])
	verifier(ids.has("son") and ids.count("retour") == 1, "La page des réglages doit avoir « Son » et un seul « Retour » (%s)" % str(ids))
	menu.free()
	for nom_bus in sauve:                                          # On rend les volumes.
		Reglages.changer_volume(nom_bus, sauve[nom_bus])


# ------------------------------------------------------------------ JUKE-BOX

# Le juke-box du village d'essai : il existe, liste toutes les musiques, joue et arrête.
func test_juke_box() -> void:
	var avant := _debut()
	var village: VillageEssai = load(VillageEssai.CHEMIN).instantiate()   # Le village d'essai...
	lanceur.add_child(village)
	verifier(village.juke_box != null, "Le village d'essai n'a pas de juke-box (place prise ?)")
	if village.juke_box:
		verifier(village.juke_box.est_interactif(), "On ne peut pas agir avec le juke-box")
	var jb := JukeBox.ouvrir(lanceur)                              # La fenêtre du juke-box.
	verifier(jb.morceaux.size() >= 50, "Le juke-box ne liste pas toutes les musiques (%d)" % jb.morceaux.size())
	verifier(arbre().paused, "Le jeu doit être en pause derrière le juke-box")
	jb.deplacer(1)                                                 # Morceau suivant...
	var choisi: String = jb.morceaux[jb.choix][1]
	jb.jouer_ou_arreter()                                          # ... Entrée : il joue.
	egal(Sons.musique_jukebox, choisi, "Entrée ne lance pas le morceau choisi")
	egal(Sons.fichier_musique, choisi, "La musique du juke-box ne passe pas avant celle du lieu")
	verifier(jb.etat.text.contains("En lecture"), "Le juke-box n'affiche pas « En lecture »")
	jb.jouer_ou_arreter()                                          # Entrée encore : il s'arrête.
	egal(Sons.musique_jukebox, "", "Entrée une 2e fois n'arrête pas le juke-box")
	jb.fermer()                                                    # Fermer : le jeu reprend.
	verifier(not arbre().paused, "Le jeu ne reprend pas en fermant le juke-box")
	village.free()
	_fin(avant)


# Rapport du 08/12 : la musique était trop forte (même à 10 %) par rapport aux bruitages : elle a une base plus basse.
func test_musique_plus_basse_que_les_bruitages() -> void:
	verifier(Sons.VOLUME_MUSIQUE_DB <= -10.0, "La musique n'a pas de volume de base plus bas que les bruitages")


# Chaque objet ramassable a un genre, chaque genre a son effet sonore avec des fichiers existants, et ramasser joue le bon son.
func test_son_ramasser_par_genre() -> void:
	for genre_nom: String in CatalogueObjets.GENRES:                # Chaque genre proposé...
		var effet: String = "ramasser_" + genre_nom                # ... son effet dans Sons.EFFETS.
		verifier(Sons.EFFETS.has(effet), "Effet manquant pour le genre « %s » : %s" % [genre_nom, effet])
		if Sons.EFFETS.has(effet):                                 # Il existe :
			var fichiers: Array = Sons.EFFETS[effet][1]            #   sa liste de fichiers sons.
			verifier(not fichiers.is_empty(), "Aucun fichier son pour %s" % effet)
			for f: String in fichiers:                             #   Chaque fichier...
				verifier(ResourceLoader.exists(Sons.DOSSIER + f), "Fichier introuvable pour %s : %s" % [effet, f])
				verifier(Sons.charger(f) != null, "Impossible de charger %s : %s" % [effet, f])
	for id_objet: String in CatalogueObjets.OBJETS:                # Chaque objet du catalogue...
		var g: String = CatalogueObjets.genre(id_objet)            # ... doit avoir un genre connu.
		verifier(g != "" and g in CatalogueObjets.GENRES, "Objet sans genre valide : « %s » (genre : « %s »)" % [id_objet, g])
		if id_objet == Sac.PIECES:                                 # Les pièces gardent leur effet « pieces ».
			egal(ObjetAuSol.effet_ramasser(id_objet), "pieces", "Les pièces doivent jouer l'effet « pieces »")
		else:                                                      # Les autres objets jouent « ramasser_<genre> ».
			egal(ObjetAuSol.effet_ramasser(id_objet), "ramasser_" + g, "Mauvais effet pour « %s »" % id_objet)
	egal(ObjetAuSol.effet_ramasser("objet_inconnu_test"), "ramasser", "Un objet inconnu doit garder le son « ramasser » par défaut")
	Sac.reinitialiser()                                            # On part d'un sac vide pour tester de vrais ramassages.
	var z: Zone = creer_zone()                                     # Une carte de test.
	var echantillons := {                                          # Un exemple concret par genre (plus les pièces).
		"pomme": "ramasser_nourriture",
		"trefle": "ramasser_plante",
		"torche": "ramasser_bois",
		"couteau": "ramasser_metal",
		"livre_primordiaux": "ramasser_papier",
		"os": "ramasser_pierre",
		"potion_soin": "ramasser_verre",
		"tunique": "ramasser_tissu",
		Sac.PIECES: "pieces",
	}
	var colonne := 1                                               # Colonne de pose pour espacer les objets.
	for id_objet: String in echantillons:                          # Pour chaque objet testé...
		var attendu: String = echantillons[id_objet]               #   l'effet attendu.
		var o := ObjetAuSol.poser_objet(z, id_objet, Vector2i(colonne, 3), "test_" + id_objet)
		verifier(o != null, "Impossible de poser l'objet de test « %s »" % id_objet)
		if o != null:                                              #   On le ramasse...
			o.ramasser()
			egal(Sons.derniers_effets.back(), attendu, "Ramasser « %s » n'a pas joué « %s »" % [id_objet, attendu])
		colonne += 2                                               #   Case suivante pour le prochain objet.
	Sac.reinitialiser()                                            # On rend le sac propre après le test.


# Point 3 : arrêter le juke-box pendant son fondu remet la musique du lieu en douceur, sans la couper.
func test_arret_jukebox_pendant_fondu() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)                                      # À Valcreux, le jour...
	Horloge.regler(12.0)
	Sons.actualiser()                                              # ... la musique du lieu joue.
	Sons.maj_fondu(10.0)                                           # (fondu initial fini)
	var lecteur_lieu := Sons.lecteur_musique()                     # Le lecteur de la musique du lieu.
	var autre := Sons.musique_de("valcreux", "nuit")               # Un autre morceau pour le juke-box.
	Sons.choisir_jukebox(autre)                                    # On lance le juke-box (fondu de 0,8 s)...
	Sons.maj_fondu(0.2)                                            # ... à un quart du fondu, le lieu est encore à ~75 %.
	Sons.choisir_jukebox("")                                       # On arrête le juke-box pendant son fondu :
	egal(Sons.lecteur_musique(), lecteur_lieu, "La musique du lieu doit reprendre sur son lecteur")
	verifier(lecteur_lieu.playing, "Le lecteur du lieu ne doit pas être arrêté")
	var vol_lineaire := db_to_linear(lecteur_lieu.volume_db - Sons.VOLUME_MUSIQUE_DB)   # Volume actuel sans la base.
	verifier(vol_lineaire > 0.5, "La musique du lieu a été coupée au lieu de remonter depuis son volume (%.2f)" % vol_lineaire)
	Sons.maj_fondu(1.0)                                            # Fin du fondu :
	verifier(db_to_linear(lecteur_lieu.volume_db - Sons.VOLUME_MUSIQUE_DB) > 0.95, "Après le fondu, la musique du lieu doit être revenue à plein volume")
	z.free()
	_fin(avant)


# Point 4 : l'ambiance météo (pluie, orage, vent) se coupe en combat et au menu, et revient après.
func test_meteo_coupee_en_combat_et_menu() -> void:
	var avant := _debut()
	var z := _carte(VALCREUX)                                      # À Valcreux...
	Horloge.regler(12.0)
	Sons.jouer_ambiance("pluie")                                   # ... il pleut :
	Sons.actualiser()
	Sons.maj_ambiances(2.0)                                        # La pluie monte.
	verifier(Sons.niveaux_ambiance.get("pluie", 0.0) > 0.0, "Dehors, la pluie doit s'entendre")
	var ecran := EcranCombat.new()                                 # Un combat commence :
	ecran.add_to_group("ecran_combat")
	lanceur.add_child(ecran)
	Sons.actualiser()
	Sons.maj_ambiances(5.0)                                        # La pluie doit se couper pendant le combat.
	egal(Sons.niveaux_ambiance.get("pluie", 0.0), 0.0, "En combat, l'ambiance météo doit se couper")
	ecran.free()                                                   # Combat fini :
	Sons.actualiser()
	Sons.maj_ambiances(2.0)                                        # la pluie revient.
	verifier(Sons.niveaux_ambiance.get("pluie", 0.0) > 0.0, "Après le combat, l'ambiance météo doit revenir")
	var menu := Node.new()                                         # Le menu de départ s'ouvre :
	menu.add_to_group("menu_depart")
	lanceur.add_child(menu)
	Sons.actualiser()
	Sons.maj_ambiances(5.0)                                        # La pluie doit se couper au menu.
	egal(Sons.niveaux_ambiance.get("pluie", 0.0), 0.0, "Au menu, l'ambiance météo doit se couper")
	menu.free()                                                    # Menu fermé :
	Sons.actualiser()
	Sons.maj_ambiances(2.0)                                        # la pluie revient.
	verifier(Sons.niveaux_ambiance.get("pluie", 0.0) > 0.0, "Après le menu, l'ambiance météo doit revenir")
	z.free()
	_fin(avant)


# Point 5 : toutes_les_musiques() utilise ResourceLoader (compatible jeu exporté) et trouve les musiques.
func test_toutes_les_musiques_exportable() -> void:
	var source := FileAccess.get_file_as_string("res://jeu/systemes/sons.gd")   # Le code de sons.gd :
	verifier(not source.contains("DirAccess.get_directories_at"), "toutes_les_musiques() ne doit plus utiliser DirAccess.get_directories_at")
	var musiques := Sons.toutes_les_musiques()                     # Toutes les musiques listées :
	verifier(musiques.size() >= 50, "toutes_les_musiques() doit trouver au moins 50 morceaux (%d)" % musiques.size())
	verifier(ResourceLoader.exists(musiques[0][1]), "Le premier morceau listé doit exister : %s" % musiques[0][1])
