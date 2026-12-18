# apparence.gd : le dessin d'un personnage LPC, fait de calques superposés
# (corps, tête, cheveux, vêtements, armes...), et son animation.
# Le même script sert au héros et à tous les PNJ : seul le dossier de calques change.

class_name Apparence  # Utilisable partout sous le nom "Apparence".
extends Node2D        # Un élément placé dans le monde 2D.

const TAILLE_IMAGE := 64          # Chaque image d'une planche LPC fait 64 x 64 pixels.
const TAILLE_GRANDE := 192        # Les attaques d'armes (grand_slash) font 192 x 192 pixels.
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
var calques_equipement: Array[Sprite2D] = []   # Les calques ajoutés par l'équipement porté.
var avec_equipement := false       # Vrai pour afficher l'équipement du héros (aperçu, tests...).
var ligne := 2                     # La ligne affichée (2 = de face, au départ).
var en_marche := false             # Vrai pendant que le personnage marche.
var temps := 0.0                   # Compteur qui fait avancer les images de marche.
var images_par_seconde := 15.0     # Vitesse des jambes (réglée par le personnage selon sa vitesse).
var _animation := "walk"           # L'animation chargée ("walk", "slash", "hurt"...).


func _ready() -> void:
	_suivre_equipement()                                     # Suit les changements d'équipement si c'est le héros.


func _exit_tree() -> void:
	if Equipement.cases.change.is_connected(mettre_a_jour_equipement):
		Equipement.cases.change.disconnect(mettre_a_jour_equipement)   # Libère la connexion à la destruction.
		Reglages.affichage_change.disconnect(mettre_a_jour_equipement)
		Reglages.montrer_casque_change.disconnect(mettre_a_jour_equipement)


# Charge les calques d'une animation (ex : "walk") depuis le dossier d'un personnage.
# Les fichiers sont empilés dans l'ordre de leur nom (010 corps, 020 pantalon, 100 cheveux...).
func charger(dossier_personnage: String, animation := "walk") -> void:
	for calque in calques:                                   # On enlève les anciens calques.
		calque.queue_free()
	calques.clear()
	_oublier_pose()                                          # (Les calques de pose et d'équipement partent avec les autres.)
	_animation = animation                                   # Retient l'animation en cours pour l'équipement.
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
		var prof := 0 if "shadow" in fichier else (int(fichier.left(3)) if fichier.left(3).is_valid_int() else 50)
		calque.set_meta("profondeur", prof)                  # Profondeur d'empilement (010, 035, 100...).
		if "body" in fichier and not "shadow" in fichier:    # Le calque du corps (pour retirer ses bras quand il porte).
			calque_corps = calque                            # Mémorise le calque du corps.
			corps_masculin = not ("female" in dossier_personnage)   # Masculin par défaut sauf dossier féminin.
		add_child(calque)
		calques.append(calque)
	look = null                                              # (Ce dessin ne vient pas du créateur.)
	colonne_affichee = 0                                     # Debout.
	mettre_a_jour_equipement()                               # Pose l'équipement porté (si héros) et affiche l'image.


# Charge le look choisi dans le CRÉATEUR DE PERSONNAGE (une ApparenceHeros) : une image par calque,
# chacune recolorée par le shader de palette (peau, cheveux, habits...).
const SHADER_PALETTE := preload("res://jeu/personnages/palette.gdshader")   # Le shader qui remplace les couleurs.

var look: ApparenceHeros = null    # Le look du créateur affiché (null = dessin fait d'un dossier de calques).


func charger_heros(nouveau_look: ApparenceHeros, animation := "walk") -> void:
	for calque in calques:                                   # On enlève les anciens calques.
		calque.queue_free()
	calques.clear()
	_oublier_pose()                                          # (Les calques de pose et d'équipement partent avec les autres.)
	_animation = animation                                   # Retient l'animation en cours pour l'équipement.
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
		calque.set_meta("profondeur", int(infos["profondeur"]))   # Profondeur d'empilement.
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
	colonne_affichee = 0                                     # Debout.
	mettre_a_jour_equipement()                               # Pose l'équipement porté (si héros) et affiche l'image.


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
		calque.frame_coords = Vector2i(mini(colonne, calque.hframes - 1), mini(ligne, calque.vframes - 1))   # (colonne, ligne) : marche quelle que soit la largeur.


# ------------------------------------------------------------------ ÉQUIPEMENT PORTÉ (2026-12-08)

# Planches LPC des pièces d'équipement visibles autres que l'arme (casque au-dessus des cheveux, armure au-dessus des habits).
const PLANCHES_EQUIPEMENT := {
	"casque_cuir": {
		"lpc": "res://assets/graphismes/lpc/personnages/createur/hat/cloth/leather_cap/adult/white",
		"profondeur": 130,                                   # Au-dessus des cheveux (120).
		"couleur": "Cuir",                                   # La planche d'origine est blanche : on la teinte en cuir.
	},
	"armure_cuir": {
		"lpc": "res://assets/graphismes/lpc/personnages/createur/torso/armour/leather/<c>",
		"profondeur": 60,                                    # Au-dessus des chemises (35) et gilets (45).
		"couleur": "",                                       # Déjà dessinée couleur cuir.
	},
}

static var _materiaux_tissu := {}                        # Mémoire : nom de couleur de tissu → ShaderMaterial.


# Vrai si cette apparence représente le héros (sur la carte, dans l'aperçu du sac, ou en combat).
func _est_heros() -> bool:
	if avec_equipement:                                      # Demandé explicitement (aperçu du grand menu, tests).
		return true
	var parent := get_parent()
	if parent == null:
		return false
	if parent is Heros or parent.is_in_group("heros"):       # Le héros sur la carte.
		return true
	return parent is CombattantVisuel and (parent as CombattantVisuel).donnees != null and (parent as CombattantVisuel).donnees.dessin == "heros" and (parent as CombattantVisuel).donnees.dossier == ""   # (Un compagnon a son propre dossier : il ne porte pas l'équipement du héros.)


# Connecte l'apparence au signal de changement d'équipement (une seule fois, seulement pour le héros).
func _suivre_equipement() -> void:
	if _est_heros() and not Equipement.cases.change.is_connected(mettre_a_jour_equipement):
		Equipement.cases.change.connect(mettre_a_jour_equipement)
		Reglages.affichage_change.connect(mettre_a_jour_equipement)   # (le réglage « Arme en marchant »)
		Reglages.montrer_casque_change.connect(mettre_a_jour_equipement)   # (le réglage « Montrer le casque »)


# Vrai si l'arme portée doit se voir ici : toujours dans les menus et en combat ; sur la carte, selon le réglage (16/12).
func _arme_visible() -> bool:
	return _est_heros() and (avec_equipement or get_parent() is CombattantVisuel or Reglages.affichage["arme"] == "toujours")


# Vrai si ce calque du créateur est un dessus (gilet, armure, cotte) à cacher sous une armure équipée (la chemise reste).
static func _est_dessus_du_look(chemin: String) -> bool:
	return "/torso/" in chemin and not "sleeve/" in chemin and not "/waist/" in chemin


# Met à jour les calques LPC de l'équipement porté sur le héros (arme, casque, armure) et garde la pose alignée.
func mettre_a_jour_equipement() -> void:
	_suivre_equipement()                                     # S'assure que les prochains Equipement.equiper/retirer préviendront ce nœud.
	var pose_avant := pose                                   # Retient la pose (porter / pousser) pour la réappliquer proprement.
	if pose_avant != "":
		_enlever_pose()
	for calque in calques_equipement:                        # Enlève les anciens calques d'équipement tout de suite.
		calques.erase(calque)
		if calque.get_parent() == self:
			remove_child(calque)
		calque.queue_free()
	calques_equipement.clear()
	var casque_visible := _est_heros() and Reglages.montrer_casque and PLANCHES_EQUIPEMENT.has(Equipement.porte("tete"))
	var armure_visible := _est_heros() and PLANCHES_EQUIPEMENT.has(Equipement.porte("corps"))
	if _arme_visible():                                      # L'arme portée (si visible ici).
		_ajouter_calques_arme(Equipement.dossier_arme())
	if casque_visible:                                       # Le casque porté (sauf si caché par le réglage).
		_ajouter_calque_piece(Equipement.porte("tete"))
	if armure_visible:                                       # L'armure portée (au-dessus des habits).
		_ajouter_calque_piece(Equipement.porte("corps"))
	if look != null:                                         # Pour un look du créateur : cache chapeau sous casque, dessus sous armure.
		for calque in calques:
			if calque in calques_equipement or not calque.texture:
				continue
			var chemin := calque.texture.resource_path
			if "/hat/" in chemin:                            # Un casque visible remplace le chapeau du look.
				calque.visible = not casque_visible
			elif _est_dessus_du_look(chemin):                # Une armure remplace le gilet/dessus du look (la chemise reste).
				calque.visible = not armure_visible
	if pose_avant != "":                                     # Réapplique la pose (ex : masque les manches longues en portant).
		changer_pose(pose_avant)
	else:
		_afficher(colonne_affichee)                          # Réaligne tous les calques sur l'image actuelle.


# Ajoute le Sprite2D LPC d'une pièce d'équipement (casque ou armure) pour l'animation en cours.
func _ajouter_calque_piece(id: String) -> void:
	if not PLANCHES_EQUIPEMENT.has(id):
		return
	var infos: Dictionary = PLANCHES_EQUIPEMENT[id]
	var haut := "male" if corps_masculin else "female"       # Forme du haut du corps.
	var dossier := str(infos["lpc"]).replace("<c>", haut)    # Chemin adapté au corps du héros.
	var fichier := dossier + "/" + _animation + ".png"       # Une planche par animation (walk, slash, hurt...).
	if ResourceLoader.exists(fichier):
		_creer_calque_equipement(fichier, int(infos["profondeur"]), str(infos.get("couleur", "")))


# Ajoute les 2 calques LPC de l'arme pour l'animation en cours : un derrière le corps (bg), un devant (fg).
func _ajouter_calques_arme(dossier: String) -> void:
	if dossier == "" or (_animation == "slash" and get_parent() is CombattantVisuel):
		return                                               # Rien de porté ; ou en combat : CombattantVisuel dessine déjà l'arme en 192x192.
	var sous := "grand_slash" if _animation == "slash" and ResourceLoader.exists(dossier + "/grand_slash/fg.png") else _animation
	for paire in [["bg.png", Equipement.PROFONDEUR_ARME_DERRIERE], ["fg.png", Equipement.PROFONDEUR_ARME]]:
		var chemin := dossier + "/" + sous + "/" + str(paire[0])
		if ResourceLoader.exists(chemin):
			_creer_calque_equipement(chemin, int(paire[1])).set_meta("arme", true)   # (caché pendant « porter » ou « pousser »)


# Crée un Sprite2D d'équipement, le découpe d'après sa taille et l'insère à sa profondeur.
func _creer_calque_equipement(chemin: String, prof: int, couleur := "") -> Sprite2D:
	var calque := Sprite2D.new()
	var tex := load(chemin) as Texture2D                     # La planche LPC de l'équipement.
	var taille_vignette := TAILLE_GRANDE if tex.get_height() >= TAILLE_GRANDE * 4 else TAILLE_IMAGE
	calque.texture = tex
	calque.hframes = tex.get_width() / taille_vignette       # Colonnes d'après sa largeur...
	calque.vframes = tex.get_height() / taille_vignette      # ... et lignes.
	calque.offset = DECALAGE                                 # Aligné sur les pieds.
	calque.material = _materiau_tissu(couleur)               # Teinte du tissu si demandée (ex : casque en cuir).
	_inserer_calque(calque, prof)                            # Placé dans l'ordre d'empilement.
	calques_equipement.append(calque)
	return calque


# Renvoie le matériau de recoloration d'une couleur de tissu de CatalogueApparence.TISSUS (ou null).
static func _materiau_tissu(nom_couleur: String) -> Material:
	if nom_couleur == "":
		return null
	if _materiaux_tissu.has(nom_couleur):                    # Déjà créé : on réutilise.
		return _materiaux_tissu[nom_couleur]
	for option: Dictionary in CatalogueApparence.TISSUS:     # Cherche la palette par son nom.
		if str(option["nom"]) == nom_couleur:
			var mat := ShaderMaterial.new()
			mat.shader = SHADER_PALETTE
			mat.set_shader_parameter("nombre", CatalogueApparence.BASE_TISSU.size())
			mat.set_shader_parameter("sources", _en_vecteurs(CatalogueApparence.BASE_TISSU))
			mat.set_shader_parameter("cibles", _en_vecteurs(option["couleurs"]))
			_materiaux_tissu[nom_couleur] = mat
			return mat
	return null


# Insère un calque dans la liste et dans l'arbre selon sa profondeur (petite = dessous).
func _inserer_calque(calque: Sprite2D, prof: int) -> void:
	calque.set_meta("profondeur", prof)
	var index := calques.size()
	for i in calques.size():
		if int(calques[i].get_meta("profondeur", 50)) > prof:
			index = i
			break
	add_child(calque)
	if index < calques.size():
		move_child(calque, calques[index].get_index())
	calques.insert(index, calque)


# ------------------------------------------------------------------ POSES : POUSSER et PORTER (2026-12-08)
# Le pack LPC « pousser_porter » n'a qu'un corps masculin et 6 vêtements ; NOS calques (créateur de personnage :
# corps, tête, visage, cheveux, barbe, hauts, capes, chapeaux...) n'existent PAS en « push » ni en « carry ».
# Solution retenue (la plus propre, vérifiée sur captures) : chaque calque du héros GARDE SON IMAGE DE MARCHE
# (dans ces animations LPC, les jambes, la tête et les habits bougent comme pour marcher ; seuls les BRAS changent),
# et on AJOUTE seulement les bras du pack, recolorés avec la peau du héros (même shader de palette que son corps) :
#   - pour les deux poses, les bras pendants d'origine (corps masculin/féminin et manches longues) sont retirés ;
#   - les habits ont un trou à la place du bras qui balance : il est rebouché (sinon on voit la peau, #39) ;
#   - « porter »  : ajoute les bras de côté sous le corps et les mains levées par-dessus tout ;
#   - « pousser » : ajoute les avant-bras tendus vers l'avant, par-dessus tout.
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
const COLONNE_BRAS_ECARTE := 5           # De profil, l'image de marche où le bras est le plus loin du corps (l'habit y est entier).
static var _bras_devant: Array[Vector2i] = []   # Mémoire : les pixels du bras devant le corps (de profil).
static var _habits_rebouches := {}       # Mémoire : habit d'origine → habit sans le trou du bras.
static var _materiaux_peau := {}         # Mémoire : chemin du corps sans shader → ShaderMaterial de sa peau.


# Change de pose : "" (normale), "porter" (bras levés) ou "pousser" (bras tendus).
func changer_pose(nouvelle: String) -> void:
	if nouvelle == pose:                                     # Déjà dans cette pose : rien à faire.
		return
	_enlever_pose()                                          # On revient d'abord à la pose normale...
	pose = nouvelle                                          # ... puis on prend la nouvelle.
	if nouvelle == "porter" or nouvelle == "pousser":        # Les deux poses remplacent les bras normaux par ceux du pack.
		var mat_peau: Material = null                        # Matériau de peau d'origine (avant remplacement du corps).
		if calque_corps:                                     # Remplace ou masque les bras normaux du corps (tous corps).
			_texture_corps = calque_corps.texture            # Garde l'image d'origine du corps...
			_hframes_corps = calque_corps.hframes            # ... son découpage en colonnes...
			_materiau_corps_origine = calque_corps.material  # ... et son matériau d'origine.
			mat_peau = _materiau_peau(calque_corps, _texture_corps)   # Même couleur de peau pour le corps et les bras.
			if corps_masculin:                               # Corps masculin : le corps « sans bras » du pack...
				calque_corps.texture = load(DOSSIER_POSES + "walk without arms.png")
				calque_corps.hframes = calque_corps.texture.get_width() / TAILLE_IMAGE   # Adapte les colonnes (9 ici).
				calque_corps.material = mat_peau             # Applique la peau d'origine (ex : olive pour hero1).
			else:                                            # Corps féminin : efface les bras pendants de l'image.
				calque_corps.texture = _texture_sans_bras(_texture_corps)
		for calque in calques:                               # Cache aussi les manches qui feraient double bras.
			if calque != calque_corps and calque.texture and _a_des_manches(calque.texture.resource_path):
				_textures_caches.append([calque, calque.texture])   # Retient le calque et son image...
				calque.texture = _habit_rebouche(_texture_sans_bras(calque.texture), true)   # ... et retire les manches pendantes.
			elif calque.texture and _a_un_trou_de_bras(calque.texture):    # Les autres habits ont un trou à la place du bras :
				_textures_caches.append([calque, calque.texture])
				calque.texture = _habit_rebouche(calque.texture, false)        # ... on le rebouche, sinon la peau se voit (#39).
		if nouvelle == "porter":                             # Pose « porter » : bras de côté dessous + mains levées dessus.
			if calque_corps:                                 # Les bras de côté passent sous le corps sans bras.
				_ajouter_calque_pose("carry arms behind.png", true, mat_peau)
			_ajouter_calque_pose("carry arms above.png", false, mat_peau)   # Les mains levées, par-dessus tout.
		else:                                                # Pose « pousser » : avant-bras tendus par-dessus tout.
			_ajouter_calque_pose("push arms.png", false, mat_peau)
	if nouvelle != "":                                       # En portant / poussant, les mains sont prises : l'arme est cachée.
		for calque in calques_equipement:
			if calque.get_meta("arme", false):
				calque.visible = false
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


# Vrai si ce calque de vêtement dessine des manches (longues ou courtes) le long des bras.
static func _a_des_manches(chemin: String) -> bool:
	return "longsleeve" in chemin or "shortsleeve" in chemin or "tshirt" in chemin or "chainmail" in chemin


# Renvoie une copie de la texture dont les bras pendants ont été effacés (pour le corps féminin et les manches longues).
static func _texture_sans_bras(tex_orig: Texture2D) -> Texture2D:
	if _masques_sans_bras.has(tex_orig):                     # Déjà calculée : on la réutilise tout de suite.
		return _masques_sans_bras[tex_orig]
	var avec := (load("res://assets/graphismes/lpc/personnages/createur/body/bodies/male/walk.png") as Texture2D).get_image()
	var sans := (load(DOSSIER_POSES + "walk without arms.png") as Texture2D).get_image()
	var img := tex_orig.get_image().duplicate() as Image     # Copie modifiable de l'image d'origine.
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)                      # Format RGBA pour pouvoir effacer au pixel près.
	if "/body/bodies/" in tex_orig.resource_path:            # Un corps plus fin que le modèle : on retire d'abord ses bras (le contour est encore entier).
		_effacer_bras_fins(img, sans)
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


# Efface les bras d'un corps plus fin que le modèle masculin (corps féminin) : de chaque côté, on suit la ligne
# depuis l'extérieur (contour, peau du bras) et on s'arrête au contour sombre du buste.
static func _effacer_bras_fins(img: Image, sans: Image) -> void:
	for y in mini(img.get_height(), sans.get_height()):
		if y % TAILLE_IMAGE < 40 or y % TAILLE_IMAGE > 52:   # Seulement de l'avant-bras à la main.
			continue
		for colonne in mini(img.get_width(), sans.get_width()) / TAILLE_IMAGE:
			for sens in [1, -1]:                             # Depuis la gauche, puis depuis la droite.
				var x: int = colonne * TAILLE_IMAGE + (0 if sens == 1 else TAILLE_IMAGE - 1)
				var pas := 0
				while pas < TAILLE_IMAGE and img.get_pixel(x, y).a < 0.1:   # Avance jusqu'au premier pixel du corps.
					x += sens
					pas += 1
				if pas >= TAILLE_IMAGE or sans.get_pixel(x, y).a >= 0.1:   # Ligne vide, ou bord du buste : pas de bras ici.
					continue
				var bras: Array[int] = []                    # Les pixels du bras sur cette ligne.
				var peau := false                            # Vrai une fois le contour du bras passé.
				while pas < TAILLE_IMAGE and bras.size() <= 8:
					var c := img.get_pixel(x, y)
					var sombre := c.r + c.g + c.b < 0.8      # Un pixel de contour.
					if c.a < 0.1 or (peau and sombre):       # Le vide, ou le contour du buste : le bras est fini.
						break
					peau = peau or not sombre
					bras.append(x)
					x += sens
					pas += 1
				if bras.size() > 8:                          # Trop large : on est arrivé au buste ou à une jambe ; seul le bas de la main, dehors, s'en va.
					bras = bras.filter(func(bx: int) -> bool: return y % TAILLE_IMAGE >= 50 and sans.get_pixel(bx, y).a < 0.1)
				for bx in bras:
					img.set_pixel(bx, y, Color(0, 0, 0, 0))


# Vrai pour un habit du haut ou du bas (dessin du créateur, équipement porté, ou dossier fixe comme hero1) à la taille normale.
static func _a_un_trou_de_bras(tex: Texture2D) -> bool:
	var chemin := tex.resource_path
	if tex.get_width() < 9 * TAILLE_IMAGE or tex.get_height() != 4 * TAILLE_IMAGE:   # (Seulement une planche de marche normale.)
		return false
	for mot in ["/torso/", "/legs/", "pantaloons", "tshirt"]:          # (Les deux derniers : les fichiers de hero1.)
		if mot in chemin:
			return true
	return false


# Les pixels où le bras passe DEVANT le corps, de profil (là où les habits LPC ont un trou). Calculés une seule fois.
static func _pixels_du_bras() -> Array[Vector2i]:
	if not _bras_devant.is_empty():
		return _bras_devant
	var avec := (load("res://assets/graphismes/lpc/personnages/createur/body/bodies/male/walk.png") as Texture2D).get_image()
	var sans := (load(DOSSIER_POSES + "walk without arms.png") as Texture2D).get_image()
	var vus := {}                                            # (Un dictionnaire : pas deux fois le même pixel.)
	for ligne_planche in [1, 3]:                             # Seulement les profils (gauche, droite).
		for y in range(ligne_planche * TAILLE_IMAGE + 30, ligne_planche * TAILLE_IMAGE + 53):   # De l'épaule au haut des cuisses.
			for x in mini(avec.get_width(), sans.get_width()):
				if sans.get_pixel(x, y).a < 0.1 or avec.get_pixel(x, y).is_equal_approx(sans.get_pixel(x, y)):
					continue                                 # Hors du corps, ou pas de bras ici.
				for v: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:   # Le bras et son contour.
					var p := Vector2i(x, y) + v
					if p.x / TAILLE_IMAGE == x / TAILLE_IMAGE and sans.get_pixelv(p).a >= 0.1:
						vus[p] = true
	_bras_devant.assign(vus.keys())
	return _bras_devant


# Copie d'un habit dont le trou du bras est rebouché avec le même habit, pris sur l'image où le bras est écarté.
# « tout » : pour les manches longues, remplace aussi la manche dessinée devant le buste.
static func _habit_rebouche(tex: Texture2D, tout: bool) -> Texture2D:
	if _habits_rebouches.has(tex):                           # Déjà calculé : on le réutilise.
		return _habits_rebouches[tex]
	var origine := tex.get_image()
	if origine.is_compressed():
		origine.decompress()
	origine.convert(Image.FORMAT_RGBA8)
	var img := origine.duplicate() as Image                  # La copie à compléter.
	for p in _pixels_du_bras():
		if not tout and img.get_pixelv(p).a > 0.1:           # L'habit est déjà là : on ne touche à rien.
			continue
		var debout := Vector2i(COLONNE_BRAS_ECARTE * TAILLE_IMAGE + p.x % TAILLE_IMAGE, p.y)   # Le même endroit, bras écarté.
		var couleur := origine.get_pixelv(debout)
		if couleur.a > 0.1:
			img.set_pixelv(p, couleur)
	var complet := img.duplicate() as Image                  # (Lu pendant qu'on écrit dans l'autre.)
	for p in _pixels_du_bras():                              # Au bord de la taille, le corps n'a pas toujours la même largeur :
		if complet.get_pixelv(p).a > 0.1 or p.y % TAILLE_IMAGE < 40:
			continue
		for dx: int in [1, -1, 2, -2, 3, -3]:                # ... on prolonge l'habit avec son pixel le plus proche.
			var voisin := complet.get_pixel(clampi(p.x + dx, 0, complet.get_width() - 1), p.y)
			if voisin.a > 0.1:
				img.set_pixelv(p, voisin)
				break
	var resultat := ImageTexture.create_from_image(img)
	_habits_rebouches[tex] = resultat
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
	for calque in calques_equipement:                        # L'arme redevient visible quand la pose redevient normale.
		if is_instance_valid(calque):
			calque.visible = true
	_textures_caches.clear()
	_texture_corps = null
	_hframes_corps = 0
	_materiau_corps_origine = null
	pose = ""


# Après un changement de dessin (tous les calques refaits) : on oublie la pose et l'ancien corps.
func _oublier_pose() -> void:
	calques_pose.clear()                                     # (ces calques viennent d'être enlevés avec les autres)
	calques_equipement.clear()                               # (les anciens calques d'équipement viennent d'être enlevés aussi)
	_textures_caches.clear()                                 # (les anciens calques de manches viennent d'être détruits)
	calque_corps = null
	corps_masculin = false
	_texture_corps = null
	_hframes_corps = 0
	_materiau_corps_origine = null
	pose = ""
