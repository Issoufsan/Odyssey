# flaques.gd : LES FLAQUES D'EAU APRÈS LA PLUIE, sur les chemins de terre et parfois sur l'herbe rase.
# Pendant la pluie (Meteo.pluie_sur / Meteo.il_pleut), des flaques de 3 tailles (petite, moyenne, grande)
# apparaissent petit à petit surtout sur les chemins de terre et environ 1 sur 6 sur l'herbe rase libre
# (jamais sur l'herbe haute, l'eau, les ponts, les maisons ni les objets), avec reflet et ronds de gouttes.
# Quand la pluie s'arrête, elles sèchent selon la météo et l'heure (plus vite au soleil de jour, plus lentement
# par temps nuageux, brouillard ou la nuit), et le séchage s'arrête s'il repleut.

class_name Flaques  # Utilisable partout sous le nom « Flaques ».
extends Node2D      # Un nœud 2D qu'on ajoute à une Zone pour dessiner ses flaques au sol.

# ------------------------------------------------------------------ RÉGLAGES DU TERRAIN ET DU TEMPS
const CASE: int = 32                                         # Taille d'une case de la carte, en pixels.
const Z_FLAQUES: int = -7                                    # Au-dessus du sol (-10), sous les ponts (-8), les ombres (-6) et les personnages (0).
const BLOC_TERRE: Rect2i = Rect2i(Terrain.TERRE, Vector2i(3, 6))                 # Le bloc 3x6 des tuiles de chemin de terre claire.
const BLOC_TERRE_SOMBRE: Rect2i = Rect2i(Terrain.TERRE_SOMBRE, Vector2i(3, 6))   # Le bloc 3x6 des tuiles de terre retournée.
const BLOC_HERBE_HAUTE: Rect2i = Rect2i(Terrain.HERBE_HAUTE, Vector2i(3, 6))     # Le bloc 3x6 des tuiles d'herbe haute.
const BLOC_EAU: Rect2i = Rect2i(Terrain.EAU, Vector2i(3, 6))                     # Le bloc 3x6 des tuiles d'eau.
const TUILES_PLEINE_TERRE: Array[Vector2i] = [               # Les positions dans un bloc 3x6 où toute la case est en terre (pas de bord d'herbe) :
	Vector2i(1, 3),                                          # le centre normal à 4 coins (masque 15),
	Vector2i(0, 5),                                          # la 1re variante du centre,
	Vector2i(1, 5),                                          # la 2e variante du centre,
	Vector2i(2, 5),                                          # la 3e variante du centre,
	Vector2i(0, 0),                                          # le coin haut-gauche du bloc (si posé directement en test).
]                                                            # Fin de la liste des tuiles de pleine terre.
const PROPORTION_MAX: float = 0.28                           # Part maximale des cases de terre qui détermine le nombre total de flaques.
const PROPORTION_HERBE_RASE: float = 1.0 / 6.0               # Environ 1 flaque sur 6 apparaît sur l'herbe rase, le reste sur la terre.
const VARIANTES_HERBE_RASE: Array[Vector2i] = [              # Les tuiles d'atlas qui représentent de l'herbe rase sur le calque Sol :
	Vector2i(22, 3),                                         # l'herbe rase normale de fond,
	Vector2i(21, 5),                                         # une petite touffe d'herbe rase (variante 1),
	Vector2i(22, 5),                                         # une petite touffe d'herbe rase (variante 2),
	Vector2i(23, 5),                                         # une petite touffe d'herbe rase (variante 3).
]                                                            # Fin de la liste des tuiles d'herbe rase.
const INTERVALLE_APPARITION: Vector2 = Vector2(0.75, 1.45)   # Secondes de pluie entre deux nouvelles flaques qui naissent.
const TAILLE_DEPART: float = 0.22                            # Taille de départ d'une flaque qui vient d'apparaître (petite tache).
const DUREE_CROISSANCE: float = 9.0                          # Secondes de pluie pour qu'une flaque atteigne sa pleine taille (1,0).
const SECHAGE_MIN: float = 1.05                              # Durée minimale (en heures de jeu au soleil) pour sécher une flaque pleine (> 1 h).
const SECHAGE_MAX: float = 1.90                              # Durée maximale (en heures de jeu au soleil) pour sécher une flaque pleine (< 2 h).
const DECALAGE_MAX: int = 3                                  # Décalage maximal (en pixels) autour du milieu de la case, sans toucher les bords.
const FACTEURS_SECHAGE: Dictionary = {                       # Vitesse de séchage selon la météo (1,0 = soleil de jour) :
	"clair": 1.0,                                            # plein soleil : séchage le plus rapide,
	"nuageux": 0.55,                                         # temps couvert : séchage nettement plus lent,
	"brouillard": 0.35,                                      # air humide : séchage encore plus lent,
	"pluie": 0.0,                                            # s'il pleut : le séchage s'arrête,
	"orage": 0.0,                                            # s'il y a orage : le séchage s'arrête.
}                                                            # Fin des facteurs de séchage météo.
const FACTEUR_SECHAGE_NUIT: float = 0.45                     # Multiplicateur de nuit (Horloge.est_nuit) : pas de soleil, évaporation plus lente.

# ------------------------------------------------------------------ RÉGLAGES DU DESSIN PIXEL ART
const LARGEUR_IMAGE: int = 24                                # Largeur de référence (en pixels) du gabarit moyen.
const HAUTEUR_IMAGE: int = 14                                # Hauteur de référence (en pixels) du gabarit moyen.
const GABARITS: Array[Dictionary] = [                        # Les 3 tailles de flaques tirées au hasard (petite, moyenne, grande) :
	{"nom": "petite", "largeur": 18, "hauteur": 11, "echelle": 0.68, "decalage": 3, "sechage": Vector2(1.05, 1.35)},   # 0 : petite flaque, sèche plus vite,
	{"nom": "moyenne", "largeur": 24, "hauteur": 14, "echelle": 1.00, "decalage": 3, "sechage": Vector2(1.30, 1.65)},  # 1 : flaque moyenne d'origine,
	{"nom": "grande", "largeur": 30, "hauteur": 18, "echelle": 1.32, "decalage": 2, "sechage": Vector2(1.55, 1.90)},   # 2 : grande flaque, sèche un peu plus lentement.
]                                                            # Fin des 3 gabarits de taille.
const NB_STADES: int = 5                                     # Nombre d'étapes de taille par forme (du presque sec à la flaque pleine).
const SEUILS_STADES: Array[float] = [0.72, 0.57, 0.43, 0.29, 0.15]   # Profondeur minimale d'eau pour les stades 0 (minuscule) à 4 (pleine).
const COULEUR_EAU: Color = Color(0.30, 0.49, 0.68, 0.55)     # Intérieur de la flaque : bleu-gris discret et semi-transparent.
const COULEUR_BORD: Color = Color(0.23, 0.38, 0.55, 0.60)    # Rebord supérieur humide de la petite cuvette (vue 3/4).
const COULEUR_REFLET: Color = Color(0.83, 0.92, 1.0, 0.65)   # Léger reflet clair du ciel à la surface de l'eau.
const COULEUR_ROND: Color = Color(0.88, 0.95, 1.0, 0.72)     # Couleur claire des petits ronds faits par les gouttes.
const INTERVALLE_ROND: Vector2 = Vector2(0.07, 0.18)         # Secondes entre deux gouttes qui tombent dans l'une des flaques.
const DUREE_ROND: float = 0.45                               # Durée de vie (en secondes) d'un rond d'onde dans une flaque.
const CUVETTES: Array = [                                    # Les 6 formes irrégulières (chacune faite de petits lobes [cx, cy, rx, ry]) :
	[[9.6, 7.0, 7.0, 4.1], [15.4, 6.0, 4.9, 3.2]],           # forme 0 : haricot asymétrique étiré vers la droite,
	[[12.8, 6.6, 6.1, 4.1], [7.8, 7.6, 4.1, 3.0]],           # forme 1 : petite flaque ramassée avec une bosse à gauche,
	[[7.8, 6.2, 5.1, 3.2], [12.2, 7.3, 6.2, 3.8], [16.8, 6.4, 4.1, 2.9]],   # forme 2 : flaque allongée et sinueuse,
	[[9.6, 6.8, 5.9, 3.8], [18.2, 7.8, 2.9, 2.2]],           # forme 3 : flaque moyenne accompagnée d'une gouttelette à côté,
	[[11.8, 7.5, 6.4, 3.6], [9.2, 5.2, 4.6, 3.0], [16.0, 7.0, 4.0, 2.8]],   # forme 4 : tache irrégulière en trèfle aplati,
	[[11.5, 6.5, 5.3, 3.4], [14.5, 7.7, 3.7, 2.6]],          # forme 5 : petite flaque discrète cabossée.
]                                                            # Fin des 6 formes de cuvettes.

# ------------------------------------------------------------------ IMAGES PARTAGÉES PAR TOUTES LES CARTES
static var _textures_formes: Array = []                      # Les textures précalculées : _textures_formes[gabarit][forme][stade] (fabriquées une fois).

# ------------------------------------------------------------------ ÉTAT PROPRE À CETTE CARTE
var zone: Zone = null                                        # La carte (Zone) à laquelle ce nœud de flaques est attaché.
var flaques: Array[Dictionary] = []                          # Les flaques présentes : {"case", "centre", "forme", "gabarit", "categorie", "sol", "taille", "duree_sechage"}.
var ronds: Array[Dictionary] = []                            # Les ronds de gouttes en cours : {"ou", "case", "age", "grande"}.
var nb_ronds_crees: int = 0                                  # Nombre total de ronds créés depuis l'arrivée (pratique pour les tests).
var hasard: RandomNumberGenerator = RandomNumberGenerator.new()   # Générateur aléatoire à graine fixe pour un rendu reproductible.
var _cases_terre: Array[Vector2i] = []                       # Liste triée des cases de terre où une flaque a le droit d'apparaître.
var _ensemble_terre: Dictionary = {}                         # Même liste en dictionnaire (case -> true) pour vérifier vite une case de terre.
var _cases_herbe_rase: Array[Vector2i] = []                  # Liste triée des cases d'herbe rase libre où quelques flaques peuvent apparaître.
var _ensemble_herbe_rase: Dictionary = {}                    # Même liste en dictionnaire (case -> true) pour vérifier vite une case d'herbe rase.
var _par_case: Dictionary = {}                               # Accès rapide aux cases ayant déjà une flaque (case -> Dictionary).
var _a_recenser: bool = true                                 # Vrai quand il faut (re)calculer la liste des cases de terre libres.
var _avant_apparition: float = 0.9                           # Secondes de pluie restantes avant la naissance de la prochaine flaque.
var _avant_rond: float = 0.15                                # Secondes de pluie restantes avant le prochain rond de goutte.
var _derniere_heure_totale: float = -1.0                     # Dernier temps lu sur l'Horloge (en heures cumulées depuis le jour 0).


# ------------------------------------------------------------------ FABRICATION DES IMAGES PIXEL ART

# Renvoie la texture pixel art correspondant à un numéro de forme (0 à 5), un stade (0 à 4) et un gabarit (0 à 2).
static func texture_flaque(forme: int, stade: int, gabarit: int = 1) -> Texture2D:   # Choisit l'image d'une flaque selon sa taille, sa forme et son remplissage.
	if _textures_formes.is_empty():                          # Si les petites images n'ont pas encore été fabriquées :
		_fabriquer_textures()                                # on les construit toutes une seule fois en mémoire.
	var g: int = clampi(gabarit, 0, GABARITS.size() - 1)     # On garde le gabarit entre 0 (petite) et 2 (grande).
	var f: int = posmod(forme, CUVETTES.size())              # On ramène le numéro de forme dans les bornes valides.
	var s: int = clampi(stade, 0, NB_STADES - 1)             # On garde le stade entre 0 (minuscule) et 4 (pleine).
	var par_forme: Array = _textures_formes[g]               # Les 6 formes pour ce gabarit de taille.
	var par_stade: Array = par_forme[f]                      # Les 5 stades de cette forme.
	return par_stade[s] as Texture2D                         # La texture prête à dessiner.


# Renvoie le stade visuel (0 à NB_STADES - 1) correspondant à une taille comprise entre 0 et 1.
static func stade_taille(taille: float) -> int:   # Convertit une taille (0 à 1) en numéro de stade (0 à 4).
	return clampi(int(floorf(clampf(taille, 0.0, 0.999) * float(NB_STADES))), 0, NB_STADES - 1)   # Découpe régulière en 5 paliers.


# Fabrique une seule fois les textures pixel art des 3 gabarits, 6 formes et 5 stades.
static func _fabriquer_textures() -> void:   # Génère une seule fois toutes les petites images des flaques.
	_textures_formes.clear()                                 # On repart d'une liste propre.
	for gabarit_info: Dictionary in GABARITS:                # Pour chacun des 3 gabarits (petite, moyenne, grande) :
		var larg: int = int(gabarit_info["largeur"])         # largeur de l'image pour ce gabarit,
		var haut: int = int(gabarit_info["hauteur"])         # hauteur de l'image pour ce gabarit,
		var echelle: float = float(gabarit_info["echelle"])  # facteur d'agrandissement ou de réduction de la cuvette,
		var formes_du_gabarit: Array = []                    # liste des 6 formes pour ce gabarit,
		for index_forme: int in CUVETTES.size():             # pour chacune des 6 formes irrégulières :
			var lobes_base: Array = CUVETTES[index_forme]    # on récupère les lobes de référence,
			var lobes: Array = _adapter_lobes(lobes_base, larg, haut, echelle)   # on les met à l'échelle de ce gabarit,
			var stades: Array[Texture2D] = []                # la liste des 5 images de cette forme,
			for stade: int in NB_STADES:                     # du plus petit stade (0) au plus grand (4) :
				stades.append(_image_cuvette(lobes, SEUILS_STADES[stade], larg, haut))   # on peint l'image de ce niveau d'eau.
			formes_du_gabarit.append(stades)                 # On range les 5 images de cette forme.
		_textures_formes.append(formes_du_gabarit)           # On range ce gabarit complet.


# Met à l'échelle les lobes d'une cuvette de référence (24x14) pour un gabarit de taille donné.
static func _adapter_lobes(lobes: Array, larg: int, haut: int, echelle: float) -> Array:   # Adapte une forme aux dimensions d'un gabarit.
	var adaptes: Array = []                                  # Liste des nouveaux lobes mis à l'échelle.
	var demi_ref: Vector2 = Vector2(float(LARGEUR_IMAGE), float(HAUTEUR_IMAGE)) * 0.5   # Milieu de l'image de référence.
	var demi_cible: Vector2 = Vector2(float(larg), float(haut)) * 0.5                   # Milieu de l'image cible.
	for lobe: Array in lobes:                                # Pour chaque lobe [cx, cy, rx, ry] :
		var cx: float = demi_cible.x + (float(lobe[0]) - demi_ref.x) * echelle   # centre X mis à l'échelle autour du milieu,
		var cy: float = demi_cible.y + (float(lobe[1]) - demi_ref.y) * echelle   # centre Y mis à l'échelle autour du milieu,
		var rx: float = float(lobe[2]) * echelle             # rayon horizontal mis à l'échelle,
		var ry: float = float(lobe[3]) * echelle             # rayon vertical mis à l'échelle.
		adaptes.append([cx, cy, rx, ry])                     # On ajoute le lobe adapté.
	return adaptes                                           # Tous les lobes prêts pour la cuvette.


# Peint une petite image de la cuvette remplie jusqu'au seuil donné, avec rebord et léger reflet.
static func _image_cuvette(lobes: Array, seuil: float, larg: int, haut: int) -> Texture2D:   # Dessine une image pour un niveau d'eau donné.
	var img: Image = Image.create_empty(larg, haut, false, Image.FORMAT_RGBA8)   # Petite image transparente aux dimensions du gabarit.
	var eau: Dictionary = {}                                 # Retient quels pixels (Vector2i) sont remplis d'eau.
	var plus_profond: Vector2i = Vector2i(larg / 2, haut / 2)   # Position du point le plus creux.
	var max_prof: float = -1.0                               # Plus grande profondeur trouvée dans la cuvette.
	for y: int in haut:                                      # Pour chaque ligne de pixels de la petite image :
		for x: int in larg:                                  # pour chaque colonne de pixels :
			var prof: float = _profondeur_cuvette(lobes, x, y)   # on calcule la profondeur de la cuvette ici.
			if prof > max_prof:                              # Si ce pixel est le plus profond vu jusqu'ici :
				max_prof = prof                              # on retient cette profondeur maximale,
				plus_profond = Vector2i(x, y)                # et sa position (garantit au moins un pixel au stade 0).
			if prof >= seuil:                                # Si l'eau atteint ce pixel à ce stade :
				eau[Vector2i(x, y)] = true                   # on marque le pixel comme rempli d'eau.
	if eau.is_empty():                                       # Sécurité pour une toute fin de séchage :
		eau[plus_profond] = true                             # le creux central garde au moins un pixel visible.
	var interieurs: Array[Vector2i] = []                     # Liste des pixels d'eau entourés d'eau des 4 côtés.
	for p: Vector2i in eau:                                  # On colorie d'abord l'eau et son rebord supérieur :
		var en_haut_sec: bool = not eau.has(p + Vector2i(0, -1))   # Vrai si le pixel juste au-dessus est la terre sèche.
		img.set_pixel(p.x, p.y, COULEUR_BORD if en_haut_sec else COULEUR_EAU)   # Rebord humide en haut, eau claire ailleurs.
		if not en_haut_sec and eau.has(p + Vector2i(0, 1)) and eau.has(p + Vector2i(-1, 0)) and eau.has(p + Vector2i(1, 0)):   # Entouré d'eau :
			interieurs.append(p)                             # ce pixel peut accueillir le reflet du ciel.
	if not interieurs.is_empty():                            # Si la flaque est assez grande pour avoir un cœur intérieur :
		interieurs.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a.y * 2 + a.x) < (b.y * 2 + b.x))   # On cherche le haut-gauche.
		var r1: Vector2i = interieurs[0]                     # Le premier pixel du léger reflet clair.
		img.set_pixel(r1.x, r1.y, COULEUR_REFLET)            # On pose l'éclat principal du reflet.
		if interieurs.has(r1 + Vector2i(1, 0)):              # S'il y a de l'eau intérieure juste à sa droite :
			img.set_pixel(r1.x + 1, r1.y, Color(COULEUR_REFLET, COULEUR_REFLET.a * 0.88))   # on étire le reflet d'un 2e pixel.
		if interieurs.has(r1 + Vector2i(2, 0)):              # Et sur les flaques bien ouvertes :
			img.set_pixel(r1.x + 2, r1.y, Color(COULEUR_REFLET, COULEUR_REFLET.a * 0.65))   # un 3e pixel plus doux finit le reflet.
		if interieurs.has(r1 + Vector2i(-1, 1)):             # Si le bord s'arrondit vers le bas-gauche :
			img.set_pixel(r1.x - 1, r1.y + 1, Color(COULEUR_REFLET, COULEUR_REFLET.a * 0.60))   # une petite courbe suit la flaque.
	elif eau.size() >= 3:                                    # Sur une toute petite flaque sans cœur intérieur :
		for p: Vector2i in eau:                              # on cherche un pixel qui n'est pas sur le rebord du haut :
			if eau.has(p + Vector2i(0, -1)):                 # trouvé sous le rebord :
				img.set_pixel(p.x, p.y, Color(COULEUR_REFLET, 0.46))   # un seul petit point de reflet discret,
				break                                        # et on s'arrête là.
	return ImageTexture.create_from_image(img)               # On transforme l'image en texture prête pour l'écran.


# Calcule la profondeur (de 0 à 1) d'une cuvette en un pixel (x, y) à partir de ses lobes elliptiques.
static func _profondeur_cuvette(lobes: Array, x: int, y: int) -> float:   # Profondeur (0 à 1) de la cuvette en ce pixel.
	var meilleure: float = 0.0                               # La plus forte profondeur donnée par l'un des lobes.
	for lobe: Array in lobes:                                # Pour chaque petit lobe [cx, cy, rx, ry] :
		var dx: float = (float(x) - float(lobe[0])) / float(lobe[2])   # écart horizontal normalisé par le rayon X,
		var dy: float = (float(y) - float(lobe[1])) / float(lobe[3])   # écart vertical normalisé par le rayon Y,
		var d: float = sqrt(dx * dx + dy * dy)               # distance elliptique au centre du lobe.
		meilleure = maxf(meilleure, clampf(1.0 - d, 0.0, 1.0))   # On garde le creux le plus marqué en ce pixel.
	return meilleure                                         # Profondeur finale entre 0 (hors cuvette) et 1 (fond).


# ------------------------------------------------------------------ CYCLE DE VIE DU NŒUD

func _init() -> void:   # Réglages de base à la création du nœud Flaques.
	name = "Flaques"                                         # Nom fixe pour le retrouver facilement dans la Zone et les tests.
	z_index = Z_FLAQUES                                      # Dessiné juste au-dessus du sol, sous les ombres et les personnages.
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST       # Pixels bien nets (aucun flou sur le pixel art).
	hasard.seed = 5151                                       # Graine fixe pour un placement naturel et reproductible.


func _ready() -> void:   # Branchement sur la Zone parente et lecture de l'heure initiale.
	zone = get_parent() as Zone                              # La carte est le parent direct du nœud Flaques.
	if zone != null:                                         # Si on est bien attaché à une Zone :
		zone.child_entered_tree.connect(_marquer_recensement)   # un décor ou bâtiment ajouté relancera le tri des cases,
		zone.child_exiting_tree.connect(_marquer_recensement)   # un décor retiré relancera aussi le tri des cases.
	_derniere_heure_totale = _heure_totale()                 # On note l'heure de départ sur l'Horloge du jeu.
	_avant_apparition = hasard.randf_range(INTERVALLE_APPARITION.x, INTERVALLE_APPARITION.y)   # Délai avant la 1re flaque.
	_avant_rond = hasard.randf_range(INTERVALLE_ROND.x, INTERVALLE_ROND.y)   # Délai avant la 1re goutte dans une flaque.
	maj_shader_eau()                                         # Transmet les ponts et la pluie initiale au shader d'eau.


func _process(delta: float) -> void:   # À chaque image : apparition sous la pluie, ronds de gouttes ou séchage.
	if _a_recenser:                                          # Si la carte vient d'être construite ou modifiée :
		recenser_cases()                                     # on met à jour la liste des cases de terre autorisées.
	_maj_pluie_shader_eau()                                  # Met à jour les ronds de pluie sur le calque Eau.
	var maintenant: float = _heure_totale()                  # L'heure cumulée actuelle lue sur Horloge.
	var heures_ecoulees: float = maintenant - _derniere_heure_totale   # Combien d'heures de jeu ont passé depuis la dernière image.
	if heures_ecoulees < 0.0:                                # Si l'horloge a été reculée manuellement (ex : réglage d'heure) :
		heures_ecoulees = 0.0                                # on ne remonte pas le temps des flaques.
	_derniere_heure_totale = maintenant                      # On retient cette heure pour l'image suivante.
	if zone != null and not zone.exterieur:                  # Dans un intérieur (maison, moulin...) :
		if not flaques.is_empty() or not ronds.is_empty():   # s'il restait quoi que ce soit en mémoire :
			flaques.clear()                                  # on vide les flaques,
			_par_case.clear()                                # on vide l'index des cases,
			ronds.clear()                                    # on vide les ronds,
			queue_redraw()                                   # et on efface le dessin.
		return                                               # Rien d'autre à faire à l'intérieur.
	var change: bool = false                                 # Indique s'il faudra redessiner à cette image.
	if il_pleut_ici():                                       # S'IL PLEUT DEHORS SUR CETTE CARTE :
		var secondes_pluie: float = maxf(delta, heures_ecoulees * 60.0)   # Avance en temps réel, ou plus si l'Horloge a sauté.
		if _maj_pluie(secondes_pluie):                       # Les flaques naissent petit à petit et grandissent :
			change = true                                    # le dessin des flaques a évolué.
		if _maj_ronds(delta, true):                          # Des gouttes tombent dans les flaques et y font des ronds :
			change = true                                    # les ronds ont bougé.
	else:                                                    # S'IL NE PLEUT PLUS :
		if _maj_sechage(heures_ecoulees):                    # Les flaques rétrécissent en 1 à 2 h de jeu puis disparaissent :
			change = true                                    # leur taille ou leur nombre a changé.
		if _maj_ronds(delta, false):                         # Les derniers ronds en cours s'achèvent sans en créer d'autres :
			change = true                                    # un rond de fin de pluie s'est estompé.
	if change:                                               # Seulement quand quelque chose a changé à l'écran :
		queue_redraw()                                       # on demande à Godot de redessiner les flaques.


func _draw() -> void:   # Dessine toutes les flaques au sol et les ronds de gouttes en cours.
	if (zone != null and not zone.exterieur) or (flaques.is_empty() and ronds.is_empty()):   # Dedans ou rien à montrer :
		return                                               # on ne dessine rien.
	for flaque: Dictionary in flaques:                       # Pour chaque flaque présente sur les chemins ou l'herbe rase :
		var taille: float = float(flaque["taille"])          # son remplissage actuel (entre 0 et 1),
		var stade: int = stade_taille(taille)                # son stade pixel art (0 = minuscule, 4 = pleine),
		var gabarit: int = int(flaque.get("gabarit", 1))     # son gabarit de taille (0 = petite, 1 = moyenne, 2 = grande),
		var tex: Texture2D = texture_flaque(int(flaque["forme"]), stade, gabarit)   # sa petite image correspondante,
		var demi: Vector2 = tex.get_size() * 0.5             # demi-taille exacte de cette image pour la centrer,
		var coin: Vector2 = ((flaque["centre"] as Vector2) - demi).floor()   # posée sur un pixel entier exact,
		var fondu_fin: float = clampf(taille / 0.14, 0.35, 1.0)   # léger adoucissement juste avant de s'évaporer tout à fait.
		draw_texture(tex, coin, Color(1.0, 1.0, 1.0, fondu_fin))   # On dessine la flaque semi-transparente avec son reflet.
	for rond: Dictionary in ronds:                           # Par-dessus les flaques, chaque rond de goutte en cours :
		_dessiner_rond(rond)                                 # on dessine son petit anneau ovale en pixel art.


# ------------------------------------------------------------------ MÉTÉO ET RECENSEMENT DES CASES

# Renvoie le nom du temps actuel dehors sur cette carte ("clair", "nuageux", "pluie", "brouillard", "orage", ou "").
func temps_ici() -> String:   # Lit le temps actuel sur la Zone ou son nœud Meteo.
	if zone == null or not zone.exterieur:                   # Sans carte ou dans un intérieur :
		return ""                                            # pas de météo extérieure.
	if zone.meteo != "":                                     # Si la carte déclare un lieu météo ("village", "champs"...) :
		return Meteo.temps_actuel(zone.meteo)                # on lit directement Meteo.temps_actuel pour ce lieu.
	var noeud_meteo: Meteo = zone.get_node_or_null("Meteo") as Meteo   # Sinon, s'il y a quand même un nœud Meteo enfant :
	if noeud_meteo != null:                                  # on lit le temps de son lieu :
		return Meteo.temps_actuel(noeud_meteo.lieu)          # renvoie le temps actuel (ou forcé).
	return "clair"                                           # Carte sans nœud Meteo : beau temps par défaut.


# Vrai s'il pleut actuellement dehors sur la carte où se trouve ce nœud (via Meteo.pluie_sur / Meteo.il_pleut).
func il_pleut_ici() -> bool:   # Indique s'il pleut dehors sur cette carte.
	if zone == null or not zone.exterieur:                   # Sans carte ou dans un intérieur :
		return false                                         # il ne pleut jamais à l'intérieur.
	if zone.meteo != "":                                     # Si la carte déclare un lieu météo ("village", "champs"...) :
		return Meteo.pluie_sur(zone)                         # on utilise directement Meteo.pluie_sur(zone).
	var noeud_meteo: Meteo = zone.get_node_or_null("Meteo") as Meteo   # Sinon, s'il y a quand même un nœud Meteo enfant :
	if noeud_meteo != null:                                  # on regarde le lieu porté par ce nœud Meteo :
		return Meteo.il_pleut(noeud_meteo.lieu)              # vrai s'il y pleut (pluie ou orage).
	return false                                             # Carte sans aucune météo : pas de pluie.


# Calcule le multiplicateur de vitesse de séchage selon la météo et le moment (jour / nuit), 0 s'il pleut.
func vitesse_sechage() -> float:   # Renvoie la vitesse relative d'évaporation (1,0 = soleil de jour).
	if il_pleut_ici():                                       # S'il repleut ou s'il y a de l'orage :
		return 0.0                                           # arrêt complet du séchage.
	var temps: String = temps_ici()                          # On lit le temps actuel sur cette carte.
	var facteur_meteo: float = float(FACTEURS_SECHAGE.get(temps, 1.0))   # Coefficient lié au temps (clair, nuageux, brouillard).
	if facteur_meteo <= 0.0:                                 # Sécurité si un temps pluvieux passe ici :
		return 0.0                                           # aucun séchage.
	var facteur_moment: float = FACTEUR_SECHAGE_NUIT if Horloge.est_nuit() else 1.0   # La nuit sèche plus lentement que le jour.
	return facteur_meteo * facteur_moment                    # Vitesse finale combinant météo et jour/nuit.


# Renvoie la liste des cases de terre libre où des flaques peuvent se former.
func cases_terre() -> Array[Vector2i]:   # Donne la liste des cases de terre autorisées.
	if _a_recenser:                                          # Si le recensement n'a pas encore été fait :
		recenser_cases()                                     # on le lance tout de suite.
	return _cases_terre                                      # On renvoie les cases de terre éligibles.


# Renvoie la liste des cases d'herbe rase libre où quelques flaques peuvent se former.
func cases_herbe_rase() -> Array[Vector2i]:   # Donne la liste des cases d'herbe rase autorisées.
	if _a_recenser:                                          # Si le recensement n'a pas encore été fait :
		recenser_cases()                                     # on le lance tout de suite.
	return _cases_herbe_rase                                 # On renvoie les cases d'herbe rase éligibles.


# Vrai si cette case est une case de terre libre autorisée.
func est_sur_terre(c: Vector2i) -> bool:   # Vérifie si une case appartient aux terres libres autorisées.
	if _a_recenser:                                          # Si la liste des cases n'est pas à jour :
		recenser_cases()                                     # on la calcule d'abord.
	return _ensemble_terre.has(c)                            # Vrai uniquement pour la pleine terre libre.


# Vrai si cette case est une case d'herbe rase libre autorisée.
func est_sur_herbe_rase(c: Vector2i) -> bool:   # Vérifie si une case appartient à l'herbe rase libre autorisée.
	if _a_recenser:                                          # Si la liste des cases n'est pas à jour :
		recenser_cases()                                     # on la calcule d'abord.
	return _ensemble_herbe_rase.has(c)                       # Vrai uniquement pour l'herbe rase libre.


# Vrai si cette case a le droit de recevoir une flaque (terre libre ou herbe rase libre, jamais herbe haute, eau, pont, maison ni objet).
func case_autorisee(c: Vector2i) -> bool:   # Vérifie si une case peut accueillir une flaque.
	if _a_recenser:                                          # Si la liste des cases n'est pas à jour :
		recenser_cases()                                     # on la calcule d'abord.
	return _ensemble_terre.has(c) or _ensemble_herbe_rase.has(c)   # Vrai sur terre libre ou herbe rase libre.


# Vrai s'il existe en ce moment une flaque sur la case donnée.
func a_flaque(c: Vector2i) -> bool:   # Indique si une flaque est présente sur cette case.
	return _par_case.has(c)                                  # Recherche immédiate dans l'index par case.


# Nombre maximal de flaques pouvant exister en même temps sur cette carte.
func nb_max_flaques() -> int:   # Calcule le plafond de flaques simultanées sur la carte.
	if _a_recenser:                                          # On s'assure d'avoir compté les cases éligibles :
		recenser_cases()                                     # recensement fait si besoin.
	if _cases_terre.is_empty():                              # S'il n'y a aucune case de terre sur la carte :
		if _cases_herbe_rase.is_empty():                     # et aucune herbe rase non plus :
			return 0                                         # aucune flaque possible.
		return maxi(1, roundi(float(_cases_herbe_rase.size()) * 0.04))   # Sinon quelques rares flaques sur l'herbe rase.
	return maxi(1, roundi(float(_cases_terre.size()) * PROPORTION_MAX))   # Plafond proportionnel aux chemins de terre.


# Parcourt la Zone pour trouver les cases de terre et d'herbe rase libres dehors et exclure eau, herbe haute, ponts, maisons et objets.
func recenser_cases() -> void:   # Met à jour les listes des cases autorisées de la Zone.
	_a_recenser = false                                      # Le recensement est maintenant à jour.
	_cases_terre.clear()                                     # On vide l'ancienne liste des cases de terre.
	_ensemble_terre.clear()                                  # On vide l'ancien index des cases de terre.
	_cases_herbe_rase.clear()                                # On vide l'ancienne liste des cases d'herbe rase.
	_ensemble_herbe_rase.clear()                             # On vide l'ancien index des cases d'herbe rase.
	if zone == null or not zone.exterieur:                   # Pas de carte, ou carte d'intérieur :
		flaques.clear()                                      # aucune flaque n'est gardée,
		_par_case.clear()                                    # l'index des flaques est vidé,
		return                                               # terminé.
	var bords: Rect2i = zone.bords_en_cases()                # Limites de la carte en cases.
	var interdites: Dictionary = _cases_interdites()         # Toutes les cases exclues (eau, herbe haute, ponts, maisons, objets).
	var couche_sol: TileMapLayer = null                      # On retient le calque Sol pour repérer ensuite l'herbe rase libre.
	var couvertes_dessus: Dictionary = {}                    # Cases déjà peintes par un autre calque que Sol (bords de chemin, labour...).
	for enfant: Node in zone.get_children():                 # On inspecte chaque calque de tuiles de la Zone :
		if not (enfant is TileMapLayer) or not enfant.is_inside_tree() or enfant.is_queued_for_deletion():   # Pas un calque actif :
			continue                                         # on passe au suivant.
		var couche: TileMapLayer = enfant as TileMapLayer    # Le calque de tuiles à examiner.
		if couche.name == "Sol":                             # Si c'est le calque de fond (herbe rase) :
			couche_sol = couche                              # on le garde pour la passe herbe rase ci-dessous.
		if couche == zone.obstacles or couche.name in ["Obstacles", "Eau", "HerbeHaute"]:   # Calques jamais valides :
			continue                                         # on les ignore.
		for c: Vector2i in couche.get_used_cells():          # Pour chaque case peinte sur ce calque :
			if couche.name != "Sol":                         # Toute tuile posée au-dessus du Sol (même un bord de chemin) :
				couvertes_dessus[c] = true                   # empêche de considérer cette case comme de l'herbe rase pure.
			if not bords.has_point(c) or interdites.has(c) or _ensemble_terre.has(c):   # Hors carte, interdite ou déjà notée :
				continue                                     # on passe.
			if _est_tuile_terre(couche.get_cell_atlas_coords(c)):   # Si la tuile est bien une case pleine de terre/chemin :
				_ensemble_terre[c] = true                    # on autorise cette case de terre,
				_cases_terre.append(c)                       # et on l'ajoute à la liste.
	if couche_sol != null:                                   # Si la carte possède un calque Sol :
		for c: Vector2i in couche_sol.get_used_cells():      # on parcourt toutes ses cases :
			if not bords.has_point(c) or interdites.has(c) or _ensemble_terre.has(c) or couvertes_dessus.has(c):   # Déjà prise ou recouverte :
				continue                                     # on passe.
			if couche_sol.get_cell_atlas_coords(c) in VARIANTES_HERBE_RASE:   # Si c'est bien de l'herbe rase :
				_ensemble_herbe_rase[c] = true               # on autorise cette case d'herbe rase,
				_cases_herbe_rase.append(c)                  # et on l'ajoute à la liste.
	_cases_terre.sort()                                      # Tri fixe pour que le hasard à graine donne toujours le même ordre.
	_cases_herbe_rase.sort()                                 # Tri fixe pour les cases d'herbe rase aussi.
	var gardees: Array[Dictionary] = []                      # On vérifie les flaques déjà présentes :
	_par_case.clear()                                        # on reconstruit l'index des flaques actives,
	for flaque: Dictionary in flaques:                       # pour chaque flaque existante :
		var c: Vector2i = flaque["case"]                     # sa case sur la carte,
		if _ensemble_terre.has(c) or _ensemble_herbe_rase.has(c):   # si la case est toujours libre et autorisée :
			gardees.append(flaque)                           # on garde la flaque,
			_par_case[c] = flaque                            # et on la remet dans l'index.
	flaques = gardees                                        # Les flaques recouvertes par un nouvel objet ont été retirées.
	maj_shader_eau()                                         # Met à jour les zones de ponts/pontons sur le shader d'eau.


# Ajoute un rond d'éclaboussure dans une flaque lorsqu'un personnage marche dedans.
func eclabousser_pas(c: Vector2i, ou: Vector2) -> void:
	if not _par_case.has(c):                                 # Pas de flaque sur cette case : rien à faire.
		return
	ronds.append({"ou": ou.floor(), "case": c, "age": 0.0, "grande": true})   # Rond centré sur le pas.
	nb_ronds_crees += 1
	queue_redraw()


# Transmet au shader du calque Eau les rectangles des piles/arches de ponts et pontons + l'intensité de pluie.
func maj_shader_eau() -> void:
	if zone == null:
		return
	var eau := zone.get_node_or_null("Eau") as TileMapLayer
	if eau == null or not (eau.material is ShaderMaterial):
		return
	var mat := eau.material as ShaderMaterial
	var zones: Array[Vector4] = []                           # Jusqu'à 4 ponts/pontons transmis au shader.
	for enfant in zone.get_children():
		if enfant is Pont:
			var p := enfant as Pont
			var y_eau := p.global_position.y + float((p.rangee + p.largeur) * CASE)   # Ligne d'eau juste sous l'arche avant du pont.
			zones.append(Vector4(float(p.debut * CASE), y_eau - 8.0, float((p.fin + 1) * CASE), y_eau + 8.0))
		elif enfant is Decor and (enfant as Decor).type == "ponton":
			var d := enfant as Decor
			zones.append(Vector4(d.global_position.x, d.global_position.y - 12.0, d.global_position.x + 96.0, d.global_position.y + 6.0))
	var compte := mini(zones.size(), 4)                      # Nombre réel de ponts/pontons avant remplissage.
	while zones.size() < 4:                                  # Complète le tableau fixe à 4 éléments.
		zones.append(Vector4.ZERO)
	mat.set_shader_parameter("zones_ponts", zones.slice(0, 4))
	mat.set_shader_parameter("nb_ponts", compte)
	_maj_pluie_shader_eau()


# Met à jour uniquement le paramètre de pluie du shader d'eau (0 par temps sec, > 0 sous la pluie).
func _maj_pluie_shader_eau() -> void:
	if zone == null:
		return
	var eau := zone.get_node_or_null("Eau") as TileMapLayer
	if eau == null or not (eau.material is ShaderMaterial):
		return
	var intensite := 0.0
	if il_pleut_ici():                                       # Suit le fondu de Meteo si disponible, sinon 1,0.
		var noeud_meteo := zone.get_node_or_null("Meteo") as Meteo
		intensite = clampf(float(noeud_meteo.actuel.get("pluie", 1.0)), 0.0, 1.8) if noeud_meteo != null else 1.0
	(eau.material as ShaderMaterial).set_shader_parameter("intensite_pluie", intensite)


# ------------------------------------------------------------------ CALCULS INTERNES (TERRAIN, PLUIE, SÉCHAGE, RONDS)

# Appelé quand un enfant entre ou sort de la Zone : demande un nouveau recensement à la prochaine image.
func _marquer_recensement(_noeud: Node) -> void:   # Demande un recalcul des cases au prochain tour.
	_a_recenser = true                                       # Sera recalculé au prochain besoin.


# Rassemble toutes les cases où une flaque est interdite : obstacles, eau, herbe haute, ponts, maisons et objets.
func _cases_interdites() -> Dictionary:   # Liste toutes les cases exclues de la carte.
	var interdites: Dictionary = {}                          # Dictionnaire (Vector2i -> true) des cases refusées.
	if zone.obstacles != null:                               # S'il y a un calque d'obstacles :
		for c: Vector2i in zone.obstacles.get_used_cells():  # chaque obstacle posé dessus :
			interdites[c] = true                             # interdit les flaques.
	for c_occ: Variant in zone.occupants:                    # Parmi les cases occupées enregistrées dans la Zone :
		var qui: Variant = zone.occupants[c_occ]             # qui occupe cette case ?
		if qui != null and not (qui is Personnage) and not (qui is Animal):   # Tout sauf un personnage ou animal qui marche :
			interdites[c_occ as Vector2i] = true             # bloque les flaques (eau bloquée, bâtiment, décor...).
	for enfant: Node in zone.get_children():                 # On parcourt tous les nœuds enfants de la Zone :
		if not enfant.is_inside_tree() or enfant.is_queued_for_deletion():   # Nœud en train de partir :
			continue                                         # on l'ignore.
		if enfant is TileMapLayer:                           # Si c'est un calque de tuiles :
			var couche: TileMapLayer = enfant as TileMapLayer   # on le lit comme TileMapLayer,
			_marquer_calque_interdit(couche, interdites)     # et on exclut ses cases d'eau ou d'herbe haute.
		elif enfant is Maison:                               # Si c'est une maison :
			var maison: Maison = enfant as Maison            # on récupère ses cases de bâtiment,
			for c: Vector2i in maison.cases_bloquees():      # chaque case couverte par la maison :
				interdites[c] = true                         # ne peut pas avoir de flaque.
		elif enfant is Pont:                                 # Si c'est un pont :
			var pont: Pont = enfant as Pont                  # on exclut à la fois le tablier où l'on marche :
			for c: Vector2i in pont.cases_tablier():         # chaque case de planches du pont :
				interdites[c] = true                         # pas de flaque sur un pont,
			for c: Vector2i in pont.cases_rambardes():       # et chaque case couverte par ses rambardes :
				interdites[c] = true                         # pas de flaque sous les rambardes non plus.
		elif enfant is Decor and not (enfant is Animal):     # Si c'est un objet de décor (arbre, banc, caisse, autel, tapis, objet au sol...) :
			var decor: Decor = enfant as Decor               # (les animaux qui bougent sont exclus de ce test)
			for c: Vector2i in decor.cases_couvertes():      # toutes les cases couvertes par l'objet (même plat) :
				interdites[c] = true                         # sont interdites aux flaques,
			for c: Vector2i in decor.cases_bloquees():       # ainsi que ses cases bloquées :
				interdites[c] = true                         # interdites aussi.
	return interdites                                        # Toutes les exclusions sont prêtes.


# Ajoute au dictionnaire les cases d'eau ou d'herbe haute présentes sur un calque de tuiles.
func _marquer_calque_interdit(couche: TileMapLayer, interdites: Dictionary) -> void:   # Exclut l'eau et l'herbe haute d'un calque.
	var est_calque_eau: bool = couche.name == "Eau"          # Le calque s'appelle explicitement « Eau ».
	var est_calque_herbe: bool = couche.name == "HerbeHaute" # Le calque s'appelle explicitement « HerbeHaute ».
	var verif_herbe: bool = couche.name != "Sol"             # Sur « Sol », la tuile (22, 3) est l'herbe rase de fond, pas l'herbe haute.
	for c: Vector2i in couche.get_used_cells():              # Pour chaque case peinte de ce calque :
		if est_calque_eau or est_calque_herbe:               # Si tout le calque est de l'eau ou de l'herbe haute :
			interdites[c] = true                             # la case est tout de suite exclue,
			continue                                         # on passe à la case suivante.
		var tuile: Vector2i = couche.get_cell_atlas_coords(c)   # Sinon on regarde quelle tuile d'atlas est peinte :
		if BLOC_EAU.has_point(tuile) or (verif_herbe and BLOC_HERBE_HAUTE.has_point(tuile)):   # tuile d'eau ou d'herbe haute :
			interdites[c] = true                             # la case est exclue.


# Vrai si les coordonnées d'atlas désignent une tuile de pleine terre (chemin ou terre labourée, sans bord d'herbe).
static func _est_tuile_terre(tuile: Vector2i) -> bool:   # Reconnaît une tuile pleine de terre ou de chemin.
	if BLOC_TERRE.has_point(tuile):                          # Tuile dans le bloc des chemins de terre claire :
		return (tuile - Terrain.TERRE) in TUILES_PLEINE_TERRE   # vrai si c'est une case entièrement en terre.
	if BLOC_TERRE_SOMBRE.has_point(tuile):                   # Tuile dans le bloc de terre sombre / labourée :
		return (tuile - Terrain.TERRE_SOMBRE) in TUILES_PLEINE_TERRE   # vrai si c'est une case entièrement en terre.
	return false                                             # Toute autre tuile (herbe, pierre, eau...) : non.


# L'heure totale cumulée sur l'Horloge (en heures de jeu depuis le jour 0), sans saut au passage de minuit.
static func _heure_totale() -> float:   # Convertit le jour et l'heure de l'Horloge en heures cumulées.
	return float(Horloge.jour) * 24.0 + Horloge.heure        # 1 jour = 24 heures + l'heure actuelle dans la journée.


# Pendant la pluie : fait grandir les flaques existantes et en fait naître de nouvelles petit à petit.
func _maj_pluie(secondes: float) -> bool:   # Fait apparaître et grossir les flaques sous la pluie.
	if secondes <= 0.0 or (_cases_terre.is_empty() and _cases_herbe_rase.is_empty()):   # Pas de temps ou aucune case libre :
		return false                                         # rien ne change.
	var change: bool = false                                 # Notera si au moins une flaque est née ou a grandi.
	var gain: float = secondes / DUREE_CROISSANCE            # De combien chaque flaque se remplit pendant ce laps de temps.
	for flaque: Dictionary in flaques:                       # Pour chaque flaque déjà au sol :
		var avant: float = float(flaque["taille"])           # son remplissage avant cette image,
		if avant < 1.0:                                      # si elle n'a pas encore atteint sa pleine taille :
			flaque["taille"] = minf(1.0, avant + gain)       # elle grandit un peu sous la pluie,
			change = true                                    # il faudra redessiner.
	var max_voulu: int = nb_max_flaques()                    # Nombre maximal de flaques souhaité sur la carte.
	_avant_apparition -= secondes                            # Le compte à rebours avant la prochaine flaque diminue.
	while _avant_apparition <= 0.0 and flaques.size() < max_voulu:   # Tant qu'une nouvelle flaque doit naître :
		_avant_apparition += hasard.randf_range(INTERVALLE_APPARITION.x, INTERVALLE_APPARITION.y)   # délai suivant,
		if _creer_flaque():                                  # on pose une nouvelle petite flaque sur une case libre :
			change = true                                    # une flaque est apparue.
		else:                                                # Plus aucune case disponible :
			break                                            # on arrête d'en chercher.
	if flaques.size() >= max_voulu and _avant_apparition <= 0.0:   # Quand le plafond est atteint :
		_avant_apparition = INTERVALLE_APPARITION.x          # on garde un petit délai prêt pour plus tard.
	return change                                            # Vrai si l'affichage doit être rafraîchi.


# Crée une nouvelle petite flaque (surtout sur la terre, environ 1 sur 6 sur l'herbe rase) avec une taille tirée au sort.
func _creer_flaque() -> bool:   # Ajoute une nouvelle flaque sur une case libre de terre ou d'herbe rase.
	var sur_herbe: bool = false                              # Par défaut on cherche une case de chemin de terre.
	if _cases_terre.is_empty():                              # S'il n'y a aucune terre sur cette carte :
		sur_herbe = true                                     # on cherche alors sur l'herbe rase.
	elif not _cases_herbe_rase.is_empty() and hasard.randf() < PROPORTION_HERBE_RASE:   # Environ 1 flaque sur 6 :
		sur_herbe = true                                     # on tente de la poser sur l'herbe rase.
	var liste_principale: Array[Vector2i] = _cases_herbe_rase if sur_herbe else _cases_terre   # Liste choisie en priorité.
	var choisie: Vector2i = _choisir_case_libre(liste_principale)   # On cherche une case libre bien espacée.
	if choisie.x < -9999:                                    # Si la liste choisie n'a plus de case disponible :
		var liste_secours: Array[Vector2i] = _cases_terre if sur_herbe else _cases_herbe_rase   # on essaie l'autre sol,
		choisie = _choisir_case_libre(liste_secours)         # au cas où il resterait de la place.
	if choisie.x < -9999:                                    # Valeur sentinelle si aucune case n'est libre :
		return false                                         # impossible d'en ajouter.
	var gabarit: int = hasard.randi_range(0, GABARITS.size() - 1)   # Taille tirée au sort (0 = petite, 1 = moyenne, 2 = grande).
	var info_gabarit: Dictionary = GABARITS[gabarit]         # Réglages de ce gabarit.
	var dec_max: int = int(info_gabarit["decalage"])         # Décalage autorisé sans déborder de la case.
	var plage_sechage: Vector2 = info_gabarit["sechage"]     # Durée de séchage adaptée à la taille de la flaque.
	var dec_x: int = hasard.randi_range(-dec_max, dec_max)   # Petit décalage horizontal dans la case.
	var dec_y: int = hasard.randi_range(-dec_max, dec_max)   # Petit décalage vertical dans la case.
	var centre: Vector2 = Vector2(choisie * CASE) + Vector2(CASE * 0.5 + float(dec_x), CASE * 0.5 + float(dec_y))   # Position en pixels.
	var nouvelle: Dictionary = {                             # La fiche de cette nouvelle flaque :
		"case": choisie,                                     # sa case sur la grille de la Zone,
		"centre": centre,                                    # son centre exact en pixels de la carte,
		"forme": hasard.randi_range(0, CUVETTES.size() - 1), # sa forme irrégulière parmi les 6 cuvettes,
		"gabarit": gabarit,                                  # son gabarit (0 = petite, 1 = moyenne, 2 = grande),
		"categorie": String(info_gabarit["nom"]),            # le nom de sa taille ("petite", "moyenne", "grande"),
		"sol": "herbe_rase" if _ensemble_herbe_rase.has(choisie) else "terre",   # le sol sur lequel elle est posée,
		"taille": TAILLE_DEPART,                             # son remplissage commence tout petit,
		"duree_sechage": hasard.randf_range(plage_sechage.x, plage_sechage.y),   # durée de séchage au soleil de jour.
	}                                                        # Fin de la fiche de la flaque.
	flaques.append(nouvelle)                                 # Ajoutée à la liste des flaques actives.
	_par_case[choisie] = nouvelle                            # Notée dans l'index par case.
	return true                                              # Création réussie.


# Choisit au hasard une case libre dans la liste donnée, de préférence sans voisine directe déjà mouillée.
func _choisir_case_libre(candidates: Array[Vector2i]) -> Vector2i:   # Tire au sort une case libre bien espacée.
	var isolees: Array[Vector2i] = []                        # Cases libres dont les 4 voisines n'ont pas de flaque.
	var autres: Array[Vector2i] = []                         # Autres cases libres (au cas où tout est serré).
	for c: Vector2i in candidates:                           # Pour chaque case autorisée dans la liste :
		if _par_case.has(c):                                 # déjà une flaque dessus :
			continue                                         # on passe.
		var voisine_mouillee: bool = _par_case.has(c + Vector2i.LEFT) or _par_case.has(c + Vector2i.RIGHT) or _par_case.has(c + Vector2i.UP) or _par_case.has(c + Vector2i.DOWN)   # Voisine occupée ?
		if voisine_mouillee:                                 # Si une flaque est juste à côté :
			autres.append(c)                                 # on la garde en réserve,
		else:                                                # sinon elle est bien espacée :
			isolees.append(c)                                # on la préfère pour un rendu naturel.
	if not isolees.is_empty():                               # S'il existe des cases bien espacées :
		return isolees[hasard.randi_range(0, isolees.size() - 1)]   # on en tire une au hasard.
	if not autres.is_empty():                                # Sinon, parmi les cases libres restantes :
		return autres[hasard.randi_range(0, autres.size() - 1)]   # on en tire une au hasard.
	return Vector2i(-99999, -99999)                          # Aucune case libre trouvée.


# Après la pluie : fait rétrécir chaque flaque selon les heures de jeu et la vitesse de séchage météo/nuit, puis supprime les sèches.
func _maj_sechage(heures: float) -> bool:   # Rétrécit puis efface les flaques selon l'Horloge et la météo.
	if heures <= 0.0 or flaques.is_empty():                  # L'horloge n'a pas avancé ou tout est déjà sec :
		return false                                         # rien à modifier.
	var vitesse: float = vitesse_sechage()                   # Vitesse actuelle selon météo (clair/nuageux/brouillard) et nuit/jour.
	if vitesse <= 0.0:                                       # S'il repleut ou s'il fait orage :
		return false                                         # arrêt complet du séchage.
	var restantes: Array[Dictionary] = []                    # Les flaques qui ne sont pas encore complètement évaporées.
	_par_case.clear()                                        # On met à jour l'index en gardant seulement celles qui restent.
	for flaque: Dictionary in flaques:                       # Pour chaque flaque au sol :
		var duree: float = maxf(0.1, float(flaque["duree_sechage"]))   # sa durée de séchage de référence (au soleil de jour),
		var nouvelle_taille: float = float(flaque["taille"]) - (heures * vitesse) / duree   # elle rétrécit selon le temps et la vitesse.
		if nouvelle_taille > 0.0:                            # S'il reste encore de l'eau dans la cuvette :
			flaque["taille"] = nouvelle_taille               # on garde sa taille rétrécie,
			restantes.append(flaque)                         # elle reste au sol,
			_par_case[flaque["case"] as Vector2i] = flaque   # et dans l'index par case.
	flaques = restantes                                      # Les flaques tombées à 0 ont disparu.
	return true                                              # Le dessin doit être mis à jour.


# Fait vieillir les ronds d'onde dans les flaques, et en crée de nouveaux tant qu'il pleut.
func _maj_ronds(delta: float, creer_nouveaux: bool) -> bool:   # Anime les ronds de gouttes dans les flaques.
	var change: bool = false                                 # Vrai si un rond est né, a grandi ou a disparu.
	if creer_nouveaux and not flaques.is_empty() and delta > 0.0:   # Sous la pluie, s'il y a déjà des flaques au sol :
		_avant_rond -= delta                                 # le délai avant la prochaine goutte diminue,
		while _avant_rond <= 0.0:                            # quand une goutte tombe dans une flaque :
			_avant_rond += hasard.randf_range(INTERVALLE_ROND.x, INTERVALLE_ROND.y)   # on prépare le délai suivant,
			if _creer_rond():                                # si une flaque assez formée a reçu la goutte :
				change = true                                # il faudra dessiner ce nouveau rond.
	if not ronds.is_empty() and delta > 0.0:                 # S'il y a des ronds en cours d'animation :
		var actifs: Array[Dictionary] = []                   # ceux qui n'ont pas encore fini de s'estomper,
		for rond: Dictionary in ronds:                       # pour chaque rond :
			rond["age"] = float(rond["age"]) + delta         # il s'élargit avec le temps,
			if float(rond["age"]) < DUREE_ROND and _par_case.has(rond["case"] as Vector2i):   # tant qu'il dure et que sa flaque est là :
				actifs.append(rond)                          # on le garde à l'écran.
		ronds = actifs                                       # Les ronds terminés disparaissent.
		change = true                                        # L'animation des ronds a avancé.
	return change                                            # Vrai s'il faut redessiner.


# Fait tomber une goutte dans une flaque choisie au hasard (assez grande pour voir le rond).
func _creer_rond() -> bool:   # Fait tomber une goutte dans l'une des flaques formées.
	var candidates: Array[Dictionary] = []                   # Les flaques assez larges pour montrer un rond d'onde.
	for flaque: Dictionary in flaques:                       # On regarde les flaques présentes :
		if float(flaque["taille"]) >= 0.30:                  # à partir du 2e stade de taille :
			candidates.append(flaque)                        # la flaque peut recevoir un rond de goutte.
	if candidates.is_empty():                                # Si toutes les flaques viennent à peine de naître :
		return false                                         # on attend un instant qu'elles s'élargissent.
	var cible: Dictionary = candidates[hasard.randi_range(0, candidates.size() - 1)]   # Une flaque tirée au hasard.
	var centre: Vector2 = cible["centre"]                    # Le centre de cette flaque en pixels.
	var ou: Vector2 = (centre + Vector2(hasard.randi_range(-2, 2), hasard.randi_range(-1, 1))).floor()   # Point d'impact entier.
	var seuil_grande_onde: float = 0.55 if int(cible.get("gabarit", 1)) == 2 else 0.72   # Les grandes flaques font de grands ronds plus tôt.
	ronds.append({                                           # On enregistre le nouveau rond :
		"ou": ou,                                            # sa position exacte en pixels de la carte,
		"case": cible["case"],                               # la case de sa flaque,
		"age": 0.0,                                          # il commence tout juste,
		"grande": float(cible["taille"]) >= seuil_grande_onde,   # vrai si la flaque permet un dernier anneau plus large.
	})                                                       # Fin de la fiche du rond.
	nb_ronds_crees += 1                                      # Un rond de plus au compteur.
	return true                                              # Rond créé.


# Dessine un petit rond d'onde ovale en pixel art (point d'impact, puis petit anneau qui s'élargit et s'efface).
func _dessiner_rond(rond: Dictionary) -> void:   # Dessine l'anneau en pixel art d'un rond d'onde.
	var p: Vector2 = (rond["ou"] as Vector2).floor()         # Coordonnées entières pour des pixels nets.
	var k: float = clampf(float(rond["age"]) / DUREE_ROND, 0.0, 1.0)   # Avancement du rond de 0 (début) à 1 (fin).
	var couleur: Color = Color(COULEUR_ROND, COULEUR_ROND.a * (1.0 - k * 0.85))   # Il s'efface doucement en s'élargissant.
	if k < 0.24:                                             # 1re étape : l'impact de la goutte à la surface :
		draw_rect(Rect2(p + Vector2(-1, 0), Vector2(2, 1)), couleur)   # petit éclat horizontal de 2 pixels.
	elif k < 0.60 or not bool(rond["grande"]):               # 2e étape : un petit anneau ovale creux (6 x 3 pixels) :
		draw_rect(Rect2(p + Vector2(-2, -1), Vector2(4, 1)), couleur)   # arc du haut,
		draw_rect(Rect2(p + Vector2(-2, 1), Vector2(4, 1)), couleur)    # arc du bas,
		draw_rect(Rect2(p + Vector2(-3, 0), Vector2(1, 1)), couleur)    # bord gauche,
		draw_rect(Rect2(p + Vector2(2, 0), Vector2(1, 1)), couleur)     # bord droit.
	else:                                                    # 3e étape (grandes flaques) : l'anneau s'élargit (10 x 5 pixels) :
		draw_rect(Rect2(p + Vector2(-3, -2), Vector2(6, 1)), couleur)   # arc du haut élargi,
		draw_rect(Rect2(p + Vector2(-3, 2), Vector2(6, 1)), couleur)    # arc du bas élargi,
		draw_rect(Rect2(p + Vector2(-4, -1), Vector2(1, 3)), couleur)   # arc gauche élargi,
		draw_rect(Rect2(p + Vector2(3, -1), Vector2(1, 3)), couleur)    # arc droit élargi.
