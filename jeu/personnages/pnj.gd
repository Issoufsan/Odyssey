# pnj.gd : un personnage non joueur (villageois...).
# SANS horaire : il se promène au hasard (ou reste sur place si se_promene est faux), comme avant.
# AVEC horaire (voir horaire.gd) : il suit son emploi du temps : il marche jusqu'à son travail,
# flâne sur la place, rentre chez lui le soir (il disparaît par la porte) et dort la nuit.
# Plus tard : discussions selon l'heure, mémoire (étape « PNJ »).

class_name Pnj
extends Personnage

@export var nom_affiche := "Villageois"   # Le nom montré dans la boîte de dialogue.
@export var repliques: Array[String] = ["Bonjour."]   # Ce qu'il dit (une réplique par appui).
@export var se_promene := true            # Faux = il reste à sa place (marchand, garde...).
@export var horaire: Array = []           # Son emploi du temps : [[heure, lieu, action], ...] (vide = pas d'horaire).

var en_discussion := false         # Vrai pendant qu'il parle au héros (il ne bouge plus).
var chemin: Array[Vector2i] = []   # Les prochaines cases à parcourir.
var attente := 1.0                 # Secondes de pause avant de repartir.

# --- Ce qui sert seulement aux PNJ qui ont un horaire ---
var etape := -1                    # Le numéro de l'étape de l'horaire qu'il suit en ce moment.
var dedans: Maison = null          # La maison où il est entré (null = il est dehors, visible).
var dort := false                  # Vrai s'il dort (dans sa maison).
var _action := ""                  # L'action de l'étape en cours ("aller", "flaner", "entrer", "dormir").
var _lieu := Vector2i.ZERO         # La case du lieu de l'étape (pour une maison : la case devant sa porte).
var _maison_visee: Maison = null   # La maison de l'étape (si le lieu est une maison).
var _but := Vector2i.ZERO          # La case où il marche MAINTENANT (le lieu, ou un coin de la place s'il flâne).


func _ready() -> void:
	vitesse = 96.0                 # Un peu moins vite que le héros (120).
	var depart := Vector2i((position / TAILLE_CASE).floor())   # La case où on l'a posé.
	var ancien: Node = null        # Celui qui occupait déjà cette case (un autre PNJ déjà placé...).
	if not horaire.is_empty():
		if zone == null:
			zone = get_tree().get_first_node_in_group("zone")      # (Comme dans personnage.gd.)
		ancien = zone.occupants.get(depart)
	super()                        # (Cela occupe la case de départ, même si quelqu'un y était déjà.)
	if not horaire.is_empty():     # S'il a un horaire, on le pose tout de suite là où il doit être à cette heure-ci
		if ancien != null and ancien != self:
			zone.occuper(depart, ancien)  # (d'abord on rend la case de départ à celui qui y était : bug vu sur une capture,
		_se_placer_selon_horaire() # deux villageois sur la même case) ; comme Stardew Valley quand on arrive sur une carte.


func _process(delta: float) -> void:
	super(delta)                                   # Le déplacement commun (personnage.gd).
	if not horaire.is_empty():                     # Avec un horaire : il suit son emploi du temps...
		_vivre_selon_horaire(delta)
		return                                     # ... et ne se promène PAS au hasard.
	if en_mouvement or en_discussion or not se_promene:
		return
	attente -= delta
	if attente > 0.0:
		return
	if chemin.is_empty():                          # Plus de chemin : il choisit une ligne droite de 3 à 6 cases.
		var dir: Vector2i = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random()
		for i in randi_range(3, 6):
			chemin.append(dir)
		attente = randf_range(0.5, 1.5)
		return
	if not tenter_pas(chemin.pop_front()):         # Bloqué : il oublie ce chemin.
		chemin.clear()


# À la fin d'un pas : s'il a encore du chemin, il enchaîne SANS s'arrêter.
func _continuer() -> bool:
	if chemin.is_empty() and not horaire.is_empty():   # Avec un horaire : arrivé au bout du chemin,
		attente = 0.0                                  # il fait ce qu'il a à faire sans attendre.
		return false
	if chemin.is_empty():
		attente = randf_range(0.8, 2.5)
		return false
	return tenter_pas(chemin.pop_front())



# Le héros lui parle : il s'arrête et se tourne vers lui.
func parler(heros: Personnage) -> void:
	en_discussion = true
	chemin.clear()
	var vers := heros.case - case                  # La direction du héros...
	vers = Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))  # ... réduite à haut/bas/gauche/droite.
	if vers != Vector2i.ZERO and not en_mouvement:
		regard = vers
		apparence.arreter(regard)


# Ce qu'il dit (plus tard : selon l'heure, l'amitié, les quêtes...).
func repliques_pour(_heros: Personnage) -> Array:
	return repliques


# La discussion est finie : il reprend sa vie, après une petite pause.
func fin_de_discussion() -> void:
	en_discussion = false
	attente = 1.5


# ================================================================== L'EMPLOI DU TEMPS (horaire)

# Appelée à chaque image (pour un PNJ qui a un horaire).
func _vivre_selon_horaire(delta: float) -> void:
	var e := Horaire.etape_a(horaire, Horloge.heure)          # L'étape qui correspond à l'heure actuelle.
	if e != etape:                                            # L'heure de changer d'activité !
		etape = e
		_preparer_etape()
	if dedans:                                                # Il est dans une maison :
		if Horaire.entre_dedans(_action) and _maison_visee == dedans:
			dort = _action == "dormir"                        #   il y reste (et dort si c'est l'heure) ;
		else:
			_sortir()                                         #   sinon il sort (s'il peut : la porte doit être libre).
		return
	if en_mouvement or en_discussion:                         # En plein pas, ou il parle : on ne décide rien.
		return
	attente -= delta                                          # Une petite pause ?
	if attente > 0.0:
		return
	if case == _but:                                          # Arrivé là où il voulait aller :
		_arrive()
		return
	if chemin.is_empty():                                     # Pas encore de chemin : on le cherche.
		chemin = Horaire.chemin(zone, case, _but, self)       # D'abord en contournant aussi les gens...
		if chemin.is_empty():
			chemin = Horaire.chemin(zone, case, _but, self, false)  # ... sinon en espérant qu'ils bougent.
		if chemin.is_empty():                                 # Vraiment aucun chemin : il réessaiera plus tard.
			attente = 1.0
			return
	if not tenter_pas(chemin.pop_front()):                    # Quelqu'un ou quelque chose lui barre la route :
		chemin.clear()                                        #   il oublie ce chemin (il en cherchera un autre),
		attente = 0.4                                         #   après une petite pause.
		if case + regard == _but and not Horaire.entre_dedans(_action):  # Quelqu'un est SUR sa case de travail :
			_but = Horaire.case_libre_pres_de(zone, _but, self)          #   il se met juste à côté.


# Lit l'étape en cours de l'horaire : où aller et quoi y faire.
func _preparer_etape() -> void:
	var e: Array = horaire[etape]                             # [heure, lieu, action]
	_action = e[2]
	_maison_visee = null
	if e[1] is String:                                        # Le lieu est une maison (son nom dans la carte) :
		_maison_visee = zone.get_node_or_null(e[1]) as Maison
		_lieu = _maison_visee.case_porte() if _maison_visee else case   # on va devant sa porte.
	else:                                                     # Le lieu est une case :
		_lieu = e[1]
	_but = _lieu                                              # C'est là qu'il marche.
	chemin.clear()                                            # L'ancien chemin ne sert plus.
	attente = 0.0                                             # Il part tout de suite.


# Il est arrivé à sa case : il fait l'action de l'étape.
func _arrive() -> void:
	match _action:
		"entrer", "dormir":                                   # Devant la porte : il entre.
			if _maison_visee:
				_entrer(_maison_visee)
		"flaner":                                             # Sur la place : il choisit un autre coin tout près.
			_but = _coin_de_flanerie()
			attente = randf_range(1.5, 4.0)                   # Après avoir un peu attendu.
		_:                                                    # "aller" : il reste là, tourné vers nous.
			regard = Vector2i.DOWN
			apparence.arreter(regard)
			attente = 1.0


# Une case libre au hasard, à 2 cases au plus du lieu de flânerie (ou le lieu lui-même).
func _coin_de_flanerie() -> Vector2i:
	for i in 8:                                               # 8 essais au hasard.
		var r := Horaire.RAYON_FLANERIE
		var c := _lieu + Vector2i(randi_range(-r, r), randi_range(-r, r))
		if zone.est_libre(c, self):                           # Une case libre :
			return c                                          # on la prend.
	return case                                               # Rien de libre : il reste où il est.


# Il entre dans une maison : il disparaît par la porte et libère sa case.
func _entrer(m: Maison) -> void:
	dedans = m
	dort = _action == "dormir"
	chemin.clear()
	zone.liberer(case, self)                                  # Sa case redevient libre (le héros peut passer).
	zone.liberer(case_visee, self)
	case = m.case_de_la_porte()                               # Il est « dans la porte » (une case du mur, que personne n'occupe)...
	case_visee = case
	position = centre(case)                                   # ... rangé là...
	visible = false                                           # ... et on ne le voit plus.


# Il ressort de la maison : il réapparaît devant la porte. Renvoie faux si la porte est bloquée.
func _sortir() -> bool:
	var porte := dedans.case_porte()                          # La case devant la porte.
	if not zone.est_libre(porte, self):                       # Quelqu'un est devant : il attend.
		return false
	dedans = null
	dort = false
	case = porte                                              # Il réapparaît devant la porte...
	case_visee = porte
	position = centre(porte)
	zone.occuper(porte, self)
	regard = Vector2i.DOWN                                    # ... tourné vers nous.
	apparence.arreter(regard)
	visible = true
	attente = 0.3                                             # Petite pause avant de partir.
	return true


# Au chargement de la carte : il est TOUT DE SUITE là où son horaire le met (dans sa maison, au travail...).
func _se_placer_selon_horaire() -> void:
	etape = Horaire.etape_a(horaire, Horloge.heure)           # L'étape de l'heure actuelle.
	_preparer_etape()
	if Horaire.entre_dedans(_action) and _maison_visee:       # Il doit être dans une maison : il y est déjà.
		_entrer(_maison_visee)
		return
	var c := Horaire.case_libre_pres_de(zone, _lieu, self)    # Sinon : sur son lieu (ou juste à côté si c'est pris).
	zone.liberer(case, self)                                  # Il quitte sa case de départ...
	case = c                                                  # ... pour celle du lieu.
	case_visee = c
	position = centre(c)
	zone.occuper(c, self)


# Le texte quand le héros frappe à une porte fermée : il dépend de qui est à l'intérieur.
static func texte_quand_on_frappe(maison: Maison) -> String:
	var gens: Array = []                                      # Les PNJ entrés dans cette maison.
	if maison.get_parent():
		gens = maison.get_parent().get_children().filter(func(n): return n is Pnj and n.dedans == maison)
	if gens.is_empty():                                       # Personne : le texte habituel de la maison.
		return maison.texte_porte_fermee
	for p in gens:                                            # Quelqu'un dort ?
		if p.dort:
			return "Tu frappes... Chut ! %s dort." % p.nom_affiche
	return "%s, derrière la porte : « Pas maintenant, reviens plus tard ! »" % gens[0].nom_affiche
