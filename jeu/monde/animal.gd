# animal.gd : un ANIMAL vivant (poule, coq, mouton, chat, oiseau, cochon, porcelet, lapin).
# Il se promène dans sa zone (son enclos) sans jamais en sortir, fait des pauses, picore ou broute,
# bat des ailes, dort la nuit (ou au soleil, pour le chat). Les oiseaux s'envolent et les lapins détalent quand on approche.
# On peut le regarder : « [E] Regarder » donne une petite phrase (« Une poule. Elle te fixe d'un air suspicieux. »).
#
# POURQUOI « extends Decor » ? Le héros sait déjà regarder un décor (touche E, étiquette « Regarder ») :
# un animal est donc un décor spécial, qui bouge. On réécrit seulement ce qui change (dessin, cases, texte).
#
# Les dessins (licences dans CREDITS.md) :
#   - poules et moutons : « LPC style farm animals » (Daniel Eddeland), 4 directions, marcher + picorer/brouter ;
#   - chat : « [LPC] Cats and Dogs » (bluecarrot16), marcher + dormir + se lécher ;
#   - moineau : « [LPC] Birds » (bluecarrot16), marcher + voler.
# Le coq n'existe pas en LPC : c'est le dessin de la poule, plus grand et teinté roux.
#
# Pour poser un animal : Animal.placer(zone, "poule", Vector2i(23, 24), Rect2i(21, 23, 5, 2)).

class_name Animal
extends Decor

const DOSSIER := "res://assets/graphismes/lpc/animaux/"   # Le dossier des dessins d'animaux.
const PIED := 13                   # Les pattes : 13 px sous le centre de la case (comme les personnages).
const CHAT_COUCHE_REMONTE := 4     # Chat couché : le bas de son dessin est 3 px au-dessus de ses pattes debout (mesuré dans chats.png), + 1 px.
const CHAT_COUCHE_LARGEUR := 24.0  # Chat couché : son corps fait 23-24 px de long (mesuré) ; l'ombre aussi.
const PORTEE_ENVOL := 3.2 * 32     # Un oiseau s'envole si le héros s'approche à moins de 3 cases.
const LOIN_POUR_REVENIR := 6 * 32  # Il revient quand le héros est à plus de 6 cases.

# Les directions, pour trouver les lignes des planches.
const HAUT := Vector2i.UP          # Vers le haut.
const BAS := Vector2i.DOWN         # Vers le bas.
const GAUCHE := Vector2i.LEFT      # Vers la gauche.
const DROITE := Vector2i.RIGHT     # Vers la droite.

# LES ESPÈCES : tout ce qui change d'un animal à l'autre.
#   image / image_action : la planche pour marcher, et celle de l'action (picorer, brouter, se lécher) ;
#   cellule : la taille d'une image dans la planche ; colonne0 : où commence l'animal dans la planche (en px) ;
#   nb_images : images de marche ; lignes : direction -> ligne de la planche ; action : les images de l'action ;
#   pied : où sont les pattes dans l'image (px depuis le haut) ; vitesse : px par seconde ;
#   envies : les chances de choisir chaque activité ; dort_la_nuit ; bloque : prend-il sa case ?
const ESPECES := {
	"poule": {
		"image": DOSSIER + "ferme_daneeklu/poule_marche.png",            # La poule qui marche.
		"image_action": DOSSIER + "ferme_daneeklu/poule_picore.png",     # La poule qui picore.
		"cellule": 32, "colonne0": 0, "nb_images": 4, "pied": 27,        # Images de 32 px, 4 par direction.
		"lignes": {HAUT: 0, GAUCHE: 1, BAS: 2, DROITE: 3},               # Haut, gauche, bas, droite.
		"action": [0, 1, 2, 1, 2, 1, 0], "vitesse_action": 6.0,          # Elle baisse la tête, picore deux fois, se relève.
		"vitesse": 30.0,                                                 # Elle trottine (moins d'une case par seconde).
		"envies": {"marche": 4, "action": 4, "pause": 2, "ailes": 1},    # Surtout marcher et picorer.
		"dort_la_nuit": true, "bloque": true,                            # Elle dort la nuit ; on ne passe pas au travers.
		"phrases": ["Une poule. Elle te fixe d'un air suspicieux.",
			"La poule picore un ver de terre. Elle ne compte pas partager.",
			"« Cot... cot... codèt ! » La poule fait semblant de ne pas t'avoir vu."],
		"phrases_dort": ["La poule dort, roulée en boule, la tête sous l'aile."],
	},
	"coq": {
		"image": DOSSIER + "ferme_daneeklu/poule_marche.png",            # Le même dessin que la poule...
		"image_action": DOSSIER + "ferme_daneeklu/poule_picore.png",
		"cellule": 32, "colonne0": 0, "nb_images": 4, "pied": 27,
		"lignes": {HAUT: 0, GAUCHE: 1, BAS: 2, DROITE: 3},
		"action": [0, 1, 2, 1, 0], "vitesse_action": 6.0,
		"vitesse": 34.0,
		"envies": {"marche": 4, "action": 2, "pause": 3, "ailes": 2},    # Il bat plus souvent des ailes (il se montre).
		"dort_la_nuit": true, "bloque": true,
		"teinte": Color(1.0, 0.72, 0.45), "echelle": 1.2,                # ... mais roux et plus grand : c'est le coq.
		"phrases": ["Le coq des Gaudin. Il gonfle ses plumes : ici, le chef, c'est lui.",
			"Le coq te toise de son œil rond. Demain à l'aube, il réveillera tout le hameau."],
		"phrases_dort": ["Le coq dort. Même endormi, il garde un air important."],
	},
	"mouton": {
		"image": DOSSIER + "ferme_daneeklu/mouton_marche.png",           # Le mouton qui marche.
		"image_action": DOSSIER + "ferme_daneeklu/mouton_broute.png",    # Le mouton qui broute.
		"cellule": 128, "colonne0": 0, "nb_images": 4, "pied": 87, "pied_cote": 83,   # Grandes images de 128 px (pattes à 83 de profil).
		"lignes": {HAUT: 0, GAUCHE: 1, BAS: 2, DROITE: 3},
		"action": [0, 1, 2, 3, 3, 3, 3, 2, 3, 3, 2, 1, 0], "vitesse_action": 4.0,   # Il baisse la tête et mâchonne longtemps.
		"vitesse": 18.0,                                                 # Il marche lentement.
		"envies": {"marche": 2, "action": 5, "pause": 3},                # Surtout brouter.
		"dort_la_nuit": true, "bloque": true,
		"phrases": ["Un mouton de Bram. Il mâchonne de l'herbe sans se presser.",
			"« Bêêê... » Le mouton te regarde, puis retourne à son herbe.",
			"Sa laine est épaisse et pleine de brins de foin."],
		"phrases_dort": ["Le mouton dort, couché dans l'herbe. On dirait un gros nuage."],
	},
	"chat": {
		"image": DOSSIER + "chats_bluecarrot/chats.png",                 # Les chats (4 couleurs côte à côte).
		"image_action": DOSSIER + "chats_bluecarrot/chats.png",
		"cellule": 32, "colonne0": 256, "nb_images": 3, "pied": 28,      # Le chat ROUX commence à 256 px.
		"lignes": {DROITE: 0, HAUT: 1, BAS: 2, GAUCHE: 3},               # (pas le même ordre que les poules)
		"ligne_action": 4, "action": [0, 1, 2, 3, 2, 1, 0], "vitesse_action": 4.0,   # Il se lèche (vu de face).
		"vitesse": 40.0,
		"envies": {"dort": 6, "marche": 2, "action": 2, "pause": 1},     # Le jour, il dort surtout au soleil.
		"dort_la_nuit": false, "bloque": true,                           # La nuit, il rôde (c'est un chat).
		"phrases": ["Un chat roux. Il cligne lentement des yeux... puis fait comme si tu n'existais pas.",
			"Le chat se frotte contre ta jambe, puis s'éloigne, la queue bien droite."],
		"phrases_dort": ["Un chat roux dort au soleil, roulé en boule. Il ronronne tout doucement.",
			"Le chat ouvre un œil, te regarde... et se rendort."],
	},
	"oiseau": {
		"image": DOSSIER + "oiseaux_bluecarrot/moineau.png",             # Le moineau (posé ET en vol, même planche).
		"image_action": DOSSIER + "oiseaux_bluecarrot/moineau.png",
		"cellule": 32, "colonne0": 0, "nb_images": 3, "pied": 25, "pied_haut": 28,   # Pattes à 25 (28 de dos).
		"lignes": {GAUCHE: 4, HAUT: 5, BAS: 6, DROITE: 7},               # Posé : lignes 4 à 7.
		"lignes_vol": {GAUCHE: 0, HAUT: 1, BAS: 2, DROITE: 3},           # En vol : lignes 0 à 3.
		"action": [1, 2, 1, 2, 1], "vitesse_action": 7.0,                # Il baisse le bec et picore au sol (colonne 2 = penché).
		"vitesse": 70.0,                                                 # Il sautille vite.
		"envies": {"marche": 2, "action": 5, "pause": 2},                # Il picore souvent avant de sautiller.
		"dort_la_nuit": true, "bloque": false,                           # La nuit, il dort dans les arbres (invisible).
		"phrases": ["Un moineau sautille dans l'herbe."],
		"phrases_dort": [],
	},
	# --- Ajoutés le 2026-12-06 (« Pigs Rework » et « Bunny Rabbit », licences dans les CREDITS des dossiers) ---
	"cochon": {
		"image": DOSSIER + "cochons/PNG/64x64/pig.png",                  # Le cochon (3 images par direction).
		"image_action": DOSSIER + "cochons/PNG/64x64/pig.png",           # (pas d'images à part : il renifle sur place)
		"cellule": 64, "colonne0": 0, "nb_images": 3, "pied": 62,        # Images de 64 px, pattes tout en bas.
		"lignes": {HAUT: 0, DROITE: 1, BAS: 2, GAUCHE: 3},               # Haut, droite, bas, gauche (vérifié sur la planche).
		"action": [0, 1, 1, 0, 0], "vitesse_action": 3.0,                # Il piétine en reniflant le sol.
		"vitesse": 16.0,                                                 # Il marche lentement.
		"envies": {"marche": 2, "action": 3, "pause": 4},                # Surtout ne rien faire.
		"dort_la_nuit": true, "bloque": true,                            # Il dort la nuit ; on ne passe pas au travers.
		"phrases": ["Un cochon des Gaudin. Il fouille la boue avec son groin, très content de lui.",
			"« Groin ! » Le cochon renifle tes chaussures, au cas où elles se mangeraient."],
		"phrases_dort": ["Le cochon ronfle, couché dans la paille. Il rêve sûrement de pommes."],
	},
	"porcelet": {
		"image": DOSSIER + "cochons/PNG/48x64/piglet.png",               # Le porcelet (images de 48 x 64 px).
		"image_action": DOSSIER + "cochons/PNG/48x64/piglet.png",        # (pareil)
		"cellule": 48, "cellule_h": 64, "colonne0": 0, "nb_images": 3, "pied": 62,   # 48 de large, 64 de haut.
		"lignes": {HAUT: 0, DROITE: 1, BAS: 2, GAUCHE: 3},               # Comme le cochon.
		"action": [0, 1, 0, 1, 0], "vitesse_action": 5.0,                # Il piétine, tout excité.
		"vitesse": 26.0,                                                 # Il trottine plus vite que les grands.
		"envies": {"marche": 4, "action": 2, "pause": 2},                # Il bouge tout le temps.
		"dort_la_nuit": true, "bloque": true,                            # Il dort la nuit ; on ne passe pas au travers.
		"phrases": ["Un porcelet tout rose. Il court partout, puis s'arrête net pour te regarder."],
		"phrases_dort": ["Le porcelet dort, serré contre la paille."],
	},
	"lapin": {
		"image": DOSSIER + "lapin/lapin_grille.png",                     # Le lapin, rangé en grille régulière de 40 px.
		"image_action": DOSSIER + "lapin/lapin_grille.png",              # (même planche)
		"cellule": 40, "colonne0": 0, "nb_images": 4, "pied": 37,        # 4 images de saut, puis 4 images assis.
		"lignes": {HAUT: 0, GAUCHE: 1, BAS: 2, DROITE: 3},               # Haut, gauche, bas, droite.
		"lignes_vol": {HAUT: 0, GAUCHE: 1, BAS: 2, DROITE: 3},           # Quand il détale : les mêmes lignes (il saute).
		"action": [4, 5, 4, 6, 7, 6, 4], "vitesse_action": 5.0,          # Assis, il grignote et remue les oreilles.
		"vitesse": 45.0,                                                 # Petits bonds rapides.
		"envies": {"marche": 3, "action": 4, "pause": 3},                # Il grignote souvent.
		"dort_la_nuit": true, "bloque": false,                           # La nuit, il est dans son terrier (invisible).
		"fuit": true,                                                    # Il détale quand le héros approche (comme l'oiseau s'envole).
		"teinte": Color(0.82, 0.68, 0.54),                               # Brun clair : un lapin de garenne (le dessin est blanc).
		"phrases": ["Un lapin de garenne. Il remue le nez."],
		"phrases_dort": [],
	},
}

var espece := "poule"              # Quelle espèce (une clé de ESPECES).
var case := Vector2i.ZERO          # La case où il est (ou vers laquelle il marche).
var enclos := Rect2i()             # Les cases où il a le droit d'aller (son enclos, son coin de soleil...).
var regard := Vector2i.DOWN        # La direction où il regarde.
var etat := "pause"                # Ce qu'il fait : pause, marche, action, ailes, dort, envol, parti, atterrit.
var hasard := RandomNumberGenerator.new()   # Son hasard à lui (graine fixe : le même animal fait toujours pareil).
var corps: Node2D                  # Le corps (le dessin), qu'on peut agrandir, écraser ou faire sauter.
var ombre_sol: Sprite2D            # Sa petite ombre ronde sous les pattes.
var bulle_z: Label                 # Le petit « z » quand il dort.
var esp: Dictionary                # La fiche de son espèce.
var depart_case := Vector2i.ZERO   # Sa case de départ (l'oiseau y revient après s'être envolé).
var _temps_etat := 0.0             # Combien de temps il reste dans l'état actuel.
var _pas_restants := 0             # Combien de pas il veut encore faire.
var _de := Vector2.ZERO            # Le point de départ d'un pas (ou d'un vol).
var _vers := Vector2.ZERO          # Le point d'arrivée.
var _avance := 0.0                 # Où il en est dans ce pas (0 = au départ, 1 = arrivé).
var _img := 0                    # L'image de l'animation affichée.
var _temps_img := 0.0            # Le temps passé sur cette image.
var _temps_total := 0.0            # Le temps qui passe (pour le « z » qui flotte, les ailes...).
var _sens_vol := 1                 # Vers où s'envole l'oiseau : 1 = à droite, -1 = à gauche.


# ------------------------------------------------------------------ POSER UN ANIMAL

# Pose un animal dans une carte, sur une case libre. zone_permise = où il peut aller (vide = seulement sa case).
static func placer(z: Zone, nom_espece: String, c: Vector2i, zone_permise := Rect2i()) -> Animal:
	if not ESPECES.has(nom_espece):                                    # Espèce inconnue :
		push_error("Animal inconnu : « %s »" % nom_espece)             #   on prévient,
		return null                                                    #   rien.
	if not z.est_libre(c):                                             # Sa case est prise (eau, mur, objet, quelqu'un) :
		return null                                                    #   on ne le pose pas.
	var a := Animal.new()                                              # Un nouvel animal...
	a.espece = nom_espece                                              # ... de cette espèce,
	a.type = nom_espece                                                # ... (son nom de « décor »),
	a.case = c                                                         # ... sur cette case,
	a.depart_case = c                                                  # ... (sa case de départ),
	a.enclos = zone_permise if zone_permise.has_area() else Rect2i(c, Vector2i.ONE)   # ... et son coin à lui.
	a.hasard.seed = hash(str(c) + nom_espece)                          # Graine fixe : toujours le même comportement.
	a.name = "%s_%d_%d" % [nom_espece.capitalize(), c.x, c.y]          # Un nom lisible (ex : Poule_23_24).
	a.position = Personnage.centre(c)                                  # Posé au centre de sa case (comme un personnage).
	z.add_child(a)                                                     # Dans la carte.
	return a                                                           # Renvoyé.


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	zone = get_parent() as Zone                                        # Sa carte.
	construire()                                                       # Son dessin.
	if zone and esp.get("bloque", true):                               # Un animal qui prend de la place :
		zone.occuper(case, self)                                       #   sa case est prise.
	_choisir()                                                         # Il choisit ce qu'il va faire.
	set_process(true)                                                  # Il vit à chaque image.


# Quand il quitte la carte, il rend sa case.
func _exit_tree() -> void:
	if zone:                                                           # S'il a une carte...
		zone.liberer(case, self)                                       # ... sa case redevient libre.


# Fabrique le dessin (on remplace celui des décors : un animal n'a pas de fiche dans le catalogue).
func construire() -> void:
	esp = ESPECES[espece]                                              # La fiche de son espèce.
	var cellule: int = esp["cellule"]                                  # La taille d'une image.
	ombre_sol = Sprite2D.new()                                         # Sa petite ombre...
	ombre_sol.name = "OmbreSol"
	ombre_sol.texture = Ombres.tache()                                 # ... une tache ronde et floue,
	ombre_sol.modulate = Color(0, 0, 0, 0.28)                          # ... noire et légère,
	add_child(ombre_sol)                                               # (ajoutée en premier : dessinée dessous)
	_placer_ombre(false)                                               # ... aplatie, sous ses pattes.
	corps = Node2D.new()                                               # Le corps : son point de départ = ses pattes.
	corps.name = "Corps"
	corps.position = Vector2(0, PIED)
	corps.scale = Vector2.ONE * esp.get("echelle", 1.0)                # (le coq est plus grand)
	add_child(corps)
	dessin = Sprite2D.new()                                            # Le dessin lui-même...
	dessin.name = "Dessin"
	dessin.texture = Decor._texture(esp["image"])                      # ... sa planche,
	dessin.region_enabled = true                                       # ... dont on montre une seule image,
	dessin.centered = false                                            # ... placée par son coin haut-gauche,
	dessin.position = Vector2(-cellule / 2.0, -float(esp["pied"]))     # ... de sorte que les pattes soient sur le point du corps.
	dessin.modulate = esp.get("teinte", Color.WHITE)                   # (le coq est roux)
	corps.add_child(dessin)
	bulle_z = Label.new()                                              # Le « z » du sommeil.
	bulle_z.name = "Zzz"
	bulle_z.text = "z"
	bulle_z.add_theme_font_size_override("font_size", 10)              # Tout petit.
	bulle_z.modulate = Color(1, 1, 1, 0.85)
	bulle_z.position = Vector2(6, -30)                                 # Au-dessus de sa tête.
	bulle_z.visible = false                                            # Caché tant qu'il ne dort pas.
	add_child(bulle_z)
	_afficher()                                                        # La première image.


# ------------------------------------------------------------------ CASES (pour la carte et le héros)

func case_ancrage() -> Vector2i:
	return case                                                        # Sa case.


func cases_couvertes() -> Array[Vector2i]:
	var liste: Array[Vector2i] = []                                    # On peut le regarder sur sa case...
	if visible and esp.get("bloque", true):                            # ... s'il est là (pas un oiseau envolé).
		liste.append(case)
	return liste


func cases_bloquees() -> Array[Vector2i]:
	return cases_couvertes()                                           # Il bloque sa case (sauf l'oiseau).


# ------------------------------------------------------------------ REGARDER (touche E)

func est_interactif() -> bool:
	return visible and esp.get("bloque", true)                         # On regarde les animaux posés (pas les oiseaux).


# La phrase quand le héros le regarde : il se tourne vers lui (s'il est réveillé).
func texte() -> String:
	if etat == "dort" and not esp["phrases_dort"].is_empty():          # Il dort :
		return esp["phrases_dort"][hasard.randi_range(0, esp["phrases_dort"].size() - 1)]   # une phrase de dodo.
	var heros := get_tree().get_first_node_in_group("heros") as Node2D if is_inside_tree() else null
	if heros and etat != "marche":                                     # Le héros est là (et l'animal ne marche pas) :
		var ecart := heros.position - position                         #   où est-il ?
		regard = _direction_vers(ecart)                                #   il se tourne vers lui,
		etat = "pause"                                                 #   et s'arrête un moment.
		_temps_etat = 2.5
		_afficher()
	return esp["phrases"][hasard.randi_range(0, esp["phrases"].size() - 1)]   # Une de ses phrases.


# La direction (haut, bas, gauche, droite) la plus proche d'un écart.
static func _direction_vers(ecart: Vector2) -> Vector2i:
	if absf(ecart.x) >= absf(ecart.y):                                 # Plutôt de côté :
		return DROITE if ecart.x > 0 else GAUCHE
	return BAS if ecart.y > 0 else HAUT                                # Plutôt en haut ou en bas.


# ------------------------------------------------------------------ LA VIE DE L'ANIMAL

# Pas de partie haute qui s'efface (ce n'est pas un arbre).
func maj_transparence(_position_heros: Vector2) -> void:
	pass


# Vrai s'il fait nuit (l'horloge du jeu).
func _nuit() -> bool:
	return Horloge.est_nuit()


# Vrai pour un animal qui se sauve quand le héros approche (l'oiseau s'envole, le lapin détale).
func _fuyard() -> bool:
	return espece == "oiseau" or esp.get("fuit", false)


# Choisit sa prochaine activité, au hasard (selon les envies de son espèce).
func _choisir() -> void:
	corps.scale = Vector2.ONE * esp.get("echelle", 1.0)                # Il reprend sa taille normale...
	corps.position = Vector2(0, PIED)                                  # ... et les pattes au sol.
	if esp["dort_la_nuit"] and _nuit():                                # La nuit :
		if _fuyard():                                                  #   l'oiseau va dormir dans les arbres (le lapin, au terrier) :
			visible = false                                            #   on ne le voit plus,
			etat = "parti"
			_temps_etat = 5.0                                          #   (on revérifie de temps en temps)
		else:                                                          #   les autres dorment sur place.
			etat = "dort"
			_temps_etat = 5.0
		_afficher()
		return
	var envies: Dictionary = esp["envies"]                             # Ses envies.
	if espece == "chat" and _nuit():                                   # La nuit, le chat rôde plus qu'il ne dort.
		envies = {"dort": 1, "marche": 4, "action": 1, "pause": 2}
	if espece == "coq" and Horloge.heure >= 5.5 and Horloge.heure < 7.5:   # À l'aube, le coq se montre.
		envies = {"ailes": 4, "marche": 1, "pause": 1}
	var total := 0                                                     # On tire au sort selon les envies :
	for e in envies:
		total += envies[e]
	var tirage := hasard.randi_range(1, total)                         # un nombre entre 1 et le total...
	var choix := "pause"
	for e in envies:                                                   # ... qui tombe dans l'une des envies.
		tirage -= envies[e]
		if tirage <= 0:
			choix = e
			break
	_img = 0                                                         # L'animation repart du début.
	_temps_img = 0.0
	match choix:
		"marche":                                                      # Marcher quelques pas.
			_pas_restants = hasard.randi_range(1, 3)
			if not _commencer_pas():                                   # (bloqué de partout : il attend)
				etat = "pause"
				_temps_etat = hasard.randf_range(1.0, 2.0)
		"action":                                                      # Picorer, brouter, se lécher.
			etat = "action"
			_temps_etat = esp["action"].size() / esp["vitesse_action"] * hasard.randi_range(1, 2)
		"ailes":                                                       # Battre des ailes.
			etat = "ailes"
			_temps_etat = 0.9
		"dort":                                                        # Le chat fait une sieste.
			etat = "dort"
			_temps_etat = hasard.randf_range(8.0, 16.0)
		_:                                                             # Une pause : il regarde autour de lui.
			etat = "pause"
			_temps_etat = hasard.randf_range(1.0, 3.0)
			if hasard.randf() < 0.5:                                   # (parfois il tourne la tête)
				regard = [HAUT, BAS, GAUCHE, DROITE][hasard.randi_range(0, 3)]
	_afficher()


# Commence un pas vers une case voisine libre de son enclos. Renvoie faux s'il ne peut aller nulle part.
func _commencer_pas() -> bool:
	var possibles: Array[Vector2i] = []                                # Les directions possibles.
	for d in [HAUT, BAS, GAUCHE, DROITE]:
		var n: Vector2i = case + d                                     # La case voisine...
		if enclos.has_point(n) and zone and zone.est_libre(n, self) and zone.sortie_a(n) == null:
			possibles.append(d)                                        # ... dans l'enclos, libre : possible.
	if possibles.is_empty():                                           # Nulle part où aller.
		return false
	if possibles.has(regard) and hasard.randf() < 0.6:                 # Il continue plutôt tout droit...
		pass
	else:                                                              # ... sinon il change de direction.
		regard = possibles[hasard.randi_range(0, possibles.size() - 1)]
	var suivante := case + regard                                      # La case visée.
	if esp.get("bloque", true):                                        # Il « réserve » la case visée :
		zone.liberer(case, self)                                       #   l'ancienne est libérée,
		zone.occuper(suivante, self)                                   #   la nouvelle est prise.
	_de = Personnage.centre(case)                                      # Départ...
	_vers = Personnage.centre(suivante)                                # ... et arrivée.
	case = suivante                                                    # Sa case est maintenant celle-là.
	_avance = 0.0
	etat = "marche"
	return true


# Le héros veut passer sur sa case (rapport du 12/12 : une poule dans un portail pouvait nous enfermer).
# Il s'écarte devant ou de côté ; s'il n'a aucune place, il échange sa place avec le héros. Jamais bloqué.
func s_ecarter(case_heros: Vector2i, direction: Vector2i) -> void:
	var cote := Vector2i(direction.y, direction.x)                     # Une case sur le côté...
	var vers := case_heros                                             # (sans place libre : la case que le héros quitte)
	for d in [direction, cote, -cote]:                                 # ... on essaie tout droit, puis les côtés.
		if zone.est_libre(case + d, self) and zone.sortie_a(case + d) == null:
			vers = case + d
			break
	zone.liberer(case, self)                                           # Sa case est libre : le héros peut y entrer.
	zone.occuper(vers, self)                                           # Il réserve l'autre.
	_de = position                                                     # Il part d'où il est vraiment.
	_vers = Personnage.centre(vers)
	regard = _direction_vers(_vers - _de)
	case = vers
	_avance = 0.0
	_pas_restants = 1
	etat = "marche"


# À chaque image : il avance, il anime, il change d'activité quand c'est le moment.
func _process(delta: float) -> void:
	_temps_total += delta                                              # Le temps passe.
	if _fuyard():                                                      # L'oiseau (et le lapin) surveille le héros.
		_surveiller_heros()
	match etat:
		"marche":                                                      # Il marche :
			_avance += delta * esp["vitesse"] / Personnage.TAILLE_CASE #   un peu plus loin,
			position = _de.lerp(_vers, minf(_avance, 1.0)).round()     #   (au pixel près)
			if _fuyard():                                              #   (l'oiseau et le lapin avancent en sautillant)
				corps.position.y = PIED - absf(sin(_avance * PI)) * 4.0
			if _avance >= 1.0:                                         #   arrivé :
				_pas_restants -= 1
				if _pas_restants <= 0 or not _commencer_pas():         #   encore un pas, ou c'est fini.
					position = _vers
					_choisir()
		"envol":                                                       # L'oiseau s'envole (le lapin détale) :
			if espece == "oiseau":                                     #   l'oiseau : en biais, vers le haut,
				position += Vector2(_sens_vol * 110.0, -80.0) * delta
			else:                                                      #   le lapin : à toute vitesse, au ras du sol, en bonds.
				position += Vector2(_sens_vol * 150.0, 0.0) * delta
				corps.position.y = PIED - absf(sin(_temps_total * 14.0)) * 6.0
			modulate.a = maxf(0.0, _temps_etat / 1.4)                  #   et il s'efface au loin.
			_temps_etat -= delta
			if _temps_etat <= 0.0:                                     #   Parti :
				visible = false
				modulate.a = 1.0
				etat = "parti"
				_temps_etat = hasard.randf_range(8.0, 14.0)            #   il reviendra plus tard.
		"atterrit":                                                    # L'oiseau revient se poser :
			_avance += delta / 1.2
			position = _de.lerp(_vers, minf(_avance, 1.0)).round()
			if _avance >= 1.0:                                         #   posé :
				position = _vers
				_choisir()
		"parti":                                                       # L'oiseau est loin (ou dort, la nuit) :
			_temps_etat -= delta
			if _temps_etat <= 0.0:
				if not _nuit() and _heros_loin():                      #   le jour, le héros loin : il revient.
					_revenir()
				else:
					_temps_etat = 3.0                                  #   sinon, il attend encore.
		_:                                                             # Pause, action, ailes, dodo :
			_temps_etat -= delta
			if espece == "oiseau" and etat == "action":                #   Le moineau baisse légèrement le corps quand il picore.
				corps.position.y = PIED + (1.0 if (_img % 2 == 1) else 0.0)
			if etat == "ailes":                                        #   les ailes : il sautille et s'élargit.
				var battement := absf(sin(_temps_total * 18.0))
				corps.scale = Vector2(1.0 + 0.25 * battement, 1.0 - 0.08 * battement) * esp.get("echelle", 1.0)
				corps.position.y = PIED - absf(sin(_temps_etat * PI / 0.9)) * 5.0
			if _temps_etat <= 0.0:                                     #   fini : autre chose.
				_choisir()
			elif etat == "dort" and esp["dort_la_nuit"] and not _nuit():   # Le jour se lève : il se réveille.
				_choisir()
	_animer(delta)                                                     # Les images de l'animation.


# Fait défiler les images de l'animation en cours.
func _animer(delta: float) -> void:
	var vitesse := 8.0                                                 # Images par seconde (marche).
	if etat == "action":
		vitesse = esp["vitesse_action"]                                # (action : sa propre vitesse)
	elif etat == "envol" or etat == "atterrit" or etat == "ailes":
		vitesse = 12.0                                                 # (ailes : vite)
	elif etat == "pause" or etat == "dort" or etat == "parti":
		bulle_z.visible = etat == "dort" and visible                   # Le « z » flotte au-dessus d'un dormeur.
		if bulle_z.visible:
			bulle_z.position.y = -30 - fmod(_temps_total * 6.0, 10.0)
			bulle_z.modulate.a = 0.9 - fmod(_temps_total * 6.0, 10.0) / 12.0
		return                                                         # (image fixe)
	bulle_z.visible = false
	_temps_img += delta
	if _temps_img >= 1.0 / vitesse:                                  # Assez attendu : image suivante.
		_temps_img = 0.0
		_img += 1
		_afficher()


# Affiche la bonne image de la planche, selon ce qu'il fait et où il regarde.
func _afficher() -> void:
	var cellule: int = esp["cellule"]
	var x0: int = esp["colonne0"]                                      # Où commence l'animal dans la planche.
	var planche: String = esp["image"]                                 # La planche de marche (par défaut).
	var ligne: int = esp["lignes"][regard]                             # La ligne de sa direction.
	var colonne := 0                                                   # L'image (0 = debout).
	corps.scale.y = absf(corps.scale.y)
	match etat:
		"marche":
			colonne = _img % esp["nb_images"]                        # Les images de marche, en boucle.
		"action":
			planche = esp["image_action"]                              # La planche de l'action...
			ligne = esp.get("ligne_action", ligne)                     # (le chat se lèche de face)
			var suite: Array = esp["action"]
			colonne = suite[_img % suite.size()]                     # ... l'image de la suite.
		"ailes":
			colonne = _img % esp["nb_images"]                        # Il piétine en battant des ailes.
		"envol", "atterrit":
			ligne = esp["lignes_vol"][DROITE if _sens_vol > 0 else GAUCHE]   # L'oiseau en vol, de côté.
			colonne = _img % esp["nb_images"]
		"dort":
			if espece == "chat":                                       # Le chat dort roulé en boule (dessin à part).
				ligne = esp["lignes"][GAUCHE if regard == GAUCHE else DROITE]
				colonne = 3
			elif espece == "mouton":                                   # Le mouton couché, tête basse.
				planche = esp["image_action"]
				colonne = 3
				corps.scale.y = 0.88 * esp.get("echelle", 1.0)
			else:                                                      # La poule, blottie (un peu écrasée).
				corps.scale.y = 0.82 * esp.get("echelle", 1.0)
	var haut_cellule: int = esp.get("cellule_h", cellule)              # (le porcelet a des images plus hautes que larges)
	var pied: float = float(esp["pied"])                               # Hauteur des pattes par défaut.
	if ligne == esp["lignes"][GAUCHE] or ligne == esp["lignes"][DROITE]:   # Ligne de profil (gauche ou droite) :
		pied = float(esp.get("pied_cote", pied))                       #   hauteur spécifique si définie.
	elif ligne == esp["lignes"][HAUT]:                                 # Ligne de dos :
		pied = float(esp.get("pied_haut", pied))                       #   hauteur spécifique si définie.
	dessin.position.y = -pied                                          # Place le dessin pour que les pattes touchent le sol.
	dessin.texture = Decor._texture(planche)                           # La bonne planche...
	dessin.region_rect = Rect2(x0 + colonne * cellule, ligne * haut_cellule, cellule, haut_cellule)   # ... et la bonne image.
	_placer_ombre(espece == "chat" and etat == "dort")                 # L'ombre suit la pose (chat couché : plus haute et plus large).


# Place l'ombre sous l'animal. Couché (le chat qui dort, rapport du 08/12) : son corps touche le sol 3 px plus haut
# que ses pattes debout, et il est plus long ; l'ombre remonte et s'élargit pour rester SOUS lui (avant : il flottait).
func _placer_ombre(couche: bool) -> void:
	var largeur := 34.0 if espece in ["mouton", "cochon"] else 18.0    # La largeur normale (plus large sous un mouton ou un cochon).
	var y := float(PIED)                                               # Normalement : sous les pattes.
	if couche:                                                         # Couché :
		largeur = CHAT_COUCHE_LARGEUR                                  #   aussi large que son corps allongé,
		y = PIED - CHAT_COUCHE_REMONTE                                 #   et collée sous son ventre.
	ombre_sol.scale = Vector2(largeur / 32.0, largeur * 0.4 / 32.0) * esp.get("echelle", 1.0)   # (aplatie : 40 % de haut)
	ombre_sol.position = Vector2(0, y)                                 # (sa place)


# ------------------------------------------------------------------ LES OISEAUX

# Vrai si le héros est loin (ou pas dans cette carte).
func _heros_loin() -> bool:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros == null or heros.get_parent() != get_parent():            # Pas là : loin.
		return true
	return heros.position.distance_to(Personnage.centre(depart_case)) > LOIN_POUR_REVENIR


# Si le héros s'approche d'un oiseau posé, il s'envole (du côté opposé au héros).
func _surveiller_heros() -> void:
	if not visible or etat == "envol" or etat == "parti" or etat == "atterrit":
		return                                                         # (déjà en l'air ou parti)
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros == null or heros.get_parent() != get_parent():            # Pas de héros ici.
		return
	if heros.position.distance_to(position) < PORTEE_ENVOL:            # Trop près !
		envoler(heros.position)


# L'oiseau s'envole, loin du point donné (le héros).
func envoler(loin_de: Vector2) -> void:
	_sens_vol = 1 if position.x >= loin_de.x else -1                   # Du côté opposé au héros.
	etat = "envol"
	_temps_etat = 1.4                                                  # 1,4 seconde de vol avant de disparaître.
	_img = 0
	corps.position = Vector2(0, PIED)
	_afficher()


# L'oiseau revient se poser à sa place de départ, en descendant en biais.
func _revenir() -> void:
	visible = true
	case = depart_case
	_vers = Personnage.centre(depart_case)                             # Où il se pose...
	_de = _vers + Vector2(-_sens_vol * 90.0, -70.0 if espece == "oiseau" else 0.0)   # ... en venant de côté (d'en haut pour l'oiseau).
	position = _de
	_avance = 0.0
	etat = "atterrit"
	_img = 0
	_afficher()
