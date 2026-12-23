# fenetre_stats.gd : la FENÊTRE DU SYSTÈME (touche C ; aussi ouverte après « Niveau supérieur ! »).
# Disposition en deux colonnes (stats à gauche, totaux à droite), couleur du Système selon le niveau.

class_name FenetreStats  # Utilisable partout sous le nom « FenetreStats ».
extends CanvasLayer      # Une couche d'interface, au-dessus du jeu.

signal ferme             # Envoyé quand la fenêtre se ferme.

const OR := StyleMenu.OR           # (Gardé pour GrandMenu.)
const BORD_DISCRET := StyleMenu.BORD   # (Gardé pour GrandMenu.)
const TEXTE := StyleMenu.TEXTE     # (Gardé pour GrandMenu.)
const COULEURS := [                # La couleur du Système, qui change tous les 25 niveaux.
	Color("7fb8ff"),               # Niveaux 1 à 24 : bleu.
	Color("5fe0c8"),               # Niveaux 25 à 49 : turquoise.
	Color("b58cff"),               # Niveaux 50 à 74 : violet.
	StyleMenu.OR,                  # Niveaux 75 et plus : or.
]
const ICONES := {                  # Les icônes des 4 stats (plaques de l'inventaire, bottes du catalogue, cœur).
	"force": "res://assets/graphismes/lpc/objets/icones/rpg/W_Sword001.png",
	"agilite": "res://assets/graphismes/lpc/objets/icones/rpg/A_Shoes01.png",
	"endurance": "res://assets/graphismes/lpc/objets/icones/rpg/S_Holy01.png",
	"esprit": "res://assets/graphismes/lpc/objets/icones/rpg/S_Buff03.png",
}
const REGION_ICONE := Rect2(1, 1, 32, 32)   # Le carré de 32 px au milieu d'une icône RPG (34 x 34).

var niveau_superieur := false      # Vrai : ouverte après une montée de niveau (titre « Niveau supérieur ! »).
var personne := ""                 # Personne montrée : "" = le héros, sinon le nom du compagnon.
var en_attente := {"force": 0, "agilite": 0, "endurance": 0, "esprit": 0}   # Les points ajoutés, pas encore validés.
static var _attente_gardee: Dictionary = {}   # Les points en attente conservés lors d'un changement d'onglet.
var choix := 0                     # La stat choisie (0 à 3).
var _zone_clavier := "stats"       # Zone active au clavier : "stats", "points" ou "equipe".
var _focus_points := 0             # Sur la ligne Points : 0 = réglage auto/manuel, 1 = bouton Tout réinitialiser.
var _confirmation_reinit := false  # Vrai après le 1er appui sur « Tout réinitialiser ».
var _temps_confirmation := 0.0     # Secondes restantes avant d'annuler la demande de réinitialisation.
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?

var cadre: PanelContainer          # La fenêtre sombre.
var _colonne_equipe: VBoxContainer # La colonne « Équipe » à gauche (null si le héros est seul).
var _titre_equipe: Label           # Le titre « Équipe » en haut de sa colonne.
var _cartes_equipe: Array = []     # Les cartes de l'équipe : [{qui, carte, absent}].
var titre: Label                   # Le titre.
var _traits_titre: Array = []      # Les deux traits fins de part et d'autre du titre.
var ligne_niveau: Label            # « Niveau 1 ».
var barre_xp: ProgressBar          # La longue barre d'XP.
var texte_xp: Label                # « XP 12 / 20 ».
var _pastille: PanelContainer      # La pastille pleine des points à répartir.
var texte_points: Label            # « 2 points à répartir ».
var _bloc_points: PanelContainer   # La ligne « Points : [automatiques] [à la main] » (compagnons seulement).
var _label_points_titre: Label     # Le libellé « Points : ».
var _bouton_auto: Button           # Bouton « automatiques ».
var _bouton_manuel: Button         # Bouton « à la main ».
var _label_style: Label            # « Style : Agilité et Esprit » (en mode automatique).
var _bouton_reinit: Button         # Bouton « Tout réinitialiser » (demande un 2e appui).
var lignes: Array = []             # Les 4 cartes de stats (PanelContainer).
var _noms_stats: Array = []        # Les 4 noms de stats (Label).
var valeurs: Array = []            # Les 4 valeurs actuelles (Label).
var _gains: Array = []             # Les 4 textes « (+1) » en vert (Label).
var _boutons_moins: Array = []     # Les 4 boutons « − ».
var _boutons_plus: Array = []      # Les 4 boutons « + ».
var _totaux: Array = []            # Les 8 lignes de totaux : {barre_gain, barre_base, valeur}.
var _explication: RichTextLabel    # L'explication du point choisi, sur 2 lignes fixes.
var bouton_valider: Button         # « Valider ».
var bouton_fermer: Button          # « Fermer ».
var pied: Label                    # L'aide à gauche en bas.
var _pied_droite: Label            # L'aide à droite en bas.


# La couleur du Système pour un niveau donné (change tous les 25 niveaux).
static func couleur_du_niveau(n: int) -> Color:
	var palier := clampi(maxi(n, 0) / 25, 0, COULEURS.size() - 1)   # Un palier tous les 25 niveaux (0 à 3).
	return COULEURS[palier]                                        # La couleur correspondante.


# Les maximums des barres de totaux selon le palier de 25 niveaux (24, 49, 74 ou 99).
static func maximums_du_palier(n: int, pv_base: int) -> Dictionary:
	var palier := clampi(maxi(n, 0) / 25, 0, COULEURS.size() - 1)   # Même palier de 25 niveaux que couleur_du_niveau.
	var dernier_niveau := (palier + 1) * 25 - 1                    # Dernier niveau du palier : 24, 49, 74 ou 99.
	var stat_max := Progression.STAT_DEPART + Progression.POINTS_PAR_NIVEAU * (dernier_niveau - 1)   # Stat max atteignable au palier.
	return {
		"vie": pv_base + Progression.bonus_pv_pour(stat_max),      # Cœurs actuels + bonus d'Endurance max du palier.
		"pm": Progression.pm_max_pour(stat_max),                   # PM max pour l'Esprit max du palier.
		"autres": stat_max,                                        # Force, Esprit, Endurance, Agilité max du palier.
		"critique": Progression.CRITIQUE_MAX,                      # Critique toujours plafonné à 50 %.
	}


# Efface les points en attente gardés (quand on ouvre le grand menu depuis le monde).
static func oublier_attente() -> void:
	_attente_gardee.clear()                                      # Vide le dictionnaire des points gardés.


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
	var fond := ColorRect.new()                                  # Le voile sombre derrière.
	fond.color = StyleMenu.VOILE                                 # Même voile que les autres écrans.
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # La fenêtre principale.
	add_child(cadre)
	var equipe := _liste_equipe()                                # Le héros, les compagnons présents, puis les absents.
	var avec_equipe := equipe.size() > 1                         # Colonne « Équipe » seulement s'il y a au moins un compagnon.
	var colonne := VBoxContainer.new()                           # La fiche Système, de haut en bas.
	colonne.add_theme_constant_override("separation", 2)
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if avec_equipe:                                              # Avec compagnons : colonne Équipe à gauche, fiche à droite.
		var principal := HBoxContainer.new()
		principal.add_theme_constant_override("separation", 10)
		cadre.add_child(principal)
		_construire_colonne_equipe(principal, equipe)            # Les petites cartes de l'équipe à gauche.
		principal.add_child(colonne)
	else:                                                        # Héros seul : écran identique à avant.
		cadre.add_child(colonne)
	_construire_titre(colonne)                                   # Le titre entre deux traits fins.
	_construire_entete_xp(colonne)                               # Niveau, longue barre d'XP, texte XP et pastille.
	if avec_equipe:                                              # Ligne « Points : automatiques / à la main » (pour les compagnons).
		_construire_ligne_points(colonne)
	_construire_corps(colonne)                                   # Les 4 cartes à gauche, les 8 totaux à droite.
	_construire_bas(colonne)                                     # Explication, boutons et aides clavier.
	if GrandMenu.changement and not _attente_gardee.is_empty():   # Retour sur Système depuis un autre onglet :
		var deja := 0                                            #   compte les points gardés pour ne pas dépasser le total disponible.
		for s in Progression.STATS:                              #   parcourt chaque statistique.
			var n := clampi(int(_attente_gardee.get(s, 0)), 0, maxi(0, Progression.points - deja))   # Borne au maximum possible.
			en_attente[s] = n                                    #   restaure les points en attente.
			deja += n                                            #   ajoute au total restauré.
	_attente_gardee.clear()                                      # Consomme la sauvegarde dans tous les cas.
	Reglages.taille_texte_changee.connect(appliquer_taille)      # Suit le réglage de taille du texte des menus.
	remplir()
	GrandMenu.ajouter_bande(self, GrandMenu.SYSTEME)             # La bande d'onglets présente dès la 1re image.
	GrandMenu.placer(self, cadre, 4.0, false)                    # Place le cadre sans saut à l'ouverture.


# Le titre « ᛟ  Système  ᛟ » (ou « ᛟ  Niveau supérieur !  ᛟ ») avec un trait fin de chaque côté.
func _construire_titre(parent: VBoxContainer) -> void:
	var ligne := HBoxContainer.new()                             # Trait gauche, titre, trait droit.
	ligne.add_theme_constant_override("separation", 10)
	parent.add_child(ligne)
	for cote in 2:                                               # Deux côtés symétriques...
		if cote == 1:                                            # ... le titre au milieu.
			titre = StyleMenu.texte("ᛟ  Niveau supérieur !  ᛟ" if niveau_superieur else "ᛟ  Système  ᛟ", 10)
			titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ligne.add_child(titre)
		var ligne_trait := ColorRect.new()                             # Un trait fin de chaque côté.
		ligne_trait.custom_minimum_size.y = 1
		ligne_trait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ligne_trait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ligne.add_child(ligne_trait)
		_traits_titre.append(ligne_trait)


# La ligne sous le titre : « Niveau 1 », une longue barre d'XP, « XP 12 / 20 », et la pastille.
func _construire_entete_xp(parent: VBoxContainer) -> void:
	var haut := HBoxContainer.new()                              # Tous les éléments sur une ligne.
	haut.add_theme_constant_override("separation", 8)
	parent.add_child(haut)
	ligne_niveau = StyleMenu.texte("Niveau 1", 8)                # Le niveau actuel.
	haut.add_child(ligne_niveau)
	barre_xp = ProgressBar.new()                                 # La longue barre d'XP.
	barre_xp.show_percentage = false
	barre_xp.custom_minimum_size = Vector2(80, 9)                # 14 px * 2/3 ≈ 9 px de haut.
	barre_xp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barre_xp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barre_xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haut.add_child(barre_xp)
	texte_xp = StyleMenu.texte("XP 0 / 20", 8)                   # Le texte d'XP.
	haut.add_child(texte_xp)
	_pastille = PanelContainer.new()                             # La pastille pleine des points à répartir.
	_pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haut.add_child(_pastille)
	texte_points = StyleMenu.texte("2 points à répartir", 8, StyleMenu.NOIR)   # Texte sombre sur pastille claire.
	_pastille.add_child(texte_points)


# Les deux colonnes : les 4 cartes de stats à gauche, la carte des 8 totaux à droite.
func _construire_corps(parent: VBoxContainer) -> void:
	var corps := HBoxContainer.new()                             # Côte à côte.
	corps.add_theme_constant_override("separation", 12)          # 22 px * 2/3 ≈ 14 px.
	corps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(corps)
	var gauche := VBoxContainer.new()                            # Les 4 stats à gauche.
	gauche.add_theme_constant_override("separation", 3)
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauche.size_flags_stretch_ratio = 1.15
	corps.add_child(gauche)
	for i in Progression.STATS.size():                           # Une carte par stat.
		gauche.add_child(_ligne_stat(i))
	var droite := PanelContainer.new()                           # Une carte unique à droite pour les 8 totaux.
	droite.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.CASE, StyleMenu.BORD, 1, 4.0))
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	droite.size_flags_stretch_ratio = 1.0
	corps.add_child(droite)
	var liste_totaux := VBoxContainer.new()                      # Les 8 totaux, un par ligne.
	liste_totaux.add_theme_constant_override("separation", 0)
	liste_totaux.size_flags_vertical = Control.SIZE_EXPAND_FILL
	droite.add_child(liste_totaux)
	for nom in ["Vie", "PM", "Coups", "Sorts", "Défense", "Éléments", "Vitesse", "Critique"]:
		liste_totaux.add_child(_ligne_total(nom))


# Une carte de stat à gauche : icône, nom, valeur, « (+1) » en vert, boutons − et + carrés.
func _ligne_stat(i: int) -> PanelContainer:
	var stat: String = Progression.STATS[i]
	var p := PanelContainer.new()                                # Le cadre de la carte.
	p.name = "Ligne_" + stat                                     # (Pour les tests.)
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.mouse_entered.connect(func(): choix = i; _zone_clavier = "stats"; remplir())   # Survol : cette stat devient le choix actif.
	var rang := HBoxContainer.new()                              # Contenu aligné sur une ligne.
	rang.add_theme_constant_override("separation", 5)
	p.add_child(rang)
	var icone := TextureRect.new()                               # L'icône de la stat (20 x 20 px).
	var atlas := AtlasTexture.new()
	atlas.atlas = load(ICONES[stat])
	atlas.region = REGION_ICONE
	icone.texture = atlas
	icone.custom_minimum_size = Vector2(20, 20)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rang.add_child(icone)
	var nom := StyleMenu.texte(Progression.NOMS[stat], 8)        # Le nom de la stat (prend la place libre).
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rang.add_child(nom)
	_noms_stats.append(nom)
	var v := StyleMenu.texte("5", 9)                             # La valeur actuelle.
	v.custom_minimum_size.x = 20
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rang.add_child(v)
	valeurs.append(v)
	var g := StyleMenu.texte("", 8, StyleMenu.VERT)              # Le « (+1) » en vert (largeur fixe pour ne rien bouger).
	g.custom_minimum_size.x = 34
	rang.add_child(g)
	_gains.append(g)
	var b_moins := _bouton_carre("−", func(): choix = i; _zone_clavier = "stats"; retirer_point())   # Retirer un point.
	_boutons_moins.append(b_moins)
	rang.add_child(b_moins)
	var b_plus := _bouton_carre("+", func(): choix = i; _zone_clavier = "stats"; ajouter_point())   # Ajouter un point.
	_boutons_plus.append(b_plus)
	rang.add_child(b_plus)
	lignes.append(p)
	return p


# Une ligne des 8 totaux à droite : nom à gauche, petite barre, valeur à droite.
func _ligne_total(nom_total: String) -> HBoxContainer:
	var rang := HBoxContainer.new()                              # Nom, barre, valeur.
	rang.add_theme_constant_override("separation", 6)
	rang.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var nom := StyleMenu.texte(nom_total, 7, StyleMenu.TEXTE_PALE)   # Le nom à gauche.
	nom.custom_minimum_size.x = 64
	rang.add_child(nom)
	var support := Control.new()                                 # Le support des deux barres superposées.
	support.custom_minimum_size = Vector2(56, 6)
	support.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	support.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	support.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rang.add_child(support)
	var barre_gain := _creer_barre(StyleMenu.barre(StyleMenu.NOIR, false), StyleMenu.barre(StyleMenu.VERT, true))   # Part gagnée en vert.
	support.add_child(barre_gain)
	var barre_base := _creer_barre(StyleBoxEmpty.new(), StyleMenu.barre(StyleMenu.OR, true))   # Valeur actuelle par-dessus.
	support.add_child(barre_base)
	var val := StyleMenu.texte("0", 7)                           # La valeur à droite.
	val.custom_minimum_size.x = 36
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rang.add_child(val)
	_totaux.append({"nom": nom, "barre_gain": barre_gain, "barre_base": barre_base, "valeur": val})
	return rang


# Construit la colonne « Équipe » à gauche (héros, compagnons présents, puis absents).
func _construire_colonne_equipe(parent: HBoxContainer, equipe: Array) -> void:
	_colonne_equipe = VBoxContainer.new()                          # Empile le titre et les cartes.
	_colonne_equipe.add_theme_constant_override("separation", 2)
	_colonne_equipe.custom_minimum_size.x = 104                  # Largeur compacte (104 px max) pour la personne à gauche et ses textes à droite.
	parent.add_child(_colonne_equipe)
	_titre_equipe = StyleMenu.texte("Équipe", 8, StyleMenu.OR)   # Titre de la colonne.
	_titre_equipe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_colonne_equipe.add_child(_titre_equipe)
	for entree in equipe:                                        # Une carte par membre (4 au plus tiennent à l'écran).
		var qui: String = entree["qui"]
		var est_absent: bool = entree["absent"]
		var lieu: String = str(entree.get("lieu", ""))
		var carte := _creer_carte_equipe(qui, est_absent, lieu)  # Petite carte horizontale dédiée à cet onglet.
		carte.mouse_filter = Control.MOUSE_FILTER_STOP           # Rend la carte cliquable à la souris.
		carte.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_zone_clavier = "equipe"
				_choisir_personne(qui)
		)
		_colonne_equipe.add_child(carte)


# Crée une carte d'équipe horizontale : personne entière à gauche, nom, vie et lieu (si absent) à droite.
func _creer_carte_equipe(qui: String, est_absent: bool, lieu := "") -> PanelContainer:
	var carte := PanelContainer.new()                            # Cadre de la carte.
	carte.add_theme_stylebox_override("panel", FenetreInventaire.style_carte(false, false))
	var ligne := HBoxContainer.new()                             # Portrait à gauche, textes à droite.
	ligne.add_theme_constant_override("separation", 3)
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carte.add_child(ligne)
	var portrait := Control.new()                                # Zone du portrait à sa taille du jeu.
	portrait.custom_minimum_size = Vector2(38, 58)               # Contient toute la personne (tête aux pieds, cheveux et sac).
	portrait.clip_contents = true
	portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if est_absent:                                               # Absent : dessin grisé.
		portrait.modulate = Color(0.55, 0.55, 0.55, 0.65)
	ligne.add_child(portrait)
	var monde := get_tree().get_first_node_in_group("monde")   # Cherche le monde pour l'apparence du héros.
	var heros: Node = monde.get("heros") if monde else null    # Le héros s'il existe.
	var a := Equipe.apparence_de(qui, heros)                     # Apparence LPC de face.
	portrait.add_child(a)
	portrait.resized.connect(func(): a.position = Vector2(floorf(portrait.size.x / 2.0), 41))   # Pieds près du bas (58 - 17).
	var textes := VBoxContainer.new()                            # Nom puis niveau/PV centrés en hauteur à droite.
	textes.alignment = BoxContainer.ALIGNMENT_CENTER
	textes.add_theme_constant_override("separation", 0)
	textes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textes.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	textes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.add_child(textes)
	var label_nom := StyleMenu.texte("", 7)                      # Nom (et ★ si chef).
	label_nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textes.add_child(label_nom)
	var label_info := StyleMenu.texte("", 5, StyleMenu.TEXTE_PALE)   # Niveau et vie actuelle (« Nv 2 · 60 PV »).
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textes.add_child(label_info)
	var label_lieu: Label = null                                 # Lieu d'attente sur 1 à 2 lignes pour les compagnons absents.
	if est_absent:
		var couleur_lieu := StyleMenu.TEXTE_PALE if lieu == "À la maison" else StyleMenu.OR
		label_lieu = StyleMenu.texte(lieu, 5, couleur_lieu)
		label_lieu.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label_lieu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label_lieu.add_theme_constant_override("line_spacing", -3)
		label_lieu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		textes.add_child(label_lieu)
	_cartes_equipe.append({"qui": qui, "carte": carte, "portrait": portrait, "nom": label_nom, "info": label_info, "lieu": label_lieu, "absent": est_absent})
	return carte


# Construit la ligne « Points : [automatiques] [à la main] » et « Tout réinitialiser » (pour les compagnons).
# Toujours sur UNE seule ligne de hauteur fixe, réservée même quand le héros est affiché.
func _construire_ligne_points(parent: VBoxContainer) -> void:
	_bloc_points = PanelContainer.new()                          # Cadre de la ligne de réglage.
	parent.add_child(_bloc_points)
	var haut := HBoxContainer.new()                              # Tout sur une seule ligne pour garder une hauteur fixe.
	haut.add_theme_constant_override("separation", 5)
	_bloc_points.add_child(haut)
	_label_points_titre = StyleMenu.texte("Points :", 7, StyleMenu.TEXTE_PALE)
	haut.add_child(_label_points_titre)
	_bouton_auto = _bouton_petit("automatiques", func(): _regler_auto(true))
	haut.add_child(_bouton_auto)
	_bouton_manuel = _bouton_petit("à la main", func(): _regler_auto(false))
	haut.add_child(_bouton_manuel)
	_label_style = StyleMenu.texte("", 6, StyleMenu.TEXTE_PALE)  # Rappel du style automatique sur la même ligne.
	_label_style.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label_style.clip_text = true                                # Ne déborde ni ne force la largeur.
	haut.add_child(_label_style)
	_bouton_reinit = _bouton_petit("Tout réinitialiser", _sur_clic_reinit)
	haut.add_child(_bouton_reinit)


# Petit bouton de la ligne Points (taille compacte).
func _bouton_petit(texte: String, quoi: Callable) -> Button:
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE                            # (Le clavier est géré par la fenêtre.)
	b.add_theme_font_size_override("font_size", Reglages.police(7))
	StyleMenu.habiller_pastille(b, false, false, 3.0)
	b.pressed.connect(quoi)
	return b


# Une petite barre sans pourcentage, qui remplit tout son support.
func _creer_barre(fond_style: StyleBox, remplissage: StyleBox) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_theme_stylebox_override("background", fond_style)
	b.add_theme_stylebox_override("fill", remplissage)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


# Le bas : explication sur 2 lignes fixes, boutons Valider/Fermer, et touches à gauche et à droite.
func _construire_bas(parent: VBoxContainer) -> void:
	_explication = RichTextLabel.new()                           # L'explication de la stat choisie.
	_explication.bbcode_enabled = true
	_explication.fit_content = false
	_explication.scroll_active = false
	_explication.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_explication.add_theme_font_size_override("normal_font_size", Reglages.police(8))
	_explication.add_theme_font_size_override("bold_font_size", Reglages.police(8))
	_explication.custom_minimum_size.y = roundi(Reglages.police(8) * 2.2)   # Place fixe de 2 lignes.
	parent.add_child(_explication)
	var boutons := HBoxContainer.new()                           # Valider et Fermer, au centre.
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 16)
	parent.add_child(boutons)
	bouton_valider = _bouton("Valider", valider)
	boutons.add_child(bouton_valider)
	bouton_fermer = _bouton("Fermer", fermer)
	boutons.add_child(bouton_fermer)
	var touches := HBoxContainer.new()                           # Les aides clavier en bas.
	parent.add_child(touches)
	var taille_pied := 6 if _colonne_equipe else 7
	pied = StyleMenu.texte("↑ ↓ : choisir · ← → : enlever, ajouter", taille_pied, StyleMenu.TEXTE_PALE)
	touches.add_child(pied)
	_pied_droite = StyleMenu.texte("E : valider · Maj+Tab : onglet suivant · Tab : fermer", taille_pied, StyleMenu.TEXTE_PALE)   # Aide clavier à droite.
	_pied_droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pied_droite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	touches.add_child(_pied_droite)


# Un bouton carré − ou + de la colonne des stats.
func _bouton_carre(texte: String, quoi: Callable) -> Button:
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE                            # (Le clavier est géré par la fenêtre.)
	b.custom_minimum_size = Vector2(21, 21)                      # 32 px * 2/3 ≈ 21 px, carré.
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", Reglages.police(8))
	StyleMenu.habiller_bouton(b, 1.0)
	b.pressed.connect(quoi)
	return b


# Un bouton d'action (Valider, Fermer).
func _bouton(texte: String, quoi: Callable) -> Button:
	var b := Button.new()
	b.text = texte
	b.focus_mode = Control.FOCUS_NONE                            # (Le clavier est géré par la fenêtre.)
	b.add_theme_font_size_override("font_size", Reglages.police(8))
	StyleMenu.habiller_bouton(b, 3.0)
	b.pressed.connect(quoi)
	return b


# ------------------------------------------------------------------ REMPLIR ET AGIR

# Renvoie la zone active du monde (ou null hors carte).
func _zone_actuelle() -> Node:
	var monde := get_tree().get_first_node_in_group("monde") if is_inside_tree() else null
	return monde.get("zone") if monde else null


# Renvoie la liste des membres de l'équipe dans l'ordre : héros, présents, absents.
func _liste_equipe() -> Array:
	var zone := _zone_actuelle()
	var liste: Array = [{"qui": "", "absent": false}]            # Le héros toujours en premier.
	for c in Equipe.compagnons(zone):                            # Puis les compagnons présents sur la carte (jamais les invités).
		if not Equipe.est_invite(c.nom_compagnon):               # Un invité n'a rien à régler dans Système.
			liste.append({"qui": c.nom_compagnon, "absent": false})
	for info in Equipe.absents(zone):                            # Enfin les absents qui attendent ailleurs (jamais les invités).
		if not Equipe.est_invite(str(info["nom"])):              # Un invité absent n'apparaît pas non plus.
			liste.append({"qui": str(info["nom"]), "absent": true, "lieu": str(info["texte"])})
	return liste


# Renvoie le nœud Compagnon présent sur la carte pour ce nom, ou null.
func _trouver_compagnon(nom_c: String) -> Compagnon:
	var zone := _zone_actuelle()
	for c in Equipe.compagnons(zone):
		if c.nom_compagnon == nom_c:
			return c
	return null


# Vrai si la personne actuelle est un compagnon en répartition automatique.
func _est_auto(nom_c := personne) -> bool:
	if nom_c == "":
		return false
	return bool(Progression.compagnon(nom_c).get("auto", true))


# Points disponibles avant soustraction des points en attente.
func _points_disponibles() -> int:
	if personne == "":
		return Progression.points
	if _est_auto():
		return 0
	return Progression.points_de(personne)


# Valeur actuelle (validée) d'une stat pour la personne montrée.
func _valeur_actuelle(stat: String) -> int:
	if personne == "":
		return Progression.valeur(stat)
	return Progression.valeur_de(personne, stat)


# Nombre de points déjà placés pour un compagnon.
func _points_places_de(nom_c: String) -> int:
	return maxi(0, Progression.points_gagnes_de(nom_c) - Progression.points_de(nom_c))


# Texte du style d'un compagnon sans répétition (« Agilité et Esprit »).
func _texte_style(nom_c: String) -> String:
	var style: Array = DonneesCompagnons.FICHES.get(nom_c, {}).get("style", [])
	var noms: Array[String] = []
	for s in style:
		var libelle := str(Progression.NOMS.get(s, s))
		if not libelle in noms:                                  # Évite les répétitions.
			noms.append(libelle)
	if noms.is_empty():
		return ""
	if noms.size() == 1:
		return noms[0]
	return ", ".join(noms.slice(0, noms.size() - 1)) + " et " + noms[noms.size() - 1]


# Actualise les PV max d'un compagnon présent sur la carte (ou borne les PV d'un absent).
func _actualiser_compagnon(nom_c: String) -> void:
	if nom_c == "":
		return
	var c := _trouver_compagnon(nom_c)
	if c != null:
		c.actualiser_pv_max()
	elif Equipe.etats.has(nom_c):
		var pv_max := maxi(1, DonneesCompagnons.pv_max_de(nom_c))
		Equipe.etats[nom_c]["pv"] = clampi(int(Equipe.etats[nom_c].get("pv", pv_max)), 0, pv_max)


# Change la personne affichée et oublie les points en attente non validés.
func _choisir_personne(nouvelle: String) -> void:
	if nouvelle == personne:
		remplir()
		return
	for s in en_attente:                                         # Oublie les points en attente.
		en_attente[s] = 0
	_confirmation_reinit = false                                 # Annule toute confirmation en cours.
	_temps_confirmation = 0.0
	_focus_points = 0
	personne = nouvelle
	if personne == "" and _zone_clavier == "points":             # Le héros n'a pas de ligne Points.
		_zone_clavier = "stats"
	remplir()


# Déplace le curseur dans la colonne Équipe.
func _deplacer_equipe(sens: int) -> void:
	if _cartes_equipe.size() <= 1:
		return
	var idx := 0
	for i in _cartes_equipe.size():
		if _cartes_equipe[i]["qui"] == personne:
			idx = i
			break
	var suivant := (idx + sens + _cartes_equipe.size()) % _cartes_equipe.size()
	_choisir_personne(str(_cartes_equipe[suivant]["qui"]))
	Sons.jouer_effet("menu_deplacer")


# Active ou désactive le mode automatique du compagnon affiché.
func _regler_auto(oui: bool) -> void:
	if personne == "" or _est_auto() == oui:
		return
	for s in en_attente:                                         # Oublie d'éventuels points en attente.
		en_attente[s] = 0
	_confirmation_reinit = false
	_temps_confirmation = 0.0
	Progression.regler_auto(personne, oui)
	_actualiser_compagnon(personne)
	Sons.jouer_effet("menu_deplacer")
	remplir()


# Gère le bouton « Tout réinitialiser » (1er appui = demande confirmation, 2e appui = réinitialise).
func _sur_clic_reinit() -> void:
	if personne == "" or _points_places_de(personne) <= 0:
		return
	if not _confirmation_reinit:                                 # 1er appui : passe en mode confirmation (3 secondes).
		_confirmation_reinit = true
		_temps_confirmation = 3.0
		Sons.jouer_effet("menu_deplacer")
		remplir()
		return
	_confirmation_reinit = false                                 # 2e appui : réinitialise vraiment les points.
	_temps_confirmation = 0.0
	for s in en_attente:
		en_attente[s] = 0
	Progression.reinitialiser_points(personne)
	_actualiser_compagnon(personne)
	Sons.jouer_effet("menu_valider")
	remplir()


# Les points pas encore placés (les points disponibles moins ceux en attente).
func points_restants() -> int:
	var total := 0
	for s in en_attente:
		total += int(en_attente[s])
	return maxi(0, _points_disponibles() - total)


# La valeur d'une stat avec ses points en attente.
func valeur_prevue(stat: String) -> int:
	return _valeur_actuelle(stat) + int(en_attente[stat])


# Met à jour la fenêtre : couleurs du palier, XP, pastille, 4 stats, 8 totaux, explication, boutons.
func remplir() -> void:
	var est_comp := personne != ""
	var niveau_p := Progression.niveau if not est_comp else int(Progression.compagnon(personne)["niveau"])
	var xp_p := Progression.xp if not est_comp else int(Progression.compagnon(personne)["xp"])
	var c_sys := couleur_du_niveau(niveau_p)                     # La couleur du Système pour ce niveau.
	var style_cadre := StyleMenu.fenetre(8.0 if _colonne_equipe else 11.0)   # Le cadre : fond StyleMenu, bord + lueur du Système.
	style_cadre.border_color = c_sys.darkened(0.1)
	style_cadre.shadow_color = Color(c_sys, 0.35)
	style_cadre.shadow_size = 6
	cadre.add_theme_stylebox_override("panel", style_cadre)
	if est_comp:                                                 # Titre avec le nom du compagnon.
		titre.text = "ᛟ  Système — %s  ᛟ" % personne
	else:
		titre.text = "ᛟ  Niveau supérieur !  ᛟ" if niveau_superieur else "ᛟ  Système  ᛟ"
	titre.add_theme_color_override("font_color", c_sys)          # Titre et traits assortis.
	for ligne_trait in _traits_titre:
		ligne_trait.color = c_sys.darkened(0.2)
	ligne_niveau.text = "Niveau %d" % niveau_p                   # Niveau et XP.
	ligne_niveau.add_theme_color_override("font_color", c_sys)
	if niveau_p >= Progression.NIVEAU_MAX:                       # Au niveau maximum : texte dédié et barre pleine.
		texte_xp.text = "Niveau maximum"
		barre_xp.max_value = 1
		barre_xp.value = 1
	else:
		var marche := Progression.xp_pour_niveau(niveau_p)
		texte_xp.text = "XP %d / %d" % [xp_p, marche]
		barre_xp.max_value = marche
		barre_xp.value = xp_p
	barre_xp.add_theme_stylebox_override("background", StyleMenu.barre(StyleMenu.NOIR, false))
	barre_xp.add_theme_stylebox_override("fill", StyleMenu.barre(c_sys, true))
	var auto := est_comp and _est_auto()
	var dispo := _points_disponibles()
	var restants := points_restants()                            # La pastille : cachée à 0 ou en mode auto sans déplacer le reste.
	_pastille.add_theme_stylebox_override("panel", StyleMenu.boite(c_sys, c_sys, 1, 3.0))
	texte_points.text = "%d point à répartir" % restants if restants == 1 else "%d points à répartir" % restants
	_pastille.modulate.a = 1.0 if (not auto and restants > 0) else 0.0
	for i in Progression.STATS.size():                           # Les 4 cartes de stats.
		var stat: String = Progression.STATS[i]
		var plus := int(en_attente[stat])
		_noms_stats[i].add_theme_color_override("font_color", c_sys)
		valeurs[i].text = str(_valeur_actuelle(stat))
		_gains[i].text = "(+%d)" % plus if plus > 0 else ""      # En vert si en attente.
		var choisie := (i == choix) and (_zone_clavier == "stats")
		var s_carte := StyleMenu.boite(StyleMenu.CASE_VIVE if choisie else StyleMenu.CASE, c_sys if choisie else StyleMenu.BORD, 1, 3.0)
		if choisie:
			s_carte.shadow_color = Color(c_sys, 0.25)
			s_carte.shadow_size = 3
		lignes[i].add_theme_stylebox_override("panel", s_carte)
		_boutons_moins[i].disabled = auto                        # Boutons − / + éteints en mode automatique.
		_boutons_plus[i].disabled = auto
	_remplir_totaux(c_sys, niveau_p)                             # Les 8 totaux et leurs barres.
	var stat_choisie: String = Progression.STATS[choix]          # Explication de la stat choisie.
	_explication.text = "[color=#%s]%s :[/color] %s" % [c_sys.to_html(false), Progression.NOMS[stat_choisie], Progression.EFFETS[stat_choisie]]
	bouton_valider.disabled = auto or (restants == dispo)        # Actif seulement s'il y a des points en attente.
	if _bloc_points:                                             # Ligne Points pour les compagnons seulement.
		_remplir_ligne_points(c_sys, est_comp, auto)
	if _colonne_equipe:                                          # Colonne Équipe à gauche.
		_remplir_equipe()
	_maj_pied()


# Met à jour la ligne « Points : [automatiques] [à la main] » et le bouton « Tout réinitialiser ».
# La ligne reste toujours visible dans la mise en page pour réserver sa hauteur (transparente pour le héros).
func _remplir_ligne_points(c_sys: Color, visible_comp: bool, auto: bool) -> void:
	_bloc_points.visible = true                                  # Toujours réservée : ne change jamais la hauteur du cadre.
	_bloc_points.modulate.a = 1.0 if visible_comp else 0.0       # Cachée pour le héros sans déplacer le reste.
	_bloc_points.mouse_filter = Control.MOUSE_FILTER_STOP if visible_comp else Control.MOUSE_FILTER_IGNORE
	var focus_ligne := visible_comp and (_zone_clavier == "points")
	_bloc_points.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.CASE, c_sys if focus_ligne else StyleMenu.BORD, 1, 2.0))
	StyleMenu.habiller_pastille(_bouton_auto, auto, focus_ligne and _focus_points == 0 and auto, 2.0)
	StyleMenu.habiller_pastille(_bouton_manuel, not auto, focus_ligne and _focus_points == 0 and not auto, 2.0)
	var places := _points_places_de(personne) if visible_comp else 0
	_bouton_auto.disabled = not visible_comp
	_bouton_manuel.disabled = not visible_comp
	_bouton_reinit.disabled = (not visible_comp) or (places <= 0)
	var filtre_btn := Control.MOUSE_FILTER_STOP if visible_comp else Control.MOUSE_FILTER_IGNORE
	_bouton_auto.mouse_filter = filtre_btn
	_bouton_manuel.mouse_filter = filtre_btn
	_bouton_reinit.mouse_filter = filtre_btn
	_bouton_reinit.text = "Appuie encore pour confirmer" if (visible_comp and _confirmation_reinit) else "Tout réinitialiser"
	StyleMenu.habiller_pastille(_bouton_reinit, visible_comp and _confirmation_reinit, focus_ligne and _focus_points == 1, 2.0)
	_label_style.text = "Style : %s" % _texte_style(personne) if (visible_comp and auto) else ""
	_label_style.modulate.a = 1.0 if (visible_comp and auto) else 0.0


# Met à jour les cartes de la colonne Équipe.
func _remplir_equipe() -> void:
	for entree in _cartes_equipe:
		var qui: String = entree["qui"]
		var carte: PanelContainer = entree["carte"]
		var label_nom: Label = entree["nom"]
		var label_info: Label = entree["info"]
		var est_absent: bool = entree["absent"]
		var niv := Progression.niveau if qui == "" else int(Progression.compagnon(qui)["niveau"])
		var pv := 0
		var pv_max := 1
		if qui == "":
			pv = EtatHeros.pv
			pv_max = EtatHeros.pv_max()
		elif est_absent:
			pv_max = maxi(1, DonneesCompagnons.pv_max_de(qui))
			pv = clampi(int(Equipe.etats.get(qui, {}).get("pv", pv_max)), 0, pv_max)
		else:
			var c := _trouver_compagnon(qui)
			pv_max = c.pv_max if c else maxi(1, DonneesCompagnons.pv_max_de(qui))
			pv = c.pv if c else pv_max
		var montree := qui == personne
		var choisie := montree and (_zone_clavier == "equipe")
		label_nom.text = Equipe.nom(qui) + (" ★" if Equipe.chef == qui else "")   # Nom et étoile du chef.
		var couleur_nom := StyleMenu.TEXTE_PALE if est_absent else (FenetreInventaire.OR if montree else StyleMenu.TEXTE)
		label_nom.add_theme_color_override("font_color", couleur_nom)   # Absent : toujours pâle (pas d'or).
		label_info.text = "Nv %d · %d PV" % [niv, pv]            # Niveau et vie actuelle.
		label_info.add_theme_color_override("font_color", StyleMenu.TEXTE_PALE)
		carte.add_theme_stylebox_override("panel", FenetreInventaire.style_carte(montree, choisie))


# Adapte les rappels de touches en bas selon l'endroit où l'on se trouve.
func _maj_pied() -> void:
	if _zone_clavier == "equipe":
		pied.text = "↑ ↓ : choisir une personne · → : stats"
		_pied_droite.text = "Maj+Tab : onglet suivant · Tab : fermer"
	elif _zone_clavier == "points":
		if _focus_points == 1:
			pied.text = "↑ : équipe · ↓ : stats · ← : réglage"
			_pied_droite.text = "E : réinitialiser · Tab : fermer"
		else:
			pied.text = "↑ : équipe · ↓ : stats · ← → : réglage"
			_pied_droite.text = "E : valider · Maj+Tab : onglet suivant · Tab : fermer"
	else:
		pied.text = "↑ ↓ : choisir · ← → : enlever, ajouter"
		_pied_droite.text = "E : valider · Maj+Tab : onglet suivant · Tab : fermer"


# Met à jour les 8 lignes de totaux (barres et valeurs, part gagnée en vert).
func _remplir_totaux(c_sys: Color, niveau_p := Progression.niveau) -> void:
	var f0 := _valeur_actuelle("force")                          # Valeurs actuelles.
	var a0 := _valeur_actuelle("agilite")
	var e0 := _valeur_actuelle("endurance")
	var s0 := _valeur_actuelle("esprit")
	var f1 := valeur_prevue("force")                             # Valeurs avec les points en attente.
	var a1 := valeur_prevue("agilite")
	var e1 := valeur_prevue("endurance")
	var s1 := valeur_prevue("esprit")
	var pv_base := EtatHeros.coeurs_max * EtatHeros.PV_PAR_COEUR
	if personne != "":                                           # Compagnon : base de PV sans l'Endurance de départ.
		var fiche: Dictionary = DonneesCompagnons.FICHES[personne]
		pv_base = int(fiche["pv"]) - Progression.bonus_pv_pour(int(fiche["endurance"]))
	var maxs := maximums_du_palier(niveau_p, pv_base)            # Maximums adaptés au palier de 25 niveaux.
	var donnees := [
		[pv_base + Progression.bonus_pv_pour(e0), pv_base + Progression.bonus_pv_pour(e1), maxs["vie"], "%d"],
		[Progression.pm_max_pour(s0), Progression.pm_max_pour(s1), maxs["pm"], "%d"],
		[f0, f1, maxs["autres"], "+%d"],
		[s0, s1, maxs["autres"], "+%d"],
		[e0, e1, maxs["autres"], "%d"],
		[s0, s1, maxs["autres"], "%d"],
		[a0, a1, maxs["autres"], "%d"],
		[Progression.bonus_critique_pour(a0), Progression.bonus_critique_pour(a1), maxs["critique"], "%d %%"],
	]
	for i in _totaux.size():
		var d: Array = donnees[i]
		var ligne: Dictionary = _totaux[i]
		var actuel: int = d[0]
		var prevu: int = d[1]
		var maxi: int = d[2]
		ligne["barre_gain"].max_value = maxi
		ligne["barre_gain"].value = mini(prevu, maxi)
		ligne["barre_base"].max_value = maxi
		ligne["barre_base"].value = mini(actuel, maxi)
		ligne["barre_base"].add_theme_stylebox_override("fill", StyleMenu.barre(c_sys, true))
		ligne["valeur"].text = d[3] % prevu
		ligne["valeur"].add_theme_color_override("font_color", StyleMenu.VERT if prevu > actuel else StyleMenu.TEXTE)


# Ce que donnent les stats (avec les points en attente) : vie, PM, attaque, défense, vitesse, critique.
func texte_effets() -> String:
	var f := valeur_prevue("force")
	var a := valeur_prevue("agilite")
	var e := valeur_prevue("endurance")
	var s := valeur_prevue("esprit")
	var pv := EtatHeros.coeurs_max * EtatHeros.PV_PAR_COEUR + Progression.bonus_pv_pour(e)   # Les cœurs + l'Endurance.
	if personne != "":                                           # Compagnon : sa vie sans équipement.
		var fiche: Dictionary = DonneesCompagnons.FICHES[personne]
		pv = int(fiche["pv"]) + Progression.bonus_pv_pour(e) - Progression.bonus_pv_pour(int(fiche["endurance"]))
	return "Vie %d PV · PM %d · Coups +%d · Sorts +%d · Défense %d / éléments %d · Vitesse %d · Critique +%d %%" % [
		pv, Progression.pm_max_pour(s), f, s, e, s, a, Progression.bonus_critique_pour(a)]


# Ajoute un point (en attente) à la stat choisie, s'il en reste.
func ajouter_point() -> void:
	if personne != "" and _est_auto():                           # Mode automatique : rien à ajouter.
		return
	if points_restants() <= 0:
		Sons.jouer_effet("menu_retour")                          # Plus de points : petit bruit « non ».
		return
	en_attente[Progression.STATS[choix]] += 1
	Sons.jouer_effet("menu_deplacer")
	remplir()


# Retire un point en attente de la stat choisie (jamais en dessous de sa vraie valeur).
func retirer_point() -> void:
	if personne != "" and _est_auto():                           # Mode automatique : rien à retirer.
		return
	var stat: String = Progression.STATS[choix]
	if en_attente[stat] <= 0:
		return
	en_attente[stat] -= 1
	Sons.jouer_effet("menu_deplacer")
	remplir()


# Valide les points en attente : ils deviennent vrais (Progression.repartir ou repartir_de).
func valider() -> void:
	if personne != "" and _est_auto():                           # Mode automatique : rien à valider.
		return
	if points_restants() == _points_disponibles():               # Rien en attente.
		return
	var ok := Progression.repartir(en_attente.duplicate()) if personne == "" else Progression.repartir_de(personne, en_attente.duplicate())
	if ok:
		for s in en_attente:
			en_attente[s] = 0
		_actualiser_compagnon(personne)                          # Met à jour la vie max sur la carte si besoin.
		Sons.jouer_effet("menu_valider")
	remplir()


# Ferme la fenêtre (garde les points en attente du héros si on change d'onglet, sinon les oublie) : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():
		return
	if GrandMenu.changement and personne == "":                  # Changement d'onglet sur le héros :
		_attente_gardee = en_attente.duplicate()                 #   garde les points en attente jusqu'au retour.
	else:                                                        # Compagnon ou fermeture complète :
		_attente_gardee.clear()                                  #   les points non validés sont oubliés.
	get_tree().paused = _pause_avant                             # Le jeu reprend.
	if not GrandMenu.changement:                                 # (pas de bruit en changeant d'onglet)
		Sons.jouer_effet("livre_fermer")
	ferme.emit()
	get_parent().remove_child(self)                              # Elle quitte l'écran tout de suite...
	queue_free()                                                 # ... et sera détruite.


func _process(delta: float) -> void:
	if _confirmation_reinit:                                     # Délai de 3 s pour confirmer « Tout réinitialiser ».
		_temps_confirmation -= delta
		if _temps_confirmation <= 0.0:
			_confirmation_reinit = false
			_temps_confirmation = 0.0
			remplir()
	GrandMenu.placer(self, cadre, 4.0, false)                    # Prend tout l'écran sous la bande d'onglets (réduit si besoin).


# Met à jour les polices quand la taille du texte des menus change.
func appliquer_taille() -> void:
	titre.add_theme_font_size_override("font_size", Reglages.police(10))
	for l in [ligne_niveau, texte_xp, texte_points, bouton_valider, bouton_fermer]:
		l.add_theme_font_size_override("font_size", Reglages.police(8))
	for i in Progression.STATS.size():                           # Les 4 cartes de stats.
		_noms_stats[i].add_theme_font_size_override("font_size", Reglages.police(8))
		valeurs[i].add_theme_font_size_override("font_size", Reglages.police(9))
		_gains[i].add_theme_font_size_override("font_size", Reglages.police(8))
		_boutons_moins[i].add_theme_font_size_override("font_size", Reglages.police(8))
		_boutons_plus[i].add_theme_font_size_override("font_size", Reglages.police(8))
	for t in _totaux:                                            # Les 8 lignes de totaux.
		t["nom"].add_theme_font_size_override("font_size", Reglages.police(7))
		t["valeur"].add_theme_font_size_override("font_size", Reglages.police(7))
	_explication.add_theme_font_size_override("normal_font_size", Reglages.police(8))
	_explication.add_theme_font_size_override("bold_font_size", Reglages.police(8))
	_explication.custom_minimum_size.y = roundi(Reglages.police(8) * 2.2)   # Place fixe de 2 lignes.
	var taille_pied := 6 if _colonne_equipe else 7
	pied.add_theme_font_size_override("font_size", Reglages.police(taille_pied))
	_pied_droite.add_theme_font_size_override("font_size", Reglages.police(taille_pied))
	if _bloc_points:                                             # Ligne Points (si équipe).
		_label_points_titre.add_theme_font_size_override("font_size", Reglages.police(7))
		_bouton_auto.add_theme_font_size_override("font_size", Reglages.police(7))
		_bouton_manuel.add_theme_font_size_override("font_size", Reglages.police(7))
		_bouton_reinit.add_theme_font_size_override("font_size", Reglages.police(7))
		_label_style.add_theme_font_size_override("font_size", Reglages.police(6))
	if _colonne_equipe:                                          # Colonne Équipe à gauche.
		_titre_equipe.add_theme_font_size_override("font_size", Reglages.police(8))
		for entree in _cartes_equipe:
			entree["nom"].add_theme_font_size_override("font_size", Reglages.police(7))
			entree["info"].add_theme_font_size_override("font_size", Reglages.police(5))
			if entree["lieu"] != null:
				entree["lieu"].add_theme_font_size_override("font_size", Reglages.police(5))
	GrandMenu.appliquer_taille(self)                             # Met à jour la bande d'onglets.
	remplir()


# Les touches : ↑ ↓ choisir, → +1, ← −1, E valider, C / Échap / Tab fermer.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo():
		return
	if GrandMenu.touche(self, event, GrandMenu.SYSTEME):         # Tab : fermer ; I, J : les autres onglets.
		return
	if event.is_action_pressed("stats") or event.is_action_pressed("menu") or event.is_action_pressed("annuler"):
		get_viewport().set_input_as_handled()                    # D'ABORD dire « touche utilisée »...
		fermer()                                                 # ... PUIS fermer.
		return
	if _zone_clavier == "equipe":                                # Dans la colonne Équipe à gauche :
		if event.is_action_pressed("haut"):
			_deplacer_equipe(-1)
		elif event.is_action_pressed("bas"):
			_deplacer_equipe(1)
		elif event.is_action_pressed("droite") or event.is_action_pressed("interagir"):
			_zone_clavier = "stats"
			remplir()
		else:
			return
	elif _zone_clavier == "points":                              # Sur la ligne « Points : automatiques / à la main » :
		if event.is_action_pressed("haut"):
			_zone_clavier = "equipe"
			remplir()
		elif event.is_action_pressed("bas"):
			_zone_clavier = "stats"
			choix = 0
			remplir()
		elif event.is_action_pressed("gauche"):
			if _focus_points == 1:
				_focus_points = 0
				remplir()
			else:
				_regler_auto(true)
		elif event.is_action_pressed("droite"):
			if _focus_points == 0:
				if _est_auto():
					_regler_auto(false)
				elif not _bouton_reinit.disabled:
					_focus_points = 1
					remplir()
		elif event.is_action_pressed("interagir"):
			if _focus_points == 1:
				_sur_clic_reinit()
			else:
				valider()
		else:
			return
	else:                                                        # Sur les 4 cartes de stats :
		if event.is_action_pressed("haut"):
			if choix > 0:
				choix -= 1
			elif personne != "":
				_zone_clavier = "points"
				_focus_points = 0
			elif _cartes_equipe.size() > 1:
				_zone_clavier = "equipe"
			else:
				choix = 3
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
		else:
			return
	get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if get_tree() and get_tree().paused and not _pause_avant:   # (Sécurité : jamais de jeu bloqué en pause.)
		get_tree().paused = false
