# meteo.gd : LA MÉTÉO et LA SAISON d'une carte (pluie, brouillard, orage, feuilles qui tombent...).
# Un SEUL nœud par carte s'occupe de tout (comme ombres.gd). On l'active avec « meteo = "village" » dans la carte
# (voir zone.gd) : le mot est le LIEU, qui change un peu les probabilités (la lisière a plus de brouillard).
#
# LES 5 TEMPS :
#   - clair      : rien de spécial ;
#   - nuageux    : la lumière devient plus grise, les ombres pâlissent ;
#   - pluie      : une pluie fine en pixel art, de petites éclaboussures au sol, un peu plus sombre ;
#   - brouillard : deux couches de brume qui dérivent lentement (plus épaisses le matin) ;
#   - orage      : pluie forte, de temps en temps un ÉCLAIR (l'écran s'illumine une fraction de seconde),
#                  puis le TONNERRE, un peu plus tard (la lumière va plus vite que le son).
#
# QUEL TEMPS FAIT-IL ? Il est tiré au hasard UNE FOIS PAR JOUR DE JEU, avec des probabilités réglables
# par saison (PROBAS) et par lieu (PROBAS_LIEUX). Le même nombre au hasard sert à toutes les cartes du jour :
# s'il pleut au village, il pleut aussi aux champs (le temps reste cohérent d'une carte à l'autre).
# Le 1er jour (le prologue) est toujours clair.
# Une touche de test (F11 dans jeu.gd) peut FORCER un temps : voir forcer_suivant().
#
# LES CHANGEMENTS se font en douceur : un fondu de DUREE_FONDU secondes (la pluie arrive goutte à goutte).
# En arrivant dans une carte, le temps est tout de suite le bon (pas de fondu).
#
# DEDANS (une maison) : pas de pluie dessinée, pas de brume, pas de feuilles ; seulement le bruit étouffé.
# LA NUIT : la teinte de la nuit (horloge.gd) est gardée ; la météo assombrit moins la nuit (on voit toujours).
# LES OMBRES (ombres.gd) : pâlissent par temps couvert (on règle la transparence du nœud « Ombres »).
#
# LA SAISON : une variable pour tout le jeu (Meteo.saison). Chapitre 1 = « fin_ete » (fin de l'été,
# début de l'automne) : quelques feuilles jaunes et orangées tombent près des arbres, la lumière est
# un tout petit peu plus chaude. Les autres saisons (été, automne, hiver, printemps) existent déjà dans
# la liste et dans les probabilités, mais ne sont pas encore dessinées (plus tard : neige, fleurs...).
#
# LES SONS : si l'autoload « Sons » existe et a la bonne fonction, on lui demande l'ambiance
# (Sons.jouer_ambiance("pluie" / "orage" / "vent"), Sons.arreter_ambiance(nom)) et l'effet du tonnerre
# (Sons.jouer_effet("tonnerre")). Dedans, Sons baisse lui-même l'ambiance : la pluie est étouffée.

class_name Meteo  # Utilisable partout sous le nom « Meteo ».
extends Node2D    # Un nœud qui dessine (la pluie et la brume), posé dans la carte.

# ------------------------------------------------------------------ LES TEMPS ET LEURS RÉGLAGES
const TEMPS := ["clair", "nuageux", "pluie", "brouillard", "orage"]   # Les 5 temps, dans l'ordre du tirage.

# Ce que fait chaque temps (chaque nombre va de 0 à 1, sauf « pluie » qui peut monter à 1,8) :
#   gris       : la lumière perd ses couleurs (0 = normale, 1 = toute grise) ;
#   sombre     : la lumière baisse (0 = normale, 0,3 = 30 % plus sombre en plein jour) ;
#   ombres     : la force des ombres (1 = normales, 0 = plus d'ombres du tout) ;
#   pluie      : combien de gouttes (1 = pluie normale, 1,8 = pluie d'orage) ;
#   brouillard : l'épaisseur de la brume (avant l'effet de l'heure) ;
#   eclairs    : 1 = des éclairs de temps en temps (orage) ;
#   vent       : pousse les gouttes et les feuilles de côté.
const REGLAGES := {
	"clair": {"gris": 0.0, "sombre": 0.0, "ombres": 1.0, "pluie": 0.0, "brouillard": 0.0, "eclairs": 0.0, "vent": 0.2},
	"nuageux": {"gris": 0.45, "sombre": 0.15, "ombres": 0.45, "pluie": 0.0, "brouillard": 0.0, "eclairs": 0.0, "vent": 0.5},
	"pluie": {"gris": 0.55, "sombre": 0.24, "ombres": 0.2, "pluie": 1.0, "brouillard": 0.0, "eclairs": 0.0, "vent": 0.4},
	"brouillard": {"gris": 0.3, "sombre": 0.05, "ombres": 0.3, "pluie": 0.0, "brouillard": 1.0, "eclairs": 0.0, "vent": 0.1},
	"orage": {"gris": 0.6, "sombre": 0.32, "ombres": 0.1, "pluie": 1.8, "brouillard": 0.0, "eclairs": 1.0, "vent": 1.0},
}

# LES PROBABILITÉS par saison (en « chances sur 100 », dans n'importe quel ordre).
const PROBAS := {
	"fin_ete": {"clair": 45, "nuageux": 25, "brouillard": 10, "pluie": 15, "orage": 5},    # Chapitre 1 : fin de l'été, début de l'automne.
	"ete": {"clair": 60, "nuageux": 20, "brouillard": 3, "pluie": 9, "orage": 8},          # L'été : beau, quelques orages.
	"automne": {"clair": 30, "nuageux": 30, "brouillard": 18, "pluie": 19, "orage": 3},    # L'automne : gris, brumeux, pluvieux.
	"hiver": {"clair": 35, "nuageux": 35, "brouillard": 15, "pluie": 15, "orage": 0},      # L'hiver (la neige viendra plus tard).
	"printemps": {"clair": 45, "nuageux": 25, "brouillard": 8, "pluie": 19, "orage": 3},   # Le printemps : des averses.
}
# Les LIEUX changent un peu les probabilités : on ajoute (ou retire) des chances à certains temps.
const PROBAS_LIEUX := {
	"village": {},                                   # Le village : les probabilités de la saison, telles quelles.
	"champs": {},                                    # Les champs : pareil.
	"lisiere": {"brouillard": 12, "clair": -12},     # La lisière de la forêt : plus de brouillard.
}
const SAISONS := ["printemps", "ete", "fin_ete", "automne", "hiver"]   # Les saisons connues (une par chapitre).
const SAISONS_FEUILLES := ["fin_ete", "automne"]  # Les saisons où des feuilles tombent des arbres.
const ARBRES_A_FEUILLES := ["chene", "jeune_arbre", "pommier", "arbre_rond"]   # Les arbres qui perdent leurs feuilles (pas les sapins).

# ------------------------------------------------------------------ RÉGLAGES DU DESSIN
const DUREE_FONDU := 6.0              # Secondes pour passer d'un temps à l'autre (en douceur).
const Z_FEUILLES := 130               # Les feuilles : devant les arbres et les personnages...
const Z_BROUILLARD := 140             # ... la brume par-dessus...
const Z_PLUIE := 150                  # ... et la pluie tout devant (mais sous l'étiquette « E », à 200).
const GOUTTES_NORMALES := 85          # Le nombre de gouttes à l'écran pour une pluie normale (fine : pas d'écran saturé).
const GOUTTES_MAX := 150              # Le nombre de gouttes au plus (orage).
const VITESSE_GOUTTE := Vector2(330.0, 430.0)   # Vitesse de chute d'une goutte (pixels par seconde, de... à...).
const COULEUR_GOUTTE := Color(0.82, 0.88, 1.0, 0.68)   # Les gouttes : gris-bleu clair, un peu transparentes.
const DUREE_ECLABOUSSURE := 0.24      # Secondes que dure une éclaboussure (3 petites images).
const COULEUR_BRUME := Color(0.86, 0.88, 0.92)   # La brume : un blanc un peu gris.
const BRUME_MAX := 0.38               # La transparence d'une couche de brume, au plus épais (on voit toujours le héros).
const TAILLE_BRUME := 96              # La taille (en pixels) de l'image de brume, avant agrandissement.
const ECHELLE_BRUME := 3              # La brume est agrandie 3 fois : de gros « pixels » de brume, style pixel art.
const ECLAIR_MIN := 8.0               # Secondes au moins entre deux éclairs (pas fatigant pour les yeux)...
const ECLAIR_MAX := 16.0              # ... et au plus.
const DUREE_ECLAIR := 0.36            # Secondes que dure un éclair (deux flashs rapides).
const VOILE_ECLAIR := 0.32            # La force du flash blanc par-dessus l'écran (0,32 = pas aveuglant).
const TONNERRE_APRES := Vector2(0.6, 2.4)   # Le tonnerre arrive entre 0,6 et 2,4 secondes après l'éclair.
const FEUILLES_MAX := 12              # Au plus 12 feuilles en l'air à la fois (léger, pas partout).
const INTERVALLE_FEUILLE := Vector2(0.45, 1.2)   # Secondes entre deux feuilles qui partent d'un arbre.
const COULEURS_FEUILLES := [Color(0.95, 0.78, 0.25), Color(0.91, 0.56, 0.17), Color(0.82, 0.40, 0.13), Color(0.96, 0.86, 0.40)]   # Jaunes et orangées.
const FORMES_FEUILLE := [                # Les 3 images d'une feuille qui tourne en tombant (pixels allumés, le dernier = la tige, plus foncé) :
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2)],   # penchée vers la droite,
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 0), Vector2i(3, 1)],                   # vue de profil,
	[Vector2i(2, 0), Vector2i(3, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(0, 2)],   # penchée vers la gauche.
]
const AMBIANCES := {"pluie": "pluie", "orage": "orage", "nuageux": "vent"}   # Le son d'ambiance de chaque temps (les autres : aucun).

# ------------------------------------------------------------------ CE QUI EST COMMUN À TOUT LE JEU
static var saison := "fin_ete"        # La saison du chapitre en cours (voir SAISONS).
static var forcee := ""               # Un temps forcé par la touche de test ("" = le hasard du jour).
static var graine := 1271             # La graine du hasard de la météo (change toute la suite des jours).
static var sons_pour_test: Object = null   # Les tests mettent ici un faux « Sons » (pour vérifier les appels).
static var _ambiance_lancee := ""     # L'ambiance qu'on a demandée à Sons (pour l'arrêter quand il fait beau).
static var _brumes: Array[Texture2D] = []   # Les 2 images de brume (fabriquées une seule fois).
static var _deja_tires := {}          # Les temps déjà tirés : "graine|jour|lieu|saison" -> temps.

# ------------------------------------------------------------------ CE QUI EST PROPRE À CETTE CARTE
var zone: Zone                        # La carte où est cette météo.
var lieu := "village"                 # Le lieu (pour les probabilités).
var cible := ""                       # Le temps vers lequel on va (ou qu'on a).
var actuel := {}                      # Les réglages de MAINTENANT (mélange pendant un fondu).
var depart := {}                      # Les réglages au début du fondu.
var avancement := 1.0                 # L'avancement du fondu : 0 = début, 1 = fini.
var eclair := 0.0                     # La force de l'éclair en ce moment (0 = pas d'éclair, 1 = flash).
var nb_eclairs := 0                   # Le nombre d'éclairs depuis l'arrivée (pour les tests).
var gouttes: Array[Dictionary] = []   # Les gouttes : {"x", "y", "fin", "v"} (en pixels de l'écran).
var eclaboussures: Array[Dictionary] = []   # Les éclaboussures : {"ou" (pixels de la carte), "age"}.
var feuilles: Array[Dictionary] = []  # Les feuilles en l'air ou au sol : {"ou", "sol", "v", "phase", "couleur", "age", "posee"}.
var arbres: Array[Decor] = []         # Les arbres de la carte qui perdent leurs feuilles.
var hasard := RandomNumberGenerator.new()   # Le hasard des gouttes, des éclairs et des feuilles.
var _avant_eclair := 10.0             # Secondes avant le prochain éclair.
var _temps_eclair := -1.0             # Secondes depuis le début de l'éclair en cours (-1 = aucun).
var _tonnerre_dans := -1.0            # Secondes avant le tonnerre (-1 = aucun en attente).
var _etait_en_scene := false          # Vrai à l'image précédente si une cinématique tournait.
var _avant_feuille := 0.5             # Secondes avant la prochaine feuille.
var _derive := Vector2.ZERO           # Le chemin parcouru par la brume (elle dérive lentement).
var _a_recenser := true               # Vrai = la liste des arbres est à refaire.
var _calque_feuilles: Node2D          # Le calque où sont dessinées les feuilles.
var _calque_brume: Node2D             # Le calque de la brume.
var _voile_eclair: ColorRect          # Le flash blanc de l'éclair (par-dessus l'écran).


# ------------------------------------------------------------------ LE TEMPS DU JOUR (calcul pur, testé à part)

# Les probabilités pour un lieu et une saison : {temps: chances}, jamais négatives.
static func probas(nom_lieu := "village", s := "") -> Dictionary:
	if s == "":                                                  # (saison non donnée : celle du jeu)
		s = saison
	var p: Dictionary = (PROBAS.get(s, PROBAS["fin_ete"]) as Dictionary).duplicate()   # Celles de la saison...
	var bonus: Dictionary = PROBAS_LIEUX.get(nom_lieu, {})       # ... changées par le lieu.
	for t in bonus:
		p[t] = maxi(0, int(p.get(t, 0)) + int(bonus[t]))
	return p


# Le temps qu'il fait un jour donné, dans un lieu (le même nombre au hasard pour tous les lieux ce jour-là).
static func temps_du_jour(numero_jour: int, nom_lieu := "village", s := "") -> String:
	if numero_jour <= 1:                                         # Le 1er jour (le prologue) : beau temps.
		return "clair"
	if s == "":                                                  # (saison non donnée : celle du jeu)
		s = saison
	var cle := "%d|%d|%s|%s" % [graine, numero_jour, nom_lieu, s]   # Déjà calculé ? (les villageois demandent à chaque image)
	if _deja_tires.has(cle):
		return _deja_tires[cle]
	var resultat := _tirer(numero_jour, nom_lieu, s)
	_deja_tires[cle] = resultat                                  # (gardé pour la prochaine fois)
	return resultat


# Le vrai tirage au hasard du temps d'un jour (voir temps_du_jour).
static func _tirer(numero_jour: int, nom_lieu: String, s: String) -> String:
	var tirage := RandomNumberGenerator.new()                    # Un hasard propre à ce jour...
	tirage.seed = hash(graine * 100003 + numero_jour)            # ... toujours le même pour le même jour.
	var r := tirage.randf()                                      # Un nombre entre 0 et 1.
	var p := probas(nom_lieu, s)                                 # Les chances de chaque temps.
	var total := 0
	for t in TEMPS:
		total += int(p.get(t, 0))
	var cumul := 0.0
	for t in TEMPS:                                              # On avance dans l'ordre fixe des temps...
		cumul += float(p.get(t, 0)) / maxf(1.0, float(total))
		if r < cumul:                                            # ... jusqu'à celui où tombe le nombre.
			return t
	return "clair"                                               # (au cas où : beau temps)


# Le temps de maintenant dans un lieu (le temps forcé s'il y en a un).
static func temps_actuel(nom_lieu := "village") -> String:
	if forcee != "":                                             # Forcé par la touche de test :
		return forcee
	return temps_du_jour(Horloge.jour, nom_lieu)                 # Sinon : le hasard du jour.


# Vrai s'il pleut (pluie ou orage) dans ce lieu.
static func il_pleut(nom_lieu := "village") -> bool:
	return temps_actuel(nom_lieu) in ["pluie", "orage"]


# Vrai s'il pleut DEHORS dans cette carte (une carte avec météo). Sert aux villageois (pnj.gd).
static func pluie_sur(z: Zone) -> bool:
	return z != null and z.meteo != "" and z.exterieur and il_pleut(z.meteo)


# TOUCHE DE TEST : passe au temps forcé suivant (hasard -> clair -> nuageux -> pluie -> brouillard -> orage -> hasard).
static func forcer_suivant() -> String:
	var i := TEMPS.find(forcee)                                  # Où on en est (-1 = le hasard).
	forcee = TEMPS[i + 1] if i + 1 < TEMPS.size() else ""        # Le suivant (après l'orage : le hasard).
	return forcee


# Le nom du temps à afficher (pour la touche de test).
static func texte(nom_lieu := "village") -> String:
	return "%s%s" % [temps_actuel(nom_lieu), " (forcé)" if forcee != "" else ""]


# L'épaisseur du brouillard selon l'heure : épais le matin, il se lève vers midi, revient un peu le soir.
static func epaisseur_brume(h: float) -> float:
	if h < 9.0:                                                  # La nuit et le matin : épais.
		return 1.0
	if h < 13.0:                                                 # De 9 h à 13 h : il se lève doucement...
		return lerpf(1.0, 0.45, smoothstep(9.0, 13.0, h))
	if h < 18.0:                                                 # L'après-midi : léger.
		return 0.45
	return lerpf(0.45, 0.8, smoothstep(18.0, 22.0, h))           # Le soir : il revient un peu.


# Mélange deux réglages (k = 0 : le premier, k = 1 : le second).
static func melanger(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var r := {}
	for cle in b:
		r[cle] = lerpf(float(a.get(cle, b[cle])), float(b[cle]), k)
	return r


# ------------------------------------------------------------------ CONSTRUCTION

func _init() -> void:
	name = "Meteo"                                               # Son nom (les autres le retrouvent : monde.gd, tests).
	z_index = Z_PLUIE                                            # La pluie, devant tout le décor.
	z_as_relative = false
	hasard.seed = 4242                                           # (hasard des gouttes : toujours le même départ)
	_calque_brume = Node2D.new()                                 # Le calque de la brume...
	_calque_brume.name = "Brume"
	_calque_brume.z_index = Z_BROUILLARD
	_calque_brume.z_as_relative = false
	_calque_brume.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # (gros pixels nets)
	_calque_brume.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED   # (l'image se répète)
	_calque_brume.draw.connect(_dessiner_brume)
	add_child(_calque_brume)
	_calque_feuilles = Node2D.new()                              # Le calque des feuilles...
	_calque_feuilles.name = "Feuilles"
	_calque_feuilles.z_index = Z_FEUILLES
	_calque_feuilles.z_as_relative = false
	_calque_feuilles.draw.connect(_dessiner_feuilles)
	add_child(_calque_feuilles)


func _ready() -> void:
	add_to_group("meteo")                                        # (pour savoir s'il y a une météo dans le jeu)
	zone = get_parent() as Zone                                  # La carte = le parent.
	if zone:
		lieu = zone.meteo if zone.meteo != "" else "village"     # Le lieu (pour les probabilités).
		zone.child_entered_tree.connect(func(_n): _a_recenser = true)   # Un objet arrive : on refera la liste des arbres.
	cible = temps_actuel(lieu)                                   # Le temps de maintenant...
	actuel = (REGLAGES[cible] as Dictionary).duplicate()         # ... tout de suite (pas de fondu en arrivant).
	depart = actuel.duplicate()
	avancement = 1.0
	_avant_eclair = hasard.randf_range(3.0, ECLAIR_MAX)          # Le premier éclair (s'il y a de l'orage).
	var couche := CanvasLayer.new()                              # Le flash de l'éclair : une couche par-dessus le jeu...
	couche.name = "CoucheEclair"
	couche.layer = 35                                            # (sous les effets d'ouverture à 40, le voile à 90 et le HUD à 100)
	add_child(couche)
	_voile_eclair = ColorRect.new()                              # ... un rectangle blanc, transparent au départ.
	_voile_eclair.color = Color(1, 1, 1, 0)
	_voile_eclair.set_anchors_preset(Control.PRESET_FULL_RECT)
	_voile_eclair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(_voile_eclair)
	_maj_sons()                                                  # Le son du temps qu'il fait.
	_maj_vent_decors()                                           # Met le shader de vent à la bonne force.


func _exit_tree() -> void:
	if _ambiance_lancee != "" and is_inside_tree():             # On quitte la carte avec une ambiance de pluie :
		var arreter := Callable(Meteo, "_arreter_ambiance_orpheline").bind(get_tree(), _sons(), _ambiance_lancee)
		arreter.call_deferred()                                  # juste après le changement de carte, on regarde s'il faut l'arrêter.


# Arrête l'ambiance de météo si la nouvelle carte n'a pas de météo (sinon, la nouvelle météo s'en occupe).
static func _arreter_ambiance_orpheline(arbre: Variant, sons: Variant, nom: String) -> void:
	if not is_instance_valid(arbre) or not (arbre is SceneTree):        # L'arbre est déjà fermé : rien à faire.
		if _ambiance_lancee == nom:
			_ambiance_lancee = ""
		return
	if not (arbre as SceneTree).get_nodes_in_group("meteo").is_empty():   # Une autre météo est là : elle décide.
		return
	if is_instance_valid(sons) and sons.has_method("arreter_ambiance"):
		sons.arreter_ambiance(nom)                               # Plus de météo : l'ambiance s'éteint doucement.
	if _ambiance_lancee == nom:
		_ambiance_lancee = ""


# Vrai si la carte est dehors (on dessine la pluie, la brume et les feuilles).
func dehors() -> bool:
	return zone == null or zone.exterieur


# ------------------------------------------------------------------ À CHAQUE IMAGE

func _process(delta: float) -> void:
	var voulu := temps_actuel(lieu)                              # Le temps qu'il doit faire.
	if voulu != cible:                                           # Il change : un fondu commence.
		changer(voulu)
	if avancement < 1.0:                                         # Pendant le fondu :
		avancement = minf(1.0, avancement + delta / DUREE_FONDU)
		actuel = melanger(depart, REGLAGES[cible], smoothstep(0.0, 1.0, avancement))   # (doux au début et à la fin)
	_maj_ombres()                                                # Les ombres pâlissent par temps couvert.
	_maj_vent_decors()                                           # Le vent du décor suit la météo (plus fort par pluie/orage).
	var scene_en_cours := _en_scene()                            # Une cinématique est-elle en cours ?
	if scene_en_cours != _etait_en_scene:                        # Début ou fin de scène :
		_etait_en_scene = scene_en_cours
		_maj_sons()                                              # coupe ou reprend l'ambiance météo.
	_maj_eclairs(delta)                                          # Les éclairs et le tonnerre.
	if not dehors():                                             # Dedans : rien à dessiner.
		return
	_maj_gouttes(delta)                                          # La pluie...
	_derive += Vector2(5.0 + 6.0 * float(actuel["vent"]), 1.5) * delta   # ... la brume qui dérive...
	if _a_recenser:
		recenser_arbres()
	_maj_feuilles(delta)                                         # ... les feuilles.
	queue_redraw()                                               # On redessine la pluie,
	_calque_brume.queue_redraw()                                 # la brume,
	_calque_feuilles.queue_redraw()                              # et les feuilles.


# Commence un fondu vers un autre temps.
func changer(nouveau: String) -> void:
	depart = actuel.duplicate()                                  # On part de maintenant...
	cible = nouveau                                              # ... vers le nouveau temps...
	avancement = 0.0                                             # ... en DUREE_FONDU secondes.
	_maj_sons()


# Le temps qu'il fait vraiment à l'écran : le temps visé, ou "fondu" pendant un changement.
func temps_visible() -> String:
	return cible if avancement >= 1.0 else "fondu"


# ------------------------------------------------------------------ LA LUMIÈRE (appelée par monde.gd)

# Change la couleur de la lumière (celle de l'heure) selon la météo, la saison et l'éclair.
func teinter(c: Color) -> Color:
	var lum := c.get_luminance()                                 # La clarté de la lumière (1 le jour, 0,35 la nuit).
	var gris := Color(lum, lum, lum * 1.04)                      # La même clarté, sans couleur (un peu froide).
	var jour := clampf(lum, 0.0, 1.0)                            # (0,35 la nuit, 1 le jour : la nuit, la météo compte moins)
	var r := c.lerp(gris, float(actuel["gris"]) * lerpf(0.5, 1.0, jour))   # Plus gris par temps couvert (moins la nuit : le bleu de la nuit reste)...
	var sombre := float(actuel["sombre"]) * lerpf(0.2, 1.0, jour)   # ... plus sombre (bien moins la nuit : on voit toujours le chemin)...
	r = r.darkened(sombre)
	if saison in SAISONS_FEUILLES:                               # ... une lumière très légèrement plus chaude en fin d'été...
		r = Color(r.r, r.g * 0.985, r.b * 0.95)
	r = r.lerp(Color(0.95, 0.97, 1.0), eclair * 0.6)             # ... et l'éclair éclaire tout d'un coup.
	r.a = 1.0
	return r


# Les ombres pâlissent par temps couvert (on règle la transparence de tout le nœud « Ombres » d'un coup).
func _maj_ombres() -> void:
	if zone == null:
		return
	var ombres := zone.get_node_or_null("Ombres") as CanvasItem  # Les ombres de la carte (si elle en a).
	if ombres:
		ombres.modulate.a = float(actuel["ombres"]) if dehors() else 1.0


# Force du vent pour les décors et la fumée (plus forte par temps couvert, pluie et orage ; nulle dedans).
func force_vent_decor() -> float:
	if not dehors():                                             # À l'intérieur : aucun vent.
		return 0.0
	return float(actuel.get("vent", 0.2)) + 0.35 * clampf(float(actuel.get("pluie", 0.0)), 0.0, 1.0)   # Vent + rafales de pluie.


# Met à jour le shader de vent partagé par les décors et enseignes de la carte.
func _maj_vent_decors() -> void:
	Decor.regler_vent(force_vent_decor())                        # Un seul appel pour tout le monde.


# ------------------------------------------------------------------ LA PLUIE

# Le rectangle de la carte visible à l'écran (en pixels de la carte).
func vue() -> Rect2:
	var t := get_viewport().get_canvas_transform()               # Ce que fait la caméra (déplacement, zoom).
	var taille := get_viewport_rect().size                       # La taille de l'écran.
	var coin := t.affine_inverse() * Vector2.ZERO                # Le coin haut-gauche de l'écran, sur la carte.
	return Rect2(to_local(coin), taille / t.get_scale())         # (la taille, divisée par le zoom)


# Le nombre de gouttes voulu maintenant.
func nb_gouttes_voulu() -> int:
	return clampi(int(round(float(actuel["pluie"]) * GOUTTES_NORMALES)), 0, GOUTTES_MAX)


# Fait tomber les gouttes ; une goutte arrivée au sol fait une éclaboussure et repart d'en haut.
func _maj_gouttes(delta: float) -> void:
	var taille := vue().size
	var voulu := nb_gouttes_voulu()
	while gouttes.size() < voulu:                                # Pas assez de gouttes : on en ajoute (la pluie arrive)...
		gouttes.append(_nouvelle_goutte(taille, true))
	while gouttes.size() > voulu:                                # ... trop : on en retire (la pluie se calme).
		gouttes.pop_back()
	var penche := 0.12 + 0.25 * float(actuel["vent"])            # Le vent penche les gouttes.
	var coin := vue().position
	for i in gouttes.size():                                     # Chaque goutte tombe...
		var g := gouttes[i]
		g["y"] += g["v"] * delta
		g["x"] += g["v"] * penche * delta
		if g["y"] >= g["fin"]:                                   # ... arrivée au sol :
			eclaboussures.append({"ou": coin + Vector2(g["x"], g["fin"]), "age": 0.0})   # une éclaboussure,
			gouttes[i] = _nouvelle_goutte(taille, false)         # et elle repart d'en haut.
	for e in eclaboussures:                                      # Les éclaboussures vieillissent...
		e["age"] += delta
	eclaboussures = eclaboussures.filter(func(e): return e["age"] < DUREE_ECLABOUSSURE)   # ... et disparaissent.


# Une nouvelle goutte : elle tombera jusqu'à une case au hasard de l'écran (vue de dessus : la pluie tombe partout).
# au_milieu = vrai : elle peut déjà être en train de tomber (quand la pluie commence).
func _nouvelle_goutte(taille: Vector2, au_milieu: bool) -> Dictionary:
	var fin := hasard.randf_range(0.0, taille.y + 16.0)          # Où elle touchera le sol.
	var chute := hasard.randf_range(70.0, 200.0)                 # De quelle hauteur elle tombe.
	var y := fin - chute * (hasard.randf() if au_milieu else 1.0)
	return {"x": hasard.randf_range(-40.0, taille.x), "y": y, "fin": fin, "v": hasard.randf_range(VITESSE_GOUTTE.x, VITESSE_GOUTTE.y)}


# Dessine les gouttes (petits traits penchés, pixels nets) et les éclaboussures (3 petites images).
func _draw() -> void:
	if not dehors() or (gouttes.is_empty() and eclaboussures.is_empty()):
		return
	var coin := vue().position.floor()                           # Le coin de l'écran (en pixels entiers : pas de flou).
	var penche := 0.12 + 0.25 * float(actuel["vent"])
	for g in gouttes:                                            # Chaque goutte : un trait de 5 à 8 pixels.
		var bas := coin + Vector2(g["x"], g["y"]).floor()
		var longueur: float = 5.0 + (g["v"] - VITESSE_GOUTTE.x) / (VITESSE_GOUTTE.y - VITESSE_GOUTTE.x) * 3.0   # (les plus rapides : plus longues)
		draw_line(bas - Vector2(penche, 1.0) * longueur, bas, COULEUR_GOUTTE, 1.0)
	for e in eclaboussures:                                      # Chaque éclaboussure, selon son âge :
		var p: Vector2 = (e["ou"] as Vector2).floor()
		var k: float = e["age"] / DUREE_ECLABOUSSURE             # (0 = elle commence, 1 = elle finit)
		var c := Color(COULEUR_GOUTTE, 0.55 * (1.0 - k))         # (elle s'efface)
		if k < 0.33:                                             # 1re image : un point.
			draw_rect(Rect2(p, Vector2(1, 1)), c)
		elif k < 0.66:                                           # 2e image : deux gouttelettes qui sautent de côté.
			draw_rect(Rect2(p + Vector2(-2, -1), Vector2(1, 1)), c)
			draw_rect(Rect2(p + Vector2(2, -1), Vector2(1, 1)), c)
		else:                                                    # 3e image : un petit rond qui s'élargit.
			draw_rect(Rect2(p + Vector2(-3, 0), Vector2(2, 1)), c)
			draw_rect(Rect2(p + Vector2(2, 0), Vector2(2, 1)), c)


# ------------------------------------------------------------------ LA BRUME

# L'épaisseur de la brume maintenant (temps x heure).
func brume() -> float:
	return float(actuel["brouillard"]) * epaisseur_brume(Horloge.heure)


# Dessine les deux couches de brume, qui se répètent et dérivent chacune à sa vitesse.
func _dessiner_brume() -> void:
	var force := brume()
	if force <= 0.01 or not dehors():                            # Pas de brume : rien.
		return
	var images := images_brume()
	var v := vue()
	var cote := float(TAILLE_BRUME * ECHELLE_BRUME)              # La taille d'une image de brume, agrandie.
	for i in images.size():                                      # Deux couches...
		var decalage := _derive * (1.0 if i == 0 else -0.7) + Vector2(0, 37.0 * i)   # ... qui dérivent en sens contraires.
		var depart_x := floorf((v.position.x - decalage.x) / cote) * cote + decalage.x   # Le coin de la première image (alignée).
		var depart_y := floorf((v.position.y - decalage.y) / cote) * cote + decalage.y
		var debut := Vector2(depart_x, depart_y).floor()
		var r := Rect2(debut / ECHELLE_BRUME, (v.size + Vector2(cote, cote) * 2.0) / ECHELLE_BRUME)   # (en pixels de l'image)
		_calque_brume.draw_set_transform(Vector2.ZERO, 0.0, Vector2(ECHELLE_BRUME, ECHELLE_BRUME))  # Tout agrandi 3 fois.
		_calque_brume.draw_texture_rect(images[i], r, true, Color(COULEUR_BRUME, BRUME_MAX * force * (1.0 if i == 0 else 0.8)))
	_calque_brume.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Les 2 images de brume : du bruit doux (comme des nuages), en 4 niveaux nets (style pixel art). Fabriquées une fois.
static func images_brume() -> Array[Texture2D]:
	if _brumes.is_empty():
		for i in 2:
			var bruit := FastNoiseLite.new()                     # Un « bruit » : des taches douces, comme des nuages.
			bruit.seed = 77 + i * 31
			bruit.frequency = 0.035 + 0.02 * i
			bruit.fractal_octaves = 3
			var source := bruit.get_seamless_image(TAILLE_BRUME, TAILLE_BRUME)   # Une image qui se raccorde sur ses bords.
			var image := Image.create_empty(TAILLE_BRUME, TAILLE_BRUME, false, Image.FORMAT_RGBA8)
			for x in TAILLE_BRUME:
				for y in TAILLE_BRUME:
					var n := source.get_pixel(x, y).r            # La valeur du bruit (0 à 1).
					var a := clampf((n - 0.32) / 0.5, 0.0, 1.0)  # Seulement les taches claires...
					a = floorf(a * 4.0) / 4.0                    # ... en 4 niveaux nets (pas de dégradé lisse).
					image.set_pixel(x, y, Color(1, 1, 1, a))
			_brumes.append(ImageTexture.create_from_image(image))
	return _brumes


# ------------------------------------------------------------------ L'ORAGE

# Les éclairs (de temps en temps, pendant l'orage) et le tonnerre qui suit.
func _maj_eclairs(delta: float) -> void:
	if _en_scene():                                              # Une cinématique est en cours :
		_temps_eclair = -1.0                                     # on coupe un éventuel flash...
		eclair = 0.0
		_tonnerre_dans = -1.0                                    # ... et le tonnerre en attente...
		if _voile_eclair:
			_voile_eclair.color.a = 0.0                          # ... pour ne rien afficher par-dessus la scène.
		return
	if _tonnerre_dans >= 0.0:                                    # Un tonnerre attend :
		_tonnerre_dans -= delta
		if _tonnerre_dans < 0.0:                                 #   c'est le moment.
			var sons := _sons()
			if sons and sons.has_method("jouer_effet"):
				sons.jouer_effet("tonnerre")
	if float(actuel["eclairs"]) > 0.5:                           # Orage (bien installé) : un éclair de temps en temps.
		_avant_eclair -= delta
		if _avant_eclair <= 0.0:
			declencher_eclair()
	if _temps_eclair >= 0.0:                                     # Un éclair en cours :
		_temps_eclair += delta
		eclair = force_eclair(_temps_eclair)
		if _temps_eclair > DUREE_ECLAIR:                         #   fini.
			_temps_eclair = -1.0
			eclair = 0.0
	if _voile_eclair:                                            # Le flash blanc par-dessus l'écran (dehors seulement).
		_voile_eclair.color.a = eclair * VOILE_ECLAIR if dehors() else 0.0


# Un éclair maintenant (et le tonnerre un peu plus tard).
func declencher_eclair() -> void:
	_temps_eclair = 0.0
	eclair = 1.0
	nb_eclairs += 1
	_avant_eclair = hasard.randf_range(ECLAIR_MIN, ECLAIR_MAX)   # Le prochain, dans 8 à 16 secondes.
	_tonnerre_dans = hasard.randf_range(TONNERRE_APRES.x, TONNERRE_APRES.y)   # Le tonnerre, un peu après.


# La force d'un éclair selon le temps écoulé : un flash, un creux, un 2e flash plus faible, puis ça s'éteint.
static func force_eclair(t: float) -> float:
	if t < 0.06:
		return 1.0                                               # 1er flash.
	if t < 0.12:
		return 0.25                                              # Un creux.
	if t < 0.18:
		return 0.7                                               # 2e flash.
	return clampf(1.0 - (t - 0.18) / (DUREE_ECLAIR - 0.18), 0.0, 1.0) * 0.7   # Il s'éteint.


# ------------------------------------------------------------------ LES FEUILLES (saison)

# Refait la liste des arbres qui perdent leurs feuilles.
func recenser_arbres() -> void:
	_a_recenser = false
	arbres.clear()
	if zone == null:
		return
	for enfant in zone.get_children():
		if enfant is Decor and enfant.type in ARBRES_A_FEUILLES:
			arbres.append(enfant)


# Vrai si des feuilles tombent en cette saison, ici.
func feuilles_actives() -> bool:
	return saison in SAISONS_FEUILLES and dehors()


# Fait partir de temps en temps une feuille d'un arbre visible ; les feuilles voltigent, se posent, s'effacent.
func _maj_feuilles(delta: float) -> void:
	if feuilles_actives():
		_avant_feuille -= delta * (1.0 + float(actuel["vent"]))  # (plus de vent : plus de feuilles)
		if _avant_feuille <= 0.0:
			_avant_feuille = hasard.randf_range(INTERVALLE_FEUILLE.x, INTERVALLE_FEUILLE.y)
			if feuilles.size() < FEUILLES_MAX:
				lacher_feuille()
	var vent := 4.0 + 14.0 * float(actuel["vent"])               # Le vent pousse les feuilles de côté.
	for f in feuilles:
		f["age"] += delta
		if f["posee"]:                                           # Au sol : elle attend, puis s'efface.
			continue
		f["phase"] += delta * 3.0
		f["ou"] += Vector2(sin(f["phase"]) * 14.0 + vent, f["v"]) * delta   # Elle voltige en tombant.
		if f["ou"].y >= f["sol"]:                                # Arrivée au sol :
			f["ou"].y = f["sol"]
			f["posee"] = true
			f["age"] = 0.0
	feuilles = feuilles.filter(func(f): return not (f["posee"] and f["age"] > 2.5))   # Au sol depuis 2,5 s : partie.


# Une feuille quitte le feuillage d'un arbre visible (au hasard). Renvoie faux s'il n'y a pas d'arbre à l'écran.
func lacher_feuille() -> bool:
	var v := vue().grow(16.0)
	var visibles := arbres.filter(func(a): return is_instance_valid(a) and v.has_point(a.position))
	if visibles.is_empty():
		return false
	var arbre: Decor = visibles[hasard.randi_range(0, visibles.size() - 1)]
	var region := CatalogueDecors.region_de(arbre.type, arbre.variante)   # Le dessin de l'arbre.
	var coin := arbre.coin_dessin(region)                        # Son coin haut-gauche (depuis sa position).
	var haut := arbre.position.y + coin.y                        # Le haut du feuillage...
	var pied := haut + region.size.y                             # ... et le pied de l'arbre.
	var x := arbre.position.x + coin.x + hasard.randf_range(region.size.x * 0.15, region.size.x * 0.85)
	var y := hasard.randf_range(haut + region.size.y * 0.15, haut + region.size.y * 0.55)   # Dans le feuillage.
	feuilles.append({
		"ou": Vector2(x, y), "sol": pied + hasard.randf_range(-6.0, 22.0),   # Elle se pose autour du pied.
		"v": hasard.randf_range(13.0, 21.0), "phase": hasard.randf() * TAU,
		"couleur": COULEURS_FEUILLES[hasard.randi_range(0, COULEURS_FEUILLES.size() - 1)],
		"age": 0.0, "posee": false,
	})
	return true


# Dessine chaque feuille : 3 ou 4 pixels, dont la forme change quand elle tourne (elle « voltige »).
func _dessiner_feuilles() -> void:
	for f in feuilles:
		var forme: Array = FORMES_FEUILLE[1]                     # Posée : à plat (de profil)...
		if not f["posee"]:                                       # ... en l'air : elle tourne.
			forme = FORMES_FEUILLE[clampi(int((sin(f["phase"] * 1.7) + 1.0) * 1.5), 0, 2)]
		var a := 1.0 if not f["posee"] else clampf(1.0 - (f["age"] - 1.5), 0.0, 1.0)   # (au sol, elle s'efface à la fin)
		var c := Color(f["couleur"], a)
		var p: Vector2 = (f["ou"] as Vector2).floor()
		for i in forme.size():
			var pixel: Vector2i = forme[i]
			var teinte := c.darkened(0.25) if i == forme.size() - 1 else c   # (le dernier pixel plus foncé : la tige)
			_calque_feuilles.draw_rect(Rect2(p + Vector2(pixel), Vector2(1, 1)), teinte)


# ------------------------------------------------------------------ LES SONS

# L'autoload « Sons » (ou le faux des tests), ou null s'il n'existe pas.
func _sons() -> Object:
	if sons_pour_test:
		return sons_pour_test
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/Sons")


# Vrai si une cinématique est en cours (pour suspendre éclairs et sons météo).
func _en_scene() -> bool:
	if not is_inside_tree():                                     # Hors de l'arbre : pas de scène détectée.
		return false
	var monde := get_tree().get_first_node_in_group("monde") as Node   # Le monde en cours (s'il existe).
	if monde and monde.get("en_scene"):                          # Une scène bloque le monde :
		return true
	for c in get_tree().get_nodes_in_group("cinematiques"):      # Ou une cinématique autonome :
		if is_instance_valid(c) and c.get("en_cours"):
			return true
	return false


# Demande à Sons l'ambiance du temps visé (seulement si Sons et ses fonctions existent).
# (Dedans, Sons baisse lui-même l'ambiance : on entend la pluie étouffée.)
func _maj_sons() -> void:
	var sons := _sons()
	if sons == null:
		return
	var ambiance: String = "" if _en_scene() else AMBIANCES.get(cible, "")   # Le son de ce temps ("" = aucun, coupé pendant une scène).
	if _ambiance_lancee != "" and _ambiance_lancee != ambiance and sons.has_method("arreter_ambiance"):
		sons.arreter_ambiance(_ambiance_lancee)                  # L'ancienne ambiance s'éteint (ex : la pluie s'arrête)...
		_ambiance_lancee = ""
	if ambiance != "" and sons.has_method("jouer_ambiance"):       # ... et la nouvelle commence (pluie, orage, vent).
		sons.jouer_ambiance(ambiance)
		_ambiance_lancee = ambiance
