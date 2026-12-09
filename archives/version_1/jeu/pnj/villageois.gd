# villageois.gd : un habitant du village qui vit sa journée.
# Il hérite de personnage.gd (case, pas, apparence, bulle) et y ajoute :
#   - une ROUTINE : à telle heure, aller à tel lieu pour y faire telle activité
#     (travailler, flâner, discuter, dormir), en trouvant son chemin tout seul ;
#   - les DIALOGUES avec le héros (touche "interagir") ;
#   - les CONVERSATIONS avec les autres villageois (gérées par vie_du_village.gd).
# Tout son contenu (nom, apparence, routine, répliques) est dans donnees/villageois.json.

class_name Villageois  # Nom du script, utilisable partout sous le nom "Villageois".
extends Personnage     # Un villageois EST un personnage : il a tout ce qui est dans personnage.gd.

var DUREE_ENTRE_DISCUSSIONS: int = Donnees.reglage("pause_discussions", 40) * 1000  # Temps minimum entre deux conversations, en millisecondes (reglages_jeu.csv).

@export var identifiant := ""  # Sa clé dans donnees/villageois.json (ex : "bram"). Se règle dans l'inspecteur.

var infos: Dictionary = {}            # Toutes ses données lues dans villageois.json.
var nom := ""                         # Son nom affiché (ex : "Bram").
var activite: Dictionary = {}         # L'étape actuelle de sa routine (ex : {"de": "06:00", "lieu": "forge", "activite": "travaille"}).
var index_activite := -1              # Le numéro de cette étape dans la routine.
var destination := Vector2i.ZERO      # La case où il veut aller.
var chemin_restant: Array[Vector2i] = []  # Les cases qu'il lui reste à parcourir pour y arriver.
var attente := 0.0                    # Temps (secondes) avant sa prochaine action.
var blocages := 0                     # Combien de fois de suite quelqu'un lui a bloqué le passage.
var pret := false                     # Devient vrai après sa toute première mise en place.
var cache := false                    # Vrai quand il est rentré dormir chez lui (invisible).
var parle_au_joueur := false          # Vrai pendant un dialogue avec le héros.
var en_conversation := false          # Vrai pendant une conversation avec un autre villageois.
var derniere_discussion_ms := -100000 # Moment (en millisecondes) de sa dernière conversation avec un villageois.
var abordage: Dictionary = {}         # S'il a décidé d'aller parler au héros : la raison (règle "aborde"). Vide sinon.
var temps_abordage := 0.0             # Depuis combien de temps (secondes) il essaie d'aller parler au héros.
var prochain_abordage_ms := 8000      # Pas d'abordage avant ce moment (millisecondes depuis le lancement).

var pluie_connue := false             # S'il pleuvait la dernière fois qu'il a regardé le ciel.

var DISTANCE_ABORDAGE: int = Donnees.reglage("distance_abordage", 6)   # Il remarque le héros à cette distance (reglages_jeu.csv).
var DUREE_ABORDAGE: float = Donnees.reglage("duree_abordage", 20.0)  # Secondes avant d'abandonner (reglages_jeu.csv).


# Appelée une fois au démarrage.
func _ready() -> void:
	add_to_group("villageois")                               # On l'étiquette "villageois".
	infos = Donnees.villageois.get(identifiant, {})          # On lit ses données dans villageois.json.
	if infos.is_empty():                                     # Clé introuvable ?
		push_error("Villageois inconnu dans villageois.json : " + identifiant)
	nom = infos.get("nom", identifiant)                      # Son nom (ou sa clé si le nom manque).
	vitesse = infos.get("vitesse", 2.0)                       # Sa vitesse en pixels par image (villageois.csv). (1 = lent comme Aldric, 2 = normal).
	$Apparence.dossier_personnage = infos.get("apparence", "")  # Le dossier de ses calques LPC...
	$Apparence.charger_animation("walk")                     # ... qu'on charge.
	super._ready()                                           # Puis le démarrage commun à tous les personnages.


# Appelée à chaque image du jeu.
func _process(delta: float) -> void:
	super(delta)                            # D'abord le déplacement commun (personnage.gd).
	if not pret:                       # La toute première fois (la carte est alors prête),
		_demarrer()                    # on le place directement là où sa routine dit qu'il doit être.
		return
	if en_mouvement:                   # Pendant un pas, on attend qu'il soit fini.
		return
	_decider(delta)                    # On décide de ce qu'il fait maintenant.
	if not en_mouvement and apparence.en_marche:  # S'il n'a pas commencé de nouveau pas,
		apparence.afficher_immobile(regard)        # on arrête l'animation de marche.


# Le "cerveau" du villageois : appelé à chaque image quand il n'est pas en train de marcher.
func _decider(delta: float) -> void:
	if parle_au_joueur or en_conversation:  # Il discute : il ne fait rien d'autre.
		return
	if not abordage.is_empty():             # Il a décidé d'aller parler au héros :
		_aller_vers_le_heros(delta)         # c'est sa priorité.
		return
	var index := _index_routine()           # Quelle étape de la routine correspond à l'heure actuelle ?
	if index != index_activite or Meteo.pleut() != pluie_connue:  # L'heure a changé, ou la pluie commence / s'arrête :
		if Meteo.pleut() != pluie_connue and not cache:          # Il commente le temps.
			dire(_au_hasard(["Il pleut !", "Vite, à l'abri !", "Quel temps de chien...", "Encore la pluie !"]) if Meteo.pleut() else _au_hasard(["Enfin, la pluie s'arrête.", "Le soleil revient !"]), 2.5)
		pluie_connue = Meteo.pleut()
		_changer_activite(index)            # il part vers son nouveau lieu.
	if cache:                               # Il dort chez lui :
		if activite.get("activite") != "dort":  # si c'est l'heure de se lever,
			_sortir_de_chez_soi()           # il sort par sa porte.
		return
	attente -= delta                        # Le temps d'attente diminue...
	if attente > 0.0:                       # ... tant qu'il n'est pas écoulé, il patiente.
		return
	if not chemin_restant.is_empty():       # Il est en route :
		_suivre_chemin()                    # il fait le pas suivant.
	elif case != destination:               # Pas de chemin mais pas encore arrivé :
		chemin_restant = carte.chemin(case, destination)  # on recalcule le chemin,
		if chemin_restant.is_empty():       # et si c'est impossible pour l'instant,
			_choisir_destination()          # il choisit une autre place près du lieu,
			attente = 1.0                   # après une petite pause.
	elif not _verifier_abordage():          # Il est arrivé. S'il n'a pas de raison d'aller voir le héros,
		_faire_activite()                   # il fait son activité.


# Place le villageois directement à son lieu actuel (au lancement du jeu).
func _demarrer() -> void:
	pret = true
	index_activite = _index_routine()                    # L'étape de routine qui correspond à l'heure de départ.
	activite = infos.get("routine", [])[index_activite]  # On la garde.
	_choisir_destination()                               # On choisit sa case près du lieu,
	carte.liberer(case, self)                            # on libère sa case de départ,
	case = destination                                   # et on le "téléporte" directement à destination.
	position = centre_de_case(case)
	carte.occuper(case, self)
	if activite.get("activite") == "dort":               # Si c'est l'heure de dormir,
		_rentrer_chez_soi()                              # il est déjà chez lui.
	attente = randf_range(0.0, 2.0)                      # Petite pause au hasard, pour qu'ils ne bougent pas tous en même temps.


# Renvoie le numéro de l'étape de routine en cours (la dernière dont l'heure de début est passée).
func _index_routine() -> int:
	var routine: Array = infos.get("routine", [])         # La liste des étapes, triées par heure.
	var maintenant := Horloge.minutes()                   # L'heure actuelle, en minutes.
	var choix := routine.size() - 1                       # Avant la 1re étape du matin, on est encore dans la dernière de la veille.
	for i in routine.size():                              # On parcourt les étapes dans l'ordre :
		if Horloge.vers_minutes(routine[i]["de"]) <= maintenant:  # chaque étape déjà commencée...
			choix = i                                     # ... devient le choix actuel.
	return choix


# Passe à une nouvelle étape de routine : il choisit sa destination et calcule son chemin.
func _changer_activite(index: int) -> void:
	index_activite = index
	activite = infos.get("routine", [])[index]   # La nouvelle étape.
	if Meteo.pleut() and activite.get("activite") in ["flane", "discute"]:  # Sous la pluie, on ne flâne pas :
		activite = {"lieu": _lieu_maison(), "activite": "dort"}             # il rentre s'abriter chez lui.
	_choisir_destination()                       # Où exactement aller ?
	chemin_restant = carte.chemin(case, destination)  # Par où passer ?
	blocages = 0
	attente = randf_range(0.0, 1.5)              # Il ne part pas tous pile à la même seconde que les autres.


# Choisit la case précise où se rendre, près du lieu de l'activité.
func _choisir_destination() -> void:
	var le_lieu := carte.lieu(activite.get("lieu", ""))   # Le lieu (repère sur la carte).
	if le_lieu == null:                                   # Lieu introuvable : il reste où il est.
		destination = case
		return
	if activite.get("activite") == "dort":                # Pour dormir : la case exacte devant sa porte.
		destination = le_lieu.case()
	else:                                                 # Sinon : une case libre près du lieu (2 cases maximum).
		destination = carte.case_libre_pres_de(le_lieu.case(), self, 2)
	carte.reserver(destination, self)                     # Il la réserve : les autres iront ailleurs.


# Fait un pas sur le chemin calculé. Si quelqu'un bloque, il attend un peu puis contourne.
func _suivre_chemin() -> void:
	var prochaine := chemin_restant[0]                       # La case suivante du chemin.
	var direction := prochaine - case                        # La direction pour y aller.
	if abs(direction.x) + abs(direction.y) != 1:             # Le chemin ne part plus d'ici (il a été dérangé) :
		chemin_restant = carte.chemin(case, destination)     # on le recalcule.
		return
	if tenter_pas(direction):                                # Le pas a commencé :
		chemin_restant.remove_at(0)                          # cette case est faite.
		blocages = 0
		return
	blocages += 1                                            # Quelqu'un (ou quelque chose) bloque :
	attente = 0.5                                            # il attend une demi-seconde,
	if blocages >= 3:                                        # et au bout de 3 essais,
		chemin_restant = carte.chemin(case, destination, [prochaine])  # il cherche un chemin qui contourne l'obstacle.
		blocages = 0
		if chemin_restant.is_empty():                        # Toujours rien ? Il choisit une autre place.
			_choisir_destination()
			attente = 1.5


# Il est arrivé à son lieu : il fait son activité.
func _faire_activite() -> void:
	var le_lieu := carte.lieu(activite.get("lieu", ""))
	match activite.get("activite", "flane"):
		"dort":                                              # Dormir : il rentre chez lui.
			_rentrer_chez_soi()
		"travaille":                                         # Travailler : il reste à son poste...
			if randf() < 0.75 and le_lieu != null:
				regarder(le_lieu.regard)                     # ... le plus souvent tourné vers son ouvrage,
			else:
				regarder(_direction_au_hasard())             # ... et parfois il jette un œil autour de lui.
			attente = randf_range(3.0, 7.0)
		"discute":                                           # Discuter : il reste dans le coin, et bouge peu.
			if randf() < 0.3 and le_lieu != null:
				_petit_pas_au_hasard(le_lieu.case(), 1)
			attente = randf_range(4.0, 8.0)
		_:                                                   # Flâner (ou activité inconnue) : il se promène autour du lieu.
			if le_lieu != null:
				_petit_pas_au_hasard(le_lieu.case(), 3)
			attente = randf_range(2.0, 5.0)


# Fait un pas au hasard, sans s'éloigner de plus de "rayon" cases du centre.
func _petit_pas_au_hasard(centre: Vector2i, rayon: int) -> void:
	var directions := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	directions.shuffle()                                      # Dans un ordre au hasard.
	for direction in directions:
		var cible: Vector2i = case + direction
		var ecart: Vector2i = cible - centre
		var reserve = carte.reservations.get(cible)           # Quelqu'un a-t-il réservé cette case ?
		if abs(ecart.x) + abs(ecart.y) > rayon:               # Trop loin du lieu :
			continue                                          # direction suivante.
		if reserve != null and reserve != self:               # Réservée par un autre :
			continue                                          # direction suivante.
		if tenter_pas(direction):                             # Le pas a commencé :
			destination = cible                               # c'est sa nouvelle place,
			carte.reserver(destination, self)                 # qu'il réserve.
			return
	regarder(_direction_au_hasard())                          # Aucun pas possible : il regarde ailleurs.


# Renvoie une des 4 directions au hasard.
func _direction_au_hasard() -> Vector2i:
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random()


# Il rentre chez lui : il devient invisible et libère sa case.
func _rentrer_chez_soi() -> void:
	cache = true
	visible = false
	bulle.cacher()
	carte.liberer(case, self)


# Il sort de chez lui, s'il n'y a personne devant sa porte.
func _sortir_de_chez_soi() -> void:
	if not carte.est_libre(case, self):    # Quelqu'un attend devant la porte :
		return                             # il sortira plus tard.
	cache = false
	visible = true
	carte.occuper(case, self)
	regarder(Vector2i.DOWN)                # Il sort face à la rue.
	attente = 0.5


# Vrai s'il est disponible pour discuter avec un autre villageois.
func peut_discuter() -> bool:
	if not pret or cache or en_mouvement or parle_au_joueur or en_conversation or not abordage.is_empty():
		return false                                          # Occupé.
	if not chemin_restant.is_empty() or case != destination:  # Encore en route.
		return false
	if not activite.get("activite") in ["flane", "discute", "travaille"]:
		return false
	return Time.get_ticks_msec() - derniere_discussion_ms > DUREE_ENTRE_DISCUSSIONS  # Pas déjà discuté il y a peu.


# Vrai s'il est en train de marcher vers un lieu.
func est_en_route() -> bool:
	return en_mouvement or not chemin_restant.is_empty()


# Appelée par le héros quand il lui parle (touche E). Toute la discussion est gérée par conversation.gd.
func interagir(heros: Node) -> void:
	if cache or parle_au_joueur:      # Invisible, ou déjà en train de parler au héros :
		return                        # rien.
	en_conversation = false           # S'il discutait avec un villageois, il s'interrompt.
	bulle.cacher()
	parle_au_joueur = true            # Il s'arrête pour parler.
	regarder_vers(heros)              # Il se tourne vers le héros.
	var discussion := Conversation.new(self, heros, abordage)  # On prépare la discussion (avec la raison s'il est venu te voir),
	abordage = {}                     # (il n'a plus besoin de t'appeler)
	await discussion.derouler()       # et on la déroule jusqu'au "Au revoir".
	parle_au_joueur = false           # Puis il reprend sa journée.
	attente = 1.0
	chemin_restant = carte.chemin(case, destination)  # (il retourne à sa place)


# Renvoie une réplique au hasard selon son activité du moment (travaille, flâne, discute...).
func replique_du_moment() -> Array:
	var dialogues: Dictionary = infos.get("dialogues", {})
	var possibles: Array = dialogues.get(activite.get("activite", ""), dialogues.get("defaut", [["..."]]))  # Répliques pour son activité (ou par défaut).
	return possibles.pick_random()                                # Une au hasard.


# ---------------------------------------------------------------------------
# C'EST LUI QUI VIENT TE PARLER
# Certains PNJ viennent vers le héros d'eux-mêmes : pour faire connaissance, parce qu'ils ont
# entendu une rumeur, ou parce qu'ils ont une mission à proposer (règles "aborde" dans villageois.json).
# Si tu l'ignores, il s'en souviendra.
# ---------------------------------------------------------------------------

# Cherche s'il a une raison d'aller parler au héros. Renvoie vrai s'il part le voir.
func _verifier_abordage() -> bool:
	if Dialogue.est_ouvert or Time.get_ticks_msec() < prochain_abordage_ms:   # Pas pendant un dialogue, ni trop souvent.
		return false
	var heros = get_tree().get_first_node_in_group("joueur")
	if heros == null or _distance_a(heros.case) > DISTANCE_ABORDAGE:          # Le héros est trop loin : il ne le voit pas.
		return false
	prochain_abordage_ms = Time.get_ticks_msec() + 5000                      # On ne revérifie pas avant 5 secondes.
	var regles: Array = infos.get("aborde", [])
	for i in regles.size():
		var regle: Dictionary = regles[i]
		var deja := identifiant + ":aborde:" + str(i)                         # Chaque règle ne sert qu'une fois.
		if Memoire.sait(deja) or Memoire.relation(identifiant) < regle.get("relation_min", -99):
			continue
		if not Memoire.conditions_remplies(regle.get("si", [])):
			continue
		if not regle.get("connait", []).all(func(r): return Memoire.connait(identifiant, r)):
			continue
		Memoire.noter(deja)
		abordage = regle                                                      # C'est décidé : il y va.
		temps_abordage = 0.0
		var prenom := Memoire.nom_du_heros() if Memoire.connait(identifiant, "rumeur:nom") else "toi"
		dire(regle.get("appel", "Hé, {joueur} !").format({"joueur": prenom}), 3.0)  # Il l'appelle.
		return true
	return false


# Il marche vers le héros, puis l'attend à côté de lui. S'il est ignoré trop longtemps, il abandonne.
func _aller_vers_le_heros(delta: float) -> void:
	var heros = get_tree().get_first_node_in_group("joueur")
	temps_abordage += delta
	if heros == null or temps_abordage > DUREE_ABORDAGE or _distance_a(heros.case) > DISTANCE_ABORDAGE + 3:
		_abandonner_abordage()                     # Trop long, ou le héros est parti : tant pis.
		return
	if _distance_a(heros.case) == 1:               # Il est juste à côté :
		regarder_vers(heros)                       # il le regarde et attend qu'on lui parle (touche E).
		if not bulle.visible and randf() < 0.01:   # De temps en temps, il insiste.
			dire("Hé ! Par ici !", 2.0)
		return
	attente -= delta
	if attente > 0.0:
		return
	var cible := carte.case_libre_pres_de(heros.case, self, 1)   # Une case libre juste à côté du héros.
	var trajet := carte.chemin(case, cible)
	if cible == heros.case or trajet.is_empty():   # Pas de place pour l'instant :
		attente = 0.5                              # il réessaiera dans une demi-seconde.
		return
	tenter_pas(trajet[0] - case)                   # Un pas vers le héros.


# Le héros l'a ignoré : il s'en souviendra (et ça ne lui plaît pas).
func _abandonner_abordage() -> void:
	abordage = {}
	Memoire.noter(identifiant + ":ignore")
	Memoire.changer_relation(identifiant, -1)
	dire("Bon... tant pis.", 2.5)
	prochain_abordage_ms = Time.get_ticks_msec() + 60000   # Il ne réessaie pas avant une minute.
	_choisir_destination()                                  # Il retourne à ses occupations.
	chemin_restant = carte.chemin(case, destination)


# Le lieu de sa maison : celui de l'étape "dort" de sa routine.
func _lieu_maison() -> String:
	for etape in infos.get("routine", []):
		if etape.get("activite") == "dort":
			return etape.get("lieu", "")
	return ""


# Un élément au hasard dans une liste de phrases.
func _au_hasard(liste: Array) -> String:
	return liste.pick_random()


# Distance (en cases) entre lui et une case.
func _distance_a(autre: Vector2i) -> int:
	return abs(autre.x - case.x) + abs(autre.y - case.y)


# Juste à la fin d'un pas : s'il est en route, il fait AUSSITÔT le pas suivant (sans s'arrêter une image).
func _apres_pas() -> void:
	if not chemin_restant.is_empty() or not abordage.is_empty():
		_decider(0.0)
