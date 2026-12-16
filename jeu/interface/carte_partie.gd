# carte_partie.gd : une GRANDE CARTE de partie sauvegardée (ou d'emplacement vide) pour le menu de départ et le menu pause.
# Affiche en haut l'image du lieu avec l'équipe (héros + compagnons) et la pastille Jour/Nuit, et en bas le lieu, l'heure, la durée et la date.

class_name CartePartie   # Utilisable partout sous le nom « CartePartie ».
extends Button           # C'est un vrai bouton (cliquable, survolable, rangé dans menu.boutons).

const TAILLE_BASE := Vector2(165, 150)   # Taille d'une carte à l'écran du jeu (640 x 360).
const HAUTEUR_IMAGE_BASE := 94.0         # Hauteur de la fenêtre sur le lieu (en haut de la carte).
const TAILLE_DECOUPE := Vector2(220, 125)   # Portion découpée dans le plan de Valcreux.
const IMAGE_FOND := preload("res://assets/graphismes/menu/fond_menu_valcreux.png")   # L'image du monde réutilisée pour les lieux.
const ECART_EQUIPE := 36.0               # Espace horizontal entre deux personnages de l'équipe.

var emplacement := 1                     # Numéro de l'emplacement (1 à 3).
var page_menu := "charger"               # Page qui l'affiche ("charger", "nouvelle", "effacer", "sauvegarder").
var donnees := {}                        # Infos lues par Sauvegarde.infos(emplacement) ({} si vide).
var est_vide := true                     # Vrai si aucune sauvegarde n'existe dans cet emplacement.
var est_choisie := false                 # Vrai si le curseur du menu est sur cette carte.
var echelle := 1.0                       # Réduction éventuelle si le texte est très grand ou l'écran petit.

var _contenu: VBoxContainer              # La colonne principale (image en haut, infos en bas).
var _zone_image: Control                 # Le cadre de l'image du lieu et des personnages.
var _image_lieu: TextureRect             # Le décor découpé du lieu.
var _equipe_noeud: Node2D                # Le groupe des personnages (héros + compagnons).
var _voile_nuit: ColorRect               # Le voile bleu sombre quand la sauvegarde est de nuit.
var _pastille: PanelContainer            # La pastille « ☀ Jour » ou « ☾ Nuit » en haut à droite.
var _label_pastille: Label               # Le texte de la pastille.
var _label_lieu: Label                   # Le nom du lieu (et « (auto) » si sauvegarde auto).
var _label_details: Label                # « Jour X, HH:MM · X min de jeu ».
var _label_date: Label                   # « le JJ/MM/AAAA à HH:MM ».
var _label_vide: Label                   # « + Nouvelle partie » ou « Vide » si l'emplacement est vide.


# Initialise la carte pour un emplacement donné, avec les infos déjà lues.
func preparer(num: int, infos_partie: Dictionary, nom_page: String) -> void:
	emplacement = num                                                # Mémorise le numéro de la partie.
	donnees = infos_partie                                           # Mémorise les données de sauvegarde.
	page_menu = nom_page                                             # Mémorise la page en cours.
	est_vide = donnees.is_empty()                                    # Vide si aucune donnée n'est présente.
	focus_mode = Control.FOCUS_NONE                                  # Le menu gère lui-même le choix en cours.
	clip_contents = true                                             # Rien ne déborde hors de la carte.
	_construire()                                                    # Fabrique les éléments visuels de la carte.


# Construit l'intérieur de la carte (vide ou remplie).
func _construire() -> void:
	for enfant in get_children():                                    # Nettoie d'éventuels anciens enfants.
		enfant.queue_free()
	if est_vide:                                                     # Emplacement vide : texte centré et bord en pointillés.
		var texte_vide := "+ Nouvelle partie" if page_menu == "nouvelle" else "Vide"
		_label_vide = StyleMenu.texte(texte_vide, 9, StyleMenu.PALE) # Texte discret centré dans la carte.
		_label_vide.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label_vide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label_vide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(_label_vide)
		return
	_contenu = VBoxContainer.new()                                   # Carte remplie : image en haut, textes en bas.
	_contenu.set_anchors_preset(Control.PRESET_FULL_RECT)
	for cote in [SIDE_LEFT, SIDE_TOP]:                               # L'image laisse voir le bord de la carte (2 pixels).
		_contenu.set_offset(cote, 2.0)
	for cote in [SIDE_RIGHT, SIDE_BOTTOM]:
		_contenu.set_offset(cote, -2.0)
	_contenu.add_theme_constant_override("separation", 0)
	_contenu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_contenu)
	_construire_image()                                              # Fabrique la partie haute (lieu, équipe, jour/nuit).
	_construire_infos()                                              # Fabrique la partie basse (lieu, heure, date).


# Construit la partie haute : image du lieu, personnages de l'équipe, voile de nuit et pastille.
func _construire_image() -> void:
	_zone_image = Control.new()                                      # Zone rognée pour le décor et les personnages.
	_zone_image.clip_contents = true
	_zone_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zone_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contenu.add_child(_zone_image)
	_image_lieu = TextureRect.new()                                  # Le fond du lieu découpé dans Valcreux.
	_image_lieu.texture = _texture_du_lieu(str(donnees.get("zone", {}).get("nom", "")))
	_image_lieu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image_lieu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_image_lieu.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_image_lieu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_image_lieu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zone_image.add_child(_image_lieu)
	_equipe_noeud = Node2D.new()                                     # Conteneur des personnages de l'équipe.
	_zone_image.add_child(_equipe_noeud)
	_ajouter_equipe()                                                # Ajoute le héros et ses compagnons.
	var heure := float(donnees.get("horloge", {}).get("heure", 8.0)) # Heure sauvée dans la partie.
	var nuit := heure >= Horloge.DEBUT_NUIT or heure < Horloge.FIN_NUIT   # Vrai s'il fait nuit.
	if nuit:                                                         # De nuit : l'image et l'équipe sont assombries en bleu.
		_image_lieu.modulate = Horloge.ETAPES[0][1]                  # Teinte bleu nuit officielle de l'horloge.
		_equipe_noeud.modulate = Horloge.ETAPES[0][1]
		_voile_nuit = ColorRect.new()                                # Voile sombre léger par-dessus.
		_voile_nuit.color = Color(StyleMenu.NOIR, 0.25)
		_voile_nuit.set_anchors_preset(Control.PRESET_FULL_RECT)
		_voile_nuit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_zone_image.add_child(_voile_nuit)
	_pastille = PanelContainer.new()                                 # Pastille « ☀ Jour » ou « ☾ Nuit » en haut à droite.
	_pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pastille.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pastille.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_pastille.offset_left = -4.0
	_pastille.offset_right = -4.0
	_pastille.offset_top = 4.0
	_pastille.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.FOND, StyleMenu.BORD, 1, 2.0))
	_zone_image.add_child(_pastille)
	_label_pastille = StyleMenu.texte("☾ Nuit" if nuit else "☀ Jour", 7, StyleMenu.TEXTE)
	_pastille.add_child(_label_pastille)


# Ajoute le héros (avec son apparence sauvée) et les éventuels compagnons dans _equipe_noeud.
func _ajouter_equipe() -> void:
	var personnages: Array[Apparence] = []                           # Liste des apparences à afficher.
	var app_heros := Apparence.new()                                 # Le héros :
	var look = Sauvegarde.apparence_de(donnees)                      # Son look sauvé dans cette partie.
	if look is ApparenceHeros:                                       # Look du créateur :
		app_heros.charger_heros(look)
	elif look is String and look != "":                              # Dossier de calques :
		app_heros.charger(look)
	else:                                                            # Repli par défaut :
		app_heros.charger_heros(ApparenceHeros.par_defaut())
	app_heros.arreter(Vector2i.DOWN)                                 # Tourné de face, immobile.
	personnages.append(app_heros)
	var prog: Dictionary = donnees.get("etat_heros", {}).get("systemes", {}).get("Progression", {})
	var amis: Dictionary = prog.get("compagnons", {})                # Compagnons enregistrés dans la partie.
	for nom in amis:                                                 # Ajoute jusqu'à 2 compagnons connus.
		if personnages.size() >= Equipe.TAILLE:
			break
		if DonneesCompagnons.FICHES.has(nom):
			var app_comp := Apparence.new()
			app_comp.charger(str(DonneesCompagnons.FICHES[nom]["dossier"]))
			app_comp.arreter(Vector2i.DOWN)
			personnages.append(app_comp)
	for p in personnages:                                            # Ajoute chaque personnage au conteneur.
		_equipe_noeud.add_child(p)


# Construit la partie basse : lieu, jour/heure/durée et date réelle.
func _construire_infos() -> void:
	var marge := MarginContainer.new()                               # Marges intérieures du bloc d'infos.
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marge.size_flags_vertical = Control.SIZE_EXPAND_FILL
	marge.add_theme_constant_override("margin_left", 6)
	marge.add_theme_constant_override("margin_right", 6)
	marge.add_theme_constant_override("margin_top", 4)
	marge.add_theme_constant_override("margin_bottom", 4)
	_contenu.add_child(marge)
	var pile := VBoxContainer.new()                                  # Les 3 lignes l'une sous l'autre.
	pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pile.add_theme_constant_override("separation", 1)
	marge.add_child(pile)
	var lieu := str(donnees.get("zone", {}).get("nom", ""))          # Nom du lieu...
	var auto_ := " (auto)" if str(donnees.get("raison", "")) in ["zone", "boss", "debut"] else ""
	_label_lieu = StyleMenu.texte((lieu if lieu != "" else "?") + auto_, 10, StyleMenu.TEXTE)
	_label_lieu.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile.add_child(_label_lieu)
	var h: Dictionary = donnees.get("horloge", {})                   # Jour, heure et durée de jeu :
	var heure := float(h.get("heure", 0.0))
	var quand := "Jour %d, %02d:%02d" % [int(h.get("jour", 1)), int(heure), int(fmod(heure, 1.0) * 60.0)]
	var duree := MenuDepart.texte_duree(float(donnees.get("duree_jeu", 0.0)))
	_label_details = StyleMenu.texte("%s · %s de jeu" % [quand, duree], 7, StyleMenu.TEXTE_PALE)
	_label_details.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile.add_child(_label_details)
	var date := MenuDepart.texte_date(str(donnees.get("date_texte", "")))   # Date réelle de la sauvegarde :
	_label_date = StyleMenu.texte(date, 7, StyleMenu.TEXTE_PALE)
	_label_date.visible = date != ""
	_label_date.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile.add_child(_label_date)


# Choisit une découpe différente de l'image de Valcreux selon le nom du lieu.
func _texture_du_lieu(nom_lieu: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()                                  # Portion de l'image de fond.
	atlas.atlas = IMAGE_FOND
	var taille := IMAGE_FOND.get_size()                              # Taille totale de l'image.
	var decoupe := TAILLE_DECOUPE.min(taille)                        # Taille de la fenêtre découpée.
	var libre := (taille - decoupe).max(Vector2.ZERO)                # Marge disponible pour décaler.
	var cle := nom_lieu.to_lower()                                   # Identifie le lieu...
	var pos := Vector2(0.45, 0.35)                                   # Position par défaut (centre du village).
	if "lisi" in cle or "chêne" in cle or "chene" in cle or "forêt" in cle or "foret" in cle:
		pos = Vector2(0.1, 0.15)                                     # Coin boisé.
	elif "champ" in cle or "moulin" in cle or "rivi" in cle:
		pos = Vector2(0.75, 0.65)                                    # Près de l'eau et des champs.
	elif "donjon" in cle or "crypte" in cle or "grotte" in cle:
		pos = Vector2(0.85, 0.1)                                     # Coin sombre.
	elif "maison" in cle or "auberge" in cle or "boutique" in cle:
		pos = Vector2(0.35, 0.55)                                    # Près des maisons.
	elif cle != "":                                                  # Autre lieu : position stable d'après son nom.
		var h := absi(cle.hash())
		pos = Vector2(float(h % 100) / 100.0, float((h / 100) % 100) / 100.0)
	atlas.region = Rect2((libre * pos).floor(), decoupe)             # Découpe finale.
	return atlas


# Met à jour les tailles (d'après le réglage texte et l'ajustement du menu) et l'aspect choisi/non choisi.
func appliquer_style(choisie: bool, facteur: float) -> void:
	est_choisie = choisie                                            # Mémorise si la carte est sélectionnée.
	echelle = facteur                                                # Mémorise le facteur d'échelle.
	custom_minimum_size = (TAILLE_BASE * echelle).round()            # Taille fixe de la carte (rien ne bouge).
	if est_vide:                                                     # Emplacement vide : voile sombre (le texte reste lisible) et pointillés.
		var vide_style := StyleMenu.boite(Color(StyleMenu.NOIR, 0.55), Color(0, 0, 0, 0), 0, 4.0)
		for etat in ["normal", "hover", "pressed", "disabled"]:
			add_theme_stylebox_override(etat, vide_style)
		var couleur_vide := StyleMenu.ETEINT if disabled else (StyleMenu.OR if choisie else StyleMenu.PALE)
		_label_vide.add_theme_font_size_override("font_size", maxi(6, roundi(Reglages.police(9) * echelle)))
		_label_vide.add_theme_color_override("font_color", couleur_vide)
		queue_redraw()                                               # Redessine les pointillés avec la bonne couleur.
		return
	var fond_carte := StyleMenu.carte(choisie, choisie, 1.0)         # Carte remplie : style du sac (lueur dorée si choisie).
	for etat in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(etat, fond_carte)
	_zone_image.custom_minimum_size.y = roundi(HAUTEUR_IMAGE_BASE * echelle)
	_placer_equipe()                                                 # Replace l'équipe à la bonne échelle.
	_label_pastille.add_theme_font_size_override("font_size", maxi(6, roundi(Reglages.police(7) * echelle)))
	_label_lieu.add_theme_font_size_override("font_size", maxi(6, roundi(Reglages.police(10) * echelle)))
	_label_lieu.add_theme_color_override("font_color", StyleMenu.OR if choisie else StyleMenu.TEXTE)
	_label_details.add_theme_font_size_override("font_size", maxi(6, roundi(Reglages.police(7) * echelle)))
	_label_date.add_theme_font_size_override("font_size", maxi(6, roundi(Reglages.police(7) * echelle)))
	custom_minimum_size.y = maxf(custom_minimum_size.y, _contenu.get_combined_minimum_size().y + 4.0)   # Texte agrandi : la carte grandit, la date n'est jamais coupée.


# Place et centre les personnages de l'équipe en bas de la zone d'image.
func _placer_equipe() -> void:
	var n := _equipe_noeud.get_child_count()                         # Nombre de personnages (1 à 3).
	if n == 0:
		return
	var largeur := TAILLE_BASE.x * echelle                           # Largeur de la carte.
	var hauteur := HAUTEUR_IMAGE_BASE * echelle                      # Hauteur de la zone d'image.
	var ecart := ECART_EQUIPE * echelle                              # Espace entre deux personnages.
	var depart := (largeur - float(n - 1) * ecart) * 0.5             # Position du premier personnage.
	for i in n:                                                      # Place chaque personnage côte à côte.
		var p := _equipe_noeud.get_child(i) as Node2D
		p.scale = Vector2(echelle, echelle)
		p.position = Vector2(depart + float(i) * ecart, hauteur - 14.0 * echelle).round()


# Dessine le bord en pointillés quand l'emplacement est vide.
func _draw() -> void:
	if not est_vide:                                                 # Seulement pour un emplacement vide.
		return
	var couleur := StyleMenu.ETEINT if disabled else (StyleMenu.OR_VIF if est_choisie else StyleMenu.PALE)
	var rect := Rect2(Vector2(1.0, 1.0), size - Vector2(2.0, 2.0))   # Le rectangle intérieur du bord.
	if rect.size.x <= 4.0 or rect.size.y <= 4.0:
		return
	var tl := rect.position                                          # Les 4 coins du rectangle :
	var tr := Vector2(rect.end.x, rect.position.y)
	var br := rect.end
	var bl := Vector2(rect.position.x, rect.end.y)
	draw_dashed_line(tl, tr, couleur, 1.0, 4.0)                      # Haut.
	draw_dashed_line(tr, br, couleur, 1.0, 4.0)                      # Droite.
	draw_dashed_line(br, bl, couleur, 1.0, 4.0)                      # Bas.
	draw_dashed_line(bl, tl, couleur, 1.0, 4.0)                      # Gauche.
