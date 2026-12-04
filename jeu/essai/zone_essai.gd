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
	for i in (hauteur if chemin_vertical else largeur):        # Un chemin de terre au milieu.
		sol.set_cell(Vector2i(largeur / 2, i) if chemin_vertical else Vector2i(i, hauteur / 2), 0, Vector2i(16, 2))
	for i in 40:                                               # Quelques rochers (jamais sur le chemin ni sur une sortie).
		var c := Vector2i((i * 37 + graine * 11) % largeur, (i * 23 + graine * 7) % hauteur)
		var loin_du_chemin: bool = abs(c.x - largeur / 2) > 1 if chemin_vertical else abs(c.y - hauteur / 2) > 1
		if loin_du_chemin and c.x > 1 and c.x < largeur - 2 and c.y > 1 and c.y < hauteur - 2:
			obstacles.set_cell(c, 0, Vector2i(16, 2))
	super()                                                    # La suite normale d'une zone.
	for i in 4:                                                # Quelques feux le long du chemin (pour voir la nuit).
		var feu := Lumiere.new()
		feu.scintille = true
		feu.rayon = 110.0
		feu.position = Personnage.centre(Vector2i(4 + i * 7, hauteur / 2 - 1))
		add_child(feu)
	if avec_pnj:
		var noms := ["bram", "mira", "lena", "roland"]
		for i in noms.size():
			var p := Pnj.new()
			p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % noms[i]
			p.position = Vector2(6 + i * 4, hauteur / 2 + 2) * Personnage.TAILLE_CASE
			add_child(p)
