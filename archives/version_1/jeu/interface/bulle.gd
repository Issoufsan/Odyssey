# bulle.gd : une bulle de parole au-dessus de la tête d'un personnage.
# Sert quand les villageois discutent entre eux, ou saluent le héros en passant.
# Chaque personnage en possède une (créée automatiquement par personnage.gd).

class_name Bulle  # Nom du script, pour pouvoir écrire "Bulle.new()" ailleurs.
extends Node2D    # Node2D = un élément placé dans le monde : la bulle suit le personnage.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")  # La police d'écriture pixel.
const LARGEUR_MAX := 150.0   # Largeur maximale de la bulle, en pixels (au-delà, le texte passe à la ligne).
const HAUTEUR_TETE := -40.0  # Position du bas de la bulle, au-dessus de la tête (vers le haut = négatif).

var cadre: PanelContainer   # Le fond blanc de la bulle (il s'adapte à la taille du texte).
var texte: Label            # Le texte de la bulle.
var temps_restant := 0.0    # Temps (secondes) avant que la bulle disparaisse.


# Appelée une fois au démarrage : on fabrique la bulle (cachée au début).
func _ready() -> void:
	z_index = 100                         # Dessinée par-dessus tout le reste du monde (arbres compris).
	visible = false                       # Cachée tant que le personnage ne parle pas.
	cadre = PanelContainer.new()          # Le fond.
	var style := StyleBoxFlat.new()       # Son apparence :
	style.bg_color = Color(1, 1, 1, 0.93) # fond blanc légèrement transparent,
	style.border_color = Color(0.2, 0.15, 0.1)  # bordure brun foncé,
	style.set_border_width_all(1)         # d'un pixel d'épaisseur,
	style.set_corner_radius_all(3)        # coins arrondis,
	style.content_margin_left = 4         # et un peu d'espace autour du texte.
	style.content_margin_right = 4
	style.content_margin_top = 1
	style.content_margin_bottom = 2
	cadre.add_theme_stylebox_override("panel", style)
	add_child(cadre)                      # On ajoute le fond à la bulle.

	texte = Label.new()                                        # Le texte.
	texte.add_theme_font_override("font", POLICE)              # Police pixel.
	Parametres.regler_police(texte, 10)  # Taille du texte (agrandie selon les paramètres).        # Petite taille (c'est une bulle).
	texte.add_theme_color_override("font_color", Color(0.12, 0.09, 0.06))  # Écriture brun très foncé.
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART       # Retour à la ligne automatique.
	cadre.add_child(texte)                                     # Le texte va dans le fond.


# Affiche un message pendant "duree" secondes.
func montrer(message: String, duree: float) -> void:
	texte.text = message                                       # On écrit le message.
	var largeur := POLICE.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x  # Largeur du texte sur une seule ligne.
	if largeur <= LARGEUR_MAX:                                 # Le texte tient sur une ligne :
		texte.autowrap_mode = TextServer.AUTOWRAP_OFF          # pas de retour à la ligne,
		texte.custom_minimum_size.x = 0                        # la bulle prend juste la largeur du texte.
	else:                                                      # Texte trop long :
		texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # retour à la ligne automatique,
		texte.custom_minimum_size.x = LARGEUR_MAX              # sur la largeur maximale.
	temps_restant = duree                                      # On lance le compte à rebours.
	visible = true                                             # On montre la bulle.


# Cache la bulle tout de suite.
func cacher() -> void:
	temps_restant = 0.0
	visible = false


# Appelée à chaque image : on centre la bulle au-dessus de la tête et on la cache quand le temps est écoulé.
func _process(delta: float) -> void:
	if not visible:                                                    # Bulle cachée :
		return                                                         # rien à faire.
	cadre.size = cadre.get_combined_minimum_size()                     # Le fond prend la taille juste nécessaire au texte.
	cadre.position = Vector2(roundf(-cadre.size.x / 2.0), HAUTEUR_TETE - cadre.size.y)  # Centrée, juste au-dessus de la tête.
	temps_restant -= delta                                             # Le temps passe...
	if temps_restant <= 0.0:                                           # ... et quand il est écoulé,
		visible = false                                                # la bulle disparaît.
