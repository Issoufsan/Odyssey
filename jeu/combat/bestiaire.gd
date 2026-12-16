# bestiaire.gd : MÉMOIRE DES FAIBLESSES des monstres rencontrés en combat.
# Chaque élément ESSAYÉ contre un monstre est noté ici, fort ou faible : combat.gd trie (seules ses faiblesses s'affichent sur sa fiche).

class_name Bestiaire  # Utilisable partout sous le nom « Bestiaire ».
extends RefCounted    # De simples données statiques (rien à afficher).

# Identifiant du monstre ("loup", "gobelin"...) → tableau des éléments déjà essayés contre lui.
static var faiblesses := {}


# Note qu'on connaît la faiblesse « element » pour le monstre « id ». Renvoie vrai si c'est nouveau.
static func noter(id: String, element: String) -> bool:
	if id.is_empty():                                       # Ignore les identifiants vides (ex : héros).
		return false                                        # Rien à noter.
	if not faiblesses.has(id):                              # Première faiblesse découverte pour ce monstre :
		faiblesses[id] = []                                 # ... on crée sa liste.
	var liste: Array = faiblesses[id]                       # Récupère la liste des faiblesses connues.
	if element in liste:                                    # Déjà connue :
		return false                                        # ... pas de nouveauté.
	liste.append(element)                                   # Ajoute la nouvelle faiblesse.
	return true                                             # Signale que c'est une découverte.


# Renvoie vrai si la faiblesse « element » du monstre « id » a déjà été découverte.
static func connait(id: String, element: String) -> bool:
	if not faiblesses.has(id):                              # Monstre encore inconnu :
		return false                                        # ... rien de découvert.
	return element in faiblesses[id]                        # Vrai si l'élément est dans sa liste.


# Renvoie la liste (copiée) des faiblesses connues pour le monstre « id ».
static func connues(id: String) -> Array:
	if not faiblesses.has(id):                              # Monstre encore inconnu :
		return []                                           # ... liste vide.
	return (faiblesses[id] as Array).duplicate()            # Copie pour éviter de modifier la mémoire par erreur.


# Oublie toutes les faiblesses découvertes (nouvelle partie).
static func reinitialiser() -> void:
	faiblesses.clear()                                      # Vide le dictionnaire.


# Exporte le bestiaire en données simples pour la sauvegarde.
static func vers_donnees() -> Dictionary:
	var copie := {}                                         # Dictionnaire de sauvegarde.
	for id: String in faiblesses:                           # Pour chaque monstre connu :
		copie[id] = (faiblesses[id] as Array).duplicate()   # ... copie sa liste d'éléments.
	return copie                                            # Renvoie le dictionnaire prêt à sauver.


# Recharge le bestiaire depuis les données d'une sauvegarde.
static func depuis_donnees(d: Dictionary) -> void:
	reinitialiser()                                         # Repart d'un bestiaire vide.
	for id in d:                                            # Pour chaque entrée sauvegardée :
		if d[id] is Array:                                  # Vérifie que la valeur est bien une liste :
			var liste := []                                 # ... prépare une liste propre...
			for elem in d[id]:                              # ... recopie chaque élément en texte...
				liste.append(str(elem))                     # ... dans la liste.
			faiblesses[str(id)] = liste                     # Enregistre les faiblesses de ce monstre.
