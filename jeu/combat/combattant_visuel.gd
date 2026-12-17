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
const PIEDS_HEROS := Vector2(0, -14)   # Remonte les calques LPC : ses pieds sont pile sur sa place, comme ceux des monstres.
const DECALAGE_OMBRE_Y := -1.0   # L'ombre au sol reste sous les pieds (en y = 0), comme sur la carte.
const DOSSIER_EPEE := "res://assets/graphismes/lpc/armes/epee/grand_slash/"                # L'épée habituelle (images de 192 × 192).
const DOSSIER_ARC := "res://assets/graphismes/lpc/armes/arc/shoot/"                       # L'arc de Lysa (images de 64 × 64).
const IMAGE_DU_TIR := 9          # Lysa : l'image où la flèche quitte l'arc.
const IMAGE_DU_SORT := 5          # Sept : l'image où le sort quitte sa main.
# Nombre d'images des animations du héros (ligne « vers la droite » des planches LPC).
const IMAGES_HEROS := {"combat": 2, "slash": 6, "hurt": 6, "walk": 8}
const IMAGE_DU_COUP_HEROS := 4   # Pour le héros : l'image 4, quand l'épée passe DEVANT lui (avant : elle est encore dans son dos).

var donnees: Combattant              # Ses chiffres (nom, vie...).
var place := Vector2.ZERO            # Sa place dans le combat (il y revient après avoir attaqué).
var dossier_heros := ""              # Héros : le dossier de calques LPC...
var look_heros: ApparenceHeros = null   # ... ou le look fait dans le créateur de personnage.
var corps: Apparence                 # Héros : ses calques LPC (le même script que sur la carte).
var epee_derriere: Sprite2D          # Héros : la partie de l'épée derrière le corps (pendant la frappe).
var epee_devant: Sprite2D            # Héros : la partie de l'épée devant le corps.
var image: ApparenceMonstre          # Monstre : son dessin (planches LPC, voir apparence_monstre.gd), tourné vers la gauche.
var images: Array = []               # Les images de l'animation en cours (numéros ou rectangles).
var index_image := 0                 # L'image affichée.
var temps_image := 0.0               # Temps passé sur l'image actuelle.
var vitesse_anim := 8.0              # Images par seconde.
var en_boucle := true                # Vrai si l'animation se répète (attente, marche).
var anim := ""                       # Le nom de l'animation en cours.
var anim_corps := ""                 # Héros : l'animation dont les calques sont chargés.
var termine := false                 # Vrai quand l'animation (non répétée) est finie.
var respiration := 0.0               # Pour un léger mouvement de respiration à l'arrêt.
static var _zones_visibles := {}     # Mémoire : [image, rectangle découpé] → la partie NON transparente (calculée une fois).


# Prépare le dessin d'un combattant. Pour le héros, on donne son dossier de calques OU son look.
func preparer(c: Combattant, dossier := "", look: ApparenceHeros = null) -> void:
	donnees = c
	if c.dessin == "heros":                                    # LE HÉROS (calques LPC, regard vers la droite).
		dossier_heros = dossier if c.dossier == "" else c.dossier   # (Un compagnon a ses propres planches...)
		look_heros = look if c.dossier == "" else null         # ... et jamais le look du héros.
		scale = Vector2.ONE * ECHELLE_HEROS
		epee_derriere = _sprite_arme("bg.png")                 # L'épée derrière (dessinée avant le corps)...
		corps = Apparence.new()
		corps.position = PIEDS_HEROS
		corps.set_process(false)                               # (C'est nous qui choisissons les images.)
		add_child(corps)
		epee_devant = _sprite_arme("fg.png")                   # ... puis l'épée devant.
	else:                                                      # UN MONSTRE (une seule planche, regard vers la gauche).
		scale = Vector2.ONE * ECHELLE_MONSTRE * c.taille
		image = ApparenceMonstre.new()                         # Son dessin, tourné vers la gauche (vers le héros).
		image.preparer(c.dessin, "gauche")
		image.set_process(false)                               # (C'est nous qui faisons avancer les images.)
		image.self_modulate = c.teinte                         # Les chefs sont plus rouges.
		add_child(image)
	jouer("attente", true)


# Un calque de l'arme, épée ou arc (caché tant que le combattant ne frappe pas).
func _sprite_arme(fichier: String) -> Sprite2D:
	var s := Sprite2D.new()
	var arc := donnees.arme == "arc"
	var cote := 64 if arc else 192                             # La taille d'une image de la planche.
	var portee := Equipement.dossier_arme() + "/grand_slash/"  # L'épée qu'il porte (16/12)...
	var epee := portee if donnees.dossier == "" and ResourceLoader.exists(portee + fichier) else DOSSIER_EPEE   # ... sinon l'épée habituelle.
	s.texture = load((DOSSIER_ARC if arc else epee) + fichier)
	s.hframes = s.texture.get_width() / cote                   # 6 colonnes (13 pour l'arc)...
	s.vframes = s.texture.get_height() / cote                  # ... et 4 lignes (une par direction).
	s.position = PIEDS_HEROS
	s.offset = Vector2(0, -16)                                 # Même décalage que les calques du corps.
	s.visible = false
	add_child(s)
	return s


# Vrai s'il se bat avec une arme dessinée (pas Sept, qui lance des sorts, ni Jin, qui frappe avec ses poings).
func _arme_visible() -> bool:
	return donnees.arme in ["epee", "arc"]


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
	else:                                                      # Un monstre : ses images viennent de DonneesMonstres.
		image.jouer(nom_anim, boucle, images_par_seconde)
		images = image.rects
	_afficher_image()


# Les images du héros. Chaque image = [animation LPC, colonne, ligne].
func _images_heros(nom_anim: String) -> Array:
	# Le look du créateur a la marche, le coup d'épée et la blessure (pas la « garde ») : il attend debout.
	var arc := donnees.arme == "arc"                          # Lysa non plus.
	var debout := look_heros != null or donnees.dossier != ""   # Un compagnon n'a pas la « garde » : il attend debout.
	var repos := ["walk", 0, 3] if debout else ["combat", 0, 3]
	match nom_anim:
		"marche":
			return range(1, 9).map(func(i): return ["walk", i, 3])       # Marche vers la droite (colonnes 1 à 8).
		"attaque" when arc:
			return range(13).map(func(i): return ["shoot", i, 3])        # Tir à l'arc vers la droite.
		"attaque" when donnees.arme == "magie":
			return range(7).map(func(i): return ["spellcast", i, 3])     # Un sort lancé vers la droite (Sept).
		"attaque":
			return range(6).map(func(i): return ["slash", i, 3])         # Coup d'épée vers la droite.
		"touche":
			return [["hurt", 0, 0], ["hurt", 1, 0], repos]               # Il plie sous le coup, puis se redresse.
		"mort":
			return range(6).map(func(i): return ["hurt", i, 0])          # Il tombe (la planche « hurt » n'a qu'une ligne).
	if debout:
		return [repos]                                                   # Attente (créateur) : debout, vers la droite.
	return [["combat", 0, 3], ["combat", 1, 3]]                          # Attente : en garde, vers la droite.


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
		var avec_epee: bool = nom_corps in ["slash", "shoot"] and _arme_visible()   # L'arme ne se voit que pendant la frappe (ou le tir).
		for e in [epee_derriere, epee_devant]:
			e.visible = avec_epee
			if avec_epee:
				e.frame_coords = Vector2i(mini(i[1], e.hframes - 1), 3)
	else:
		image.montrer_image(index_image)                       # Le monstre : la même image dans sa planche.


# L'image de l'animation « attaque » où le coup porte (le héros et les monstres n'ont pas la même).
func image_du_coup() -> int:
	if donnees.arme == "arc" and donnees.dessin == "heros":
		return IMAGE_DU_TIR
	if donnees.arme == "magie" and donnees.dessin == "heros":
		return IMAGE_DU_SORT
	return IMAGE_DU_COUP_HEROS if donnees.dessin == "heros" else image.image_du_coup()


# Montre tout de suite une image précise de l'animation en cours (ex : l'image du coup, au moment où il porte).
func montrer_image(numero: int) -> void:
	index_image = clampi(numero, 0, images.size() - 1)
	temps_image = 0.0
	_afficher_image()


# Le RECTANGLE qu'occupe vraiment le dessin (ses pixels non transparents), dans le repère du plateau de combat.
# On ne compte que le corps (pas l'épée : elle doit pouvoir toucher la cible). C'est la « vraie largeur »
# du combattant : le chef gobelin (plus grand) a un rectangle plus large qu'un gobelin.
func rectangle() -> Rect2:
	var total := Rect2()                                       # (Vide au départ.)
	var premier := true
	var vers_parent := get_transform() * get_global_transform().affine_inverse()   # Du repère de l'écran à celui du plateau.
	for s in find_children("*", "Sprite2D", true, false):
		var sprite := s as Sprite2D
		if sprite == epee_derriere or sprite == epee_devant or not sprite.visible or sprite.texture == null:
			continue                                           # L'épée et les calques cachés ne comptent pas...
		if "shadow" in sprite.texture.resource_path:
			continue                                           # ... ni l'ombre au sol (ce n'est pas le corps).
		var zone := _zone_visible(sprite)                      # Ses pixels visibles, dans son propre repère.
		if zone.size == Vector2.ZERO:
			continue
		var passage := vers_parent * sprite.get_global_transform()   # Du repère du calque à celui du plateau.
		var coins := [passage * zone.position, passage * zone.end, passage * Vector2(zone.position.x, zone.end.y), passage * Vector2(zone.end.x, zone.position.y)]
		var r := Rect2(coins[0], Vector2.ZERO)
		for coin in coins:
			r = r.expand(coin)                                 # Le rectangle qui contient les 4 coins.
		total = r if premier else total.merge(r)
		premier = false
	return total


# La partie non transparente de l'image affichée par un calque, dans le repère du calque (décalage compris).
func _zone_visible(sprite: Sprite2D) -> Rect2:
	var decoupe: Rect2                                         # Le morceau de la planche affiché.
	if sprite.region_enabled:
		decoupe = sprite.region_rect                           # (Le loup : un rectangle choisi à la main.)
	else:
		var l := sprite.texture.get_width() / sprite.hframes   # Taille d'une image de la planche...
		var h := sprite.texture.get_height() / sprite.vframes
		decoupe = Rect2(sprite.frame_coords.x * l, sprite.frame_coords.y * h, l, h)   # ... et sa place.
	var cle := [sprite.texture.resource_path, decoupe]
	if not _zones_visibles.has(cle):                           # Calculé une seule fois par image.
		var image := sprite.texture.get_image().get_region(Rect2i(decoupe))
		_zones_visibles[cle] = Rect2(image.get_used_rect())    # Le plus petit rectangle des pixels non transparents.
	var utile: Rect2 = _zones_visibles[cle]
	if utile.size == Vector2.ZERO:
		return Rect2()
	var coin := sprite.offset - decoupe.size / 2.0 if sprite.centered else sprite.offset   # Le coin haut gauche de l'image.
	return Rect2(coin + utile.position, utile.size)


# Attend la fin de l'animation en cours (sans rester bloqué si elle est déjà finie ou si elle boucle).
func attendre_fin() -> void:
	if en_boucle or termine:
		return
	await anim_finie


# La hauteur du dessin au-dessus des pieds, en pixels de l'écran (pour poser la fiche au-dessus de la tête).
func hauteur() -> float:
	var haut := 48.0                          # Le héros (calques LPC).
	if image:
		haut = image.hauteur_visible()        # Un monstre : mesuré sur son image (tête → pieds).
	return haut * absf(scale.y)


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
	var largeur: float = DonneesMonstres.APPARENCES.get(donnees.dessin, {}).get("ombre", 15.0)
	var points := PackedVector2Array()
	for k in 24:
		var angle := TAU * k / 24.0
		points.append(Vector2(cos(angle) * largeur, sin(angle) * 4.0 + DECALAGE_OMBRE_Y))   # Sous les pieds posés en y = 0.
	draw_colored_polygon(points, Color(0, 0, 0, 0.3))
