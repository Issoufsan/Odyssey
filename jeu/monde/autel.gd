# autel.gd : un AUTEL (une statue d'ange en pierre), l'objet où l'on prie pour SAUVEGARDER.
#   « [E] Prier » : le héros est soigné complètement, une colonne de lumière descend sur la statue,
#   et la partie est sauvegardée. L'autel devient aussi le POINT DE RETOUR après une défaite.
#   Dans un DONJON (zone.donjon = vrai), c'est le seul endroit où l'on peut sauvegarder (menu pause compris :
#   « Sauvegarder » n'y est possible que près d'un autel).
# GRAPHISME : la statue d'ange de « statues_fontaines » (AntumDeluge, CC0), voir docs/recherche/inventaire_graphismes.md.
# Une lueur douce et bleutée l'entoure toujours (de jour comme de nuit) : on la repère de loin.
# Pour en poser un : Autel.poser_autel(zone, case).

class_name Autel   # Utilisable partout sous le nom « Autel ».
extends Decor      # Un objet de décor (il bloque sa case, se trie devant / derrière), dessiné par lui-même.

const IMAGE := "res://assets/graphismes/lpc/ville/statues_fontaines/static/PNG/32x32/angel-shadow.png"   # La planche des anges.
const REGION := Rect2(0, 0, 32, 64)                 # L'ange de pierre blanche (1 case de large, 2 de haut), avec son ombre.
const COULEUR_LUEUR := Color(0.75, 0.85, 1.0)       # La lueur de l'autel : blanc bleuté, calme.
const COULEUR_PRIERE := Color(1.0, 0.92, 0.65)      # La lumière de la prière : dorée, chaude.
const DUREE_PRIERE := 1.8                           # Secondes que dure l'effet de lumière.
const NB_ETINCELLES := 14                           # Les petites étincelles qui montent pendant la prière.

var lueur: Sprite2D                                 # La lueur douce autour de la statue (elle respire).
var colonne: Sprite2D                               # La colonne de lumière (visible pendant la prière).
var _respiration := 0.0                             # Le temps qui passe (pour la respiration de la lueur).
var priere := 0.0                                   # La force de l'effet de prière en ce moment (0 = rien, 1 = au plus fort).
static var _texture_lueur: Texture2D                # La lueur ronde (fabriquée une seule fois).
static var _texture_colonne: Texture2D              # La colonne de lumière (fabriquée une seule fois).
static var _texture_point: Texture2D                # Une petite étincelle (fabriquée une seule fois).


# Pose un autel sur une case (refusé si la place est prise par un autre objet). Renvoie l'autel, ou null.
static func poser_autel(z: Zone, c: Vector2i) -> Autel:
	var a := Autel.new()                                         # Un nouvel autel...
	a.type = "autel"                                             # ... (pas une fiche du catalogue : il se dessine lui-même),
	a.name = "Autel"                                             # ... avec un nom clair (tests),
	a.position = Vector2(c.x * CASE, (c.y + 1) * CASE)           # ... au coin bas-gauche de sa case.
	var deja = z.occupants.get(c)                                # Jamais un objet dans un autre :
	if deja is Decor or deja is Maison or deja is Pont:
		a.free()                                                 #   place prise : rien.
		return null
	z.add_child(a)                                               # Dans la carte (il bloque sa case).
	return a                                                     # Renvoyé.


# Le dessin : la statue, sa lueur, sa lumière, et la colonne de lumière (cachée tant qu'on ne prie pas).
func construire() -> void:
	fiche = {}                                                   # Pas de fiche du catalogue.
	add_to_group("autels")                                       # (la sauvegarde retrouve les autels proches du héros)
	lueur = Sprite2D.new()                                       # La lueur, derrière la statue...
	lueur.name = "Lueur"
	lueur.texture = _lueur()
	lueur.position = Vector2(16, -26)                            # ... autour du corps de l'ange,
	lueur.material = _additif()                                  # ... elle éclaircit sans cacher (la nuit, elle se voit de loin).
	lueur.modulate = Color(COULEUR_LUEUR, 0.5)
	add_child(lueur)
	dessin = _ajouter_morceau("Dessin", _texture(IMAGE), REGION, Vector2(0, -REGION.size.y))   # La statue, posée sur sa case.
	dessin.light_mask = Lumiere.MASQUE_PROTEGE                   # Sa propre lumière ne l'éclaire pas (sinon la pierre blanche paraît délavée, comme transparente).
	colonne = Sprite2D.new()                                     # La colonne de lumière (prière)...
	colonne.name = "Colonne"
	colonne.texture = _colonne()
	colonne.position = Vector2(16, -60)                          # ... qui descend du ciel sur la statue,
	colonne.material = _sans_ombre()                             # (mélange normal : une lumière blanc doré, même sur l'herbe verte)
	colonne.modulate = Color(COULEUR_PRIERE, 0.0)                # ... invisible au départ.
	colonne.z_index = 5                                          # (devant la statue)
	add_child(colonne)
	lumiere = Lumiere.new()                                      # Une vraie lumière, qui éclaire autour...
	lumiere.name = "Lumiere"
	lumiere.rayon = 70.0
	lumiere.couleur_lumiere = COULEUR_LUEUR
	lumiere.puissance = 0.55
	lumiere.nuit_seulement = false                               # ... de jour comme de nuit (et dans les intérieurs sombres).
	lumiere.eclaire = Lumiere.MASQUE_NORMAL                      # ... le sol et ce qui l'entoure, mais pas la statue elle-même.
	lumiere.position = Vector2(16, -24)
	add_child(lumiere)
	sur_action = prier                                           # E = prier...
	verbe_perso = "Prier"                                        # ... l'étiquette dit « [E] Prier ».
	set_process(true)                                            # La lueur respire (à chaque image).


# Toujours interactif : on peut prier.
func est_interactif() -> bool:
	return true


# La lueur respire doucement ; pendant la prière, tout s'illumine.
func _process(delta: float) -> void:
	super(delta)                                                 # (le fondu de transparence de Decor, s'il y en a un)
	_respiration += delta                                        # Le temps passe.
	var respire := 0.42 + 0.12 * sin(_respiration * 1.8)               # La lueur respire (lentement).
	lueur.modulate = Color(COULEUR_LUEUR.lerp(COULEUR_PRIERE, priere), respire + 0.5 * priere)   # (dorée et forte pendant la prière)
	lueur.scale = Vector2.ONE * (1.0 + 0.5 * priere)             # (plus grande pendant la prière)
	colonne.modulate.a = 0.75 * priere                           # La colonne de lumière.
	colonne.scale = Vector2(0.6 + 0.4 * priere, 1.0)             # (elle s'élargit en apparaissant)
	dessin.modulate = Color.WHITE.lerp(Color(1.25, 1.2, 1.05), priere)   # La statue brille un peu.
	if lumiere:                                                  # La lumière autour grandit.
		lumiere.puissance = 0.55 + 0.8 * priere
	set_process(true)                                            # (Decor s'endort parfois : l'autel, lui, reste animé)


# « [E] Prier » : soigne complètement, montre la lumière, retient l'autel (point de retour) et sauvegarde.
# S'il n'y a pas encore de partie en cours (village d'essai), le menu « Sauvegarder » s'ouvre pour choisir l'emplacement.
func prier() -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde (le héros, la boîte de dialogue).
	EtatHeros.soigner_tout()                                     # Tous les cœurs reviennent.
	effet_priere()                                               # La lumière descend sur l'autel.
	Sons.jouer_effet("potion")                                   # (un son doux de soin)
	if monde == null or monde.heros == null:                     # (Pas de monde : tests simples.)
		return
	if Sauvegarde.emplacement_actif > 0:                         # Une partie en cours : sauvegardée tout de suite.
		Sauvegarde.noter_autel(zone.scene_file_path if zone else "", monde.heros.case, monde.heros.regard)   # Le point de retour.
		var ok := Sauvegarde.sauver(Sauvegarde.emplacement_actif, "autel")   # On sauvegarde avec la raison « autel ».
		monde.dialogue.ouvrir(["Tu t'agenouilles devant la statue. Une lumière douce t'enveloppe : tes forces reviennent.", "Partie sauvegardée." if ok else "La sauvegarde n'a pas pu se faire."])
	else:                                                        # Pas encore de partie : on choisit l'emplacement (l'autel sera noté seulement si on sauvegarde).
		monde.dialogue.ouvrir(["Tu t'agenouilles devant la statue. Une lumière douce t'enveloppe : tes forces reviennent."])
		monde.dialogue.fini.connect(func(): MenuDepart.ouvrir_pause(monde, "sauvegarder"), CONNECT_ONE_SHOT)   # (après le texte)


# L'effet de lumière : la colonne apparaît puis s'efface, des étincelles dorées montent autour de la statue.
func effet_priere() -> void:
	var anim := create_tween()                                   # La force de l'effet : 0 → 1 → 0.
	anim.tween_property(self, "priere", 1.0, DUREE_PRIERE * 0.3).set_trans(Tween.TRANS_SINE)
	anim.tween_property(self, "priere", 0.0, DUREE_PRIERE * 0.7).set_trans(Tween.TRANS_SINE)
	for i in NB_ETINCELLES:                                      # Les étincelles :
		var e := Sprite2D.new()                                  #   une petite étincelle...
		e.texture = _point()
		e.material = _additif()
		e.modulate = Color(COULEUR_PRIERE, 0.0)
		e.z_index = 6
		e.position = Vector2(16 + randf_range(-18, 18), randf_range(-8, 4))   #   ... au pied de la statue (au hasard),
		add_child(e)
		var monte := create_tween()                              #   ... qui monte en scintillant, puis disparaît.
		monte.tween_interval(randf() * DUREE_PRIERE * 0.5)       #   (pas toutes en même temps)
		monte.tween_property(e, "modulate:a", 1.0, 0.15)
		monte.parallel().tween_property(e, "position:y", e.position.y - randf_range(40, 70), DUREE_PRIERE * 0.6)
		monte.tween_property(e, "modulate:a", 0.0, 0.3)
		monte.tween_callback(e.queue_free)                       #   (rangée à la fin)


# ------------------------------------------------------------------ PETITES IMAGES (fabriquées une fois)

# La lueur : un disque doux qui s'efface vers les bords (un peu plus haut que large, comme la statue).
static func _lueur() -> Texture2D:
	if _texture_lueur == null:
		var img := Image.create(48, 64, false, Image.FORMAT_RGBA8)   # Une petite image...
		for x in 48:
			for y in 64:
				var d := Vector2((x - 23.5) / 24.0, (y - 31.5) / 32.0).length()   # ... la distance au centre (0 à 1)...
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0) ** 2))   # ... blanc au centre, transparent au bord.
		_texture_lueur = ImageTexture.create_from_image(img)
	return _texture_lueur


# La colonne de lumière : une bande verticale douce, plus claire au milieu, qui s'efface en haut et en bas.
static func _colonne() -> Texture2D:
	if _texture_colonne == null:
		var img := Image.create(28, 120, false, Image.FORMAT_RGBA8)
		for x in 28:
			for y in 120:
				var largeur := 1.0 - absf((x - 13.5) / 14.0)     # Clair au milieu, transparent sur les côtés...
				var hauteur := clampf(minf(y / 30.0, (119 - y) / 12.0), 0.0, 1.0)   # ... et en haut (long fondu) et en bas.
				img.set_pixel(x, y, Color(1, 1, 1, clampf(largeur * largeur * hauteur, 0.0, 1.0)))
		_texture_colonne = ImageTexture.create_from_image(img)
	return _texture_colonne


# Une étincelle : une petite croix de lumière (5 x 5 pixels).
static func _point() -> Texture2D:
	if _texture_point == null:
		var img := Image.create(5, 5, false, Image.FORMAT_RGBA8)
		for i in 5:                                              # La croix...
			img.set_pixel(2, i, Color(1, 1, 1, 0.6))
			img.set_pixel(i, 2, Color(1, 1, 1, 0.6))
		img.set_pixel(2, 2, Color.WHITE)                         # ... et son cœur très clair.
		_texture_point = ImageTexture.create_from_image(img)
	return _texture_point


# Le mélange normal, mais toujours éclairé (pas assombri par la nuit ni par une pièce sombre).
static func _sans_ombre() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m


# Le mélange « lumière » : ce qui est dessiné éclaircit ce qu'il y a dessous, et reste visible la nuit.
static func _additif() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m
