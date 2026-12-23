# barre_vie.gd : la petite fiche d'un combattant, comme dans Pokémon :
#   NOM          Nv 5
#   [██████████░░░░]        (rouge vif, puis rouge sombre à 25 % ou moins pour le danger)
#   [██████████] PM         (le héros : barre bleue, maquette du 15/12)
#   PV 45 / 60              (seulement pour les alliés ; plus de cœurs depuis le 08/12 : la barre suffit)
#   ☠ (icônes des effets : poison...)
# À DEUX (16/12) : la fiche de celui dont ce n'est pas le tour se réduit à une LIGNE (nom, barre fine, PV) : voir reduire().
# Celle d'un ennemi montre alors sa GARDE (petits boucliers) et ses faiblesses découvertes : voir definir_garde().
# La barre DESCEND EN DOUCEUR : elle glisse vers la nouvelle valeur au lieu de sauter.

class_name BarreVie  # Utilisable partout sous le nom « BarreVie ».
extends Control      # Un élément d'interface.

const LARGEUR_MINI := 124.0        # Largeur minimum de la barre, en pixels (plus large si le nom est long).
const HAUTEUR_BARRE := 6.0         # Sa hauteur.
const HAUTEUR_PM := 4.0            # La barre des PM, plus fine.
const BLEU_PM := Color("4682dc")   # Sa couleur.
const DUREE_DESCENTE := 0.7        # Secondes pour que la barre parcoure TOUTE sa longueur (moins pour un petit coup).
const ICONES := "res://assets/graphismes/lpc/objets/icones/rpg/"
const HAUTEUR_REDUITE := 15.0      # La hauteur de la petite ligne.
const BARRE_REDUITE := Rect2(46, 5, 58, 4)   # Sa barre fine.
const ICONE_EFFET := {"poison": ICONES + "S_Poison01.png", "brulure": ICONES + "S_Fire01.png", "defense": ICONES + "S_Buff01.png"}   # Icône de chaque effet.
const ROUGE_NORMAL := Color(0.9, 0.22, 0.2)     # Rouge vif de la vie (partout : carte, combat, monstres).
const ROUGE_DANGER := Color(0.55, 0.08, 0.08)   # Rouge plus sombre à 25 % ou moins (signale le danger).

var pv_max := 10                   # Points de vie maximum.
var pv_cible := 10.0               # La valeur où la barre doit arriver.
var pv_affiche := 10.0             # La valeur montrée en ce moment (elle glisse vers pv_cible).
var montrer_valeur := false        # Vrai : on écrit « PV 45 / 80 » (pour le héros et ses alliés).
var largeur_barre := LARGEUR_MINI  # La largeur de la barre (selon la longueur du nom).
var etiquette_nom: Label           # Le nom.
var etiquette_niveau: Label        # « Nv 5 ».
var etiquette_valeur: Label        # « PV 45 / 80 ».
var ligne_effets: HBoxContainer    # Les icônes des effets.
var etiquette_pm: Label = null     # « PM 6 / 10 » (le héros seulement : les sorts coûtent des PM).
var pm := 0                        # Les PM actuels.
var effets_a_gauche := false       # Vrai : les icônes d'effets à gauche de la fiche (ennemis, au bord droit de l'écran).
var choisie := false               # Vrai : c'est la cible visée (bord brillant).
var pm_max := 0                    # Les PM maximum (0 = pas de PM : rien d'affiché).
var grande_taille := Vector2.ZERO  # Sa taille normale (elle y revient quand elle n'est plus réduite).
var reduite := false               # Vrai : une seule petite ligne (nom, barre fine, PV).
var etiquette_petite: Label        # Les PV de la petite ligne.
var garde := 0                     # Les boucliers qui restent (ennemis, combat à deux).
var garde_max := 0                 # Les boucliers au départ (0 = rien d'affiché).
var etiquette_faible: Label = null # « Faible : ? » ou « Faible : Feu ».
var place_fixe := Vector2.ZERO     # La place de la fiche (elle y revient après avoir tremblé).
var tremble := false               # Vrai pendant qu'elle tremble (après un gros coup).


# Prépare la fiche pour un combattant.
func preparer(c: Combattant, avec_valeur: bool) -> void:
	montrer_valeur = avec_valeur
	pv_max = c.pv_max
	pv_cible = c.pv                                           # Au départ, la barre est déjà à la bonne valeur.
	pv_affiche = c.pv
	mouse_filter = Control.MOUSE_FILTER_IGNORE                # La fiche ne gêne pas la souris.
	etiquette_nom = _etiquette(c.nom, 10, Color(1, 0.95, 0.85))           # Le nom, en haut à gauche...
	etiquette_nom.position = Vector2(5, 0)
	etiquette_niveau = _etiquette("Nv %d" % c.niveau, 9, StyleMenu.OR)   # ... le niveau, en haut à droite.
	etiquette_niveau.position = Vector2(5, 1)
	var police := etiquette_nom.get_theme_font("font")                   # La largeur des deux textes...
	var largeur_textes := police.get_string_size(c.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + police.get_string_size(etiquette_niveau.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	largeur_barre = maxf(LARGEUR_MINI, ceilf(largeur_textes) + 12)       # ... décide la largeur de la fiche (le nom n'est jamais coupé).
	var hauteur := 27.0 + (12.0 if avec_valeur else 0.0)      # Plus haute s'il y a la ligne « PV ».
	custom_minimum_size = Vector2(largeur_barre + 12, hauteur)
	size = custom_minimum_size
	etiquette_niveau.size.x = largeur_barre + 2
	etiquette_niveau.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiquette_valeur = _etiquette("", 9, Color(0.9, 0.9, 0.9))            # « PV 45 / 80 », sous la barre.
	etiquette_valeur.position = Vector2(5, 23)
	etiquette_valeur.size.x = largeur_barre + 2
	etiquette_valeur.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiquette_valeur.visible = avec_valeur
	if avec_valeur:                                           # Assez de place pour « PV 60 / 60 ».
		largeur_barre = maxf(largeur_barre, 58.0)
		custom_minimum_size.x = largeur_barre + 12
		size = custom_minimum_size
		etiquette_niveau.size.x = largeur_barre + 2
		etiquette_valeur.size.x = largeur_barre + 2
	if avec_valeur and c.pm_max > 0:                          # Les PM, sous les PV, avec leur barre bleue.
		pm_max = c.pm_max
		etiquette_pm = _etiquette("", 9, Color(0.9, 0.9, 0.9))
		etiquette_pm.name = "PM"
		etiquette_pm.position = Vector2(5, 42)
		etiquette_pm.size.x = largeur_barre + 2
		etiquette_pm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		custom_minimum_size.y += 18                           # (La fiche grandit d'une barre et d'une ligne.)
		size = custom_minimum_size
		definir_pm(c.pm)
	ligne_effets = HBoxContainer.new()                        # Les icônes d'effets : à droite de la fiche.
	ligne_effets.position = Vector2(largeur_barre + 15, 4)
	ligne_effets.add_theme_constant_override("separation", 1)
	add_child(ligne_effets)
	etiquette_petite = _etiquette("", 9, Color(0.9, 0.9, 0.9))            # Les PV de la petite ligne, à droite (cachés pour l'instant).
	etiquette_petite.position = Vector2(5, 0)
	etiquette_petite.size.x = largeur_barre + 2
	etiquette_petite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiquette_petite.visible = false
	_maj_texte()


# Réduit la fiche à une petite ligne (vrai), ou lui rend sa grande taille (faux).
func reduire(oui: bool) -> void:
	if not reduite:
		grande_taille = custom_minimum_size                   # (Retenue avant de la réduire.)
	reduite = oui
	etiquette_petite.visible = oui
	etiquette_niveau.visible = not oui
	etiquette_valeur.visible = montrer_valeur and not oui
	if etiquette_pm:
		etiquette_pm.visible = not oui
	etiquette_nom.position.y = -1.0 if oui else 0.0
	etiquette_nom.add_theme_font_size_override("font_size", 9 if oui else 10)
	custom_minimum_size = Vector2(grande_taille.x, HAUTEUR_REDUITE) if oui else grande_taille
	size = custom_minimum_size
	ligne_effets.position.y = 2.0 if oui else 4.0
	queue_redraw()


# La garde d'un ennemi (petits boucliers) et ses faiblesses déjà découvertes (aucune = « ? »). La 1re fois, la fiche s'agrandit d'une ligne.
func definir_garde(reste: int, au_depart: int, faiblesses: Array) -> void:
	if etiquette_faible == null:
		etiquette_faible = _etiquette("", 9, StyleMenu.OR)
		etiquette_faible.position = Vector2(5, 23)
		etiquette_faible.size.x = largeur_barre + 2
		etiquette_faible.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		custom_minimum_size.y += 12
		size = custom_minimum_size
	garde = reste
	garde_max = au_depart
	etiquette_faible.text = "Faible : %s" % (", ".join(faiblesses) if not faiblesses.is_empty() else "?")
	var police := etiquette_faible.get_theme_font("font")      # Élargit la fiche si les boucliers + « Faible » se touchent.
	var largeur_faible := ceilf(police.get_string_size(etiquette_faible.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
	var besoin := 8.0 + 11.0 * garde_max + 6.0 + largeur_faible
	if besoin > largeur_barre:
		largeur_barre = besoin
		custom_minimum_size.x = largeur_barre + 12
		size = custom_minimum_size
		etiquette_niveau.size.x = largeur_barre + 2
		etiquette_faible.size.x = largeur_barre + 2
		ligne_effets.position.x = -4.0 - 12.0 * ligne_effets.get_child_count() if effets_a_gauche else largeur_barre + 15.0
	queue_redraw()


# Une étiquette de texte (avec un contour sombre pour bien se lire).
func _etiquette(texte: String, taille_police: int, couleur: Color) -> Label:
	var e := Label.new()
	e.text = texte
	e.add_theme_font_size_override("font_size", taille_police)
	e.add_theme_color_override("font_color", couleur)
	e.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
	e.add_theme_constant_override("outline_size", 3)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(e)
	return e


# Nouvelle valeur de vie : la barre va y glisser doucement.
func definir_pv(nouveaux_pv: int) -> void:
	pv_cible = clampf(nouveaux_pv, 0, pv_max)


# Nouveaux PM : le texte « PM 6 / 10 » change tout de suite.
func definir_pm(nouveaux_pm: int) -> void:
	pm = nouveaux_pm
	queue_redraw()                                            # (La barre bleue suit.)
	if etiquette_pm:
		etiquette_pm.text = "PM %d / %d" % [nouveaux_pm, pm_max]


# Vrai quand la barre est arrivée à sa valeur (plus d'animation en cours).
func arrivee() -> bool:
	return is_equal_approx(pv_affiche, pv_cible)


# La couleur de la barre : rouge partout, plus sombre à 25 % ou moins pour montrer le danger.
static func couleur(part: float) -> Color:
	if part > 0.25:                                           # Au-dessus du quart de vie :
		return ROUGE_NORMAL                                   #   rouge vif normal.
	return ROUGE_DANGER                                       # 25 % ou moins : rouge sombre de danger.


# Met à jour les icônes d'effets (poison...). "effets" : nom → tours restants. "defense" : il se défend.
func maj_effets(effets: Dictionary, defense := false) -> void:
	for ancienne in ligne_effets.get_children():              # On enlève les anciennes icônes.
		ligne_effets.remove_child(ancienne)
		ancienne.queue_free()
	var noms := effets.keys()
	if defense:
		noms.append("defense")                                # La défense a aussi son icône (bouclier).
	for nom_effet in noms:
		var icone := TextureRect.new()
		icone.texture = load(ICONE_EFFET.get(nom_effet, ICONES + "S_Magic01.png"))
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE    # On la réduit...
		icone.custom_minimum_size = Vector2(11, 11)           # ... à 11 × 11 pixels.
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.tooltip_text = nom_effet                        # (Survol à la souris : son nom.)
		icone.name = nom_effet                                # (Pour les tests.)
		ligne_effets.add_child(icone)
	ligne_effets.position.x = -4.0 - 12.0 * noms.size() if effets_a_gauche else largeur_barre + 15.0


# Allume ou éteint le bord de la fiche (la cible visée).
func choisir(oui: bool) -> void:
	choisie = oui
	queue_redraw()


# À chaque image : la barre glisse vers sa valeur cible.
func _process(delta: float) -> void:
	if arrivee():
		return
	var vitesse := pv_max / DUREE_DESCENTE                    # PV par seconde.
	pv_affiche = move_toward(pv_affiche, pv_cible, vitesse * delta)
	if absf(pv_affiche - pv_cible) < 0.01:
		pv_affiche = pv_cible                                 # (Arrivée : on tombe pile sur la valeur, sans miette de calcul.)
	_maj_texte()
	queue_redraw()                                            # On redessine la barre.


func _maj_texte() -> void:
	etiquette_valeur.text = "PV %d / %d" % [roundi(pv_affiche), pv_max]
	etiquette_petite.text = str(roundi(pv_affiche))           # (La petite ligne : les PV seuls.)


# Un gros coup : la fiche tremble un instant (puis revient à sa place).
func trembler() -> void:
	if tremble:
		return                                                # (Elle tremble déjà.)
	tremble = true
	place_fixe = position
	var t := create_tween()
	for k in 6:                                               # 6 petites secousses de gauche à droite...
		t.tween_property(self, "position", place_fixe + Vector2(3.0 if k % 2 == 0 else -3.0, 0), 0.04)
	t.tween_property(self, "position", place_fixe, 0.04)      # ... puis retour à sa place.
	t.tween_callback(func(): tremble = false)


# Dessine le fond de la fiche et la barre.
func _draw() -> void:
	draw_style_box(StyleMenu.boite(Color(StyleMenu.NOIR, 0.92), StyleMenu.OR_VIF if choisie else StyleMenu.BORD_OR, 2 if choisie else 1), Rect2(Vector2.ZERO, size))   # Le fond sombre arrondi et son bord doré (plus vif si elle est visée).
	var fond_barre := BARRE_REDUITE if reduite else Rect2(6, 17, largeur_barre, HAUTEUR_BARRE)
	draw_rect(fond_barre.grow(1), Color(0.02, 0.02, 0.02))                            # Le creux noir de la barre.
	draw_rect(fond_barre, Color(0.25, 0.2, 0.18))
	var part := pv_affiche / maxf(1.0, pv_max)                                        # La part de vie (0 à 1).
	if part > 0.0:
		var plein := Rect2(fond_barre.position, Vector2(maxf(1.0, fond_barre.size.x * part), fond_barre.size.y))
		draw_rect(plein, couleur(part))                                               # La vie en rouge (plus sombre sous 25 %).
		draw_rect(Rect2(plein.position, Vector2(plein.size.x, 1)), Color(1, 1, 1, 0.35))   # Un reflet clair en haut.
	for k in garde_max:                                                               # La garde : un petit bouclier par point (gris = perdu).
		var b := Vector2(8 + 11 * k, 27)
		var plein_b := k < garde
		draw_colored_polygon([b, b + Vector2(8, 0), b + Vector2(8, 5), b + Vector2(4, 9), b + Vector2(0, 5)], Color("8fc4ff") if plein_b else Color(0.3, 0.3, 0.34))
		draw_line(b + Vector2(4, 1), b + Vector2(4, 7), Color(1, 1, 1, 0.55 if plein_b else 0.12), 1.0)
	if pm_max > 0 and not reduite:                                                    # La barre des PM, en bleu.
		var fond_pm := Rect2(6, 38, largeur_barre, HAUTEUR_PM)
		draw_rect(fond_pm.grow(1), Color(0.02, 0.02, 0.02))
		draw_rect(Rect2(fond_pm.position, Vector2(largeur_barre * pm / pm_max, HAUTEUR_PM)), BLEU_PM)
