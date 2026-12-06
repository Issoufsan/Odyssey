# sauvegarde.gd : LA SAUVEGARDE des parties. C'est un « autoload » : tout le jeu l'appelle avec « Sauvegarde. ».
#
# DÉCISION (feuille de route) : sauvegarde AUTOMATIQUE au changement de zone et avant un boss,
# sauvegarde LIBRE dehors (menu pause, touche Échap), dans les DONJONS seulement près d'un AUTEL,
# et plusieurs parties dans le menu principal.
#
# LES FICHIERS (dans le dossier du joueur, géré par Godot : user://sauvegardes/) :
#   partie_1.json, partie_2.json, partie_3.json            : les 3 emplacements (sauvegarde choisie par le joueur) ;
#   partie_1_auto.json, partie_2_auto.json, ...            : la sauvegarde AUTOMATIQUE de chaque partie ;
#   partie_1.json.bak ...                                  : la version d'avant (secours si un fichier est abîmé).
# Le format est du JSON lisible (on peut l'ouvrir avec le Bloc-notes), avec un NUMÉRO DE VERSION
# (« version ») : si le format change plus tard, migrer() mettra les vieilles parties à jour.
#
# ÉCRITURE SÛRE (une partie n'est jamais abîmée, même si le jeu se ferme au mauvais moment) :
#   1. on écrit tout dans un fichier TEMPORAIRE (partie_1.json.tmp) ;
#   2. on le relit pour vérifier qu'il est complet ;
#   3. l'ancienne partie est gardée en secours (.bak) ;
#   4. on RENOMME le temporaire en partie_1.json (un renommage se fait d'un coup : jamais à moitié).
#
# CE QUI EST ENREGISTRÉ : la zone, la case et la direction du héros ; l'heure et le jour ; les PV (et ce que
# les systèmes du combat exposent avec vers_donnees(), voir SYSTEMES_EXPOSES : niveau, XP, stats...) ; les pièces et le sac ;
# le contenu des coffres déjà ouverts ; les objets déjà ramassés au sol ; les stocks des marchands ;
# les quêtes et leurs marqueurs ; les souvenirs ; les amitiés ; l'apparence du héros ; la météo (saison,
# temps forcé, graine du hasard) ; le dernier autel utilisé ; la durée de jeu ; la date réelle.
#
# LES TESTS n'utilisent JAMAIS les vraies parties : ils travaillent dans user://tests_sauvegardes/.

extends Node   # Un simple nœud (autoload).

signal sauvegardee(emplacement: int, raison: String)   # Envoyé après chaque sauvegarde réussie.

const VERSION := 1                                     # Le numéro du format des fichiers (à augmenter si le format change).
const NB_EMPLACEMENTS := 3                             # 3 parties possibles.
const DOSSIER := "user://sauvegardes/"                 # Le dossier des vraies parties.
const DOSSIER_TESTS := "user://tests_sauvegardes/"     # Le dossier des tests (jamais les vraies parties).
const PORTEE_AUTEL := 2                                # « Près d'un autel » = à 2 cases au plus.
const MAISON_ALDREN := "res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn"   # Le refuge par défaut (après une défaite).
# Les systèmes (classes « static ») qui exposent vers_donnees() / depuis_donnees() / reinitialiser() :
# leurs données sont enregistrées telles quelles. Pour en ajouter un : écrire son nom ici.
const SYSTEMES_EXPOSES := ["Progression", "EtatHeros"]

var dossier := DOSSIER                                 # Le dossier utilisé (les tests le changent).
var emplacement_actif := 0                             # La partie en cours (1 à 3), 0 = aucune (village d'essai, Valcreux libre).
var temps_de_jeu := 0.0                                # Les secondes jouées dans cette partie.
var dernier_autel := {}                                # Le dernier autel utilisé : {"zone": chemin, "case": [x, y], "regard": [x, y]}.
var simuler_coupure := false                           # TESTS SEULEMENT : vrai = le jeu « se coupe » avant le renommage.
var _ignorer_zone := false                             # Vrai juste après un chargement : la 1re arrivée ne re-sauvegarde pas.
var _icone: IconeSauvegarde                            # La petite icône « Sauvegarde… » en coin.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS            # Marche même en pause (on sauvegarde depuis le menu pause).
	for argument in OS.get_cmdline_args():             # Lancé pour les TESTS (res://tests/lanceur.tscn) ?
		if str(argument).ends_with("lanceur.tscn"):    #   Alors jamais le vrai dossier :
			dossier = DOSSIER_TESTS                    #   celui des tests.
	_icone = IconeSauvegarde.new()                     # L'icône en coin...
	add_child(_icone)                                  # ... prête (cachée tant qu'on ne sauvegarde pas).


# Le temps de jeu avance seulement quand on joue (un monde existe et le jeu n'est pas en pause).
func _process(delta: float) -> void:
	if emplacement_actif > 0 and not get_tree().paused and _monde() != null:   # Une partie en cours, qu'on joue :
		temps_de_jeu += delta                          #   le temps de jeu avance.


# ------------------------------------------------------------------ LES FICHIERS

# Le chemin du fichier d'une partie (auto = sa sauvegarde automatique).
func chemin(n: int, auto_ := false) -> String:
	return dossier + "partie_%d%s.json" % [n, "_auto" if auto_ else ""]   # Ex : user://sauvegardes/partie_2_auto.json.


# Écrit des données dans un fichier, de façon SÛRE (voir en haut). Renvoie vrai si c'est fait.
func ecrire(fichier: String, donnees: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(dossier)     # Le dossier existe (créé la 1re fois).
	var texte := JSON.stringify(donnees, "\t", false, true)   # Le texte JSON (lisible, nombres exacts).
	var temporaire := fichier + ".tmp"                 # 1. Le fichier temporaire...
	var f := FileAccess.open(temporaire, FileAccess.WRITE)
	if f == null:                                      # (Impossible d'écrire : disque plein, droits...)
		push_warning("Sauvegarde : impossible d'écrire " + temporaire)
		return false
	f.store_string(texte)                              # ... rempli...
	f.close()                                          # ... et fermé (tout est sur le disque).
	if FileAccess.get_file_as_string(temporaire) != texte:   # 2. Relu : il doit être complet.
		push_warning("Sauvegarde : le fichier écrit est incomplet")
		DirAccess.remove_absolute(temporaire)          #   (raté : on le jette, l'ancienne partie ne bouge pas)
		return false
	if simuler_coupure:                                # (TESTS : le jeu se coupe ici, avant le renommage.)
		return false
	if FileAccess.file_exists(fichier):                # 3. L'ancienne partie est gardée en secours.
		DirAccess.copy_absolute(fichier, fichier + ".bak")
	return DirAccess.rename_absolute(temporaire, fichier) == OK   # 4. Le renommage (d'un coup).


# Lit un fichier de partie. Abîmé ou absent : on essaie son secours (.bak). Renvoie {} si rien n'est lisible.
func lire(fichier: String) -> Dictionary:
	for essai in [fichier, fichier + ".bak"]:          # Le fichier, puis son secours.
		if not FileAccess.file_exists(essai):          # (absent : le suivant)
			continue
		var lecteur := JSON.new()                      # Le texte JSON → des données (sans message d'erreur s'il est abîmé).
		if lecteur.parse(FileAccess.get_file_as_string(essai)) != OK:   # Abîmé : le suivant.
			continue
		var d = lecteur.data                           # Les données lues...
		if d is Dictionary and d.has("version"):       # ... lisibles, et c'est bien une partie :
			return migrer(_entiers(d))                 #   à jour (et les nombres entiers redeviennent entiers).
	return {}                                          # Rien de lisible.


# JSON range tous les nombres comme des nombres à virgule : 3 devient 3.0. On remet les entiers en entiers
# (le sac compte des objets, les quêtes des étapes...). Les vrais nombres à virgule (8.5 h) restent tels quels.
func _entiers(v: Variant) -> Variant:
	if v is float and is_finite(v) and v == floorf(v) and absf(v) < 1e15:   # Un nombre rond :
		return int(v)                                  #   un entier.
	if v is Dictionary:                                # Un dictionnaire : chaque valeur.
		var d := {}
		for cle in v:
			d[cle] = _entiers(v[cle])
		return d
	if v is Array:                                     # Une liste : chaque élément.
		return (v as Array).map(_entiers)
	return v                                           # Le reste : tel quel.


# Met à jour une partie écrite avec un ancien format (version plus petite). Rien à faire pour la version 1.
func migrer(d: Dictionary) -> Dictionary:
	# (Exemple pour plus tard : if int(d["version"]) < 2: d["nouveau_champ"] = valeur_par_defaut)
	d["version"] = VERSION                             # Maintenant au format actuel.
	return d


# ------------------------------------------------------------------ RASSEMBLER ET APPLIQUER LES DONNÉES

# Tout ce qu'il faut retenir de la partie en ce moment (données simples, prêtes pour JSON).
func donnees_actuelles(raison := "manuelle") -> Dictionary:
	var monde := _monde()                              # Le monde (zone et héros), s'il existe.
	var zone_info := {"chemin": "", "nom": "", "donjon": false}   # La zone...
	var heros_info := {"case": [0, 0], "regard": [0, 1]}         # ... et le héros (par défaut : rien).
	var apparence := {}                                # Le look du héros.
	if monde and monde.zone:                           # La zone affichée :
		zone_info = {"chemin": monde.zone.scene_file_path, "nom": monde.zone.nom_de_la_zone, "donjon": monde.zone.donjon}
	if monde and monde.heros:                          # Le héros : sa case, sa direction, son look.
		heros_info = {"case": [monde.heros.case.x, monde.heros.case.y], "regard": [monde.heros.regard.x, monde.heros.regard.y]}
		if monde.heros.look:                           #   Un look du créateur :
			apparence = {"choix": monde.heros.look.choix.duplicate(true)}
		else:                                          #   Sinon le dossier de calques.
			apparence = {"dossier": monde.heros.dossier_apparence}
	var stocks := {}                                   # Les stocks des marchands déjà visités.
	for id in Boutique.stocks:
		stocks[id] = (Boutique.stocks[id] as Inventaire).vers_donnees()
	return {
		"version": VERSION,                            # Le format du fichier.
		"jeu": "Odyssey",                              # (pour reconnaître le fichier)
		"emplacement": emplacement_actif,              # La partie (1 à 3).
		"raison": raison,                              # Pourquoi : "manuelle", "zone", "boss", "autel"...
		"date": Time.get_unix_time_from_system(),      # La date réelle (en secondes, avec les millièmes : pour trier)...
		"date_texte": Time.get_datetime_string_from_system(false, true),   # ... et lisible (« 2026-12-06 15:42:10 »).
		"duree_jeu": temps_de_jeu,                     # Les secondes jouées.
		"zone": zone_info,                             # Où est le héros...
		"heros": heros_info,                           # ... sur quelle case, tourné vers où.
		"horloge": {"heure": Horloge.heure, "jour": Horloge.jour},   # L'heure et le jour.
		"etat_heros": _etat_heros_vers_donnees(),      # PV, cœurs, armure (+ ce que le combat expose).
		"objets": Sac.vers_donnees(),                  # Sac, pièces, objets ramassés, coffres.
		"boutiques": stocks,                           # Les stocks des marchands.
		"quetes": Quetes.vers_donnees(),               # Les quêtes et les marqueurs (« ! », « ? »).
		"souvenirs": Emotes.souvenirs.duplicate(true), # Ce que le héros a vu (le chapeau de Léna...).
		"amitie": Amitie.vers_donnees(),               # L'amitié de chaque villageois.
		"apparence": apparence,                        # Le look du héros.
		"meteo": {"saison": Meteo.saison, "forcee": Meteo.forcee, "graine": Meteo.graine},   # Les réglages de la météo.
		"dernier_autel": dernier_autel.duplicate(true),# Le refuge après une défaite.
	}


# L'état du héros : les PV, les cœurs, l'armure, et ce qu'exposent les systèmes du combat (voir SYSTEMES_EXPOSES).
func _etat_heros_vers_donnees() -> Dictionary:
	var d := {"pv": EtatHeros.pv, "coeurs_max": EtatHeros.coeurs_max, "armure": EtatHeros.armure, "systemes": {}}
	for nom in SYSTEMES_EXPOSES:                       # Chaque système (niveau, XP, stats, monstres vaincus...)...
		var s := classe(nom)
		if s and s.has_method("vers_donnees"):         # ... qui sait se décrire :
			d["systemes"][nom] = s.call("vers_donnees")   #   on garde ses données telles quelles.
	return d


# Un script du jeu par son nom de classe (« Progression »...), ou null s'il n'existe pas (encore).
# (On le cherche par son nom : la sauvegarde marche même si un système n'est pas encore écrit.)
func classe(nom: String) -> Script:
	for c in ProjectSettings.get_global_class_list():  # Toutes les classes nommées du projet...
		if c["class"] == nom:                          # ... la bonne :
			return load(c["path"]) as Script
	return null


# Remet le jeu dans l'état des données (tout sauf la carte et le héros : jeu.gd s'en occupe ensuite).
func appliquer(d: Dictionary) -> void:
	emplacement_actif = int(d.get("emplacement", emplacement_actif))   # La partie en cours.
	temps_de_jeu = float(d.get("duree_jeu", 0.0))      # Le temps déjà joué.
	var h: Dictionary = d.get("horloge", {})           # L'heure et le jour.
	Horloge.jour = int(h.get("jour", 1))
	Horloge.heure = float(h.get("heure", 8.0))
	var e: Dictionary = d.get("etat_heros", {})        # L'état du héros.
	var systemes: Dictionary = e.get("systemes", {})   # D'abord les systèmes du combat (niveau, stats : ils changent les PV max)...
	for nom in systemes:
		var s := classe(nom)
		if s and s.has_method("depuis_donnees"):       #   ... chacun reprend ses données.
			s.call("depuis_donnees", systemes[nom])
	EtatHeros.coeurs_max = int(e.get("coeurs_max", EtatHeros.COEURS_DEPART))   # ... puis les cœurs...
	EtatHeros.armure = int(e.get("armure", 0))         # ... l'armure...
	EtatHeros.pv = int(e.get("pv", EtatHeros.pv_max()))   # ... et les PV.
	Sac.depuis_donnees(d.get("objets", {}))            # Sac, pièces, objets ramassés, coffres.
	Boutique.stocks.clear()                            # Les stocks des marchands.
	var stocks: Dictionary = d.get("boutiques", {})
	for id in stocks:
		var inv := Inventaire.new(0)
		inv.depuis_donnees(stocks[id])
		Boutique.stocks[id] = inv
	Quetes.depuis_donnees(d.get("quetes", {}))         # Les quêtes et les marqueurs.
	Emotes.souvenirs = (d.get("souvenirs", {}) as Dictionary).duplicate(true)   # Les souvenirs.
	Amitie.depuis_donnees(d.get("amitie", {}))         # Les amitiés.
	var m: Dictionary = d.get("meteo", {})             # La météo.
	Meteo.saison = str(m.get("saison", Meteo.saison))
	Meteo.forcee = str(m.get("forcee", ""))
	Meteo.graine = int(m.get("graine", Meteo.graine))
	dernier_autel = (d.get("dernier_autel", {}) as Dictionary).duplicate(true)   # Le dernier autel...
	_prevenir_point_de_retour()                        # ... (le combat le connaît aussi).


# Le look enregistré dans les données : un ApparenceHeros, un dossier de calques (texte), ou null.
func apparence_de(d: Dictionary) -> Variant:
	var a: Dictionary = d.get("apparence", {})         # La partie « apparence »...
	if a.has("choix"):                                 # ... un look du créateur :
		var look := ApparenceHeros.new()
		look.choix = (a["choix"] as Dictionary).duplicate(true)
		look.construire()                              #   (la liste des calques à dessiner)
		return look
	if str(a.get("dossier", "")) != "":                # ... un dossier de calques :
		return str(a["dossier"])
	return null                                        # ... rien.


# Où remettre le héros : la zone et la case enregistrées (si la carte existe encore), sinon le point de retour.
func lieu_de(d: Dictionary) -> Dictionary:
	var z: Dictionary = d.get("zone", {})
	var chemin_zone := str(z.get("chemin", ""))
	if chemin_zone == "" or not ResourceLoader.exists(chemin_zone):   # Pas de carte (ou elle a disparu) :
		return point_de_retour()                       #   le refuge.
	var c: Array = d.get("heros", {}).get("case", [0, 0])
	var r: Array = d.get("heros", {}).get("regard", [0, 1])
	return {"zone": chemin_zone, "case": Vector2i(int(c[0]), int(c[1])), "regard": Vector2i(int(r[0]), int(r[1]))}


# ------------------------------------------------------------------ SAUVEGARDER, CHARGER, EFFACER

# Sauvegarde la partie dans l'emplacement n (1 à 3). Elle devient la partie en cours. Vrai si c'est fait.
func sauver(n: int, raison := "manuelle") -> bool:
	if n < 1 or n > NB_EMPLACEMENTS:                   # Emplacement inconnu : rien.
		return false
	emplacement_actif = n                              # C'est maintenant la partie en cours.
	_icone.montrer(false)                              # « Sauvegarde… » en coin...
	var ok := ecrire(chemin(n), donnees_actuelles(raison))   # ... on écrit...
	_icone.montrer(true, ok)                           # ... puis « Partie sauvegardée » (ou « Échec »).
	if ok:
		sauvegardee.emit(n, raison)                    # (on prévient)
	return ok


# SAUVEGARDE AUTOMATIQUE (changement de zone, avant un boss...) dans la sauvegarde automatique de la partie en cours.
# Rien s'il n'y a pas de partie en cours (village d'essai, Valcreux libre). Vrai si c'est fait.
func auto(raison := "zone") -> bool:
	if emplacement_actif <= 0 or _monde() == null:     # Pas de partie (ou pas de monde) : rien.
		return false
	_icone.montrer(false)                              # « Sauvegarde… »
	var ok := ecrire(chemin(emplacement_actif, true), donnees_actuelles(raison))   # Écrite à part (partie_N_auto.json).
	_icone.montrer(true, ok)
	if ok:
		sauvegardee.emit(emplacement_actif, raison)
	return ok


# Appelée par le monde à chaque nouvelle zone : sauvegarde automatique (sauf juste après un chargement).
func sur_zone_changee(_zone: Zone) -> void:
	if _ignorer_zone:                                  # La 1re arrivée après un chargement : rien à sauver de neuf.
		_ignorer_zone = false
		return
	auto("zone")                                       # Sinon : sauvegarde automatique.


# Les infos de la DERNIÈRE sauvegarde d'une partie (la plus récente entre la sienne et l'automatique), {} si vide.
func infos(n: int) -> Dictionary:
	var a := lire(chemin(n))                           # La sauvegarde du joueur...
	var b := lire(chemin(n, true))                     # ... et l'automatique.
	if a.is_empty():
		return b
	if b.is_empty():
		return a
	return b if float(b.get("date", 0)) > float(a.get("date", 0)) else a   # La plus récente.


# Vrai s'il y a au moins une partie enregistrée.
func existe_une_partie() -> bool:
	return plus_recente() > 0


# Le numéro de la partie sauvegardée le plus récemment (0 s'il n'y en a aucune) : c'est « Continuer ».
func plus_recente() -> int:
	var meilleure := 0                                 # Aucune pour l'instant.
	var date := -1.0                                   # (sa date)
	for n in range(1, NB_EMPLACEMENTS + 1):            # Chaque partie...
		var d := infos(n)
		if not d.is_empty() and float(d.get("date", 0)) > date:   # ... plus récente que les autres ?
			meilleure = n
			date = float(d.get("date", 0))
	return meilleure


# Charge la partie n (sa sauvegarde la plus récente) : tout l'état du jeu est remis. Renvoie les données ({} si vide).
# La carte et le héros sont ensuite installés par jeu.gd (charger_partie).
func charger(n: int) -> Dictionary:
	var d := infos(n)                                  # La plus récente des deux.
	if d.is_empty():                                   # Rien : on ne touche à rien.
		return {}
	d["emplacement"] = n                               # (C'est bien la partie n.)
	appliquer(d)                                       # Tout l'état du jeu.
	_ignorer_zone = true                               # La 1re arrivée ne re-sauvegarde pas.
	return d


# Efface une partie (sa sauvegarde, l'automatique et leurs secours).
func effacer(n: int) -> void:
	for f in [chemin(n), chemin(n, true)]:             # Les deux fichiers...
		for fin in ["", ".bak", ".tmp"]:               # ... et leurs copies.
			if FileAccess.file_exists(f + fin):
				DirAccess.remove_absolute(f + fin)
	if emplacement_actif == n:                         # C'était la partie en cours : plus de partie en cours.
		emplacement_actif = 0


# NOUVELLE PARTIE dans l'emplacement n : tout recommence (sac vide, quêtes, amitiés, heure...).
func nouvelle_partie(n: int) -> void:
	for nom in SYSTEMES_EXPOSES:                       # Les systèmes du combat (niveau 1, stats de départ...).
		var s := classe(nom)
		if s and s.has_method("reinitialiser"):
			s.call("reinitialiser")
	EtatHeros.reinitialiser()                          # 3 cœurs pleins, 0 pièce.
	Sac.reinitialiser()                                # Sac vide, objets de retour au sol, coffres pleins.
	Boutique.stocks.clear()                            # Les marchands retrouvent leur stock.
	Emotes.reinitialiser()                             # Les quêtes, les marqueurs, les souvenirs.
	Amitie.reinitialiser()                             # Tout le monde à 5.
	Horloge.jour = 1                                   # Jour 1...
	Horloge.heure = 8.0                                # ... 8 h (la scène d'ouverture règle ensuite l'heure).
	Meteo.forcee = ""                                  # La météo du hasard.
	dernier_autel = {}                                 # Aucun autel encore.
	temps_de_jeu = 0.0                                 # Le temps de jeu repart de zéro.
	emplacement_actif = n                              # La nouvelle partie en cours.


# ------------------------------------------------------------------ LIEUX : DONJONS, AUTELS, POINT DE RETOUR

# Vrai si le joueur peut sauvegarder LIBREMENT ici : dehors oui, dans un donjon seulement près d'un autel.
func peut_sauver_ici() -> bool:
	var monde := _monde()                              # Le monde...
	if monde == null or monde.zone == null or monde.heros == null or monde.en_voyage or monde.en_scene:
		return false                                   # ... absent, ou en plein voyage / scène : non.
	return not monde.zone.donjon or pres_d_un_autel()  # Donjon : seulement près d'un autel.


# Vrai si le héros est près d'un autel (à PORTEE_AUTEL cases au plus) dans sa zone.
func pres_d_un_autel() -> bool:
	var monde := _monde()
	if monde == null or monde.zone == null or monde.heros == null:
		return false
	for a in get_tree().get_nodes_in_group("autels"):  # Chaque autel du jeu...
		if a.get_parent() == monde.zone:               # ... dans la zone du héros...
			var ecart: Vector2i = (a as Autel).case_ancrage() - monde.heros.case
			if maxi(absi(ecart.x), absi(ecart.y)) <= PORTEE_AUTEL:   # ... et assez près :
				return true
	return false


# Retient l'autel où le héros vient de prier (le point de retour après une défaite).
func noter_autel(chemin_zone: String, case_heros: Vector2i, regard: Vector2i) -> void:
	dernier_autel = {"zone": chemin_zone, "case": [case_heros.x, case_heros.y], "regard": [regard.x, regard.y]}
	_prevenir_point_de_retour()                        # Le combat (Progression) se réveillera ici après une défaite.


# Donne le point de retour au système du combat (Progression.definir_point_de_retour), s'il existe.
func _prevenir_point_de_retour() -> void:
	var s := classe("Progression")
	if s and s.has_method("definir_point_de_retour"):
		var p := point_de_retour()
		s.call("definir_point_de_retour", p["zone"], p["case"], p["regard"])


# LE POINT DE RETOUR après une défaite : le dernier autel utilisé, sinon la maison d'Aldren (à l'entrée).
# Renvoie {"zone": chemin de la carte, "case": Vector2i, "regard": Vector2i} : monde.voyager(zone, case, regard).
func point_de_retour() -> Dictionary:
	if not dernier_autel.is_empty() and ResourceLoader.exists(str(dernier_autel.get("zone", ""))):   # Un autel connu :
		var c: Array = dernier_autel["case"]
		var r: Array = dernier_autel["regard"]
		return {"zone": str(dernier_autel["zone"]), "case": Vector2i(int(c[0]), int(c[1])), "regard": Vector2i(int(r[0]), int(r[1]))}
	return {"zone": MAISON_ALDREN, "case": Vector2i(-1, -1), "regard": Vector2i.UP}   # Sinon : chez Aldren (case -1 = l'entrée).


# Le monde du jeu (null s'il n'y en a pas : menu de départ, tests).
func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde
