# rangee_coeurs.gd : une RANGÉE DE CŒURS, comme dans Minecraft (pleins, demi, vides),
# suivie des demi-cœurs GRIS de l'armure (s'il y en a).
# Sert à deux endroits : la fiche du héros en combat (BarreVie) et le petit affichage de la carte (Hud).
# Règle : 1 cœur = 20 PV (voir jeu/systemes/etat_heros.gd).
# Les cœurs sont dessinés pixel par pixel (9 × 8 pixels), il n'y a pas d'image à charger.
# "taille_pixel" agrandit le dessin (ex : 2 = chaque pixel du cœur fait 2 × 2 pixels du jeu).

class_name RangeeCoeurs  # Utilisable partout sous le nom « RangeeCoeurs ».
extends Control          # Un élément d'interface.

# Le dessin d'un cœur : « # » = contour sombre, « o » = intérieur, « + » = reflet clair, « . » = vide.
const MOTIF := [
	".##...##.",
	"#oo#.#oo#",
	"#o+o#ooo#",
	"#ooooooo#",
	".#ooooo#.",
	"..#ooo#..",
	"...#o#...",
	"....#....",
]
const LARGEUR_COEUR := 9           # Largeur d'un cœur, en pixels.
const HAUTEUR_COEUR := 8           # Sa hauteur.
const PAS := 10                    # D'un cœur au suivant (1 pixel d'écart).
const ECART_ARMURE := 4            # L'espace entre les cœurs rouges et les cœurs gris d'armure.
const CONTOUR := Color(0.12, 0.04, 0.04)        # Le contour sombre.
const ROUGE := Color(0.86, 0.12, 0.14)          # Un cœur plein.
const REFLET := Color(1.0, 0.75, 0.75)          # Le petit reflet d'un cœur plein.
const VIDE := Color(0.3, 0.16, 0.16)            # L'intérieur d'un cœur vide (perdu).
const GRIS := Color(0.72, 0.74, 0.78)           # Un demi-cœur d'armure.
const GRIS_REFLET := Color(0.95, 0.96, 1.0)     # Son reflet.
const GRIS_VIDE := Color(0.22, 0.23, 0.26)      # La moitié vide d'un cœur d'armure.

var pv := 60                       # Les PV à montrer.
var pv_max := 60                   # Les PV maximum (le nombre de cœurs = pv_max ÷ 20).
var armure := 0                    # Les points d'armure (1 point = 1 demi-cœur gris).
var taille_pixel := 1.0            # La taille d'un pixel du cœur (1 = taille d'origine, 9 × 8).


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE                # La rangée ne gêne pas la souris.


# Change les valeurs montrées (et redessine seulement si quelque chose a changé).
func definir(nouveaux_pv: int, nouveaux_pv_max: int, nouvelle_armure := 0) -> void:
	if nouveaux_pv == pv and nouveaux_pv_max == pv_max and nouvelle_armure == armure:
		return
	pv = nouveaux_pv
	pv_max = nouveaux_pv_max
	armure = nouvelle_armure
	_redimensionner()


# Change la taille d'un pixel du cœur (agrandit toute la rangée).
func changer_taille_pixel(nouvelle: float) -> void:
	if is_equal_approx(nouvelle, taille_pixel):
		return
	taille_pixel = nouvelle
	_redimensionner()


# La taille de la rangée suit le nombre de cœurs et la taille des pixels ; puis on redessine.
func _redimensionner() -> void:
	custom_minimum_size = Vector2(largeur(), hauteur())
	size = custom_minimum_size
	queue_redraw()


# La hauteur d'un cœur, en pixels du jeu.
func hauteur() -> float:
	return HAUTEUR_COEUR * taille_pixel


# Le nombre de cœurs (rouges) dessinés.
func nombre_coeurs() -> int:
	return ceili(pv_max / float(EtatHeros.PV_PAR_COEUR))


# Le nombre de cœurs gris d'armure (2 points = 1 cœur gris entier).
func nombre_coeurs_armure() -> int:
	return ceili(clampi(armure, 0, EtatHeros.ARMURE_MAX) / 2.0)


# La largeur totale de la rangée, en pixels du jeu.
func largeur() -> float:
	var l := nombre_coeurs() * PAS - 1
	if nombre_coeurs_armure() > 0:
		l += ECART_ARMURE + nombre_coeurs_armure() * PAS
	return l * taille_pixel


# L'état de chaque cœur, de gauche à droite : 2 = plein, 1 = demi, 0 = vide (pour l'affichage et les tests).
func etats() -> Array:
	var pleins := EtatHeros.demi_coeurs(pv)                  # Le nombre de demi-cœurs pleins.
	var liste := []
	for i in nombre_coeurs():
		liste.append(clampi(pleins - i * 2, 0, 2))
	return liste


# Dessine les cœurs (et l'armure).
func _draw() -> void:
	var x := 0.0
	for etat in etats():                                     # Les cœurs rouges.
		_coeur(Vector2(x, 0), etat, ROUGE, REFLET, VIDE)
		x += PAS
	var points := clampi(armure, 0, EtatHeros.ARMURE_MAX)
	if points > 0:                                           # Les cœurs gris d'armure.
		x += ECART_ARMURE - 1
		for i in nombre_coeurs_armure():
			_coeur(Vector2(x, 0), clampi(points - i * 2, 0, 2), GRIS, GRIS_REFLET, GRIS_VIDE)
			x += PAS


# Dessine un cœur à une place. "etat" : 2 = plein, 1 = moitié gauche pleine, 0 = vide.
func _coeur(ou: Vector2, etat: int, plein: Color, reflet: Color, vide: Color) -> void:
	for y in HAUTEUR_COEUR:
		var ligne: String = MOTIF[y]
		for x in LARGEUR_COEUR:
			var lettre := ligne[x]
			if lettre == ".":
				continue                                     # Hors du cœur : rien.
			var couleur := CONTOUR
			if lettre != "#":                                # L'intérieur : plein, à moitié ou vide.
				var rempli := etat == 2 or (etat == 1 and x <= 4)   # Demi-cœur : les 5 colonnes de gauche.
				if not rempli:
					couleur = vide
				elif lettre == "+":
					couleur = reflet
				else:
					couleur = plein
			draw_rect(Rect2((ou + Vector2(x, y)) * taille_pixel, Vector2.ONE * taille_pixel), couleur)   # Un carré agrandi.
