# carte.gd : le "cerveau" d'une carte (village, forêt, intérieur...).
# Il sait quelles cases sont bloquées (murs, eau, objets), qui se tient sur quelle case,
# et il calcule les chemins des villageois pour aller d'un endroit à un autre.
# Ce script est posé sur le nœud principal de chaque carte (ex : "Village").

class_name Carte  # Nom du script, utilisable partout sous le nom "Carte".
extends Node2D    # Node2D = un élément du monde 2D.

const TAILLE_CASE := 32  # Taille d'une case en pixels.

@export var nom_du_lieu := ""        # Le nom affiché en arrivant (ex : "Valcreux").
@export var zoom_camera := 1.0       # Zoom de la caméra sur cette carte (1 = normal).
@export var meteo_visible := true    # Faux pour les intérieurs (pas de pluie dans les maisons !).

var sol: TileMapLayer         # Calque du sol : il définit la taille de la carte.
var obstacles: TileMapLayer   # Calque des obstacles : ses tuiles bloquent le passage.

var grille := AStarGrid2D.new()    # Outil de Godot qui calcule le plus court chemin sur une grille ("A étoile").
var occupants := {}                # Qui se tient sur quelle case : case -> personnage.
var reservations := {}             # Cases visées par un villageois (sa destination) : case -> villageois.


# Appelée quand la carte entre dans le jeu, AVANT ses enfants : on l'étiquette "carte"
# pour que le héros et les villageois puissent la retrouver dès leur démarrage.
func _enter_tree() -> void:
	add_to_group("carte")
	sol = $Sol              # On récupère tout de suite les calques :
	obstacles = $Obstacles  # le héros et les villageois en ont besoin dès leur démarrage.


# Appelée une fois au démarrage (après les enfants) : on prépare la grille des chemins.
func _ready() -> void:
	grille.region = sol.get_used_rect()                          # La grille a la taille du sol.
	grille.cell_size = Vector2(TAILLE_CASE, TAILLE_CASE)          # Chaque case fait 32 × 32 pixels.
	grille.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER        # Pas de diagonale : on marche case par case.
	grille.update()                                               # On applique ces réglages.
	for case in obstacles.get_used_cells():                       # Chaque tuile du calque "Obstacles"...
		_bloquer(case)                                            # ... bloque sa case.
	for decor in get_tree().get_nodes_in_group("decors"):         # Chaque objet de décor (puits, étal...)...
		for case in decor.cases_occupees():                       # ... bloque les cases sous son pied.
			_bloquer(case)


# Marque une case comme infranchissable (si elle est bien dans la carte).
func _bloquer(case: Vector2i) -> void:
	if grille.is_in_boundsv(case):
		grille.set_point_solid(case, true)


# Vrai si la case est dans la carte et n'est pas bloquée par un mur, de l'eau ou un objet.
func est_praticable(case: Vector2i) -> bool:
	return grille.is_in_boundsv(case) and not grille.is_point_solid(case)


# Vrai si "personnage" peut aller sur la case : praticable, et personne d'autre dessus.
func est_libre(case: Vector2i, personnage: Node = null) -> bool:
	if not est_praticable(case):                  # Mur, eau, objet ou bord de carte :
		return false                              # interdit.
	var occupant = occupants.get(case)            # Qui est sur cette case ? (null = personne)
	return occupant == null or occupant == personnage  # Libre s'il n'y a personne, ou si c'est lui-même.


# Le personnage déclare qu'il se tient (ou va se tenir) sur cette case.
func occuper(case: Vector2i, personnage: Node) -> void:
	occupants[case] = personnage


# Le personnage quitte cette case (seulement si c'est bien lui qui l'occupait).
func liberer(case: Vector2i, personnage: Node) -> void:
	if occupants.get(case) == personnage:
		occupants.erase(case)


# Un villageois réserve sa case de destination (pour que deux villageois ne visent pas la même).
func reserver(case: Vector2i, villageois: Node) -> void:
	for ancienne in reservations.keys():          # On efface d'abord son ancienne réservation.
		if reservations[ancienne] == villageois:
			reservations.erase(ancienne)
	reservations[case] = villageois               # Puis on enregistre la nouvelle.


# Calcule le chemin (liste de cases) entre deux cases, en contournant murs et objets.
# "a_eviter" : cases à contourner en plus (par exemple un villageois qui bloque le passage).
func chemin(depart: Vector2i, arrivee: Vector2i, a_eviter: Array = []) -> Array[Vector2i]:
	if not est_praticable(arrivee) or not grille.is_in_boundsv(depart):  # Destination impossible :
		return []                                                       # pas de chemin.
	var bloquees_temporairement: Array[Vector2i] = []                   # Cases bloquées juste pour ce calcul.
	for case in a_eviter:
		if est_praticable(case) and case != arrivee:                    # On les bloque provisoirement...
			grille.set_point_solid(case, true)
			bloquees_temporairement.append(case)
	var resultat := grille.get_id_path(depart, arrivee)                 # Godot calcule le plus court chemin.
	for case in bloquees_temporairement:                                # ... puis on les débloque.
		grille.set_point_solid(case, false)
	if not resultat.is_empty():                                         # Le chemin commence par la case de départ :
		resultat.remove_at(0)                                           # on la retire (on y est déjà).
	return resultat


# Trouve une case libre proche de "centre" (à "rayon" cases maximum), atteignable par le villageois.
# Sert quand plusieurs villageois vont au même endroit (le puits, la place...) : chacun trouve sa place.
func case_libre_pres_de(centre: Vector2i, villageois: Node, rayon: int) -> Vector2i:
	for distance in rayon + 1:                                    # On cherche d'abord tout près, puis de plus en plus loin.
		var candidates: Array[Vector2i] = []
		for dx in range(-distance, distance + 1):                 # Toutes les cases à cette distance exacte du centre.
			for dy in range(-distance, distance + 1):
				if abs(dx) + abs(dy) == distance:
					candidates.append(centre + Vector2i(dx, dy))
		candidates.shuffle()                                      # Dans un ordre au hasard (pour varier).
		for case in candidates:
			var occupant = occupants.get(case)
			var reserve = reservations.get(case)
			if not est_praticable(case):                          # Case bloquée : suivante.
				continue
			if occupant != null and occupant != villageois:       # Quelqu'un d'autre s'y trouve : suivante.
				continue
			if reserve != null and reserve != villageois:         # Un autre villageois l'a réservée : suivante.
				continue
			if case == villageois.case or not chemin(villageois.case, case).is_empty():  # Il peut y aller ?
				return case                                       # C'est bon : on la garde.
	return centre                                                 # Rien trouvé : on vise le centre quand même.


# Renvoie le point de rendez-vous (Lieu) qui porte ce nom, par exemple "forge" ou "puits".
func lieu(nom: String) -> Lieu:
	for point in get_tree().get_nodes_in_group("lieux"):
		if point.name == nom:
			return point
	push_warning("Lieu introuvable : " + nom)   # Faute de frappe dans villageois.json ?
	return null


# Renvoie ce avec quoi on peut interagir sur une case : un personnage, ou un objet (panneau, puits, porte...).
func interactif_en(case: Vector2i) -> Node:
	var occupant = occupants.get(case)                         # Un personnage sur cette case ?
	if occupant != null and occupant.has_method("interagir"):
		return occupant
	for decor in get_tree().get_nodes_in_group("decors"):      # Sinon, un objet qui couvre cette case ?
		if decor.est_interactif() and case in decor.cases_occupees():
			return decor
	return null                                                # Rien d'intéressant ici.
