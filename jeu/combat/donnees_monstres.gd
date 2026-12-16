# donnees_monstres.gd : les FICHES des monstres du chapitre 1 (Valcreux, la Lisière, le Bois des Murmures, la Crypte)
# et la façon de les DESSINER (leurs planches LPC, image par image, dans les 4 directions).
#
# ============================================================================================
# CE QU'IL Y A DANS UNE FICHE
#   nom, niveau, pv, force (coups physiques), defense (contre les coups physiques), esprit (attaques d'élément),
#   resistance (contre les éléments), vitesse, element, attaques, xp, pieces [min, max],
#   butin : [[objet du catalogue, chance en %, combien au plus], ...] (chaque ligne est tirée à part),
#   dessin (sa planche, voir APPARENCES), taille, teinte, boss (musique de boss, pas de fuite).
#   Attaque : [nom, élément, puissance, précision %, critique %, effet ("poison" ou ""), chance de l'effet %].
#
# LES DÉGÂTS (combat.gd, calculer_degats) :
#   coup physique (Neutre) : puissance + force de l'attaquant − défense de la cible × 0,5
#   coup d'élément         : puissance + esprit de l'attaquant − résistance de la cible × 0,5
#   puis × élément (2 ou 0,5), × 1,5 si critique, ÷ 2 si la cible se défend, − 4 % par point d'armure.
#
# ============================================================================================
# LE CALIBRAGE (difficulté FIXE et EXIGEANTE, décision du 2026-12-06)
# Simulé 3 000 fois par combat (héros aux stats « équilibrées » : 3 points par niveau répartis à tour de rôle,
# qui frappe à l'épée et lance le bon sort tant qu'il a des PM, sans se défendre) :
#   Nv 1  contre 1 slime ................ perd ~1 % de sa vie        (échauffement)
#   Nv 1  contre 2 slimes ............... ~13 %
#   Nv 1  contre 3 slimes ............... ~46 %, 5 % de défaites    (un groupe : ça coûte)
#   Nv 2  contre 2 chauves-souris ....... ~34 % (elles esquivent et jouent avant)
#   Nv 3  contre 1 loup / 1 araignée .... ~24 % / ~14 %
#   Nv 3  contre 2 loups ................ ~71 %, 12 % de défaites    (une meute : il faut une potion)
#   Nv 4  contre 1 sanglier ............. ~34 % (dur et lent ; il résiste au Feu)
#   Nv 4  contre 2 gobelins ............. ~59 %, 10 % de défaites
#   Nv 5  contre 2 squelettes ........... ~54 %, 5 % de défaites    (Lumière conseillée)
#   GORN (mini-boss, Nv 7) : au Nv 7 avec 3 potions : ~33 % de défaites ; au Nv 8 avec 3 potions : ~12 %.
#     Sans potion au Nv 7 : ~65 % de défaites. Il faut s'y PRÉPARER (potions, Feu, Défendre au bon moment).
# Règle retenue : un monstre seul de son niveau coûte 15 à 30 % de la vie ; un GROUPE de son niveau en coûte
# 40 à 70 % (une potion ou un repos) ; la vie ne remonte que lentement hors combat (1 PV / 3 s).
# Le butin et les pièces restent modestes : les potions (20 PV) s'achètent, elles ne tombent presque jamais.
# ============================================================================================

class_name DonneesMonstres  # Utilisable partout sous le nom « DonneesMonstres ».
extends RefCounted          # De simples données (rien à afficher).

const FICHES := {
	# --------------------------------------------------------------- LA LISIÈRE ET LE BOIS DES MURMURES
	"slime": {"nom": "Gelée verte", "niveau": 1, "pv": 20, "force": 4, "defense": 2, "esprit": 3, "resistance": 2, "vitesse": 3,
		"element": Elements.PLANTE, "xp": 6, "pieces": [1, 3], "dessin": "slime",
		"butin": [["gelee_verte", 50, 1]],
		"attaques": [["Bond visqueux", Elements.NEUTRE, 5, 90, 5], ["Jet acide", Elements.PLANTE, 4, 85, 5, "poison", 25]]},
	"chauve_souris": {"nom": "Chauve-souris", "niveau": 2, "pv": 15, "force": 4, "defense": 1, "esprit": 4, "resistance": 3, "vitesse": 11,
		"element": Elements.TENEBRES, "xp": 7, "pieces": [1, 2], "dessin": "chauve_souris",
		"butin": [["aile_chauve_souris", 40, 1]],
		"attaques": [["Morsure", Elements.NEUTRE, 5, 95, 10], ["Cri strident", Elements.TENEBRES, 4, 90, 5]]},
	"araignee": {"nom": "Araignée des bois", "niveau": 3, "pv": 28, "force": 6, "defense": 3, "esprit": 5, "resistance": 3, "vitesse": 6,
		"element": Elements.PLANTE, "xp": 10, "pieces": [2, 4], "dessin": "araignee",
		"butin": [["soie_araignee", 50, 2]],
		"attaques": [["Morsure venimeuse", Elements.NEUTRE, 6, 90, 10, "poison", 30], ["Toile épineuse", Elements.PLANTE, 5, 85, 5]]},
	"loup": {"nom": "Loup", "niveau": 3, "pv": 26, "force": 6, "defense": 3, "esprit": 4, "resistance": 3, "vitesse": 9,
		"element": Elements.TENEBRES, "xp": 12, "pieces": [2, 5], "dessin": "loup", "caractere": "meute",
		"butin": [["croc_loup", 40, 1], ["fourrure_loup", 25, 1]],
		"attaques": [["Morsure", Elements.NEUTRE, 6, 90, 15], ["Croc d'ombre", Elements.TENEBRES, 5, 85, 10]]},
	"sanglier": {"nom": "Sanglier", "niveau": 4, "pv": 44, "force": 8, "defense": 6, "esprit": 2, "resistance": 3, "vitesse": 4,
		"element": Elements.TERRE, "xp": 16, "pieces": [3, 6], "dessin": "sanglier",
		"butin": [["viande_crue", 60, 1], ["defense_sanglier", 20, 1]],
		"attaques": [["Charge", Elements.NEUTRE, 8, 85, 15], ["Coup de boutoir", Elements.TERRE, 6, 90, 5]]},
	"gobelin": {"nom": "Gobelin", "niveau": 4, "pv": 32, "force": 7, "defense": 4, "esprit": 4, "resistance": 3, "vitesse": 6,
		"element": Elements.PLANTE, "xp": 14, "pieces": [4, 9], "dessin": "gobelin", "caractere": "guetteur",
		"butin": [["dague_rouillee", 10, 1], ["pain", 15, 1], ["potion_soin", 8, 1]],
		"attaques": [["Coup de lance", Elements.NEUTRE, 7, 90, 10], ["Jet de ronces", Elements.PLANTE, 5, 85, 5, "poison", 35]]},
	# --------------------------------------------------------------- LA CRYPTE DES RACINES
	"squelette": {"nom": "Squelette", "niveau": 5, "pv": 40, "force": 8, "defense": 6, "esprit": 5, "resistance": 6, "vitesse": 5,
		"element": Elements.TENEBRES, "xp": 20, "pieces": [3, 8], "dessin": "squelette",
		"butin": [["os", 60, 2], ["potion_soin", 5, 1]],
		"attaques": [["Griffes d'os", Elements.NEUTRE, 8, 90, 10], ["Souffle de la tombe", Elements.TENEBRES, 6, 85, 5]]},
	# --------------------------------------------------------------- MINI-BOSS
	"gorn": {"nom": "Gorn", "niveau": 7, "pv": 140, "force": 10, "defense": 7, "esprit": 7, "resistance": 5, "vitesse": 6,
		"element": Elements.PLANTE, "xp": 120, "pieces": [60, 80], "dessin": "gobelin", "taille": 1.35,
		"teinte": Color(1.0, 0.7, 0.55), "boss": true,
		"butin": [["potion_soin", 100, 2], ["insigne_gorn", 100, 1]],
		"attaques": [["Massue de Gorn", Elements.NEUTRE, 11, 85, 15], ["Racines griffues", Elements.PLANTE, 7, 90, 5, "poison", 40], ["Coup de tête", Elements.NEUTRE, 8, 95, 10]]},
	# --------------------------------------------------------------- L'ARÈNE D'ENTRAÎNEMENT (bac à sable)
	"chef_gobelin": {"nom": "Chef gobelin", "niveau": 6, "pv": 75, "force": 7, "defense": 6, "esprit": 6, "resistance": 4, "vitesse": 5,
		"element": Elements.PLANTE, "xp": 40, "pieces": [25, 35], "dessin": "gobelin", "taille": 1.3,
		"teinte": Color(1.0, 0.75, 0.65), "boss": true, "nocturne": true,
		"butin": [["potion_soin", 50, 1]],
		"attaques": [["Grand coup", Elements.NEUTRE, 12, 85, 10], ["Racines", Elements.PLANTE, 9, 90, 5, "poison", 40]]},
}

# Les monstres « ordinaires » du chapitre 1 (sans les boss ni l'arène) : pour les tests et la fenêtre des captures.
const CHAPITRE_1 := ["slime", "chauve_souris", "araignee", "loup", "sanglier", "gobelin", "squelette", "gorn"]

# ============================================================================================
# LES APPARENCES : pour chaque dessin, ses planches et ses images.
#   "lignes" : la ligne de la planche pour chaque direction (haut, gauche, bas, droite) ;
#   "anims" : pour chaque animation, [planche, colonnes] (la planche "" = celle de base) ;
#   "recale" : planche mal alignée, chaque image est posée d'après ses propres pieds (gobelin : il flottait, #43) ;
#   "case" : la taille d'une image de la planche (64 × 64 pour la plupart).
# Le loup est à part (images de tailles différentes, découpées à la main : voir rectangles_loup).
# Les directions ont été VÉRIFIÉES sur les planches agrandies (scratchpad/combat/planches) :
#   slime, chauve-souris, araignée, sanglier, squelette : lignes haut, gauche, bas, droite (0, 1, 2, 3) ;
#   gobelin : bas, droite, haut, gauche (0, 1, 2, 3) : une planche rangée autrement !
# ============================================================================================
const M := "res://assets/graphismes/lpc/monstres/"   # (raccourci : le dossier des monstres)
const APPARENCES := {
	"slime": {"planche": M + "monstres_lpc/slime.png", "case": Vector2i(64, 64),
		"lignes": {"haut": 0, "gauche": 1, "bas": 2, "droite": 3},
		"anims": {"attente": ["", [0, 1, 2, 1]], "marche": ["", [0, 1, 2, 3]], "attaque": ["", [3, 4, 5, 5]], "touche": ["", [3, 0]], "mort": ["", [3]]},
		"coup": 1, "ombre": 13.0},
	"chauve_souris": {"planche": M + "monstres_lpc/bat.png", "case": Vector2i(64, 64),
		"lignes": {"haut": 0, "gauche": 1, "bas": 2, "droite": 3},
		"anims": {"attente": ["", [1, 2, 3, 4]], "marche": ["", [1, 2, 3, 4]], "attaque": ["", [4, 5, 6, 6]], "touche": ["", [6, 1]], "mort": ["", [0]]},
		"coup": 1, "vole": 14.0, "ombre": 10.0},
	"araignee": {"planche": M + "araignees/spider01.png", "case": Vector2i(64, 64),
		"lignes": {"haut": 0, "gauche": 1, "bas": 2, "droite": 3},
		"anims": {"attente": ["", [4]], "marche": ["", [4, 5, 6, 7, 8, 9]], "attaque": ["", [0, 1, 2, 3]], "touche": ["", [2, 4]], "mort": ["mort", [0, 1, 2, 3]]},
		"lignes_mort": 4, "coup": 2, "ombre": 18.0},
	"sanglier": {"planche": M + "sanglier/Boar/Boar Walk.png", "case": Vector2i(64, 64),
		"lignes": {"haut": 0, "gauche": 1, "bas": 2, "droite": 3},
		"planches": {"attente": M + "sanglier/Boar/Boar Stand.png", "attaque": M + "sanglier/Boar/Boar Attack.png", "mort": M + "sanglier/Boar/Boar Die.png"},
		"anims": {"attente": ["attente", [0]], "marche": ["", [0, 1, 2, 3]], "attaque": ["attaque", [0, 1, 2, 3, 4, 5]], "touche": ["attaque", [1, 0]], "mort": ["mort", [0, 1, 2, 3]]},
		"attente_par_colonne": true, "coup": 2, "ombre": 22.0},
	"gobelin": {"planche": M + "gobelins/goblinsword_0.png", "case": Vector2i(64, 64),
		"lignes": {"bas": 0, "droite": 1, "haut": 2, "gauche": 3},   # (Attente : une seule image, comme l'araignée : la suivante est un PAS de leur marche, #51.)
		"anims": {"attente": ["", [0]], "marche": ["", [1, 2, 3, 4, 5, 6]], "attaque": ["", [7, 8, 9, 10, 10]], "touche": ["mort", [0, 0]], "mort": ["mort", [0, 1, 2, 3, 4]]},
		"lignes_mort": 4, "coup": 3, "ombre": 15.0, "recale": true},
	"squelette": {"planche": M + "squelette/skeleton_3.png", "case": Vector2i(64, 64),
		"lignes": {"haut": 8, "gauche": 9, "bas": 10, "droite": 11},
		"lignes_attaque": {"haut": 12, "gauche": 13, "bas": 14, "droite": 15},
		"anims": {"attente": ["", [0]], "marche": ["", [1, 2, 3, 4, 5, 6, 7, 8]], "attaque": ["attaque", [0, 1, 2, 3, 4, 5]], "touche": ["mort", [1, 0]], "mort": ["mort", [0, 1, 2, 3, 4, 5]]},
		"lignes_mort": 20, "coup": 4, "ombre": 14.0},
	"loup": {"planche": M + "loups/wolfsheet6_0.png", "ombre": 22.0, "coup": 3},
}
const DIRECTIONS := {Vector2i.UP: "haut", Vector2i.LEFT: "gauche", Vector2i.DOWN: "bas", Vector2i.RIGHT: "droite"}   # Vecteur → nom.


# La fiche d'un monstre (une fiche vide s'il est inconnu).
static func fiche(id: String) -> Dictionary:
	return FICHES.get(id, {})


# Vrai si ce monstre existe.
static func existe(id: String) -> bool:
	return FICHES.has(id)


# Vrai si c'est un boss (musique de boss, pas de fuite possible).
static func est_boss(id: String) -> bool:
	return bool(fiche(id).get("boss", false))


# Fabrique le combattant d'un monstre, en pleine forme. Identifiant inconnu : une gelée verte.
static func creer(id: String) -> Combattant:
	var f := fiche(id) if existe(id) else fiche("slime")   # Sa fiche (une gelée si inconnu).
	var c := Combattant.new()                       # Un nouveau combattant...
	c.id = id if existe(id) else "slime"            # ... son identifiant (pour le butin),
	c.nom = f["nom"]                                # ... son nom,
	c.niveau = f["niveau"]                          # ... son niveau,
	c.pv_max = f["pv"]                              # ... sa vie,
	c.pv = c.pv_max                                 # (pleine),
	c.force = f["force"]                            # ... ses stats,
	c.defense = f["defense"]
	c.esprit = f["esprit"]
	c.resistance = f["resistance"]
	c.vitesse = f["vitesse"]
	c.element = f["element"]                        # ... son élément,
	c.dessin = f["dessin"]                          # ... son dessin,
	c.xp = f["xp"]                                  # ... l'XP qu'il donne,
	c.pieces = f["pieces"][1]                       # ... ses pièces (au plus ; le tirage se fait à sa chute),
	c.taille = f.get("taille", 1.0)                 # ... sa taille,
	c.teinte = f.get("teinte", Color.WHITE)         # ... sa teinte.
	for a in f["attaques"]:                         # Ses attaques : [nom, élément, puissance, précision, critique, effet, chance].
		c.attaques.append(Attaque.creer(a[0], a[1], a[2], a[3], a[4], a[5] if a.size() > 5 else "", a[6] if a.size() > 6 else 0))
	return c


# Les pièces qu'il laisse en tombant (entre son minimum et son maximum).
static func tirer_pieces(id: String, hasard: RandomNumberGenerator = null) -> int:
	var p: Array = fiche(id).get("pieces", [0, 0])  # [min, max]
	if hasard:                                      # (Les tests donnent leur propre hasard.)
		return hasard.randi_range(p[0], p[1])
	return randi_range(p[0], p[1])


# Le butin d'un monstre : chaque ligne [objet, chance %, au plus] est tirée à part.
# Renvoie {objet: nombre}. "hasard" : un générateur imposé (tests) ; sinon le hasard du jeu.
static func tirer_butin(id: String, hasard: RandomNumberGenerator = null) -> Dictionary:
	var gains := {}                                 # Ce qui tombe.
	for ligne in fiche(id).get("butin", []):        # Chaque objet possible...
		var tirage := hasard.randi_range(1, 100) if hasard else randi_range(1, 100)   # ... un tirage de 1 à 100...
		if tirage <= int(ligne[1]):                 # ... sous sa chance : il tombe,
			var n := hasard.randi_range(1, int(ligne[2])) if hasard else randi_range(1, int(ligne[2]))   # (1 à « au plus »)
			gains[ligne[0]] = int(gains.get(ligne[0], 0)) + n
	return gains


# La phrase des faiblesses d'un monstre (« Faible : Feu ») pour l'aide du combat et les fiches.
static func texte_faiblesses(id: String) -> String:
	var f := Elements.faiblesses(fiche(id).get("element", Elements.NEUTRE))
	return "Faible : " + (", ".join(f) if not f.is_empty() else "rien")


# ------------------------------------------------------------------ LES IMAGES

# Les rectangles (dans la planche) d'une animation, pour une direction ("haut", "gauche", "bas", "droite").
# Renvoie [chemin de la planche, [Rect2, ...]].
static func images(dessin: String, anim: String, direction: String) -> Array:
	if dessin == "loup":                            # Le loup : découpé à la main.
		return [APPARENCES["loup"]["planche"], rectangles_loup(anim, direction)]
	var a: Dictionary = APPARENCES.get(dessin, APPARENCES["slime"])   # Son apparence (une gelée si inconnu).
	var info: Array = a["anims"].get(anim, a["anims"]["attente"])      # [planche, colonnes]
	var planche: String = a["planche"] if info[0] == "" else a.get("planches", {}).get(info[0], a["planche"])
	var ligne: int = a["lignes"].get(direction, 2)  # La ligne de cette direction...
	if info[0] == "mort" and a.has("lignes_mort"):  # ... la mort a sa propre ligne (une seule direction) ;
		ligne = a["lignes_mort"]
	elif info[0] == "attaque" and a.has("lignes_attaque"):   # ... l'attaque du squelette aussi (4 lignes) ;
		ligne = a["lignes_attaque"][direction]
	var taille: Vector2i = a["case"]
	var liste := []
	for colonne in info[1]:                         # Chaque colonne de l'animation → son rectangle.
		var col: int = colonne
		var lig := ligne
		if a.get("attente_par_colonne", false) and info[0] == "attente":   # Sanglier debout : 1 image par direction, en colonnes.
			col = ["haut", "gauche", "bas", "droite"].find(direction)
			lig = 0
		liste.append(Rect2(Vector2(col * taille.x, lig * taille.y), Vector2(taille)))
	return [planche, liste]


# Les images du LOUP (planche mélangée : vues de côté en 64 × 32, vues de face et de dos en 32 × 64).
static func rectangles_loup(anim: String, direction: String) -> Array:
	var liste := []
	match direction:
		"gauche", "droite":
			var y_marche := 288 if direction == "gauche" else 96       # Marche vers la gauche / la droite.
			var y_attaque := 352 if direction == "gauche" else 160     # Attaque (gueule ouverte).
			var y_assis := 192 if direction == "gauche" else 0         # Couché, aux aguets.
			match anim:
				"marche":
					for i in 5: liste.append(Rect2(320 + i * 64, y_marche, 64, 32))
				"attaque":
					for i in 5: liste.append(Rect2(320 + i * 64, y_attaque, 64, 32))
				"touche":
					liste = [Rect2(320 + 2 * 64, y_assis, 64, 32), Rect2(320, y_assis, 64, 32)]
				"mort":
					liste = [Rect2(320 + 2 * 64, y_assis, 64, 32), Rect2(320 + 3 * 64, y_assis, 64, 32)]
				_:
					for i in 2: liste.append(Rect2(320 + i * 64, y_assis, 64, 32))   # Attente : couché, il respire.
		"bas":
			match anim:
				"attaque":
					for i in 5: liste.append(Rect2(i * 32, 256, 32, 64))    # De face, gueule ouverte.
				"attente":
					liste = [Rect2(0, 192, 32, 64)]
				_:
					for i in 5: liste.append(Rect2(i * 32, 192, 32, 64))    # De face, il marche vers nous.
		_:
			match anim:
				"attente":
					liste = [Rect2(160, 192, 32, 64)]
				_:
					for i in 5: liste.append(Rect2(160 + i * 32, 192, 32, 64))   # De dos, il s'éloigne.
	return liste
