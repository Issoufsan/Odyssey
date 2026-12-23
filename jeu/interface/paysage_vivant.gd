# paysage_vivant.gd : construit et anime le décor vivant plein écran du menu de départ.
# Réutilise les blocs communs du jeu : Zone, Terrain, Decor, Maison, Pont, Lumiere, Meteo, Horloge, Apparence.

class_name PaysageVivant   # Utilisable partout sous le nom « PaysageVivant ».
extends Node2D             # Scène 2D affichée dans un SubViewport plein écran.

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Planche des tuiles extérieures (herbe, terre, eau).
const PaysagesMenu := preload("res://jeu/interface/paysages_menu.gd")   # Tableau et choix des écrans du menu.
const IMG_FONTAINE := "res://assets/graphismes/lpc/ville/fontaine_sharm/WaterFountain.png"   # Fontaine animée du village.
const IMG_ETAL_NS_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-blue.png"   # Étal bleu.
const IMG_ETAL_NS_ROUGE := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-red.png"   # Étal rouge.
const IMG_ETAL_EW_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ew-blue.png"   # Étal latéral bleu.
const IMG_FEU := "res://assets/graphismes/lpc/interieurs/cheminee/fireplace_0.png"   # Flammes du feu de camp.
const IMG_HERBES := "res://assets/graphismes/lpc/nature/fleurs_plantes_champignons/herbes_hautes_odyssey.png"   # Hautes herbes.
const IMG_OISEAU := "res://assets/graphismes/lpc/animaux/oiseaux_bluecarrot/moineau.png"   # Planche des oiseaux.
const IMG_TERRAIN := "res://assets/graphismes/lpc/decors/Atlas/terrain_atlas.png"   # Atlas des ruines et décors.
const IMG_BLE := "res://assets/graphismes/lpc/divers/ferme_magie_interface/submission_daneeklu/submission_daneeklu/tilesets/wheat.png"   # Blé mûr.

var config := {}                           # Configuration choisie par PaysagesMenu (décor, heure, météo, variante...).
var zone: Zone = null                      # Carte supportant les tuiles, décors, météo et lumières.
var noeuds_equipe: Array[Node2D] = []      # Personnages posés selon la variante (héros et compagnons).
var meteo_noeud: Meteo = null              # Nœud Meteo réutilisé pour pluie, brume, orage, vent et teinte.

var _temps := 0.0                          # Horloge locale d'animation.
var _modulate: CanvasModulate = null       # Teinte lumineuse du décor (heure + météo).
var _couleur_base := Color.WHITE           # Teinte de base avant application de la météo.
var _sprites_animes: Array = []            # Sprites à cadres multiples (fontaine, flammes, oiseaux).
var _fumees: Array = []                    # Volutes de fumée et braises montantes.
var _oiseaux: Array = []                   # Oiseaux qui traversent la scène.
var _lucioles: Array = []                  # Lucioles, reflets sur l'eau et pollens dorés.
var _marcheurs: Array = []                 # Villageois qui se promènent sur la place.
var _herbes_vent: Array = []               # Touffes d'herbes hautes qui ondulent au vent.
var _brumes: Array = []                    # Nappes de brume basse (crypte).
var _feuilles: Array = []                  # Feuilles qui tombent doucement (maison d'Aldren).
var _halo_feu: Sprite2D = null             # Halo additif chaleureux du feu de camp.
var _lumiere_feu: Lumiere = null           # Lumière commune scintillante du feu de camp.
var _lumiere_crypte: Lumiere = null        # Lumière verte pulsante de la crypte.
var _halo_crypte: Sprite2D = null          # Halo vert additif au seuil de la crypte.
var _calque_etoiles: Node2D = null         # Étoiles scintillantes du ciel nocturne.
var _halos_cache: Dictionary = {}          # Cache des textures radiales douces par clé (rayon + couleur).


# Sous-classe locale de Meteo qui applique l'heure et la météo de la sauvegarde sans polluer les globals ni le son.
class MeteoPaysage extends Meteo:
	var meteo_menu := "clair"              # Temps météo propre à ce paysage.
	var heure_menu := 8.0                  # Heure propre à ce paysage.

	# Initialise Meteo avec le temps et l'heure voulus puis rétablit aussitôt l'état global du jeu.
	func _ready() -> void:
		var sauve_forcee := Meteo.forcee   # Retient la météo forcée globale.
		var sauve_heure := Horloge.heure   # Retient l'heure globale.
		Meteo.forcee = meteo_menu          # Applique temporairement la météo du paysage.
		Horloge.heure = heure_menu         # Applique temporairement l'heure du paysage.
		super._ready()                     # Laisse Meteo initialiser gouttes, brume, éclair et vent.
		Meteo.forcee = sauve_forcee        # Rétablit la météo globale.
		Horloge.heure = sauve_heure        # Rétablit l'heure globale.

	# Met à jour la pluie, la brume, les feuilles, le vent et les éclairs pour ce paysage.
	func _process(delta: float) -> void:
		var sauve_forcee := Meteo.forcee   # Retient la météo forcée globale.
		var sauve_heure := Horloge.heure   # Retient l'heure globale.
		Meteo.forcee = meteo_menu          # Applique temporairement la météo du paysage.
		Horloge.heure = heure_menu         # Applique temporairement l'heure du paysage.
		super._process(delta)              # Joue toute l'animation commune de Meteo.
		Meteo.forcee = sauve_forcee        # Rétablit la météo globale.
		Horloge.heure = sauve_heure        # Rétablit l'heure globale.

	# Coupe les sons météo sur le menu de départ pour laisser la musique du menu seule.
	func _sons() -> Object:
		return null                        # Pas d'ambiance pluie ni tonnerre sur le menu principal.


# Prépare le paysage avant son ajout à la scène.
func preparer(nouvelle_config: Dictionary) -> void:
	config = nouvelle_config               # Mémorise la configuration choisie par PaysagesMenu.


# Construit le décor vivant, la lumière et la météo au démarrage.
func _ready() -> void:
	if config.is_empty():                  # Sécurité si la scène est ouverte seule :
		config = PaysagesMenu.choisir_premier_lancement()   #   repli propre sans erreur.
	var decor := str(config.get("decor", "village"))        # Nom du décor à bâtir.
	match decor:                           # Aiguille vers la composition correspondante :
		"maison_aldren":
			_construire_maison_aldren()    #   Premier lancement B : maison d'Aldren la nuit.
		"crypte_endormie":
			_construire_crypte_endormie()  #   Premier lancement C : crypte endormie.
		"champs":
			_construire_champs()           #   Champs et moulin.
		"foret":
			_construire_foret()            #   Lisière de la forêt.
		"camp_nuit":
			_construire_camp_nuit()        #   Camp au bord de la rivière la nuit.
		_:
			_construire_village()          #   Valcreux (et repli universel).
	_installer_lumiere_et_meteo()          # Branche Horloge, Lumiere et Meteo sur ce décor.


# Anime à chaque image les sprites, fumées, oiseaux, lucioles, marcheurs, herbes, feuilles et lueurs.
func _process(delta: float) -> void:
	_temps += delta                                         # Avance l'horloge locale.
	for anim in _sprites_animes:                            # Met à jour chaque sprite animé :
		var t_cadre: float = anim["cadence"]
		var idx: int = int(floor(_temps / t_cadre)) % anim["cadres"].size()
		var sp: Sprite2D = anim["sprite"]
		if anim.has("region"):
			sp.region_rect = anim["cadres"][idx]
		else:
			sp.frame_coords.x = anim["cadres"][idx]
	for p in _fumees:                                       # Fait monter fumées et braises :
		var sp: Sprite2D = p["sprite"]
		var cycle: float = fmod(_temps * p["vitesse"] + p["phase"], 1.0)
		sp.position.y = p["depart"].y - cycle * p["hauteur"]
		sp.position.x = p["depart"].x + sin(cycle * TAU + p["phase"] * 6.0) * p["derive"] + cycle * p["vent"]
		sp.modulate.a = sin(cycle * PI) * p["alpha_max"]
		var ech: float = lerpf(p["ech_min"], p["ech_max"], cycle)
		sp.scale = Vector2(ech, ech)
	for ois in _oiseaux:                                    # Fait voler les oiseaux :
		var n: Node2D = ois["noeud"]
		var larg: float = 700.0
		var x: float = fmod(ois["x0"] + _temps * ois["vitesse"], larg) - 30.0
		n.position = Vector2(x, ois["y0"] + sin(_temps * 2.4 + ois["phase"]) * 6.0)
	for luc in _lucioles:                                   # Anime lucioles, reflets et pollens :
		var sp: Sprite2D = luc["sprite"]
		sp.position = luc["base"] + Vector2(sin(_temps * luc["vx"] + luc["p"]) * luc["ax"], cos(_temps * luc["vy"] + luc["p"]) * luc["ay"])
		sp.modulate.a = luc["a_base"] * (0.45 + 0.55 * sin(_temps * luc["va"] + luc["p"]))
	for m in _marcheurs:                                    # Anime les villageois qui marchent :
		var n: Node2D = m["noeud"]
		var t_parcours: float = fmod(_temps * m["vitesse"] + m["phase"], 2.0)
		var aller: bool = t_parcours < 1.0
		var frac: float = t_parcours if aller else 2.0 - t_parcours
		n.position = m["a"].lerp(m["b"], frac)
		var rangee: int = m["rangee_aller"] if aller else m["rangee_retour"]
		var col: int = 1 + (int(floor(_temps * 6.0)) % 8)
		for calque in m["calques"]:
			calque.frame_coords = Vector2i(col, rangee)
	for h in _herbes_vent:                                  # Fait onduler les hautes herbes :
		var sp: Sprite2D = h["sprite"]
		var onde: float = sin(_temps * 2.5 - h["x"] * 0.025 + h["phase"])
		sp.skew = onde * h["amp"]
	for b in _brumes:                                       # Fait dériver les nappes de brume :
		var sp: Sprite2D = b["sprite"]
		sp.position.x = b["x0"] + sin(_temps * b["vit"] + b["phase"]) * b["amp"]
		sp.modulate.a = b["alpha"] * (0.85 + 0.15 * sin(_temps * 0.7 + b["phase"]))
	for f in _feuilles:                                     # Fait tomber doucement les feuilles :
		var sp: Sprite2D = f["sprite"]
		var cycle: float = fmod(_temps * f["vit"] + f["phase"], 1.0)
		sp.position.y = lerpf(f["y0"], f["y1"], cycle)
		sp.position.x = f["x0"] + sin(cycle * TAU * 1.5 + f["phase"] * 4.0) * f["derive"]
		sp.modulate.a = sin(cycle * PI) * 0.85
	if _halo_feu != null:                                   # Halo additif du feu qui respire :
		var puls: float = 0.92 + 0.08 * sin(_temps * 7.5) + 0.04 * cos(_temps * 13.0)
		_halo_feu.scale = Vector2(puls, puls)
	if _lumiere_crypte != null:                             # Lueur verte battante de la crypte :
		var bat: float = 0.65 + 0.35 * sin(_temps * 2.1)
		_lumiere_crypte.puissance = 1.4 + bat * 1.4
	if _halo_crypte != null:                                # Halo vert visible devant la crypte :
		var p: float = 0.82 + 0.24 * sin(_temps * 2.1)
		_halo_crypte.scale = Vector2(p, p * 1.15)
		_halo_crypte.modulate.a = 0.55 + 0.35 * sin(_temps * 2.1)
	if _calque_etoiles != null:                             # Scintillement des étoiles :
		for e in _calque_etoiles.get_children():
			var p: float = float(e.get_meta("phase", 0.0))
			e.modulate.a = 0.45 + 0.45 * sin(_temps * 1.8 + p)
	if _modulate != null and meteo_noeud != null:           # Met à jour la teinte (éclair / météo) :
		_modulate.color = meteo_noeud.teinter(_couleur_base)


# ================================================================== LUMIÈRE & MÉTÉO COMMUNES

# Applique la teinte d'horloge ou fixe, allume les lumières nocturnes et branche MeteoPaysage sur la zone.
func _installer_lumiere_et_meteo() -> void:
	var paysage: Dictionary = config.get("paysage", {})
	var regle_lum: Dictionary = paysage.get("lumiere", {"type": "horloge"})
	var heure := float(config.get("heure", 8.0))
	var jour := int(config.get("jour", 1))
	var est_nuit := bool(config.get("est_nuit", false))
	var meteo_nom := str(config.get("meteo", "clair"))
	if not (meteo_nom in Meteo.TEMPS):                    # Sécurité sur la météo :
		meteo_nom = "clair"
	if str(regle_lum.get("type", "horloge")) == "fixe":     # Teinte fixe (maison d'Aldren, crypte, camp la nuit) :
		_couleur_base = regle_lum.get("couleur", Color(0.20, 0.26, 0.48))
		est_nuit = bool(regle_lum.get("nuit", true))
	else:                                                   # Teinte dynamique suivant Horloge (matin doré, jour, soir, nuit) :
		_couleur_base = Horloge.couleur(heure, jour)
		if heure >= 5.5 and heure <= 9.5:                   # Accentue légèrement la chaleur dorée du matin comme la maquette A :
			_couleur_base = _couleur_base.lerp(Color(1.0, 0.88, 0.74), 0.55)
	_modulate = CanvasModulate.new()                        # Applique la teinte générale du monde.
	_modulate.color = _couleur_base
	add_child(_modulate)
	if zone != null:                                        # Branche MeteoPaysage sur la zone :
		var mp := MeteoPaysage.new()
		mp.meteo_menu = meteo_nom
		mp.heure_menu = heure
		zone.add_child(mp)
		meteo_noeud = mp
		_modulate.color = meteo_noeud.teinter(_couleur_base)
		var b := zone.get_node_or_null("Bestioles")         # Cache les papillons si la nuit/pluie règne :
		if b != null and (est_nuit or meteo_nom in ["pluie", "orage"]):
			b.queue_free()
	_allumer_noeuds_recursif(self, est_nuit)                # Allume ou éteint fenêtres, lampadaires et lumières immédiatement.


# Parcourt la scène et règle tout ce qui appartient à « eclairage_nuit » (Maison, Decor, Lumiere).
func _allumer_noeuds_recursif(racine: Node, est_nuit: bool) -> void:
	for enfant in racine.get_children():                    # Visite chaque enfant :
		if enfant.has_method("allumer"):                    #   Maison, Decor ou Lumiere :
			enfant.allumer(est_nuit)
		if enfant is Lumiere:                               #   Supprime le délai de fondu d'allumage au lancement :
			var lum := enfant as Lumiere
			lum._niveau = 1.0 if lum.est_allumee() else 0.0
			lum._appliquer()
		_allumer_noeuds_recursif(enfant, est_nuit)          #   Continue dans les sous-nœuds.


# ================================================================== DÉCOR 1 : VALCREUX (VILLAGE)

# Construit la place de Valcreux avec boulangerie, maisons, fontaine, étals, villageois, oiseaux et équipe éventuelle.
func _construire_village() -> void:
	zone = _creer_zone_base(22, 13)                         # Carte 22 x 13 cases.
	var couche_terre := _ajouter_couche_sol(zone, "Terre", -10)
	var terre := {}                                         # Grande place centrale en terre battue :
	_marquer_rect_coins(terre, 5, 4, 19, 10)
	_marquer_rect_coins(terre, 0, 6, 6, 8)
	_marquer_rect_coins(terre, 18, 6, 22, 8)
	_marquer_rect_coins(terre, 11, 9, 14, 13)
	Terrain.nettoyer(terre)
	Terrain.peindre(couche_terre, terre, Terrain.TERRE)

	var m1 := _poser_maison(zone, 8, 5, 5, 2, {"mur": "jaune", "toit": "chaume", "pignon": true, "enseigne": "boulangerie", "fenetres": [0, 4]})
	var m2 := _poser_maison(zone, 14, 4, 5, 2, {"mur": "pierre", "toit": "chaume_brun", "pignon": true, "fenetres": [1]})
	var m3 := _poser_maison(zone, 18, 10, 4, 1, {"mur": "blanc", "toit": "chaume", "fenetres": [3]})

	var est_matin := float(config.get("heure", 8.0)) >= 5.5 and float(config.get("heure", 8.0)) <= 10.5 and str(config.get("meteo", "clair")) == "clair"
	if est_matin:                                           # Longues ombres dorées le matin par temps clair :
		_ajouter_ombre_matin(zone, m1.position + Vector2(68, 2), Vector2(145, 36))
		_ajouter_ombre_matin(zone, m2.position + Vector2(68, 2), Vector2(145, 36))
		_ajouter_ombre_matin(zone, m3.position + Vector2(54, 2), Vector2(115, 30))

	_ajouter_fumee_cheminee(m1.position + Vector2(3.6 * 32, -124))   # Fumée au-dessus de la boulangerie.
	_ajouter_fumee_cheminee(m3.position + Vector2(1.4 * 32, -132))   # Fumée au-dessus de la maison claire.

	var fontaine := Sprite2D.new()                          # Fontaine animée au centre de la place.
	fontaine.texture = load(IMG_FONTAINE)
	fontaine.region_enabled = true
	fontaine.region_rect = Rect2(0, 0, 64, 96)
	fontaine.position = Vector2(13.2 * 32, 6.8 * 32)
	zone.add_child(fontaine)
	_sprites_animes.append({"sprite": fontaine, "region": true, "cadence": 0.35, "cadres": [Rect2(0, 0, 64, 96), Rect2(64, 0, 64, 96)]})

	_poser_etal(zone, IMG_ETAL_NS_BLEU, Rect2(0, 0, 64, 64), Vector2(9.6 * 32, 6.4 * 32))
	_poser_etal(zone, IMG_ETAL_NS_ROUGE, Rect2(0, 0, 64, 64), Vector2(16.6 * 32, 6.2 * 32))
	_poser_etal(zone, IMG_ETAL_EW_BLEU, Rect2(0, 0, 64, 96), Vector2(16.2 * 32, 9.0 * 32))

	Decor.poser(zone, "chene", Vector2i(7, 4))              # Chênes et pommier qui encadrent la place.
	Decor.poser(zone, "pommier", Vector2i(19, 4))
	Decor.poser(zone, "chene", Vector2i(19, 11))
	Decor.poser(zone, "lampadaire", Vector2i(12, 5))        # Lampadaire réel (s'allume automatiquement la nuit).
	Decor.poser(zone, "tonneau", Vector2i(7, 6))
	Decor.poser(zone, "caisse_legumes", Vector2i(8, 6))
	Decor.poser(zone, "banc", Vector2i(10, 9))
	Decor.poser(zone, "fleurs_jaunes", Vector2i(7, 7))
	Decor.poser(zone, "fleurs_rouges", Vector2i(18, 6))

	_ajouter_marcheur(zone, "roland", Vector2(7.6 * 32, 8.0 * 32), Vector2(13.2 * 32, 8.0 * 32), 0.16, 3, 1)
	_ajouter_marcheur(zone, "lena", Vector2(14.6 * 32, 10.6 * 32), Vector2(14.6 * 32, 6.2 * 32), 0.14, 0, 2)
	_ajouter_perso_lpc(zone, "res://assets/graphismes/lpc/personnages/pnj/mira/standard/walk", Vector2(16.6 * 32, 5.4 * 32), 2, 0)

	_poser_equipe_sur_scene(zone, Vector2(11.4 * 32, 8.5 * 32), Vector2i.DOWN, [Vector2(-26, 2), Vector2(26, 2)])   # Héros / équipe si demandé.

	if not bool(config.get("est_nuit", false)):             # Oiseaux et poussières dorées le jour :
		_ajouter_oiseau(self, Vector2(220, 44), 52.0, 0.0, 0.8)
		_ajouter_oiseau(self, Vector2(360, 30), 46.0, 1.8, 0.75)
		_ajouter_particules_dorees(self, 20, Color(1.0, 0.90, 0.55), 0.55, false)
	else:                                                   # Lucioles la nuit :
		_ajouter_particules_dorees(self, 18, Color(0.78, 1.0, 0.42), 0.85, true)
	if est_matin:                                           # Rayons obliques chauds du matin :
		_ajouter_rayons_matin()


# ================================================================== DÉCOR 2 : CHAMPS ET MOULIN

# Construit les champs de blé doré, le chemin, la ferme, les herbes au vent et l'équipe éventuelle.
func _construire_champs() -> void:
	zone = _creer_zone_base(22, 13)                         # Prairie champêtre.
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)
	var chemin := {}
	Terrain.chemin(chemin, [Vector2(0, 8), Vector2(22, 7)], 1.3)
	Terrain.nettoyer(chemin)
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)

	_poser_bloc_ble(zone, Vector2i(9, 3), 5, 3)             # Blocs continus de blé mûr.
	_poser_bloc_ble(zone, Vector2i(15, 3), 5, 3)
	_poser_bloc_ble(zone, Vector2i(10, 9), 5, 3)

	Decor.poser_ligne(zone, "cloture_h", Vector2i(9, 6), Vector2i(13, 6))
	Decor.poser(zone, "botte_de_foin", Vector2i(15, 9))
	Decor.poser(zone, "botte_ronde", Vector2i(17, 8))
	Decor.poser(zone, "poulailler", Vector2i(18, 9))
	Decor.poser(zone, "pommier", Vector2i(7, 4))
	Decor.poser(zone, "chene", Vector2i(20, 4))
	Decor.poser(zone, "fleurs_jaunes", Vector2i(8, 9))
	Decor.poser(zone, "fleurs_rouges", Vector2i(16, 6))

	for pos_h in [Vector2(210, 140), Vector2(256, 300), Vector2(465, 290), Vector2(560, 140)]:
		_ajouter_touffe_herbe(zone, pos_h, true, 0.18)      # Herbes hautes qui ondulent dans le vent.

	_poser_equipe_sur_scene(zone, Vector2(12.2 * 32, 7.6 * 32), Vector2i.RIGHT, [Vector2(-26, -6), Vector2(-24, 14)])

	if not bool(config.get("est_nuit", false)):             # Oiseau et pollens dorés :
		_ajouter_oiseau(self, Vector2(180, 42), 44.0, 0.5, 0.75)
		_ajouter_particules_dorees(self, 16, Color(1.0, 0.92, 0.55), 0.55, false)
	else:                                                   # Lucioles la nuit :
		_ajouter_particules_dorees(self, 16, Color(0.78, 1.0, 0.42), 0.85, true)


# ================================================================== DÉCOR 3 : LISIÈRE DE FORÊT

# Construit le sentier qui s'enfonce dans la lisière boisée, les rochers, le panneau et l'équipe éventuelle.
func _construire_foret() -> void:
	zone = _creer_zone_base(22, 13)                         # Sol forestier.
	var couche_terre := _ajouter_couche_sol(zone, "Sentier", -10)
	var chemin := {}
	Terrain.chemin(chemin, [Vector2(9, 13), Vector2(13, 6), Vector2(16, 0)], 1.5)
	Terrain.nettoyer(chemin)
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE_SOMBRE)

	for pos_s in [Vector2i(8, 3), Vector2i(11, 3), Vector2i(14, 3), Vector2i(18, 3), Vector2i(19, 6), Vector2i(20, 9), Vector2i(7, 6)]:
		Decor.poser(zone, "sapin", pos_s)                   # Mur de sapins denses.
	for pos_c in [Vector2i(9, 5), Vector2i(16, 5), Vector2i(17, 11), Vector2i(6, 10)]:
		Decor.poser(zone, "chene", pos_c)                   # Chênes de lisière.
	Decor.poser(zone, "buisson_feuillu", Vector2i(9, 8))
	Decor.poser(zone, "rocher_gros", Vector2i(15, 9))
	Decor.poser(zone, "panneau", Vector2i(11, 10))
	for pos_h in [Vector2(290, 250), Vector2(440, 210), Vector2(520, 310)]:
		_ajouter_touffe_herbe(zone, pos_h, true, 0.16)      # Touffes qui bougent au vent.

	_poser_equipe_sur_scene(zone, Vector2(12.2 * 32, 9.2 * 32), Vector2i.UP, [Vector2(-26, 10), Vector2(26, 10)])
	_ajouter_oiseau(self, Vector2(260, 56), 38.0, 1.1, 0.65)


# ================================================================== DÉCOR 4 : CAMP LA NUIT

# Construit la clairière nocturne au bord de la rivière et du pont, avec feu de camp et lumière chaude (menu à droite).
func _construire_camp_nuit() -> void:
	zone = _creer_zone_base(22, 13)                         # Carte de bord de rivière.
	var couche_terre := _ajouter_couche_sol(zone, "Terre", -10)
	var couche_eau := _ajouter_couche_sol(zone, "Eau", -10)
	var eau := {}                                           # Rivière à gauche-centre :
	for x in range(2, 6):
		for y in range(0, 14):
			eau[Vector2i(x, y)] = true
	for x in range(4, 7):
		for y in range(8, 14):
			eau[Vector2i(x, y)] = true
	Terrain.nettoyer(eau)
	Terrain.peindre(couche_eau, eau, Terrain.EAU)
	Terrain.animer_eau(couche_eau)                          # Shader d'eau animée du jeu.

	var terre := {}                                         # Chemin du pont et clairière autour du feu :
	Terrain.chemin(terre, [Vector2(0, 6), Vector2(8, 6)], 2.0)
	Terrain.chemin(terre, [Vector2(9.2, 7.5), Vector2(10.8, 7.8)], 3.8)
	Terrain.nettoyer(terre)
	Terrain.peindre(couche_terre, terre, Terrain.TERRE)

	var pont := Pont.poser(zone, 5, 1, 6, 2)                # Vrai pont de bois du jeu.
	pont.position.y = -1

	Decor.poser(zone, "sapin", Vector2i(1, 3))
	Decor.poser(zone, "chene", Vector2i(8, 3))
	Decor.poser(zone, "sapin", Vector2i(12, 3))
	Decor.poser(zone, "chene", Vector2i(1, 11))
	Decor.poser(zone, "rocher_gros", Vector2i(7, 4))
	Decor.poser(zone, "souche", Vector2i(12, 8))
	Decor.poser(zone, "tas_de_rondins", Vector2i(11, 5))
	Decor.poser(zone, "quenouilles", Vector2i(6, 9))
	Decor.poser(zone, "nenuphars", Vector2i(3, 9))

	for pos_herbe in [Vector2(215, 115), Vector2(238, 250), Vector2(180, 315), Vector2(360, 295), Vector2(290, 128)]:
		_ajouter_touffe_herbe(zone, pos_herbe, true, 0.14)

	var pos_feu := Vector2(10.0 * 32, 7.6 * 32)             # Centre du feu de camp.
	_ajouter_feu_de_camp(zone, pos_feu)

	_poser_equipe_sur_scene(zone, pos_feu + Vector2(-34, 8), Vector2i.RIGHT, [Vector2(68, 0), Vector2(36, -26)], [Vector2i.LEFT, Vector2i.DOWN])

	_lumiere_feu = Lumiere.new()                            # Bloc commun Lumiere scintillante sur le camp et le pont.
	_lumiere_feu.position = pos_feu + Vector2(-8, -10)
	_lumiere_feu.rayon = 340.0
	_lumiere_feu.couleur_lumiere = Color(1.0, 0.54, 0.18)
	_lumiere_feu.puissance = 1.95
	_lumiere_feu.scintille = true
	_lumiere_feu.nuit_seulement = false
	add_child(_lumiere_feu)

	_halo_feu = Sprite2D.new()                              # Doux halo additif supplémentaire au cœur du feu.
	_halo_feu.texture = _creer_halo_radial(180, Color(1.0, 0.50, 0.12, 0.34))
	_halo_feu.position = pos_feu + Vector2(0, -10)
	_halo_feu.z_index = 20
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_halo_feu.material = mat
	add_child(_halo_feu)

	_ajouter_reflets_eau(Vector2(142, 224))                 # Reflets chauds du feu sur la rivière.
	_ajouter_particules_dorees(self, 28, Color(0.78, 1.0, 0.42), 0.92, true)   # Lucioles nocturnes.


# ================================================================== DÉCOR 5 (PREMIER LANCEMENT B) : MAISON D'ALDREN LA NUIT

# Construit la maison d'Aldren la nuit : une fenêtre allumée, fumée de cheminée, étoiles, feuilles et lucioles (jamais le héros).
func _construire_maison_aldren() -> void:
	_dessiner_ciel_nuit_etoilee(200)
	var colline_fond := _creer_couche_colline_pixels(0.0, 188.0, 180.0, 232, 14, Color(0.16, 0.35, 0.17), Color(0.12, 0.24, 0.15))
	colline_fond.z_index = -11
	add_child(colline_fond)

	zone = _creer_zone_prairie_aube()
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)
	var chemin := {}
	Terrain.chemin(chemin, [Vector2(13.5, 7.5), Vector2(13.5, 13.0)], 1.2)
	Terrain.nettoyer(chemin)
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)

	var maison := _poser_maison(zone, 11, 7, 5, 1, {"mur": "pierre", "toit": "chaume_brun", "pignon": true, "fenetres": [3]})
	var lum_fen := Lumiere.new()                            # Bloc commun Lumiere projetée sur le jardin.
	lum_fen.position = maison.position + Vector2(3 * 32 + 16, -57)
	lum_fen.rayon = 170.0
	lum_fen.couleur_lumiere = Color(1.0, 0.62, 0.22)
	lum_fen.puissance = 1.9
	lum_fen.nuit_seulement = false
	zone.add_child(lum_fen)

	_ajouter_fumee_cheminee(maison.position + Vector2(3.6 * 32, -124))

	Decor.poser(zone, "chene", Vector2i(8, 7))
	Decor.poser(zone, "sapin", Vector2i(17, 7))
	Decor.poser(zone, "tas_de_bois", Vector2i(16, 8))
	Decor.poser(zone, "banc", Vector2i(10, 8))
	Decor.poser_ligne(zone, "cloture_h", Vector2i(7, 10), Vector2i(9, 10))
	Decor.poser_ligne(zone, "cloture_h", Vector2i(15, 10), Vector2i(17, 10))
	var cadre_g := Decor.poser(zone, "chene", Vector2i(2, 12))
	cadre_g.modulate = Color(0.35, 0.35, 0.45)
	var cadre_d := Decor.poser(zone, "sapin", Vector2i(19, 12))
	cadre_d.modulate = Color(0.35, 0.35, 0.45)

	_ajouter_feuilles_tombantes(18)
	_ajouter_particules_dorees(self, 22, Color(0.75, 1.0, 0.42), 0.90, true)


# ================================================================== DÉCOR 6 (PREMIER LANCEMENT C) : CRYPTE ENDORMIE

# Construit l'entrée des ruines couverte de racines, lueur verte battante, forêt sombre et brume (jamais le héros).
func _construire_crypte_endormie() -> void:
	zone = _creer_zone_base(22, 13)                         # Sous-bois sombre.
	var couche_terre := _ajouter_couche_sol(zone, "Sentier", -10)
	var sentier := {}
	Terrain.chemin(sentier, [Vector2(13.5, 13.0), Vector2(13.5, 6.2)], 1.4)
	Terrain.nettoyer(sentier)
	Terrain.peindre(couche_terre, sentier, Terrain.TERRE_SOMBRE)

	_dessiner_arche_crypte(zone, Vector2(13.5 * 32, 6.0 * 32))

	Decor.poser(zone, "pierres_cassees", Vector2i(12, 7))
	Decor.poser(zone, "menhir", Vector2i(10, 8))
	Decor.poser(zone, "rocher_gros", Vector2i(16, 7))
	Decor.poser(zone, "souche", Vector2i(9, 9))
	Decor.poser(zone, "souche_petite", Vector2i(17, 9))
	Decor.poser(zone, "champignons", Vector2i(11, 10))
	for pos_arbre in [Vector2i(2, 4), Vector2i(5, 3), Vector2i(8, 3), Vector2i(11, 3), Vector2i(16, 3), Vector2i(19, 4), Vector2i(1, 9), Vector2i(20, 10)]:
		Decor.poser(zone, "sapin", pos_arbre)
	for pos_chene in [Vector2i(4, 7), Vector2i(19, 8), Vector2i(3, 12), Vector2i(19, 12)]:
		var arb := Decor.poser(zone, "chene", pos_chene)
		arb.modulate = Color(0.32, 0.36, 0.42)

	var centre_lueur := Vector2(13.5 * 32, 5.4 * 32)
	_lumiere_crypte = Lumiere.new()                         # Bloc commun Lumiere verte émeraude sur le seuil.
	_lumiere_crypte.position = centre_lueur + Vector2(0, 12)
	_lumiere_crypte.rayon = 230.0
	_lumiere_crypte.couleur_lumiere = Color(0.28, 0.96, 0.56)
	_lumiere_crypte.puissance = 2.0
	_lumiere_crypte.nuit_seulement = false
	add_child(_lumiere_crypte)

	_halo_crypte = Sprite2D.new()                           # Halo vert additif devant le seuil noir.
	_halo_crypte.texture = _creer_halo_radial(85, Color(0.30, 1.0, 0.58, 0.65))
	_halo_crypte.position = centre_lueur
	_halo_crypte.z_index = 4
	var mat_vert := CanvasItemMaterial.new()
	mat_vert.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat_vert.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_halo_crypte.material = mat_vert
	add_child(_halo_crypte)

	_ajouter_nappe_brume(self, Vector2(390, 224), Vector2(4.6, 0.6), Color(0.65, 0.92, 0.80, 1.0), 0.28, 0.4)
	_ajouter_nappe_brume(self, Vector2(220, 286), Vector2(5.0, 0.5), Color(0.60, 0.82, 0.86, 1.0), 0.24, 2.1)


# ================================================================== POSE DE L'ÉQUIPE (VARIANTES ÉQUIPE / HÉROS / PAYSAGE)

# Pose le héros (avec son apparence enregistrée) et ses compagnons selon config["variante"].
func _poser_equipe_sur_scene(parent: Node, pos_heros: Vector2, dir_heros: Vector2i, decalages_comp: Array, dirs_comp: Array = []) -> void:
	var variante := str(config.get("variante", "paysage"))  # "paysage", "heros" ou "equipe".
	if variante == "paysage":                               # Paysage seul : personne de l'équipe n'est posé.
		return
	var app_heros := _creer_apparence_personnage(config.get("apparence", null), dir_heros)   # Look réel du héros.
	app_heros.position = pos_heros
	parent.add_child(app_heros)
	noeuds_equipe.append(app_heros)
	if variante != "equipe":                                # Héros seul : on s'arrête ici.
		return
	var compagnons: Array = config.get("compagnons", [])    # Compagnons du moment (0 à 2).
	for i in mini(compagnons.size(), decalages_comp.size()):
		var nom_comp := str(compagnons[i])
		if not DonneesCompagnons.FICHES.has(nom_comp):
			continue
		var dir_c: Vector2i = dirs_comp[i] if i < dirs_comp.size() else dir_heros
		var app_comp := _creer_apparence_personnage(str(DonneesCompagnons.FICHES[nom_comp]["dossier"]), dir_c)
		app_comp.position = pos_heros + (decalages_comp[i] as Vector2)
		parent.add_child(app_comp)
		noeuds_equipe.append(app_comp)


# Fabrique un nœud Apparence du jeu (soit look du créateur, soit dossier LPC, soit défaut).
func _creer_apparence_personnage(modele: Variant, dir: Vector2i) -> Apparence:
	var a := Apparence.new()                                # Réutilise le bloc commun Apparence.
	if modele is ApparenceHeros:                            # Look personnalisé du créateur :
		a.charger_heros(modele as ApparenceHeros, "walk")
	elif modele is String and str(modele) != "" and ResourceLoader.exists(str(modele) + "/walk"):
		a.charger(str(modele), "walk")                      # Planches LPC d'un compagnon ou dossier de base.
	else:                                                   # Repli sûr : apparence par défaut du héros.
		a.charger_heros(ApparenceHeros.par_defaut(), "walk")
	a.arreter(dir)                                          # Immobile, tourné dans la bonne direction.
	return a


# ================================================================== OUTILS DE CONSTRUCTION DE DÉCOR

# Crée une Zone extérieure avec ses calques Sol et Obstacles remplis d'herbe naturelle.
func _creer_zone_base(larg: int, haut: int) -> Zone:
	var z := Zone.new()
	z.ombres = false                                        # Pas d'ombres automatiques (menu fixe).
	z.meteo = ""                                            # MeteoPaysage sera ajoutée ensuite.
	for nom in ["Sol", "Obstacles"]:
		var c := TileMapLayer.new()
		c.name = nom
		c.tile_set = TUILES
		z.add_child(c)
	add_child(z)
	for x in range(larg):
		for y in range(haut):
			var h := posmod(x * 73856093 ^ y * 19349663, 7)
			var tuile := Vector2i(22, 3) if h < 4 else Vector2i(20 + h - 3, 5)
			z.sol.set_cell(Vector2i(x, y), 0, tuile)
	return z


# Crée un sol herbeux démarrant sous l'horizon pour les scènes avec ciel visible (maison d'Aldren).
func _creer_zone_prairie_aube() -> Zone:
	var z := Zone.new()
	z.ombres = false
	z.meteo = ""
	for nom in ["Sol", "Obstacles"]:
		var c := TileMapLayer.new()
		c.name = nom
		c.tile_set = TUILES
		z.add_child(c)
	add_child(z)
	for x in range(22):
		for y in range(7, 13):
			var h := posmod(x * 73856093 ^ y * 19349663, 7)
			var tuile := Vector2i(22, 3) if h < 4 else Vector2i(20 + h - 3, 5)
			z.sol.set_cell(Vector2i(x, y), 0, tuile)
	return z


# Ajoute un calque de tuiles (Terre, Eau...) au-dessus de Sol et sous Obstacles.
func _ajouter_couche_sol(z: Zone, nom: String, z_idx: int) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = z_idx
	z.add_child(c)
	return c


# Marque un rectangle de coins pour le peintre de terrain.
func _marquer_rect_coins(coins: Dictionary, x0: int, y0: int, x1: int, y1: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			coins[Vector2i(x, y)] = true


# Pose une vraie Maison du jeu à la case (x, bas).
func _poser_maison(z: Zone, x: int, bas: int, larg: int, porte: int, opt: Dictionary) -> Maison:
	var m := Maison.new()
	m.largeur = larg
	m.porte_colonne = porte
	m.style_mur = opt.get("mur", "jaune")
	m.style_toit = opt.get("toit", "chaume")
	m.a_pignon = opt.get("pignon", false)
	var nom_ens: String = opt.get("enseigne", "")
	m.a_enseigne = nom_ens != ""
	if m.a_enseigne:
		m.enseigne = nom_ens
	var fen: Array[int] = []
	for fc in opt.get("fenetres", []):
		fen.append(int(fc))
	m.fenetres = fen
	m.position = Vector2(x, bas) * 32.0
	z.add_child(m)
	return m


# Pose un étal de marché (bazar_marche).
func _poser_etal(z: Zone, chemin: String, region: Rect2, pos: Vector2) -> void:
	var sp := Sprite2D.new()
	sp.texture = load(chemin)
	sp.region_enabled = true
	sp.region_rect = region
	sp.position = pos
	z.add_child(sp)


# Ajoute une longue ombre portée matinale (orientée vers le bas-gauche).
func _ajouter_ombre_matin(z: Zone, pos: Vector2, taille: Vector2) -> void:
	var sp := Sprite2D.new()
	sp.texture = _creer_halo_radial(32, Color(0.08, 0.06, 0.16, 0.44))
	sp.scale = Vector2(taille.x / 56.0, taille.y / 60.0)
	sp.skew = -0.55
	sp.position = pos
	sp.z_index = -6
	z.add_child(sp)


# Ajoute des volutes de fumée douces qui montent d'une cheminée.
func _ajouter_fumee_cheminee(depart: Vector2) -> void:
	var tex := _creer_halo_radial(16, Color(1.0, 0.96, 0.90, 0.92))
	for i in range(6):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.z_index = 14
		add_child(sp)
		_fumees.append({
			"sprite": sp, "depart": depart, "hauteur": 44.0, "derive": 5.0, "vent": -18.0,
			"vitesse": 0.24, "phase": float(i) / 6.0, "alpha_max": 0.85, "ech_min": 0.55, "ech_max": 1.60,
		})


# Ajoute un villageois animé qui marche en aller-retour entre deux points.
func _ajouter_marcheur(z: Zone, pnj: String, a: Vector2, b: Vector2, vitesse: float, r_aller: int, r_retour: int) -> void:
	var dossier := "res://assets/graphismes/lpc/personnages/pnj/%s/standard/walk" % pnj
	var noeud := Node2D.new()
	noeud.position = a
	z.add_child(noeud)
	var calques: Array = _monter_calques_lpc(noeud, dossier, r_aller, 0)
	_marcheurs.append({
		"noeud": noeud, "calques": calques, "a": a, "b": b,
		"vitesse": vitesse, "phase": 0.15, "rangee_aller": r_aller, "rangee_retour": r_retour,
	})


# Assemble les calques PNG d'un dossier LPC fixe sur un Node2D.
func _ajouter_perso_lpc(parent: Node, dossier: String, pos: Vector2, rangee: int, col: int) -> Node2D:
	var noeud := Node2D.new()
	noeud.position = pos
	parent.add_child(noeud)
	_monter_calques_lpc(noeud, dossier, rangee, col)
	return noeud


# Empile tous les PNG triés d'un dossier LPC sur un nœud parent.
func _monter_calques_lpc(noeud: Node2D, dossier: String, rangee: int, col: int) -> Array:
	var fichiers := Array(ResourceLoader.list_directory(dossier)).filter(func(f): return f.ends_with(".png"))
	fichiers.sort()
	var calques: Array = []
	for f in fichiers:
		var tex: Texture2D = load(dossier + "/" + f)
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.hframes = maxi(1, tex.get_width() / 64)
		sp.vframes = maxi(1, tex.get_height() / 64)
		sp.frame_coords = Vector2i(col, clampi(rangee, 0, sp.vframes - 1))
		sp.position = Vector2(0, -18)
		noeud.add_child(sp)
		calques.append(sp)
	return calques


# Ajoute un oiseau animé qui traverse le décor.
func _ajouter_oiseau(parent: Node, pos0: Vector2, vitesse: float, phase: float, echelle := 1.0) -> void:
	var n := Node2D.new()
	n.position = pos0
	n.scale = Vector2(echelle, echelle)
	n.z_index = 15
	parent.add_child(n)
	var sp := Sprite2D.new()
	var tex: Texture2D = load(IMG_OISEAU)
	sp.texture = tex
	sp.hframes = maxi(1, tex.get_width() / 32)
	sp.vframes = maxi(1, tex.get_height() / 32)
	sp.frame_coords = Vector2i(0, mini(3, sp.vframes - 1))
	n.add_child(sp)
	_sprites_animes.append({"sprite": sp, "cadence": 0.14, "cadres": [0, 1, 2, 1]})
	_oiseaux.append({"noeud": n, "x0": pos0.x, "y0": pos0.y, "vitesse": vitesse, "phase": phase})


# Ajoute un feu de camp (pierres, bûches, flammes LPC et braises montantes).
func _ajouter_feu_de_camp(z: Zone, pos: Vector2) -> void:
	var base := Node2D.new()
	base.position = pos
	z.add_child(base)
	for i in range(7):
		var ang: float = float(i) * TAU / 7.0
		var pierre := Polygon2D.new()
		pierre.polygon = PackedVector2Array([Vector2(-4, -2), Vector2(4, -2), Vector2(5, 2), Vector2(-5, 2)])
		pierre.position = Vector2(cos(ang) * 12.0, sin(ang) * 6.0 + 3.0)
		pierre.color = Color(0.35, 0.33, 0.38)
		base.add_child(pierre)
	for ang_deg in [-24.0, 24.0]:
		var buche := Polygon2D.new()
		buche.polygon = PackedVector2Array([Vector2(-10, -2), Vector2(10, -2), Vector2(10, 2), Vector2(-10, 2)])
		buche.rotation_degrees = ang_deg
		buche.position = Vector2(0, 2)
		buche.color = Color(0.45, 0.26, 0.14)
		base.add_child(buche)
	var mat_feu := CanvasItemMaterial.new()
	mat_feu.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var flamme := Sprite2D.new()
	flamme.texture = load(IMG_FEU)
	flamme.region_enabled = true
	flamme.region_rect = Rect2(2, 0, 28, 22)
	flamme.position = Vector2(0, -9)
	flamme.scale = Vector2(1.15, 1.15)
	flamme.material = mat_feu
	base.add_child(flamme)
	_sprites_animes.append({
		"sprite": flamme, "region": true, "cadence": 0.11,
		"cadres": [Rect2(2, 0, 28, 22), Rect2(34, 0, 28, 22), Rect2(66, 0, 28, 22), Rect2(98, 0, 28, 22)],
	})
	var tex_braise := _creer_halo_radial(4, Color(1.0, 0.72, 0.22, 1.0))
	var mat_braise := CanvasItemMaterial.new()
	mat_braise.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat_braise.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var rng := RandomNumberGenerator.new()
	rng.seed = 2312
	for i in range(14):
		var b := Sprite2D.new()
		b.texture = tex_braise
		b.material = mat_braise
		b.z_index = 14
		z.add_child(b)
		_fumees.append({
			"sprite": b, "depart": pos + Vector2(rng.randf_range(-7.0, 7.0), -10), "hauteur": 52.0, "derive": 7.0,
			"vent": 4.0, "vitesse": 0.42 + float(i % 3) * 0.08, "phase": float(i) / 14.0, "alpha_max": 1.0, "ech_min": 0.85, "ech_max": 0.25,
		})


# Ajoute une touffe d'herbes hautes animée au vent.
func _ajouter_touffe_herbe(parent: Node, pos: Vector2, au_vent: bool, amp := 0.22) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = load(IMG_HERBES)
	sp.region_enabled = true
	var variante_x: int = (int(pos.x) % 3) * 32
	sp.region_rect = Rect2(variante_x, 0, 32, 24)
	sp.position = pos
	sp.offset = Vector2(0, -12)
	parent.add_child(sp)
	if au_vent:
		_herbes_vent.append({"sprite": sp, "x": pos.x, "phase": pos.y * 0.03, "amp": amp})
	return sp


# Ajoute des rayons obliques dorés pour le matin clair à Valcreux.
func _ajouter_rayons_matin() -> void:
	var mat_add := CanvasItemMaterial.new()
	mat_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var soleil := Sprite2D.new()
	soleil.texture = _creer_halo_radial(240, Color(1.0, 0.76, 0.34, 0.26))
	soleil.position = Vector2(615, 10)
	soleil.z_index = 17
	soleil.material = mat_add
	add_child(soleil)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	grad.colors = PackedColorArray([Color(1.0, 0.82, 0.42, 0.0), Color(1.0, 0.84, 0.46, 0.14), Color(1.0, 0.82, 0.42, 0.0)])
	var tex_rayon := GradientTexture2D.new()
	tex_rayon.gradient = grad
	tex_rayon.width = 64
	tex_rayon.height = 64
	for i in range(4):
		var sp := Sprite2D.new()
		sp.texture = tex_rayon
		sp.scale = Vector2(1.4 + float(i % 2) * 0.5, 8.5)
		sp.rotation_degrees = 26.0
		sp.position = Vector2(210.0 + float(i) * 115.0, 175.0)
		sp.material = mat_add
		sp.z_index = 18
		add_child(sp)


# Ajoute des reflets orangés du feu qui dansent sur l'eau la nuit.
func _ajouter_reflets_eau(centre: Vector2) -> void:
	var tex := _creer_halo_radial(9, Color(1.0, 0.58, 0.18, 1.0))
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for i in range(11):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.material = mat
		sp.scale = Vector2(2.4 - float(i % 3) * 0.4, 0.38)
		sp.z_index = -5
		var base := centre + Vector2(sin(float(i) * 1.5) * 26.0, float(i - 5) * 20.0)
		add_child(sp)
		_lucioles.append({"sprite": sp, "base": base, "vx": 1.4, "vy": 0.3, "ax": 4.0, "ay": 1.0, "va": 4.2, "a_base": 0.88, "p": float(i)})


# Ajoute des lucioles ou poussières dorées flottantes.
func _ajouter_particules_dorees(parent: Node, nombre: int, couleur: Color, alpha: float, lumineux := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var tex := _creer_halo_radial(5, couleur)
	var mat: CanvasItemMaterial = null
	if lumineux:
		mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for i in range(nombre):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.z_index = 16
		if mat != null:
			sp.material = mat
		parent.add_child(sp)
		var base := Vector2(rng.randf_range(20, 620), rng.randf_range(40, 330))
		_lucioles.append({
			"sprite": sp, "base": base,
			"vx": rng.randf_range(0.5, 1.4), "vy": rng.randf_range(0.4, 1.1),
			"ax": rng.randf_range(6.0, 16.0), "ay": rng.randf_range(4.0, 10.0),
			"va": rng.randf_range(1.6, 3.2), "a_base": alpha, "p": rng.randf_range(0.0, TAU),
		})


# Dessine un ciel de nuit étoilée en haut de l'écran (maison d'Aldren).
func _dessiner_ciel_nuit_etoilee(hauteur: int) -> void:
	var ciel := TextureRect.new()
	ciel.position = Vector2(0, 0)
	ciel.size = Vector2(640, hauteur)
	ciel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ciel.stretch_mode = TextureRect.STRETCH_SCALE
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.04, 0.06, 0.16), Color(0.10, 0.14, 0.28)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	ciel.texture = tex
	add_child(ciel)
	_calque_etoiles = Node2D.new()
	add_child(_calque_etoiles)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2312
	for i in range(24):
		var e := ColorRect.new()
		e.size = Vector2(2, 2) if (i % 5 == 0) else Vector2(1, 1)
		e.position = Vector2(rng.randf_range(20, 620), rng.randf_range(8, hauteur - 30))
		e.color = Color(0.95, 0.94, 0.88)
		e.set_meta("phase", rng.randf_range(0.0, TAU))
		_calque_etoiles.add_child(e)


# Dessine l'arche de pierre couverte de racines devant le seuil noir de la crypte.
func _dessiner_arche_crypte(z: Zone, centre_bas: Vector2) -> void:
	var fond := ColorRect.new()
	fond.position = centre_bas + Vector2(-28, -62)
	fond.size = Vector2(56, 62)
	fond.color = Color(0.02, 0.03, 0.04)
	z.add_child(fond)
	var linteau := Polygon2D.new()
	linteau.polygon = PackedVector2Array([Vector2(-56, -78), Vector2(56, -78), Vector2(48, -52), Vector2(-48, -52)])
	linteau.position = centre_bas
	linteau.color = Color(0.18, 0.20, 0.23)
	z.add_child(linteau)
	var frise := Polygon2D.new()
	frise.polygon = PackedVector2Array([Vector2(-48, -72), Vector2(48, -72), Vector2(44, -58), Vector2(-44, -58)])
	frise.position = centre_bas
	frise.color = Color(0.28, 0.30, 0.34)
	z.add_child(frise)
	for dx in [-42, 42]:
		var pilier := Sprite2D.new()
		pilier.texture = load(IMG_TERRAIN)
		pilier.region_enabled = true
		pilier.region_rect = Rect2(640, 387, 32, 93)
		pilier.position = centre_bas + Vector2(dx, -42)
		z.add_child(pilier)
	for r in [
		[Vector2(-46, -84), Vector2(-28, -56), Vector2(-16, -26)],
		[Vector2(44, -84), Vector2(26, -52), Vector2(12, -22)],
		[Vector2(-16, -78), Vector2(-8, -56), Vector2(-3, -38)],
		[Vector2(18, -78), Vector2(10, -54), Vector2(5, -36)],
	]:
		var racine := Line2D.new()
		racine.points = PackedVector2Array([centre_bas + r[0], centre_bas + r[1], centre_bas + r[2]])
		racine.width = 4.0
		racine.default_color = Color(0.20, 0.14, 0.10)
		z.add_child(racine)


# Ajoute une nappe de brume douce qui dérive lentement.
func _ajouter_nappe_brume(parent: Node, pos: Vector2, echelle: Vector2, couleur: Color, alpha: float, phase: float) -> void:
	var sp := Sprite2D.new()
	sp.texture = _creer_halo_radial(48, couleur)
	sp.scale = echelle
	sp.position = pos
	sp.z_index = 6
	parent.add_child(sp)
	_brumes.append({"sprite": sp, "x0": pos.x, "vit": 0.45, "amp": 22.0, "alpha": alpha, "phase": phase})


# Ajoute des feuilles qui tombent doucement devant la maison d'Aldren la nuit.
func _ajouter_feuilles_tombantes(nombre: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7711
	var img := Image.create(3, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.88, 0.56, 0.24, 1.0))
	var tex := ImageTexture.create_from_image(img)
	for i in range(nombre):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.z_index = 15
		add_child(sp)
		_feuilles.append({
			"sprite": sp,
			"x0": rng.randf_range(40.0, 600.0),
			"y0": rng.randf_range(-20.0, 40.0),
			"y1": rng.randf_range(260.0, 355.0),
			"vit": rng.randf_range(0.08, 0.14),
			"derive": rng.randf_range(12.0, 28.0),
			"phase": rng.randf_range(0.0, 1.0),
		})


# Pose un champ de blé continu (tuiles 32x32 de wheat.png sans rayures).
func _poser_bloc_ble(z: Zone, origine: Vector2i, larg: int, haut: int) -> void:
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
			z.add_child(sp)


# Crée une bande de colline en pixels nets sans ligne droite artificielle.
func _creer_couche_colline_pixels(x0: float, y_gauche: float, y_droite: float, y_bas: float, graine_c: int, c_haut: Color, c_bas: Color) -> Sprite2D:
	var larg := 640
	var haut := int(ceil(y_bas))
	var img := Image.create(larg, haut, false, Image.FORMAT_RGBA8)
	var ph1 := float(graine_c) * 0.71
	var ph2 := float(graine_c) * 1.93
	for px in range(larg):
		var t: float = float(px) / 640.0
		var onde := sin(t * TAU * 1.5 + ph1) * 5.0 + sin(t * TAU * 4.5 + ph2) * 2.5
		var crete := int(round(lerpf(y_gauche, y_droite, t) + onde))
		crete = clampi(crete, 0, haut - 1)
		for py in range(crete, haut):
			var k: float = clampf(float(py - crete) / maxf(1.0, float(haut - crete)), 0.0, 1.0)
			img.set_pixel(px, py, c_haut.lerp(c_bas, k))
	var sp := Sprite2D.new()
	sp.centered = false
	sp.position = Vector2(x0, 0.0)
	sp.texture = ImageTexture.create_from_image(img)
	return sp


# Fabrique et met en cache une texture radiale douce (halo, brume, fumée, braise).
func _creer_halo_radial(rayon: int, couleur: Color) -> ImageTexture:
	var cle := "%d|%s" % [rayon, str(couleur)]
	if _halos_cache.has(cle):
		return _halos_cache[cle]
	var diam := maxi(2, rayon * 2)
	var img := Image.create(diam, diam, false, Image.FORMAT_RGBA8)
	var c := float(rayon) - 0.5
	for py in range(diam):
		for px in range(diam):
			var d := Vector2(float(px) - c, float(py) - c).length() / maxf(1.0, float(rayon))
			if d < 1.0:
				var fall := pow(1.0 - d, 1.8)
				img.set_pixel(px, py, Color(couleur.r, couleur.g, couleur.b, couleur.a * fall))
	var tex := ImageTexture.create_from_image(img)
	_halos_cache[cle] = tex
	return tex
