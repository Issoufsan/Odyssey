# apparence_heros.gd : le LOOK du héros choisi dans le créateur de personnage.
# On garde deux choses :
#   - "choix" : pour chaque catégorie du catalogue (corps, coiffure...), le numéro de l'option choisie ;
#   - "calques" : la liste prête à dessiner (dossier de chaque image, profondeur, couleurs à remplacer).
# Apparence.charger_heros() sait dessiner cette liste : le héros en jeu a EXACTEMENT ce look.
# C'est une « ressource » Godot : on peut l'enregistrer dans un fichier (.tres) et la recharger.

class_name ApparenceHeros   # Utilisable partout sous le nom "ApparenceHeros".
extends Resource            # Une ressource : des données qu'on peut enregistrer.

const FICHIER := "user://apparence_heros.tres"   # Où le look est enregistré sur l'ordinateur du joueur.

@export var choix := {}             # Catégorie → numéro de l'option (ex : {"coiffure": 17, ...}).
@export var calques: Array = []     # Les calques à dessiner : [{dossier, profondeur, sources, cibles}, ...].


# Un look de départ (proche de l'ancien héros : peau olive, afro noire, habits clairs).
static func par_defaut() -> ApparenceHeros:
	var a := ApparenceHeros.new()
	for c in CatalogueApparence.CATEGORIES:            # D'abord : la 1re option partout...
		a.choix[c["id"]] = 0
	a.choix["peau"] = 2                                # ... puis peau olive,
	a.choix["yeux"] = 2                                # yeux marron,
	a.choix["coiffure"] = 17                           # afro,
	a.choix["couleur_cheveux"] = 0                     # cheveux noirs,
	a.choix["sourcils"] = 1                            # sourcils fins,
	a.choix["couleur_bas"] = 2                         # pantalon brun,
	a.choix["couleur_chaussures"] = 3                  # chaussures de cuir,
	a.choix["bas"] = 2                                 # pantalon bouffant,
	a.choix["couleur_dessus"] = 2                      # (par-dessus brun, s'il en met un)
	a.choix["couleur_accessoire"] = 9                  # (accessoires vert forêt)
	a.construire()
	return a


# Une copie indépendante (changer la copie ne change pas l'original).
func copie() -> ApparenceHeros:
	var a := ApparenceHeros.new()
	a.choix = choix.duplicate(true)
	a.construire()
	return a


# Le corps choisi : "masculin" ou "feminin".
func corps() -> String:
	return CatalogueApparence.CORPS[choix.get("corps", 0)]["valeur"]


# L'option choisie dans une catégorie (le dictionnaire du catalogue).
func option(id: String) -> Dictionary:
	var options: Array = CatalogueApparence.categorie(id)["options"]
	return options[clampi(int(choix.get(id, 0)), 0, options.size() - 1)]


# Change l'option d'une catégorie de "pas" crans (+1 = suivante, -1 = précédente), en sautant
# celles qui ne vont pas avec le corps (ex : la barbe pour un corps féminin). On boucle au bout.
func changer(id: String, pas: int) -> void:
	var options: Array = CatalogueApparence.categorie(id)["options"]
	var i := int(choix.get(id, 0))
	for _essai in options.size():                       # Au pire, on fait le tour une fois.
		i = posmod(i + pas, options.size())
		if CatalogueApparence.option_permise(options[i], corps()):
			break
	choix[id] = i
	valider()                                           # (Changer de corps peut rendre d'autres choix impossibles.)
	construire()


# Corrige les choix impossibles : numéro hors liste, ou option interdite pour ce corps (→ la 1re permise).
# Renvoie vrai si quelque chose a été corrigé.
func valider() -> bool:
	var corrige := false
	for c in CatalogueApparence.CATEGORIES:
		var options: Array = c["options"]
		var i := int(choix.get(c["id"], 0))
		if i < 0 or i >= options.size():                # Numéro impossible : on revient au début.
			i = 0
			corrige = true
		if c["id"] != "corps" and not CatalogueApparence.option_permise(options[i], corps()):
			i = options.find_custom(func(o): return CatalogueApparence.option_permise(o, corps()))
			corrige = true
		if int(choix.get(c["id"], -1)) != i:
			choix[c["id"]] = i
	return corrige


# Un look tiré au hasard, mais cohérent : couleurs naturelles et habits sobres le plus souvent,
# barbe seulement pour un corps masculin, accessoires de temps en temps.
static func aleatoire(hasard: RandomNumberGenerator = null) -> ApparenceHeros:
	if hasard == null:                                   # Pas de tirage imposé : un tirage neuf.
		hasard = RandomNumberGenerator.new()
		hasard.randomize()
	var a := ApparenceHeros.new()
	a.choix["corps"] = hasard.randi_range(0, 1)
	var corps := a.corps()
	a.choix["peau"] = hasard.randi_range(0, CatalogueApparence.PEAUX.size() - 1)
	a.choix["yeux"] = hasard.randi_range(0, CatalogueApparence.YEUX_NATURELS - 1) if hasard.randf() < 0.9 else hasard.randi_range(0, CatalogueApparence.YEUX.size() - 1)
	a.choix["nez"] = hasard.randi_range(0, CatalogueApparence.NEZ.size() - 1)
	a.choix["coiffure"] = hasard.randi_range(1, CatalogueApparence.COIFFURES.size() - 1)
	if corps == "masculin" and hasard.randf() < 0.04:
		a.choix["coiffure"] = 0                          # Rarement chauve (et jamais pour un corps féminin).
	a.choix["couleur_cheveux"] = hasard.randi_range(0, CatalogueApparence.CHEVEUX_NATURELS - 1) if hasard.randf() < 0.9 else hasard.randi_range(0, CatalogueApparence.CHEVEUX.size() - 1)
	a.choix["sourcils"] = hasard.randi_range(1, 2)       # Toujours des sourcils (sinon le visage est étrange).
	a.choix["barbe"] = hasard.randi_range(1, CatalogueApparence.BARBES.size() - 1) if corps == "masculin" and hasard.randf() < 0.35 else 0
	a.choix["haut"] = hasard.randi_range(0, CatalogueApparence.HAUTS.size() - 1)
	a.choix["couleur_haut"] = _couleur_tissu(hasard)
	a.choix["dessus"] = hasard.randi_range(1, CatalogueApparence.DESSUS.size() - 1) if hasard.randf() < 0.3 else 0
	a.choix["couleur_dessus"] = _couleur_tissu(hasard)
	a.choix["bas"] = _bas_au_hasard(hasard, corps)
	a.choix["couleur_bas"] = _couleur_tissu(hasard)
	a.choix["chaussures"] = hasard.randi_range(0, CatalogueApparence.CHAUSSURES.size() - 2)   # Jamais pieds nus au hasard.
	a.choix["couleur_chaussures"] = [2, 3, 4, 7, 12][hasard.randi_range(0, 4)]  # Brun, cuir, noyer, charbon, noir.
	a.choix["ceinture"] = hasard.randi_range(1, CatalogueApparence.CEINTURES.size() - 1) if hasard.randf() < 0.5 else 0
	a.choix["cou"] = hasard.randi_range(1, CatalogueApparence.COUS.size() - 1) if hasard.randf() < 0.25 else 0
	a.choix["tete"] = hasard.randi_range(1, CatalogueApparence.TETES.size() - 1) if hasard.randf() < 0.15 else 0
	a.choix["cape"] = hasard.randi_range(1, CatalogueApparence.CAPES.size() - 1) if hasard.randf() < 0.2 else 0
	a.choix["visage"] = hasard.randi_range(1, CatalogueApparence.VISAGES.size() - 1) if hasard.randf() < 0.08 else 0
	a.choix["couleur_accessoire"] = _couleur_tissu(hasard)
	a.valider()                                          # (Sécurité : corrige un choix interdit pour ce corps.)
	a.construire()
	return a


# Une couleur de tissu au hasard : sobre 9 fois sur 10.
static func _couleur_tissu(hasard: RandomNumberGenerator) -> int:
	if hasard.randf() < 0.9:
		return hasard.randi_range(0, CatalogueApparence.TISSUS_SOBRES - 1)
	return hasard.randi_range(0, CatalogueApparence.TISSUS.size() - 1)


# Un bas au hasard : jamais de jupe pour un corps masculin (on peut la choisir à la main).
static func _bas_au_hasard(hasard: RandomNumberGenerator, corps: String) -> int:
	var permis := []
	for i in CatalogueApparence.BAS.size():
		var o: Dictionary = CatalogueApparence.BAS[i]
		if CatalogueApparence.option_permise(o, corps) and (corps == "feminin" or not o["nom"].begins_with("Jupe")):
			permis.append(i)
	return permis[hasard.randi_range(0, permis.size() - 1)]


# Fabrique la liste des calques à dessiner d'après les choix (à refaire après chaque changement).
func construire() -> void:
	valider()
	calques.clear()
	var liste: Array = CatalogueApparence.CALQUES_FIXES.duplicate()   # Ombre, corps, tête, visage...
	for c in CatalogueApparence.CATEGORIES:                           # ... puis les calques de chaque choix.
		var o := option(c["id"])
		if c["id"] == "coiffure" and option("tete").get("cache_cheveux", false):
			continue                                     # Une capuche : les cheveux sont rentrés dedans.
		if o.has("calques"):
			liste.append_array(o["calques"])
	for n in liste.size():
		var calque: Array = liste[n]
		var sources := PackedColorArray()                # Les couleurs de base à remplacer...
		var cibles := PackedColorArray()                 # ... et leurs remplaçantes.
		var matieres: String = calque[2]
		for matiere in matieres.split("+", false):       # "peau+yeux" = deux matières dans la même image.
			var infos: Array = CatalogueApparence.MATIERES[matiere]
			sources.append_array(infos[1])
			cibles.append_array(option(infos[0])["couleurs"])
		calques.append({
			"dossier": CatalogueApparence.chemin_pour(calque[0], corps()),
			"profondeur": int(calque[1]),
			"sources": sources,
			"cibles": cibles,
			"ordre": int(calque[1]) * 100 + n,   # Pour trier : la profondeur, puis l'ordre de la liste (égalité).
		})
	calques.sort_custom(func(x, y): return x["ordre"] < y["ordre"])   # Du dessous au dessus.


# Le texte court d'un choix (ex : « Afro »), pour l'écran du créateur.
func nom_option(id: String) -> String:
	return option(id)["nom"]


# Enregistre le look dans le fichier du joueur.
func sauver(fichier := FICHIER) -> Error:
	return ResourceSaver.save(self, fichier)


# Recharge le look enregistré (ou null s'il n'y en a pas).
static func charger_fichier(fichier := FICHIER) -> ApparenceHeros:
	if not ResourceLoader.exists(fichier):
		return null
	var a := ResourceLoader.load(fichier, "", ResourceLoader.CACHE_MODE_IGNORE) as ApparenceHeros
	if a:
		a.construire()                                   # (Le catalogue a pu changer depuis : on refait la liste.)
	return a
