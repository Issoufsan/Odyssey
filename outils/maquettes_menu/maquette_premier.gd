# maquette_premier.gd : maquettes A, B, C du tout premier lancement (sans sauvegarde) et 4 exemples « selon le lieu ».
# Réutilise les outils de maquette_menu.gd sans modifier les scènes a, b, c existantes.

extends "res://outils/maquettes_menu/maquette_menu.gd"

const CHOIX_PREMIER := [                                           # Choix du tout premier lancement (sans Continuer ni Charger).
	"Nouvelle partie",
	"Réglages",
	"Quitter",
]

const IMG_MOINEAU := "res://assets/graphismes/lpc/animaux/oiseaux_bluecarrot/moineau.png"   # Planche d'oiseaux pour les corbeaux.
const IMG_BLE := "res://assets/graphismes/lpc/divers/ferme_magie_interface/submission_daneeklu/submission_daneeklu/tilesets/wheat.png"   # Blé mûr.
const IMG_VILLE := "res://assets/graphismes/lpc/batiments/ville_exterieur/LPC_city_outside_1/LPC_city_outside/city_outside.png"   # Détails de ville (lanterne).

@export_enum(                                                      # Modes disponibles pour les scènes de cette série.
	"premier_A",
	"premier_B",
	"premier_C",
	"lieu_valcreux",
	"lieu_champs",
	"lieu_lisiere",
	"lieu_feu"
) var mode := "premier_A"

var _brumes: Array = []                                            # Nappes de brume qui dérivent lentement.
var _feuilles: Array = []                                          # Feuilles qui tombent doucement en B.
var _gouttes: Array = []                                           # Gouttes de pluie en pixel art pour la lisière.
var _lumiere_crypte: PointLight2D = null                           # Lueur verte qui bat au fond de la crypte (C).
var _halo_crypte: Sprite2D = null                                  # Halo vert additif devant l'entrée de la crypte (C).


# Construit la scène demandée (premier lancement ou exemple selon le lieu) puis pose l'interface adaptée.
func _ready() -> void:
	match mode:                                                    # Aiguille vers la composition choisie :
		"premier_A":
			_construire_route_valcreux()                           #   A : la route de Valcreux à l'aube.
			_construire_interface_cinema(CHOIX_PREMIER, "gauche")  #   Menu épuré sans Continuer ni Charger.
		"premier_B":
			_construire_maison_aldren()                            #   B : la maison d'Aldren la nuit.
			_construire_interface_cinema(CHOIX_PREMIER, "gauche")  #   Menu épuré sans Continuer ni Charger.
		"premier_C":
			_construire_crypte_endormie()                          #   C : la crypte endormie.
			_construire_interface_cinema(CHOIX_PREMIER, "gauche")  #   Menu épuré sans Continuer ni Charger.
		"lieu_valcreux":
			_construire_matin_valcreux()                           #   Planche 1 : place de Valcreux le matin.
			_construire_interface_cinema(CHOIX_MENU, "gauche")     #   Menu complet avec Continuer.
		"lieu_champs":
			_construire_champs_soleil()                            #   Planche 2 : champs au soleil.
			_construire_interface_cinema(CHOIX_MENU, "gauche")     #   Menu complet avec Continuer.
		"lieu_lisiere":
			_construire_lisiere_pluie()                            #   Planche 3 : lisière de forêt sous la pluie.
			_construire_interface_cinema(CHOIX_MENU, "gauche")     #   Menu complet avec Continuer.
		"lieu_feu":
			_construire_feu_de_camp()                              #   Planche 4 : feu de camp la nuit.
			_construire_interface_cinema(CHOIX_MENU, "droite")     #   Menu complet à droite (feu libre à gauche).


# Prolonge l'animation commune avec la brume, les feuilles tombantes, la pluie et le battement de la crypte.
func _process(delta: float) -> void:
	super._process(delta)                                          # Joue les animations héritées de maquette_menu.gd.
	for b in _brumes:                                              # Fait dériver doucement les nappes de brume :
		var sp: Sprite2D = b["sprite"]                             #   sprite de la nappe.
		sp.position.x = b["x0"] + sin(_temps * b["vit"] + b["phase"]) * b["amp"]   # Dérive lente horizontale.
		sp.modulate.a = b["alpha"] * (0.85 + 0.15 * sin(_temps * 0.7 + b["phase"]))   # Respiration douce.
	for f in _feuilles:                                            # Fait tomber doucement les feuilles d'automne :
		var sp: Sprite2D = f["sprite"]                             #   sprite de la feuille.
		var cycle: float = fmod(_temps * f["vit"] + f["phase"], 1.0)   # Progression de chute 0..1.
		sp.position.y = lerpf(f["y0"], f["y1"], cycle)             #   descend du ciel vers le sol.
		sp.position.x = f["x0"] + sin(cycle * TAU * 1.5 + f["phase"] * 4.0) * f["derive"]   # Oscille dans l'air.
		sp.modulate.a = sin(cycle * PI) * 0.85                     #   apparaît puis disparaît près du sol.
	for g in _gouttes:                                             # Anime la pluie fine en pixel art :
		var sp: ColorRect = g["rect"]                              #   trait de pluie oblique.
		var cycle: float = fmod(_temps * g["vit"] + g["phase"], 1.0)   # Progression 0..1.
		sp.position = Vector2(g["x0"] - cycle * 36.0, -20.0 + cycle * 400.0)   # Tombe en biais.
	if _lumiere_crypte != null:                                    # Fait battre la lueur verte au fond de la crypte :
		var bat: float = 0.65 + 0.35 * sin(_temps * 2.1)           #   battement lent et profond.
		_lumiere_crypte.energy = 1.4 + bat * 1.4                   #   varie l'intensité sur les pierres et racines.
	if _halo_crypte != null:                                       # Fait pulser le halo vert visible :
		var p: float = 0.82 + 0.24 * sin(_temps * 2.1)             #   même rythme que la lumière.
		_halo_crypte.scale = Vector2(p, p * 1.15)                  #   dilate doucement le halo.
		_halo_crypte.modulate.a = 0.55 + 0.35 * sin(_temps * 2.1)  #   renforce l'éclat au pic du battement.


# ================================================================== A : LA ROUTE DE VALCREUX (AUBE, LANTERNE, CORBEAUX)

# Compose la route qui descend vers Valcreux dans la brume de l'aube, un voyageur seul à la lanterne et des corbeaux.
func _construire_route_valcreux() -> void:
	_dessiner_ciel_aube()                                          # Ciel d'aube doré et rose au-dessus de la vallée.
	_dessiner_vallee_brume_valcreux()                              # Collines lointaines et silhouettes de Valcreux dans la brume.

	var zone := _creer_zone_prairie_aube()                         # Sol herbeux sombre du promontoire au premier plan.
	var crete_avant := _creer_couche_colline_pixels(               # Crête herbeuse irrégulière qui supprime toute ligne droite.
		0.0, 196.0, 184.0, 232, 21, Color(0.16, 0.35, 0.17), Color(0.22, 0.42, 0.20)
	)
	crete_avant.z_index = -11                                      # Relie le ciel à la prairie (y >= 224) sans coupure.
	add_child(crete_avant)                                         # Pose la crête naturelle.

	var couche_terre := _ajouter_couche_sol(zone, "Route", -10)    # Calque de la route qui descend vers le village.
	var route := {}                                                # Coins de la route en perspective descendante.
	Terrain.chemin(route, [Vector2(13.5, 12.5), Vector2(11.8, 9.2), Vector2(10.8, 7.2)], 1.5)   # Route sinueuse vers la crête.
	Terrain.nettoyer(route)                                        # Lisse les bords de la route.
	Terrain.peindre(couche_terre, route, Terrain.TERRE)            # Peint la route sur le sol.

	_ajouter_nappe_brume(self, Vector2(390, 182), Vector2(5.2, 0.55), Color(0.95, 0.86, 0.82, 1.0), 0.38, 0.0)   # Brume basse.
	_ajouter_nappe_brume(self, Vector2(460, 198), Vector2(4.4, 0.45), Color(0.98, 0.88, 0.78, 1.0), 0.32, 1.7)   # Brume vallée.

	var pos_voyageur := Vector2(392, 268)                          # Voyageur seul sur le bord de la route, face au village.
	var voyageur := _ajouter_perso_lpc(self, "res://assets/graphismes/lpc/personnages/hero1/standard/idle", pos_voyageur, 0, 0)
	voyageur.modulate = Color(0.76, 0.72, 0.82)                    # Légèrement assombri côté dos pour le contraste RDR2.

	var lanterne := Sprite2D.new()                                 # Petite lanterne tenue à la main droite du voyageur.
	lanterne.texture = load(IMG_VILLE)                             # Charge l'atlas de ville.
	lanterne.region_enabled = true                                 # Active le découpage.
	lanterne.region_rect = Rect2(711, 384, 18, 28)                 # Tête de lanterne allumée.
	lanterne.scale = Vector2(0.55, 0.55)                           # Taille adaptée à la main.
	lanterne.position = pos_voyageur + Vector2(14, -12)            # À bout de bras du voyageur.
	var mat_non_ombre := CanvasItemMaterial.new()                  # Reste vive malgré la pénombre du premier plan.
	mat_non_ombre.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	lanterne.material = mat_non_ombre                              # Applique le matériau lumineux.
	add_child(lanterne)                                            # Pose la lanterne.

	var lum_lanterne := PointLight2D.new()                         # Vraie lumière chaude de la lanterne sur la route.
	lum_lanterne.position = lanterne.position                      # Centrée sur la flamme.
	lum_lanterne.texture = _creer_halo_radial(150, Color(1, 1, 1, 1))   # Portée sur le voyageur et la route.
	lum_lanterne.color = Color(1.0, 0.68, 0.28)                    # Or chaud de lanterne.
	lum_lanterne.energy = 1.9                                      # Éclaire fortement le sujet.
	add_child(lum_lanterne)                                        # Ajoute la lumière.

	var halo_lanterne := Sprite2D.new()                            # Halo additif doux autour de la lanterne.
	halo_lanterne.texture = _creer_halo_radial(42, Color(1.0, 0.72, 0.30, 0.48))   # Lueur visible.
	halo_lanterne.position = lanterne.position                     # Centré sur la lanterne.
	var mat_add := CanvasItemMaterial.new()                        # Mélange additif lumineux.
	mat_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	halo_lanterne.material = mat_add                               # Applique le matériau.
	add_child(halo_lanterne)                                       # Ajoute le halo.

	var p_droite := Decor.poser(zone, "chene", Vector2i(18, 12))   # Grand chêne sombre au premier plan à droite (cadre RDR2).
	p_droite.modulate = Color(0.28, 0.26, 0.34)                    # Assombri en silhouette de premier plan.
	var p_gauche := Decor.poser(zone, "sapin", Vector2i(1, 12))    # Sapin sombre à gauche pour encadrer l'image.
	p_gauche.modulate = Color(0.24, 0.24, 0.32)                    # Silhouette sombre.
	Decor.poser(zone, "panneau", Vector2i(10, 9))                  # Poteau indicateur au bord de la route.
	Decor.poser(zone, "rocher_gros", Vector2i(15, 11))             # Rocher au bord du talus.
	_ajouter_touffe_herbe(self, Vector2(260, 336), true, 0.16)     # Quelques herbes sombres au premier plan.
	_ajouter_touffe_herbe(self, Vector2(520, 340), true, 0.18)     # Herbe à droite.

	_ajouter_corbeau(Vector2(300, 84), 52.0, 0.2, 0.58)            # Un seul vol de corbeaux qui s'envolent dans l'aube.
	_ajouter_corbeau(Vector2(332, 72), 56.0, 1.4, 0.48)            # Deuxième corbeau du groupe.
	_ajouter_corbeau(Vector2(358, 90), 48.0, 2.5, 0.42)            # Troisième corbeau plus loin.

	var aube := CanvasModulate.new()                               # Pénombre fraîche de l'aube (contrastée par la lanterne).
	aube.color = Color(0.68, 0.64, 0.78)                           # Bleu-mauve doux d'avant le plein jour.
	add_child(aube)                                                # Applique la teinte d'aube.


# ================================================================== B : LA MAISON D'ALDREN (NUIT, FENÊTRE ALLUMÉE, FUMÉE)

# Compose la maison du héros la nuit : une seule fenêtre allumée, fumée de cheminée, feuilles qui tombent et lucioles.
func _construire_maison_aldren() -> void:
	_dessiner_ciel_nuit_etoilee(200)                               # Ciel de nuit profonde avec étoiles discrètes.
	var colline_fond := _creer_couche_colline_pixels(              # Colline boisée sombre derrière la maison (casse la ligne droite).
		0.0, 188.0, 180.0, 232, 14, Color(0.16, 0.35, 0.17), Color(0.12, 0.24, 0.15)
	)
	colline_fond.z_index = -11                                     # Relie le ciel à la prairie (y >= 224) sans coupure.
	add_child(colline_fond)
	var zone := _creer_zone_prairie_aube()                         # Jardin herbeux nocturne (laisse le ciel visible en haut).
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)   # Calque du petit sentier devant la porte.
	var chemin := {}                                               # Sentier qui part de la porte vers le sud.
	Terrain.chemin(chemin, [Vector2(13.5, 7.5), Vector2(13.5, 13.0)], 1.2)   # Allée devant la maison.
	Terrain.nettoyer(chemin)                                       # Lisse les bords.
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)           # Peint l'allée.

	var maison := _poser_maison(zone, 11, 7, 5, 1, {               # Maison familiale d'Aldren au centre-droit.
		"mur": "pierre", "toit": "chaume_brun", "pignon": true, "fenetres": [3],
	})

	var fen_allumee := ColorRect.new()                             # Carreau chaud à l'intérieur du cadre de la fenêtre droite.
	fen_allumee.position = maison.position + Vector2(3 * 32 + 5, -71)   # Aligné exactement dans la fenêtre de droite.
	fen_allumee.size = Vector2(22, 24)                             # Taille intérieure du carreau.
	fen_allumee.color = Color(1.0, 0.80, 0.34, 0.96)               # Lueur jaune-orangée de lampe intérieure.
	fen_allumee.z_index = 6                                        # Passe devant le carreau sombre de la maison.
	var mat_fen := CanvasItemMaterial.new()                        # Reste brillante malgré la nuit.
	mat_fen.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	fen_allumee.material = mat_fen                                 # Applique le matériau non assombri.
	zone.add_child(fen_allumee)                                    # Pose la vitre allumée.

	var lum_fen := PointLight2D.new()                              # Lumière chaude projetée par la fenêtre sur le jardin.
	lum_fen.position = fen_allumee.position + Vector2(9, 14)       # Juste devant la vitre.
	lum_fen.texture = _creer_halo_radial(170, Color(1, 1, 1, 1))   # Portée sur le mur et le sol devant.
	lum_fen.color = Color(1.0, 0.62, 0.22)                         # Orange chaleureux.
	lum_fen.energy = 1.9                                           # Éclaire nettement la façade et l'herbe.
	zone.add_child(lum_fen)                                        # Ajoute la lumière.

	_ajouter_fumee_cheminee(maison.position + Vector2(3.6 * 32, -124))   # Fumée calme qui monte de la cheminée.

	Decor.poser(zone, "chene", Vector2i(8, 7))                     # Chêne à gauche de la maison.
	Decor.poser(zone, "sapin", Vector2i(17, 7))                    # Sapin à droite.
	Decor.poser(zone, "tas_de_bois", Vector2i(16, 8))              # Tas de bûches contre le mur.
	Decor.poser(zone, "banc", Vector2i(10, 8))                     # Banc sous la façade.
	Decor.poser_ligne(zone, "cloture_h", Vector2i(7, 10), Vector2i(9, 10))    # Clôture continue du jardin à gauche.
	Decor.poser_ligne(zone, "cloture_h", Vector2i(15, 10), Vector2i(17, 10))  # Clôture continue à droite.
	var cadre_g := Decor.poser(zone, "chene", Vector2i(2, 12))     # Arbre sombre au premier plan gauche (cadre RDR2).
	cadre_g.modulate = Color(0.35, 0.35, 0.45)                     # Assombri en premier plan.
	var cadre_d := Decor.poser(zone, "sapin", Vector2i(19, 12))    # Sapin sombre au premier plan droit.
	cadre_d.modulate = Color(0.35, 0.35, 0.45)                     # Assombri en premier plan.

	var nuit := CanvasModulate.new()                               # Nuit bleue calme sur la maison.
	nuit.color = Color(0.20, 0.26, 0.48)                           # Bleu nocturne lisible.
	add_child(nuit)                                                # Applique la nuit.

	_ajouter_feuilles_tombantes(18)                                # Feuilles d'automne qui tombent doucement.
	_ajouter_particules_dorees(self, 22, Color(0.75, 1.0, 0.42), 0.90, true)   # Lucioles dans le jardin.


# ================================================================== C : LA CRYPTE ENDORMIE (RUINES, RACINES, LUEUR VERTE)

# Compose l'entrée de ruines couverte de racines, une lueur verte qui bat au fond, de la brume et une forêt sombre.
func _construire_crypte_endormie() -> void:
	var zone := _creer_zone_base(22, 13)                           # Sol forestier sombre.
	var couche_terre := _ajouter_couche_sol(zone, "Sentier", -10)  # Dalle et sentier vers le seuil de la crypte.
	var sentier := {}                                              # Chemin étroit qui s'enfonce dans la crypte.
	Terrain.chemin(sentier, [Vector2(13.5, 13.0), Vector2(13.5, 6.2)], 1.4)   # Allée centrale vers l'arche.
	Terrain.nettoyer(sentier)                                      # Lisse les bords.
	Terrain.peindre(couche_terre, sentier, Terrain.TERRE_SOMBRE)   # Terre sombre devant les ruines.

	_dessiner_arche_crypte(zone, Vector2(13.5 * 32, 6.0 * 32))     # Arche de pierre sombre envahie de racines.

	Decor.poser(zone, "pierres_cassees", Vector2i(12, 7))          # Débris de pierre devant le seuil.
	Decor.poser(zone, "menhir", Vector2i(10, 8))                   # Pierre levée ancienne à gauche.
	Decor.poser(zone, "rocher_gros", Vector2i(16, 7))              # Gros rocher moussue à droite de l'entrée.
	Decor.poser(zone, "souche", Vector2i(9, 9))                    # Souche avec ses racines.
	Decor.poser(zone, "souche_petite", Vector2i(17, 9))            # Petite souche à droite.
	Decor.poser(zone, "champignons", Vector2i(11, 10))             # Champignons dans l'humidité.
	for pos_arbre in [Vector2i(2, 4), Vector2i(5, 3), Vector2i(8, 3), Vector2i(11, 3), Vector2i(16, 3), Vector2i(19, 4), Vector2i(1, 9), Vector2i(20, 10)]:
		Decor.poser(zone, "sapin", pos_arbre)                      # Forêt sombre qui encercle la clairière.
	for pos_chene in [Vector2i(4, 7), Vector2i(19, 8), Vector2i(3, 12), Vector2i(19, 12)]:
		var arb := Decor.poser(zone, "chene", pos_chene)           # Chênes sombres au premier plan.
		arb.modulate = Color(0.32, 0.36, 0.42)                     # Silhouette sombre de premier plan.

	var nuit_foret := CanvasModulate.new()                         # Sous-bois très sombre et mystérieux.
	nuit_foret.color = Color(0.16, 0.22, 0.30)                     # Bleu-vert profond.
	add_child(nuit_foret)                                          # Applique la pénombre.

	var centre_lueur := Vector2(13.5 * 32, 5.4 * 32)               # Fond de l'ouverture de la crypte.
	_lumiere_crypte = PointLight2D.new()                           # Vraie lumière verte qui bat sur les pierres et racines.
	_lumiere_crypte.position = centre_lueur + Vector2(0, 12)       # Rayonne vers le parvis.
	_lumiere_crypte.texture = _creer_halo_radial(230, Color(1, 1, 1, 1))   # Grande portée sur la clairière.
	_lumiere_crypte.color = Color(0.28, 0.96, 0.56)                # Vert émeraude mystérieux.
	_lumiere_crypte.energy = 2.0                                   # Éclat fort.
	add_child(_lumiere_crypte)                                     # Ajoute la lumière.

	_halo_crypte = Sprite2D.new()                                  # Halo vert visible au cœur de l'arche.
	_halo_crypte.texture = _creer_halo_radial(85, Color(0.30, 1.0, 0.58, 0.65))   # Cœur vert lumineux.
	_halo_crypte.position = centre_lueur                           # Centré dans l'ouverture.
	_halo_crypte.z_index = 4                                       # Devant le fond noir de l'arche.
	var mat_vert := CanvasItemMaterial.new()                       # Mélange additif non assombri.
	mat_vert.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat_vert.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_halo_crypte.material = mat_vert                               # Applique le matériau.
	add_child(_halo_crypte)                                        # Ajoute le halo.

	_ajouter_nappe_brume(self, Vector2(390, 224), Vector2(4.6, 0.6), Color(0.65, 0.92, 0.80, 1.0), 0.28, 0.4)   # Brume basse.
	_ajouter_nappe_brume(self, Vector2(220, 286), Vector2(5.0, 0.5), Color(0.60, 0.82, 0.86, 1.0), 0.24, 2.1)   # Brume premier plan.


# ================================================================== PLANCHE « SELON LE LIEU » : CHAMPS & LISIÈRE PLUVIEUSE

# Construit les champs au soleil (blé doré, clôtures, bottes de foin, lumière chaude d'après-midi).
func _construire_champs_soleil() -> void:
	var zone := _creer_zone_base(22, 13)                           # Prairie ensoleillée.
	var couche_terre := _ajouter_couche_sol(zone, "Chemin", -10)   # Calque du chemin de campagne.
	var chemin := {}                                               # Chemin entre les champs.
	Terrain.chemin(chemin, [Vector2(0, 8), Vector2(22, 7)], 1.3)   # Chemin qui traverse de gauche à droite.
	Terrain.nettoyer(chemin)                                       # Lisse les bords.
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE)           # Peint le chemin.

	_poser_bloc_ble(zone, Vector2i(9, 3), 5, 3)                    # Champ de blé continu nord-centre (sans rayures).
	_poser_bloc_ble(zone, Vector2i(15, 3), 5, 3)                   # Deuxième champ de blé continu à l'est.
	_poser_bloc_ble(zone, Vector2i(10, 9), 5, 3)                   # Champ de blé continu au sud du chemin.

	Decor.poser_ligne(zone, "cloture_h", Vector2i(9, 6), Vector2i(13, 6))   # Clôture continue le long du champ nord.
	Decor.poser(zone, "botte_de_foin", Vector2i(15, 9))            # Grosse botte de foin à côté du chemin.
	Decor.poser(zone, "botte_ronde", Vector2i(17, 8))              # Botte ronde dégagée du coin bas-droit.
	Decor.poser(zone, "poulailler", Vector2i(18, 9))               # Poulailler dégagé du texte Développeur.
	Decor.poser(zone, "pommier", Vector2i(7, 4))                   # Pommier en bordure de champ.
	Decor.poser(zone, "chene", Vector2i(20, 4))                    # Chêne au nord-est.
	Decor.poser(zone, "fleurs_jaunes", Vector2i(8, 9))             # Fleurs jaunes au bord du chemin.
	Decor.poser(zone, "fleurs_rouges", Vector2i(16, 6))            # Coquelicots près du blé.

	_ajouter_perso_lpc(zone, "res://assets/graphismes/lpc/personnages/hero1/standard/idle", Vector2(12.2 * 32, 7.6 * 32), 3, 0)   # Héros en pause au soleil.

	var soleil := CanvasModulate.new()                             # Lumière chaude et vive d'après-midi ensoleillé.
	soleil.color = Color(1.0, 0.96, 0.84)                          # Doré franc.
	add_child(soleil)                                              # Applique la lumière du soleil.
	_ajouter_particules_dorees(self, 16, Color(1.0, 0.92, 0.55), 0.55, true)   # Pollens dorés dans le soleil.


# Construit la lisière de forêt sous la pluie (arbres denses, chemin boueux, gouttes obliques, lumière grise-bleue).
func _construire_lisiere_pluie() -> void:
	var zone := _creer_zone_base(22, 13)                           # Sol herbeux humide.
	var couche_terre := _ajouter_couche_sol(zone, "Boue", -10)     # Chemin détrempé vers la forêt.
	var chemin := {}                                               # Sentier qui s'enfonce sous les arbres.
	Terrain.chemin(chemin, [Vector2(9, 13), Vector2(13, 6), Vector2(16, 0)], 1.5)   # Courbe vers l'orée.
	Terrain.nettoyer(chemin)                                       # Lisse les bords.
	Terrain.peindre(couche_terre, chemin, Terrain.TERRE_SOMBRE)    # Terre sombre et mouillée.

	for pos_s in [Vector2i(8, 3), Vector2i(11, 3), Vector2i(14, 3), Vector2i(18, 3), Vector2i(19, 6), Vector2i(20, 9), Vector2i(7, 6)]:
		Decor.poser(zone, "sapin", pos_s)                          # Mur de sapins de la lisière.
	for pos_c in [Vector2i(9, 5), Vector2i(16, 5), Vector2i(17, 11), Vector2i(6, 10)]:
		Decor.poser(zone, "chene", pos_c)                          # Chênes humides.
	Decor.poser(zone, "buisson_feuillu", Vector2i(9, 8))           # Buissons sombres sur le côté du sentier.
	Decor.poser(zone, "rocher_gros", Vector2i(15, 9))              # Rocher mouillé au bord du sentier.
	Decor.poser(zone, "panneau", Vector2i(11, 10))                 # Panneau d'entrée de forêt.

	_ajouter_perso_lpc(zone, "res://assets/graphismes/lpc/personnages/hero1/standard/idle", Vector2(12.2 * 32, 9.2 * 32), 0, 0)   # Héros face aux arbres sous la pluie.

	var pluie_teinte := CanvasModulate.new()                       # Ciel couvert et lumière grise-bleue de pluie.
	pluie_teinte.color = Color(0.54, 0.62, 0.78)                   # Bleu-gris pluvieux.
	add_child(pluie_teinte)                                        # Applique la météo pluvieuse.
	_ajouter_pluie_pixel(115)                                      # Ajoute 115 traits de pluie oblique bien visibles.


# ================================================================== INTERFACE CINÉMA (RDR2 : PRESQUE PAS DE TEXTE)

# Pose uniquement ODYSSEY (sans sous-titre), la liste des choix donnés et le tout petit « Développeur ».
func _construire_interface_cinema(liste_choix: Array, cote: String) -> void:
	var couche := CanvasLayer.new()                                # Couche d'interface au-dessus du décor.
	add_child(couche)                                              # Ajoute la couche UI.

	var ombre_fond := TextureRect.new()                            # Dégradé doux pour garantir la lisibilité sans boîte.
	ombre_fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ombre_fond.stretch_mode = TextureRect.STRETCH_SCALE
	var grad := Gradient.new()                                     # Dégradé noir transparent vers zéro.
	grad.colors = PackedColorArray([Color(0.02, 0.02, 0.05, 0.66), Color(0.02, 0.02, 0.05, 0.0)])
	var tex_grad := GradientTexture2D.new()                        # Texture du dégradé.
	tex_grad.gradient = grad
	tex_grad.width = 128
	tex_grad.height = 128
	ombre_fond.texture = tex_grad

	var pos_titre := Vector2(28, 22)                               # Grand titre en haut à gauche.
	var pos_menu := Vector2(40, 152)                               # Liste des choix à gauche.
	var pos_dev := Vector2(546, 334)                               # Petit « Développeur » dans le coin opposé.
	if cote == "droite":                                           # Variante calée à droite (feu de camp) :
		pos_titre = Vector2(400, 24)
		pos_menu = Vector2(444, 150)
		pos_dev = Vector2(16, 334)
		tex_grad.fill_from = Vector2(1.0, 0.5)
		tex_grad.fill_to = Vector2(0.0, 0.5)
		ombre_fond.position = Vector2(360, 0)
		ombre_fond.size = Vector2(280, 360)
	else:                                                          # Variante calée à gauche :
		ombre_fond.position = Vector2(0, 0)
		ombre_fond.size = Vector2(285, 360)

	couche.add_child(ombre_fond)                                   # Ajoute le fond dégradé sans bordure.

	var titre := StyleMenu.titre("ODYSSEY", 40, StyleMenu.OR)      # Grand titre officiel (aucun sous-titre).
	titre.position = pos_titre
	titre.size = Vector2(218, 52)
	titre.add_theme_constant_override("outline_size", 4)
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.88))
	titre.add_theme_constant_override("shadow_offset_x", 2)
	titre.add_theme_constant_override("shadow_offset_y", 2)
	couche.add_child(titre)

	var triangle := StyleMenu.texte("▸", 13, StyleMenu.OR_VIF)     # Curseur devant le premier choix.
	triangle.position = pos_menu + Vector2(-13, 0)
	triangle.size = Vector2(12, 20)
	triangle.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	triangle.add_theme_constant_override("outline_size", 3)
	triangle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	triangle.add_theme_constant_override("shadow_offset_x", 1)
	triangle.add_theme_constant_override("shadow_offset_y", 2)
	couche.add_child(triangle)

	var pile := VBoxContainer.new()                                # Liste verticale alignée des choix.
	pile.position = pos_menu
	pile.size = Vector2(196, 150)
	pile.add_theme_constant_override("separation", 5)
	couche.add_child(pile)

	for i in liste_choix.size():                                   # Ajoute chaque choix demandé :
		var actif: bool = (i == 0)                                 #   premier choix en or vif.
		var l := StyleMenu.texte(liste_choix[i], 13, StyleMenu.OR_VIF if actif else StyleMenu.TEXTE)
		l.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
		l.add_theme_constant_override("outline_size", 3)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 2)
		pile.add_child(l)

	var dev := StyleMenu.texte("Développeur", 8, StyleMenu.TEXTE_PALE)   # Petit bouton discret dans un coin.
	dev.position = pos_dev
	dev.size = Vector2(82, 16)
	dev.modulate.a = 0.78
	dev.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	dev.add_theme_constant_override("outline_size", 2)
	couche.add_child(dev)


# ================================================================== OUTILS SPÉCIFIQUES (AUBE, NUIT, CRYPTE, BLÉ, PLUIE)

# Dessine le ciel de l'aube (A) en haut de l'écran.
func _dessiner_ciel_aube() -> void:
	var ciel := TextureRect.new()                                  # Fond dégradé d'aube froide vers horizon doré.
	ciel.position = Vector2(0, 0)
	ciel.size = Vector2(640, 200)
	ciel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ciel.stretch_mode = TextureRect.STRETCH_SCALE
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 0.80, 1.0])
	grad.colors = PackedColorArray([
		Color(0.14, 0.17, 0.34), Color(0.38, 0.30, 0.44),
		Color(0.84, 0.56, 0.42), Color(0.98, 0.82, 0.56),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	ciel.texture = tex
	add_child(ciel)


# Dessine les collines lointaines et Valcreux dans la brume matinale au bout de la route (A).
func _dessiner_vallee_brume_valcreux() -> void:
	add_child(_creer_couche_colline_pixels(0.0, 140.0, 128.0, 205, 5, Color(0.34, 0.30, 0.44), Color(0.52, 0.42, 0.52)))   # Lointain.
	add_child(_creer_couche_colline_pixels(0.0, 162.0, 152.0, 205, 9, Color(0.22, 0.22, 0.34), Color(0.32, 0.28, 0.40)))   # Vallée.
	for mx in [318, 336, 354, 372, 392]:                           # Petites silhouettes de toits de Valcreux au loin :
		var mur := ColorRect.new()                                 #   petit mur sombre.
		mur.position = Vector2(mx, 174)
		mur.size = Vector2(12, 8)
		mur.color = Color(0.15, 0.14, 0.22)
		add_child(mur)
		var toit := Polygon2D.new()                                #   petit toit pointu.
		toit.polygon = PackedVector2Array([Vector2(mx - 1, 174), Vector2(mx + 6, 167), Vector2(mx + 13, 174)])
		toit.color = Color(0.20, 0.16, 0.24)
		add_child(toit)
		var fen := ColorRect.new()                                 #   petite lueur d'une fenêtre matinale.
		fen.position = Vector2(mx + 5, 177)
		fen.size = Vector2(2, 2)
		fen.color = Color(1.0, 0.82, 0.44, 0.85)
		add_child(fen)


# Crée un sol herbeux qui démarre sous l'horizon (y >= 192) pour laisser voir le ciel d'aube (A).
func _creer_zone_prairie_aube() -> Zone:
	var zone := Zone.new()                                         # Zone de décor.
	zone.ombres = false                                            # Pas d'ombres automatiques ici.
	for nom in ["Sol", "Obstacles"]:                               # Calques attendus par Zone :
		var c := TileMapLayer.new()
		c.name = nom
		c.tile_set = TUILES
		zone.add_child(c)
	add_child(zone)
	for x in range(22):                                            # Remplit seulement la moitié basse (y >= 7 = 224 px) :
		for y in range(7, 13):                                     #   laisse la crête pixel-art faire la jonction avec le ciel.
			var h := posmod(x * 73856093 ^ y * 19349663, 7)
			var tuile := Vector2i(22, 3) if h < 4 else Vector2i(20 + h - 3, 5)
			zone.sol.set_cell(Vector2i(x, y), 0, tuile)
	return zone


# Dessine un ciel de nuit étoilée en haut de l'écran (B).
func _dessiner_ciel_nuit_etoilee(hauteur: int) -> void:
	var ciel := TextureRect.new()                                  # Fond dégradé bleu nuit.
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
	_calque_etoiles = Node2D.new()                                 # Étoiles scintillantes.
	add_child(_calque_etoiles)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2312
	for i in range(24):                                            # Vingt-quatre étoiles discrètes :
		var e := ColorRect.new()
		e.size = Vector2(2, 2) if (i % 5 == 0) else Vector2(1, 1)
		e.position = Vector2(rng.randf_range(20, 620), rng.randf_range(8, hauteur - 30))
		e.color = Color(0.95, 0.94, 0.88)
		e.set_meta("phase", rng.randf_range(0.0, TAU))
		_calque_etoiles.add_child(e)


# Dessine une arche de pierre ancienne couverte de racines devant un fond noir de crypte (C).
func _dessiner_arche_crypte(zone: Zone, centre_bas: Vector2) -> void:
	var fond := ColorRect.new()                                    # Ouverture noire profonde au cœur de la crypte.
	fond.position = centre_bas + Vector2(-28, -62)
	fond.size = Vector2(56, 62)
	fond.color = Color(0.02, 0.03, 0.04)
	zone.add_child(fond)

	var linteau := Polygon2D.new()                                 # Linteau de pierre épais en blocs anciens.
	linteau.polygon = PackedVector2Array([
		Vector2(-56, -78), Vector2(56, -78), Vector2(48, -52), Vector2(-48, -52),
	])
	linteau.position = centre_bas
	linteau.color = Color(0.18, 0.20, 0.23)
	zone.add_child(linteau)

	var frise := Polygon2D.new()                                   # Pierre taillée plus claire pour le relief du linteau.
	frise.polygon = PackedVector2Array([
		Vector2(-48, -72), Vector2(48, -72), Vector2(44, -58), Vector2(-44, -58),
	])
	frise.position = centre_bas
	frise.color = Color(0.28, 0.30, 0.34)
	zone.add_child(frise)

	for dx in [-42, 42]:                                           # Deux piliers couverts de lierre de part et d'autre :
		var pilier := Sprite2D.new()
		pilier.texture = load(IMG_TERRAIN)
		pilier.region_enabled = true
		pilier.region_rect = Rect2(640, 387, 32, 93)
		pilier.position = centre_bas + Vector2(dx, -42)
		zone.add_child(pilier)

	for r in [                                                     # Racines noueuses ramifiées qui pendent sur l'arche :
		[Vector2(-46, -84), Vector2(-28, -56), Vector2(-16, -26)],
		[Vector2(44, -84), Vector2(26, -52), Vector2(12, -22)],
		[Vector2(-16, -78), Vector2(-8, -56), Vector2(-3, -38)],
		[Vector2(18, -78), Vector2(10, -54), Vector2(5, -36)],
	]:
		var racine := Line2D.new()
		racine.points = PackedVector2Array([centre_bas + r[0], centre_bas + r[1], centre_bas + r[2]])
		racine.width = 4.0
		racine.default_color = Color(0.20, 0.14, 0.10)
		zone.add_child(racine)


# Ajoute un corbeau sombre (moineau teinté sombre) qui traverse le ciel de l'aube (A).
func _ajouter_corbeau(pos0: Vector2, vitesse: float, phase: float, echelle: float) -> void:
	var n := Node2D.new()                                          # Nœud racine du corbeau.
	n.position = pos0
	n.scale = Vector2(echelle, echelle)
	n.z_index = 16
	add_child(n)
	var sp := Sprite2D.new()                                       # Sprite animé.
	var tex: Texture2D = load(IMG_MOINEAU)
	sp.texture = tex
	sp.hframes = maxi(1, tex.get_width() / 32)
	sp.vframes = maxi(1, tex.get_height() / 32)
	sp.frame_coords = Vector2i(0, mini(3, sp.vframes - 1))
	sp.modulate = Color(0.14, 0.12, 0.20)                          # Teinte sombre de corbeau.
	n.add_child(sp)
	_sprites_animes.append({"sprite": sp, "cadence": 0.13, "cadres": [0, 1, 2, 1]})
	_oiseaux.append({"noeud": n, "x0": pos0.x, "y0": pos0.y, "vitesse": vitesse, "phase": phase})


# Ajoute une nappe de brume douce qui dérive lentement.
func _ajouter_nappe_brume(parent: Node, pos: Vector2, echelle: Vector2, couleur: Color, alpha: float, phase: float) -> void:
	var sp := Sprite2D.new()                                       # Sprite de brume douce.
	sp.texture = _creer_halo_radial(48, couleur)
	sp.scale = echelle
	sp.position = pos
	sp.z_index = 6
	parent.add_child(sp)
	_brumes.append({"sprite": sp, "x0": pos.x, "vit": 0.45, "amp": 22.0, "alpha": alpha, "phase": phase})


# Ajoute des feuilles d'automne qui tombent doucement dans la nuit (B).
func _ajouter_feuilles_tombantes(nombre: int) -> void:
	var rng := RandomNumberGenerator.new()                         # Graine fixe pour répartir les feuilles.
	rng.seed = 7711
	var img := Image.create(3, 2, false, Image.FORMAT_RGBA8)       # Petite feuille pixel art 3x2.
	img.fill(Color(0.88, 0.56, 0.24, 1.0))                         # Couleur feuille dorée/rousse.
	var tex := ImageTexture.create_from_image(img)                 # Texture prête.
	for i in range(nombre):                                        # Crée chaque feuille :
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


# Pose un champ de blé continu (bords haut/bas + intérieur plein de wheat.png, sans rayures).
func _poser_bloc_ble(zone: Zone, origine: Vector2i, larg: int, haut: int) -> void:
	var tex: Texture2D = load(IMG_BLE)                             # Charge la planche du blé mûr.
	for dx in range(larg):                                         # Parcourt les colonnes du champ :
		for dy in range(haut):                                     #   parcourt les lignes du champ :
			var sp := Sprite2D.new()                               #     sprite d'une case de blé.
			sp.texture = tex                                       #     associe la texture.
			sp.region_enabled = true                               #     active le découpage 32x32.
			var col_src: int = 0 if dx == 0 else (2 if dx == larg - 1 else 1)   # Bord gauche, milieu ou droit.
			var row_src: int = 2 if dy == 0 else (4 if dy == haut - 1 else 3)   # Haut (y=64), milieu (96) ou bas (128).
			sp.region_rect = Rect2(col_src * 32, row_src * 32, 32, 32)   # Découpe la tuile exacte du bloc 3x3.
			sp.position = Vector2(origine + Vector2i(dx, dy)) * 32.0 + Vector2(16, 16)   # Centre sur la case.
			zone.add_child(sp)                                     #     ajoute la tuile de blé à la zone.


# Ajoute des gouttes de pluie fines et obliques en pixel art (lisière sous la pluie).
func _ajouter_pluie_pixel(nombre: int) -> void:
	var rng := RandomNumberGenerator.new()                         # Graine fixe pour la pluie.
	rng.seed = 3344
	for i in range(nombre):                                        # Crée chaque trait de pluie :
		var r := ColorRect.new()
		r.size = Vector2(1, 9)
		r.rotation_degrees = 14.0
		r.color = Color(0.76, 0.86, 0.98, 0.55)
		r.z_index = 19
		add_child(r)
		_gouttes.append({
			"rect": r,
			"x0": rng.randf_range(10.0, 660.0),
			"vit": rng.randf_range(1.6, 2.4),
			"phase": rng.randf_range(0.0, 1.0),
		})
