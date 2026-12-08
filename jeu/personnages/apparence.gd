# apparence.gd : le dessin d'un personnage LPC, fait de calques superposés
# (corps, tête, cheveux, vêtements, armes...), et son animation.
# Le même script sert au héros et à tous les PNJ : seul le dossier de calques change.

class_name Apparence  # Utilisable partout sous le nom "Apparence".
extends Node2D        # Un élément placé dans le monde 2D.

const TAILLE_IMAGE := 64          # Chaque image d'une planche LPC fait 64 x 64 pixels.
const IMAGES_MARCHE := 8          # La marche utilise les images 1 à 8 (l'image 0 = debout).
# ATTENTION : toutes les planches n'ont pas la même largeur (13 images pour le héros, 9 pour les PNJ).
# On compte donc les colonnes de CHAQUE image (largeur ÷ 64). L'ancienne version supposait 13 partout :
# les PNJ étaient découpés de travers (moitié de corps, personnage qui disparaît) = les « images coupées ».
const DECALAGE := Vector2(0, -16) # On remonte le dessin (64 px de haut) pour que les pieds soient en bas de la case.

# Dans les planches LPC : ligne 0 = dos (haut), 1 = gauche, 2 = face (bas), 3 = droite.
const LIGNE_SELON_DIRECTION := {
	Vector2i.UP: 0,
	Vector2i.LEFT: 1,
	Vector2i.DOWN: 2,
	Vector2i.RIGHT: 3,
}

var calques: Array[Sprite2D] = []  # Les images superposées (une par calque).
var ligne := 2                     # La ligne affichée (2 = de face, au départ).
var en_marche := false             # Vrai pendant que le personnage marche.
var temps := 0.0                   # Compteur qui fait avancer les images de marche.
var images_par_seconde := 15.0     # Vitesse des jambes (réglée par le personnage selon sa vitesse).


# Charge les calques d'une animation (ex : "walk") depuis le dossier d'un personnage.
# Les fichiers sont empilés dans l'ordre de leur nom (010 corps, 020 pantalon, 100 cheveux...).
func charger(dossier_personnage: String, animation := "walk") -> void:
	for calque in calques:                                   # On enlève les anciens calques.
		calque.queue_free()
	calques.clear()
	_oublier_pose()                                          # (Les calques de pose partent avec les autres.)
	var dossier := dossier_personnage + "/" + animation      # Ex : ".../hero1/standard/walk".
	var fichiers := Array(ResourceLoader.list_directory(dossier)).filter(func(f): return f.ends_with(".png"))
	fichiers.sort()                                          # L'ordre du nom = l'ordre d'empilement.
	var ombres := fichiers.filter(func(f): return "shadow" in f)        # L'ombre doit être tout en dessous...
	var autres := fichiers.filter(func(f): return not "shadow" in f)
	for fichier in ombres + autres:                          # ... puis tous les autres calques.
		var calque := Sprite2D.new()
		calque.texture = load(dossier + "/" + fichier)       # L'image du calque.
		calque.hframes = calque.texture.get_width() / TAILLE_IMAGE    # Nombre de colonnes de CETTE planche...
		calque.vframes = calque.texture.get_height() / TAILLE_IMAGE   # ... et de lignes.
		calque.offset = DECALAGE
		if "body" in fichier and not "shadow" in fichier:    # Le calque du corps (pour retirer ses bras quand il porte).
			calque_corps = calque                            # Mémorise le calque du corps.
			corps_masculin = not ("female" in dossier_personnage)   # Masculin par défaut sauf dossier féminin.
		add_child(calque)
		calques.append(calque)
	look = null                                              # (Ce dessin ne vient pas du créateur.)
	_afficher(0)                                             # Debout.


# Charge le look choisi dans le CRÉATEUR DE PERSONNAGE (une ApparenceHeros) : une image par calque,
# chacune recolorée par le shader de palette (peau, cheveux, habits...).
const SHADER_PALETTE := preload("res://jeu/personnages/palette.gdshader")   # Le shader qui remplace les couleurs.

var look: ApparenceHeros = null    # Le look du créateur affiché (null = dessin fait d'un dossier de calques).


func charger_heros(nouveau_look: ApparenceHeros, animation := "walk") -> void:
	for calque in calques:                                   # On enlève les anciens calques.
		calque.queue_free()
	calques.clear()
	_oublier_pose()                                          # (Les calques de pose partent avec les autres.)
	look = nouveau_look
	for infos in nouveau_look.calques:                       # Du dessous (ombre) au dessus (chapeau).
		var fichier: String = infos["dossier"] + "/" + animation + ".png"   # Ex : ".../hair/afro/adult/walk.png".
		if not ResourceLoader.exists(fichier):
			continue                                         # (Le visage n'existe pas dans « hurt » : on s'en passe.)
		var calque := Sprite2D.new()
		calque.texture = load(fichier)
		calque.hframes = calque.texture.get_width() / TAILLE_IMAGE    # Colonnes de CETTE planche (9 ici)...
		calque.vframes = calque.texture.get_height() / TAILLE_IMAGE   # ... et lignes (4 directions).
		calque.offset = DECALAGE
		if "/body/bodies/" in infos["dossier"]:              # Le calque du CORPS (il change pour porter : voir changer_pose).
			calque_corps = calque
			corps_masculin = String(infos["dossier"]).ends_with("/male")   # (le pack pousser/porter n'a qu'un corps masculin)
		var sources: PackedColorArray = infos["sources"]
		if not sources.is_empty():                           # Des couleurs à remplacer : on pose le shader.
			var matiere := ShaderMaterial.new()
			matiere.shader = SHADER_PALETTE
			matiere.set_shader_parameter("nombre", sources.size())
			matiere.set_shader_parameter("sources", _en_vecteurs(sources))
			matiere.set_shader_parameter("cibles", _en_vecteurs(infos["cibles"]))
			calque.material = matiere
		add_child(calque)
		calques.append(calque)
	_afficher(0)                                             # Debout.


# Des couleurs → des vecteurs (rouge, vert, bleu), le format attendu par le shader.
static func _en_vecteurs(couleurs: PackedColorArray) -> PackedVector3Array:
	var vecteurs := PackedVector3Array()
	for c in couleurs:
		vecteurs.append(Vector3(c.r, c.g, c.b))
	return vecteurs


# Fait marcher le personnage dans une direction.
func marcher(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]
	en_marche = true


# Arrête le personnage, debout, tourné dans une direction.
func arreter(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]
	en_marche = false
	temps = 0.0                    # Le prochain départ recommence au début du cycle.
	_afficher(0)


# Appelée à chaque image affichée : fait défiler les images de marche.
func _process(delta: float) -> void:
	if en_marche:
		temps += delta * images_par_seconde
		_afficher(1 + int(temps) % IMAGES_MARCHE)    # Une image entre 1 et 8.


# Affiche la même image sur tous les calques (ils restent parfaitement alignés).
func _afficher(colonne: int) -> void:
	colonne_affichee = colonne                           # (retenue : une pose qui change garde la même image)
	for calque in calques:
		calque.frame_coords = Vector2i(colonne, ligne)   # (colonne, ligne) : marche quelle que soit la largeur.


# ------------------------------------------------------------------ POSES : POUSSER et PORTER (2026-12-08)
# Le pack LPC « pousser_porter » n'a qu'un corps masculin et 6 vêtements ; NOS calques (créateur de personnage :
# corps, tête, visage, cheveux, barbe, hauts, capes, chapeaux...) n'existent PAS en « push » ni en « carry ».
# Solution retenue (la plus propre, vérifiée sur captures) : chaque calque du héros GARDE SON IMAGE DE MARCHE
# (dans ces animations LPC, les jambes, la tête et les habits bougent comme pour marcher ; seuls les BRAS changent),
# et on AJOUTE seulement les bras du pack, recolorés avec la peau du héros (même shader de palette que son corps) :
#   - « porter »  : les mains levées par-dessus tout ; pour un corps masculin, le corps est remplacé par le corps
#                   « sans bras » du pack et les bras « derrière » passent sous lui (pas de bras qui pendent en double) ;
#   - « pousser » : les avant-bras tendus vers l'avant, par-dessus le reste.
const DOSSIER_POSES := "res://assets/graphismes/lpc/packs_personnages/pousser_porter/body/male/"   # Les bras du pack.

var pose := ""                           # La pose actuelle : "" (normale), "porter" ou "pousser".
var calques_pose: Array[Sprite2D] = []   # Les calques ajoutés pour la pose (les bras).
var calque_corps: Sprite2D = null        # Le calque du corps du héros (trouvé au chargement du corps).
var corps_masculin := false              # Vrai si ce corps est masculin (le seul que le pack sait remplacer).
var _texture_corps: Texture2D = null     # L'image d'origine du corps, mise de côté pendant « porter ».
var _hframes_corps := 0                  # Le nombre de colonnes d'origine du corps, remis après « porter ».
var _materiau_corps_origine: Material = null   # Le matériau d'origine du corps, remis après « porter ».
var _textures_caches: Array = []         # Calques à manches longues cachés pendant « porter » : [[calque, texture], ...].
var colonne_affichee := 0                # L'image (colonne) affichée en ce moment.
static var _masques_sans_bras := {}      # Mémoire : Texture2D d'origine → planche sans les bras pendants.
static var _materiaux_peau := {}         # Mémoire : chemin du corps sans shader → ShaderMaterial de sa peau.


# Change de pose : "" (normale), "porter" (bras levés) ou "pousser" (bras tendus).
func changer_pose(nouvelle: String) -> void:
	if nouvelle == pose:                                     # Déjà dans cette pose : rien à faire.
		return
	_enlever_pose()                                          # On revient d'abord à la pose normale...
	pose = nouvelle                                          # ... puis on prend la nouvelle.
	if nouvelle == "porter":
		if calque_corps:                                     # Remplace ou masque les bras normaux du corps (tous corps).
			_texture_corps = calque_corps.texture            # Garde l'image d'origine du corps...
			_hframes_corps = calque_corps.hframes            # ... son découpage en colonnes...
			_materiau_corps_origine = calque_corps.material  # ... et son matériau d'origine.
			var mat_peau := _materiau_peau(calque_corps, _texture_corps)   # Même couleur de peau pour le corps et les bras.
			if corps_masculin:                               # Corps masculin : le corps « sans bras » du pack...
				calque_corps.texture = load(DOSSIER_POSES + "walk without arms.png")
				calque_corps.hframes = calque_corps.texture.get_width() / TAILLE_IMAGE   # Adapte les colonnes (9 ici).
				calque_corps.material = mat_peau             # Applique la peau d'origine (ex : olive pour hero1).
			else:                                            # Corps féminin : efface les bras pendants de l'image.
				calque_corps.texture = _texture_sans_bras(_texture_corps)
			_ajouter_calque_pose("carry arms behind.png", true, mat_peau)    # Les bras de côté, SOUS le corps.
		for calque in calques:                               # Cache aussi les manches longues qui feraient double bras.
			if calque != calque_corps and calque.texture and _a_des_manches_longues(calque.texture.resource_path):
				_textures_caches.append([calque, calque.texture])   # Retient le calque et son image...
				calque.texture = _texture_sans_bras(calque.texture) # ... et retire les manches pendantes.
		var mat_dessus := _materiau_peau(calque_corps, _texture_corps if _texture_corps else (calque_corps.texture if calque_corps else null))
		_ajouter_calque_pose("carry arms above.png", false, mat_dessus)       # Les mains levées, par-dessus tout.
	elif nouvelle == "pousser":
		var mat_pousser := _materiau_peau(calque_corps, calque_corps.texture if calque_corps else null)
		_ajouter_calque_pose("push arms.png", false, mat_pousser)             # Les avant-bras tendus, par-dessus tout.
	_afficher(colonne_affichee)                              # Même image qu'avant, avec les nouveaux bras.


# Ajoute un calque de bras du pack (sous le corps ou par-dessus tout), aligné et recoloré comme le corps.
func _ajouter_calque_pose(fichier: String, sous_le_corps: bool, matiere: Material = null) -> void:
	var calque := Sprite2D.new()                             # Un nouveau calque...
	calque.texture = load(DOSSIER_POSES + fichier)           # ... avec l'image du pack...
	calque.hframes = calque.texture.get_width() / TAILLE_IMAGE    # ... découpée d'après SA largeur (règle du projet)...
	calque.vframes = calque.texture.get_height() / TAILLE_IMAGE   # ... et sa hauteur.
	calque.offset = DECALAGE                                 # Même place que les autres calques.
	if matiere != null:                                      # Même couleur de peau que le corps (shader existant ou calculé).
		calque.material = matiere
	elif calque_corps:                                       # Repli : reprend le matériau du corps s'il existe.
		calque.material = calque_corps.material
	add_child(calque)
	if sous_le_corps and calque_corps:                       # Sous le corps : dessiné juste avant lui.
		move_child(calque, calque_corps.get_index())
		calques.insert(calques.find(calque_corps), calque)
	else:                                                    # Par-dessus tout : à la fin.
		calques.append(calque)
	calques_pose.append(calque)                              # (pour l'enlever plus tard)


# Vrai si ce calque de vêtement dessine des manches longues pendantes le long des bras.
static func _a_des_manches_longues(chemin: String) -> bool:
	return "longsleeve" in chemin or "chainmail" in chemin


# Renvoie une copie de la texture dont les bras pendants ont été effacés (pour le corps féminin et les manches longues).
static func _texture_sans_bras(tex_orig: Texture2D) -> Texture2D:
	if _masques_sans_bras.has(tex_orig):                     # Déjà calculée : on la réutilise tout de suite.
		return _masques_sans_bras[tex_orig]
	var avec := (load("res://assets/graphismes/lpc/personnages/createur/body/bodies/male/walk.png") as Texture2D).get_image()
	var sans := (load(DOSSIER_POSES + "walk without arms.png") as Texture2D).get_image()
	var img := tex_orig.get_image().duplicate() as Image     # Copie modifiable de l'image d'origine.
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)                      # Format RGBA pour pouvoir effacer au pixel près.
	var largeur := mini(img.get_width(), sans.get_width())   # Zone couverte par la planche de marche (9 colonnes).
	var hauteur := mini(img.get_height(), sans.get_height())
	for y in hauteur:
		var local_y := y % TAILLE_IMAGE                      # Position verticale dans une vignette de 64 × 64.
		if local_y < 20 or local_y > 50:                     # Hors de la hauteur des bras (tête / pieds) : on garde tel quel.
			continue
		var ligne_feuille := int(y / TAILLE_IMAGE)         # Ligne 0/2 = dos/face, ligne 1/3 = profils.
		for x in largeur:
			if sans.get_pixel(x, y).a >= 0.1:                # Pixel qui appartient au torse sans bras : on le garde.
				continue
			var bras := ligne_feuille % 2 == 0               # Dos/face : tout ce qui dépasse du torse sans bras est un bras.
			if not bras:                                     # Profils : efface les bras (sans toucher au buste féminin devant).
				for dy in range(-1, 2):
					var ny := y + dy
					if ny < 0 or ny >= hauteur:
						continue
					for dx in range(-2, 3):
						var nx := x + dx
						if nx >= 0 and nx < largeur and avec.get_pixel(nx, ny).a > 0.1 and sans.get_pixel(nx, ny).a < 0.1:
							bras = true
							break
					if bras:
						break
			if bras:                                         # Efface ce pixel de bras pendant.
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	var resultat := ImageTexture.create_from_image(img)      # Nouvelle texture prête pour le Sprite2D.
	_masques_sans_bras[tex_orig] = resultat                  # Mise en cache pour la prochaine fois.
	return resultat


# Renvoie le matériau de recoloration de peau du corps (celui du créateur, ou calculé pour un dossier fixe comme hero1).
static func _materiau_peau(calque: Sprite2D, tex_origine: Texture2D) -> Material:
	if calque == null:                                       # Pas de corps connu : aucun shader.
		return null
	if calque.material != null:                              # Look du créateur : garde son propre shader.
		return calque.material
	if tex_origine == null:                                  # Sécurité si aucune texture d'origine.
		return null
	var cle := tex_origine.resource_path                     # Clé unique pour ne calculer qu'une seule fois.
	if _materiaux_peau.has(cle):
		return _materiaux_peau[cle]
	var img_base := (load("res://assets/graphismes/lpc/personnages/createur/body/bodies/male/walk.png") as Texture2D).get_image()
	var img_corps := tex_origine.get_image()
	var sources := PackedColorArray()                        # Les couleurs de peau de base (celles du pack)...
	var cibles := PackedColorArray()                         # ... et les couleurs correspondantes sur ce corps.
	var largeur := mini(img_base.get_width(), img_corps.get_width())
	var hauteur := mini(img_base.get_height(), img_corps.get_height())
	for c_base: Color in CatalogueApparence.BASE_PEAU:       # Cherche chaque ton de peau de base sur la planche.
		var trouve := false
		for y in hauteur:
			for x in largeur:
				var pb := img_base.get_pixel(x, y)
				if pb.a > 0.5 and pb.is_equal_approx(c_base):
					var pc := img_corps.get_pixel(x, y)
					if pc.a > 0.5:
						sources.append(c_base)
						cibles.append(pc)
						trouve = true
						break
			if trouve:
				break
	if sources.is_empty():                                   # Aucune couleur trouvée : pas de shader.
		_materiaux_peau[cle] = null
		return null
	var mat := ShaderMaterial.new()                          # Fabrique le shader de remplacement de peau.
	mat.shader = SHADER_PALETTE
	mat.set_shader_parameter("nombre", sources.size())
	mat.set_shader_parameter("sources", _en_vecteurs(sources))
	mat.set_shader_parameter("cibles", _en_vecteurs(cibles))
	_materiaux_peau[cle] = mat                               # Mise en cache pour les poses suivantes.
	return mat


# Enlève les bras de la pose et rend au corps son image d'origine.
func _enlever_pose() -> void:
	for calque in calques_pose:                              # Chaque calque de bras...
		calques.erase(calque)                                # ... quitte la liste...
		calque.queue_free()                                  # ... et disparaît.
	calques_pose.clear()
	if _texture_corps and calque_corps:                      # Le corps retrouve son image (avec ses bras).
		calque_corps.texture = _texture_corps
		calque_corps.hframes = _hframes_corps                # Retrouve le découpage en colonnes d'origine.
		calque_corps.material = _materiau_corps_origine      # Retrouve le matériau d'origine.
	for entree in _textures_caches:                          # Chaque vêtement à manches retrouve son image d'origine.
		if is_instance_valid(entree[0]):
			entree[0].texture = entree[1]
	_textures_caches.clear()
	_texture_corps = null
	_hframes_corps = 0
	_materiau_corps_origine = null
	pose = ""


# Après un changement de dessin (tous les calques refaits) : on oublie la pose et l'ancien corps.
func _oublier_pose() -> void:
	calques_pose.clear()                                     # (ces calques viennent d'être enlevés avec les autres)
	_textures_caches.clear()                                 # (les anciens calques de manches viennent d'être détruits)
	calque_corps = null
	corps_masculin = false
	_texture_corps = null
	_hframes_corps = 0
	_materiau_corps_origine = null
	pose = ""
