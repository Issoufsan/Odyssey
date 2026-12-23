# valcreux.gd : le village de départ, Valcreux (version resserrée et marché central, choix C du 22/12).
# La carte est construite par le code, dans l'ordre :
#   1. le sol (herbe, herbe haute, chemins de terre aux bords naturels, ruisseau et mare) avec le peintre de terrain ;
#   2. les maisons (maison.gd) resserrées autour de la place + nouveaux bâtiments de village ;
#   3. les décors (decor.gd) + marché serré (petits étals bazar_marche et fontaine) ;
#   4. la forêt tout autour ;
#   5. les sorties (inchangées).
# Toutes les positions sont en CASES (1 case = 32 px). Le hasard a une graine fixe : la carte est toujours la même.

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC du sol et de l'eau.
const LARGEUR := 84                                                # Largeur de la carte en cases (inchangée).
const HAUTEUR := 64                                                # Hauteur de la carte en cases (inchangée).
const PLACE := Vector2(32, 22)                                     # Le centre de la place du marché (la fontaine).
const IMG_ETAL_NS_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-blue.png"     # Petit étal bleu horizontal.
const IMG_ETAL_NS_ROUGE := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ns-red.png"     # Petit étal rouge horizontal.
const IMG_ETAL_EW_BLEU := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ew-blue.png"     # Petit étal bleu latéral.
const IMG_ETAL_EW_ROUGE := "res://assets/graphismes/lpc/ville/bazar_marche/PNG/32x32/bazaar_table-ew-red.png"     # Petit étal rouge latéral.
const IMG_FONTAINE := "res://assets/graphismes/lpc/ville/fontaine_sharm/WaterFountain.png"                        # Planche animée de la fontaine.
# LES LAMPES (règle : le long de la grand-rue côté nord toutes les 9 cases, sur la place et aux accès).
const LAMPES_ROUTE := [Vector2i(34, 19), Vector2i(43, 19), Vector2i(52, 19), Vector2i(61, 19), Vector2i(70, 19)]   # Grand-rue : x = 34..70 (écart 9).
const AUTRES_LAMPES := [Vector2i(20, 20), Vector2i(39, 25), Vector2i(9, 17), Vector2i(37, 34), Vector2i(42, 44)]   # Place (ouest décalé, est), Aldren (décalé), artisans, sud.
# LES PANNEAUX DE DIRECTION : leur texte est calculé (voir panneau_direction.gd).
const PANNEAUX := [Vector2i(23, 22), Vector2i(33, 5), Vector2i(76, 19), Vector2i(23, 57)]   # Place, sortie nord, sortie est, sortie sud.

var hasard := RandomNumberGenerator.new()   # Le hasard à graine fixe pour que la carte reste identique.
var pris := {}                              # Les cases déjà utilisées (chemin, eau, maison, décor).
var cases_eau: Array[Vector2i] = []         # Les cases d'eau (bloquées, sauf sous le pont).
var cases_chemin := {}                      # Les cases de chemin (case -> masque des coins).
var cases_pont := {}                        # Les cases d'eau où l'on marche (sur un pont).
var caisses: Array[ObjetMobile] = []        # Les caisses à pousser de l'énigme (pour les tests).
var portables: Array[ObjetMobile] = []      # Les objets portables posés dans le village (pour les tests).
var coffre_enigme: Rangement                # Le petit coffre caché derrière les caisses de l'énigme.


# Petit objet de marché local (étal bazar_marche ou fontaine animée) posé sans modifier les blocs communs.
class ElementMarche extends Node2D:
	const ALPHA_TRANSPARENT := 0.45         # Opacité quand le héros passe derrière la toile ou le haut.
	var dessin: Sprite2D                    # Le sprite affiché pour cet élément.
	var images: Array[Rect2] = []           # Les rectangles d'animation éventuels (ex : eau de la fontaine).
	var vitesse := 3.0                      # Cadence d'animation en images par seconde.
	var _temps := 0.0                       # Temps accumulé pour l'animation.
	var _image := 0                         # Indice de l'image en cours.

	# Anime l'eau de la fontaine lorsque plusieurs cadres sont fournis.
	func _process(delta: float) -> void:
		if images.size() <= 1 or dessin == null:              # Pas d'animation si une seule image :
			set_process(false)                                #   on s'endort.
			return
		_temps += delta                                       # Ajoute le temps écoulé.
		var duree := 1.0 / vitesse                            # Durée d'un cadre.
		while _temps >= duree:                                # Passe au cadre suivant si besoin :
			_temps -= duree
			_image = (_image + 1) % images.size()
			dessin.region_rect = images[_image]

	# Rend l'élément un peu transparent si le héros passe juste derrière son dessin.
	func maj_transparence(position_heros: Vector2) -> void:
		if dessin == null:                                    # Rien à ajuster sans sprite.
			return
		var cache := false                                    # Vrai si le héros est caché derrière.
		if position_heros.y < global_position.y:              # Héros plus haut que la ligne du sol :
			var r := dessin.get_global_transform() * dessin.get_rect()   # Rectangle du sprite dans le monde.
			var corps := Rect2(position_heros + Vector2(-12, -40), Vector2(24, 52))   # Corps du héros.
			cache = corps.intersects(r)                       # Cache si le corps recouvre le sprite.
		dessin.self_modulate.a = ALPHA_TRANSPARENT if cache else 1.0   # Applique la transparence voulue.


func _init() -> void:
	nom_de_la_zone = "Valcreux"                               # Nom de la zone affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                          # Les calques attendus par zone.gd.
		var couche := TileMapLayer.new()                      # Crée un calque de tuiles.
		couche.name = nom                                     # Nomme le calque.
		couche.tile_set = TUILES                              # Attache les tuiles extérieures.
		add_child(couche)                                     # Ajoute le calque à la carte.


func _ready() -> void:
	ombres = true                                             # Ombres actives suivant l'heure.
	meteo = "village"                                         # Météo et saison du village.
	hasard.seed = 2026                                        # Graine fixe pour reproduire exactement la carte.
	_sol()                                                    # Peint l'herbe, les chemins, le ruisseau et la mare.
	super()                                                   # Initialise zone.gd (Y-sort, ombres, météo).
	_maisons()                                                # Pose toutes les maisons resserrées + nouveaux bâtiments.
	_place_et_rues()                                          # Pose la fontaine, les petits étals, bancs, lampes et panneaux.
	_coins_de_vie()                                           # Pose les décors de métiers, jardins, enclos et pont.
	_foret()                                                  # Ferme les bords de la carte par la forêt dense.
	_village_vivant()                                         # Ajoute outils, bois, linge et pots fleuris.
	_remplir_quartiers()                                      # Remplit vergers, champs clos, bosquets et abords de la mare.
	_fermer_raccourcis()                                      # Ferme les raccourcis entre rues avec haies, clôtures et herbes denses.
	_enigme_et_objets_mobiles()                               # Pose l'énigme derrière la boulangerie et 3 objets portables.
	_herbe_et_fleurs()                                        # Parsemer fleurs, herbes hautes et détails au sol.
	_sorties()                                                # Pose les 4 sorties vers les cartes voisines.
	_panneaux()                                               # Pose les panneaux de direction calculés.
	_villageois()                                             # Ajoute les 12 villageois et leur emploi du temps.
	_animaux()                                                # Ajoute les moutons, volailles, porcelet, chat et moineaux.
	bloquer_pointes_d_eau(cases_pont.keys() + cases_chemin.keys())   # Bloque les pointes d'eau hors passages.
	add_child(Flaques.new())                                  # Ajoute les flaques après la pluie.


# ------------------------------------------------------------------ 1. LE SOL

func _couche(nom: String, z: int) -> TileMapLayer:
	var couche := TileMapLayer.new()                          # Crée un calque supplémentaire.
	couche.name = nom                                         # Lui donne un nom unique.
	couche.tile_set = TUILES                                  # Utilise le jeu de tuiles extérieur.
	couche.z_index = z                                        # Place ce calque sous les personnages.
	add_child(couche)                                         # L'ajoute à la carte.
	return couche                                             # Renvoie le calque prêt.


func _sol() -> void:
	var sol: TileMapLayer = $Sol                              # Calque de base pour l'herbe.
	for x in LARGEUR:                                         # Remplit toute la carte d'herbe.
		for y in HAUTEUR:
			var t := Vector2i(22, 3)                          # Tuile d'herbe unie.
			var r := hasard.randf()                           # Tirage pour varier quelques brins.
			if r < 0.10:                                      # Une case sur dix reçoit une variante d'herbe.
				t = Vector2i(21 + hasard.randi_range(0, 2), 5)
			sol.set_cell(Vector2i(x, y), 0, t)                # Pose la tuile d'herbe.
	# Herbe haute (plus foncée) : dans les bosquets, vergers et près de la mare.
	var herbe := {}                                           # Dictionnaire des cases d'herbe haute peinte au sol.
	for t in [[Vector2(6, 32), Vector2(4, 3)], [Vector2(70, 34), Vector2(5, 3)], [Vector2(38, 7), Vector2(4, 2)], [Vector2(20, 44), Vector2(3, 2)], [Vector2(70, 9), Vector2(5, 3)], [Vector2(71, 51), Vector2(5, 4)], [Vector2(27, 56), Vector2(4, 3)]]:
		Terrain.tache(herbe, t[0], t[1], hasard.randi_range(0, 9))
	Terrain.peindre(_couche("HerbeHaute", -10), herbe, Terrain.HERBE_HAUTE)
	# Les chemins de terre (rues praticables de 3 cases au moins autour du village resserré).
	var terre := {}                                           # Dictionnaire des coins de terre.
	Terrain.tache(terre, PLACE, Vector2(7.5, 4.5), 1)         # Grande place centrale pavée de terre battue.
	Terrain.chemin(terre, Terrain.courbe(Vector2(29, 20), Vector2(29, 13), Vector2(30, 6), Vector2(30, 0)), 2.4)   # Nord : vers La Lisière.
	Terrain.chemin(terre, [Vector2(32, 22), Vector2(46, 22), Vector2(60, 22), Vector2(72, 21.5), Vector2(84, 20.5)], 2.6)   # Grand-rue vers la sortie est.
	Terrain.chemin(terre, Terrain.courbe(Vector2(28, 24), Vector2(28, 32), Vector2(24, 38), Vector2(23.5, 46)), 2.4)   # Sud : descend entre échoppe et forge.
	Terrain.chemin(terre, Terrain.courbe(Vector2(23.5, 46), Vector2(21.5, 52), Vector2(20, 58), Vector2(19.5, 64), 16), 2.6)   # Prolongement vers Champs et moulin.
	Terrain.chemin(terre, Terrain.courbe(Vector2(24, 21), Vector2(20, 19), Vector2(18, 16), Vector2(16, 15.5)), 2.0)   # Ouest : relie la place au pont d'Aldren.
	Terrain.chemin(terre, [Vector2(16, 15.5), Vector2(6, 15.5)], 2.0)   # Tout droit sur le pont (rangées 14-15).
	Terrain.chemin(terre, [Vector2(6, 16.2), Vector2(2.0, 16.2), Vector2(0, 15.0)], 1.8)   # Sentier ouest vers la forêt calme.
	Terrain.chemin(terre, [Vector2(48.5, 22), Vector2(48.5, 10), Vector2(53, 10)], 1.8)   # Allée entre auberge et chapelle vers le cimetière.
	Terrain.chemin(terre, [Vector2(38.5, 22), Vector2(38.5, 33.5)], 1.8)   # Rue transversale est de la forge.
	Terrain.chemin(terre, [Vector2(22, 33.5), Vector2(65.5, 33.5)], 1.8)   # Rue des artisans (échoppe, forge, guérisseuse, Sana, Léna).
	Terrain.chemin(terre, [Vector2(65.5, 22), Vector2(65.5, 45)], 2.0)     # Avenue est longeant le village condensé.
	Terrain.chemin(terre, [Vector2(19, 41), Vector2(23.5, 45)], 1.8)       # Accès au lavoir depuis la route du sud.
	Terrain.chemin(terre, [Vector2(23.5, 45), Vector2(65.5, 45)], 2.0)     # Grande rue du sud (doyen, Bram, Roland, Joren, grange).
	Terrain.chemin(terre, [Vector2(56.5, 45), Vector2(56.5, 53), Vector2(49, 53)], 1.8)   # Chemin de l'étable entre Joren et la grange.
	Terrain.chemin(terre, [Vector2(49, 53), Vector2(47, 56), Vector2(38, 56)], 1.6)       # Prolongement vers le portail des moutons.
	# Le ruisseau (inchangé) et la nouvelle mare paisible au sud.
	var eau := {}                                             # Dictionnaire des coins d'eau.
	var lit := Terrain.courbe(Vector2(14, -1), Vector2(10.5, 14), Vector2(17, 27), Vector2(11.5, 45))   # Partie nord et centre du ruisseau.
	lit += Terrain.courbe(Vector2(11.5, 45), Vector2(8.5, 52), Vector2(12.5, 58), Vector2(9.5, 65), 16) # Suite du ruisseau jusqu'au bord sud.
	Terrain.chemin(eau, lit, 3.2)                             # Largeur du ruisseau inchangée.
	Terrain.tache(eau, Vector2(28, 53), Vector2(2.6, 1.8), 3) # Nouvelle mare au sud-ouest de l'enclos à moutons.
	for p in eau.keys():                                      # Le chemin s'arrête au bord de l'eau (le pont couvre la jonction).
		terre.erase(p)
	var masques_terre := Terrain.peindre(_couche("Terre", -10), terre, Terrain.TERRE)   # Peint la terre.
	for c in masques_terre:
		cases_chemin[c] = masques_terre[c]                    # Enregistre le masque de terre (15 = plein).
		pris[c] = true                                        # Marque la case comme utilisée pour éviter l'herbe dessus.
	var calque_eau: TileMapLayer = _couche("Eau", -10)        # Calque de tuiles de l'eau.
	var masques_eau: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # Peint le ruisseau et la mare.
	Terrain.animer_eau(calque_eau)                            # Active l'animation du courant.
	cases_eau = Terrain.cases_couvertes(masques_eau, 2)       # Liste les cases d'eau bloquantes.
	for c in masques_eau:
		pris[c] = true                                        # Réserve toutes les cases d'eau et de berge.


# ------------------------------------------------------------------ 2. LES MAISONS

# Pose une maison. (x, bas) = coin bas-gauche du mur ; la porte donne sur la case (x + porte, bas).
func _maison(x: int, bas: int, largeur: int, porte: int, reglages := {}) -> Maison:
	var m := Maison.new()                                     # Crée un nœud Maison.
	m.largeur = largeur                                       # Largeur du mur en cases.
	m.porte_colonne = porte                                   # Colonne de la porte (depuis la gauche).
	m.fenetres.assign(reglages.get("fenetres", _fenetres_auto(largeur, porte)))   # Fenêtres auto ou choisies.
	m.style_mur = reglages.get("mur", ["jaune", "blanc", "blanc", "pierre"][hasard.randi_range(0, 3)])   # Couleur du mur.
	m.style_toit = reglages.get("toit", ["chaume", "chaume_brun"][hasard.randi_range(0, 1)])             # Couleur du chaume.
	m.style_porte = reglages.get("porte", ["rustique", "planches"][hasard.randi_range(0, 1)])            # Modèle de porte.
	m.a_pignon = reglages.get("pignon", largeur >= 5 and hasard.randf() < 0.6)                           # Pignon au-dessus de la porte.
	m.a_cheminee = reglages.get("cheminee", true)             # Cheminée sur le toit.
	m.a_enseigne = reglages.has("enseigne")                   # Affiche une enseigne si précisée.
	m.enseigne = reglages.get("enseigne", "vide")             # Motif de l'enseigne.
	m.porte_ouvrable = reglages.get("entrer", false)          # Porte ouvrable vers un intérieur.
	m.interieur = reglages.get("interieur", "")               # Scène d'intérieur liée.
	m.nom_lieu = reglages.get("nom", "")                      # Nom affiché devant la porte.
	if reglages.has("ferme"):                                 # Message personnalisé si porte fermée.
		m.texte_porte_fermee = reglages["ferme"]
	if reglages.has("noeud"):                                 # Nom du nœud utilisé par horaires_valcreux.gd.
		m.name = reglages["noeud"]
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE     # Place la maison sur la grille.
	add_child(m)                                              # Ajoute la maison à la carte.
	for dx in range(-1, largeur + 1):                         # Réserve l'emprise du mur, du toit et le tour immédiat.
		for dy in range(-6, 1):
			pris[Vector2i(x + dx, bas + dy)] = true
	var p := m.case_porte()                                   # Case juste devant la porte.
	for dx in range(-1, 2):                                   # Garde un dégagement de 3 x 2 cases devant chaque porte.
		for dy in range(1, 3):
			pris[p + Vector2i(dx, dy)] = true
	return m                                                  # Renvoie la maison créée.


# Des fenêtres de chaque côté de la porte (une case sur deux).
func _fenetres_auto(largeur: int, porte: int) -> Array[int]:
	var liste: Array[int] = []                                # Colonnes recevant une fenêtre.
	for c in largeur:
		if abs(c - porte) >= 2 and c % 2 == porte % 2:        # Évite de coller une fenêtre à la porte.
			liste.append(c)
	if liste.is_empty() and largeur > 2:                      # Met au moins une fenêtre sur une petite maison.
		liste.append(0 if porte > 0 else largeur - 1)
	return liste


func _maisons() -> void:
	# 1. Maison de Maître Aldren, à l'écart, à l'ouest après le pont.
	_maison(3, 15, 6, 3, {"noeud": "MaisonAldren", "mur": "pierre", "toit": "chaume_brun", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn", "nom": "Chez Maître Aldren", "pignon": true})
	# 2. Rang NORD autour de la place et de la grand-rue (3 à 4 cases entre maisons voisines).
	_maison(22, 16, 5, 2, {"noeud": "Boulangerie", "mur": "jaune", "enseigne": "boulangerie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/boulangerie.tscn", "nom": "Boulangerie de Mère Odile"})
	_maison(31, 16, 6, 3, {"noeud": "MaisonCommune", "mur": "pierre", "toit": "chaume_brun", "pignon": true, "nom": "Maison commune", "ferme": "La maison commune de Valcreux. Les portes du conseil sont closes pour l'instant."})
	_maison(40, 17, 7, 2, {"noeud": "Auberge", "mur": "blanc", "toit": "chaume", "enseigne": "auberge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/auberge.tscn", "nom": "Auberge « La Lanterne Basse »", "pignon": true, "porte": "vitree"})
	_maison(51, 16, 5, 2, {"noeud": "Chapelle", "mur": "pierre", "toit": "chaume_brun", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/chapelle.tscn", "nom": "Chapelle de l'Aube", "pignon": true, "cheminee": false})
	_maison(60, 17, 4, 2, {"noeud": "MaisonMira", "mur": "jaune"})   # Chez Mira.
	# 3. Rang CENTRE-SUD autour du bas du marché et de la rue des artisans (4 à 5 cases d'écart).
	_maison(21, 32, 5, 2, {"noeud": "Echoppe", "mur": "blanc", "enseigne": "poterie", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/echoppe.tscn", "nom": "Échoppe de Tessa"})
	_maison(31, 32, 6, 2, {"noeud": "Forge", "mur": "pierre", "enseigne": "forge", "entrer": true, "interieur": "res://jeu/cartes/valcreux/interieurs/forge.tscn", "nom": "Forge de Brunn"})
	_maison(41, 32, 4, 2, {"noeud": "MaisonGuerisseuse", "mur": "blanc", "toit": "chaume", "enseigne": "potions", "nom": "Maison de la guérisseuse", "ferme": "Ça sent la sauge et le miel derrière la porte. Personne ne répond."})
	_maison(50, 32, 4, 1, {"noeud": "MaisonSana", "mur": "jaune"})   # Chez Sana.
	_maison(58, 32, 4, 2, {"noeud": "MaisonLena", "mur": "blanc"})   # Chez Léna.
	# 4. Quartier SUD : lavoir au bord de la rivière, maisons serrées, grange et étable.
	_maison(17, 41, 4, 2, {"noeud": "Lavoir", "mur": "pierre", "toit": "chaume_brun", "cheminee": false, "porte": "planches", "nom": "Lavoir du village", "ferme": "Le lavoir couvert. La remise à baquets est fermée à clé."})
	_maison(26, 43, 5, 2, {"noeud": "MaisonDoyen", "mur": "blanc", "toit": "chaume_brun", "pignon": true})
	_maison(35, 43, 4, 1, {"noeud": "MaisonBram", "mur": "jaune"})   # Chez Bram.
	_maison(43, 43, 4, 2, {"noeud": "MaisonRoland", "mur": "blanc"}) # Chez Roland.
	_maison(51, 43, 4, 1, {"noeud": "MaisonJoren", "mur": "jaune"})  # Chez les parents de Joren.
	_maison(59, 43, 5, 2, {"noeud": "Grange", "mur": "pierre", "toit": "chaume_brun", "cheminee": false, "porte": "planches", "fenetres": [], "nom": "Grange du village", "ferme": "La grande porte de la grange est verrouillée. Ça sent le foin sec."})
	_maison(47, 52, 5, 2, {"noeud": "Etable", "mur": "pierre", "toit": "chaume_brun", "cheminee": false, "porte": "planches", "nom": "Étable", "ferme": "L'étable est fermée au loquet. On entend souffler les bêtes dedans."})


# ------------------------------------------------------------------ 3. LES DÉCORS

# Pose un décor si sa case est libre (sinon ne fait rien). Renvoie le décor ou null.
func _poser(nom: String, c: Vector2i, variante := -1, force := false) -> Decor:
	if not force and (pris.has(c) or not bords_en_cases().has_point(c)):   # Refuse si réservé ou hors carte.
		return null
	var fiche: Dictionary = CatalogueDecors.DECORS[nom]       # Fiche du décor dans le catalogue.
	if variante < 0:                                          # Variante au hasard si non imposée.
		variante = hasard.randi_range(0, 0 if fiche.get("melange", false) else fiche.get("variantes", []).size())
	var d := Decor.poser(self, nom, c, variante)              # Decor.poser refuse un objet sur un autre.
	if d == null:                                             # Place déjà prise par un autre objet :
		return null
	for cc in d.cases_couvertes():                            # Marque toutes ses cases dans pris.
		pris[cc] = true
	return d                                                  # Renvoie le décor posé.


# Pose un petit étal bazar_marche ou la fontaine sur 2x2 cases si libres.
func _poser_marche(chemin_img: String, region: Rect2, c: Vector2i, cases_rel: Array[Vector2i], images_anim: Array[Rect2] = []) -> ElementMarche:
	for f in cases_rel:                                       # Vérifie que chaque case d'emprise est libre.
		var cc := c + f
		if not est_libre(cc) or cases_eau.has(cc):            # Ne pose jamais sur un mur, l'eau ou un autre objet.
			return null
	var elem := ElementMarche.new()                           # Crée le nœud de marché.
	elem.position = Vector2(c.x * 32, (c.y + 1) * 32)         # Même ancrage bas-gauche que Decor.
	var sp := Sprite2D.new()                                  # Sprite du petit étal ou de la fontaine.
	sp.texture = load(chemin_img)                             # Charge la planche déjà présente dans assets/.
	sp.region_enabled = true                                  # Découpe uniquement le cadre utile.
	sp.region_rect = region                                   # Rectangle du premier cadre.
	sp.centered = false                                       # Placé depuis son coin haut-gauche.
	sp.position = Vector2(0, -region.size.y)                  # Bas du dessin aligné sur la ligne du sol.
	elem.add_child(sp)                                        # Ajoute le sprite au nœud.
	elem.dessin = sp                                          # Enregistre le sprite pour transparence/animation.
	if images_anim.size() > 1:                                # Active l'animation si plusieurs cadres (fontaine).
		elem.images = images_anim
		elem.set_process(true)
	else:
		elem.set_process(false)                               # Pas d'animation pour les étals fixes.
	add_child(elem)                                           # Ajoute à la carte.
	for f in cases_rel:                                       # Bloque les cases d'emprise et les marque prises.
		var cc := c + f
		occuper(cc, elem)
		pris[cc] = true
	return elem                                               # Renvoie l'élément créé.


func _place_et_rues() -> void:
	var carre: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(1, -1)]   # Emprise 2 x 2 cases.
	# Fontaine animée au centre de la place (assets/graphismes/lpc/ville/fontaine_sharm/WaterFountain.png).
	_poser_marche(IMG_FONTAINE, Rect2(0, 0, 64, 96), Vector2i(31, 22), carre, [Rect2(0, 0, 64, 96), Rect2(64, 0, 64, 96)])
	# Cinq petits étals serrés du pack bazar_marche autour de la fontaine (remplacent les 2 gros étals).
	_poser_marche(IMG_ETAL_NS_BLEU, Rect2(0, 0, 64, 64), Vector2i(25, 20), carre)     # Étal nord-ouest (bleu).
	_poser_marche(IMG_ETAL_NS_ROUGE, Rect2(0, 0, 64, 64), Vector2i(36, 20), carre)    # Étal nord-est (rouge, Mira).
	_poser_marche(IMG_ETAL_EW_BLEU, Rect2(0, 0, 64, 96), Vector2i(23, 25), carre)     # Étal sud-ouest (bleu, face à l'est).
	_poser_marche(IMG_ETAL_EW_ROUGE, Rect2(64, 0, 64, 96), Vector2i(37, 25), carre)   # Étal sud-est (rouge, face à l'ouest).
	_poser_marche(IMG_ETAL_NS_ROUGE, Rect2(0, 0, 64, 64), Vector2i(31, 26), carre)    # Étal sud-centre (rouge, Bram ; hors x 27-28).
	# Caisses et tonneaux serrés contre les 5 petits étals du marché (jamais sur x = 27..28 ni sur les rues).
	_poser("caisse_legumes", Vector2i(24, 20), 0, true)       # Légumes contre l'étal nord-ouest.
	_poser("tonneau", Vector2i(24, 21), 0, true)              # Tonneau devant l'étal nord-ouest.
	_poser("caisse_legumes", Vector2i(38, 20), 2, true)       # Légumes contre l'étal nord-est.
	_poser("tonneau", Vector2i(38, 21), 0, true)              # Tonneau devant l'étal nord-est.
	_poser("caisse_legumes", Vector2i(23, 26), 1, true)       # Légumes sous l'étal sud-ouest.
	_poser("sacs", Vector2i(24, 26), 0, true)                 # Sacs sous l'étal sud-ouest (cases 24-25).
	_poser("caisse_legumes", Vector2i(33, 26), 4, true)       # Tomates contre l'étal sud-centre.
	_poser("tonneau", Vector2i(34, 26), 0, true)              # Tonneau à côté de l'étal sud-centre.
	_poser("caisse", Vector2i(37, 26), 0, true)               # Caisse sous l'étal sud-est.
	_poser("tonneau", Vector2i(38, 26), 0, true)              # Tonneau sous l'étal sud-est.
	# Panneau d'annonces devant la Maison commune + tableau des quêtes + bancs et statue de la place.
	_poser("tableau_quetes", Vector2i(32, 17), 0, true)       # Tableau des quêtes contre la maison commune.
	var annonces := _poser("panneau_affichage", Vector2i(36, 17), 0, true)   # Panneau d'annonces municipales.
	if annonces:                                              # Texte municipal sur le panneau de la maison commune.
		annonces.texte_perso = "Avis du conseil de Valcreux : le marché ouvre dès l'aube. Ne laissez pas traîner de charrettes sur la grand-rue."
	_poser("banc", Vector2i(22, 22), 0, true)                 # Banc ouest de la place (pour le vieux Roland).
	_poser("banc", Vector2i(38, 18), 0, true)                 # Banc nord-est devant l'allée entre maison commune et auberge.
	_poser("statue", Vector2i(22, 18), 0, true)               # Statue sur le côté nord-ouest de la place.
	# LAMPADAIRES (règle : grand-rue toutes les 9 cases, place et carrefours).
	for c in LAMPES_ROUTE + AUTRES_LAMPES:
		_poser("lampadaire", c, 0, true)                      # Pose chaque lampadaire prévu.
	_poser("torche", Vector2i(35, 32), 0, true)               # Torche devant la forge.
	_poser("torche", Vector2i(63, 43), 0, true)               # Torche devant la grange (bâtiment de travail).
	for c in PANNEAUX:                                        # Réserve la place des panneaux posés après _sorties().
		pris[c] = true


# Petits groupes d'objets autour des maisons et des métiers : rendent chaque recoin vivant.
func _coins_de_vie() -> void:
	# 1. Chez Aldren : potager clôturé, épouvantail, linge, bois coupé.
	Decor.poser_enclos(self, Rect2i(2, 17, 7, 5), 2)          # Enclos du potager d'Aldren.
	for x in range(3, 8):                                     # Deux rangées de cultures dedans.
		_poser("culture", Vector2i(x, 18), x % 6, true)
		_poser("culture", Vector2i(x, 19), (x + 2) % 6, true)
	_poser("epouvantail", Vector2i(7, 20), 0, true)           # L'épouvantail du jardin.
	for x in range(2, 9):                                     # Marque tout l'intérieur du potager comme pris.
		for y in range(17, 22):
			pris[Vector2i(x, y)] = true
	_poser("corde_a_linge", Vector2i(1, 13), 0)               # Linge à gauche de la maison.
	_poser("tas_de_bois", Vector2i(9, 13))                    # Bois à droite.
	_poser("souche", Vector2i(10, 16))                        # Souche près du chemin du pont.
	_poser("tonneau", Vector2i(2, 14))                        # Tonneau d'eau de pluie.
	# 2. Boulangerie : sacs de farine et tonneaux.
	for c in [Vector2i(21, 15), Vector2i(21, 14), Vector2i(27, 15)]:
		_poser("sacs", c)                                     # Sacs de farine contre le mur.
	# 3. Auberge : tonneaux, caisses et brasero devant l'entrée.
	for c in [Vector2i(47, 17), Vector2i(46, 18), Vector2i(47, 18)]:
		_poser(["tonneau", "tonneau", "caisse"][hasard.randi_range(0, 2)], c, -1, true)
	_poser("brasero", Vector2i(40, 18), 0, true)              # Brasero chaleureux devant l'auberge (loin du lampadaire 43,19).
	# 4. Chapelle : cimetière fermé par un muret juste au nord (derrière le toit).
	Decor.poser_ligne(self, "muret", Vector2i(49, 6), Vector2i(58, 6))   # Muret nord du cimetière.
	for i in 6:                                               # Six tombes espacées sur deux rangs.
		var c := Vector2i(50 + i, 7 + (i % 2) * 2)
		_poser(["stele", "croix_tombe", "stele_ancienne", "croix"][i % 4], c, -1)
	for x in range(49, 59):                                   # Réserve le carré du cimetière (laisse 53,9 libre pour Anselme).
		for y in range(6, 11):
			pris[Vector2i(x, y)] = true
	# 5. Échoppe de Tessa : jardinière, caisses cerclées, coffre.
	_poser("bac_a_fleurs", Vector2i(20, 32))                  # Bac fleuri à gauche de l'échoppe.
	_poser("caisses_cerclees", Vector2i(26, 32))              # Caisses cerclées à droite (hors x = 27..28).
	_poser("coffre", Vector2i(20, 31))                        # Petit coffre contre le mur ouest.
	# 6. Forge en plein air (au sud de la rue des artisans, en face de la forge) :
	_poser("forge", Vector2i(31, 36), 0, true)                # Foyer de forge extérieur.
	_poser("enclume_forge", Vector2i(34, 36), 0, true)        # Enclume extérieure (à côté de FORGE_DEHORS = 33,36).
	_poser("abreuvoir", Vector2i(35, 37), 0, true)            # Bac de trempe.
	_poser("seau", Vector2i(33, 37), 0, true)                 # Seau d'eau près de l'enclume.
	# 7. Maison de la guérisseuse : petit jardin d'herbes médicinales clos à l'est du bâtiment.
	Decor.poser_enclos(self, Rect2i(45, 28, 5, 5), -1)        # Petit clos d'herbes entre guérisseuse et Sana.
	for x in range(46, 49):                                   # Simples et fleurs médicinales dans son jardin.
		for y in range(29, 32):
			_poser(["simples", "fleurs_violettes", "fleurs_bleues"][(x + y) % 3], Vector2i(x, y), -1, true)
			pris[Vector2i(x, y)] = true
	for x in range(45, 50):                                   # Marque les clôtures du jardin comme prises.
		for y in range(28, 33):
			pris[Vector2i(x, y)] = true
	_poser("bac_a_fleurs", Vector2i(40, 32))                  # Pot fleuri à gauche de la guérisseuse.
	_poser("tonneau", Vector2i(44, 33))                       # Tonneau d'eau pluviale devant sa maison.
	# 8. Rue des artisans (Sana & Léna) : linge, bois, et les 2 caisses attendues en (53,35) et (54,35).
	_poser("corde_a_linge", Vector2i(50, 36), 0)              # Linge qui sèche près de chez Sana.
	_poser("caisse", Vector2i(53, 35), 0, true)               # Caisse en bord de rue (attendue par test_decors).
	_poser("caisse_legumes", Vector2i(54, 35), 1, true)       # Caisse de légumes à côté (attendue par test_decors).
	_poser("bois_de_chauffage", Vector2i(62, 32))             # Bois de chauffage à droite de chez Léna.
	# 9. Lavoir au bord de la rivière (x = 17..20, bas = 41) : bassin de pierre, seau et linge.
	var lavoir := _poser("lavoir", Vector2i(16, 41), 0, true) # Bassin de pierre au bord du courant.
	if lavoir:                                                # Texte descriptif du lavoir du village.
		lavoir.texte_perso = "Le lavoir de Valcreux. L'eau claire de la rivière y passe sans arrêt."
	_poser("seau", Vector2i(17, 42), 0, true)                 # Seau à linge posé au bord de la rue.
	_poser("corde_a_linge", Vector2i(17, 36), 0)              # Linge qui sèche derrière le lavoir.
	_poser("banc", Vector2i(20, 42), 0, true)                 # Banc pour poser les paniers à linge.
	# 10. Enclos à moutons au sud (x = 34..45, y = 49..55 : gardé pour Bram et test_animaux).
	Decor.poser_enclos(self, Rect2i(34, 49, 12, 7), 3)        # Clôture de l'enclos avec portail au sud.
	_poser("botte_de_foin", Vector2i(36, 51), 0, true)        # Grosse botte de foin pour les moutons.
	_poser("abreuvoir", Vector2i(42, 53), 0, true)            # Abreuvoir dans l'enclos.
	for x in range(34, 46):                                   # Marque l'enclos comme pris.
		for y in range(49, 56):
			pris[Vector2i(x, y)] = true
	# 11. Second enclos devant/à l'est de l'étable et la grange (volailles et porcelet).
	Decor.poser_enclos(self, Rect2i(59, 49, 8, 6), 2)         # Enclos de la ferme et de l'étable.
	_poser("botte_de_foin", Vector2i(60, 51), 0, true)        # Botte de foin.
	_poser("abreuvoir", Vector2i(64, 52), 0, true)            # Abreuvoir de l'enclos.
	for x in range(59, 67):                                   # Marque cet enclos comme pris.
		for y in range(49, 55):
			pris[Vector2i(x, y)] = true
	# 12. Bords du ruisseau et de la mare : nénuphars dans l'eau (loin du pont).
	for c in cases_eau:
		if hasard.randf() < 0.05 and cases_eau.has(c + Vector2i(-1, 0)) and cases_eau.has(c + Vector2i(1, 0)) and absi(c.y - 14) > 2:
			_poser("nenuphars", c, -1, true)
	_pont(14, 2)                                              # Pont de bois inchangé vers chez Aldren (rangées 14 et 15).


# ------------------------------------------------------------------ 3 bis. UN VILLAGE PLUS VIVANT

# Pose un objet sur la première case possible sans jamais bloquer un chemin, l'eau, une porte ou un pont.
func _poser_si_possible(nom: String, candidates: Array, variante := 0) -> Decor:
	var portes := {}                                          # Portes et cases juste devant : interdites.
	for m in get_children().filter(func(n): return n is Maison):
		portes[m.case_porte()] = true
		portes[m.case_porte() + Vector2i.DOWN] = true
	var formes: Array = CatalogueDecors.fiche(nom).get("cases", CatalogueDecors.UNE)
	for c in candidates:
		var ok := true                                        # Reste vrai si toutes les cases sont sûres.
		for f in formes:
			var cc: Vector2i = c + f
			if not bords_en_cases().has_point(cc) or cases_chemin.get(cc, 0) == 15 or cases_eau.has(cc) or portes.has(cc) or cases_pont.has(cc) or occupants.has(cc):
				ok = false
		if ok:
			var d := _poser(nom, c, variante, true)           # Pose l'objet (Decor.poser refuse sur un autre objet).
			if d:
				return d
	return null


func _village_vivant() -> void:
	# Chez Aldren : bois empilé, billot, outils, brouette, corde à linge.
	_poser_si_possible("bois_empile", [Vector2i(9, 12), Vector2i(9, 11)])
	_poser_si_possible("billot", [Vector2i(10, 11), Vector2i(2, 15)])
	var outils := _poser_si_possible("outils_mur", [Vector2i(3, 15), Vector2i(4, 15)], 0)
	if outils:
		outils.texte_perso = "La pelle et le râteau d'Aldren. « Un explorateur doit savoir creuser », dit-il toujours."
	var brouette := _poser_si_possible("brouette", [Vector2i(5, 23), Vector2i(4, 23)])
	if brouette:
		brouette.texte_perso = "La brouette d'Aldren, pleine de terre du potager. Sa roue grince depuis des années."
	_poser_si_possible("corde_a_linge", [Vector2i(5, 25), Vector2i(6, 24)])
	# Verger du nord (derrière la maison commune et l'auberge) : charrette à foin et botte longue.
	_poser_si_possible("charrette_foin", [Vector2i(42, 7), Vector2i(43, 7)])
	_poser_si_possible("botte_longue", [Vector2i(42, 9), Vector2i(43, 9)])
	# Pots de fleurs devant les maisons du village (jamais devant une porte).
	for c in [Vector2i(60, 17), Vector2i(27, 43), Vector2i(30, 43), Vector2i(51, 32), Vector2i(59, 32)]:
		_poser_si_possible("jardiniere", [c], (c.x + c.y) % 3)
	# Bois et billot de la forge, tonneau, charrette et brouette.
	_poser_si_possible("bois_empile", [Vector2i(31, 37), Vector2i(32, 37)])
	_poser_si_possible("billot", [Vector2i(36, 36), Vector2i(37, 36)])
	_poser_si_possible("tonneau", [Vector2i(54, 43), Vector2i(50, 43)])
	_poser_si_possible("charrette", [Vector2i(61, 47), Vector2i(62, 47)])
	_poser_si_possible("brouette", [Vector2i(58, 43), Vector2i(64, 43)])
	# À côté de l'enclos à moutons : bottes empilées pour l'hiver.
	_poser_si_possible("bottes_empilees", [Vector2i(32, 50), Vector2i(32, 51)])


# Pose une haie de buissons sur les cases libres d'une ligne horizontale ou verticale.
func _poser_haie(de: Vector2i, a: Vector2i, avec_baies := false) -> void:
	var pas := Vector2i((a - de).sign())                      # Pas unitaire entre deux cases.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Longueur de la haie.
	for i in nb:
		var c := de + pas * i                                 # Case courante.
		var nom := "buisson_rond"                             # Buisson rond de base.
		if avec_baies and i % 3 == 1:                         # Un buisson à baies tous les 3 pas.
			nom = "buisson_baies"
		elif i % 2 == 1:                                      # Alterne avec un buisson feuillu.
			nom = "buisson_feuillu"
		_poser(nom, c, 0)                                     # Pose seulement si la case est libre.


# Pose une clôture en ligne sur les cases libres (avec embouts aux extrémités).
func _poser_cloture(de: Vector2i, a: Vector2i) -> void:
	var horiz := de.y == a.y                                  # Vrai si horizontale.
	var pas := Vector2i((a - de).sign())                      # Pas unitaire.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Nombre de cases.
	var nom := "cloture_h" if horiz else "cloture_v"          # Nom du décor.
	for i in nb:
		var v := 1                                            # Milieu par défaut.
		if i == 0 and nb > 1:                                 # Bout de départ.
			v = 0
		elif i == nb - 1 and nb > 1:                          # Bout d'arrivée.
			v = 2
		_poser(nom, de + pas * i, v)                          # Pose seulement si la case est libre.


# Pose un parterre (fleurs, cultures ou simples) dans un rectangle sur les cases libres.
func _poser_parterre(zone_rect: Rect2i, choix: Array) -> void:
	for x in range(zone_rect.position.x, zone_rect.end.x):    # Chaque colonne du rectangle.
		for y in range(zone_rect.position.y, zone_rect.end.y): # Chaque rangée.
			var c := Vector2i(x, y)
			var nom: String = choix[(x + y) % choix.size()]   # Alterne proprement les variétés.
			_poser(nom, c)                                    # Pose seulement si la case est libre.


# Remplit toute la place gagnée autour du village : vergers, champs clos, bosquets, abords de la mare.
func _remplir_quartiers() -> void:
	# 0. Réserve les zones des animaux libres (chat et moineaux) pour qu'aucun décor ne les gêne.
	for x in range(16, 19):                                   # Aire du chat au soleil.
		for y in range(19, 21):
			pris[Vector2i(x, y)] = true
	for x in range(37, 40):                                   # Aire des moineaux au nord.
		for y in range(7, 9):
			pris[Vector2i(x, y)] = true
	# 1. Rive ouest du ruisseau (x = 3..9) : verger d'Aldren au sud du potager, puis bosquets jusqu'au sud.
	for c in [Vector2i(4, 27), Vector2i(7, 28), Vector2i(5, 31)]:   # Petit verger de pommiers d'Aldren.
		_poser("pommier", c, 0)
	for c in [Vector2i(4, 6), Vector2i(7, 8), Vector2i(7, 36), Vector2i(4, 40), Vector2i(8, 45), Vector2i(4, 52), Vector2i(6, 57)]:
		_poser(["chene", "sapin", "arbre_rond", "jeune_arbre"][(c.x + c.y) % 4], c, 0)
	for c in [Vector2i(6, 7), Vector2i(3, 29), Vector2i(8, 35), Vector2i(5, 43), Vector2i(6, 49), Vector2i(3, 55)]:
		_poser(["buisson", "buisson_feuillu", "buisson_baies"][c.y % 3], c, 0)
	_poser("souche", Vector2i(6, 26), 0)                      # Souche près du verger d'Aldren.
	_poser("rondins", Vector2i(5, 37), 0)                     # Rondins dans le bosquet ouest.
	_poser("champignons", Vector2i(6, 37), 0)                 # Champignons au pied des rondins.
	_poser_haie(Vector2i(3, 24), Vector2i(8, 24), true)       # Haie au sud du potager d'Aldren.
	_poser_parterre(Rect2i(4, 30, 4, 2), ["fleurs_bleues", "fleurs_blanches", "simples"])
	_poser_parterre(Rect2i(4, 46, 3, 3), ["fleurs_jaunes", "herbe_haute", "fleurs_violettes"])
	# 2. Nord-ouest (x = 15..26, y = 5..11) : bosquet calme, bois pour le four, banc au bord de l'eau.
	_poser("banc", Vector2i(16, 7), 0)                        # Banc face au ruisseau.
	_poser("jeune_arbre", Vector2i(20, 6), 0)                 # Jeune arbre à gauche du coffre caché.
	_poser("bois_de_chauffage", Vector2i(19, 8), 0)           # Bûches pour la boulangerie.
	_poser("pommier", Vector2i(25, 8), 0)                     # Pommier derrière la boulangerie.
	_poser_haie(Vector2i(15, 5), Vector2i(26, 5), true)       # Haie le long de la forêt nord.
	_poser_parterre(Rect2i(15, 9, 4, 2), ["fleurs_blanches", "fleurs_bleues", "herbe_haute"])
	# 3. Nord (x = 32..46, y = 5..11) : verger du nord derrière la maison commune et l'auberge.
	_poser_cloture(Vector2i(33, 6), Vector2i(45, 6))          # Clôture nord du verger.
	_poser("pommier", Vector2i(34, 8), 0)                     # Rangée de pommiers du verger nord.
	_poser("pommier", Vector2i(37, 10), 0)
	_poser("pommier", Vector2i(41, 10), 0)
	_poser("pommier", Vector2i(45, 8), 0)
	_poser("caisse_legumes", Vector2i(35, 9), 5)              # Panier de pommes récoltées.
	_poser("tonneaux", Vector2i(33, 11), 0)                   # Tonneaux de cidre derrière la maison commune.
	_poser("bois_empile", Vector2i(40, 12), 0)                # Bois pour la cheminée de l'auberge.
	_poser_parterre(Rect2i(34, 9, 3, 2), ["fleurs_blanches", "fleurs_jaunes", "simples"])
	# 4. Nord-est (x = 60..79, y = 5..18) : grand verger clos à l'est de Mira (place gagnée).
	Decor.poser_enclos(self, Rect2i(66, 5, 13, 11), 5)        # Grand verger clôturé avec portail en bas (dégagé du lampadaire).
	for c in [Vector2i(68, 7), Vector2i(72, 7), Vector2i(76, 7), Vector2i(69, 11), Vector2i(73, 11), Vector2i(76, 11)]:
		_poser("pommier", c, 0, true)                         # Six pommiers alignés dans le verger clos.
	_poser("ruche", Vector2i(77, 13), 0, true)                 # Ruches au coin du verger.
	_poser("ruche", Vector2i(76, 14), 1, true)
	_poser("caisse_legumes", Vector2i(68, 14), 5, true)       # Caisses de pommes du verger.
	_poser("brouette", Vector2i(70, 14), 0, true)             # Brouette des cueilleurs.
	for x in range(66, 79):                                   # Marque le verger clos comme pris pour éviter les doublons.
		for y in range(5, 16):
			pris[Vector2i(x, y)] = true
	_poser("tas_de_bois", Vector2i(63, 11), 0)                # Tas de bois au nord de chez Mira.
	_poser("banc", Vector2i(58, 14), 0)                       # Banc calme entre chapelle et Mira.
	_poser_parterre(Rect2i(60, 7, 5, 4), ["fleurs_roses", "fleurs_violettes", "herbe_haute"])
	# 5. Parc central entre grand-rue et rue des artisans (x = 41..63, y = 24..26).
	_poser_haie(Vector2i(41, 24), Vector2i(46, 24), true)     # Haie nord du parc du village.
	_poser_haie(Vector2i(50, 24), Vector2i(56, 24), true)     # Suite de la haie (passage au milieu en 47..49).
	_poser_haie(Vector2i(59, 24), Vector2i(63, 24), true)
	_poser("banc", Vector2i(44, 26), 0)                       # Banc ombragé du parc.
	_poser("banc", Vector2i(55, 26), 0)                       # Second banc du parc.
	_poser("bac_a_fleurs", Vector2i(51, 26), 0)               # Bac fleuri au milieu du parc.
	_poser("pommier", Vector2i(61, 26), 0)                    # Pommier au bout du parc.
	_poser_parterre(Rect2i(46, 25, 5, 2), ["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues"])
	_poser_parterre(Rect2i(57, 25, 4, 2), ["fleurs_roses", "fleurs_blanches", "simples"])
	# 6. Grands champs clos à l'est (x = 68..79, y = 24..39) : place gagnée à l'est du village !
	Decor.poser_enclos(self, Rect2i(68, 25, 11, 7), 4)        # Champ clos de blé doré (sud de la grand-rue est).
	for x in range(69, 78):                                   # Carré de blé à l'intérieur.
		for y in range(26, 31):
			_poser("ble", Vector2i(x, y), ((y - 26) % 3) * 3 + ((x - 69) % 3), true)
			pris[Vector2i(x, y)] = true
	for x in range(68, 79):                                   # Réserve l'enclos du champ de blé.
		for y in range(25, 32):
			pris[Vector2i(x, y)] = true
	Decor.poser_enclos(self, Rect2i(68, 33, 11, 7), 4)        # Second champ clos : maïs et légumes.
	for x in range(69, 78):
		for y in range(34, 39):
			_poser("mais" if (x + y) % 2 == 0 else "citrouille", Vector2i(x, y), 0, true)
			pris[Vector2i(x, y)] = true
	for x in range(68, 79):
		for y in range(33, 40):
			pris[Vector2i(x, y)] = true
	_poser("meule_de_foin", Vector2i(74, 41), 0)              # Grande meule de foin au sud des champs clos.
	_poser("botte_ronde", Vector2i(77, 41), 0)                # Botte ronde à côté.
	# 7. Bosquet du sud-est (x = 68..79, y = 42..59) : arbres, rochers, souches et clairières fleuries.
	for c in [Vector2i(70, 44), Vector2i(75, 45), Vector2i(78, 49), Vector2i(72, 52), Vector2i(76, 56), Vector2i(69, 57)]:
		_poser(["chene", "sapin", "arbre_rond", "jeune_arbre", "pommier"][(c.x + c.y) % 5], c, 0)
	for c in [Vector2i(69, 47), Vector2i(74, 48), Vector2i(78, 43), Vector2i(74, 54), Vector2i(71, 59)]:
		_poser(["buisson", "buisson_feuillu", "buisson_baies"][c.y % 3], c, 0)
	_poser("rocher_gros", Vector2i(72, 47), 0)                # Gros rocher dans le bosquet sud-est.
	_poser("souche", Vector2i(76, 51), 0)                     # Souche avec champignons.
	_poser("champignons", Vector2i(77, 51), 0)
	_poser_parterre(Rect2i(69, 49, 4, 3), ["fleurs_jaunes", "fleurs_blanches", "simples"])
	_poser_parterre(Rect2i(73, 55, 4, 3), ["fleurs_violettes", "herbe_haute", "fleurs_bleues"])
	# 8. Autour de la mare du sud (x = 24..33, y = 48..59) : banc, roseaux, fleurs d'eau et bosquet.
	_poser("banc", Vector2i(25, 49), 0)                       # Banc tourné vers la mare.
	_poser("buisson_baies", Vector2i(24, 52), 0)              # Buisson à baies sur la rive ouest de la mare.
	_poser("jeune_arbre", Vector2i(32, 57), 0)                # Jeune arbre entre la mare et les moutons.
	_poser("souche", Vector2i(29, 58), 0)                     # Souche au sud de la mare.
	_poser("champignons", Vector2i(30, 58), 0)
	_poser_parterre(Rect2i(24, 55, 5, 3), ["fleurs_bleues", "fleurs_blanches", "simples"])
	# 9. Champ clos au sud de la grange et derrière les moutons (y = 56..60) + bande ouest du chemin sud.
	_poser_parterre(Rect2i(35, 58, 8, 2), ["fleurs_jaunes", "fleurs_blanches", "herbe_haute"])
	_poser_parterre(Rect2i(44, 58, 8, 2), ["fleurs_rouges", "fleurs_violettes", "simples"])
	_poser_parterre(Rect2i(53, 58, 12, 2), ["fleurs_jaunes", "fleurs_roses", "herbe_haute"])
	_poser("tas_de_foin", Vector2i(54, 56), 0)                # Foin rangé entre les deux enclos.
	_poser("botte_ronde", Vector2i(67, 52), 0)                # Botte de paille à côté de l'enclos est.
	_poser("caisse_legumes", Vector2i(67, 50), 2)             # Récolte contre la clôture.
	# Bande entre le ruisseau et la route du sud (x = 13..18, y = 44..60).
	_poser("buisson_rond", Vector2i(15, 48), 0)
	_poser("buisson_baies", Vector2i(16, 52), 0)
	_poser("souche_petite", Vector2i(14, 54), 0)
	_poser("champignons", Vector2i(15, 54), 0)
	_poser("jeune_arbre", Vector2i(15, 58), 0)
	_poser_parterre(Rect2i(14, 55, 3, 3), ["fleurs_bleues", "herbe_haute", "simples"])
	# Bas-ouest rive ouest du ruisseau (x = 3..9, y = 50..60).
	_poser_parterre(Rect2i(4, 50, 3, 3), ["fleurs_bleues", "fleurs_blanches", "simples"])
	_poser_parterre(Rect2i(4, 55, 4, 3), ["fleurs_jaunes", "herbe_haute", "fleurs_violettes"])
	_poser("souche", Vector2i(5, 51), 0)
	_poser("champignons", Vector2i(6, 51), 0)
	_poser("rondins", Vector2i(4, 57), 0)
	_poser_touffe_herbe_haute(Vector2i(5, 53))
	_poser_touffe_herbe_haute(Vector2i(6, 56))
	# 10. Roseaux (quenouilles) et fleurs le long des berges libres du ruisseau et de la mare.
	for c in cases_eau:
		if absi(c.y - 14) <= 2 and c.x < 16:                  # Garde les abords du pont libres.
			continue
		for d in [Vector2i.LEFT, Vector2i.RIGHT]:
			var berge: Vector2i = c + d
			if not pris.has(berge) and bords_en_cases().has_point(berge) and hasard.randf() < 0.38:
				_poser("quenouilles" if hasard.randf() < 0.65 else "fleurs_bleues", berge)
	# 11. Détails d'entrée ouest (autour de chez Aldren) et herbes hautes en bordure du chemin sud.
	_poser("simples", Vector2i(1, 13), 0)
	_poser("fleurs_bleues", Vector2i(1, 17), 0)
	_poser("fleurs_blanches", Vector2i(0, 17), 0)
	_poser_parterre(Rect2i(16, 26, 4, 3), ["fleurs_violettes", "simples", "fleurs_bleues"])   # Rive devant l'échoppe.
	_poser_parterre(Rect2i(35, 6, 2, 2), ["fleurs_jaunes", "simples"])


# Pose une bande d'herbe très haute bloquante sur les cases libres d'une ligne horizontale ou verticale.
func _poser_herbe_dense(de: Vector2i, a: Vector2i) -> void:
	var pas := Vector2i((a - de).sign())                      # Direction case par case.
	var nb := maxi(absi(a.x - de.x), absi(a.y - de.y)) + 1   # Longueur de la bande.
	for i in nb:
		_poser("herbe_dense", de + pas * i)                   # Pose seulement si la case est libre.


# Pose des décors solides (haies, clôtures, herbes très hautes, rochers) pour fermer les raccourcis entre rues.
func _fermer_raccourcis() -> void:
	# 1. Nord : sépare le bosquet nord-ouest du verger nord et le verger nord du cimetière.
	_poser_haie(Vector2i(26, 6), Vector2i(26, 11), true)      # Haie bordant à l'ouest la route du nord.
	_poser_herbe_dense(Vector2i(25, 6), Vector2i(25, 10))     # Double bande d'herbe très haute contre cette haie.
	_poser_haie(Vector2i(46, 5), Vector2i(46, 12), true)      # Haie entre le verger nord et l'allée du cimetière.
	_poser_herbe_dense(Vector2i(45, 7), Vector2i(45, 11))     # Herbe très haute le long de cette haie.
	_poser_haie(Vector2i(58, 11), Vector2i(65, 11), false)    # Haie entre le cimetière/Mira et la forêt nord-est.
	_poser_herbe_dense(Vector2i(59, 6), Vector2i(65, 6))      # Herbe très haute au nord de Mira.
	# 2. Entre grand-rue et rue des artisans : parc fermé côté sud pour suivre les rues transversales.
	_poser_haie(Vector2i(41, 27), Vector2i(63, 27), false)    # Haie longeant l'arrière des maisons du rang centre-sud.
	_poser_herbe_dense(Vector2i(52, 28), Vector2i(63, 28))    # Herbe très haute derrière Sana et Léna.
	_poser_cloture(Vector2i(63, 25), Vector2i(63, 26))        # Clôture est du parc le long de l'avenue est.
	# 3. Entre rue des artisans et rue du sud : ferme les passages entre maisons (on passe par les vraies rues).
	_poser_haie(Vector2i(17, 36), Vector2i(21, 36), true)     # Haie au nord du lavoir (le long de la berge).
	_poser_haie(Vector2i(26, 37), Vector2i(30, 37), false)    # Haie au nord de chez le doyen.
	_poser_herbe_dense(Vector2i(37, 37), Vector2i(49, 37))    # Herbe très haute derrière Bram et Roland (laisse la forge libre en 31..36).
	_poser_haie(Vector2i(55, 37), Vector2i(63, 37), true)     # Haie derrière Joren et la grange.
	_poser_herbe_dense(Vector2i(55, 38), Vector2i(63, 38))    # Herbe très haute doublant cette haie.
	# 4. Quartier sud et mare : on suit les chemins, pas de coupe à travers les prés.
	_poser_haie(Vector2i(24, 48), Vector2i(33, 48), true)     # Haie au nord de la mare, longeant la rue du sud.
	_poser_herbe_dense(Vector2i(32, 49), Vector2i(32, 55))    # Herbe très haute entre la mare et les moutons.
	_poser_haie(Vector2i(24, 59), Vector2i(33, 59), false)    # Haie au sud de la mare vers la lisière sud.
	_poser_herbe_dense(Vector2i(35, 58), Vector2i(45, 58))    # Herbe très haute sous l'enclos à moutons.
	_poser_herbe_dense(Vector2i(59, 58), Vector2i(66, 58))    # Herbe très haute sous l'enclos de la ferme.
	# 5. Est des champs clos et bosquet sud-est : bloque les raccourcis parallèles à l'avenue est.
	_poser_herbe_dense(Vector2i(67, 17), Vector2i(79, 17))    # Herbe très haute entre le verger clos et la grand-rue est.
	_poser_haie(Vector2i(68, 42), Vector2i(79, 42), true)     # Haie séparant les champs clos du bosquet sud-est.
	_poser_herbe_dense(Vector2i(68, 48), Vector2i(78, 48))    # Herbe très haute au milieu du bosquet sud-est.
	# 6. Rive ouest du ruisseau : coupe les grandes plaines en petits bosquets.
	_poser_herbe_dense(Vector2i(4, 25), Vector2i(9, 25))      # Sous la haie d'Aldren.
	_poser_herbe_dense(Vector2i(4, 34), Vector2i(8, 34))      # Dans le bois ouest.
	_poser_herbe_dense(Vector2i(4, 42), Vector2i(8, 42))      # Au sud-ouest du ruisseau.


# Pose la mini-énigme (caisses à pousser cachant un petit coffre) et les objets portables du village.
func _enigme_et_objets_mobiles() -> void:
	# Mini-énigme derrière la boulangerie : petit coffre coincé entre la haie (y = 5) et le jeune arbre (20, 6).
	var case_coffre := Vector2i(21, 6)                        # Case du coffre caché.
	coffre_enigme = Rangement.poser_coffre(self, case_coffre, "coffre_valcreux_boulangerie", [["pieces", 15], ["potion_soin", 1]], "Petit coffre")
	pris[case_coffre] = true                                  # Réserve la case du coffre.
	for c in [Vector2i(21, 7), Vector2i(22, 6), Vector2i(23, 6)]:   # 3 caisses qui ferment l'accès au coffre.
		var caisse := ObjetMobile.poser_mobile(self, "caisse", c, "caisse", "Caisse")
		if caisse:
			caisses.append(caisse)                            # Garde la liste pour les tests.
			pris[c] = true
	for c in [Vector2i(20, 7), Vector2i(22, 7), Vector2i(23, 7), Vector2i(24, 6)]:   # Cases de manœuvre laissées libres.
		pris[c] = true
	# Trois objets portables posés naturellement dans le village.
	var specs_portables := [
		["seau", Vector2i(30, 22), "Seau", 0],                # Un seau à côté de la fontaine de la place.
		["sac", Vector2i(26, 17), "Sac de farine", 0],        # Un sac devant la boulangerie.
		["tonneau", Vector2i(36, 35), "Petit tonneau", 0],    # Un petit tonneau près de la forge en plein air.
	]
	for spec in specs_portables:
		var obj := ObjetMobile.poser_mobile(self, spec[0], spec[1], "portable", spec[2], spec[3])
		if obj:
			portables.append(obj)                             # Garde la liste pour les tests.
			pris[spec[1]] = true


# Forêt dense sur les bords (sauf aux 4 sorties). Les cases sont bloquées.
func _foret() -> void:
	var sorties := [Rect2i(27, 0, 6, 6), Rect2i(78, 18, 6, 6), Rect2i(17, 58, 6, 6), Rect2i(0, 13, 3, 4)]   # Trouées des 4 sorties.
	for x in LARGEUR:
		for y in HAUTEUR:
			var c := Vector2i(x, y)
			var nord := 3.0 + 1.5 * sin(x * 0.45) + 1.0 * sin(x * 1.3)
			var ouest := 2.0 + 1.2 * sin(y * 0.5 + 1.0)
			var sud := 2.0 + 1.2 * sin(x * 0.6 + 2.0)
			var est := 2.0 + 1.0 * sin(y * 0.7)
			var dans := y < nord or x < ouest or y >= HAUTEUR - sud or x >= LARGEUR - est
			if not dans or sorties.any(func(r): return r.has_point(c)) or cases_eau.has(c):
				continue
			if occupants.get(c) is Decor or occupants.get(c) is Maison:
				continue
			occuper(c, self)                                  # Case de forêt bloquée.
			pris[c] = true
			if (x + y * 3) % 2 == 0 and hasard.randf() < 0.85:
				var arbre: String = ["chene", "sapin", "arbre_rond", "sapin", "chene", "jeune_arbre"][hasard.randi_range(0, 5)]
				Decor.poser(self, arbre, c, 0)
			elif hasard.randf() < 0.3:
				Decor.poser(self, ["buisson_rond", "buisson_feuillu"][hasard.randi_range(0, 1)], c, 0)
	# Quelques arbres isolés pour ombrager les carrefours et les prés.
	for c in [Vector2i(12, 24), Vector2i(10, 20), Vector2i(16, 29), Vector2i(39, 12), Vector2i(62, 11), Vector2i(67, 24), Vector2i(74, 24), Vector2i(23, 52), Vector2i(68, 56)]:
		_poser(["pommier", "chene", "jeune_arbre"][hasard.randi_range(0, 2)], c, 0)


# Pose deux touffes serrées d'herbes hautes sur une case libre.
func _poser_paire_herbe_haute(c: Vector2i) -> bool:
	if pris.has(c) or not bords_en_cases().has_point(c) or not est_libre(c):
		return false
	var d1: Decor = Decor.poser(self, "herbe_haute", c, 0)    # 1re touffe.
	if d1 == null:
		return false
	pris[c] = true
	var sens: float = 1.0 if (c.x + c.y) % 2 == 0 else -1.0
	if d1.dessin != null:
		d1.dessin.position += Vector2(-5.0 * sens, -5.0)
	var v1: int = Decor.variante_melangee(c, 3)
	var v2: int = 1 if v1 == 0 else (3 - v1)
	var d2: Decor = Decor.poser(self, "herbe_haute", c, v2)   # 2e touffe sur la même case.
	if d2 != null and d2.dessin != null:
		d2.dessin.position += Vector2(5.0 * sens, 0.0)
	return true


# Pose un petit groupe de cases voisines d'herbes hautes serrées autour de la case d'origine.
func _poser_touffe_herbe_haute(origine: Vector2i) -> void:
	if not _poser_paire_herbe_haute(origine):
		return
	var voisins: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i(1, 1)]
	var depart: int = hasard.randi_range(0, voisins.size() - 1)
	var objectif: int = hasard.randi_range(2, 4)
	var ajoutes: int = 0
	for i: int in voisins.size():
		if ajoutes >= objectif:
			break
		var dec: Vector2i = voisins[(depart + i) % voisins.size()]
		if _poser_paire_herbe_haute(origine + dec):
			ajoutes += 1


# Fleurs, herbes hautes, cailloux et champignons sur toute l'herbe restée libre.
func _herbe_et_fleurs() -> void:
	var fleurs := ["fleurs_rouges", "fleurs_jaunes", "fleurs_bleues", "fleurs_blanches", "fleurs_violettes", "fleurs_roses"]
	for x in range(38, 43):                                   # Garde la place de Bram devant le portail des moutons (40, 56).
		for y in range(55, 58):
			pris[Vector2i(x, y)] = true
	for x in range(16, 19):                                   # Aire du chat au soleil.
		for y in range(19, 21):
			pris[Vector2i(x, y)] = true
	for x in range(37, 40):                                   # Aire des moineaux au nord.
		for y in range(7, 9):
			pris[Vector2i(x, y)] = true
	var derriere_solitaires := {}                             # Protège les alentours des objets hauts (lampes, panneaux...).
	var solitaires: Array[Vector2i] = []
	for n in get_children():
		if n is Decor and n.type in ["lampadaire", "statue", "brasero", "torche", "puits", "tableau_quetes", "panneau_affichage"]:
			solitaires.append(n.case_ancrage())
	for c in PANNEAUX:
		solitaires.append(c)
	for s in solitaires:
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
					_poser_touffe_herbe_haute(c)              # Touffe dense de 3 à 5 cases voisines.
				else:
					_poser_paire_herbe_haute(c)               # Paire d'herbes hautes.
			elif r < 0.31:
				if not derriere_solitaires.has(c):
					_poser(["buisson_rond", "buisson_baies"][hasard.randi_range(0, 1)], c)
			elif r < 0.335:
				if not derriere_solitaires.has(c):
					_poser(["simples", "champignons"][hasard.randi_range(0, 1)], c)
			elif r < 0.345:
				if not derriere_solitaires.has(c) and not pris.has(c + Vector2i(1, 0)) and not pris.has(c + Vector2i(2, 0)):
					_poser("cailloux", c)
			elif r < 0.355:
				var petit: String = ["rocher", "souche_petite"][hasard.randi_range(0, 1)]
				if not derriere_solitaires.has(c):
					_poser(petit, c)
	for c in cases_eau:                                       # Bloque toute case d'eau hors tablier du pont.
		if not cases_pont.has(c):
			occuper(c, self)


# ------------------------------------------------------------------ 4. LES SORTIES (inchangées)

func _sortie(nom: String, cases_sortie: Rect2i, cible: String, arrivee: Vector2i, regard: Vector2i, long := false, destination := "") -> void:
	var s := Sortie.new()                                     # Crée un nœud Sortie.
	s.name = nom                                              # Nom utilisé par les tests et cartes voisines.
	s.cases = cases_sortie                                    # Rectangle de déclenchement.
	s.zone_cible = cible                                      # Carte de destination.
	s.case_arrivee = arrivee                                  # Case d'apparition à destination.
	s.regard_arrivee = regard                                 # Orientation du héros à l'arrivée.
	s.trajet_long = long                                      # Indique s'il s'agit d'un long trajet.
	s.nom_destination = destination                           # Nom affiché sur les panneaux.
	add_child(s)                                              # Ajoute la sortie à la carte.


func _sorties() -> void:
	_sortie("VersLisiere", Rect2i(27, 0, 6, 1), "res://jeu/cartes/valcreux/lisiere.tscn", Vector2i(30, 27), Vector2i.UP, false, "La Lisière")
	_sortie("VersHautegarde", Rect2i(83, 18, 1, 6), "res://jeu/essai/provisoire_route.tscn", Vector2i(1, 10), Vector2i.RIGHT, true, "La Vieille Route (vers Hautegarde)")
	_sortie("VersChamps", Rect2i(17, 63, 6, 1), "res://jeu/cartes/valcreux/champs.tscn", Vector2i(19, 2), Vector2i.DOWN, false, "Champs et moulin")
	_sortie("VersForetCalme", Rect2i(0, 14, 1, 3), "res://jeu/cartes/valcreux/provisoire_foret.tscn", Vector2i(28, 10), Vector2i.LEFT, false, "Forêt calme")


# Les panneaux de direction : montrent les 4 sorties et la place ou chez Aldren.
func _panneaux() -> void:
	var place := ["Place de Valcreux", PLACE]                 # Cible de la place pour les sorties.
	var aldren := ["Chez Maître Aldren", Vector2(6, 15)]      # Cible de chez Aldren pour la place.
	PanneauDirection.poser(self, PANNEAUX[0], [aldren], 1)    # Grand panneau sur la place.
	for c in PANNEAUX.slice(1):                               # Panneaux des sorties.
		PanneauDirection.poser(self, c, [place], 0)


# ------------------------------------------------------------------ 5. LES VILLAGEOIS (inchangés)

const HABITANTS := [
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

const CARACTERES := {
	"Mère Odile": [["♪"], 18.0, ""],
	"Léna": [["?", "💧"], 14.0, "chapeau"],
	"Roland": [["💢", "..."], 26.0, ""],
}


func _villageois() -> void:
	for h in HABITANTS:
		var horaire: Array = h[2]                             # Emploi du temps du villageois.
		var chez_lui := get_node_or_null(str(horaire[0][1])) as Maison   # Sa maison d'origine.
		var depart := chez_lui.case_porte() if chez_lui else Vector2i(PLACE)   # Case devant sa porte.
		var pnj := Pnj.new()                                  # Crée le PNJ.
		pnj.name = h[1]
		pnj.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % h[0]
		pnj.nom_affiche = h[1]
		pnj.horaire = horaire.duplicate(true)
		pnj.repliques.assign(h[3])
		pnj.repliques_soir.assign(h[4])
		pnj.position = Vector2(depart) * Personnage.TAILLE_CASE
		if CARACTERES.has(h[1]):
			pnj.emotes_caractere.assign(CARACTERES[h[1]][0])
			pnj.intervalle_emotes = CARACTERES[h[1]][1]
			pnj.souvenir_qui_calme = CARACTERES[h[1]][2]
		add_child(pnj)


# Le pont de bois sur la rangée "y" : enjambe toute la largeur du ruisseau.
func _pont(y: int, nb_rangees := 1) -> void:
	var xs := []                                              # Colonnes d'eau couvertes par le pont.
	for c in cases_eau:
		if c.y >= y - 1 and c.y <= y + nb_rangees and c.x < 16:   # Reste uniquement sur le ruisseau (pas la mare).
			xs.append(c.x)
	if xs.is_empty():
		return
	var pont := Pont.poser(self, y, xs.min() - 1, xs.max() + 1, nb_rangees)
	pont.position.y = -1                                      # Décalé de -1 px en y (ticket #36).
	for c in pont.cases_tablier():
		cases_pont[c] = true
		pris[c] = true


# ------------------------------------------------------------------ 6. LES ANIMAUX

func _animaux() -> void:
	var pre := Rect2i(35, 51, 10, 4)                          # Intérieur de l'enclos à moutons.
	for c in [Vector2i(37, 54), Vector2i(40, 51), Vector2i(39, 54)]:   # Les 3 moutons de Bram.
		Animal.placer(self, "mouton", c, pre)
	var cour_etable := Rect2i(60, 51, 6, 3)                   # Intérieur de l'enclos de l'étable et de la grange.
	Animal.placer(self, "poule", Vector2i(62, 53), cour_etable)   # Poule de l'étable.
	Animal.placer(self, "poule", Vector2i(63, 52), cour_etable)   # Deuxième poule.
	Animal.placer(self, "porcelet", Vector2i(61, 53), cour_etable) # Porcelet dans l'enclos de la ferme.
	Animal.placer(self, "chat", Vector2i(17, 19), Rect2i(16, 19, 3, 2))   # Chat roux au soleil près du ruisseau.
	for c in [Vector2i(37, 7), Vector2i(38, 7), Vector2i(39, 7)]:   # Moineaux dans le verger du nord.
		Animal.placer(self, "oiseau", c, Rect2i(37, 7, 3, 2))
	# Quelques moineaux sur la place du marché : picorent près de la fontaine et s'envolent à l'approche.
	Animal.placer(self, "oiseau", Vector2i(34, 21), Rect2i(33, 20, 3, 2))
	Animal.placer(self, "oiseau", Vector2i(35, 20), Rect2i(33, 20, 3, 2))
	Animal.placer(self, "oiseau", Vector2i(28, 24), Rect2i(27, 23, 3, 2))
