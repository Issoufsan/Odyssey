# donnees.gd : lit les fichiers du dossier "donnees/" au lancement du jeu.
#   - donnees/tableaux/*.csv : tout ce qui se règle facilement (objets, armes, ennemis, réglages, météo,
#     villageois et leurs horaires, astuces...). À ouvrir dans Excel ou LibreOffice.
#   - donnees/villageois.json et conversations.json : les dialogues (trop complexes pour un tableau).
# Chargé automatiquement au lancement (autoload "Donnees"), EN PREMIER : les autres systèmes s'en servent dès leur création.

extends Node  # Un simple "Node" : ce script ne dessine rien, il garde les données en mémoire.

const TABLEAUX := "res://donnees/tableaux/"   # Le dossier des tableaux.

var villageois: Dictionary = {}     # Les villageois : fiche + horaires (tableaux) + dialogues (villageois.json).
var conversations: Dictionary = {}  # Tout le contenu de donnees/conversations.json (ce que les villageois se disent).
var armes: Dictionary = {}          # Les armes (armes.csv + attaques.csv) : nom, icône, 4 attaques...
var objets: Dictionary = {}         # Les objets (objets.csv) : nourriture, potions, trophées...
var ennemis: Dictionary = {}        # Les ennemis (ennemis.csv + ennemis_attaques.csv + butin.csv).
var reglages: Dictionary = {}       # Les réglages du jeu (reglages_jeu.csv) : nom -> valeur (texte).
var meteo: Dictionary = {}          # Les temps possibles (meteo.csv).
var lieux: Dictionary = {}          # Les lieux du monde où l'on peut voyager (lieux.csv).
var textes: Dictionary = {}         # Les petits textes (textes.csv) : type -> liste de phrases.

const DOSSIER_ICONES := "res://assets/graphismes/lpc/objets/icones/rpg/"  # Où sont rangées les icônes.


# Appelée dès la création (avant même _ready) : on lit tout de suite les fichiers,
# pour que le héros, l'horloge ou la météo puissent lire leurs réglages en démarrant.
func _init() -> void:
	reglages = {}
	for ligne in _lire_tableau(TABLEAUX + "reglages_jeu.csv"):
		reglages[ligne["Réglage"]] = ligne["Valeur"]
	_lire_armes()                                                   # Les armes et leurs attaques.
	_lire_objets()                                                  # Les objets.
	_lire_ennemis()                                                 # Les ennemis, leurs attaques et leur butin.
	_lire_villageois()                                              # Les villageois (fiche, horaires, dialogues).
	conversations = _lire_json("res://donnees/conversations.json")  # Les conversations.
	meteo = {}
	for ligne in _lire_tableau(TABLEAUX + "meteo.csv"):
		meteo[ligne["Identifiant"]] = {
			"nom": ligne["Nom affiché"],
			"poids": _nombre(ligne["Fréquence"]),
			"pluie": _decimal(ligne["Pluie (0 à 1)"]),
			"brouillard": _decimal(ligne["Brouillard (0 à 1)"]),
			"teinte": Color(_decimal(ligne["Ciel rouge"]), _decimal(ligne["Ciel vert"]), _decimal(ligne["Ciel bleu"])),
		}
	lieux = {}
	for ligne in _lire_tableau(TABLEAUX + "lieux.csv"):
		lieux[ligne["Identifiant"]] = {"titre": ligne["Nom"], "sous_titre": ligne["Sous-titre"], "scene": ligne["Scène"]}
	textes = {}
	for ligne in _lire_tableau(TABLEAUX + "textes.csv"):
		if not textes.has(ligne["Type"]):
			textes[ligne["Type"]] = []
		textes[ligne["Type"]].append(ligne["Texte"])


# Un réglage de reglages_jeu.csv. Le type de "defaut" dit ce qu'on veut : nombre entier, nombre à virgule ou texte.
# Ex : Donnees.reglage("chance_fuite", 65) -> 65 (ou la valeur du tableau).
func reglage(nom: String, defaut = 0):
	if not reglages.has(nom) or str(reglages[nom]) == "":       # Pas dans le tableau : valeur par défaut.
		return defaut
	var texte: String = reglages[nom]
	if defaut is int:
		return _nombre(texte)
	if defaut is float:
		return _decimal(texte)
	return texte


# Les phrases d'un type de textes.csv (ex : "astuce"). Une liste vide si le type n'existe pas.
func phrases(type: String) -> Array:
	return textes.get(type, [])


# Lit ennemis.csv, ennemis_attaques.csv et butin.csv.
func _lire_ennemis() -> void:
	ennemis = {}
	for ligne in _lire_tableau(TABLEAUX + "ennemis.csv"):
		ennemis[ligne["Identifiant"]] = {
			"nom": ligne["Nom"],
			"type": ligne["Apparence"],                             # "gobelin" ou "loup" : comment découper son image.
			"pv": _nombre(ligne["Vie (PV)"]),
			"pieces": [_nombre(ligne["Pièces min"]), _nombre(ligne["Pièces max"])],
			"taille": _decimal(ligne["Taille"], 1.0),
			"teinte": [_decimal(ligne["Couleur rouge"], 1.0), _decimal(ligne["Couleur vert"], 1.0), _decimal(ligne["Couleur bleu"], 1.0)],
			"image": ligne["Image"],
			"attaques": [],
			"butin": [],
		}
	for ligne in _lire_tableau(TABLEAUX + "ennemis_attaques.csv"):
		if not ennemis.has(ligne["Ennemi"]):
			push_error("ennemis_attaques.csv : l'ennemi '%s' n'existe pas" % ligne["Ennemi"])
			continue
		var attaque := {
			"nom": ligne["Attaque"],
			"degats": [_nombre(ligne["Dégâts min"]), _nombre(ligne["Dégâts max"])],
			"precision": _nombre(ligne["Précision (%)"]),
			"poids": max(1, _nombre(ligne["Fréquence"])),
			"texte": ligne["Texte"],
		}
		match ligne["Effet"].to_lower():                            # Les effets spéciaux :
			"vol": attaque["vol"] = [_nombre(ligne["Vol min"]), _nombre(ligne["Vol max"])]   # vole des pièces,
			"rien": attaque["rien"] = true                          # ne fait rien (se moque),
			"renfort": attaque["renfort"] = true                    # rend tous les ennemis plus forts.
		ennemis[ligne["Ennemi"]]["attaques"].append(attaque)
	for ligne in _lire_tableau(TABLEAUX + "butin.csv"):
		if not ennemis.has(ligne["Ennemi"]):
			push_error("butin.csv : l'ennemi '%s' n'existe pas" % ligne["Ennemi"])
			continue
		var id: String = ligne["Objet ou arme"]
		var type := "arme" if armes.has(id) else "objet"           # Une arme ou un objet ?
		ennemis[ligne["Ennemi"]]["butin"].append({type: id, "chance": _nombre(ligne["Chance (%)"]), "quantite": max(1, _nombre(ligne["Quantité"]))})


# Lit villageois.json (dialogues), puis y ajoute la fiche (villageois.csv) et les horaires (routines.csv).
func _lire_villageois() -> void:
	villageois = _lire_json("res://donnees/villageois.json")
	for ligne in _lire_tableau(TABLEAUX + "villageois.csv"):
		var id: String = ligne["Identifiant"]
		if not villageois.has(id):
			villageois[id] = {}                                     # Un villageois sans dialogues propres.
		villageois[id]["nom"] = ligne["Nom"]
		villageois[id]["metier"] = ligne["Métier"]
		villageois[id]["caractere"] = ligne["Caractère"]
		villageois[id]["apparence"] = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % ligne["Apparence"]
		villageois[id]["vitesse"] = _decimal(ligne["Vitesse de marche (pixels par image)"], 2.0)
		villageois[id]["routine"] = []
	for ligne in _lire_tableau(TABLEAUX + "routines.csv"):
		var id: String = ligne["Villageois"]
		if not villageois.has(id) or not villageois[id].has("routine"):
			push_error("routines.csv : le villageois '%s' n'est pas dans villageois.csv" % id)
			continue
		villageois[id]["routine"].append({"de": ligne["À partir de"], "lieu": ligne["Lieu"], "activite": ligne["Activité"]})
	for id in villageois:                                           # On trie chaque emploi du temps par heure.
		if id.begins_with("_") or not villageois[id].has("routine"):
			continue
		villageois[id]["routine"].sort_custom(func(a, b): return a["de"] < b["de"])


# Lit donnees/tableaux/armes.csv et attaques.csv (modifiables dans Excel ou LibreOffice).
func _lire_armes() -> void:
	armes = {}
	for ligne in _lire_tableau(TABLEAUX + "armes.csv"):
		armes[ligne["Identifiant"]] = {
			"nom": ligne["Nom"],                                    # Le nom affiché.
			"prix": _nombre(ligne["Prix (pièces)"]),                # Le prix chez le marchand.
			"description": ligne["Description"],                    # Le texte du sac.
			"icone": ligne["Icône"],                                # L'icône (dossier des icônes).
			"dossier": ligne["Dossier des images"],                 # Les images de l'arme dans les mains du héros.
			"attaques": [],                                         # Rempli juste après, avec attaques.csv.
		}
	for ligne in _lire_tableau(TABLEAUX + "attaques.csv"):
		var arme: String = ligne["Arme"]
		if not armes.has(arme):                                     # Faute de frappe dans la colonne "Arme" ?
			push_error("attaques.csv : l'arme '%s' n'existe pas dans armes.csv" % arme)
			continue
		armes[arme]["attaques"].append({                            # On range chaque attaque avec son arme.
			"nom": ligne["Attaque"],
			"degats": [_nombre(ligne["Dégâts min"]), _nombre(ligne["Dégâts max"])],
			"precision": _nombre(ligne["Précision (%)"]),
			"critique": _nombre(ligne["Critique (%)"]),
			"cible": ligne["Cible"],                                # "un", "tous" ou "soi".
			"coups": max(1, _nombre(ligne["Coups"])),               # Au moins 1 coup.
			"etourdit": _nombre(ligne["Étourdit (%)"]),
			"saignement": 1 if _oui(ligne["Saignement"]) else 0,
			"garde": _oui(ligne["Garde"]),
			"riposte": _oui(ligne["Riposte"]),
			"concentration": _oui(ligne["Concentration"]),
			"projectile": _oui(ligne["À distance"]),
			"texte": ligne["Description"],
			"anim": ligne["Animation"],
			"icone": ligne["Icône"],
		})


# Lit donnees/tableaux/objets.csv.
func _lire_objets() -> void:
	objets = {}
	for ligne in _lire_tableau(TABLEAUX + "objets.csv"):
		var coeurs: float = ligne["Soin (cœurs)"].replace(",", ".").to_float()   # Accepte "0,5" comme "0.5".
		var description: String = ligne["Description"]
		if coeurs > 0:                                              # On écrit le soin tout seul dans la description (toujours juste).
			var texte_coeurs := str(coeurs).trim_suffix(".0").replace(".", ",")
			description = "Rend %s cœur%s. %s" % [texte_coeurs, "s" if coeurs > 1 else "", description]
		objets[ligne["Identifiant"]] = {
			"nom": ligne["Nom"],
			"categorie": ligne["Catégorie"],
			"soin": int(roundf(coeurs * 2.0)),                     # Le jeu compte en demi-cœurs.
			"prix": _nombre(ligne["Prix (pièces)"]),
			"pile": max(1, _nombre(ligne["Par case"])),             # Combien on en porte dans une case du sac.
			"quete": _oui(ligne["Objet de mission"]),               # Un objet de mission ne se jette pas.
			"description": description,
			"icone": ligne["Icône"],
		}


# Lit un tableau .csv (colonnes séparées par des ";") : renvoie une liste de lignes,
# chaque ligne étant un dictionnaire "titre de colonne" -> valeur.
func _lire_tableau(chemin: String) -> Array:
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		push_error("Tableau introuvable : " + chemin)
		return []
	var titres := fichier.get_csv_line(";")                         # La 1re ligne : les titres des colonnes.
	if titres.size() > 0:
		titres[0] = titres[0].trim_prefix("﻿")                 # (Excel ajoute un caractère invisible au début.)
	var lignes: Array = []
	while not fichier.eof_reached():
		var valeurs := fichier.get_csv_line(";")
		if valeurs.size() < 2 or valeurs[0].strip_edges() == "":   # Ligne vide : on l'ignore.
			continue
		var ligne := {}
		for i in titres.size():                                     # Chaque valeur va sous le titre de sa colonne.
			ligne[titres[i].strip_edges()] = valeurs[i].strip_edges() if i < valeurs.size() else ""
		lignes.append(ligne)
	return lignes


# Transforme un texte en nombre entier ("12" -> 12, case vide -> 0).
func _nombre(texte: String) -> int:
	return int(texte.replace(",", ".").to_float())


# Transforme un texte en nombre à virgule ("0,5" -> 0.5). Case vide -> "defaut".
func _decimal(texte: String, defaut: float = 0.0) -> float:
	if texte.strip_edges() == "":
		return defaut
	return texte.replace(",", ".").to_float()


# Vrai si la case contient "oui" (ou "x", "vrai", "1").
func _oui(texte: String) -> bool:
	return texte.strip_edges().to_lower() in ["oui", "x", "vrai", "1"]


# Renvoie l'image d'une icône à partir de son nom (ex : "W_Sword001").
func icone(nom: String) -> Texture2D:
	var chemin := DOSSIER_ICONES + nom + ".png"
	if ResourceLoader.exists(chemin):   # L'icône existe :
		return load(chemin)             # on la charge.
	return null                         # Sinon : pas d'icône.


# Renvoie les infos d'une arme ou d'un objet, quel qu'il soit (ou un dictionnaire vide).
func info(identifiant: String) -> Dictionary:
	if armes.has(identifiant):
		return armes[identifiant]
	return objets.get(identifiant, {})


# Lit un fichier JSON et renvoie son contenu sous forme de dictionnaire (clé -> valeur).
func _lire_json(chemin: String) -> Dictionary:
	var fichier := FileAccess.open(chemin, FileAccess.READ)   # On ouvre le fichier en lecture.
	if fichier == null:                                       # Si on n'a pas pu l'ouvrir :
		push_error("Fichier introuvable : " + chemin)         # on affiche une erreur dans Godot,
		return {}                                             # et on renvoie un dictionnaire vide.
	var contenu = JSON.parse_string(fichier.get_as_text())    # On transforme le texte JSON en données utilisables.
	if contenu == null:                                       # Si le JSON est mal écrit (virgule oubliée...) :
		push_error("Erreur d'écriture dans " + chemin)        # on le signale,
		return {}                                             # et on renvoie un dictionnaire vide.
	return contenu                                            # Tout va bien : on renvoie les données.
