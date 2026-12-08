# fenetre_stats.gd : la FENÊTRE DU SYSTÈME (touche C ; elle s'ouvre aussi toute seule après « Niveau supérieur ! »).
# Style sombre à l'encre dorée, comme le sac (fond sombre, bord doré, texte clair).
#
#   ┌──────────── ᛟ  Niveau supérieur !  ᛟ ────────────┐   <- (ou « Fenêtre du Système » avec la touche C)
#   │ Niveau 3        XP 12 / 90  [████░░░░░░]         │
#   │ Points à répartir : 3                            │
#   │ ┌──────────────────────────────────────────────┐ │
#   │ │ Force       7  (+1)   [−] [+]  Dégâts ...    │ │   <- les 4 stats, la choisie au cadre doré
#   │ │ Agilité     5         [−] [+]  Agir plus...  │ │
#   │ │ Endurance   6         [−] [+]  Défense ...   │ │
#   │ │ Esprit      5         [−] [+]  Dégâts ...    │ │
#   │ └──────────────────────────────────────────────┘ │
#   │ Vie 60 PV · PM 10 · Attaque 7 · Défense 6 ...    │   <- ce que donnent les stats (avec les points en attente)
#   │        [ Valider ]   [ Fermer ]                  │
#   │ ↑ ↓ : choisir · → : + · ← : − · E : valider ...  │
#   └──────────────────────────────────────────────────┘
# Les points ajoutés restent « en attente » (on peut les retirer) jusqu'à « Valider ». Fermer sans valider : rien ne change.
# Le jeu est EN PAUSE pendant que la fenêtre est ouverte. Souris : boutons [−] [+], Valider, Fermer.

class_name FenetreStats  # Utilisable partout sous le nom « FenetreStats ».
extends CanvasLayer      # Une couche d'interface, au-dessus du jeu.

signal ferme             # Envoyé quand la fenêtre se ferme.

const FOND := Color(0.07, 0.06, 0.1, 0.95)        # Le fond sombre (comme le sac).
const FOND_LIGNE := Color(0.12, 0.1, 0.15, 0.95)  # Le fond d'une ligne de stat.
const OR := Color(0.95, 0.8, 0.45)                # L'or des titres, noms de stats et onglet choisi (comme le sac).
const BORD_DISCRET := Color(0.36, 0.3, 0.24)      # Le bord discret (lignes non choisies, boutons, barre d'XP).
const TEXTE := Color(0.92, 0.9, 0.85)             # Le texte clair principal.
const TEXTE_PALE := Color(0.75, 0.72, 0.66)       # Le texte clair atténué (effets, aides).
const VERT_GAIN := Color(0.62, 0.92, 0.55)        # Les points en attente (« (+1) ») : vert lisible sur fond sombre.

var niveau_superieur := false      # Vrai : ouverte après une montée de niveau (titre « Niveau supérieur ! »).
var en_attente := {"force": 0, "agilite": 0, "endurance": 0, "esprit": 0}   # Les points ajoutés, pas encore validés.
var choix := 0                     # La stat choisie (0 à 3).
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?

var cadre: PanelContainer          # La fenêtre sombre.
var titre: Label                   # Le titre.
var ligne_niveau: Label            # « Niveau 3 ».
var texte_xp: Label                # « XP 12 / 90 ».
var barre_xp: ProgressBar          # La barre d'XP (dorée).
var texte_points: Label            # « Points à répartir : 3 ».
var lignes: Array = []             # Les 4 lignes de stats (PanelContainer).
var valeurs: Array = []            # Les 4 valeurs (Label).
var effets_texte: Label            # Ce que donnent les stats (vie, PM, attaque...).
var bouton_valider: Button         # « Valider ».
var bouton_fermer: Button          # « Fermer ».
var pied: Label                    # L'aide en bas.


# Ouvre la fenêtre (une seule à la fois). "monte" : après une montée de niveau.
static func ouvrir(parent: Node, monte := false) -> FenetreStats:
	for deja in parent.get_tree().get_nodes_in_group("fenetre_stats"):   # Déjà ouverte :
		return deja                                              #   on garde celle-là.
	var f := FenetreStats.new()                                  # Une nouvelle fenêtre...
	f.niveau_superieur = monte
	parent.add_child(f)                                          # ... affichée.
	if monte or not GrandMenu.changement:                        # (pas de bruit de livre en changeant d'onglet)
		Sons.jouer_effet("niveau_superieur" if monte else "livre_ouvrir")   # La fanfare du niveau (ou le bruit d'un livre).
	return f


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	add_to_group("fenetre_stats")
	layer = 110                                                  # Au-dessus de tout (comme le sac et le journal).
	process_mode = Node.PROCESS_MODE_ALWAYS                      # Elle marche pendant la pause.
	_pause_avant = get_tree().paused                             # Le jeu se met en pause derrière.
	get_tree().paused = true
	GrandMenu.ajouter_bande.call_deferred(self, GrandMenu.HEROS)   # L'onglet « Héros » du grand menu (Tab) : la bande en haut.
	var fond := ColorRect.new()                                  # Un voile sombre derrière.
	fond.color = Color(0, 0, 0, 0.45)                            # Même opacité que le sac.
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # La fenêtre : fond sombre, bord doré (comme le sac).
	cadre.add_theme_stylebox_override("panel", _style(FOND, OR.darkened(0.15), 2, 10))
	add_child(cadre)
	var colonne := VBoxContainer.new()                           # Tout, de haut en bas.
	colonne.add_theme_constant_override("separation", 4)
	cadre.add_child(colonne)
	titre = _label(OR, 13)                                       # Le titre doré, entre deux runes.
	titre.text = "ᛟ  Niveau supérieur !  ᛟ" if niveau_superieur else "ᛟ  Fenêtre du Système  ᛟ"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(titre)
	var trait_dore := ColorRect.new()                                 # Un trait doré sous le titre.
	trait_dore.color = OR.darkened(0.25)                         # Doré adouci, assorti au cadre.
	trait_dore.custom_minimum_size.y = 1
	colonne.add_child(trait_dore)
	var haut := HBoxContainer.new()                              # Le niveau, l'XP et sa barre.
	haut.add_theme_constant_override("separation", 10)
	colonne.add_child(haut)
	ligne_niveau = _label(OR, 11)                                # Niveau en doré.
	haut.add_child(ligne_niveau)
	texte_xp = _label(TEXTE, 9)                                  # XP en texte clair.
	texte_xp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texte_xp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	haut.add_child(texte_xp)
	barre_xp = ProgressBar.new()                                 # La barre d'XP : fond sombre, remplissage doré.
	barre_xp.show_percentage = false
	barre_xp.custom_minimum_size = Vector2(110, 7)
	barre_xp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barre_xp.add_theme_stylebox_override("background", _style(Color(0.16, 0.13, 0.11), BORD_DISCRET, 1, 0))   # Fond sombre de la jauge.
	barre_xp.add_theme_stylebox_override("fill", _style(OR, OR.darkened(0.2), 1, 0))   # Remplissage doré.
	barre_xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haut.add_child(barre_xp)
	texte_points = _label(TEXTE, 10)                             # « Points à répartir : 3 ».
	colonne.add_child(texte_points)
	for i in Progression.STATS.size():                           # Les 4 lignes de stats.
		colonne.add_child(_ligne_stat(i))
	effets_texte = _label(TEXTE, 8)                              # Ce que donnent les stats.
	effets_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effets_texte.custom_minimum_size.x = 520
	colonne.add_child(effets_texte)
	var boutons := HBoxContainer.new()                           # Valider et Fermer, au centre.
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 16)
	colonne.add_child(boutons)
	bouton_valider = _bouton("Valider", valider)
	boutons.add_child(bouton_valider)
	bouton_fermer = _bouton("Fermer", fermer)
	boutons.add_child(bouton_fermer)
	pied = _label(TEXTE_PALE, 8)                                 # L'aide en texte atténué.
	pied.text = "↑ ↓ : choisir  ·  → : +1  ·  ← : −1  ·  E : valider  ·  C ou Échap : fermer"
	pied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(pied)
	remplir()


# Une ligne de stat : nom, valeur (+ en attente), boutons − et +, effet.
func _ligne_stat(i: int) -> PanelContainer:
	var stat: String = Progression.STATS[i]
	var p := PanelContainer.new()                                # Le cadre de la ligne (doré quand elle est choisie).
	p.name = "Ligne_" + stat                                     # (Pour les tests.)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.mouse_entered.connect(func(): choix = i; remplir())        # Survol : la ligne devient le choix.
	var rang := HBoxContainer.new()
	rang.add_theme_constant_override("separation", 6)
	p.add_child(rang)
	var nom := _label(OR, 10)                                    # Le nom de la stat en doré.
	nom.text = Progression.NOMS[stat]
	nom.custom_minimum_size.x = 66
	rang.add_child(nom)
	var v := _label(TEXTE, 10)                                   # Sa valeur en clair.
	v.custom_minimum_size.x = 50
	rang.add_child(v)
	valeurs.append(v)
	rang.add_child(_bouton("−", func(): choix = i; retirer_point()))   # Retirer un point en attente.
	rang.add_child(_bouton("+", func(): choix = i; ajouter_point()))   # Ajouter un point.
	var e := _label(TEXTE_PALE, 8)                               # Son effet, en texte clair atténué.
	e.text = Progression.EFFETS[stat]
	e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	e.custom_minimum_size.x = 330                                # (large : chaque effet tient sur une ou deux lignes, la fenêtre tient dans l'écran)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rang.add_child(e)
	lignes.append(p)
	return p


# Un style de cadre (fond, bord, coins, marges).
func _style(fond_couleur: Color, bord: Color, epaisseur: int, marge: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond_couleur                                    # Le fond,
	s.border_color = bord                                        # le bord,
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(4)                                   # les coins un peu arrondis (comme le sac),
	s.set_content_margin_all(marge)                              # les marges.
	return s


# Un texte de cette couleur et de cette taille (suit le réglage « taille du texte »).
func _label(couleur: Color, taille: int) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_font_size_override("font_size", Reglages.police(taille))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Un petit bouton sombre (bord doré au survol).
func _bouton(texte: String, quoi: Callable) -> Button:
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE                            # (Le clavier est géré par la fenêtre elle-même.)
	b.add_theme_font_size_override("font_size", Reglages.police(9))
	for etat in ["font_color", "font_hover_color", "font_pressed_color"]:   # Texte clair dans les états actifs.
		b.add_theme_color_override(etat, TEXTE)
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.42, 0.38))   # Texte gris quand le bouton est inactif.
	b.add_theme_stylebox_override("normal", _style(Color(0.16, 0.13, 0.11), BORD_DISCRET, 1, 3))   # Bouton sombre au repos.
	b.add_theme_stylebox_override("hover", _style(Color(0.22, 0.18, 0.16), OR, 2, 3))              # Survol : fond éclairci, bord doré.
	b.add_theme_stylebox_override("pressed", _style(Color(0.1, 0.08, 0.12), OR.darkened(0.15), 2, 3))   # Appui : fond creusé, bord doré.
	b.add_theme_stylebox_override("disabled", _style(Color(0.1, 0.09, 0.12, 0.7), Color(0.24, 0.2, 0.18), 1, 3))   # Inactif : plus discret.
	b.pressed.connect(quoi)
	return b


# ------------------------------------------------------------------ REMPLIR ET AGIR

# Les points pas encore placés (les points du héros moins ceux en attente).
func points_restants() -> int:
	var total := 0
	for s in en_attente:
		total += int(en_attente[s])
	return Progression.points - total


# La valeur d'une stat avec ses points en attente.
func valeur_prevue(stat: String) -> int:
	return Progression.valeur(stat) + int(en_attente[stat])


# Met à jour tous les textes (niveau, XP, points, stats, effets, boutons).
func remplir() -> void:
	ligne_niveau.text = "Niveau %d" % Progression.niveau
	var marche := Progression.xp_pour_niveau(Progression.niveau)  # L'XP du niveau suivant.
	texte_xp.text = "XP %d / %d" % [Progression.xp, marche]
	barre_xp.max_value = marche
	barre_xp.value = Progression.xp
	texte_points.text = "Points à répartir : %d" % points_restants()
	for i in Progression.STATS.size():                           # Chaque stat...
		var stat: String = Progression.STATS[i]
		var plus := int(en_attente[stat])
		valeurs[i].text = "%d%s" % [valeur_prevue(stat), "  (+%d)" % plus if plus > 0 else ""]
		valeurs[i].add_theme_color_override("font_color", VERT_GAIN if plus > 0 else TEXTE)   # Vert lisible si des points sont en attente.
		var choisie := i == choix                                # ... la choisie a un cadre doré.
		lignes[i].add_theme_stylebox_override("panel", _style(FOND_LIGNE, OR if choisie else BORD_DISCRET, 2 if choisie else 1, 3))   # Fond sombre, bord doré si choisie.
	effets_texte.text = texte_effets()
	var attente := points_restants() < Progression.points        # Des points en attente ?
	bouton_valider.disabled = not attente
	texte_points.add_theme_color_override("font_color", VERT_GAIN if points_restants() > 0 else TEXTE)   # Vert lisible s'il reste des points.


# Ce que donnent les stats (avec les points en attente) : vie, PM, attaque, défense, vitesse, critique.
func texte_effets() -> String:
	var f := valeur_prevue("force")
	var a := valeur_prevue("agilite")
	var e := valeur_prevue("endurance")
	var s := valeur_prevue("esprit")
	var pv := EtatHeros.coeurs_max * EtatHeros.PV_PAR_COEUR + Progression.bonus_pv_pour(e)   # Les cœurs + l'Endurance.
	return "Vie %d PV · PM %d · Coups +%d · Sorts +%d · Défense %d / éléments %d · Vitesse %d · Critique +%d %%" % [
		pv, Progression.pm_max_pour(s), f, s, e, s, a, Progression.bonus_critique_pour(a)]


# Ajoute un point (en attente) à la stat choisie, s'il en reste.
func ajouter_point() -> void:
	if points_restants() <= 0:
		Sons.jouer_effet("menu_retour")                          # Plus de points : petit bruit « non ».
		return
	en_attente[Progression.STATS[choix]] += 1
	Sons.jouer_effet("menu_deplacer")
	remplir()


# Retire un point en attente de la stat choisie (jamais en dessous de sa vraie valeur).
func retirer_point() -> void:
	var stat: String = Progression.STATS[choix]
	if en_attente[stat] <= 0:
		return
	en_attente[stat] -= 1
	Sons.jouer_effet("menu_deplacer")
	remplir()


# Valide les points en attente : ils deviennent vrais (Progression.repartir).
func valider() -> void:
	if points_restants() == Progression.points:                  # Rien en attente.
		return
	if Progression.repartir(en_attente.duplicate()):
		for s in en_attente:
			en_attente[s] = 0
		Sons.jouer_effet("menu_valider")
	remplir()


# Ferme la fenêtre (les points en attente non validés sont oubliés) : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():
		return
	get_tree().paused = _pause_avant                             # Le jeu reprend.
	if not GrandMenu.changement:                                 # (pas de bruit en changeant d'onglet)
		Sons.jouer_effet("livre_fermer")
	ferme.emit()
	get_parent().remove_child(self)                              # Elle quitte l'écran tout de suite...
	queue_free()                                                 # ... et sera détruite.


func _process(_delta: float) -> void:
	var ecran := get_viewport().get_visible_rect().size          # L'écran du jeu.
	cadre.reset_size()                                           # (La taille suit le contenu.)
	cadre.position = ((ecran - cadre.size) / 2.0).floor()        # Au centre...
	GrandMenu.placer(self, cadre)                                # ... sous la bande d'onglets, réduite seulement si elle ne tient pas.


# Les touches : ↑ ↓ choisir, → +1, ← −1, E valider, C / Échap fermer.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("haut"):
		choix = (choix + 3) % 4
		remplir()
	elif event.is_action_pressed("bas"):
		choix = (choix + 1) % 4
		remplir()
	elif event.is_action_pressed("droite"):
		ajouter_point()
	elif event.is_action_pressed("gauche"):
		retirer_point()
	elif event.is_action_pressed("interagir"):
		valider()
	elif event.is_action_pressed("grand_menu"):                  # Tab : l'onglet suivant (Journal).
		get_viewport().set_input_as_handled()
		GrandMenu.suivant(self, GrandMenu.HEROS)
		return
	elif event.is_action_pressed("stats") or event.is_action_pressed("menu") or event.is_action_pressed("annuler"):
		get_viewport().set_input_as_handled()                    # D'ABORD dire « touche utilisée » (sinon Échap ouvrait AUSSI la pause)...
		fermer()                                                 # ... PUIS fermer (après, la fenêtre n'est plus à l'écran).
		return
	else:
		return
	get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if get_tree() and get_tree().paused and not _pause_avant:   # (Sécurité : jamais de jeu bloqué en pause.)
		get_tree().paused = false
