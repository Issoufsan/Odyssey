# quetes.gd : le SYSTÈME DE QUÊTES, simple et générique. Les quêtes elles-mêmes sont dans donnees_quetes.gd.
#
# Une quête est : inconnue (pas encore commencée) → EN COURS (à une étape : 0, 1, 2...) → TERMINÉE.
#   Quetes.ajouter("chapeau_lena")             : la quête commence (étape 0) ;
#   Quetes.avancer("chapeau_lena")             : étape suivante (après la dernière : terminée) ;
#   Quetes.aller_a_etape("chapeau_lena", 2)    : saute à l'étape 2 (jamais en arrière ; la commence si besoin) ;
#   Quetes.terminer("chapeau_lena")            : terminée (et on reçoit le "gain" s'il y en a un).
# LES MARQUEURS SUIVENT LA QUÊTE : à chaque étape, ceux écrits dans ses données sont posés (« ! », « ? »...),
# et ceux de "fin" quand elle est terminée. (Le dessin des marqueurs : marqueur_quete.gd ; leur rangement : emotes.gd.)
# À chaque changement d'objectif, le signal Quetes.annonces.objectif_change prévient le bandeau en haut de l'écran.
# Le journal (touche J, journal_quetes.gd) lit en_cours() et terminees().
# Tout est « static » : une seule copie, lue partout avec « Quetes. ». Prévu pour la sauvegarde : vers_donnees().

class_name Quetes    # Utilisable partout sous le nom « Quetes ».
extends RefCounted   # De simples données.


# Les signaux (une classe « static » ne peut pas en avoir : un petit objet les porte pour elle).
class Annonces:
	extends RefCounted
	signal objectif_change(titre: String, texte: String)   # Un nouvel objectif (ou une quête terminée) : le bandeau l'affiche.
	signal quetes_changees                                 # N'importe quel changement (le journal ouvert se met à jour).


static var annonces := Annonces.new()   # Les signaux des quêtes (Quetes.annonces.objectif_change.connect(...)).
static var etats := {}                  # Identifiant -> {"etape": numéro, "terminee": vrai/faux, "ordre": numéro d'arrivée}.
static var _compteur := 0               # Pour ranger les quêtes dans l'ordre où on les a reçues.
static var _sac_branche := false        # Vrai quand on écoute le sac (étapes « avoir un objet »).


# Remet tout comme au début (nouvelle partie, tests). (Les marqueurs : Emotes.reinitialiser.)
static func reinitialiser() -> void:
	etats.clear()                                                # Aucune quête connue.
	_compteur = 0


# La fiche d'une quête (vide si inconnue).
static func fiche(id: String) -> Dictionary:
	return DonneesQuetes.QUETES.get(id, {})                      # Les données de la quête.


# Les marqueurs de TOUTES les quêtes avant qu'elles commencent (« avant ») : le départ d'une partie.
static func marqueurs_depart() -> Dictionary:
	var m := {}                                                  # Nom -> marqueur.
	for id in DonneesQuetes.QUETES:                              # Chaque quête...
		var avant: Dictionary = DonneesQuetes.QUETES[id].get("avant", {})
		for nom in avant:                                        # ... ses marqueurs de départ.
			m[nom] = avant[nom]
	return m


# ------------------------------------------------------------------ L'ÉTAT D'UNE QUÊTE

static func est_connue(id: String) -> bool:                      # Commencée (en cours ou terminée) ?
	return etats.has(id)


static func est_en_cours(id: String) -> bool:                    # En cours (commencée, pas finie) ?
	return etats.has(id) and not etats[id]["terminee"]


static func est_terminee(id: String) -> bool:                    # Terminée ?
	return etats.has(id) and etats[id]["terminee"]


# L'étape actuelle (-1 si la quête n'a pas commencé).
static func etape(id: String) -> int:
	return int(etats[id]["etape"]) if etats.has(id) else -1


# Le nombre d'étapes d'une quête.
static func nombre_etapes(id: String) -> int:
	return (fiche(id).get("etapes", []) as Array).size()


# L'objectif actuel (la phrase de l'étape), « Quête terminée. » si elle est finie, "" si inconnue.
static func objectif_actuel(id: String) -> String:
	if not etats.has(id):
		return ""
	if etats[id]["terminee"]:
		return "Quête terminée."
	var liste: Array = fiche(id).get("etapes", [])
	var i := etape(id)
	return liste[i].get("objectif", "") if i >= 0 and i < liste.size() else ""


# Les quêtes en cours, dans l'ordre où on les a reçues.
static func en_cours() -> Array:
	return _triees(etats.keys().filter(func(id): return not etats[id]["terminee"]))


# Les quêtes terminées, dans l'ordre où on les a reçues.
static func terminees() -> Array:
	return _triees(etats.keys().filter(func(id): return etats[id]["terminee"]))


static func _triees(ids: Array) -> Array:
	ids.sort_custom(func(a, b): return int(etats[a]["ordre"]) < int(etats[b]["ordre"]))   # Par ordre d'arrivée.
	return ids


# Les lieux à afficher dans le journal (dans l'ordre des données) et leurs compteurs.
# Une quête « Bac à sable » n'est comptée et montrée que si elle est connue.
static func lieux() -> Array:
	var par_nom := {}                                            # Nom du lieu -> {nom, visite, terminees, total}.
	var ordre := []                                              # L'ordre d'apparition dans les données.
	var connus_amitie := Amitie.lieux_connus()                   # Les lieux où le héros a déjà parlé à quelqu'un.
	for id in DonneesQuetes.QUETES:                              # On parcourt toutes les quêtes des données.
		var nom := str(DonneesQuetes.QUETES[id].get("lieu", "Valcreux"))   # Le lieu de cette quête.
		if nom == "Bac à sable" and not est_connue(id):          # Quête d'essai inconnue : ni comptée, ni montrée.
			continue
		if not par_nom.has(nom):                                 # Premier passage sur ce lieu :
			ordre.append(nom)                                    #   on retient son ordre,
			var deja := nom == "Valcreux" or nom in connus_amitie   #   visité si départ ou déjà rencontré quelqu'un.
			par_nom[nom] = {"nom": nom, "visite": deja, "terminees": 0, "total": 0}
		par_nom[nom]["total"] += 1                               # Une quête de plus dans ce lieu.
		if est_connue(id):                                       # Une quête connue rend le lieu visité.
			par_nom[nom]["visite"] = true
		if est_terminee(id):                                     # Une quête terminée de plus dans ce lieu.
			par_nom[nom]["terminees"] += 1
	var resultat := []                                           # Les lieux visités d'abord, puis une seule ligne « ? ? ? ».
	var a_non_visite := false
	for nom in ordre:
		if par_nom[nom]["visite"]:
			resultat.append(par_nom[nom])
		else:
			a_non_visite = true
	if a_non_visite:                                             # Tous les lieux jamais visités -> une seule ligne.
		resultat.append({"nom": "? ? ?", "visite": false, "terminees": 0, "total": 0})
	return resultat


# ------------------------------------------------------------------ FAIRE AVANCER

# Commence une quête (à l'étape 0, ou à une autre). Faux si elle était déjà connue (rien ne change).
static func ajouter(id: String, a_l_etape := 0) -> bool:
	if etats.has(id) or fiche(id).is_empty():                    # Déjà connue, ou inconnue des données :
		return false                                             #   rien.
	_compteur += 1
	etats[id] = {"etape": a_l_etape, "terminee": false, "ordre": _compteur}   # En cours, à cette étape.
	_brancher_sac()                                              # (pour les étapes « avoir un objet »)
	_entrer_dans_etape(id)                                       # Ses marqueurs, l'annonce.
	verifier_objets()                                            # (l'objet est peut-être déjà dans le sac)
	return true


# Passe à l'étape suivante (après la dernière : la quête est terminée).
static func avancer(id: String) -> void:
	if not est_en_cours(id):                                     # Pas en cours : rien.
		return
	if etape(id) + 1 >= nombre_etapes(id):                       # C'était la dernière étape :
		terminer(id)
		return
	aller_a_etape(id, etape(id) + 1)                             # Sinon : la suivante.


# Va à une étape (jamais en arrière). Commence la quête si elle n'était pas connue. Rien si elle est terminée.
static func aller_a_etape(id: String, numero: int) -> void:
	if not etats.has(id):                                        # Pas encore connue :
		ajouter(id, numero)                                      #   elle commence directement à cette étape.
		return
	if etats[id]["terminee"] or numero <= etape(id):             # Terminée, ou étape déjà passée : rien.
		return
	etats[id]["etape"] = numero                                  # La nouvelle étape...
	_entrer_dans_etape(id)                                       # ... ses marqueurs, l'annonce.
	verifier_objets()


# Termine la quête : les marqueurs de "fin", le gain, l'annonce. (La commence si besoin.)
static func terminer(id: String) -> void:
	if fiche(id).is_empty() or est_terminee(id):                 # Inconnue, ou déjà finie : rien.
		return
	if not etats.has(id):                                        # Pas encore commencée : elle est notée quand même.
		_compteur += 1
		etats[id] = {"etape": 0, "terminee": false, "ordre": _compteur}
	etats[id]["terminee"] = true                                 # Terminée.
	_poser_marqueurs(fiche(id).get("fin", {}))                   # Les marqueurs de fin.
	var gain: Dictionary = fiche(id).get("gain", {})             # Ce qu'on reçoit :
	if int(gain.get("pieces", 0)) > 0:
		Sac.ajouter(Sac.PIECES, int(gain["pieces"]))             #   des pièces,
	var amis: Dictionary = gain.get("amitie", {})
	for nom in amis:
		Amitie.ajouter(nom, int(amis[nom]))                      #   de l'amitié.
	annonces.objectif_change.emit(fiche(id).get("titre", id), "Quête terminée !")   # Le bandeau.
	annonces.quetes_changees.emit()


# En arrivant à une étape : ses marqueurs, puis l'annonce du nouvel objectif.
static func _entrer_dans_etape(id: String) -> void:
	var liste: Array = fiche(id).get("etapes", [])
	var i := etape(id)
	if i >= 0 and i < liste.size():
		_poser_marqueurs(liste[i].get("marqueurs", {}))          # Les « ! » et « ? » de cette étape.
	annonces.objectif_change.emit(fiche(id).get("titre", id), objectif_actuel(id))   # Le bandeau en haut.
	annonces.quetes_changees.emit()


# Pose des marqueurs : {"Nom": "mission" / "rendre" / "plus_tard" / ""}.
static func _poser_marqueurs(m: Dictionary) -> void:
	for nom in m:
		Emotes.changer_marqueur(nom, m[nom])


# ------------------------------------------------------------------ ÉTAPES AUTOMATIQUES (parler, donner, avoir un objet)

# L'étape actuelle d'une quête en cours (un dictionnaire vide sinon).
static func _etape_actuelle(id: String) -> Dictionary:
	if not est_en_cours(id):
		return {}
	var liste: Array = fiche(id).get("etapes", [])
	var i := etape(id)
	return liste[i] if i >= 0 and i < liste.size() else {}


# Vrai si une quête en cours attend cet objet (il ne se jette pas).
static func demande(objet: String) -> bool:
	return DonneesQuetes.QUETES.keys().any(func(id): return _etape_actuelle(id).get("donner", "") == objet)


# Ce que dit un villageois à cause d'une quête (commencer, finir une étape...), ou un tableau vide.
static func paroles(nom: String) -> Array:
	for id in DonneesQuetes.QUETES:                              # Chaque quête...
		var accepter: Dictionary = fiche(id).get("accepter", {})
		if not etats.has(id) and accepter.get("parler_a", "") == nom:   # ... pas commencée, et c'est lui qui la donne :
			return accepter.get("paroles", [])
		var e := _etape_actuelle(id)                             # ... en cours, et l'étape dit de lui parler :
		if e.get("parler_a", "") == nom:
			if e.has("donner") and Sac.compter(e["donner"]) <= 0:   # Il faut lui donner un objet qu'on n'a pas :
				return e.get("paroles_sans", [])
			return e.get("paroles", [])
		if _apres_possible(id, nom):                             # ... finie, et une petite discussion « en plus » l'attend :
			return fiche(id)["apres"].get("paroles", [])
	return []


# Vrai si, la quête finie, ce villageois a encore sa petite discussion « en plus » (« apres », une seule fois).
static func _apres_possible(id: String, nom: String) -> bool:
	var apres: Dictionary = fiche(id).get("apres", {})           # La discussion « en plus » (vide si aucune).
	return est_terminee(id) and apres.get("parler_a", "") == nom and not etats[id].get("apres_fait", false)


# Le héros a fini de parler à ce villageois : une quête commence ou avance. Renvoie l'émote à jouer ("" = rien).
static func apres_discussion(nom: String) -> String:
	for id in DonneesQuetes.QUETES:
		var accepter: Dictionary = fiche(id).get("accepter", {})
		if not etats.has(id) and accepter.get("parler_a", "") == nom:   # Il donne la quête : elle commence.
			ajouter(id)
			return "✦"
		var e := _etape_actuelle(id)
		if e.get("parler_a", "") == nom:                         # L'étape dit de lui parler :
			if e.has("donner"):                                  #   il faut lui donner un objet :
				if not Sac.retirer(e["donner"], 1):              #   on ne l'a pas : rien ne change.
					return ""
			avancer(id)                                          #   l'étape est finie.
			return "♥" if est_terminee(id) else "✦"              #   (un cœur si la quête est finie)
		if _apres_possible(id, nom):                             # La discussion « en plus » après la quête :
			etats[id]["apres_fait"] = true                       #   une seule fois,
			Amitie.ajouter(nom, int(fiche(id)["apres"].get("amitie", 0)))   #   un petit bonus d'amitié,
			annonces.quetes_changees.emit()
			return "♥"                                           #   et un cœur.
	return ""


# Les étapes « avoir un objet » : finies dès que l'objet est dans le sac (appelé quand le sac change).
static func verifier_objets() -> void:
	for id in etats.keys():
		var e := _etape_actuelle(id)
		if e.has("avoir_objet") and Sac.compter(e["avoir_objet"]) > 0:
			avancer(id)                                          # L'objet est là : étape suivante.


# Écoute le sac (une seule fois) : à chaque changement, on vérifie les étapes « avoir un objet ».
static func _brancher_sac() -> void:
	if _sac_branche:
		return
	_sac_branche = true
	Sac.contenu.change.connect(verifier_objets)


# ------------------------------------------------------------------ SAUVEGARDE (prévu)

# Tout ce qu'il faut retenir : l'état des quêtes et les marqueurs.
static func vers_donnees() -> Dictionary:
	return {"etats": etats.duplicate(true), "compteur": _compteur, "marqueurs": Emotes.marqueurs.duplicate()}


# Recharge depuis la sauvegarde.
static func depuis_donnees(d: Dictionary) -> void:
	etats = (d.get("etats", {}) as Dictionary).duplicate(true)
	_compteur = int(d.get("compteur", etats.size()))
	Emotes.marqueurs = (d.get("marqueurs", marqueurs_depart()) as Dictionary).duplicate()
	_brancher_sac()
	annonces.quetes_changees.emit()
