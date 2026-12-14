# ombres.gd : LES OMBRES qui suivent l'heure (maisons, arbres, objets hauts, personnages).
# Un SEUL nœud par carte s'occupe de TOUTES les ombres (rapide, même avec 400 décors).
#
# COMMENT ÇA MARCHE :
#   - Chaque objet qui a une ombre reçoit une « silhouette floue » : son dessin, tout noir, aux bords adoucis.
#     Cette image est fabriquée UNE SEULE FOIS par sorte d'objet (tous les chênes partagent la même).
#   - L'ombre part du pied de l'objet. Selon l'heure, on l'écrase (courte) et on la penche (vers l'ouest le matin,
#     vers l'est le soir). Le soleil est au sud : à midi, l'ombre est courte et presque cachée derrière l'objet.
#   - La nuit, l'ombre est presque invisible et toute droite (juste la lune).
#   - Les ombres sont dessinées dans un « groupe » (CanvasGroup) : là où deux ombres se croisent,
#     ce n'est pas plus noir (comme dans la vraie vie), puis tout le groupe est rendu transparent d'un coup.
#   - Les ombres sont SOUS les personnages et les objets (z_index -6, juste au-dessus du sol) :
#     elles ne passent jamais sur un toit, un tronc ou un personnage.
#   - Dans un intérieur : pas de soleil, seulement une petite ombre ronde et fixe sous les personnages.
#
# On ne refait le dessin des ombres des décors que quand le soleil a assez bougé (environ 2 fois par seconde),
# et celui des personnages seulement quand l'un d'eux a bougé.
#
# Active dans toutes les cartes (zone.gd : « ombres = true » par défaut, depuis le 08/12) ; « ombres = false » pour l'enlever.

class_name Ombres
extends CanvasGroup

# ------------------------------------------------------------------ RÉGLAGES DU SOLEIL
const LEVER := 5.5                    # Le soleil se lève à 5 h 30 (fin de la nuit dans horloge.gd)...
const COUCHER := 19.5                 # ... et se couche à 19 h 30.
const MIDI := (LEVER + COUCHER) / 2.0 # Le soleil est le plus haut à 12 h 30 (ombres les plus courtes).
const PENCHE_MAX := 1.0               # Au plus bas du soleil, le haut de l'ombre part d'autant de fois la hauteur de l'objet, de côté.
const ECRASE_MIDI := 0.3              # À midi, l'ombre monte (vers le nord) de 30 % de la hauteur de l'objet.
const ECRASE_BAS := 0.5               # Soleil bas (matin, soir) : 50 %.
const ECRASE_NUIT := 0.2              # La nuit : une petite ombre droite (20 %).
const OPACITE_JOUR := 0.36            # L'ombre en plein jour : 36 % de noir.
const OPACITE_NUIT := 0.05            # La nuit sans lune : 5 % (presque invisible).
const BONUS_LUNE := 0.05              # La pleine lune ajoute 5 % (on voit une ombre légère).
const OPACITE_INTERIEUR := 0.22       # Dans une maison : une ombre ronde et douce, toujours pareille.

# ------------------------------------------------------------------ RÉGLAGES DU DESSIN
const Z_OMBRE := -6                   # Au-dessus du sol (-10), du pont (-8) et des murs d'intérieur (-9) ; sous tout le reste.
const HAUTEUR_MIN := 40               # Un objet d'au moins 40 px de haut a une ombre (sinon : trop petit, on n'en met pas).
const MARGE := 8                      # Pixels vides autour de chaque silhouette (pour que le flou ne soit pas coupé).
const FLOU := 3                       # Force du flou : on réduit l'image de moitié 3 fois (8 fois plus petite), puis on la remet à sa taille.
const PIED_PERSO := 13                # Les pieds d'un personnage : 13 px sous sa position (le bas de sa case).
const LARGEUR_PERSO := 20.0           # L'ombre ronde d'un personnage : 20 px de large...
const HAUTEUR_PERSO := 8.0            # ... et 8 px de haut.
const PAS_DE_REDESSIN := 0.003        # On redessine quand l'ombre a bougé d'au moins ça (0,003 x 150 px = moins d'un demi-pixel).
const NOIR := Color(0, 0, 0, 1)       # Les ombres sont dessinées en noir plein ; le groupe les rend transparentes.
# OMBRES DE CONTACT (rapport du 08/12 : « plein d'éléments sans ombre ») : les objets trop petits pour une ombre de soleil
# (coffre, tonneau, buisson, pain...) ont une tache douce et aplatie à leur pied, qui ne bouge pas avec l'heure.
const CONTACT_LARGEUR := 0.95         # La tache fait 95 % de la largeur du dessin...
const CONTACT_HAUTEUR := 0.35         # ... et 35 % de cette largeur en hauteur (aplatie, comme posée au sol)...
const CONTACT_HAUTEUR_MAX := 10.0     # ... sans dépasser 10 px de haut (un grand meuble ne fait pas une flaque noire).
const PIED_OBJET_AU_SOL := Vector2(16, -3)   # Un objet à ramasser : son dessin est centré à (16, -13), 16 px de haut → le bas à -5 (+2 : l'ombre dépasse dessous).
const CONTACT_DEPASSE := 3.0          # L'ombre dépasse de 3 px sous le bas du dessin ; le reste est DERRIÈRE l'objet (#14 : plus basse, il avait l'air de flotter).
const LARGEUR_OBJET_AU_SOL := 16.0    # Sa petite ombre : 16 px de large.

static var actives := true            # Interrupteur général : faux = aucune ombre nulle part (pour comparer).
static var _silhouettes := {}         # Les silhouettes floues déjà fabriquées (clé -> texture), partagées par toutes les cartes.
static var _tache: Texture2D          # La tache ronde et floue (personnages, et objets sans silhouette).

var zone: Zone                        # La carte dont on dessine les ombres.
var soleil_actuel := {}               # Le soleil utilisé pour le dernier dessin : {"penche", "ecrase", "opacite"}.
var porteurs: Array[Dictionary] = []  # Les objets qui ont une ombre : {"noeud", "texture", "rect", "pied"}.
var contacts: Array[Dictionary] = []  # Les petits objets : une ombre douce et fixe à leur pied {"centre", "largeur"} (rapport du 08/12).
var personnages: Array[Personnage] = []  # Les personnages de la carte (ombre ronde sous les pieds).
var _calque_decors: Node2D            # Le calque où sont dessinées les ombres des maisons et des décors.
var _calque_persos: Node2D            # Le calque où sont dessinées les ombres des personnages.
var _a_recenser := true               # Vrai = la liste des objets a changé : il faut la refaire.
var _places_persos: Array[Vector2] = []  # Où étaient les personnages au dernier dessin (pour savoir s'ils ont bougé).
var _mobiles: Array[ObjetMobile] = []   # Les objets qu'on peut pousser : leur ombre les suit pendant qu'ils glissent (rapport du 08/12).
var _glissait := false                  # Vrai si un objet glissait à l'image d'avant (pour un dernier dessin à l'arrivée).


# ------------------------------------------------------------------ LE SOLEIL (calcul pur, testé à part)

# Le soleil à une heure donnée (lune : 0 = nouvelle lune, 1 = pleine lune). Renvoie :
#   "penche"  : de combien le haut de l'ombre part de côté, par pixel de hauteur (négatif = vers l'ouest, à gauche) ;
#   "ecrase"  : de combien le haut de l'ombre monte vers le nord, par pixel de hauteur ;
#   "opacite" : la force de l'ombre (0 = invisible, 1 = noir).
# Tout change en douceur : aucun saut, même au lever, au coucher ou à minuit.
static func soleil(h: float, lune := 0.0) -> Dictionary:
	var t := clampf((h - MIDI) / (COUCHER - MIDI), -1.0, 1.0)   # -1 au lever, 0 à midi, +1 au coucher.
	var cote := sin(t * PI / 2.0)                                # Le soleil vu de côté : -1 à l'est, 0 au sud, +1 à l'ouest.
	var jour := smoothstep(LEVER - 0.5, LEVER + 1.5, h) * (1.0 - smoothstep(COUCHER - 0.5, COUCHER + 1.0, h))  # 0 la nuit, 1 le jour, en douceur.
	var ecrase_jour := lerpf(ECRASE_MIDI, ECRASE_BAS, absf(cote))  # Plus le soleil est bas, plus l'ombre est longue.
	var opacite_nuit := OPACITE_NUIT + BONUS_LUNE * clampf(lune, 0.0, 1.0)  # La nuit : presque rien, un peu plus avec la lune.
	return {
		"penche": cote * PENCHE_MAX * jour,                      # Le matin, le soleil est à l'est : l'ombre part à l'ouest (gauche).
		"ecrase": lerpf(ECRASE_NUIT, ecrase_jour, jour),         # La nuit : courte et droite.
		"opacite": lerpf(opacite_nuit, OPACITE_JOUR, jour),      # Forte le jour, presque invisible la nuit.
	}


# La longueur de l'ombre, en fois la hauteur de l'objet (pour comparer matin, midi et soir).
static func longueur(s: Dictionary) -> float:
	return Vector2(s["penche"], s["ecrase"]).length()            # La distance entre le pied et le haut de l'ombre.


# ------------------------------------------------------------------ CONSTRUCTION

func _init() -> void:
	name = "Ombres"                                              # Son nom (visible dans l'arbre, pratique pour les tests).
	z_index = Z_OMBRE                                            # Sous les personnages et les objets, au-dessus du sol.
	_calque_decors = Node2D.new()                                # Le calque des ombres des décors...
	_calque_decors.name = "OmbresDecors"
	_calque_decors.draw.connect(_dessiner_decors)                # ... dessiné par notre fonction.
	add_child(_calque_decors)
	_calque_persos = Node2D.new()                                # Le calque des ombres des personnages...
	_calque_persos.name = "OmbresPersonnages"
	_calque_persos.draw.connect(_dessiner_personnages)           # ... dessiné par notre fonction.
	add_child(_calque_persos)


func _ready() -> void:
	zone = get_parent() as Zone                                  # La carte = le parent.
	if zone:                                                     # Quand un objet arrive ou part, on refera la liste.
		zone.child_entered_tree.connect(_liste_changee)
		zone.child_exiting_tree.connect(_liste_changee)
	_maj_soleil(true)                                            # Le soleil de maintenant, tout de suite.


# Un objet est arrivé dans la carte ou en est parti : la liste sera refaite à la prochaine image.
func _liste_changee(_noeud: Node) -> void:
	_a_recenser = true


# À chaque image : peu de travail (on compare, et on ne redessine que si besoin).
func _process(_delta: float) -> void:
	if _a_recenser:                                              # La liste a changé :
		recenser()                                               #   on la refait (une fois).
	_maj_soleil(false)                                           # Le soleil a-t-il assez bougé ?
	_maj_personnages()                                           # Un personnage a-t-il bougé ?
	_maj_mobiles()                                               # Une caisse glisse-t-elle ?


# Refait la liste des objets qui ont une ombre, et celle des personnages.
func recenser() -> void:
	_a_recenser = false                                          # (C'est fait.)
	porteurs.clear()                                             # On repart de zéro.
	contacts.clear()
	_mobiles.clear()
	personnages.clear()
	if zone == null:                                             # Pas de carte : rien à faire.
		return
	var planches := {}                                           # Les grandes images lues pendant ce recensement (oubliées après).
	for enfant in zone.get_children():                           # Chaque objet de la carte...
		if not enfant.is_inside_tree() or enfant.is_queued_for_deletion():  # (en train de partir : on l'ignore)
			continue
		if enfant is ObjetMobile:                                # Un objet qu'on pousse : on le suit à part (son ombre bouge avec lui).
			_mobiles.append(enfant)
		if enfant is Personnage and not enfant is MonstreCarte:  # Un personnage : ombre ronde (un monstre dessine la sienne, à sa taille).
			personnages.append(enfant)
		elif enfant is ObjetAuSol:                               # Un objet à ramasser (pomme, pain...) : une petite ombre à son pied.
			contacts.append({"centre": enfant.position + PIED_OBJET_AU_SOL, "largeur": LARGEUR_OBJET_AU_SOL})
		elif enfant is Decor and not zone.exterieur:             # Dedans : pas d'ombre de soleil, mais une ombre douce au pied des meubles.
			var c := _contact_decor(enfant, planches)
			if not c.is_empty():
				contacts.append(c)
		elif enfant is Maison:                                   # Une maison : ombre en forme de maison.
			porteurs.append(_porteur_maison(enfant))
		elif enfant is Decor:                                    # Un décor : ombre de sa silhouette (s'il est assez haut)...
			var p := _porteur_decor(enfant, planches)
			if not p.is_empty():
				porteurs.append(p)
			else:                                                # ... sinon (petit : coffre, tonneau, buisson) une ombre douce à son pied.
				var c := _contact_decor(enfant, planches)
				if not c.is_empty():
					contacts.append(c)
	_calque_decors.queue_redraw()                                # On redessine tout.
	_places_persos.clear()                                       # (les personnages seront redessinés aussi)
	_maj_personnages()


# Pendant qu'une caisse glisse, ses ombres (soleil et contact) sont redessinées à chaque image, pour la suivre.
func _maj_mobiles() -> void:
	var glisse := false
	for m in _mobiles:                                           # Chaque objet qu'on peut pousser :
		if is_instance_valid(m) and m.en_glisse:                 #   s'il glisse en ce moment...
			glisse = true
	if glisse or _glissait:                                      # ... (ou glissait juste avant : dernier dessin, pile à l'arrivée)
		_calque_decors.queue_redraw()                            # ... on redessine les ombres des décors.
	_glissait = glisse


# De combien un objet a bougé depuis le dernier recensement (zéro pour ce qui ne bouge pas).
static func deplacement(entree: Dictionary) -> Vector2:
	var n = entree.get("noeud")
	if n == null or not is_instance_valid(n) or not entree.has("base"):
		return Vector2.ZERO
	return n.position - entree["base"]


# Calcule le soleil de maintenant et redessine si l'ombre a assez bougé (force = toujours).
func _maj_soleil(force: bool) -> void:
	var s: Dictionary
	if zone and not zone.exterieur:                              # Dedans : une ombre fixe et douce.
		s = {"penche": 0.0, "ecrase": ECRASE_NUIT, "opacite": OPACITE_INTERIEUR}
	else:                                                        # Dehors : selon l'heure et la lune.
		s = soleil(Horloge.heure, Horloge.clarte_lune())
	self_modulate.a = s["opacite"]                               # La force de TOUTES les ombres d'un coup (ne coûte rien).
	if force or soleil_actuel.is_empty() \
			or absf(s["penche"] - soleil_actuel["penche"]) > PAS_DE_REDESSIN \
			or absf(s["ecrase"] - soleil_actuel["ecrase"]) > PAS_DE_REDESSIN:  # L'ombre a bougé :
		soleil_actuel = s                                        #   on garde ce soleil...
		_calque_decors.queue_redraw()                            #   ... et on redessine les décors,
		_calque_persos.queue_redraw()                            #   ... et les personnages.


# Redessine les ombres des personnages seulement si l'un d'eux a bougé (ou est arrivé, ou parti).
func _maj_personnages() -> void:
	var places: Array[Vector2] = []                              # Où sont les personnages maintenant.
	for p in personnages:
		if is_instance_valid(p) and p.get_parent() == zone and p.visible:  # (encore là, et visible)
			places.append(p.position)
	if places != _places_persos:                                 # Quelque chose a changé :
		_places_persos = places                                  #   on retient,
		_calque_persos.queue_redraw()                            #   et on redessine.


# ------------------------------------------------------------------ DESSIN

# Dessine l'ombre de chaque maison et de chaque décor (appelé seulement quand il faut).
func _dessiner_decors() -> void:
	if soleil_actuel.is_empty():                                 # (pas encore de soleil : rien)
		return
	var penche: float = soleil_actuel["penche"]                  # De côté...
	var ecrase: float = soleil_actuel["ecrase"]                  # ... et vers le haut.
	for p in porteurs:                                           # Chaque objet qui a une ombre :
		# La transformation : le pied reste en place ; plus on monte dans le dessin, plus on part de côté,
		# et toute la hauteur est écrasée. (x reste x ; y devient « y x écrase » et décale x de « -y x penche ».)
		_calque_decors.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-penche, ecrase), p["pied"] + deplacement(p)))
		_calque_decors.draw_texture_rect(p["texture"], p["rect"], false, NOIR)   # Sa silhouette floue, en noir.
	_calque_decors.draw_set_transform_matrix(Transform2D.IDENTITY)              # (on remet la transformation normale)
	for c in contacts:                                           # Les petits objets : une tache douce et aplatie à leur pied.
		var largeur: float = c["largeur"]
		var hauteur := minf(largeur * CONTACT_HAUTEUR, CONTACT_HAUTEUR_MAX)     # (aplatie, jamais trop haute)
		var rect := Rect2(c["centre"] + deplacement(c) - Vector2(largeur, hauteur) / 2.0, Vector2(largeur, hauteur))   # Centrée sur le pied (qui suit l'objet s'il glisse).
		_calque_decors.draw_texture_rect(tache(), rect, false, NOIR)   # En noir (le groupe la rend transparente, comme les autres).


# Dessine la petite ombre ronde sous chaque personnage (un peu allongée du côté opposé au soleil).
func _dessiner_personnages() -> void:
	if soleil_actuel.is_empty():                                 # (pas encore de soleil : rien)
		return
	var penche: float = soleil_actuel["penche"]                  # Le soleil de côté.
	var largeur := LARGEUR_PERSO + absf(penche) * 10.0           # Soleil bas : l'ombre s'allonge un peu...
	var decalage := Vector2(penche * 6.0, -1.0)                  # ... et glisse du côté de l'ombre.
	for p in personnages:                                        # Chaque personnage :
		if not is_instance_valid(p) or p.get_parent() != zone or not p.visible:  # (parti ou caché : rien)
			continue
		var centre := p.position + Vector2(0, PIED_PERSO) + decalage  # Sous ses pieds.
		var rect := Rect2(centre - Vector2(largeur, HAUTEUR_PERSO) / 2.0, Vector2(largeur, HAUTEUR_PERSO))
		_calque_persos.draw_texture_rect(tache(), rect, false, NOIR)  # La tache ronde, en noir.


# ------------------------------------------------------------------ LES OBJETS QUI ONT UNE OMBRE

# Vrai si ce décor (sa fiche du catalogue et son rectangle d'image) doit avoir une ombre.
# Règle : la fiche peut le dire (« ombre »: true / false) ; sinon, oui pour un objet haut ou d'au moins 40 px de haut,
# non pour un objet tout plat, animé, ou de l'intérieur des maisons.
static func a_une_ombre(fiche: Dictionary, region: Rect2) -> bool:
	if fiche.has("ombre"):                                       # La fiche le dit : on obéit.
		return fiche["ombre"]
	if fiche.get("au_sol", false) or fiche.has("images"):        # Tout plat, ou animé (roue, flammes) : non.
		return false
	if fiche.get("categorie", "") == "interieur":                # Meuble d'intérieur : non (pas de soleil dedans).
		return false
	return fiche.get("haut", false) or region.size.y >= HAUTEUR_MIN  # Haut : oui.


# L'ombre d'un décor : sa silhouette floue, posée à son pied ({} s'il n'a pas d'ombre).
func _porteur_decor(d: Decor, planches: Dictionary) -> Dictionary:
	if d.fiche.is_empty():                                       # (décor inconnu : rien)
		return {}
	var region := CatalogueDecors.region_de(d.type, d.variante)  # Le rectangle de son dessin dans la planche.
	if not a_une_ombre(d.fiche, region):                         # Pas d'ombre pour lui.
		return {}
	var coin := d.coin_dessin(region)                            # Le coin haut-gauche du dessin (depuis la position).
	var pied := d.position + Vector2(0, coin.y + region.size.y)  # Le pied : le bas du dessin (là où il touche le sol).
	var texture := silhouette(d.fiche["image"], region, planches)  # Sa silhouette floue (fabriquée une fois).
	var rect := Rect2(coin.x - MARGE, -region.size.y - MARGE, region.size.x + 2 * MARGE, region.size.y + 2 * MARGE)  # Où la poser (depuis le pied).
	if texture == null:                                          # Image illisible (ex : tests sans écran) :
		texture = tache()                                        #   une tache ronde au pied, à la place.
		rect = Rect2(coin.x, -region.size.y * 0.5, region.size.x, region.size.y * 0.5)
	return {"noeud": d, "texture": texture, "rect": rect, "pied": pied, "base": d.position}


# Vrai si ce décor, trop petit pour une ombre de soleil, doit avoir une OMBRE DE CONTACT (une tache douce à son pied).
# Non pour : un objet tout plat (tapis, dalle), animé (flammes), une touffe d'herbe (son ombre est déjà dans son dessin), une clôture,
# ou si sa fiche dit « ombre »: false.
static func a_une_ombre_de_contact(fiche: Dictionary) -> bool:
	if fiche.is_empty() or fiche.get("ombre", true) == false:    # Pas de fiche (animal : il a la sienne), ou « pas d'ombre » demandé.
		return false
	if fiche.get("au_sol", false) or fiche.has("images") or fiche.get("ecarte", false):   # Plat, animé ou touffe d'herbe.
		return false
	if fiche.get("aligne_tuile", false):                         # Clôtures et portails : des lignes fines (des taches sous chaque morceau faisaient sale).
		return false
	return true                                                  # Tout le reste de ce qui est posé : oui.


# L'ombre de contact d'un décor : {"centre", "largeur"} ({} s'il n'en a pas).
func _contact_decor(d: Decor, planches := {}) -> Dictionary:
	if not a_une_ombre_de_contact(d.fiche):                      # Pas pour lui.
		return {}
	var region := CatalogueDecors.region_de(d.type, d.variante)  # Le rectangle de son dessin.
	var coin := d.coin_dessin(region)                            # Son coin haut-gauche (depuis la position).
	var plein := partie_visible(d.fiche["image"], region, planches)        # Ce qu'on voit vraiment (certains dessins ont des lignes vides en bas).
	var largeur := plein.size.x * float(d.fiche.get("ombre_large", CONTACT_LARGEUR))   # (un rocher bombé : une ombre plus large que lui, sinon elle est cachée, #14)
	var hauteur := minf(largeur * CONTACT_HAUTEUR, CONTACT_HAUTEUR_MAX)
	var bas := bas_du_corps(d.fiche["image"], region, planches)   # Le bas du CORPS de l'objet (sans un petit caillou qui dépasse dessous, #14).
	var centre := d.position + coin + Vector2(plein.position.x + plein.size.x / 2.0, bas + CONTACT_DEPASSE - hauteur / 2.0)   # Collée au pied : elle ne dépasse que de 3 px.
	return {"centre": centre, "largeur": largeur, "noeud": d, "base": d.position}


const CAILLOU_LARGEUR := 0.4          # Une rangée du bas plus étroite que 40 % de l'objet = un petit morceau qui dépasse (caillou, brindille).
const CAILLOU_HAUTEUR_MAX := 6        # ... et il ne compte que s'il fait 6 px de haut au plus (un pied de panneau, lui, reste le pied).

# Le bas du CORPS d'un dessin (en px depuis le haut du morceau) : le bas de ce qu'on voit, sans un petit caillou posé devant
# (la grande pierre avait son ombre sous le caillou et paraissait flotter, #14). Un pied long et fin (poteau) reste le pied.
static func bas_du_corps(chemin: String, region: Rect2, planches := {}) -> float:
	var plein := partie_visible(chemin, region, planches)        # Ce qu'on voit.
	if not planches.has(chemin):                                 # (planche pas encore lue)
		planches[chemin] = _lire_planche(chemin)
	var planche: Image = planches[chemin]
	if planche == null:                                          # Image illisible (tests sans écran) : le bas de ce qu'on voit.
		return plein.end.y
	var bas := int(plein.end.y)                                  # On remonte depuis la dernière rangée...
	var saute := 0
	while bas > plein.position.y + 1 and saute < CAILLOU_HAUTEUR_MAX and _largeur_rangee(planche, region, bas - 1) < plein.size.x * CAILLOU_LARGEUR:
		bas -= 1                                                 #   ... tant qu'elle est trop étroite.
		saute += 1
	if bas > plein.position.y + 1 and _largeur_rangee(planche, region, bas - 1) < plein.size.x * CAILLOU_LARGEUR:   # Encore étroit après 6 rangées : un vrai pied.
		return plein.end.y
	return float(bas)


# Le nombre de pixels dessinés dans une rangée (y depuis le haut du morceau).
static func _largeur_rangee(planche: Image, region: Rect2, y: int) -> int:
	var n := 0
	for x in int(region.size.x):
		if planche.get_pixel(int(region.position.x) + x, int(region.position.y) + y).a > 0.0:
			n += 1
	return n


static var _parties_visibles := {}                               # « planche|rectangle » -> la partie dessinée (mesurée une seule fois).

# La partie DESSINÉE d'un morceau de planche (sans les lignes et colonnes transparentes autour), depuis son coin haut-gauche.
static func partie_visible(chemin: String, region: Rect2, planches := {}) -> Rect2:
	var cle := "%s|%s" % [chemin, region]
	if not _parties_visibles.has(cle):
		var tout := Rect2(Vector2.ZERO, region.size)             # (image illisible : tout le morceau)
		if not planches.has(chemin):                             # La planche n'est pas encore lue : une fois par recensement.
			planches[chemin] = _lire_planche(chemin)
		var planche: Image = planches[chemin]
		if planche != null:
			var utile := planche.get_region(Rect2i(region)).get_used_rect()
			if utile.has_area():
				tout = Rect2(utile)
		_parties_visibles[cle] = tout
	return _parties_visibles[cle]


# L'ombre d'une maison : un bloc flou de la taille du mur et du toit, posé au pied du mur.
func _porteur_maison(m: Maison) -> Dictionary:
	var largeur := m.largeur * Maison.CASE                       # La largeur du mur, en pixels.
	var debord := Maison.DEBORD_TOIT                             # Le toit dépasse un peu de chaque côté.
	var haut_mur := Maison.HAUTEUR_MUR * Maison.CASE             # La hauteur du mur (96 px).
	var haut_toit := Maison.HAUT_PAN_AVANT - Maison.AVANCEE_TOIT + Maison.HAUT_BANDE_ARRIERE  # La hauteur du toit au-dessus du mur.
	var texture := _silhouette_maison(largeur, debord, haut_mur, haut_toit)   # Le bloc flou (un par taille de maison).
	var hauteur := haut_mur + haut_toit                          # La hauteur totale.
	var rect := Rect2(-debord - MARGE, -hauteur - MARGE, largeur + 2 * debord + 2 * MARGE, hauteur + 2 * MARGE)  # Depuis le pied du mur.
	return {"noeud": m, "texture": texture, "rect": rect, "pied": m.position}


# ------------------------------------------------------------------ FABRIQUER LES IMAGES (une seule fois)

# La silhouette floue d'un rectangle d'une planche d'images (null si la planche ne se lit pas).
static func silhouette(chemin: String, region: Rect2, planches := {}) -> Texture2D:
	var cle := "%s|%s" % [chemin, region]                        # Une clé par dessin.
	if _silhouettes.has(cle):                                    # Déjà fabriquée : on la reprend.
		return _silhouettes[cle]
	if not planches.has(chemin):                                 # La planche n'est pas encore lue :
		planches[chemin] = _lire_planche(chemin)                 #   on la lit (une fois par recensement).
	var planche: Image = planches[chemin]
	var texture: Texture2D = null                                # (null = illisible)
	if planche != null:
		var r := Rect2i(region).intersection(Rect2i(Vector2i.ZERO, planche.get_size()))  # (sans sortir de la planche)
		var image := Image.create_empty(r.size.x + 2 * MARGE, r.size.y + 2 * MARGE, false, Image.FORMAT_RGBA8)  # Une image vide, avec une marge.
		image.blit_rect(planche, r, Vector2i(MARGE, MARGE))      # Le dessin, au milieu.
		_adoucir(image)                                          # Les bords flous.
		texture = ImageTexture.create_from_image(image)          # Prête à dessiner.
	_silhouettes[cle] = texture                                  # Gardée pour la prochaine fois.
	return texture


# Le bloc flou d'une maison (mur + toit qui dépasse un peu), pour une taille donnée.
static func _silhouette_maison(largeur: int, debord: int, haut_mur: int, haut_toit: int) -> Texture2D:
	var cle := "maison|%d|%d|%d|%d" % [largeur, debord, haut_mur, haut_toit]   # Une clé par taille.
	if _silhouettes.has(cle):                                    # Déjà fabriqué : on le reprend.
		return _silhouettes[cle]
	var l := largeur + 2 * debord + 2 * MARGE                    # La largeur de l'image (toit + marges).
	var h := haut_mur + haut_toit + 2 * MARGE                    # Sa hauteur.
	var image := Image.create_empty(l, h, false, Image.FORMAT_RGBA8)  # Une image vide.
	image.fill_rect(Rect2i(MARGE, MARGE, largeur + 2 * debord, haut_toit), Color.WHITE)   # Le toit (plus large).
	image.fill_rect(Rect2i(MARGE + debord, MARGE + haut_toit, largeur, haut_mur), Color.WHITE)  # Le mur.
	_adoucir(image)                                              # Les bords flous.
	var texture := ImageTexture.create_from_image(image)         # Prêt à dessiner.
	_silhouettes[cle] = texture                                  # Gardé pour la prochaine fois.
	return texture


# La tache ronde et floue (un dégradé rond : noir au centre, transparent au bord). Fabriquée une fois.
static func tache() -> Texture2D:
	if _tache == null:
		var degrade := Gradient.new()                            # Le dégradé...
		degrade.set_color(0, Color(1, 1, 1, 1))                  # ... plein au centre,
		degrade.set_color(1, Color(1, 1, 1, 0))                  # ... rien au bord,
		degrade.add_point(0.5, Color(1, 1, 1, 0.8))              # ... et encore assez fort à mi-chemin.
		var t := GradientTexture2D.new()                         # Une image ronde faite avec ce dégradé.
		t.gradient = degrade
		t.fill = GradientTexture2D.FILL_RADIAL                   # Rond, depuis le centre.
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 32
		t.height = 32
		_tache = t
	return _tache


# Lit une grande planche d'images en mémoire (null si impossible, ex : tests sans écran).
static func _lire_planche(chemin: String) -> Image:
	var texture: Texture2D = Decor._texture(chemin)              # La texture (déjà chargée par les décors).
	if texture == null:
		return null
	var image := texture.get_image()                             # Ses pixels.
	if image == null or image.is_empty():                        # Rien à lire (sans écran, les pixels ne sont pas gardés).
		return null
	if image.is_compressed():                                    # Image compressée : on la décompresse.
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)                            # Format simple : rouge, vert, bleu, transparence.
	return image


# Adoucit les bords d'une image : on la réduit de moitié plusieurs fois (à chaque fois, 4 pixels voisins
# se mélangent en 1), puis on la remet à sa taille d'un coup : les bords deviennent un dégradé doux.
static func _adoucir(image: Image) -> void:
	var l := image.get_width()                                   # Sa taille d'origine.
	var h := image.get_height()
	for i in FLOU:                                               # FLOU fois de suite...
		image.resize(maxi(1, image.get_width() / 2), maxi(1, image.get_height() / 2), Image.INTERPOLATE_BILINEAR)  # ... deux fois plus petite.
	image.resize(l, h, Image.INTERPOLATE_CUBIC)                  # Remise à sa taille : bords doux.
