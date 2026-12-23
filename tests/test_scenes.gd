# test_scenes.gd : les SCÈNES ANIMÉES (cinématiques, jeu/scenes/cinematique.gd).
# On vérifie : les étapes se jouent dans l'ordre, chacune attendue ; la scène finit et rend la main ;
# le héros est bloqué pendant la scène ; "deplacer" arrive bien à destination ; après un fondu au noir,
# l'image revient à la normale.

extends TestBase                                            # La base des tests (verifier, egal...).

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"  # Le dessin du héros.
const DEPART := Vector2i(13, 11)                                         # La case de départ du héros.

var _sauve := []                                   # L'horloge d'avant le test (rendue à la fin).


# Crée le monde dans une carte d'essai avec Mira et la météo, l'heure arrêtée à midi.
# (On attend 2 images à la fin : la 1re image après un chargement a une durée énorme, qui finirait les minuteurs trop tôt.)
func _monde() -> Monde:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]   # On note l'horloge...
	Horloge.en_pause = true                        # ... on l'arrête...
	Horloge.regler(12.0)                           # ... à midi.
	var monde := Monde.new()                       # Le monde...
	lanceur.add_child(monde)                                # (ajouté au jeu)
	var z := creer_zone(26, 20)
	z.meteo = "village"
	for enfant in z.get_children():
		enfant.owner = z
	var ps := PackedScene.new()
	ps.pack(z)
	z.free()
	monde.demarrer(ps, DEPART, Vector2i.DOWN, HEROS)
	var mira := Pnj.new()
	mira.name = "Mira"
	mira.nom_affiche = "Mira"
	mira.se_promene = false
	ajouter(monde.zone, mira, Vector2i(19, 9))
	mira.set_process(true)
	mira.apparence.set_process(true)
	await arbre().process_frame
	await arbre().process_frame
	return monde


# Rend l'horloge d'avant le test, et la vitesse normale du jeu.
func _remettre() -> void:
	Engine.time_scale = 1.0                                 # Vitesse normale du jeu.
	Horloge.heure = _sauve[0]                               # L'heure,
	Horloge.jour = _sauve[1]                                # le jour,
	Horloge.en_pause = _sauve[2]                            # la pause : comme avant le test.


# Crée une cinématique dans la carte.
func _cinematique(monde: Monde) -> Cinematique:
	var c := Cinematique.new()                              # Le « metteur en scène »...
	monde.zone.add_child(c)                                 # ... posé dans la carte.
	return c


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 3.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000) # L'heure (réelle) limite.
	while Time.get_ticks_msec() < fin:                      # Tant qu'elle n'est pas passée :
		if condition.call():                                # condition vraie : c'est bon ;
			return true
		await arbre().process_frame
	return condition.call()


# Attend la fin d'une scène lancée sans await ; ferme chaque dialogue dès qu'il s'ouvre (comme si on appuyait sur E).
func _attendre_fin(monde: Monde, c: Cinematique, secondes := 10.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000) # L'heure (réelle) limite.
	while Time.get_ticks_msec() < fin:                      # Tant qu'elle n'est pas passée :
		if not is_instance_valid(c) or not c.en_cours:   # Scène finie (et peut-être déjà rangée).
			return true
		if monde.dialogue.ouverte:                 # Un dialogue : on le ferme.
			monde.dialogue.fermer()                         # (le joueur a fini de lire)
		await arbre().process_frame
	return not is_instance_valid(c) or not c.en_cours


# Les étapes se jouent DANS L'ORDRE, et chacune est attendue jusqu'au bout avant la suivante.
func test_etapes_dans_l_ordre() -> void:
	var monde: Monde = await _monde()
	var c := _cinematique(monde)
	var depart := Time.get_ticks_msec()                     # Le moment du départ.
	var moments := {}                              # Nom de repère -> millisecondes depuis le départ.
	var marquer := func(nom: String): moments[nom] = Time.get_ticks_msec() - depart # Note le moment où on passe par ce repère.
	await c.jouer([                                         # La scène (on attend qu'elle soit finie) :
		["appeler", marquer.bind("debut")],
		["attendre", 0.3],
		["appeler", marquer.bind("apres_attente")],
		["zoom", 1.5, 0.2],
		["appeler", marquer.bind("apres_zoom")],
		["emote", "Mira", "!", 0.5],
		["appeler", marquer.bind("apres_emote")],
		["tourner", "Mira", "gauche"],
		["fondu", "vers_noir", 0.2],
		["fondu", "depuis_noir", 0.2],
		["appeler", marquer.bind("fin")],
	])
	egal(c.journal, ["appeler", "attendre", "appeler", "zoom", "appeler", "emote", "appeler", "tourner", "fondu", "fondu", "appeler"], "Ordre des étapes")
	verifier(moments.get("apres_attente", 0) >= 280, "L'attente de 0,3 s n'a pas été attendue (%d ms)" % moments.get("apres_attente", 0))
	verifier(moments.get("apres_zoom", 0) - moments.get("apres_attente", 0) >= 180, "Le zoom n'a pas été attendu")
	verifier(moments.get("apres_emote", 0) - moments.get("apres_zoom", 0) >= 450, "La bulle « ! » n'a pas été attendue")
	verifier(moments.get("fin", 0) - moments.get("apres_emote", 0) >= 380, "Les fondus n'ont pas été attendus")
	egal((monde.zone.get_node("Mira") as Pnj).regard, Vector2i.LEFT, "Mira ne s'est pas tournée à gauche")
	_remettre()


# La scène finit : signal "finie", le héros reprend la main, sa caméra revient, l'heure repart comme avant.
func test_la_scene_finit_et_rend_la_main() -> void:
	var monde: Monde = await _monde()
	Horloge.en_pause = false                       # (L'heure tourne avant la scène : elle doit tourner après.)
	var c := _cinematique(monde)
	var recu := [false]                                     # Le signal « finie » est-il arrivé ?
	c.finie.connect(func(): recu[0] = true)                 # (on le note quand il arrive)
	c.jouer([["camera_vers", Vector2i(5, 5), 0.2], ["zoom", 2.0, 0.1], ["attendre", 0.1]]) # La scène, lancée SANS attendre (pour regarder pendant).
	await arbre().process_frame
	verifier(c.en_cours, "La scène ne se dit pas en cours")
	verifier(Horloge.en_pause, "L'heure passe pendant la scène")
	verifier(arbre().root.get_viewport().get_camera_2d() == c.camera, "La caméra de la scène n'est pas utilisée")
	var finie: bool = await _attendre(func(): return recu[0], 3.0)
	verifier(finie, "La scène ne finit pas (signal « finie » jamais reçu)")
	verifier(not c.en_cours, "La scène se croit encore en cours")
	verifier(not monde.en_scene, "Le monde croit qu'une scène est encore en cours")
	verifier(not monde.heros_bloque(), "Le héros est encore bloqué après la scène")
	verifier(not Horloge.en_pause, "L'heure ne repart pas après la scène")
	egal(arbre().root.get_viewport().get_camera_2d(), monde.heros.camera, "La caméra du héros n'est pas revenue")
	await arbre().process_frame
	verifier(c.get_child_count() == 0, "La scène a laissé des choses derrière elle (couches, caméra)")
	_remettre()


# Pendant la scène, le héros ne bouge pas, même si on appuie sur une flèche ; après, il peut bouger.
func test_heros_bloque_pendant_la_scene() -> void:
	var monde: Monde = await _monde()
	var h := monde.heros                                    # Le héros.
	var c := _cinematique(monde)
	c.jouer([["attendre", 0.5]])                            # Une scène d'une demi-seconde.
	await arbre().process_frame
	verifier(monde.heros_bloque(), "Monde.heros_bloque() est faux pendant la scène")
	Input.action_press("droite")                   # Le joueur appuie sur → pendant la scène...
	for i in 15:
		await arbre().process_frame
	egal(h.case, DEPART, "Le héros a bougé pendant la scène")
	verifier(not h.en_mouvement, "Le héros marche pendant la scène")
	Input.action_release("droite")                          # Il lâche la touche.
	await _attendre(func(): return not c.en_cours, 3.0)
	verifier(h.tenter_pas(Vector2i.LEFT), "Le héros ne peut plus marcher après la scène")
	_remettre()


# "deplacer" : le personnage marche case par case et arrive EXACTEMENT à destination (plusieurs étapes de trajet).
func test_deplacer_arrive_a_destination() -> void:
	var monde: Monde = await _monde()
	var mira := monde.zone.get_node("Mira") as Pnj          # Mira.
	var c := _cinematique(monde)
	var cases_vues := []                           # Chaque case où elle pose le pied.
	mira.pas_fini.connect(func(): cases_vues.append(mira.case)) # (à chaque pas, on note sa case)
	await c.jouer([["deplacer", mira, [Vector2i(16, 10), Vector2i(16, 13)], 200.0], ["deplacer", "heros", [Vector2i(10, 12)]]]) # La scène (on attend qu'elle soit finie) :
	egal(mira.case, Vector2i(16, 13), "Mira n'est pas arrivée")
	egal(cases_vues.slice(0, 5), [Vector2i(18, 9), Vector2i(17, 9), Vector2i(16, 9), Vector2i(16, 10), Vector2i(16, 11)], "Mira ne passe pas par les bonnes cases (une à la fois)")
	verifier(not mira.en_mouvement, "Mira marche encore")
	verifier(mira.pas_imposes.is_empty(), "Il reste des pas imposés à Mira")
	egal(mira.vitesse, Pnj.VITESSE_PNJ, "Mira n'a pas retrouvé sa vitesse normale")
	egal(mira.position, Personnage.centre(Vector2i(16, 13)), "Mira n'est pas au centre de sa case")
	egal(monde.zone.occupants.get(Vector2i(16, 13)), mira, "Sa case d'arrivée n'est pas marquée occupée")
	egal(monde.heros.case, Vector2i(10, 12), "Le héros n'est pas arrivé")
	verifier(not mira.en_discussion, "Mira reste figée après la scène (elle ne reprend pas sa vie)")
	_remettre()


# Un fondu au noir (même laissé noir à la fin de la scène) : à la fin, l'image revient à la normale.
func test_le_fondu_revient_a_la_normale() -> void:
	var monde: Monde = await _monde()
	var c := _cinematique(monde)
	var noir := [-1.0]                             # L'opacité du voile juste après le fondu au noir.
	c.jouer([["fondu", "vers_noir", 0.3], ["appeler", func(): noir[0] = c.voile.color.a], ["flash", Color.WHITE, 0.2], ["texte_ecran", "Essai", 0.3]]) # Noir, puis flash et texte : la scène finit sur un écran noir.
	var a_la_fin := [-1.0, -1.0]                   # L'opacité du voile et du flash au moment où la scène rend la main.
	c.finie.connect(func(): a_la_fin[0] = c.voile.color.a; a_la_fin[1] = c.eclair.color.a) # (noté au moment exact où elle rend la main)
	var numero_voile := c.voile.get_instance_id()  # (Pour vérifier ensuite que le voile a bien été enlevé.)
	await _attendre(func(): return not c.en_cours, 4.0)
	egal(noir[0], 1.0, "Le fondu « vers_noir » ne rend pas l'écran tout noir")
	egal(a_la_fin[0], 0.0, "L'écran reste noir après la scène")
	egal(a_la_fin[1], 0.0, "Le flash reste à l'écran après la scène")
	egal(monde.voile.color.a, 0.0, "Le voile du monde est noir")
	await arbre().process_frame
	verifier(instance_from_id(numero_voile) == null, "Le voile de la scène n'a pas été enlevé")
	_remettre()


# Les bulles (« ! », « ? », « ... », « ♥ ») apparaissent au-dessus de la tête et s'en vont toutes seules.
func test_bulles_emote() -> void:
	var monde: Monde = await _monde()
	var mira := monde.zone.get_node("Mira") as Pnj          # Mira.
	for symbole in ["!", "?", "...", "♥"]:
		var c := _cinematique(monde)
		c.jouer([["emote", mira, symbole, 0.4]])            # Une bulle de 0,4 seconde.
		await arbre().process_frame
		var bulles := mira.get_children().filter(func(n): return n is BulleEmote) # Les bulles accrochées à Mira.
		egal(bulles.size(), 1, "Pas de bulle « %s » au-dessus de Mira" % symbole)
		if bulles.size() == 1:
			egal(bulles[0].symbole, symbole, "Mauvais symbole")
		await _attendre(func(): return not c.en_cours, 3.0)
		await arbre().process_frame
		egal(mira.get_children().filter(func(n): return n is BulleEmote).size(), 0, "La bulle « %s » ne disparaît pas" % symbole)
		c.queue_free()                                      # (Cette scène-là est finie : on la range.)
	_remettre()


# "dire" : la scène attend que le joueur ait fermé la boîte de dialogue.
func test_dire_attend_la_fin_du_dialogue() -> void:
	var monde: Monde = await _monde()
	var c := _cinematique(monde)
	c.jouer([["dire", "Mira", ["Bonjour !", "Ça va ?"]], ["attendre", 0.05]]) # Un dialogue de 2 répliques.
	for i in 20:
		await arbre().process_frame
	verifier(monde.dialogue.ouverte, "La boîte de dialogue ne s'ouvre pas")
	egal(monde.dialogue.nom.text, "Mira", "Mauvais nom dans la boîte")
	egal(c.journal.size(), 1, "La scène n'attend pas la fin du dialogue")
	monde.dialogue.fermer()                        # Le joueur a fini de lire.
	var finie: bool = await _attendre(func(): return not c.en_cours, 2.0)
	verifier(finie, "La scène ne continue pas après le dialogue")
	_remettre()


# Les effets de l'ouverture : la fissure s'ouvre, les sept lumières partent, et tout est enlevé à la fin.
func test_effets_du_ciel() -> void:
	var monde: Monde = await _monde()
	var c := _cinematique(monde)
	var etat := {}                                          # Ce qu'on observe pendant la scène.
	c.jouer([                                               # La scène des effets :
		["ciel_nocturne"],
		["ciel_se_fend", 0.3],
		["appeler", func(): etat["ouverture"] = c.effets.ouverture],
		["sept_lumieres", 1.3],
		["appeler", func(): etat["lumieres"] = c.effets._lumieres.size()],
		["appeler", func(): etat["eclatees"] = c.effets._lumieres.filter(func(l): return l["eclatee"]).size()],
	])
	var numero_effets := 0                         # Le numéro (identifiant) du ciel, pour savoir ensuite s'il existe encore.
	for i in 5:
		await arbre().process_frame
		if c.effets != null:
			numero_effets = c.effets.get_instance_id()      # (le numéro du ciel)
	await _attendre(func(): return not c.en_cours, 4.0)
	egal(etat.get("ouverture", 0.0), 1.0, "La fissure ne s'ouvre pas en entier")
	egal(etat.get("lumieres", 0), 7, "Il n'y a pas sept lumières")
	verifier(etat.get("eclatees", 0) >= 5, "Les lumières n'éclatent pas")
	await arbre().process_frame
	verifier(numero_effets != 0 and instance_from_id(numero_effets) == null, "Le ciel de l'ouverture reste à l'écran après la scène")
	_remettre()


# Un faux « Sons » pour vérifier les appels météo pendant une scène.
class _FauxSons:
	var appels: Array[String] = []                          # Les appels reçus dans l'ordre.
	func jouer_ambiance(nom: String, _v := 1.0) -> void:    # Note le début d'une ambiance.
		appels.append("jouer:" + nom)
	func arreter_ambiance(nom: String) -> void:             # Note l'arrêt d'une ambiance.
		appels.append("arreter:" + nom)
	func jouer_effet(nom: String, _v := 1.0, _h := 1.0) -> void:   # Note un effet (tonnerre).
		appels.append("effet:" + nom)


# (1) Interrompre une scène pendant "dire" ferme aussi la boîte de dialogue et libère le héros.
func test_arreter_pendant_dire_ferme_la_boite() -> void:
	var monde: Monde = await _monde()
	var c := _cinematique(monde)
	c.jouer([["dire", "Mira", ["Bonjour !", "Comment vas-tu ?"]], ["attendre", 0.2]])   # Scène bloquée sur une réplique.
	var ouverte: bool = await _attendre(func(): return monde.dialogue.ouverte, 2.0)   # On attend l'ouverture du dialogue.
	verifier(ouverte, "La boîte de dialogue ne s'est pas ouverte")
	c.arreter()                                             # Interruption nette de la scène.
	await arbre().process_frame
	verifier(not monde.dialogue.ouverte, "La boîte de dialogue reste ouverte après arreter()")
	verifier(not monde.heros_bloque(), "Le héros reste bloqué après arreter()")
	_remettre()


# (3) Pendant une scène, les éclairs et sons d'orage sont suspendus et passent sous la scène.
func test_orage_suspendu_pendant_une_scene() -> void:
	var monde: Monde = await _monde()
	var faux := _FauxSons.new()                             # Espionne les sons demandés par la météo.
	Meteo.sons_pour_test = faux
	Meteo.forcee = "orage"                                  # Force l'orage pour tout le test.
	var meteo := monde.zone.get_node("Meteo") as Meteo      # La météo du bac à sable.
	meteo.changer("orage")                                  # On applique l'orage tout de suite.
	meteo.avancement = 1.0
	meteo.actuel = Meteo.REGLAGES["orage"].duplicate()
	await arbre().process_frame
	meteo.declencher_eclair()                               # Un éclair démarre avant la scène.
	await arbre().process_frame
	var couche := meteo.get_node("CoucheEclair") as CanvasLayer   # La couche des éclairs.
	verifier(couche.layer < Cinematique.COUCHE_EFFETS, "CoucheEclair (%d) passe au-dessus de la scène" % couche.layer)
	var c := _cinematique(monde)
	c.jouer([["ciel_nocturne"], ["attendre", 0.3]])         # Une scène de type ouverture.
	await arbre().process_frame
	await arbre().process_frame
	egal(meteo.eclair, 0.0, "L'éclair reste actif pendant la scène")
	egal(meteo._voile_eclair.color.a, 0.0, "Le flash d'éclair passe par-dessus la scène")
	verifier("arreter:orage" in faux.appels, "L'ambiance d'orage n'est pas coupée pendant la scène")
	await _attendre(func(): return not c.en_cours, 3.0)     # On attend la fin de la scène.
	await arbre().process_frame
	verifier(faux.appels.count("jouer:orage") >= 2, "L'ambiance d'orage ne reprend pas après la scène")
	Meteo.forcee = ""                                       # On enlève la météo forcée.
	Meteo.sons_pour_test = null                             # Nettoyage du faux Sons.
	_remettre()


# (4) "camera_suivre" au début d'une scène glisse en douceur au lieu de téléporter la caméra.
func test_camera_suivre_glisse_en_douceur() -> void:
	var monde: Monde = await _monde()
	var mira := monde.zone.get_node("Mira") as Pnj          # Mira est loin du héros.
	var cible_mira := mira.global_position + Cinematique.DECALAGE_TETE   # Le point visé sur Mira.
	var apres := [999.0]                                    # Distance restante juste après camera_suivre.
	var c := _cinematique(monde)
	c.jouer([["camera_suivre", mira], ["appeler", func(): apres[0] = c._point_vise.distance_to(cible_mira)]])   # Suit Mira dès le début.
	await arbre().process_frame
	await arbre().process_frame
	verifier(c._point_vise.distance_to(cible_mira) > 10.0, "La caméra s'est téléportée sur Mira au lieu de glisser")
	await _attendre(func(): return not c.en_cours, 3.0)     # On attend la fin du glissement.
	verifier(apres[0] < 2.0, "La caméra n'a pas atteint Mira après le glissement")
	_remettre()


# (5) Au retour sur le héros (_rendre_la_main), la caméra ne se décale pas de 16 px vers ses pieds.
func test_retour_camera_heros_sans_decalage() -> void:
	var monde: Monde = await _monde()
	var cible_heros := monde.heros.global_position + Cinematique.DECALAGE_TETE   # Le milieu du corps du héros.
	var c := _cinematique(monde)
	c.jouer([["camera_heros", 0.05]])                       # Revient sur le héros puis rend la main.
	var pret := false                                       # Vrai dès que camera_heros a fini.
	var decalage_max := 0.0                                 # Plus grand écart observé pendant _rendre_la_main().
	while c.en_cours:
		if c._cible_suivie == monde.heros:                  # La caméra suit déjà le héros...
			pret = true                                     # ... l'étape suivante est _rendre_la_main().
		elif pret:                                          # Pendant _rendre_la_main() :
			decalage_max = maxf(decalage_max, c._point_vise.distance_to(cible_heros))
		await arbre().process_frame
	verifier(decalage_max < 1.0, "La caméra s'est décalée au retour sur le héros (%.1f px)" % decalage_max)
	_remettre()


# (6) La scène d'ouverture joue les bruitages, agrandit « Pardonnez-nous. », retarde la musique du matin et omet « ! » sans témoin.
func test_ouverture_sons_texte_et_matin() -> void:
	var etapes := ScenesHistoire.ouverture("")
	var noms := etapes.map(func(e): return e[0])
	verifier(noms.has("son") and noms.has("musique"), "L'ouverture doit piloter son et musique")
	var a_exclamation := false
	for e in etapes:
		if e[0] == "emote" and e[2] == "!":
			a_exclamation = true
	verifier(not a_exclamation, "L'ouverture sans témoin ne doit pas jouer d'emote « ! »")
	var idx_matin_musique := -1
	var idx_texte_matin := -1
	for i in etapes.size():
		if etapes[i][0] == "texte_ecran" and "Valcreux" in str(etapes[i][1]):
			idx_texte_matin = i
		if etapes[i][0] == "ensemble":
			for sous in etapes[i][1]:
				if sous[0] == "musique" and str(sous[1]) != "":
					idx_matin_musique = i
	verifier(idx_texte_matin >= 0 and idx_matin_musique > idx_texte_matin, "La musique du matin doit démarrer au fondu d'image, après « Valcreux, au matin. »")
