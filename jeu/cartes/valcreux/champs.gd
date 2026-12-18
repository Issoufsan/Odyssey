# champs.gd : la zone « Champs et moulin », au SUD de Valcreux (d'après le plan validé : docs/plans/champs_moulin_plan.png).
# Le ruisseau du village continue ici : il se jette dans l'étang qui fait tourner la roue du moulin, puis repart vers le sud.
# La carte est construite par le code, dans l'ordre (comme Valcreux) :
#   1. le sol (herbe, herbe haute, terre labourée, chemins aux bords naturels, ruisseau et étang) ;
#   2. les bâtiments (moulin, maison du meunier, ferme des Gaudin, grange) ;
#   3. les champs clôturés, la ferme, la rive ouest (verger, ruches, ponton, lavoir, pierre secrète) ;
#   4. la forêt tout autour et les groupes d'arbres ;
#   5. les fleurs, les sorties et les habitants.
# Toutes les positions sont en CASES (1 case = 32 px). Le hasard a une graine fixe : la carte est toujours la même.

extends Zone  # Une carte du monde (zone.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC (les mêmes que Valcreux).
const LARGEUR := 40                                                # Taille de la carte, en cases.
const HAUTEUR := 30                                                # (40 x 30 cases, comme sur le plan)
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"        # Le village, au nord.
const MOULIN := "res://jeu/cartes/valcreux/interieurs/moulin.tscn" # L'intérieur du moulin.
const FERME := "res://jeu/cartes/valcreux/interieurs/ferme.tscn"   # L'intérieur de la ferme des Gaudin.
const RANGEE_PONT := 15                                            # Le tablier du pont : rangées 15 et 16 (la route passe en 16,5).
const PASSAGES_EAU: Array[Vector2i] = [Vector2i(3, 10), Vector2i(12, 11)]   # Pointes d'eau où l'on marche quand même : le pied du ponton (seul accès à la rive ouest) et le bord du bief (pour regarder la roue).
const RANGEE_PONTON := 9                                           # Le plancher du ponton de pêche (rangée 9, plan n° 6).
const ARRIVEE := Vector2i(19, 2)                                   # Où l'on arrive depuis Valcreux (en haut du chemin).
const POULAILLER := Rect2i(20, 22, 7, 5)                           # L'enclos des poules : clôture de x 20 à 26, y 22 à 26.
const PANNEAU := Vector2i(22, 11)                                  # Le panneau, à la fourche des chemins (moulin, champs, ferme).

var hasard := RandomNumberGenerator.new()   # Le hasard (graine fixe).
var pris := {}                              # Les cases déjà utilisées (chemin, eau, maison, champ...) : on n'y pose plus rien.
var cases_eau: Array[Vector2i] = []         # Les cases d'eau (bloquées, sauf sous le pont et le ponton).
var cases_chemin := {}                      # Les cases de chemin (case -> masque des coins).
var cases_pont := {}                        # Les cases d'eau où l'on marche (tablier du pont, plancher du ponton).
var maisons_rects: Array[Rect2i] = []       # La place de chaque bâtiment avec son toit (la forêt n'y pousse pas).
var bout_du_ponton := Vector2i.ZERO         # La dernière case du ponton (là où pêche le vieux Tobias).


func _init() -> void:  # Les calques que zone.gd attend (créés AVANT _ready).
	nom_de_la_zone = "Champs et moulin"                      # Le nom affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                          # Les deux calques de base...
		var couche := TileMapLayer.new()                      # ... un nouveau calque,
		couche.name = nom                                     # ... avec son nom,
		couche.tile_set = TUILES                              # ... et les tuiles LPC.
		add_child(couche)                                     # Ajouté à la carte.


func _ready() -> void:  # Construction de la carte, étape par étape.
	# Ombres qui suivent l'heure : validées au bac à sable (tests + images), donc activées ici.
	ombres = true
	meteo = "champs"                                          # Météo + saison (voir meteo.gd), validées au bac à sable.
	hasard.seed = 1987                                        # Toujours le même hasard : la carte ne change pas.
	_sol()                                                    # 1. Le sol, les chemins, l'eau.
	super()                                                   # zone.gd : calques, tri devant/derrière...
	_batiments()                                              # 2. Le moulin, les maisons, la grange.
	_champs()                                                 # 3a. Les champs clôturés et l'épouvantail.
	_ferme()                                                  # 3b. La cour de la ferme, le poulailler, la meule.
	_vie_de_ferme()                                           # 3b bis. Les cochons, le linge, le foin rentré.
	_rive_ouest()                                             # 3c. Le pont, le verger, les ruches, le ponton, le lavoir, le secret.
	_reperes()                                                # 3d. Le panneau, le grand chêne, la barrière, les lanternes.
	_foret()                                                  # 4. La forêt sur les bords et les groupes d'arbres.
	_degager_porcherie()                                      # 4 bis. Des buissons (pas de grands arbres) derrière la porcherie.
	_herbe_et_fleurs()                                        # 5a. Les petits détails partout (et l'eau bloque).
	_sorties()                                                # 5b. Le chemin du retour vers Valcreux.
	_habitants()                                              # 5c. Pia, Gilles, le vieux Tobias.
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(5, 19), "verger_1", 2)   # 5d. Des pommes tombées dans le verger (à ramasser)...
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(3, 19), "verger_2")      #     ... une autre, plus bas.
	_panneau()                                                # 5d. Le panneau (texte calculé d'après la sortie et les lieux).
	_animaux()                                                # 5e. Les poules, le coq et les moineaux (en dernier : cases libres).
	bloquer_pointes_d_eau(cases_pont.keys() + cases_chemin.keys() + PASSAGES_EAU)   # Plus personne ne marche sur une pointe d'eau (#37), sauf aux passages.
	add_child(Flaques.new())                                  # Les flaques d'eau sur les chemins et l'herbe rase (pluie puis séchage).


# ------------------------------------------------------------------ 1. LE SOL

# Un nouveau calque de tuiles (terre, eau...), dessiné à une certaine profondeur.
func _couche(nom: String, z: int) -> TileMapLayer:
	var couche := TileMapLayer.new()                          # Un nouveau calque...
	couche.name = nom                                         # ... avec son nom,
	couche.tile_set = TUILES                                  # ... les tuiles LPC,
	couche.z_index = z                                        # ... sous les personnages.
	add_child(couche)                                         # Ajouté à la carte.
	return couche                                             # Renvoyé.


# Les coins d'un rectangle de cases (pour peindre une forme carrée : terre labourée d'un champ).
func _coins_rect(coins: Dictionary, r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x + 1):                # Chaque coin, du bord gauche au bord droit...
		for y in range(r.position.y, r.end.y + 1):            # ... et du haut au bas,
			coins[Vector2i(x, y)] = true                      # ... est marqué.


func _sol() -> void:  # L'herbe, l'herbe haute, la terre labourée, les chemins, le ruisseau et l'étang.
	var sol: TileMapLayer = $Sol                              # Le calque du sol.
	for x in LARGEUR:                                         # Herbe partout, avec quelques touffes ici et là.
		for y in HAUTEUR:  # (chaque rangée)
			var t := Vector2i(22, 3)                          # L'herbe normale...
			if hasard.randf() < 0.10:                         # ... et une fois sur dix,
				t = Vector2i(21 + hasard.randi_range(0, 2), 5)  # ... une touffe.
			sol.set_cell(Vector2i(x, y), 0, t)                # Posée.
	# Herbe haute (plus foncée) : dans les coins tranquilles (sous le verger, près de la ferme, au fond des champs).
	var herbe := {}                                           # Les coins d'herbe haute.
	for t in [[Vector2(17, 26), Vector2(4, 2)], [Vector2(33, 26.5), Vector2(4, 1.5)], [Vector2(4, 3.5), Vector2(2.5, 1.5)], [Vector2(11, 25), Vector2(2.5, 1.5)]]:
		Terrain.tache(herbe, t[0], t[1], hasard.randi_range(0, 9))   # Une tache irrégulière.
	Terrain.peindre(_couche("HerbeHaute", -10), herbe, Terrain.HERBE_HAUTE)   # Peinte.
	# La terre labourée sous les potagers et les champs de maïs, de choux et de citrouilles.
	var labour := {}                                          # Les coins de terre labourée.
	for r in [Rect2i(29, 3, 1, 2), Rect2i(34, 11, 3, 3), Rect2i(21, 18, 3, 2), Rect2i(13, 19, 4, 2)]:
		_coins_rect(labour, r)                                # Chaque champ (l'intérieur des clôtures).
	Terrain.peindre(_couche("Labour", -10), labour, Terrain.TERRE_SOMBRE)   # Peinte.
	# Les chemins de terre (courbes douces).
	var terre := {}                                           # Les coins de terre.
	Terrain.chemin(terre, Terrain.courbe(Vector2(19.5, -1), Vector2(19.5, 8), Vector2(25, 14), Vector2(30, 22.5)), 2.4)  # La grand-route : de Valcreux à la ferme...
	Terrain.chemin(terre, [Vector2(30, 22.5), Vector2(40, 22.5)], 2.4)          # ... puis tout droit jusqu'à la barrière de l'est.
	Terrain.chemin(terre, [Vector2(20.5, 8.5), Vector2(37, 8.5)], 2.0)          # Le chemin des champs, vers l'est.
	Terrain.chemin(terre, [Vector2(24.5, 6.5), Vector2(24.5, 8.5)], 1.6)        # L'allée de la maison du meunier.
	Terrain.chemin(terre, [Vector2(20.5, 9.8), Vector2(17, 12.2)], 2.2)         # Le chemin du moulin...
	Terrain.chemin(terre, Terrain.courbe(Vector2(17, 12.2), Vector2(15, 13), Vector2(14.5, 14.5), Vector2(14.5, 16.5)), 2.2)  # ... qui descend vers le pont...
	Terrain.chemin(terre, [Vector2(14.5, 16.5), Vector2(2, 16.5)], 2.0)         # ... et le traverse TOUT DROIT (route de 2 cases : pont large).
	Terrain.tache(terre, Vector2(15.5, 11.8), Vector2(1.4, 0.9), 2)             # Le seuil du moulin (devant la porte).
	# Le ruisseau (il continue celui de Valcreux, centre x = 9,5), l'étang du moulin, puis le ruisseau repart vers le sud.
	var eau := {}                                             # Les coins d'eau.
	Terrain.chemin(eau, Terrain.courbe(Vector2(9.5, -1), Vector2(9.5, 2), Vector2(9.5, 4), Vector2(9, 6.5)), 3.2)   # L'arrivée du ruisseau.
	Terrain.tache(eau, Vector2(7.5, 9), Vector2(4.3, 3.0), 3)                  # L'étang (plan n° 4).
	Terrain.tache(eau, Vector2(11, 9.5), Vector2(1.8, 1.6), 1)                 # Le bief : l'eau qui pousse la roue du moulin.
	for bx in [10, 11, 12]:                                   # On prolonge le bief sous la roue (cases 11 et 12) sans toucher le mur (13).
		for by in [8, 9, 10, 11]:                             # (les 4 rangées de coins qui bordent la roue)
			eau[Vector2i(bx, by)] = true                      # Coin mouillé : la roue trempe bien dans l'eau.
	Terrain.chemin(eau, [Vector2(8.5, 11.5), Vector2(8.5, 19.5)], 3.0)          # Le ruisseau repart, tout droit sous le pont...
	Terrain.chemin(eau, Terrain.courbe(Vector2(8.5, 19.5), Vector2(8.5, 23), Vector2(6, 26), Vector2(5.5, 31)), 3.0)  # ... puis vers le sud-ouest.
	for p in eau.keys():                                      # Le chemin s'arrête au bord de l'eau (le pont couvre la jonction).
		terre.erase(p)
	var masques_terre := Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE)   # La terre peinte...
	for c in masques_terre:                                   # ... chaque case de chemin :
		cases_chemin[c] = masques_terre[c]                    #   son masque (15 = case entièrement en terre),
		pris[c] = true                                        #   et plus de décor dessus.
	var calque_eau: TileMapLayer = _couche("Eau", -10)        # Le calque du ruisseau et de l'étang.
	var masques_eau: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # L'eau peinte...
	Terrain.animer_eau(calque_eau)                            # ... avec son courant et ses reflets animés,
	cases_eau = Terrain.cases_couvertes(masques_eau, 2)       # ... les cases vraiment mouillées (bloquées),
	for c in masques_eau:                                     # ... et toutes celles qui touchent l'eau :
		pris[c] = true                                        #   plus de décor dessus.


# ------------------------------------------------------------------ 2. LES BÂTIMENTS

# Pose un bâtiment. (x, bas) = coin bas-gauche du mur ; la porte donne sur la case (x + porte, bas).
func _maison(x: int, bas: int, largeur: int, porte: int, reglages := {}) -> Maison:
	var m := Maison.new()                                     # Un nouveau bâtiment...
	m.largeur = largeur                                       # ... sa largeur,
	m.porte_colonne = porte                                   # ... sa porte,
	m.fenetres.assign(reglages.get("fenetres", _fenetres_auto(largeur, porte)))   # ... ses fenêtres,
	m.style_mur = reglages.get("mur", "jaune")                # ... son mur,
	m.style_toit = reglages.get("toit", "chaume")             # ... son toit,
	m.style_porte = reglages.get("porte", "rustique")         # ... sa porte,
	m.a_pignon = reglages.get("pignon", false)                # ... un pignon pointu ?
	m.a_cheminee = reglages.get("cheminee", true)             # ... une cheminée ?
	m.porte_ouvrable = reglages.get("entrer", false)          # ... peut-on entrer ?
	m.interieur = reglages.get("interieur", "")               # ... l'intérieur,
	m.nom_lieu = reglages.get("nom", "")                      # ... le nom montré devant la porte,
	if reglages.has("ferme"):                                 # ... le message quand on frappe (porte fermée),
		m.texte_porte_fermee = reglages["ferme"]
	if reglages.has("noeud"):                                 # ... son nom dans la carte (les horaires l'utilisent),
		m.name = reglages["noeud"]
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE     # ... posé à sa place.
	add_child(m)                                              # Ajouté à la carte.
	maisons_rects.append(Rect2i(x - 1, bas - 6, largeur + 2, 7))   # Sa place, toit compris (pour la forêt).
	for dx in range(-1, largeur + 1):                         # Le mur, le toit au-dessus et un tour autour : plus de décor ici.
		for dy in range(-6, 1):  # (du haut du toit jusqu'au pied du mur)
			pris[Vector2i(x + dx, bas + dy)] = true
	return m                                                  # Renvoyé.


# Des fenêtres de chaque côté de la porte (une case sur deux).
func _fenetres_auto(largeur: int, porte: int) -> Array[int]:
	var liste: Array[int] = []                                # Les colonnes des fenêtres.
	for c in largeur:                                         # Chaque colonne du mur...
		if abs(c - porte) >= 2 and c % 2 == porte % 2:        # ... assez loin de la porte, une sur deux :
			liste.append(c)                                   #   une fenêtre.
	if liste.is_empty() and largeur > 2:                      # Aucune ? On en met une au bout.
		liste.append(0 if porte > 0 else largeur - 1)
	return liste                                              # La liste.


func _batiments() -> void:  # Les quatre bâtiments du plan.
	# 1. Le MOULIN à eau (on entre : Bertrand y travaille). Murs de pierre, porte en (15, 11).
	_maison(13, 11, 6, 2, {"noeud": "Moulin", "mur": "pierre", "toit": "chaume_brun", "pignon": true, "entrer": true, "interieur": MOULIN, "nom": "Moulin de Bertrand", "fenetres": [0, 4]})
	# 3. La MAISON DU MEUNIER (fermée : on frappe). Porte en (24, 6).
	_maison(22, 6, 5, 2, {"noeud": "MaisonMeunier", "mur": "blanc", "toit": "chaume", "ferme": "Tu frappes... Personne. Bertrand doit être au moulin, et Pia au lavoir."})
	# 11. La FERME DES GAUDIN (on entre : Margot). Porte en (32, 21).
	_maison(30, 21, 5, 2, {"noeud": "Ferme", "mur": "jaune", "toit": "chaume", "pignon": true, "entrer": true, "interieur": FERME, "nom": "Ferme des Gaudin"})
	# 12. La GRANGE (fermée). Porte en (37, 21).
	_maison(36, 21, 3, 1, {"noeud": "Grange", "mur": "pierre", "toit": "chaume_brun", "cheminee": false, "porte": "planches", "fenetres": [], "ferme": "La grange est fermée. Ça sent le foin et le cuir."})


# ------------------------------------------------------------------ 3. LES DÉCORS

# Pose un décor si sa case est libre (sinon on ne fait rien). Renvoie le décor ou null.
func _poser(nom: String, c: Vector2i, variante := -1, force := false) -> Decor:
	if not force and (pris.has(c) or not bords_en_cases().has_point(c)):   # Case déjà utilisée ou hors carte :
		return null                                           #   rien.
	var fiche: Dictionary = CatalogueDecors.DECORS[nom]       # La fiche de l'objet.
	if variante < 0:                                          # Variante au hasard.
		variante = hasard.randi_range(0, 0 if fiche.get("melange", false) else fiche.get("variantes", []).size())   # (« melange » : 0, le décor choisit selon la case ; le tirage reste le même qu'avant)
	var d := Decor.poser(self, nom, c, variante)              # Posé (refusé s'il tombe sur un autre objet)...
	if d == null:                                             # Place déjà prise par un autre objet :
		return null                                           #   rien.
	for cc in d.cases_couvertes():                            # Ses cases : plus de décor dessus.
		pris[cc] = true
	return d                                                  # Renvoyé.


# Marque toutes les cases d'un rectangle comme utilisées (un champ, un enclos...).
func _prendre(r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x):                    # Chaque colonne...
		for y in range(r.position.y, r.end.y):                # ... et chaque rangée :
			pris[Vector2i(x, y)] = true                       #   prise.


# Un champ de blé : le dessin LPC est un bloc de 3 x 3 morceaux (coins, bords, milieu) qu'on assemble.
func _ble(r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x):                    # Chaque colonne du champ...
		for y in range(r.position.y, r.end.y):                # ... et chaque rangée :
			var colonne := 0 if x == r.position.x else (2 if x == r.end.x - 1 else 1)   # bord gauche, milieu ou bord droit,
			var ligne := 0 if y == r.position.y else (2 if y == r.end.y - 1 else 1)     # bord haut, milieu ou bord bas,
			Decor.poser(self, "ble", Vector2i(x, y), ligne * 3 + colonne)   # le bon morceau.


func _champs() -> void:  # Les champs clôturés (plan : blé, maïs, choux, citrouilles) et le potager du meunier.
	# Potager du meunier, à côté de sa maison.
	Decor.poser_enclos(self, Rect2i(28, 2, 3, 4))             # La clôture (3 x 4)...
	for y in [3, 4]:                                          # ... deux plants de légumes dedans.
		Decor.poser(self, "culture", Vector2i(29, y), (y * 2 + 2) % 6)
	_prendre(Rect2i(28, 2, 3, 4))                             # (plus de fleurs dedans)
	# Le grand champ de blé du nord.
	Decor.poser_enclos(self, Rect2i(32, 1, 6, 6))             # La clôture...
	_ble(Rect2i(33, 2, 4, 4))                                 # ... et le blé dedans.
	_prendre(Rect2i(32, 1, 6, 6))
	# Le champ de blé de l'ÉPOUVANTAIL (plan n° 10) : un portail en bas, juste devant l'épouvantail.
	Decor.poser_enclos(self, Rect2i(27, 10, 5, 5), 1)         # La clôture, avec un portail (cases 28 à 30 ; on passe au milieu, en 29).
	_ble(Rect2i(28, 11, 3, 3))                                # Le blé...
	var epouvantail := Decor.poser(self, "epouvantail", Vector2i(29, 13), 0, true)   # ... et l'épouvantail, planté dans le blé.
	epouvantail.texte_perso = "L'épouvantail porte un joli chapeau rouge à ruban... C'est sûrement le chapeau que Léna cherche partout ! Le vent l'a déposé ici."
	epouvantail.souvenir = "chapeau"                          # Le regarder : on s'en souvient (Léna aura un « ? » doré, voir emotes.gd).
	_prendre(Rect2i(27, 10, 5, 5))
	# Le champ de maïs.
	Decor.poser_enclos(self, Rect2i(33, 10, 5, 5))            # La clôture...
	for x in range(34, 37):                                   # ... et trois rangées de maïs.
		for y in range(11, 14):  # (chaque rangée)
			Decor.poser(self, "mais", Vector2i(x, y))
	_prendre(Rect2i(33, 10, 5, 5))
	# Le carré de choux.
	Decor.poser_enclos(self, Rect2i(20, 17, 5, 4))            # La clôture...
	for x in range(21, 24):                                   # ... des choux verts, des rouges et des salades.
		for y in range(18, 20):  # (chaque rangée)
			Decor.poser(self, "chou", Vector2i(x, y), (x + y) % 3)
	_prendre(Rect2i(20, 17, 5, 4))
	# Le champ de citrouilles (plan n° 15).
	Decor.poser_enclos(self, Rect2i(12, 18, 6, 4))            # La clôture...
	for x in range(13, 17):                                   # ... et les citrouilles.
		for y in range(19, 21):  # (chaque rangée)
			Decor.poser(self, "citrouille", Vector2i(x, y), (x * 3 + y) % 2)
	_prendre(Rect2i(12, 18, 6, 4))


func _ferme() -> void:  # La cour des Gaudin : le poulailler et ses poules, le puits, la meule de foin, du bois.
	# 13. Le poulailler et son enclos (agrandi le 2026-12-06 pour que les poules aient la place de se promener).
	Decor.poser_enclos(self, POULAILLER, 3)                   # L'enclos, avec un portail en bas (cases 23 à 25 : on entre par la 24)...
	Decor.poser(self, "poulailler", Vector2i(23, 23))         # ... le poulailler (2 cases), devant la clôture du fond.
	_prendre(POULAILLER)                                      # (Les poules et le coq arrivent à la fin : voir _animaux.)
	# 18. Le puits de la ferme, la meule de foin, et ce qui traîne dans une cour.
	_poser("puits", Vector2i(29, 25), 0, true)                # Le puits (2 x 2).
	_poser("meule_de_foin", Vector2i(34, 25), 0, true)        # La meule de foin (2 cases).
	_poser("botte_ronde", Vector2i(36, 25), 0)                # Une botte de paille.
	_poser("abreuvoir", Vector2i(32, 25), 0)                  # L'abreuvoir.
	_poser("botte_de_foin", Vector2i(27, 25), 0)              # Une grosse botte de foin près du poulailler.
	_poser("tas_de_bois", Vector2i(27, 20), 0)                # Le bois de la ferme, contre le chemin.
	_poser("tonneau", Vector2i(35, 20), 0, true)              # Un tonneau entre la ferme et la grange.
	_poser("caisse_legumes", Vector2i(29, 20), 2, true)       # Une caisse de choux devant la ferme.


# ------------------------------------------------------------------ 3 bis. LA FERME PLUS VIVANTE (ajouté le 2026-12-06)
# Fin d'été, début d'automne : les cochons des Gaudin et la charrette de la moisson.
# RÈGLE : jamais en plein sur un chemin, ni devant une porte (tests/test_trajets_pnj.gd suit chaque emploi du temps).
const PORCHERIE := Rect2i(13, 23, 6, 5)        # L'enclos des cochons : clôture de x 13 à 18, y 23 à 27 (le couloir y = 22 reste libre pour Pia).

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


func _vie_de_ferme() -> void:  # La porcherie et la charrette de foin.
	# La porcherie des Gaudin, à côté du poulailler (les cochons arrivent avec les autres animaux, à la fin).
	Decor.poser_enclos(self, PORCHERIE, 2)                    # La clôture, avec un portail en bas (on entre par x = 16 ; les cochons restent dedans).
	_poser("mangeoire", Vector2i(16, 24), 0, true)            # Leur mangeoire, dans l'enclos.
	_prendre(PORCHERIE)                                       # (plus de fleurs dedans)
	_prendre(Rect2i(PORCHERIE.position.x, PORCHERIE.end.y, PORCHERIE.size.x, 1))   # (ni de souche devant le portail : on doit pouvoir entrer)
	# (La cour de la ferme est déjà pleine, et le bas de la carte est caché par les arbres : rien de plus ici.)
	# À côté du champ de l'épouvantail : la charrette de foin de la moisson.
	var foin := _poser_si_possible("charrette_foin", [Vector2i(25, 11), Vector2i(30, 6)])
	if foin:                                                  # (posée : sa phrase à elle)
		foin.texte_perso = "La charrette de la moisson. Margot Gaudin dit qu'il faut tout rentrer avant les pluies d'automne."


# Devant la porcherie, le poulailler et les clôtures d'enclos : aucun arbre ni grand buisson ne doit cacher une clôture.
# (Fait APRÈS la forêt, pour ne pas changer le hasard : le reste de la carte reste exactement le même.)
func _degager_porcherie() -> void:
	var zones_enclos := [
		Rect2i(PORCHERIE.position.x - 1, PORCHERIE.end.y, PORCHERIE.size.x + 2, 4),   # Sous la porcherie.
		Rect2i(POULAILLER.position.x - 1, POULAILLER.end.y, POULAILLER.size.x + 2, 4), # Sous le poulailler.
	]
	var hauts := ["chene", "sapin", "arbre_rond", "jeune_arbre", "pommier", "buisson", "buisson_feuillu"]   # Arbres et grands buissons.
	var clotures: Array[Decor] = []                           # Toutes les clôtures et portails d'enclos (hors barrière est en x = 39).
	for n in get_children():                                  # On repère d'abord les clôtures d'enclos.
		if n is Decor and not n is Animal and (n as Decor).type in ["cloture_h", "cloture_v", "cloture_coin", "portail"]:
			if (n as Decor).case_ancrage().x < 39:            # Exclut la barrière fermée au bord est de la carte.
				clotures.append(n as Decor)                   # Clôture d'enclos ajoutée.
	for n in get_children():                                  # Chaque objet de la carte...
		if not (n is Decor and not n is Animal and (n as Decor).type in hauts):
			continue
		var d := n as Decor                                   # L'arbre ou grand buisson examiné.
		var c: Vector2i = d.case_ancrage()                    # Sa case d'ancrage.
		var rd: Rect2 = d.rect_dessin()                       # Son rectangle visible en pixels.
		var devant_cloture := clotures.any(func(cl: Decor): return d.global_position.y >= cl.global_position.y and rd.intersects(cl.rect_dessin()))   # Cache une clôture devant ou à hauteur.
		if devant_cloture or zones_enclos.any(func(z): return z.has_point(c)):
			d.free()                                          # Enlevé (il rend sa case).
			occuper(c, self)                                  # La case reste bloquée (c'est toujours la forêt).
			Decor.poser(self, "buisson_rond", c, 0)           # Un petit buisson rond (1 case) pousse à sa place.
	var a_degager: Array[Vector2i] = [                        # Passage devant la porcherie et rangée juste sous le poulailler (pour voir les clôtures et portails).
		Vector2i(12, 27), Vector2i(12, 28), Vector2i(13, 28), Vector2i(14, 28), Vector2i(15, 28), Vector2i(16, 28), Vector2i(16, 27), Vector2i(17, 28), Vector2i(18, 28), Vector2i(19, 27), Vector2i(19, 28),
	]
	for x in range(POULAILLER.position.x - 1, POULAILLER.end.x + 1):   # Toute la rangée juste sous la clôture du poulailler (y = 27)...
		a_degager.append(Vector2i(x, POULAILLER.end.y))       # ... reste dégagée (pas de buisson collé devant la clôture).
	for c in a_degager:                                       # Libère les buissons ou souches de ces cases (sans changer hasard).
		var occ = occupants.get(c)                            # Occupant actuel de la case.
		if occ == self:                                       # Case bloquée par la forêt seule :
			liberer(c, self)                                  #   on la rend libre.
		elif occ is Decor and not (occ as Decor).type.begins_with("cloture") and not (occ as Decor).type.begins_with("portail"):
			occ.free()                                        # Enlève le buisson ou décor gênant.
			liberer(c, self)                                  # Et libère la case.

func _rive_ouest() -> void:  # De l'autre côté du ruisseau : le coin calme (verger, ruches, ponton, secret).
	# 5. Le pont de bois LARGE (la route fait 2 cases) : rangées 15 et 16, centré sur le ruisseau.
	_pont(RANGEE_PONT, 2)
	# 2. La roue à aubes du moulin, dans le bief, contre le mur ouest du moulin.
	_poser("roue_a_aubes", Vector2i(11, 10), 0, true)
	# 6. Le ponton de pêche : il part de la rive ouest de l'étang.
	var bord := LARGEUR                                       # La première case d'eau de la rangée du ponton...
	for c in cases_eau:
		if c.y == RANGEE_PONTON and c.x < bord:
			bord = c.x                                        # ... la plus à gauche.
	var ponton := Decor.poser(self, "ponton", Vector2i(bord, RANGEE_PONTON + 1), 0, true)   # Le plancher (rangée 9) et ses pieux (rangée 10).
	if ponton:                                                # Les 3 cases du plancher : on y marche, même au-dessus de l'eau.
		for dx in 3:
			cases_pont[Vector2i(bord + dx, RANGEE_PONTON)] = true
		bout_du_ponton = Vector2i(bord + 2, RANGEE_PONTON)    # Le bout du ponton (Tobias y pêche).
		var etang := Decor.poser(self, "nenuphars", Vector2i(bord + 2, RANGEE_PONTON - 1), 0, true)   # Des nénuphars dans l'étang, au nord du ponton :
		etang.texte_perso = "L'étang du moulin. Des nénuphars, des libellules... et parfois l'éclair argenté d'un poisson."   # on regarde l'étang.
		# (Plus de torche au ponton : les torches sont réservées aux bâtiments de travail. Règle du 2026-12-06.)
	# Des nénuphars sur l'étang (toutes leurs 3 cases restent dans l'eau).
	for c in [Vector2i(9, 7), Vector2i(7, 11)]:
		Decor.poser(self, "nenuphars", c, 0, true)
	# Des roseaux au bord de l'eau (hors des pommiers et des pommes au sol).
	for c in [Vector2i(3, 7), Vector2i(12, 7), Vector2i(4, 12), Vector2i(11, 13), Vector2i(6, 19), Vector2i(11, 18), Vector2i(11, 20)]:
		_poser("quenouilles", c, 0)
	# 7. LE SECRET : une vieille pierre gravée de 7 glyphes, cachée derrière des buissons (on s'en approche par le nord).
	var pierre := _poser("menhir", Vector2i(1, 11), 0, true)
	pierre.texte_perso = "Une vieille pierre couverte de mousse. Sept signes y sont gravés, usés par le temps.\nQuand le vent passe dessus, on dirait qu'elle chante tout bas..."
	for c in [Vector2i(2, 11), Vector2i(2, 12), Vector2i(1, 12), Vector2i(2, 10)]:   # Les buissons qui la cachent.
		_poser("buisson_feuillu", c, 0, true)
	# 8. Les ruches (elles bourdonnent), bien dégagées des arbres de la forêt (laisse x = 4 libre pour monter au nord).
	for i in 3:
		_poser("ruche", [Vector2i(2, 13), Vector2i(3, 13), Vector2i(3, 14)][i], i, true)
	# 9. Le verger : des pommiers alignés (on les pose seulement sur l'herbe libre).
	for c in [Vector2i(2, 19), Vector2i(4, 20), Vector2i(2, 22), Vector2i(4, 23), Vector2i(2, 25), Vector2i(4, 26), Vector2i(6, 18)]:
		_poser("pommier", c, 0)
	_poser("caisse_legumes", Vector2i(5, 21), 6)              # Une caisse bien visible au-dessus du sac, hors des feuillages.
	_poser("sac", Vector2i(5, 22), 1)                         # Un sac de pommes cueillies.
	# 14. Le lavoir, au bord de l'eau (Pia y joue).
	var lavoir := _poser("lavoir", Vector2i(11, 22), 0, true)
	if lavoir:
		lavoir.texte_perso = "Le lavoir. L'eau est fraîche ; on y lave le linge du hameau. Quelqu'un y a oublié une petite barque en papier."


func _reperes() -> void:  # Ce qui aide à se repérer : panneau, grand chêne, barrière, lanternes.
	# 16. Le panneau : posé à la fin (son texte est calculé d'après la sortie). Sa place, à la fourche, est gardée.
	pris[PANNEAU] = true
	# 19. Le grand chêne isolé (Gilles fait la sieste dessous).
	_poser("chene", Vector2i(20, 15), 0, true)
	# 17. La barrière fermée vers les fermes isolées (plus tard).
	for piece in Decor.poser_ligne(self, "cloture", Vector2i(39, 20), Vector2i(39, 24)):
		if piece and piece.case_ancrage().y >= 21 and piece.case_ancrage().y <= 23:   # (les morceaux devant le chemin)
			piece.texte_perso = "La barrière est fermée. Un écriteau : « Fermes isolées — passage fermé jusqu'à la fin des moissons. »"
	_prendre(Rect2i(38, 20, 2, 5))
	# Les torches : seulement devant les bâtiments de travail (moulin, ferme, grange), allumées la nuit.
	for c in [Vector2i(13, 11), Vector2i(17, 11), Vector2i(30, 21), Vector2i(34, 21), Vector2i(36, 21)]:
		_poser("torche", c, 0, true)
	_poser("lampadaire", Vector2i(22, 6), 0, true)            # Un lampadaire devant la maison du meunier (la case 21, 7 est au banc).
	# Petits détails près des bâtiments.
	_poser("sacs", Vector2i(19, 11), 0, true)                 # Des sacs de farine qui attendent la charrette...
	_poser("sac", Vector2i(12, 13), 1)                        # ... un sac de grain ouvert (laisse 12, 11-12 libres vers la roue),
	_poser("tonneau", Vector2i(18, 12), 0)                    # ... un tonneau.
	_poser("banc", Vector2i(21, 7), 0)                        # Un banc devant la maison du meunier.
	_poser("bac_a_fleurs", Vector2i(27, 6), 1)                # Des fleurs près de sa porte.


# Forêt dense sur les bords (sauf à la sortie nord et devant la barrière). On ne peut pas y entrer.
func _foret() -> void:
	var libres := [Rect2i(17, 0, 6, 3), Rect2i(38, 20, 2, 5)]   # La sortie vers Valcreux, la barrière.
	for x in LARGEUR:
		for y in HAUTEUR:  # (chaque case de la carte)
			var c := Vector2i(x, y)
			# Épaisseur de la forêt qui ondule le long de chaque bord (fine au nord : les champs y touchent).
			var nord := 1.6 + 0.8 * sin(x * 0.5) + 0.5 * sin(x * 1.3)
			var ouest := 1.0 if (y >= 7 and y <= 14) else 2.0 + 0.7 * sin(y * 0.7)   # (fine le long de l'étang et du pont)
			var sud := 2.2 + 1.0 * sin(x * 0.6 + 2.0) if x < 21 else 1.9 + 0.5 * sin(x * 0.6 + 2.0)   # (plus fine derrière la cour de la ferme)
			var est := 2.0 + 0.6 * sin(y * 0.7)
			var dans := y < nord or x < ouest or y >= HAUTEUR - sud or x >= LARGEUR - est
			if not dans or cases_eau.has(c) or libres.any(func(r): return r.has_point(c)):
				continue                                      # Pas de forêt ici.
			if occupants.get(c) is Decor or occupants.get(c) is Maison or cases_chemin.get(c, 0) == 15:   # Un objet ou un vrai chemin : on n'y touche pas.
				continue
			occuper(c, self)                                  # Bloquée (la carte elle-même « occupe » la case).
			pris[c] = true
			if maisons_rects.any(func(r): return r.has_point(c)):   # Près d'un toit : seulement un petit buisson (un arbre passerait dans le toit).
				Decor.poser(self, "buisson_rond", c, 0)
			elif (x + y * 3) % 2 == 0 and hasard.randf() < 0.85:   # Un arbre une case sur deux...
				var arbre: String = ["chene", "sapin", "arbre_rond", "sapin", "chene", "jeune_arbre"][hasard.randi_range(0, 5)]
				Decor.poser(self, arbre, c, 0)
			elif hasard.randf() < 0.3:                        # ... sinon parfois un buisson.
				Decor.poser(self, ["buisson_rond", "buisson_feuillu"][hasard.randi_range(0, 1)], c, 0)
	# Des groupes d'arbres dans la zone (jamais un arbre tout seul au milieu de rien, sauf le grand chêne).
	var groupes := [
		[Vector2i(13, 2), Vector2i(12, 4), Vector2i(14, 1)],    # Entre le ruisseau et la route.
		[Vector2i(4, 4), Vector2i(1, 4), Vector2i(5, 2), Vector2i(6, 5)],        # Le coin nord-ouest, au-dessus de l'étang.
		[Vector2i(37, 8), Vector2i(38, 10), Vector2i(37, 15)],                    # Au bout du chemin des champs.
	]
	for g in groupes:
		for c in g:
			_poser(["chene", "jeune_arbre", "arbre_rond", "pommier"][hasard.randi_range(0, 3)], c, 0)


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
	for x in LARGEUR:
		for y in HAUTEUR:  # (chaque case de la carte)
			var c := Vector2i(x, y)
			if pris.has(c):                                   # Déjà utilisée : rien.
				continue
			var r := hasard.randf()                           # Un tirage au sort...
			if r < 0.06:                                      # ... des fleurs,
				_poser(fleurs[hasard.randi_range(0, fleurs.size() - 1)], c)
			elif r < 0.09:                                    # ... de hautes herbes en touffes denses,
				_poser_touffe_herbe_haute(c)                  # on groupe plusieurs cases voisines serrées.
			elif r < 0.10:                                    # ... des cailloux,
				_poser("cailloux", c)
			elif r < 0.105:                                   # ... un rocher, des champignons, une souche.
				_poser(["rocher", "champignons", "souche_petite"][hasard.randi_range(0, 2)], c)
	# Les cases d'eau bloquent (sauf le tablier du pont et le plancher du ponton).
	for c in cases_eau:
		if not cases_pont.has(c):
			occuper(c, self)


# ------------------------------------------------------------------ 4. LES SORTIES

func _sorties() -> void:  # Le chemin du nord ramène à Valcreux (mêmes colonnes que la sortie sud du village).
	var s := Sortie.new()                                     # Une nouvelle sortie...
	s.name = "VersValcreux"                                   # ... son nom,
	s.cases = Rect2i(17, 0, 6, 1)                             # ... le haut du chemin (x 17 à 22),
	s.zone_cible = VALCREUX                                   # ... vers le village,
	s.case_arrivee = Vector2i(19, 62)                         # ... on arrive juste au-dessus de la sortie sud de Valcreux,
	s.regard_arrivee = Vector2i.UP                            # ... en regardant vers le village,
	s.nom_destination = "Valcreux"                            # ... (bandeau : « → Valcreux [E] »).
	add_child(s)                                              # Ajoutée.


# ------------------------------------------------------------------ 5. LES HABITANTS

# Pia (rôle : la fille du meunier, curieuse) et deux figurants (une phrase chacun) : Gilles et le vieux Tobias.
# Bertrand est dans son moulin et Margot Gaudin dans sa ferme (voir les intérieurs).
# Chacun suit son EMPLOI DU TEMPS (voir horaire.gd) : [heure, lieu (case ou nom de maison), action].
const LAVOIR := Vector2i(12, 23)              # À côté du lavoir : Pia y joue avec sa barque en papier.
const SOUS_LE_CHENE := Vector2i(21, 16)       # Sous le grand chêne (devant le feuillage pour rester visible) : la sieste de Gilles.
const BORD_DU_CHAMP := Vector2i(26, 12)       # Au bord du champ des Gaudin : Gilles y arrache les mauvaises herbes (le matin).
const HORAIRE_PIA := [
	[0.0, "MaisonMeunier", "dormir"],         # La nuit : elle dort chez son père.
	[7.5, LAVOIR, "aller"],                   # 7 h 30 : au lavoir.
	[12.0, "MaisonMeunier", "entrer"],        # Midi : elle rentre manger.
	[13.0, LAVOIR, "aller"],                  # 13 h : de nouveau au lavoir.
	[18.5, "MaisonMeunier", "entrer"],        # 18 h 30 : elle rentre.
	[20.5, "MaisonMeunier", "dormir"],        # 20 h 30 : au lit.
]
const HORAIRE_GILLES := [
	[0.0, "Grange", "dormir"],                # La nuit : le valet de ferme dort dans la grange, sur le foin.
	[6.0, BORD_DU_CHAMP, "aller"],            # 6 h : il désherbe (un peu).
	[11.0, SOUS_LE_CHENE, "aller"],           # 11 h : la sieste sous le chêne... jusqu'au soir (Margot n'est pas contente).
	[18.0, "Ferme", "entrer"],                # 18 h : la soupe chez les Gaudin.
	[20.5, "Grange", "dormir"],               # 20 h 30 : au lit, dans le foin.
]
var horaire_tobias := [                       # (une variable : le bout du ponton n'est connu qu'une fois la carte construite)
	[0.0, "MaisonMeunier", "dormir"],         # La nuit : le vieux Tobias loge chez Bertrand, son vieil ami.
	[6.0, Vector2i.ZERO, "aller"],            # 6 h : il pêche au bout du ponton (la case est remplie dans _habitants).
	[18.0, "MaisonMeunier", "entrer"],        # 18 h : il rentre.
	[21.0, "MaisonMeunier", "dormir"],        # 21 h : au lit.
]


func _habitants() -> void:
	horaire_tobias[1][1] = bout_du_ponton                     # Tobias pêche au bout du ponton.
	var liste := [
		# [dessin, nom, case, répliques, regard, horaire, répliques du soir]
		["sana", "Pia", LAVOIR, ["Bonjour ! Moi, c'est Pia. Mon papa, c'est Bertrand, le meunier.", "Dis... est-ce que le ciel peut se refendre ? Le vieux Tobias dit que ça arrive, des fois.", "Tu as vu l'épouvantail des Gaudin ? Il a un chapeau tout neuf. Je crois bien que c'est celui de Léna !"], Vector2i.LEFT, HORAIRE_PIA,
			["Papa m'appelle pour la soupe ! Bonne nuit !"]],
		["homme", "Gilles", SOUS_LE_CHENE, ["Zzz... Hein ? Non, je ne dors pas... je surveille le chêne. Zzz..."], Vector2i.DOWN, HORAIRE_GILLES,
			["Bâille... La journée a été rude. Enfin, je crois."]],
		["aldric", "Le vieux Tobias", bout_du_ponton, ["Par grand vent, certaines pierres chantent, petit. Il y en a une pas loin d'ici... cachée derrière les buissons."], Vector2i.RIGHT, horaire_tobias,
			["Il se fait tard, petit. Les poissons dorment, et toi aussi tu devrais."]],
	]
	for h in liste:
		var place: Vector2i = h[2]                            # Sa case (là où il travaille).
		var pnj := Pnj.new()                                  # Un nouvel habitant...
		pnj.name = h[1]                                       # ... son nom (pour le retrouver),
		pnj.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % h[0]   # ... son apparence,
		pnj.nom_affiche = h[1]                                # ... le nom affiché,
		pnj.se_promene = false                                # ... il ne se promène pas au hasard,
		pnj.repliques.assign(h[3])                            # ... ce qu'il dit,
		pnj.regard = h[4]                                     # ... où il regarde,
		pnj.horaire = (h[5] as Array).duplicate(true)         # ... son emploi du temps,
		pnj.repliques_soir.assign(h[6])                       # ... ce qu'il dit le soir,
		var chez_lui := get_node_or_null(str(pnj.horaire[0][1])) as Maison   # Sa maison : il est posé devant sa porte,
		if chez_lui:                                          # puis son horaire le place (au travail, ou chez lui).
			place = chez_lui.case_porte()
		pnj.position = Vector2(place) * Personnage.TAILLE_CASE   # ... posé.
		if h[1] == "Gilles":                                  # Gilles « surveille le chêne »... en dormant :
			pnj.emotes_caractere.assign(["💤"])               #   des « Z » au-dessus de sa tête pendant sa sieste,
			pnj.intervalle_emotes = 9.0                       #   assez souvent (il ronfle !).
		add_child(pnj)                                        # Ajouté.


# Le pont de bois sur la rangée "y" : il enjambe toute la largeur du ruisseau (voir monde/pont.gd).
# Règle (2026-12-05) : pont LARGE (2 rangées) sur une route large. La route passe en 16,5 : tablier sur les rangées 15 et 16.
func _pont(y: int, nb_rangees := 1) -> void:
	var xs := []                                              # Les colonnes d'eau sous le pont (et juste autour).
	for c in cases_eau:
		if c.y >= y - 1 and c.y <= y + nb_rangees:
			xs.append(c.x)
	if xs.is_empty():
		return
	var pont := Pont.poser(self, y, xs.min() - 1, xs.max() + 1, nb_rangees)   # Une case de terre ferme de chaque côté : centré.
	for c in pont.cases_tablier():
		cases_pont[c] = true                                  # Le tablier : on y marche.
		pris[c] = true
	for c in pont.cases_rambardes():
		pris[c] = true                                        # (rien sous les rambardes)


# ------------------------------------------------------------------ 6. LE PANNEAU ET LES ANIMAUX

# Le panneau de la fourche : la sortie vers Valcreux, et les lieux importants des champs.
func _panneau() -> void:
	PanneauDirection.poser(self, PANNEAU, [
		["Moulin de Bertrand", Vector2(15, 11)],              # La porte du moulin.
		["Champs de blé", Vector2(34.5, 3.5)],                # Le grand champ de blé du nord.
		["Ferme des Gaudin", Vector2(32, 21)],                # La porte de la ferme.
	], 1)


# Les animaux (voir monde/animal.gd) : 2 poules et le coq dans l'enclos, une poule échappée, des moineaux au verger,
# et les cochons des Gaudin dans leur porcherie.
func _animaux() -> void:
	var dedans := Rect2i(22, 24, 4, 2)                        # L'intérieur de l'enclos (x 22 à 25, y 24 et 25 : hors clôture haute, poulailler et sapin).
	Animal.placer(self, "poule", Vector2i(22, 24), dedans)    # (La case 24, 25 reste libre devant le portail.)
	Animal.placer(self, "poule", Vector2i(25, 24), dedans)
	Animal.placer(self, "coq", Vector2i(22, 25), dedans)      # Le coq, au sud-ouest de l'enclos (dégagé du poulailler et du portail).
	Animal.placer(self, "poule", Vector2i(18, 21), Rect2i(18, 20, 2, 2))   # La poule échappée, près du champ de citrouilles (hors clôtures).
	for c in [Vector2i(25, 17), Vector2i(26, 16), Vector2i(27, 17)]:       # Trois moineaux sur le pré sec entre épouvantail et choux (hors arbres et eau).
		Animal.placer(self, "oiseau", c, Rect2i(25, 16, 3, 3))
	# Les cochons des Gaudin dans leur porcherie (zone de promenade x 14 à 17, y 25 et 26 : hors clôture du haut et mangeoire).
	var dedans_porcherie := Rect2i(14, 25, 4, 2)
	Animal.placer(self, "cochon", Vector2i(14, 26), dedans_porcherie)    # Un gros cochon...
	Animal.placer(self, "cochon", Vector2i(17, 26), dedans_porcherie)    # ... un autre...
	Animal.placer(self, "porcelet", Vector2i(15, 25), dedans_porcherie)  # ... et un porcelet.
