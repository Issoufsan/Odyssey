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
const PLACE := Vector2(26, 21)                                     # Le centre de la place (le puits).
# LES LAMPES (demande du 2026-12-06 : « emplacements pas cohérents, pas organisés »). La règle :
#   - le long de la GRAND-RUE (la route principale, vers Hautegarde), du côté nord, toutes les 9 cases ;
#   - sur la place, devant la chapelle et chez Aldren ; jamais au milieu de nulle part ;
#   - une torche seulement devant un bâtiment de travail (la forge). Vérifié par tests/test_lampes_panneaux.gd.
const LAMPES_ROUTE := [Vector2i(30, 19), Vector2i(39, 19), Vector2i(48, 19)]   # La grand-rue : x = 30, 39, 48 (écart 9).
const AUTRES_LAMPES := [Vector2i(19, 19), Vector2i(28, 27), Vector2i(42, 16), Vector2i(9, 16)]   # Place (ouest, sud), chapelle, chez Aldren.
# LES PANNEAUX DE DIRECTION : leur texte est calculé (voir panneau_direction.gd).
const PANNEAUX := [Vector2i(20, 20), Vector2i(33, 5), Vector2i(53, 19), Vector2i(21, 39)]   # Place, sortie nord, sortie est, sortie sud.

var hasard := RandomNumberGenerator.new()   # Le hasard (graine fixe).
var pris := {}                              # Les cases déjà utilisées (chemin, eau, maison, décor) : on n'y pose plus rien.
var cases_eau: Array[Vector2i] = []         # Les cases d'eau (bloquées, sauf sous le pont).
var cases_chemin := {}                      # Les cases de chemin (case -> masque des coins) (on n'y met pas de décor qui bloque).
var cases_pont := {}                        # Les cases d'eau où l'on marche (sur un pont).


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
	# Les chemins de terre (courbes douces).
	var terre := {}
	Terrain.tache(terre, PLACE, Vector2(5.5, 4), 1)                                             # La place.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(31.5, 17), Vector2(31, 8), Vector2(30, 0)), 2.4)   # Nord : lisière.
	Terrain.chemin(terre, [PLACE, Vector2(33, 21.5), Vector2(42, 21.5), Vector2(49, 21), Vector2(56, 20.5)], 2.6)  # Grand-rue, entre les maisons.
	Terrain.chemin(terre, [Vector2(56, 20.5), Vector2(70, 20.5), Vector2(84, 20.5)], 3.0)       # Prolongement large de la grand-rue vers l'est.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(25, 30), Vector2(20, 34), Vector2(19.5, 44)), 2.4)  # Sud : vers les champs (entre les maisons).
	Terrain.chemin(terre, Terrain.courbe(Vector2(19.5, 44), Vector2(19.5, 50), Vector2(20, 57), Vector2(19.5, 64), 16), 2.8)  # Prolongement large vers la sortie sud.
	Terrain.chemin(terre, Terrain.courbe(PLACE, Vector2(21, 18.5), Vector2(19, 15.5), Vector2(17, 15.5)), 2.0) # Ouest : chez Aldren...
	Terrain.chemin(terre, [Vector2(17, 15.5), Vector2(6, 15.5)], 2.0)                           # ... tout droit sur le pont (rangée 15).
	Terrain.chemin(terre, [Vector2(40.5, 21), Vector2(40.5, 15.5)], 1.6)                        # Ruelle de la chapelle.
	Terrain.chemin(terre, [Vector2(31, 29.5), Vector2(53, 29.5)], 1.6)                          # Ruelle derrière la grand-rue (rang sud).
	Terrain.chemin(terre, [Vector2(53, 29.5), Vector2(53, 21)], 1.6)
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
	_maison(19, 16, 5, 2, {"noeud": "Boulangerie", "mur": "jaune", "enseigne": "boulangerie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/boulangerie.tscn", "nom": "Boulangerie de Mère Odile"})
	_maison(25, 16, 4, 1, {"noeud": "MaisonBram"})                 # Chez Bram.
	# Rang NORD de la grand-rue : l'auberge, puis les maisons alignées.
	_maison(31, 19, 7, 3, {"noeud": "Auberge", "mur": "blanc", "toit": "chaume", "enseigne": "auberge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/auberge.tscn", "nom": "Auberge « La Lanterne Basse »", "pignon": true, "porte": "vitree"})
	_maison(38, 15, 5, 2, {"noeud": "Chapelle", "mur": "pierre", "toit": "chaume_brun", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/chapelle.tscn", "nom": "Chapelle de l'Aube", "pignon": true, "cheminee": false})   # chapelle
	_maison(44, 19, 4, 1, {"noeud": "MaisonMira"})                 # Chez Mira.
	_maison(49, 19, 4, 2, {"noeud": "MaisonLena"})                 # Chez Léna.
	# Rang SUD de la grand-rue (portes vers la ruelle de derrière).
	_maison(31, 28, 6, 2, {"noeud": "Forge", "mur": "pierre", "enseigne": "forge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/forge.tscn", "nom": "Forge de Brunn"})
	_maison(38, 28, 4, 1, {"noeud": "MaisonSana"})                 # Chez Sana.
	_maison(43, 28, 4, 2, {"noeud": "MaisonRoland"})               # Chez le vieux Roland.
	_maison(48, 28, 4, 1, {"noeud": "MaisonJoren"})                # Chez les parents de Joren.
	# Au sud-ouest de la place : l'échoppe de Tessa, puis la maison du doyen.
	_maison(19, 28, 5, 2, {"noeud": "Echoppe", "mur": "blanc", "enseigne": "poterie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/echoppe.tscn", "nom": "Échoppe de Tessa"})
	_maison(25, 36, 5, 2, {"noeud": "MaisonDoyen", "mur": "blanc", "toit": "chaume_brun", "pignon": true})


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
	for c in [Vector2i(27, 25), Vector2i(27, 26), Vector2i(27, 27)]:   # Caisses du marché, LE LONG de la route du sud (avant, elles la barraient : rapport du 12/12).
		_poser("caisse_legumes", c, -1, true)
	_poser("banc", p + Vector2i(-3, -3), 0, true)
	_poser("banc", p + Vector2i(4, 1), 0, true)
	_poser("statue", p + Vector2i(-5, -2), 0, true)
	# LAMPADAIRES (règle du 2026-12-06, voir LAMPES_ROUTE et AUTRES_LAMPES) : allumés la nuit.
	for c in LAMPES_ROUTE + AUTRES_LAMPES:
		_poser("lampadaire", c, 0, true)
	_poser("torche", Vector2i(35, 28), 0, true)               # La seule torche : devant la forge (un bâtiment de travail).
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
	for c in [Vector2i(18, 16), Vector2i(18, 15), Vector2i(24, 17)]:
		_poser("sacs", c)
	_poser("tonneaux", Vector2i(29, 16))
	# Auberge : tonneaux, caisses, bancs, brasero devant la porte.
	for c in [Vector2i(38, 18), Vector2i(37, 19), Vector2i(38, 19)]:     # (contre le mur ; la case 39 est au lampadaire de la grand-rue)
		_poser(["tonneau", "tonneau", "caisse"][hasard.randi_range(0, 2)], c, -1, true)   # (une case chacun : rien sur le lampadaire)
	_poser("brasero", Vector2i(37, 20), 0, true)
	# Chapelle : cimetière fermé par un muret, tombes, torches.
	Decor.poser_ligne(self, "muret", Vector2i(44, 4), Vector2i(52, 4))
	for i in 7:
		var c := Vector2i(45 + i, 6 + (i % 2) * 3)
		_poser(["stele", "croix_tombe", "stele_ancienne", "croix"][i % 4], c, -1)
	# (La chapelle n'a plus de torches : c'est un lampadaire, devant elle, qui l'éclaire. Voir AUTRES_LAMPES.)
	for x in range(44, 53):
		for y in range(4, 12):
			pris[Vector2i(x, y)] = true
	# Forge : enclume, forge allumée, bois, abreuvoir, tonneau d'eau.
	_poser("forge", Vector2i(29, 30), 0, true)
	_poser("enclume_forge", Vector2i(34, 30), 0, true)
	_poser("tas_de_bois", Vector2i(36, 31), 0)                # Tas de bois derrière la forge (ombre posée au sol).
	_poser("abreuvoir", Vector2i(30, 32), 0)
	_poser("seau", Vector2i(32, 31), 0)
	# Arrière des maisons du rang sud : petits jardins, linge, poules (plus tard).
	_poser("corde_a_linge", Vector2i(39, 31), 0)
	_poser("caisse", Vector2i(42, 31), 0)                      # Une caisse dans l'herbe, au bord de la ruelle (pas dessus : on passe).
	_poser("caisse_legumes", Vector2i(43, 31), 1)              # Une caisse de légumes à côté (dessin fixe : le hasard du reste du village ne change pas).
	_poser("bois_de_chauffage", Vector2i(47, 30))
	for x in range(44, 48):
		_poser("culture", Vector2i(x, 32), x % 6)
	# Échoppe de Tessa : jardinières, caisses, poteries.
	_poser("bac_a_fleurs", Vector2i(18, 28))
	_poser("caisses_cerclees", Vector2i(24, 28))
	_poser("coffre", Vector2i(18, 27))
	# Enclos à moutons (les moutons viendront avec les animaux).
	Decor.poser_enclos(self, Rect2i(38, 34, 9, 6), 3)
	_poser("botte_de_foin", Vector2i(40, 36), 0, true)
	_poser("abreuvoir", Vector2i(44, 37), 0, true)
	for x in range(38, 47):
		for y in range(34, 40):
			pris[Vector2i(x, y)] = true
	# Champs de blé/maïs au sud-est.
	for x in range(48, 54):
		for y in range(33, 37):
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
	_poser_si_possible("tonneau", [Vector2i(20, 22), Vector2i(20, 23)])     # (seulement si la case n'est pas en plein chemin)
	# Le pré du nord : on rentre le foin (une charrette chargée, des bottes).
	_poser_si_possible("charrette_foin", [Vector2i(37, 6), Vector2i(36, 6)])   # La charrette chargée...
	_poser_si_possible("botte_longue", [Vector2i(37, 8), Vector2i(38, 8)])     # ... et une botte tombée.
	# Grand-rue : des pots de fleurs devant les maisons de Mira et de Léna, et chez le doyen.
	for c in [Vector2i(47, 19), Vector2i(52, 19), Vector2i(25, 36), Vector2i(29, 36)]:   # (jamais devant une porte)
		_poser_si_possible("jardiniere", [c], (c.x + c.y) % 3)   # Une jardinière (roses, orange ou bleue).
	# Derrière la forge et les maisons du rang sud : bois, billot, tonneau, brouette.
	_poser_si_possible("bois_empile", [Vector2i(29, 33), Vector2i(28, 33), Vector2i(27, 34), Vector2i(31, 33)])   # Le bois de la forge.
	_poser_si_possible("billot", [Vector2i(37, 32), Vector2i(38, 32)])       # Le billot, près des rondins.
	_poser_si_possible("tonneau", [Vector2i(51, 28), Vector2i(50, 28)])      # Un tonneau chez les parents de Joren.
	_poser_si_possible("charrette", [Vector2i(44, 30), Vector2i(44, 31)])     # Une vieille charrette garée dans la ruelle.
	_poser_si_possible("brouette", [Vector2i(49, 31), Vector2i(50, 31)])     # Une brouette dans leur jardin.
	# À côté de l'enclos à moutons : les bottes de foin pour l'hiver.
	_poser_si_possible("bottes_empilees", [Vector2i(36, 34), Vector2i(36, 33)])   # Les bottes empilées.


# Forêt dense sur les bords (sauf aux sorties). On ne peut pas y entrer : les cases sont bloquées.
func _foret() -> void:
	var sorties := [Rect2i(27, 0, 6, 6), Rect2i(78, 18, 6, 6), Rect2i(17, 58, 6, 6)]   # Trouées dans la forêt pour les 3 sorties (84 × 64).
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
	for c in [Vector2i(12, 24), Vector2i(16, 25), Vector2i(23, 12), Vector2i(35, 12), Vector2i(47, 13), Vector2i(10, 20), Vector2i(34, 37), Vector2i(27, 31), Vector2i(14, 33), Vector2i(52, 26)]:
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
	for x in range(36, 38):                                   # La place de Bram (il garde ses moutons en 37, 36) et son accès : ni caillou ni souche.
		for y in range(35, 43):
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
			if r < 0.06:
				_poser(fleurs[hasard.randi_range(0, fleurs.size() - 1)], c)
			elif r < 0.085:
				_poser_touffe_herbe_haute(c)                  # Pose une touffe dense de hautes herbes sur plusieurs cases voisines.
			elif r < 0.095:
				if not derriere_solitaires.has(c):            # Évite de chevaucher un lampadaire ou un panneau devant.
					_poser("cailloux", c)
			elif r < 0.1:
				var petit: String = ["rocher", "champignons", "souche_petite"][hasard.randi_range(0, 2)]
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


# Les panneaux de direction : ils montrent les 3 sorties, et un lieu de plus (la place, ou chez Aldren).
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
	for c in pont.cases_tablier():
		cases_pont[c] = true                                  # Le tablier : on y marche.
		pris[c] = true


# ------------------------------------------------------------------ 6. LES ANIMAUX (voir monde/animal.gd)

# Les moutons de Bram (il les garde l'après-midi, voir horaires_valcreux.gd), un chat roux qui dort au soleil
# sur la pelouse près du ruisseau, et des moineaux dans le pré du nord (ils s'envolent quand on approche).
func _animaux() -> void:
	var pre := Rect2i(39, 36, 7, 3)                           # L'intérieur de l'enclos à moutons (x 39 à 45, y 36 à 38 : évite la clôture du haut).
	for c in [Vector2i(39, 37), Vector2i(43, 36), Vector2i(43, 38)]:   # Trois moutons (le passage du portail, en 42, et l'abreuvoir en 44-45, 37 restent libres).
		Animal.placer(self, "mouton", c, pre)
	Animal.placer(self, "chat", Vector2i(16, 19), Rect2i(15, 19, 3, 2))   # Le chat, sur l'herbe dégagée au soleil (hors cailloux et pommier).
	for c in [Vector2i(34, 7), Vector2i(35, 8), Vector2i(36, 7)]:          # Trois moineaux dans le pré du nord (hors botte de foin et pommier).
		Animal.placer(self, "oiseau", c, Rect2i(34, 7, 3, 2))
