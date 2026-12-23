# createur_personnage.gd : l'écran du CRÉATEUR DE PERSONNAGE.
#   - à gauche : le héros en GRAND, IMMOBILE et de face ; on le tourne soi-même (flèches ◄ ►, Q / D,
#     ou gâchettes / boutons de tranche de la manette). Il peut aussi marcher sur place ;
#   - à droite : 4 onglets (Corps, Cheveux, Tenue, Accessoires) et, pour chaque catégorie, « ◄ choix ► » ;
#   - en bas : « Aléatoire », « Annuler » (revient au look d'avant, plusieurs fois de suite), « Marcher », « Commencer ».
# Commandes : flèches (ou manette) haut/bas pour choisir une ligne, gauche/droite pour changer,
# E / Entrée / bouton A pour valider, Ctrl+Z pour annuler. Tout se fait aussi à la souris.
# (Demande du 2026-12-05 : avant, l'aperçu tournait tout seul en boucle, et « Aléatoire » ne s'annulait pas.)
# Le héros est muet et son prénom n'est PAS choisi ici (Sept le demandera plus tard).
# À la fin, le signal "fini" donne le look choisi (une ApparenceHeros).

class_name CreateurPersonnage   # Utilisable partout sous le nom "CreateurPersonnage".
extends CanvasLayer             # Une couche d'affichage au-dessus du jeu.

signal fini(look: ApparenceHeros)   # « Commencer » : le look choisi.
signal annule                       # « Retour » (touche Retour arrière / bouton B) : on garde l'ancien look.

const OR := StyleMenu.BORD_OR            # Le doré des bordures (comme la boîte de dialogue).
const OR_CLAIR := StyleMenu.OR       # Le doré des titres.
const FOND := StyleMenu.FOND     # Le fond sombre des cadres.
const TEXTE := StyleMenu.TEXTE          # Le texte normal (crème).
const TEXTE_PALE := StyleMenu.TEXTE_PALE      # Le texte secondaire.
const ECHELLE_APERCU := 3                       # Le héros est dessiné 3 fois plus grand (64 px → 192 px).
const DIRECTIONS := [Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT]   # L'ordre où il tourne (0 = de face).
const BOUTONS_BAS := ["Aléatoire", "Annuler", "Marcher", "Commencer"]   # Les boutons du bas, de gauche à droite.
const BOUTON_ALEATOIRE := 0                     # Le numéro de chaque bouton du bas.
const BOUTON_ANNULER := 1
const BOUTON_MARCHER := 2
const BOUTON_COMMENCER := 3
const HISTORIQUE_MAX := 50                      # On se souvient des 50 derniers looks (pour « Annuler »).

var look: ApparenceHeros            # Le look en cours de création.
var onglet := 0                     # L'onglet affiché (0 = Corps).
var ligne := 1                      # La ligne choisie : 0 = onglets, 1..n = catégories, n+1 = boutons du bas.
var bouton_bas := BOUTON_COMMENCER  # Le bouton du bas choisi.
var marche := false                 # Vrai : le héros de l'aperçu marche sur place.
var direction := 0                  # La direction de l'aperçu (numéro dans DIRECTIONS) : 0 = de face.
var historique: Array[ApparenceHeros] = []   # Les looks d'avant (le dernier = celui juste avant), pour « Annuler ».
var gachettes := {}                 # Les gâchettes de la manette déjà enfoncées (pour ne tourner qu'une fois par appui).

var apercu: Apparence               # Le héros dessiné en grand.
var boutons_onglets: Array[Button] = []   # Les 4 onglets.
var lignes_categories: Array = []   # Pour chaque ligne affichée : {id, fond, valeur, pastille}.
var boites_lignes: VBoxContainer    # Le conteneur des lignes de catégories.
var boutons_du_bas: Array[Button] = []    # Les quatre boutons du bas : « Aléatoire », « Annuler », « Marcher », « Commencer ».
var aide: Label                     # La petite aide en bas de l'écran.
var contenu: Control                # Conteneur fixe 640 × 360 centré dans l'écran.


# Ouvre le créateur avec un look de départ (ou le look par défaut).
func preparer(look_de_depart: ApparenceHeros = null) -> void:
	look = look_de_depart.copie() if look_de_depart else ApparenceHeros.par_defaut()


func _ready() -> void:
	layer = 90                                          # Au-dessus du jeu et des dialogues, sous le fondu noir.
	process_mode = Node.PROCESS_MODE_ALWAYS             # Marche même quand le jeu est en pause derrière.
	add_to_group("createur_personnage")                 # Permet à Sons de jouer la musique calme du créateur.
	if look == null:
		look = ApparenceHeros.par_defaut()
	_construire_ecran()
	_afficher_onglet()
	_maj_apercu()
	if is_instance_valid(Sons) and Sons.is_inside_tree():   # Lance la musique calme dès l'ouverture (même pendant une cinématique où Sons.auto est coupé).
		Sons.jouer_musique(Sons.musique_de("createur", "jour"), 0.8)


# À la fermeture du créateur : on coupe ou on rend la musique en fondu.
func _exit_tree() -> void:
	if is_in_group("createur_personnage"):              # Retire du groupe pour que Sons ne voie plus le créateur.
		remove_from_group("createur_personnage")
	if not is_instance_valid(Sons) or not Sons.is_inside_tree():   # (Le jeu est en train de se fermer : rien à faire.)
		return
	if not Sons.auto:                                   # En cinématique (Sons.auto coupé) :
		Sons.jouer_musique("", 0.8)                     # ... la musique du créateur s'éteint en fondu.
	else:                                               # En jeu normal :
		Sons.actualiser()                               # ... on revient en fondu à la musique du lieu.


# ------------------------------------------------------------------ CONSTRUCTION DE L'ÉCRAN

# Un cadre sombre à bordure dorée (le style du jeu).
func _style_cadre(epaisseur := 2, fond := FOND, marge := 6) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = OR
	style.set_border_width_all(epaisseur)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(marge)               # L'espace entre le bord et le contenu.
	return style


# Un texte simple (suit Reglages.police, plafonné si max_taille > 0).
func _texte(texte_affiche: String, taille := 11, couleur := TEXTE, max_taille := 0) -> Label:
	var etiquette := Label.new()
	var t := Reglages.police(taille)
	if max_taille > 0:
		t = mini(t, max_taille)
	etiquette.text = texte_affiche
	etiquette.add_theme_font_size_override("font_size", t)
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (La souris passe au travers.)
	return etiquette


# Un bouton au style du jeu (la souris peut cliquer ; le clavier passe par nos propres commandes).
func _bouton(texte_affiche: String, taille := 11, marge := 6, max_taille := 0) -> Button:
	var bouton := Button.new()
	var t := Reglages.police(taille)
	if max_taille > 0:
		t = mini(t, max_taille)
	bouton.text = texte_affiche
	bouton.focus_mode = Control.FOCUS_NONE               # Pas de « focus » Godot : on gère le clavier nous-mêmes.
	bouton.add_theme_font_size_override("font_size", t)
	bouton.add_theme_color_override("font_color", TEXTE)
	bouton.add_theme_color_override("font_hover_color", OR_CLAIR)
	bouton.add_theme_color_override("font_pressed_color", OR_CLAIR)
	bouton.add_theme_stylebox_override("normal", _style_cadre(1, StyleMenu.CASE, marge))
	bouton.add_theme_stylebox_override("hover", _style_cadre(1, StyleMenu.CASE_VIVE, marge))
	bouton.add_theme_stylebox_override("pressed", _style_cadre(1, StyleMenu.CASE_VIVE, marge))
	return bouton


func _construire_ecran() -> void:
	var fond := ColorRect.new()                          # Le fond de tout l'écran : très sombre.
	fond.color = StyleMenu.NOIR
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	contenu = Control.new()                              # Tout le créateur tient dans 640 × 360, centré.
	contenu.size = Vector2(640, 360)
	contenu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(contenu)
	if get_viewport():
		get_viewport().size_changed.connect(_centrer)
	_centrer()
	var titre := _texte("Création du héros", 18, OR_CLAIR, 22)   # Le titre, en haut au centre.
	titre.position = Vector2(0, 8)
	titre.size = Vector2(640, 28)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_constant_override("outline_size", 4)
	titre.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	contenu.add_child(titre)
	_construire_apercu()
	_construire_choix()
	_construire_bas()


# Centre le cadre 640 × 360 dans la fenêtre actuelle.
func _centrer() -> void:
	if is_inside_tree() and get_viewport() and contenu:
		contenu.position = ((get_viewport().get_visible_rect().size - contenu.size) / 2.0).floor()


# Le cadre de gauche : le héros en grand, sur un petit socle, avec deux flèches pour le tourner.
func _construire_apercu() -> void:
	var cadre := Panel.new()
	cadre.add_theme_stylebox_override("panel", _style_cadre())
	cadre.position = Vector2(16, 40)
	cadre.size = Vector2(220, 262)
	contenu.add_child(cadre)
	var socle := Panel.new()                             # Un socle ovale sous ses pieds.
	var style_socle := StyleBoxFlat.new()
	style_socle.bg_color = StyleMenu.CASE
	style_socle.border_color = StyleMenu.BORD
	style_socle.set_border_width_all(1)
	style_socle.set_corner_radius_all(30)
	socle.add_theme_stylebox_override("panel", style_socle)
	socle.position = Vector2(50, 186)
	socle.size = Vector2(120, 26)
	socle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.add_child(socle)
	apercu = Apparence.new()                             # Le héros (le même dessin qu'en jeu).
	apercu.scale = Vector2(ECHELLE_APERCU, ECHELLE_APERCU)
	apercu.position = Vector2(110, 210 - Apparence.DECALAGE.y * ECHELLE_APERCU - 32 * ECHELLE_APERCU)   # Pieds sur le socle.
	apercu.images_par_seconde = 9.0                      # Des pas tranquilles.
	cadre.add_child(apercu)
	var gauche := _bouton("◄", 12, 6, 14)                # Tourner à gauche / à droite (souris).
	gauche.position = Vector2(8, 228)
	gauche.size = Vector2(36, 24)
	gauche.tooltip_text = "Tourner"
	gauche.pressed.connect(tourner.bind(-1))
	cadre.add_child(gauche)
	var droite := _bouton("►", 12, 6, 14)
	droite.position = Vector2(176, 228)
	droite.size = Vector2(36, 24)
	droite.tooltip_text = "Tourner"
	droite.pressed.connect(tourner.bind(1))
	cadre.add_child(droite)
	var legende := _texte("Aperçu", 10, TEXTE_PALE, 12)
	legende.position = Vector2(0, 234)
	legende.size = Vector2(220, 14)
	legende.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cadre.add_child(legende)


# Le cadre de droite : les onglets, puis les lignes « nom ◄ choix ► ».
func _construire_choix() -> void:
	var cadre := PanelContainer.new()
	cadre.add_theme_stylebox_override("panel", _style_cadre())
	cadre.position = Vector2(248, 40)
	cadre.custom_minimum_size = Vector2(376, 262)
	cadre.size = Vector2(376, 262)
	contenu.add_child(cadre)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 4)
	cadre.add_child(colonne)
	var rangee_onglets := HBoxContainer.new()            # Les onglets.
	rangee_onglets.add_theme_constant_override("separation", 4)
	colonne.add_child(rangee_onglets)
	for i in CatalogueApparence.ONGLETS.size():
		var b := _bouton(CatalogueApparence.ONGLETS[i], 11, 6, 13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): choisir_onglet(i); ligne = 0; _maj_selection())
		rangee_onglets.add_child(b)
		boutons_onglets.append(b)
	var filet := ColorRect.new()                         # Un filet doré sous les onglets.
	filet.color = Color(OR, 0.5)
	filet.custom_minimum_size = Vector2(0, 1)
	colonne.add_child(filet)
	boites_lignes = VBoxContainer.new()                  # Les lignes de l'onglet affiché.
	boites_lignes.add_theme_constant_override("separation", 2)
	colonne.add_child(boites_lignes)


# Le bas : l'aide et les quatre boutons.
func _construire_bas() -> void:
	var rangee := HBoxContainer.new()
	rangee.position = Vector2(16, 312)
	rangee.size = Vector2(608, 26)
	rangee.add_theme_constant_override("separation", 10)
	contenu.add_child(rangee)
	for i in BOUTONS_BAS.size():
		var b := _bouton(BOUTONS_BAS[i], 12, 6, 14)
		b.custom_minimum_size = Vector2(120, 26)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(activer_bouton_bas.bind(i))
		b.mouse_entered.connect(func(): ligne = _nombre_lignes() + 1; bouton_bas = i; _maj_selection())
		rangee.add_child(b)
		boutons_du_bas.append(b)
	aide = _texte("↑ ↓ choisir · ← → changer · Q D tourner · Ctrl+Z annuler · E / Entrée valider · Échap quitter · souris", 9, TEXTE_PALE, 10)   # Texte d'aide en bas de l'écran.
	aide.clip_text = true                               # Fixe la largeur avant de poser size (ne déborde jamais).
	aide.position = Vector2(0, 342)                     # Tout en bas, sur toute la largeur.
	aide.size = Vector2(640, 14)
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	contenu.add_child(aide)


# Affiche les lignes de l'onglet choisi.
func _afficher_onglet() -> void:
	for enfant in boites_lignes.get_children():          # On enlève les lignes de l'ancien onglet.
		enfant.free()
	lignes_categories.clear()
	for c in CatalogueApparence.categories_de(CatalogueApparence.ONGLETS[onglet]):
		var fond := PanelContainer.new()                 # Le fond de la ligne (doré quand elle est choisie).
		fond.custom_minimum_size = Vector2(0, 21)   # (8 lignes tiennent dans le cadre)
		boites_lignes.add_child(fond)
		var rangee := HBoxContainer.new()
		rangee.add_theme_constant_override("separation", 4)
		fond.add_child(rangee)
		var nom := _texte(c["nom"], 11, TEXTE, 13)
		nom.custom_minimum_size = Vector2(140, 0)
		nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rangee.add_child(nom)
		var moins := _bouton("◄", 10, 1, 12)             # (petite marge : lignes serrées)
		moins.custom_minimum_size = Vector2(24, 18)
		moins.pressed.connect(changer.bind(c["id"], -1))
		rangee.add_child(moins)
		var pastille := ColorRect.new()                  # Un carré de couleur (seulement pour les couleurs).
		pastille.custom_minimum_size = Vector2(10, 10)
		pastille.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rangee.add_child(pastille)
		var valeur := _texte("", 11, TEXTE, 13)
		valeur.custom_minimum_size = Vector2(150, 0)
		valeur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		valeur.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		valeur.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		valeur.clip_text = true
		rangee.add_child(valeur)
		var plus := _bouton("►", 10, 1, 12)
		plus.custom_minimum_size = Vector2(24, 18)
		plus.pressed.connect(changer.bind(c["id"], 1))
		rangee.add_child(plus)
		var numero := lignes_categories.size() + 1       # (Ligne 0 = les onglets.)
		fond.mouse_entered.connect(func(): ligne = numero; _maj_selection())   # La souris choisit la ligne.
		lignes_categories.append({"id": c["id"], "fond": fond, "valeur": valeur, "pastille": pastille, "nom": nom})
	_maj_textes()
	_maj_selection()


# ------------------------------------------------------------------ MISE À JOUR DE L'AFFICHAGE

# Les textes des choix (« Afro  18/38 ») et les carrés de couleur.
func _maj_textes() -> void:
	for l in lignes_categories:
		var id: String = l["id"]
		var options: Array = CatalogueApparence.categorie(id)["options"]
		var permises := options.filter(func(o): return CatalogueApparence.option_permise(o, look.corps()))
		var o := look.option(id)
		l["valeur"].text = "%s   %d/%d" % [o["nom"], permises.find(o) + 1, permises.size()]
		var pastille: ColorRect = l["pastille"]
		pastille.visible = o.has("couleurs")             # Une couleur : on montre un carré de cette couleur.
		if pastille.visible:
			var couleurs: Array = o["couleurs"]
			pastille.color = couleurs[couleurs.size() * 2 / 3]   # Un ton moyen-clair de la palette.


# Met en valeur la ligne choisie (fond doré) et le bouton choisi.
func _maj_selection() -> void:
	for i in boutons_onglets.size():                     # L'onglet affiché est doré ; souligné si on est sur la ligne des onglets.
		var actif := i == onglet
		var style := _style_cadre(2 if (actif and ligne == 0) else 1, StyleMenu.CASE_VIVE if actif else StyleMenu.CASE)
		boutons_onglets[i].add_theme_stylebox_override("normal", style)
		boutons_onglets[i].add_theme_color_override("font_color", OR_CLAIR if actif else TEXTE_PALE)
	for i in lignes_categories.size():
		var l: Dictionary = lignes_categories[i]
		var choisie := ligne == i + 1
		var style := StyleBoxFlat.new()
		style.bg_color = Color(OR, 0.22) if choisie else Color(0, 0, 0, 0)
		style.set_corner_radius_all(3)
		style.content_margin_left = 6
		style.content_margin_right = 4
		l["fond"].add_theme_stylebox_override("panel", style)
		l["nom"].add_theme_color_override("font_color", OR_CLAIR if choisie else TEXTE)
	var sur_le_bas := ligne == _nombre_lignes() + 1
	for i in boutons_du_bas.size():                      # Le bouton choisi en bas : bord épais et texte doré.
		var choisi := sur_le_bas and i == bouton_bas
		boutons_du_bas[i].add_theme_stylebox_override("normal", _style_cadre(2 if choisi else 1, StyleMenu.CASE_VIVE if choisi else StyleMenu.CASE))
		boutons_du_bas[i].add_theme_color_override("font_color", OR_CLAIR if choisi else TEXTE)
	boutons_du_bas[BOUTON_MARCHER].text = "S'arrêter" if marche else "Marcher"
	var rien_a_annuler := historique.is_empty()               # « Annuler » est pâle quand il n'y a rien à annuler.
	boutons_du_bas[BOUTON_ANNULER].modulate = Color(1, 1, 1, 0.4 if rien_a_annuler else 1.0)
	boutons_du_bas[BOUTON_ANNULER].tooltip_text = "Rien à annuler" if rien_a_annuler else "Revenir au look d'avant (Ctrl+Z)"


# Redessine le héros de l'aperçu avec le look actuel.
func _maj_apercu() -> void:
	apercu.charger_heros(look)
	_poser_direction()


# Tourne l'aperçu vers la direction actuelle (debout ou en marchant).
func _poser_direction() -> void:
	var d: Vector2i = DIRECTIONS[direction]
	if marche:
		apercu.marcher(d)
	else:
		apercu.arreter(d)


# Le nombre de lignes de catégories dans l'onglet affiché.
func _nombre_lignes() -> int:
	return lignes_categories.size()


# ------------------------------------------------------------------ ACTIONS

# Change le choix d'une catégorie (+1 suivant, -1 précédent) et redessine.
func changer(id: String, pas: int) -> void:
	_memoriser()                                         # On garde le look d'avant (pour « Annuler »).
	look.changer(id, pas)
	Sons.jouer_effet("menu_deplacer")                    # Petit son de menu lors d'un changement.
	_maj_textes()
	_maj_apercu()
	_maj_selection()


# Garde une copie du look actuel dans l'historique, avant de le changer.
func _memoriser() -> void:
	historique.append(look.copie())
	if historique.size() > HISTORIQUE_MAX:               # Trop de souvenirs : on oublie le plus ancien.
		historique.pop_front()


# « Annuler » (ou Ctrl+Z) : on revient au look d'avant. Plusieurs appuis = plusieurs pas en arrière.
func annuler_modif() -> void:
	if historique.is_empty():                            # Rien à annuler.
		return
	look = historique.pop_back()                         # Le dernier look gardé redevient le look actuel.
	Sons.jouer_effet("menu_retour")                      # Son de retour en annulant.
	_maj_textes()
	_maj_apercu()
	_maj_selection()


# Affiche un autre onglet.
func choisir_onglet(i: int) -> void:
	onglet = posmod(i, CatalogueApparence.ONGLETS.size())
	Sons.jouer_effet("menu_deplacer")                    # Son de changement d'onglet.
	_afficher_onglet()


# Tourne l'aperçu d'un quart de tour. Il reste ensuite tourné ainsi (il ne tourne JAMAIS tout seul).
func tourner(pas: int) -> void:
	direction = posmod(direction + pas, DIRECTIONS.size())
	Sons.jouer_effet("menu_deplacer")                    # Son discret quand on tourne l'aperçu.
	_poser_direction()


# Un look entièrement au hasard (l'ancien reste dans l'historique : « Annuler » le rend).
func aleatoire() -> void:
	_memoriser()
	look = ApparenceHeros.aleatoire()
	Sons.jouer_effet("menu_valider")                     # Son de validation pour le tirage aléatoire.
	_maj_textes()
	_maj_apercu()
	_maj_selection()


# Les boutons du bas.
func activer_bouton_bas(i: int) -> void:
	match i:
		BOUTON_ALEATOIRE:
			aleatoire()
		BOUTON_ANNULER:
			annuler_modif()
		BOUTON_MARCHER:
			marche = not marche                          # Marcher sur place / s'arrêter.
			Sons.jouer_effet("menu_valider")             # Son de bascule marche/arrêt.
			_poser_direction()
			_maj_selection()
		BOUTON_COMMENCER:
			commencer()


# « Commencer » : on donne le look choisi et on ferme l'écran.
func commencer() -> void:
	Sons.jouer_effet("menu_valider")                     # Son de validation en commençant l'aventure.
	look.construire()
	fini.emit(look)
	queue_free()


# ------------------------------------------------------------------ COMMANDES ET ANIMATION

# Les commandes qui TOURNENT l'aperçu : -1 (vers la gauche), +1 (vers la droite), ou 0 (pas une de ces commandes).
#   - touches Q et D (place des touches sur le clavier : Q en AZERTY = A en QWERTY) ;
#   - boutons de tranche (LB / RB) et gâchettes (LT / RT) de la manette.
func sens_rotation(event: InputEvent) -> int:
	if event is InputEventKey and event.pressed and not event.echo and not event.ctrl_pressed:
		if event.physical_keycode == KEY_A:              # Q (en AZERTY).
			return -1
		if event.physical_keycode == KEY_D:              # D.
			return 1
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			return -1
		if event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			return 1
	if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		var enfoncee: bool = event.axis_value > 0.5      # Une gâchette est « appuyée » à plus de la moitié.
		var deja: bool = gachettes.get(event.axis, false)
		gachettes[event.axis] = enfoncee
		if enfoncee and not deja:                        # On ne tourne qu'au moment où on l'enfonce.
			return -1 if event.axis == JOY_AXIS_TRIGGER_LEFT else 1
	return 0


# Ctrl+Z (annuler) ?
func est_ctrl_z(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and event.ctrl_pressed and event.keycode == KEY_Z


# Vrai si la touche valide (E, bouton A, ou Entrée).
func _est_validation(event: InputEvent) -> bool:
	if event.is_action_pressed("interagir") and not event is InputEventMouseButton:
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode in [KEY_ENTER, KEY_KP_ENTER] or event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]   # Accepte Entrée et Entrée pavé numérique.
	return false


func _unhandled_input(event: InputEvent) -> void:
	var n := _nombre_lignes()
	var sens := sens_rotation(event)
	if est_ctrl_z(event):                                # Ctrl+Z : on revient au look d'avant.
		annuler_modif()
	elif sens != 0:                                      # Q / D / gâchettes : on tourne l'aperçu.
		tourner(sens)
	elif (event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]) \
			or (event is InputEventKey and event.physical_keycode in [KEY_A, KEY_D]):
		get_viewport().set_input_as_handled()            # (Gâchette relâchée, Q / D relâchés : on ne fait rien d'autre.)
		return
	elif event.is_action_pressed("haut"):                  # Ligne du dessus (on boucle).
		ligne = posmod(ligne - 1, n + 2)
		Sons.jouer_effet("menu_deplacer")                # Son de déplacement.
	elif event.is_action_pressed("bas"):                 # Ligne du dessous.
		ligne = posmod(ligne + 1, n + 2)
		Sons.jouer_effet("menu_deplacer")                # Son de déplacement.
	elif event.is_action_pressed("gauche") or event.is_action_pressed("droite"):
		var pas := -1 if event.is_action_pressed("gauche") else 1
		if ligne == 0:                                   # Sur les onglets : onglet voisin.
			choisir_onglet(onglet + pas)
		elif ligne <= n:                                 # Sur une catégorie : choix voisin.
			changer(lignes_categories[ligne - 1]["id"], pas)
		else:                                            # En bas : bouton voisin.
			bouton_bas = posmod(bouton_bas + pas, BOUTONS_BAS.size())
			Sons.jouer_effet("menu_deplacer")            # Son de déplacement sur les boutons du bas.
	elif _est_validation(event):                         # E ou Entrée : valide l'élément choisi.
		if ligne == 0:
			choisir_onglet(onglet + 1)                   # E / Entrée sur les onglets : onglet suivant.
		elif ligne <= n:
			changer(lignes_categories[ligne - 1]["id"], 1)   # E / Entrée sur une catégorie : choix suivant.
		else:
			activer_bouton_bas(bouton_bas)
			if bouton_bas == BOUTON_COMMENCER:           # (L'écran est fermé.)
				get_viewport().set_input_as_handled()
				return
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu"):   # Retour arrière ou Échap : on ferme sans rien changer.
		Sons.jouer_effet("menu_retour")                  # Son de retour en quittant.
		annule.emit()
		queue_free()
		get_viewport().set_input_as_handled()
		return
	else:
		return                                           # Pas une de nos commandes : on laisse passer.
	_maj_selection()
	get_viewport().set_input_as_handled()                # Commande utilisée : le jeu derrière ne la reçoit pas.
