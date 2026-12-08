# zone_essai.gd : une zone d'ESSAI (temporaire) construite par le code, pour tester les passages entre zones.
# Elle sera remplacée par les vraies cartes (Valcreux...) dessinées dans l'éditeur.

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.

@export var largeur := 30              # Taille en cases.
@export var hauteur := 20
@export var graine := 1                # Change la place des rochers.
@export var avec_pnj := true           # Quelques villageois qui se promènent.
@export var chemin_vertical := false   # Vrai = le chemin va du haut en bas (sinon de gauche à droite).


func _init() -> void:
	# On construit les calques AVANT _ready (zone.gd les cherche par leur nom).
	var sol := TileMapLayer.new()
	sol.name = "Sol"
	sol.tile_set = TUILES
	var obstacles := TileMapLayer.new()
	obstacles.name = "Obstacles"
	obstacles.tile_set = TUILES
	add_child(sol)
	add_child(obstacles)


func _ready() -> void:
	var sol: TileMapLayer = $Sol
	var obstacles: TileMapLayer = $Obstacles
	for x in largeur:                                          # De l'herbe partout.
		for y in hauteur:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(21 + (x + y) % 3, 11))
	# Un chemin de terre au milieu, peint PAR-DESSUS l'herbe (avant : il remplaçait l'herbe = trous noirs).
	var terre := {}
	var milieu := Vector2(largeur / 2.0, hauteur / 2.0)
	if chemin_vertical:
		Terrain.chemin(terre, [Vector2(milieu.x, -1), Vector2(milieu.x, hauteur + 1)], 2.0)
	else:
		Terrain.chemin(terre, [Vector2(-1, milieu.y), Vector2(largeur + 1, milieu.y)], 2.0)
	var couche := TileMapLayer.new()
	couche.name = "Terre"
	couche.tile_set = sol.tile_set
	couche.z_index = -10
	add_child(couche)
	Terrain.peindre(couche, terre, Terrain.TERRE)
	super()                                                    # La suite normale d'une zone.
	for i in 4:                                                # D'abord les lampadaires le long du chemin (la lumière a une source !).
		var c := Vector2i(largeur / 2 + 2, 2 + i * (hauteur - 4) / 3) if chemin_vertical else Vector2i(3 + i * (largeur - 6) / 3, hauteur / 2 - 2)
		Decor.poser(self, "lampadaire", c, 0)
		for dy in range(-3, 2):                                # Le lampadaire fait 3 cases de haut : rien autour de lui.
			for dx in range(-1, 2):
				if not occupants.has(c + Vector2i(dx, dy)):
					occuper(c + Vector2i(dx, dy), self)
	for i in 40:                                               # Puis quelques rochers (jamais sur le chemin, une sortie ou un lampadaire).
		var c := Vector2i((i * 37 + graine * 11) % largeur, (i * 23 + graine * 7) % hauteur)
		var loin_du_chemin: bool = abs(c.x - largeur / 2) > 2 if chemin_vertical else abs(c.y - hauteur / 2) > 2
		if loin_du_chemin and c.x > 1 and c.x < largeur - 2 and c.y > 1 and c.y < hauteur - 2 and not occupants.has(c):
			Decor.poser(self, "rocher", c, 0)
	for c in occupants.keys():                                 # Les cases gardées libres autour des lampadaires redeviennent marchables.
		if occupants[c] == self:
			occupants.erase(c)
	if avec_pnj:
		var noms := ["bram", "mira", "lena", "roland"]        # Dossiers d'apparence des PNJ d'essai.
		var affiches := ["Bram", "Mira", "Léna", "Roland"]    # Noms affichés dans la boîte de dialogue.
		for i in noms.size():
			var p := Pnj.new()                                # Un PNJ d'essai...
			p.name = affiches[i]                              # ... son nom de nœud,
			p.nom_affiche = affiches[i]                       # ... et son nom affiché comme titre.
			p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % noms[i]
			p.position = Vector2(6 + i * 4, hauteur / 2 + 2) * Personnage.TAILLE_CASE
			add_child(p)
