# effets_ciel.gd : les effets de la scène d'OUVERTURE, dessinés par le code, en pixel art :
#   - un ciel de nuit (dégradé tramé, étoiles, collines et village de Valcreux en silhouette) ;
#   - une fissure lumineuse qui s'ouvre en travers du ciel (« le ciel qui se fend ») ;
#   - sept lumières qui jaillissent de la fissure, éclatent en étincelles et tombent vers le monde.
# Tout est fait de petits carrés d'UN pixel du jeu (jamais de trait lisse) : ça reste du pixel art.
# La cinématique (cinematique.gd) le pose sur une couche d'écran et fait monter "ouverture" de 0 à 1.

class_name EffetsCiel                                       # Utilisable partout sous le nom "EffetsCiel".
extends Node2D                                              # Un dessin 2D, posé sur une couche d'écran.

# La trame de Bayer 4 x 4 : pour mélanger deux couleurs par petits points réguliers (comme les vieux jeux).
const TRAME := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]] # (Chaque case : à partir de quel « seuil » on pose la 2e couleur.)
# Les couleurs du ciel, du haut (nuit noire) jusqu'à l'horizon (violet sombre).
const COULEURS_CIEL := [Color(0.02, 0.02, 0.07), Color(0.04, 0.04, 0.12), Color(0.06, 0.05, 0.16), Color(0.10, 0.07, 0.21), Color(0.15, 0.09, 0.26), Color(0.22, 0.12, 0.29)] # 6 couleurs, du haut vers le bas.
# Les couleurs des sept lumières (chacune un peu différente, toutes claires).
const COULEURS_LUMIERES := [Color(1.0, 0.85, 0.45), Color(0.55, 0.8, 1.0), Color(1.0, 0.5, 0.45), Color(0.6, 1.0, 0.6), Color(0.85, 0.6, 1.0), Color(1.0, 1.0, 0.85), Color(0.5, 1.0, 0.95)] # Or, bleu, rouge, vert, violet, blanc, turquoise.
const GRAVITE := 70.0             # Les lumières retombent (pixels par seconde, chaque seconde).
const LONGUEUR_TRAINEE := 24      # Nombre de positions gardées pour la traînée de chaque lumière.

var ouverture := 0.0              # 0 = ciel intact ; 0 à 0,35 = la fissure court ; 0,35 à 1 = elle s'ouvre.
var taille := Vector2i(640, 360)  # La taille de l'écran (en pixels du jeu), lue au démarrage.

var _ciel: ImageTexture           # L'image du ciel (calculée une seule fois : rapide).
var _halo: ImageTexture           # Une tache de lumière ronde, tramée (pour les lueurs des sept lumières).
var _halo_large: ImageTexture     # La grande lueur ovale autour de la fissure ouverte (dessinée à sa vraie taille : trame nette).
var _halo_coeur: ImageTexture     # La petite lueur ovale, plus claire, au cœur de la fissure.
var _lueurs: Node2D               # Le calque des lumières : les couleurs s'ADDITIONNENT (ça brille).
var _fissure_y := PackedInt32Array()   # La hauteur de la fissure pour chaque colonne de pixels.
var _x_debut := 0                 # La colonne où la fissure commence (à gauche)...
var _x_fin := 0                   # ... celle où elle finit (à droite)...
var _x_centre := 0                # ... et celle où elle se fend en premier.
var _branches: Array = []         # Les petites fêlures autour : [colonne de départ, liste de pixels].
var _etoiles_vives: Array = []    # Les étoiles qui scintillent : [position, vitesse, décalage].
var _lumieres: Array = []         # Les sept lumières (une fois lancées).
var _etincelles: Array = []       # Les étincelles des lumières qui éclatent.
var _temps := 0.0                 # Le temps écoulé (pour scintiller, palpiter).
var _hasard := RandomNumberGenerator.new()   # Un tirage au sort... toujours le même (graine fixe) : la scène est identique à chaque fois.


# Appelée au démarrage : on prépare tout ce qui ne change pas.
func _ready() -> void:
	_hasard.seed = 7                                          # Graine fixe (7, comme les sept lumières).
	var vue := get_viewport().get_visible_rect().size         # La taille de l'écran en pixels du jeu.
	taille = Vector2i(int(vue.x), int(vue.y))               # (En nombres entiers.)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST        # Pixels nets (pas de flou quand on agrandit).
	_ciel = ImageTexture.create_from_image(_dessiner_ciel())  # Le ciel, une fois pour toutes.
	_halo = ImageTexture.create_from_image(_dessiner_halo(48, 48))   # La tache de lumière ronde.
	_preparer_fissure()                                       # Le tracé de la fissure (en zigzag).
	_halo_large = ImageTexture.create_from_image(_dessiner_halo(int(taille.x * 1.1), int(taille.y * 0.6)))    # Les lueurs ovales de la fissure,
	_halo_coeur = ImageTexture.create_from_image(_dessiner_halo(int(taille.x * 0.5), int(taille.y * 0.22)))   # à leur taille d'affichage (jamais étirées).
	for i in 16:                                              # 16 étoiles qui scintillent.
		_etoiles_vives.append([Vector2i(_hasard.randi_range(4, taille.x - 5), _hasard.randi_range(4, int(taille.y * 0.6))), _hasard.randf_range(1.5, 3.5), _hasard.randf_range(0.0, TAU)]) # [position, vitesse du scintillement, décalage]
	_lueurs = Node2D.new()                                    # Le calque des lumières...
	var melange := CanvasItemMaterial.new()                 # Un « matériau » qui dit comment mélanger les couleurs...
	melange.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD    # ... en mode « addition » : la lumière éclaircit ce qu'il y a dessous.
	_lueurs.material = melange                              # (posé sur le calque des lumières)
	_lueurs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST # Pixels nets là aussi.
	add_child(_lueurs)                                      # (Ajouté après le ciel : dessiné par-dessus.)
	_lueurs.draw.connect(_dessiner_lueurs)                    # Quand il faut le dessiner : notre fonction.


# À chaque image : les lumières bougent, tout est redessiné.
func _process(delta: float) -> void:
	_temps += delta                                         # Le temps passe...
	_bouger_lumieres(delta)                                 # ... les lumières bougent...
	queue_redraw()                                            # Redessine le ciel (étoiles qui scintillent).
	_lueurs.queue_redraw()                                    # Redessine les lumières.


# ================================================================== LE CIEL (image fixe)

# Dessine le ciel de nuit dans une image : dégradé tramé, étoiles, collines, village.
func _dessiner_ciel() -> Image:
	var image := Image.create(taille.x, taille.y, false, Image.FORMAT_RGBA8) # Une image vide, de la taille de l'écran.
	var n := COULEURS_CIEL.size()                           # Le nombre de couleurs du dégradé.
	for y in taille.y:                                        # Le dégradé, ligne par ligne :
		var v := float(y) / taille.y * (n - 1)                # où en est-on entre les couleurs (ex : 2,4 = entre la 3e et la 4e) ;
		var bande := mini(int(v), n - 2)                      # la couleur du dessus...
		var reste := v - bande                                # ... et combien on est près de la suivante.
		for x in taille.x:
			var seuil: float = (TRAME[y % 4][x % 4] + 0.5) / 16.0   # La trame décide, point par point...
			image.set_pixel(x, y, COULEURS_CIEL[bande + 1] if reste > seuil else COULEURS_CIEL[bande])   # ... quelle couleur poser.
	for i in 170:                                             # Les étoiles fixes : des points, plus ou moins clairs.
		var p := Vector2i(_hasard.randi_range(0, taille.x - 1), _hasard.randi_range(0, int(taille.y * 0.7))) # Une place au hasard (pas trop bas)...
		var clarte := _hasard.randf_range(0.25, 0.8)        # ... une clarté au hasard...
		image.set_pixelv(p, Color(clarte, clarte, clarte * 1.1 + 0.05)) # ... un point un peu bleuté.
	_dessiner_collines(image, 0.72, 16.0, Color(0.08, 0.06, 0.14), 3.0)    # Les collines lointaines (un peu claires)...
	_dessiner_collines(image, 0.82, 10.0, Color(0.035, 0.03, 0.065), 9.0)  # ... puis les proches (presque noires).
	_dessiner_village(image)                                  # Et Valcreux qui dort, au pied des collines.
	return image


# Une ligne de collines : hauteur de base (part de l'écran), amplitude, couleur, et un « grain » pour varier la forme.
func _dessiner_collines(image: Image, base: float, amplitude: float, couleur: Color, grain: float) -> void:
	for x in taille.x:
		var haut := int(taille.y * base + sin(x * 0.011 + grain) * amplitude + sin(x * 0.029 + grain * 2.0) * amplitude * 0.45)   # Deux vagues mélangées = des collines douces.
		for y in range(maxi(haut, 0), taille.y):              # Tout en dessous de la crête : la colline.
			image.set_pixel(x, y, couleur)                  # (un pixel de colline)


# Les silhouettes des maisons de Valcreux, avec quelques fenêtres encore allumées.
func _dessiner_village(image: Image) -> void:
	var noir := Color(0.02, 0.018, 0.04)                      # La couleur des silhouettes.
	var fenetre := Color(1.0, 0.72, 0.32)                     # Une fenêtre éclairée (chaude).
	var sol := int(taille.y * 0.87)                           # La ligne du sol du village.
	var maisons := [[0.50, 22, 14], [0.555, 16, 11], [0.60, 26, 16], [0.655, 18, 12], [0.70, 20, 13], [0.745, 14, 10]]   # [position (part de l'écran), largeur, hauteur des murs].
	for m in maisons:
		var gauche := int(taille.x * m[0])                  # La colonne de gauche de la maison...
		var largeur: int = m[1]                             # ... sa largeur...
		var haut: int = m[2]                                # ... la hauteur de ses murs.
		for x in range(gauche, gauche + largeur):             # Les murs.
			for y in range(sol - haut, taille.y):
				image.set_pixel(x, y, noir)                 # (un pixel de silhouette)
		var demi := largeur / 2 + 2                           # Le toit : un triangle un peu plus large que les murs.
		for rangee in demi:
			for x in range(gauche + largeur / 2 - demi + rangee, gauche + largeur / 2 + demi - rangee):
				image.set_pixel(clampi(x, 0, taille.x - 1), sol - haut - rangee, noir) # (une rangée du toit, plus étroite à chaque fois)
		if largeur > 15:                                      # Les grandes maisons ont une fenêtre allumée (2 x 2 pixels).
			for dx in 2:
				for dy in 2:
					image.set_pixel(gauche + 5 + dx, sol - haut + 5 + dy, fenetre) # (un pixel de la fenêtre)
	var clocher := int(taille.x * 0.80)                       # Le clocher de la chapelle, plus haut que tout.
	for x in range(clocher, clocher + 7):
		for y in range(sol - 30, taille.y):
			image.set_pixel(x, y, noir)                     # (un pixel de silhouette)
	for rangee in 12:                                         # Sa flèche pointue.
		for x in range(clocher + rangee / 4, clocher + 7 - rangee / 4):
			image.set_pixel(x, sol - 30 - rangee, noir)     # (un pixel de la flèche)
	image.set_pixel(clocher + 3, sol - 24, fenetre)           # Une petite lueur dans le clocher.


# Une tache de lumière (ronde ou ovale) : claire au milieu, de plus en plus transparente, par paliers tramés (pixel art).
# On la dessine à la taille où elle sera affichée : étirée, la trame ferait des rayures.
func _dessiner_halo(largeur: int, hauteur: int) -> Image:
	var image := Image.create(largeur, hauteur, false, Image.FORMAT_RGBA8) # Une image vide, de la taille voulue.
	var milieu := Vector2(largeur - 1, hauteur - 1) / 2.0                # Le centre de la tache.
	for y in hauteur:
		for x in largeur:
			var d := ((Vector2(x, y) - milieu) / milieu).length()   # 0 au centre, 1 au bord (un ovale : chaque axe à sa mesure).
			var force := clampf(1.0 - d, 0.0, 1.0)          # 1 au centre, 0 au bord (et au-delà).
			force = force * force                                        # Ça baisse vite en s'éloignant.
			var palier := floorf(force * 5.0 + (TRAME[y % 4][x % 4] + 0.5) / 16.0) / 5.0   # 5 paliers, tramés entre eux.
			image.set_pixel(x, y, Color(1, 1, 1, palier))   # Blanc plus ou moins transparent (la couleur est donnée au dessin).
	return image


# Dessin du ciel : l'image fixe, éclaircie quand la fissure s'ouvre, puis les étoiles qui scintillent.
func _draw() -> void:
	var lumiere := 1.0 + 0.5 * _largeur_ouverture()           # La lumière de la fissure éclaire le ciel.
	draw_rect(Rect2(-12, -12, taille.x + 24, taille.y + 24), COULEURS_CIEL[0])   # Une marge de nuit autour : quand l'écran tremble, on ne voit pas la carte au bord.
	draw_texture(_ciel, Vector2.ZERO, Color(lumiere, lumiere * 0.97, lumiere * 1.05)) # Le ciel, plus clair quand la fissure s'ouvre.
	for e in _etoiles_vives:                                  # Les étoiles qui scintillent : une petite croix qui palpite.
		var force: float = 0.5 + 0.5 * sin(_temps * e[1] + e[2]) # Entre 0 et 1, chaque étoile à son rythme.
		var c := Color(0.9, 0.92, 1.0, 0.35 + 0.65 * force) # Blanc bleuté, plus ou moins visible.
		draw_rect(Rect2(e[0], Vector2.ONE), c)                # Le cœur.
		if force > 0.6:                                       # Au plus fort : les 4 branches.
			var bras := Color(c.r, c.g, c.b, c.a * 0.5)     # Les branches : moitié moins visibles.
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				draw_rect(Rect2(e[0] + d, Vector2.ONE), bras) # Une branche (1 pixel).


# ================================================================== LA FISSURE

# Prépare le tracé de la fissure : une ligne brisée en zigzag, en travers du haut du ciel.
func _preparer_fissure() -> void:
	_x_debut = int(taille.x * 0.06)                         # Elle commence près du bord gauche...
	_x_fin = int(taille.x * 0.94)                           # ... finit près du bord droit...
	_x_centre = int(taille.x * 0.47)                        # ... et se fend d'abord presque au milieu.
	var y_gauche := taille.y * 0.20                           # Elle descend un peu de gauche à droite.
	var y_droite := taille.y * 0.33                         # (Hauteur à droite.)
	var points: Array = []                                    # Les « coudes » de la fissure : [colonne, hauteur].
	var x := _x_debut                                       # On avance de gauche à droite.
	var cote := 1.0                                           # Un coude vers le haut, le suivant vers le bas...
	while x < _x_fin:                                       # Tant qu'on n'est pas au bout :
		var base := lerpf(y_gauche, y_droite, float(x - _x_debut) / (_x_fin - _x_debut)) # la hauteur de la ligne de base à cette colonne ;
		points.append([x, base + cote * _hasard.randf_range(1.5, 5.5)])   # (Petits écarts : une fêlure, pas un éclair.)
		cote = -cote if _hasard.randf() < 0.8 else cote       # (... presque toujours en alternant.)
		x += _hasard.randi_range(12, 28)                    # Le coude suivant, un peu plus loin.
	points.append([_x_fin, y_droite])                       # Le dernier coude, tout au bout.
	_fissure_y.resize(_x_fin - _x_debut + 1)                  # Une hauteur pour chaque colonne :
	for i in points.size() - 1:                               # entre deux coudes, une ligne droite.
		var a: Array = points[i]
		var b: Array = points[i + 1]
		for c in range(a[0], b[0] + 1):
			var t := float(c - a[0]) / maxf(b[0] - a[0], 1) # Où on en est entre les deux coudes (0 à 1)...
			_fissure_y[c - _x_debut] = int(roundf(lerpf(a[1], b[1], t))) # ... donc la hauteur à cette colonne.
	for i in 9:                                               # Les petites fêlures, de part et d'autre.
		var depart := _hasard.randi_range(_x_debut + 30, _x_fin - 30) # Une colonne de départ au hasard...
		var pixels: Array = []
		var p := Vector2(depart, _fissure_y[depart - _x_debut]) # ... sur la fissure...
		var direction := Vector2(_hasard.randf_range(-0.8, 0.8), -1.0 if i % 2 == 0 else 1.0).normalized() # ... vers le haut ou le bas (une sur deux).
		for pas in _hasard.randi_range(10, 26):               # Elle avance pixel par pixel, en tremblant un peu.
			direction = direction.rotated(_hasard.randf_range(-0.5, 0.5)) # Elle tourne un peu...
			p += direction                                  # ... avance d'un pixel...
			pixels.append(Vector2i(p.round()))              # ... et on note ce pixel.
		_branches.append([depart, pixels])                  # La fêlure est prête.


# La hauteur de la fissure à une colonne donnée.
func hauteur_fissure(x: int) -> int:
	return _fissure_y[clampi(x, _x_debut, _x_fin) - _x_debut] # (Hors de la fissure : la hauteur du bout le plus proche.)


# De 0 à 1 : jusqu'où la fissure a couru, depuis son centre (première partie de "ouverture").
func _longueur_ouverture() -> float:
	return ease(clampf(ouverture / 0.35, 0.0, 1.0), 0.6)       # Vite au début, plus lent au bout.


# De 0 à 1 : combien la fissure s'est ouverte en largeur (deuxième partie de "ouverture").
func _largeur_ouverture() -> float:
	return clampf((ouverture - 0.35) / 0.65, 0.0, 1.0)      # 0 tant qu'elle court, puis jusqu'à 1.


# Dessine tout ce qui brille (calque « addition ») : la fissure, ses lueurs, les lumières, les étincelles.
func _dessiner_lueurs() -> void:
	if ouverture > 0.0:                                     # La fissure (si elle a commencé)...
		_dessiner_fissure()                                 # (voir plus bas)
	_dessiner_lumieres()                                    # ... puis les lumières par-dessus.


# Dessine la fissure : elle court depuis son centre jusqu'aux deux bouts, puis s'ouvre comme un œil (cœur blanc, bord doré, lueurs).
func _dessiner_fissure() -> void:
	var longueur := _longueur_ouverture()                   # Jusqu'où elle a couru (0 à 1)...
	var largeur := _largeur_ouverture()                     # ... et combien elle s'est ouverte (0 à 1).
	var gauche := int(lerpf(_x_centre, _x_debut, longueur))   # La partie déjà fendue : de "gauche"...
	var droite := int(lerpf(_x_centre, _x_fin, longueur))     # ... à "droite".
	var y_centre := hauteur_fissure(_x_centre)              # La hauteur de son centre.
	if largeur > 0.0:                                          # Le grand halo autour de la fissure ouverte (il s'allume avec elle).
		var centre := Vector2(_x_centre, y_centre)          # Le centre des halos.
		_lueurs.draw_texture(_halo_large, (centre - _halo_large.get_size() / 2.0).round(), Color(0.45, 0.35, 0.9, 0.55 * largeur)) # Grand halo violet.
		_lueurs.draw_texture(_halo_coeur, (centre - _halo_coeur.get_size() / 2.0).round(), Color(1.0, 0.85, 0.6, 0.5 * largeur))   # Un 2e halo, plus clair, au cœur.
	var demi_max := 11.0 * ease(largeur, 0.5)                 # La demi-largeur au centre (jusqu'à 11 pixels : la fissure s'ouvre comme un œil).
	for x in range(gauche, droite + 1):                       # Colonne par colonne :
		var y := hauteur_fissure(x)                         # la hauteur de la fissure ici ;
		var cote := float(x - _x_centre) / float((_x_fin - _x_centre) if x > _x_centre else (_x_centre - _x_debut)) # de -1 (bout gauche) à 1 (bout droit) ;
		var effile := pow(1.0 - absf(cote), 1.6)              # 1 au centre, 0 aux deux bouts : la fissure s'effile (longues pointes fines).
		var palpite := 1 if largeur > 0.5 and sin(_temps * 9.0 + x * 0.37) > 0.75 else 0   # Elle « respire » par endroits.
		var h := int(roundf(demi_max * effile)) + palpite     # La demi-largeur à cette colonne.
		_lueurs.draw_rect(Rect2(x, y - h - 7, 1, 2 * h + 15), Color(0.35, 0.25, 0.85, 0.16 + 0.12 * largeur))   # Lueur violette, large.
		_lueurs.draw_rect(Rect2(x, y - h - 4, 1, 2 * h + 9), Color(0.4, 0.5, 1.0, 0.3))                          # Lueur bleu pâle.
		_lueurs.draw_rect(Rect2(x, y - h - 2, 1, 2 * h + 5), Color(0.9, 0.6, 0.25, 0.6))                         # Bord doré (2 pixels).
		_lueurs.draw_rect(Rect2(x, y - h, 1, 2 * h + 1), Color(0.9, 0.85, 0.8, 1.0))                            # Cœur blanc.
	for bout in [gauche, droite]:                              # Pendant qu'elle court : une étincelle à chaque bout.
		if longueur < 1.0:                                  # (seulement tant qu'elle n'est pas allée au bout)
			var y := hauteur_fissure(bout)                  # La hauteur de ce bout.
			_lueurs.draw_texture_rect(_halo, Rect2(bout - 12, y - 12, 24, 24), false, Color(1.0, 0.9, 0.7, 0.9)) # Une petite lueur...
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i.ZERO]:
				_lueurs.draw_rect(Rect2(Vector2i(bout, y) + d * 2, Vector2(1, 1)), Color.WHITE) # ... et 5 points blancs en croix.
	if largeur > 0.15:                                         # Les petites fêlures apparaissent quand elle s'ouvre.
		var pousse := clampf((largeur - 0.15) / 0.6, 0.0, 1.0) # De 0 (pas encore) à 1 (entières).
		for b in _branches:
			if b[0] < gauche or b[0] > droite:              # Sa fissure n'est pas encore arrivée là :
				continue
			var pixels: Array = b[1]
			var combien := int(pixels.size() * pousse)          # Elles poussent petit à petit.
			for i in combien:
				var force := 1.0 - float(i) / pixels.size()     # Plus claires près de la fissure.
				_lueurs.draw_rect(Rect2(pixels[i], Vector2.ONE), Color(0.85, 0.8, 1.0, 0.85 * force)) # Le pixel de la fêlure (blanc violet)...
				_lueurs.draw_rect(Rect2(pixels[i] - Vector2i(1, 1), Vector2(3, 3)), Color(0.4, 0.35, 0.9, 0.12 * force)) # ... et une lueur légère autour.


# ================================================================== LES SEPT LUMIÈRES

# Lance les sept lumières depuis la fissure (elles sortent l'une après l'autre, très vite).
func lancer_lumieres() -> void:
	_lumieres.clear()                                       # (On oublie les anciennes.)
	for i in 7:
		var x := int(lerpf(_x_debut + 90, _x_fin - 90, i / 6.0))      # Réparties le long de la fissure.
		var vers_le_haut := i % 2 == 0                                 # Une sur deux part vers le haut d'abord.
		_lumieres.append({                                  # Une lumière = un petit dictionnaire :
			"position": Vector2(x, hauteur_fissure(x)),                 # Elle naît dans la fissure.
			"vitesse": Vector2((i - 3) * 22.0 + _hasard.randf_range(-12, 12), -_hasard.randf_range(55, 85) if vers_le_haut else _hasard.randf_range(10, 35)), # Elle part vers son côté, vers le haut ou le bas.
			"couleur": COULEURS_LUMIERES[i],                # Sa couleur.
			"age": -[3, 1, 5, 0, 4, 2, 6][i] * 0.12,                    # Un ordre un peu mélangé (chacune son tour).
			"trainee": [],                                              # Ses positions passées.
			"eclatee": false,                                           # A-t-elle déjà éclaté ?
		})


# Fait vivre les lumières : elles gonflent dans la fissure, éclatent, puis filent en retombant.
func _bouger_lumieres(delta: float) -> void:
	for l in _lumieres:
		l["age"] += delta                                   # Elle vieillit.
		if l["age"] < 0.35:                                   # Pas encore née, ou en train de gonfler dans la fissure.
			continue
		if not l["eclatee"]:                                  # Elle éclate : une gerbe d'étincelles.
			l["eclatee"] = true                             # (Une seule fois.)
			for i in 14:
				var angle := i * TAU / 14.0 + _hasard.randf_range(-0.2, 0.2) # 14 étincelles tout autour, un peu au hasard...
				_etincelles.append({"position": l["position"], "vitesse": Vector2.from_angle(angle) * _hasard.randf_range(25, 70), "vie": _hasard.randf_range(0.5, 1.0), "duree": 1.0, "couleur": l["couleur"]}) # ... qui partent à des vitesses différentes.
		var trainee: Array = l["trainee"]                   # Ses positions passées.
		trainee.append(l["position"])                         # On garde la position pour la traînée...
		if trainee.size() > LONGUEUR_TRAINEE:               # Trop longue :
			trainee.pop_front()                               # ... mais pas trop longue.
		l["vitesse"] += Vector2(0, GRAVITE * delta)           # Elle retombe peu à peu vers le monde.
		l["position"] += l["vitesse"] * delta               # Elle avance.
	for e in _etincelles:                                     # Les étincelles ralentissent et s'éteignent.
		e["vie"] -= delta                                   # Elle s'éteint peu à peu...
		e["vitesse"] *= 1.0 - 2.0 * delta                   # ... ralentit (l'air la freine)...
		e["vitesse"] += Vector2(0, 30.0 * delta)            # ... tombe un peu...
		e["position"] += e["vitesse"] * delta               # ... et avance.
	_etincelles = _etincelles.filter(func(e): return e["vie"] > 0.0)   # Les éteintes disparaissent.


# Vrai tant qu'une lumière est encore visible à l'écran (ou pas encore partie).
func lumieres_visibles() -> bool:
	for l in _lumieres:
		if l["age"] < 0.35 or Rect2(Vector2(-20, -20), Vector2(taille) + Vector2(40, 40)).has_point(l["position"]): # Pas encore partie, ou encore dans l'écran (avec une marge) :
			return true
	return false


# Dessine les sept lumières (halo, étoile à 4 branches, traînée) et leurs étincelles.
func _dessiner_lumieres() -> void:
	for e in _etincelles:                                     # Les étincelles : 1 pixel (2 quand elles sont jeunes).
		var force: float = clampf(e["vie"] / 0.6, 0.0, 1.0) # Plus elle est vieille, plus elle est transparente.
		var c: Color = e["couleur"]                         # La couleur de sa lumière.
		var cote := 2 if e["vie"] > 0.7 else 1              # 2 pixels si elle est jeune, sinon 1.
		_lueurs.draw_rect(Rect2(Vector2i(e["position"]), Vector2(cote, cote)), Color(c.r, c.g, c.b, force)) # L'étincelle.
	for l in _lumieres:
		if l["age"] < 0.0:                                    # Pas encore née.
			continue
		var c: Color = l["couleur"]                         # Sa couleur.
		var p := Vector2i(l["position"])                    # Sa position, au pixel près.
		var trainee: Array = l["trainee"]                   # Ses positions passées.
		for i in trainee.size():                              # La traînée : de plus en plus transparente et fine.
			var force := float(i + 1) / trainee.size()      # 0 (vieille position) à 1 (récente).
			var cote := 2 if force > 0.55 else 1            # Épaisse près de la lumière, fine au bout.
			_lueurs.draw_rect(Rect2(Vector2i(trainee[i]), Vector2(cote, cote)), Color(c.r, c.g, c.b, 0.75 * force)) # Un point de la traînée.
		var gonfle := clampf(l["age"] / 0.35, 0.0, 1.0)       # Elle grossit en naissant.
		var eclat := 1.0 + 1.5 * clampf(1.0 - (l["age"] - 0.35) / 0.25, 0.0, 1.0) if l["eclatee"] else 1.0   # Juste après l'éclat : plus grosse.
		var rayon := int(roundf(lerpf(4.0, 10.0, gonfle) * eclat)) # La taille de son halo.
		_lueurs.draw_texture_rect(_halo, Rect2(p - Vector2i(rayon, rayon) * 2, Vector2(rayon, rayon) * 4), false, Color(c.r, c.g, c.b, 0.8))   # Son halo coloré.
		var bras := int(roundf(lerpf(1.0, 4.0, gonfle) * eclat))   # Une étoile à 4 branches...
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			for k in range(1, bras + 1):
				_lueurs.draw_rect(Rect2(p + d * (k + 1), Vector2.ONE), Color(c.r, c.g, c.b, 1.0 - float(k) / (bras + 1))) # (de plus en plus transparentes vers le bout)
		_lueurs.draw_rect(Rect2(p - Vector2i(1, 1), Vector2(3, 3)), c)             # ... avec un cœur coloré...
		_lueurs.draw_rect(Rect2(p, Vector2.ONE), Color.WHITE)                      # ... et blanc au milieu.
