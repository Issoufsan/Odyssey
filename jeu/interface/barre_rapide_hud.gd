# barre_rapide_hud.gd : la BARRE RAPIDE dessinée en bas au centre de l'écran (4 cases, le numéro de la touche
# en haut à gauche, le nombre qu'il reste dans le sac en bas à droite ; pâle quand il n'en reste plus).
# Cachée pendant les combats, les scènes et les dialogues, comme le petit affichage (hud.gd). Les données : barre_rapide.gd.
class_name BarreRapideHud  # Utilisable partout sous le nom « BarreRapideHud ».
extends HBoxContainer      # Les 4 cases côte à côte.

const ECHELLE := 0.8                 # Un peu plus petites que dans le sac (elles restent à l'écran tout le temps).
const MARGE_BAS := 4.0               # L'espace sous la barre (pixels du jeu).

var cases: Array = []                # Les 4 cases dessinées (les mêmes que celles du sac).
var numeros: Array = []              # Le numéro de touche de chaque case.
var _deja := []                      # Ce qui est affiché (on ne redessine que si ça change).


func _ready() -> void:
	name = "BarreRapide"
	mouse_filter = Control.MOUSE_FILTER_IGNORE                # Elle ne gêne pas la souris.
	add_theme_constant_override("separation", 2)              # Petit écart entre les cases.
	scale = Vector2(ECHELLE, ECHELLE)
	for i in BarreRapide.TAILLE:                              # Les 4 cases...
		var c := FenetreInventaire.CaseDessinee.new()
		add_child(c)
		cases.append(c)
		var n := Label.new()                                  # ... et leur numéro de touche, en haut à gauche.
		n.text = str(i + 1)
		n.position = Vector2(2, -3)
		n.add_theme_font_size_override("font_size", 9)
		n.add_theme_color_override("font_color", Color(0.98, 0.82, 0.4))
		n.add_theme_color_override("font_outline_color", Color.BLACK)
		n.add_theme_constant_override("outline_size", 3)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(n)
		numeros.append(n)


# À chaque image : la place (en bas au centre), cachée en combat, scène ou dialogue, et le contenu s'il a changé.
func _process(_delta: float) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	var en_dialogue := monde != null and monde.dialogue != null and monde.dialogue.ouverte   # Vrai si une boîte de dialogue est ouverte.
	visible = not (monde != null and monde.en_scene) and not en_dialogue                   # Cachée pendant un combat, une scène ou un dialogue.
	var ecran := get_viewport_rect().size
	var taille := get_combined_minimum_size() * ECHELLE
	position = Vector2(roundf((ecran.x - taille.x) / 2.0), ecran.y - taille.y - MARGE_BAS)
	var etat := []                                            # Ce qu'il faudrait afficher : [id, nombre] par case.
	for i in BarreRapide.TAILLE:
		var id := BarreRapide.id_a(i)
		etat.append([id, Sac.compter(id) if id != "" else 0])
	if etat == _deja:                                         # Rien n'a changé : rien à redessiner.
		return
	_deja = etat
	for i in BarreRapide.TAILLE:
		var id: String = etat[i][0]
		cases[i].montrer(Inventaire.pile(id, maxi(1, etat[i][1])) if id != "" else null, false)
		cases[i].modulate.a = 0.45 if id != "" and etat[i][1] == 0 else 1.0   # Plus rien dans le sac : pâle.
