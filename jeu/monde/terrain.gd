# terrain.gd : le « peintre de terrain ». On lui dit OÙ il y a de la terre (chemin), de l'eau (rivière),
# de l'herbe haute... et il choisit tout seul les bonnes tuiles LPC pour avoir des bords NATURELS
# (arrondis, coins intérieurs), au lieu de lignes droites carrées.
#
# COMMENT ÇA MARCHE (méthode « par coins », utilisée par les cartes LPC) :
#   - on ne dit pas « telle case est un chemin », mais « tel COIN de case est un chemin » ;
#   - chaque case regarde ses 4 coins (haut-gauche, haut-droite, bas-gauche, bas-droite)
#     et choisit la tuile qui correspond (ex : seul le coin bas-droite = petit arrondi en haut à gauche).
#   - Les planches LPC rangent toujours ces tuiles de la même façon (bloc de 3 colonnes x 6 lignes) :
#       ligne 0-1, colonnes 1-2 : les 4 coins intérieurs ;
#       lignes 2-4 : le grand carré 3 x 3 (bords et coins extérieurs, centre au milieu) ;
#       ligne 5 : des variantes du centre.

class_name Terrain
extends RefCounted

# Les blocs de tuiles dans terrain_atlas.png (coin en haut à gauche du bloc de 3 x 6).
const TERRE := Vector2i(15, 0)        # Chemin de terre claire (petits pavés).
const TERRE_SOMBRE := Vector2i(18, 0) # Terre retournée (potagers, champs).
const HERBE_HAUTE := Vector2i(21, 0)  # Herbe plus foncée et touffue.
const EAU := Vector2i(6, 9)           # Eau entourée d'herbe (rivière, mare).
const SHADER_EAU: Shader = preload("res://jeu/monde/eau.gdshader")   # Le shader qui anime le courant et les reflets de l'eau.

# Coins d'une case (valeurs additionnées pour faire un « masque » de 0 à 15).
const HG := 1   # coin haut-gauche
const HD := 2   # coin haut-droite
const BG := 4   # coin bas-gauche
const BD := 8   # coin bas-droite

# Masque -> position de la tuile DANS le bloc (colonne, ligne).
const TUILE_SELON_MASQUE := {
	BD: Vector2i(0, 2), BG | BD: Vector2i(1, 2), BG: Vector2i(2, 2),               # haut du grand carré
	HD | BD: Vector2i(0, 3), HG | HD | BG | BD: Vector2i(1, 3), HG | BG: Vector2i(2, 3),  # milieu
	HD: Vector2i(0, 4), HG | HD: Vector2i(1, 4), HG: Vector2i(2, 4),               # bas
	HG | HD | BG: Vector2i(1, 0), HG | HD | BD: Vector2i(2, 0),                     # coins intérieurs
	HG | BG | BD: Vector2i(1, 1), HD | BG | BD: Vector2i(2, 1),
}
# Variantes du centre (pour éviter un motif répété) : ligne 5 du bloc. Le centre normal revient plus souvent.
const VARIANTES_CENTRE := [Vector2i(1, 3), Vector2i(1, 3), Vector2i(1, 3), Vector2i(1, 3), Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)]


# Le masque d'une case d'après les coins marqués (un coin = un point de la grille des coins).
static func masque(coins: Dictionary, c: Vector2i) -> int:
	var m := 0
	if coins.has(c): m |= HG                          # coin haut-gauche de la case = point (x, y)
	if coins.has(c + Vector2i(1, 0)): m |= HD         # haut-droite = (x+1, y)
	if coins.has(c + Vector2i(0, 1)): m |= BG         # bas-gauche = (x, y+1)
	if coins.has(c + Vector2i(1, 1)): m |= BD         # bas-droite = (x+1, y+1)
	return m


# Les deux cas que les planches LPC NE savent PAS dessiner : deux coins opposés en diagonale.
# On les répare en ajoutant les coins manquants (la forme grossit un tout petit peu).
static func nettoyer(coins: Dictionary) -> void:
	var change := true
	while change:                                     # On recommence tant qu'on a réparé quelque chose.
		change = false
		var cases := {}
		for p in coins:                               # Les cases touchées par un coin marqué.
			for d in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
				cases[p + d] = true
		for c in cases:
			var m := masque(coins, c)
			if m == HG | BD or m == HD | BG:          # Diagonale : on remplit la case entière.
				for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					coins[c + d] = true
				change = true


# Peint un calque : chaque case reçoit la tuile qui va avec ses coins. Renvoie les masques posés.
static func peindre(couche: TileMapLayer, coins: Dictionary, bloc: Vector2i, source := 0) -> Dictionary:
	nettoyer(coins)
	var masques := {}
	var cases := {}
	for p in coins:
		for d in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
			cases[p + d] = true
	for c in cases:
		var m := masque(coins, c)
		if m == 0:
			continue
		var t: Vector2i = TUILE_SELON_MASQUE[m]
		if m == 15:                                   # Centre : une variante, choisie selon la case (toujours la même).
			t = VARIANTES_CENTRE[posmod(c.x * 73856093 ^ c.y * 19349663, VARIANTES_CENTRE.size())]
		couche.set_cell(c, source, bloc + t)
		masques[c] = m
	return masques


# Anime l'eau d'un calque (léger courant et reflets en pixel art, sans animer les berges ni les pierres).
static func animer_eau(couche: TileMapLayer) -> void:
	if couche == null:                                # Pas de calque donné : on ne fait rien.
		return                                        # On quitte tout de suite la fonction.
	var materiau := ShaderMaterial.new()              # Un nouveau matériau à shader pour le calque d'eau.
	materiau.shader = SHADER_EAU                      # On lui associe le shader de courant et de reflets.
	couche.material = materiau                        # On pose ce matériau sur le calque de tuiles.


# --- Outils pour DESSINER des formes en coins ---

# Un chemin qui suit des points (en cases), d'une certaine largeur (en cases). Les angles sont arrondis.
static func chemin(coins: Dictionary, points: Array, largeur: float) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var r := largeur / 2.0
		var mini := Vector2i((a.min(b) - Vector2(r + 1, r + 1)).floor())
		var maxi := Vector2i((a.max(b) + Vector2(r + 1, r + 1)).ceil())
		for x in range(mini.x, maxi.x + 1):
			for y in range(mini.y, maxi.y + 1):
				var p := Vector2(x, y)
				if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= r:
					coins[Vector2i(x, y)] = true


# Une courbe douce (Bézier) entre 4 points de contrôle, transformée en suite de points.
static func courbe(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, morceaux := 24) -> Array:
	var points := []
	for i in morceaux + 1:
		var t := float(i) / morceaux
		var u := 1.0 - t
		points.append(u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3)
	return points


# Une tache ronde un peu irrégulière (mare, place, clairière). "graine" change la forme.
static func tache(coins: Dictionary, centre: Vector2, rayon: Vector2, graine := 0) -> void:
	for x in range(int(centre.x - rayon.x - 2), int(centre.x + rayon.x + 3)):
		for y in range(int(centre.y - rayon.y - 2), int(centre.y + rayon.y + 3)):
			var d := (Vector2(x, y) - centre) / rayon
			var angle := d.angle()
			var bord := 1.0 + 0.12 * sin(angle * 3.0 + graine) + 0.08 * sin(angle * 5.0 + graine * 2.0)   # bord ondulé
			if d.length() <= bord:
				coins[Vector2i(x, y)] = true


# Nombre de coins dans l'eau à partir duquel une case d'eau BLOQUE le héros (#37 : 1 seul coin = la pointe d'une mare, on ne marche plus dessus).
const COINS_EAU_BLOQUANTE := 1


# Les cases entièrement (ou presque) couvertes : pour savoir où on ne peut pas marcher (l'eau).
static func cases_couvertes(masques: Dictionary, coins_minimum := 2) -> Array[Vector2i]:
	var liste: Array[Vector2i] = []
	for c in masques:
		var n := 0
		for bit in [HG, HD, BG, BD]:
			if masques[c] & bit:
				n += 1
		if n >= coins_minimum:
			liste.append(c)
	return liste
