# marqueur_quete.gd : le MARQUEUR DE QUÊTE qui flotte au-dessus d'un villageois, comme dans les RPG classiques
# (Dragon Quest, World of Warcraft...) :
#   - « ! » doré  ("mission")   : il a une mission pour toi ;
#   - « ? » doré  ("rendre")    : tu dois revenir lui parler (lui rendre compte) ;
#   - « ! » gris  ("plus_tard") : il aura une mission... mais pas encore (fais d'abord autre chose).
# Il flotte doucement (il monte et descend), il est dessiné AU-DESSUS des toits (on le voit de loin),
# et il n'est pas assombri la nuit. Il se cache pendant un dialogue, une scène animée, quand le héros est juste
# devant le villageois (l'étiquette « [E] Parler » prend sa place) ou quand le villageois a une bulle d'émotion.
# Si le villageois est DANS une maison (réveillé), le marqueur flotte au-dessus de sa porte : on sait où le trouver.
#
# Utilisation : rien à faire ! Chaque villageois a le sien (voir pnj.gd). On écrit seulement : pnj.marqueur = "mission".
# Il est posé sur la CARTE (pas dans le villageois) : il reste visible quand le villageois entre dans une maison.

class_name MarqueurQuete  # Utilisable partout sous le nom « MarqueurQuete ».
extends Node2D            # Un dessin 2D.

# Le dessin des deux signes, rangée par rangée : "#" couleur, "d" ombre, "+" reflet, "." rien.
# (Le bord sombre tout autour est ajouté automatiquement : il fait ressortir le signe sur n'importe quel fond.)
const DESSINS := {
	"!": [                                       # Le grand point d'exclamation (4 x 12 pixels).
		"+##d",
		"###d",
		"###d",
		"###d",
		"###d",
		"###d",
		".#d.",
		".#d.",
		"....",
		"+##d",
		"###d",
		".dd.",
	],
	"?": [                                       # Le grand point d'interrogation (7 x 12 pixels).
		".+###d.",
		"+##dd##",
		"##d..##",
		"dd...##",
		"....##d",
		"...##d.",
		"..##d..",
		"..##...",
		".......",
		"..+#d..",
		"..##d..",
		"..dd...",
	],
}
# Les couleurs : [couleur, ombre, reflet, bord].
const OR := [Color(1.0, 0.8, 0.18), Color(0.8, 0.5, 0.06), Color(1.0, 0.97, 0.7), Color(0.22, 0.12, 0.04)]     # Doré.
const GRIS := [Color(0.7, 0.7, 0.74), Color(0.48, 0.48, 0.54), Color(0.9, 0.9, 0.93), Color(0.16, 0.16, 0.2)]  # Gris.
const Z_MARQUEUR := 150                    # Ordre de dessin : au-dessus des toits et des arbres (eux sont à 0).
const AU_DESSUS_TETE := -38.0              # Où est le BAS du signe, par rapport aux pieds du villageois (au-dessus de sa tête).
const AU_DESSUS_PORTE := -26.0             # Où est le bas du signe, par rapport à la case de la porte (villageois dans sa maison).
const FLOTTEMENT := 2.0                    # Pixels : il monte et descend de 2 pixels...
const PERIODE := 1.6                       # ... en 1,6 seconde (doucement).

var pnj: Node2D                            # Le villageois qui porte ce marqueur.
var etat := ""                             # Ce qu'il montre en ce moment ("" = rien, "mission", "rendre", "plus_tard").
var _temps := 0.0                          # Pour le flottement.


func _ready() -> void:
	z_index = Z_MARQUEUR                                   # Au-dessus des toits...
	z_as_relative = false                                  # (pour toute la carte)
	var brillant := CanvasItemMaterial.new()               # ... et pas assombri la nuit (on doit le voir de loin).
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = brillant
	visible = false                                        # Caché tant qu'on ne sait pas s'il doit se montrer.


func _process(delta: float) -> void:
	if pnj == null or not is_instance_valid(pnj):          # Le villageois n'existe plus : le marqueur part aussi.
		queue_free()
		return
	_temps += delta
	var nouvel_etat: String = pnj.marqueur                 # Ce qu'il doit montrer (lu dans emotes.gd, par le nom du villageois).
	if nouvel_etat != etat:                                # Ça a changé : on redessine.
		etat = nouvel_etat
		queue_redraw()
	visible = doit_se_montrer()                            # Visible ou caché ?
	if not visible:
		return
	var ou: Vector2 = pnj.position                         # Les pieds du villageois (ou la porte, s'il est dedans)...
	var hauteur := AU_DESSUS_PORTE if pnj.dedans != null else AU_DESSUS_TETE
	var flotte := roundf(sin(_temps * TAU / PERIODE) * FLOTTEMENT)   # Le flottement, arrondi au pixel (pixels nets).
	position = ou + Vector2(0, hauteur + flotte)           # ... et le signe au-dessus.


# Vrai si le marqueur doit se voir en ce moment.
func doit_se_montrer() -> bool:
	if etat == "" or not DESSINS.has(_signe()):            # Pas de marqueur.
		return false
	if Emotes.monde_occupe(self):                          # Dialogue, scène animée, voyage : caché.
		return false
	if pnj.dedans != null:                                 # Dans une maison :
		return not pnj.dort                                #   on le montre sur la porte, sauf s'il dort.
	if not pnj.visible or pnj.passe_la_porte():            # Caché (absent de la pièce), ou en train de passer une porte.
		return false
	if Emotes.a_une_bulle(pnj):                            # Il a une bulle d'émotion : elle prend la place.
		return false
	var heros := get_tree().get_first_node_in_group("heros")   # Le héros juste devant lui : l'étiquette « [E] Parler » prend la place.
	if heros != null and heros.get_parent() == pnj.get_parent() and heros.has_method("cible_devant") and heros.cible_devant() == pnj:
		return false
	return true


# Le signe à dessiner : « ? » pour "rendre", « ! » sinon.
func _signe() -> String:
	return "?" if etat == "rendre" else "!"


# Le dessin : le signe (le bas du signe est à la position (0, 0)), avec un bord sombre tout autour.
func _draw() -> void:
	if etat == "":
		return
	var dessin: Array = DESSINS[_signe()]                  # Le dessin du signe.
	var couleurs: Array = GRIS if etat == "plus_tard" else OR   # Gris (pas encore) ou doré.
	var l: int = dessin[0].length()                        # Largeur...
	var h: int = dessin.size()                             # ... et hauteur du signe.
	var depart := Vector2i(-l / 2, -h)                     # Le coin haut-gauche (centré, posé sur (0, 0)).
	# 1. Le bord : chaque pixel du signe, décalé d'un pixel dans les 8 directions, en couleur sombre.
	for y in h:                                            # Rangée par rangée...
		for x in l:                                        # ... pixel par pixel :
			if dessin[y][x] != ".":                        # un pixel du signe :
				draw_rect(Rect2(depart + Vector2i(x - 1, y - 1), Vector2(3, 3)), couleurs[3])   # un carré sombre de 3 x 3 autour.
	# 2. Le signe par-dessus, avec son ombre et son reflet.
	for y in h:
		for x in l:
			var c: String = dessin[y][x]                   # Le caractère de ce pixel.
			if c == ".":
				continue                                   # Rien ici.
			var couleur: Color = couleurs[0]               # « # » : la couleur,
			if c == "d":
				couleur = couleurs[1]                      # « d » : l'ombre,
			elif c == "+":
				couleur = couleurs[2]                      # « + » : le reflet.
			draw_rect(Rect2(depart + Vector2i(x, y), Vector2.ONE), couleur)   # Un pixel du signe.
