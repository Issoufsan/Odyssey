# journal_quetes.gd : le JOURNAL DE QUÊTES (touche J ; manette : bouton Select), un parchemin à l'encre dorée
# (le style du Système : parchemin, encre d'or et runes, jamais de bleu futuriste).
#
#   ┌──────────── ✦ Journal de quêtes ✦ ────────────┐
#   │  [En cours (2)]   Terminées (1)    1 / 3       │   <- les deux onglets, et combien sont terminées
#   │ ┌────────────────────────────────────────────┐ │
#   │ │ Le chapeau de Léna                         │ │   <- chaque quête : titre (encre dorée),
#   │ │ Donnée par : Maître Aldren                 │ │      qui l'a donnée,
#   │ │ Objectif : Retourne voir Léna...           │ │      l'objectif actuel,
#   │ │ Récompense : 10 pièces                     │ │      la récompense (seulement si elle a été annoncée)
#   │ └────────────────────────────────────────────┘ │
#   │  ← → : onglet · ↑ ↓ : choisir · J : fermer      │
#   └────────────────────────────────────────────────┘
# Le jeu est EN PAUSE pendant que le journal est ouvert. La souris : clic sur un onglet, molette pour défiler.
# Les quêtes viennent de jeu/systemes/quetes.gd.
# 3e onglet « LIENS » : les personnages rencontrés et le palier de votre lien (« Ami », « Proche »...),
# avec une petite phrase, SANS chiffre (voir jeu/systemes/amitie.gd).

class_name JournalQuetes  # Utilisable partout sous le nom « JournalQuetes ».
extends CanvasLayer       # Une couche d'interface, au-dessus du jeu.

signal ferme  # Envoyé quand le journal se ferme.

const PARCHEMIN := Color(0.93, 0.87, 0.72)        # Le fond : parchemin clair.
const PARCHEMIN_FONCE := Color(0.88, 0.8, 0.62)   # Le fond d'une quête (un peu plus foncé).
const ENCRE_OR := Color(0.6, 0.4, 0.04)           # L'encre dorée (titres) : un or sombre, lisible sur le parchemin.
const OR_CLAIR := Color(0.85, 0.65, 0.2)          # Le bord doré (cadre, quête choisie).
const ENCRE := Color(0.24, 0.15, 0.06)            # L'encre brune (le texte).
const ENCRE_PALE := Color(0.45, 0.35, 0.22)       # L'encre pâle (aide, onglet pas choisi).
const EN_COURS := "en_cours"                      # Les trois onglets.
const TERMINEES := "terminees"
const LIENS := "liens"                            # (les personnages rencontrés et vos liens)
const ONGLETS := [EN_COURS, TERMINEES, LIENS]     # Dans l'ordre (← → passent de l'un à l'autre).

var onglet := EN_COURS             # L'onglet montré.
var choix := 0                     # La quête choisie dans la liste (cadre doré).
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?

var cadre: PanelContainer          # Le parchemin.
var titre: Label                   # « ✦ Journal de quêtes ✦ ».
var onglet_cours: Label            # « En cours (2) ».
var onglet_fini: Label             # « Terminées (1) ».
var onglet_liens: Label            # « Liens (5) ».
var filtre_lieu := ""              # Onglet « Liens » : seulement les personnages rencontrés dans ce lieu ("" = tous). E le change.
var compteur: Label                # « 1 / 3 » (terminées / connues).
var defile: ScrollContainer        # La liste défile si elle est longue.
var liste: VBoxContainer           # Les quêtes.
var vide: Label                    # « Aucune quête en cours... ».
var pied: Label                    # L'aide en bas.
var fiches: Array = []             # Les cadres des quêtes affichées (dans l'ordre).


# Ouvre le journal (un seul à la fois, et pas par-dessus une autre fenêtre).
static func ouvrir(parent: Node) -> JournalQuetes:
	for deja in parent.get_tree().get_nodes_in_group("journal_quetes"):   # Déjà ouvert :
		return deja                                              #   on garde celui-là.
	var j := JournalQuetes.new()                                 # Un nouveau journal...
	parent.add_child(j)                                          # ... affiché.
	if not GrandMenu.changement:                                 # (pas de bruit de livre en changeant d'onglet)
		Boutique.jouer_son(j, "livre_ouvrir")                        # (le bruit d'un livre qu'on ouvre, si les sons existent)
	return j


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	add_to_group("journal_quetes")
	layer = 110                                                  # Au-dessus de tout (comme le sac).
	process_mode = Node.PROCESS_MODE_ALWAYS                      # Il marche pendant la pause.
	_pause_avant = get_tree().paused                             # Le jeu se met en pause derrière.
	get_tree().paused = true
	GrandMenu.ajouter_bande.call_deferred(self, GrandMenu.JOURNAL)   # L'onglet « Journal » du grand menu (Tab) : la bande en haut.
	var fond := ColorRect.new()                                  # Un voile sombre derrière.
	fond.color = Color(0, 0, 0, 0.5)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # Le parchemin, bord doré épais.
	cadre.add_theme_stylebox_override("panel", _style(PARCHEMIN, OR_CLAIR.darkened(0.25), 3, 12))
	add_child(cadre)
	var colonne := VBoxContainer.new()                           # Tout, de haut en bas.
	colonne.add_theme_constant_override("separation", 6)
	cadre.add_child(colonne)
	titre = _label(ENCRE_OR)                                     # Le titre, à l'encre dorée, entre deux runes.
	titre.text = "ᛟ  Journal de quêtes  ᛟ"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(titre)
	var ligne_doree := ColorRect.new()                                 # Un trait doré sous le titre.
	ligne_doree.color = OR_CLAIR
	ligne_doree.custom_minimum_size.y = 1
	colonne.add_child(ligne_doree)
	var ligne := HBoxContainer.new()                             # Les onglets, et le compteur à droite.
	ligne.add_theme_constant_override("separation", 14)
	colonne.add_child(ligne)
	onglet_cours = _label(ENCRE_OR)
	onglet_cours.mouse_filter = Control.MOUSE_FILTER_STOP        # (on peut cliquer dessus)
	onglet_cours.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: changer_onglet(EN_COURS))
	ligne.add_child(onglet_cours)
	onglet_fini = _label(ENCRE_PALE)
	onglet_fini.mouse_filter = Control.MOUSE_FILTER_STOP
	onglet_fini.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: changer_onglet(TERMINEES))
	ligne.add_child(onglet_fini)
	onglet_liens = _label(ENCRE_PALE)                            # 3e onglet : les liens avec les personnages.
	onglet_liens.mouse_filter = Control.MOUSE_FILTER_STOP
	onglet_liens.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: changer_onglet(LIENS))
	ligne.add_child(onglet_liens)
	compteur = _label(ENCRE_PALE)                                # « Terminées : 1 / 3 ».
	compteur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compteur.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ligne.add_child(compteur)
	defile = ScrollContainer.new()                               # La liste, qui défile.
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defile.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colonne.add_child(defile)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 6)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile.add_child(liste)
	vide = _label(ENCRE_PALE)                                    # Le texte quand la liste est vide.
	vide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_child(vide)
	pied = _label(ENCRE_PALE)                                    # L'aide.
	pied.text = "← → : onglet  ·  ↑ ↓ : choisir  ·  J ou Échap : fermer"
	pied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pied.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonne.add_child(pied)
	Quetes.annonces.quetes_changees.connect(remplir)             # Une quête change pendant qu'il est ouvert : on suit.
	Reglages.taille_texte_changee.connect(appliquer_taille)      # La taille du texte.
	appliquer_taille()
	remplir()


# Un style de cadre (fond, bord, coins, marges).
func _style(fond_couleur: Color, bord: Color, epaisseur: int, marge: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond_couleur                                    # Le fond,
	s.border_color = bord                                        # le bord,
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(3)                                   # les coins un peu arrondis,
	s.set_content_margin_all(marge)                              # les marges.
	return s


# Un texte de cette couleur.
func _label(couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Les polices (réglage « taille du texte »).
func appliquer_taille() -> void:
	titre.add_theme_font_size_override("font_size", Reglages.police(14))
	for l in [onglet_cours, onglet_fini, onglet_liens, compteur]:
		l.add_theme_font_size_override("font_size", Reglages.police(10))
	vide.add_theme_font_size_override("font_size", Reglages.police(9))
	pied.add_theme_font_size_override("font_size", Reglages.police(8))
	remplir()                                                    # (les fiches des quêtes aussi)


# ------------------------------------------------------------------ CONTENU

# Ce que montre l'onglet : les quêtes (en cours / terminées), ou les noms des personnages rencontrés (« Liens »).
func quetes_montrees() -> Array:
	if onglet == LIENS:
		return Amitie.connus_tries(filtre_lieu)                  # Les personnages rencontrés : les plus proches en haut, filtrés par lieu.
	return Quetes.en_cours() if onglet == EN_COURS else Quetes.terminees()


# Refait la liste des quêtes de l'onglet.
func remplir() -> void:
	if not is_inside_tree():
		return
	for f in fiches:                                             # Les anciennes fiches s'en vont.
		f.queue_free()
	fiches.clear()
	var ids := quetes_montrees()
	var nb_cours := Quetes.en_cours().size()
	var nb_fini := Quetes.terminees().size()
	onglet_cours.text = "En cours (%d)" % nb_cours               # Les onglets...
	onglet_fini.text = "Terminées (%d)" % nb_fini
	onglet_cours.add_theme_color_override("font_color", ENCRE_OR if onglet == EN_COURS else ENCRE_PALE)
	onglet_fini.add_theme_color_override("font_color", ENCRE_OR if onglet == TERMINEES else ENCRE_PALE)
	onglet_cours.text = ("▸ " if onglet == EN_COURS else "") + onglet_cours.text   # (l'onglet choisi a une petite flèche)
	onglet_fini.text = ("▸ " if onglet == TERMINEES else "") + onglet_fini.text
	onglet_liens.text = ("▸ " if onglet == LIENS else "") + "Liens (%d)" % Amitie.connus().size()   # 3e onglet.
	onglet_liens.add_theme_color_override("font_color", ENCRE_OR if onglet == LIENS else ENCRE_PALE)
	compteur.text = "Terminées : %d / %d" % [nb_fini, nb_cours + nb_fini]   # ... et le compteur (« 12 / 40 » plus tard).
	vide.visible = ids.is_empty()                                # Rien à montrer :
	vide.text = "Aucune quête en cours. Parle aux villageois qui ont un « ! » doré au-dessus de la tête." if onglet == EN_COURS else "Aucune quête terminée pour l'instant."
	if onglet == LIENS:
		vide.text = "Tu n'as encore parlé à personne."
	if onglet == LIENS:                                          # Dans « Liens », le compteur dit le filtre :
		compteur.text = "Lieu : %s   (E : changer)" % (filtre_lieu if filtre_lieu != "" else "partout")
		if filtre_lieu != "" and ids.is_empty():
			vide.text = "Personne rencontré ici."
	choix = clampi(choix, 0, maxi(0, ids.size() - 1))
	for i in ids.size():                                         # Une fiche par quête (ou par personnage).
		var f := _fiche_lien(ids[i], i == choix) if onglet == LIENS else _fiche(ids[i], i == choix)
		liste.add_child(f)
		fiches.append(f)


# La fiche d'une quête : titre (encre dorée), donneur, objectif, récompense annoncée.
func _fiche(id: String, choisie: bool) -> PanelContainer:
	var donnees := Quetes.fiche(id)
	var f := PanelContainer.new()                                # Un cadre de parchemin plus foncé (bord doré si choisie).
	f.add_theme_stylebox_override("panel", _style(PARCHEMIN_FONCE, OR_CLAIR if choisie else PARCHEMIN_FONCE.darkened(0.12), 2 if choisie else 1, 7))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	f.add_child(col)
	var t := _label(ENCRE_OR)                                    # Le titre.
	t.text = ("✦ " if Quetes.est_en_cours(id) else "✧ ") + str(donnees.get("titre", id))
	t.add_theme_font_size_override("font_size", Reglages.police(11))
	col.add_child(t)
	col.add_child(_ligne("Donnée par : ", str(donnees.get("donneur", "?"))))           # Qui l'a donnée.
	col.add_child(_ligne("Objectif : ", Quetes.objectif_actuel(id)))                    # L'objectif actuel.
	if str(donnees.get("recompense", "")) != "":                                       # La récompense, si elle a été annoncée.
		col.add_child(_ligne("Récompense : ", donnees["recompense"]))
	return f


# La fiche d'un LIEN : le nom (encre dorée), le palier (« Lien : Ami ») et sa petite phrase. Aucun chiffre.
func _fiche_lien(nom: String, choisie: bool) -> PanelContainer:
	var f := PanelContainer.new()                                # Le même cadre que pour une quête.
	f.add_theme_stylebox_override("panel", _style(PARCHEMIN_FONCE, OR_CLAIR if choisie else PARCHEMIN_FONCE.darkened(0.12), 2 if choisie else 1, 7))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	f.add_child(col)
	var t := _label(ENCRE_OR)                                    # Le nom.
	t.text = "♥ " + nom
	t.add_theme_font_size_override("font_size", Reglages.police(11))
	col.add_child(t)
	var p := Amitie.palier(nom)                                  # Le palier (« Connaissance », « Ami »...).
	col.add_child(_ligne("Lien : ", "%s. %s" % [p, Amitie.PHRASES.get(p, "")]))
	return f


# Une ligne « Nom : texte » (le nom à l'encre dorée, le texte à l'encre brune, qui revient à la ligne).
func _ligne(nom: String, texte: String) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true                                         # Aussi haut que son texte.
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_theme_color_override("default_color", ENCRE)
	r.add_theme_font_size_override("normal_font_size", Reglages.police(9))
	r.text = "[color=#%s]%s[/color]%s" % [ENCRE_OR.to_html(false), nom, texte.replace("[", "[lb]")]
	return r


# ------------------------------------------------------------------ PLACE ET ACTIONS

func _process(_delta: float) -> void:
	var ecran := get_viewport().get_visible_rect().size          # L'écran du jeu.
	var zone := GrandMenu.zone_libre(self)                       # L'écran, moins la bande d'onglets du grand menu.
	cadre.size = Vector2(minf(ecran.x - 16, 470 + 6 * (Reglages.police(10) - 10)), zone.size.y - 16)   # Large, presque toute la hauteur.
	cadre.position = (zone.position + (zone.size - cadre.size) / 2.0).floor()   # Au centre de la place libre...
	GrandMenu.coller_bande(self, cadre)                          # ... les onglets collés sur son bord haut.


# Change d'onglet (en cours / terminées).
func changer_onglet(nouvel: String) -> void:
	onglet = nouvel
	choix = 0
	remplir()
	defile.scroll_vertical = 0


# Onglet « Liens » : passe au filtre suivant (partout → 1er lieu → 2e lieu... → partout).
func changer_filtre() -> void:
	var filtres: Array = [""] + Amitie.lieux_connus()            # "" = partout, puis chaque lieu de rencontre.
	filtre_lieu = filtres[(filtres.find(filtre_lieu) + 1) % filtres.size()]   # Le suivant (après le dernier : partout).
	choix = 0
	remplir()


# Choisit la quête suivante / précédente, et fait défiler pour la montrer.
func choisir(sens: int) -> void:
	var n := quetes_montrees().size()
	if n == 0:
		return
	choix = clampi(choix + sens, 0, n - 1)
	remplir()
	await get_tree().process_frame                               # (les fiches ont leur taille à l'image suivante)
	if is_inside_tree() and choix < fiches.size():
		defile.ensure_control_visible(fiches[choix])


# Ferme le journal : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():
		return
	get_tree().paused = _pause_avant                             # Le jeu reprend.
	if not GrandMenu.changement:                                 # (pas de bruit en changeant d'onglet)
		Boutique.jouer_son(self, "livre_fermer")
	ferme.emit()
	get_parent().remove_child(self)                              # Il quitte l'écran tout de suite...
	queue_free()                                                 # ... et disparaît.


func _input(event: InputEvent) -> void:
	if not is_inside_tree():
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return                                                   # (la souris : les onglets et la molette se débrouillent)
	if event.is_action_pressed("grand_menu"):                    # Tab : l'onglet suivant (retour au Sac).
		get_viewport().set_input_as_handled()
		GrandMenu.suivant(self, GrandMenu.JOURNAL)
		return
	if event.is_action_pressed("journal") or event.is_action_pressed("annuler") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		fermer()                                                 # Fermer.
		return
	if event.is_action_pressed("gauche"):                        # ← → : l'onglet d'avant / d'après.
		changer_onglet(ONGLETS[maxi(ONGLETS.find(onglet) - 1, 0)])
	elif event.is_action_pressed("droite"):
		changer_onglet(ONGLETS[mini(ONGLETS.find(onglet) + 1, ONGLETS.size() - 1)])
	elif event.is_action_pressed("haut", true):                  # ↑ ↓ : la quête choisie.
		choisir(-1)
	elif event.is_action_pressed("bas", true):
		choisir(1)
	elif event.is_action_pressed("interagir"):                   # E : dans « Liens », le lieu suivant (sinon rien : le héros ne bouge pas).
		if onglet == LIENS:
			changer_filtre()
	else:
		return
	get_viewport().set_input_as_handled()


# Si le journal disparaît autrement (fin d'un test...), le jeu ne reste pas en pause.
func _exit_tree() -> void:
	if is_inside_tree() and get_tree().paused and not _pause_avant:
		get_tree().paused = false
