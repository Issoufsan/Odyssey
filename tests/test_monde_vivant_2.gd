# test_monde_vivant_2.gd : tests des 6 points « villages vivants, 2e partie » (sons du lieu, pluie -5 dB,
# fermeture sans erreur _arreter_ambiance_orpheline, vie des PNJ, poussière/éclaboussure de pas, écume & ronds d'eau).

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"
const IMAGE := 1.0 / 60.0
const APPARENCE_HOMME := "res://assets/graphismes/lpc/personnages/pnj/homme/standard"
const APPARENCE_SANA := "res://assets/graphismes/lpc/personnages/pnj/sana/standard"


# Prépare une carte de test avec l'horloge et la météo mémorisées.
func _sauver_etat() -> Array:
	return [Horloge.heure, Horloge.jour, Horloge.en_pause, Meteo.forcee, Sons.auto, Emotes.ecart_min]


# Restaure l'horloge, la météo et les réglages audio après un test.
func _restaurer_etat(sauve: Array) -> void:
	Horloge.heure = sauve[0]
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]
	Meteo.forcee = sauve[3]
	Sons.auto = sauve[4]
	Emotes.ecart_min = sauve[5]
	Sons.ambiances_imposees.clear()
	Sons.derniers_effets.clear()


# Ajoute un calque « Terre » sur une case donnée.
func _ajouter_terre(z: Zone, cases: Array[Vector2i]) -> TileMapLayer:
	var terre := TileMapLayer.new()
	terre.name = "Terre"
	terre.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	for c in cases:
		terre.set_cell(c, 0, Vector2i(16, 3))
	z.add_child(terre)
	return terre


# Ajoute un calque « Eau » animé sur les cases données.
func _ajouter_eau(z: Zone, cases: Array[Vector2i]) -> TileMapLayer:
	var eau := TileMapLayer.new()
	eau.name = "Eau"
	eau.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	for c in cases:
		eau.set_cell(c, 0, Vector2i(7, 12))
	z.add_child(eau)
	Terrain.animer_eau(eau)
	return eau


# ------------------------------------------------------------------ 1. SONS DU LIEU

func test_sons_du_lieu_proximite_et_horaires() -> void:
	var sauve := _sauver_etat()
	Horloge.en_pause = true
	Sons.auto = false
	Meteo.forcee = "clair"
	var z := creer_zone(30, 16)
	z.meteo = "village"
	var heros := ajouter(z, Heros.new(), Vector2i(4, 6)) as Heros
	Decor.poser(z, "forge", Vector2i(6, 6))
	Decor.poser(z, "brasero", Vector2i(16, 6))
	Decor.poser(z, "vasque", Vector2i(22, 6))
	Decor.poser(z, "etal_marchand", Vector2i(24, 10))
	Decor.poser(z, "chene", Vector2i(4, 10))
	# Heure de travail (10 h), près de la forge : feu de forge et coups de marteau audibles, loin du reste.
	Horloge.regler(10.0)
	Sons.actualiser()
	verifier(Sons.cibles_ambiance.get("feu_forge", 0.0) > 0.5, "Près de la forge à 10 h : le feu doit être fort (%.2f)" % Sons.cibles_ambiance.get("feu_forge", 0.0))
	egal(Sons.cibles_ambiance.get("feu_brasero", 0.0), 0.0, "Loin du brasero : son volume doit être nul")
	egal(Sons.cibles_ambiance.get("fontaine", 0.0), 0.0, "Loin de la fontaine : son volume doit être nul")
	egal(Sons.niveau_marche, 0.0, "Loin du marché : aucun murmure")
	# Force les coups de marteau par séries en faisant avancer le temps de jeu :
	Sons.derniers_effets.clear()
	Sons._avant_coup_forge = 0.0
	for i in 10:
		Sons._maj_sons_ponctuels_lieu(0.5)
	verifier(Sons.derniers_effets.has("marteau_forge"), "Près de la forge à 10 h, la série de marteau doit retentir")
	# De nuit (23 h) devant la forge : la forge s'arrête (hors heures de travail).
	Horloge.regler(23.0)
	Sons.actualiser()
	egal(Sons.cibles_ambiance.get("feu_forge", 0.0), 0.0, "À 23 h (hors heures de travail), le feu de forge doit être silencieux")
	# Près du brasero à 23 h : le brasero reste audible.
	heros.position = Personnage.centre(Vector2i(16, 7))
	Sons.actualiser()
	verifier(Sons.cibles_ambiance.get("feu_brasero", 0.0) > 0.7, "Près du brasero, on doit l'entendre même la nuit")
	# Près de la fontaine et du marché : jour vs nuit.
	heros.position = Personnage.centre(Vector2i(22, 7))
	Horloge.regler(11.0)
	Sons.actualiser()
	verifier(Sons.cibles_ambiance.get("fontaine", 0.0) > 0.5, "Près de la fontaine, son clapotis doit s'entendre")
	heros.position = Personnage.centre(Vector2i(24, 10))
	Sons.actualiser()
	verifier(Sons.niveau_marche > 0.5, "Près du marché le jour, un murmure discret doit s'entendre")
	Horloge.regler(23.0)
	Sons.actualiser()
	egal(Sons.niveau_marche, 0.0, "La nuit, le marché doit être silencieux")
	# Vent dans les feuilles près du chêne : plus fort par mauvais temps que par temps clair.
	heros.position = Personnage.centre(Vector2i(4, 11))
	Meteo.forcee = "clair"
	Sons.actualiser()
	var vent_clair: float = Sons.cibles_ambiance.get("vent_feuilles", 0.0)
	Meteo.forcee = "orage"
	Sons.actualiser()
	var vent_orage: float = Sons.cibles_ambiance.get("vent_feuilles", 0.0)
	verifier(vent_clair > 0.0 and vent_orage > vent_clair, "Le vent dans les feuilles doit être plus fort par mauvais temps (%.2f > %.2f)" % [vent_orage, vent_clair])
	z.free()
	_restaurer_etat(sauve)


# ------------------------------------------------------------------ 2. PLUIE (-5 dB)

func test_pluie_baissee_de_5_db() -> void:
	var db_pluie: float = float(Sons.AMBIANCES["pluie"][1])
	var db_riviere: float = float(Sons.AMBIANCES["riviere"][1])
	verifier(db_pluie <= -11.0, "La pluie doit être baissée de 5 dB (<= -11 dB, vu %.1f)" % db_pluie)
	verifier(db_pluie < db_riviere, "La pluie (%.1f dB) ne doit plus couvrir le ruisseau (%.1f dB)" % [db_pluie, db_riviere])


# ------------------------------------------------------------------ 3. FERMETURE SANS _arreter_ambiance_orpheline

func test_fermeture_sans_erreur_ambiance_orpheline() -> void:
	var sauve := _sauver_etat()
	Meteo.forcee = "pluie"
	var z := creer_zone(12, 10)
	z.meteo = "village"
	z.add_child(Meteo.new())
	verifier(Meteo._ambiance_lancee == "pluie", "Sous la pluie, Meteo doit lancer l'ambiance pluie")
	# Simule la fermeture du jeu où l'autoload Sons quitte l'arbre avant Meteo :
	Sons._exit_tree()
	egal(Meteo._ambiance_lancee, "", "À la fermeture de Sons, _ambiance_lancee doit être réinitialisé pour éviter l'appel différé orphelin")
	z.free()
	_restaurer_etat(sauve)


# ------------------------------------------------------------------ 4. GENS : BANCS, VOISINS, FORGERON, JARDINIER

func test_gens_banc_voisins_forgeron_jardinier() -> void:
	var sauve := _sauver_etat()
	Horloge.en_pause = true
	Horloge.regler(10.0)
	Emotes.ecart_min = 0.0
	var z := creer_zone(24, 16)
	var heros := ajouter(z, Heros.new(), Vector2i(1, 1)) as Heros
	# A. Banc libre + planche LPC "sit" si disponible :
	Decor.poser(z, "banc", Vector2i(6, 5))
	var flaneur := Pnj.new()
	flaneur.horaire = [[8.0, Vector2i(6, 6), "flaner"]]
	ajouter(z, flaneur, Vector2i(6, 6), APPARENCE_HOMME)
	flaneur._s_asseoir_banc(z.get_children().filter(func(n): return n is Decor and n.type == "banc")[0], Vector2i(6, 5), 5.0)
	verifier(flaneur._a_animation("sit"), "Un PNJ avec dossier sit doit détecter l'animation")
	verifier(flaneur.assis_banc, "Le flâneur doit pouvoir s'asseoir sur un banc libre")
	verifier(flaneur._en_anim_sit, "Un PNJ avec planche LPC 'sit' doit l'utiliser")
	egal(flaneur.apparence._animation, "sit", "L'animation chargée sur le banc doit être 'sit'")
	egal(flaneur.apparence.colonne_affichee, Pnj.COLONNE_ASSIS_BANC, "La colonne assise du banc doit être utilisée")
	var autre_flaneur := Pnj.new()
	ajouter(z, autre_flaneur, Vector2i(7, 6))
	verifier(not autre_flaneur._place_banc_libre(Vector2i(6, 5)), "Une place de banc déjà prise ne doit pas être libre pour un autre PNJ")
	autre_flaneur.queue_free()
	flaneur.parler(heros)
	verifier(not flaneur.assis_banc, "Le PNJ assis doit se relever quand le héros lui parle")
	flaneur.fin_de_discussion()
	# B. Deux voisins proches se tournent l'un vers l'autre et discutent avec bulles sans texte ni son :
	var v1 := Pnj.new()
	v1.horaire = [[8.0, Vector2i(10, 6), "flaner"]]
	var v2 := Pnj.new()
	v2.horaire = [[8.0, Vector2i(11, 6), "flaner"]]
	ajouter(z, v1, Vector2i(10, 6), APPARENCE_SANA)
	ajouter(z, v2, Vector2i(11, 6), APPARENCE_HOMME)
	var blips_avant := Sons.blips_joues
	v1._tenter_chat_voisin()
	verifier(v1._en_chat_voisin and v2._en_chat_voisin, "Deux flâneurs proches doivent démarrer une discussion")
	egal(v1.regard, Vector2i.RIGHT, "Le voisin 1 doit se tourner vers le voisin 2")
	egal(v2.regard, Vector2i.LEFT, "Le voisin 2 doit se tourner vers le voisin 1")
	var bulles_v1 := v1.get_children().filter(func(n): return n is BulleEmote)
	egal(bulles_v1.size(), 1, "Une petite bulle sans texte doit apparaître sur le voisin")
	if bulles_v1.size() == 1:
		verifier((bulles_v1[0] as BulleEmote).muette, "La bulle de discussion entre voisins doit être muette (sans son)")
	egal(Sons.blips_joues, blips_avant, "Aucun blip sonore ne doit jouer pendant la discussion entre voisins")
	v1.parler(heros)
	verifier(not v1._en_chat_voisin and not v2._en_chat_voisin, "Parler à un voisin doit interrompre leur discussion")
	v1.fin_de_discussion()
	# C. Forgeron qui frappe l'enclume avec son synchrone au geste :
	heros.position = Personnage.centre(Vector2i(13, 6))    # Le héros approche de la forge pour entendre l'enclume.
	Decor.poser(z, "enclume_forge", Vector2i(15, 6))
	var forgeron := Pnj.new()
	forgeron.horaire = [[8.0, Vector2i(14, 6), "aller"]]
	ajouter(z, forgeron, Vector2i(14, 6), APPARENCE_HOMME)
	Sons.derniers_effets.clear()
	forgeron._pause_travail = 0.0
	forgeron._process(0.05)                                   # Démarre le geste.
	egal(Sons.derniers_effets.size(), 0, "Le son du marteau ne doit pas partir avant l'impact du geste")
	forgeron._process(0.25)                                   # Passe le moment d'impact.
	verifier(forgeron.nb_coups_forge >= 1, "Le forgeron doit frapper l'enclume")
	verifier(Sons.derniers_effets.has("marteau_forge"), "Le coup de marteau sonore doit partir au moment du geste")
	forgeron.parler(heros)
	verifier(not forgeron._en_geste_travail, "Le forgeron doit s'arrêter si le héros lui parle")
	forgeron.fin_de_discussion()
	# D. Jardinier qui arrose ou bêche :
	Decor.poser(z, "culture", Vector2i(20, 6))
	var jardinier := Pnj.new()
	jardinier.horaire = [[8.0, Vector2i(19, 6), "aller"]]
	ajouter(z, jardinier, Vector2i(19, 6), APPARENCE_SANA)
	jardinier._pause_travail = 0.0
	for i in 120:
		jardinier._process(0.05)
	verifier(jardinier.nb_gestes_jardin >= 2, "Le jardinier doit arroser et bêcher alternativement (%d gestes)" % jardinier.nb_gestes_jardin)
	jardinier.parler(heros)
	verifier(not jardinier._en_geste_travail, "Le jardinier doit s'arrêter si le héros lui parle")
	z.free()
	_restaurer_etat(sauve)


# ------------------------------------------------------------------ 5. PAS : POUSSIÈRE & ÉCLABOUSSURES

func test_pas_poussiere_et_eclaboussure() -> void:
	var sauve := _sauver_etat()
	Meteo.forcee = "clair"
	var z := creer_zone(14, 10)
	z.meteo = "village"
	_ajouter_terre(z, [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5)])
	var flaques := Flaques.new()
	z.add_child(flaques)
	flaques.recenser_cases()
	# Marque une case de flaque artificielle sur (6, 5) :
	flaques.flaques.append({"case": Vector2i(6, 5), "centre": Personnage.centre(Vector2i(6, 5)), "forme": 0, "gabarit": 1, "categorie": "moyenne", "sol": "terre", "taille": 0.9, "duree_sechage": 1.2})
	flaques._par_case[Vector2i(6, 5)] = flaques.flaques[0]
	var heros := ajouter(z, Heros.new(), Vector2i(3, 5)) as Heros
	# Marche normale sur terre sèche : aucune poussière.
	heros.vitesse = Heros.VITESSE_MARCHE
	verifier(heros.tenter_pas(Vector2i.RIGHT), "Le héros peut marcher sur la terre")
	while heros.en_mouvement:
		heros._process(IMAGE)
	egal(heros.nb_traces_pas, 0, "En marchant sur terre sèche, pas de poussière")
	# Course sur terre sèche : poussière émise.
	heros.vitesse = Heros.VITESSE_COURSE
	verifier(heros.tenter_pas(Vector2i.RIGHT), "Le héros peut courir sur la terre")
	while heros.en_mouvement:
		heros._process(IMAGE)
	egal(heros.derniere_trace_pas, "poussiere", "En courant sur terre sèche, un peu de poussière doit apparaître")
	egal(heros.nb_traces_pas, 1, "Une trace de poussière doit être comptée")
	# Pas dans la flaque (6, 5) : éclaboussure + rond d'eau + son de flaque.
	var ronds_avant := flaques.nb_ronds_crees
	Sons.derniers_effets.clear()
	verifier(heros.tenter_pas(Vector2i.RIGHT), "Le héros peut entrer dans la flaque")
	while heros.en_mouvement:
		heros._process(IMAGE)
	egal(heros.derniere_trace_pas, "eclaboussure", "En marchant dans une flaque, une éclaboussure doit apparaître")
	verifier(flaques.nb_ronds_crees > ronds_avant, "Marcher dans une flaque doit créer un rond d'eau")
	egal(Sons.sol_a(z, Vector2i(6, 5)), "flaque", "Le sol d'une flaque doit être reconnu pour le son de pas")
	z.free()
	_restaurer_etat(sauve)


# ------------------------------------------------------------------ 6. EAU : ÉCUME & RONDS DE PLUIE

func test_eau_ecume_et_ronds_de_pluie() -> void:
	var sauve := _sauver_etat()
	var code := Terrain.SHADER_EAU.code
	verifier("est_pierre_voisine" in code and "COULEUR_ECUME" in code, "eau.gdshader doit gérer l'écume autour des pierres")
	verifier("zones_ponts" in code and "nb_ponts" in code, "eau.gdshader doit gérer l'écume autour des piles du pont")
	verifier("intensite_pluie" in code and "COULEUR_ROND_PLUIE" in code, "eau.gdshader doit gérer les ronds d'eau quand il pleut")
	var z := creer_zone(16, 12)
	z.meteo = "village"
	var cases_eau: Array[Vector2i] = []
	for y in range(2, 10):
		for x in range(6, 9):
			cases_eau.append(Vector2i(x, y))
	var eau := _ajouter_eau(z, cases_eau)
	Pont.poser(z, 5, 5, 9, 2)
	var flaques := Flaques.new()
	z.add_child(flaques)
	Meteo.forcee = "clair"
	flaques._process(0.05)
	var mat := eau.material as ShaderMaterial
	egal(int(mat.get_shader_parameter("nb_ponts")), 1, "Flaques doit transmettre le pont au shader d'eau")
	verifier(float(mat.get_shader_parameter("intensite_pluie")) == 0.0, "Par temps clair, intensite_pluie du shader d'eau doit être 0")
	Meteo.forcee = "pluie"
	flaques._process(0.05)
	verifier(float(mat.get_shader_parameter("intensite_pluie")) > 0.5, "Sous la pluie, intensite_pluie du shader d'eau doit être positive")
	z.free()
	_restaurer_etat(sauve)
