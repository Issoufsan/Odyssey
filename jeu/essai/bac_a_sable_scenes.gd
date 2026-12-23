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
const CASE_PAS_SEPT := Vector2i(6, 3)                  # Case juste devant le cocon où Sept pose pied à terre.
const CASE_SEPT_VII := Vector2i(8, 1)                  # Case juste sous la pierre « VII » où Sept lève la tête vers la gravure.
const CASE_APPROCHE := Vector2i(4, 2)                  # Case à gauche du cocon où s'approche le héros.
const CASE_RECUL := Vector2i(3, 2)                     # Case où le héros recule quand le cocon se fissure.
const CASE_COTE := Vector2i(5, 3)                      # Case à côté de Sept où le héros vient tendre la main.
const CASE_HEROS_VII := Vector2i(7, 1)                 # Case à gauche de Sept, sur la même rangée (pieds visibles au-dessus de la boîte).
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
var _texture_visage_ferme: Texture2D = null            # Texture pré-calculée des paupières fermées de Sept.
var _respiration_sept := false                         # Vrai quand Sept respire doucement sur place.
var _respiration_heros := false                        # Vrai quand le héros respire doucement sur place.
var _temps_respiration := 0.0                          # Horloge douce pour les mouvements de respiration.
var _base_sept := Vector2.ZERO                         # Position de base locale de l'apparence de Sept.
var _dialogue_anime_actif := false                     # Évite de lancer deux boucles d'animation de dialogue ensemble.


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
	_animer_respirations(delta)                        # Fait respirer doucement Sept et le héros quand ils sont posés.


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
	var actions := {                                   # Callbacks locaux pour piloter cocon, gestes, marches et gravure.
		"coucher": _preparer_debut,
		"entrer_heros": _entrer_heros_naturel,
		"repartir_heros": _repartir_heros_petits_pas,
		"fissurer": func(): _definir_cocon(Cocon.Etat.FISSURE),
		"mi_ouvrir": func(): _definir_cocon(Cocon.Etat.MI_OUVERT),
		"ouvrir_fleur": func(): _definir_cocon(Cocon.Etat.OUVERT),
		"eclat_feuilles": _lancer_eclat_feuilles,
		"sursaut_recul_heros": _sursauter_et_reculer_heros,
		"rapprocher_heros": _rapprocher_heros_yeux,
		"ouvrir_et_cligner_yeux": _ouvrir_et_cligner_yeux_sept,
		"bouger_main_couchee": _bouger_main_couchee_sept,
		"asseoir_sept": _asseoir_sept,
		"poser_pieds_bord": _poser_pieds_bord_sept,
		"lever_vaciller_sept": _lever_et_vaciller_sept,
		"aider_heros": _approcher_et_tendre_main_heros,
		"sortir_marcher_sept": _sortir_sept_en_marchant,
		"regarder_mains": _regarder_mains_sept,
		"animer_dialogue_1": func(): _animer_pendant_dialogue(true),
		"animer_dialogue": func(): _animer_pendant_dialogue(false),
		"suivre_regard_heros": _suivre_regard_heros_vii,
		"marcher_vers_vii": _marcher_vers_vii,
		"reveil": _lever_et_vaciller_sept,
		"tendre_main": _tendre_main_heros,
		"baisser_main": _baisser_main_heros,
		"illuminer_vii": _illuminer_gravure,
		"fin_scene": _arreter_respirations,
	}
	var etapes := ScenesHistoire.eveil_sept(           # Construit la liste d'étapes depuis scenes_histoire.gd.
		case_entree(),
		ici(CASE_APPROCHE.x, CASE_APPROCHE.y),
		ici(CASE_GRAVURE.x, CASE_GRAVURE.y),
		_preparer_debut,
		_lever_et_vaciller_sept,
		"Sept",
		{
			"case_sept": ici(CASE_SEPT.x, CASE_SEPT.y),
			"case_pas_sept": ici(CASE_PAS_SEPT.x, CASE_PAS_SEPT.y),
			"case_sept_vii": ici(CASE_SEPT_VII.x, CASE_SEPT_VII.y),
			"case_recul": ici(CASE_RECUL.x, CASE_RECUL.y),
			"case_cote": ici(CASE_COTE.x, CASE_COTE.y),
			"case_heros_vii": ici(CASE_HEROS_VII.x, CASE_HEROS_VII.y),
			"case_cadre_dialogue": ici(5, 3),
			"case_cadre_vii": ici(6, 1),
			"actions": actions,
		}
	)
	if avec_fondu_initial:                             # En relecture depuis le panneau :
		etapes.push_front(["fondu", "vers_noir", 0.5]) #   passe doucement au noir avant de replacer les personnages.
	_definir_aide_visible(false)                       # Cache le cadre d'aide du bac à sable pendant la scène.
	scene.tree_exited.connect(func():                  # Nettoyage garanti même en cas d'arrêt brutal (F1/F2) :
		_definir_aide_visible(true)
		_arreter_respirations()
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
	_dialogue_anime_actif = false
	_respiration_sept = false
	_respiration_heros = false
	var monde := get_tree().get_first_node_in_group("monde") as Monde if is_inside_tree() else null
	if monde != null and is_instance_valid(monde.heros):
		var h := monde.heros
		liberer(h.case, h)                             # Libère l'ancienne case du héros (utile en relecture).
		h.case = case_entree()
		h.position = Personnage.centre(h.case)
		occuper(h.case, h)
		h.regard = Vector2i.UP
		h.apparence.position = Vector2.ZERO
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
		_base_sept = Vector2(8, -2)
		sept.apparence.position = _base_sept           # Centrée dans le grand berceau.
		_cacher_ombre_couchee(true)                    # Pas d'ombre debout qui dépasse du corps couché.
		_preparer_textures_yeux_sept()                 # Prépare la texture yeux ouverts et la texture paupières fermées.
		_appliquer_yeux_fermes(true)                   # Commence les paupières fermées.
		_respiration_sept = true                       # Respiration douce dès qu'elle dort.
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


# Anime en continu une respiration subtile sur Sept et le héros lorsqu'ils sont posés.
func _animer_respirations(delta: float) -> void:
	_temps_respiration += delta
	if _respiration_sept and sept != null and is_instance_valid(sept) and sept.apparence != null and not sept.apparence.en_marche:
		if absf(sept.apparence.rotation) > 0.1:        # Couchée : la poitrine se soulève légèrement vers le haut.
			var souffle := (0.5 + 0.5 * sin(_temps_respiration * 2.1)) * -0.9
			sept.apparence.position = _base_sept + Vector2(0.0, souffle)
		else:                                          # Assise ou debout : léger souffle vertical.
			var souffle := sin(_temps_respiration * 2.2) * 0.5
			sept.apparence.position = _base_sept + Vector2(0.0, souffle)
	if _respiration_heros and is_inside_tree():
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde != null and is_instance_valid(monde.heros) and monde.heros.apparence != null and not monde.heros.apparence.en_marche:
			var souffle_h := sin(_temps_respiration * 1.95 + 1.2) * 0.45   # Déphasé de Sept pour rester naturel.
			monde.heros.apparence.position = Vector2(0.0, souffle_h)


# Stoppe les respirations et remet les décalages locaux à zéro.
func _arreter_respirations() -> void:
	_dialogue_anime_actif = false
	_respiration_sept = false
	_respiration_heros = false
	if sept != null and is_instance_valid(sept) and sept.apparence != null:
		sept.apparence.position = Vector2.ZERO
	if is_inside_tree():
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde != null and is_instance_valid(monde.heros) and monde.heros.apparence != null:
			monde.heros.apparence.position = Vector2.ZERO


# Prépare une fois pour toutes les textures yeux ouverts / paupières fermées pour le clignement.
func _preparer_textures_yeux_sept() -> void:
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
	_texture_visage_ferme = ImageTexture.create_from_image(img_visage)


# Applique instantanément les paupières fermées (true) ou les yeux ouverts (false) sur le visage de Sept.
func _appliquer_yeux_fermes(fermes: bool) -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	var tex := _texture_visage_ferme if fermes else _texture_visage_ouvert
	if tex == null:
		return
	for calque in sept.apparence.calques:
		if int(calque.get_meta("profondeur", 0)) == 101 or (calque.texture != null and "face" in calque.texture.resource_path):
			calque.texture = tex


# Ouvre les paupières de Sept dans le jeu, puis les fait cligner deux fois naturellement.
func _ouvrir_et_cligner_yeux_sept() -> void:
	_appliquer_yeux_fermes(false)                      # Ouverture douce des yeux.
	await get_tree().create_timer(0.38).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	for _clignement in 2:                              # Deux clignements naturels bien lisibles :
		_appliquer_yeux_fermes(true)                   #   ferme...
		await get_tree().create_timer(0.15).timeout
		if not is_instance_valid(sept) or not is_inside_tree():
			return
		_appliquer_yeux_fermes(false)                  #   ... ouvre...
		await get_tree().create_timer(0.28).timeout
		if not is_instance_valid(sept) or not is_inside_tree():
			return


# Déclenche un éclat doux de quelques feuilles autour du berceau.
func _lancer_eclat_feuilles() -> void:
	if cocon != null and is_instance_valid(cocon):
		cocon.eclat_feuilles()


# Fait marcher un personnage en ligne douce (sans angle droit) jusqu'à une case, pieds au sol.
func _marcher_fluide(p: Personnage, cible: Vector2i, duree: float, regard_marche: Vector2i, regard_fin: Vector2i, fps: float, transition := Tween.TRANS_SINE, aisance := Tween.EASE_IN_OUT) -> void:
	if p == null or not is_instance_valid(p) or not is_inside_tree():
		return
	liberer(p.case, p)                                 # Libère sa case actuelle...
	p.case = cible                                     # ... et réserve sa destination.
	occuper(p.case, p)
	p.regard = regard_marche
	p.apparence.position = Vector2.ZERO                # Aligne les pieds au sol pendant le pas.
	p.apparence.images_par_seconde = fps
	p.apparence.marcher(regard_marche)
	var anim := create_tween()
	anim.tween_property(p, "position", Personnage.centre(cible), duree).set_trans(transition).set_ease(aisance)
	await anim.finished
	if is_instance_valid(p) and is_instance_valid(p.apparence):
		p.regard = regard_fin
		p.apparence.arreter(regard_fin)


# Le héros entre dans la crypte, oblique en douceur sans angle droit, ralentit et s'arrête un instant.
func _entrer_heros_naturel() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	_respiration_heros = false
	var etape1 := ici(6, 5)                            # Avance d'abord vers le centre...
	var etape2 := ici(5, 4)                            # ... puis oblique doucement en ralentissant.
	await _marcher_fluide(h, etape1, 0.85, Vector2i.UP, Vector2i.UP, 9.5, Tween.TRANS_QUAD, Tween.EASE_IN)
	await _marcher_fluide(h, etape2, 0.85, Vector2i.UP, Vector2i.RIGHT, 6.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_respiration_heros = true                          # Il observe la lueur en respirant pendant la pause.


# Le héros repart à petits pas hésitants jusqu'à côté du cocon.
func _repartir_heros_petits_pas() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	_respiration_heros = false
	await _marcher_fluide(h, ici(CASE_APPROCHE.x, CASE_APPROCHE.y), 1.15, Vector2i.UP, Vector2i.RIGHT, 6.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	_respiration_heros = true


# Aux fissures : le héros sursaute légèrement puis recule d'un pas en gardant les yeux sur le cocon.
func _sursauter_et_reculer_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	_respiration_heros = false
	h.regard = Vector2i.RIGHT                          # Garde les yeux rivés sur le cocon.
	var saut := create_tween()                         # Sursaut corporel sans bulle :
	saut.tween_property(h.apparence, "position:y", -3.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	saut.tween_property(h.apparence, "position:y", 0.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await saut.finished
	await _marcher_fluide(h, ici(CASE_RECUL.x, CASE_RECUL.y), 0.55, Vector2i.RIGHT, Vector2i.RIGHT, 7.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_respiration_heros = true


# Quand Sept ouvre les yeux, le héros ose se rapprocher d'un pas prudent.
func _rapprocher_heros_yeux() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	_respiration_heros = false
	await _marcher_fluide(h, ici(CASE_APPROCHE.x, CASE_APPROCHE.y), 0.8, Vector2i.RIGHT, Vector2i.RIGHT, 6.0)
	_respiration_heros = true


# Sept encore couchée bouge doucement la main (planche spellcast, ligne de face, sans quitter le berceau).
func _bouger_main_couchee_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	_respiration_sept = false
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "spellcast")
	sept.apparence.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	sept.apparence.rotation = -PI / 2.0
	_base_sept = Vector2(8, -2)
	sept.apparence.position = _base_sept
	_cacher_ombre_couchee(true)
	for col in [0, 1, 2, 1]:                           # Petit mouvement des mains et avant-bras sur le buste :
		if not is_instance_valid(sept) or not is_inside_tree():
			return
		sept.apparence._afficher(col)
		await get_tree().create_timer(0.24).timeout
	_respiration_sept = true


# Sept se redresse doucement pour s'asseoir dans le cocon, tête baissée (hurt frame 3), puis temps d'arrêt.
func _asseoir_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	_respiration_sept = false
	var t_incline := create_tween().set_parallel()     # Début du redressement encore dans le berceau :
	t_incline.tween_property(sept.apparence, "rotation", -PI / 3.2, 0.22).set_trans(Tween.TRANS_SINE)
	t_incline.tween_property(sept.apparence, "position", Vector2(2, 4), 0.22).set_trans(Tween.TRANS_SINE)
	await t_incline.finished
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	_lancer_eclat_feuilles()                           # Quelques feuilles s'écartent doucement à son mouvement.
	sept.apparence.rotation = 0.0                      # Passe en posture assise/affaissée, tête baissée (hurt col 3) :
	_base_sept = Vector2(0, 6)
	sept.apparence.position = Vector2(0, 8)
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
	_cacher_ombre_couchee(true)
	sept.apparence._afficher(3)
	var t_pose := create_tween()
	t_pose.tween_property(sept.apparence, "position", _base_sept, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await t_pose.finished
	_respiration_sept = true                           # Temps d'arrêt assise, tête baissée, en respirant.


# Le cocon s'ouvre au sol et Sept avance jusqu'à poser les pieds au bord avant (hurt col 2).
func _poser_pieds_bord_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	_respiration_sept = false
	_definir_cocon(Cocon.Etat.OUVERT)                  # Les pétales du devant s'écartent au sol.
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
	sept.apparence._afficher(2)                        # Pose les pieds et prend appui au bord avant.
	_base_sept = Vector2(0, 14)                        # Position où ses pieds arrivent sur le bord avant du berceau.
	var anim := create_tween()
	anim.tween_property(sept.apparence, "position", _base_sept, 0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await anim.finished
	if is_instance_valid(sept) and is_inside_tree():
		_cacher_ombre_couchee(false)                   # Ses pieds touchent le bord : son ombre au sol apparaît.
		_respiration_sept = true


# Sept se lève lentement sur le bord du cocon (hurt 2 -> 1 -> debout) et vacille légèrement.
func _lever_et_vaciller_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	_respiration_sept = false
	sept.apparence.rotation = 0.0
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
	_base_sept = Vector2(0, 14)
	sept.apparence.position = _base_sept
	sept.apparence._afficher(2)
	await get_tree().create_timer(0.28).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence._afficher(1)                        # Elle se redresse en vacillant légèrement :
	var vacille_haut := create_tween()
	vacille_haut.tween_property(sept.apparence, "position", _base_sept + Vector2(-2.0, 0.0), 0.26).set_trans(Tween.TRANS_SINE)
	vacille_haut.tween_property(sept.apparence, "position", _base_sept + Vector2(1.5, 0.0), 0.26).set_trans(Tween.TRANS_SINE)
	await vacille_haut.finished
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")
	sept.regard = Vector2i.DOWN
	sept.apparence.arreter(Vector2i.DOWN)
	# Fin du vacillement horizontal doux sans jamais incliner ni pivoter le personnage debout :
	var vacille := create_tween()
	vacille.tween_property(sept.apparence, "position", _base_sept + Vector2(-1.5, 0.0), 0.22).set_trans(Tween.TRANS_SINE)
	vacille.tween_property(sept.apparence, "position", _base_sept + Vector2(1.0, 0.0), 0.22).set_trans(Tween.TRANS_SINE)
	vacille.tween_property(sept.apparence, "position", _base_sept, 0.20).set_trans(Tween.TRANS_SINE)
	await vacille.finished
	_respiration_sept = true


# Le héros fait un pas vers Sept pour l'aider et tend la main pendant qu'elle vacille.
func _approcher_et_tendre_main_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	_respiration_heros = false
	await _marcher_fluide(h, ici(CASE_COTE.x, CASE_COTE.y), 0.55, Vector2i.RIGHT, Vector2i.RIGHT, 8.5)
	_tendre_main_heros()
	await get_tree().create_timer(0.85).timeout
	_baisser_main_heros()
	_respiration_heros = true


# Sept sort du cocon en marchant véritablement pieds au sol (jamais en glissant).
func _sortir_sept_en_marchant() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null or not is_inside_tree():
		return
	_respiration_sept = false
	var pos_depart_monde := sept.position + _base_sept
	sept.apparence.position = Vector2.ZERO
	_base_sept = Vector2.ZERO
	sept.position = pos_depart_monde                   # Transfère le décalage du bord dans la position monde.
	_cacher_ombre_couchee(false)
	await _marcher_fluide(sept, ici(CASE_PAS_SEPT.x, CASE_PAS_SEPT.y), 0.65, Vector2i.DOWN, Vector2i.DOWN, 9.0, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	_respiration_sept = true


# Sept regarde ses deux mains (pose la plus proche sur spellcast : ligne de face, col 2).
func _regarder_mains_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null or not is_inside_tree():
		return
	_respiration_sept = false
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "spellcast")
	sept.apparence.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	sept.apparence._afficher(2)                        # Mains ramenées devant elle.
	await get_tree().create_timer(0.75).timeout
	if is_instance_valid(sept) and is_inside_tree():
		sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")
		sept.regard = Vector2i.DOWN
		sept.apparence.arreter(Vector2i.DOWN)
		_respiration_sept = true


# Sept porte les mains vers sa tête / baisse la tête sur « Ma tête... » (pas de geste exact en LPC : spellcast col 3 + hurt col 1).
func _geste_mal_de_tete_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null or not is_inside_tree():
		return
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "spellcast")
	sept.apparence.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	sept.apparence._afficher(3)                        # Avant-bras levés à hauteur des épaules/tête.
	await get_tree().create_timer(0.32).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
	sept.apparence._afficher(1)                        # Tête baissée de vertige / douleur.
	await get_tree().create_timer(0.95).timeout
	if is_instance_valid(sept) and is_inside_tree():
		sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")
		sept.regard = Vector2i.DOWN
		sept.apparence.arreter(Vector2i.DOWN)


# Garde Sept et le héros vivants pendant les dialogues (respiration, petits regards, geste « Ma tête... »).
func _animer_pendant_dialogue(surveiller_mal_tete: bool) -> void:
	if _dialogue_anime_actif or not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or monde.dialogue == null:
		return
	_dialogue_anime_actif = true
	_respiration_sept = true
	_respiration_heros = true
	var geste_tete_fait := false
	var temps_dialogue := 0.0
	var regard_sept_base := sept.regard if is_instance_valid(sept) else Vector2i.DOWN
	var etape_regard := 0
	while is_inside_tree() and is_instance_valid(monde) and monde.dialogue != null and monde.dialogue.ouverte:
		if surveiller_mal_tete and not geste_tete_fait and monde.dialogue.index >= 1:
			geste_tete_fait = true                         # Dès « Ma tête... », elle porte la main à sa tête.
			await _geste_mal_de_tete_sept()
			continue
		if temps_dialogue > 1.1 and etape_regard == 0 and is_instance_valid(monde.heros):
			etape_regard = 1                               # Petit regard du héros vers Sept.
			var dir_heros := Vector2i.LEFT if is_instance_valid(sept) and sept.case.x < monde.heros.case.x else Vector2i.RIGHT
			monde.heros.regard = dir_heros
			monde.heros.apparence.arreter(dir_heros)
		elif temps_dialogue > 2.4 and etape_regard == 1 and is_instance_valid(sept) and not surveiller_mal_tete:
			etape_regard = 2                               # Petit regard de Sept vers le héros.
			var dir_sept := Vector2i.RIGHT if is_instance_valid(monde.heros) and monde.heros.case.x > sept.case.x else Vector2i.LEFT
			sept.regard = dir_sept
			sept.apparence.arreter(dir_sept)
		await get_tree().create_timer(0.1).timeout
		temps_dialogue += 0.1
	if is_instance_valid(sept) and sept.apparence != null and sept.apparence._animation != "walk":
		sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")
		sept.regard = regard_sept_base
		sept.apparence.arreter(regard_sept_base)
	_dialogue_anime_actif = false


# Le héros suit le regard de Sept quand elle aperçoit la pierre « VII ».
func _suivre_regard_heros_vii() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde != null and is_instance_valid(monde.heros):
		monde.heros.regard = Vector2i.RIGHT
		monde.heros.apparence.arreter(Vector2i.RIGHT)


# Sept contourne le cocon par la droite jusque sous la pierre « VII » ; le héros la rejoint par la gauche. Personne ne marche dans le cocon.
func _marcher_vers_vii() -> void:
	if sept == null or not is_instance_valid(sept) or not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	_respiration_sept = false
	_respiration_heros = false
	# Lance la marche de Sept (vers le VII) et celle du héros (qui contourne le cocon par la gauche) en parallèle :
	_suivre_sept_vers_vii(monde)
	_jouer_pas_vii()
	await _marcher_fluide(sept, ici(8, 3), 0.95, Vector2i.RIGHT, Vector2i.RIGHT, 8.5, Tween.TRANS_SINE, Tween.EASE_IN)   # Elle longe le cocon...
	await _marcher_fluide(sept, ici(CASE_SEPT_VII.x, CASE_SEPT_VII.y), 1.05, Vector2i.UP, Vector2i.UP, 8.0, Tween.TRANS_SINE, Tween.EASE_OUT)   # ... puis monte vers la pierre, les yeux levés.
	_respiration_sept = true


# Joue deux bruits de pas doux sur la pierre pendant la marche vers le « VII ».
func _jouer_pas_vii() -> void:
	for decalage in [0.35, 0.85]:
		await get_tree().create_timer(decalage if decalage == 0.35 else 0.5).timeout
		if not is_inside_tree():
			return
		Sons.jouer_effet("pas_pierre", 0.38, 0.96)


# Le héros rejoint Sept en contournant le cocon par la gauche puis par derrière.
func _suivre_sept_vers_vii(monde: Monde) -> void:
	await get_tree().create_timer(0.28).timeout
	if not is_inside_tree() or monde == null or not is_instance_valid(monde.heros):
		return
	await _marcher_fluide(monde.heros, ici(4, 3), 0.45, Vector2i.LEFT, Vector2i.LEFT, 9.0, Tween.TRANS_SINE, Tween.EASE_IN)   # Il s'écarte du cocon...
	await _marcher_fluide(monde.heros, ici(4, 1), 0.75, Vector2i.UP, Vector2i.UP, 9.0, Tween.TRANS_LINEAR)   # ... remonte sur le côté...
	await _marcher_fluide(monde.heros, ici(CASE_HEROS_VII.x, CASE_HEROS_VII.y), 1.25, Vector2i.RIGHT, Vector2i.RIGHT, 9.0, Tween.TRANS_SINE, Tween.EASE_OUT)   # ... et s'arrête à côté d'elle.
	_respiration_heros = true


# Vrai si tous les calques du héros possèdent l'animation demandée (ex: createur n'a que walk/slash/hurt).
func _heros_a_animation(h: Heros, anim: String) -> bool:
	if h.apparence.look == null:
		return ResourceLoader.exists(h.dossier_apparence + "/" + anim)
	for infos in h.apparence.look.calques:
		if not ResourceLoader.exists(str(infos["dossier"]) + "/" + anim + ".png"):
			return false
	return true


# Le héros tend la main vers Sept (spellcast si disponible, sinon slash col 4 pour un héros du créateur).
func _tendre_main_heros() -> void:
	if not is_inside_tree():
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null or not is_instance_valid(monde.heros):
		return
	var h := monde.heros
	h.regard = Vector2i.RIGHT
	var anim := "spellcast" if _heros_a_animation(h, "spellcast") else "slash"
	if h.apparence.look != null:                       # Conserve son look personnalisé s'il vient du créateur.
		h.apparence.charger_heros(h.apparence.look, anim)
	else:
		h.apparence.charger(h.dossier_apparence, anim)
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
