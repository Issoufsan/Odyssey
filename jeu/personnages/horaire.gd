# horaire.gd : les outils de l'EMPLOI DU TEMPS des villageois (comme dans Stardew Valley ou Harvest Moon).
#
# UN HORAIRE = une liste d'étapes, rangées de la plus tôt à la plus tard. Chaque étape :
#     [heure, lieu, action]
#   - heure  : quand l'étape commence (7.5 = 7 h 30) ;
#   - lieu   : une case (Vector2i(12, 9)) OU le nom d'une maison de la carte ("MaisonBram") ;
#   - action : ce qu'il fait là-bas :
#       "aller"  : il marche jusqu'à la case et y reste (travail : devant l'étal, à la forge...) ;
#       "flaner" : il marche jusqu'à la case puis se promène tout autour (la place du village) ;
#       "entrer" : il marche jusqu'à la porte de la maison et entre (il disparaît) ;
#       "dormir" : comme "entrer", mais il dort (si on frappe : « ... dort »).
# Exemple :
#     [[0.0, "MaisonBram", "dormir"], [7.0, Vector2i(12, 9), "aller"], [21.0, "MaisonBram", "dormir"]]
# La dernière étape de la liste continue après minuit, jusqu'à la première étape du lendemain.
#
# Ce fichier ne contient que des fonctions « static » (des outils) : le PNJ s'en sert (voir pnj.gd).

class_name Horaire  # Utilisable partout sous le nom "Horaire".
extends RefCounted  # Un simple objet, sans dessin.

const ACTIONS := ["aller", "flaner", "entrer", "dormir"]   # Les actions connues.
const RAYON_FLANERIE := 2                                  # Pendant "flaner", il reste à 2 cases au plus du lieu.
const DEBUT_SOIR := 19.0                                   # À partir de 19 h, c'est le soir (répliques du soir)...
const FIN_SOIR := 5.5                                      # ... jusqu'à 5 h 30 du matin.


# Le numéro de l'étape en cours à une heure donnée (-1 si l'horaire est vide).
static func etape_a(horaire: Array, heure: float) -> int:
	if horaire.is_empty():                                 # Pas d'horaire : pas d'étape.
		return -1
	var trouvee := horaire.size() - 1                      # Avant la 1re étape du jour : c'est encore la dernière (d'hier soir).
	for i in horaire.size():                               # On parcourt les étapes dans l'ordre...
		if horaire[i][0] <= heure:                         # ... celle-ci a déjà commencé :
			trouvee = i                                    # c'est la meilleure jusqu'ici.
	return trouvee                                         # La dernière étape commencée.


# Vrai si, à cette heure, l'horaire met le PNJ DANS cette maison, réveillé (étape « entrer » vers cette maison).
# Sert aux intérieurs : l'habitant n'y est montré qu'à ces heures-là (il n'est jamais à deux endroits à la fois).
static func est_dans(horaire: Array, maison: String, heure: float) -> bool:
	var e := etape_a(horaire, heure)                       # L'étape de cette heure-ci.
	if e < 0:                                              # Pas d'horaire : on ne sait pas, on dit non.
		return false
	return horaire[e][1] is String and horaire[e][1] == maison and horaire[e][2] == "entrer"   # Dans CETTE maison, éveillé.


# Vrai si c'est le soir ou la nuit (de 19 h à 5 h 30) : les villageois disent alors autre chose.
static func est_le_soir(heure: float) -> bool:
	return heure >= DEBUT_SOIR or heure < FIN_SOIR         # Après 19 h, ou avant 5 h 30.


# Vrai si l'action fait entrer le PNJ dans une maison.
static func entre_dedans(action: String) -> bool:
	return action == "entrer" or action == "dormir"        # Les deux actions « à l'intérieur ».


# Le CHEMIN le plus court (liste de directions : haut, bas, gauche, droite) d'une case à une autre,
# en contournant les murs, les objets et les personnes. Liste vide = pas de chemin (ou déjà arrivé).
# On utilise AStarGrid2D : l'outil de Godot qui trouve le plus court chemin sur une grille.
#   - qui            : celui qui marche (sa propre case ne le bloque pas) ;
#   - eviter_les_gens : faux = on ne compte que les murs et objets (les gens finiront par bouger).
# « autour » : ne chercher que dans ce rectangle (vide = toute la carte).
static func chemin(zone: Zone, depart: Vector2i, arrivee: Vector2i, qui: Node, eviter_les_gens := true, autour := Rect2i()) -> Array[Vector2i]:
	var directions: Array[Vector2i] = []                   # Le résultat.
	var bords := zone.bords_en_cases()                     # La carte, en cases.
	if autour.has_area():                                  # Une partie de la carte seulement.
		bords = bords.intersection(autour)
	if depart == arrivee or not bords.has_point(arrivee) or not bords.has_point(depart):
		return directions                                  # Déjà arrivé, ou hors de la carte.
	var grille := AStarGrid2D.new()                        # L'outil de recherche de chemin.
	grille.region = bords                                  # Il couvre toute la carte.
	grille.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER  # Jamais en diagonale (on marche case par case).
	grille.update()                                        # Il prépare sa grille (obligatoire après la région).
	for x in range(bords.position.x, bords.end.x):         # Chaque colonne...
		for y in range(bords.position.y, bords.end.y):     # ... et chaque rangée :
			var c := Vector2i(x, y)                        # la case.
			if c == arrivee or c == depart:                # Le départ et l'arrivée restent ouverts.
				continue
			if not _praticable(zone, c, qui, eviter_les_gens):  # Mur, objet (ou quelqu'un) ?
				grille.set_point_solid(c)                  # Case bloquée pour la recherche.
	var cases := grille.get_id_path(depart, arrivee)       # Les cases du chemin (départ compris).
	for i in range(1, cases.size()):                       # De case en case...
		directions.append(cases[i] - cases[i - 1])         # ... la direction du pas.
	return directions                                      # Le chemin, prêt à marcher.


# Vrai si on peut passer sur cette case (pour la recherche de chemin).
static func _praticable(zone: Zone, c: Vector2i, qui: Node, eviter_les_gens: bool) -> bool:
	if zone.est_libre(c, qui):                             # Libre : on passe.
		return true
	if eviter_les_gens:                                    # Occupée, et on évite tout le monde : non.
		return false
	if zone.obstacles and zone.obstacles.get_cell_source_id(c) != -1:  # Un obstacle du décor : non.
		return false
	return zone.occupants.get(c) is Personnage             # Une personne : on fait comme si elle allait bouger.


# La case libre la plus proche d'une case voulue (si quelqu'un ou quelque chose est déjà dessus).
static func case_libre_pres_de(zone: Zone, voulue: Vector2i, qui: Node) -> Vector2i:
	for rayon in 6:                                        # On cherche de plus en plus loin (0 à 5 cases).
		for dy in range(-rayon, rayon + 1):                # Chaque rangée du carré...
			for dx in range(-rayon, rayon + 1):            # ... et chaque colonne :
				if maxi(absi(dx), absi(dy)) != rayon:      # (seulement le tour du carré, l'intérieur est déjà vu)
					continue
				var c := voulue + Vector2i(dx, dy)         # La case essayée.
				if zone.est_libre(c, qui):                 # Libre ?
					return c                               # Trouvée.
	return voulue                                          # Rien trouvé : on garde la case voulue.
