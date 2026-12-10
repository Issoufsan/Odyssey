# marqueur_quete.gd : le MARQUEUR DE QUÊTE qui flotte au-dessus d'un villageois, comme dans les RPG classiques
# (Dragon Quest, World of Warcraft...) :
#   - « ! » doré  ("mission")   : il a une mission pour toi ;
#   - « ? » doré  ("rendre")    : tu dois revenir lui parler (lui rendre compte) ;
#   - « ! » gris  ("plus_tard") : il aura une mission... mais pas encore (fais d'abord autre chose).
# Le signe est dans une BULLE BLANCHE avec sa pointe (style A choisi le 10/12, la même bulle que les émotes : bulle_emote.gd).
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
# (La bulle blanche autour le fait ressortir sur n'importe quel fond.)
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
# Les couleurs : [couleur, ombre, reflet].
const OR := [Color(1.0, 0.8, 0.18), Color(0.8, 0.5, 0.06), Color(1.0, 0.97, 0.7)]     # Doré.
const GRIS := [Color(0.7, 0.7, 0.74), Color(0.48, 0.48, 0.54), Color(0.9, 0.9, 0.93)]  # Gris.
const LARGEUR_BULLE := 13                  # L'intérieur de la bulle : aussi large que celle des émotes...
const HAUTEUR_BULLE := 16                  # ... un peu plus haute (le signe fait 12 pixels de haut, + 2 de marge en haut et en bas).
const Z_MARQUEUR := 160                    # Ordre de dessin : au-dessus des toits, des arbres (0) et de la météo (pluie : 150), sous l'étiquette « E » (200).
const AU_DESSUS_TETE := -34.0              # Où est la POINTE de la bulle, par rapport aux pieds du villageois (au-dessus de sa tête).
const AU_DESSUS_PORTE := -24.0             # Où est la pointe de la bulle, par rapport à la case de la porte (villageois dans sa maison).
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


# Le dessin : la bulle blanche (sa pointe à la position (0, 0)), puis le signe centré dedans.
func _draw() -> void:
	BulleEmote.peindre(self, pixels())                     # (le bloc commun des bulles, bulle_emote.gd)


# Ce que le marqueur dessine : la liste des rectangles [Rect2, couleur] (vide sans marqueur). Les tests la lisent.
func pixels() -> Array:
	if etat == "":
		return []
	var dessin: Array = DESSINS[_signe()]                  # Le dessin du signe.
	var couleurs: Array = GRIS if etat == "plus_tard" else OR   # Gris (pas encore) ou doré.
	var l: int = dessin[0].length()                        # Largeur...
	var h: int = dessin.size()                             # ... et hauteur du signe.
	var coin := BulleEmote.coin_interieur(LARGEUR_BULLE, HAUTEUR_BULLE)   # Le haut-gauche de l'intérieur de la bulle.
	var depart := coin + Vector2i((LARGEUR_BULLE - l + 1) / 2, (HAUTEUR_BULLE - h) / 2)   # Le coin haut-gauche du signe (centré).
	return BulleEmote.rectangles_bulle(LARGEUR_BULLE, HAUTEUR_BULLE) + BulleEmote.rectangles_icone(dessin, couleurs, depart)
