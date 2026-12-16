# barre_rapide_hud.gd : la BARRE RAPIDE dessinée en bas au centre de l'écran (4 cases, le numéro de la touche
# en haut à gauche, le nombre qu'il reste dans le sac en bas à droite ; pâle quand il n'en reste plus).
# Elle passe en haut au centre (sous le nom du lieu ou le bandeau d'objectif s'ils sont affichés) quand le héros
# descend tout en bas de l'écran, avec deux seuils pour éviter qu'elle ne clignote.
# Cachée pendant les combats, les scènes et les dialogues, comme le petit affichage (hud.gd). Les données : barre_rapide.gd.
class_name BarreRapideHud  # Utilisable partout sous le nom « BarreRapideHud ».
extends HBoxContainer      # Les 4 cases côte à côte.

const ECHELLE := 0.8                 # Un peu plus petites que dans le sac (elles restent à l'écran tout le temps).
const MARGE_BAS := 4.0               # L'espace sous la barre (pixels du jeu).
const MARGE_HAUT := 4.0              # L'espace au-dessus de la barre quand elle passe en haut (pixels du jeu).
const MARGE_PROCHE := 8.0            # Distance au-dessus de la barre à partir de laquelle elle monte.
const HYSTERESIS := 32.0             # Pixels supplémentaires à remonter avant que la barre ne redescende.
const DUREE_RESTE := 3.0             # Secondes où la barre reste visible après utilisation ou changement.
const DUREE_FONDU := 0.25            # Secondes pour apparaître ou disparaître en fondu.

var cases: Array = []                # Les 4 cases dessinées (les mêmes que celles du sac).
var numeros: Array = []              # Le numéro de touche de chaque case.
var _deja := []                      # Ce qui est affiché (on ne redessine que si ça change).
var _en_haut := false                # Vrai quand la barre est passée en haut de l'écran.
var _temps_reste := 0.0              # Secondes restantes avant le fondu de sortie en mode auto.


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
		n.add_theme_color_override("font_color", StyleMenu.OR_VIF)
		n.add_theme_color_override("font_outline_color", Color.BLACK)
		n.add_theme_constant_override("outline_size", 3)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(n)
		numeros.append(n)
	_deja = _etat_actuel()                                    # Mémorise le contenu initial (pas de fondu au lancement).
	_dessiner_cases(_deja)                                    # Dessine les cases dès le départ.
	modulate.a = 1.0 if Reglages.affichage.get("acces_rapide", "auto") == "toujours" else 0.0   # Opacité de départ.


# Touches 1 à 4 : montre la barre 3 s quand on utilise une case (sans bloquer l'action du héros).
func _input(event: InputEvent) -> void:
	if not visible or get_tree().paused:                      # Cachée ou jeu en pause : on ignore.
		return
	for a in BarreRapide.ACTIONS:                             # Vérifie les 4 touches de raccourci.
		if event.is_action_pressed(a):                        # Touche appuyée :
			_temps_reste = DUREE_RESTE                        #   la barre s'affiche 3 s.
			break


# À chaque image : la place (en bas au centre, ou en haut si le héros est en bas), cachée en combat, scène ou dialogue, et le contenu s'il a changé.
func _process(delta: float) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde en cours (ou nul dans les menus/tests).
	var en_dialogue := monde != null and monde.dialogue != null and monde.dialogue.ouverte   # Vrai si une boîte de dialogue est ouverte.
	visible = not (monde != null and monde.en_scene) and not en_dialogue                   # Cachée pendant un combat, une scène ou un dialogue.
	var ecran := get_viewport_rect().size                               # Taille de l'écran en pixels du jeu.
	var taille := get_combined_minimum_size() * ECHELLE                 # Taille réelle de la barre à l'écran.
	var y_bas := ecran.y - taille.y - MARGE_BAS                         # Ordonnée de la barre quand elle est en bas.
	if monde != null and monde.heros != null:                           # Pas de héros (menus, tests) : la barre reste en bas.
		var pieds_y := monde.heros.get_global_transform_with_canvas().origin.y   # Position verticale des pieds du héros à l'écran.
		var seuil_monter := y_bas - MARGE_PROCHE                        # Seuil : les pieds descendent sous le haut de la barre moins 8 px.
		var seuil_descendre := seuil_monter - HYSTERESIS                # Seuil : les pieds remontent 32 px plus haut pour redescendre.
		if not _en_haut and pieds_y >= seuil_monter:                    # Héros caché ou tout près de la barre : elle monte.
			_en_haut = true                                             # Mémorise que la barre est passée en haut.
		elif _en_haut and pieds_y <= seuil_descendre:                 # Héros assez remonté : la barre revient en bas.
			_en_haut = false                                            # Mémorise que la barre est revenue en bas.
	else:                                                               # Aucun héros à l'écran.
		_en_haut = false                                                # La barre reste en bas.
	var y_barre := _ordonnee_haut(monde) if _en_haut else y_bas         # Choisit l'ordonnée en haut ou en bas.
	position = Vector2(roundf((ecran.x - taille.x) / 2.0), y_barre)     # Place la barre centrée horizontalement.
	var etat := _etat_actuel()                                # Ce qu'il faudrait afficher : [id, nombre] par case.
	if etat != _deja:                                         # Contenu changé : on redessine et on montre 3 s.
		_deja = etat
		_dessiner_cases(etat)
		_temps_reste = DUREE_RESTE
	_temps_reste = maxf(0.0, _temps_reste - delta)            # Décompte les 3 s d'affichage.
	var montrer: bool = str(Reglages.affichage.get("acces_rapide", "auto")) == "toujours" or Input.is_key_pressed(KEY_ALT) or _temps_reste > 0.0   # Mode toujours, Alt ou délai actif.
	modulate.a = move_toward(modulate.a, 1.0 if montrer else 0.0, delta / DUREE_FONDU)   # Fondu de 0,25 s sans bouger la place.


# Renvoie l'état actuel des 4 cases : [[id, nombre], ...].
func _etat_actuel() -> Array:
	var etat := []                                            # Liste des 4 cases.
	for i in BarreRapide.TAILLE:
		var id := BarreRapide.id_a(i)
		etat.append([id, Sac.compter(id) if id != "" else 0])
	return etat


# Redessine les 4 cases d'après l'état donné.
func _dessiner_cases(etat: Array) -> void:
	for i in BarreRapide.TAILLE:
		var id: String = etat[i][0]
		cases[i].montrer(Inventaire.pile(id, maxi(1, etat[i][1])) if id != "" else null, false)
		cases[i].modulate.a = 0.45 if id != "" and etat[i][1] == 0 else 1.0   # Plus rien dans le sac : pâle.


# Ordonnée de la barre en haut de l'écran, juste sous le nom du lieu ou le bandeau d'objectif s'ils sont affichés.
func _ordonnee_haut(monde: Monde) -> float:
	var y := MARGE_HAUT                                                 # Position par défaut tout en haut.
	if monde == null:                                                   # Sécurité si le monde n'existe pas.
		return y                                                        # Retourne la marge haute.
	if monde.nom_du_lieu != null and monde.nom_du_lieu.modulate.a > 0.0:   # Le nom du lieu est visible en haut.
		var h_lieu := maxf(monde.nom_du_lieu.size.y, monde.nom_du_lieu.get_combined_minimum_size().y)   # Hauteur du libellé.
		y = maxf(y, monde.nom_du_lieu.position.y + h_lieu + MARGE_HAUT) # Place la barre juste dessous.
	if monde.bandeau_objectif != null and monde.bandeau_objectif.est_visible():   # Le bandeau d'objectif est visible en haut.
		var cadre := monde.bandeau_objectif.cadre                       # Le panneau dessiné du bandeau.
		if cadre != null:                                               # Vérifie que le panneau existe.
			var haut_bandeau := maxf(cadre.position.y, float(BandeauObjectif.HAUT))   # Haut du bandeau à l'écran.
			var h_bandeau := maxf(cadre.size.y, cadre.get_combined_minimum_size().y)  # Hauteur du bandeau.
			y = maxf(y, haut_bandeau + h_bandeau + MARGE_HAUT)          # Place la barre juste dessous.
	return y                                                            # Retourne l'ordonnée retenue.
