# barre_vie_carte.gd : petite barre de vie affichée sur la CARTE au-dessus des monstres et des compagnons blessés.
# Cachée quand ils sont en pleine forme (PV >= PV max) ; visible dès qu'ils perdent des PV, sans chiffres.
# Reprend exactement les couleurs de jeu/combat/barre_vie.gd : rouge (> 25 %), rouge sombre de danger (<= 25 %).

class_name BarreVieCarte                                            # Utilisable partout sous le nom « BarreVieCarte ».
extends Node2D                                                      # Un dessin 2D accroché au personnage ou au monstre.

const LARGEUR := 20.0                                               # Largeur de la barre, en pixels (sans le bord).
const HAUTEUR := 3.0                                                # Hauteur de la barre, en pixels (sans le bord).
const ECART_TETE := 3.0                                             # Espace en pixels au-dessus du haut de la tête.
const HAUTEUR_PERSO := -36.0                                        # Place par défaut au-dessus de la tête d'un personnage LPC.
const Z_BARRE := 155                                                # Au-dessus des toits, arbres et météo, sous les émotes (160).

var pv := 1                                                         # Points de vie actuels affichés.
var pv_max := 1                                                     # Points de vie maximum.


# Prépare la couche d'affichage et l'éclairage pour que la barre reste lisible de jour comme de nuit.
func _ready() -> void:
	z_index = Z_BARRE                                               # Passe devant les arbres, les toits et la pluie.
	z_as_relative = false                                           # Hauteur d'affichage valable sur toute la carte.
	var brillant := CanvasItemMaterial.new()                        # Matière non assombrie...
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED    # ... pour rester lisible même la nuit.
	material = brillant                                             # Applique la matière à cette barre.
	_maj_visibilite()                                               # Cache la barre si le personnage est en pleine forme.


# Met à jour les PV montrés par la barre (cachée à PV max, visible quand blessé).
func definir(nouveaux_pv: int, nouveau_max: int) -> void:
	pv_max = maxi(1, nouveau_max)                                   # Garde un maximum d'au moins 1 pour éviter la division par zéro.
	pv = clampi(nouveaux_pv, 0, pv_max)                             # Borne les PV entre 0 et le maximum.
	_maj_visibilite()                                               # Affiche ou cache selon l'état de santé.
	queue_redraw()                                                  # Redessine la barre avec la nouvelle largeur et couleur.


# Part de vie restante entre 0.0 et 1.0.
func part() -> float:
	return clampf(float(pv) / float(maxi(1, pv_max)), 0.0, 1.0)     # Proportion de vie restante.


# Largeur en pixels de la partie colorée de la barre (0 si K.-O., au moins 1 px tant qu'il reste 1 PV).
func largeur_remplie() -> float:
	var p := part()                                                 # Part de vie actuelle.
	if p <= 0.0:                                                    # Plus aucun PV :
		return 0.0                                                  #   barre vide.
	return maxf(1.0, LARGEUR * p)                                   # Au moins 1 pixel visible tant qu'il reste de la vie.


# Couleur de la barre selon la vie restante (réutilise BarreVie.couleur : rouge normal, ou sombre à 25 % ou moins).
func couleur_actuelle() -> Color:
	return BarreVie.couleur(part())                                 # Rouge vif (> 25 %) ou rouge sombre (<= 25 %).


# Rectangle intérieur de la barre (centré en largeur, posé juste au-dessus du point (0, 0)).
func rect_barre() -> Rect2:
	return Rect2(-LARGEUR * 0.5, -HAUTEUR, LARGEUR, HAUTEUR)        # 20 x 3 pixels centrés horizontalement.


# Met à jour la visibilité : visible uniquement quand le personnage est blessé (PV < PV max).
func _maj_visibilite() -> void:
	visible = pv < pv_max                                           # Cachée en pleine forme, visible dès qu'il manque au moins 1 PV.


# Dessine le creux noir, le fond sombre, la barre colorée et son reflet clair en haut (style barre_vie.gd).
func _draw() -> void:
	var fond := rect_barre()                                        # Le rectangle intérieur (20 x 3 pixels).
	draw_rect(fond.grow(1.0), Color(0.02, 0.02, 0.02))              # Le contour noir de 1 pixel autour de la barre.
	draw_rect(fond, Color(0.25, 0.2, 0.18))                         # Le fond sombre pour la partie de vie perdue.
	var largeur := largeur_remplie()                                # Largeur colorée selon les PV restants.
	if largeur > 0.0:                                               # S'il reste au moins un peu de vie :
		var plein := Rect2(fond.position, Vector2(largeur, HAUTEUR))  # Rectangle de la vie restante.
		draw_rect(plein, couleur_actuelle())                        # Remplissage rouge (ou rouge sombre sous 25 %).
		draw_rect(Rect2(plein.position, Vector2(plein.size.x, 1.0)), Color(1.0, 1.0, 1.0, 0.35))   # Petit reflet clair en haut.
