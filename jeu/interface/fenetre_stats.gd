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
var en_attente := {"force": 0, "agilite": 0, "endurance": 0, "esprit": 0}   # Les points ajoutés, pas encore validés.
static var _attente_gardee: Dictionary = {}   # Les points en attente conservés lors d'un changement d'onglet.
var choix := 0                     # La stat choisie (0 à 3).
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?

var cadre: PanelContainer          # La fenêtre sombre.
var titre: Label                   # Le titre.
var _traits_titre: Array = []      # Les deux traits fins de part et d'autre du titre.
var ligne_niveau: Label            # « Niveau 1 ».
var barre_xp: ProgressBar          # La longue barre d'XP.
var texte_xp: Label                # « XP 12 / 20 ».
var _pastille: PanelContainer      # La pastille pleine des points à répartir.
var texte_points: Label            # « 2 points à répartir ».
var lignes: Array = []             # Les 4 cartes de stats (PanelContainer).
var _noms_stats: Array = []        # Les 4 noms de stats (Label).
var valeurs: Array = []            # Les 4 valeurs actuelles (Label).
var _gains: Array = []             # Les 4 textes « (+1) » en vert (Label).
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
	GrandMenu.ajouter_bande.call_deferred(self, GrandMenu.SYSTEME)   # L'onglet « Système » du grand menu (Tab).
	var fond := ColorRect.new()                                  # Le voile sombre derrière.
	fond.color = StyleMenu.VOILE                                 # Même voile que les autres écrans.
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # La fenêtre principale.
	add_child(cadre)
	var colonne := VBoxContainer.new()                           # Tout, de haut en bas.
	colonne.add_theme_constant_override("separation", 3)
	cadre.add_child(colonne)
	_construire_titre(colonne)                                   # Le titre entre deux traits fins.
	_construire_entete_xp(colonne)                               # Niveau, longue barre d'XP, texte XP et pastille.
	_construire_corps(colonne)                                   # Les 4 cartes à gauche, les 8 totaux à droite.
	_construire_bas(colonne)                                     # Explication, boutons et aides clavier.
	if GrandMenu.changement and not _attente_gardee.is_empty():   # Retour sur Système depuis un autre onglet :
		var deja := 0                                            #   compte les points gardés pour ne pas dépasser le total disponible.
		for s in Progression.STATS:                              #   parcourt chaque statistique.
			var n := clampi(int(_attente_gardee.get(s, 0)), 0, maxi(0, Progression.points - deja))   # Borne au maximum possible.
			en_attente[s] = n                                    #   restaure les points en attente.
			deja += n                                            #   ajoute au total restauré.
	_attente_gardee.clear()                                      # Consomme la sauvegarde dans tous les cas.
	remplir()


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
	gauche.add_theme_constant_override("separation", 4)
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauche.size_flags_stretch_ratio = 1.15
	corps.add_child(gauche)
	for i in Progression.STATS.size():                           # Une carte par stat.
		gauche.add_child(_ligne_stat(i))
	var droite := PanelContainer.new()                           # Une carte unique à droite pour les 8 totaux.
	droite.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.CASE, StyleMenu.BORD, 1, 5.0))
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	droite.size_flags_stretch_ratio = 1.0
	corps.add_child(droite)
	var liste_totaux := VBoxContainer.new()                      # Les 8 totaux, un par ligne.
	liste_totaux.add_theme_constant_override("separation", 1)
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
	p.mouse_entered.connect(func(): choix = i; remplir())        # Survol : cette carte devient le choix.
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
	rang.add_child(_bouton_carre("−", func(): choix = i; retirer_point()))   # Retirer un point.
	rang.add_child(_bouton_carre("+", func(): choix = i; ajouter_point()))   # Ajouter un point.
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
	_totaux.append({"barre_gain": barre_gain, "barre_base": barre_base, "valeur": val})
	return rang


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
	_explication.custom_minimum_size.y = roundi(Reglages.police(8) * 2.5)   # Place fixe de 2 lignes.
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
	pied = StyleMenu.texte("↑ ↓ : choisir · ← → : enlever, ajouter", 7, StyleMenu.TEXTE_PALE)
	touches.add_child(pied)
	_pied_droite = StyleMenu.texte("E : valider · Maj+Tab : onglet suivant · Tab : fermer", 7, StyleMenu.TEXTE_PALE)   # Aide clavier à droite.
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
	StyleMenu.habiller_bouton(b, 4.0)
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


# Met à jour la fenêtre : couleurs du palier, XP, pastille, 4 stats, 8 totaux, explication, boutons.
func remplir() -> void:
	var c_sys := couleur_du_niveau(Progression.niveau)           # La couleur du Système pour ce niveau.
	var style_cadre := StyleMenu.fenetre(11.0)                   # Le cadre : fond StyleMenu, bord + lueur du Système.
	style_cadre.border_color = c_sys.darkened(0.1)
	style_cadre.shadow_color = Color(c_sys, 0.35)
	style_cadre.shadow_size = 6
	cadre.add_theme_stylebox_override("panel", style_cadre)
	titre.add_theme_color_override("font_color", c_sys)          # Titre et traits assortis.
	for ligne_trait in _traits_titre:
		ligne_trait.color = c_sys.darkened(0.2)
	ligne_niveau.text = "Niveau %d" % Progression.niveau         # Niveau et XP.
	ligne_niveau.add_theme_color_override("font_color", c_sys)
	if Progression.niveau >= Progression.NIVEAU_MAX:               # Au niveau maximum : texte dédié et barre pleine.
		texte_xp.text = "Niveau maximum"
		barre_xp.max_value = 1
		barre_xp.value = 1
	else:
		var marche := Progression.xp_pour_niveau(Progression.niveau)
		texte_xp.text = "XP %d / %d" % [Progression.xp, marche]
		barre_xp.max_value = marche
		barre_xp.value = Progression.xp
	barre_xp.add_theme_stylebox_override("background", StyleMenu.barre(StyleMenu.NOIR, false))
	barre_xp.add_theme_stylebox_override("fill", StyleMenu.barre(c_sys, true))
	var restants := points_restants()                            # La pastille : cachée à 0 sans déplacer le reste.
	_pastille.add_theme_stylebox_override("panel", StyleMenu.boite(c_sys, c_sys, 1, 3.0))
	texte_points.text = "%d point à répartir" % restants if restants == 1 else "%d points à répartir" % restants
	_pastille.modulate.a = 1.0 if restants > 0 else 0.0
	for i in Progression.STATS.size():                           # Les 4 cartes de stats.
		var stat: String = Progression.STATS[i]
		var plus := int(en_attente[stat])
		_noms_stats[i].add_theme_color_override("font_color", c_sys)
		valeurs[i].text = str(Progression.valeur(stat))
		_gains[i].text = "(+%d)" % plus if plus > 0 else ""      # En vert si en attente.
		var choisie := i == choix
		var s_carte := StyleMenu.boite(StyleMenu.CASE_VIVE if choisie else StyleMenu.CASE, c_sys if choisie else StyleMenu.BORD, 1, 4.0)
		if choisie:
			s_carte.shadow_color = Color(c_sys, 0.25)
			s_carte.shadow_size = 3
		lignes[i].add_theme_stylebox_override("panel", s_carte)
	_remplir_totaux(c_sys)                                       # Les 8 totaux et leurs barres.
	var stat_choisie: String = Progression.STATS[choix]          # Explication de la stat choisie.
	_explication.text = "[color=#%s]%s :[/color] %s" % [c_sys.to_html(false), Progression.NOMS[stat_choisie], Progression.EFFETS[stat_choisie]]
	bouton_valider.disabled = restants == Progression.points     # Actif seulement s'il y a des points en attente.


# Met à jour les 8 lignes de totaux (barres et valeurs, part gagnée en vert).
func _remplir_totaux(c_sys: Color) -> void:
	var f0 := Progression.valeur("force")                        # Valeurs actuelles.
	var a0 := Progression.valeur("agilite")
	var e0 := Progression.valeur("endurance")
	var s0 := Progression.valeur("esprit")
	var f1 := valeur_prevue("force")                             # Valeurs avec les points en attente.
	var a1 := valeur_prevue("agilite")
	var e1 := valeur_prevue("endurance")
	var s1 := valeur_prevue("esprit")
	var pv_base := EtatHeros.coeurs_max * EtatHeros.PV_PAR_COEUR
	var maxs := maximums_du_palier(Progression.niveau, pv_base)    # Maximums adaptés au palier de 25 niveaux.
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


# Ferme la fenêtre (garde les points en attente si on change d'onglet, sinon les oublie) : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():
		return
	if GrandMenu.changement:                                     # Si on change d'onglet dans le grand menu :
		_attente_gardee = en_attente.duplicate()                 #   garde les points en attente jusqu'au retour.
	else:                                                        # Sinon (fermeture complète du menu) :
		_attente_gardee.clear()                                  #   les points non validés sont oubliés.
	get_tree().paused = _pause_avant                             # Le jeu reprend.
	if not GrandMenu.changement:                                 # (pas de bruit en changeant d'onglet)
		Sons.jouer_effet("livre_fermer")
	ferme.emit()
	get_parent().remove_child(self)                              # Elle quitte l'écran tout de suite...
	queue_free()                                                 # ... et sera détruite.


func _process(_delta: float) -> void:
	var zone := GrandMenu.zone_libre(self)                       # L'écran, moins la bande d'onglets du grand menu.
	cadre.size = (zone.size - Vector2(8, 8)).floor()             # Prend tout l'écran sous la bande d'onglets.
	cadre.position = (zone.position + (zone.size - cadre.size) / 2.0).floor()   # Centrée dans la place libre.
	GrandMenu.coller_bande(self, cadre)                          # Les onglets collés sur son bord haut.


# Les touches : ↑ ↓ choisir, → +1, ← −1, E valider, C / Échap / Tab fermer.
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
	elif GrandMenu.touche(self, event, GrandMenu.SYSTEME):         # Tab : fermer ; I, J : les autres onglets.
		return
	elif event.is_action_pressed("stats") or event.is_action_pressed("menu") or event.is_action_pressed("annuler"):
		get_viewport().set_input_as_handled()                    # D'ABORD dire « touche utilisée »...
		fermer()                                                 # ... PUIS fermer.
		return
	else:
		return
	get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if get_tree() and get_tree().paused and not _pause_avant:   # (Sécurité : jamais de jeu bloqué en pause.)
		get_tree().paused = false
