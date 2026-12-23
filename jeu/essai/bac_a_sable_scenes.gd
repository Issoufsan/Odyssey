# bac_a_sable_scenes.gd : le BAC À SABLE « SCÈNES ANIMÉES » (l'éveil de Sept dans la crypte).
# Petite alcôve souterraine inspirée de bac_a_sable_interieur.gd :
#   - pierres de crypte, torches et cristaux (assets/graphismes/lpc/donjons), plantes lumineuses, particules ;
#   - Sept endormie dans son cocon de racines anciennes et de feuilles luminescentes (cocon.gd) ;
#   - gravure pixel art « VII » dans la pierre, sombre au début puis illuminée quand elle la regarde ;
#   - la scène animée (ScenesHistoire.eveil_sept) se lance à l'arrivée, puis rend la main au joueur ;
#   - un panneau [E] « Revoir la scène » permet de la rejouer, et la porte du bas ramène au village d'essai.

extends Interieur

const AIDE_ESSAI := "E sur le panneau : Revoir la scène · Porte en bas : Village d'essai"   # Aide affichée en haut à droite.
const CRISTAL_VERT := "res://assets/graphismes/lpc/donjons/cristal_tournant/crystal-qubodup-ccby3-32-green.png"   # Cristal lumineux vert.
const CRISTAL_BLEU := "res://assets/graphismes/lpc/donjons/cristal_tournant/crystal-qubodup-ccby3-32-blue.png"    # Cristal lumineux bleu.
const TORCHE_DONJON := "res://assets/graphismes/lpc/donjons/torche_animee/animated_torch_0.png"                 # Torche murale animée.
const MURS_DONJON := "res://assets/graphismes/lpc/donjons/base_assets_lpc/tiles/castlewalls.png"                # Murs de pierre du pack donjon.

const CASE_SEPT := Vector2i(6, 2)                      # Place de Sept et de son cocon dans l'alcôve.
const CASE_PAS_SEPT := Vector2i(6, 3)                  # Case du premier pas hésitant de Sept après son lever.
const CASE_APPROCHE := Vector2i(4, 2)                  # Case à gauche du cocon où s'approche le héros.
const CASE_RECUL := Vector2i(3, 2)                     # Case où le héros recule quand le cocon s'ouvre.
const CASE_COTE := Vector2i(4, 3)                      # Case à côté de Sept où le héros vient tendre la main.
const CASE_GRAVURE := Vector2i(8, -1)                  # Case du mur où le chiffre « VII » est gravé.
const CASE_PANNEAU := Vector2i(2, 6)                   # Place du panneau « Revoir la scène ».

@export var auto_lancer := true                        # Vrai : lance la scène automatiquement à l'arrivée dans le monde.

var sept: Pnj                                          # Le PNJ Sept (apparence APPARENCE_SEPT).
var cocon: Cocon                                       # Le cocon de racines et feuilles luminescentes.
var panneau_revoir: Decor                              # Le panneau [E] pour rejouer la scène.
var gravure_vii: Node2D                                # La gravure pixel art « VII » sur le mur de la crypte.
var gravure_lueur: Sprite2D                            # Lueur des runes de la gravure (sombre au début).
var gravure_lumiere: Lumiere                           # Halo dynamique sur le mur autour du « VII ».
var scene_en_cours: Cinematique = null                 # La cinématique en cours (ou null).
var _sprites_animes: Array = []                        # [[Sprite2D, images_par_sec, temps], ...] pour torches et cristaux.
var _couche_lueurs: Node2D                             # Particules lumineuses flottant sans cesse dans l'alcôve.
var _lueurs_crypte: Array = []                         # [[pos, vit, phase, couleur], ...] pour le mouvement permanent.
var _texture_visage_ouvert: Texture2D = null           # Sauvegarde du visage aux yeux ouverts de Sept.


func _init() -> void:
	nom_de_la_zone = "Crypte : l'éveil de Sept (test)" # Nom affiché à l'entrée et dans l'aide.
	exterieur = false                                  # Dedans : lumière fixe de la crypte.
	donjon = true                                      # C'est une crypte (donjon).
	lumiere_interieure = Color(0.24, 0.28, 0.42)       # Pénombre bleutée douce pour faire briller les plantes.
	largeur = 13                                       # 13 cases de large...
	profondeur = 8                                     # ... 8 cases de profondeur...
	hauteur_mur = 3                                    # ... haut mur de pierre...
	porte = 6                                          # ... porte centrée vers le village d'essai.
	zone_dehors = VillageEssai.CHEMIN                  # Sortir ramène au village d'essai...
	case_dehors = VillageEssai.RETOUR_SCENES           # ... juste devant la porte de la crypte.
	style_mur = Vector2i(32, 20)                       # Mur de pierre ancienne (arcs).
	style_bord = Vector2i(0, 17)                       # Dessus des murs en pierre claire.
	style_sol = Vector2i(12, 55)                       # Dalles de pierre grise.
	motif_sol = Vector2i(2, 2)                         # Motif répété toutes les 2 x 2 tuiles.


func _ready() -> void:
	super()                                            # Construit la pièce, meuble la crypte et pose la porte.
	if sortie:                                         # Renomme la sortie pour rester cohérent avec les bacs à sable.
		sortie.name = "VersVillageEssai"
		sortie.nom_destination = "Village d'essai"
	if auto_lancer:                                    # Si le lancement automatique est activé :
		call_deferred("_lancer_si_dans_monde")         #   attend la fin de l'installation du héros.


# Anime les cristaux, les torches et les particules flottantes de la crypte à chaque image.
func _process(delta: float) -> void:
	super(delta)                                       # Transparence et présences de Interieur.
	for anim in _sprites_animes:                       # Pour chaque sprite animé du donjon :
		var spr: Sprite2D = anim[0]
		if not is_instance_valid(spr):
			continue
		anim[2] += delta * float(anim[1])              # Avance le compteur selon sa cadence.
		spr.frame = int(anim[2]) % spr.hframes         # Passe à l'image suivante en boucle.
	_animer_lueurs_crypte(delta)                       # Maintient un mouvement doux permanent dans la salle.


# Meuble l'alcôve de la crypte : murs de pierre, piliers, torches, cocon, gravure VII, Sept et panneau.
func meubler() -> void:
	_poser_murs_pierre()                               # Remplace les planches du mur du fond par de la pierre de donjon.
	poser("pilier_lierre", 2, 2)                       # Piliers de pierre anciens encadrant l'alcôve (laissant x=3..4 libres).
	poser("pilier_brise", 9, 3)
	poser("pilier_lierre", 1, 5)                       # Autres piliers le long de la salle.
	poser("pilier_brise", 11, 5)
	_torche_murale(1, 0)                               # Torches animées de donjon sur le mur du fond...
	_torche_murale(11, 0)
	_poser_cocon()                                     # Cocon de feuilles luminescentes et de racines anciennes.
	_poser_plantes_lumineuses()                        # Touches de plantes et cristaux lumineux aux abords.
	_poser_lueurs_crypte()                             # Lueurs et petites feuilles flottant en continu dans la crypte.
	_poser_gravure_vii()                               # Le chiffre « VII » gravé dans la pierre près de Sept.
	_poser_sept()                                      # Sept avec son apparence APPARENCE_SEPT.
	_poser_panneau_revoir()                            # Le panneau [E] « Revoir la scène ».
	lumiere(6, 2, 130.0, Color(0.5, 0.95, 0.85), 0.78, false)   # Douce lueur émeraude sur le cocon.
	lumiere(6, 6, 110.0, Color(0.65, 0.78, 0.95), 0.45, false)  # Légère lumière bleutée vers l'entrée.


# Pose une torche animée de donjon contre le mur, avec une flamme douce.
func _torche_murale(x: int, y: int) -> void:
	var spr := Sprite2D.new()                          # Sprite de la torche (9 images de 32 x 64).
	spr.texture = load(TORCHE_DONJON)
	spr.hframes = spr.texture.get_width() / 32         # Calculé d'après la largeur (9 colonnes).
	spr.vframes = 1
	spr.position = Vector2(ici(x, y - 1) * 32) + Vector2(16, 12)   # Accrochée sur le bas du mur du fond.
	spr.z_index = -4
	add_child(spr)
	_sprites_animes.append([spr, 8.0, randf() * 8.0])  # Cadence 8 images/s, décalée au hasard.
	lumiere(x, y, 105.0, Color(1.0, 0.76, 0.48), 0.65, true, Vector2(0, -24))   # Halo chaud et doux.


# Pose le cocon de racines anciennes et feuilles luminescentes au centre de l'alcôve.
func _poser_cocon() -> void:
	cocon = Cocon.new()                                # Crée le cocon en pixel art (4 états d'ouverture).
	cocon.name = "CoconSept"
	cocon.position = Personnage.centre(ici(CASE_SEPT.x, CASE_SEPT.y))
	add_child(cocon)


# Pose des murs de pierre du pack donjon sur le mur du fond (à la place des planches de bois).
func _poser_murs_pierre() -> void:
	var jeu := TileSet.new()                           # Jeu de tuiles dédié pour ne pas modifier celui de Interieur.
	jeu.tile_size = Vector2i(32, 32)                   # Tuiles de 32 x 32 pixels.
	var planche := TileSetAtlasSource.new()            # Source issue de castlewalls.png.
	planche.texture = load(MURS_DONJON)                # Texture de pierre du pack donjon.
	planche.texture_region_size = Vector2i(32, 32)     # Découpe en cases de 32 px.
	jeu.add_source(planche, 0)                         # Ajoutée en source 0.
	var calque := TileMapLayer.new()                   # Nouveau calque de murs en pierre.
	calque.name = "MursPierre"                         # Nom lisible dans l'arbre.
	calque.tile_set = jeu                              # Utilise les tuiles de pierre.
	calque.z_index = -8                                # Juste au-dessus du mur d'origine (-9), sous les torches (-4).
	add_child(calque)                                  # Ajouté à la carte.
	for x in largeur:                                  # Pour chaque colonne du mur du fond :
		for r in hauteur_mur:                          #   pour chaque rangée (du haut vers le bas) :
			var ligne_tuile := 6 if r == 0 else 7      #   Rangées 6 et 7 de castlewalls.png (briques de pierre pures, sans arche).
			var tuile := Vector2i(2 + (x % 2), ligne_tuile)   #   Alterne les colonnes 2 et 3 pour varier les pierres.
			if not planche.has_tile(tuile):            #   Crée la tuile si elle n'existe pas encore.
				planche.create_tile(tuile)
			calque.set_cell(ici(x, r - hauteur_mur), 0, tuile)   # Pose la pierre sur le mur.


# Pose quelques plantes et cristaux lumineux dans les recoins de la crypte.
func _poser_plantes_lumineuses() -> void:
	for c in [Vector2i(1, 1), Vector2i(11, 1), Vector2i(2, 4), Vector2i(10, 4)]:
		var d := Decor.poser(self, "fleurs_bleues", ici(c.x, c.y), 1, true)
		if d != null and d.dessin != null:
			d.dessin.modulate = Color(0.7, 1.2, 1.15)  # Plantes bleu-vert luminescentes.
	_cristal(4, 1, CRISTAL_VERT, Color(0.45, 0.95, 0.78))
	_cristal(9, 1, CRISTAL_BLEU, Color(0.5, 0.8, 1.0))
	_cristal(0, 2, CRISTAL_BLEU, Color(0.5, 0.8, 1.0))
	_cristal(12, 2, CRISTAL_VERT, Color(0.45, 0.95, 0.78))


# Pose un petit cristal animé (assets/graphismes/lpc/donjons/cristal_tournant) avec sa lueur douce.
func _cristal(x: int, y: int, chemin: String, teinte: Color) -> void:
	var spr := Sprite2D.new()                          # Sprite du cristal (8 images de 32 x 32).
	spr.texture = load(chemin)
	spr.hframes = spr.texture.get_width() / 32         # 8 colonnes.
	spr.vframes = 1
	spr.position = Vector2(ici(x, y) * 32) + Vector2(16, 14)
	spr.z_index = -4
	add_child(spr)
	_sprites_animes.append([spr, 6.0, randf() * 8.0])  # Rotation douce.
	lumiere(x, y, 80.0, teinte, 0.55, false)           # Lueur douce assortie au cristal.


# Crée des particules lumineuses flottant doucement dans toute l'alcôve.
func _poser_lueurs_crypte() -> void:
	_couche_lueurs = Node2D.new()
	_couche_lueurs.name = "LueursCrypte"
	_couche_lueurs.z_index = 4
	_couche_lueurs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_couche_lueurs.draw.connect(_dessiner_lueurs_crypte)
	add_child(_couche_lueurs)
	var min_pos := Vector2(ici(1, 0) * 32)
	var max_pos := Vector2(ici(largeur - 2, profondeur - 1) * 32)
	for i in 22:                                       # 22 poussières lumineuses et feuilles errantes :
		_lueurs_crypte.append([
			Vector2(randf_range(min_pos.x, max_pos.x), randf_range(min_pos.y, max_pos.y)),
			Vector2(randf_range(-4.0, 4.0), randf_range(-9.0, -3.0)),
			randf() * TAU,
			Color(0.55, 0.96, 0.84) if i % 2 == 0 else Color(0.68, 0.86, 1.0),
		])


# Fait dériver les particules de la crypte à chaque image.
func _animer_lueurs_crypte(delta: float) -> void:
	if _couche_lueurs == null:
		return
	var haut := float(ici(0, -1).y * 32)
	var bas := float(ici(0, profondeur).y * 32)
	for p in _lueurs_crypte:
		p[2] += delta * 2.1
		p[0] += p[1] * delta + Vector2(sin(p[2]) * 5.0 * delta, 0.0)
		if p[0].y < haut:
			p[0].y = bas
	_couche_lueurs.queue_redraw()


# Dessine chaque poussière lumineuse en pixel net.
func _dessiner_lueurs_crypte() -> void:
	for p in _lueurs_crypte:
		var a := 0.3 + 0.45 * sin(p[2])
		var c: Color = p[3]
		var pos: Vector2 = p[0].round()
		_couche_lueurs.draw_rect(Rect2(pos, Vector2(2, 2)), Color(c.r, c.g, c.b, a))


# Pose le chiffre « VII » gravé en pixel art dans la pierre (sombre au début, s'illumine au regard de Sept).
func _poser_gravure_vii() -> void:
	gravure_vii = Node2D.new()                         # Nœud repère pour la gravure.
	gravure_vii.name = "GravureVII"
	gravure_vii.position = Vector2(ici(CASE_GRAVURE.x, CASE_GRAVURE.y) * 32) + Vector2(16, 16)
	gravure_vii.scale = Vector2(1.35, 1.35)            # Gravure bien lisible sur la pierre sans déborder de la tuile.
	gravure_vii.z_index = -4                           # Au-dessus du mur (-9), sous les personnages et les effets.
	gravure_vii.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pierres := _creer_textures_vii()               # [texture_pierre_creusee, texture_lueur_cyan].
	var fond := Sprite2D.new()                         # Gravure sombre taillée dans la pierre.
	fond.texture = pierres[0]
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gravure_vii.add_child(fond)
	gravure_lueur = Sprite2D.new()                     # Runes bleutées qui s'illuminent quand Sept les voit.
	gravure_lueur.texture = pierres[1]
	gravure_lueur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	gravure_lueur.material = mat
	gravure_lueur.modulate.a = 0.0                     # Éteint au début de la scène.
	gravure_vii.add_child(gravure_lueur)
	add_child(gravure_vii)
	gravure_lumiere = lumiere(CASE_GRAVURE.x, CASE_GRAVURE.y, 82.0, Color(0.62, 0.88, 1.0), 0.08, false)


# Dessine le motif pixel art de « VII » gravé dans la pierre (ombre, relief et lueur séparée).
func _creer_textures_vii() -> Array[ImageTexture]:
	var motif := [                                     # Glyphe pixel art 19 x 9 pour « V I I ».
		"##...##..###..###.",
		"##...##...#....#..",
		"##...##...#....#..",
		".##.##....#....#..",
		".##.##....#....#..",
		"..###.....#....#..",
		"..###.....#....#..",
		"...#.....###..###.",
	]
	var w := 24
	var h := 14
	var img_pierre := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var img_lueur := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var ox := 3
	var oy := 3
	for ry in motif.size():
		var ligne: String = motif[ry]
		for rx in ligne.length():
			if ligne[rx] != "#":
				continue
			var px := ox + rx
			var py := oy + ry
			# Ombre en haut à gauche et arête claire en bas à droite pour creuser la pierre.
			if py > 0 and img_pierre.get_pixel(px, py - 1).a == 0.0:
				img_pierre.set_pixel(px, py - 1, Color(0.08, 0.09, 0.13, 0.85))
			if px + 1 < w and py + 1 < h:
				img_pierre.set_pixel(px + 1, py + 1, Color(0.46, 0.50, 0.58, 0.65))
			img_pierre.set_pixel(px, py, Color(0.16, 0.19, 0.26, 0.96))   # Creux sombre dans la pierre.
			img_lueur.set_pixel(px, py, Color(0.75, 0.96, 1.0, 0.95))     # Éclat runique quand illuminé.
	return [ImageTexture.create_from_image(img_pierre), ImageTexture.create_from_image(img_lueur)]


# Pose Sept dans son alcôve avec son apparence choisie (VillageEssai.APPARENCE_SEPT).
func _poser_sept() -> void:
	sept = Pnj.new()                                   # Un PNJ immobile dans la crypte.
	sept.name = "Sept"
	sept.nom_affiche = "Sept"
	sept.dossier_apparence = VillageEssai.APPARENCE_SEPT
	sept.se_promene = false                            # Elle reste près du cocon.
	sept.regard = Vector2i.DOWN
	sept.repliques.assign([
		"Je m'appelle Sept... Ce chiffre gravé dans la pierre est tout ce qu'il me reste.",
		"Allons-nous quitter ces ruines ? Je ne veux pas rester seule ici.",
	])
	sept.position = Vector2(ici(CASE_SEPT.x, CASE_SEPT.y)) * Personnage.TAILLE_CASE
	add_child(sept)


# Pose le panneau [E] « Revoir la scène » près de l'entrée (sans gêner le passage).
func _poser_panneau_revoir() -> void:
	panneau_revoir = Decor.poser(self, "panneau", ici(CASE_PANNEAU.x, CASE_PANNEAU.y), 0)
	if panneau_revoir != null:
		panneau_revoir.name = "PanneauRevoirScene"
		panneau_revoir.verbe_perso = "Revoir la scène"   # Étiquette : « [E] Revoir la scène ».
		panneau_revoir.texte_perso = "Appuie sur E pour revoir l'éveil de Sept."
		panneau_revoir.sur_action = func(): jouer_scene_eveil(true)


# Lance la scène à l'arrivée si la carte est bien jouée dans un Monde avec un héros.
func _lancer_si_dans_monde() -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde != null and monde.heros != null and monde.zone == self:
		jouer_scene_eveil(false)


# Lance (ou rejoue) la scène animée de l'éveil de Sept. Renvoie le nœud Cinematique créé.
func jouer_scene_eveil(avec_fondu_initial := false) -> Cinematique:
	if scene_en_cours != null and is_instance_valid(scene_en_cours) and scene_en_cours.en_cours:
		return scene_en_cours                          # Déjà en cours : on ignore un double appui.
	var scene := Cinematique.new()                     # Crée la cinématique...
	scene.name = "SceneEveilSept"
	add_child(scene)                                   # ... dans cette carte.
	scene_en_cours = scene
	var actions := {                                   # Callbacks locaux pour piloter cocon, gestes et gravure.
		"coucher": _preparer_debut,
		"fissurer": func(): _definir_cocon(Cocon.Etat.FISSURE),
		"mi_ouvrir": func(): _definir_cocon(Cocon.Etat.MI_OUVERT),
		"ouvrir_fleur": func(): _definir_cocon(Cocon.Etat.OUVERT),
		"eclat_feuilles": _lancer_eclat_feuilles,
		"reculer_heros": _reculer_heros,
		"fremir_sept": _fremir_sept,
		"ouvrir_yeux": _ouvrir_yeux_sept,
		"reveil": _reveiller_sept,
		"tendre_main": _tendre_main_heros,
		"baisser_main": _baisser_main_heros,
		"illuminer_vii": _illuminer_gravure,
	}
	var etapes := ScenesHistoire.eveil_sept(           # Construit la liste d'étapes depuis scenes_histoire.gd.
		case_entree(),
		ici(CASE_APPROCHE.x, CASE_APPROCHE.y),
		ici(CASE_GRAVURE.x, CASE_GRAVURE.y),
		_preparer_debut,
		_reveiller_sept,
		"Sept",
		{
			"case_sept": ici(CASE_SEPT.x, CASE_SEPT.y),
			"case_pas_sept": ici(CASE_PAS_SEPT.x, CASE_PAS_SEPT.y),
			"case_recul": ici(CASE_RECUL.x, CASE_RECUL.y),
			"case_cote": ici(CASE_COTE.x, CASE_COTE.y),
			"case_cadre_dialogue": ici(5, 3),
			"case_cadre_vii": ici(7, 1),
			"actions": actions,
		}
	)
	if avec_fondu_initial:                             # En relecture depuis le panneau :
		etapes.push_front(["fondu", "vers_noir", 0.5]) #   passe doucement au noir avant de replacer les personnages.
	_definir_aide_visible(false)                       # Cache le cadre d'aide du bac à sable pendant la scène.
	scene.tree_exited.connect(func():                  # Nettoyage garanti même en cas d'arrêt brutal (F1/F2) :
		_definir_aide_visible(true)
		_baisser_main_heros()
		ScenesHistoire._arreter_souffle_crypte()
		if scene_en_cours == scene:
			scene_en_cours = null
	, CONNECT_ONE_SHOT)
	scene.finie.connect(func():                        # Quand la scène se termine proprement :
		_definir_aide_visible(true)                    #   Remontre le cadre d'aide après la scène.
		if scene_en_cours == scene:
			scene_en_cours = null
		if is_instance_valid(scene):
			scene.queue_free()
	, CONNECT_ONE_SHOT)
	scene.jouer(etapes)                                # Démarre la lecture sans bloquer l'appelant.
	return scene


# Affiche ou cache le cadre d'aide et le panneau « Revoir la scène » pendant la cinématique.
func _definir_aide_visible(visible_etat: bool) -> void:
	if panneau_revoir != null and is_instance_valid(panneau_revoir):
		panneau_revoir.visible = visible_etat          # Cache le panneau en bois pendant la scène.
	if not is_inside_tree():                           # Hors de l'arbre (fin de test) : rien à faire.
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Récupère le monde courant.
	if monde == null:                                  # Hors d'un monde (ex : test isolé) : rien à faire.
		return
	var aide := monde.get_node_or_null("AideEssai") as CanvasLayer      # Cherche le cadre d'aide en haut à gauche.
	if aide != null:                                   # S'il existe :
		aide.visible = visible_etat                    #   applique la visibilité demandée.


# Change l'état du cocon s'il est encore dans l'arbre.
func _definir_cocon(nouvel_etat: int) -> void:
	if cocon != null and is_instance_valid(cocon):
		cocon.definir_etat(nouvel_etat, true)


# Place le héros à l'entrée et allonge Sept de face tournée à 90°, yeux fermés, dans le cocon fermé.
func _preparer_debut() -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde if is_inside_tree() else null
	if monde != null and is_instance_valid(monde.heros):
		var h := monde.heros
		liberer(h.case, h)                             # Libère l'ancienne case du héros (utile en relecture).
		h.case = case_entree()
		h.position = Personnage.centre(h.case)
		occuper(h.case, h)
		h.regard = Vector2i.UP
		h.apparence.arreter(Vector2i.UP)
	if sept != null and is_instance_valid(sept) and sept.apparence != null:
		liberer(sept.case, sept)                       # Remet Sept exactement au centre du cocon.
		sept.case = ici(CASE_SEPT.x, CASE_SEPT.y)
		sept.position = Personnage.centre(sept.case)
		occuper(sept.case, sept)
		sept.z_index = 0
		sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")   # Image de face complète (tête, robe, jambes, mains).
		sept.apparence.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
		sept.apparence._afficher(0)
		sept.apparence.rotation = -PI / 2.0            # Couchée en travers sur le dos (tête à gauche, pieds à droite).
		sept.apparence.position = Vector2(8, -2)       # Centrée dans le grand berceau.
		_cacher_ombre_couchee(true)                    # Pas d'ombre debout qui dépasse du corps couché.
		_fermer_yeux_sept()                            # Peint les paupières fermées sur son visage de face.
	_definir_cocon(Cocon.Etat.FERME)                   # Cocon fermé et pulsant au départ.
	if gravure_lueur != null and is_instance_valid(gravure_lueur):
		gravure_lueur.modulate.a = 0.0                 # La gravure VII commence sombre.
	if gravure_lumiere != null and is_instance_valid(gravure_lumiere):
		gravure_lumiere.puissance = 0.08


# Cache ou montre le calque d'ombre au sol de Sept (inutile quand elle est couchée dans le berceau).
func _cacher_ombre_couchee(cacher: bool) -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	for calque in sept.apparence.calques:
		if int(calque.get_meta("profondeur", 50)) == 0:
			calque.visible = not cacher


# Peint des paupières fermées sur l'image de face de Sept pendant qu'elle dort.
func _fermer_yeux_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	var calque_visage: Sprite2D = null
	var calque_tete: Sprite2D = null
	for calque in sept.apparence.calques:
		if calque.texture == null:
			continue
		var chemin := calque.texture.resource_path
		if "face" in chemin:
			calque_visage = calque
		elif "head" in chemin:
			calque_tete = calque
	if calque_visage == null:
		return
	_texture_visage_ouvert = calque_visage.texture     # Retient l'image d'origine aux yeux ouverts.
	var img_visage := calque_visage.texture.get_image().duplicate() as Image
	var couleur_peau := Color(0.95, 0.80, 0.69)        # Teinte peau de secours si la tête n'est pas trouvée.
	if calque_tete != null and calque_tete.texture != null:
		couleur_peau = calque_tete.texture.get_image().get_pixel(32, 128 + 28)
	var couleur_paupiere := Color(0.24, 0.14, 0.12, 1.0)
	# Sur la ligne 2 (face, y = 128), les yeux sont dans la zone x = 25..39, y = 128+22..128+31.
	for x in range(25, 40):
		var bas_oeil := -1
		for y in range(128 + 22, 128 + 32):
			if img_visage.get_pixel(x, y).a > 0.25:
				bas_oeil = y
		if bas_oeil != -1:
			for y in range(128 + 22, bas_oeil):
				if img_visage.get_pixel(x, y).a > 0.25:
					img_visage.set_pixel(x, y, couleur_peau)
			img_visage.set_pixel(x, bas_oeil, couleur_paupiere)
	calque_visage.texture = ImageTexture.create_from_image(img_visage)


# Ouvre les yeux de Sept encore couchée dans le berceau.
func _ouvrir_yeux_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null or _texture_visage_ouvert == null:
		return
	for calque in sept.apparence.calques:
		if calque.texture != null and "face" in calque.texture.resource_path or calque.get_meta("profondeur", 0) == 101:
			calque.texture = _texture_visage_ouvert


# Déclenche un éclat de feuilles luminescentes autour du cocon (cache le passage couchée -> assise).
func _lancer_eclat_feuilles() -> void:
	if cocon != null and is_instance_valid(cocon):
		cocon.eclat_feuilles()


# Le héros recule d'un pas vers la gauche tout en gardant les yeux posés sur le cocon qui s'ouvre.
func _reculer_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	var cible := ici(CASE_RECUL.x, CASE_RECUL.y)
	liberer(h.case, h)
	h.case = cible
	occuper(h.case, h)
	h.regard = Vector2i.RIGHT                          # Garde le regard tourné vers Sept.
	h.apparence.marcher(Vector2i.RIGHT)
	var anim := create_tween()
	anim.tween_property(h, "position", Personnage.centre(cible), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await anim.finished
	if is_instance_valid(h) and is_instance_valid(h.apparence):
		h.apparence.arreter(Vector2i.RIGHT)


# Premier frémissement de Sept encore couchée (tête et mains bougent d'un pixel, sans rotation).
func _fremir_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	var base := sept.apparence.position
	sept.apparence.position = base + Vector2(1, -1)    # Petit mouvement de la tête et des doigts...
	await get_tree().create_timer(0.32).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.position = base + Vector2(-1, 0)    # ... léger frémissement de l'autre côté...
	await get_tree().create_timer(0.32).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.position = base                     # ... puis revient au centre.


# Anime le réveil : assise dans le cocon (bas caché par le rebord et les feuilles) puis debout.
func _reveiller_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	sept.apparence.rotation = 0.0                      # Redressée sans pivoter comme une planche.
	sept.apparence.position = Vector2(0, 6)            # Bas du corps caché derrière le rebord et les feuilles.
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
	sept.apparence._afficher(3)                        # Image assise / à genoux dans le cocon.
	await get_tree().create_timer(0.75).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	_definir_cocon(Cocon.Etat.OUVERT)                  # Les pétales du devant s'ouvrent au sol quand elle se lève.
	sept.apparence.position = Vector2.ZERO
	for image in [2, 1, 0]:                            # Elle se relève étape par étape jusqu'à être debout.
		if not is_instance_valid(sept) or not is_inside_tree():
			return
		sept.apparence._afficher(image)
		await get_tree().create_timer(0.36).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")   # Passe en posture normale de face.
	sept.regard = Vector2i.DOWN
	sept.apparence.arreter(Vector2i.DOWN)


# Le héros tend la main vers Sept (pose spellcast tournée à droite).
func _tendre_main_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	h.regard = Vector2i.RIGHT
	if h.apparence.look != null:                       # Conserve son look personnalisé s'il vient du créateur.
		h.apparence.charger_heros(h.apparence.look, "spellcast")
	else:
		h.apparence.charger(h.dossier_apparence, "spellcast")
	h.apparence.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.RIGHT]
	h.apparence._afficher(4)                           # Image avec le bras tendu vers la droite.


# Le héros ramène sa main et retrouve sa posture normale de profil.
func _baisser_main_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	if h.apparence._animation != "walk":
		if h.apparence.look != null:
			h.apparence.charger_heros(h.apparence.look, "walk")
		else:
			h.apparence.charger(h.dossier_apparence, "walk")
	h.apparence.arreter(h.regard)


# Illumine en douceur la gravure « VII » dans la pierre quand le regard de Sept s'y pose.
func _illuminer_gravure() -> void:
	if gravure_lueur == null or not is_instance_valid(gravure_lueur):
		return
	var anim := create_tween().set_parallel()
	anim.tween_property(gravure_lueur, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	if gravure_lumiere != null and is_instance_valid(gravure_lumiere):
		anim.tween_property(gravure_lumiere, "puissance", 0.9, 0.9).set_trans(Tween.TRANS_SINE)
