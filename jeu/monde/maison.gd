# maison.gd : une maison de village (colombages + toit de chaume), construite toute seule
# à partir de petits morceaux d'images LPC, selon quelques réglages (largeur, couleur, porte...).
#
# OÙ EST LA MAISON ? (le point le plus important)
#   Le « point d'origine » de la maison (sa position) est le coin BAS-GAUCHE du mur,
#   exactement sur la ligne du sol. Tout le dessin est donc AU-DESSUS de ce point (y négatif).
#   - Le bas de la porte est posé PILE sur cette ligne (y = 0) : la porte touche le sol.
#   - Les poteaux de la porte partent du sol et s'arrêtent juste au-dessus de la porte.
#   - Le tri devant/derrière (Y-sort) se fait sur ce point : un personnage plus bas que le pied
#     du mur est dessiné devant la maison ; plus haut, il passe derrière (caché par le toit).
#
# DESSIN DE LA MAISON (en cases de 32 px, pour une largeur de 5) :
#             /\                <- pignon (petit toit pointu au-dessus de la porte, si a_pignon)
#      ~~~~~~/  \~~~~~~         <- toit de chaume (on peut marcher derrière : il devient transparent)
#      |    |    |    |    |    <- mur (3 rangées de cases) : ces cases sont BLOQUÉES
#      | [] |    |    | [] |    <- fenêtres
#      |    |    |[##]|    |    <- porte (1 case de large, 1,5 case de haut, posée sur le sol)
#      =====================    <- ligne du sol (origine de la maison, y = 0)
#                    ^ case_porte() : la case DEVANT la porte, d'où le héros entre.
#
# Images utilisées (toutes en 32 px, licences LPC : voir les fichiers CREDITS près des images) :
#   - murs     : chaumiere/cottage.png (panneaux de colombages tout faits : 2 ou 3 cases de large)
#   - toit     : chaumiere/thatched-roof.png (le petit toit « en pyramide », coupé en deux et allongé)
#   - porte    : portes_fenetres/doors_0.png (portes de 32 x 48 px)
#   - fenêtres : portes_fenetres/windows.png (la même fenêtre existe éteinte ET allumée)
#   - enseigne : enseignes/lpc-hanging-signs_0.png ; cheminée : toits/.../colonial.png

class_name Maison  # Utilisable partout sous le nom "Maison".
extends Node2D     # Un élément placé dans le monde 2D.

const CASE := 32                  # Une case = 32 x 32 pixels (comme les personnages).
const HAUTEUR_MUR := 3            # Le mur fait 3 cases de haut (96 px), comme les panneaux de l'image.
const DEBORD_TOIT := 8            # Le toit dépasse du mur de 8 px à gauche et à droite.
const AVANCEE_TOIT := 10          # Le bas du toit (la frange de paille) descend de 10 px sur le mur.
const HAUT_PAN_AVANT := 58        # Hauteur du pan avant du toit (le morceau découpé dans l'image).
const HAUT_BANDE_ARRIERE := 20    # Partie visible du pan arrière, au-dessus du faîte.
const ALPHA_TRANSPARENT := 0.45   # Opacité du toit quand le héros est caché derrière.
const VITESSE_FONDU := 3.0        # Vitesse du fondu du toit (opacité gagnée/perdue par seconde).

# Les images (chargées une seule fois pour toutes les maisons).
const IMG_MURS := preload("res://assets/graphismes/lpc/batiments/chaumiere/cottage.png")             # Murs.
const IMG_TOIT := preload("res://assets/graphismes/lpc/batiments/chaumiere/thatched-roof.png")        # Chaume.
const IMG_PORTES := preload("res://assets/graphismes/lpc/batiments/portes_fenetres/doors_0.png")     # Portes.
const IMG_FENETRES := preload("res://assets/graphismes/lpc/batiments/portes_fenetres/windows.png")   # Fenêtres.
const IMG_ENSEIGNES := preload("res://assets/graphismes/lpc/batiments/enseignes/lpc-hanging-signs_0.png")  # Enseignes.
const IMG_CHEMINEE := preload("res://assets/graphismes/lpc/batiments/toits/lpc-roofs-v2_0/lpc-roofs-v2/preview/colonial.png")  # Cheminée.
const SCRIPT_FUMEE := preload("res://jeu/monde/fumee.gd")                                                   # Fumée des cheminées.

# Où commence chaque couleur de mur dans cottage.png (en pixels, de haut en bas).
const Y_STYLE_MUR := {
	"jaune": 0,      # Rangées 0 à 2 : torchis jaune (rangée 3 : son triangle de pignon).
	"blanc": 128,    # Rangées 4 à 6 : torchis blanc (rangée 7 : son triangle).
	"pierre": 256,   # Rangées 8 à 10 : pierres (rangée 11 : son triangle).
}
# Les panneaux de colombages de cottage.png : position x dans l'image, selon leur largeur en cases.
# Les « calmes » (peu de poutres en biais) vont là où il y a une porte ou une fenêtre.
const PANNEAUX_CALMES := {3: [0, 288], 2: [384]}     # 3 cases : uni, ou 2 poteaux ; 2 cases : uni.
const PANNEAUX_DECORES := {3: [96, 0], 2: [448]}     # 3 cases : poutres en biais ; 2 cases : croix (X).

# Les toits de chaume. Dans l'image, un petit toit « en pyramide » complet (120 x 108 px) :
# côté gauche clair, face avant, côté droit sombre. On le coupe en deux au sommet et on écarte
# les deux moitiés : entre elles, on répète la colonne du milieu (la face avant). Ainsi le toit
# s'allonge à n'importe quelle largeur sans être déformé.
const TOITS := {
	"chaume": {                                    # Paille claire.
		"pyramide": Vector2(87, 0),                # Coin haut-gauche de la pyramide dans l'image.
		"pignon": Rect2(312, 18, 117, 110),        # Le petit toit pointu (en V à l'envers).
		"teinte_arriere": Color(0.72, 0.68, 0.62), # Le pan arrière, à l'ombre (couleur multipliée).
	},
	"chaume_brun": {                               # Paille brune (vieille).
		"pyramide": Vector2(86, 224),              # La même pyramide, en brun, plus bas dans l'image.
		"pignon": Rect2(312, 242, 116, 110),       # Le pignon brun.
		"teinte_arriere": Color(0.48, 0.40, 0.38), # Pan arrière brun foncé.
	},
}
const MOITIE_GAUCHE := 57         # Largeur de la moitié gauche de la pyramide (jusqu'au sommet).
const MOITIE_DROITE := 63         # Largeur de la moitié droite (avec son ombre).
const HAUT_COUPE := 50            # On ne garde que le bas de la pyramide (à partir de 50 px).
const PAN_ARRIERE := Rect2(192, 352, 96, 96)   # Carré de paille (3 x 3 cases) pour le pan arrière.

# Les portes (rectangle dans doors_0.png) : toutes font 32 x 48 px (1 case x 1,5 case).
const PORTES := {
	"rustique": Rect2(17, 256, 32, 48),   # Planches et ferrures (la plus « village »).
	"planches": Rect2(16, 0, 32, 48),     # Planches simples.
	"vitree": Rect2(144, 0, 32, 48),      # Avec petits carreaux.
}
const FENETRE_ETEINTE := Rect2(194, 16, 28, 34)   # Fenêtre à carreaux, vitres sombres (le jour).
const FENETRE_ALLUMEE := Rect2(194, 112, 28, 34)  # La MÊME fenêtre, vitres jaunes (la nuit).
const HAUT_FENETRE := -80                         # Le haut des fenêtres : 80 px au-dessus du sol.
const CHEMINEE := Rect2(551, 331, 22, 45)         # Cheminée de briques (dans colonial.png).
const POTEAU := Rect2(429, 392, 6, 52)            # Un poteau de bois (cadre de porte), pris dans cottage.png.
const LINTEAU := Rect2(392, 384, 44, 6)           # Une poutre horizontale (au-dessus de la porte).
# Les enseignes (case de 32 x 32 dans lpc-hanging-signs_0.png).
const ENSEIGNES := {
	"armes": Vector2i(0, 0),       # Une épée : armurier.
	"poterie": Vector2i(1, 0),     # Un vase : potier.
	"boulangerie": Vector2i(2, 0), # Un pain.
	"potions": Vector2i(3, 0),     # Une fiole : alchimiste.
	"taverne": Vector2i(0, 1),     # Une chope de bière.
	"auberge": Vector2i(1, 1),     # « INN ».
	"bijoux": Vector2i(2, 1),      # Un pendentif.
	"forge": Vector2i(3, 1),       # Marteau et pinces.
	"vide": Vector2i(0, 2),        # Panneau sans dessin.
}

@export_range(3, 9) var largeur := 5                                   # Largeur du mur, en cases (3 = petite chaumière).
@export_enum("jaune", "blanc", "pierre") var style_mur := "jaune"      # Couleur du mur.
@export_enum("chaume", "chaume_brun") var style_toit := "chaume"       # Le toit.
@export_enum("rustique", "planches", "vitree") var style_porte := "rustique"  # La porte.
@export var porte_colonne := 2                                         # Case (en partant de 0, à gauche) de la porte.
@export var fenetres: Array[int] = [0, 4]                              # Cases (colonnes) qui ont une fenêtre.
@export var a_pignon := true                                           # Un pignon pointu au-dessus de la porte (5 cases et plus) ?
@export var a_enseigne := false                                        # Une enseigne accrochée ?
@export_enum("armes", "poterie", "boulangerie", "potions", "taverne", "auberge", "bijoux", "forge", "vide") var enseigne := "auberge"  # Laquelle.
@export var a_cheminee := true                                         # Une cheminée sur le toit ?
@export var porte_ouvrable := false                                    # Vrai pour les bâtiments où l'on peut entrer.
@export_file("*.tscn") var interieur := ""                              # La carte de l'intérieur (si on peut entrer).
@export var nom_lieu := ""                                              # Le nom affiché devant la porte (« Boulangerie de Mère Odile »).
@export var case_interieur := Vector2i(-1, -1)                          # Où l'on apparaît dedans ((-1, -1) = l'entrée de l'intérieur).
@export var texte_porte_fermee := "C'est fermé. Tu frappes... Personne ne répond."  # Message quand on frappe.
var sur_entree := Callable()                                            # Une fonction appelée quand on « entre » (ex : l'Atelier du créateur ouvre le créateur).

var zone: Zone                                   # La carte où est posée la maison (pour bloquer ses cases).
var toit: CanvasGroup                            # Tout ce qui fait partie du toit (il devient transparent d'un bloc).
var porte: Sprite2D                              # Le dessin de la porte.
var fenetres_eteintes: Array[Sprite2D] = []      # Les fenêtres du jour.
var fenetres_allumees: Array[Sprite2D] = []      # Les mêmes, allumées (cachées le jour).
var halos: Array[Sprite2D] = []                  # La lueur chaude autour des fenêtres, la nuit.
var alpha_cible := 1.0                           # L'opacité vers laquelle le toit se dirige doucement.
var ouvertures := 0                              # Combien de villageois passent la porte en ce moment (0 = porte fermée).
const PORTE_OUVERTE := Color(0.22, 0.16, 0.12)   # La couleur de la porte ouverte : le noir de l'intérieur (pas de dessin de porte ouverte).
const VITESSE_PORTE := 8.0                       # La vitesse à laquelle la porte s'assombrit ou s'éclaircit (environ 0,1 s).
var _cases_prises: Array[Vector2i] = []          # Les cases que la maison a bloquées dans la zone.
static var _texture_halo: GradientTexture2D      # Le dessin du halo (un disque flou), créé une seule fois.


# Appelée au démarrage : on dessine la maison et on bloque ses cases.
func _ready() -> void:
	add_to_group("eclairage_nuit")                                 # La nuit, le monde allume ses fenêtres (voir allumer).
	construire()                                                   # Le dessin.
	zone = get_parent() as Zone                                    # La carte = le parent, d'habitude...
	if zone == null:                                               # ... sinon on la cherche.
		zone = get_tree().get_first_node_in_group("zone") as Zone
	if zone:                                                       # Si on a trouvé une carte :
		for c in cases_bloquees():                                 #   chaque case du mur...
			zone.occuper(c, self)                                  #   ... est prise par la maison,
			_cases_prises.append(c)                                #   et on s'en souvient pour la rendre.


# Quand la maison disparaît, elle rend ses cases à la carte.
func _exit_tree() -> void:
	if zone:                                                       # S'il y a une carte...
		for c in _cases_prises:                                    # ... chaque case prise...
			zone.liberer(c, self)                                  # ... redevient libre.
	_cases_prises.clear()                                          # Plus aucune case prise.


# Appelée à chaque image : le toit va doucement vers l'opacité voulue (fondu, pas de clignotement).
func _process(delta: float) -> void:
	if toit and not is_equal_approx(toit.self_modulate.a, alpha_cible):  # Si le fondu n'est pas fini :
		toit.self_modulate.a = move_toward(toit.self_modulate.a, alpha_cible, VITESSE_FONDU * delta)  # on avance un peu.
	if porte:                                                      # La porte : elle s'assombrit doucement quand elle s'ouvre,
		var voulue := PORTE_OUVERTE if porte_ouverte() else Color.WHITE  # et reprend sa couleur quand elle se ferme.
		if not porte.modulate.is_equal_approx(voulue):             # Si ce n'est pas fini :
			porte.modulate = porte.modulate.lerp(voulue, minf(1.0, VITESSE_PORTE * delta))   # on avance un peu.


# Un villageois passe la porte (il entre ou il sort) : elle s'ouvre (voir pnj.gd).
func ouvrir_porte() -> void:
	ouvertures += 1                                                # Un passage de plus.


# Il est passé : la porte se referme (quand plus personne ne passe).
func fermer_porte() -> void:
	ouvertures = maxi(0, ouvertures - 1)                           # Un passage de moins.


# Vrai si la porte est ouverte (quelqu'un est en train de passer).
func porte_ouverte() -> bool:
	return ouvertures > 0                                          # Au moins un passage en cours.


# ------------------------------------------------------------------ CONSTRUCTION DU DESSIN

# (Re)construit tout le dessin de la maison à partir des réglages.
# L'ordre d'ajout = l'ordre de dessin : d'abord le fond, puis les murs, la porte, les fenêtres, le toit.
func construire() -> void:
	for enfant in get_children():                                  # On efface l'ancien dessin...
		enfant.free()                                              # ... morceau par morceau,
	fenetres_eteintes.clear()                                      # ... et on vide les listes qui vont avec.
	fenetres_allumees.clear()                                      # (fenêtres allumées)
	halos.clear()                                                  # (halos de lumière)
	largeur = clampi(largeur, 3, 9)                                # Entre 3 et 9 cases.
	porte_colonne = clampi(porte_colonne, 0, largeur - 1)          # La porte reste dans le mur.
	var haut_mur := -HAUTEUR_MUR * CASE                            # Le haut du mur (y = -96).
	# 1. Un fond de bois sombre derrière les murs : il remplit les petits joints entre panneaux.
	var fond := ColorRect.new()                                    # Un simple rectangle de couleur.
	fond.name = "Fond"                                             # Son nom (visible dans l'arbre).
	fond.color = Color(0.19, 0.11, 0.06)                           # Brun très foncé (comme les poutres).
	fond.position = Vector2(0, haut_mur)                           # Du haut du mur...
	fond.size = Vector2(largeur * CASE, HAUTEUR_MUR * CASE)        # ... jusqu'au sol, sur toute la largeur.
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE                # Il ne doit pas capter la souris.
	add_child(fond)                                                # On l'ajoute à la maison.
	# 2. Les murs : des panneaux de colombages de 3 ou 2 cases, posés côte à côte.
	var x := 0                                                     # Colonne (en cases) du panneau suivant.
	var numero := 0                                                # Numéro du panneau (pour varier les dessins).
	for taille in _decouper_largeur(largeur):                      # Ex : 5 cases = 3 + 2.
		var calme := _a_une_ouverture(x, taille)                   # Porte ou fenêtre dans ce panneau ?
		var choix: Array = PANNEAUX_CALMES[taille] if calme else PANNEAUX_DECORES[taille]  # Les panneaux possibles.
		var x_image: int = choix[numero % choix.size()]            # Le panneau choisi dans l'image.
		var region := Rect2(x_image, Y_STYLE_MUR[style_mur], taille * CASE, HAUTEUR_MUR * CASE)  # Son rectangle.
		_ajouter_morceau(self, "Mur%d" % numero, IMG_MURS, region, Vector2(x * CASE, haut_mur))  # On le pose.
		x += taille                                                # Le panneau suivant commence après.
		numero += 1                                                # Panneau suivant.
	# 3. La porte : 32 x 48 px, son BAS posé exactement sur le sol (y = 0).
	var r_porte: Rect2 = PORTES[style_porte]                       # Le rectangle de la porte dans l'image.
	var x_porte := porte_colonne * CASE                            # Le bord gauche de la case de la porte.
	porte = _ajouter_morceau(self, "Porte", IMG_PORTES, r_porte, Vector2(x_porte, -r_porte.size.y))  # Haut à -48 : bas à 0.
	# 4. Le cadre de la porte : 2 poteaux + 1 poutre, EXACTEMENT de la hauteur de la porte + la poutre.
	#    (Les poteaux partent du sol et s'arrêtent au-dessus de la porte : bien plus bas que le haut du mur.)
	var haut_cadre := -r_porte.size.y - LINTEAU.size.y             # Le haut du cadre (y = -54).
	var poteau := Rect2(POTEAU.position, Vector2(POTEAU.size.x, -haut_cadre))  # Poteau coupé : du sol au haut du cadre.
	_ajouter_morceau(self, "PoteauGauche", IMG_MURS, poteau, Vector2(x_porte - 3, haut_cadre))        # À gauche de la porte.
	_ajouter_morceau(self, "PoteauDroit", IMG_MURS, poteau, Vector2(x_porte + CASE - 3, haut_cadre))  # À droite.
	_ajouter_morceau(self, "Linteau", IMG_MURS, LINTEAU, Vector2(x_porte - 6, haut_cadre))           # La poutre du dessus.
	# 5. Les fenêtres : centrées dans leur case, à mi-hauteur du mur.
	for colonne in fenetres:                                       # Chaque fenêtre demandée.
		if colonne < 0 or colonne >= largeur or colonne == porte_colonne:  # Hors du mur ou sur la porte :
			continue                                               # on l'ignore.
		var pos := Vector2(colonne * CASE + (CASE - FENETRE_ETEINTE.size.x) / 2, HAUT_FENETRE)  # Son coin haut-gauche.
		fenetres_eteintes.append(_ajouter_morceau(self, "Fenetre%d" % colonne, IMG_FENETRES, FENETRE_ETEINTE, pos))  # Le jour.
		var allumee := _ajouter_morceau(self, "FenetreAllumee%d" % colonne, IMG_FENETRES, FENETRE_ALLUMEE, pos)   # La nuit.
		var brille := CanvasItemMaterial.new()                         # La vitre allumée BRILLE : la nuit ne l'assombrit pas
		brille.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED     # (bug vu sur les captures : fenêtres grises la nuit).
		allumee.material = brille
		allumee.visible = false                                    # Éteinte au départ.
		fenetres_allumees.append(allumee)                          # On la garde dans la liste.
		halos.append(_ajouter_halo(pos + FENETRE_ETEINTE.size / 2))  # Sa lueur (cachée le jour).
	# 6. L'enseigne : accrochée au coin droit de la maison, elle dépasse sur le côté et oscille au vent.
	if a_enseigne:                                                 # Seulement si on en veut une.
		var case_enseigne: Vector2i = ENSEIGNES[enseigne]          # La case de l'enseigne dans l'image.
		var r_enseigne := Rect2(case_enseigne * CASE, Vector2(CASE, CASE))  # Son rectangle (32 x 32).
		var sp_enseigne := _ajouter_morceau(self, "Enseigne", IMG_ENSEIGNES, r_enseigne, Vector2(largeur * CASE - 4, -84))  # Posée.
		var parent_zone := get_parent() as Zone                    # Zone parente (pour vérifier qu'on est dehors).
		if parent_zone == null or parent_zone.exterieur:           # Jamais de vent dans un intérieur.
			Decor.appliquer_vent(sp_enseigne, 1.2, true, 1.7)      # Le haut (support) reste fixe, le panneau se balance.
	# 7. Le toit, dessiné en dernier (il passe devant le haut du mur).
	_construire_toit()                                             # Voir plus bas.


# Le toit : un pan arrière (à l'ombre), le pan avant (avec ses deux côtés en pente) et,
# en option, un pignon pointu au-dessus de la porte et une cheminée.
func _construire_toit() -> void:
	toit = CanvasGroup.new()                                       # Un groupe dessiné comme UNE seule image :
	                                                               # en transparence, les morceaux superposés ne font pas de taches.
	toit.name = "Toit"                                             # Son nom.
	toit.self_modulate.a = alpha_cible                                  # Garde la transparence en cours.
	add_child(toit)                                                # Ajouté APRÈS les murs : dessiné devant.
	var modele: Dictionary = TOITS[style_toit]                     # Les morceaux de ce style de toit.
	var haut_mur := -HAUTEUR_MUR * CASE                            # Le haut du mur (y = -96).
	if largeur == 3:                                               # Petite chaumière : juste un pignon.
		_ajouter_pignon(modele, 0)                                 # Le pignon couvre toute la largeur.
		return                                                     # Rien d'autre.
	var gauche := -DEBORD_TOIT                                     # Le bord gauche du toit (dépasse du mur).
	var largeur_toit := largeur * CASE + 2 * DEBORD_TOIT           # Sa largeur totale.
	var haut_avant := haut_mur + AVANCEE_TOIT + 4 - HAUT_PAN_AVANT  # Le faîte (le haut du pan avant), y = -140.
	# a) Le pan arrière : une bande de paille sombre, qui dépasse au-dessus du faîte.
	var arriere := NinePatchRect.new()                             # Rectangle « en 9 morceaux » (coins fixes, milieu répété).
	arriere.name = "PanArriere"                                    # Son nom.
	arriere.texture = IMG_TOIT                                     # L'image du chaume.
	arriere.region_rect = PAN_ARRIERE                              # Le carré modèle de 3 x 3 cases.
	arriere.patch_margin_left = CASE                               # Chaque coin fait 1 case...
	arriere.patch_margin_right = CASE                              # ... à droite,
	arriere.patch_margin_top = CASE                                # ... en haut,
	arriere.patch_margin_bottom = CASE                             # ... et en bas.
	arriere.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE  # Le milieu se RÉPÈTE (pixels nets).
	arriere.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE    # (pareil en hauteur)
	arriere.position = Vector2(gauche, haut_avant - HAUT_BANDE_ARRIERE)    # Son coin haut-gauche.
	arriere.size = Vector2(largeur_toit, 2 * CASE)                 # Le bas est caché par le pan avant.
	arriere.self_modulate = modele["teinte_arriere"]               # Plus sombre : il est à l'ombre.
	arriere.mouse_filter = Control.MOUSE_FILTER_IGNORE             # Ne capte pas la souris.
	toit.add_child(arriere)                                        # Ajouté au toit.
	# b) La cheminée, du côté opposé à la porte ; son pied est caché par le pan avant.
	var avec_pignon := a_pignon and largeur >= 5                   # Y aura-t-il un pignon (voir d) ?
	var debut_pignon := clampi(porte_colonne - 1, 0, largeur - 3)  # Sa première colonne (3 cases, centrées sur la porte).
	if a_cheminee:                                                 # Seulement si on en veut une.
		var droite := porte_colonne < largeur / 2.0                # La porte est à gauche -> cheminée à droite.
		var x_cheminee := largeur * CASE - 44 if droite else 22    # Sa position.
		var libre := not avec_pignon or x_cheminee + CHEMINEE.size.x < debut_pignon * CASE - 10 or x_cheminee > (debut_pignon + 3) * CASE + 10  # Loin du pignon ?
		if libre:                                                  # On ne la pose pas DANS le pignon.
			_ajouter_morceau(toit, "Cheminee", IMG_CHEMINEE, CHEMINEE, Vector2(x_cheminee, haut_avant + 6 - CHEMINEE.size.y))  # Posée.
			var parent_zone := get_parent() as Zone                # Zone parente (pour vérifier qu'on est dehors).
			if parent_zone == null or parent_zone.exterieur:       # Panache de fumée uniquement dehors :
				var fumee: Node2D = SCRIPT_FUMEE.new()             #   un émetteur en pixels nets...
				fumee.name = "FumeeCheminee"                       #   ... (hors du CanvasGroup Toit pour ne pas toucher à rect_toit),
				fumee.mode = "cheminee"                            #   ... qui fume surtout matin et soir,
				fumee.position = Vector2(x_cheminee + CHEMINEE.size.x * 0.5, haut_avant + 6 - CHEMINEE.size.y + 3.0)   # ... au sommet.
				add_child(fumee)                                   #   Ajouté à la maison.
	# c) Le pan avant : moitié gauche de la pyramide + colonne du milieu répétée + moitié droite.
	var p: Vector2 = modele["pyramide"]                            # Coin haut-gauche de la pyramide dans l'image.
	var y_coupe := p.y + HAUT_COUPE                                # On prend la pyramide à partir d'ici.
	var r_gauche := Rect2(p.x, y_coupe, MOITIE_GAUCHE, HAUT_PAN_AVANT)                  # Côté gauche (clair).
	var r_droite := Rect2(p.x + MOITIE_GAUCHE, y_coupe, MOITIE_DROITE, HAUT_PAN_AVANT)  # Côté droit (sombre).
	var r_milieu := Rect2(p.x + MOITIE_GAUCHE - 1, y_coupe, 1, HAUT_PAN_AVANT)          # Une colonne de 1 px (face avant).
	var milieu := largeur_toit - MOITIE_GAUCHE - MOITIE_DROITE     # Place à remplir entre les deux moitiés.
	_ajouter_morceau(toit, "PanGauche", IMG_TOIT, r_gauche, Vector2(gauche, haut_avant))  # Moitié gauche.
	var colonne := _ajouter_morceau(toit, "PanMilieu", IMG_TOIT, r_milieu, Vector2(gauche + MOITIE_GAUCHE, haut_avant))  # Milieu...
	colonne.scale.x = milieu                                       # ... la colonne étirée en largeur (elle est uniforme).
	_ajouter_morceau(toit, "PanDroit", IMG_TOIT, r_droite, Vector2(gauche + MOITIE_GAUCHE + milieu, haut_avant))  # Moitié droite.
	# d) Le pignon au-dessus de la porte (maisons de 5 cases et plus).
	if avec_pignon:                                                # Seulement s'il a la place.
		_ajouter_pignon(modele, debut_pignon)                      # 3 cases, centrées sur la porte.


# Ajoute un pignon (3 cases de large) dont la première case est « colonne » :
# un triangle de mur (le même style que le mur) + le petit toit pointu par-dessus.
func _ajouter_pignon(modele: Dictionary, colonne: int) -> void:
	var x_pignon := colonne * CASE                                 # Le bord gauche du pignon.
	var haut_mur := -HAUTEUR_MUR * CASE                            # Le haut du mur (y = -96).
	var r_triangle := Rect2(96, Y_STYLE_MUR[style_mur] + 96, 96, 32)  # Le triangle de mur (rangée 3, 7 ou 11).
	# Le triangle de l'image est coupé à plat en haut : une 2e copie, 12 px plus haut et derrière,
	# bouche le petit trou sous la pointe du toit (sinon on voit l'herbe à travers).
	_ajouter_morceau(toit, "TrianglePignonHaut", IMG_MURS, r_triangle, Vector2(x_pignon, haut_mur - CASE - 12))  # Bouche-trou.
	_ajouter_morceau(toit, "TrianglePignon", IMG_MURS, r_triangle, Vector2(x_pignon, haut_mur - CASE))  # Posé sur le mur.
	var r_pignon: Rect2 = modele["pignon"]                         # Le petit toit pointu.
	var coin := Vector2(x_pignon + 48 - 58, haut_mur + 3 - r_pignon.size.y)  # Centré sur le triangle, le bas sur le mur.
	_ajouter_morceau(toit, "ToitPignon", IMG_TOIT, r_pignon, coin)  # Posé.


# Ajoute un morceau d'image (un Sprite2D qui ne montre qu'un rectangle de l'image).
# « coin » = position du coin HAUT-GAUCHE du morceau, en pixels, par rapport à la maison.
func _ajouter_morceau(parent: Node, nom: String, image: Texture2D, region: Rect2, coin: Vector2) -> Sprite2D:
	var s := Sprite2D.new()         # Un nouveau dessin.
	s.name = nom                    # Son nom (pratique pour s'y retrouver dans l'arbre).
	s.texture = image               # La grande image d'où on découpe le morceau.
	s.centered = false              # Positionné par son coin haut-gauche (plus simple à calculer).
	s.region_enabled = true         # On ne montre qu'une partie de l'image...
	s.region_rect = region          # ... ce rectangle-là.
	s.position = coin               # Sa place dans la maison.
	parent.add_child(s)             # Ajouté (à la maison ou au toit).
	return s                        # On le renvoie (pour pouvoir le modifier ensuite).


# Ajoute un halo de lumière chaude (caché le jour) centré sur « centre ».
func _ajouter_halo(centre: Vector2) -> Sprite2D:
	if _texture_halo == null:                                      # Première fois : on crée le dessin du halo.
		var degrade := Gradient.new()                              # Un dégradé de couleurs...
		degrade.set_color(0, Color(1.0, 0.8, 0.4, 0.55))           # ... jaune-orangé au centre,
		degrade.set_color(1, Color(1.0, 0.7, 0.3, 0.0))            # ... invisible au bord.
		_texture_halo = GradientTexture2D.new()                    # Une image faite à partir du dégradé.
		_texture_halo.gradient = degrade                           # (ce dégradé-là)
		_texture_halo.fill = GradientTexture2D.FILL_RADIAL         # En cercle, depuis le centre.
		_texture_halo.fill_from = Vector2(0.5, 0.5)                # Le centre du cercle.
		_texture_halo.fill_to = Vector2(1.0, 0.5)                  # Le bord du cercle.
		_texture_halo.width = 64                                   # 64 x 64 px (2 cases).
		_texture_halo.height = 64                                  # (hauteur)
	var h := Sprite2D.new()                                        # Le halo lui-même.
	h.name = "Halo"                                                # Son nom.
	h.texture = _texture_halo                                      # Le disque flou.
	h.position = centre                                            # Centré sur la fenêtre.
	var matiere := CanvasItemMaterial.new()                        # Une façon spéciale de dessiner...
	matiere.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD         # ... en AJOUTANT de la lumière.
	matiere.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED    # ... sans être assombrie par la nuit (sinon : lueur grise).
	h.material = matiere                                           # (appliquée au halo)
	h.visible = false                                              # Caché le jour.
	add_child(h)                                                   # Ajouté à la maison.
	return h                                                       # Renvoyé pour la liste des halos.


# Découpe la largeur en panneaux de 3 et 2 cases, de façon symétrique. Ex : 7 = 2 + 3 + 2.
func _decouper_largeur(n: int) -> Array[int]:
	var morceaux: Array[int] = []                                   # La liste des tailles.
	match n % 3:                                                    # Selon le reste de la division par 3 :
		0:                                                          #   6 = 3 + 3 ; 9 = 3 + 3 + 3
			for i in n / 3:                                         #   autant de panneaux de 3 que possible.
				morceaux.append(3)                                  #   (un panneau de 3)
		1:                                                          #   4 = 2 + 2 ; 7 = 2 + 3 + 2
			morceaux.append(2)                                      #   un panneau de 2 au début,
			for i in (n - 4) / 3:                                   #   des panneaux de 3 au milieu,
				morceaux.append(3)                                  #   (un panneau de 3)
			morceaux.append(2)                                      #   un panneau de 2 à la fin.
		2:                                                          #   5 = 3 + 2 ; 8 = 3 + 2 + 3
			for i in (n - 2) / 3:                                   #   des panneaux de 3...
				morceaux.append(3)                                  #   (un panneau de 3)
			morceaux.insert((morceaux.size() + 1) / 2, 2)           #   ... et un panneau de 2 au milieu.
	return morceaux                                                 # La liste finie.


# Vrai si une porte ou une fenêtre tombe dans le panneau qui va de la colonne « debut » sur « taille » cases.
func _a_une_ouverture(debut: int, taille: int) -> bool:
	for colonne in range(debut, debut + taille):                    # Chaque colonne du panneau.
		if colonne == porte_colonne or colonne in fenetres:         # Une porte ou une fenêtre ?
			return true                                             # Oui.
	return false                                                    # Non.


# ------------------------------------------------------------------ LA MAISON DANS LA CARTE

# La case du coin bas-gauche, juste SOUS le mur (la rangée du sol devant la maison).
func case_origine() -> Vector2i:
	return Vector2i((position / CASE).floor())                      # Position en pixels -> case.


# Les cases occupées par le mur : elles bloquent le passage. (Le toit, lui, ne bloque pas :
# on peut marcher derrière la maison, caché par le toit.)
func cases_bloquees() -> Array[Vector2i]:
	var o := case_origine()                                         # La case de départ.
	var liste: Array[Vector2i] = []                                 # La liste à remplir.
	for dy in range(1, HAUTEUR_MUR + 1):                            # Les 3 rangées au-dessus du sol...
		for dx in largeur:                                          # ... sur toute la largeur.
			liste.append(Vector2i(o.x + dx, o.y - dy))              # Une case du mur.
	return liste                                                    # La liste finie.


# La case DEVANT la porte : c'est de là que le héros (tourné vers le haut) entre ou frappe.
func case_porte() -> Vector2i:
	return case_origine() + Vector2i(porte_colonne, 0)              # Sous la porte, sur la rangée du sol.


# La case de la PORTE elle-même (dans le mur, juste au-dessus de case_porte).
func case_de_la_porte() -> Vector2i:
	return case_porte() + Vector2i(0, -1)


# Vrai si on peut entrer dans ce bâtiment (pour les bâtiments importants).
func peut_entrer() -> bool:
	return porte_ouvrable                                           # Simplement le réglage.


# Le rectangle (en pixels du monde) qui entoure TOUT le dessin du toit.
func rect_toit() -> Rect2:
	var r := Rect2()                                                # Le rectangle à agrandir.
	var premier := true                                             # Vrai tant qu'on n'a vu aucun morceau.
	for morceau in toit.get_children():                             # Chaque morceau du toit.
		var m: Rect2                                                # Son rectangle dans le monde.
		if morceau is Sprite2D:                                     # Un morceau d'image :
			m = morceau.get_global_transform() * morceau.get_rect() #   son rectangle, placé dans le monde.
		else:                                                       # Le rectangle en 9 morceaux :
			m = morceau.get_global_rect()                           #   son rectangle dans le monde.
		r = m if premier else r.merge(m)                            # On agrandit le rectangle total.
		premier = false                                             # On a vu au moins un morceau.
	return r                                                        # Le rectangle total.


# Le rectangle (en pixels du monde) de toute la maison (toit + mur), jusqu'au sol.
func rect_dessin() -> Rect2:
	var mur := Rect2(global_position + Vector2(0, -HAUTEUR_MUR * CASE), Vector2(largeur * CASE, HAUTEUR_MUR * CASE))  # Le mur.
	return rect_toit().merge(mur)                                   # Le toit + le mur.


# Le bas du mur, en pixels du monde : c'est là que se fait le tri devant/derrière.
func origine_tri() -> float:
	return global_position.y                                        # L'origine de la maison = le pied du mur.


# ------------------------------------------------------------------ TRANSPARENCE DU TOIT

# À appeler à chaque image avec la position du héros (ses pieds).
# Si le héros est DERRIÈRE la maison (plus haut que le pied du mur) ET que son corps est
# recouvert par le dessin de la maison, le toit devient à moitié transparent (fondu doux).
func maj_transparence(position_heros: Vector2) -> void:
	alpha_cible = ALPHA_TRANSPARENT if heros_cache(position_heros) else 1.0  # Transparent ou opaque.


# Vrai si un personnage à cette position est caché par la maison.
func heros_cache(position_heros: Vector2) -> bool:
	if position_heros.y >= origine_tri():                           # Devant la maison : jamais caché.
		return false                                                # (non caché)
	var corps := Rect2(position_heros + Vector2(-12, -40), Vector2(24, 52))  # Son corps (24 px de large, 52 de haut).
	return corps.intersects(rect_dessin())                          # Caché si le corps touche le dessin.


# ------------------------------------------------------------------ LA NUIT

# Allume (vrai) ou éteint (faux) les fenêtres : vitres jaunes et lueur chaude la nuit.
func allumer(oui: bool) -> void:
	allumer_fenetres(oui)                                          # (Appelée par le monde à la tombée de la nuit.)


func allumer_fenetres(allumees: bool) -> void:
	for f in fenetres_allumees:                                     # Les fenêtres allumées...
		f.visible = allumees                                        # ... se montrent la nuit.
	for f in fenetres_eteintes:                                     # Les fenêtres éteintes...
		f.visible = not allumees                                    # ... se montrent le jour.
	for h in halos:                                                 # Les halos...
		h.visible = allumees                                        # ... brillent la nuit.


# Les centres des fenêtres (en pixels du monde) : pour y poser d'autres lumières si besoin.
func points_lumiere() -> Array[Vector2]:
	var points: Array[Vector2] = []                                 # La liste à remplir.
	for f in fenetres_eteintes:                                     # Chaque fenêtre...
		points.append(f.global_position + f.region_rect.size / 2)   # ... son centre.
	return points                                                   # La liste finie.
