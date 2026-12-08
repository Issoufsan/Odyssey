# objet_mobile.gd : un OBJET QU'ON PEUT DÉPLACER (décision du 2026-12-08, « pousser / porter »).
# C'est un décor normal (il occupe sa case, se trie devant/derrière), avec en plus une « sorte » :
#   - "caisse"   : POUSSABLE case par case, façon Zelda / Pokémon. Le héros marche contre elle un court instant
#                  (PousserPorter.DELAI_POUSSEE) et elle glisse d'UNE case, seulement si la case d'arrivée est libre
#                  (pas de mur, d'objet, de villageois, d'eau, de sortie). Une caisse active les boutons au sol.
#   - "portable" : on le SOULÈVE avec E (pot, seau, sac, objet de quête) ; le héros le porte au-dessus de sa tête.
#   - "lourd"    : un gros rocher. Pour l'instant on ne peut PAS le pousser (« Trop lourd… ») ;
#                  plus tard, avec une force ou un objet (à décider avec l'histoire).
# Le héros fait le reste (voir jeu/personnages/pousser_porter.gd).
#
# Pour en poser un dans une carte :  ObjetMobile.poser_mobile(self, "caisse", Vector2i(5, 7), "caisse")

class_name ObjetMobile  # Utilisable partout sous le nom « ObjetMobile ».
extends Decor           # Un décor : il bloque sa case et se trie devant/derrière comme les autres.

signal arrive(c: Vector2i)          # Envoyé quand l'objet finit de glisser (ou est posé) sur une case.

const VITESSE_GLISSE := 64.0        # Pixels par seconde quand il glisse (une case en 0,5 s : lent et lourd, comme dans Zelda).
const SORTES := ["caisse", "portable", "lourd"]   # Les sortes possibles (voir en haut du fichier).

var sorte := "caisse"               # Sa sorte : "caisse", "portable" ou "lourd".
var nom_objet := ""                 # Son nom pour les messages et les tests (ex : « Seau »).
var en_glisse := false              # Vrai pendant qu'il glisse vers la case suivante.
var _depart := Vector2.ZERO         # Sa position (en pixels) au début de la glissade.
var _direction := Vector2i.ZERO     # Le sens de la glissade.
var _parcouru := 0.0                # Pixels déjà parcourus pendant la glissade (de 0 à 32).


# ------------------------------------------------------------------ POSER UN OBJET MOBILE

# Pose un objet mobile dans une carte, sur une case. Renvoie l'objet (ou null si la place est déjà prise).
# type : le dessin du catalogue des décors (ex : "caisse", "seau", "rocher") ; sorte : "caisse", "portable" ou "lourd".
static func poser_mobile(z: Zone, type_decor: String, c: Vector2i, sorte_objet: String, nom := "", num_variante := 0) -> ObjetMobile:
	var o := ObjetMobile.new()                                   # Un nouvel objet mobile...
	o.type = type_decor                                          # ... avec ce dessin,
	o.variante = num_variante                                    # ... cette variante,
	o.sorte = sorte_objet if sorte_objet in SORTES else "caisse" # ... cette sorte (une sorte inconnue devient une caisse),
	o.nom_objet = nom if nom != "" else type_decor               # ... ce nom,
	o.position = Vector2(c.x * CASE, (c.y + 1) * CASE)           # ... posé au coin bas-gauche de la case (comme tout décor).
	if not case_libre_pour_objet(z, c):                          # RÈGLE DU PROJET : jamais un objet dans un autre, ni dans un mur,
		o.free()                                                 #   l'eau, une sortie ou hors de la carte : on ne pose rien.
		return null
	z.add_child(o)                                               # Dans la carte (cela le construit et bloque sa case).
	return o                                                     # Renvoyé, si on veut le régler encore.


# Vrai si un objet peut arriver sur cette case (en glissant ou posé par le héros) :
# dans la carte, pas d'obstacle ni d'eau, personne ni rien dessus, et pas une sortie (on ne bouche jamais un passage).
static func case_libre_pour_objet(z: Zone, c: Vector2i, qui: Node = null) -> bool:
	if z == null:                                                # Pas de carte : non.
		return false
	if not z.est_libre(c, qui):                                  # (qui : celui qui libère la case en ce moment, le héros qui tire)                                       # Hors carte, mur, objet, villageois, eau (l'eau est « occupée ») :
		return false                                             #   non.
	var eau := z.get_node_or_null("Eau") as TileMapLayer         # Le calque de l'eau de la carte (s'il y en a un) :
	if eau and eau.get_cell_source_id(c) != -1:                  #   même un bord de mare (un seul coin d'eau) : non,
		return false                                             #   sinon l'objet paraît flotter sur l'eau.
	return z.sortie_a(c) == null                                 # Une sortie : non (sinon on ne pourrait plus partir).


# ------------------------------------------------------------------ CE QU'IL SAIT FAIRE

# Vrai si on peut le pousser (une caisse).
func poussable() -> bool:
	return sorte == "caisse"


# Vrai si on peut le soulever (pot, seau, sac...).
func portable() -> bool:
	return sorte == "portable"


# Vrai si c'est un gros rocher : on ne peut pas (encore) le bouger.
func lourd() -> bool:
	return sorte == "lourd"


# Un objet portable est « interactif » : le héros voit « [E] Soulever » au-dessus.
func est_interactif() -> bool:
	return portable() or super()


# La case où il est (sa case d'ancrage : les objets mobiles ne font qu'une case).
func case_objet() -> Vector2i:
	return case_ancrage()


# ------------------------------------------------------------------ GLISSER (pousser)

# Fait glisser l'objet d'une case dans cette direction. Renvoie vrai si la glissade commence.
# Refusé : objet lourd ou portable, glissade déjà en cours, case d'arrivée pas libre.
# qui : quelqu'un qui quitte la case d'arrivée en même temps (le héros qui TIRE la caisse : elle prend sa place).
func glisser(direction: Vector2i, qui: Node = null) -> bool:
	if not poussable() or en_glisse or zone == null:             # Pas une caisse, ou déjà en route : non.
		return false
	var depart := case_objet()                                   # Sa case...
	var arrivee := depart + direction                            # ... et celle d'à côté.
	if not case_libre_pour_objet(zone, arrivee, qui):            # Mur, eau, objet, villageois, sortie : elle ne bouge pas.
		return false
	_changer_case(depart, arrivee)                               # Il quitte sa case et réserve TOUT DE SUITE l'arrivée
	en_glisse = true                                             #   (le héros peut entrer derrière lui dans la case libérée).
	_depart = position                                           # La glissade part d'ici...
	_direction = direction                                       # ... dans ce sens...
	_parcouru = 0.0                                              # ... depuis zéro pixel.
	set_process(true)                                            # On se réveille pour l'animer.
	if Sons.has_method("jouer_effet"):                           # Le frottement du bois sur le sol (un pas sur la pierre, grave).
		Sons.jouer_effet("pas_pierre", 0.9, 0.55)
	return true


# Fait avancer la glissade (appelée à chaque image ; les tests l'appellent eux-mêmes).
func avancer_glisse(delta: float) -> void:
	if not en_glisse:                                            # Pas de glissade : rien à faire.
		return
	_parcouru = minf(_parcouru + VITESSE_GLISSE * delta, CASE)   # On avance selon le temps écoulé (jamais plus d'une case).
	var e := Reglages.echelle()                                  # Combien de pixels d'écran par pixel du jeu.
	position = _depart + Vector2(_direction) * (roundf(_parcouru * e) / e)   # Arrondi au pixel d'écran (pas de flou, pas de saccade).
	if _parcouru >= CASE:                                        # Case atteinte :
		en_glisse = false                                        #   la glissade est finie,
		position = _depart + Vector2(_direction * CASE)          #   pile sur la case,
		var ombres := zone.get_node_or_null("Ombres")            #   son ombre de contact le suit (la liste des ombres est refaite),
		if ombres:
			ombres._a_recenser = true
		arrive.emit(case_objet())                                #   on prévient (un bouton au sol, une énigme...).
		_appuyer_boutons()                                       #   et il appuie sur le bouton qui est peut-être là.


# À chaque image : la glissade, puis ce que fait tout décor (fondu, animation).
func _process(delta: float) -> void:
	avancer_glisse(delta)                                        # La glissade (si elle est en cours).
	super(delta)                                                 # Le reste (le décor se met en veille s'il n'a plus rien à faire...).
	if en_glisse:                                                # ... mais pas pendant une glissade :
		set_process(true)                                        #   on reste réveillé jusqu'au bout.


# ------------------------------------------------------------------ SOULEVER / POSER (porter)

# Le héros le soulève : il quitte le sol (sa case redevient libre). Le héros le prend ensuite dans ses bras.
func quitter_le_sol() -> void:
	if zone:                                                     # S'il est dans une carte :
		for c in _cases_prises:                                  #   chaque case prise...
			zone.liberer(c, self)                                #   ... redevient libre.
	_cases_prises.clear()                                        # Plus aucune case prise.
	if get_parent():                                             # Retiré de la carte (PAS détruit : le héros va le porter).
		get_parent().remove_child(self)


# Le héros le pose : il revient dans la carte, sur cette case, et la bloque de nouveau.
func revenir_au_sol(z: Zone, c: Vector2i) -> void:
	if get_parent():                                             # Encore dans les bras du héros :
		get_parent().remove_child(self)                          #   il le lâche.
	zone = z                                                     # Sa carte.
	z_index = 0                                                  # (Il a pu passer derrière le héros pendant le geste.)
	position = Vector2(c.x * CASE, (c.y + 1) * CASE)             # Pile au coin bas-gauche de la case.
	z.add_child(self)                                            # De retour dans la carte (déjà construit : _ready ne repasse pas).
	z.occuper(c, self)                                           # Sa case est de nouveau prise...
	_cases_prises.assign([c])                                    # ... et on s'en souvient pour la rendre.
	arrive.emit(c)                                               # On prévient (comme après une glissade).
	_appuyer_boutons()                                           # Un bouton au sol ? (seule une caisse l'enfonce : voir bouton_sol.gd)


# ------------------------------------------------------------------ OUTILS

# Il quitte une case pour une autre (dans la même carte).
func _changer_case(depart: Vector2i, arrivee: Vector2i) -> void:
	zone.liberer(depart, self)                                   # L'ancienne case est libre...
	zone.occuper(arrivee, self)                                  # ... la nouvelle est prise...
	_cases_prises.assign([arrivee])                              # ... et c'est elle qu'on rendra plus tard.


# Prévient les boutons au sol posés sur sa case (bouton_sol.gd).
func _appuyer_boutons() -> void:
	if zone == null:                                             # Pas de carte : rien à faire.
		return
	for enfant in zone.get_children():                           # Chaque chose de la carte...
		if enfant is BoutonSol and enfant.case_bouton == case_objet():   # ... un bouton sur la même case :
			enfant.appuyer(self)                                 #   on appuie dessus.
