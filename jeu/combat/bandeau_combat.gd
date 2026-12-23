# bandeau_combat.gd : le BANDEAU en bas de l'écran de combat (maquette B choisie le 15/12), en 3 parties :
#   à gauche : les 4 TYPES d'action en losange, une couleur chacun (Z Sorts, D Arme, S Défense, Q Spéciale) ;
#   au milieu : les attaques du type, en 4 lignes (Z monte, S descend) ; à droite : les détails et les touches.
# Tab (choix A du 16/12, #42) : à gauche les objets avec leur image, au milieu celui qui le reçoit (PV, gain, PM).
# Quand personne ne choisit, le bandeau montre le message du combat (« Le loup attaque ! »).
# Il ne fait que DESSINER : c'est combat.gd qui décide ce que font les cases.

class_name BandeauCombat  # Utilisable partout sous le nom « BandeauCombat ».
extends Control           # Un élément d'interface.

const HAUT := 256.0                                  # Le haut du bandeau, en pixels du jeu (rien d'important dessous).
const TAILLE := Vector2(640, 104)                    # Toute la largeur, jusqu'en bas de l'écran.
const SEPARATIONS: Array[float] = [223.0, 464.0]     # Les deux traits entre les 3 parties.
const OR := StyleMenu.OR                          # L'or clair (case choisie, titres).
const OR_SOMBRE := StyleMenu.BORD_OR                   # L'or du bord.
const NUIT := StyleMenu.CASE                        # Le fond des cases.
const PALE := StyleMenu.TEXTE                        # Le texte normal.
const BLEU_PM := Color("9cc4ff")                     # Le coût en PM.
const TEINTES: Array[Color] = [Color("e0703a"), Color("c9d3e6"), Color("6fb2ee"), Color("e6cf5a")]   # Une couleur par type : Sorts, Arme, Défense, Spéciale.
const TAILLE_LOSANGE := Vector2(84, 27)              # Une case du losange.
const PLACES_LOSANGE: Array[Vector2] = [Vector2(70, 8), Vector2(133, 38), Vector2(70, 68), Vector2(6, 38)]   # Haut, droite, bas, gauche.
const TAILLE_LIGNE := Vector2(221, 21)               # Une case d'attaque.
const COIN_LISTE := Vector2(233, 8)                  # La 1re case d'attaque.
const PAS_LISTE := 23.0                              # D'une case à la suivante.

var message: Label                                   # Le message du combat, au centre.
var aide: Label                                      # La petite aide sous le message (pendant la visée).
var cases: Control                                   # Toutes les cases (losange et attaques).
var detail: Control                                  # La partie de droite.
var detail_titre: Label                              # Le nom de ce qui est choisi.
var detail_texte: Label                              # Ses détails.
var touches: Label                                   # Les touches, tout en bas à droite.


# Une taille de texte du bandeau : elle suit le réglage, sans jamais déborder des cases.
static func police(base: int, maxi_permis: int) -> int:
	return mini(Reglages.police(base), maxi_permis)


# Construit le bandeau (une seule fois, au début du combat).
func _init() -> void:
	position = Vector2(0, HAUT)
	size = TAILLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE        # (Seules les cases prennent la souris.)
	message = _texte(self, Rect2(0, 22, TAILLE.x, 26), police(12, 18), Color.WHITE)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide = _texte(self, Rect2(0, 58, TAILLE.x, 18), police(8, 13), PALE)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cases = Control.new()
	cases.size = TAILLE
	cases.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cases)
	detail = Control.new()
	detail.position = Vector2(SEPARATIONS[1] + 11, 5)
	detail.size = Vector2(TAILLE.x - SEPARATIONS[1] - 17, TAILLE.y - 8)
	detail.clip_contents = true                       # (Un texte trop long ne sort jamais du bandeau.)
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(detail)
	detail_titre = _texte(detail, Rect2(0, 0, detail.size.x, 18), police(10, 14), OR)
	detail_titre.clip_text = true                     # (Un titre long ne déborde jamais.)
	detail_texte = _texte(detail, Rect2(0, 18, detail.size.x, 50), police(8, 11), Color.WHITE)
	detail_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_texte.clip_text = true                     # (Ne chevauche jamais les touches en bas.)
	detail_texte.add_theme_constant_override("line_spacing", -2)
	touches = _texte(detail, Rect2(0, 71, detail.size.x, 26), police(7, 9), PALE)
	touches.add_theme_constant_override("line_spacing", -2)
	vider()


# Adapte la largeur du bandeau à celle de l'écran (640, 768...).
func adapter_largeur(largeur: float) -> void:
	size.x = largeur                                  # Le fond couvre toute la largeur de l'écran.
	message.size.x = largeur
	aide.size.x = largeur
	cases.size.x = largeur
	detail.size.x = maxf(100.0, largeur - SEPARATIONS[1] - 17.0)
	detail_titre.size.x = detail.size.x
	detail_texte.size.x = detail.size.x
	touches.size.x = detail.size.x
	queue_redraw()


# Un texte du bandeau, à sa place.
func _texte(parent: Control, zone: Rect2, taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_size_override("font_size", taille)
	e.add_theme_color_override("font_color", couleur)
	e.position = zone.position
	e.size = zone.size
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(e)
	return e


# Écrit le message du combat (et une petite aide dessous), au milieu du bandeau.
func dire(texte: String, petite_aide := "") -> void:
	message.text = texte
	aide.text = petite_aide
	message.position.y = 22.0 if petite_aide != "" else 38.0   # (Seul : bien au milieu.)


# Enlève toutes les cases : le message du combat reprend la place.
func vider() -> void:
	vider_cases()
	detail.visible = false
	message.visible = true
	aide.visible = true
	queue_redraw()                                    # (Les traits de séparation s'en vont.)


# Enlève les cases d'un groupe ("type" = le losange, "attaque" = la liste, "objet", "receveur", "" = tout).
func vider_cases(groupe := "") -> void:
	for b in cases.get_children():
		if groupe == "" or b.get_meta("groupe") == groupe:
			cases.remove_child(b)
			b.queue_free()


# Remplit la partie de droite.
func montrer_detail(titre: String, texte: String) -> void:
	detail_titre.text = titre
	detail_texte.text = texte
	detail.visible = true
	message.visible = false                           # Pendant un choix, le message laisse la place aux cases.
	aide.visible = false
	queue_redraw()


# Une case du LOSANGE (i : 0 haut, 1 droite, 2 bas, 3 gauche) : touche, icône et nom, bord de la couleur du type.
func case_type(i: int, touche: String, nom: String, icone: String) -> Button:
	var b := _case("type", nom, Rect2(PLACES_LOSANGE[i], TAILLE_LOSANGE), touche, TEINTES[i], police(8, 10))
	b.icon = load(icone)
	b.add_theme_constant_override("icon_max_width", 12)
	b.add_theme_constant_override("h_separation", 2)
	return b


# Une case d'ATTAQUE (i : 0 en haut à 3 en bas) : nom, puissance et coût (pas de touche : on parcourt la liste).
func case_attaque(i: int, nom: String, puissance: String, cout: String, couleur: Color) -> Button:
	var b := _case("attaque", nom, Rect2(COIN_LISTE + Vector2(0, PAS_LISTE * i), TAILLE_LIGNE), "", OR, police(9, 13))
	b.set_meta("marge_droite", 115)                   # (Le nom s'arrête avant la colonne de puissance.)
	styliser(b, false)
	b.add_theme_color_override("font_color", couleur.lerp(PALE, 0.4))   # (Un peu de la couleur de son élément.)
	_colonne(b, puissance, Rect2(108, 0, 62, TAILLE_LIGNE.y), PALE)     # La puissance...
	_colonne(b, cout, Rect2(170, 0, 45, TAILLE_LIGNE.y), BLEU_PM)       # ... et le coût, alignés à droite.
	return b


# Une case d'OBJET, dans la partie de gauche : son image, son nom, combien il en reste.
func case_objet(i: int, nom: String, icone: Texture2D, reste: int) -> Button:
	var b := _case("objet", nom, Rect2(Vector2(8, COIN_LISTE.y + PAS_LISTE * i), Vector2(206, TAILLE_LIGNE.y)), "", OR, police(9, 13))
	b.set_meta("marge_droite", 54)                    # (Le nom s'arrête avant « ×N ».)
	styliser(b, false)
	b.icon = icone
	b.add_theme_constant_override("icon_max_width", 16)
	_colonne(b, "×%d" % reste, Rect2(150, 0, 50, TAILLE_LIGNE.y), PALE)
	return b


# Au MILIEU : celui qui reçoit l'objet (son nom, une petite aide), sa vie avec ce qu'il gagne en vert, et ses PM.
func montrer_receveur(nom: String, petite_aide: String, c: Combattant = null, gain := 0) -> void:
	var zone := Control.new()
	zone.position = Vector2(COIN_LISTE.x, COIN_LISTE.y)
	zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone.set_meta("groupe", "receveur")                # (Pour l'enlever comme les cases.)
	cases.add_child(zone)
	var titre := _texte(zone, Rect2(0, 0, 128, 18), police(9, 13), OR)
	titre.text = nom
	titre.clip_text = petite_aide != ""                # (Un nom très long ne passe pas sous l'aide.)
	var a := _texte(zone, Rect2(130, 0, 90, 18), police(8, 12), PALE)
	a.text = petite_aide
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if c == null:
		return
	_jauge(zone, 24, "PV", c.pv, c.pv_max, gain, Color("e23b35"))
	_jauge(zone, 46, "PM", c.pm, c.pm_max, 0, Color("4682dc"))


# Une ligne du milieu : le nom, une barre fine (le gain en vert), les chiffres APRÈS l'objet, puis le gain.
func _jauge(zone: Control, y: float, nom: String, valeur: int, maximum: int, gain: int, couleur: Color) -> void:
	_texte(zone, Rect2(0, y, 24, 16), police(8, 12), PALE).text = nom
	var barre := Control.new()                         # La barre, dessinée à la main.
	barre.position = Vector2(25, y + 5)
	barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone.add_child(barre)
	var part := 90.0 / maxi(1, maximum)                # La largeur d'un point.
	barre.draw.connect(func():
		barre.draw_rect(Rect2(0, 0, 92, 8), Color.BLACK)
		barre.draw_rect(Rect2(1, 1, 90, 6), Color("2a2230"))
		barre.draw_rect(Rect2(1, 1, part * valeur, 6), couleur)
		barre.draw_rect(Rect2(1 + part * valeur, 1, part * gain, 6), Color("6fd07a")))
	_texte(zone, Rect2(124, y, 62, 16), police(8, 12), Color.WHITE).text = "%d / %d" % [valeur + gain, maximum]
	if gain > 0:
		_texte(zone, Rect2(188, y, 38, 16), police(8, 12), Color("7fe08a")).text = "+%d" % gain


# Un texte aligné à droite, dans une case d'attaque.
func _colonne(b: Button, texte: String, zone: Rect2, couleur: Color) -> void:
	var e := _texte(b, zone, police(8, 12), couleur)
	e.text = texte
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


# Ce que les deux sortes de cases ont en commun.
func _case(groupe: String, nom: String, zone: Rect2, touche: String, teinte: Color, taille: int) -> Button:
	var b := Button.new()
	b.text = nom
	b.position = zone.position
	b.focus_mode = Control.FOCUS_NONE                 # (combat.gd gère lui-même la case choisie.)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true                                # (Le texte ne fait jamais déborder la case.)
	b.custom_minimum_size = zone.size
	b.add_theme_font_size_override("font_size", taille)
	b.add_theme_color_override("font_color", PALE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(PALE, 0.4))
	b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.4))
	b.set_meta("groupe", groupe)
	b.set_meta("teinte", teinte)
	var lettre := _texte(b, Rect2(6, 0, 12, zone.size.y), taille, teinte)   # La touche, dans la couleur de la case.
	lettre.text = touche
	lettre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.set_meta("lettre", lettre)
	styliser(b, false)
	cases.add_child(b)
	b.size = zone.size
	return b


# L'aspect d'une case : choisie (fond doré, lueur), normale, ou grisée.
func styliser(b: Button, choisie: bool) -> void:
	var teinte: Color = b.get_meta("teinte")
	var losange: bool = b.get_meta("groupe") == "type"
	var s := StyleBoxFlat.new()
	s.bg_color = StyleMenu.CASE_VIVE if choisie else NUIT
	s.set_corner_radius_all(5 if losange else 3)
	s.content_margin_left = 17 if losange else 9      # (La place de la touche, dans le losange.)
	s.content_margin_right = float(b.get_meta("marge_droite", 4))
	s.content_margin_top = 0
	s.content_margin_bottom = 0
	if losange:                                       # Le losange : un bord de la couleur du type.
		s.set_border_width_all(2 if choisie else 1)
		s.border_color = Color(teinte, 0.35) if b.disabled else teinte
		if choisie:                                   # Choisi : une lueur de la même couleur.
			s.shadow_color = Color(teinte, 0.5)
			s.shadow_size = 4
	elif choisie:                                     # Une attaque : un trait doré à gauche.
		s.border_width_left = 2
		s.border_color = OR
	for etat in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(etat, s)
	var lettre: Label = b.get_meta("lettre")          # La touche d'une case grisée est plus pâle.
	lettre.modulate.a = 0.45 if b.disabled else 1.0


# Le fond dégradé, le bord doré et les séparations (avec leur petit losange).
func _draw() -> void:
	var haut := StyleMenu.CASE
	var bas := StyleMenu.NOIR
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, TAILLE.y)], [haut, haut, bas, bas])
	draw_rect(Rect2(0, 0, size.x, 2), OR_SOMBRE)                       # Le bord doré...
	draw_rect(Rect2(0, 2, size.x, 1), Color("3a2a12"))                 # ... et son ombre.
	if not detail.visible:                            # Pas de choix en cours : pas de séparations.
		return
	var efface := Color(OR_SOMBRE, 0.0)
	for x in SEPARATIONS:
		draw_polygon([Vector2(x, 3), Vector2(x + 1, 3), Vector2(x + 1, 98), Vector2(x, 98)], [OR_SOMBRE, OR_SOMBRE, efface, efface])   # Un trait qui s'efface.
		_petit_losange(Vector2(x + 0.5, 1), 6.0, Color("3a2a12"))      # Le petit losange : son contour...
		_petit_losange(Vector2(x + 0.5, 1), 4.5, OR)                   # ... et son or.


# Un losange plein, centré sur un point.
func _petit_losange(centre: Vector2, rayon: float, couleur: Color) -> void:
	draw_colored_polygon([centre + Vector2(0, -rayon), centre + Vector2(rayon, 0), centre + Vector2(0, rayon), centre + Vector2(-rayon, 0)], couleur)
