# test_meteo.gd : LA MÉTÉO et LA SAISON (jeu/monde/meteo.gd), essayées au bac à sable « Météo et saisons »
# (F2, puis la sortie en haut à droite du village d'essai).
# On vérifie : le temps tiré par jour (probabilités, 1er jour clair, lisière plus brumeuse) ; le changement en
# FONDU ; la lumière (plus grise, plus sombre, mais pas trop la nuit) et les ombres qui pâlissent ; pas de pluie
# dessinée DEDANS ; l'éclair (flash puis tonnerre décalé) ; les feuilles (près des arbres, seulement en fin d'été) ;
# les villageois qui s'abritent (sauf ceux qui travaillent ou ont une quête) ; les sons ; le bac à sable et les cartes.

extends TestBase


# Un faux « Sons » : il note les appels (pour vérifier que la météo demande les bons sons).
class FauxSons:
	var appels: Array[String] = []                               # Les appels reçus, dans l'ordre.
	func jouer_ambiance(nom: String, _volume := 1.0) -> void:    # (comme Sons.jouer_ambiance)
		appels.append("jouer:" + nom)
	func arreter_ambiance(nom: String) -> void:                  # (comme Sons.arreter_ambiance)
		appels.append("arreter:" + nom)
	func jouer_effet(nom: String, _volume := 1.0, _hauteur := 1.0) -> void:   # (comme Sons.jouer_effet)
		appels.append("effet:" + nom)


var _sauve := []                                                 # L'état d'avant le test (rendu à la fin).


# Garde l'état du jeu (horloge, météo) avant un test.
func _garder() -> void:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause, Meteo.forcee, Meteo.saison]
	Horloge.en_pause = true                                      # (l'horloge ne bouge pas toute seule pendant le test)


# Rend l'état du jeu comme avant le test.
func _rendre() -> void:
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]
	Meteo.forcee = _sauve[3]
	Meteo.saison = _sauve[4]
	Meteo.sons_pour_test = null


# Une petite carte AVEC la météo (dehors ou dedans), ajoutée au jeu. Sa météo ne tourne pas toute seule : le test
# appelle lui-même _process avec la durée voulue.
func _zone_meteo(dehors := true, avec_ombres := false) -> Zone:
	var zone := Zone.new()                                       # Une carte vide...
	zone.meteo = "village"                                       # ... avec la météo (à régler AVANT de l'ajouter),
	zone.exterieur = dehors                                      # ... dehors ou dedans,
	zone.ombres = avec_ombres                                    # ... avec ou sans ombres.
	var sol := TileMapLayer.new()                                # Un sol d'herbe (il donne la taille de la carte).
	sol.name = "Sol"
	sol.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	for x in 20:
		for y in 12:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(21, 11))
	zone.add_child(sol)
	lanceur.add_child(zone)                                      # Dans le jeu (cela crée le nœud de la météo).
	_meteo(zone).set_process(false)                              # (c'est le test qui fait avancer le temps)
	return zone


# La météo d'une carte.
func _meteo(zone: Zone) -> Meteo:
	return zone.get_node("Meteo") as Meteo


# Fait avancer la météo de "secondes", par petites images de 0,05 s.
func _avancer(m: Meteo, secondes: float) -> void:
	for i in int(secondes / 0.05):
		m._process(0.05)


# ------------------------------------------------------------------ LE TEMPS DU JOUR

# Le temps est tiré une fois par jour : toujours le même pour le même jour, le 1er jour est clair,
# et sur beaucoup de jours, chaque temps sort à peu près aussi souvent que ses chances.
func test_tirage_par_jour_et_probabilites() -> void:
	egal(Meteo.temps_du_jour(1), "clair", "Le 1er jour (prologue) doit être clair")
	egal(Meteo.temps_du_jour(17), Meteo.temps_du_jour(17), "Le même jour doit donner le même temps")
	var compte := {}                                             # Combien de fois chaque temps sort (sur 3000 jours).
	for j in range(2, 3002):
		var t := Meteo.temps_du_jour(j, "village", "fin_ete")
		compte[t] = compte.get(t, 0) + 1
	var p := Meteo.probas("village", "fin_ete")                  # Les chances voulues (sur 100).
	for t in Meteo.TEMPS:
		var vu := float(compte.get(t, 0)) / 3000.0 * 100.0       # En pour cent.
		verifier(absf(vu - float(p[t])) < 4.0, "« %s » sort %.1f %% du temps au lieu de %d %%" % [t, vu, p[t]])
	var changements := 0                                         # Le temps change bien d'un jour à l'autre.
	for j in range(2, 40):
		if Meteo.temps_du_jour(j) != Meteo.temps_du_jour(j + 1):
			changements += 1
	verifier(changements > 10, "Le temps ne change presque jamais d'un jour à l'autre (%d fois)" % changements)


# La lisière a plus de brouillard que le village ; et le temps reste cohérent (même tirage) d'une carte à l'autre.
func test_lisiere_plus_brumeuse_et_cartes_coherentes() -> void:
	var brume_village := 0
	var brume_lisiere := 0
	var pareil_champs := 0
	for j in range(2, 1002):
		brume_village += 1 if Meteo.temps_du_jour(j, "village") == "brouillard" else 0
		brume_lisiere += 1 if Meteo.temps_du_jour(j, "lisiere") == "brouillard" else 0
		pareil_champs += 1 if Meteo.temps_du_jour(j, "champs") == Meteo.temps_du_jour(j, "village") else 0
	verifier(brume_lisiere > brume_village * 1.5, "La lisière n'a pas plus de brouillard (%d contre %d au village)" % [brume_lisiere, brume_village])
	egal(pareil_champs, 1000, "Les champs et le village n'ont pas le même temps le même jour")
	egal(Meteo.SAISONS.size(), 5, "Les saisons prévues (printemps, été, fin d'été, automne, hiver)")
	for s in Meteo.SAISONS:                                      # Chaque saison a ses probabilités (pour plus tard).
		verifier(Meteo.PROBAS.has(s), "La saison « %s » n'a pas de probabilités" % s)


# La touche de test (F11) passe d'un temps forcé au suivant, puis revient au hasard.
func test_forcer_suivant() -> void:
	_garder()
	Meteo.forcee = ""
	var vus: Array[String] = []
	for i in 6:
		vus.append(Meteo.forcer_suivant())
	egal(vus, ["clair", "nuageux", "pluie", "brouillard", "orage", ""] as Array[String], "L'ordre de la touche F11")
	Meteo.forcee = "pluie"
	egal(Meteo.temps_actuel("village"), "pluie", "Le temps forcé n'est pas pris")
	_rendre()


# ------------------------------------------------------------------ LE CHANGEMENT EN FONDU

# Quand le temps change, la pluie arrive en douceur (fondu de plusieurs secondes), pas d'un coup.
func test_changement_en_fondu() -> void:
	_garder()
	Meteo.forcee = "clair"
	var zone := _zone_meteo()
	var m := _meteo(zone)
	egal(m.temps_visible(), "clair", "En arrivant, le temps doit être tout de suite le bon")
	egal(m.gouttes.size(), 0, "Pas de gouttes par temps clair")
	Meteo.forcee = "pluie"                                       # La pluie commence...
	_avancer(m, 1.0)                                             # ... 1 seconde plus tard :
	egal(m.temps_visible(), "fondu", "Le changement doit être un fondu")
	verifier(m.gouttes.size() > 0 and m.gouttes.size() < Meteo.GOUTTES_NORMALES / 2, "Après 1 s, la pluie doit commencer à peine (%d gouttes)" % m.gouttes.size())
	var gris_milieu: float = m.actuel["gris"]
	verifier(gris_milieu > 0.0 and gris_milieu < Meteo.REGLAGES["pluie"]["gris"], "La lumière doit griser petit à petit (%.2f)" % gris_milieu)
	_avancer(m, Meteo.DUREE_FONDU)                               # Après le fondu :
	egal(m.temps_visible(), "pluie", "Après le fondu, il doit pleuvoir")
	egal(m.gouttes.size(), Meteo.GOUTTES_NORMALES, "Le nombre de gouttes d'une pluie normale")
	verifier(Meteo.DUREE_FONDU >= 3.0, "Le fondu doit durer plusieurs secondes (%.1f s)" % Meteo.DUREE_FONDU)
	verifier(not m.eclaboussures.is_empty(), "Les gouttes doivent faire des éclaboussures au sol")
	zone.free()
	_rendre()


# ------------------------------------------------------------------ LA LUMIÈRE ET LES OMBRES

# Par temps de pluie : plus gris et plus sombre, mais pas trop (lisible) ; la nuit, encore moins assombri.
# Les ombres pâlissent par temps couvert.
func test_lumiere_et_ombres() -> void:
	_garder()
	Meteo.forcee = "clair"
	var zone := _zone_meteo(true, true)
	var m := _meteo(zone)
	var jour := Color.WHITE                                      # La lumière du plein jour (horloge.gd).
	var nuit := Color(0.32, 0.34, 0.58)                          # La lumière de la nuit.
	var clair_jour := m.teinter(jour).get_luminance()
	Meteo.forcee = "pluie"
	_avancer(m, Meteo.DUREE_FONDU + 0.5)
	var pluie_jour := m.teinter(jour)
	verifier(pluie_jour.get_luminance() < clair_jour * 0.9, "La pluie n'assombrit pas (%.2f contre %.2f)" % [pluie_jour.get_luminance(), clair_jour])
	verifier(pluie_jour.get_luminance() > 0.7, "La pluie assombrit trop en plein jour (%.2f)" % pluie_jour.get_luminance())
	var ecart_couleur := maxf(absf(pluie_jour.r - pluie_jour.b), absf(m.teinter(Color(1, 0.72, 0.55)).r - m.teinter(Color(1, 0.72, 0.55)).b))
	verifier(ecart_couleur < 0.3, "Le coucher de soleil sous la pluie doit être plus gris")
	var nuit_pluie := m.teinter(nuit).get_luminance()
	verifier(nuit_pluie > nuit.get_luminance() * 0.85, "La nuit sous la pluie est trop sombre (%.2f contre %.2f)" % [nuit_pluie, nuit.get_luminance()])
	var ombres := zone.get_node("Ombres") as CanvasItem
	verifier(ombres.modulate.a < 0.5, "Les ombres ne pâlissent pas sous la pluie (%.2f)" % ombres.modulate.a)
	Meteo.forcee = "clair"
	_avancer(m, Meteo.DUREE_FONDU + 0.5)
	verifier(ombres.modulate.a > 0.95, "Les ombres ne reviennent pas par temps clair (%.2f)" % ombres.modulate.a)
	zone.free()
	_rendre()


# ------------------------------------------------------------------ DEDANS

# Dans une maison : pas de pluie dessinée, pas de brume, pas de feuilles, pas de flash d'éclair.
func test_pas_de_pluie_dessinee_dedans() -> void:
	_garder()
	Meteo.forcee = "orage"
	var zone := _zone_meteo(false)
	Decor.poser(zone, "chene", Vector2i(5, 6), 0)                # (même avec un arbre : pas de feuilles dedans)
	var m := _meteo(zone)
	_avancer(m, 3.0)
	m.declencher_eclair()
	_avancer(m, 0.05)
	egal(m.gouttes.size(), 0, "Il pleut DANS la maison")
	egal(m.eclaboussures.size(), 0, "Des éclaboussures DANS la maison")
	egal(m.feuilles.size(), 0, "Des feuilles tombent DANS la maison")
	egal(m._voile_eclair.color.a, 0.0, "Le flash de l'éclair se voit DANS la maison")
	zone.free()
	_rendre()


# ------------------------------------------------------------------ L'ORAGE

# Pendant l'orage : des éclairs de temps en temps (flash bref qui éclaire tout), puis le tonnerre, décalé.
func test_eclair_et_tonnerre() -> void:
	_garder()
	var faux := FauxSons.new()
	Meteo.sons_pour_test = faux
	Meteo.forcee = "orage"
	var zone := _zone_meteo()
	var m := _meteo(zone)
	var sans_eclair := m.teinter(Color.WHITE).get_luminance()
	var vu_flash := false
	for i in int(Meteo.ECLAIR_MAX * 2.0 / 0.05):                 # On attend un éclair (au plus 2 fois le délai maximum).
		m._process(0.05)
		if m.eclair > 0.9:
			vu_flash = true
			break
	verifier(vu_flash, "Aucun éclair pendant l'orage")
	verifier(m.teinter(Color.WHITE).get_luminance() > sans_eclair + 0.1, "L'éclair n'éclaire pas l'écran")
	verifier(m._voile_eclair.color.a > 0.1, "Pas de flash blanc par-dessus l'écran")
	verifier(m._voile_eclair.color.a <= 0.4, "Le flash est trop fort (pas fatigant : au plus 0,4)")
	_avancer(m, 0.5)                                             # Une demi-seconde après le flash :
	verifier(not "effet:tonnerre" in faux.appels, "Le tonnerre doit venir APRÈS l'éclair (au moins 0,5 s), pas en même temps")
	egal(m.eclair, 0.0, "L'éclair doit durer une fraction de seconde")
	_avancer(m, Meteo.TONNERRE_APRES.y)
	verifier("effet:tonnerre" in faux.appels, "Pas de tonnerre après l'éclair")
	verifier("jouer:orage" in faux.appels, "Pas d'ambiance d'orage demandée à Sons")
	verifier(Meteo.ECLAIR_MIN >= 5.0, "Les éclairs sont trop fréquents (pas fatigant)")
	zone.free()
	_rendre()


# ------------------------------------------------------------------ LES SONS

# La météo demande la pluie à Sons, puis l'arrête quand il fait beau ; sans Sons, rien ne plante.
func test_sons_de_la_meteo() -> void:
	_garder()
	var faux := FauxSons.new()
	Meteo.sons_pour_test = faux
	Meteo.forcee = "clair"
	var zone := _zone_meteo()
	var m := _meteo(zone)
	Meteo.forcee = "pluie"
	m._process(0.05)
	verifier("jouer:pluie" in faux.appels, "La pluie ne demande pas son ambiance à Sons (%s)" % [faux.appels])
	Meteo.forcee = "clair"
	m._process(0.05)
	verifier("arreter:pluie" in faux.appels, "La pluie ne s'arrête pas quand il fait beau (%s)" % [faux.appels])
	zone.free()
	_rendre()


# ------------------------------------------------------------------ LES FEUILLES (saison)

# En fin d'été : quelques feuilles tombent PRÈS des arbres (pas partout, pas trop) ; pas en hiver ; pas d'un sapin.
func test_feuilles_pres_des_arbres() -> void:
	_garder()
	Meteo.forcee = "clair"
	Meteo.saison = "fin_ete"
	var zone := _zone_meteo()
	var chene := Decor.poser(zone, "chene", Vector2i(6, 6), 0)
	var m := _meteo(zone)
	var plus := 0                                                # Le plus de feuilles vues en même temps.
	var loin := 0                                                # Les feuilles trop loin de l'arbre.
	for i in 300:                                                # 15 secondes.
		m._process(0.05)
		plus = maxi(plus, m.feuilles.size())
		for f in m.feuilles:
			if absf(f["ou"].x - chene.position.x) > 90.0 or f["ou"].y > chene.position.y + 40.0:
				loin += 1
	verifier(plus >= 2, "Presque aucune feuille ne tombe (%d au plus)" % plus)
	verifier(plus <= Meteo.FEUILLES_MAX, "Trop de feuilles en même temps (%d)" % plus)
	egal(loin, 0, "Des feuilles tombent loin de l'arbre")
	var couleurs_ok := m.feuilles.all(func(f): return f["couleur"] in Meteo.COULEURS_FEUILLES)
	verifier(couleurs_ok, "Les feuilles ne sont pas jaunes ou orangées")
	var teinte := m.teinter(Color.WHITE)
	verifier(teinte.r > teinte.b and teinte.b > 0.9, "La lumière de fin d'été doit être très légèrement plus chaude (%s)" % teinte)
	Meteo.saison = "hiver"                                       # L'hiver : plus de nouvelles feuilles.
	m.feuilles.clear()
	_avancer(m, 5.0)
	egal(m.feuilles.size(), 0, "Des feuilles tombent en hiver")
	zone.free()
	Meteo.saison = "fin_ete"                                     # Un sapin seul : pas de feuilles.
	var zone2 := _zone_meteo()
	Decor.poser(zone2, "sapin", Vector2i(6, 8), 0)
	var m2 := _meteo(zone2)
	_avancer(m2, 6.0)
	egal(m2.feuilles.size(), 0, "Un sapin perd des feuilles")
	zone2.free()
	_rendre()


# ------------------------------------------------------------------ LES VILLAGEOIS S'ABRITENT

# Un villageois qui FLÂNE rentre chez lui sous la pluie (et ressort quand elle s'arrête) ;
# celui qui TRAVAILLE reste ; celui qui a une QUÊTE en cours reste aussi (on ne casse pas la quête).
func test_villageois_s_abritent() -> void:
	_garder()
	Horloge.heure = 10.0
	Meteo.forcee = "clair"
	var zone := _zone_meteo()
	var maison := Maison.new()                                   # La maison des villageois.
	maison.name = "MaisonEssai"
	maison.largeur = 4
	maison.porte_colonne = 1
	maison.porte_ouvrable = false
	maison.position = Vector2(2, 4) * Personnage.TAILLE_CASE
	zone.add_child(maison)
	var flaneur := _villageois(zone, "Flâneur", Vector2i(10, 8), "flaner")
	var ouvrier := _villageois(zone, "Ouvrier", Vector2i(14, 8), "aller")
	var questeur := _villageois(zone, "Questeur", Vector2i(12, 10), "flaner")
	Emotes.changer_marqueur("Questeur", "mission")               # Il a une quête à donner.
	verifier(not flaneur.doit_s_abriter(flaneur.etape), "Par temps clair, le flâneur ne doit pas rentrer")
	Meteo.forcee = "pluie"                                       # Il pleut !
	for p in [flaneur, ouvrier, questeur]:
		p._vivre_selon_horaire(0.05)
	verifier(flaneur.a_l_abri, "Sous la pluie, le flâneur ne rentre pas chez lui")
	egal(flaneur._maison_visee, maison, "Le flâneur ne va pas vers SA maison")
	egal(flaneur._but, maison.case_porte(), "Le flâneur ne marche pas vers sa porte")
	verifier(not ouvrier.a_l_abri, "Celui qui travaille ne doit pas quitter son travail")
	verifier(not questeur.a_l_abri, "Celui qui a une quête en cours ne doit pas rentrer (quête cassée)")
	Meteo.forcee = "clair"                                       # La pluie s'arrête : il ressort flâner.
	flaneur._vivre_selon_horaire(0.05)
	verifier(not flaneur.a_l_abri, "Après la pluie, le flâneur reste chez lui")
	egal(flaneur._action, "flaner", "Après la pluie, le flâneur ne reprend pas sa flânerie")
	Emotes.changer_marqueur("Questeur", "")
	zone.free()
	_rendre()


# En arrivant sur une carte où il pleut, le flâneur est DÉJÀ chez lui (comme dans Stardew Valley).
func test_villageois_deja_a_l_abri_en_arrivant() -> void:
	_garder()
	Horloge.heure = 10.0
	Meteo.forcee = "pluie"
	var zone := _zone_meteo()
	var maison := Maison.new()
	maison.name = "MaisonEssai"
	maison.largeur = 4
	maison.porte_colonne = 1
	maison.porte_ouvrable = false
	maison.position = Vector2(2, 4) * Personnage.TAILLE_CASE
	zone.add_child(maison)
	var flaneur := _villageois(zone, "Flâneur", Vector2i(10, 8), "flaner")
	egal(flaneur.dedans, maison, "Sous la pluie, le flâneur devrait déjà être chez lui en arrivant")
	verifier(not flaneur.visible, "Le flâneur à l'abri ne doit pas se voir dehors")
	zone.free()
	_rendre()


# Un villageois de test : il dort dans « MaisonEssai » et, de 6 h à 21 h, flâne ou travaille près de sa case.
func _villageois(zone: Zone, nom: String, c: Vector2i, action: String) -> Pnj:
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.horaire = [[0.0, "MaisonEssai", "dormir"], [6.0, c, action], [21.0, "MaisonEssai", "dormir"]]
	ajouter(zone, p, c)
	return p


# ------------------------------------------------------------------ LE BAC À SABLE ET LES CARTES

# Le village d'essai mène au bac à sable « Météo et saisons » (aller et retour), qui a des arbres et des villageois ;
# ses touches forcent la météo ; et Valcreux, les champs, la lisière et les intérieurs ont la météo.
func test_bac_a_sable_et_cartes() -> void:
	_garder()
	var village: VillageEssai = load(VillageEssai.CHEMIN).instantiate()
	lanceur.add_child(village)
	var sortie := village.get_node_or_null("VersMeteo") as Sortie
	verifier(sortie != null and sortie.zone_cible == VillageEssai.METEO, "Le village d'essai n'a pas de sortie vers la météo")
	verifier(village.est_libre(VillageEssai.RETOUR_METEO), "La case de retour depuis la météo est prise")
	if sortie:
		verifier(sortie.cases.grow(1).has_point(VillageEssai.RETOUR_METEO) and not sortie.contient(VillageEssai.RETOUR_METEO), "Le retour n'est pas juste à côté de la sortie")
	verifier(VillageEssai.NOM_METEO in village.texte_accueil(), "Le panneau d'accueil ne cite pas « Météo et saisons »")
	village.free()
	var bac: Zone = load(VillageEssai.METEO).instantiate()
	lanceur.add_child(bac)
	verifier(bac.get_node_or_null("Meteo") != null, "Le bac à sable n'a pas de météo")
	var retour: Sortie = null
	for s in bac.get_children():
		if s is Sortie and s.zone_cible == VillageEssai.CHEMIN:
			retour = s
	verifier(retour != null and retour.case_arrivee == VillageEssai.RETOUR_METEO, "Le bac à sable ne ramène pas au village d'essai")
	egal(bac.get_children().filter(func(n): return n is Pnj).size(), 3, "Le bac à sable doit avoir 3 villageois")
	verifier(bac.get_children().filter(func(n): return n is Decor and n.type in Meteo.ARBRES_A_FEUILLES).size() >= 4, "Le bac à sable doit avoir des arbres")
	var touche := InputEventKey.new()                            # La touche 3 force la pluie.
	touche.keycode = KEY_3
	touche.pressed = true
	bac._unhandled_input(touche)
	egal(Meteo.forcee, "pluie", "La touche 3 du bac à sable ne force pas la pluie")
	bac.free()
	egal(Meteo.forcee, "", "En quittant le bac à sable, la météo forcée doit être oubliée")
	for chemin in ["res://jeu/cartes/valcreux/valcreux.gd", "res://jeu/cartes/valcreux/champs.gd", "res://jeu/cartes/valcreux/lisiere.gd", "res://jeu/cartes/valcreux/interieurs/interieur.gd"]:
		var texte := FileAccess.get_file_as_string(chemin)
		verifier("\tmeteo = \"" in texte, "%s n'active pas la météo" % chemin.get_file())
	_rendre()
