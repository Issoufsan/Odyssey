# combat.gd : l'ÉCRAN DE COMBAT tour par tour (écran séparé, comme Pokémon ou Final Fantasy).
# Utilisation depuis la carte :
#     var resultat := await EcranCombat.lancer(monde, ["loup", "gobelin"], {"intro": "Des loups !"})
#     → renvoie "victoire", "defaite" ou "fuite". Le héros revient sur la carte, à la même place.
#
# Déroulement :
#   1. Transition : la caméra de la carte zoome sur le héros, flash blanc, l'écran de combat apparaît
#      (fond de prairie, le héros à gauche en bas, les ennemis à droite en haut).
#   2. Chaque tour, tout le monde joue dans l'ordre de sa VITESSE (le plus rapide d'abord).
#      Le héros choisit : Attaquer (3 attaques, chacune avec un élément), Défendre, Objet (potion), Fuir.
#      Au clavier/manette (flèches + E, Échap = retour) ou à la souris (clic sur les boutons et sur les ennemis).
#   3. Fin : victoire (écran de BUTIN : XP, pièces, objets, « Niveau supérieur ! »), défaite (réveil au point de retour,
#      10 % des pièces perdues, jamais d'objet), ou fuite.
# Options d'un combat venu de la carte (monstre_carte.gd) : "avantage" = "avantage" (le héros joue seul au 1er tour),
# "desavantage" (les monstres jouent seuls au 1er tour) ou "" (normal).
#
# Repris de l'ancienne version (archives/version_1/jeu/combat/combat.gd) : le zoom + flash d'entrée, l'arrivée
# des combattants en glissant, les estrades ovales, la course vers la cible puis le retour, les chiffres de dégâts
# qui montent, « CRITIQUE ! » avec tremblement, le choix de la cible avec la flèche ▼ et les autres ennemis assombris.
# Nouveau : les éléments (×2 / ×0,5), l'ordre selon la vitesse, la fiche nom + niveau + barre de chaque combattant,
# Défendre, la potion, la souris, la séparation des calculs (testables) et du dessin.

class_name EcranCombat  # Utilisable partout sous le nom « EcranCombat ».
extends CanvasLayer     # Une couche dessinée par-dessus la carte.

signal action_choisie(action: Dictionary)   # Envoyé quand le joueur a choisi ce que fait son combattant.
signal continuer                             # Envoyé quand le joueur appuie pour continuer (écran de victoire).
signal coup_porte(attaquant: Combattant, cible: Combattant)   # Envoyé à l'instant où un coup porte (pour les tests).

const SCENE := "res://jeu/combat/combat.tscn"                 # La scène de cet écran.
const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles de la carte (pour l'herbe du fond).
const ICONE_POTION := "res://assets/graphismes/lpc/objets/icones/rpg/P_Red01.png"
const LARGEUR := 640.0                                        # Taille de l'écran du jeu.
const HAUTEUR := 360.0
const PLACES_ALLIES := [Vector2(150, 262), Vector2(78, 246)]  # Les pieds du héros (et d'un compagnon, plus tard).
const PLACES_ENNEMIS := {                                     # Les pieds des ennemis, selon leur nombre.
	1: [Vector2(500, 172)],
	2: [Vector2(450, 178), Vector2(560, 166)],
	3: [Vector2(420, 188), Vector2(505, 152), Vector2(580, 188)],   # (Le 2e au fond : les autres devant lui.)
}
const HAUT_PANNEAU := 296.0                                   # Le haut du panneau du bas (message + menu).
const SOIN_POTION := 20                                       # PV rendus par une potion de soin (comme dans le sac : un cœur).
const POTION := "potion_soin"                                 # L'objet du sac utilisé par le bouton « Objet ».
const MULTIPLICATEUR_CRITIQUE := 1.5                          # Coup critique : dégâts × 1,5.
const TOURS_POISON := 3                                       # Le poison dure 3 tours.
const ECART_DEVANT := 2.0                                     # En attaquant : l'espace (pixels) entre l'attaquant et sa cible.

var allies: Array[Combattant] = []     # Le héros (et plus tard ses compagnons).
var ennemis: Array[Combattant] = []    # Les ennemis.
var visuels := {}                      # Combattant → son dessin (CombattantVisuel).
var fiches := {}                       # Combattant → sa fiche (BarreVie).
var potions := 3                       # Les potions de test.
var options := {}                      # Les options du combat (intro, fuite possible...).
var rapide := false                    # Tests : aucune attente, aucune animation à attendre.
var choix_auto := Callable()           # Tests : une fonction qui choisit l'action du héros à la place du joueur.
var resultat := ""                     # "victoire", "defaite" ou "fuite" à la fin.
var xp_gagnee := 0                     # L'expérience gagnée.
var pieces_gagnees := 0                # Les pièces gagnées.
var journal: Array[String] = []        # Tous les messages écrits pendant le combat, dans l'ordre.
var boss := false                      # Vrai : combat de boss (le gestionnaire audio joue la musique de boss).
var objets_gagnes := {}                # Le butin des ennemis vaincus : objet → nombre.
var donner_gains := false              # Vrai (combat venu de la carte) : l'XP, les pièces et le butin vont au héros à la victoire.
var niveaux_gagnes := 0                # Les niveaux gagnés à la fin du combat (pour « Niveau supérieur ! »).
var objets_perdus := {}                # Le butin qui n'a pas trouvé de place dans le sac (plein).
var potions_bues := 0                  # Les potions bues pendant le combat (retirées du sac à la fin).
var hasard_butin: RandomNumberGenerator = null   # Tests : un hasard fixé pour les pièces et le butin.

# Ce qu'on voit.
var plateau: Node2D                    # Le décor et les combattants (c'est lui qui tremble).
var interface: Control                 # Les fiches, le panneau du bas, les textes flottants.
var message: Label                     # Le message du panneau du bas (« Que doit faire Héros ? »).
var aide: Label                        # La petite aide sous le message (description de l'attaque survolée).
var grille: GridContainer              # Les boutons du menu (2 colonnes).
var curseur: Label                     # La flèche ▼ au-dessus de l'ennemi visé.
var voile: ColorRect                   # Pour le flash blanc et les fondus au noir.
var texte_voile: Label                 # Le texte sur l'écran noir (« Vous vous réveillez... »).

# Le menu.
var boutons: Array[Button] = []        # Les boutons affichés.
var choix := 0                         # Le bouton choisi au clavier.
var retour_menu := Callable()          # Ce que fait « Échap » dans le menu affiché (revenir au menu d'avant).
var visee := false                     # Vrai pendant le choix de la cible.
var cibles: Array[Combattant] = []     # Les cibles possibles.
var cible := 0                         # La cible choisie.
var action_en_attente := {}            # L'attaque choisie, en attente de sa cible.
var attend_continuer := false          # Vrai sur l'écran de victoire (on attend un appui).
var actif: Combattant = null           # Le combattant dont c'est le tour.


# ===========================================================================
# 1. LANCER UN COMBAT DEPUIS LA CARTE
# ===========================================================================

# Lance un combat contre une liste d'ennemis (identifiants de Combattant.ENNEMIS).
# options : "intro" (texte), "fuite_possible" (vrai par défaut), "retour_defaite" ([scène, case, regard]),
#           "rapide" et "choix_auto" (pour les tests).
static func lancer(monde: Monde, ids_ennemis: Array, opts := {}) -> String:
	var heros := monde.heros
	var case_depart := heros.case                          # On retient la place du héros sur la carte...
	var regard_depart := heros.regard                      # ... et sa direction.
	monde.en_scene = true                                  # Le héros ne bouge plus pendant le combat.
	var ecran: EcranCombat = load(SCENE).instantiate()
	ecran.rapide = opts.get("rapide", false)
	ecran.choix_auto = opts.get("choix_auto", Callable())
	ecran.hasard_butin = opts.get("hasard", null)          # (Tests : un hasard fixé pour le butin.)
	ecran.donner_gains = true                              # L'XP, les pièces et le butin iront au héros.
	var heros_combat := Progression.combattant()           # Le VRAI héros : niveau, stats, cœurs, PM, armure.
	var equipe: Array[Combattant] = [heros_combat]
	var adversaires: Array[Combattant] = []
	for id in ids_ennemis.slice(0, 3):                     # 3 ennemis au plus.
		adversaires.append(Combattant.ennemi(id))
	ecran.preparer(equipe, adversaires, opts, heros.dossier_apparence, heros.look)
	ecran.potions = Sac.compter(POTION)                    # Les potions : celles du sac.
	ecran.boss = opts.get("boss", Sons.est_boss(ids_ennemis))   # Boss ? (option "boss", sinon d'après les ennemis : voir sons.gd.)
	monde.add_child(ecran)
	Sons.jouer_effet("rencontre")                          # Le son de rencontre (la musique de combat arrive en fondu).
	await ecran.entree(heros.camera)                       # Zoom + flash.
	var fin: String = await ecran.deroulement()            # Le combat lui-même.
	EtatHeros.pv = heros_combat.pv                         # Le héros garde la vie qui lui reste (ses cœurs sur la carte)...
	Progression.pm = heros_combat.pm                       # ... ses PM...
	if ecran.potions_bues > 0:                             # ... et les potions bues sont retirées du sac.
		Sac.retirer(POTION, ecran.potions_bues)
	await ecran.fondu(1.0)                                 # Noir.
	heros.camera.zoom = Vector2.ONE                        # La caméra de la carte redevient normale.
	if fin == "defaite":                                   # DÉFAITE : réveil au point de retour (ou celui du combat).
		var perte := Progression.perte_defaite(EtatHeros.pieces)   # 10 % des pièces perdues (jamais d'objet).
		EtatHeros.pieces -= perte
		EtatHeros.soigner_tout()                           # Il se réveille en pleine forme (PV et PM).
		monde.voile.color.a = 1.0                          # (L'écran du monde reste noir pendant le voyage.)
		ecran.queue_free()
		var r: Array = opts.get("retour_defaite", Progression.point_de_retour)
		await monde.voyager(r[0], r[1], r[2])
		monde.en_scene = false
		monde.dialogue.ouvrir([texte_reveil(opts.has("retour_defaite"), perte)])
		return fin
	if heros.case != case_depart:                          # (Sécurité : le héros retrouve exactement sa case.)
		heros.position = Personnage.centre(case_depart)
	heros.regard = regard_depart
	heros.apparence.arreter(regard_depart)
	ecran.cacher_tout()                                    # On ne garde que le voile noir...
	await ecran.fondu(0.0)                                 # ... qui s'efface : la carte réapparaît.
	ecran.queue_free()
	monde.en_scene = false
	if fin == "victoire" and ecran.niveaux_gagnes > 0 and not ecran.rapide:   # Un niveau de plus : la fenêtre du Système s'ouvre.
		FenetreStats.ouvrir(monde, true)
	return fin


# Le message du réveil après une défaite (entraînement ou vrai combat, avec les pièces perdues).
static func texte_reveil(entrainement: bool, perte: int) -> String:
	var texte := "Vous vous réveillez, un peu sonné... L'entraînement, ça forge !" if entrainement else "Vous vous réveillez, le corps endolori. Quelqu'un vous a ramené à l'abri..."
	if perte > 0:                                          # Les pièces perdues (10 %).
		texte += " (%d pièce%s perdue%s)" % [perte, "s" if perte > 1 else "", "s" if perte > 1 else ""]
	return texte


# ===========================================================================
# 2. FABRIQUER L'ÉCRAN
# ===========================================================================

# Prépare l'écran pour une équipe et des ennemis.
func preparer(equipe: Array[Combattant], adversaires: Array[Combattant], opts := {}, dossier := "", look: ApparenceHeros = null) -> void:
	allies = equipe
	ennemis = adversaires
	options = opts
	add_to_group("ecran_combat")                           # (Le gestionnaire audio joue la musique de combat tant qu'il est là.)
	layer = 50                                             # Au-dessus de la carte et de son interface.
	plateau = Node2D.new()
	add_child(plateau)
	_dessiner_fond()
	for i in allies.size():                                # Le héros (et ses compagnons), à gauche en bas.
		_ajouter_visuel(allies[i], PLACES_ALLIES[mini(i, PLACES_ALLIES.size() - 1)], dossier, look)
	var places: Array = PLACES_ENNEMIS[clampi(ennemis.size(), 1, 3)]
	for i in ennemis.size():                               # Les ennemis, à droite en haut.
		_ajouter_visuel(ennemis[i], places[i])
	interface = Control.new()                              # Tout ce qui est « interface », par-dessus.
	interface.size = Vector2(LARGEUR, HAUTEUR)
	interface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.z_index = 1500                               # Toujours devant les combattants (même celui qui attaque).
	add_child(interface)
	for c in allies + ennemis:                             # La fiche de chaque combattant.
		var f := BarreVie.new()
		interface.add_child(f)
		f.preparer(c, c.est_allie)                         # (« PV 45 / 80 » seulement pour les alliés.)
		fiches[c] = f
	_construire_panneau()
	curseur = _etiquette("▼", 16, Color(1, 0.9, 0.4))      # La flèche de visée.
	curseur.visible = false
	interface.add_child(curseur)
	voile = ColorRect.new()                                # Le voile (flash, fondus).
	voile.size = Vector2(LARGEUR, HAUTEUR)
	voile.color = Color(1, 1, 1, 0)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile.z_index = 2000                                   # Par-dessus TOUT (combattants et interface).
	add_child(voile)
	texte_voile = _etiquette("", 16, Color(0.95, 0.9, 0.8))
	texte_voile.size = Vector2(LARGEUR, HAUTEUR)
	texte_voile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte_voile.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte_voile.z_index = 2001
	add_child(texte_voile)
	_placer_fiches()


# Le fond : un ciel, des collines, une lisière d'arbres et une prairie (les tuiles d'herbe de la carte).
func _dessiner_fond() -> void:
	var ciel := Node2D.new()
	ciel.draw.connect(func():                              # Dessiné une seule fois :
		for y in 14:                                       # le ciel, en bandes du bleu au jaune pâle (dégradé),
			var t := y / 13.0
			ciel.draw_rect(Rect2(-20, y * 8 - 20 * int(y == 0), LARGEUR + 40, 8 + 20 * int(y == 0)), Color(0.45, 0.68, 0.92).lerp(Color(0.93, 0.92, 0.78), t))   # (Plus large que l'écran : rien ne se voit derrière quand il tremble.)
		var collines := PackedVector2Array([Vector2(-20, 112)])   # des collines bleutées au loin,
		for x in range(-20, 681, 20):
			collines.append(Vector2(x, 96 + sin(x * 0.013) * 10 + sin(x * 0.041) * 4))
		collines.append(Vector2(LARGEUR + 20, 140))
		collines.append(Vector2(-20, 140))
		ciel.draw_colored_polygon(collines, Color(0.48, 0.62, 0.62))
		for k in 36:                                       # et une lisière d'arbres sombres (des ronds serrés).
			var x := k * 20.0 - 20.0 + fmod(k * 7.0, 11.0)
			var r := 13.0 + fmod(k * 5.0, 7.0)
			ciel.draw_circle(Vector2(x, 122 - fmod(k * 3.0, 6.0)), r, Color(0.2, 0.38, 0.24))
		ciel.draw_rect(Rect2(-20, 122, LARGEUR + 40, 20), Color(0.2, 0.38, 0.24)))
	plateau.add_child(ciel)
	var herbe := TileMapLayer.new()                        # La prairie : les tuiles d'herbe de la carte.
	herbe.tile_set = TUILES
	for x in range(-1, 22):                                # (Une colonne de plus de chaque côté et une rangée en bas : pour les tremblements.)
		for y in range(4, 13):
			herbe.set_cell(Vector2i(x, y), 0, Vector2i(21 + (x + y) % 3, 11))
	herbe.position = Vector2(0, 8)                         # (L'herbe commence juste sous les arbres.)
	plateau.add_child(herbe)
	var sol := Node2D.new()                                # Les deux estrades ovales (comme les vieux Pokémon).
	sol.draw.connect(func():
		_ovale(sol, Vector2(150, 270), Vector2(92, 22), Color(0.12, 0.2, 0.08, 0.35))   # Sous le héros.
		_ovale(sol, Vector2(505, 182), Vector2(135, 28), Color(0.12, 0.2, 0.08, 0.35)))  # Sous les ennemis.
	plateau.add_child(sol)


# Dessine un ovale plein.
func _ovale(sur: Node2D, centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for k in 40:
		var angle := TAU * k / 40.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	sur.draw_colored_polygon(points, couleur)


# Ajoute le dessin d'un combattant à sa place.
func _ajouter_visuel(c: Combattant, ou: Vector2, dossier := "", look: ApparenceHeros = null) -> void:
	var v := CombattantVisuel.new()
	v.preparer(c, dossier, look)
	v.place = ou
	v.position = ou
	v.z_index = int(ou.y)                                  # Les plus bas à l'écran sont dessinés devant.
	plateau.add_child(v)
	visuels[c] = v


# Le panneau du bas : le message (à gauche) et le menu (à droite).
func _construire_panneau() -> void:
	var panneau := Panel.new()
	panneau.position = Vector2(4, HAUT_PANNEAU)
	panneau.size = Vector2(LARGEUR - 8, HAUTEUR - HAUT_PANNEAU - 4)
	panneau.add_theme_stylebox_override("panel", _style(Color(0.09, 0.07, 0.06, 0.95), Color(0.85, 0.7, 0.45)))
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.add_child(panneau)
	message = _etiquette("", Reglages.police(11), Color.WHITE)
	message.position = Vector2(14, HAUT_PANNEAU + 5)
	message.size = Vector2(350, 20)
	message.clip_text = true
	interface.add_child(message)
	aide = _etiquette("", Reglages.police(9), Color(0.78, 0.75, 0.68))
	aide.position = Vector2(14, HAUT_PANNEAU + 24)
	aide.size = Vector2(350, 34)
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interface.add_child(aide)
	grille = GridContainer.new()                           # Les boutons, en 2 colonnes, à droite.
	grille.columns = 2
	grille.position = Vector2(372, HAUT_PANNEAU + 5)
	grille.add_theme_constant_override("h_separation", 4)
	grille.add_theme_constant_override("v_separation", 3)
	interface.add_child(grille)


# Une étiquette de texte avec contour sombre.
func _etiquette(texte: String, taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.text = texte
	e.add_theme_font_size_override("font_size", taille)
	e.add_theme_color_override("font_color", couleur)
	e.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	e.add_theme_constant_override("outline_size", 4)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e


# Un style de cadre : fond + bordure.
func _style(fond: Color, bord: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s


# Place chaque fiche : celle du héros à sa droite, celles des ennemis au-dessus de leur tête.
func _placer_fiches() -> void:
	for c in fiches:
		var f: BarreVie = fiches[c]
		var v: CombattantVisuel = visuels[c]
		if c.est_allie:
			# À GAUCHE du héros, à hauteur de sa poitrine (à droite, elle cachait l'ennemi qui vient le frapper).
			f.position = Vector2(maxf(4.0, v.place.x - 44.0 - f.size.x), v.place.y - 60.0)
		else:
			var x := clampf(v.place.x - f.size.x / 2, 4, LARGEUR - f.size.x - 18)   # (jamais hors de l'écran)
			f.position = Vector2(x, v.place.y - v.hauteur() - f.size.y - 8)


# Cache tout sauf le voile (pour le fondu de sortie).
func cacher_tout() -> void:
	plateau.visible = false
	interface.visible = false
	texte_voile.text = ""


# ===========================================================================
# 3. ENTRÉE ET FONDUS
# ===========================================================================

# La transition d'entrée : la caméra de la carte zoome sur le héros, flash blanc, l'écran de combat apparaît.
func entree(camera: Camera2D) -> void:
	if rapide:
		_message("Le combat commence !")
		if camera:
			camera.zoom = Vector2(3, 3)                    # (Le zoom, d'un coup : les tests vérifient qu'il revient à la normale.)
		return
	plateau.visible = false                                # D'abord on voit encore la carte...
	interface.visible = false
	if camera:
		var z := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		z.tween_property(camera, "zoom", Vector2(3, 3), 0.45)   # ... la caméra fonce sur le héros...
		var flash := create_tween()
		flash.tween_interval(0.25)
		flash.tween_property(voile, "color", Color(1, 1, 1, 1), 0.2)   # ... tout devient blanc...
		await z.finished
	else:
		voile.color = Color(1, 1, 1, 1)
	plateau.visible = true                                 # ... et le combat apparaît derrière le flash.
	interface.visible = true
	for c in visuels:                                      # Les combattants arrivent en glissant (repris de l'ancienne version).
		var v: CombattantVisuel = visuels[c]
		v.position = v.place + Vector2(-220 if c.est_allie else 240, 0)
		v.jouer("marche", true, 12.0)
		var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(v, "position", v.place, 0.55)
		t.tween_callback(v.jouer.bind("attente", true, 4.0))
	var fin_flash := create_tween()
	fin_flash.tween_property(voile, "color", Color(1, 1, 1, 0), 0.4)
	await _attendre(0.65)


# Fondu vers le noir (opacite = 1) ou retour à l'image (opacite = 0).
func fondu(opacite: float) -> void:
	voile.color = Color(0, 0, 0, voile.color.a if voile.color.r < 0.5 else 0.0)   # (Le voile devient noir.)
	if rapide:
		voile.color.a = opacite
		return
	var t := create_tween()
	t.tween_property(voile, "color:a", opacite, 0.35)
	await t.finished


# ===========================================================================
# 4. LES CALCULS (sans rien afficher : testés par tests/test_combat.gd)
# ===========================================================================

# Les dégâts d'une attaque. "tirage" permet aux tests d'imposer le hasard :
#   "precision" (1 à 100 ; plus grand que la précision de l'attaque = raté),
#   "critique" (1 à 100 ; inférieur ou égal à la chance de critique = critique), "variation" (0,9 à 1).
# Renvoie {"rate": bool, "degats": int, "multiplicateur": float, "critique": bool}.
static func calculer_degats(attaquant: Combattant, defenseur: Combattant, attaque: Attaque, tirage := {}) -> Dictionary:
	if TerminalDev.invincible and defenseur.est_allie:                               # Invincibilité (terminal dev) : le héros ne perd pas de PV.
		return {"rate": false, "degats": 0, "multiplicateur": 1.0, "critique": false}
	if TerminalDev.force_infinie and attaquant.est_allie and not defenseur.est_allie:   # Force infinie (terminal dev) : chaque coup met l'ennemi à 0 PV.
		return {"rate": false, "degats": maxi(1, defenseur.pv), "multiplicateur": Elements.multiplicateur(attaque.element, defenseur.element), "critique": false}
	var esquive := Progression.esquive(defenseur.vitesse, attaquant.vitesse)       # Plus rapide que l'attaquant : il esquive parfois (2 % par point, 20 % au plus).
	if int(tirage.get("precision", randi_range(1, 100))) > attaque.precision - esquive:   # Raté (ou esquivé) !
		return {"rate": true, "degats": 0, "multiplicateur": 1.0, "critique": false}
	var mult := Elements.multiplicateur(attaque.element, defenseur.element)       # ×2, ×1 ou ×0,5.
	var critique: bool = int(tirage.get("critique", randi_range(1, 100))) <= attaque.chance_critique + attaquant.bonus_critique   # (+ l'Agilité du héros)
	var variation: float = tirage.get("variation", randf_range(0.9, 1.0))         # Un peu de hasard (90 à 100 %).
	var physique := attaque.element == Elements.NEUTRE                            # Un coup physique (Force contre Défense)...
	var bonus := attaquant.force if physique else attaquant.esprit                # ... ou un coup d'élément (Esprit contre Résistance).
	var protection := defenseur.defense if physique else defenseur.resistance
	var base := maxf(1.0, attaque.puissance + bonus - protection * 0.5)           # La protection retire la moitié de sa valeur.
	var degats := base * mult * variation
	if critique:
		degats *= MULTIPLICATEUR_CRITIQUE                  # Critique : × 1,5.
	if defenseur.en_defense:
		degats *= 0.5                                      # Il se défend : ÷ 2.
	degats *= EtatHeros.part_apres_armure(defenseur.armure)   # L'armure : -4 % par point (comme Minecraft).
	return {"rate": false, "degats": maxi(1, roundi(degats)), "multiplicateur": mult, "critique": critique}


# L'ordre de jeu d'un tour : du plus RAPIDE au plus lent (à vitesse égale : les alliés d'abord).
# Les combattants à terre ne jouent pas.
static func ordre_des_tours(tous: Array) -> Array:
	var vivants := []
	for i in tous.size():
		if tous[i].est_vivant():
			vivants.append([tous[i], i])                   # (On garde la place d'origine pour départager.)
	vivants.sort_custom(func(a, b):
		if a[0].vitesse != b[0].vitesse:
			return a[0].vitesse > b[0].vitesse             # Le plus rapide d'abord.
		if a[0].est_allie != b[0].est_allie:
			return a[0].est_allie                          # Égalité : l'allié d'abord.
		return a[1] < b[1])                                # Sinon : l'ordre d'origine.
	return vivants.map(func(p): return p[0])


# La chance de fuir, en % : 60 %, plus 5 % par point de vitesse d'avance sur l'ennemi le plus rapide (25 à 95 %).
static func chance_de_fuite(equipe: Array, adversaires: Array) -> int:
	var v_equipe := 0
	for c in equipe:
		if c.est_vivant():
			v_equipe = maxi(v_equipe, c.vitesse)
	var v_adv := 0
	for c in adversaires:
		if c.est_vivant():
			v_adv = maxi(v_adv, c.vitesse)
	return clampi(60 + (v_equipe - v_adv) * 5, 25, 95)


# "victoire" si tous les ennemis sont à terre, "defaite" si toute l'équipe est à terre, sinon "".
static func etat(equipe: Array, adversaires: Array) -> String:
	if not adversaires.any(func(c): return c.est_vivant()):
		return "victoire"
	if not equipe.any(func(c): return c.est_vivant()):
		return "defaite"
	return ""


# ===========================================================================
# 5. LA BOUCLE DU COMBAT
# ===========================================================================

func deroulement() -> String:
	await _dire(options.get("intro", _intro_par_defaut()), 1.2)
	var tour := 0                                          # Le numéro du tour.
	while true:
		tour += 1
		for c in ordre_des_tours(allies + ennemis):        # Chacun son tour, selon la vitesse.
			if not c.est_vivant():                         # (Tombé pendant ce tour : il ne joue plus.)
				continue
			if tour == 1 and not joue_au_premier_tour(c, options.get("avantage", "")):   # Surprise : un camp ne joue pas au 1er tour.
				continue
			actif = c
			c.en_defense = false                           # La défense ne dure que jusqu'à son tour suivant.
			_maj_fiche(c)
			var action: Dictionary = await _choisir_action(c) if c.est_allie else _action_ennemie(c)
			var r: String = await _executer(c, action)
			if r == "fuite":
				return await _fin("fuite")
			await _effets_fin_de_tour(c)                   # Le poison...
			var e := etat(allies, ennemis)
			if e != "":
				return await _fin(e)
	return ""


# Au 1er tour : "avantage" → seuls les alliés jouent ; "desavantage" → seuls les ennemis ; sinon tout le monde.
static func joue_au_premier_tour(c: Combattant, avantage: String) -> bool:
	if avantage == "avantage":
		return c.est_allie                                 # Le héros a surpris les monstres.
	if avantage == "desavantage":
		return not c.est_allie                             # Les monstres ont surpris le héros.
	return true


# Le texte d'introduction selon les ennemis.
func _intro_par_defaut() -> String:
	if ennemis.size() == 1:
		return "Un %s apparaît !" % ennemis[0].nom.to_lower()
	return "%d ennemis approchent !" % ennemis.size()


# L'action d'un ennemi : une de ses attaques au hasard, sur un allié encore debout.
func _action_ennemie(c: Combattant) -> Dictionary:
	var vivants := allies.filter(func(a): return a.est_vivant())
	return {"type": "attaque", "attaque": c.attaques.pick_random(), "cible": vivants.pick_random()}


# Joue une action. Renvoie "fuite" si l'équipe a fui, sinon "".
func _executer(c: Combattant, action: Dictionary) -> String:
	match action.get("type", ""):
		"attaque":
			var a: Attaque = action["attaque"]
			if a.cout_pm > 0:                              # Un sort : il coûte des PM.
				c.pm = maxi(0, c.pm - a.cout_pm)
				fiches[c].definir_pm(c.pm)
			await _attaquer(c, a, action["cible"])
		"defendre":
			c.en_defense = true
			Sons.jouer_effet("defendre")                   # Bruit de garde.
			_maj_fiche(c)
			visuels[c].clignoter(Color(0.6, 0.8, 1.6), 0.4)  # Lueur bleue : il se met en garde.
			await _dire("%s se met en garde !" % c.nom, 0.9)
		"objet":
			potions -= 1
			potions_bues += 1                              # (Retirée du sac à la fin du combat.)
			Sons.jouer_effet("potion")                     # Glouglou de la potion.
			var soin := c.soigner(SOIN_POTION)
			fiches[c].definir_pv(c.pv)
			visuels[c].clignoter(Color(0.6, 1.6, 0.7), 0.5) # Lueur verte : soigné.
			_texte_flottant(visuels[c], "+%d" % soin, Color(0.45, 1.0, 0.5), 14)
			await _dire("%s boit une potion : +%d PV." % [c.nom, soin], 1.0)
		"fuir":
			var chance := chance_de_fuite(allies, ennemis)
			if options.get("fuite_possible", true) and (action.get("reussite", randi_range(1, 100) <= chance)):
				Sons.jouer_effet("fuite")                  # Bruit de fuite.
				await _dire("Vous prenez la fuite !", 0.9)
				return "fuite"
			await _dire("Impossible de fuir !", 0.9)
	return ""


# Une attaque : l'attaquant avance, frappe, la cible encaisse (chiffres, recul, clignotement), il revient.
func _attaquer(c: Combattant, attaque: Attaque, visee_cible: Combattant) -> void:
	if not visee_cible.est_vivant():                       # (Cible déjà à terre : on en prend une autre.)
		var camp := ennemis if c.est_allie else allies     # Le camp d'en face.
		var autres := camp.filter(func(x): return x.est_vivant())
		if autres.is_empty():
			return
		visee_cible = autres[0]
	var v: CombattantVisuel = visuels[c]
	var vc: CombattantVisuel = visuels[visee_cible]
	if c.est_allie:
		_message("%s : %s !" % [c.nom, attaque.nom])
	else:                                                  # Le tour d'un ennemi est annoncé : « Le loup attaque ! »
		await _dire("%s attaque !" % nom_avec_article(c), 0.6)
		_message("%s : %s !" % [nom_avec_article(c), attaque.nom])
	var arrivee := position_d_attaque(v, vc)               # Juste DEVANT la cible (selon sa vraie largeur).
	if not rapide:                                         # Il court vers sa cible...
		v.jouer("marche", true, 16.0)
		v.z_index = 1000                                   # (devant tout le monde pendant l'attaque)
		var aller := create_tween()
		aller.tween_property(v, "position", arrivee, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await aller.finished
		v.jouer("attaque", false, 14.0)                    # ... et frappe.
		await _attendre(v.image_du_coup() / 14.0)          # (Le temps d'arriver à l'image du coup.)
		v.montrer_image(v.image_du_coup())                 # Le coup porte : l'épée (ou la lance) passe devant.
		coup_porte.emit(c, visee_cible)
	var r := calculer_degats(c, visee_cible, attaque)
	await _encaisser(visee_cible, r, attaque)
	if not rapide:
		await v.attendre_fin()
		v.jouer("marche", true, 16.0)                      # Il revient à sa place (à reculons, comme dans les vieux RPG).
		var retour := create_tween()
		retour.tween_property(v, "position", v.place, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await retour.finished
		v.z_index = int(v.place.y)
		v.jouer("attente", true, 4.0)
	await _attendre(0.25)


# Où l'attaquant s'arrête pour frapper : JUSTE DEVANT sa cible, sans la recouvrir.
# On mesure les vrais rectangles des dessins (pixels non transparents) : celui de l'attaquant à l'image du coup,
# celui de la cible à sa place. Le héros se pose à GAUCHE de l'ennemi ; un ennemi se pose à DROITE du héros.
func position_d_attaque(v: CombattantVisuel, vc: CombattantVisuel) -> Vector2:
	var anim_avant := v.anim                               # (On remettra son animation après la mesure.)
	var boucle_avant := v.en_boucle
	v.jouer("attaque", false)                              # L'attaquant à l'image du coup (bras ou lance en avant)...
	v.montrer_image(v.image_du_coup())
	var r_attaquant := v.rectangle()                       # ... et son rectangle.
	v.jouer(anim_avant, boucle_avant, 4.0)                 # (Rien ne s'est vu : l'image n'a pas encore été dessinée.)
	var r_cible := vc.rectangle()
	var decalage_cible := vc.place.x - vc.position.x       # (Si la cible recule encore, on vise sa vraie place.)
	var y := vc.place.y + (6.0 if v.donnees.est_allie else 0.0)   # Le héros un peu plus bas (devant l'ennemi à l'écran).
	if v.donnees.est_allie:                                # Le héros : son bord DROIT contre le bord GAUCHE de la cible.
		var bord_gauche_cible := r_cible.position.x + decalage_cible
		var droite_attaquant := r_attaquant.end.x - v.position.x   # Du centre de ses pieds à son bord droit.
		return Vector2(bord_gauche_cible - ECART_DEVANT - droite_attaquant, y)
	var bord_droit_cible := r_cible.end.x + decalage_cible       # Un ennemi : son bord GAUCHE contre le bord DROIT du héros.
	var gauche_attaquant := v.position.x - r_attaquant.position.x
	return Vector2(bord_droit_cible + ECART_DEVANT + gauche_attaquant, y)


# Le nom d'un combattant avec « Le » devant, pour les phrases (« Le chef gobelin attaque ! »).
static func nom_avec_article(c: Combattant) -> String:
	if c.est_allie:
		return c.nom                                       # Le héros : son nom tout seul.
	return "Le " + c.nom.to_lower()


# La cible encaisse le résultat d'une attaque.
func _encaisser(c: Combattant, r: Dictionary, attaque: Attaque) -> void:
	var v: CombattantVisuel = visuels[c]
	if r["rate"]:                                          # Raté : la cible esquive d'un petit saut.
		Sons.jouer_effet("rate")                           # (le « whoosh » de l'esquive)
		_texte_flottant(v, "Raté !", Color(0.8, 0.8, 0.85), 12)
		var saut := create_tween()
		saut.tween_property(v, "position:y", v.place.y - 16, 0.12).set_ease(Tween.EASE_OUT)
		saut.tween_property(v, "position:y", v.place.y, 0.15).set_ease(Tween.EASE_IN)
		await _attendre(0.5)
		return
	Sons.jouer_effet("coup" if attaque.element == Elements.NEUTRE else "sort_" + attaque.element)   # Le coup (ou le sort de son élément)...
	if r["critique"]:                                      # ... et en plus, pour un critique,
		Sons.jouer_effet("coup_critique")                  # une entaille bien sonore.
	var perdus := c.perdre_pv(r["degats"])
	fiches[c].definir_pv(c.pv)                             # La barre va descendre en douceur.
	if perdus * 4 >= c.pv_max:                             # Un gros coup (un quart de la vie ou plus) : la fiche tremble.
		fiches[c].trembler()
	_eclat(v, Elements.COULEUR.get(attaque.element, Color.WHITE), 18 if r["multiplicateur"] > 1.0 else 10)   # Des éclats de la couleur de l'élément.
	v.clignoter(Color(3, 3, 3) if not r["critique"] else Color(3, 1.6, 1.2))   # Flash blanc (orangé si critique).
	v.reculer(20.0 if r["critique"] else 12.0)
	if v.anim == "attente":
		v.jouer("touche", false, 8.0)
	var couleur_chiffre := Color(1, 0.4, 0.3) if r["critique"] else Color.WHITE
	_texte_flottant(v, str(r["degats"]), couleur_chiffre, 18 if r["critique"] else 15)   # Le chiffre qui monte.
	var lignes := []                                       # Ce qu'on écrit en plus.
	if r["critique"]:
		_texte_flottant(v, "Critique !", Color(1, 0.8, 0.2), 12, 16)
		_secouer(7.0)
		lignes.append("Coup critique !")
	else:
		_secouer(3.0)
	var efficacite := Elements.texte_efficacite(r["multiplicateur"])
	if efficacite != "":                                   # « Super efficace ! » / « Pas très efficace... »
		var couleur_eff := Color(1, 0.6, 0.25) if r["multiplicateur"] > 1.0 else Color(0.65, 0.7, 0.85)
		_texte_flottant(v, efficacite, couleur_eff, 12, 30 if r["critique"] else 16)
		lignes.append(efficacite)
	if attaque.effet == "poison" and c.est_vivant() and not c.effets.has("poison") and randi_range(1, 100) <= attaque.chance_effet:
		c.effets["poison"] = TOURS_POISON                  # Empoisonné !
		lignes.append("%s est empoisonné !" % c.nom)
		_maj_fiche(c)
	if not lignes.is_empty():
		await _dire(" ".join(lignes), 0.9)
	else:
		await _attendre(0.45)
	if not c.est_vivant():                                 # À terre !
		await _mettre_a_terre(c)


# Un combattant tombe : animation de chute, il s'efface, sa fiche disparaît.
func _mettre_a_terre(c: Combattant) -> void:
	var v: CombattantVisuel = visuels[c]
	v.jouer("mort", false, 9.0)
	c.effets.clear()
	if not c.est_allie:
		Sons.jouer_effet("ennemi_vaincu")                  # L'ennemi tombe.
		xp_gagnee += c.xp                                  # Son butin (donné à la fin, si on gagne) : XP...
		pieces_gagnees += DonneesMonstres.tirer_pieces(c.id, hasard_butin) if c.id != "" else c.pieces   # ... pièces (tirées au hasard)...
		var butin := DonneesMonstres.tirer_butin(c.id, hasard_butin)   # ... et objets (chacun sa chance).
		for objet in butin:
			objets_gagnes[objet] = int(objets_gagnes.get(objet, 0)) + int(butin[objet])
		var t := create_tween()
		t.tween_interval(0.5)
		t.tween_property(v, "modulate:a", 0.0, 0.5)        # Il s'efface...
		t.parallel().tween_property(fiches[c], "modulate:a", 0.0, 0.5)   # ... avec sa fiche.
	await _dire("%s est vaincu !" % c.nom if not c.est_allie else "%s est à terre..." % c.nom, 1.0)


# Fin du tour d'un combattant : le poison lui retire 1/10 de sa vie.
func _effets_fin_de_tour(c: Combattant) -> void:
	if not c.est_vivant() or not c.effets.has("poison"):
		return
	var perte := 0 if (TerminalDev.invincible and c.est_allie) else maxi(1, c.pv_max / 10)   # Invincibilité : le poison ne retire pas de PV au héros.
	c.perdre_pv(perte)
	fiches[c].definir_pv(c.pv)
	visuels[c].clignoter(Color(1.2, 0.6, 1.6), 0.4)       # Lueur violette.
	_texte_flottant(visuels[c], str(perte), Color(0.8, 0.5, 1.0), 14)
	c.effets["poison"] -= 1
	if c.effets["poison"] <= 0:
		c.effets.erase("poison")                           # Le poison s'en va.
	_maj_fiche(c)
	await _dire("Le poison fait souffrir %s !" % c.nom, 0.9)
	if not c.est_vivant():
		await _mettre_a_terre(c)


# La fin du combat : victoire (XP et pièces), défaite (écran noir) ou fuite.
func _fin(r: String) -> String:
	resultat = r
	_vider_menu()
	match r:
		"victoire":
			Sons.jouer_effet("victoire")                   # Petite fanfare.
			if donner_gains:                               # Venu de la carte : le héros reçoit tout.
				donner_les_gains()
			_message("Victoire !")
			aide.text = ""
			for c in allies:
				if c.est_vivant():
					visuels[c].jouer("attente", true, 4.0)
			_panneau_victoire()
			if not rapide:
				attend_continuer = true                    # On attend que le joueur appuie.
				await continuer
		"defaite":
			Sons.jouer_effet("defaite")                    # Petit air triste.
			if not rapide:
				var t := create_tween()
				t.tween_property(voile, "color", Color(0, 0, 0, 1), 0.8)
				await t.finished
			voile.color = Color(0, 0, 0, 1)
			texte_voile.text = "Vous vous réveillez..."
			await _attendre(1.6)
		"fuite":
			for c in allies:                               # Le héros se retourne et s'en va vers la gauche.
				var v: CombattantVisuel = visuels[c]
				v.scale.x = -absf(v.scale.x)
				v.jouer("marche", true, 16.0)
				create_tween().tween_property(v, "position:x", v.place.x - 240, 0.5)
			await _attendre(0.5)
	return r


# La victoire venue de la carte : le héros reçoit l'XP (et peut-être un niveau), les pièces et le butin.
func donner_les_gains() -> void:
	niveaux_gagnes = Progression.gagner_xp(xp_gagnee)      # L'XP (et les niveaux gagnés : 3 points chacun).
	EtatHeros.pieces += pieces_gagnees                     # Les pièces.
	for objet in objets_gagnes:                            # Le butin, dans le sac...
		var reste := Sac.ajouter(objet, int(objets_gagnes[objet]))
		if reste > 0:                                      # ... sac plein : ce qui ne rentre pas est noté.
			objets_perdus[objet] = reste
	if niveaux_gagnes > 0:
		Sons.jouer_effet("niveau_superieur")               # La fanfare du niveau.


# L'ÉCRAN DE BUTIN, au milieu de l'écran : un parchemin du Système (encre dorée, jamais de bleu).
#   ᛟ VICTOIRE ! ᛟ
#   +32 XP      +11 pièces
#   [barre d'XP] Niveau 3 · XP 40 / 90   (et « NIVEAU SUPÉRIEUR ! Nv 3 → 4 · +3 points (touche C) »)
#   [icône] Croc de loup ×1   [icône] Gelée verte ×1
#   E ou clic : continuer
func _panneau_victoire() -> void:
	var parchemin := Color(0.93, 0.87, 0.72)               # Les couleurs du Système (comme la fenêtre des stats).
	var encre_or := Color(0.6, 0.4, 0.04)                  # L'encre dorée.
	var encre := Color(0.24, 0.15, 0.06)                   # L'encre brune.
	var p := PanelContainer.new()                          # Le parchemin...
	p.name = "Victoire"
	var style := StyleBoxFlat.new()                        # ... bord doré épais.
	style.bg_color = parchemin
	style.border_color = Color(0.85, 0.65, 0.2).darkened(0.25)
	style.set_border_width_all(3)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", style)
	var colonne := VBoxContainer.new()                     # Tout, de haut en bas.
	colonne.alignment = BoxContainer.ALIGNMENT_CENTER
	colonne.add_theme_constant_override("separation", 3)
	p.add_child(colonne)
	colonne.add_child(_texte_parchemin("ᛟ  VICTOIRE !  ᛟ", Reglages.police(16), encre_or))   # Le titre.
	var gains := _texte_parchemin("+%d XP      +%d pièces" % [xp_gagnee, pieces_gagnees], Reglages.police(11), encre)
	gains.name = "Gains"                                   # (Pour les tests.)
	colonne.add_child(gains)
	if donner_gains:                                       # La barre d'XP du héros (après les gains).
		var barre := ProgressBar.new()
		barre.name = "BarreXP"
		barre.show_percentage = false
		barre.custom_minimum_size = Vector2(160, 6)
		barre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var fond := StyleBoxFlat.new()                     # Fond de parchemin foncé...
		fond.bg_color = parchemin.darkened(0.2)
		var plein := StyleBoxFlat.new()                    # ... remplissage doré.
		plein.bg_color = Color(0.85, 0.65, 0.2)
		barre.add_theme_stylebox_override("background", fond)
		barre.add_theme_stylebox_override("fill", plein)
		barre.max_value = Progression.xp_pour_niveau(Progression.niveau)
		barre.value = Progression.xp
		colonne.add_child(barre)
		colonne.add_child(_texte_parchemin("Niveau %d · XP %d / %d" % [Progression.niveau, Progression.xp, Progression.xp_pour_niveau(Progression.niveau)], Reglages.police(8), encre))
	if niveaux_gagnes > 0:                                 # Un niveau de plus : le Système l'annonce.
		var monte := _texte_parchemin("NIVEAU SUPÉRIEUR !  Nv %d → %d  ·  +%d points (touche C)" % [Progression.niveau - niveaux_gagnes, Progression.niveau, niveaux_gagnes * Progression.POINTS_PAR_NIVEAU], Reglages.police(11), encre_or)
		monte.name = "NiveauSuperieur"
		colonne.add_child(monte)
	if not objets_gagnes.is_empty():                       # Les objets, chacun avec son icône.
		var ligne := HBoxContainer.new()
		ligne.name = "Objets"
		ligne.alignment = BoxContainer.ALIGNMENT_CENTER
		ligne.add_theme_constant_override("separation", 6)
		for objet in objets_gagnes:
			var icone := TextureRect.new()                 # L'icône...
			icone.texture = CatalogueObjets.icone(objet)
			icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icone.custom_minimum_size = Vector2(16, 16)
			icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ligne.add_child(icone)
			ligne.add_child(_texte_parchemin("%s ×%d" % [CatalogueObjets.nom(objet), objets_gagnes[objet]], Reglages.police(9), encre))   # ... et le nom.
		colonne.add_child(ligne)
	if not objets_perdus.is_empty():                       # Sac plein : on le dit.
		colonne.add_child(_texte_parchemin("Sac plein : une partie du butin est restée au sol.", Reglages.police(8), Color(0.55, 0.2, 0.1)))
	colonne.add_child(_texte_parchemin("E ou clic : continuer", Reglages.police(8), Color(0.45, 0.35, 0.22)))
	interface.add_child(p)
	p.reset_size()
	p.position = Vector2(floorf((LARGEUR - p.size.x) / 2), 56)   # Au milieu, en haut (au-dessus des combattants).


# Un texte d'encre pour le parchemin (sans contour, centré).
func _texte_parchemin(texte: String, taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.text = texte
	e.add_theme_font_size_override("font_size", taille)
	e.add_theme_color_override("font_color", couleur)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e


# ===========================================================================
# 6. LE MENU DU JOUEUR (clavier, manette, souris)
# ===========================================================================

# Attend que le joueur choisisse l'action de son combattant.
func _choisir_action(c: Combattant) -> Dictionary:
	if choix_auto.is_valid():                              # Tests : l'action est choisie par une fonction.
		return choix_auto.call(self, c)
	_menu_principal(c)
	var action: Dictionary = await action_choisie
	_vider_menu()
	return action


# Le menu principal : Attaquer, Défendre, Objet, Fuir.
func _menu_principal(c: Combattant) -> void:
	_message("Que doit faire %s ?" % c.nom)
	_vider_menu()
	retour_menu = Callable()                               # (Échap ne fait rien ici.)
	_bouton("Attaquer", "", "Choisir une attaque (chacune a son élément).", _menu_attaques.bind(c))
	_bouton("Défendre", "res://assets/graphismes/lpc/objets/icones/rpg/S_Buff01.png", "Dégâts reçus divisés par 2 jusqu'à ton prochain tour.", func(): action_choisie.emit({"type": "defendre"}))
	var b := _bouton("Potion (%d)" % potions, ICONE_POTION, "Potion de soin (du sac) : rend %d PV." % SOIN_POTION, func(): action_choisie.emit({"type": "objet"}))
	b.disabled = potions <= 0                              # Plus de potion : bouton grisé.
	_bouton("Fuir", "", "Tenter de prendre la fuite (%d %% de chances)." % chance_de_fuite(allies, ennemis), func(): action_choisie.emit({"type": "fuir"}))
	_focus(0)


# Le menu des attaques du combattant (+ Retour).
func _menu_attaques(c: Combattant) -> void:
	_message("Quelle attaque ?")
	_vider_menu()
	retour_menu = _menu_principal.bind(c)                  # Échap : retour au menu principal.
	for a in c.attaques:
		var cout := " · %d PM" % a.cout_pm if a.cout_pm > 0 else ""   # (Un sort : son prix en PM.)
		var aide_attaque := "%s · Puissance %d · Précision %d %%%s\n%s" % [a.element, a.puissance, a.precision, cout, a.description]
		var texte := a.nom + (" (%d PM)" % a.cout_pm if a.cout_pm > 0 else "")
		var b := _bouton(texte, Elements.ICONE.get(a.element, ""), aide_attaque, _choisir_cible.bind(c, a), Elements.COULEUR.get(a.element, Color.WHITE))
		b.disabled = not c.peut_lancer(a)                  # Pas assez de PM : grisé.
	_bouton("Retour", "", "Revenir au menu.", _menu_principal.bind(c))
	_focus(0)


# Après le choix de l'attaque : choisir la cible (s'il y a plusieurs ennemis debout).
func _choisir_cible(c: Combattant, a: Attaque) -> void:
	var vivants: Array[Combattant] = []
	for e in ennemis:
		if e.est_vivant():
			vivants.append(e)
	if vivants.size() == 1:                                # Un seul ennemi : pas besoin de viser.
		action_choisie.emit({"type": "attaque", "attaque": a, "cible": vivants[0]})
		return
	action_en_attente = {"type": "attaque", "attaque": a}
	cibles = vivants
	cibles.sort_custom(func(x, y): return visuels[x].place.x < visuels[y].place.x)   # De gauche à droite, comme à l'écran.
	cible = 0
	_vider_menu()
	retour_menu = _menu_attaques.bind(c)                   # Échap : retour aux attaques.
	visee = true
	_afficher_visee()


# Montre clairement la cible visée : la flèche au-dessus, les autres assombris (repris de l'ancienne version).
func _afficher_visee() -> void:
	var visee_c: Combattant = cibles[cible]
	for e in ennemis:
		visuels[e].self_modulate = Color.WHITE if e == visee_c or not visee else Color(0.5, 0.5, 0.55)
	var mult := Elements.multiplicateur(action_en_attente["attaque"].element, visee_c.element)
	var indice := "   (%s)" % Elements.texte_efficacite(mult) if mult != 1.0 else ""
	_message("Cible : %s%s" % [visee_c.nom, indice])
	aide.text = "◀ ▶ : changer de cible · E ou clic : frapper · Échap : retour"
	var f: BarreVie = fiches[visee_c]
	curseur.visible = true
	curseur.position = f.position + Vector2(f.size.x / 2 - 6, -20)   # Juste au-dessus de sa fiche.


# Fin de la visée : tout le monde reprend ses couleurs.
func _arreter_visee() -> void:
	visee = false
	curseur.visible = false
	for e in ennemis:
		visuels[e].self_modulate = Color.WHITE


# Ajoute un bouton au menu. "quoi" : ce qui se passe quand on le choisit.
func _bouton(texte: String, icone: String, texte_aide: String, quoi: Callable, couleur := Color.WHITE) -> Button:
	var b := Button.new()
	b.text = texte
	b.custom_minimum_size = Vector2(124, 24)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", Reglages.police(10))
	b.add_theme_color_override("font_color", couleur.lerp(Color(0.75, 0.72, 0.66), 0.35))
	b.add_theme_color_override("font_focus_color", couleur)
	b.add_theme_color_override("font_hover_color", couleur)
	b.add_theme_color_override("font_disabled_color", Color(0.4, 0.38, 0.35))
	b.add_theme_stylebox_override("normal", _style(Color(0.16, 0.13, 0.11), Color(0.4, 0.33, 0.24)))
	b.add_theme_stylebox_override("hover", _style(Color(0.28, 0.22, 0.15), Color(1, 0.85, 0.45)))
	b.add_theme_stylebox_override("focus", _style(Color(0.28, 0.22, 0.15), Color(1, 0.85, 0.45)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.35, 0.27, 0.17), Color(1, 0.9, 0.5)))
	b.add_theme_stylebox_override("disabled", _style(Color(0.12, 0.1, 0.09), Color(0.25, 0.22, 0.18)))
	if icone != "":                                        # Une petite icône devant le texte.
		b.icon = load(icone)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", 14)
	b.set_meta("aide", texte_aide)
	b.pressed.connect(func():                              # Clic (ou E) : on fait l'action.
		if not b.disabled:
			quoi.call())
	b.mouse_entered.connect(func():                        # Survol à la souris : le bouton devient le choix.
		if not b.disabled:
			_focus(boutons.find(b)))
	grille.add_child(b)
	boutons.append(b)
	return b


# Met le choix sur un bouton (et montre son aide).
func _focus(i: int) -> void:
	if boutons.is_empty():
		return
	choix = clampi(i, 0, boutons.size() - 1)
	boutons[choix].grab_focus()
	aide.text = boutons[choix].get_meta("aide", "")


# Enlève tous les boutons.
func _vider_menu() -> void:
	for b in boutons:
		b.queue_free()
	boutons.clear()


# Les touches et la souris. On passe AVANT l'interface de Godot (_input) pour que « Entrée » ne valide pas deux fois.
func _input(event: InputEvent) -> void:
	if attend_continuer:                                   # Écran de victoire : un appui pour continuer.
		var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if event.is_action_pressed("interagir") or clic:
			attend_continuer = false
			get_viewport().set_input_as_handled()
			continuer.emit()
		return
	if visee:
		_touches_visee(event)
		return
	if boutons.is_empty() or event is InputEventMouse:     # (La souris est gérée par les boutons eux-mêmes.)
		return
	var deplacement := 0
	if event.is_action_pressed("gauche"):
		deplacement = -1
	elif event.is_action_pressed("droite"):
		deplacement = 1
	elif event.is_action_pressed("haut"):
		deplacement = -2                                   # (2 colonnes : une ligne plus haut.)
	elif event.is_action_pressed("bas"):
		deplacement = 2
	elif event.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		if not boutons[choix].disabled:
			boutons[choix].pressed.emit()                  # Comme un clic sur le bouton choisi.
		return
	elif _retour_appuye(event):
		get_viewport().set_input_as_handled()
		if retour_menu.is_valid():
			retour_menu.call()
		return
	else:
		return
	get_viewport().set_input_as_handled()
	var i := choix + deplacement
	if i >= 0 and i < boutons.size() and not boutons[i].disabled:
		_focus(i)


# Les touches et la souris pendant le choix de la cible.
func _touches_visee(event: InputEvent) -> void:
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		var sous := _ennemi_sous(event.position)           # L'ennemi sous la souris devient la cible...
		if sous >= 0 and sous != cible:
			cible = sous
			_afficher_visee()
		if event is InputEventMouseButton and sous >= 0:   # ... et un clic dessus le frappe.
			_valider_visee()
		return
	if event.is_action_pressed("gauche") or event.is_action_pressed("haut"):
		cible = (cible + cibles.size() - 1) % cibles.size()
		_afficher_visee()
	elif event.is_action_pressed("droite") or event.is_action_pressed("bas"):
		cible = (cible + 1) % cibles.size()
		_afficher_visee()
	elif event.is_action_pressed("interagir"):
		_valider_visee()
	elif _retour_appuye(event):
		_arreter_visee()
		retour_menu.call()
	else:
		return
	get_viewport().set_input_as_handled()


# Vrai pour la touche « retour » : Retour arrière ou bouton B (« annuler »), ou Échap (« menu »).
func _retour_appuye(event: InputEvent) -> bool:
	return event.is_action_pressed("annuler") or event.is_action_pressed("menu")


# La cible est choisie : l'attaque part.
func _valider_visee() -> void:
	var visee_c: Combattant = cibles[cible]
	_arreter_visee()
	var action := action_en_attente.duplicate()
	action["cible"] = visee_c
	action_choisie.emit(action)


# L'index (dans "cibles") de l'ennemi sous ce point de l'écran, ou -1.
func _ennemi_sous(point: Vector2) -> int:
	var p := point                                         # (Les événements arrivent déjà en pixels du jeu, 640 × 360.)
	for i in cibles.size():
		var v: CombattantVisuel = visuels[cibles[i]]
		var zone := Rect2(v.place.x - 30, v.place.y - v.hauteur() - 4, 60, v.hauteur() + 16)   # Le rectangle de son dessin.
		if zone.has_point(p):
			return i
	return -1


# ===========================================================================
# 7. PETITS EFFETS
# ===========================================================================

# Écrit un message dans le panneau du bas.
func _message(texte: String) -> void:
	message.text = texte
	journal.append(texte)                                  # (On garde la liste des messages : les tests la relisent.)
	aide.text = ""


# Écrit un message et attend un moment pour qu'on puisse le lire.
func _dire(texte: String, duree: float) -> void:
	_message(texte)
	await _attendre(duree)


# Attend un moment (rien du tout en mode rapide, pour les tests).
func _attendre(duree: float) -> void:
	if rapide or duree <= 0.0:
		return
	await get_tree().create_timer(duree).timeout


# Un texte qui MONTE au-dessus d'un combattant puis s'efface (chiffre de dégâts, « Critique ! »...).
func _texte_flottant(v: CombattantVisuel, texte: String, couleur: Color, taille: int, decalage := 0.0) -> void:
	var e := _etiquette(texte, taille, couleur)
	e.size = Vector2(120, 20)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.position = v.place + Vector2(-60, -v.hauteur() * 0.7 - 10 + decalage)   # À mi-corps (pas sur sa fiche).
	e.z_index = 10
	interface.add_child(e)
	var t := create_tween()
	t.tween_property(e, "position:y", e.position.y - 22, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(e, "modulate:a", 0.0, 0.4).set_delay(0.6)
	t.tween_callback(e.queue_free)


# Des éclats colorés qui jaillissent de la cible (la couleur de l'élément de l'attaque : orange pour le Feu...).
func _eclat(v: CombattantVisuel, couleur: Color, nombre: int) -> void:
	var centre := v.place + Vector2(0, -v.hauteur() * 0.5)  # Le milieu de son corps.
	for k in nombre:
		var point := ColorRect.new()                       # Un petit carré...
		point.size = Vector2(3, 3)
		point.color = couleur
		point.position = centre
		point.mouse_filter = Control.MOUSE_FILTER_IGNORE
		interface.add_child(point)
		var direction := Vector2.from_angle(randf() * TAU) * randf_range(14.0, 34.0)   # ... lancé dans une direction au hasard...
		var t := create_tween()
		t.tween_property(point, "position", centre + direction, 0.35).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(point, "modulate:a", 0.0, 0.35).set_delay(0.15)   # ... qui s'efface.
		t.tween_callback(point.queue_free)


# Fait trembler tout le décor.
func _secouer(force: float) -> void:
	var t := create_tween()
	for k in 4:
		t.tween_property(plateau, "position", Vector2(randf_range(-force, force), randf_range(-force, force) * 0.5), 0.035)
	t.tween_property(plateau, "position", Vector2.ZERO, 0.05)


# Met à jour les icônes d'effets d'un combattant (poison, défense).
func _maj_fiche(c: Combattant) -> void:
	fiches[c].maj_effets(c.effets, c.en_defense)
