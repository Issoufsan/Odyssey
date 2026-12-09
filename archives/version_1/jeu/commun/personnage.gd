# personnage.gd : ce que TOUS les personnages ont en commun (le héros comme les villageois).
#   - une case sur la grille et une direction de regard,
#   - un pas d'une case à la fois, en glissant en douceur,
#   - une apparence (calques LPC) et une bulle de parole.
# Le héros (joueur.gd) et les villageois (villageois.gd) "héritent" de ce script :
# ils ont tout ce qui est écrit ici, plus leur propre comportement.

class_name Personnage  # Nom du script, utilisable partout sous le nom "Personnage".
extends Node2D         # Node2D = un élément du monde 2D.

signal pas_termine  # Signal envoyé à la fin de chaque pas.

const TAILLE_CASE := 32  # Taille d'une case en pixels.

# Vitesse en PIXELS PAR IMAGE (le jeu affiche 60 images par seconde).
# Comme dans les vieux Pokémon, on avance d'un nombre de pixels RÉGULIER à chaque image : 1, 2, 3 ou 4 (un nombre entier).
# (Avec un nombre irrégulier, le personnage avancerait de 1, puis 2, puis 1 pixel... et le mouvement saccaderait.)
@export var vitesse := 2.0

var case := Vector2i.ZERO        # La case où se trouve le personnage (colonne, ligne).
var case_visee := Vector2i.ZERO  # La case vers laquelle il marche (pendant un pas).
var depart_pas := Vector2.ZERO   # Sa position au début du pas.
var progres := 0.0               # Combien de pixels il a déjà parcourus dans ce pas (de 0 à 32).
var regard := Vector2i.DOWN      # La direction vers laquelle il regarde.
var en_mouvement := false        # Vrai pendant qu'il glisse vers la case suivante.
var carte: Carte                 # La carte sur laquelle il se trouve (pour savoir où il peut aller).
var apparence: Apparence         # Son dessin (les calques LPC).
var bulle: Bulle                 # Sa bulle de parole.


# Appelée une fois au démarrage.
func _ready() -> void:
	carte = get_tree().get_first_node_in_group("carte")  # On retrouve la carte grâce à son étiquette.
	apparence = $Apparence                               # On récupère son dessin (le nœud enfant "Apparence").
	case = Vector2i((position / TAILLE_CASE).floor())    # On calcule sa case à partir de sa position en pixels,
	position = centre_de_case(case)                      # et on le place pile au centre de cette case.
	carte.occuper(case, self)                            # On signale à la carte que cette case est prise.
	apparence.afficher_immobile(regard)                  # Il apparaît debout.
	bulle = Bulle.new()                                  # On lui crée une bulle de parole,
	add_child(bulle)                                     # qu'on accroche au personnage (elle le suivra).


# Essaie d'avancer d'une case dans une direction. Renvoie vrai si le pas a commencé.
func tenter_pas(direction: Vector2i) -> bool:
	if en_mouvement:                              # Déjà en train de marcher :
		return false                              # on attend la fin du pas en cours.
	regard = direction                            # Il se tourne dans la direction voulue.
	var cible := case + direction                 # La case juste devant lui.
	if not carte.est_libre(cible, self):          # Bloquée (mur, objet, quelqu'un) ?
		apparence.afficher_immobile(regard)       # Il reste sur place, tourné vers l'obstacle.
		return false
	en_mouvement = true                           # C'est parti : le pas commence.
	carte.occuper(cible, self)                    # On réserve tout de suite la case d'arrivée (personne ne pourra y entrer).
	case_visee = cible
	depart_pas = centre_de_case(case)             # Il part du centre de sa case...
	progres = 0.0                                 # ... et n'a encore rien parcouru.
	apparence.vitesse_animation = vitesse * 60.0 / 8.0   # Les pieds suivent la vitesse : un cycle de marche = 2 cases.
	apparence.jouer_marche(regard)                # Animation de marche.
	return true


# Appelée à CHAQUE image affichée (60, 144 ou 165 fois par seconde selon l'écran) :
# pendant un pas, le personnage avance selon le temps écoulé ("delta").
# (Avant, on bougeait 60 fois par seconde seulement : sur un écran 165 Hz, certaines images
#  restaient sur place et d'autres sautaient -> saccades. Solution trouvée sur la doc Godot "jitter, stutter".)
# Les scripts enfants (joueur, villageois) appellent cette fonction avec super(delta).
func _process(delta: float) -> void:
	if not en_mouvement:
		return
	progres = minf(progres + vitesse * 60.0 * delta, TAILLE_CASE)         # "vitesse" pixels par 1/60e de seconde...
	position = depart_pas + Vector2(regard) * floorf(progres)             # ... toujours sur un pixel entier (pas de flou, pas de saut).
	if progres >= TAILLE_CASE:                                            # Arrivé au centre de la case suivante :
		_fin_du_pas(case_visee)
		_apres_pas()                                                      # On enchaîne tout de suite le pas suivant (sans pause).


# Appelée à la fin de chaque pas.
func _fin_du_pas(cible: Vector2i) -> void:
	carte.liberer(case, self)  # Il quitte son ancienne case : elle redevient libre.
	case = cible               # Il est maintenant sur la case d'arrivée.
	en_mouvement = false       # Le pas est fini.
	pas_termine.emit()         # On prévient ceux qui attendaient la fin du pas.


# Juste après un pas : le héros et les villageois décident ici s'ils continuent à marcher,
# DANS LA MÊME IMAGE (sinon ils s'arrêteraient une image à chaque case : petit "à-coup").
# Chaque type de personnage écrit sa propre version (joueur.gd, villageois.gd).
func _apres_pas() -> void:
	pass


# Tourne le personnage dans une direction, sans bouger.
func regarder(direction: Vector2i) -> void:
	regard = direction
	if not en_mouvement:                      # (Pendant un pas, l'animation de marche continue.)
		apparence.afficher_immobile(regard)


# Tourne le personnage vers un autre personnage (pour lui parler).
func regarder_vers(autre: Personnage) -> void:
	var ecart := autre.case - case            # Différence de position entre les deux.
	if ecart == Vector2i.ZERO:                # Même case (ne devrait pas arriver) :
		return                                # on ne change rien.
	if abs(ecart.x) >= abs(ecart.y):          # Plus d'écart à l'horizontale :
		regarder(Vector2i(sign(ecart.x), 0))  # il regarde à gauche ou à droite.
	else:                                     # Plus d'écart à la verticale :
		regarder(Vector2i(0, sign(ecart.y)))  # il regarde en haut ou en bas.


# Affiche une phrase dans la bulle au-dessus de sa tête pendant "duree" secondes.
func dire(texte: String, duree: float = 3.0) -> void:
	bulle.montrer(texte, duree)


# Où afficher la touche "E" au-dessus de lui (un peu au-dessus de sa tête).
func point_indicateur() -> Vector2:
	return global_position + Vector2(0, -50)


# Renvoie la position en pixels du centre d'une case.
func centre_de_case(une_case: Vector2i) -> Vector2:
	return Vector2(une_case * TAILLE_CASE) + Vector2(TAILLE_CASE, TAILLE_CASE) / 2.0  # Coin de la case + une demi-case.
