# joueur.gd : le héros, contrôlé au clavier.
# Il hérite de personnage.gd (case, pas, apparence, bulle) et y ajoute :
#   - le déplacement avec les touches,
#   - l'interaction (parler, lire, examiner) avec la touche "interagir",
#   - la caméra qui le suit.

extends Personnage  # Le héros EST un personnage : il a tout ce qui est dans personnage.gd.

@onready var camera: Camera2D = $Camera2D  # La caméra qui suit le héros.

var indicateur: IndicateurTouche  # La touche "E" affichée au-dessus de ce avec quoi on peut interagir.


# Appelée une fois au démarrage.
func _ready() -> void:
	add_to_group("joueur")  # On l'étiquette "joueur" (les villageois pourront le saluer).
	vitesse = Donnees.reglage("vitesse_heros", 2.0)    # Sa vitesse en pixels par image (reglages_jeu.csv).
	var arrivee = get_tree().get_first_node_in_group("carte").lieu(Voyage.point_arrivee) if Voyage.point_arrivee != "" else null
	if arrivee != null:                       # On arrive d'une autre carte : on apparaît au point d'arrivée
		position = arrivee.position           # (ex : à l'entrée est du village),
		regard = arrivee.regard               # tourné dans le bon sens.
	super._ready()          # On lance d'abord le démarrage commun à tous les personnages (personnage.gd).
	_regler_camera()        # Puis on empêche la caméra de sortir de la carte.
	indicateur = IndicateurTouche.new()  # On crée l'indicateur "E",
	add_child(indicateur)                # qu'on accroche au héros.


# Appelée à chaque image du jeu.
func _process(delta: float) -> void:
	super(delta)                            # D'abord le déplacement commun (personnage.gd).
	_mettre_a_jour_indicateur()             # La touche "E" apparaît au-dessus de ce qui est devant lui.
	if en_mouvement:                        # Pendant un pas, on attend qu'il soit fini.
		return
	if Dialogue.est_ouvert:                 # Pendant un dialogue, le héros ne bouge pas.
		apparence.afficher_immobile(regard)
		return
	var direction := _lire_direction()      # Quelle touche de direction est appuyée ?
	if direction == Vector2i.ZERO:          # Aucune :
		apparence.afficher_immobile(regard) # il reste debout.
		return
	tenter_pas(direction)                   # Sinon, il essaie d'avancer (ou se tourne s'il y a un obstacle).


# Appelée quand le joueur appuie sur une touche (avant la boîte de dialogue).
func _unhandled_input(evenement: InputEvent) -> void:
	if not evenement.is_action_pressed("interagir"):  # On ne s'occupe que de la touche "interagir".
		return
	if Dialogue.est_ouvert or en_mouvement:           # Dialogue déjà ouvert, ou en plein pas :
		return                                        # on laisse faire (c'est la boîte qui gère la touche).
	var cible := carte.interactif_en(case + regard)   # Y a-t-il quelqu'un ou quelque chose juste devant lui ?
	if cible != null:                                 # Oui :
		get_viewport().set_input_as_handled()         # on "consomme" la touche (pour ne pas sauter la 1re ligne),
		cible.interagir(self)                         # et on lui parle / on l'examine.


# Affiche la touche "E" au-dessus du PNJ ou de l'objet juste devant le héros (et la cache sinon).
func _mettre_a_jour_indicateur() -> void:
	if Dialogue.est_ouvert or en_mouvement:            # Pendant un dialogue ou un pas : pas d'indicateur.
		indicateur.suivre(null)
		return
	indicateur.suivre(carte.interactif_en(case + regard))  # Ce qui est devant lui (ou rien = null).


# Renvoie la direction appuyée, ou ZERO si rien n'est appuyé. Une seule direction à la fois (pas de diagonale).
func _lire_direction() -> Vector2i:
	if Input.is_action_pressed("haut"):
		return Vector2i.UP      # (0, -1) : une case vers le haut.
	if Input.is_action_pressed("bas"):
		return Vector2i.DOWN    # (0, 1) : une case vers le bas.
	if Input.is_action_pressed("gauche"):
		return Vector2i.LEFT    # (-1, 0) : une case vers la gauche.
	if Input.is_action_pressed("droite"):
		return Vector2i.RIGHT   # (1, 0) : une case vers la droite.
	return Vector2i.ZERO        # (0, 0) : aucune direction.


# Bloque la caméra aux bords de la carte, pour ne jamais montrer le vide autour.
func _regler_camera() -> void:
	var zone := carte.sol.get_used_rect()               # Le rectangle de cases du sol.
	camera.limit_left = zone.position.x * TAILLE_CASE   # Bord gauche, en pixels.
	camera.limit_top = zone.position.y * TAILLE_CASE    # Bord du haut.
	camera.limit_right = zone.end.x * TAILLE_CASE       # Bord droit.
	camera.limit_bottom = zone.end.y * TAILLE_CASE      # Bord du bas.


# Juste à la fin d'un pas : si une flèche est toujours appuyée, il repart AUSSITÔT (sans s'arrêter une image).
func _apres_pas() -> void:
	if Dialogue.est_ouvert or get_tree().paused:
		return
	var direction := _lire_direction()
	if direction != Vector2i.ZERO:
		tenter_pas(direction)
