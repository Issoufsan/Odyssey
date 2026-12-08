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
var calque_corps: Sprite2D = null        # Le calque du corps du héros (null : dessin fait d'un dossier de PNJ).
var corps_masculin := false              # Vrai si ce corps est masculin (le seul que le pack sait remplacer).
var _texture_corps: Texture2D = null     # L'image d'origine du corps, mise de côté pendant « porter ».
var colonne_affichee := 0                # L'image (colonne) affichée en ce moment.


# Change de pose : "" (normale), "porter" (bras levés) ou "pousser" (bras tendus).
func changer_pose(nouvelle: String) -> void:
	if nouvelle == pose:                                     # Déjà dans cette pose : rien à faire.
		return
	_enlever_pose()                                          # On revient d'abord à la pose normale...
	pose = nouvelle                                          # ... puis on prend la nouvelle.
	if nouvelle == "porter":
		if calque_corps and corps_masculin:                  # Corps masculin : le corps « sans bras » du pack...
			_texture_corps = calque_corps.texture
			calque_corps.texture = load(DOSSIER_POSES + "walk without arms.png")
			_ajouter_calque_pose("carry arms behind.png", true)   # ... et les bras de côté, SOUS le corps.
		_ajouter_calque_pose("carry arms above.png", false)  # Les mains levées, par-dessus tout (même la tête).
	elif nouvelle == "pousser":
		_ajouter_calque_pose("push arms.png", false)         # Les avant-bras tendus, par-dessus tout.
	_afficher(colonne_affichee)                              # Même image qu'avant, avec les nouveaux bras.


# Ajoute un calque de bras du pack (sous le corps ou par-dessus tout), aligné et recoloré comme le corps.
func _ajouter_calque_pose(fichier: String, sous_le_corps: bool) -> void:
	var calque := Sprite2D.new()                             # Un nouveau calque...
	calque.texture = load(DOSSIER_POSES + fichier)           # ... avec l'image du pack...
	calque.hframes = calque.texture.get_width() / TAILLE_IMAGE    # ... découpée d'après SA largeur (règle du projet)...
	calque.vframes = calque.texture.get_height() / TAILLE_IMAGE   # ... et sa hauteur.
	calque.offset = DECALAGE                                 # Même place que les autres calques.
	if calque_corps:                                         # Même couleur de peau que le corps (le pack a les mêmes
		calque.material = calque_corps.material              #   couleurs de base que nos corps : le shader les remplace).
	add_child(calque)
	if sous_le_corps and calque_corps:                       # Sous le corps : dessiné juste avant lui.
		move_child(calque, calque_corps.get_index())
		calques.insert(calques.find(calque_corps), calque)
	else:                                                    # Par-dessus tout : à la fin.
		calques.append(calque)
	calques_pose.append(calque)                              # (pour l'enlever plus tard)


# Enlève les bras de la pose et rend au corps son image d'origine.
func _enlever_pose() -> void:
	for calque in calques_pose:                              # Chaque calque de bras...
		calques.erase(calque)                                # ... quitte la liste...
		calque.queue_free()                                  # ... et disparaît.
	calques_pose.clear()
	if _texture_corps and calque_corps:                      # Le corps retrouve son image (avec ses bras).
		calque_corps.texture = _texture_corps
	_texture_corps = null
	pose = ""


# Après un changement de dessin (tous les calques refaits) : on oublie la pose et l'ancien corps.
func _oublier_pose() -> void:
	calques_pose.clear()                                     # (ces calques viennent d'être enlevés avec les autres)
	calque_corps = null
	corps_masculin = false
	_texture_corps = null
	pose = ""
