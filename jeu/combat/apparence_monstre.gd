# apparence_monstre.gd : le DESSIN d'un monstre (slime, chauve-souris, araignée, loup, sanglier, gobelin, squelette),
# dans les 4 directions, avec ses animations (attente, marche, attaque, touche, mort).
# Il sert à la fois SUR LA CARTE (monstre_carte.gd : il se tourne vers où il marche)
# et EN COMBAT (combattant_visuel.gd : toujours tourné vers la gauche, vers le héros).
# Les images viennent de DonneesMonstres.images() (les planches LPC, vérifiées direction par direction).
# Les PIEDS du monstre sont toujours pile sur sa position (calculé d'après les pixels de chaque image).

class_name ApparenceMonstre  # Utilisable partout sous le nom « ApparenceMonstre ».
extends Sprite2D             # Une image (on change le morceau de planche affiché).

signal anim_finie            # Envoyé quand une animation qui ne se répète pas est finie.

var dessin := "slime"        # Le dessin (clé de DonneesMonstres.APPARENCES).
var direction := "bas"       # Où il regarde : "haut", "gauche", "bas" ou "droite".
var anim := ""               # L'animation en cours.
var rects: Array = []        # Les rectangles de la planche, image par image.
var index_image := 0         # L'image affichée.
var temps_image := 0.0       # Le temps passé sur cette image.
var vitesse_anim := 8.0      # Images par seconde.
var en_boucle := true        # Vrai si l'animation se répète.
var termine := false         # Vrai quand une animation non répétée est finie.
var pied := 0.0              # La rangée des pieds dans l'image (pour poser les pieds sur la position).
var recale := false          # Planche mal alignée (gobelin, #43) : chaque image est posée d'après SES pieds...
var recale_x := false        # ... et centrée d'après SON corps (sinon il glisse à côté de son ombre).
var centre_x := 32.0         # Le milieu horizontal du corps (au repos), pour centrer même avec une arme sur le côté.
static var _bas_visibles := {}       # Mémoire : [planche, rectangle] → la partie non transparente (calculée une fois).
static var _centres_visibles := {}   # Mémoire : [dessin, direction] → le milieu horizontal du corps.
static var _hauts_visibles := {}     # Mémoire : [planche, rects] → la rangée la plus haute de l'animation.


# Prépare le dessin d'un monstre, tourné dans une direction.
func preparer(nom_dessin: String, dir := "bas") -> void:
	dessin = nom_dessin                      # Son dessin...
	direction = dir                          # ... sa direction...
	centered = false                         # (On place nous-mêmes le coin de l'image : les pieds sur la position.)
	region_enabled = true                    # On montre un morceau de la planche à la fois.
	jouer("attente", true, 4.0)              # ... et il attend.


# Lance une animation. "boucle" : elle se répète ; sinon on peut attendre sa fin (signal anim_finie).
func jouer(nom_anim: String, boucle := true, images_par_seconde := 8.0) -> void:
	anim = nom_anim                          # Le nom...
	en_boucle = boucle                       # ... se répète-t-elle ?
	vitesse_anim = images_par_seconde        # ... sa vitesse.
	termine = false
	index_image = 0                          # On repart de la 1re image.
	temps_image = 0.0
	_charger()                               # Les rectangles de cette animation, dans cette direction.
	_afficher()


# Se tourne vers une direction (vecteur ou nom), sans changer d'animation.
func tourner(dir: Variant) -> void:
	var nom: String = DonneesMonstres.DIRECTIONS.get(dir, "bas") if dir is Vector2i else str(dir)   # Le nom de la direction.
	if nom == direction:                     # Déjà tourné par là : rien à faire.
		return
	direction = nom
	_charger()                               # Les images de cette direction (même animation, même image).
	_afficher()


# Charge les rectangles de l'animation en cours pour la direction en cours, et calcule la rangée des pieds.
func _charger() -> void:
	var r := DonneesMonstres.images(dessin, anim, direction)   # [planche, rectangles]
	if texture == null or texture.resource_path != r[0]:       # Nouvelle planche (le sanglier en a 4) :
		texture = load(r[0])                                   #   on la charge.
	rects = r[1]
	index_image = mini(index_image, rects.size() - 1)          # (On garde l'image si elle existe encore.)
	recale = DonneesMonstres.APPARENCES.get(dessin, {}).get("recale", false) and anim != "attaque"   # (À l'attaque, le pied avance exprès.)
	pied = 0.0
	for rect in rects:                                         # Les pieds : le bas des pixels visibles, le plus bas de toutes les images
		pied = maxf(pied, _bas_visible(rect))                  # (même rangée pour toute l'animation : rien ne saute).
	centre_x = _centre_pose(dessin, direction)                 # Milieu horizontal fixe d'après la pose au repos.
	recale_x = recale and anim in ["attente", "marche"]         # (Une chute part exprès sur le côté.)


# Calcule le centre de masse horizontal de la pose au repos pour cette direction (évite qu'une lance/épée décale le corps).
func _centre_pose(nom_dessin: String, dir: String) -> float:
	var cle := [nom_dessin, dir]                               # Calculé une seule fois par espèce et direction.
	if _centres_visibles.has(cle):
		return _centres_visibles[cle]
	var r := DonneesMonstres.images(nom_dessin, "attente", dir)
	var liste: Array = r[1]
	if liste.is_empty():
		return 32.0
	_centres_visibles[cle] = _centre_image(load(r[0]), liste[0])
	return _centres_visibles[cle]


# Le milieu du corps d'une image de la planche en cours (calculé une seule fois par image).
func _centre_de(rect: Rect2) -> float:
	var cle := [texture.resource_path, rect]
	if not _centres_visibles.has(cle):
		_centres_visibles[cle] = _centre_image(texture, rect)
	return _centres_visibles[cle]


# Le centre de masse horizontal des pixels visibles d'un morceau de planche.
func _centre_image(tex: Texture2D, rect: Rect2) -> float:
	var img := tex.get_image().get_region(Rect2i(rect))
	var utile := img.get_used_rect()
	if utile.size.x <= 0:
		return rect.size.x / 2.0
	var somme_x := 0.0                                         # Centre de gravité horizontal des pixels visibles...
	var compte := 0                                            # ... insensible à la pointe fine d'une arme sur le côté.
	for py in range(utile.position.y, utile.end.y):
		for px in range(utile.position.x, utile.end.x):
			if img.get_pixel(px, py).a > 0.05:
				somme_x += float(px) + 0.5
				compte += 1
	return somme_x / float(compte) if compte > 0 else rect.size.x / 2.0


# La rangée la plus basse des pixels non transparents d'un rectangle de la planche (dans le rectangle).
func _bas_visible(rect: Rect2) -> float:
	var cle := [texture.resource_path, rect]                   # Calculé une seule fois par image.
	if not _bas_visibles.has(cle):
		var image := texture.get_image().get_region(Rect2i(rect))   # Le morceau de planche...
		var utile := image.get_used_rect()                     # ... et ses pixels visibles.
		_bas_visibles[cle] = float(utile.end.y) if utile.size.y > 0 else rect.size.y
	return _bas_visibles[cle]


# Montre l'image actuelle, centrée sur le corps, les pieds posés sur la position (les chauves-souris volent un peu plus haut).
func _afficher() -> void:
	if rects.is_empty():
		return
	var rect: Rect2 = rects[index_image]                       # Le morceau de planche...
	region_rect = rect                                         # ... affiché,
	var vol: float = DonneesMonstres.APPARENCES.get(dessin, {}).get("vole", 0.0)   # (hauteur de vol)
	var x := roundf(_centre_de(rect)) if recale_x else centre_x   # Le milieu du corps et les pieds : ceux de l'animation,
	var y := _bas_visible(rect) if recale else pied            #   ou ceux de cette image si la planche est mal alignée.
	offset = Vector2(-x, -y - vol)                             # ... corps centré en largeur, les pieds sur la position.


# L'image de l'animation « attaque » où le coup porte.
func image_du_coup() -> int:
	return int(DonneesMonstres.APPARENCES.get(dessin, {}).get("coup", 2))


# Montre tout de suite une image précise de l'animation en cours.
func montrer_image(numero: int) -> void:
	index_image = clampi(numero, 0, rects.size() - 1)
	temps_image = 0.0
	_afficher()


# La hauteur du dessin au-dessus des pieds (en pixels de la planche, sans agrandissement).
func hauteur_visible() -> float:
	if rects.is_empty() or texture == null:
		return 24.0
	var cle := [texture.resource_path, rects]                  # Calculé une fois : le point le plus haut de toute l'animation.
	if not _hauts_visibles.has(cle):
		var haut_min := float(rects[0].size.y)
		var tex_img := texture.get_image()
		for rect in rects:
			var utile := tex_img.get_region(Rect2i(rect)).get_used_rect()
			if utile.size.y > 0:
				haut_min = minf(haut_min, float(utile.position.y))
		_hauts_visibles[cle] = haut_min
	var vol: float = DonneesMonstres.APPARENCES.get(dessin, {}).get("vole", 0.0)
	return pied - float(_hauts_visibles[cle]) + vol            # ... du haut de la tête (ou du sommet du bond) jusqu'aux pieds (+ le vol).


# Attend la fin de l'animation en cours (sans rester bloqué si elle boucle ou est déjà finie).
func attendre_fin() -> void:
	if en_boucle or termine:
		return
	await anim_finie


# Appelée à chaque image : l'animation avance.
func _process(delta: float) -> void:
	if rects.size() <= 1 and en_boucle:      # Une seule image qui boucle : rien à faire.
		return
	temps_image += delta
	if temps_image < 1.0 / vitesse_anim:     # Pas encore le moment de changer d'image.
		return
	temps_image = 0.0
	if index_image + 1 < rects.size():       # Image suivante...
		index_image += 1
	elif en_boucle:                          # ... ou retour au début...
		index_image = 0
	elif not termine:                        # ... ou fin : on reste sur la dernière et on prévient.
		termine = true
		anim_finie.emit()
		return
	else:
		return
	_afficher()
