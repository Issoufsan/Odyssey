# interieur.gd : la BASE de tous les intérieurs (maison, boulangerie, auberge...).
# Une pièce rectangulaire est construite par le code, comme Valcreux :
#   1. le noir tout autour (la pièce est centrée dans un cadre au moins aussi grand que l'écran) ;
#   2. le plancher ;
#   3. le mur du fond (avec sa HAUTEUR : 2 ou 3 rangées de briques, de pierre ou de colombages) ;
#   4. le dessus des murs (le « bord » vu d'en haut) tout autour, avec un trou en bas pour la porte ;
#   5. les meubles (chaque intérieur écrit sa fonction meubler()) ;
#   6. la sortie vers Valcreux, sur la case de la porte.
#
# LES COORDONNÉES DE LA PIÈCE (utilisées par meubler()) :
#   (0, 0) = la case de plancher en haut à gauche, juste sous le mur du fond.
#   x va vers la droite (0 à largeur - 1), y vers le bas (0 à profondeur - 1).
#   y = -1 : la rangée du bas du mur du fond (on y accroche les tableaux, les épées...).
#   y = profondeur : la rangée du bas, celle de la porte.
#
#      ┌──────────────────┐   <- dessus du mur (bord)
#      │▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│   <- mur du fond (y = -3, -2, -1)
#      │▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│
#      │▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│
#      │..................│   <- plancher (y = 0)
#      │..................│
#      │.........E........│   <- E = case d'entrée (là où le héros apparaît)
#      └─────────┘P└──────┘   <- P = la porte (la sortie vers Valcreux)

class_name Interieur  # Utilisable partout sous le nom « Interieur ».
extends Zone  # Un intérieur est une carte (zone.gd).

const MURS := "res://assets/graphismes/lpc/batiments/murs/lpc-walls/lpc-walls/walls.png"   # Les murs (faces et dessus).
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"                               # Le village, où mène la porte.
const ECRAN := Vector2i(20, 12)          # La taille de l'écran, en cases (640 x 360 pixels ≈ 20 x 11,25 cases).
const SOURCE_MURS := 0                   # Numéro de la planche des murs dans le jeu de tuiles.
const SOURCE_SOLS := 1                   # Numéro de la planche des sols.
const SOURCE_NOIR := 2                   # Numéro de la tuile toute noire (le vide autour de la pièce).

# ------------------------------------------------------------------ RÉGLAGES (chaque intérieur les change dans _init)
var largeur := 10                        # Largeur du plancher, en cases.
var profondeur := 6                      # Profondeur du plancher (du mur du fond à la porte), en cases.
var hauteur_mur := 3                     # Hauteur du mur du fond, en cases (2 ou 3).
var porte := 4                           # La colonne de la porte (comptée depuis la gauche du plancher).
var case_dehors := Vector2i.ZERO         # La case de Valcreux où le héros réapparaît en sortant (devant la porte).
var zone_dehors := VALCREUX              # La carte où mène la porte (Valcreux ; la carte de test pour l'intérieur de test).
var textes := {}                         # Textes propres à cette pièce : type d'objet -> texte (remplace le texte par défaut).

# Ce qu'on lit en regardant les objets (E), si la pièce ne dit pas autre chose.
const TEXTES_PAR_DEFAUT := {
	"placard": "Des étagères pleines de bocaux, de livres et de bibelots.",
	"cheminee": "Le feu crépite doucement. Il fait bon.",
	"flammes_cheminee": "Le feu crépite doucement. Il fait bon.",
	"lit": "Un lit bien fait. Ce n'est pas le tien.",
	"horloge_murale": "Tic... tac... L'horloge ne s'arrête jamais.",
	"horloge": "Tic... tac... L'horloge ne s'arrête jamais.",
	"carte_murale": "Une vieille carte de la région. Hautegarde est loin, au nord-est.",
	"epees_murales": "Des épées bien entretenues, accrochées au mur.",
	"bouclier": "Un bouclier cabossé. Il a dû servir.",
	"fenetre": "Dehors, la vie du village continue.",
	"vitrail": "La lumière traverse le vitrail : bleu, or et violet.",
	"coffre_bois": "Un coffre fermé à clé.",
	"commode": "Une commode aux tiroirs bien rangés.",
	"orgue": "Un vieil orgue. Il manque quelques touches.",
	"enclume_forge": "Une enclume massive, marquée de mille coups de marteau.",
	"forge": "La chaleur du foyer te brûle presque le visage.",
	"foyer_forge": "Des braises rouges. La chaleur est étouffante.",
	"four_fonte": "Un four de fonte. Ça sent le métal chaud.",
	"rouet": "Un rouet. La laine attend d'être filée.",
	"tissus": "Des rouleaux de tissu de toutes les couleurs.",
	"pain": "Ça sent le pain chaud !",
	"bouteilles": "Des bouteilles de cidre et de vin.",
	"tableau": "Un tableau d'un paysage lointain.",
	"porte_close": "Une porte fermée. Ce n'est pas chez toi.",
	"ratelier_armes": "Des armes neuves, prêtes à être vendues.",
	"planche_outils": "Des outils bien rangés : marteaux, pinces, limes.",
}
var style_mur := Vector2i(24, 20)        # Le mur du fond : le coin haut-gauche de son bloc (4 x 3 tuiles) dans la planche des murs.
var colonnes_mur := 4                    # Combien de colonnes différentes a ce mur avant de se répéter.
var style_bord := Vector2i(0, 7)         # Le dessus des murs : le coin haut-gauche de son cadre (3 x 3 tuiles).
var style_sol := Vector2i(4, 37)         # Le plancher : sa première tuile dans la planche des sols.
var motif_sol := Vector2i(2, 2)          # La taille du motif du plancher (il se répète tous les 2 x 2, par exemple).

# ------------------------------------------------------------------ CALCULÉ PENDANT LA CONSTRUCTION
var origine := Vector2i.ZERO             # Le coin haut-gauche de la pièce (le coin du bord), en cases de la carte.
var murs: TileMapLayer                   # Le calque des murs (faces et dessus), au-dessus du plancher.
var sortie: Sortie                       # La sortie vers Valcreux.

static var _jeu_de_tuiles: TileSet       # Le jeu de tuiles des intérieurs, fabriqué une seule fois pour tous.


func _ready() -> void:  # Quand la carte arrive dans le jeu : elle se construit.
	_preparer_calques()                  # Les calques "Sol", "Obstacles" et "Murs".
	_construire_piece()                  # Le noir, le plancher, les murs, le bord, la porte.
	meteo = "village"                    # La météo du village : rien de dessiné dedans, seulement la pluie entendue (étouffée).
	super()                              # zone.gd : calques, tri devant/derrière...
	obstacles.visible = false            # Les obstacles sont une carte invisible (les murs ont leur propre dessin).
	meubler()                            # Les meubles (écrits par chaque intérieur).
	_donner_textes()                     # Ce qu'on lit en regardant les objets.
	_poser_sortie()                      # La porte vers Valcreux.


# À écrire dans chaque intérieur : pose les meubles, les objets, les lumières.
func meubler() -> void:  # Les meubles, les objets et les lumières.
	pass                                 # (rien par défaut)


# ------------------------------------------------------------------ COORDONNÉES

# La taille de la pièce, en cases (bords compris).
func taille_piece() -> Vector2i:  # (voir l'explication au-dessus)
	return Vector2i(largeur + 2, hauteur_mur + profondeur + 2)   # Bord gauche + plancher + bord droit ; bord haut + mur + plancher + bord bas.


# Les bords de la carte = la pièce seule (pas le cadre noir) : la caméra centre ainsi la pièce au pixel près,
# même quand sa largeur est impaire (bug vu sur les captures : chapelle décalée d'une demi-case).
func bords_en_cases() -> Rect2i:
	return rect_piece()


# Le rectangle de la pièce (bords compris), en cases de la carte.
func rect_piece() -> Rect2i:  # (voir l'explication au-dessus)
	return Rect2i(origine, taille_piece())  # Depuis le coin, de la taille de la pièce.


# Le rectangle du plancher seul, en cases de la carte.
func rect_plancher() -> Rect2i:  # (voir l'explication au-dessus)
	return Rect2i(ici(0, 0), Vector2i(largeur, profondeur))  # Depuis la première case du plancher.


# Passe des coordonnées de la pièce (voir le dessin en haut) aux cases de la carte.
func ici(x: int, y: int) -> Vector2i:  # (voir l'explication au-dessus)
	return origine + Vector2i(1 + x, 1 + hauteur_mur + y)   # +1 pour le bord, + la hauteur du mur.


# La case où le héros apparaît en entrant : juste au-dessus de la porte (il regarde vers le haut).
func case_entree() -> Vector2i:  # (voir l'explication au-dessus)
	return ici(porte, profondeur - 1)  # La dernière rangée du plancher, dans la colonne de la porte.


# La case de la porte (celle de la sortie).
func case_porte() -> Vector2i:  # (voir l'explication au-dessus)
	return ici(porte, profondeur)  # La rangée du bord du bas, dans la colonne de la porte.


# ------------------------------------------------------------------ CONSTRUCTION DE LA PIÈCE

# Le jeu de tuiles : la planche des murs, celle des sols, et une tuile noire.
static func jeu_de_tuiles() -> TileSet:  # (voir l'explication au-dessus)
	if _jeu_de_tuiles == null:                                    # Pas encore fabriqué :
		var jeu := TileSet.new()                                  #   un nouveau jeu de tuiles,
		jeu.tile_size = Vector2i(32, 32)                          #   des tuiles de 32 x 32 pixels.
		for numero in [SOURCE_MURS, SOURCE_SOLS]:                 #   Les deux planches...
			var planche := TileSetAtlasSource.new()               #   ... chacune devient une « source »,
			planche.texture = load(MURS if numero == SOURCE_MURS else CatalogueDecors.SOLS)  # avec son image,
			planche.texture_region_size = Vector2i(32, 32)        #   découpée en cases de 32 px.
			jeu.add_source(planche, numero)                       #   Ajoutée avec son numéro.
		var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)  # Une petite image...
		image.fill(Color.BLACK)                                   #   ... toute noire.
		var noir := TileSetAtlasSource.new()                      #   Sa source :
		noir.texture = ImageTexture.create_from_image(image)      #   l'image noire,
		noir.texture_region_size = Vector2i(32, 32)               #   une seule case,
		noir.create_tile(Vector2i.ZERO)                           #   une seule tuile.
		jeu.add_source(noir, SOURCE_NOIR)                         #   Ajoutée.
		_jeu_de_tuiles = jeu                                      #   Gardé pour les prochaines fois.
	return _jeu_de_tuiles                                         # Le jeu de tuiles.


# Pose une tuile d'une planche sur un calque (et crée la tuile dans la planche si besoin).
func _tuile(calque: TileMapLayer, c: Vector2i, source: int, tuile: Vector2i) -> void:  # (voir l'explication au-dessus)
	var planche := jeu_de_tuiles().get_source(source) as TileSetAtlasSource  # La planche.
	if not planche.has_tile(tuile):                               # Cette tuile n'existe pas encore :
		planche.create_tile(tuile)                                #   on la crée.
	calque.set_cell(c, source, tuile)                             # Posée.


# Crée les calques : "Sol" et "Obstacles" (attendus par zone.gd), et "Murs".
func _preparer_calques() -> void:  # (voir l'explication au-dessus)
	for nom in ["Sol", "Obstacles", "Murs"]:                      # Les trois calques.
		var calque := TileMapLayer.new()                          # Un nouveau calque...
		calque.name = nom                                         # ... avec son nom,
		calque.tile_set = jeu_de_tuiles()                         # ... et les tuiles des intérieurs.
		add_child(calque)                                         # Ajouté à la carte.
	murs = $Murs                                                  # On garde le calque des murs.
	murs.z_index = -9                                             # Au-dessus du plancher (-10), sous les objets plats (-5).


# Construit la pièce : le noir, le plancher, le mur du fond, le bord, la porte.
func _construire_piece() -> void:  # (voir l'explication au-dessus)
	var piece := taille_piece()                                   # La taille de la pièce.
	var cadre := Vector2i(maxi(piece.x, ECRAN.x), maxi(piece.y, ECRAN.y))   # Le cadre : au moins la taille de l'écran.
	origine = (cadre - piece) / 2                                 # La pièce est centrée dans le cadre.
	var sol_carte: TileMapLayer = $Sol                            # Le calque du sol.
	var bloque: TileMapLayer = $Obstacles                         # Le calque des obstacles (invisible).
	for x in cadre.x:                                             # 1. LE NOIR : tout le cadre...
		for y in cadre.y:  # (chaque rangée)
			_tuile(sol_carte, Vector2i(x, y), SOURCE_NOIR, Vector2i.ZERO)   # ... est noir,
			_tuile(bloque, Vector2i(x, y), SOURCE_NOIR, Vector2i.ZERO)      # ... et bloqué.
	for x in largeur:                                             # 2. LE PLANCHER :
		for y in profondeur:  # (chaque rangée)
			var c := ici(x, y)                                    #   chaque case du plancher...
			_tuile(sol_carte, c, SOURCE_SOLS, style_sol + Vector2i(x % motif_sol.x, y % motif_sol.y))  # ... reçoit sa tuile du motif,
			bloque.erase_cell(c)                                  #   ... et on peut y marcher.
	var rangees := [0, 1, 2] if hauteur_mur >= 3 else [0, 2]      # 3. LE MUR DU FOND : 3 rangées, ou 2 (le haut et le bas du bloc).
	for x in largeur:                                             #   Chaque colonne...
		for r in rangees.size():                                  #   ... chaque rangée du mur :
			_tuile(murs, ici(x, r - rangees.size()), SOURCE_MURS, style_mur + Vector2i(x % colonnes_mur, rangees[r]))  # sa tuile.
	var g := origine.x                                            # 4. LE BORD : la colonne de gauche,
	var d := origine.x + piece.x - 1                              #   celle de droite,
	var h := origine.y                                            #   la rangée du haut,
	var b := origine.y + piece.y - 1                              #   celle du bas.
	_tuile(murs, Vector2i(g, h), SOURCE_MURS, style_bord)                         # Coin haut-gauche.
	_tuile(murs, Vector2i(d, h), SOURCE_MURS, style_bord + Vector2i(2, 0))        # Coin haut-droit.
	_tuile(murs, Vector2i(g, b), SOURCE_MURS, style_bord + Vector2i(0, 2))        # Coin bas-gauche.
	_tuile(murs, Vector2i(d, b), SOURCE_MURS, style_bord + Vector2i(2, 2))        # Coin bas-droit.
	for x in range(g + 1, d):                                     # Le haut et le bas :
		_tuile(murs, Vector2i(x, h), SOURCE_MURS, style_bord + Vector2i(1, 0))    #   en haut,
		if Vector2i(x, b) != case_porte():                        #   en bas, sauf à la porte.
			_tuile(murs, Vector2i(x, b), SOURCE_MURS, style_bord + Vector2i(1, 2))  # Le bord du bas.
	for y in range(h + 1, b):                                     # Les côtés :
		_tuile(murs, Vector2i(g, y), SOURCE_MURS, style_bord + Vector2i(0, 1))    #   à gauche,
		_tuile(murs, Vector2i(d, y), SOURCE_MURS, style_bord + Vector2i(2, 1))    #   à droite.
	var p := case_porte()                                         # 5. LA PORTE : un passage dans le bord du bas.
	_tuile(sol_carte, p, SOURCE_SOLS, style_sol + Vector2i(porte % motif_sol.x, profondeur % motif_sol.y))  # Le plancher continue,
	bloque.erase_cell(p)                                          # et on peut y marcher (pour sortir).


# La sortie vers Valcreux, sur la case de la porte.
func _poser_sortie() -> void:  # (voir l'explication au-dessus)
	sortie = Sortie.new()                                         # Une nouvelle sortie...
	sortie.name = "VersValcreux"                                  # ... avec son nom,
	sortie.cases = Rect2i(case_porte(), Vector2i.ONE)             # ... sur la case de la porte,
	sortie.zone_cible = zone_dehors                               # ... vers le village,
	sortie.nom_destination = "Sortir"                             # ... (bandeau : « → Sortir [E] »),
	sortie.case_arrivee = case_dehors                             # ... le héros arrive devant le bâtiment,
	sortie.regard_arrivee = Vector2i.DOWN                         # ... en regardant vers le bas (il sort).
	add_child(sortie)                                             # Ajoutée à la carte.
	occuper(case_porte(), self)                                   # Le seuil ne se marche pas : on sort avec E, face à la porte.


# Donne un texte à chaque objet de la pièce (texte de la pièce, sinon texte par défaut).
func _donner_textes() -> void:
	for d in get_children():
		if d is Decor and d.texte_perso == "":
			d.texte_perso = textes.get(d.type, TEXTES_PAR_DEFAUT.get(d.type, ""))


# Pose un habitant (immobile, qui parle) sur la case libre la plus proche de (x, y) dans la pièce.
# HEURES DE PRÉSENCE (facultatif) : son_horaire = l'emploi du temps du villageois (horaires_valcreux.gd) et
# maison = le nom de CE bâtiment dans Valcreux (ex : "Boulangerie"). L'habitant n'est alors là que lorsque son horaire
# le met dans ce bâtiment, réveillé : jamais à deux endroits à la fois. Sans horaire : il est toujours là (comme avant).
func habitant(nom: String, dessin: String, x: int, y: int, lignes: Array, regard := Vector2i.DOWN, son_horaire: Array = [], maison := "") -> Pnj:
	var c := ici(x, y)
	var place := c
	for r in 4:                                                   # Cherche une case libre autour (rayon 0 à 3).
		var trouve := false
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				var essai := c + Vector2i(dx, dy)
				if not trouve and rect_plancher().has_point(essai) and est_libre(essai) and essai != case_entree():
					place = essai
					trouve = true
		if trouve:
			break
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.se_promene = false                                          # Il reste à sa place (derrière son comptoir...).
	p.repliques.assign(lignes)
	p.regard = regard
	p.zone = self
	p.position = Vector2(place) * 32
	add_child(p)
	if not son_horaire.is_empty():                                # Il a des heures de présence :
		presences[p] = [son_horaire, maison]                      #   on les retient...
		_maj_presence(p)                                          #   ... et on le montre (ou le cache) tout de suite.
	return p


# ------------------------------------------------------------------ HEURES DE PRÉSENCE DES HABITANTS

var presences := {}                      # Habitant -> [son horaire, le nom du bâtiment] (seulement ceux qui ont des heures).
var _attente_presence := 0.0             # Secondes avant de revérifier qui est là (pas besoin à chaque image).


func _process(delta: float) -> void:
	super(delta)                                                  # zone.gd : la transparence des objets près du héros.
	_attente_presence -= delta                                    # Une fois toutes les demi-secondes...
	if _attente_presence > 0.0:
		return
	_attente_presence = 0.5
	for p in presences:                                           # ... chaque habitant à heures de présence
		_maj_presence(p)                                          # ... arrive ou s'en va selon l'heure.


# Vrai si l'habitant doit être dans la pièce à l'heure qu'il est.
func doit_etre_la(p: Pnj) -> bool:
	if not presences.has(p):                                      # Pas d'heures de présence : toujours là.
		return true
	return Horaire.est_dans(presences[p][0], presences[p][1], Horloge.heure)   # Selon son horaire.


# Montre (il occupe sa case) ou cache (il libère sa case) un habitant selon l'heure.
func _maj_presence(p: Pnj) -> void:
	var la := doit_etre_la(p)                                     # Doit-il être là ?
	if la == p.visible or p.en_discussion:                        # Déjà comme il faut (ou il parle au héros : on attend la fin).
		return
	if la:                                                        # Il arrive :
		if not est_libre(p.case, p):                              #   quelqu'un est sur sa place (le héros) : il attendra.
			return
		occuper(p.case, p)                                        #   il reprend sa place,
		p.visible = true                                          #   et on le voit.
	else:                                                         # Il s'en va (il est ailleurs dans le village, ou il dort) :
		liberer(p.case, p)                                        #   sa place redevient libre,
		p.visible = false                                         #   et on ne le voit plus.


# ------------------------------------------------------------------ OUTILS POUR MEUBLER

# Pose un meuble sur une case de la pièce. Renvoie le décor.
func poser(nom: String, x: int, y: int, variante := 0) -> Decor:  # (voir l'explication au-dessus)
	return Decor.poser(self, nom, ici(x, y), variante)            # Posé avec les coordonnées de la pièce.


# Accroche un objet au mur du fond, dans la colonne x, à « hauteur » pixels au-dessus du plancher.
# (décalage : quelques pixels vers la droite ou la gauche, pour centrer entre deux colonnes.)
func accrocher(nom: String, x: int, hauteur: int, variante := 0, decalage := 0) -> Decor:  # (voir l'explication au-dessus)
	var d := Decor.poser(self, nom, ici(x, -1), variante, true)   # Posé sur la rangée du bas du mur...
	_deplacer_dessin(d, Vector2(decalage, -hauteur))              # ... puis le dessin monte sur le mur.
	return d                                                      # Renvoyé.


# Pose un petit objet SUR un meuble (pain, bougie...) : posé sur la case, son dessin est levé de « levee » pixels.
# La case doit déjà être bloquée par le meuble (l'objet lui-même ne bloque rien).
func poser_sur(nom: String, x: int, y: int, levee: Vector2, variante := 0) -> Decor:  # (voir l'explication au-dessus)
	var d := Decor.poser(self, nom, ici(x, y), variante, true)    # Posé sur la case du meuble (exprès)...
	_deplacer_dessin(d, levee)                                    # ... et levé sur son plateau.
	return d                                                      # Renvoyé.


# Déplace le dessin d'un décor (et sa lumière) sans changer sa case : il reste trié au même endroit.
func _deplacer_dessin(d: Decor, de: Vector2) -> void:  # (voir l'explication au-dessus)
	for enfant in d.get_children():                               # Chaque morceau du décor...
		if enfant is Node2D:                                      # ... (dessins et lumière)
			enfant.position += de                                 # ... est déplacé.


# Pose un comptoir horizontal de « longueur » cases à partir de la case (x, y) (y = la rangée du devant).
# speciaux : {numéro du morceau : variante} pour mettre un évier, un fourneau... à cet endroit.
func comptoir(x: int, y: int, longueur: int, speciaux := {}) -> void:  # (voir l'explication au-dessus)
	for i in longueur:                                            # Chaque morceau...
		var v := 1                                                # ... le milieu,
		if i == 0:                                                # ... sauf au bout gauche,
			v = 0  # (variante du bout gauche)
		elif i == longueur - 1:                                   # ... et au bout droit.
			v = 2  # (variante du bout droit)
		poser("comptoir", x + i, y, speciaux.get(i, v))           # Posé (ou le morceau spécial demandé).


# Ajoute une lumière (sans objet) au centre d'une case de la pièce, décalée de quelques pixels si besoin.
func lumiere(x: int, y: int, rayon: float, couleur: Color, puissance := 1.0, scintille := true, decalage := Vector2.ZERO) -> Lumiere:  # (voir l'explication au-dessus)
	var l := Lumiere.new()                                        # Une nouvelle lumière...
	l.rayon = rayon                                               # ... sa taille,
	l.couleur_lumiere = couleur                                   # ... sa couleur,
	l.puissance = puissance                                       # ... sa force,
	l.scintille = scintille                                       # ... si elle vacille,
	l.nuit_seulement = false                                      # ... toujours allumée (on est dedans),
	l.position = Vector2(ici(x, y) * 32) + Vector2(16, 16) + decalage   # ... au centre de la case.
	add_child(l)                                                  # Ajoutée à la carte.
	return l                                                      # Renvoyée.


# Pose une cheminée allumée (la cheminée de briques + les flammes dedans). (x, y) = sa case gauche.
func cheminee(x: int, y: int) -> void:  # (voir l'explication au-dessus)
	poser("cheminee", x, y)                                       # Les briques (bloquent 2 cases)...
	poser("flammes_cheminee", x, y)                               # ... et le feu dedans (avec sa lumière).
