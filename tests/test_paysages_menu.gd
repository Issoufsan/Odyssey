# test_paysages_menu.gd : tests de la table des paysages du menu (paysages_menu.gd) et du décor vivant (paysage_vivant.gd).
# Vérifie :
#   - aucune sauvegarde : hasard entre B (maison d'Aldren) et C (crypte endormie), jamais le héros ;
#   - avec sauvegarde : lieu, heure, météo, mission facultative, et les 3 variantes (équipe, héros seul, paysage seul) ;
#   - lieu inconnu ou sauvegarde abîmée : repli sûr sans erreur ;
#   - les 4 lieux demandés (village, champs, forêt, camp la nuit) et le dessin vivant avec Decor, Lumiere et Meteo.

extends TestBase   # La base des tests (verifier, egal...).

const PaysagesMenu := preload("res://jeu/interface/paysages_menu.gd")   # (évite d'attendre le scan de l'éditeur)
const PaysageVivant := preload("res://jeu/interface/paysage_vivant.gd")   # (évite d'attendre le scan de l'éditeur)


# Construit une fausse sauvegarde complète pour les tests sans toucher aux vraies parties.
func _sauvegarde(chemin_zone: String, nom_zone: String, heure: float, meteo_forcee: String, compagnons := {}, look: ApparenceHeros = null) -> Dictionary:
	var app := {}
	if look != null:
		app = {"choix": look.choix.duplicate(true)}
	return {
		"version": 1,
		"zone": {"chemin": chemin_zone, "nom": nom_zone, "donjon": false},
		"horloge": {"jour": 2, "heure": heure},
		"meteo": {"saison": "fin_ete", "forcee": meteo_forcee, "graine": 1271},
		"apparence": app,
		"objets": {"compagnons": compagnons},
		"quetes": {"etats": {}},
	}


# Point 3 : le tableau de données contient les 4 lieux (village, champs, forêt, camp la nuit) et les champs attendus.
func test_tableau_des_paysages_complet() -> void:
	var ids := PaysagesMenu.PAYSAGES.map(func(e: Dictionary): return str(e.get("id", "")))
	for attendu in ["maison_aldren", "crypte_endormie", "village", "champs", "foret", "camp_nuit"]:
		verifier(attendu in ids, "Le tableau PAYSAGES doit contenir « %s »" % attendu)
	for entree in PaysagesMenu.PAYSAGES:
		for cle in ["lieux", "mission", "decor", "lumiere", "place_menu"]:
			verifier(entree.has(cle), "L'entrée « %s » doit déclarer « %s »" % [entree.get("id", "?"), cle])


# Point 2 (sans sauvegarde) : tirage entre B (maison d'Aldren) et C (crypte endormie), jamais le héros.
func test_premier_lancement_entre_b_et_c_sans_heros() -> void:
	var vus := {}
	var rng := RandomNumberGenerator.new()
	for graine in range(1, 30):
		rng.seed = graine
		var cfg := PaysagesMenu.choisir_premier_lancement(rng)
		var id := str(cfg["paysage"].get("id", ""))
		verifier(id in ["maison_aldren", "crypte_endormie"], "Premier lancement inattendu : « %s »" % id)
		egal(cfg["variante"], "paysage", "Jamais le héros au premier lancement")
		verifier(cfg["apparence"] == null, "Aucune apparence de héros au premier lancement")
		verifier((cfg["compagnons"] as Array).is_empty(), "Aucun compagnon au premier lancement")
		vus[id] = true
	verifier(vus.has("maison_aldren") and vus.has("crypte_endormie"), "Les deux écrans B et C doivent pouvoir sortir au hasard")


# Point 2 & 3 (avec sauvegarde) : choix selon le lieu, l'heure et la météo.
func test_choix_selon_lieu_heure_et_meteo() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var cfg_v := PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/valcreux.tscn", "Valcreux", 8.5, "clair"), rng)
	egal(cfg_v["decor"], "village", "Valcreux doit choisir le décor village")
	egal(cfg_v["place_menu"], "gauche", "Valcreux place le menu à gauche")
	egal(cfg_v["meteo"], "clair", "La météo de la sauvegarde doit être reprise")
	egal(cfg_v["est_nuit"], false, "8 h 30 est de jour")

	var cfg_c := PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/champs.tscn", "Champs et moulin", 14.0, "nuageux"), rng)
	egal(cfg_c["decor"], "champs", "Champs doit choisir le décor champs")
	egal(cfg_c["meteo"], "nuageux", "La météo nuageuse doit être reprise")

	var cfg_f := PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/lisiere.tscn", "La Lisière", 16.0, "pluie"), rng)
	egal(cfg_f["decor"], "foret", "La Lisière de jour doit choisir le décor forêt")
	egal(cfg_f["meteo"], "pluie", "La pluie de la sauvegarde doit être reprise")

	var cfg_camp := PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/camp.tscn", "Campement", 22.5, "clair"), rng)
	egal(cfg_camp["decor"], "camp_nuit", "Un camp la nuit doit choisir camp_nuit")
	egal(cfg_camp["place_menu"], "droite", "Le camp la nuit doit placer le menu à droite")
	egal(cfg_camp["est_nuit"], true, "22 h 30 est de nuit")

	var mission_entree := {"id": "test_mission", "premier_lancement": false, "lieux": ["valcreux"], "mission": "chapeau_lena", "decor": "champs", "lumiere": {"type": "horloge"}, "place_menu": "gauche", "moment": "", "autorise_heros": true}
	var liste_test: Array[Dictionary] = [mission_entree, PaysagesMenu._entree_par_id("village")]
	var actifs := PaysagesMenu._missions_actives(_sauvegarde("res://jeu/cartes/valcreux/valcreux.tscn", "Valcreux", 9.0, "clair"))
	egal(actifs, [], "Sans quête en cours, aucune mission active")
	var d_quete := _sauvegarde("res://jeu/cartes/valcreux/valcreux.tscn", "Valcreux", 9.0, "clair")
	d_quete["quetes"] = {"etats": {"chapeau_lena": {"etape": 0, "terminee": false}}}
	actifs = PaysagesMenu._missions_actives(d_quete)
	egal(actifs, ["chapeau_lena"], "La quête en cours doit être détectée comme mission active")
	verifier(liste_test[0]["mission"] in actifs, "Une entrée de PAYSAGES liée à cette mission devient prioritaire")


# Point 2 : les 3 variantes (équipe, héros seul, paysage seul) sortent au hasard avec le vrai look et les compagnons.
func test_trois_variantes_heros_compagnons_et_paysage() -> void:
	var look := ApparenceHeros.par_defaut()
	look.choix["coiffure"] = 7
	look.construire()
	var comps := {
		"Lysa": {"pv": 40, "attend": false, "voyage": true},
		"Jin": {"pv": 35, "attend": false, "voyage": true},
		"Sept": {"pv": 30, "attend": true, "voyage": false},
	}
	var d := _sauvegarde("res://jeu/cartes/valcreux/valcreux.tscn", "Valcreux", 9.0, "clair", comps, look)
	d["quetes"] = {"etats": {"chapeau_lena": {"etape": 1, "terminee": false}}}
	var vus := {}
	var rng := RandomNumberGenerator.new()
	for graine in range(1, 50):
		rng.seed = graine
		var cfg := PaysagesMenu.choisir_depuis_sauvegarde(d, rng)
		var v := str(cfg["variante"])
		vus[v] = true
		if v == "equipe":
			verifier(cfg["apparence"] is ApparenceHeros, "La variante équipe doit garder le look du héros")
			egal((cfg["apparence"] as ApparenceHeros).choix.get("coiffure"), 7, "Le look enregistré du héros doit être conservé")
			egal(cfg["compagnons"], ["Lysa", "Jin"], "Seuls les compagnons actifs du moment doivent être posés")
		elif v == "heros":
			verifier(cfg["apparence"] is ApparenceHeros, "La variante héros seul doit garder le look du héros")
			verifier((cfg["compagnons"] as Array).is_empty(), "La variante héros seul ne doit pas poser les compagnons")
		elif v == "paysage":
			verifier(cfg["apparence"] == null, "La variante paysage seul ne doit pas poser le héros")
			verifier((cfg["compagnons"] as Array).is_empty(), "La variante paysage seul ne doit pas poser de compagnons")
	verifier(vus.has("equipe") and vus.has("heros") and vus.has("paysage"), "Les 3 variantes doivent toutes pouvoir être tirées (%s)" % str(vus.keys()))


# Point 2 (repli sûr) : lieu inconnu ou sauvegarde abîmée -> jamais d'erreur, toujours une image valide.
func test_lieu_inconnu_et_sauvegarde_abimee() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 10
	var inconnu := PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/donjon_inconnu.tscn", "Caverne perdue", 11.0, "clair"), rng)
	egal(inconnu["decor"], "village", "Un lieu inconnu doit se replier sur une image qui marche toujours")

	var abimee := {
		"version": 1,
		"zone": 42,
		"horloge": "pas_une_heure",
		"meteo": {"forcee": "meteorite", "saison": "inconnue"},
		"apparence": {"choix": "casse"},
		"objets": {"compagnons": "invalide", "invites": 123},
		"quetes": "abime",
	}
	var cfg_abimee := PaysagesMenu.choisir_depuis_sauvegarde(abimee, rng)
	verifier(str(cfg_abimee.get("decor", "")) != "", "Une sauvegarde abîmée doit toujours produire un décor valide")
	verifier(str(cfg_abimee.get("meteo", "")) in Meteo.TEMPS, "Une météo inconnue doit retomber sur un temps valide")

	var cfg_vide := PaysagesMenu.choisir_depuis_sauvegarde({}, rng)
	verifier(str(cfg_vide.get("decor", "")) != "", "Une sauvegarde vide doit produire un décor valide")


# Point 1 & blocs communs : chaque décor se construit sans erreur, anime ses éléments et réutilise Lumiere / Meteo / Apparence.
func test_construction_tous_decors_vivants_et_blocs_communs() -> void:
	var sauve_forcee := Meteo.forcee
	var sauve_heure := Horloge.heure
	var sauve_pause := Horloge.en_pause
	Horloge.en_pause = true
	Horloge.heure = 8.0
	Meteo.forcee = ""
	var decors := [
		PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/valcreux.tscn", "Valcreux", 22.0, "pluie", {"Lysa": {"voyage": true, "attend": false}}), _rng_fixe(1)),
		PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/champs.tscn", "Champs", 14.0, "clair"), _rng_fixe(2)),
		PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/valcreux/lisiere.tscn", "La Lisière", 16.0, "brouillard"), _rng_fixe(3)),
		PaysagesMenu.choisir_depuis_sauvegarde(_sauvegarde("res://jeu/cartes/camp.tscn", "Camp", 22.5, "clair"), _rng_fixe(4)),
	]
	# Force l'affichage d'équipe sur le premier et les deux écrans premier lancement.
	decors[0]["variante"] = "equipe"
	decors[0]["apparence"] = ApparenceHeros.par_defaut()
	decors[0]["compagnons"] = ["Lysa"]
	var cfg_b := PaysagesMenu.choisir_premier_lancement(_rng_fixe(1))
	cfg_b["decor"] = "maison_aldren"
	var cfg_c := PaysagesMenu.choisir_premier_lancement(_rng_fixe(1))
	cfg_c["decor"] = "crypte_endormie"
	decors.append(cfg_b)
	decors.append(cfg_c)

	for cfg in decors:
		var pv := PaysageVivant.new()
		pv.preparer(cfg)
		lanceur.add_child(pv)
		await arbre().process_frame
		verifier(pv.zone != null, "Le décor « %s » doit créer une Zone" % cfg["decor"])
		verifier(pv.meteo_noeud is Meteo, "Le décor « %s » doit réutiliser Meteo" % cfg["decor"])
		var nb_anim := pv._sprites_animes.size() + pv._fumees.size() + pv._lucioles.size() + pv._herbes_vent.size() + pv._brumes.size() + pv._feuilles.size()
		verifier(nb_anim > 0 or cfg["decor"] == "foret", "Le décor « %s » doit animer des éléments vivants" % cfg["decor"])
		if cfg["decor"] == "village":
			egal(pv.noeuds_equipe.size(), 2, "La variante équipe doit poser le héros et Lysa")
			egal(pv.meteo_noeud.cible, "pluie", "MeteoPaysage doit appliquer la pluie de la sauvegarde")
			var lampes := pv.zone.get_children().filter(func(n): return n is Decor and (n as Decor).lumiere != null)
			verifier(not lampes.is_empty() and (lampes[0] as Decor).lumiere.est_allumee(), "La nuit à Valcreux doit allumer la Lumiere du lampadaire")
		pv.free()
	egal(Meteo.forcee, "", "Le paysage du menu ne doit pas modifier Meteo.forcee globale")
	egal(Horloge.heure, 8.0, "Le paysage du menu ne doit pas modifier Horloge.heure globale")
	Meteo.forcee = sauve_forcee
	Horloge.heure = sauve_heure
	Horloge.en_pause = sauve_pause


func _rng_fixe(graine: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = graine
	return r
