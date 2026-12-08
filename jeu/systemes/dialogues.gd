# dialogues.gd : le MOTEUR DES DIALOGUES À CHOIX. Les textes, eux, sont dans jeu/dialogues/ (un fichier par lieu) :
#   jeu/dialogues/valcreux.gd (les villageois), jeu/dialogues/essai.gd (le bac à sable).
# Le FORMAT des données est expliqué en tête de jeu/dialogues/valcreux.gd.
#
# Ce que fait ce moteur :
#   1. il choisit ce que dit un personnage : la PREMIÈRE conversation de sa liste dont les conditions sont vraies
#      (heure, jour, météo, drapeau, quête, affinité, lieu) ;
#   2. il ouvre la boîte de dialogue avec ses répliques, puis les CHOIX du héros (2 ou 3 réponses) ;
#   3. quand le joueur choisit : il applique les CONSÉQUENCES (affinité, drapeau, quête, objet), montre la réaction
#      (« ♥ » si l'affinité monte, « 💢 » si elle baisse), puis la réponse du personnage (et d'autres choix s'il y en a) ;
#   4. il se souvient des choix DÉJÀ VUS (la boîte les écrit plus pâles) : leurs conséquences ne comptent qu'UNE fois.
# Le héros parle SEULEMENT par ces choix (décision du 2026-12-06).
# Les répliques de QUÊTE (emotes.gd, donnees_quetes.gd) passent toujours AVANT (la quête de Léna reste la même).
# Tout est « static » : lu partout avec « Dialogues. ». Sauvegardé avec l'amitié (Amitie.vers_donnees).

class_name Dialogues  # Utilisable partout sous le nom « Dialogues ».
extends RefCounted    # De simples données (rien à dessiner).

# Les fichiers de dialogues (chacun a un « const PERSONNAGES := {...} »). Ajouter ici un nouveau lieu.
const FICHIERS := [
	preload("res://jeu/dialogues/valcreux.gd"),           # Valcreux, les champs, la Lisière.
	preload("res://jeu/dialogues/essai.gd"),              # Le bac à sable des dialogues.
	preload("res://jeu/dialogues/essai_compagnons.gd"),   # Le bac à sable des compagnons (Lysa).
]

# Les moments de la journée (condition « moment ») : [heure de début, nom]. Avant 5 h 30 : « nuit ».
const MOMENTS := [
	[5.5, "matin"],          # 5 h 30 - 11 h 30.
	[11.5, "midi"],          # 11 h 30 - 14 h.
	[14.0, "apres_midi"],    # 14 h - 18 h 30.
	[18.5, "soir"],          # 18 h 30 - 21 h 30.
	[21.5, "nuit"],          # 21 h 30 - 5 h 30.
]
const LISIERE := "res://jeu/cartes/valcreux/lisiere.gd"   # (Ses souvenirs : la hache d'Osric, le cercle de champignons.)

static var drapeaux := {}   # Les drapeaux d'histoire : nom -> vrai (ex : "roland_banc" quand on a parlé avec Roland).
static var vus := {}        # Les choix (et conversations « une_fois ») déjà vus : clé -> vrai.


# Tout oublier (nouvelle partie, tests).
static func reinitialiser() -> void:
	drapeaux.clear()                                             # Aucun drapeau...
	vus.clear()                                                  # ... aucun choix vu.


# ------------------------------------------------------------------ LES CONDITIONS

# Le moment de la journée pour une heure : "matin", "midi", "apres_midi", "soir" ou "nuit".
static func moment(h: float) -> String:
	var m := "nuit"                                              # Avant 5 h 30 : la nuit.
	for etape in MOMENTS:                                        # On avance tant que l'heure est passée.
		if h >= float(etape[0]):
			m = etape[1]
	return m


# Le temps qu'il fait (« pluie » compte aussi pour l'orage).
static func _meteo_ok(voulu) -> bool:
	var t := Meteo.temps_actuel()                                # Le temps du village (ou celui forcé avec F11).
	for v in (voulu if voulu is Array else [voulu]):             # Un temps, ou une liste de temps (l'un d'eux suffit).
		if v == t or (v == "pluie" and t == "orage"):
			return true
	return false


# Vrai si le héros a vu ce souvenir (au village : Emotes.souvenirs ; à la Lisière : ses propres souvenirs).
static func _souvenir(cle: String) -> bool:
	if Emotes.souvenirs.get(cle, false):
		return true
	var lisiere = load(LISIERE)                                  # (chargé seulement si besoin)
	return lisiere != null and (lisiere.souvenirs as Dictionary).get(cle, false)


# Vrai si TOUTES les conditions sont vraies (un dictionnaire vide = toujours vrai).
# "nom" = celui qui parle (pour l'affinité) ; "lieu" = le nom de la carte où il est.
static func conditions_ok(si: Dictionary, nom: String, lieu := "") -> bool:
	for cle in si:                                               # Chaque condition...
		var v = si[cle]                                          # ... et sa valeur.
		var liste: Array = v if v is Array else [v]              # (une valeur, ou une liste de valeurs)
		var ok := true
		match cle:
			"moment": ok = moment(Horloge.heure) in liste                       # Le moment de la journée.
			"pas_moment": ok = not moment(Horloge.heure) in liste
			"meteo": ok = _meteo_ok(v)                                          # Le temps qu'il fait.
			"pas_meteo": ok = not _meteo_ok(v)
			"jour": ok = Horloge.jour == int(v)                                 # Le numéro du jour.
			"jour_min": ok = Horloge.jour >= int(v)
			"drapeau": ok = liste.all(func(d): return drapeaux.get(d, false))   # Un drapeau d'histoire (tous).
			"pas_drapeau": ok = not liste.any(func(d): return drapeaux.get(d, false))
			"souvenir": ok = _souvenir(str(v))                                  # Le héros a vu quelque chose.
			"pas_souvenir": ok = not _souvenir(str(v))
			"quete_en_cours": ok = Quetes.est_en_cours(str(v))                  # Une quête.
			"quete_terminee": ok = Quetes.est_terminee(str(v))
			"pas_quete": ok = not Quetes.est_connue(str(v))
			"quete_etape": ok = Quetes.est_en_cours(str(v[0])) and Quetes.etape(str(v[0])) == int(v[1])
			"affinite_min": ok = Amitie.de(nom) >= int(v)                       # L'affinité de celui qui parle.
			"affinite_max": ok = Amitie.de(nom) <= int(v)
			"palier_min": ok = Amitie.rang_palier(Amitie.palier(nom)) >= Amitie.rang_palier(str(v))
			"lieu": ok = lieu in liste                                          # La carte où il est.
			"pas_lieu": ok = not lieu in liste
			_:
				push_warning("Dialogues : condition inconnue « %s »" % cle)     # Faute de frappe ?
				ok = false
		if not ok:
			return false                                         # Une seule fausse : c'est non.
	return true


# ------------------------------------------------------------------ TROUVER CE QU'IL DIT

# Toutes les conversations d'un personnage (de tous les fichiers), dans l'ordre.
static func conversations(nom: String) -> Array:
	var liste := []
	for f in FICHIERS:
		var personnages: Dictionary = f.PERSONNAGES              # Le grand dictionnaire du fichier.
		if personnages.has(nom):
			liste.append_array(personnages[nom])
	return liste


# La clé d'une conversation (pour se souvenir des choix vus) : "Nom|id" (ou "Nom|n3" : la 3e de sa liste).
static func _cle(nom: String, e: Dictionary, numero: int) -> String:
	return "%s|%s" % [nom, e.get("id", "n%d" % numero)]


# La conversation à dire maintenant : {"donnees": la conversation, "cle": sa clé}, ou un dictionnaire vide.
static func entree_pour(nom: String, lieu := "") -> Dictionary:
	var liste := conversations(nom)
	for i in liste.size():                                       # La 1re de la liste dont les conditions sont vraies.
		var e: Dictionary = liste[i]
		var cle := _cle(nom, e, i)
		if e.get("une_fois", false) and vus.has(cle):            # Une conversation « une seule fois », déjà dite :
			continue                                             #   on passe.
		if conditions_ok(e.get("si", {}), nom, lieu):
			return {"donnees": e, "cle": cle}
	return {}


# Seulement les répliques (sans les choix) : pour les marchands et les anciens appels (pnj.repliques_pour).
static func repliques_de(nom: String, lieu := "") -> Array:
	var t := entree_pour(nom, lieu)
	if t.is_empty() or (t["donnees"] as Dictionary).has("choix"):   # Rien, ou une conversation à choix (lancer s'en occupe).
		return []
	return t["donnees"].get("dire", [])


# Les choix possibles d'une conversation : [[numéro dans la liste, le choix], ...] (conditions vérifiées).
static func choix_possibles(noeud: Dictionary, cle: String, nom: String, lieu := "") -> Array:
	var possibles := []
	var liste: Array = noeud.get("choix", [])
	for i in liste.size():
		var c: Dictionary = liste[i]
		if c.get("une_fois", false) and vus.has("%s/%d" % [cle, i]):   # Un choix « une seule fois » déjà pris : caché.
			continue
		if conditions_ok(c.get("si", {}), nom, lieu):
			possibles.append([i, c])
	return possibles


# Le nom de la carte où est un personnage ("" s'il n'est sur aucune carte).
static func lieu_de(pnj: Node) -> String:
	var z = pnj.get("zone")
	return z.nom_de_la_zone if z is Zone else ""


# ------------------------------------------------------------------ PARLER

# Le héros parle à ce personnage. Renvoie VRAI si une conversation de jeu/dialogues/ s'en occupe
# (sinon : l'ancienne façon, pnj.repliques_pour, avec la boutique pour un marchand).
static func lancer(boite: BoiteDialogue, pnj: Pnj) -> bool:
	var nom := pnj.nom_affiche
	if not Emotes.paroles(nom).is_empty():                       # Une quête le fait parler : la quête d'abord.
		return false
	var lieu := lieu_de(pnj)
	var t := entree_pour(nom, lieu)
	if t.is_empty():                                             # Rien pour lui ici : ses répliques habituelles.
		return false
	var e: Dictionary = t["donnees"]
	if pnj.marchand != "" and not e.has("choix"):                # Un marchand sans question : répliques + boutique.
		return false
	Amitie.rencontrer(nom, lieu)                                 # Le héros lui a parlé : plus « Inconnu » (et on retient où).
	if e.get("une_fois", false):
		vus[t["cle"]] = true                                     # (Une conversation « une seule fois » : notée.)
	_ouvrir(boite, pnj, e, t["cle"], lieu)
	return true


# Ouvre la boîte : les répliques, puis les choix (s'il y en a). À la fermeture : _apres.
static func _ouvrir(boite: BoiteDialogue, pnj: Pnj, noeud: Dictionary, cle: String, lieu: String) -> void:
	var nom := pnj.nom_affiche
	var liste := choix_possibles(noeud, cle, nom, lieu)          # Les choix possibles en ce moment.
	var lignes: Array = noeud.get("dire", [])
	if lignes.is_empty() and liste.is_empty():                   # Plus rien à dire :
		pnj.fin_de_discussion()                                  #   il reprend sa vie.
		return
	if lignes.is_empty():
		lignes = ["..."]                                         # (Des choix sans réplique : un silence.)
	var textes := []                                             # Le texte de chaque choix...
	var deja := []                                               # ... et s'il a déjà été vu.
	for c in liste:
		textes.append(c[1].get("dire", "..."))
		deja.append(vus.has("%s/%d" % [cle, c[0]]))
	boite.ouvrir(lignes, nom, textes, deja)
	boite.fini.connect(func(): _apres(boite, pnj, liste, cle, lieu), CONNECT_ONE_SHOT)   # Quand la boîte se ferme.


# La boîte s'est fermée : un choix a été fait (boite.choix_fait), ou la conversation est finie.
static func _apres(boite: BoiteDialogue, pnj: Pnj, liste: Array, cle: String, lieu: String) -> void:
	if not is_instance_valid(pnj):                               # (Le personnage a disparu entre-temps.)
		return
	var i := boite.choix_fait
	if liste.is_empty() or i < 0 or i >= liste.size():           # Pas de choix : fini.
		pnj.fin_de_discussion()
		return
	var c: Dictionary = liste[i][1]                              # Le choix fait...
	var cle_choix := "%s/%d" % [cle, liste[i][0]]                # ... sa clé...
	var premiere_fois := not vus.has(cle_choix)                  # ... jamais pris avant ?
	vus[cle_choix] = true                                        # (Maintenant, il est vu.)
	appliquer(c, pnj.nom_affiche, pnj, premiere_fois)            # Les conséquences.
	var suite := {"dire": c.get("reponse", []), "choix": c.get("choix", [])}   # Sa réponse (et d'autres choix ?).
	_ouvrir(boite, pnj, suite, cle_choix, lieu)


# Les CONSÉQUENCES d'un choix. Les drapeaux et les quêtes : à chaque fois (sans effet la 2e fois) ;
# l'affinité, les objets et les pièces : seulement la PREMIÈRE fois (on ne gagne pas l'affinité en boucle).
static func appliquer(c: Dictionary, nom: String, pnj: Node = null, premiere_fois := true) -> void:
	for d in _liste(c.get("drapeau", [])):                       # Des drapeaux d'histoire levés.
		drapeaux[d] = true
	for d in _liste(c.get("enlever_drapeau", [])):               # Des drapeaux baissés.
		drapeaux.erase(d)
	if c.has("quete_commencer"):                                 # Une quête commence...
		Quetes.ajouter(str(c["quete_commencer"]))
	if c.has("quete_avancer"):                                   # ... avance d'une étape...
		Quetes.avancer(str(c["quete_avancer"]))
	if c.has("quete_etape"):                                     # ... ou va à une étape précise.
		Quetes.aller_a_etape(str(c["quete_etape"][0]), int(c["quete_etape"][1]))
	if not premiere_fois:                                        # Déjà choisi avant : le reste ne compte pas.
		return
	if c.has("affinite"):                                        # L'affinité de celui qui parle.
		var change := Amitie.ajouter(nom, int(c["affinite"]))
		if change != 0 and pnj != null:
			reagir(pnj, change)                                  # Sa réaction : ♥ ou 💢.
	var autres: Dictionary = c.get("affinite_de", {})            # L'affinité d'autres personnes (sans réaction).
	for autre in autres:
		Amitie.ajouter(autre, int(autres[autre]))
	if c.has("objet"):                                           # Un objet donné au héros : ["pain", 1] (ou "pain").
		var o = c["objet"]
		Sac.ajouter(str(o[0]) if o is Array else str(o), int(o[1]) if o is Array else 1)
	if c.has("pieces"):                                          # Des pièces.
		Sac.ajouter(Sac.PIECES, int(c["pieces"]))


# (Une valeur ou une liste -> une liste.)
static func _liste(v) -> Array:
	if v is Array:
		return v
	return [] if str(v) == "" else [v]


# La RÉACTION quand l'affinité change : « ♥ » (elle monte) ou « 💢 » (elle baisse), au-dessus de sa tête.
# (Une bulle de vie déjà là, comme une note de musique, laisse sa place.)
static func reagir(pnj: Node, change: int) -> BulleEmote:
	for b in pnj.get_children():                                 # L'ancienne bulle s'en va...
		if b is BulleEmote:
			b.queue_free()
	return pnj.emote("♥" if change > 0 else "💢", 1.8)          # ... et la réaction apparaît.


# ------------------------------------------------------------------ SAUVEGARDE (appelée par Amitie.vers_donnees)

static func vers_donnees() -> Dictionary:
	return {"drapeaux": drapeaux.duplicate(), "vus": vus.duplicate()}


static func depuis_donnees(d: Dictionary) -> void:
	drapeaux = (d.get("drapeaux", {}) as Dictionary).duplicate()
	vus = (d.get("vus", {}) as Dictionary).duplicate()
