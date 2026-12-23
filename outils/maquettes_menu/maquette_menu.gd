# maquette_menu.gd : script commun des trois maquettes (A, B, C) du menu de lancement « Paysage vivant ».
# Chaque scène (a.tscn, b.tscn, c.tscn) choisit sa variante ("A", "B" ou "C") et ce script construit le décor animé et les choix.

extends Node2D

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Planche des tuiles extérieures (herbe, terre, eau).
const IMG_FONTAINE := "res://assets/graphismes/lpc/ville/fontaine_sharm/WaterFountain.png"   # Fontaine animée du village.
const IMG_ETAL_NS_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-blue.png"   # Étal bleu.
const IMG_ETAL_NS_ROUGE := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-red.png"   # Étal rouge.
const IMG_ETAL_EW_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ew-blue.png"   # Étal latéral bleu.
const IMG_FEU := "res://assets/graphismes/lpc/interieurs/cheminee/fireplace_0.png"   # Flammes animées du feu de camp.
const IMG_HERBES := "res://assets/graphismes/lpc/nature/fleurs_plantes_champignons/herbes_hautes_odyssey.png"   # Hautes herbes.
const IMG_OISEAU := "res://assets/graphismes/lpc/animaux/oiseaux_bluecarrot/moineau.png"   # Planche des oiseaux.
const IMG_TERRAIN := "res://assets/graphismes/lpc/decors/Atlas/terrain_atlas.png"   # Atlas des arbres et rochers.

const CHOIX_MENU := [                                              # Les choix affichés sur le menu de lancement.
	"Continuer",
	"Nouvelle partie",
	"Charger une partie",
	"Réglages",
	"Quitter",
]

@export_enum("A", "B", "C") var variante := "A"                    # Lettre de la maquette jouée par cette scène.

var _temps := 0.0                                                  # Temps écoulé pour animer les éléments vivants.
var _sprites_animes: Array = []                                    # Liste des sprites animés image par image.
var _fumees: Array = []                                            # Particules de fumée ou de braise qui montent.
var _oiseaux: Array = []                                           # Oiseaux qui traversent le décor.
var _lucioles: Array = []                                          # Lucioles, reflets ou poussières dorées.
var _marcheurs: Array = []                                         # Villageois qui se déplacent en A.
var _herbes_vent: Array = []                                       # Touffes d'herbes qui ondulent au vent en C.
var _halo_feu: Sprite2D = null                                     # Lueur chaude pulsante du feu de camp en B.
var _lumiere_feu: PointLight2D = null                              # Vraie lumière 2D qui éclaire sol, visages et pont en B.
var _fissure_lumiere: Node2D = null                                # Fine fissure mystérieuse à halo violet en C.
var _calque_etoiles: Node2D = null                                 # Étoiles scintillantes du soir / de la nuit.


# Construit la scène complète (monde vivant + interface sans grande boîte) selon la variante choisie.
func _ready() -> void:
	match variante:                                                # Aiguille vers la composition demandée :
		"A":
			_construire_matin_valcreux()                           #   A : place du village au lever du soleil.
		"B":
			_construire_feu_de_camp()                              #   B : nuit près de la rivière et du pont.
		"C":
			_construire_colline()                                  #   C : grand ciel du soir et fissure mystérieuse.
	_construire_interface()                                        # Pose le titre et les choix par-dessus le décor.


# Anime à chaque image le vent, l'eau, la fumée, les oiseaux, les marcheurs et les lumières.
func _process(delta: float) -> void:
	_temps += delta                                                # Avance l'horloge locale de la maquette.
	for anim in _sprites_animes:                                   # Met à jour chaque sprite à cadres multiples :
		var t_cadre: float = anim["cadence"]                       #   durée d'une image de l'animation.
		var idx: int = int(floor(_temps / t_cadre)) % anim["cadres"].size()   # Indice du cadre courant.
		var sp: Sprite2D = anim["sprite"]                          #   le nœud Sprite2D concerné.
		if anim.has("region"):                                     #   cas d'une région découpée dans un atlas :
			sp.region_rect = anim["cadres"][idx]                   #     applique le rectangle de la frame.
		else:                                                      #   cas d'une planche à colonnes (hframes) :
			sp.frame_coords.x = anim["cadres"][idx]                #     applique la colonne de la frame.
	for p in _fumees:                                              # Fait monter doucement chaque particule de fumée/braise :
		var sp: Sprite2D = p["sprite"]                             #   sprite de la particule.
		var cycle: float = fmod(_temps * p["vitesse"] + p["phase"], 1.0)   # Progression entre 0 et 1.
		sp.position.y = p["depart"].y - cycle * p["hauteur"]       #   monte verticalement.
		sp.position.x = p["depart"].x + sin(cycle * TAU + p["phase"] * 6.0) * p["derive"] + cycle * p["vent"]   # Ondule au vent.
		sp.modulate.a = sin(cycle * PI) * p["alpha_max"]           #   apparaît puis s'efface en douceur.
		var ech: float = lerpf(p["ech_min"], p["ech_max"], cycle)  #   grossit ou rétrécit selon le type.
		sp.scale = Vector2(ech, ech)                               #   applique l'échelle courante.
	for ois in _oiseaux:                                           # Fait voler chaque oiseau de gauche à droite :
		var n: Node2D = ois["noeud"]                               #   racine de l'oiseau.
		var larg: float = 700.0                                    #   largeur totale de traversée (avec marge hors écran).
		var x: float = fmod(ois["x0"] + _temps * ois["vitesse"], larg) - 30.0   # Position horizontale bouclée.
		n.position = Vector2(x, ois["y0"] + sin(_temps * 2.4 + ois["phase"]) * 6.0)   # Vol légèrement ondulé.
	for luc in _lucioles:                                          # Anime les lucioles, reflets ou poussières dorées :
		var sp: Sprite2D = luc["sprite"]                           #   sprite de l'éclat.
		sp.position = luc["base"] + Vector2(sin(_temps * luc["vx"] + luc["p"]) * luc["ax"], cos(_temps * luc["vy"] + luc["p"]) * luc["ay"])   # Mouvement doux.
		sp.modulate.a = luc["a_base"] * (0.45 + 0.55 * sin(_temps * luc["va"] + luc["p"]))   # Clignotement doux.
	for m in _marcheurs:                                           # Fait avancer et tourner les villageois en A :
		var n: Node2D = m["noeud"]                                 #   nœud du personnage.
		var t_parcours: float = fmod(_temps * m["vitesse"] + m["phase"], 2.0)   # Aller-retour entre 0 et 2.
		var aller: bool = t_parcours < 1.0                         #   vrai à l'aller, faux au retour.
		var frac: float = t_parcours if aller else 2.0 - t_parcours   # Progression sur le segment.
		n.position = m["a"].lerp(m["b"], frac)                     #   position interpolée sur le chemin.
		var rangee: int = m["rangee_aller"] if aller else m["rangee_retour"]   # Direction du regard LPC.
		var col: int = 1 + (int(floor(_temps * 6.0)) % 8)          #   image de marche (colonnes 1 à 8).
		for calque in m["calques"]:                                #   met à jour tous les calques du PNJ :
			calque.frame_coords = Vector2i(col, rangee)            #     applique direction et pas.
	for h in _herbes_vent:                                         # Fait onduler les hautes herbes par vagues de vent :
		var sp: Sprite2D = h["sprite"]                             #   touffe d'herbe.
		var onde: float = sin(_temps * 2.5 - h["x"] * 0.025 + h["phase"])   # Vague qui balaie la colline.
		sp.skew = onde * h["amp"]                                  #   penche doucement la touffe dans le sens du vent.
	if _halo_feu != null:                                          # Fait respirer la lueur du feu de camp en B :
		var puls: float = 0.92 + 0.08 * sin(_temps * 7.5) + 0.04 * cos(_temps * 13.0)   # Scintillement naturel.
		_halo_feu.scale = Vector2(puls, puls)                      #   ajuste le rayon du halo additif.
	if _lumiere_feu != null:                                       # Fait vaciller la lumière réelle du feu de camp :
		var vacille: float = 1.0 + 0.14 * sin(_temps * 8.2) + 0.08 * cos(_temps * 14.5)   # Variation d'intensité.
		_lumiere_feu.energy = 1.75 * vacille                       #   fait danser l'éclairage sur sol, visages et pont.
		_lumiere_feu.texture_scale = 1.0 + 0.05 * sin(_temps * 6.4)   # Légère variation de portée.
	if _fissure_lumiere != null:                                   # Fait vibrer doucement la fine fissure en C :
		_fissure_lumiere.modulate.a = 0.88 + 0.12 * sin(_temps * 2.0)   # Respiration mystérieuse.
	if _calque_etoiles != null:                                    # Scintillement discret des étoiles :
		for e in _calque_etoiles.get_children():                   #   parcourt chaque étoile.
			var p: float = float(e.get_meta("phase", 0.0))         #   récupère sa phase propre.
			e.modulate.a = 0.45 + 0.45 * sin(_temps * 1.8 + p)     #   fait scintiller l'étoile.


# ================================================================== MAQUETTE A : MATIN À VALCREUX

# Construit la place de Valcreux au lever du soleil, avec maisons, fontaine, fumée, longues ombres, villageois et oiseaux.
func _construire_matin_valcreux() -> void:
	var zone := _creer_zone_base(22, 13)                           # Crée une carte de 22 x 13 cases (704 x 416 px).
	var couche_terre := _ajouter_couche_sol(zone, "Terre", -10)    # Calque séparé AU-DESSUS de l'herbe (zéro carré gris).
	var terre := {}                                                # Dictionnaire des coins de chemin de terre.
	_marquer_rect_coins(terre, 5, 4, 19, 10)                       # Grande place centrale en terre battue.
	_marquer_rect_coins(terre, 0, 6, 6, 8)                         # Rue arrivant de l'ouest.
	_marquer_rect_coins(terre, 18, 6, 22, 8)                       # Rue partant vers l'est.
	_marquer_rect_coins(terre, 11, 9, 14, 13)                      # Sortie vers le sud.
	Terrain.nettoyer(terre)                                        # Corrige les diagonales pour des bords lisses.
	Terrain.peindre(couche_terre, terre, Terrain.TERRE)            # Peint la terre sur l'herbe intacte dessous.

	var m1 := _poser_maison(zone, 8, 5, 5, 2, {"mur": "jaune", "toit": "chaume", "pignon": true, "enseigne": "boulangerie", "fenetres": [0, 4]})   # Boulangerie avec pignon propre.
	var m2 := _poser_maison(zone, 14, 4, 5, 2, {"mur": "pierre", "toit": "chaume_brun", "pignon": true, "fenetres": [1]})      # Maison en pierre au nord-est.
	var m3 := _poser_maison(zone, 18, 10, 4, 1, {"mur": "blanc", "toit": "chaume", "fenetres": [3]})                           # Maison claire au sud-est.

	_ajouter_ombre_matin(zone, m1.position + Vector2(68, 2), Vector2(145, 36))    # Longue ombre du matin sous la boulangerie.
	_ajouter_ombre_matin(zone, m2.position + Vector2(68, 2), Vector2(145, 36))    # Longue ombre sous la maison en pierre.
	_ajouter_ombre_matin(zone, m3.position + Vector2(54, 2), Vector2(115, 30))    # Longue ombre sous la maison du sud-est.

	_ajouter_fumee_cheminee(m1.position + Vector2(3.6 * 32, -124)) # Fumée bien visible au-dessus de la boulangerie.
	_ajouter_fumee_cheminee(m3.position + Vector2(1.4 * 32, -132)) # Fumée bien visible sur la maison claire.

	var fontaine := Sprite2D.new()                                 # Fontaine animée au centre de la place.
	fontaine.texture = load(IMG_FONTAINE)                          # Charge la planche de la fontaine.
	fontaine.region_enabled = true                                 # Active le découpage d'un cadre.
	fontaine.region_rect = Rect2(0, 0, 64, 96)                     # Premier cadre de la fontaine.
	fontaine.position = Vector2(13.2 * 32, 6.8 * 32)               # Place la fontaine au centre-est de la place.
	zone.add_child(fontaine)                                       # Ajoute la fontaine à la zone.
	_sprites_animes.append({"sprite": fontaine, "region": true, "cadence": 0.35, "cadres": [Rect2(0, 0, 64, 96), Rect2(64, 0, 64, 96)]})   # Anime l'eau.
	_ajouter_ombre_matin(zone, fontaine.position + Vector2(-18, 34), Vector2(68, 24))   # Longue ombre de la fontaine.

	_poser_etal(zone, IMG_ETAL_NS_BLEU, Rect2(0, 0, 64, 64), Vector2(9.6 * 32, 6.4 * 32))    # Étal bleu côté ouest.
	_ajouter_ombre_matin(zone, Vector2(9.2 * 32, 6.9 * 32), Vector2(64, 20))                 # Ombre de l'étal bleu.
	_poser_etal(zone, IMG_ETAL_NS_ROUGE, Rect2(0, 0, 64, 64), Vector2(16.6 * 32, 6.2 * 32))  # Étal rouge côté est.
	_ajouter_ombre_matin(zone, Vector2(16.2 * 32, 6.7 * 32), Vector2(64, 20))                # Ombre de l'étal rouge.
	_poser_etal(zone, IMG_ETAL_EW_BLEU, Rect2(0, 0, 64, 96), Vector2(16.2 * 32, 9.0 * 32))   # Étal latéral bien dégagé au sud-est.
	_ajouter_ombre_matin(zone, Vector2(15.7 * 32, 9.7 * 32), Vector2(62, 22))                # Ombre de l'étal latéral.

	Decor.poser(zone, "chene", Vector2i(7, 4))                     # Chênes encadrant le village.
	_ajouter_ombre_matin(zone, Vector2(6.4 * 32, 4.3 * 32), Vector2(78, 26))                 # Longue ombre du chêne ouest.
	Decor.poser(zone, "pommier", Vector2i(19, 4))                  # Pommier à l'est.
	_ajouter_ombre_matin(zone, Vector2(18.5 * 32, 4.3 * 32), Vector2(64, 22))                # Ombre du pommier.
	Decor.poser(zone, "chene", Vector2i(19, 11))                   # Chêne au sud-est.
	Decor.poser(zone, "lampadaire", Vector2i(12, 5))               # Lampadaire espacé à droite de la boulangerie.
	_ajouter_ombre_matin(zone, Vector2(11.6 * 32, 5.2 * 32), Vector2(44, 14))                # Ombre allongée du lampadaire.
	Decor.poser(zone, "tonneau", Vector2i(7, 6))                   # Tonneau placé à l'écart près du bord ouest.
	Decor.poser(zone, "caisse_legumes", Vector2i(8, 6))            # Caisse de légumes à gauche de l'étal bleu.
	Decor.poser(zone, "banc", Vector2i(10, 9))                     # Banc dégagé au sud de la place, loin de l'étal et des passants.
	_ajouter_ombre_matin(zone, Vector2(9.8 * 32, 9.3 * 32), Vector2(52, 16))                 # Ombre du banc.
	Decor.poser(zone, "fleurs_jaunes", Vector2i(7, 7))             # Massif de fleurs dorées.
	Decor.poser(zone, "fleurs_rouges", Vector2i(18, 6))            # Massif de fleurs rouges.

	_ajouter_marcheur(zone, "roland", Vector2(7.6 * 32, 8.0 * 32), Vector2(13.2 * 32, 8.0 * 32), 0.16, 3, 1)   # Roland traverse devant la fontaine sans coller au banc.
	_ajouter_marcheur(zone, "lena", Vector2(14.6 * 32, 10.6 * 32), Vector2(14.6 * 32, 6.2 * 32), 0.14, 0, 2)   # Léna longe l'allée libre entre fontaine et étal.
	_ajouter_pnj_fixe(zone, "mira", Vector2(16.6 * 32, 5.4 * 32), 2)   # Mira tient son étal rouge.

	_ajouter_oiseau(self, Vector2(220, 44), 52.0, 0.0, 0.8)        # Moineau qui passe au-dessus des toits.
	_ajouter_oiseau(self, Vector2(360, 30), 46.0, 1.8, 0.75)       # Deuxième oiseau matinal.
	_ajouter_particules_dorees(self, 20, Color(1.0, 0.90, 0.55), 0.55, true)   # Poussières dorées du matin.

	var matin := CanvasModulate.new()                              # Teinte chaude et dorée du lever de soleil.
	matin.color = Color(1.0, 0.88, 0.74)                           # Lumière matinale dorée.
	add_child(matin)                                               # Applique la teinte du matin.
	_ajouter_rayons_matin()                                        # Rayons obliques chauds et lueur du soleil levant.


# ================================================================== MAQUETTE B : FEU DE CAMP

# Construit une nuit bleue étoilée près de la rivière et du pont, avec un grand feu de camp qui éclaire tout autour.
func _construire_feu_de_camp() -> void:
	var zone := _creer_zone_base(22, 13)                           # Carte de 22 x 13 cases.
	var couche_terre := _ajouter_couche_sol(zone, "Terre", -10)    # Calque de terre AU-DESSUS de l'herbe (zéro carré gris).
	var couche_eau := _ajouter_couche_sol(zone, "Eau", -10)        # Calque d'eau ajouté APRÈS la terre pour couvrir la berge.
	var eau := {}                                                  # Coins de la rivière qui coule à gauche-centre.
	for x in range(2, 6):                                          # Colonnes principales de la rivière :
		for y in range(0, 14):                                     #   du haut jusqu'en bas.
			eau[Vector2i(x, y)] = true                             #   marque la case d'eau.
	for x in range(4, 7):                                          # Élargissement de la rivière au sud :
		for y in range(8, 14):                                     #   partie basse plus large.
			eau[Vector2i(x, y)] = true                             #   marque la case d'eau.
	Terrain.nettoyer(eau)                                          # Nettoie les coins de la rivière.
	Terrain.peindre(couche_eau, eau, Terrain.EAU)                  # Peint l'eau animée avec son shader de reflets.
	Terrain.animer_eau(couche_eau)                                 # Active le shader de courant sur la rivière.

	var terre := {}                                                # Chemin menant au pont et clairière arrondie autour du feu.
	Terrain.chemin(terre, [Vector2(0, 6), Vector2(8, 6)], 2.0)     # Chemin droit qui traverse le pont.
	Terrain.chemin(terre, [Vector2(9.2, 7.5), Vector2(10.8, 7.8)], 3.8)   # Clairière arrondie autour du feu de camp.
	Terrain.nettoyer(terre)                                        # Nettoie les diagonales de terre.
	Terrain.peindre(couche_terre, terre, Terrain.TERRE)            # Peint sur le calque dédié (herbe intacte dessous).

	var pont := Pont.poser(zone, 5, 1, 6, 2)                       # Vrai pont de bois enjambant la rivière.
	pont.position.y = -1                                           # Alignement exact du jeu.

	Decor.poser(zone, "sapin", Vector2i(1, 3))                     # Sapins et chênes encadrant la rive.
	Decor.poser(zone, "chene", Vector2i(8, 3))                     # Chêne au nord du campement.
	Decor.poser(zone, "sapin", Vector2i(12, 3))                    # Sapin à l'est du campement.
	Decor.poser(zone, "chene", Vector2i(1, 11))                    # Chêne au sud-ouest.
	Decor.poser(zone, "rocher_gros", Vector2i(7, 4))               # Rocher près du campement.
	Decor.poser(zone, "souche", Vector2i(12, 8))                   # Souche servant de siège d'appoint.
	Decor.poser(zone, "tas_de_rondins", Vector2i(11, 5))           # Réserve de bûches.
	Decor.poser(zone, "quenouilles", Vector2i(6, 9))               # Roseaux au bord de l'eau.
	Decor.poser(zone, "nenuphars", Vector2i(3, 9))                 # Nénuphars sur la rivière.

	for pos_herbe in [Vector2(215, 115), Vector2(238, 250), Vector2(180, 315), Vector2(360, 295), Vector2(290, 128)]:
		_ajouter_touffe_herbe(zone, pos_herbe, false)              # Touffes d'herbes au bord de l'eau et du camp.

	var pos_feu := Vector2(10.0 * 32, 7.6 * 32)                    # Centre du feu de camp.
	_ajouter_feu_de_camp(zone, pos_feu)                            # Pierres, bûches, flammes brillantes et braises montantes.

	_ajouter_perso_lpc(zone, "res://assets/graphismes/lpc/personnages/hero1/standard/sit", pos_feu + Vector2(-34, 4), 3, 0)   # Le héros assis face au feu.
	_ajouter_perso_lpc(zone, "res://assets/graphismes/lpc/personnages/pnj/sept/standard/walk", pos_feu + Vector2(34, 2), 1, 0)  # Sept face au feu.

	var nuit := CanvasModulate.new()                               # Nuit bleue profonde autour du campement.
	nuit.color = Color(0.18, 0.25, 0.52)                           # Bleu nocturne riche (éclairé par PointLight2D du feu).
	add_child(nuit)                                                # Assombrit la scène en bleu nuit.

	_lumiere_feu = PointLight2D.new()                              # Vraie lumière 2D chaude qui éclaire sol, visages et pont !
	_lumiere_feu.position = pos_feu + Vector2(-8, -10)             # Légèrement décalée vers le pont pour l'éclairer aussi.
	_lumiere_feu.texture = _creer_halo_radial(340, Color(1.0, 1.0, 1.0, 1.0))   # Grande portée sur la clairière et le pont.
	_lumiere_feu.color = Color(1.0, 0.54, 0.18)                    # Orange chaud de feu de bois.
	_lumiere_feu.energy = 1.95                                     # Forte lueur chaleureuse.
	add_child(_lumiere_feu)                                        # Éclaire réellement les tuiles, personnages et pont.

	_halo_feu = Sprite2D.new()                                     # Halo additif doux au cœur de la clairière.
	_halo_feu.texture = _creer_halo_radial(180, Color(1.0, 0.50, 0.12, 0.34))   # Lueur orangée supplémentaire.
	_halo_feu.position = pos_feu + Vector2(0, -10)                 # Centré sur les flammes.
	_halo_feu.z_index = 20                                         # Par-dessus le décor.
	var mat := CanvasItemMaterial.new()                            # Mélange additif sans assombrissement de nuit.
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD             # Additionne la lumière chaude.
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED        # Reste lumineux malgré la nuit.
	_halo_feu.material = mat                                       # Applique le matériau lumineux.
	add_child(_halo_feu)                                           # Ajoute le halo du feu.

	_ajouter_reflets_eau(Vector2(142, 224))                        # Reflets orange du feu qui dansent sur l'eau.
	_ajouter_particules_dorees(self, 28, Color(0.78, 1.0, 0.42), 0.92, true)   # Lucioles brillantes dans la nuit bleue.


# ================================================================== MAQUETTE C : LA COLLINE

# Construit un grand ciel du soir, des collines en pixel art, Valcreux détaillé au loin, la fissure violette et l'herbe dense au vent.
func _construire_colline() -> void:
	_dessiner_ciel_soir()                                          # Dégradé de crépuscule + étoiles + nuages + fissure à halo violet.
	_dessiner_village_lointain()                                   # Plans de collines en pixels (plus clairs au loin) + vrai Valcreux.

	var colline_avant := _creer_couche_colline_pixels(             # Pente herbeuse du premier plan en pixels nets (pas de ligne droite).
		0.0, 232.0, 190.0, 360.0, 11, Color(0.11, 0.19, 0.14), Color(0.22, 0.28, 0.20)
	)
	add_child(colline_avant)                                       # Pose la colline du premier plan.

	var arbre := Sprite2D.new()                                    # Grand chêne sur la droite de la colline.
	arbre.texture = load(IMG_TERRAIN)                              # Charge l'atlas de terrain.
	arbre.region_enabled = true                                    # Active le découpage de l'arbre.
	arbre.region_rect = Rect2(929, 902, 95, 117)                   # Rectangle du grand chêne.
	arbre.scale = Vector2(1.45, 1.45)                              # Agrandit légèrement l'arbre.
	arbre.position = Vector2(510, 152)                             # Positionne l'arbre à droite.
	arbre.modulate = Color(0.64, 0.60, 0.74)                       # Teinté par le crépuscule.
	add_child(arbre)                                               # Ajoute l'arbre.

	var ombre_heros := Sprite2D.new()                              # Ombre portée du héros sous l'arbre.
	ombre_heros.texture = _creer_halo_radial(26, Color(0.04, 0.03, 0.08, 0.60))   # Ombre douce au sol.
	ombre_heros.scale = Vector2(1.0, 0.45)                         # Aplatie au sol.
	ombre_heros.position = Vector2(422, 232)                       # Sous les pieds du héros.
	add_child(ombre_heros)                                         # Ajoute l'ombre.

	var heros := _ajouter_perso_lpc(self, "res://assets/graphismes/lpc/personnages/hero1/standard/idle", Vector2(422, 214), 0, 0)   # Héros de dos.
	heros.modulate = Color(0.84, 0.80, 0.90)                       # Légèrement teinté par le crépuscule.
	heros.z_index = 2                                              # Entre l'herbe de crête et l'herbe du premier plan.

	var rng := RandomNumberGenerator.new()                         # Graine fixe pour placer 3 couches d'herbe dense.
	rng.seed = 2312                                                # Graine reproductible.
	var couches_herbe := [                                         # Couches de plus en plus denses et grandes vers l'avant :
		{"nb": 40, "y_min": 0.0, "y_max": 0.35, "ech": 0.85, "amp": 0.16, "teinte": Color(0.55, 0.58, 0.68)},
		{"nb": 60, "y_min": 0.25, "y_max": 0.70, "ech": 1.05, "amp": 0.22, "teinte": Color(0.62, 0.66, 0.72)},
		{"nb": 88, "y_min": 0.58, "y_max": 1.00, "ech": 1.25, "amp": 0.28, "teinte": Color(0.46, 0.54, 0.56)},
	]
	for couche_h in couches_herbe:                                 # Génère chaque couche d'herbes ondulantes :
		for i in range(couche_h["nb"]):                            #   touffes réparties sur la bande de pente.
			var hx: float = rng.randf_range(6.0, 634.0)            #   position horizontale sur l'écran.
			var crete: float = _hauteur_colline_avant(hx) + 6.0    #   haut de la pente à cet endroit.
			var hy_a: float = lerpf(crete, 356.0, couche_h["y_min"])   # Limite haute de cette couche.
			var hy_b: float = lerpf(crete, 358.0, couche_h["y_max"])   # Limite basse de cette couche.
			var hy: float = rng.randf_range(hy_a, hy_b)            #   position verticale dans la couche.
			var sp := _ajouter_touffe_herbe(self, Vector2(hx, hy), true, couche_h["amp"])   # Touffe animée au vent.
			sp.scale = Vector2(couche_h["ech"], couche_h["ech"])   #   taille croissante vers le premier plan.
			sp.modulate = couche_h["teinte"]                       #   teinte adaptée à la profondeur.
			sp.z_index = 3 if hy > 234.0 else 1                    #   passe devant le héros seulement en dessous de ses pieds.

	_ajouter_oiseau(self, Vector2(120, 88), 26.0, 0.7, 0.55)       # Oiseaux lointains dans le ciel du soir.
	_ajouter_oiseau(self, Vector2(148, 98), 24.0, 2.1, 0.50)       # Deuxième oiseau lointain.
	_ajouter_particules_dorees(self, 18, Color(0.95, 0.82, 0.55), 0.65, true)   # Feuilles et pollens portés par le vent.


# ================================================================== INTERFACE COMMUNE (SANS GRANDE BOÎTE)

# Pose le grand titre ODYSSEY (sans sous-titre inventé), les 5 choix alignés et le petit bouton Développeur.
func _construire_interface() -> void:
	var couche := CanvasLayer.new()                                # Couche d'interface nette par-dessus le décor.
	add_child(couche)                                              # Ajoute la couche UI.

	var ombre_fond := TextureRect.new()                            # Dégradé doux sans aucun bord de boîte.
	ombre_fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE        # Autorise le redimensionnement libre.
	ombre_fond.stretch_mode = TextureRect.STRETCH_SCALE            # Étire le dégradé sur la zone.
	var grad := Gradient.new()                                     # Dégradé d'ombre de contraste.
	grad.colors = PackedColorArray([Color(0.03, 0.02, 0.06, 0.62), Color(0.03, 0.02, 0.06, 0.0)])   # S'efface vers zéro.
	var tex_grad := GradientTexture2D.new()                        # Texture du dégradé.
	tex_grad.gradient = grad                                       # Associe le dégradé.
	tex_grad.width = 128                                           # Largeur de texture.
	tex_grad.height = 128                                          # Hauteur de texture.
	ombre_fond.texture = tex_grad                                  # Applique la texture.

	var pos_titre := Vector2(28, 22)                               # Position du grand titre.
	var pos_menu := Vector2(40, 152)                               # Position de la liste des choix (place à gauche pour le triangle).
	var alignement := HORIZONTAL_ALIGNMENT_LEFT                    # Alignement des lignes du menu.
	var pos_dev := Vector2(546, 334)                               # Coin du tout petit « Développeur ».

	match variante:                                                # Adapte la mise en page à chaque décor :
		"A":
			ombre_fond.position = Vector2(0, 0)                    #   ombre douce à gauche qui s'efface vers le village.
			ombre_fond.size = Vector2(290, 360)                    #   couvre la colonne gauche.
		"B":
			pos_titre = Vector2(400, 24)                           #   titre et choix calés à droite, laissant rivière et feu libres.
			pos_menu = Vector2(444, 150)                           #   aligné à droite avec marge pour le triangle à gauche.
			pos_dev = Vector2(16, 334)                             #   bouton Développeur en bas à gauche.
			tex_grad.fill_from = Vector2(1.0, 0.5)                 #   dégradé partant du bord droit.
			tex_grad.fill_to = Vector2(0.0, 0.5)                   #   s'efface vers le centre.
			ombre_fond.position = Vector2(360, 0)                  #   zone droite.
			ombre_fond.size = Vector2(280, 360)                    #   hauteur complète.
		"C":
			pos_titre = Vector2(28, 22)                            #   grand titre en haut à gauche dans le ciel libre.
			pos_menu = Vector2(40, 194)                            #   choix en bas à gauche sur la pente sombre.
			tex_grad.fill = GradientTexture2D.FILL_RADIAL          #   halo radial doux sans aucun bord visible.
			tex_grad.fill_from = Vector2(0.22, 0.68)               #   centre sous les choix.
			tex_grad.fill_to = Vector2(0.62, 0.22)                 #   s'efface bien avant les bords du rectangle.
			ombre_fond.position = Vector2(0, 140)                  #   zone basse gauche.
			ombre_fond.size = Vector2(360, 220)                    #   couvre les choix sans coupure nette.

	couche.add_child(ombre_fond)                                   # Ajoute la douce ombre de contraste (aucun cadre).

	var titre := StyleMenu.titre("ODYSSEY", 40, StyleMenu.OR)      # Grand titre avec la police décorative officielle (sans sous-titre).
	titre.horizontal_alignment = alignement                        # Aligné à gauche.
	titre.position = pos_titre                                     # Position du titre.
	titre.size = Vector2(218, 52)                                  # Taille du bloc titre.
	titre.add_theme_constant_override("outline_size", 4)           # Contour net autour des lettres.
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))   # Ombre portée lisible.
	titre.add_theme_constant_override("shadow_offset_x", 2)        # Décalage X de l'ombre.
	titre.add_theme_constant_override("shadow_offset_y", 2)        # Décalage Y de l'ombre.
	couche.add_child(titre)                                        # Ajoute le titre.

	var triangle := StyleMenu.texte("▸", 13, StyleMenu.OR_VIF)     # Petit triangle posé À GAUCHE sans pousser « Continuer ».
	triangle.position = pos_menu + Vector2(-13, 0)                 # Placé juste à gauche du premier mot.
	triangle.size = Vector2(12, 20)                                # Taille fixe pour le curseur.
	triangle.add_theme_color_override("font_outline_color", StyleMenu.NOIR)   # Contour noir net.
	triangle.add_theme_constant_override("outline_size", 3)        # Épaisseur du contour.
	triangle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))   # Ombre portée.
	triangle.add_theme_constant_override("shadow_offset_x", 1)     # Décalage X ombre.
	triangle.add_theme_constant_override("shadow_offset_y", 2)     # Décalage Y ombre.
	couche.add_child(triangle)                                     # Ajoute le triangle curseur à gauche.

	var pile := VBoxContainer.new()                                # Liste verticale épurée des 5 choix parfaitement alignés.
	pile.position = pos_menu                                       # Même bord gauche pour les 5 mots.
	pile.size = Vector2(196, 150)                                  # Taille du conteneur.
	pile.add_theme_constant_override("separation", 5)              # Espacement vertical entre les choix.
	couche.add_child(pile)                                         # Ajoute la pile de choix.

	for i in CHOIX_MENU.size():                                    # Ajoute chaque choix sans préfixe pour un alignement exact :
		var actif: bool = (i == 0)                                 #   « Continuer » est mis en valeur comme choix actif.
		var l := StyleMenu.texte(CHOIX_MENU[i], 13, StyleMenu.OR_VIF if actif else StyleMenu.TEXTE)   # Texte nu aligné.
		l.horizontal_alignment = alignement                        #   alignement à gauche identique pour tous.
		l.add_theme_color_override("font_outline_color", StyleMenu.NOIR)   # Contour noir lisible.
		l.add_theme_constant_override("outline_size", 3)           #   épaisseur du contour.
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))   # Ombre portée.
		l.add_theme_constant_override("shadow_offset_x", 1)        #   décalage X ombre.
		l.add_theme_constant_override("shadow_offset_y", 2)        #   décalage Y ombre.
		pile.add_child(l)                                          #   ajoute la ligne au menu.

	var dev := StyleMenu.texte("Développeur", 8, StyleMenu.TEXTE_PALE)   # Tout petit « Développeur » dans un coin.
	dev.position = pos_dev                                         # Position dans le coin libre.
	dev.size = Vector2(82, 16)                                     # Petite taille discrète.
	dev.modulate.a = 0.78                                          # Légèrement atténué.
	dev.add_theme_color_override("font_outline_color", StyleMenu.NOIR)   # Contour lisible.
	dev.add_theme_constant_override("outline_size", 2)             # Épaisseur contour.
	couche.add_child(dev)                                          # Ajoute le bouton discret.


# ================================================================== OUTILS DE CONSTRUCTION DE DÉCOR

# Crée une Zone avec ses deux calques Sol et Obstacles remplis d'herbe de base.
func _creer_zone_base(larg: int, haut: int) -> Zone:
	var zone := Zone.new()                                         # Crée la zone de décor.
	zone.ombres = false                                            # Pas d'ombres automatiques de gameplay ici.
	for nom in ["Sol", "Obstacles"]:                               # Crée les deux calques attendus par Zone :
		var c := TileMapLayer.new()                                #   nouveau calque de tuiles.
		c.name = nom                                               #   nomme Sol ou Obstacles.
		c.tile_set = TUILES                                        #   associe la planche LPC extérieure.
		zone.add_child(c)                                          #   ajoute le calque à la zone.
	add_child(zone)                                                # Ajoute la zone à la scène.
	for x in range(larg):                                          # Remplit le fond d'herbe naturelle avec légères variantes :
		for y in range(haut):                                      #   pour chaque case en Y :
			var h := posmod(x * 73856093 ^ y * 19349663, 7)        #     hachage déterministe de la case.
			var tuile := Vector2i(22, 3) if h < 4 else Vector2i(20 + h - 3, 5)   # Herbe unie ou touffue.
			zone.sol.set_cell(Vector2i(x, y), 0, tuile)            #     pose l'herbe dessous.
	return zone                                                    # Renvoie la zone prête.


# Ajoute un calque de tuiles (Terre, Eau...) au-dessus de Sol et sous Obstacles.
func _ajouter_couche_sol(zone: Zone, nom: String, z: int) -> TileMapLayer:
	var c := TileMapLayer.new()                                    # Nouveau calque de tuiles.
	c.name = nom                                                   # Nom lisible dans l'arbre.
	c.tile_set = TUILES                                            # Planche de tuiles extérieures.
	c.z_index = z                                                  # Profondeur sous les personnages/obstacles.
	zone.add_child(c)                                              # Ajouté après Sol pour dessiner par-dessus l'herbe.
	return c                                                       # Renvoie le calque créé.


# Marque un rectangle de coins pour le peintre de terrain.
func _marquer_rect_coins(coins: Dictionary, x0: int, y0: int, x1: int, y1: int) -> void:
	for x in range(x0, x1 + 1):                                    # Parcourt les colonnes de coins.
		for y in range(y0, y1 + 1):                                # Parcourt les lignes de coins.
			coins[Vector2i(x, y)] = true                           # Marque le coin comme appartenant au chemin.


# Pose une vraie Maison du jeu à la case (x, bas).
func _poser_maison(zone: Zone, x: int, bas: int, larg: int, porte: int, opt: Dictionary) -> Maison:
	var m := Maison.new()                                          # Instancie la vraie maison du jeu (maison.gd).
	m.largeur = larg                                               # Largeur en cases.
	m.porte_colonne = porte                                        # Colonne de la porte.
	m.style_mur = opt.get("mur", "jaune")                          # Couleur du mur.
	m.style_toit = opt.get("toit", "chaume")                       # Style de toit.
	m.a_pignon = opt.get("pignon", false)                          # Active ou non le pignon au-dessus de la porte.
	var nom_ens: String = opt.get("enseigne", "")                  # Nom éventuel de l'enseigne.
	m.a_enseigne = nom_ens != ""                                   # Active l'enseigne si renseignée.
	if m.a_enseigne:                                               # Si une enseigne est demandée :
		m.enseigne = nom_ens                                       #   définit son motif.
	var fen: Array[int] = []                                       # Liste typée des colonnes de fenêtres.
	for fc in opt.get("fenetres", []):                             # Copie chaque colonne demandée :
		fen.append(int(fc))                                        #   ajoute l'indice de fenêtre.
	m.fenetres = fen                                               # Applique les fenêtres.
	m.position = Vector2(x, bas) * 32.0                            # Positionne la maison sur la grille.
	zone.add_child(m)                                              # Ajoute la maison à la zone.
	return m                                                       # Renvoie la maison créée.


# Pose un étal de marché (bazar_marche).
func _poser_etal(zone: Zone, chemin: String, region: Rect2, pos: Vector2) -> void:
	var sp := Sprite2D.new()                                       # Crée le sprite de l'étal.
	sp.texture = load(chemin)                                      # Charge l'image d'étal.
	sp.region_enabled = true                                       # Active le découpage.
	sp.region_rect = region                                        # Découpe la région demandée.
	sp.position = pos                                              # Place l'étal sur la place.
	zone.add_child(sp)                                             # Ajoute l'étal à la zone.


# Ajoute une longue ombre portée matinale (orientée vers le bas-gauche, soleil à l'est).
func _ajouter_ombre_matin(zone: Zone, pos: Vector2, taille: Vector2) -> void:
	var sp := Sprite2D.new()                                       # Sprite d'ombre portée au sol.
	sp.texture = _creer_halo_radial(32, Color(0.08, 0.06, 0.16, 0.44))   # Teinte indigo plus marquée au lever du soleil.
	sp.scale = Vector2(taille.x / 56.0, taille.y / 60.0)           # Étire en longue ellipse au sol.
	sp.skew = -0.55                                                # Étire franchement l'ombre vers le bas-gauche.
	sp.position = pos                                              # Place l'ombre au pied de l'objet.
	sp.z_index = -6                                                # Au-dessus du sol, sous les personnages et décors.
	zone.add_child(sp)                                             # Ajoute l'ombre à la zone.


# Ajoute des volutes de fumée bien visibles qui s'élèvent doucement au-dessus d'une cheminée.
func _ajouter_fumee_cheminee(depart: Vector2) -> void:
	var tex := _creer_halo_radial(16, Color(1.0, 0.96, 0.90, 0.92))   # Volute claire et chaude dans le matin.
	for i in range(6):                                             # Six volutes décalées en cycle continu :
		var sp := Sprite2D.new()                                   #   sprite de la volute.
		sp.texture = tex                                           #   applique la texture douce.
		sp.z_index = 14                                            #   passe au-dessus des toits.
		add_child(sp)                                              #   ajoute à la scène.
		_fumees.append({                                           #   enregistre l'animation de montée :
			"sprite": sp, "depart": depart, "hauteur": 44.0, "derive": 5.0, "vent": -18.0,
			"vitesse": 0.24, "phase": float(i) / 6.0, "alpha_max": 0.85, "ech_min": 0.55, "ech_max": 1.60,
		})


# Ajoute un villageois animé qui marche entre deux points.
func _ajouter_marcheur(zone: Zone, pnj: String, a: Vector2, b: Vector2, vitesse: float, r_aller: int, r_retour: int) -> void:
	var dossier := "res://assets/graphismes/lpc/personnages/pnj/%s/standard/walk" % pnj   # Dossier des calques LPC.
	var noeud := Node2D.new()                                      # Nœud racine du villageois.
	noeud.position = a                                             # Position de départ.
	zone.add_child(noeud)                                          # Ajoute à la zone.
	var calques: Array = _monter_calques_lpc(noeud, dossier, r_aller, 0)   # Empile les calques LPC.
	_marcheurs.append({                                            # Enregistre le trajet aller-retour :
		"noeud": noeud, "calques": calques, "a": a, "b": b,
		"vitesse": vitesse, "phase": 0.15, "rangee_aller": r_aller, "rangee_retour": r_retour,
	})


# Ajoute un PNJ immobile (ex : commerçant derrière son étal).
func _ajouter_pnj_fixe(zone: Zone, pnj: String, pos: Vector2, rangee: int) -> void:
	var dossier := "res://assets/graphismes/lpc/personnages/pnj/%s/standard/walk" % pnj   # Dossier du PNJ.
	_ajouter_perso_lpc(zone, dossier, pos, rangee, 0)              # Pose le PNJ immobile.


# Assemble les calques PNG d'un personnage LPC dans un Node2D et renvoie ce nœud.
func _ajouter_perso_lpc(parent: Node, dossier: String, pos: Vector2, rangee: int, col: int) -> Node2D:
	var noeud := Node2D.new()                                      # Crée le conteneur du personnage.
	noeud.position = pos                                           # Place au sol.
	parent.add_child(noeud)                                        # Ajoute au parent.
	_monter_calques_lpc(noeud, dossier, rangee, col)               # Empile tous les calques PNG.
	return noeud                                                   # Renvoie le nœud.


# Empile tous les PNG triés d'un dossier LPC sur un nœud parent.
func _monter_calques_lpc(noeud: Node2D, dossier: String, rangee: int, col: int) -> Array:
	var fichiers := Array(DirAccess.get_files_at(dossier))         # Liste les fichiers du dossier.
	fichiers.sort()                                                # Trie par ordre de calque (corps, vêtements, cheveux).
	var calques: Array = []                                        # Liste des sprites créés.
	for f in fichiers:                                             # Parcourt chaque fichier :
		if not f.ends_with(".png"):                                #   ignore les fichiers non-images.
			continue
		var tex: Texture2D = load(dossier + "/" + f)               #   charge la planche LPC.
		var sp := Sprite2D.new()                                   #   crée le sprite du calque.
		sp.texture = tex                                           #   associe la texture.
		sp.hframes = maxi(1, tex.get_width() / 64)                 #   calcule le nombre de colonnes (64 px).
		sp.vframes = maxi(1, tex.get_height() / 64)                #   calcule le nombre de rangées (64 px).
		sp.frame_coords = Vector2i(col, clampi(rangee, 0, sp.vframes - 1))   # Sélectionne direction et cadre.
		sp.position = Vector2(0, -18)                              #   centre verticalement sur les pieds.
		noeud.add_child(sp)                                        #   ajoute au personnage.
		calques.append(sp)                                         #   mémorise le calque.
	return calques                                                 # Renvoie la liste des calques.


# Ajoute un oiseau animé qui traverse la scène.
func _ajouter_oiseau(parent: Node, pos0: Vector2, vitesse: float, phase: float, echelle := 1.0) -> void:
	var n := Node2D.new()                                          # Nœud racine de l'oiseau.
	n.position = pos0                                              # Position initiale.
	n.scale = Vector2(echelle, echelle)                            # Taille selon la distance.
	n.z_index = 15                                                 # Passe devant les toits et le ciel.
	parent.add_child(n)                                            # Ajoute à la scène.
	var sp := Sprite2D.new()                                       # Sprite animé du moineau.
	var tex: Texture2D = load(IMG_OISEAU)                          # Charge la planche du moineau.
	sp.texture = tex                                               # Associe la texture.
	sp.hframes = maxi(1, tex.get_width() / 32)                     # Nombre de colonnes (32 px).
	sp.vframes = maxi(1, tex.get_height() / 32)                    # Nombre de rangées (32 px).
	sp.frame_coords = Vector2i(0, mini(3, sp.vframes - 1))         # Rangée du vol vers la droite.
	n.add_child(sp)                                                # Ajoute le sprite.
	_sprites_animes.append({"sprite": sp, "cadence": 0.14, "cadres": [0, 1, 2, 1]})   # Battement d'ailes.
	_oiseaux.append({"noeud": n, "x0": pos0.x, "y0": pos0.y, "vitesse": vitesse, "phase": phase})   # Trajectoire.


# Ajoute un feu de camp (pierres, bûches croisées, flammes brillantes LPC et braises montantes).
func _ajouter_feu_de_camp(zone: Zone, pos: Vector2) -> void:
	var base := Node2D.new()                                       # Groupe du foyer.
	base.position = pos                                            # Place au centre de la clairière.
	zone.add_child(base)                                           # Ajoute à la zone.
	for i in range(7):                                             # Cercle de 7 petites pierres autour du foyer :
		var ang: float = float(i) * TAU / 7.0                      #   angle de la pierre.
		var pierre := Polygon2D.new()                              #   polygone de la pierre.
		pierre.polygon = PackedVector2Array([Vector2(-4, -2), Vector2(4, -2), Vector2(5, 2), Vector2(-5, 2)])   # Forme de galet.
		pierre.position = Vector2(cos(ang) * 12.0, sin(ang) * 6.0 + 3.0)   # Position en cercle aplati.
		pierre.color = Color(0.35, 0.33, 0.38)                     # Gris pierre.
		base.add_child(pierre)                                     #   ajoute la pierre.
	for ang_deg in [-24.0, 24.0]:                                  # Deux bûches brunes croisées sous la flamme :
		var buche := Polygon2D.new()                               #   polygone de la bûche.
		buche.polygon = PackedVector2Array([Vector2(-10, -2), Vector2(10, -2), Vector2(10, 2), Vector2(-10, 2)])   # Bûche allongée.
		buche.rotation_degrees = ang_deg                           #   croise les bûches.
		buche.position = Vector2(0, 2)                             #   légèrement devant les flammes.
		buche.color = Color(0.45, 0.26, 0.14)                      #   brun chaud.
		base.add_child(buche)                                      #   ajoute la bûche.
	var mat_feu := CanvasItemMaterial.new()                        # Matériau non assombri par la nuit :
	mat_feu.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED    #   les flammes restent vives dans la nuit.
	var flamme := Sprite2D.new()                                   # Flamme animée LPC sans la grille de cheminée.
	flamme.texture = load(IMG_FEU)                                 # Charge la planche des flammes.
	flamme.region_enabled = true                                   # Découpe uniquement la flamme.
	flamme.region_rect = Rect2(2, 0, 28, 22)                       # Premier cadre de flamme.
	flamme.position = Vector2(0, -9)                               # Posée sur les bûches.
	flamme.scale = Vector2(1.15, 1.15)                             # Flamme généreuse et chaleureuse.
	flamme.material = mat_feu                                      # Toujours lumineuse.
	base.add_child(flamme)                                         # Ajoute la flamme.
	_sprites_animes.append({                                       # Enregistre l'animation des flammes :
		"sprite": flamme, "region": true, "cadence": 0.11,
		"cadres": [Rect2(2, 0, 28, 22), Rect2(34, 0, 28, 22), Rect2(66, 0, 28, 22), Rect2(98, 0, 28, 22)],
	})
	var tex_braise := _creer_halo_radial(4, Color(1.0, 0.72, 0.22, 1.0))   # Bille lumineuse de braise.
	var mat_braise := CanvasItemMaterial.new()                     # Matériau additif lumineux pour les braises :
	mat_braise.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD      #   éclat additif.
	mat_braise.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   #   visible même dans la nuit bleue.
	for i in range(14):                                            # Quatorze braises chaudes qui montent du feu :
		var b := Sprite2D.new()                                    #   sprite de la braise.
		b.texture = tex_braise                                     #   texture orangée.
		b.material = mat_braise                                    #   brille dans le noir.
		b.z_index = 14                                             #   passe devant les arbres.
		zone.add_child(b)                                          #   ajoute à la zone.
		_fumees.append({                                           #   enregistre la montée en spirale douce :
			"sprite": b, "depart": pos + Vector2(randf_range(-7.0, 7.0), -10), "hauteur": 52.0, "derive": 7.0,
			"vent": 4.0, "vitesse": 0.42 + float(i % 3) * 0.08, "phase": float(i) / 14.0, "alpha_max": 1.0, "ech_min": 0.85, "ech_max": 0.25,
		})


# Ajoute une touffe d'herbes hautes (optionnellement animée au vent).
func _ajouter_touffe_herbe(parent: Node, pos: Vector2, au_vent: bool, amp := 0.22) -> Sprite2D:
	var sp := Sprite2D.new()                                       # Sprite de touffe d'herbe.
	sp.texture = load(IMG_HERBES)                                  # Planche des hautes herbes.
	sp.region_enabled = true                                       # Découpe une des 3 variantes.
	var variante_x: int = (int(pos.x) % 3) * 32                    # Choisit une variante selon X.
	sp.region_rect = Rect2(variante_x, 0, 32, 24)                  # Rectangle de la touffe.
	sp.position = pos                                              # Position au sol.
	sp.offset = Vector2(0, -12)                                    # Pivote depuis la base de la touffe.
	parent.add_child(sp)                                           # Ajoute au parent.
	if au_vent:                                                    # Si la touffe ondule au vent :
		_herbes_vent.append({"sprite": sp, "x": pos.x, "phase": pos.y * 0.03, "amp": amp})   # Enregistre pour _process.
	return sp                                                      # Renvoie la touffe.


# Ajoute des rayons obliques chauds et doux pour le lever du soleil (A).
func _ajouter_rayons_matin() -> void:
	var mat_add := CanvasItemMaterial.new()                        # Mélange additif pour des rayons lumineux chauds.
	mat_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD         # Additionne la lumière dorée.
	var soleil := Sprite2D.new()                                   # Lueur chaude du soleil levant en haut à droite.
	soleil.texture = _creer_halo_radial(240, Color(1.0, 0.76, 0.34, 0.26))   # Or chaud.
	soleil.position = Vector2(615, 10)                             # Vient de l'est.
	soleil.z_index = 17                                            # Par-dessus le village.
	soleil.material = mat_add                                      # Éclat doux.
	add_child(soleil)                                              # Ajoute la lueur solaire.
	var grad := Gradient.new()                                     # Dégradé doux des bords vers le cœur du rayon :
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])             #   transparent -> doré -> transparent.
	grad.colors = PackedColorArray([Color(1.0, 0.82, 0.42, 0.0), Color(1.0, 0.84, 0.46, 0.14), Color(1.0, 0.82, 0.42, 0.0)])
	var tex_rayon := GradientTexture2D.new()                       # Texture dégradée sans bord dur.
	tex_rayon.gradient = grad                                      # Associe le dégradé transversal.
	tex_rayon.width = 64                                           # Largeur de la texture.
	tex_rayon.height = 64                                          # Hauteur de la texture.
	for i in range(4):                                             # Quatre grands rayons obliques doux :
		var sp := Sprite2D.new()                                   #   sprite incliné pour des bords parfaitement fondus.
		sp.texture = tex_rayon                                     #   texture à bords doux.
		sp.scale = Vector2(1.4 + float(i % 2) * 0.5, 8.5)          #   allongé en grand faisceau diagonal.
		sp.rotation_degrees = 26.0                                 #   angle oblique depuis le soleil levant.
		sp.position = Vector2(210.0 + float(i) * 115.0, 175.0)     #   réparti dans le ciel et la place.
		sp.material = mat_add                                      #   lumière additive douce.
		sp.z_index = 18                                            #   passe devant le décor.
		add_child(sp)                                              #   ajoute le rayon doux.


# Ajoute des reflets orange du feu de camp qui dansent sur la rivière la nuit (B).
func _ajouter_reflets_eau(centre: Vector2) -> void:
	var tex := _creer_halo_radial(9, Color(1.0, 0.58, 0.18, 1.0))  # Reflet orangé chaud du feu.
	var mat := CanvasItemMaterial.new()                            # Matériau lumineux non assombri par la nuit :
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD             #   éclat additif sur l'eau.
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED        #   reste brillant malgré CanvasModulate.
	for i in range(11):                                            # Onze traînées de reflets sur la rivière :
		var sp := Sprite2D.new()                                   #   sprite du reflet.
		sp.texture = tex                                           #   texture orangée.
		sp.material = mat                                          #   lumineux sur l'eau.
		sp.scale = Vector2(2.4 - float(i % 3) * 0.4, 0.38)         #   étiré horizontalement comme une ride d'eau.
		sp.z_index = -5                                            #   sur l'eau, sous le pont.
		var base := centre + Vector2(sin(float(i) * 1.5) * 26.0, float(i - 5) * 20.0)   # Réparti le long de la rivière.
		add_child(sp)                                              #   ajoute le reflet.
		_lucioles.append({"sprite": sp, "base": base, "vx": 1.4, "vy": 0.3, "ax": 4.0, "ay": 1.0, "va": 4.2, "a_base": 0.88, "p": float(i)})   # Scintille.


# Ajoute des lucioles ou poussières dorées flottantes (non assombries si lumineuses).
func _ajouter_particules_dorees(parent: Node, nombre: int, couleur: Color, alpha: float, lumineux := false) -> void:
	var rng := RandomNumberGenerator.new()                         # Graine fixe pour placer les éclats.
	rng.seed = 4242                                                # Graine reproductible.
	var tex := _creer_halo_radial(5, couleur)                      # Point doux coloré.
	var mat: CanvasItemMaterial = null                             # Matériau optionnel pour briller la nuit.
	if lumineux:                                                   # Si les particules doivent briller dans le noir :
		mat = CanvasItemMaterial.new()                             #   crée le matériau.
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD         #   mélange additif.
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED    #   ignore l'assombrissement de CanvasModulate.
	for i in range(nombre):                                        # Crée chaque luciole / poussière :
		var sp := Sprite2D.new()                                   #   sprite de la particule.
		sp.texture = tex                                           #   texture douce.
		sp.z_index = 16                                            #   passe au-dessus du décor.
		if mat != null:                                            #   si lumineux :
			sp.material = mat                                      #     applique le matériau brillant.
		parent.add_child(sp)                                       #   ajoute au parent.
		var base := Vector2(rng.randf_range(20, 620), rng.randf_range(40, 330))   # Position de base.
		_lucioles.append({                                         #   enregistre le mouvement flottant :
			"sprite": sp, "base": base,
			"vx": rng.randf_range(0.5, 1.4), "vy": rng.randf_range(0.4, 1.1),
			"ax": rng.randf_range(6.0, 16.0), "ay": rng.randf_range(4.0, 10.0),
			"va": rng.randf_range(1.6, 3.2), "a_base": alpha, "p": rng.randf_range(0.0, TAU),
		})


# Dessine le grand ciel du soir, les étoiles, les nuages doux et la fine fissure mystérieuse à halo violet (C).
func _dessiner_ciel_soir() -> void:
	var ciel := TextureRect.new()                                  # Dégradé continu du crépuscule.
	ciel.position = Vector2(0, 0)                                  # Coin haut-gauche.
	ciel.size = Vector2(640, 245)                                  # Couvre tout le haut jusqu'aux collines.
	ciel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE              # Redimensionnement libre.
	ciel.stretch_mode = TextureRect.STRETCH_SCALE                  # Étire le dégradé.
	var grad := Gradient.new()                                     # Couleurs du crépuscule.
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.52, 0.78, 1.0])   # Étapes verticales.
	grad.colors = PackedColorArray([                               # Du bleu nuit au doré de l'horizon :
		Color(0.06, 0.07, 0.18), Color(0.15, 0.13, 0.30),
		Color(0.36, 0.21, 0.36), Color(0.76, 0.44, 0.30), Color(0.95, 0.72, 0.40),
	])
	var tex_ciel := GradientTexture2D.new()                        # Texture verticale du ciel.
	tex_ciel.gradient = grad                                       # Associe le dégradé.
	tex_ciel.fill_from = Vector2(0.5, 0.0)                         # Départ en haut.
	tex_ciel.fill_to = Vector2(0.5, 1.0)                           # Arrivée à l'horizon.
	ciel.texture = tex_ciel                                        # Applique la texture.
	add_child(ciel)                                                # Ajoute le ciel.

	for nuage_info in [[95, 62, 1.2], [235, 112, 0.9], [520, 88, 1.1]]:   # Nuages doux du soir :
		var nuage := Sprite2D.new()                                #   sprite de nuage.
		nuage.texture = _creer_halo_radial(36, Color(0.88, 0.56, 0.46, 0.22))   # Teinte rosée du couchant.
		nuage.scale = Vector2(nuage_info[2] * 2.2, 0.38)           #   étiré horizontalement.
		nuage.position = Vector2(nuage_info[0], nuage_info[1])     #   place dans le ciel.
		add_child(nuage)                                           #   ajoute le nuage.

	_calque_etoiles = Node2D.new()                                 # Étoiles discrètes dans le haut du ciel.
	add_child(_calque_etoiles)                                     # Ajoute le calque des étoiles.
	var rng := RandomNumberGenerator.new()                         # Graine fixe pour les étoiles.
	rng.seed = 909                                                 # Graine reproductible.
	for i in range(30):                                            # Trente étoiles scintillantes :
		var e := ColorRect.new()                                   #   petit pixel d'étoile.
		e.size = Vector2(2, 2) if (i % 6 == 0) else Vector2(1, 1)  #   quelques-unes un peu plus grosses.
		e.position = Vector2(rng.randf_range(20, 620), rng.randf_range(10, 128))   # Haut du ciel.
		e.color = Color(0.98, 0.94, 0.85)                          #   blanc chaud.
		e.set_meta("phase", rng.randf_range(0.0, TAU))             #   phase de scintillement.
		_calque_etoiles.add_child(e)                               #   ajoute l'étoile.

	_fissure_lumiere = Node2D.new()                                # Fine fissure mystérieuse à halo violet (pas un éclair).
	_fissure_lumiere.position = Vector2(344, 72)                   # Flotte dans le ciel dégagé du soir.
	add_child(_fissure_lumiere)                                    # Ajoute la fissure.
	var halo_ext := Sprite2D.new()                                 # Grand halo violet diffus autour de la faille.
	halo_ext.texture = _creer_halo_radial(48, Color(0.58, 0.24, 0.92, 0.42))   # Halo violet mystérieux.
	halo_ext.scale = Vector2(0.55, 1.35)                           # Étiré verticalement le long de la faille.
	_fissure_lumiere.add_child(halo_ext)                           # Ajoute le halo externe.
	var halo_int := Sprite2D.new()                                 # Cœur lavande plus lumineux.
	halo_int.texture = _creer_halo_radial(24, Color(0.84, 0.62, 1.0, 0.55))   # Lavande doux.
	halo_int.scale = Vector2(0.32, 1.45)                           # Suit la forme fine de la fissure.
	_fissure_lumiere.add_child(halo_int)                           # Ajoute le halo interne.
	var img_fissure := Image.create(13, 64, false, Image.FORMAT_RGBA8)   # Fissure en pixels fins et effilés (aucun zigzag d'éclair).
	for py in range(64):                                           # Trace la faille pixel par pixel :
		var t: float = float(py) / 63.0                            #   progression de haut en bas (0..1).
		var cx: int = 6 + int(round(sin(t * PI * 1.4) * 1.2))      #   courbe organique très douce.
		var env: float = sin(t * PI)                               #   effilement aux deux extrémités.
		if env > 0.08:                                             #   trace le cœur pâle et le liseré violet :
			img_fissure.set_pixel(cx, py, Color(0.96, 0.90, 1.0, minf(1.0, env * 1.4)))   # Cœur blanc-lavande de 1 px.
			if env > 0.45:                                         #   liseré violet très fin au milieu :
				img_fissure.set_pixel(cx - 1, py, Color(0.75, 0.45, 0.98, env * 0.65))   # Bord gauche.
				img_fissure.set_pixel(cx + 1, py, Color(0.75, 0.45, 0.98, env * 0.65))   # Bord droit.
	var sp_fissure := Sprite2D.new()                               # Sprite pixel-art de la fine fissure.
	sp_fissure.texture = ImageTexture.create_from_image(img_fissure)   # Applique l'image de la fissure.
	_fissure_lumiere.add_child(sp_fissure)                         # Ajoute le cœur de la fissure.


# Dessine plusieurs plans de collines en pixels (de plus en plus clairs au loin) et les vraies silhouettes de Valcreux (C).
func _dessiner_village_lointain() -> void:
	# Plan 1 (le plus loin, le plus clair/brumeux dans la lumière du soir).
	add_child(_creer_couche_colline_pixels(0.0, 174.0, 166.0, 240.0, 3, Color(0.46, 0.30, 0.42), Color(0.62, 0.42, 0.44)))
	# Plan 2 (intermédiaire, un peu plus soutenu).
	add_child(_creer_couche_colline_pixels(0.0, 190.0, 180.0, 240.0, 7, Color(0.30, 0.21, 0.34), Color(0.42, 0.29, 0.40)))
	# Plan 3 (colline derrière Valcreux, plus sombre).
	add_child(_creer_couche_colline_pixels(0.0, 206.0, 194.0, 240.0, 13, Color(0.18, 0.14, 0.25), Color(0.26, 0.20, 0.32)))

	var lueur_val := Sprite2D.new()                                # Douce lueur chaude des lanternes du village au loin.
	lueur_val.texture = _creer_halo_radial(64, Color(1.0, 0.72, 0.34, 0.18))   # Halo doré discret.
	lueur_val.scale = Vector2(1.8, 0.55)                           # Étiré sur la vallée.
	lueur_val.position = Vector2(270, 202)                         # Centré sur Valcreux.
	add_child(lueur_val)                                           # Ajoute la lueur du village.

	# Vraies petites silhouettes de maisons (toits pointus, cheminées, fenêtres jaunes, et un clocher).
	var maisons_loin := [
		{"x": 204, "y": 202, "w": 16, "h": 10, "toit": 8, "fens": [[3, 3], [10, 3]], "cheminee": true},
		{"x": 224, "y": 199, "w": 20, "h": 12, "toit": 10, "fens": [[4, 4], [13, 4], [8, 8]], "cheminee": false},
		{"x": 248, "y": 203, "w": 14, "h": 9, "toit": 7, "fens": [[5, 3]], "cheminee": true},
		{"x": 266, "y": 193, "w": 14, "h": 18, "toit": 15, "fens": [[5, 5], [5, 11]], "clocher": true},
		{"x": 284, "y": 198, "w": 18, "h": 12, "toit": 9, "fens": [[4, 4], [12, 4]], "cheminee": true},
		{"x": 306, "y": 202, "w": 15, "h": 9, "toit": 7, "fens": [[3, 3], [9, 3]], "cheminee": false},
		{"x": 324, "y": 204, "w": 12, "h": 8, "toit": 6, "fens": [[4, 3]], "cheminee": false},
	]
	for ml in maisons_loin:                                        # Construit chaque petite silhouette en pixel art :
		var vx: int = ml["x"]                                      #   position X de la maison.
		var vy: int = ml["y"]                                      #   sommet du mur.
		var vw: int = ml["w"]                                      #   largeur du mur.
		var vh: int = ml["h"]                                      #   hauteur du mur.
		var th: int = ml["toit"]                                   #   hauteur du toit pointu.
		var mur := ColorRect.new()                                 #   corps sombre de la maison.
		mur.position = Vector2(vx, vy)                             #   place le mur.
		mur.size = Vector2(vw, vh)                                 #   taille du mur.
		mur.color = Color(0.09, 0.08, 0.15)                        #   silhouette sombre du soir.
		add_child(mur)                                             #   ajoute le mur.
		var toit := Polygon2D.new()                                #   toit pointu (ou flèche de clocher).
		toit.polygon = PackedVector2Array([Vector2(vx - 2, vy), Vector2(vx + vw * 0.5, vy - th), Vector2(vx + vw + 2, vy)])   # Triangle pointu.
		toit.color = Color(0.14, 0.10, 0.19)                       #   toit légèrement distinct du mur.
		add_child(toit)                                            #   ajoute le toit.
		if ml.get("clocher", false):                               #   si c'est le clocher du village :
			var fleche := ColorRect.new()                          #     petite croix / pointe fine au sommet du clocher.
			fleche.position = Vector2(vx + int(vw * 0.5) - 1, vy - th - 4)   # Au sommet de la flèche.
			fleche.size = Vector2(1, 4)                            #     trait vertical fin.
			fleche.color = Color(0.14, 0.10, 0.19)                 #     même teinte que la flèche.
			add_child(fleche)                                      #     ajoute la pointe du clocher.
		elif ml.get("cheminee", false):                            #   sinon petite cheminée éventuelle :
			var chem := ColorRect.new()                            #     bloc de cheminée.
			chem.position = Vector2(vx + vw - 4, vy - th + 1)      #     sur le pan du toit.
			chem.size = Vector2(3, 4)                              #     petite cheminée en pixels.
			chem.color = Color(0.11, 0.08, 0.16)                   #     silhouette sombre.
			add_child(chem)                                        #     ajoute la cheminée.
		for fp in ml["fens"]:                                      #   ajoute les petites fenêtres jaunes allumées :
			var fen := ColorRect.new()                             #     carreau illuminé.
			fen.position = Vector2(vx + fp[0], vy + fp[1])         #     position sur le mur.
			fen.size = Vector2(2, 2)                               #     petite fenêtre pixel art.
			fen.color = Color(1.0, 0.84, 0.40, 0.95)               #     jaune chaud.
			add_child(fen)                                         #     ajoute la fenêtre.


# Calcule la hauteur Y de la crête pixel-art pour une coordonnée X donnée (colline avant en C).
func _hauteur_colline_avant(x: float) -> float:
	var frac: float = clampf(x / 639.0, 0.0, 1.0)                  # Progression horizontale 0..1.
	var base_y: float = lerpf(232.0, 190.0, frac)                  # Pente générale de gauche à droite.
	return base_y + sin(frac * TAU * 1.5 + 11.0) * 8.0 + cos(frac * TAU * 3.7 + 5.5) * 4.0 + sin(x * 0.08 + 11.0) * 1.5   # Même relief que la colline.


# Génère une couche de colline en vrais pixels (pas de lignes droites) entre y_debut et y_bas.
func _creer_couche_colline_pixels(_x0: float, y_gauche: float, y_droite: float, y_bas: int, graine: int, couleur_corps: Color, couleur_crete: Color) -> Sprite2D:
	var larg: int = 640                                            # Largeur de l'écran logique.
	var haut: int = y_bas                                          # Hauteur de l'image générée.
	var img := Image.create(larg, haut, false, Image.FORMAT_RGBA8) # Image pixel-art de la colline.
	for x in range(larg):                                          # Parcourt chaque colonne de pixels :
		var frac: float = float(x) / float(larg - 1)               #   progression horizontale 0..1.
		var base_y: float = lerpf(y_gauche, y_droite, frac)        #   pente générale de gauche à droite.
		var onde: float = sin(frac * TAU * 1.5 + float(graine)) * 8.0 + cos(frac * TAU * 3.7 + float(graine) * 0.5) * 4.0 + sin(float(x) * 0.08 + float(graine)) * 1.5   # Relief naturel.
		var crete_y: int = clampi(int(round(base_y + onde)), 0, haut - 1)   # Crête quantifiée au pixel près.
		for y in range(crete_y, haut):                             #   remplit du sommet jusqu'en bas :
			var c: Color = couleur_crete if y < crete_y + 3 else couleur_corps   # Liseré de crête plus clair de 3 px.
			img.set_pixel(x, y, c)                                 #   pose le pixel.
	var sp := Sprite2D.new()                                       # Sprite affichant la couche de colline.
	sp.centered = false                                            # Origine en haut à gauche (0, 0).
	sp.texture = ImageTexture.create_from_image(img)               # Texture pixel-art nette.
	return sp                                                      # Renvoie la couche prête.


# Fabrique une texture ronde à dégradé doux (pour halos, fumée, braises et lucioles).
func _creer_halo_radial(rayon: int, couleur: Color) -> ImageTexture:
	var taille := rayon * 2                                        # Diamètre de la texture carrée.
	var img := Image.create(taille, taille, false, Image.FORMAT_RGBA8)   # Image RGBA.
	var centre := Vector2(rayon, rayon)                            # Centre du disque.
	for y in taille:                                               # Parcourt les lignes :
		for x in taille:                                           #   parcourt les colonnes :
			var d := centre.distance_to(Vector2(x, y)) / float(rayon)   # Distance normalisée 0..1.
			if d < 1.0:                                            #   à l'intérieur du cercle :
				var a := pow(1.0 - d, 2.0) * couleur.a             #     atténuation quadratique douce.
				img.set_pixel(x, y, Color(couleur.r, couleur.g, couleur.b, a))   # Pose le pixel.
	return ImageTexture.create_from_image(img)                     # Renvoie la texture prête.
