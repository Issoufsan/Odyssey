# valcreux.gd : le village de départ, Valcreux (d'après le plan validé : docs/plans/valcreux_plan_v2.png).
# La carte est construite par le code, dans l'ordre :
#   1. le sol (herbe, herbe haute, chemins de terre aux bords naturels, ruisseau) avec le peintre de terrain ;
#   2. les maisons (maison.gd) ;
#   3. les décors (decor.gd) : beaucoup de petits détails pour que le village ait l'air VIVANT ;
#   4. la forêt tout autour ;
#   5. les sorties.
# Toutes les positions sont en CASES (1 case = 32 px). Le hasard a une graine fixe : la carte est toujours la même.

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const LARGEUR := 84                                                # Taille de la carte, en cases (agrandie à 84 × 64).
const HAUTEUR := 64
const PLACE := Vector2(29, 22)                                     # Le centre de la place (le puits).
# LES LAMPES (demande du 2026-12-06 : « emplacements pas cohérents, pas organisés »). La règle :
#   - le long de la GRAND-RUE (la route principale, vers Hautegarde), du côté nord, toutes les 9 cases ;
#   - sur la place, devant la chapelle et chez Aldren ; jamais au milieu de nulle part ;
#   - une torche seulement devant un bâtiment de travail (la forge). Vérifié par tests/test_lampes_panneaux.gd.
const LAMPES_ROUTE := [Vector2i(34, 19), Vector2i(43, 19), Vector2i(52, 19), Vector2i(61, 19), Vector2i(70, 19)]   # La grand-rue : x = 34, 43, 52, 61, 70 (écart 9).
const AUTRES_LAMPES := [Vector2i(21, 20), Vector2i(33, 28), Vector2i(51, 14), Vector2i(9, 16)]   # Place (ouest, sud), chapelle, chez Aldren.
# LES PANNEAUX DE DIRECTION : leur texte est calculé (voir panneau_direction.gd).
const PANNEAUX := [Vector2i(22, 22), Vector2i(34, 5), Vector2i(76, 19), Vector2i(23, 57)]   # Place, sortie nord, sortie est, sortie sud (la sortie ouest est près de chez Aldren : le panneau de la place la montre).

var hasard := RandomNumberGenerator.new()   # Le hasard (graine fixe).
var pris := {}                              # Les cases déjà utilisées (chemin, eau, maison, décor) : on n'y pose plus rien.
var cases_eau: Array[Vector2i] = []         # Les cases d'eau (bloquées, sauf sous le pont).
var cases_chemin := {}                      # Les cases de chemin (case -> masque des coins) (on n'y met pas de décor qui bloque).
var cases_pont := {}                        # Les cases d'eau où l'on marche (sur un pont).
var caisses: Array[ObjetMobile] = []        # Les caisses à pousser de l'énigme (pour les tests).
var portables: Array[ObjetMobile] = []      # Les objets portables posés dans le village (pour les tests).
var coffre_enigme: Rangement                # Le petit coffre caché derrière les caisses de l'énigme.


func _init() -> void:
	nom_de_la_zone = "Valcreux"
	for nom in ["Sol", "Obstacles"]:                          # Les calques que zone.gd attend.
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	# Ombres qui suivent l'heure : validées au bac à sable (tests + images), donc activées ici.
	ombres = true
	meteo = "village"                                         # Météo + saison (voir meteo.gd), validées au bac à sable.
	hasard.seed = 2026
	_sol()
	super()                                                   # zone.gd : calques, tri devant/derrière...
	_maisons()
	_place_et_rues()
	_coins_de_vie()
	_foret()
	_village_vivant()                                         # Plus de vie : foin, bois, outils, linge, pots de fleurs.
	_remplir_quartiers()                                      # Haies, clôtures, jardins, bosquets et recoins habités.
	_fermer_raccourcis()                                      # Décors solides qui ferment les raccourcis entre les rues.
	_enigme_et_objets_mobiles()                               # Mini-énigme (caisses + coffre) et objets portables du village.
	_herbe_et_fleurs()
	_sorties()
	_panneaux()                                               # Les panneaux (leur texte est calculé d'après les sorties).
	_villageois()
	_animaux()                                                # Les animaux (posés en dernier : sur des cases libres).
	bloquer_pointes_d_eau(cases_pont.keys() + cases_chemin.keys())   # Plus personne ne marche sur une pointe d'eau (#37), sauf aux passages.
	add_child(Flaques.new())                                  # Les flaques d'eau sur les chemins et l'herbe rase (pluie puis séchage).


# ------------------------------------------------------------------ 1. LE SOL

func _couche(nom: String, z: int) -> TileMapLayer:
	var couche := TileMapLayer.new()
	couche.name = nom
	couche.tile_set = TUILES
	couche.z_index = z
	add_child(couche)
	return couche


func _sol() -> void:
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:                                         # Herbe, avec quelques touffes ici et là.
		for y in HAUTEUR:
			var t := Vector2i(22, 3)
			var r := hasard.randf()
			if r < 0.10:
				t = Vector2i(21 + hasard.randi_range(0, 2), 5)
			sol.set_cell(Vector2i(x, y), 0, t)
	# Herbe haute (plus foncée) : près de la forêt et dans les coins tranquilles.
	var herbe := {}
	for t in [[Vector2(6, 30), Vector2(4, 3)], [Vector2(50, 36), Vector2(4, 3)], [Vector2(44, 6), Vector2(3, 2)], [Vector2(20, 40), Vector2(3, 2)], [Vector2(66, 10), Vector2(5, 3)], [Vector2(68, 46), Vector2(5, 4)], [Vector2(28, 52), Vector2(4, 3)]]:
		Terrain.tache(herbe, t[0], t[1], hasard.randi_range(0, 9))
	Terrain.peindre(_couche("HerbeHaute", -10), herbe, Terrain.HERBE_HAUTE)
	# Les chemins de terre (courbes douces, rues larges).
	var terre := {}
	Terrain.tache(terre, PLACE, Vector2(6.5, 4.5), 1)                                           # La place, élargie.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(33, 17), Vector2(32, 8), Vector2(30, 0)), 2.6)   # Nord : lisière.
	Terrain.chemin(terre, [PLACE, Vector2(38, 22), Vector2(52, 22), Vector2(68, 21.5), Vector2(84, 20.5)], 3.0)  # Grand-rue large jusqu'à la sortie est.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(26.5, 32), Vector2(21, 40), Vector2(19.5, 48)), 2.6)  # Sud : vers les champs (entre les maisons).
	Terrain.chemin(terre, Terrain.courbe(Vector2(19.5, 48), Vector2(19.5, 53), Vector2(20, 58), Vector2(19.5, 64), 16), 2.8)  # Prolongement large vers la sortie sud.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(22, 18.5), Vector2(19, 15.5), Vector2(17, 15.5)), 2.0) # Ouest : chez Aldren...
	Terrain.chemin(terre, [Vector2(17, 15.5), Vector2(6, 15.5)], 2.0)                           # ... tout droit sur le pont (rangée 15).
	Terrain.chemin(terre, [Vector2(6, 16.2), Vector2(2.0, 16.2), Vector2(0, 15.0)], 1.8)      # Sentier vers la forêt du début, à gauche de chez Aldren.
	Terrain.chemin(terre, [Vector2(49, 22), Vector2(49, 14)], 1.8)                              # Ruelle de la chapelle.
	Terrain.chemin(terre, [Vector2(34, 33.5), Vector2(71, 33.5)], 1.8)                          # Ruelle derrière la forge (rang sud).
	Terrain.chemin(terre, [Vector2(71, 45), Vector2(71, 22)], 2.0)                              # Avenue est reliant la grand-rue au quartier sud.
	Terrain.chemin(terre, [Vector2(20.5, 45), Vector2(36, 45), Vector2(56, 45), Vector2(71, 45)], 2.2)   # Grande rue du sud : dessert chez le doyen, les maisons du sud et la ferme.
	Terrain.chemin(terre, [Vector2(48.5, 45), Vector2(48.5, 55)], 1.8)                          # Chemin de la ferme entre l'enclos à moutons et le champ de maïs.
	# Le ruisseau (assez large, il serpente du nord au sud, à l'ouest du village).
	var eau := {}
	var lit := Terrain.courbe(Vector2(14, -1), Vector2(10.5, 14), Vector2(17, 27), Vector2(11.5, 45))   # Partie nord/centre du ruisseau (jusqu'à y = 45).
	lit += Terrain.courbe(Vector2(11.5, 45), Vector2(8.5, 52), Vector2(12.5, 58), Vector2(9.5, 65), 16) # Suite du ruisseau jusqu'au bord sud (y = 65).
	Terrain.chemin(eau, lit, 3.2)
	for p in eau.keys():                                      # Le chemin s'arrête au bord de l'eau (le pont couvre la jonction).
		terre.erase(p)
	var masques_terre := Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE)
	for c in masques_terre:
		cases_chemin[c] = masques_terre[c]                    # (le masque : 15 = case entièrement en terre)
		pris[c] = true
	var calque_eau: TileMapLayer = _couche("Eau", -10)        # Le calque de tuiles du ruisseau.
	var masques_eau: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # Le ruisseau et ses berges, peints.
	Terrain.animer_eau(calque_eau)                            # On anime le courant et les reflets de l'eau.
	cases_eau = Terrain.cases_couvertes(masques_eau, 2)
	for c in masques_eau:
		pris[c] = true


# ------------------------------------------------------------------ 2. LES MAISONS

# Pose une maison. (x, bas) = coin bas-gauche du mur ; la porte donne sur la case (x + porte, bas).
func _maison(x: int, bas: int, largeur: int, porte: int, reglages := {}) -> Maison:
	var m := Maison.new()
	m.largeur = largeur
	m.porte_colonne = porte
	m.fenetres = reglages.get("fenetres", _fenetres_auto(largeur, porte))
	m.style_mur = reglages.get("mur", ["jaune", "blanc", "blanc", "pierre"][hasard.randi_range(0, 3)])
	m.style_toit = reglages.get("toit", ["chaume", "chaume_brun"][hasard.randi_range(0, 1)])
	m.style_porte = reglages.get("porte", ["rustique", "planches"][hasard.randi_range(0, 1)])
	m.a_pignon = reglages.get("pignon", largeur >= 5 and hasard.randf() < 0.6)
	m.a_cheminee = reglages.get("cheminee", true)
	m.a_enseigne = reglages.has("enseigne")
	m.enseigne = reglages.get("enseigne", "vide")
	m.porte_ouvrable = reglages.get("entrer", false)
	m.interieur = reglages.get("interieur", "")
	m.nom_lieu = reglages.get("nom", "")
	if reglages.has("noeud"):                                 # Le nom de la maison dans la carte : les horaires des
		m.name = reglages["noeud"]                            # villageois l'utilisent (ex : "MaisonBram"), voir horaires_valcreux.gd.
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE
	add_child(m)
	for dx in range(-1, largeur + 1):                         # Le mur, le toit au-dessus et un tour autour : plus de décor ici.
		for dy in range(-6, 1):
			pris[Vector2i(x + dx, bas + dy)] = true
	return m


# Des fenêtres de chaque côté de la porte (une case sur deux).
func _fenetres_auto(largeur: int, porte: int) -> Array[int]:
	var liste: Array[int] = []
	for c in largeur:
		if abs(c - porte) >= 2 and c % 2 == porte % 2:
			liste.append(c)
	if liste.is_empty() and largeur > 2:
		liste.append(0 if porte > 0 else largeur - 1)
	return liste


func _maisons() -> void:
	# 1. Maison de Maître Aldren, à l'écart, après le pont.
	_maison(3, 15, 6, 3, {"noeud": "MaisonAldren", "mur": "pierre", "toit": "chaume_brun", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn", "nom": "Chez Maître Aldren", "pignon": true})
	# Au nord-ouest de la place : la boulangerie et sa voisine, côte à côte.
	_maison(19, 15, 5, 2, {"noeud": "Boulangerie", "mur": "jaune", "enseigne": "boulangerie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/boulangerie.tscn", "nom": "Boulangerie de Mère Odile"})
	_maison(26, 15, 4, 1, {"noeud": "MaisonBram"})                 # Chez Bram.
	# Rang NORD de la grand-rue : l'auberge, la chapelle en retrait, puis les maisons espacées.
	_maison(36, 18, 7, 3, {"noeud": "Auberge", "mur": "blanc", "toit": "chaume", "enseigne": "auberge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/auberge.tscn", "nom": "Auberge « La Lanterne Basse »", "pignon": true, "porte": "vitree"})
	_maison(47, 13, 5, 2, {"noeud": "Chapelle", "mur": "pierre", "toit": "chaume_brun", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/chapelle.tscn", "nom": "Chapelle de l'Aube", "pignon": true, "cheminee": false})   # chapelle
	_maison(55, 18, 4, 1, {"noeud": "MaisonMira"})                 # Chez Mira.
	_maison(64, 18, 4, 2, {"noeud": "MaisonLena"})                 # Chez Léna.
	# Rang SUD de la grand-rue (portes vers la ruelle de derrière, grand-rue large devant).
	_maison(36, 31, 6, 2, {"noeud": "Forge", "mur": "pierre", "enseigne": "forge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/forge.tscn", "nom": "Forge de Brunn"})
	_maison(46, 31, 4, 1, {"noeud": "MaisonSana"})                 # Chez Sana.
	# Au sud-ouest de la place : l'échoppe de Tessa.
	_maison(19, 31, 5, 2, {"noeud": "Echoppe", "mur": "blanc", "enseigne": "poterie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/echoppe.tscn", "nom": "Échoppe de Tessa"})
	# Quartier SUD (portes donnant sur la grande rue du sud en y = 45) : le doyen, Roland et les parents de Joren.
	_maison(27, 42, 5, 2, {"noeud": "MaisonDoyen", "mur": "blanc", "toit": "chaume_brun", "pignon": true})
	_maison(42, 42, 4, 2, {"noeud": "MaisonRoland"})               # Chez le vieux Roland.
	_maison(56, 42, 4, 1, {"noeud": "MaisonJoren"})                # Chez les parents de Joren.


# ------------------------------------------------------------------ 3. LES DÉCORS

# Pose un décor si sa case est libre (sinon on ne fait rien). Renvoie le décor ou null.
func _poser(nom: String, c: Vector2i, variante := -1, force := false) -> Decor:
	if not force and (pris.has(c) or not bords_en_cases().has_point(c)):
		return null
	var fiche: Dictionary = CatalogueDecors.DECORS[nom]
	if variante < 0:                                          # Variante au hasard.
		variante = hasard.randi_range(0, 0 if fiche.get("melange", false) else fiche.get("variantes", []).size())   # (« melange » : 0, le décor choisit selon la case ; le tirage reste le même qu'avant)
	var d := Decor.poser(self, nom, c, variante)
	if d == null:                                             # Place déjà prise par un autre objet.
		return null
	for cc in d.cases_couvertes():
		pris[cc] = true
	return d


func _place_et_rues() -> void:
	var p := Vector2i(PLACE)
	_poser("puits", p + Vector2i(0, 0), 0, true)
	_poser("tableau_quetes", p + Vector2i(3, -3), 0, true)
	_poser("etal_marchand", p + Vector2i(-5, 1), 0, true)
	_poser("etal_marchand", p + Vector2i(1, 3), 1, true)
	for c in [Vector2i(30, 27), Vector2i(30, 28), Vector2i(30, 29)]:   # Caisses du marché, LE LONG de la route du sud.
		_poser("caisse_legumes", c, -1, true)
	_poser("banc", p + Vector2i(-3, -3), 0, true)
	_poser("banc", p + Vector2i(4, 1), 0, true)
	_poser("statue", p + Vector2i(-5, -2), 0, true)
	# LAMPADAIRES (règle du 2026-12-06, voir LAMPES_ROUTE et AUTRES_LAMPES) : allumés la nuit.
	for c in LAMPES_ROUTE + AUTRES_LAMPES:
		_poser("lampadaire", c, 0, true)
	_poser("torche", Vector2i(40, 31), 0, true)               # La seule torche : devant la forge (un bâtiment de travail).
	for c in PANNEAUX:                                        # La place des panneaux est gardée (ils sont posés après les sorties).
		pris[c] = true


# Petits groupes d'objets autour des maisons et des métiers : c'est ce qui rend le village vivant.
func _coins_de_vie() -> void:
	# Chez Aldren : potager clôturé, épouvantail, linge, bois coupé.
	Decor.poser_enclos(self, Rect2i(2, 17, 7, 5), 2)
	for x in range(3, 8):
		_poser("culture", Vector2i(x, 18), x % 6, true)
		_poser("culture", Vector2i(x, 19), (x + 2) % 6, true)
	_poser("epouvantail", Vector2i(7, 20), 0, true)
	for x in range(2, 9):
		for y in range(17, 22):
			pris[Vector2i(x, y)] = true
	_poser("corde_a_linge", Vector2i(1, 13), 0)
	_poser("tas_de_bois", Vector2i(9, 13))
	_poser("souche", Vector2i(10, 16))
	_poser("tonneau", Vector2i(2, 14))
	# Boulangerie : sacs de farine, tonneaux.
	for c in [Vector2i(18, 15), Vector2i(18, 14), Vector2i(24, 16)]:
		_poser("sacs", c)
	_poser("tonneaux", Vector2i(30, 15))
	# Auberge : tonneaux, caisses, brasero devant la porte.
	for c in [Vector2i(45, 17), Vector2i(44, 18), Vector2i(45, 18)]:     # (à droite de l'auberge ; la case 43, 19 est au lampadaire de la grand-rue)
		_poser(["tonneau", "tonneau", "caisse"][hasard.randi_range(0, 2)], c, -1, true)   # (une case chacun : rien sur le lampadaire)
	_poser("brasero", Vector2i(41, 20), 0, true)
	# Chapelle : cimetière fermé par un muret, tombes.
	Decor.poser_ligne(self, "muret", Vector2i(55, 5), Vector2i(65, 5))
	for i in 8:
		var c := Vector2i(56 + i, 7 + (i % 2) * 3)
		_poser(["stele", "croix_tombe", "stele_ancienne", "croix"][i % 4], c, -1)
	# (La chapelle n'a plus de torches : c'est un lampadaire, devant elle, qui l'éclaire. Voir AUTRES_LAMPES.)
	for x in range(55, 66):
		for y in range(5, 13):
			pris[Vector2i(x, y)] = true
	# Forge : enclume, forge allumée, bois, abreuvoir, tonneau d'eau.
	_poser("forge", Vector2i(34, 34), 0, true)
	_poser("enclume_forge", Vector2i(39, 34), 0, true)
	_poser("tas_de_bois", Vector2i(41, 35), 0)                # Tas de bois derrière la forge (ombre posée au sol).
	_poser("abreuvoir", Vector2i(35, 36), 0)
	_poser("seau", Vector2i(37, 35), 0)
	# Arrière des maisons du rang sud : petits jardins, linge, caisses.
	_poser("corde_a_linge", Vector2i(49, 35), 0)
	_poser("caisse", Vector2i(53, 35), 0)                      # Une caisse dans l'herbe, au bord de la ruelle (pas dessus : on passe).
	_poser("caisse_legumes", Vector2i(54, 35), 1)              # Une caisse de légumes à côté (dessin fixe : le hasard du reste du village ne change pas).
	_poser("bois_de_chauffage", Vector2i(62, 35))
	for x in range(63, 67):
		_poser("culture", Vector2i(x, 36), x % 6)
	# Échoppe de Tessa : jardinières, caisses, poteries.
	_poser("bac_a_fleurs", Vector2i(18, 31))
	_poser("caisses_cerclees", Vector2i(24, 31))
	_poser("coffre", Vector2i(18, 30))
	# Enclos à moutons au sud (les moutons viendront avec les animaux).
	Decor.poser_enclos(self, Rect2i(34, 49, 12, 7), 3)
	_poser("botte_de_foin", Vector2i(36, 51), 0, true)
	_poser("abreuvoir", Vector2i(42, 53), 0, true)
	for x in range(34, 46):
		for y in range(49, 56):
			pris[Vector2i(x, y)] = true
	# Grands champs de blé/maïs au sud-est.
	for x in range(52, 65):
		for y in range(49, 56):
			_poser("mais" if (x + y) % 3 else "culture", Vector2i(x, y), y % 6)
	# Bords du ruisseau : nénuphars (toutes leurs 3 cases restent dans l'eau, loin du pont).
	for c in cases_eau:
		if hasard.randf() < 0.05 and cases_eau.has(c + Vector2i(-1, 0)) and cases_eau.has(c + Vector2i(1, 0)) and absi(c.y - 14) > 2:
			_poser("nenuphars", c, -1, true)
	_pont(14, 2)                                              # Le pont de bois vers chez Aldren : LARGE (2 rangées, 14 et 15), car la route fait 2 cases.


# ------------------------------------------------------------------ 3 bis. UN VILLAGE PLUS VIVANT (ajouté le 2026-12-06)
# Fin d'été, début d'automne : on rentre le foin, on empile le bois pour l'hiver, le linge sèche, des outils traînent.
# RÈGLE : jamais en plein sur un chemin, ni devant une porte, ni dans la forêt : les trajets des villageois
# restent libres (vérifié par tests/test_trajets_pnj.gd, qui suit chaque emploi du temps).

# Pose un objet sur la PREMIÈRE case possible de la liste (même près d'une maison, où les cases sont « prises »).
# Refusé : une case de chemin (entièrement en terre), d'eau, de forêt, une porte ou la case juste devant une porte.
func _poser_si_possible(nom: String, candidates: Array, variante := 0) -> Decor:
	var portes := {}                                          # Les portes et la case devant chacune : interdites.
	for m in get_children().filter(func(n): return n is Maison):   # Chaque maison de la carte :
		portes[m.case_porte()] = true                         #   sa porte,
		portes[m.case_porte() + Vector2i.DOWN] = true         #   et la case juste devant.
	var formes: Array = CatalogueDecors.fiche(nom).get("cases", CatalogueDecors.UNE)   # Les cases de l'objet (depuis l'ancrage).
	for c in candidates:                                      # Chaque case proposée, dans l'ordre...
		var ok := true                                        # (possible, jusqu'à preuve du contraire)
		for f in formes:                                      # ... chaque case que l'objet couvrirait :
			var cc: Vector2i = c + f                          #   la case sur la carte,
			if not bords_en_cases().has_point(cc) or cases_chemin.get(cc, 0) == 15 or cases_eau.has(cc) or portes.has(cc) or cases_pont.has(cc) or occupants.has(cc):
				ok = false                                    #   chemin, eau, porte, pont ou déjà occupée : non.
		if ok:                                                # Toutes ses cases sont bonnes :
			var d := _poser(nom, c, variante, true)           # Possible : posé (Decor.poser refuse encore un objet dans un autre).
			if d:                                             #   s'il a bien été posé...
				return d                                      # Posé : terminé.
	return null                                               # Aucune case possible : rien.


func _village_vivant() -> void:  # Les petits objets de la vie de tous les jours.
	# Chez Aldren : le bois de l'hiver contre le mur, le billot, des outils, la brouette du potager, le linge au soleil.
	_poser_si_possible("bois_empile", [Vector2i(9, 12), Vector2i(9, 11)])   # Le bois, contre le mur est.
	_poser_si_possible("billot", [Vector2i(10, 11), Vector2i(2, 15)])        # Le billot, dégagé à droite du toit d'Aldren.
	var outils := _poser_si_possible("outils_mur", [Vector2i(3, 15), Vector2i(4, 15)], 0)
	if outils:                                                # (posés : leur phrase à eux)
		outils.texte_perso = "La pelle et le râteau d'Aldren. « Un explorateur doit savoir creuser », dit-il toujours."
	var brouette := _poser_si_possible("brouette", [Vector2i(5, 23), Vector2i(4, 23)])
	if brouette:                                              # (posée : sa phrase à elle)
		brouette.texte_perso = "La brouette d'Aldren, pleine de terre du potager. Sa roue grince depuis des années."
	_poser_si_possible("corde_a_linge", [Vector2i(5, 25), Vector2i(6, 24)])  # Le linge qui sèche dans le pré.
	# Le petit marché : un tonneau de pommes à côté du grand étal.
	_poser_si_possible("tonneau", [Vector2i(23, 24), Vector2i(23, 25)])     # (seulement si la case n'est pas en plein chemin)
	# Le pré du nord : on rentre le foin (une charrette chargée, des bottes).
	_poser_si_possible("charrette_foin", [Vector2i(40, 6), Vector2i(39, 6)])   # La charrette chargée...
	_poser_si_possible("botte_longue", [Vector2i(40, 8), Vector2i(41, 8)])     # ... et une botte tombée.
	# Grand-rue : des pots de fleurs devant les maisons de Mira et de Léna, et chez le doyen.
	for c in [Vector2i(58, 18), Vector2i(67, 18), Vector2i(27, 42), Vector2i(31, 42)]:   # (jamais devant une porte)
		_poser_si_possible("jardiniere", [c], (c.x + c.y) % 3)   # Une jardinière (roses, orange ou bleue).
	# Derrière la forge et les maisons du rang sud : bois, billot, tonneau, brouette.
	_poser_si_possible("bois_empile", [Vector2i(34, 37), Vector2i(33, 37), Vector2i(36, 37)])   # Le bois de la forge.
	_poser_si_possible("billot", [Vector2i(40, 36), Vector2i(33, 36)])       # Le billot, près des rondins.
	_poser_si_possible("tonneau", [Vector2i(60, 42), Vector2i(55, 42)])      # Un tonneau chez les parents de Joren.
	_poser_si_possible("charrette", [Vector2i(51, 34), Vector2i(51, 35)])     # Une vieille charrette garée dans la ruelle.
	_poser_si_possible("brouette", [Vector2i(66, 52), Vector2i(67, 52)])      # Une brouette au bord du champ de maïs.
	# À côté de l'enclos à moutons : les bottes de foin pour l'hiver.
	_poser_si_possible("bottes_empilees", [Vector2i(32, 49), Vector2i(32, 50)])   # Les bottes empilées.


# Pose une haie de buissons sur les cases libres d'une ligne horizontale ou verticale.
func _poser_haie(de: Vector2i, a: Vector2i, avec_baies := false) -> void:
	var pas := Vector2i((a - de).sign())                      # Direction case par case de la haie.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Nombre de cases de la ligne.
	for i in nb:                                              # On parcourt chaque case de la haie :
		var c := de + pas * i                                 #   case courante,
		var nom := "buisson_rond"                             #   buisson rond par défaut,
		if avec_baies and i % 3 == 1:                         #   un buisson de baies tous les 3 pas si demandé,
			nom = "buisson_baies"
		elif i % 2 == 1:                                      #   alterne avec un buisson feuillu pour le relief.
			nom = "buisson_feuillu"
		_poser(nom, c, 0)                                     #   Pose seulement si la case est libre.


# Pose une clôture en ligne sur les cases libres (avec embouts aux extrémités).
func _poser_cloture(de: Vector2i, a: Vector2i) -> void:
	var horiz := de.y == a.y                                  # Vrai si la clôture est horizontale.
	var pas := Vector2i((a - de).sign())                      # Direction case par case.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Longueur en cases.
	var nom := "cloture_h" if horiz else "cloture_v"          # Nom du décor selon l'orientation.
	for i in nb:                                              # Pour chaque case de la clôture :
		var v := 1                                            #   morceau du milieu,
		if i == 0 and nb > 1:                                 #   bout de départ,
			v = 0
		elif i == nb - 1 and nb > 1:                          #   bout de fin.
			v = 2
		_poser(nom, de + pas * i, v)                          #   Pose seulement si la case est libre.


# Pose un parterre (fleurs, cultures ou simples) dans un rectangle sur les cases libres.
func _poser_parterre(zone_rect: Rect2i, choix: Array) -> void:
	for x in range(zone_rect.position.x, zone_rect.end.x):    # Chaque colonne du rectangle :
		for y in range(zone_rect.position.y, zone_rect.end.y): #   chaque ligne :
			var c := Vector2i(x, y)                           #   case cible,
			var nom: String = choix[(x + y) % choix.size()]   #   alterne les variétés proprement.
			_poser(nom, c)                                    #   Pose seulement si la case est libre.


# Remplit les grands espaces vides de Valcreux : haies, clôtures, jardins, bosquets et berges fleuries.
func _remplir_quartiers() -> void:
	# 0. Protège les accès devant toutes les portes (3 cases de large, 2 de profondeur) pour les PNJ et le joueur.
	for n in get_children():                                  # Parcourt les nœuds de la carte :
		if n is Maison:                                       #   pour chaque maison,
			var p: Vector2i = n.case_porte()                  #   sa case de porte,
			for dx in range(-1, 2):                           #   largeur devant la porte,
				for dy in range(1, 3):                        #   2 cases devant la porte :
					pris[p + Vector2i(dx, dy)] = true         #   réservées libres.
	# 1. Rive ouest du ruisseau (x = 3..9) : bosquets, buissons, souches et fleurs sauvages.
	for c in [Vector2i(4, 6), Vector2i(7, 8), Vector2i(4, 27), Vector2i(7, 32), Vector2i(4, 39), Vector2i(8, 45), Vector2i(4, 52), Vector2i(6, 57)]:
		_poser(["chene", "pommier", "arbre_rond", "jeune_arbre"][(c.x + c.y) % 4], c, 0)
	for c in [Vector2i(6, 7), Vector2i(3, 29), Vector2i(8, 35), Vector2i(5, 43), Vector2i(6, 49), Vector2i(3, 55)]:
		_poser(["buisson", "buisson_feuillu", "buisson_baies"][c.y % 3], c, 0)
	_poser("souche", Vector2i(6, 26), 0)                      # Souche près du pré d'Aldren.
	_poser("rondins", Vector2i(5, 36), 0)                     # Rondins dans le bois de l'ouest.
	_poser("champignons", Vector2i(7, 37), 0)                 # Champignons près des rondins.
	_poser_haie(Vector2i(3, 24), Vector2i(8, 24), true)       # Haie au sud du potager d'Aldren.
	_poser_parterre(Rect2i(4, 30, 4, 2), ["fleurs_bleues", "fleurs_blanches", "simples"])
	_poser_parterre(Rect2i(4, 46, 3, 3), ["fleurs_jaunes", "herbe_haute", "fleurs_violettes"])
	# 2. Nord-ouest (entre le ruisseau et la route du nord, derrière la boulangerie).
	_poser("banc", Vector2i(16, 7), 0)                        # Banc tranquille face au ruisseau.
	_poser("jeune_arbre", Vector2i(20, 6), 0)                 # Jeune arbre derrière la boulangerie.
	_poser("bois_de_chauffage", Vector2i(19, 8), 0)           # Bois pour le four de la boulangerie.
	_poser("tonneau", Vector2i(25, 8), 0)                     # Tonneau derrière chez Bram.
	_poser_haie(Vector2i(15, 5), Vector2i(26, 5), true)       # Haie le long de la lisière nord-ouest.
	_poser_parterre(Rect2i(15, 9, 3, 3), ["fleurs_blanches", "fleurs_bleues", "herbe_haute"])
	# 3. Nord-est (au-dessus de l'auberge, autour de la chapelle et à l'est de Léna).
	_poser("tonneaux", Vector2i(34, 15), 0)                   # Réserve de tonneaux à gauche de l'auberge.
	_poser("bois_empile", Vector2i(34, 16), 0)                # Bois pour la cheminée de l'auberge.
	_poser_haie(Vector2i(44, 11), Vector2i(44, 17), true)     # Haie entre l'auberge et l'allée de la chapelle.
	_poser_parterre(Rect2i(45, 9, 2, 4), ["fleurs_blanches", "fleurs_violettes"])
	_poser_parterre(Rect2i(52, 9, 2, 4), ["fleurs_blanches", "fleurs_bleues"])
	_poser_haie(Vector2i(55, 13), Vector2i(65, 13), false)    # Haie devant le cimetière.
	# Cour partagée entre Mira et Léna (x = 59..63, y = 14..18).
	_poser("banc", Vector2i(61, 16), 0)                       # Banc entre les deux maisons (dégagé du lampadaire).
	_poser("corde_a_linge", Vector2i(60, 14), 0)              # Linge qui sèche au soleil.
	_poser("buisson_baies", Vector2i(59, 17), 0)              # Buisson à côté du banc.
	_poser_parterre(Rect2i(60, 15, 3, 2), ["fleurs_roses", "fleurs_jaunes", "fleurs_violettes"])
	# Verger et potager à l'est de Léna (x = 69..79, y = 5..18).
	_poser_cloture(Vector2i(69, 13), Vector2i(75, 13))        # Clôture du petit potager de Léna.
	_poser_cloture(Vector2i(75, 14), Vector2i(75, 17))        # Côté est du potager.
	_poser_parterre(Rect2i(70, 14, 5, 3), ["culture", "culture", "simples"])
	_poser("brouette", Vector2i(72, 18), 0)                   # Brouette du potager (dégagée du lampadaire).
	_poser("tas_de_bois", Vector2i(76, 15), 0)                # Bois rangé à côté.
	for c in [Vector2i(71, 7), Vector2i(77, 8), Vector2i(79, 13), Vector2i(74, 9)]:
		_poser(["chene", "pommier", "arbre_rond", "jeune_arbre"][c.x % 4], c, 0)
	for c in [Vector2i(69, 7), Vector2i(75, 6), Vector2i(79, 10), Vector2i(78, 16)]:
		_poser(["buisson", "buisson_feuillu", "buisson_baies"][c.y % 3], c, 0)
	_poser("souche", Vector2i(72, 10), 0)                     # Souche dans le bosquet nord-est.
	_poser("champignons", Vector2i(73, 10), 0)                # Champignons au pied de la souche.
	# 4. Grand jardin / parc public à l'est de Sana (x = 51..68, y = 25..31).
	_poser("corde_a_linge", Vector2i(51, 29), 0)              # Linge de Sana côté ruelle.
	_poser("tonneau", Vector2i(51, 27), 0)                    # Tonneau près de chez Sana.
	_poser_haie(Vector2i(52, 25), Vector2i(57, 25), true)     # Haie nord du parc (gauche).
	_poser_haie(Vector2i(61, 25), Vector2i(67, 25), true)     # Haie nord du parc (droite, passage au milieu).
	_poser_haie(Vector2i(54, 31), Vector2i(59, 31), false)    # Haie sud du parc (gauche).
	_poser_haie(Vector2i(63, 31), Vector2i(67, 31), false)    # Haie sud du parc (droite).
	_poser("banc", Vector2i(56, 27), 0)                       # Banc ouest du parc.
	_poser("banc", Vector2i(63, 27), 0)                       # Banc est du parc.
	_poser("bac_a_fleurs", Vector2i(59, 27), 0)               # Bac fleuri central.
	_poser("pommier", Vector2i(54, 28), 0)                    # Pommier ombragé.
	_poser("jeune_arbre", Vector2i(66, 28), 0)                # Jeune arbre à l'est du parc.
	_poser_parterre(Rect2i(56, 29, 4, 2), ["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues"])
	_poser_parterre(Rect2i(62, 29, 4, 2), ["fleurs_roses", "fleurs_blanches", "simples"])
	# Entre la forge et chez Sana (x = 43..44, y = 27..31).
	_poser("bois_de_chauffage", Vector2i(43, 28), 0)          # Bois entre la forge et Sana.
	_poser("buisson_rond", Vector2i(44, 30), 0)               # Buisson près de la ruelle.
	# 5. À l'ouest et au sud de l'échoppe de Tessa (x = 13..18, y = 28..42).
	_poser("caisse", Vector2i(17, 28), 0)                     # Caisse de poteries à l'arrière.
	_poser("tonneau", Vector2i(17, 30), 0)                    # Tonneau de glaise.
	_poser("banc", Vector2i(14, 39), 0)                       # Banc au bord du ruisseau.
	_poser("buisson_baies", Vector2i(17, 39), 0)              # Buisson près du banc.
	_poser_cloture(Vector2i(14, 33), Vector2i(18, 33))        # Petite clôture du jardin de simples.
	_poser_parterre(Rect2i(14, 34, 4, 2), ["simples", "fleurs_violettes", "fleurs_bleues"])
	# 6. Quartier sud : cours et jardins entre Doyen, Roland et Joren (y = 36..43).
	# Entre Doyen et Roland (x = 33..40, y = 37..42) :
	_poser("corde_a_linge", Vector2i(33, 41), 0)              # Linge qui sèche près du doyen.
	_poser("banc", Vector2i(37, 42), 0)                       # Banc devant la haie, face à la rue du sud.
	_poser_cloture(Vector2i(33, 37), Vector2i(40, 37))        # Clôture le long de la ruelle.
	_poser_parterre(Rect2i(35, 38, 4, 3), ["culture", "simples", "fleurs_jaunes"])
	# Entre Roland et Joren (x = 47..54, y = 37..42) :
	_poser("pommier", Vector2i(50, 38), 0)                    # Pommier entre les deux maisons.
	_poser("tas_de_bois", Vector2i(47, 41), 0)                # Bois pour l'hiver.
	_poser("caisse_legumes", Vector2i(53, 41), 2)             # Caisse de légumes.
	_poser_cloture(Vector2i(47, 42), Vector2i(54, 42))        # Petite clôture donnant sur la rue du sud.
	_poser_parterre(Rect2i(48, 38, 5, 3), ["fleurs_rouges", "fleurs_jaunes", "culture"])
	# À l'est de chez Joren (x = 61..68, y = 36..43) :
	_poser("bois_empile", Vector2i(62, 39), 0)                # Pile de bûches.
	_poser("tas_de_foin", Vector2i(65, 38), 0)                # Tas de foin.
	_poser("botte_ronde", Vector2i(67, 40), 0)                # Botte de paille.
	_poser_haie(Vector2i(61, 42), Vector2i(68, 42), true)     # Haie longeant la rue du sud.
	_poser_parterre(Rect2i(62, 40, 4, 2), ["fleurs_jaunes", "fleurs_blanches"])
	# 7. Quartier de la ferme au sud (y = 47..58) et bordure est (x = 73..80, y = 25..58).
	_poser("tas_de_foin", Vector2i(26, 49), 0)                # Foin au sud-ouest de l'enclos.
	_poser("botte_ronde", Vector2i(25, 51), 0)                # Botte de paille.
	_poser("caisse_legumes", Vector2i(66, 49), 0)             # Récolte au bord du champ de maïs.
	_poser("sacs", Vector2i(67, 50), 0)                       # Sacs de grains.
	_poser("botte_longue", Vector2i(66, 54), 0)               # Botte couchée.
	_poser_haie(Vector2i(35, 57), Vector2i(44, 57), true)     # Haie sous l'enclos à moutons.
	_poser_haie(Vector2i(53, 57), Vector2i(63, 57), true)     # Haie sous le champ de maïs.
	# Grande bordure est (x = 73..80, y = 25..58) : bosquets, buissons et clairières fleuries.
	for c in [Vector2i(76, 26), Vector2i(78, 31), Vector2i(75, 36), Vector2i(78, 42), Vector2i(76, 47), Vector2i(79, 53), Vector2i(74, 56)]:
		_poser(["chene", "sapin", "arbre_rond", "jeune_arbre", "pommier"][(c.x + c.y) % 5], c, 0)
	for c in [Vector2i(74, 29), Vector2i(77, 34), Vector2i(74, 40), Vector2i(77, 45), Vector2i(75, 51), Vector2i(77, 56)]:
		_poser(["buisson", "buisson_feuillu", "buisson_baies"][c.y % 3], c, 0)
	_poser("rocher_gros", Vector2i(75, 43), 0)                # Rocher dans les bois à l'est.
	_poser("souche", Vector2i(76, 33), 0)                     # Souche à l'est.
	_poser("champignons", Vector2i(77, 33), 0)                # Champignons à côté.
	# 8. Roseaux (quenouilles) et fleurs le long des berges libres du ruisseau.
	for c in cases_eau:                                       # Pour chaque case d'eau du ruisseau :
		if absi(c.y - 14) <= 2:                               #   on laisse les abords du pont libres,
			continue
		for d in [Vector2i.LEFT, Vector2i.RIGHT]:             #   regarde les berges gauche et droite :
			var berge: Vector2i = c + d                       #   case de berge,
			if not pris.has(berge) and bords_en_cases().has_point(berge) and hasard.randf() < 0.38:
				_poser("quenouilles" if hasard.randf() < 0.65 else "fleurs_bleues", berge)
	# 9. Finitions du bas de la carte (rangées 50 à 63) : combler les coins d'herbe encore vides.
	# Bas-ouest, sur la rive ouest du ruisseau (x = 3..8, y = 50..60).
	_poser_parterre(Rect2i(4, 50, 3, 2), ["fleurs_bleues", "fleurs_blanches", "simples"])   # Fleurs sauvages au bord de l'eau.
	_poser_parterre(Rect2i(4, 54, 4, 2), ["fleurs_jaunes", "herbe_haute", "fleurs_violettes"])   # Parterre fleuri dans la clairière ouest.
	_poser_parterre(Rect2i(5, 58, 3, 2), ["fleurs_bleues", "fleurs_blanches", "herbe_haute"])   # Fleurs près de la lisière sud-ouest.
	_poser("souche", Vector2i(5, 51), 0)                      # Vieille souche sur la rive ouest.
	_poser("champignons", Vector2i(6, 51), 0)                 # Champignons au pied de la souche.
	_poser("rondins", Vector2i(4, 57), 0)                     # Rondins coupés près du bois ouest.
	_poser("rocher", Vector2i(7, 56), 0)                      # Petit rocher près de la berge.
	_poser("buisson_baies", Vector2i(7, 53), 0)               # Buisson à baies côté ruisseau.
	_poser("buisson_feuillu", Vector2i(3, 59), 0)             # Buisson feuillu en lisière sud-ouest.
	_poser("buisson_rond", Vector2i(8, 59), 0)                # Buisson rond près de l'embouchure sud.
	_poser_touffe_herbe_haute(Vector2i(5, 53))                # Touffe dense d'herbes hautes à l'ouest.
	_poser_touffe_herbe_haute(Vector2i(6, 56))                # Deuxième touffe dense vers le sud-ouest.
	# Bande d'herbe entre le ruisseau et la route du sud (x = 14..16, y = 50..60).
	_poser("buisson_rond", Vector2i(15, 50), 0)               # Buisson en bordure du chemin sud.
	_poser("fleurs_jaunes", Vector2i(15, 51))                 # Fleurs jaunes le long du chemin.
	_poser("buisson_baies", Vector2i(15, 52), 0)              # Buisson à baies côté ruisseau.
	_poser("souche_petite", Vector2i(14, 53), 0)              # Petite souche près de la berge.
	_poser("champignons", Vector2i(15, 53), 0)                # Champignons à côté de la souche.
	_poser("buisson_feuillu", Vector2i(15, 55), 0)            # Buisson feuillu face au ruisseau.
	_poser("jeune_arbre", Vector2i(15, 58), 0)                # Jeune arbre avant la sortie sud.
	_poser_parterre(Rect2i(14, 54, 3, 2), ["fleurs_bleues", "herbe_haute", "simples"])   # Parterre entre ruisseau et chemin.
	_poser_parterre(Rect2i(14, 59, 2, 2), ["fleurs_blanches", "fleurs_jaunes", "herbe_haute"])   # Fleurs près de la sortie sud (hors route).
	# Entre la route du sud et l'enclos à moutons (x = 24..33, y = 50..60, loin du panneau en 23, 57).
	_poser("banc", Vector2i(25, 54), 0)                       # Banc tranquille face au pré.
	_poser("buisson_baies", Vector2i(24, 53), 0)              # Buisson à côté du banc.
	_poser("buisson_rond", Vector2i(31, 52), 0)               # Buisson près de l'enclos à moutons.
	_poser("souche", Vector2i(30, 56), 0)                     # Souche au sud de la clairière.
	_poser("champignons", Vector2i(31, 56), 0)                # Champignons contre la souche.
	_poser("rocher", Vector2i(26, 58), 0)                     # Petit rocher dans l'herbe.
	_poser("buisson_feuillu", Vector2i(29, 59), 0)            # Buisson feuillu près de la lisière sud.
	_poser("jeune_arbre", Vector2i(32, 58), 0)                # Jeune arbre à l'angle de l'enclos.
	_poser_parterre(Rect2i(24, 55, 4, 2), ["fleurs_jaunes", "fleurs_roses", "herbe_haute"])   # Parterre fleuri près du banc.
	_poser_parterre(Rect2i(28, 57, 4, 3), ["fleurs_bleues", "fleurs_blanches", "simples"])   # Fleurs et simples au sud.
	_poser_touffe_herbe_haute(Vector2i(27, 51))               # Touffe dense d'herbes hautes dans le pré.
	_poser_touffe_herbe_haute(Vector2i(25, 59))               # Touffe dense près de la lisière sud.
	# Bande sud sous les haies de l'enclos, du chemin et du champ de maïs (x = 35..65, y = 58..60).
	_poser_parterre(Rect2i(35, 58, 6, 2), ["fleurs_jaunes", "fleurs_blanches", "herbe_haute"])   # Fleurs sous l'enclos à moutons.
	_poser_parterre(Rect2i(43, 58, 6, 2), ["fleurs_rouges", "fleurs_violettes", "simples"])   # Fleurs sous le chemin de la ferme.
	_poser_parterre(Rect2i(51, 58, 6, 2), ["fleurs_jaunes", "fleurs_roses", "herbe_haute"])   # Fleurs sous l'entrée du champ.
	_poser_parterre(Rect2i(59, 58, 6, 2), ["fleurs_bleues", "fleurs_blanches", "herbe_haute"])   # Fleurs sous le champ de maïs.
	_poser("buisson_rond", Vector2i(38, 59), 0)               # Buisson rond en lisière sud.
	_poser("souche_petite", Vector2i(46, 59), 0)              # Petite souche au bout du chemin de la ferme.
	_poser("buisson_baies", Vector2i(50, 58), 0)              # Buisson à baies devant la lisière.
	_poser("rocher", Vector2i(56, 59), 0)                     # Petit rocher sous le champ de maïs.
	_poser("buisson_feuillu", Vector2i(62, 59), 0)            # Buisson feuillu vers le sud-est.
	# Sud-est, à l'est du champ de maïs (x = 67..79, y = 50..60).
	_poser("rondins", Vector2i(69, 51), 0)                    # Rondins près du bord du champ.
	_poser("tas_de_bois", Vector2i(71, 51), 0)                # Tas de bois de la ferme.
	_poser("botte_ronde", Vector2i(68, 55), 0)                # Botte de paille au sud-est du champ.
	_poser("souche", Vector2i(71, 56), 0)                     # Souche près des arbres du sud-est.
	_poser("champignons", Vector2i(72, 56), 0)                # Champignons à côté de la souche.
	_poser("buisson_baies", Vector2i(70, 58), 0)              # Buisson à baies au sud-est.
	_poser("buisson_rond", Vector2i(76, 54), 0)               # Buisson rond dans les bois est.
	_poser("rocher", Vector2i(73, 59), 0)                     # Petit rocher en lisière sud-est.
	_poser_parterre(Rect2i(68, 52, 4, 2), ["fleurs_jaunes", "fleurs_blanches", "herbe_haute"])   # Parterre fleuri à l'est du champ.
	_poser_parterre(Rect2i(72, 54, 4, 2), ["fleurs_bleues", "simples", "herbe_haute"])   # Simples et fleurs près du bois est.
	_poser_parterre(Rect2i(67, 57, 5, 3), ["fleurs_roses", "fleurs_jaunes", "herbe_haute"])   # Grand parterre fleuri au sud-est.
	_poser_touffe_herbe_haute(Vector2i(74, 52))               # Touffe dense d'herbes hautes à l'est.
	_poser_touffe_herbe_haute(Vector2i(76, 58))               # Touffe dense d'herbes hautes au sud-est.
	# 10. Abords de la sortie ouest (à gauche de chez Aldren) et quelques recoins verts restants.
	_poser("simples", Vector2i(1, 13), 0)                     # Simples au bord nord du sentier vers la forêt.
	_poser("fleurs_bleues", Vector2i(1, 17), 0)               # Fleurs à l'angle du potager d'Aldren.
	_poser("fleurs_blanches", Vector2i(0, 17), 0)             # Fleurs en lisière sud du sentier ouest.
	_poser_parterre(Rect2i(28, 32, 4, 2), ["fleurs_jaunes", "fleurs_blanches", "simples"])   # Parterre entre la route du sud et la forge.
	_poser_parterre(Rect2i(35, 6, 2, 3), ["fleurs_jaunes", "simples", "herbe_haute"])        # Fleurs et simples à l'ouest du pré du nord.
	_poser_parterre(Rect2i(75, 38, 3, 2), ["fleurs_violettes", "herbe_haute", "simples"])    # Sous-bois fleuri à l'est du village.
	_poser_parterre(Rect2i(74, 46, 2, 2), ["fleurs_bleues", "fleurs_blanches"])              # Fleurs près des arbres de l'est.


# Pose une bande d'herbe très haute bloquante sur les cases libres d'une ligne horizontale ou verticale.
func _poser_herbe_dense(de: Vector2i, a: Vector2i) -> void:
	var pas := Vector2i((a - de).sign())                      # Direction case par case de la bande.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Nombre de cases de la ligne.
	for i in nb:                                              # Pour chaque case de la ligne :
		_poser("herbe_dense", de + pas * i)                   #   pose une herbe très haute bloquante si la case est libre.


# Pose des décors solides (haies, clôtures, buissons, rochers, herbe très haute) pour fermer les raccourcis entre les rues.
func _fermer_raccourcis() -> void:
	# 1. Nord-est : sépare le pré du nord de l'allée de la chapelle (prolonge la haie de l'auberge vers le nord).
	_poser_haie(Vector2i(44, 5), Vector2i(44, 10), true)      # Haie haute entre le pré du nord et la chapelle.
	_poser_herbe_dense(Vector2i(43, 6), Vector2i(43, 10))     # Double rangée d'herbe très haute contre cette haie.
	_poser("rocher_gros", Vector2i(35, 11), 0)                # Gros rocher au nord-ouest de l'auberge (ferme le passage par le pré).
	_poser_herbe_dense(Vector2i(34, 12), Vector2i(36, 12))    # Herbe très haute devant le rocher vers la route du nord.
	# 2. Est de Léna : ferme le passage entre le potager de Léna et la lisière est (on passe par la grand-rue).
	_poser_haie(Vector2i(69, 14), Vector2i(69, 17), false)    # Haie entre chez Léna et son potager.
	_poser_herbe_dense(Vector2i(76, 14), Vector2i(79, 14))    # Herbe très haute à l'est du potager jusqu'à la forêt.
	_poser("rocher", Vector2i(77, 17), 0)                     # Rocher en bordure nord de la grand-rue est.
	# 3. Entre la grand-rue et la ruelle derrière la forge / Sana (y = 25..31).
	_poser_herbe_dense(Vector2i(33, 25), Vector2i(33, 30))    # Herbe très haute à l'ouest de la forge (sans toucher la ruelle y=33).
	_poser("rocher_gros", Vector2i(34, 26), 0)                # Gros rocher contre l'arrière de la forge.
	_poser_haie(Vector2i(43, 25), Vector2i(43, 27), true)     # Haie entre la forge et chez Sana.
	_poser_herbe_dense(Vector2i(44, 25), Vector2i(44, 29))    # Herbe très haute contre cette haie.
	# Parc public à l'est de Sana : accessible depuis la grand-rue (nord), fermé côté ruelle (sud) et côtés.
	_poser_haie(Vector2i(60, 31), Vector2i(62, 31), false)    # Ferme la trouée sud du parc vers la ruelle.
	_poser_cloture(Vector2i(52, 26), Vector2i(52, 30))        # Clôture ouest du parc (entre Sana et le parc).
	_poser_herbe_dense(Vector2i(68, 25), Vector2i(68, 31))    # Herbe très haute à l'est du parc le long de l'avenue est.
	# 4. Quartier sud : ferme les raccourcis entre la ruelle (y = 33.5) et la grande rue du sud (y = 45).
	_poser_haie(Vector2i(25, 36), Vector2i(25, 42), true)     # Haie à l'ouest de chez le doyen.
	_poser_herbe_dense(Vector2i(24, 36), Vector2i(24, 41))    # Herbe très haute le long de cette haie.
	_poser_cloture(Vector2i(33, 42), Vector2i(36, 42))        # Prolonge la fermeture sud du jardin entre Doyen et Roland.
	_poser_cloture(Vector2i(38, 42), Vector2i(40, 42))        # Suite de la clôture, le banc en (37, 42) reste libre.
	_poser_haie(Vector2i(47, 36), Vector2i(54, 36), false)    # Haie au nord du jardin entre Roland et Joren (côté ruelle).
	_poser_herbe_dense(Vector2i(61, 36), Vector2i(68, 36))    # Herbe très haute au nord du jardin à l'est de Joren.
	_poser_cloture(Vector2i(68, 37), Vector2i(68, 41))        # Clôture est du jardin de Joren (le long de l'avenue est).
	# 5. Sud-ouest (échoppe de Tessa et berge du ruisseau) : ferme la traversée le long de l'eau.
	_poser_herbe_dense(Vector2i(14, 24), Vector2i(18, 24))    # Herbe très haute au sud-ouest de la place (laisse le chat en 17, 19 libre).
	_poser("buisson_feuillu", Vector2i(16, 28), 0)            # Buisson derrière l'échoppe de Tessa.
	_poser_haie(Vector2i(16, 36), Vector2i(16, 41), true)     # Haie au sud du jardin de simples de Tessa.
	_poser("rocher", Vector2i(15, 41), 0)                     # Rocher près du ruisseau.
	# 6. Sud de la grande rue du sud (entre la route des champs, l'enclos à moutons et le champ de maïs).
	_poser_haie(Vector2i(24, 48), Vector2i(24, 52), true)     # Haie en bordure est de la route des champs.
	_poser_herbe_dense(Vector2i(25, 48), Vector2i(32, 48))    # Herbe très haute entre la route des champs et l'enclos à moutons.
	_poser_herbe_dense(Vector2i(32, 51), Vector2i(32, 57))    # Herbe très haute le long du côté ouest de l'enclos à moutons.
	_poser_haie(Vector2i(24, 59), Vector2i(33, 59), false)    # Haie au sud de la clairière vers la lisière sud.
	_poser_herbe_dense(Vector2i(35, 58), Vector2i(44, 58))    # Herbe très haute sous l'enclos à moutons.
	_poser_herbe_dense(Vector2i(53, 58), Vector2i(63, 58))    # Herbe très haute sous le champ de maïs.
	# 7. Bordure est (x = 73..79, y = 25..57) : comble les grands espaces d'herbe et bloque les raccourcis parallèles à l'avenue est.
	_poser_herbe_dense(Vector2i(73, 28), Vector2i(78, 28))    # Bande d'herbe très haute au nord de la bordure est.
	_poser_haie(Vector2i(73, 35), Vector2i(78, 35), true)     # Haie transversale à l'est du village.
	_poser_herbe_dense(Vector2i(73, 41), Vector2i(78, 41))    # Bande d'herbe très haute à hauteur de la rue du sud.
	_poser_herbe_dense(Vector2i(73, 48), Vector2i(78, 48))    # Bande d'herbe très haute au sud-est.
	_poser_haie(Vector2i(68, 56), Vector2i(74, 56), false)    # Haie à l'est du champ de maïs vers les bois du sud-est.
	# 8. Rive ouest du ruisseau (au sud du potager d'Aldren) : ferme les grands espaces d'herbe.
	_poser_herbe_dense(Vector2i(4, 25), Vector2i(9, 25))      # Herbe très haute sous la haie d'Aldren.
	_poser_herbe_dense(Vector2i(4, 34), Vector2i(8, 34))      # Herbe très haute dans le bois ouest.
	_poser_herbe_dense(Vector2i(4, 42), Vector2i(8, 42))      # Herbe très haute au sud-ouest du ruisseau.


# Pose la mini-énigme (caisses à pousser cachant un petit coffre) et les objets portables du village.
func _enigme_et_objets_mobiles() -> void:
	# (a) Mini-énigme derrière la boulangerie : un petit coffre coincé entre la haie (y=5) et un arbre (20,6), caché par des caisses.
	var case_coffre := Vector2i(21, 6)                        # La case du coffre, contre la haie nord et le jeune arbre.
	coffre_enigme = Rangement.poser_coffre(self, case_coffre, "coffre_valcreux_boulangerie", [["pieces", 15], ["potion_soin", 1]], "Petit coffre")   # Pose le coffre avec sa récompense.
	pris[case_coffre] = true                                  # Réserve la case du coffre pour ne rien poser dessus ensuite.
	for c in [Vector2i(21, 7), Vector2i(22, 6), Vector2i(23, 6)]:   # Les 3 caisses qui ferment le recoin devant le coffre.
		var caisse := ObjetMobile.poser_mobile(self, "caisse", c, "caisse", "Caisse")   # Pose une caisse poussable comme dans le bac à sable.
		if caisse:                                            # Si la caisse a bien été posée sur une case libre :
			caisses.append(caisse)                            #   on la garde dans la liste pour les tests.
			pris[c] = true                                    #   et on réserve sa case.
	for c in [Vector2i(20, 7), Vector2i(22, 7), Vector2i(23, 7), Vector2i(24, 6)]:   # Cases de manœuvre autour des caisses :
		pris[c] = true                                        #   gardées libres (pas de caillou ni de buisson) pour pouvoir pousser.
	# (b) Trois objets portables posés naturellement dans le village (comme dans le bac à sable).
	var specs_portables := [                                  # Liste : [type décor, case, nom affiché, variante].
		["seau", Vector2i(28, 24), "Seau", 0],                # Un seau sur la place, près du puits.
		["sac", Vector2i(24, 17), "Sac de farine", 0],        # Un sac devant la boulangerie, près de la pile de sacs.
		["tonneau", Vector2i(43, 35), "Petit tonneau", 0],    # Un petit tonneau derrière la forge, au bord de la ruelle.
	]
	for spec in specs_portables:                              # Pour chaque objet portable à placer :
		var obj := ObjetMobile.poser_mobile(self, spec[0], spec[1], "portable", spec[2], spec[3])   # Pose l'objet portable comme dans le bac à sable.
		if obj:                                               # Si la pose a réussi (case libre) :
			portables.append(obj)                             #   on le garde dans la liste pour les tests.
			pris[spec[1]] = true                              #   et on réserve sa case.


# Forêt dense sur les bords (sauf aux sorties). On ne peut pas y entrer : les cases sont bloquées.
func _foret() -> void:
	var sorties := [Rect2i(27, 0, 6, 6), Rect2i(78, 18, 6, 6), Rect2i(17, 58, 6, 6), Rect2i(0, 13, 3, 4)]   # Trouées dans la forêt pour les 4 sorties (84 × 64).
	for x in LARGEUR:
		for y in HAUTEUR:
			var c := Vector2i(x, y)
			# Épaisseur de la forêt qui ondule le long de chaque bord.
			var nord := 3.0 + 1.5 * sin(x * 0.45) + 1.0 * sin(x * 1.3)
			var ouest := 2.0 + 1.2 * sin(y * 0.5 + 1.0)
			var sud := 2.0 + 1.2 * sin(x * 0.6 + 2.0)
			var est := 2.0 + 1.0 * sin(y * 0.7)
			var dans := y < nord or x < ouest or y >= HAUTEUR - sud or x >= LARGEUR - est
			if not dans or sorties.any(func(r): return r.has_point(c)) or cases_eau.has(c):
				continue
			if occupants.get(c) is Decor or occupants.get(c) is Maison:   # Déjà une maison ou un objet : on n'y touche pas.
				continue
			occuper(c, self)                                  # Bloquée (la carte elle-même « occupe » la case).
			pris[c] = true
			if (x + y * 3) % 2 == 0 and hasard.randf() < 0.85:
				var arbre: String = ["chene", "sapin", "arbre_rond", "sapin", "chene", "jeune_arbre"][hasard.randi_range(0, 5)]
				Decor.poser(self, arbre, c, 0)
			elif hasard.randf() < 0.3:
				Decor.poser(self, ["buisson_rond", "buisson_feuillu"][hasard.randi_range(0, 1)], c, 0)
	# Quelques arbres isolés dans le village (ombre, pommiers près des maisons).
	for c in [Vector2i(12, 24), Vector2i(16, 25), Vector2i(24, 10), Vector2i(38, 11), Vector2i(53, 11), Vector2i(10, 20), Vector2i(38, 39), Vector2i(34, 39), Vector2i(15, 36), Vector2i(73, 27), Vector2i(68, 13), Vector2i(68, 53), Vector2i(28, 53), Vector2i(72, 38), Vector2i(74, 49)]:
		_poser(["pommier", "chene", "jeune_arbre"][hasard.randi_range(0, 2)], c, 0)


# Pose deux touffes serrées d'herbes hautes sur une case libre (en gardant le refus d'objet sur un autre).
func _poser_paire_herbe_haute(c: Vector2i) -> bool:   # Pose un duo serré de touffes sur une case d'herbe libre.
	if pris.has(c) or not bords_en_cases().has_point(c) or not est_libre(c):   # Case déjà prise, hors carte ou bloquée :
		return false                                          # on ne pose rien ici.
	var d1: Decor = Decor.poser(self, "herbe_haute", c, 0)    # Pose la 1re touffe (Decor.poser refuse si un objet occupe).
	if d1 == null:                                            # Si la pose a été refusée :
		return false                                          # on abandonne cette case.
	pris[c] = true                                            # La case est désormais occupée par ces herbes hautes.
	var sens: float = 1.0 if (c.x + c.y) % 2 == 0 else -1.0   # Alterne légèrement le décalage horizontal selon la case.
	if d1.dessin != null:                                     # Si le dessin de la 1re touffe est prêt :
		d1.dessin.position += Vector2(-5.0 * sens, -5.0)      # on le décale un peu pour laisser place à la 2e touffe.
	var v1: int = Decor.variante_melangee(c, 3)               # Numéro de dessin choisi par le mélange pour la 1re touffe.
	var v2: int = 1 if v1 == 0 else (3 - v1)                  # Variante différente (1 ou 2) pour la 2e touffe.
	var d2: Decor = Decor.poser(self, "herbe_haute", c, v2)   # Pose la 2e touffe sur la même case (2 fois plus serrée).
	if d2 != null and d2.dessin != null:                      # Si la 2e touffe a bien été posée :
		d2.dessin.position += Vector2(5.0 * sens, 0.0)        # on la décale de l'autre côté pour former une touffe dense.
	return true                                               # Paire posée avec succès.


# Pose un petit groupe de cases voisines d'herbes hautes serrées autour de la case d'origine.
func _poser_touffe_herbe_haute(origine: Vector2i) -> void:   # Regroupe les hautes herbes en touffes de cases voisines.
	if not _poser_paire_herbe_haute(origine):                 # On pose d'abord la case d'origine de la touffe :
		return                                                # si elle n'est pas libre, on s'arrête.
	var voisins: Array[Vector2i] = [                          # Les décalages vers les cases voisines à grouper :
		Vector2i.RIGHT,                                       # voisine de droite,
		Vector2i.DOWN,                                        # voisine du bas,
		Vector2i.LEFT,                                        # voisine de gauche,
		Vector2i.UP,                                          # voisine du haut,
		Vector2i(1, 1),                                       # voisine diagonale bas-droite.
	]                                                         # Fin de la liste des voisines candidates.
	var depart: int = hasard.randi_range(0, voisins.size() - 1)   # Point de départ aléatoire pour varier la forme de la touffe.
	var objectif: int = hasard.randi_range(2, 4)              # Nombre de cases voisines à ajouter (groupe de 3 à 5 cases).
	var ajoutes: int = 0                                      # Compteur de cases voisines ajoutées à cette touffe.
	for i: int in voisins.size():                             # On parcourt les voisines dans l'ordre tournant :
		if ajoutes >= objectif:                               # si le groupe est complet :
			break                                             # on arrête d'agrandir la touffe.
		var dec: Vector2i = voisins[(depart + i) % voisins.size()]   # Décalage de la voisine essayée.
		if _poser_paire_herbe_haute(origine + dec):           # Si cette voisine est libre et autorisée :
			ajoutes += 1                                      # une case voisine de plus dans la touffe.


# Fleurs, herbes, cailloux, champignons sur l'herbe libre : des petits détails partout.
func _herbe_et_fleurs() -> void:
	var fleurs := ["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues", "fleurs_blanches", "fleurs_violettes", "fleurs_roses"]
	for x in range(46, 50):                                   # La place de Bram (il garde ses moutons en 47, 52) et son accès : ni caillou ni souche.
		for y in range(48, 57):
			pris[Vector2i(x, y)] = true
	for x in range(16, 19):                                   # Zone du chat (17, 19) : reste libre pour qu'il puisse s'y promener.
		for y in range(19, 21):
			pris[Vector2i(x, y)] = true
	for x in range(37, 40):                                   # Zone des moineaux (37..39, 7..8) : reste libre sans cailloux ni buissons.
		for y in range(7, 9):
			pris[Vector2i(x, y)] = true
	var derriere_solitaires := {}                             # Cases autour/derrière un objet haut (lampe, panneau...) : pas de caillou/souche ici.
	var solitaires: Array[Vector2i] = []                      # Positions des objets hauts déjà posés + des panneaux à venir.
	for n in get_children():
		if n is Decor and n.type in ["lampadaire", "statue", "brasero", "torche", "puits", "tableau_quetes"]:
			solitaires.append(n.case_ancrage())
	for c in PANNEAUX:
		solitaires.append(c)
	for s in solitaires:                                      # Protège les cases voisines et les 2 cases au-dessus (hauteur d'un lampadaire).
		for dx in range(-1, 2):
			for dy in range(-2, 2):
				derriere_solitaires[s + Vector2i(dx, dy)] = true
	for x in LARGEUR:
		for y in HAUTEUR:
			var c := Vector2i(x, y)
			if pris.has(c):
				continue
			var r := hasard.randf()
			if r < 0.11:
				_poser(fleurs[hasard.randi_range(0, fleurs.size() - 1)], c)
			elif r < 0.28:
				if hasard.randf() < 0.32:
					_poser_touffe_herbe_haute(c)              # Touffe dense de 3 à 5 cases voisines (2 herbes par case).
				else:
					_poser_paire_herbe_haute(c)               # Duo serré d'herbes hautes sur la case.
			elif r < 0.31:
				if not derriere_solitaires.has(c):            # Évite de chevaucher un lampadaire ou un panneau devant.
					_poser(["buisson_rond", "buisson_baies"][hasard.randi_range(0, 1)], c)
			elif r < 0.335:
				if not derriere_solitaires.has(c):            # Évite de chevaucher un lampadaire ou un panneau devant.
					_poser(["simples", "champignons"][hasard.randi_range(0, 1)], c)
			elif r < 0.345:
				if not derriere_solitaires.has(c) and not pris.has(c + Vector2i(1, 0)) and not pris.has(c + Vector2i(2, 0)):   # Évite de chevaucher un lampadaire ou une zone réservée (3 cases).
					_poser("cailloux", c)
			elif r < 0.355:
				var petit: String = ["rocher", "souche_petite"][hasard.randi_range(0, 1)]
				if not derriere_solitaires.has(c):            # Évite de chevaucher un lampadaire ou un panneau devant.
					_poser(petit, c)
	# Les cases d'eau bloquent (sauf le tablier du pont).
	for c in cases_eau:
		if not cases_pont.has(c):
			occuper(c, self)


# ------------------------------------------------------------------ 4. LES SORTIES

func _sortie(nom: String, cases_sortie: Rect2i, cible: String, arrivee: Vector2i, regard: Vector2i, long := false, destination := "") -> void:
	var s := Sortie.new()
	s.name = nom
	s.cases = cases_sortie
	s.zone_cible = cible
	s.case_arrivee = arrivee
	s.regard_arrivee = regard
	s.trajet_long = long
	s.nom_destination = destination
	add_child(s)


func _sorties() -> void:
	# (Les zones voisines ne sont pas encore construites : zones PROVISOIRES, avec un chemin de retour.)
	_sortie("VersLisiere", Rect2i(27, 0, 6, 1), "res://jeu/cartes/valcreux/lisiere.tscn", Vector2i(30, 27), Vector2i.UP, false, "La Lisière")   # La vraie Lisière (plan validé).
	_sortie("VersHautegarde", Rect2i(83, 18, 1, 6), "res://jeu/essai/provisoire_route.tscn", Vector2i(1, 10), Vector2i.RIGHT, true, "La Vieille Route (vers Hautegarde)")   # Sortie est au nouveau bord (x = 83).
	_sortie("VersChamps", Rect2i(17, 63, 6, 1), "res://jeu/cartes/valcreux/champs.tscn", Vector2i(19, 2), Vector2i.DOWN, false, "Champs et moulin")   # Sortie sud au nouveau bord (y = 63).
	_sortie("VersForetCalme", Rect2i(0, 14, 1, 3), "res://jeu/cartes/valcreux/provisoire_foret.tscn", Vector2i(28, 10), Vector2i.LEFT, false, "Forêt calme")   # Sortie ouest à gauche de chez Aldren vers la forêt du début.


# Les panneaux de direction : ils montrent les 4 sorties, et un lieu de plus (la place, ou chez Aldren).
func _panneaux() -> void:
	var place := ["Place de Valcreux", PLACE]                 # La place (pour les panneaux des sorties).
	var aldren := ["Chez Maître Aldren", Vector2(6, 15)]      # La porte d'Aldren (pour le panneau de la place).
	PanneauDirection.poser(self, PANNEAUX[0], [aldren], 1)    # Sur la place : le grand panneau (sorties + chez Aldren).
	for c in PANNEAUX.slice(1):                               # Près de chaque sortie : les sorties + la place.
		PanneauDirection.poser(self, c, [place], 0)


# ------------------------------------------------------------------ 5. LES VILLAGEOIS (avec leur emploi du temps)

# Chaque habitant suit son horaire (voir horaires_valcreux.gd) : il va travailler, flâne sur la place,
# rentre chez lui le soir (il disparaît par sa porte) et dort la nuit (si on frappe : « Chut ! ... dort »).
# Ceux qui travaillent DANS un bâtiment (Odile, Brunn, Hugo...) y sont montrés par l'intérieur, aux mêmes heures.
const HABITANTS := [
	# [dessin, nom, horaire, répliques, répliques du soir (après 19 h ; vide = les mêmes)]
	["bram", "Bram", HorairesValcreux.BRAM,
		["Tiens, le petit d'Aldren !", "Il paraît que la Guilde de Hautegarde cherche des porteurs. Pas pour toi, hein ?"],
		["Ah, la journée est finie ! Une bonne soupe, et au lit.", "Rentre donc, petit. Aldren va s'inquiéter."]],
	["mira", "Mira", HorairesValcreux.MIRA,
		["Belle journée, pas vrai ?", "Les vieux disent que le ciel s'est fendu, il y a longtemps. Moi, je regarde plutôt le marché."],
		["Le marché est fermé, petit. Reviens demain matin !"]],
	["lena", "Léna", HorairesValcreux.LENA,
		["Tu n'as pas vu mon chapeau ? Le vent l'a encore emporté..."],
		["Toujours pas de chapeau... Maman va me gronder."]],
	["roland", "Roland", HorairesValcreux.ROLAND,
		["Hmpf. Un Sans-Talent qui traîne... Va donc aider à la forge."],
		["Il se fait tard, petit. File au lit."]],
	["sana", "Sana", HorairesValcreux.SANA,
		["Le chemin du nord mène au Bois des Murmures.", "Ma grand-mère dit qu'il ne faut jamais y entrer après la tombée de la nuit."],
		["Il fait presque nuit... Ma grand-mère dit que c'est l'heure où le Bois se réveille."]],
	["homme", "Joren l'apprenti", HorairesValcreux.JOREN,
		["Maître Brunn est à l'intérieur. Moi, je surveille le feu.", "Un jour, c'est moi qui forgerai les épées des Arpenteurs de la Guilde !"],
		["Ouf, la journée est finie. J'ai les bras en compote !"]],
	["lena", "Mère Odile", HorairesValcreux.ODILE,
		["Bonjour, mon petit ! J'installe les paniers : le pain sort tout juste du four.", "Entre donc dans la boutique, il y a des miches toutes chaudes."],
		[]],
	["gaspard", "Brunn le forgeron", HorairesValcreux.BRUNN,
		["Je vais manger un morceau à l'auberge. Le métal attendra."],
		["Une bonne journée de travail. Demain, on recommence."]],
	["homme", "Hugo l'aubergiste", HorairesValcreux.HUGO,
		["Bienvenue à la Lanterne Basse !"],
		[]],
	["sana", "Tessa", HorairesValcreux.TESSA,
		["Bonjour !"],
		[]],
	["roland", "Frère Anselme", HorairesValcreux.ANSELME,
		["Je viens prier pour ceux qui reposent ici. Que l'Aube les garde.", "Les plus vieilles tombes datent d'avant la Fêlure du ciel..."],
		[]],
	["aldric", "Maître Aldren", HorairesValcreux.ALDREN,
		["J'ai à faire chez le doyen aujourd'hui. Ne fais pas de bêtises, compris ?", "Et ne t'approche pas de la lisière !"],
		["Il est tard. À la maison, et vite."]],
]


# Le CARACTÈRE de quelques habitants : leurs émotes de la journée (voir pnj.gd et emotes.gd), avec parcimonie.
# Nom -> [émotes de caractère, secondes en moyenne entre deux émotes, souvenir qui les calme ("" = aucun)].
const CARACTERES := {
	"Mère Odile": [["♪"], 18.0, ""],              # Elle chante en installant ses paniers de pain (6 h - 7 h 30).
	"Léna": [["?", "💧"], 14.0, "chapeau"],       # Inquiète pour son chapeau... jusqu'à ce que le héros ait vu l'épouvantail.
	"Roland": [["💢", "..."], 26.0, ""],          # Le vieux grincheux, sur son banc.
}


func _villageois() -> void:
	for h in HABITANTS:
		var horaire: Array = h[2]                             # Son emploi du temps.
		var chez_lui := get_node_or_null(str(horaire[0][1])) as Maison   # Sa maison (le lieu de la 1re étape : là où il dort).
		var depart := chez_lui.case_porte() if chez_lui else Vector2i(PLACE)   # Il est posé devant sa porte (puis son horaire le place).
		var pnj := Pnj.new()                                  # Un nouveau villageois...
		pnj.name = h[1]                                       # ... son nom (pour le retrouver),
		pnj.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % h[0]   # ... son apparence,
		pnj.nom_affiche = h[1]                                # ... le nom affiché,
		pnj.horaire = horaire.duplicate(true)                 # ... sa copie de l'emploi du temps,
		pnj.repliques.assign(h[3])                            # ... ce qu'il dit le jour,
		pnj.repliques_soir.assign(h[4])                       # ... et le soir,
		pnj.position = Vector2(depart) * Personnage.TAILLE_CASE   # ... posé devant sa porte.
		if CARACTERES.has(h[1]):                              # ... et son caractère (ses émotes), s'il en a un.
			pnj.emotes_caractere.assign(CARACTERES[h[1]][0])
			pnj.intervalle_emotes = CARACTERES[h[1]][1]
			pnj.souvenir_qui_calme = CARACTERES[h[1]][2]
		add_child(pnj)                                        # Ajouté (il se place tout de suite selon l'heure).


# Le pont de bois sur la rangée "y" : il enjambe toute la largeur du ruisseau (voir monde/pont.gd).
# Règle (2026-12-05) : pont LARGE (2 rangées) sur une route large, pont normal (1 rangée) sur un chemin étroit.
# Les pieds du héros sont en bas de sa case : pour une route centrée sur 15,5, le tablier est sur les rangées 14 et 15.
func _pont(y: int, nb_rangees := 1) -> void:
	var xs := []
	for c in cases_eau:                                       # Les cases d'eau sous le pont (et juste autour).
		if c.y >= y - 1 and c.y <= y + nb_rangees:
			xs.append(c.x)
	if xs.is_empty():
		return
	var pont := Pont.poser(self, y, xs.min() - 1, xs.max() + 1, nb_rangees)   # Un peu de terre ferme de chaque côté.
	pont.position.y = -1                                      # Ticket #36 : dessine le pont 1 pixel plus haut.
	for c in pont.cases_tablier():
		cases_pont[c] = true                                  # Le tablier : on y marche.
		pris[c] = true


# ------------------------------------------------------------------ 6. LES ANIMAUX (voir monde/animal.gd)

# Les moutons de Bram (il les garde l'après-midi, voir horaires_valcreux.gd), un chat roux qui dort au soleil
# sur la pelouse près du ruisseau, et des moineaux dans le pré du nord (ils s'envolent quand on approche).
func _animaux() -> void:
	var pre := Rect2i(35, 51, 10, 4)                           # L'intérieur de l'enclos à moutons (x 35 à 44, y 51 à 54 : évite la clôture du haut).
	for c in [Vector2i(37, 54), Vector2i(40, 51), Vector2i(39, 54)]:   # Trois moutons sur des cases libres (loin de la botte de foin en 36, 51 et de l'abreuvoir en 42, 53).
		Animal.placer(self, "mouton", c, pre)
	Animal.placer(self, "chat", Vector2i(17, 19), Rect2i(16, 19, 3, 2))   # Le chat, sur l'herbe dégagée au soleil (à l'est du ruisseau, hors cases bloquées).
	for c in [Vector2i(37, 7), Vector2i(38, 7), Vector2i(39, 7)]:          # Trois moineaux dans le pré du nord (hors botte de foin, pommier et chêne).
		Animal.placer(self, "oiseau", c, Rect2i(37, 7, 3, 2))
