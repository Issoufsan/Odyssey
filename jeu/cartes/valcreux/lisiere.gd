# lisiere.gd : La Lisière, au NORD de Valcreux (d'après le plan validé : docs/plans/lisiere_plan.png + docs/plans/PLANS.md).
# C'est la frontière entre le village et le Bois des Murmures : plus on monte vers le nord,
# plus les arbres sont serrés et sombres. La carte est construite par le code, comme Valcreux :
#   1. le sol (herbe, herbe haute, chemins de terre, ruisseau qui continue celui de Valcreux, gué) ;
#   2. les bâtiments (cabane d'Ysolde où l'on entre, cabane d'Osric et guérite fermées) ;
#   3. les lieux : Vieux Chêne, barrière de Willem, borne aux 7 glyphes, jardin de simples, coupe de bois...
#   4. la forêt tout autour (dense et sombre au nord) et la clairière cachée (on y va seulement par le gué) ;
#   5. les sorties et les habitants (Willem, Osric), avec 2 petits détails vivants.
# Toutes les positions sont en CASES (1 case = 32 px). Le hasard a une graine fixe : la carte est toujours la même.

extends Zone  # Une carte du monde (zone.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const LARGEUR := 40                                                # Taille de la carte, en cases.
const HAUTEUR := 30                                                # (40 x 30, comme sur le plan)
const PLACE := Vector2(27, 15.5)                                   # Le carrefour, sous le Vieux Chêne.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"        # Le village, au sud.
const CABANE := "res://jeu/cartes/valcreux/interieurs/cabane_ysolde.tscn"  # L'intérieur de la cabane d'Ysolde.
const RANGEE_GUE := 5                                              # La rangée du gué de pierres plates (secret 13).
const RANGEE_PONT := 19                                            # La 1re rangée du tablier de la passerelle (rangées 19 et 20).
const RANGEE_BARRIERE := 4                                         # La rangée de la barrière de Willem.
const ARRIVEE := Vector2i(30, 27)                                  # Où l'on arrive depuis Valcreux (en bas, sur le chemin).
const PNJ := "res://assets/graphismes/lpc/personnages/pnj/%s/standard"   # Le dossier des dessins des PNJ.
const PANNEAU := Vector2i(31, 14)                                  # Le panneau du carrefour.
# La Lisière est une FORÊT : très peu de lumières, seulement aux maisons (règle du 2026-12-06) :
# une torche à la guérite de Willem, une devant la cabane d'Ysolde, et le feu de camp de la coupe d'Osric.
const COUPE_DE_BOIS := Vector2i(33, 21)                            # Là où Osric fend son bois (la coupe, sous sa cabane).
# L'EMPLOI DU TEMPS d'Osric le bûcheron (voir horaire.gd) : à la coupe le jour, chez lui le soir et la nuit.
# (Willem, lui, n'a pas d'horaire : il garde la barrière jour et nuit.)
const HORAIRE_OSRIC := [
	[0.0, "CabaneOsric", "dormir"],      # La nuit : il dort dans sa cabane.
	[7.0, COUPE_DE_BOIS, "aller"],       # 7 h : il fend du bois mort.
	[12.0, "CabaneOsric", "entrer"],     # Midi : il mange chez lui.
	[13.0, COUPE_DE_BOIS, "aller"],      # 13 h : retour à la coupe.
	[19.0, "CabaneOsric", "entrer"],     # 19 h : il rentre (« Ne traîne pas près du Bois quand il fait noir »).
	[21.0, "CabaneOsric", "dormir"],     # 21 h : au lit.
]

# Les « souvenirs » des petits détails vivants (ce que le héros a vu) : partagés avec la cabane d'Ysolde.
# (Plus tard : rangés dans la sauvegarde.) Exemple : souvenirs["hache"] = vrai quand on a vu la hache d'Osric.
static var souvenirs := {}

var hasard := RandomNumberGenerator.new()   # Le hasard (graine fixe).
var pris := {}                              # Les cases déjà utilisées (chemin, eau, maison, décor) : on n'y pose plus rien.
var cases_eau: Array[Vector2i] = []         # Les cases d'eau (bloquées, sauf sous la passerelle et au gué).
var cases_chemin := {}                      # Les cases de chemin (case -> masque des coins).
var cases_pont := {}                        # Les cases d'eau où l'on marche sur la passerelle.
var cases_gue: Array[Vector2i] = []         # Les cases d'eau où l'on marche sur les pierres du gué.
var willem: Pnj                             # Le garde Willem (pour les tests).
var osric: Pnj                              # Osric le bûcheron (pour les tests).

# Les coins protégés : la forêt n'y pousse pas (la clairière cachée, la rive est près du gué, la route au nord de la barrière).
const CLAIRIERE := Rect2i(1, 1, 5, 6)       # La clairière cachée : x 1 à 5, y 1 à 6.
const RIVE_EST := Rect2i(10, 4, 6, 9)       # Le passage qui mène au gué, sur la rive est.
const ROUTE_NORD := Rect2i(28, 0, 5, 5)     # La route du Bois, derrière la barrière (on la voit, on n'y va pas).


func _init() -> void:  # Avant _ready : les calques que zone.gd attend.
	nom_de_la_zone = "La Lisière"                             # Le nom affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                          # Les deux calques de base...
		var couche := TileMapLayer.new()                      # ... un nouveau calque,
		couche.name = nom                                     # ... avec son nom,
		couche.tile_set = TUILES                              # ... et les tuiles LPC.
		add_child(couche)                                     # Ajouté.


func _ready() -> void:  # La carte se construit, dans l'ordre.
	# Ombres qui suivent l'heure : validées au bac à sable (tests + images), donc activées ici.
	ombres = true
	meteo = "lisiere"                                         # Météo + saison (voir meteo.gd) : plus de brouillard ici.
	hasard.seed = 1407                                        # Graine fixe : toujours la même carte.
	_sol()                                                    # 1. Le sol.
	super()                                                   # zone.gd : calques, tri devant/derrière...
	_batiments()                                              # 2. Les bâtiments.
	_lieux()                                                  # 3. Les lieux importants.
	_clairiere()                                              #    La clairière cachée (secret).
	_foret()                                                  # 4. La forêt.
	_degager_gue_et_clairiere()                               # 4 bis. Dégage la sortie du gué et le sud immédiat de la clairière (sans toucher au hasard).
	_vie_de_lisiere()                                         #    Plus de vie : billot, bois, pots d'herbes...
	_herbe_et_fleurs()                                        #    Les petits détails partout.
	_ombre_du_bois()                                          #    L'ombre du Bois, au nord.
	_sorties()                                                # 5. Les sorties...
	_panneau()                                                #    ... le panneau (texte calculé d'après les sorties)...
	_habitants()                                              #    ... et les habitants.
	ObjetAuSol.poser_objet(self, "champignon", Vector2i(24, 8), "cepes", 2)   # À ramasser : deux cèpes près de la vieille borne...
	ObjetAuSol.poser_objet(self, "trefle", Vector2i(18, 19), "trefle")       # ... et un trèfle à quatre feuilles dans l'herbe.
	_animaux()                                                # Les lapins (en dernier : sur des cases libres).
	bloquer_pointes_d_eau(cases_pont.keys() + cases_chemin.keys() + cases_gue)   # Plus personne ne marche sur une pointe d'eau (#37), sauf aux passages.
	add_child(Flaques.new())                                  # Les flaques d'eau sur les chemins et l'herbe rase (pluie puis séchage).


# ------------------------------------------------------------------ 1. LE SOL

# Un calque de tuiles en plus (herbe haute, terre, eau), à la hauteur d'affichage donnée.
func _couche(nom: String, z: int) -> TileMapLayer:
	var couche := TileMapLayer.new()                          # Un nouveau calque...
	couche.name = nom                                         # ... avec son nom,
	couche.tile_set = TUILES                                  # ... les tuiles LPC,
	couche.z_index = z                                        # ... sous les personnages.
	add_child(couche)                                         # Ajouté.
	return couche                                             # Renvoyé.


func _sol() -> void:  # L'herbe, l'herbe haute, les chemins, le ruisseau et le gué.
	var sol: TileMapLayer = $Sol                              # Le calque du sol.
	for x in LARGEUR:                                         # Chaque colonne...
		for y in HAUTEUR:                                     # ... chaque rangée :
			var t := Vector2i(22, 3)                          # de l'herbe,
			if hasard.randf() < 0.10 + 0.012 * (HAUTEUR - y): #   avec plus de touffes vers le nord (le Bois),
				t = Vector2i(21 + hasard.randi_range(0, 2), 5)  # (une touffe au hasard)
			sol.set_cell(Vector2i(x, y), 0, t)                # posée.
	# Herbe haute (plus foncée) : les hautes herbes (16), le pied du Bois au nord, des coins tranquilles.
	var herbe := {}                                           # Les coins d'herbe haute.
	for t in [[Vector2(18, 8), Vector2(4.5, 2.2)], [Vector2(6, 25.5), Vector2(3, 2)], [Vector2(35, 25), Vector2(3, 2)], [Vector2(22, 5), Vector2(6, 1.5)], [Vector2(36, 7), Vector2(2.5, 2)]]:
		Terrain.tache(herbe, t[0], t[1], hasard.randi_range(0, 9))   # Une tache ronde un peu irrégulière.
	Terrain.peindre(_couche("HerbeHaute", -10), herbe, Terrain.HERBE_HAUTE)   # Peinte avec des bords naturels.
	# Les chemins de terre : le carrefour et ses 4 branches (le chemin « en 3 » + le retour vers Valcreux).
	var terre := {}                                           # Les coins de terre.
	Terrain.tache(terre, PLACE, Vector2(3, 2.4), 2)                                                          # Le carrefour.
	Terrain.chemin(terre, Terrain.courbe(Vector2(28, 16), Vector2(28.5, 21), Vector2(30, 25), Vector2(30, 31)), 2.4)   # Sud : vers Valcreux (arrive en x = 30, comme là-bas).
	Terrain.chemin(terre, Terrain.courbe(Vector2(27.5, 14), Vector2(28.5, 9), Vector2(30.5, 5), Vector2(30.5, -1)), 2.4)  # Nord : la route du Bois.
	Terrain.chemin(terre, Terrain.courbe(Vector2(25, 16.5), Vector2(22, 18.5), Vector2(19, 20.5), Vector2(17, 20.5)), 2.0)  # Ouest : vers la passerelle...
	Terrain.chemin(terre, [Vector2(17, 20.5), Vector2(3.5, 20.5)], 2.0)                                     # ... tout droit sur le tablier (rangées 19 et 20).
	Terrain.chemin(terre, Terrain.courbe(Vector2(29, 21.5), Vector2(31, 19.5), Vector2(33, 19), Vector2(36.5, 18.8)), 2.0)  # Est : la coupe d'Osric.
	# Le ruisseau : il vient du Bois (en haut à gauche), coule tout droit sous la passerelle, et sort en bas
	# aux MÊMES colonnes que là où il entre dans Valcreux (centre x = 14).
	var lit: Array = Terrain.courbe(Vector2(6.5, -1), Vector2(6.5, 6), Vector2(12.5, 8), Vector2(12.5, 15))   # Du Bois jusqu'à la passerelle...
	lit.append_array([Vector2(12.5, 15), Vector2(12.5, 25)])                                                  # ... bien droit autour d'elle (pont centré)...
	lit.append_array(Terrain.courbe(Vector2(12.5, 25), Vector2(12.5, 27), Vector2(14, 28), Vector2(14, 31)))  # ... puis vers Valcreux.
	var eau := {}                                             # Les coins d'eau.
	Terrain.chemin(eau, lit, 3.2)                             # Aussi large que dans Valcreux.
	for p in eau.keys():                                      # Le chemin s'arrête au bord de l'eau (la passerelle couvre la jonction).
		terre.erase(p)
	var masques_terre := Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE)   # La terre, peinte.
	for c in masques_terre:                                   # Chaque case de terre...
		cases_chemin[c] = masques_terre[c]                    # ... notée (15 = entièrement en terre),
		pris[c] = true                                        # ... et rien n'y sera posé.
	var calque_eau: TileMapLayer = _couche("Eau", -10)        # Le calque de l'eau.
	var masques_eau: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # L'eau, peinte.
	Terrain.animer_eau(calque_eau)                            # Le courant et les reflets de l'eau (sans animer les pierres du gué).
	cases_eau = Terrain.cases_couvertes(masques_eau, 2)       # Les cases d'eau (au moins 2 coins dans l'eau).
	for c in masques_eau:                                     # Rien ne sera posé dans l'eau.
		pris[c] = true
	# SECRET 13 : le gué. Sur la rangée 5, des pierres plates traversent le ruisseau : on y marche.
	for c in cases_eau:                                       # Chaque case d'eau...
		if c.y == RANGEE_GUE and c.x < 12:                    # ... de la rangée du gué :
			cases_gue.append(c)                               #   on pourra y marcher,
			if masques_eau[c] == 15:                          #   et au milieu de l'eau (pas sur les berges),
				calque_eau.set_cell(c, 0, Terrain.EAU + Vector2i(1, 5))   # une grosse pierre plate dépasse de l'eau.
		elif masques_eau[c] == 15:                            # Ailleurs : de l'eau claire, SANS pierre
			calque_eau.set_cell(c, 0, Terrain.EAU + Vector2i(1, 3))       # (sinon on croirait voir un autre gué).


# ------------------------------------------------------------------ 2. LES BÂTIMENTS

# Pose une maison. (x, bas) = coin bas-gauche du mur ; la porte donne sur la case (x + porte, bas).
func _maison(x: int, bas: int, largeur: int, porte: int, reglages := {}) -> Maison:
	var m := Maison.new()                                     # Une nouvelle maison...
	m.largeur = largeur                                       # ... sa largeur,
	m.porte_colonne = porte                                   # ... la colonne de sa porte,
	m.fenetres = reglages.get("fenetres", [] as Array[int])   # ... ses fenêtres,
	m.style_mur = reglages.get("mur", "pierre")               # ... son mur,
	m.style_toit = reglages.get("toit", "chaume_brun")        # ... son toit,
	m.style_porte = reglages.get("porte", "planches")         # ... sa porte,
	m.a_pignon = reglages.get("pignon", false)                # ... un pignon ou non,
	m.a_cheminee = reglages.get("cheminee", true)             # ... une cheminée ou non,
	m.a_enseigne = reglages.has("enseigne")                   # ... une enseigne ou non,
	m.enseigne = reglages.get("enseigne", "vide")             # ... laquelle,
	m.porte_ouvrable = reglages.get("entrer", false)          # ... si on peut entrer,
	m.interieur = reglages.get("interieur", "")               # ... l'intérieur,
	m.nom_lieu = reglages.get("nom", "")                      # ... le nom affiché devant la porte,
	m.texte_porte_fermee = reglages.get("ferme", m.texte_porte_fermee)   # ... le message quand on frappe.
	if reglages.has("noeud"):                                 # ... son nom dans la carte (les horaires l'utilisent),
		m.name = reglages["noeud"]
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE     # Posée.
	add_child(m)                                              # Ajoutée à la carte.
	for dx in range(-1, largeur + 1):                         # Le mur, le toit au-dessus et un tour autour :
		for dy in range(-6, 1):                               #   plus de décor ici.
			pris[Vector2i(x + dx, bas + dy)] = true
	return m                                                  # Renvoyée.


func _batiments() -> void:  # Les 3 bâtiments du plan.
	var fenetres_ysolde: Array[int] = [0, 4]                  # Deux fenêtres, de chaque côté de la porte.
	var fenetres_osric: Array[int] = [3]                      # Une fenêtre.
	# 7. La cabane de la mère Ysolde, l'herboriste : on ENTRE (enseigne de potions).
	_maison(4, 18, 5, 2, {"mur": "blanc", "toit": "chaume", "fenetres": fenetres_ysolde, "enseigne": "potions", "entrer": true, "interieur": CABANE, "nom": "Cabane de la mère Ysolde", "pignon": true})
	# 10. La cabane d'Osric le bûcheron : fermée (il est à la coupe, juste à côté).
	_maison(33, 18, 4, 1, {"noeud": "CabaneOsric", "mur": "pierre", "fenetres": fenetres_osric, "ferme": "Tu frappes... Personne. Osric doit être à la coupe de bois, juste à côté."})
	# 4. La guérite du garde : fermée, collée à la barrière.
	_maison(33, 6, 3, 1, {"mur": "pierre", "cheminee": false, "ferme": "La guérite de Willem. C'est fermé : il ne quitte jamais sa barrière."})


# ------------------------------------------------------------------ 3. LES LIEUX

# Pose un décor si sa case est libre (sinon on ne fait rien). Renvoie le décor ou null.
func _poser(nom: String, c: Vector2i, variante := -1, force := false) -> Decor:
	if not force and (pris.has(c) or not bords_en_cases().has_point(c)):   # Case déjà utilisée (ou hors carte) :
		return null                                                         #   rien.
	if variante < 0:                                          # Variante au hasard.
		variante = hasard.randi_range(0, CatalogueDecors.nombre_variantes(nom) - 1)
	var d := Decor.poser(self, nom, c, variante)              # Posé (refusé si un autre objet est déjà là).
	if d == null:                                             # Place déjà prise par un autre objet :
		return null                                           #   rien.
	for cc in d.cases_couvertes():                            # Ses cases sont prises.
		pris[cc] = true
	return d                                                  # Renvoyé.


# Pose un décor qui a un texte à lire (panneau, borne, oratoire...).
func _poser_texte(nom: String, c: Vector2i, texte: String, variante := 0) -> Decor:
	var d := _poser(nom, c, variante, true)                   # Posé (même sur une case marquée prise).
	if d:                                                     # S'il a pu être posé :
		d.texte_perso = texte                                 #   son texte.
	return d                                                  # Renvoyé.


# Pose un décor « souvenir » : quand le héros le regarde, on s'en souvient (petits détails vivants).
func _poser_souvenir(nom: String, c: Vector2i, cle: String, texte: String, variante := 0) -> Decor:
	var d := DecorSouvenir.new()                              # Un décor qui se souvient...
	d.type = nom                                              # ... de ce type,
	d.variante = variante                                     # ... avec ce dessin,
	d.position = Vector2(c.x * Decor.CASE, (c.y + 1) * Decor.CASE)   # ... posé au coin bas-gauche de la case,
	d.cle = cle                                               # ... ce dont on se souviendra,
	d.memoire = souvenirs                                     # ... et où l'on s'en souvient.
	d.texte_perso = texte                                     # Ce qu'on lit.
	for cc in d.cases_bloquees():                             # Jamais un objet dans un autre :
		var deja = occupants.get(cc)
		if deja is Decor or deja is Maison or deja is Pont:
			d.free()                                          #   place prise, on n'en veut pas.
			return null
	add_child(d)                                              # Dans la carte.
	for cc in d.cases_couvertes():                            # Ses cases sont prises.
		pris[cc] = true
	return d                                                  # Renvoyé.


func _lieux() -> void:  # Les points d'intérêt du plan (numéros entre parenthèses).
	# (1) LE VIEUX CHÊNE : un arbre géant au carrefour (le dessin du chêne, agrandi 2 fois), repère visible de loin.
	var chene := _poser_texte("vieux_chene", Vector2i(23, 15), "Le Vieux Chêne. On dit qu'il était déjà vieux quand Valcreux n'était qu'une ferme. Son écorce est tiède sous ta main, comme si quelque chose respirait dessous.")
	chene.scale = Vector2(2, 2)                               # Agrandi 2 fois (le tronc reste sur sa case grâce au « decalage »).
	for x in range(19, 28):                                   # Sous son immense feuillage : pas de fleurs ni d'autre arbre.
		for y in range(8, 16):
			pris[Vector2i(x, y)] = true
	# Petit détail vivant n° 1 : la hache perdue d'Osric, plantée dans une souche près du Vieux Chêne.
	_poser_souvenir("souche", Vector2i(19, 15), "hache", "Une vieille hache est plantée dans cette souche. Le manche est gravé d'un « O ». C'est sûrement celle d'Osric le bûcheron.")
	# (2) Le panneau du carrefour : posé après les sorties (son texte est calculé). Sa place est gardée.
	pris[PANNEAU] = true
	# (3) LA BARRIÈRE de Willem : elle ferme toute la route du Bois (de la forêt jusqu'au mur de la guérite).
	for morceau in Decor.poser_ligne(self, "cloture", Vector2i(28, RANGEE_BARRIERE), Vector2i(32, RANGEE_BARRIERE)):
		if morceau:                                           # Chaque morceau de la barrière...
			morceau.texte_perso = "Une barrière de rondins ferme la route. Derrière, d'énormes racines soulèvent la terre du chemin... comme si le Bois s'étirait vers le village."
			for c in morceau.cases_couvertes():
				pris[c] = true
	_poser("torche", Vector2i(32, 8), 0, true)                # Une torche près de Willem (allumée la nuit).
	_poser("tonneau", Vector2i(33, 7), 0, true)               # Sa réserve d'eau.
	# (5) La borne ancienne aux 7 glyphes (indice de la Crypte et du nom de Sept).
	_poser_texte("menhir", Vector2i(27, 7), "Une vieille borne de pierre, mangée par la mousse. Sept signes y sont gravés, en cercle. Personne au village ne sait les lire.")
	_poser("champignons", Vector2i(26, 7), 1, true)           # Une amanite au pied de la borne.
	# (6) Les grosses racines sur la route, derrière la barrière (le Bois commence) : souches et racines tordues.
	for r in [[Vector2i(29, 1), "souche"], [Vector2i(31, 2), "souche"], [Vector2i(30, 3), "souche_petite"], [Vector2i(32, 0), "souche_petite"], [Vector2i(28, 3), "rocher"]]:
		_poser(r[1], r[0], 0, true)                           # Posées même sur le chemin (elles le soulèvent).
	# (8) Le jardin de simples d'Ysolde, clôturé, et son « chaudron » (une marmite sur un petit feu).
	Decor.poser_enclos(self, Rect2i(2, 22, 6, 4), 2)          # La clôture, avec un portail en bas.
	for x in range(3, 7):                                     # Les herbes médicinales et la lavande.
		_poser("simples", Vector2i(x, 23), x % 3, true)
		_poser("fleurs_violettes" if x % 2 == 0 else "simples", Vector2i(x, 24), (x + 1) % 3, true)
	for x in range(2, 8):                                     # Plus rien d'autre dans le jardin.
		for y in range(22, 26):
			pris[Vector2i(x, y)] = true
	var feu := _poser_texte("brasero", Vector2i(9, 24), "Une vieille marmite chauffe sur un petit feu. Ça sent la menthe, la sauge... et quelque chose de plus amer.")
	var marmite := Decor.poser(self, "marmite", Vector2i(9, 24), 0, true)   # La marmite, posée exprès SUR le feu...
	for morceau in marmite.get_children():                    # ... et levée sur la grille.
		if morceau is Node2D:
			morceau.position += Vector2(0, -12)
	feu.z_index = 0                                           # (le feu reste trié avec les personnages)
	_poser("seau", Vector2i(8, 24), 0, true)                  # Un seau d'eau du ruisseau.
	_poser("torche", Vector2i(8, 18), 0, true)                # Une torche devant la cabane, près de la porte (allumée la nuit).
	_poser("tonneau", Vector2i(3, 19), 0, true)               # Un tonneau d'eau de pluie, contre la cabane.
	# (11) La coupe de bois d'Osric : souches, rondins, billot, bois coupé.
	for c in [Vector2i(31, 23), Vector2i(35, 22), Vector2i(37, 21), Vector2i(36, 25), Vector2i(38, 23)]:
		_poser("souche", c, 0)                                # Les souches des arbres coupés (33, 25 retirée : gênait la brouette).
	_poser("tas_de_bois", Vector2i(35, 20), 0)                # Le bois coupé (ombre posée au sol)...
	_poser("rondins", Vector2i(32, 21), 0)
	_poser("chevalet", Vector2i(34, 23), 0)                   # ... le chevalet pour scier,
	_poser("tas_de_bois", Vector2i(37, 17), 0, true)          # ... le bois fendu, rangé contre la cabane,
	_poser("bois_de_chauffage", Vector2i(32, 17), 0, true)
	_poser("brasero", Vector2i(36, 23), 0)                    # ... et son feu de camp.
	# (12) SECRET : l'arbre creux, au bord de la forêt est.
	_poser_texte("chene", Vector2i(38, 10), "Un vieux chêne creux. Dans le trou du tronc, un parchemin roulé : un bout de vieille carte. On y voit le Bois des Murmures... et, à l'encre rouge, une crypte entourée de sept signes. Tu remets la carte à sa place : tu n'as pas de sac.")
	_poser("champignons", Vector2i(37, 11), 0, true)          # Des champignons au pied (un indice).
	# (15) Les buissons à baies.
	for c in [Vector2i(18, 22), Vector2i(20, 22), Vector2i(19, 24), Vector2i(21, 24)]:
		_poser("buisson_baies", c, 0, true)
	# (16) Les hautes herbes (plus tard : des rencontres), posées deux fois plus serrées dans cette zone.
	for x in range(14, 23):
		for y in range(6, 11):
			if Vector2(x, y).distance_to(Vector2(18, 8)) < 4.2 and not pris.has(Vector2i(x, y)) and hasard.randf() < 0.7:
				_poser_paire_herbe_haute(Vector2i(x, y))      # Pose un duo serré de touffes sur cette case libre.
	# La passerelle de bois (9) : LARGE (2 rangées, 19 et 20), car le chemin fait 2 cases, centrée sur le ruisseau.
	_pont(RANGEE_PONT, 2)


# ------------------------------------------------------------------ 3 bis. UNE LISIÈRE PLUS VIVANTE (ajouté le 2026-12-06)
# La coupe d'Osric (billot, bois de l'hiver, brouette), des pots d'herbes chez Ysolde, une caisse chez Willem,
# et des lapins dans les prés du sud. RÈGLE : jamais sur un chemin ni devant une porte (tests/test_trajets_pnj.gd).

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


func _vie_de_lisiere() -> void:  # La coupe d'Osric, les pots d'Ysolde, la caisse de Willem.
	# La coupe d'Osric : le billot où il fend son bois, le bois rangé pour l'hiver, sa brouette.
	var billot := _poser_si_possible("billot", [Vector2i(34, 21), Vector2i(34, 22)])
	if billot:                                                # (posé : sa phrase à lui)
		billot.texte_perso = "Le billot d'Osric. La hache n'est pas la sienne : il en a emprunté une en attendant de retrouver la vieille."
	_poser_si_possible("bois_empile", [Vector2i(32, 24), Vector2i(37, 24)])   # Le bois de l'hiver.
	_poser_si_possible("brouette", [Vector2i(31, 26), Vector2i(34, 26)])      # Sa brouette.
	# Chez la mère Ysolde : deux pots d'herbes de chaque côté de la porte.
	for c in [Vector2i(5, 18), Vector2i(7, 18)]:              # (la porte est en 6, 18 : elle reste libre)
		var pot := _poser_si_possible("jardiniere", [c], 2 if c.x == 5 else 1)
		if pot:                                               # (posé : sa phrase à lui)
			pot.texte_perso = "Un pot d'herbes de la mère Ysolde : menthe, sauge, thym... Ça sent bon quand on frôle les feuilles."
	# Chez Willem : une caisse de provisions à côté de la guérite (hors du cadre de la porte).
	_poser_si_possible("caisse", [Vector2i(35, 7), Vector2i(36, 7)])          # La caisse, dégagée du cadre de porte et des sapins.


# Les lapins de garenne, dans les prés du sud : ils détalent quand on approche (voir monde/animal.gd).
func _animaux() -> void:  # Trois lapins (sur des cases sèches et dégagées des buissons, des arbres du sud, de l'eau et de la brouette).
	Animal.placer(self, "lapin", Vector2i(17, 21), Rect2i(16, 20, 3, 2))   # Un lapin dans le pré au nord des buissons à baies (hors eau et rochers).
	Animal.placer(self, "lapin", Vector2i(22, 21), Rect2i(21, 20, 3, 3))   # Le 2e, dans l'herbe dégagée au nord-est des buissons.
	Animal.placer(self, "lapin", Vector2i(32, 20), Rect2i(31, 20, 3, 1))   # Et un près de la coupe d'Osric (dégagé du bois et de la brouette).


# La clairière cachée (14) : le vieil oratoire de Sylve, un cercle de champignons, des lucioles la nuit.
# On y va SEULEMENT par le gué (13) : la forêt et l'eau la ferment partout ailleurs.
func _clairiere() -> void:
	_poser("pilier_lierre", Vector2i(1, 2), 0, true)          # Les restes de l'oratoire : un pilier couvert de lierre...
	_poser_texte("stele_ancienne", Vector2i(2, 2), "Un vieil oratoire, presque englouti par le lierre. On y devine une feuille gravée : le signe de Sylve, la déesse des forêts. Quelqu'un y a déposé des fleurs fraîches...")
	_poser("pilier_brise", Vector2i(4, 2), 0, true)           # ... et un pilier fendu.
	_poser("fleurs_blanches", Vector2i(3, 2), 0, true)        # Les fleurs déposées.
	# Petit détail vivant n° 2 : le « rond de Sylve » (Ysolde demande s'il est complet).
	for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
		_poser_souvenir("champignons", Vector2i(3, 4) + d, "cercle", "Un cercle parfait de champignons, autour d'un carré d'herbe où rien d'autre ne pousse. Ysolde appelle ça un « rond de Sylve ».", (d.x + d.y + 2) % 2)
	for x in range(CLAIRIERE.position.x, CLAIRIERE.end.x):   # Plus rien d'autre dans la clairière.
		for y in range(CLAIRIERE.position.y, CLAIRIERE.end.y):
			pris[Vector2i(x, y)] = true
	for p in [Vector2(2.5, 3.5), Vector2(4.2, 4.0), Vector2(1.8, 5.8), Vector2(3.6, 6.2), Vector2(8.5, 4.5), Vector2(9.5, 6.0)]:
		var l := Luciole.new()                                # Une luciole (seulement la nuit)...
		l.position = p * Personnage.TAILLE_CASE               # ... qui volette autour de ce point.
		add_child(l)


# Forêt sur les bords, de plus en plus dense et sombre vers le nord. On ne peut pas y entrer.
func _foret() -> void:
	var sorties := [Rect2i(26, 26, 8, 4)]                     # Le bas du chemin vers Valcreux : pas d'arbres.
	var protege := [CLAIRIERE, RIVE_EST, ROUTE_NORD]          # Les coins où la forêt ne pousse pas.
	# La clairière est fermée au sud : rangées 7 et 8, de la bordure jusqu'au ruisseau.
	var fermeture := {}                                       # Les cases qui ferment la clairière.
	for y in [7, 8, 9]:
		var x := 0
		while x < LARGEUR and not cases_eau.has(Vector2i(x, y)):   # Jusqu'à la première case d'eau.
			fermeture[Vector2i(x, y)] = true
			x += 1
	for c in [Vector2i(33, 0), Vector2i(34, 0), Vector2i(35, 0), Vector2i(33, 1), Vector2i(34, 1), Vector2i(35, 1), Vector2i(33, 2), Vector2i(34, 2), Vector2i(35, 2)]:
		occuper(c, self)                                      # Derrière la guérite (sous son toit) : bloqué, sans arbre.
		pris[c] = true
	for x in LARGEUR:
		for y in HAUTEUR:
			var c := Vector2i(x, y)
			# Épaisseur de la forêt qui ondule le long de chaque bord (bien plus épaisse au nord).
			var nord := maxf(4.0, 5.2 + 1.4 * sin(x * 0.5) + 0.9 * sin(x * 1.3))
			var ouest := maxf(1.0, 1.6 + 1.0 * sin(y * 0.6 + 1.0))
			var sud := maxf(1.0, 1.8 + 1.0 * sin(x * 0.55 + 2.0))
			var est := maxf(1.0, 2.0 + 1.0 * sin(y * 0.7))
			var dans := y < nord or x < ouest or y >= HAUTEUR - sud or x >= LARGEUR - est
			if fermeture.has(c):                              # La fermeture de la clairière : toujours de la forêt.
				dans = true
			elif protege.any(func(r): return r.has_point(c)) and x > 0 and y > 0:   # Coin protégé (sauf le tout bord de la carte).
				dans = false
			if not dans or sorties.any(func(r): return r.has_point(c)) or cases_eau.has(c) or cases_chemin.has(c):
				continue
			if occupants.get(c) is Decor or occupants.get(c) is Maison or occupants.get(c) == self:   # Déjà quelque chose : on n'y touche pas.
				continue
			occuper(c, self)                                  # Bloquée (la carte elle-même « occupe » la case).
			pris[c] = true
			var dense := 0.85 if y > 12 else 0.97             # Au nord, presque chaque case a un arbre.
			if ((x + y * 3) % 2 == 0 or y < 4) and hasard.randf() < dense:
				var arbres := ["sapin", "sapin", "chene", "sapin", "jeune_arbre"] if y < 12 else ["chene", "sapin", "arbre_rond", "chene", "jeune_arbre", "pommier"]
				Decor.poser(self, arbres[hasard.randi_range(0, arbres.size() - 1)], c, 0)   # Au nord : surtout des sapins sombres.
			elif hasard.randf() < 0.4:
				Decor.poser(self, ["buisson_rond", "buisson_feuillu"][hasard.randi_range(0, 1)], c, 0)
	# Des arbres isolés : de plus en plus nombreux en montant vers le Bois.
	for x in range(1, LARGEUR - 1):
		for y in range(4, 12):
			var c := Vector2i(x, y)
			if protege.any(func(r): return r.has_point(c)) or (x + y) % 3 != 0:
				continue
			if hasard.randf() < 0.30 * (12 - y) / 8.0:        # (30 % près du Bois, presque rien plus bas)
				_poser(["sapin", "chene", "sapin"][hasard.randi_range(0, 2)], c, 0)
	# Quelques groupes d'arbres dans les prés du sud (comme sur le plan).
	for c in [Vector2i(9, 27), Vector2i(17, 26), Vector2i(16, 13), Vector2i(19, 27), Vector2i(23, 25), Vector2i(36, 13), Vector2i(25, 22), Vector2i(8, 12), Vector2i(4, 13)]:
		_poser(["chene", "pommier", "jeune_arbre", "arbre_rond"][hasard.randi_range(0, 3)], c, 0)


# Dégage le sapin sur la sortie ouest du gué et remplace les grands arbres juste sous la clairière par des buissons.
# (Fait APRÈS la forêt pour ne pas décaler les tirages du hasard sur le reste de la carte.)
func _degager_gue_et_clairiere() -> void:
	var sortie_gue := Rect2i(6, 4, 2, 3)                      # La rive ouest du gué (reste marchable).
	var bord_clairiere := Rect2i(0, 7, 10, 2)                 # Rangées 7-8 sous la clairière (restent bloquées par des buissons).
	for n in get_children():                                  # Chaque décor déjà posé...
		if n is Decor and not n is Animal and n.type in ["chene", "sapin", "arbre_rond", "jeune_arbre", "pommier"]:
			var c: Vector2i = n.case_ancrage()                #   ... sa case sur la carte :
			var sur_le_gue := sortie_gue.has_point(c)         #   sur la sortie du gué ?
			var sous_clairiere := bord_clairiere.has_point(c) and not cases_eau.has(c)   #   juste sous la clairière ?
			if not (sur_le_gue or sous_clairiere):            #   Ailleurs : on le garde.
				continue
			for cc in n.cases_bloquees():                     #   On retire l'arbre : chacune de ses cases redevient libre...
				liberer(cc, n)
			n.free()                                          #   ... et il disparaît.
			if sous_clairiere:                                #   Sous la clairière : un buisson à la place (la clairière reste fermée).
				Decor.poser(self, "buisson_feuillu", c, 0)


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


# Fleurs, herbes, cailloux, champignons sur l'herbe libre : moins de fleurs et plus de champignons vers le nord.
func _herbe_et_fleurs() -> void:
	var fleurs := ["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues", "fleurs_blanches", "fleurs_violettes", "fleurs_roses"]
	for x in LARGEUR:
		for y in HAUTEUR:
			var c := Vector2i(x, y)
			if pris.has(c):                                   # Case déjà utilisée : rien.
				continue
			var r := hasard.randf()
			var nord := y < 12                                # Près du Bois ?
			if r < (0.02 if nord else 0.06):
				_poser(fleurs[hasard.randi_range(0, fleurs.size() - 1)], c)
			elif r < 0.09:
				_poser_touffe_herbe_haute(c)                  # Pose une touffe dense de hautes herbes sur plusieurs cases voisines.
			elif r < 0.10:
				_poser("cailloux", c)
			elif r < (0.12 if nord else 0.105):
				_poser(["champignons", "souche_petite", "rocher"][hasard.randi_range(0, 2)], c)
	for c in cases_eau:                                       # Quelques nénuphars sur le ruisseau (toutes leurs 3 cases restent dans l'eau, hors passerelle et gué).
		if hasard.randf() < 0.025 and cases_eau.has(c + Vector2i(-1, 0)) and cases_eau.has(c + Vector2i(1, 0)) and not cases_gue.has(c) and absi(c.y - RANGEE_PONT) > 3 and absi(c.y - RANGEE_GUE) > 1:
			_poser("nenuphars", c, -1, true)
	# Les cases d'eau bloquent (sauf le tablier de la passerelle et les pierres du gué).
	for c in cases_eau:
		if not cases_pont.has(c) and not cases_gue.has(c):
			occuper(c, self)


# L'ombre du Bois : un voile sombre qui s'efface en descendant (les 11 premières rangées).
func _ombre_du_bois() -> void:
	var degrade := Gradient.new()                             # Un dégradé...
	degrade.set_color(0, Color(0.02, 0.05, 0.03, 0.42))       # ... vert très sombre en haut,
	degrade.set_color(1, Color(0.02, 0.05, 0.03, 0.0))        # ... invisible en bas.
	var image := GradientTexture2D.new()                      # L'image du dégradé :
	image.gradient = degrade
	image.fill_from = Vector2(0, 0)                           # du haut...
	image.fill_to = Vector2(0, 1)                             # ... vers le bas,
	image.width = 8
	image.height = 64
	var voile := Sprite2D.new()                               # Le voile, posé sur le haut de la carte.
	voile.name = "OmbreDuBois"
	voile.texture = image
	voile.centered = false
	voile.scale = Vector2(LARGEUR * 32 / 8.0, 11 * 32 / 64.0)  # Étiré sur toute la largeur, 11 rangées de haut.
	voile.z_index = 5                                         # Par-dessus tout : on « entre dans l'ombre » en montant.
	add_child(voile)


# ------------------------------------------------------------------ 4. LES SORTIES

func _sorties() -> void:
	var s := Sortie.new()                                     # La seule sortie (en v0.1) : vers Valcreux, en bas.
	s.name = "VersValcreux"
	s.cases = Rect2i(27, HAUTEUR - 1, 6, 1)                   # Aux mêmes colonnes que la sortie nord de Valcreux (x 27 à 32).
	s.zone_cible = VALCREUX
	s.case_arrivee = Vector2i(30, 1)                          # Là-bas : au milieu du chemin, juste sous la sortie nord.
	s.regard_arrivee = Vector2i.DOWN
	s.nom_destination = "Valcreux"
	add_child(s)
	# (La sortie vers le Bois des Murmures, en haut, s'ouvrira en v0.3 : la barrière et Willem la ferment.)


# Le panneau du carrefour : la sortie vers Valcreux, et les lieux de la Lisière.
func _panneau() -> void:
	PanneauDirection.poser(self, PANNEAU, [
		["Bois des Murmures (route gardée)", Vector2(30.5, 0)],   # La route du nord, derrière la barrière.
		["Cabane de la mère Ysolde", Vector2(6, 18)],            # La porte d'Ysolde.
		["Coupe d'Osric", Vector2(37, 19)],                      # Le bout du chemin de l'est (la coupe de bois).
	])


# ------------------------------------------------------------------ 5. LES HABITANTS

func _habitants() -> void:
	# WILLEM, garde de la lisière (ancien soldat, bourru mais gentil) : il se tient devant la barrière.
	willem = Pnj.new()
	willem.name = "Willem"
	willem.nom_affiche = "Willem"
	willem.dossier_apparence = PNJ % "willem"
	willem.se_promene = false                                 # Il ne quitte pas son poste.
	willem.regard = Vector2i.DOWN
	willem.repliques.assign([
		"Halte-là, petit. La route du Bois est fermée.",
		"La Crypte des Racines, là-haut, c'est une Brèche. Rang E, qu'ils disent... Mais une Brèche reste une Brèche.",
		"Ordre de la Guilde de Hautegarde : personne n'y va seul. On n'y entre qu'avec une expédition de la Guilde.",
		"Pas sans la Guilde, petit. Allez, file aider Aldren.",
	])
	willem.repliques_soir.assign([                            # La nuit, il est toujours là (il ne dort jamais ?) :
		"Halte-là ! ... Ah, c'est toi, petit. Qu'est-ce que tu fais dehors à cette heure ?",
		"La nuit, le Bois n'est pas sûr. On entend des choses, là-haut. Rentre chez Aldren, et vite.",
	])
	willem.emote_approche = "💧"                              # Le héros s'approche de la barrière : une goutte de sueur (il s'inquiète pour lui).
	willem.emotes_nuit.assign(["💧", "..."])                 # La nuit, il entend « des choses, là-haut » : inquiet.
	willem.intervalle_emotes = 20.0                           # (Une émote toutes les 20 secondes environ.)
	willem.position = Vector2(30, RANGEE_BARRIERE + 1) * Personnage.TAILLE_CASE
	add_child(willem)
	# OSRIC, le bûcheron taciturne : à la coupe de bois. Il a perdu sa hache (petit détail vivant n° 1).
	osric = PnjSouvenir.new()
	osric.name = "Osric"
	osric.nom_affiche = "Osric"
	osric.dossier_apparence = PNJ % "osric"
	osric.se_promene = false                                  # Il travaille à sa coupe.
	osric.regard = Vector2i.DOWN
	osric.repliques.assign([
		"...",
		"Le bois mort, jamais le bois vivant. Le Bois n'aime pas qu'on le blesse.",
		"L'autre nuit, j'ai vu des lumières bleues entre les arbres, du côté de la Crypte. Ça bougeait.",
		"Et j'ai perdu ma vieille hache. Je coupais du bois mort près du Vieux Chêne... elle doit être restée là-bas.",
	])
	osric.cle = "hache"                                       # Quand le héros a vu la hache...
	osric.repliques_apres = [                                 # ... il dit autre chose.
		"Ma hache ? Plantée dans la souche, près du Vieux Chêne ? ... Ah. Merci, petit.",
		"J'irai la chercher ce soir. Et toi, ne traîne pas près du Bois quand il fait noir.",
	]
	osric.memoire = souvenirs
	osric.horaire = HORAIRE_OSRIC.duplicate(true)             # Son emploi du temps (il rentre le soir et dort la nuit).
	osric.position = Vector2(COUPE_DE_BOIS) * Personnage.TAILLE_CASE
	add_child(osric)


# La passerelle de bois sur la rangée "y" : elle enjambe toute la largeur du ruisseau (voir monde/pont.gd).
# Règle : pont LARGE (2 rangées) sur un chemin de 2 cases ; un peu de terre ferme de chaque côté, autant à gauche qu'à droite.
func _pont(y: int, nb_rangees := 1) -> void:
	var xs := []                                              # Les colonnes d'eau sous le pont (et juste autour).
	for c in cases_eau:
		if c.y >= y - 1 and c.y <= y + nb_rangees:
			xs.append(c.x)
	if xs.is_empty():                                         # Pas d'eau ici : pas de pont.
		return
	var pont := Pont.poser(self, y, xs.min() - 1, xs.max() + 1, nb_rangees)   # Une case de terre ferme de chaque côté.
	for c in pont.cases_tablier():
		cases_pont[c] = true                                  # Le tablier : on y marche.
		pris[c] = true
	for c in pont.cases_rambardes():                          # Les rambardes : rien n'y est posé.
		pris[c] = true


# ------------------------------------------------------------------ PETITES CLASSES (petits détails vivants, lucioles)

# Un décor qui se souvient qu'on l'a regardé (la hache d'Osric, le cercle de champignons...).
class DecorSouvenir extends Decor:
	var cle := ""                                             # Ce dont on se souvient (ex : "hache").
	var memoire: Dictionary                                   # Où l'on s'en souvient (les souvenirs de la Lisière).

	func texte() -> String:                                   # Appelé quand le héros le regarde :
		memoire[cle] = true                                   #   on s'en souvient,
		return super()                                        #   et on lit le texte normal.


# Un PNJ qui dit autre chose quand le héros a vu un certain détail (Osric et sa hache, Ysolde et le cercle).
class PnjSouvenir extends Pnj:
	var cle := ""                                             # Le souvenir qui change ce qu'il dit.
	var repliques_apres: Array = []                           # Ce qu'il dit APRÈS.
	var memoire: Dictionary                                   # Les souvenirs de la Lisière.

	func repliques_pour(_heros: Personnage) -> Array:         # Ce qu'il dit :
		if memoire.get(cle, false) and not repliques_apres.is_empty():
			return repliques_apres                            #   le héros a vu le détail : la suite,
		return super(_heros)                                  #   sinon ses répliques habituelles (ou celles du soir).


# Une luciole : une toute petite lumière verte qui volette, seulement la nuit.
class Luciole extends Lumiere:
	var depart := Vector2.ZERO                                # Le point autour duquel elle volette.
	var phase := 0.0                                          # Son rythme à elle.

	func _ready() -> void:
		rayon = 15.0                                          # Tout petit halo...
		couleur_lumiere = Color(0.75, 1.0, 0.45)              # ... vert-jaune,
		puissance = 1.4
		scintille = true                                      # ... qui clignote,
		nuit_seulement = true                                 # ... seulement la nuit.
		depart = position
		phase = randf() * TAU
		super()

	func _process(delta: float) -> void:
		super(delta)                                          # L'allumage en douceur (lumiere.gd).
		phase += delta                                        # Elle volette en petits cercles.
		position = depart + Vector2(sin(phase * 0.9) * 14.0, sin(phase * 1.7) * 8.0)
