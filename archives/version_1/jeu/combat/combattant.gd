# combattant.gd : un personnage sur l'écran de combat (le héros, un gobelin, un loup...).
# Il sait :
#   - s'afficher en grand (×2) avec son ombre au sol ;
#   - jouer ses animations (attente, marche, attaque, blessure, mort) ;
#   - clignoter, trembler, reculer quand il est touché.
# Le héros est fait de calques LPC (corps + vêtements + arme), comme sur la carte.

class_name Combattant  # Nom du script, utilisable partout sous le nom "Combattant".
extends Node2D        # Un élément du monde 2D.

signal anim_finie     # Signal envoyé quand une animation (non répétée) se termine.

const ECHELLE := 2.0  # Les combattants sont dessinés deux fois plus grands que sur la carte.
const ECHELLE_MONSTRE := 1.6  # Les monstres un peu moins grands (ils peuvent être 5 !).
const DOSSIER_HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard/"
const DOSSIER_ARMES := "res://assets/graphismes/lpc/armes/"
# Nombre d'images de chaque animation du héros (sur la ligne "vers la droite").
const IMAGES_HEROS := {"walk": 8, "slash": 6, "thrust": 8, "shoot": 13, "combat": 2, "hurt": 6, "spellcast": 7}
# Animation du CORPS à utiliser pour chaque animation d'ARME (les grandes armes ont des images 3 fois plus grandes).
const CORPS_POUR := {"grand_slash": "slash", "grand_revers": "slash", "grand_thrust": "thrust"}

var est_heros := false           # Vrai pour le héros.
var type := ""                   # "heros", "gobelin" ou "loup".
var nom := ""                    # Nom affiché ("Gobelin", "Loup"...).
var pv := 10                     # Points de vie actuels.
var pv_max := 10                 # Points de vie maximum.
var infos: Dictionary = {}       # Les données de l'ennemi (donnees/ennemis.json).
var etourdi := false             # Vrai s'il doit passer son prochain tour.
var saignement := 0              # Nombre de tours de saignement restants.
var vol := 0                     # Pièces volées au héros (rendues si on le bat).
var bonus := 0                   # Bonus de dégâts (cri de guerre du chef).
var position_depart := Vector2.ZERO  # Sa place dans le combat (il y revient après avoir attaqué).

var calques: Array[Sprite2D] = []    # Les images empilées (une seule pour un monstre).
var images: Array = []               # La liste des images de l'animation en cours.
var index_image := 0                 # L'image affichée.
var temps_image := 0.0               # Temps passé sur l'image actuelle.
var vitesse := 10.0                  # Images par seconde.
var en_boucle := true                # Vrai si l'animation se répète (attente, marche).
var anim := ""                       # Nom de l'animation en cours.
var mort := false                    # Vrai quand il est vaincu.
var termine := false                 # Vrai quand l'animation en cours (non répétée) est finie.
var respiration := 0.0               # Pour un léger mouvement de respiration à l'arrêt.


# Prépare le héros (calques LPC + arme en main).
func preparer_heros() -> void:
	est_heros = true
	type = "heros"
	nom = Memoire.nom_du_heros() if Memoire.nom_du_heros() != "" else "Toi"
	pv = Heros.pv
	pv_max = Heros.PV_MAX
	scale = Vector2(ECHELLE, ECHELLE)
	jouer("combat", true, 3.0)


# Prépare un ennemi à partir de son identifiant dans donnees/ennemis.json (ex : "gobelin").
func preparer_ennemi(identifiant: String) -> void:
	infos = Donnees.ennemis.get(identifiant, {})
	type = infos.get("type", "gobelin")
	nom = infos.get("nom", identifiant)
	pv_max = infos.get("pv", 10)
	pv = pv_max
	var taille: float = infos.get("taille", 1.0)                  # Le chef est un peu plus grand.
	scale = Vector2(ECHELLE_MONSTRE, ECHELLE_MONSTRE) * taille
	var image := Sprite2D.new()                                   # Un monstre = une seule image.
	image.texture = load(infos.get("image", ""))
	if type == "gobelin":                                         # Planche de gobelin : 11 colonnes, 5 lignes de 64 × 64.
		image.hframes = 11
		image.vframes = 5
		image.offset = Vector2(0, -20)
	else:                                                         # Loup : on découpe les images à la main (64 × 32).
		image.region_enabled = true
		image.offset = Vector2(0, -12)
	var t: Array = infos.get("teinte", [1, 1, 1])                 # Couleur particulière (le chef est plus rouge).
	image.self_modulate = Color(t[0], t[1], t[2])
	add_child(image)
	calques.append(image)
	jouer("attente", true, 4.0)


# Lance une animation. "boucle" : elle se répète. À attendre avec "await anim_finie" si elle ne boucle pas.
func jouer(nom_anim: String, boucle: bool = false, images_par_seconde: float = 12.0) -> void:
	anim = nom_anim
	termine = false
	en_boucle = boucle
	vitesse = images_par_seconde
	index_image = 0
	temps_image = 0.0
	if est_heros:
		_construire_heros(nom_anim)
	else:
		images = _images_monstre(nom_anim)
	_afficher_image()


# Appelée à chaque image : on fait avancer l'animation, et le personnage "respire" quand il attend.
func _process(delta: float) -> void:
	respiration += delta
	if en_boucle and not mort and (anim == "attente" or anim == "combat"):
		var souffle := 1.0 + sin(respiration * 3.0) * 0.015         # Gonfle et dégonfle très légèrement.
		for c in calques:
			c.scale = Vector2(1.0, souffle)
	if images.size() <= 1:
		return
	temps_image += delta
	if temps_image < 1.0 / vitesse:
		return
	temps_image = 0.0
	index_image += 1
	if index_image >= images.size():                 # Fin de l'animation :
		if en_boucle:
			index_image = 0                          # on recommence,
		else:
			index_image = 0                          # ou on reste sur la dernière image,
			images = [images[-1]]
			_afficher_image()
			termine = true
			anim_finie.emit()                        # et on prévient.
			return
	_afficher_image()


# Affiche l'image actuelle de l'animation sur tous les calques.
func _afficher_image() -> void:
	if images.is_empty():
		return
	var image = images[index_image]
	if est_heros:                                    # Héros : "image" = numéro de colonne.
		for c in calques:
			var ligne := 3 if c.vframes == 4 else 0      # Ligne 3 = vers la droite (ligne 0 si une seule ligne).
			c.frame = ligne * c.hframes + min(int(image), c.hframes - 1)
	elif type == "gobelin":                          # Gobelin : "image" = numéro de case dans la planche.
		calques[0].frame = int(image)
	else:                                            # Loup : "image" = rectangle à découper.
		calques[0].region_rect = image


# Construit les calques du héros pour une animation : ombre, arme derrière, corps et vêtements, arme devant.
func _construire_heros(nom_anim: String) -> void:
	for c in calques:
		c.queue_free()
	calques.clear()
	var corps: String = CORPS_POUR.get(nom_anim, nom_anim)          # L'animation du corps (slash pour grand_slash...).
	var fichiers := Array(ResourceLoader.list_directory(DOSSIER_HEROS + corps)).filter(func(f): return f.ends_with(".png"))
	fichiers.sort()
	var ombre := fichiers.filter(func(f): return "shadow" in f)    # L'ombre en premier (tout en dessous).
	var autres := fichiers.filter(func(f): return not "shadow" in f)
	var dossier_arme: String = Donnees.armes.get(Heros.arme(), {}).get("dossier", "")
	var chemins: Array = []
	for f in ombre:
		chemins.append(DOSSIER_HEROS + corps + "/" + f)
	if dossier_arme != "" and ResourceLoader.exists(DOSSIER_ARMES + dossier_arme + "/" + nom_anim + "/bg.png"):
		chemins.append(DOSSIER_ARMES + dossier_arme + "/" + nom_anim + "/bg.png")   # Partie de l'arme derrière le corps.
	for f in autres:
		chemins.append(DOSSIER_HEROS + corps + "/" + f)
	if dossier_arme != "" and ResourceLoader.exists(DOSSIER_ARMES + dossier_arme + "/" + nom_anim + "/fg.png"):
		chemins.append(DOSSIER_ARMES + dossier_arme + "/" + nom_anim + "/fg.png")   # Partie de l'arme devant.
	for chemin in chemins:
		var c := Sprite2D.new()
		c.texture = load(chemin)
		var taille_image := 192 if c.texture.get_height() == 768 else 64   # Grandes armes : images de 192 pixels.
		c.hframes = c.texture.get_width() / taille_image
		c.vframes = max(1, c.texture.get_height() / taille_image)
		c.offset = Vector2(0, -20)                    # On remonte l'image : les pieds sont à la position du combattant.
		add_child(c)
		calques.append(c)
	var nombre: int = IMAGES_HEROS.get(corps, 6)
	images = []
	var debut := 1 if corps == "walk" else 0         # La marche commence à la colonne 1 (la 0 = debout).
	for i in nombre:
		images.append(debut + i)


# Les images d'une animation de monstre.
func _images_monstre(nom_anim: String) -> Array:
	if type == "gobelin":                            # Gobelin, tourné vers la gauche (ligne 3 de la planche ; la ligne 1 regarde à droite).
		match nom_anim:
			"attente": return [33, 33, 33, 34]
			"marche": return [34, 35, 36, 37, 38, 39]
			"attaque": return [40, 41, 42, 43, 43]
			"mort": return [44, 45, 46, 47, 48]
			"touche": return [44, 33]
		return [33]
	var resultat: Array = []                         # Loup, tourné vers la gauche (découpe en 64 × 32).
	match nom_anim:
		"attente":
			for i in 2: resultat.append(Rect2(320 + i * 64, 192, 64, 32))
		"marche":
			for i in 5: resultat.append(Rect2(320 + i * 64, 288, 64, 32))
		"attaque":
			for i in 5: resultat.append(Rect2(320 + i * 64, 352, 64, 32))
		"hurle":
			for i in 4: resultat.append(Rect2(320 + i * 64, 224, 64, 64))
		"mort":
			resultat = [Rect2(320 + 2 * 64, 192, 64, 32), Rect2(320 + 3 * 64, 192, 64, 32)]
		"touche":
			resultat = [Rect2(320 + 2 * 64, 192, 64, 32), Rect2(320, 192, 64, 32)]
		_:
			resultat = [Rect2(320, 192, 64, 32)]
	return resultat


# La hauteur du combattant à l'écran, en pixels (pour placer sa barre de vie au-dessus de sa tête).
func hauteur() -> float:
	var haut := 28.0 if type == "loup" else 50.0       # Hauteur du dessin, au-dessus des pieds.
	return haut * absf(scale.y)


# Attend la fin de l'animation en cours (sans rester bloqué si elle est déjà finie).
func attendre_fin() -> void:
	if en_boucle or termine:
		return
	await anim_finie


# Le nom des animations "marche" et "attente" selon le type de combattant.
func nom_marche() -> String:
	return "walk" if est_heros else "marche"

func nom_attente() -> String:
	return "combat" if est_heros else "attente"


# Fait clignoter le combattant d'une couleur (blanc quand il est touché, rouge quand il est blessé...).
func clignoter(couleur: Color, duree: float = 0.18) -> void:
	modulate = couleur
	create_tween().tween_property(self, "modulate", Color.WHITE, duree)


# Petit recul quand il est touché (vers la droite pour un ennemi, vers la gauche pour le héros).
func reculer(force: float = 14.0) -> void:
	var sens := -1.0 if est_heros else 1.0
	var anim_recul := create_tween()
	anim_recul.tween_property(self, "position:x", position_depart.x + sens * force, 0.06)
	anim_recul.tween_property(self, "position:x", position_depart.x, 0.2).set_trans(Tween.TRANS_BACK)


# Dessine l'ombre ovale sous ses pieds.
func _draw() -> void:
	var points := PackedVector2Array()
	var largeur := 15.0 if type != "loup" else 22.0
	for i in 24:
		var angle := TAU * i / 24.0
		points.append(Vector2(cos(angle) * largeur, sin(angle) * 4.0 + 10.0))
	draw_colored_polygon(points, Color(0, 0, 0, 0.3))
