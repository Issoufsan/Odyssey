# grand_menu.gd : le GRAND MENU (touche Tab), étape 7.
# Il relie les quatre fenêtres : Héros (I : équipe, équipement, sac), Système (C), Journal (J) et Carte (M).
# - Tab ouvre le Sac ; dans le menu, Tab passe à l'onglet suivant : Héros → Système → Journal → Carte → Héros.
# - I, C, J et M ouvrent toujours directement leur onglet (gardés, choix du 08/12).
# - Une bande d'onglets en haut de l'écran montre où l'on est ; on peut aussi cliquer dessus.
# - Changer d'onglet fait un petit « tic » ; les sons d'ouverture / fermeture seulement à l'entrée et à la sortie.
class_name GrandMenu
extends RefCounted   # (aucun nœud à garder : seulement des fonctions)

const ONGLETS := ["Héros", "Système", "Journal", "Carte"]   # Les noms affichés, dans l'ordre de Tab.
const HEROS := 0                               # Le numéro de chaque onglet : Héros = l'équipe, l'équipement et le sac (16/12).
const SYSTEME := 1
const JOURNAL := 2
const CARTE := 3                               # La carte du monde (M, 16/12).

static var changement := false   # Vrai pendant un changement d'onglet : les fenêtres ne jouent pas leurs sons.


# Ouvre l'onglet numéro i (dans le monde « parent »).
static func ouvrir_onglet(parent: Node, i: int) -> Node:
	if not changement:                                           # Ouverture initiale depuis le monde (pas un changement d'onglet) :
		FenetreStats.oublier_attente()                           #   efface d'éventuels anciens points en attente.
	match i:
		HEROS:
			return FenetreInventaire.ouvrir(parent)              # Le sac seul (pas un coffre).
		SYSTEME:
			return FenetreStats.ouvrir(parent)                   # La fenêtre du Système (niveau, stats).
		JOURNAL:
			return JournalQuetes.ouvrir(parent)                  # Le journal de quêtes.
		_:
			return FenetreCarte.ouvrir(parent)                   # La carte du monde.


# Ferme la fenêtre « fenetre » (onglet numéro actuel) et ouvre l'onglet « vers » à sa place.
static func aller(fenetre: Node, vers: int) -> void:
	var parent := fenetre.get_parent()                           # Le monde (où vivent les fenêtres).
	if parent == null:
		return
	changement = true                                            # Pas de bruit de sac ni de livre...
	fenetre.fermer()                                             # ... la fenêtre actuelle se ferme (le jeu sort de pause)...
	ouvrir_onglet(parent, vers)                                  # ... et la suivante s'ouvre (le jeu y retourne en pause).
	changement = false
	Sons.jouer_effet("menu_deplacer")                            # Un petit « tic ».


# Les touches communes aux 4 fenêtres (#11) : Tab FERME (comme elle ouvre) ; Maj+Tab : l'onglet suivant ;
# I, C, J, M : directement le Héros, le Système, le Journal, la Carte. Renvoie vrai si la touche a servi.
static func touche(fenetre: CanvasLayer, event: InputEvent, actuel: int) -> bool:
	var vers := -1                                               # L'onglet demandé (-1 = aucun).
	if event.is_action_pressed("grand_menu"):                    # Tab :
		fenetre.get_viewport().set_input_as_handled()            #   (le héros ne la reçoit pas : il rouvrirait le menu)
		if event is InputEventKey and event.shift_pressed:
			suivant(fenetre, actuel)
		else:
			fenetre.fermer()
		return true
	for paire in [["sac", HEROS], ["stats", SYSTEME], ["journal", JOURNAL], ["carte", CARTE]]:
		if event.is_action_pressed(paire[0]):
			vers = paire[1]
	if vers == -1 or vers == actuel:                             # Pas une touche d'onglet, ou celle de cette fenêtre (elle se ferme).
		return false
	fenetre.get_viewport().set_input_as_handled()
	aller(fenetre, vers)
	return true


# Vrai si ce point de l'écran est sur la bande d'onglets de la fenêtre (une fenêtre qui lit la souris dans _input
# doit alors laisser le clic aux boutons des onglets).
static func sur_la_bande(fenetre: CanvasLayer, position: Vector2) -> bool:
	var bande := fenetre.get_node_or_null("BandeOnglets") as Control   # La bande (absente dans un coffre ou « donner à »).
	return bande != null and bande.visible and bande.get_global_rect().has_point(position)


# L'onglet suivant (en boucle).
static func suivant(fenetre: Node, actuel: int) -> void:
	aller(fenetre, (actuel + 1) % ONGLETS.size())


# Pose la bande d'onglets en haut de la fenêtre (une CanvasLayer). actuel = l'onglet affiché.
static func ajouter_bande(fenetre: CanvasLayer, actuel: int) -> HBoxContainer:
	var bande := HBoxContainer.new()                             # Les onglets côte à côte.
	bande.name = "BandeOnglets"
	bande.add_theme_constant_override("separation", 4)
	for i in ONGLETS.size():
		var b := Button.new()                                    # Un onglet = un petit bouton.
		b.name = "Onglet" + str(i)
		b.text = ONGLETS[i]
		b.focus_mode = Control.FOCUS_NONE                        # (le clavier reste à la fenêtre)
		b.add_theme_font_size_override("font_size", Reglages.police(9))
		b.size_flags_vertical = Control.SIZE_FILL if i == actuel else Control.SIZE_SHRINK_CENTER   # (l'onglet affiché est plus haut : il touche la fenêtre)
		var choisi := i == actuel                                # L'onglet affiché : fond sombre du cadre, bord doré.
		var fond := FenetreInventaire.NOIR if choisi else FenetreInventaire.CASE   # Actif : même fond que la fenêtre ; inactif : plus clair.
		var bord := FenetreStats.OR if choisi else FenetreStats.BORD_DISCRET   # Actif : bord doré ; inactif : bord discret.
		for etat in ["normal", "hover", "pressed", "focus"]:     # Même dessin dans tous les états (survol : bord doré).
			var s := StyleBoxFlat.new()
			s.bg_color = fond
			s.border_color = FenetreStats.OR if etat == "hover" else bord   # Bord doré au survol.
			s.set_border_width_all(2 if choisi else 1)
			s.border_width_bottom = 0                            # Ouvert en bas, comme un onglet de classeur (maquette B).
			s.corner_radius_top_left = 5
			s.corner_radius_top_right = 5
			s.content_margin_left = 12                           # Un peu d'air autour du mot.
			s.content_margin_right = 12
			s.content_margin_top = 3 if choisi else 1
			s.content_margin_bottom = 3 if choisi else 1
			b.add_theme_stylebox_override(etat, s)
		var encre := FenetreStats.OR if choisi else FenetreStats.TEXTE   # Texte doré sur l'onglet actif, clair sur les autres.
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(c, encre)
		if not choisi:                                           # Clic sur un autre onglet : on y va.
			b.pressed.connect(func(): GrandMenu.aller(fenetre, i))
		bande.add_child(b)
	fenetre.add_child(bande)                                     # Par-dessus le voile sombre de la fenêtre.
	return bande


# La place laissée aux fenêtres : tout l'écran, moins la bande d'onglets en haut (s'il y en a une).
static func zone_libre(fenetre: CanvasLayer) -> Rect2:
	var ecran := fenetre.get_viewport().get_visible_rect().size  # L'écran du jeu (640 × 360).
	var bande: Control = fenetre.get_node_or_null("BandeOnglets")
	var haut := 0.0
	if bande != null:                                            # Une bande : les onglets prennent le haut de l'écran.
		haut = bande.get_combined_minimum_size().y - 2           # (les onglets mordent de 2 pixels sur le bord du cadre)
	return Rect2(0, haut, ecran.x, ecran.y - haut)


# Place un cadre dans la place libre ; puis colle la bande sur son bord haut.
# Demande du 08/12 : dans le grand menu (Tab), chaque fenêtre prend TOUT l'écran ;
# si son contenu est plus grand que l'écran, elle est réduite pour tenir (comme avant).
static func placer(fenetre: CanvasLayer, cadre: Control, marge := 4.0, centrer := true) -> void:
	var zone := zone_libre(fenetre)
	var place := (zone.size - Vector2(2 * marge, 2 * marge)).floor()   # La place disponible (moins une petite marge).
	var taille := cadre.get_combined_minimum_size()               # La place dont le contenu a besoin (mesurée sans toucher au cadre : rien ne tremble).
	var echelle := minf(1.0, minf(place.x / taille.x, place.y / taille.y))
	cadre.scale = Vector2(echelle, echelle)                      # Réduit seulement si le contenu ne tient pas.
	if centrer:                                                  # Contenu fixe (Héros) : centré dans le cadre.
		for enfant in cadre.get_children():
			if enfant is Control:
				enfant.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				enfant.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cadre.size = (place / echelle).floor()                       # Le cadre, une fois réduit, remplit tout l'écran.
	var vue := cadre.size * echelle                              # La taille vraiment affichée.
	cadre.position = (zone.position + (zone.size - vue) / 2.0).floor()   # Au centre de la place libre.
	if zone.position.y > 0.0:                                    # Une bande : le cadre touche les onglets (pas de trou au-dessus).
		cadre.position.y = minf(cadre.position.y, zone.position.y + marge)
	coller_bande(fenetre, cadre)


# Met à jour la taille de police de la bande d'onglets quand le réglage change.
static func appliquer_taille(fenetre: CanvasLayer) -> void:
	var bande := fenetre.get_node_or_null("BandeOnglets")
	if bande == null:
		return
	for b in bande.get_children():                               # Met à jour chaque bouton d'onglet.
		if b is Button:
			b.add_theme_font_size_override("font_size", Reglages.police(9))


# Colle la bande d'onglets au-dessus du cadre (comme les onglets d'un classeur), centrée sur lui.
static func coller_bande(fenetre: CanvasLayer, cadre: Control) -> void:
	var bande: Control = fenetre.get_node_or_null("BandeOnglets")
	if bande == null:
		return
	bande.set_anchors_preset(Control.PRESET_TOP_LEFT)            # (placée à la main, plus par les ancres)
	bande.reset_size()
	var vue := cadre.size * cadre.scale                          # Le cadre tel qu'il est affiché.
	bande.position = Vector2(floorf(cadre.position.x + (vue.x - bande.size.x) / 2.0), maxf(0.0, cadre.position.y - bande.size.y + 2))
