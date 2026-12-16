# hud.gd : le PETIT AFFICHAGE de la carte, en haut à gauche, discret :
#   [██████░░] 45 / 60  (la barre de vie du héros, décision du 08/12 : elle remplace les cœurs)
#   🪙 12 (ses pièces)
# Il se cache pendant les combats et les scènes animées (le monde est alors « en scène »).
# Il fait aussi remonter doucement la vie du héros hors combat (EtatHeros.regenerer).

class_name Hud   # Utilisable partout sous le nom « Hud ».
extends Control  # Un élément d'interface.

const ICONE_PIECE := "res://assets/graphismes/lpc/objets/icones/rpg/I_GoldCoin.png"   # La pièce d'or.
const MARGE := Vector2(6, 5)       # La distance au coin haut gauche de l'écran.
const DUREE_RESTE := 3.0           # Secondes où un élément reste visible après un changement.
const DUREE_FONDU := 0.25          # Secondes pour apparaître ou disparaître en fondu.
# Tailles : règle commune de l'interface (Reglages.taille_interface) → cœurs et pièce ont la hauteur du texte
# de l'étiquette « [E] Parler », et grandissent avec le réglage « taille du texte » (demande du 2026-12-05).

var colonne: VBoxContainer         # La vie, puis la ligne des pièces, l'une sous l'autre.
var vie: BarreHeros                # La barre de vie.
var barre_endurance: Control       # La barre d'endurance sous la vie (seulement si le réglage dit « barre »).
var ligne_pieces: HBoxContainer    # La pièce et son nombre, côte à côte.
var icone_piece: TextureRect       # La petite pièce.
var texte_pieces: Label            # Le nombre de pièces.
var modes_test: Label              # Les modes du terminal allumés (« course infinie »...) : sinon on croit à un bug (#18).
var _temps_vie := 0.0              # Secondes restantes avant que la vie pleine ne s'efface.
var _temps_pieces := 0.0           # Secondes restantes avant que les pièces ne s'effacent.
var _dernieres_pieces := -1        # Dernier nombre de pièces vu (pour détecter un changement).


func _ready() -> void:
	name = "Hud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE                # Il ne gêne pas la souris.
	position = MARGE
	colonne = VBoxContainer.new()                             # Une colonne : cœurs en haut, pièces dessous.
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(colonne)
	vie = BarreHeros.new()                                    # La barre de vie, tout en haut.
	colonne.add_child(vie)
	barre_endurance = JaugeEndurance.Barre.new()              # L'endurance, juste sous les cœurs (si le joueur l'a choisie).
	colonne.add_child(barre_endurance)
	ligne_pieces = HBoxContainer.new()                        # La ligne des pièces.
	ligne_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonne.add_child(ligne_pieces)
	icone_piece = TextureRect.new()                           # La pièce...
	icone_piece.texture = load(ICONE_PIECE)
	icone_piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE  # ... réduite à la taille voulue (voir appliquer_taille).
	icone_piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone_piece.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # Centrée en hauteur sur le nombre.
	icone_piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_pieces.add_child(icone_piece)
	texte_pieces = Label.new()                                # Le nombre, à droite de la pièce.
	texte_pieces.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte_pieces.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	texte_pieces.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	texte_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_pieces.add_child(texte_pieces)
	modes_test = Label.new()                                  # Les modes de test, sous les pièces (caché s'il n'y en a pas).
	modes_test.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	modes_test.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	modes_test.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonne.add_child(modes_test)
	appliquer_taille()                                        # Les tailles du réglage...
	Reglages.taille_texte_changee.connect(appliquer_taille)   # ... à chaque changement de taille du texte...
	Reglages.zoom_change.connect(appliquer_taille)            # ... et de zoom (les pixels d'écran changent).
	_dernieres_pieces = EtatHeros.pieces                      # Mémorise les pièces de départ (pas de fondu au lancement).
	_maj()
	vie.modulate.a = 1.0 if (Reglages.affichage.get("vie", "auto") == "toujours" or EtatHeros.pv < EtatHeros.pv_max()) else 0.0   # État initial de la vie.
	ligne_pieces.modulate.a = 1.0 if Reglages.affichage.get("pieces", "auto") == "toujours" else 0.0   # État initial des pièces.


# Règle la taille des cœurs, de la pièce et du nombre (règle commune de l'interface, voir Reglages).
func appliquer_taille() -> void:
	var hauteur := Reglages.taille_interface(Reglages.HAUTEUR_ICONES)   # 11 en « petit », ~14 en « normal »...
	vie.changer_taille(hauteur)                               # La barre de vie suit la taille du texte.
	icone_piece.custom_minimum_size = Vector2(hauteur, hauteur)
	texte_pieces.add_theme_font_size_override("font_size", Reglages.police(11))   # Comme le texte de l'interface.
	texte_pieces.add_theme_constant_override("outline_size", maxi(3, Reglages.police(3)))   # Le contour sombre suit.
	modes_test.add_theme_font_size_override("font_size", Reglages.police(8))   # (petit : c'est un rappel)
	modes_test.add_theme_constant_override("outline_size", maxi(3, Reglages.police(3)))
	ligne_pieces.add_theme_constant_override("separation", roundi(Reglages.taille_interface(3)))   # Écart pièce / nombre.
	colonne.add_theme_constant_override("separation", roundi(Reglages.taille_interface(1)))       # Écart cœurs / pièces.
	colonne.reset_size()                                      # La colonne reprend sa taille.
	size = colonne.get_combined_minimum_size()                # Le petit affichage fait la taille de son contenu.


# À chaque image : la vie remonte doucement (hors combat), puis l'affichage suit les valeurs du héros.
func _process(delta: float) -> void:
	size = colonne.get_combined_minimum_size()                # (la barre d'endurance peut apparaître ou partir : la taille suit)
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	var en_scene := monde != null and monde.en_scene          # Combat ou scène animée en cours ?
	visible = not en_scene and not _sous_le_dialogue(monde)   # Caché pendant le combat, les scènes, et sous une grande boîte de dialogue.
	if not en_scene:
		EtatHeros.regenerer(delta)                            # (Pas de vie qui remonte pendant un combat.)
	_maj()
	_maj_discret(delta)                                       # Fait apparaître ou disparaître vie et pièces en douceur.


# Vrai si la boîte de dialogue ouverte passe sur le petit affichage (très longue réplique en gros texte) :
# on le cache alors, pour que les pièces ne s'écrivent pas par-dessus le bord doré de la boîte.
func _sous_le_dialogue(monde: Monde) -> bool:
	if monde == null or monde.dialogue == null or not monde.dialogue.ouverte:
		return false
	return monde.dialogue.cadre.get_global_rect().intersects(Rect2(global_position, size))


# Recopie les valeurs du héros (vie, pièces).
func _maj() -> void:
	modes_test.text = TerminalDev.modes_allumes()
	modes_test.visible = modes_test.text != ""
	vie.definir(EtatHeros.pv, EtatHeros.pv_max())
	texte_pieces.text = str(EtatHeros.pieces)


# Gère l'apparition et le fondu discret de la vie et des pièces (modulate.a, sans changer les places).
func _maj_discret(delta: float) -> void:
	var alt := Input.is_key_pressed(KEY_ALT)                  # Tenir Alt montre tout l'écran de marche.
	if EtatHeros.pv < EtatHeros.pv_max():                     # Vie pas pleine :
		_temps_vie = DUREE_RESTE                              #   elle reste 3 s une fois redevenue pleine.
	else:                                                     # Vie pleine :
		_temps_vie = maxf(0.0, _temps_vie - delta)            #   on décompte les 3 s.
	if EtatHeros.pieces != _dernieres_pieces:                 # Nombre de pièces changé :
		if _dernieres_pieces != -1:                           #   (pas au tout premier passage)
			_temps_pieces = DUREE_RESTE                       #   les pièces s'affichent 3 s.
		_dernieres_pieces = EtatHeros.pieces
	_temps_pieces = maxf(0.0, _temps_pieces - delta)          # Décompte les 3 s des pièces.
	var montrer_vie: bool = str(Reglages.affichage.get("vie", "auto")) == "toujours" or alt or EtatHeros.pv < EtatHeros.pv_max() or _temps_vie > 0.0   # Faut-il montrer la vie ?
	var montrer_pieces: bool = str(Reglages.affichage.get("pieces", "auto")) == "toujours" or alt or _temps_pieces > 0.0   # Faut-il montrer les pièces ?
	var pas := delta / DUREE_FONDU                            # Vitesse du fondu de 0,25 s.
	vie.modulate.a = move_toward(vie.modulate.a, 1.0 if montrer_vie else 0.0, pas)            # Fondu de la vie.
	ligne_pieces.modulate.a = move_toward(ligne_pieces.modulate.a, 1.0 if montrer_pieces else 0.0, pas)   # Fondu des pièces.
