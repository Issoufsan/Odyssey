# fenetre_victoire.gd : LA FENÊTRE DE VICTOIRE d'un combat (choix B d'Issouf, 16/12) : une fiche par personnage
# (portrait, niveau, barre d'XP qui se remplit), puis le butin en cases dessous.
# combat.gd lui donne tout ; elle ne fait qu'afficher (aucun gain n'est donné ici).

class_name FenetreVictoire   # Utilisable partout sous le nom « FenetreVictoire ».
extends Panel                # Taille fixe (ne s'étire jamais selon son contenu).

const BLEU_XP := Color("7fb8ff")                              # Le bleu de l'XP gagnée sans montée de niveau.
const LARGEUR_FENETRE := 580                                   # Largeur fixe de la fenêtre (maquette x 2/3).
const HAUTEUR_FENETRE := 330                                   # Hauteur fixe de la fenêtre (maquette x 2/3).
const TAILLE_PORTRAIT := 48                                    # Côté de la case portrait (72 x 2/3).
const TAILLE_ICONE := 24                                       # Côté d'une icône de butin (36 x 2/3).
const HAUTEUR_DEFILEMENT := 78                                 # Hauteur fixe de la zone de butin quand elle défile (> 6 cases).

# Les progrès de chaque personnage : {"qui": "" ou "Lysa", "niveau_avant", "xp_avant", "niveau", "xp"} (voir Progression.progres).
var progres: Array = []
var xp := 0                  # L'XP gagnée par chacun.
var pieces := 0              # Les pièces gagnées.
var objets := {}             # Le butin : {"potion_soin": 1}.
var perdus := {}             # Ce qui n'a pas tenu dans le sac.
var _barres_a_animer: Array = []                               # Les barres d'XP à remplir en 1 seconde dès l'entrée dans l'arbre.


# Fabrique la fenêtre (combat.gd l'ajoute à l'écran).
static func creer(p_progres: Array, p_xp: int, p_pieces: int, p_objets: Dictionary, p_perdus := {}) -> FenetreVictoire:
	var f := FenetreVictoire.new()
	f.name = "Victoire"                                          # (Pour les tests.)
	f.progres = p_progres
	f.xp = p_xp
	f.pieces = p_pieces
	f.objets = p_objets
	f.perdus = p_perdus
	f._construire()
	return f


# Lance le remplissage animé des barres d'XP quand la fenêtre entre à l'écran.
func _ready() -> void:
	if _barres_a_animer.is_empty():                              # Rien à animer : on sort tout de suite.
		return
	var tw := create_tween().set_parallel(true)                  # Toutes les barres glissent ensemble en 1 seconde.
	for entree in _barres_a_animer:                              # Chaque barre rejoint son niveau d'arrivée.
		tw.tween_property(entree["barre"], "anchor_right", entree["cible"], 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# Texte qui suit le réglage des menus sans dépasser un plafond (la fenêtre garde sa taille fixe).
static func _texte(contenu: String, base: int, maxi_permis: int, couleur := StyleMenu.TEXTE) -> Label:
	var l := Label.new()
	l.text = contenu
	l.add_theme_font_size_override("font_size", mini(Reglages.police(base), maxi_permis))
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Construit toute la fenêtre de victoire (en-tête, fiches d'équipe, butin, touche de sortie).
func _construire() -> void:
	custom_minimum_size = Vector2(LARGEUR_FENETRE, HAUTEUR_FENETRE)   # Taille fixe de la fenêtre.
	size = custom_minimum_size
	clip_contents = true                                         # Rien ne déborde jamais hors du cadre.
	add_theme_stylebox_override("panel", StyleMenu.fenetre(15.0))   # Fond sombre et bord doré communs.
	var marge := MarginContainer.new()                           # Marges intérieures fixes (15 px de chaque côté).
	marge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for cote in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		marge.add_theme_constant_override(cote, 15)
	add_child(marge)
	var colonne := VBoxContainer.new()                           # Tout s'empile de haut en bas.
	colonne.add_theme_constant_override("separation", 4)       # Espace régulier entre les parties.
	marge.add_child(colonne)                                     # On pose la colonne dans la marge.
	colonne.add_child(_ligne_haut())                             # 1. Titre doré et XP gagnée.
	colonne.add_child(_grille_fiches())                          # 2. Une fiche par personnage, côte à côte.
	colonne.add_child(_texte("Butin", 9, 11, StyleMenu.OR))      # 3. Titre du butin en doré.
	colonne.add_child(_zone_butin())                             # Les cases de pièces et d'objets.
	if not perdus.is_empty():                                    # Si le sac était plein : prévenir le joueur.
		var alerte := _texte("Sac plein : une partie du butin est restée au sol.", 7, 9, StyleMenu.ROUGE)
		alerte.custom_minimum_size.x = LARGEUR_FENETRE - 50    # Empêche le calcul de hauteur sur 1 caractère.
		alerte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART    # Passe à la ligne sans jamais couper le texte.
		colonne.add_child(alerte)                                # Affiche l'avertissement en rouge.
	var ressort := Control.new()                                 # Pousse la touche tout en bas.
	ressort.size_flags_vertical = Control.SIZE_EXPAND_FILL       # Prend la place restante.
	colonne.add_child(ressort)                                   # Ajoute le ressort.
	var bas := _texte("E : continuer", 8, 10, StyleMenu.TEXTE_PALE)   # Indication de sortie.
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT        # Collée en bas à droite.
	colonne.add_child(bas)                                       # Pose la ligne du bas.


# La ligne du haut : titre doré à gauche, gains d'XP à droite.
func _ligne_haut() -> HBoxContainer:
	var ligne := HBoxContainer.new()                             # Aligne le titre et les gains.
	ligne.add_child(_texte("ᛟ  VICTOIRE !  ᛟ", 11, 14, StyleMenu.OR))   # Titre principal en doré.
	var espace := Control.new()                                  # Pousse les gains à droite.
	espace.size_flags_horizontal = Control.SIZE_EXPAND_FILL      # Prend toute la largeur libre.
	ligne.add_child(espace)                                      # Ajoute l'espace.
	var gains := _texte("+%d XP pour chacun" % xp, 8, 11, StyleMenu.OR)   # Gain d'XP commun.
	gains.name = "Gains"                                         # (Pour les tests.)
	ligne.add_child(gains)                                       # Pose le texte des gains.
	return ligne                                                 # Renvoie la ligne prête.


# Les fiches des personnages, côte à côte et de même largeur.
func _grille_fiches() -> HBoxContainer:
	var rangee := HBoxContainer.new()                            # Place les fiches sur une ligne.
	rangee.add_theme_constant_override("separation", 8)        # Espace entre deux fiches.
	for p in progres:                                            # Une fiche par allié présent.
		rangee.add_child(_fiche_personne(p))                     # Ajoute la fiche construite.
	return rangee                                                # Renvoie la rangée.


# Une fiche de personnage : portrait, nom, niveau, pastille ou XP, barre animée et compteurs.
func _fiche_personne(p: Dictionary) -> PanelContainer:
	var qui: String = str(p.get("qui", ""))                      # "" = le héros, sinon le nom du compagnon.
	var est_invite := bool(p.get("invite", false))               # Vrai si le compagnon est un invité (pas d'XP).
	var niveau_avant: int = int(p.get("niveau_avant", 1))        # Niveau avant le combat.
	var xp_avant: int = int(p.get("xp_avant", 0))                # XP dans ce niveau avant le combat.
	var niveau: int = int(p.get("niveau", niveau_avant))         # Niveau après le combat.
	var xp_apres: int = int(p.get("xp", xp_avant))               # XP dans le niveau après le combat.
	var monte := not est_invite and niveau > niveau_avant        # Vrai si le personnage a gagné au moins un niveau.
	var fiche := PanelContainer.new()                            # Le cadre de la fiche.
	fiche.size_flags_horizontal = Control.SIZE_EXPAND_FILL       # Même largeur pour 1, 2 ou 3 fiches.
	fiche.add_theme_stylebox_override("panel", StyleMenu.carte(monte, monte, 6.0))   # Bord doré s'il monte, discret sinon.
	var ligne := HBoxContainer.new()                             # Portrait à gauche, infos à droite.
	ligne.add_theme_constant_override("separation", 8)         # Espace entre portrait et texte.
	fiche.add_child(ligne)                                       # Pose la ligne dans la fiche.
	ligne.add_child(_cadre_portrait(qui))                        # Ajoute la case du portrait.
	var infos := VBoxContainer.new()                             # Colonne d'informations à droite.
	infos.size_flags_horizontal = Control.SIZE_EXPAND_FILL       # Prend toute la largeur restante.
	infos.size_flags_vertical = Control.SIZE_SHRINK_CENTER       # Centrée verticalement face au portrait.
	infos.add_theme_constant_override("separation", 2)         # Serre proprement les lignes.
	ligne.add_child(infos)                                       # Ajoute la colonne d'infos.
	infos.add_child(_entete_fiche(qui, niveau_avant, niveau, monte))   # Nom et niveau.
	if est_invite:                                               # Invité : pas de barre ni de gain d'XP, juste sa vie et son niveau.
		infos.add_child(_vie_invite(qui, p))                     # Affiche sa vie actuelle et maximale.
	else:                                                        # Permanent ou héros : XP, barre animée et compteurs.
		infos.add_child(_statut_fiche(qui, niveau - niveau_avant, monte))   # Pastille dorée ou XP gagnés.
		infos.add_child(_barre_xp(niveau_avant, xp_avant, niveau, xp_apres, monte))   # Barre d'XP animée.
		infos.add_child(_pied_fiche(niveau_avant, xp_avant, niveau, xp_apres, monte))   # Compteurs Avant / Après.
	return fiche                                                 # Renvoie la fiche complète.


# La vie d'un compagnon invité sur sa fiche de victoire (sans barre d'XP).
func _vie_invite(qui: String, p: Dictionary) -> Label:
	var comb := Equipe.combattant(qui)                           # Stats de combat du compagnon pour connaître son maximum.
	var pv_max: int = int(p.get("pv_max", comb.pv_max))          # Vie maximale (fournie ou calculée).
	var pv: int = int(p.get("pv", Equipe.etats.get(qui, {}).get("pv", pv_max)))   # Vie mémorisée ou pleine.
	var arbre := Engine.get_main_loop() as SceneTree             # Cherche la scène active pour lire la vie en jeu.
	var monde := arbre.get_first_node_in_group("monde") if arbre else null   # Le monde s'il existe.
	if monde and monde.get("zone"):                              # Si une zone est chargée, lit la vie réelle du compagnon.
		for c in Equipe.compagnons(monde.zone):                  # Parcourt les compagnons présents.
			if c.nom_compagnon == qui:                           # C'est notre invité :
				pv = c.pv                                        #   sa vie actuelle,
				pv_max = c.pv_max                                #   sa vie maximale.
				break
	return _texte("Vie : %d / %d" % [pv, pv_max], 7, 9, StyleMenu.TEXTE_PALE)   # Texte discret aligné sous le nom.


# Le portrait du personnage dans une case sombre (même dessin que dans l'inventaire).
func _cadre_portrait(qui: String) -> PanelContainer:
	var cadre := PanelContainer.new()                            # La case carrée du portrait.
	cadre.custom_minimum_size = Vector2(TAILLE_PORTRAIT, TAILLE_PORTRAIT)   # Taille fixe 48x48.
	cadre.size_flags_vertical = Control.SIZE_SHRINK_CENTER       # Centrée verticalement dans la fiche.
	cadre.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.NOIR, StyleMenu.BORD, 1, 0.0))   # Fond noir, bord discret.
	var zone := Control.new()                                    # Zone qui découpe ce qui dépasse.
	zone.custom_minimum_size = Vector2(TAILLE_PORTRAIT, TAILLE_PORTRAIT)   # Même taille que le cadre.
	zone.clip_contents = true                                    # Ne déborde jamais de la case.
	cadre.add_child(zone)                                        # Pose la zone dans le cadre.
	var apparence := _nouvelle_apparence(qui)                    # Crée l'apparence du héros ou du compagnon.
	zone.add_child(apparence)                                    # Pose le personnage dans la case.
	apparence.position = Vector2(TAILLE_PORTRAIT / 2.0, TAILLE_PORTRAIT - 10.0)   # Pieds près du bas, centré.
	return cadre                                                 # Renvoie le cadre prêt.


# Dessine le héros (avec son équipement) ou un compagnon de face, immobile (comme FenetreInventaire).
func _nouvelle_apparence(qui: String) -> Apparence:
	var arbre := Engine.get_main_loop() as SceneTree         # Cherche la scène active même avant add_child.
	var monde := arbre.get_first_node_in_group("monde") if arbre else null   # Le monde s'il existe.
	var heros: Node = monde.get("heros") if monde else null  # Le nœud du héros.
	return Equipe.apparence_de(qui, heros)                   # Utilise la fabrique commune de l'équipe.


# Première ligne de la fiche : nom à gauche, niveau à droite.
func _entete_fiche(qui: String, niveau_avant: int, niveau: int, monte: bool) -> HBoxContainer:
	var ligne := HBoxContainer.new()                             # Aligne nom et niveau.
	var nom := _texte(Equipe.nom(qui), 9, 11, StyleMenu.TEXTE)   # « Héros » ou nom du compagnon.
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL         # Laisse le niveau collé à droite.
	nom.clip_text = true                                         # Un nom long ne pousse pas la fiche.
	ligne.add_child(nom)                                         # Pose le nom.
	var txt_nv := "Nv %d → %d" % [niveau_avant, niveau] if monte else "Nv %d" % niveau   # Flèche si montée.
	var couleur_nv := StyleMenu.OR if monte else StyleMenu.PALE   # Doré si montée, pâle sinon.
	ligne.add_child(_texte(txt_nv, 8, 10, couleur_nv))           # Pose le niveau.
	return ligne                                                 # Renvoie l'en-tête.


# Deuxième ligne : pastille pleine dorée si montée de niveau, sinon « +X XP gagnés » en bleu.
func _statut_fiche(qui: String, niveaux_gagnes: int, monte: bool) -> Control:
	if not monte:                                                # Pas de niveau gagné : texte bleu simple.
		return _texte("+%d XP gagnés" % xp, 7, 9, BLEU_XP)       # Couleur demandée (7fb8ff).
	var pastille := PanelContainer.new()                         # Pastille pleine dorée.
	pastille.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # Ne s'étire pas inutilement.
	var style := StyleMenu.boite(StyleMenu.OR, StyleMenu.OR, 0, 2.0)   # Fond doré plein.
	style.content_margin_left = 5.0                              # Marge gauche confortable.
	style.content_margin_right = 5.0                             # Marge droite confortable.
	pastille.add_theme_stylebox_override("panel", style)         # Applique le style doré.
	var msg := "Niveau supérieur !"                              # Texte pour un compagnon.
	if qui == "":                                                # Pour le héros : indique les points gagnés.
		msg = "Niveau supérieur ! +%d points (touche C)" % (niveaux_gagnes * Progression.POINTS_PAR_NIVEAU)
	var label := _texte(msg, 6, 7 if progres.size() >= 3 else 8, StyleMenu.NOIR)   # Texte sombre lisible sur fond doré.
	label.custom_minimum_size.x = 180 if progres.size() <= 2 else 96   # Évite le repli à 1 caractère de large.
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART         # Passe à la ligne si 3 fiches ou Très grand.
	pastille.add_child(label)                                    # Pose le texte dans la pastille.
	return pastille                                              # Renvoie la pastille.


# La barre d'XP (nœud « BarreXP ») : part d'avant en pâle, part gagnée animée en 1 seconde.
func _barre_xp(niveau_avant: int, xp_avant: int, niveau: int, xp_apres: int, monte: bool) -> Control:
	var marche := float(maxi(1, Progression.xp_pour_niveau(niveau_avant)))   # XP du niveau de départ.
	var ratio_avant := clampf(float(xp_avant) / marche, 0.0, 1.0)   # Part déjà acquise avant le combat.
	var ratio_apres := 1.0 if monte else clampf(float(xp_apres) / marche, 0.0, 1.0)   # Part finale (100 % si montée).
	var barre := Control.new()                                   # Conteneur nommé « BarreXP ».
	barre.name = "BarreXP"                                       # (Pour les tests.)
	barre.custom_minimum_size = Vector2(0, 8)                    # Hauteur 8 px (12 x 2/3).
	barre.size_flags_horizontal = Control.SIZE_EXPAND_FILL       # Prend toute la largeur de la fiche.
	barre.clip_contents = true                                   # Garde les segments bien dans la barre.
	var fond := Panel.new()                                      # Le fond sombre de la barre.
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # Remplit toute la barre.
	fond.add_theme_stylebox_override("panel", StyleMenu.barre(StyleMenu.NOIR, false))   # Style commun de barre.
	barre.add_child(fond)                                        # Pose le fond.
	var part_avant := Panel.new()                                # Segment de l'XP d'avant.
	part_avant.anchor_top = 0.0                                  # Collé en haut.
	part_avant.anchor_bottom = 1.0                               # Collé en bas.
	part_avant.anchor_left = 0.0                                 # Part du bord gauche.
	part_avant.anchor_right = ratio_avant                        # S'arrête à l'XP d'avant.
	part_avant.add_theme_stylebox_override("panel", StyleMenu.barre(StyleMenu.PALE, true))   # Couleur pâle demandée.
	barre.add_child(part_avant)                                  # Pose la part d'avant.
	var part_gain := Panel.new()                                 # Segment de l'XP gagnée (animé).
	part_gain.anchor_top = 0.0                                   # Collé en haut.
	part_gain.anchor_bottom = 1.0                                # Collé en bas.
	part_gain.anchor_left = ratio_avant                          # Démarre juste après l'XP d'avant.
	part_gain.anchor_right = ratio_avant                         # Démarre à largeur 0 avant le tween.
	part_gain.add_theme_stylebox_override("panel", StyleMenu.barre(StyleMenu.OR if monte else BLEU_XP, true))   # Doré si montée, bleu sinon.
	barre.add_child(part_gain)                                   # Pose la part gagnée.
	_barres_a_animer.append({"barre": part_gain, "cible": ratio_apres})   # Programmée pour glisser en 1 s dans _ready().
	return barre                                                 # Renvoie la barre prête.


# Dernière ligne de la fiche : « Avant : ... » à gauche, « Après : ... XP » à droite (ou empilés à 3 fiches).
func _pied_fiche(niveau_avant: int, xp_avant: int, niveau: int, xp_apres: int, monte: bool) -> Control:
	var txt_avant := "Avant : %d / %d" % [xp_avant, Progression.xp_pour_niveau(niveau_avant)]   # XP avant.
	var txt_apres := "Après : %d / %d XP" % [xp_apres, Progression.xp_pour_niveau(niveau)]   # XP après.
	var couleur_apres := StyleMenu.OR if monte else StyleMenu.TEXTE_PALE   # Doré si niveau gagné.
	if progres.size() >= 3:                                      # À 3 fiches : empilés pour ne pas élargir la fiche.
		var pile := VBoxContainer.new()
		pile.add_theme_constant_override("separation", 0)
		pile.add_child(_texte(txt_avant, 7, 8, StyleMenu.TEXTE_PALE))
		pile.add_child(_texte(txt_apres, 7, 8, couleur_apres))
		return pile
	var ligne := HBoxContainer.new()                             # Aligne Avant et Après.
	var l_avant := _texte(txt_avant, 7, 9, StyleMenu.TEXTE_PALE)   # En texte secondaire.
	l_avant.size_flags_horizontal = Control.SIZE_EXPAND_FILL     # Pousse « Après » à droite.
	ligne.add_child(l_avant)                                     # Pose « Avant ».
	ligne.add_child(_texte(txt_apres, 7, 9, couleur_apres))      # Pose « Après ».
	return ligne                                                 # Renvoie la ligne du bas de fiche.


# La zone du butin : grille à 3 colonnes, défilante s'il y a plus de 6 cases.
func _zone_butin() -> Control:
	var nb_cases := (1 if pieces > 0 else 0) + objets.size()     # Nombre total de cases à afficher.
	if nb_cases == 0:                                            # Rien trouvé : message discret.
		return _texte("Aucun butin", 8, 10, StyleMenu.PALE)      # Évite un grand vide.
	var grille := GridContainer.new()                            # Grille de 3 cases par ligne.
	grille.columns = 3                                           # 3 par ligne comme la maquette.
	grille.size_flags_horizontal = Control.SIZE_EXPAND_FILL      # Occupe toute la largeur.
	grille.add_theme_constant_override("h_separation", 8)        # Espace horizontal entre cases.
	grille.add_theme_constant_override("v_separation", 6)        # Espace vertical entre lignes.
	if pieces > 0:                                               # Les pièces en première case si > 0.
		var nom_p := "+%d pièce%s" % [pieces, "s" if pieces > 1 else ""]   # Singulier ou pluriel.
		grille.add_child(_case_butin(CatalogueObjets.icone(Sac.PIECES), nom_p, "Bourse", StyleMenu.OR))   # Case dorée.
	for id in objets:                                            # Puis une case par objet trouvé.
		var q := int(objets[id])                                 # Quantité obtenue.
		grille.add_child(_case_butin(CatalogueObjets.icone(id), CatalogueObjets.nom(id, q), "Quantité : x%d" % q, StyleMenu.TEXTE))
	if nb_cases <= 6:                                            # Jusqu'à 6 cases : pas besoin de défilement.
		return grille                                            # Renvoie directement la grille.
	var defilant := ScrollContainer.new()                        # Au-delà de 6 cases : zone défilante.
	defilant.custom_minimum_size = Vector2(0, HAUTEUR_DEFILEMENT)   # Hauteur fixe pour 2 lignes visibles.
	defilant.size_flags_horizontal = Control.SIZE_EXPAND_FILL    # Toute la largeur de la fenêtre.
	defilant.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # Pas de barre horizontale.
	defilant.add_child(grille)                                   # Met la grille dedans.
	return defilant                                              # Renvoie la zone défilante.


# Une case de butin : icône à gauche, nom et sous-titre à droite.
func _case_butin(icone: Texture2D, titre: String, sous_titre: String, couleur_titre: Color) -> PanelContainer:
	var case := PanelContainer.new()                             # Le cadre de la case.
	case.size_flags_horizontal = Control.SIZE_EXPAND_FILL        # Chaque colonne a la même largeur.
	case.add_theme_stylebox_override("panel", StyleMenu.carte(false, false, 5.0))   # Style de case commun.
	var ligne := HBoxContainer.new()                             # Icône à gauche, textes à droite.
	ligne.add_theme_constant_override("separation", 6)         # Espace entre icône et texte.
	case.add_child(ligne)                                        # Pose la ligne dans la case.
	var img := TextureRect.new()                                 # L'icône de l'objet ou de la pièce.
	img.texture = icone                                          # Texture fournie par CatalogueObjets.
	img.custom_minimum_size = Vector2(TAILLE_ICONE, TAILLE_ICONE)   # Carré 24x24 (36 x 2/3).
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE             # Respecte la taille demandée.
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED   # Garde les proportions sans déformer.
	img.size_flags_vertical = Control.SIZE_SHRINK_CENTER         # Centrée verticalement.
	ligne.add_child(img)                                         # Pose l'icône.
	var col := VBoxContainer.new()                               # Titre puis sous-titre.
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL         # Prend la largeur libre de la case.
	col.size_flags_vertical = Control.SIZE_SHRINK_CENTER         # Centrée face à l'icône.
	col.add_theme_constant_override("separation", 0)           # Compact.
	ligne.add_child(col)                                         # Pose la colonne de texte.
	var l_titre := _texte(titre, 8, 10, couleur_titre)           # Nom de l'objet ou « +14 pièces ».
	l_titre.clip_text = true
	col.add_child(l_titre)                                       # Pose le titre.
	var l_sous := _texte(sous_titre, 7, 9, StyleMenu.TEXTE_PALE)
	l_sous.clip_text = true
	col.add_child(l_sous)                                        # « Quantité : x1 » ou « Bourse ».
	return case                                                  # Renvoie la case prête.
