# combattant_visuel.gd : le DESSIN d'un combattant sur l'écran de combat (le héros, un gobelin, un loup).
# Il sait :
#   - s'afficher en grand, tourné vers l'adversaire (le héros regarde à droite, les monstres à gauche) ;
#   - jouer ses animations (attente, marche, attaque, blessure, mort) ;
#   - avancer vers sa cible et frapper, puis revenir ;
#   - clignoter et reculer quand il est touché.
# Repris de l'ancienne version (archives/version_1/jeu/combat/combattant.gd) : les numéros d'images du gobelin
# et du loup, l'épée LPC en 3 calques (derrière / corps / devant), le recul, le clignotement, l'ombre ovale.

class_name CombattantVisuel  # Utilisable partout sous le nom « CombattantVisuel ».
extends Node2D               # Un élément du monde 2D.

signal anim_finie            # Envoyé quand une animation qui ne se répète pas est finie.

const ECHELLE_HEROS := 2.0       # Le héros est dessiné deux fois plus grand que sur la carte.
const ECHELLE_MONSTRE := 1.6     # Les monstres un peu moins (ils peuvent être plusieurs).
const IMAGE_GOBELIN := "res://assets/graphismes/lpc/monstres/gobelins/goblinsword_0.png"   # 11 colonnes × 5 lignes de 64 × 64.
const IMAGE_LOUP := "res://assets/graphismes/lpc/monstres/loups/wolfsheet6_0.png"          # Découpé à la main (64 × 32).
const DOSSIER_EPEE := "res://assets/graphismes/lpc/armes/epee/grand_slash/"                # L'épée du héros (images de 192 × 192).
# Nombre d'images des animations du héros (ligne « vers la droite » des planches LPC).
const IMAGES_HEROS := {"combat": 2, "slash": 6, "hurt": 6, "walk": 8}

var donnees: Combattant              # Ses chiffres (nom, vie...).
var place := Vector2.ZERO            # Sa place dans le combat (il y revient après avoir attaqué).
var dossier_heros := ""              # Héros : le dossier de calques LPC...
var look_heros: ApparenceHeros = null   # ... ou le look fait dans le créateur de personnage.
var corps: Apparence                 # Héros : ses calques LPC (le même script que sur la carte).
var epee_derriere: Sprite2D          # Héros : la partie de l'épée derrière le corps (pendant la frappe).
var epee_devant: Sprite2D            # Héros : la partie de l'épée devant le corps.
var image: Sprite2D                  # Monstre : son image (une seule planche).
var images: Array = []               # Les images de l'animation en cours (numéros ou rectangles).
var index_image := 0                 # L'image affichée.
var temps_image := 0.0               # Temps passé sur l'image actuelle.
var vitesse_anim := 8.0              # Images par seconde.
var en_boucle := true                # Vrai si l'animation se répète (attente, marche).
var anim := ""                       # Le nom de l'animation en cours.
var anim_corps := ""                 # Héros : l'animation dont les calques sont chargés.
var termine := false                 # Vrai quand l'animation (non répétée) est finie.
var respiration := 0.0               # Pour un léger mouvement de respiration à l'arrêt.


# Prépare le dessin d'un combattant. Pour le héros, on donne son dossier de calques OU son look.
func preparer(c: Combattant, dossier := "", look: ApparenceHeros = null) -> void:
	donnees = c
	if c.dessin == "heros":                                    # LE HÉROS (calques LPC, regard vers la droite).
		dossier_heros = dossier
		look_heros = look
		scale = Vector2.ONE * ECHELLE_HEROS
		epee_derriere = _sprite_epee("bg.png")                 # L'épée derrière (dessinée avant le corps)...
		corps = Apparence.new()
		corps.set_process(false)                               # (C'est nous qui choisissons les images.)
		add_child(corps)
		epee_devant = _sprite_epee("fg.png")                   # ... puis l'épée devant.
	else:                                                      # UN MONSTRE (une seule planche, regard vers la gauche).
		scale = Vector2.ONE * ECHELLE_MONSTRE * c.taille
		image = Sprite2D.new()
		if c.dessin == "loup":
			image.texture = load(IMAGE_LOUP)
			image.region_enabled = true                        # Le loup : on découpe un rectangle par image.
			image.offset = Vector2(0, -12)                     # Les pattes à la position du combattant.
		else:
			image.texture = load(IMAGE_GOBELIN)
			image.hframes = 11
			image.vframes = 5
			image.offset = Vector2(0, -20)                     # Les pieds à la position du combattant.
		image.self_modulate = c.teinte                         # Le chef est plus rouge.
		add_child(image)
	jouer("attente", true)


# Un calque d'épée (caché tant que le héros ne frappe pas).
func _sprite_epee(fichier: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(DOSSIER_EPEE + fichier)
	s.hframes = s.texture.get_width() / 192                    # 6 colonnes...
	s.vframes = s.texture.get_height() / 192                   # ... et 4 lignes (une par direction).
	s.offset = Vector2(0, -16)                                 # Même décalage que les calques du corps.
	s.visible = false
	add_child(s)
	return s


# Lance une animation : "attente", "marche", "attaque", "touche" ou "mort".
# "boucle" : elle se répète. Sinon, on peut attendre sa fin avec « await attendre_fin() ».
func jouer(nom_anim: String, boucle := false, images_par_seconde := 10.0) -> void:
	anim = nom_anim
	en_boucle = boucle
	termine = false
	vitesse_anim = images_par_seconde
	index_image = 0
	temps_image = 0.0
	if donnees.dessin == "heros":
		images = _images_heros(nom_anim)
	elif donnees.dessin == "loup":
		images = _images_loup(nom_anim)
	else:
		images = _images_gobelin(nom_anim)
	_afficher_image()


# Les images du héros. Chaque image = [animation LPC, colonne, ligne].
func _images_heros(nom_anim: String) -> Array:
	if look_heros != null:                                     # Look du créateur : seule la marche existe.
		match nom_anim:
			"marche", "attaque":
				return range(1, 9).map(func(i): return ["walk", i, 3])   # Il marche (et « frappe » en fonçant).
			_:
				return [["walk", 0, 3]]                        # Debout, tourné vers la droite.
	match nom_anim:
		"marche":
			return range(1, 9).map(func(i): return ["walk", i, 3])       # Marche vers la droite (colonnes 1 à 8).
		"attaque":
			return range(6).map(func(i): return ["slash", i, 3])         # Coup d'épée vers la droite.
		"touche":
			return [["hurt", 0, 0], ["hurt", 1, 0], ["combat", 0, 3]]    # Il plie sous le coup, puis se redresse.
		"mort":
			return range(6).map(func(i): return ["hurt", i, 0])          # Il tombe (la planche « hurt » n'a qu'une ligne).
	return [["combat", 0, 3], ["combat", 1, 3]]                          # Attente : en garde, vers la droite.


# Les images du gobelin (numéros de case dans la planche ; ligne 3 = tourné vers la gauche).
func _images_gobelin(nom_anim: String) -> Array:
	match nom_anim:
		"marche": return [34, 35, 36, 37, 38, 39]
		"attaque": return [40, 41, 42, 43, 43]
		"touche": return [44, 33]
		"mort": return [44, 45, 46, 47, 48]
	return [33, 33, 33, 34]                                    # Attente.


# Les images du loup (rectangles de 64 × 32, tourné vers la gauche).
func _images_loup(nom_anim: String) -> Array:
	var liste := []
	match nom_anim:
		"marche":
			for i in 5: liste.append(Rect2(320 + i * 64, 288, 64, 32))
		"attaque":
			for i in 5: liste.append(Rect2(320 + i * 64, 352, 64, 32))
		"touche":
			liste = [Rect2(320 + 2 * 64, 192, 64, 32), Rect2(320, 192, 64, 32)]
		"mort":
			liste = [Rect2(320 + 2 * 64, 192, 64, 32), Rect2(320 + 3 * 64, 192, 64, 32)]
		_:
			for i in 2: liste.append(Rect2(320 + i * 64, 192, 64, 32))
	return liste


# Appelée à chaque image : l'animation avance, et le combattant « respire » quand il attend.
func _process(delta: float) -> void:
	respiration += delta
	var souffle := 1.0                                         # Taille normale...
	if anim == "attente":                                      # ... sauf à l'attente : gonfle et dégonfle très légèrement.
		souffle = 1.0 + sin(respiration * 3.0) * 0.015
	for enfant in get_children():
		if enfant is Node2D:
			enfant.scale = Vector2(1.0, souffle)
	if images.size() <= 1 and en_boucle:
		return
	temps_image += delta
	if temps_image < 1.0 / vitesse_anim:
		return
	temps_image = 0.0
	if index_image + 1 < images.size():                        # Image suivante...
		index_image += 1
	elif en_boucle:                                            # ... ou retour au début (animation qui boucle)...
		index_image = 0
	elif not termine:                                          # ... ou fin : on reste sur la dernière image et on prévient.
		termine = true
		anim_finie.emit()
		return
	else:
		return
	_afficher_image()


# Affiche l'image actuelle.
func _afficher_image() -> void:
	if images.is_empty():
		return
	var i = images[index_image]
	if donnees.dessin == "heros":
		var nom_corps: String = i[0]
		if nom_corps != anim_corps:                            # Nouvelle animation LPC : on recharge les calques.
			anim_corps = nom_corps
			corps.ligne = 0                                    # (Ligne 0 au chargement : elle existe dans toutes les planches.)
			if look_heros != null:
				corps.charger_heros(look_heros, nom_corps)
			else:
				corps.charger(dossier_heros, nom_corps)
		for calque in corps.calques:                           # Chaque calque (ligne bornée à sa planche).
			calque.frame_coords = Vector2i(mini(i[1], calque.hframes - 1), mini(i[2], calque.vframes - 1))
		var avec_epee: bool = nom_corps == "slash" and look_heros == null   # L'épée ne se voit que pendant la frappe.
		for e in [epee_derriere, epee_devant]:
			e.visible = avec_epee
			if avec_epee:
				e.frame_coords = Vector2i(mini(i[1], e.hframes - 1), 3)
	elif donnees.dessin == "loup":
		image.region_rect = i
	else:
		image.frame = int(i)


# Attend la fin de l'animation en cours (sans rester bloqué si elle est déjà finie ou si elle boucle).
func attendre_fin() -> void:
	if en_boucle or termine:
		return
	await anim_finie


# La hauteur du dessin au-dessus des pieds, en pixels de l'écran (pour poser la fiche au-dessus de la tête).
func hauteur() -> float:
	var haut := 34.0                          # Le héros (calques LPC).
	if donnees.dessin == "gobelin":
		haut = 42.0
	elif donnees.dessin == "loup":
		haut = 26.0
	return haut * absf(scale.y)


# La moitié de la largeur du dessin, en pixels de l'écran (pour s'arrêter juste devant lui en attaquant).
func demi_largeur() -> float:
	var demi := 14.0                          # Le héros.
	if donnees.dessin == "gobelin":
		demi = 15.0
	elif donnees.dessin == "loup":
		demi = 26.0
	return demi * absf(scale.x)


# Fait clignoter le combattant d'une couleur (blanc quand il est touché, vert quand il est soigné...).
func clignoter(couleur: Color, duree := 0.25) -> void:
	modulate = couleur
	var t := create_tween()
	for k in 2:                                                # Deux clignotements...
		t.tween_property(self, "modulate", Color(1, 1, 1, 0.35), duree / 4)
		t.tween_property(self, "modulate", couleur, duree / 4)
	t.tween_property(self, "modulate", Color.WHITE, duree / 2) # ... puis retour à la normale.


# Petit recul quand il est touché (vers la gauche pour un allié, vers la droite pour un ennemi).
func reculer(force := 12.0) -> void:
	var sens := -1.0 if donnees.est_allie else 1.0
	var t := create_tween()
	t.tween_property(self, "position:x", place.x + sens * force, 0.06)
	t.tween_property(self, "position:x", place.x, 0.22).set_trans(Tween.TRANS_BACK)


# Dessine l'ombre ovale sous ses pieds (les calques du héros ont déjà la leur).
func _draw() -> void:
	if donnees == null or donnees.dessin == "heros":
		return
	var largeur := 22.0 if donnees.dessin == "loup" else 15.0
	var points := PackedVector2Array()
	for k in 24:
		var angle := TAU * k / 24.0
		points.append(Vector2(cos(angle) * largeur, sin(angle) * 4.0 + 10.0))
	draw_colored_polygon(points, Color(0, 0, 0, 0.3))
