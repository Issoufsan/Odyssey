# village_maquette.gd : 3 plans de Valcreux EN PLUS GRAND, seulement pour les maquettes du site des choix (pas dans le jeu).
# Il reprend les blocs de la vraie carte (maisons, chemins, décors) et change seulement la taille et les places.
# Photographié par outils/captures/villages.gd (godot --path . res://outils/captures/villages.tscn).
extends "res://jeu/cartes/valcreux/valcreux.gd"

const L := 84                                                 # Largeur du nouveau plan, en cases (56 aujourd'hui).
const H := 64                                                 # Hauteur (44 aujourd'hui).
var plan := "A"                                               # Le plan à fabriquer.
var noms := []                                                # [nom, x, y] de chaque lieu, pour les étiquettes du site.

# Une maison = [nom, x, bas, largeur, colonne de la porte, réglages]. « Nouvelle maison » = en plus d'aujourd'hui.
const STYLES := {
	"Aldren": [6, 3, {"mur": "pierre", "toit": "chaume_brun", "pignon": true}],
	"Boulangerie": [5, 2, {"mur": "jaune", "enseigne": "boulangerie"}],
	"Auberge": [7, 3, {"mur": "blanc", "toit": "chaume", "enseigne": "auberge", "pignon": true}],
	"Chapelle": [5, 2, {"mur": "pierre", "toit": "chaume_brun", "pignon": true, "cheminee": false}],
	"Forge": [6, 2, {"mur": "pierre", "enseigne": "forge"}],
	"Échoppe": [5, 2, {"mur": "blanc", "enseigne": "poterie"}],
	"Doyen": [5, 2, {"mur": "blanc", "toit": "chaume_brun", "pignon": true}],
}
# Les plans. place = [centre, rayon] ; rues = [largeur, points...] ; pont = rangées ; enclos, champ, tombes = rectangles.
const PLANS := {
	"A": {"place": [Vector2(40, 30), Vector2(9, 6)],
		"eau": [Vector2(18, -1), Vector2(13, 20), Vector2(24, 40), Vector2(14, 65)],
		"rues": [[3.0, Vector2(40, 30), Vector2(44, 20), Vector2(44, 0)], [3.2, Vector2(40, 30), Vector2(50, 31), Vector2(84, 31)],
			[3.0, Vector2(38, 32), Vector2(35, 42), Vector2(31, 50), Vector2(30, 64)], [2.0, Vector2(40, 28), Vector2(32, 23.5), Vector2(26, 23.5)], [2.0, Vector2(26, 23.5), Vector2(5, 23.5)],
			[2.0, Vector2(62.5, 31), Vector2(62.5, 15)], [2.2, Vector2(36, 43), Vector2(78, 43)], [2.2, Vector2(78, 43), Vector2(78, 31)],
			[2.0, Vector2(28, 40.5), Vector2(36, 40.5)], [2.0, Vector2(22, 53.5), Vector2(62, 53.5)]],
		"ponts": [22], "enclos": Rect2i(66, 48, 12, 7), "champ": Rect2i(66, 57, 11, 4), "tombes": Rect2i(69, 7, 9, 5),
		"potager": Vector2i(5, 27), "puits": Vector2i(40, 30), "statue": Vector2i(40, 26), "etals": [Vector2i(33, 31), Vector2i(45, 34)],
		"maisons": [["Aldren", 4, 22], ["Boulangerie", 28, 21], ["Bram", 35, 21], ["Auberge", 51, 29], ["Chapelle", 60, 14], ["Mira", 66, 29], ["Léna", 73, 29],
			["Forge", 49, 41], ["Sana", 60, 41], ["Roland", 66, 41], ["Joren", 72, 41], ["Échoppe", 27, 39], ["Doyen", 38, 52], ["Nouvelle maison", 22, 52], ["Nouvelle maison", 47, 52], ["Nouvelle maison", 55, 52]],
		"sorties": [Rect2i(40, 0, 8, 7), Rect2i(77, 28, 7, 7), Rect2i(26, 57, 8, 7)]},
	"B": {"place": [Vector2(42, 32), Vector2(9, 6.5)],
		"eau": [Vector2(16, -1), Vector2(10, 20), Vector2(20, 44), Vector2(11, 65)],
		"rues": [[3.0, Vector2(42, 32), Vector2(42, 0)], [3.2, Vector2(42, 32), Vector2(84, 32)], [3.0, Vector2(42, 32), Vector2(42, 64)], [2.0, Vector2(42, 31.5), Vector2(5, 31.5)],
			[2.4, Vector2(24, 18), Vector2(62, 18)], [2.4, Vector2(62, 18), Vector2(62, 48)], [2.4, Vector2(62, 48), Vector2(24, 48)], [2.4, Vector2(24, 48), Vector2(24, 18)],
			[2.0, Vector2(28, 58), Vector2(58, 58)], [2.0, Vector2(62, 48), Vector2(71, 48)]],
		"ponts": [30], "enclos": Rect2i(65, 51, 12, 7), "champ": Rect2i(66, 8, 10, 4), "tombes": Rect2i(54, 6, 8, 4),
		"potager": Vector2i(4, 35), "puits": Vector2i(42, 32), "statue": Vector2i(38, 30), "etals": [Vector2i(34, 35), Vector2i(48, 36)],
		"maisons": [["Aldren", 3, 30], ["Boulangerie", 28, 30], ["Bram", 27, 16], ["Mira", 33, 16], ["Chapelle", 47, 16], ["Doyen", 55, 16], ["Auberge", 52, 30], ["Léna", 66, 30], ["Nouvelle maison", 73, 30],
			["Échoppe", 30, 46], ["Forge", 50, 46], ["Sana", 28, 56], ["Roland", 34, 56], ["Joren", 47, 56], ["Nouvelle maison", 53, 56], ["Nouvelle maison", 67, 46]],
		"sorties": [Rect2i(38, 0, 8, 7), Rect2i(77, 29, 7, 7), Rect2i(38, 57, 8, 7)]},
	"C": {"place": [Vector2(27, 31), Vector2(9, 6)],
		"eau": [Vector2(46, -1), Vector2(40, 20), Vector2(47, 44), Vector2(42, 65)],
		"rues": [[3.0, Vector2(28, 31), Vector2(28, 0)], [2.0, Vector2(27, 31.5), Vector2(62, 31.5)], [3.0, Vector2(62, 31.5), Vector2(84, 31.5)], [3.0, Vector2(26, 31), Vector2(25, 45), Vector2(24, 64)],
			[2.2, Vector2(12, 23.5), Vector2(28, 23.5)], [2.0, Vector2(28, 21.5), Vector2(36, 21.5)], [2.2, Vector2(12, 39.5), Vector2(26, 39.5)],
			[2.0, Vector2(14, 49.5), Vector2(77, 49.5)], [2.2, Vector2(69, 49.5), Vector2(69, 31.5)], [2.0, Vector2(71, 31.5), Vector2(71, 15.5)], [2.0, Vector2(55, 15.5), Vector2(71, 15.5)]],
		"ponts": [30, 48], "enclos": Rect2i(51, 52, 12, 7), "champ": Rect2i(66, 54, 11, 4), "tombes": Rect2i(32, 7, 7, 5),
		"potager": Vector2i(74, 16), "puits": Vector2i(27, 31), "statue": Vector2i(27, 27), "etals": [Vector2i(20, 32), Vector2i(31, 35)],
		"maisons": [["Auberge", 12, 22], ["Boulangerie", 21, 22], ["Chapelle", 33, 20], ["Échoppe", 13, 38], ["Doyen", 14, 48], ["Forge", 30, 48],
			["Mira", 52, 30], ["Léna", 58, 30], ["Nouvelle maison", 64, 30], ["Bram", 75, 30], ["Aldren", 68, 14], ["Sana", 50, 48], ["Roland", 56, 48], ["Joren", 62, 48], ["Nouvelle maison", 73, 48], ["Nouvelle maison", 54, 14]],
		"sorties": [Rect2i(24, 0, 8, 7), Rect2i(77, 28, 7, 7), Rect2i(20, 57, 8, 7)]},
}


# Le sol : herbe, place, rues, rivière (mêmes peintres que la vraie carte).
func _sol() -> void:
	var p: Dictionary = PLANS[plan]
	for x in L:
		for y in H:
			$Sol.set_cell(Vector2i(x, y), 0, Vector2i(21 + hasard.randi_range(0, 2), 5) if hasard.randf() < 0.1 else Vector2i(22, 3))
	var terre := {}
	Terrain.tache(terre, p.place[0], p.place[1], 1)           # La place.
	for r in p.rues:
		Terrain.chemin(terre, r.slice(1), r[0])               # Chaque rue.
	var eau := {}
	Terrain.chemin(eau, Terrain.courbe(p.eau[0], p.eau[1], p.eau[2], p.eau[3], 40), 4.0)   # La rivière, plus large aussi.
	for c in eau.keys():
		terre.erase(c)                                        # Le chemin s'arrête au bord de l'eau.
	var masques := Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE)
	for c in masques:
		cases_chemin[c] = masques[c]
		pris[c] = true
	var bords := Terrain.peindre(_couche("Eau", -10), eau, Terrain.EAU)
	cases_eau = Terrain.cases_couvertes(bords, 2)
	for c in bords:
		pris[c] = true


# Les maisons du plan, et leur nom pour les étiquettes.
func _maisons() -> void:
	for m in PLANS[plan].maisons:
		var s: Array = STYLES.get(m[0], [4, 1 + (m[1] % 2), {}])   # Les maisons simples : 4 cases de large.
		_maison(m[1], m[2], s[0], s[1], s[2])
		noms.append([m[0], m[1] + s[0] / 2.0, m[2]])


# La place, le marché, les lampes et les ponts.
func _place_et_rues() -> void:
	var p: Dictionary = PLANS[plan]
	for y in p.ponts:
		_pont(y, 2)
	_poser("puits", p.puits, 0, true)
	_poser("statue", p.statue, 0, true)
	for i in 2:
		_poser("etal_marchand", p.etals[i], i, true)
		_poser("caisse_legumes", p.etals[i] + Vector2i(-2, 1), i, true)
	_poser("tableau_quetes", p.statue + Vector2i(4, 0), 0, true)
	for d in [Vector2i(-3, 0), Vector2i(3, 2)]:
		_poser("banc", p.puits + d + Vector2i(0, -2), 0, true)
	for m in p.maisons:                                       # Une lampe au coin d'une maison sur deux.
		if (m[1] + m[2]) % 2 == 0:
			_poser("lampadaire", Vector2i(m[1] - 1, m[2]), 0, true)


# L'enclos, le champ, le cimetière, et un ou deux objets près de chaque maison.
func _coins_de_vie() -> void:
	var p: Dictionary = PLANS[plan]
	Decor.poser_enclos(self, p.enclos, 3)
	for x in range(p.enclos.position.x, p.enclos.end.x):
		for y in range(p.enclos.position.y, p.enclos.end.y):
			pris[Vector2i(x, y)] = true
	noms.append(["Enclos des moutons", p.enclos.get_center().x, p.enclos.end.y])
	for x in range(p.champ.position.x, p.champ.end.x):
		for y in range(p.champ.position.y, p.champ.end.y):
			_poser("mais" if (x + y) % 3 else "culture", Vector2i(x, y), y % 6)
	Decor.poser_ligne(self, "muret", p.tombes.position + Vector2i(0, -2), Vector2i(p.tombes.end.x, p.tombes.position.y - 2))
	for i in 6:
		_poser(["stele", "croix_tombe", "stele_ancienne", "croix"][i % 4], p.tombes.position + Vector2i(1 + (i % 3) * 3, 1 + (i / 3) * 3))
	for m in p.maisons:
		var large: int = STYLES.get(m[0], [4])[0]
		_poser(["tonneau", "caisse", "jardiniere", "sacs"][(m[1] + m[2]) % 4], Vector2i(m[1] + large, m[2]), 0, true)   # Petit décor au coin de chaque maison.
		if m[0] == "Forge":                                   # Le feu et l'enclume, devant.
			_poser("forge", Vector2i(m[1] + large + 2, m[2] - 1), 0, true)
			_poser("enclume_forge", Vector2i(m[1] + large + 2, m[2] + 1), 0, true)
		if m[0] == "Aldren":                                  # Son potager.
			for x in 5:
				_poser("culture", p.potager + Vector2i(x, 0), x % 6, true)
				_poser("culture", p.potager + Vector2i(x, 1), (x + 2) % 6, true)


# La forêt autour, et des arbres dans le village.
func _foret() -> void:
	for x in L:
		for y in H:
			var c := Vector2i(x, y)
			var dans := y < 3.0 + 1.5 * sin(x * 0.45) or x < 1.5 + sin(y * 0.5) or y >= H - 2.0 - sin(x * 0.6) or x >= L - 2.0 - sin(y * 0.7)
			if pris.has(c) or PLANS[plan].sorties.any(func(r): return r.has_point(c)):
				continue
			if dans and (x + y * 3) % 2 == 0 and hasard.randf() < 0.85:
				Decor.poser(self, ["chene", "sapin", "arbre_rond", "sapin", "jeune_arbre"][hasard.randi_range(0, 4)], c, 0)
				pris[c] = true
			elif not dans and x % 5 == 2 and y % 6 == 3 and hasard.randf() < 0.45:
				var ou := c + Vector2i(hasard.randi_range(0, 2), 0)
				var libre := true                             # Rien sous son feuillage : ni chemin, ni maison, ni objet.
				for dx in range(-1, 2):
					for dy in range(-3, 2):
						libre = libre and not pris.has(ou + Vector2i(dx, dy))
				if libre:
					_poser(["pommier", "chene", "jeune_arbre"][hasard.randi_range(0, 2)], ou, 0)


func _village_vivant() -> void:                               # (les petits objets viendront avec la vraie carte)
	pass


# Fleurs, herbes et cailloux sur l'herbe libre.
func _herbe_et_fleurs() -> void:
	for x in L:
		for y in H:
			var c := Vector2i(x, y)
			if pris.has(c):
				continue
			var r := hasard.randf()
			if r < 0.05:
				_poser(["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues", "fleurs_blanches"][hasard.randi_range(0, 3)], c)
			elif r < 0.07:
				_poser_touffe_herbe_haute(c)
			elif r < 0.078:
				_poser("cailloux", c)


func _sorties() -> void:                                      # Une étiquette par sortie (elles ne mènent nulle part ici).
	var s: Array = PLANS[plan].sorties
	for i in 3:
		noms.append([["↑ La Lisière", "Vieille Route →", "↓ Champs et moulin"][i], s[i].get_center().x, [2, s[1].position.y, H - 3][i]])


func _panneaux() -> void:
	pass


# Quelques habitants sur la place, pour voir la taille.
func _villageois() -> void:
	var i := 0
	for h in ["bram", "mira", "roland", "sana"]:
		var pnj := Pnj.new()
		pnj.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % h
		pnj.position = Vector2(PLANS[plan].puits + [Vector2i(-4, 2), Vector2i(3, 3), Vector2i(5, -1), Vector2i(-2, 4)][i]) * Personnage.TAILLE_CASE
		add_child(pnj)
		i += 1


func _animaux() -> void:
	var pre: Rect2i = PLANS[plan].enclos.grow(-2)
	for d in [Vector2i(0, 0), Vector2i(3, 1), Vector2i(6, 0), Vector2i(5, 2)]:
		Animal.placer(self, "mouton", pre.position + d, pre)
