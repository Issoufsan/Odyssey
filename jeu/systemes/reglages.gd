# reglages.gd : les réglages du joueur (zoom de l'image, plein écran...), gardés d'une partie à l'autre.
# C'est un "autoload" : Godot le crée au lancement, et tout le jeu peut l'appeler avec "Reglages.".

extends Node  # Un simple nœud, sans image.

signal zoom_change  # Envoyé quand le zoom change (la caméra et l'interface s'adaptent).

const FICHIER := "user://reglages.cfg"  # Où on enregistre les réglages (dossier du joueur, géré par Godot).

# Les 3 zooms possibles : la taille de l'image du jeu AVANT agrandissement à l'écran.
# Plus l'image est petite, plus les pixels sont gros (on voit moins de cases autour du héros).
const ZOOMS := {
	"proche": Vector2i(480, 270),   # ~15 x 8 cases : très gros pixels.
	"normal": Vector2i(640, 360),   # ~20 x 11 cases : comme les vieux Pokémon.
	"large": Vector2i(960, 540),    # ~30 x 17 cases : on voit loin, persos plus petits.
}

var zoom := "normal"          # Le zoom choisi.
var echelle_forcee := 0.0     # Utilisé SEULEMENT par les tests (qui tournent sans fenêtre) : simule un écran.
var plein_ecran := false      # Vrai = le jeu prend tout l'écran.


# Appelée au lancement : on relit les réglages enregistrés, puis on les applique.
func _ready() -> void:
	var fichier := ConfigFile.new()                          # Un fichier de réglages (format simple "clé = valeur").
	if fichier.load(FICHIER) == OK:                          # S'il existe déjà :
		zoom = fichier.get_value("ecran", "zoom", zoom)      #   on relit le zoom,
		plein_ecran = fichier.get_value("ecran", "plein_ecran", plein_ecran)  # et le plein écran.
	appliquer()


# Applique les réglages à la fenêtre du jeu.
func appliquer() -> void:
	get_window().content_scale_size = ZOOMS.get(zoom, ZOOMS["normal"])   # Taille de l'image du jeu.
	get_window().mode = Window.MODE_FULLSCREEN if plein_ecran else Window.MODE_WINDOWED
	zoom_change.emit()                                       # On prévient ceux que ça intéresse.


# Combien de pixels de l'écran pour un pixel du jeu (ex : 4 sur un écran 2560 px en zoom normal).
func echelle() -> float:
	if echelle_forcee > 0.0:
		return echelle_forcee
	var base := get_window().content_scale_size
	return maxf(1.0, floorf(minf(float(get_window().size.x) / base.x, float(get_window().size.y) / base.y)))


# Change le zoom ("proche", "normal" ou "large"), l'applique et l'enregistre.
func changer_zoom(nouveau: String) -> void:
	zoom = nouveau
	appliquer()
	enregistrer()


# Écrit les réglages dans le fichier.
func enregistrer() -> void:
	var fichier := ConfigFile.new()
	fichier.set_value("ecran", "zoom", zoom)
	fichier.set_value("ecran", "plein_ecran", plein_ecran)
	fichier.save(FICHIER)
