# inventaire.gd : une GRILLE DE CASES qui contient des objets : le sac du héros, un coffre, une bibliothèque...
# Chaque case est vide (null) ou contient une PILE : {"id": "pomme", "n": 3} (3 pommes).
# Comme dans Minecraft : les objets pareils s'empilent jusqu'à leur maximum (voir catalogue_objets.gd).

class_name Inventaire  # Utilisable partout sous le nom « Inventaire ».
extends RefCounted     # De simples données (l'affichage est dans fenetre_inventaire.gd).

signal change  # Envoyé à chaque changement du contenu (l'affichage se met à jour).

const ORDRE_TRI := ["potion", "nourriture", "arme", "armure", "habit", "outil", "materiau", "livre", "tresor"]   # L'ordre du tri (les catégories du catalogue).

var cases: Array = []  # Les cases, dans l'ordre (de gauche à droite, puis ligne suivante).


# Crée une grille de « taille » cases vides.
func _init(taille := 12) -> void:
	cases.resize(taille)                                         # Toutes les cases, vides (null).


# Une nouvelle pile (un petit dictionnaire).
static func pile(id: String, n := 1) -> Dictionary:
	return {"id": id, "n": n}                                    # L'objet et combien.


# Le nombre de cases.
func taille() -> int:
	return cases.size()                                          # Combien de cases.


# Agrandit la grille (le sac qui grandit : besace → sac → ...). Les objets restent à leur place.
func agrandir(nouvelle_taille: int) -> void:
	if nouvelle_taille > cases.size():                           # Seulement pour grandir :
		cases.resize(nouvelle_taille)                            #   les nouvelles cases sont vides,
		change.emit()                                            #   et on prévient l'affichage.


# Vide tout et remet la grille à cette taille (début de partie).
func tout_vider(nouvelle_taille: int) -> void:
	cases.clear()                                                # Plus rien...
	cases.resize(nouvelle_taille)                                # ... des cases vides.
	change.emit()                                                # On prévient.


# La pile d'une case (une COPIE : la modifier ne change pas le sac), ou null si la case est vide.
func pile_a(i: int) -> Variant:
	if i < 0 or i >= cases.size() or cases[i] == null:           # Hors de la grille, ou vide :
		return null                                              #   rien.
	return (cases[i] as Dictionary).duplicate()                  # Une copie de la pile.


# Vrai si la case est vide.
func est_vide(i: int) -> bool:
	return pile_a(i) == null                                     # Pas de pile.


# Met une pile dans une case (null ou 0 objet = la case devient vide).
func mettre(i: int, p: Variant) -> void:
	if i < 0 or i >= cases.size():                               # Hors de la grille :
		return                                                   #   rien.
	cases[i] = null if (p == null or int(p["n"]) <= 0) else (p as Dictionary).duplicate()   # La pile (ou rien).
	change.emit()                                                # On prévient.


# Vide une case.
func vider(i: int) -> void:
	mettre(i, null)                                              # Une case sans pile.


# Combien de cet objet en tout (toutes les cases).
func compter(id: String) -> int:
	var total := 0                                               # Le compte.
	for p in cases:                                              # Chaque case...
		if p != null and p["id"] == id:                          # ... qui contient cet objet,
			total += int(p["n"])                                 # ... ajoute son nombre.
	return total                                                 # Le total.


# Combien de cet objet on peut encore ranger (piles pas pleines + cases vides).
func place_pour(id: String) -> int:
	var max_pile := CatalogueObjets.max_pile(id)                 # Le maximum par pile.
	var place := 0                                               # La place libre.
	for p in cases:                                              # Chaque case :
		if p == null:                                            #   vide : une pile entière,
			place += max_pile
		elif p["id"] == id:                                      #   le même objet : ce qui manque à la pile.
			place += maxi(0, max_pile - int(p["n"]))
	return place                                                 # La place totale.


# Vrai si aucune case n'est vide.
func est_plein() -> bool:
	return not cases.has(null)                                   # Plus une seule case vide.


# Ajoute « n » objets : d'abord sur les piles du même objet, puis dans les cases vides.
# Renvoie combien n'ont PAS trouvé de place (0 = tout est rangé).
func ajouter(id: String, n := 1) -> int:
	var reste := n                                               # Ce qu'il reste à ranger.
	var max_pile := CatalogueObjets.max_pile(id)                 # Le maximum par pile.
	for i in cases.size():                                       # 1. Compléter les piles du même objet.
		var p = cases[i]                                         #   La pile de la case.
		if reste > 0 and p != null and p["id"] == id and int(p["n"]) < max_pile:
			var mis := mini(reste, max_pile - int(p["n"]))       #   Ce qu'on peut y mettre.
			p["n"] = int(p["n"]) + mis                           #   Ajouté.
			reste -= mis                                         #   Il en reste moins.
	for i in cases.size():                                       # 2. Puis les cases vides.
		if reste > 0 and cases[i] == null:                       #   Une case vide :
			var mis := mini(reste, max_pile)                     #   une pile (au plus le maximum),
			cases[i] = pile(id, mis)                             #   posée.
			reste -= mis                                         #   Il en reste moins.
	if reste != n:                                               # Quelque chose a changé :
		change.emit()                                            #   on prévient.
	return reste                                                 # Ce qui n'a pas de place.


# Retire « n » objets (en partant de la fin). Refuse (renvoie faux) s'il n'y en a pas assez.
func retirer(id: String, n := 1) -> bool:
	if compter(id) < n:                                          # Pas assez :
		return false                                             #   on ne touche à rien.
	var reste := n                                               # Ce qu'il reste à retirer.
	for i in range(cases.size() - 1, -1, -1):                    # Depuis la dernière case...
		var p = cases[i]                                         # ... chaque pile...
		if reste > 0 and p != null and p["id"] == id:            # ... de cet objet :
			var pris := mini(reste, int(p["n"]))                 #   on en prend ce qu'on peut,
			p["n"] = int(p["n"]) - pris
			reste -= pris
			if int(p["n"]) <= 0:                                 #   pile vide : la case se vide.
				cases[i] = null
	change.emit()                                                # On prévient.
	return true                                                  # C'est fait.


# TRIE la grille : réunit les piles pareilles, puis range par genre d'objet (ordre de ORDRE_TRI) et par nom.
func trier() -> void:
	var total := {}                                              # Combien de chaque objet.
	for p in cases:
		if p != null:
			total[p["id"]] = int(total.get(p["id"], 0)) + int(p["n"])
	var ids := total.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var ra := _rang_tri(a)
		var rb := _rang_tri(b)
		return ra < rb if ra != rb else CatalogueObjets.nom(a).naturalnocasecmp_to(CatalogueObjets.nom(b)) < 0)
	cases.fill(null)                                             # On vide, puis on remet dans l'ordre.
	for id: String in ids:
		ajouter(id, total[id])
	change.emit()                                                # (même si la grille était vide)


# La place d'un objet dans le tri : d'abord ce qui sert en route, puis l'équipement, puis le reste.
static func _rang_tri(id: String) -> int:
	var rang := ORDRE_TRI.find(CatalogueObjets.categorie(id))
	return ORDRE_TRI.size() if rang < 0 else rang


# Le contenu sous forme de données simples (pour la sauvegarde).
func vers_donnees() -> Array:
	return cases.duplicate(true)                                 # Une copie complète.


# Recharge le contenu depuis des données simples (sauvegarde).
func depuis_donnees(donnees: Array) -> void:
	cases = donnees.duplicate(true)                              # Une copie complète.
	change.emit()                                                # On prévient.
