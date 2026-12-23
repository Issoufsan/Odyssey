# maquette_paysages.gd : 6 nouveaux paysages (D à I) pour le menu du tout premier lancement.
# Hérite de maquette_premier.gd sans modifier les scènes A, B, C existantes.
# Style RDR2 : premier plan sombre, sujet éclairé à droite, un seul mouvement fort, jamais de personnage principal.

extends "res://outils/maquettes_menu/maquette_premier.gd"

const IMG_LOUP := "res://assets/graphismes/lpc/monstres/loups/wolfsheet1_0.png"   # Loup sauvage gris-brun.
const IMG_EPEE := "res://assets/graphismes/lpc/objets/icones/rpg/W_Sword001.png"    # Épée en acier pour le camp.

@export_enum(                                                      # Modes disponibles pour les 6 nouveaux paysages.
	"premier_D",
	"premier_E",
	"premier_F",
	"premier_G",
	"premier_H",
	"premier_I"
) var paysage := "premier_D"

var _bles_vagues: Array = []                                       # Tuiles de blé qui ondoient en vagues sous le vent (E).
var _reflets_lune: Array = []                                      # Bandes de reflet lunaire sur le lac (F).
var _lanternes_orage: Array = []                                   # Lanternes qui se balancent sous l'orage (G).
var _eclair_rect: ColorRect = null                                 # Voile blanc d'éclair pour l'orage (G).
var _braises_lum: PointLight2D = null                              # Lumière rouge-orange des braises du camp (H).
var _braises_halo: Sprite2D = null                                 # Halo des braises (H).
var _yeux_noir: Array = []                                         # Yeux qui brillent dans le noir de la forêt (H).
var _nuages_lune: Array = []                                       # Voiles de nuages devant la lune (I).


# Construit le paysage demandé puis pose l'interface épurée du tout premier lancement.
func _ready() -> void:
	match paysage:                                                 # Aiguille vers l'un des 6 paysages :
		"premier_D":
			_construire_pont_valcreux_aube()                       #   D : pont de Valcreux à l'aube, brume, moineaux.
		"premier_E":
			_construire_champs_couchant()                          #   E : champs de blé au couchant, vagues, épouvantail.
		"premier_F":
			_construire_lac_nuit()                                 #   F : lac la nuit, pleine lune, lucioles, nénuphars.
		"premier_G":
			_construire_marche_orage()                             #   G : place du marché sous l'orage, personne.
		"premier_H":
			_construire_camp_abandonne()                           #   H : camp abandonné, braises, tente, épée, yeux.
		"premier_I":
			_construire_loup_lune()                                #   I : loup seul sur un rocher devant la lune.
	_construire_interface_cinema(CHOIX_PREMIER, "gauche")          # Menu épuré à gauche (sans Continuer ni Charger).


# Anime le mouvement fort propre à chaque paysage en plus des animations héritées.
func _process(delta: float) -> void:
	super._process(delta)                                          # Joue les animations de base (oiseaux, brume, pluie...).
	for b in _bles_vagues:                                         # Vagues de vent dans le blé (E) :
		var sp: Sprite2D = b["sprite"]                             #   tuile de blé.
		var onde: float = sin(_temps * 2.4 - b["x"] * 0.025)       #   onde qui voyage de gauche à droite.
		sp.skew = onde * 0.14                                      #   penche les épis au passage de la rafale.
		sp.modulate = Color(1.0 + maxf(0.0, onde) * 0.12, 1.0 + maxf(0.0, onde) * 0.06, 1.0)
	for r in _reflets_lune:                                        # Reflet de la pleine lune sur le lac (F) :
		var rect: ColorRect = r["rect"]                            #   bande lumineuse sur l'eau.
		rect.position.x = r["x0"] + sin(_temps * 1.9 + r["phase"]) * r["amp"]   # Ondule doucement.
		rect.modulate.a = r["alpha"] * (0.7 + 0.3 * sin(_temps * 2.4 + r["phase"]))
	for l in _lanternes_orage:                                     # Lanternes qui se balancent sous l'orage (G) :
		var noeud: Node2D = l["noeud"]                             #   support de la lanterne.
		noeud.rotation = sin(_temps * 3.1 + l["phase"]) * 0.22     #   balancement vif dans la rafale.
	if _eclair_rect != null:                                       # Éclairs brefs de l'orage (G) :
		var cycle: float = fmod(_temps, 3.2)                       #   un cycle toutes les 3,2 secondes.
		var flash: float = 0.0                                     #   intensité du flash.
		if cycle > 1.15 and cycle < 1.27:                          #   premier éclair sec.
			flash = 0.55
		elif cycle > 1.33 and cycle < 1.42:                        #   réplique rapide.
			flash = 0.35
		_eclair_rect.color.a = flash                               #   applique l'éclair sur toute la scène.
	if _braises_lum != null:                                       # Braises qui rougeoient doucement (H) :
		var lueur: float = 0.78 + 0.22 * sin(_temps * 3.4)         #   respiration lente des braises.
		_braises_lum.energy = 1.45 * lueur                         #   varie la portée rouge-orange.
		if _braises_halo != null:
			_braises_halo.scale = Vector2(lueur, lueur)            #   pulse le halo au sol.
	for y_info in _yeux_noir:                                      # Yeux brillants dans le noir (H) :
		var g: Node2D = y_info["noeud"]                            #   paire d'yeux.
		var cligne: float = fmod(_temps + y_info["phase"], 4.5)    #   clignement naturel espacé.
		g.visible = not (cligne > 4.25 and cligne < 4.42)          #   ferme les yeux brièvement.
	for n in _nuages_lune:                                         # Nuages fins devant la pleine lune (I) :
		var sp: Sprite2D = n["sprite"]                             #   voile sombre.
		sp.position.x = n["x0"] + fmod(_temps * n["vit"], 240.0) - 120.0   # Glisse lentement devant la lune.


# ================================================================== D : PONT DE VALCREUX À L'AUBE

# Compose le pont de bois de Valcreux à l'aube, la rivière embrumée et des moineaux qui s'envolent.
func _construire_pont_valcreux_aube() -> void:
	_dessiner_ciel_aube()                                          # Ciel d'aube rose et doré.
	add_child(_creer_couche_colline_pixels(                        # Colline lointaine dans la brume matinale.
		0.0, 152.0, 144.0, 210, 12, Color(0.24, 0.25, 0.38), Color(0.36, 0.33, 0.46)
	))
	var crete := _creer_bande_horizon(                             # Crête herbeuse ondulée haut et bas : zéro ligne droite.
		192.0, 186.0, 234, 31, Color(0.14, 0.28, 0.14), Color(0.20, 0.36, 0.18)
	)
	crete.z_index = -2
	add_child(crete)

	var zone := _creer_zone_prairie_aube()                         # Sol herbeux de la moitié basse (y >= 224).
	zone.sol.z_index = -12                                         # Passe sous la bande d'horizon.
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)   # Calque du chemin vers le pont.
	var couche_eau := _ajouter_couche_sol(zone, "Eau", -9)         # Calque de la rivière.
	var eau := {}                                                  # Lit de la rivière qui passe sous le pont.
	for x in range(11, 15):                                        # Colonnes de la rivière :
		for y in range(7, 14):                                     #   du haut de la berge jusqu'en bas.
			eau[Vector2i(x, y)] = true
	Terrain.nettoyer(eau)                                          # Lisse les berges.
	Terrain.peindre(couche_eau, eau, Terrain.EAU)                  # Peint l'eau animée.
	Terrain.animer_eau(couche_eau)                                 # Active le courant.

	var chemin := {}                                               # Chemin de terre qui traverse le pont d'ouest en est.
	Terrain.chemin(chemin, [Vector2(6, 8.5), Vector2(18, 8.5)], 1.5)
	Terrain.nettoyer(chemin)
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)

	var pont := Pont.poser(zone, 8, 10, 15, 2)                     # Vrai pont de bois de Valcreux (rangée 8, colonnes 10 à 15).
	pont.position.y = -1

	Decor.poser(zone, "quenouilles", Vector2i(10, 11))             # Roseaux sur la rive gauche.
	Decor.poser(zone, "nenuphars", Vector2i(12, 12))               # Nénuphars sur la rivière, en aval du pont.
	Decor.poser(zone, "rocher_gros", Vector2i(16, 10))             # Rocher près de la berge droite.
	Decor.poser(zone, "panneau", Vector2i(9, 7))                   # Poteau de direction avant le pont.
	Decor.poser(zone, "chene", Vector2i(8, 7))                     # Chêne sur la rive gauche.
	Decor.poser(zone, "sapin", Vector2i(17, 7))                    # Sapin sur la rive droite.

	var cadre_g := Decor.poser(zone, "chene", Vector2i(1, 12))     # Arbre sombre au premier plan gauche (cadre RDR2).
	cadre_g.modulate = Color(0.26, 0.26, 0.34)
	var cadre_d := Decor.poser(zone, "sapin", Vector2i(19, 12))    # Sapin sombre au premier plan droit.
	cadre_d.modulate = Color(0.24, 0.24, 0.32)

	_ajouter_nappe_brume(self, Vector2(416, 232), Vector2(4.2, 0.55), Color(0.95, 0.90, 0.86, 1.0), 0.42, 0.0)   # Brume sur l'eau.
	_ajouter_nappe_brume(self, Vector2(420, 290), Vector2(4.8, 0.50), Color(0.92, 0.88, 0.94, 1.0), 0.36, 1.6)   # Nappe basse.

	_ajouter_oiseau(self, Vector2(310, 168), 48.0, 0.2, 0.85)      # Volée de moineaux qui s'envolent au-dessus du pont :
	_ajouter_oiseau(self, Vector2(350, 146), 54.0, 1.1, 0.78)      #   deuxième moineau.
	_ajouter_oiseau(self, Vector2(386, 174), 44.0, 2.0, 0.72)      #   troisième moineau.
	_ajouter_oiseau(self, Vector2(420, 134), 50.0, 2.8, 0.68)      #   quatrième moineau plus haut.

	var aube := CanvasModulate.new()                               # Lumière fraîche et rose-dorée de l'aube.
	aube.color = Color(0.78, 0.74, 0.86)
	add_child(aube)

	var lum_pont := PointLight2D.new()                             # Lueur dorée du soleil levant sur le pont.
	lum_pont.position = Vector2(416, 240)
	lum_pont.texture = _creer_halo_radial(210, Color(1, 1, 1, 1))
	lum_pont.color = Color(1.0, 0.78, 0.48)
	lum_pont.energy = 1.25
	add_child(lum_pont)


# ================================================================== E : CHAMPS DE BLÉ AU SOLEIL COUCHANT

# Compose les champs de blé dorés au couchant, le vent en vagues et un épouvantail solitaire.
func _construire_champs_couchant() -> void:
	_dessiner_ciel_couchant()                                      # Ciel rouge-orangé et or du soleil couchant.
	var crete := _creer_bande_horizon(                             # Colline sombre ondulée haut et bas : zéro ligne droite.
		194.0, 182.0, 234, 44, Color(0.18, 0.28, 0.10), Color(0.32, 0.24, 0.14)
	)
	crete.z_index = -2
	add_child(crete)

	var zone := _creer_zone_prairie_aube()                         # Sol herbeux bas (y >= 224).
	zone.sol.z_index = -12
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)   # Sentier de terre entre les champs.
	var chemin := {}
	Terrain.chemin(chemin, [Vector2(0, 10), Vector2(12, 9.5), Vector2(21, 11)], 1.3)
	Terrain.nettoyer(chemin)
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)

	_poser_ble_ondulant(zone, Vector2i(7, 7), 6, 3)                # Champ de blé centre-gauche.
	_poser_ble_ondulant(zone, Vector2i(14, 7), 6, 3)               # Grand champ de blé côté droit.
	_poser_ble_ondulant(zone, Vector2i(8, 10), 10, 3)              # Champ au premier plan sud.

	Decor.poser_ligne(zone, "cloture_h", Vector2i(7, 7), Vector2i(12, 7))    # Clôture le long du champ.
	Decor.poser(zone, "epouvantail", Vector2i(16, 8))              # Épouvantail éclairé au cœur des blés.
	Decor.poser(zone, "botte_de_foin", Vector2i(5, 9))            # Botte de foin posée sur l'herbe dégagée à gauche.
	Decor.poser(zone, "fleurs_jaunes", Vector2i(13, 9))            # Fleurs sauvages au bord du sentier.

	var cadre_g := Decor.poser(zone, "pommier", Vector2i(2, 12))   # Arbre sombre au premier plan gauche (cadre RDR2).
	cadre_g.modulate = Color(0.32, 0.24, 0.20)
	var cadre_d := Decor.poser(zone, "chene", Vector2i(20, 12))    # Chêne sombre au premier plan droit.
	cadre_d.modulate = Color(0.28, 0.20, 0.18)

	var couchant := CanvasModulate.new()                           # Teinte ambre-cuivrée du soleil couchant.
	couchant.color = Color(0.95, 0.72, 0.50)
	add_child(couchant)

	var lum_epouv := PointLight2D.new()                            # Lumière rasante dorée sur l'épouvantail et le blé.
	lum_epouv.position = Vector2(496, 238)
	lum_epouv.texture = _creer_halo_radial(220, Color(1, 1, 1, 1))
	lum_epouv.color = Color(1.0, 0.72, 0.30)
	lum_epouv.energy = 1.45
	add_child(lum_epouv)


# ================================================================== F : LAC LA NUIT, PLEINE LUNE, LUCIOLES, NÉNUPHARS

# Compose un lac nocturne paisible avec la pleine lune reflétée sur l'eau, nénuphars et lucioles.
func _construire_lac_nuit() -> void:
	_dessiner_ciel_nuit_etoilee(204)                               # Ciel étoilé en haut de l'écran.
	_dessiner_lune(Vector2(455, 86), 24, Color(0.96, 0.98, 1.0))   # Pleine lune nette et halo argenté.
	var berge_nord := _creer_bande_horizon(                        # Rive boisée ondulée haut et bas : zéro ligne droite.
		188.0, 180.0, 234, 55, Color(0.08, 0.14, 0.24), Color(0.12, 0.20, 0.34)
	)
	berge_nord.z_index = -2
	add_child(berge_nord)

	var zone := _creer_zone_prairie_aube()                         # Base herbeuse pour la rive (y >= 224).
	zone.sol.z_index = -12
	var couche_eau := _ajouter_couche_sol(zone, "Lac", -9)         # Grand lac sur toute la moitié droite et le centre.
	var lac := {}
	for x in range(8, 22):                                         # Étendue du lac :
		for y in range(7, 14):
			lac[Vector2i(x, y)] = true
	for x in range(5, 8):                                          # Anse courbe à gauche :
		for y in range(8, 12):
			lac[Vector2i(x, y)] = true
	Terrain.nettoyer(lac)
	Terrain.peindre(couche_eau, lac, Terrain.EAU)
	Terrain.animer_eau(couche_eau)

	_ajouter_reflets_pleine_lune(Vector2(455, 258))                # Bandes argentées de la lune qui se reflètent sur l'eau.

	Decor.poser(zone, "nenuphars", Vector2i(10, 10))              # Nénuphars en fleurs sur le lac.
	Decor.poser(zone, "nenuphars", Vector2i(16, 11))              # Deuxième groupe de nénuphars (dégagé du reflet).
	Decor.poser(zone, "quenouilles", Vector2i(7, 9))               # Roseaux sur la berge ouest.
	Decor.poser(zone, "quenouilles", Vector2i(18, 8))              # Roseaux près de la rive nord-est.
	Decor.poser(zone, "rocher_gros", Vector2i(5, 12))              # Rocher au bord de l'eau.

	var cadre_g := Decor.poser(zone, "sapin", Vector2i(2, 12))     # Sapin sombre au premier plan gauche.
	cadre_g.modulate = Color(0.22, 0.26, 0.38)
	var cadre_d := Decor.poser(zone, "chene", Vector2i(20, 12))    # Chêne sombre au premier plan droit.
	cadre_d.modulate = Color(0.22, 0.26, 0.38)

	var nuit := CanvasModulate.new()                               # Nuit bleue-argentée apaisante.
	nuit.color = Color(0.24, 0.30, 0.52)
	add_child(nuit)

	_ajouter_particules_dorees(self, 28, Color(0.76, 1.0, 0.46), 0.92, true)   # Lucioles au-dessus du lac.


# ================================================================== G : PLACE DU MARCHÉ SOUS L'ORAGE (PERSONNE)

# Compose la place du marché de Valcreux déserte sous l'orage : pluie battante, éclairs, lanternes qui se balancent.
func _construire_marche_orage() -> void:
	var zone := _creer_zone_base(22, 13)                           # Sol de la place du village.
	var couche_terre := _ajouter_couche_sol(zone, "Terre", -10)
	var terre := {}
	_marquer_rect_coins(terre, 5, 4, 19, 10)
	_marquer_rect_coins(terre, 0, 6, 6, 8)
	_marquer_rect_coins(terre, 18, 6, 22, 8)
	_marquer_rect_coins(terre, 11, 9, 14, 13)
	Terrain.nettoyer(terre)
	Terrain.peindre(couche_terre, terre, Terrain.TERRE_SOMBRE)     # Terre détrempée par l'orage.

	_poser_maison(zone, 8, 5, 5, 2, {"mur": "jaune", "toit": "chaume", "pignon": true, "enseigne": "boulangerie", "fenetres": [0, 4]})
	_poser_maison(zone, 14, 4, 5, 2, {"mur": "pierre", "toit": "chaume_brun", "pignon": true, "fenetres": [1]})
	_poser_maison(zone, 18, 10, 4, 1, {"mur": "blanc", "toit": "chaume", "fenetres": [3]})

	_poser_etal(zone, IMG_ETAL_NS_BLEU, Rect2(0, 0, 64, 64), Vector2(9.6 * 32, 6.4 * 32))    # Étals déserts.
	_poser_etal(zone, IMG_ETAL_NS_ROUGE, Rect2(0, 0, 64, 64), Vector2(16.6 * 32, 6.2 * 32))
	Decor.poser(zone, "tonneau", Vector2i(7, 6))
	Decor.poser(zone, "caisse_legumes", Vector2i(8, 6))
	Decor.poser(zone, "banc", Vector2i(10, 9))

	_ajouter_lanterne_balancante(Vector2(12 * 32 + 16, 5 * 32 - 42), 0.0)   # Potence et lanterne qui se balance à gauche.
	_ajouter_lanterne_balancante(Vector2(16 * 32 + 16, 8 * 32 - 42), 1.8)   # Potence et lanterne qui se balance à droite.

	var cadre_g := Decor.poser(zone, "chene", Vector2i(2, 12))     # Arbre sombre au premier plan gauche.
	cadre_g.modulate = Color(0.28, 0.30, 0.40)
	var cadre_d := Decor.poser(zone, "chene", Vector2i(19, 11))    # Arbre sombre au premier plan droit.
	cadre_d.modulate = Color(0.28, 0.30, 0.40)

	var orage := CanvasModulate.new()                              # Teinte bleu-ardoise sombre d'orage.
	orage.color = Color(0.26, 0.32, 0.48)
	add_child(orage)

	_ajouter_pluie_pixel(155)                                      # Forte pluie oblique.
	for g in _gouttes:                                             # Rend la pluie bien nette sur le fond sombre :
		g["rect"].size = Vector2(1.5, 11)
		g["rect"].color = Color(0.80, 0.90, 1.0, 0.72)

	_eclair_rect = ColorRect.new()                                 # Voile d'éclair bref sur toute la scène.
	_eclair_rect.size = Vector2(640, 360)
	_eclair_rect.color = Color(0.84, 0.90, 1.0, 0.0)
	_eclair_rect.z_index = 25
	var mat_eclair := CanvasItemMaterial.new()
	mat_eclair.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_eclair_rect.material = mat_eclair
	add_child(_eclair_rect)


# ================================================================== H : CAMP ABANDONNÉ EN FORÊT

# Compose un camp abandonné la nuit : braises rougeoyantes, tente en toile, épée plantée, yeux brillants dans le noir.
func _construire_camp_abandonne() -> void:
	var zone := _creer_zone_base(22, 13)                           # Sous-bois dense et sombre.
	var couche_terre := _ajouter_couche_sol(zone, "Camp", -10)     # Clairière de terre battue au centre-droit.
	var clairiere := {}
	Terrain.chemin(clairiere, [Vector2(13.0, 7.2), Vector2(14.6, 7.8)], 2.8)
	Terrain.nettoyer(clairiere)
	Terrain.peindre(couche_terre, clairiere, Terrain.TERRE_SOMBRE)

	for pos_s in [Vector2i(2, 3), Vector2i(6, 3), Vector2i(10, 3), Vector2i(15, 3), Vector2i(19, 3), Vector2i(20, 7), Vector2i(1, 8)]:
		Decor.poser(zone, "sapin", pos_s)                          # Mur de sapins sombres tout autour.
	for pos_c in [Vector2i(4, 6), Vector2i(8, 5), Vector2i(18, 5), Vector2i(3, 12), Vector2i(19, 12)]:
		var arb := Decor.poser(zone, "chene", pos_c)               # Chênes sombres de premier et arrière-plan.
		arb.modulate = Color(0.32, 0.34, 0.42)

	Decor.poser(zone, "tas_de_rondins", Vector2i(11, 8))           # Rondins abandonnés.
	Decor.poser(zone, "souche", Vector2i(16, 8))                   # Souche près du foyer.

	_dessiner_tente_camp(zone, Vector2(14.8 * 32, 6.2 * 32))       # Tente en toile posée à droite des braises.
	_dessiner_braises_camp(zone, Vector2(13.0 * 32, 7.6 * 32))     # Cercle de pierres et braises rouges.
	_dessiner_epee_plantee(zone, Vector2(11.6 * 32, 7.0 * 32))     # Épée plantée en biais dans le sol.

	_ajouter_yeux_noir(Vector2(184, 132), 0.2)                     # Paire d'yeux dans l'ombre à gauche.
	_ajouter_yeux_noir(Vector2(578, 168), 1.9)                     # Paire d'yeux entre les sapins à droite.
	_ajouter_yeux_noir(Vector2(490, 92), 3.1)                      # Troisième paire d'yeux au fond.

	var nuit_foret := CanvasModulate.new()                         # Nuit épaisse du sous-bois.
	nuit_foret.color = Color(0.14, 0.16, 0.24)
	add_child(nuit_foret)

	_braises_lum = PointLight2D.new()                              # Lueur rouge-orange des braises sur la tente et l'épée.
	_braises_lum.position = Vector2(13.0 * 32, 7.4 * 32)
	_braises_lum.texture = _creer_halo_radial(170, Color(1, 1, 1, 1))
	_braises_lum.color = Color(1.0, 0.34, 0.12)
	_braises_lum.energy = 1.45
	add_child(_braises_lum)

	_braises_halo = Sprite2D.new()                                 # Halo additif rougeoyant au centre du foyer.
	_braises_halo.texture = _creer_halo_radial(64, Color(1.0, 0.36, 0.10, 0.55))
	_braises_halo.position = Vector2(13.0 * 32, 7.5 * 32)
	_braises_halo.z_index = 12
	var mat_b := CanvasItemMaterial.new()
	mat_b.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat_b.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_braises_halo.material = mat_b
	add_child(_braises_halo)

	_ajouter_particules_dorees(self, 12, Color(1.0, 0.45, 0.15), 0.85, true)   # Quelques étincelles rouges qui montent.


# ================================================================== I : LOUP SEUL SUR UN ROCHER DEVANT LA LUNE

# Compose un loup solitaire perché sur un rocher en silhouette devant une immense pleine lune.
func _construire_loup_lune() -> void:
	_dessiner_ciel_nuit_etoilee(215)                               # Ciel de nuit étoilé profond.
	_dessiner_lune(Vector2(442, 152), 54, Color(0.95, 0.96, 1.0))  # Grande pleine lune derrière le rocher et le loup.

	for i in range(2):                                             # Voiles de nuages fins glissant devant la lune :
		var nuage := Sprite2D.new()
		nuage.texture = _creer_halo_radial(58, Color(0.10, 0.14, 0.28, 0.45))
		nuage.scale = Vector2(2.6, 0.38)
		nuage.position = Vector2(442 + i * 90, 128 + i * 26)
		nuage.z_index = 2
		add_child(nuage)
		_nuages_lune.append({"sprite": nuage, "x0": 442.0, "vit": 14.0 + i * 6.0})

	var colline_loup := _creer_bande_horizon(                      # Chaîne de collines ondulée haut et bas : zéro ligne droite.
		198.0, 186.0, 234, 77, Color(0.08, 0.11, 0.18), Color(0.12, 0.16, 0.26)
	)
	colline_loup.z_index = -2
	add_child(colline_loup)
	var zone := _creer_zone_prairie_aube()                         # Sol nocturne bas (y >= 224).
	zone.sol.z_index = -12

	_dessiner_rocher_loup(Vector2(442, 276))                       # Promontoire rocheux pixel art sous le loup.

	var loup := Sprite2D.new()                                     # Loup solitaire perché au sommet du rocher, devant la lune.
	loup.texture = load(IMG_LOUP)
	loup.region_enabled = true
	loup.region_rect = Rect2(320, 288, 64, 32)                     # Silhouette de profil.
	loup.position = Vector2(442, 184)
	loup.scale = Vector2(1.45, 1.45)                               # Bien lisible en contre-jour sur la lune.
	loup.modulate = Color(0.24, 0.26, 0.36)
	loup.z_index = 5
	add_child(loup)

	var cadre_g := Decor.poser(zone, "sapin", Vector2i(2, 12))     # Sapin sombre au premier plan gauche.
	cadre_g.modulate = Color(0.18, 0.20, 0.30)
	var cadre_d := Decor.poser(zone, "sapin", Vector2i(20, 12))    # Sapin sombre au premier plan droit.
	cadre_d.modulate = Color(0.18, 0.20, 0.30)

	_ajouter_nappe_brume(self, Vector2(430, 286), Vector2(5.2, 0.55), Color(0.65, 0.74, 0.94, 1.0), 0.32, 0.6)   # Brume froide au pied.

	var nuit := CanvasModulate.new()                               # Nuit bleue-indigo glaciale.
	nuit.color = Color(0.18, 0.22, 0.40)
	add_child(nuit)


# ================================================================== OUTILS DES 6 PAYSAGES

# Dessine un ciel chaud de soleil couchant (E) avec disque solaire bas à l'horizon.
func _dessiner_ciel_couchant() -> void:
	var ciel := TextureRect.new()
	ciel.size = Vector2(640, 210)
	ciel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ciel.stretch_mode = TextureRect.STRETCH_SCALE
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.38, 0.74, 1.0])
	grad.colors = PackedColorArray([
		Color(0.24, 0.14, 0.28), Color(0.62, 0.24, 0.24),
		Color(0.92, 0.48, 0.20), Color(1.0, 0.78, 0.36),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	ciel.texture = tex
	add_child(ciel)

	var soleil := Sprite2D.new()                                   # Disque solaire couchant à l'horizon droit.
	soleil.texture = _creer_halo_radial(36, Color(1.0, 0.92, 0.65, 0.92))
	soleil.position = Vector2(490, 174)
	add_child(soleil)


# Pose un champ de blé dont chaque tuile ondoie en vague sous le vent (E).
func _poser_ble_ondulant(zone: Zone, origine: Vector2i, larg: int, haut: int) -> void:
	var tex: Texture2D = load(IMG_BLE)
	for dx in range(larg):
		for dy in range(haut):
			var sp := Sprite2D.new()
			sp.texture = tex
			sp.region_enabled = true
			var col_src: int = 0 if dx == 0 else (2 if dx == larg - 1 else 1)
			var row_src: int = 2 if dy == 0 else (4 if dy == haut - 1 else 3)
			sp.region_rect = Rect2(col_src * 32, row_src * 32, 32, 32)
			sp.position = Vector2(origine + Vector2i(dx, dy)) * 32.0 + Vector2(16, 16)
			zone.add_child(sp)
			_bles_vagues.append({"sprite": sp, "x": sp.position.x})


# Dessine une pleine lune pixelisée avec son halo doux (F et I).
func _dessiner_lune(pos: Vector2, rayon: int, couleur: Color) -> void:
	var halo := Sprite2D.new()
	halo.texture = _creer_halo_radial(rayon * 3, Color(couleur.r, couleur.g, couleur.b, 0.35))
	halo.position = pos
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	halo.material = mat
	add_child(halo)

	var d := rayon * 2
	var img := Image.create(d, d, false, Image.FORMAT_RGBA8)
	for x in range(d):
		for y in range(d):
			var dist := Vector2(x - rayon + 0.5, y - rayon + 0.5).length()
			if dist <= rayon:
				img.set_pixel(x, y, couleur)
	var disque := Sprite2D.new()
	disque.texture = ImageTexture.create_from_image(img)
	disque.position = pos
	disque.material = mat
	add_child(disque)


# Ajoute des bandes argentées de reflet lunaire sur la surface du lac (F).
func _ajouter_reflets_pleine_lune(centre: Vector2) -> void:
	for i in range(7):
		var r := ColorRect.new()
		var larg: float = maxf(8.0, 34.0 - i * 4.0)
		r.size = Vector2(larg, 2)
		r.position = Vector2(centre.x - larg * 0.5, centre.y + i * 7)
		r.color = Color(0.88, 0.94, 1.0, 0.65)
		r.z_index = -4
		var mat := CanvasItemMaterial.new()
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		r.material = mat
		add_child(r)
		_reflets_lune.append({"rect": r, "x0": r.position.x, "phase": i * 0.9, "amp": 3.5, "alpha": 0.65 - i * 0.06})


# Ajoute une potence sombre et une lanterne chaude suspendue qui se balance sous l'orage (G).
func _ajouter_lanterne_balancante(pivot: Vector2, phase: float) -> void:
	var mat := ColorRect.new()                                     # Poteau vertical sombre de la potence.
	mat.position = pivot + Vector2(-10, -4)
	mat.size = Vector2(3, 50)
	mat.color = Color(0.14, 0.12, 0.16)
	mat.z_index = 13
	add_child(mat)
	var bras := ColorRect.new()                                    # Bras horizontal qui porte la lanterne.
	bras.position = pivot + Vector2(-10, -4)
	bras.size = Vector2(12, 3)
	bras.color = Color(0.14, 0.12, 0.16)
	bras.z_index = 13
	add_child(bras)

	var n := Node2D.new()                                          # Pivot mobile de la lanterne.
	n.position = pivot
	n.z_index = 14
	add_child(n)
	var sp := Sprite2D.new()                                       # Lanterne allumée.
	sp.texture = load(IMG_VILLE)
	sp.region_enabled = true
	sp.region_rect = Rect2(711, 384, 18, 28)
	sp.position = Vector2(0, 10)
	sp.scale = Vector2(0.75, 0.75)
	var mat_lum := CanvasItemMaterial.new()
	mat_lum.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	sp.material = mat_lum
	n.add_child(sp)

	var lum := PointLight2D.new()                                  # Lumière chaude projetée sur la place mouillée.
	lum.position = Vector2(0, 12)
	lum.texture = _creer_halo_radial(130, Color(1, 1, 1, 1))
	lum.color = Color(1.0, 0.68, 0.28)
	lum.energy = 1.65
	n.add_child(lum)
	_lanternes_orage.append({"noeud": n, "phase": phase})


# Dessine une tente de camp en pixel art (toile, plis, piquets) (H).
func _dessiner_tente_camp(zone: Zone, pos: Vector2) -> void:
	var img := Image.create(60, 44, false, Image.FORMAT_RGBA8)     # Canevas pixel art de la tente.
	var c_ombre := Color(0.06, 0.06, 0.10, 0.55)
	var c_toile := Color(0.58, 0.45, 0.30)
	var c_clair := Color(0.68, 0.54, 0.38)
	var c_sombre := Color(0.38, 0.28, 0.20)
	var c_entree := Color(0.08, 0.07, 0.10)
	var c_bois := Color(0.30, 0.20, 0.12)
	for x in range(4, 56):                                         # Ombre au sol.
		for y in range(38, 43):
			img.set_pixel(x, y, c_ombre)
	for y in range(6, 39):                                         # Corps triangulaire pixelisé :
		var demi := int(round((y - 6) * 24.0 / 32.0))
		for x in range(30 - demi, 31 + demi):
			var col := c_clair if x < 30 else c_toile
			if x == 30 - demi or x == 30 + demi or y == 38:
				col = c_sombre
			img.set_pixel(x, y, col)
	for y in range(18, 39):                                        # Ouverture sombre de la tente :
		var demi_e := int(round((y - 18) * 8.0 / 20.0))
		for x in range(30 - demi_e, 31 + demi_e):
			img.set_pixel(x, y, c_entree)
	for y in range(2, 7):                                          # Faitière et piquets en bois :
		img.set_pixel(30, y, c_bois)
	img.set_pixel(5, 39, c_bois)
	img.set_pixel(55, 39, c_bois)

	var sp := Sprite2D.new()
	sp.texture = ImageTexture.create_from_image(img)
	sp.position = pos + Vector2(0, -18)
	zone.add_child(sp)


# Dessine un cercle de pierres avec des braises rougeoyantes au centre (H).
func _dessiner_braises_camp(zone: Zone, pos: Vector2) -> void:
	var cendres := Polygon2D.new()
	cendres.polygon = PackedVector2Array([
		Vector2(-14, 0), Vector2(-8, -7), Vector2(8, -7), Vector2(14, 0), Vector2(8, 7), Vector2(-8, 7),
	])
	cendres.position = pos
	cendres.color = Color(0.14, 0.10, 0.10)
	zone.add_child(cendres)

	var braises := Polygon2D.new()
	braises.polygon = PackedVector2Array([
		Vector2(-7, 0), Vector2(-3, -4), Vector2(5, -3), Vector2(8, 1), Vector2(2, 4), Vector2(-5, 3),
	])
	braises.position = pos
	braises.color = Color(1.0, 0.34, 0.10)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	braises.material = mat
	zone.add_child(braises)


# Pose une épée plantée verticalement en biais dans un petit monticule de terre (H).
func _dessiner_epee_plantee(zone: Zone, pos: Vector2) -> void:
	var sp := Sprite2D.new()                                       # Épée inclinée, garde en haut et pointe en bas dans le sol.
	sp.texture = load(IMG_EPEE)
	sp.position = pos + Vector2(0, -14)
	sp.rotation_degrees = 212.0
	sp.scale = Vector2(0.85, 0.85)
	zone.add_child(sp)

	var tertre := Polygon2D.new()                                  # Petit tas de terre devant la pointe pour l'ancrer au sol.
	tertre.polygon = PackedVector2Array([Vector2(-9, 2), Vector2(-4, -3), Vector2(5, -3), Vector2(10, 2)])
	tertre.position = pos + Vector2(-2, -1)
	tertre.color = Color(0.18, 0.13, 0.10)
	zone.add_child(tertre)


# Génère une bande d'horizon en pixels ondulée en haut ET en bas pour masquer toute ligne droite (D, E, F, I).
func _creer_bande_horizon(y_haut_g: float, y_haut_d: float, y_bas_moy: int, graine: int, col_corps: Color, col_crete: Color) -> Sprite2D:
	var larg: int = 640                                            # Largeur de l'écran logique.
	var haut: int = y_bas_moy + 16                                 # Marge pour l'ondulation inférieure.
	var img := Image.create(larg, haut, false, Image.FORMAT_RGBA8) # Image pixel-art de la bande.
	for x in range(larg):                                          # Parcourt chaque colonne de pixels :
		var frac: float = float(x) / float(larg - 1)               #   progression 0..1.
		var base_y: float = lerpf(y_haut_g, y_haut_d, frac)        #   pente de la crête.
		var onde_h: float = sin(frac * TAU * 1.5 + float(graine)) * 8.0 + cos(frac * TAU * 3.7 + float(graine) * 0.5) * 4.0 + sin(float(x) * 0.08 + float(graine)) * 1.5
		var onde_b: float = sin(frac * TAU * 2.8 + float(graine) * 1.7) * 5.0 + cos(float(x) * 0.09 + float(graine)) * 2.0
		var y_haut: int = clampi(int(round(base_y + onde_h)), 0, haut - 2)
		var y_bas: int = clampi(int(round(float(y_bas_moy) + onde_b)), y_haut + 2, haut - 1)
		for y in range(y_haut, y_bas):                             #   remplit entre les deux courbes :
			var c: Color = col_crete if y < y_haut + 3 else col_corps
			img.set_pixel(x, y, c)
	var sp := Sprite2D.new()                                       # Sprite de la bande d'horizon.
	sp.centered = false
	sp.texture = ImageTexture.create_from_image(img)
	return sp


# Dessine un promontoire rocheux pixelisé en silhouette sous le loup (I).
func _dessiner_rocher_loup(pos: Vector2) -> void:
	var img := Image.create(240, 170, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9012
	var c_base := Color(0.10, 0.12, 0.20)
	var c_arete := Color(0.16, 0.19, 0.30)
	var c_ombre := Color(0.06, 0.08, 0.14)
	for y in range(170):                                           # Empile des strates rocheuses irrégulières :
		var demi := int(34 + y * 0.52 + sin(y * 0.16) * 5.0)
		var decal := int(sin(y * 0.09) * 4.0)
		for x in range(maxi(0, 120 - demi + decal), mini(240, 120 + demi + decal)):
			var col := c_base
			if x < 120 - demi + decal + 6 or y < 6:
				col = c_arete
			elif x > 120 + demi + decal - 18:
				col = c_ombre
			elif rng.randf() < 0.08:
				col = c_arete
			img.set_pixel(x, y, col)
	var sp := Sprite2D.new()
	sp.texture = ImageTexture.create_from_image(img)
	sp.position = pos
	sp.z_index = 4
	add_child(sp)


# Ajoute une paire d'yeux brillants dans l'obscurité des arbres (H).
func _ajouter_yeux_noir(pos: Vector2, phase: float) -> void:
	var g := Node2D.new()
	g.position = pos
	g.z_index = 18
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for dx in [-3, 3]:
		var oeil := ColorRect.new()
		oeil.position = Vector2(dx, 0)
		oeil.size = Vector2(2, 2)
		oeil.color = Color(1.0, 0.78, 0.24)
		oeil.material = mat
		g.add_child(oeil)
	add_child(g)
	_yeux_noir.append({"noeud": g, "phase": phase})
