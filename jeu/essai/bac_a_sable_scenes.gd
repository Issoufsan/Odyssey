# bac_a_sable_scenes.gd : le BAC À SABLE « SCÈNES ANIMÉES » (l'éveil de Sept dans la crypte).
# Petite alcôve souterraine inspirée de bac_a_sable_interieur.gd :
#   - pierres de crypte, torches et cristaux (assets/graphismes/lpc/donjons), plantes lumineuses, lumière douce ;
#   - Sept endormie dans un lit de feuilles luminescentes, et le chiffre « VII » gravé au mur près d'elle ;
#   - la scène animée (ScenesHistoire.eveil_sept) se lance à l'arrivée, puis rend la main au joueur ;
#   - un panneau [E] « Revoir la scène » permet de la rejouer, et la porte du bas ramène au village d'essai.

extends Interieur

const AIDE_ESSAI := "E sur le panneau : Revoir la scène · Porte en bas : Village d'essai"   # Aide affichée en haut à droite.
const CRISTAL_VERT := "res://assets/graphismes/lpc/donjons/cristal_tournant/crystal-qubodup-ccby3-32-green.png"   # Cristal lumineux vert.
const CRISTAL_BLEU := "res://assets/graphismes/lpc/donjons/cristal_tournant/crystal-qubodup-ccby3-32-blue.png"    # Cristal lumineux bleu.
const TORCHE_DONJON := "res://assets/graphismes/lpc/donjons/torche_animee/animated_torch_0.png"                 # Torche murale animée.

const CASE_SEPT := Vector2i(6, 2)                      # Place de Sept dans son alcôve (coordonnées de la pièce).
const CASE_APPROCHE := Vector2i(6, 4)                  # Case où le héros s'avance près du lit de feuilles.
const CASE_GRAVURE := Vector2i(8, -1)                  # Case du mur où le chiffre « VII » est gravé.
const CASE_PANNEAU := Vector2i(2, 6)                   # Place du panneau « Revoir la scène ».

@export var auto_lancer := true                        # Vrai : lance la scène automatiquement à l'arrivée dans le monde.

var sept: Pnj                                          # Le PNJ Sept (apparence APPARENCE_SEPT).
var panneau_revoir: Decor                              # Le panneau [E] pour rejouer la scène.
var gravure_vii: Node2D                                # La gravure « VII » sur le mur de la crypte.
var scene_en_cours: Cinematique = null                 # La cinématique en cours (ou null).
var _sprites_animes: Array = []                        # [[Sprite2D, images_par_sec, temps], ...] pour torches et cristaux.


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


# Anime les cristaux lumineux et les torches de la crypte à chaque image.
func _process(delta: float) -> void:
	super(delta)                                       # Transparence et présences de Interieur.
	for anim in _sprites_animes:                       # Pour chaque sprite animé du donjon :
		var spr: Sprite2D = anim[0]
		if not is_instance_valid(spr):
			continue
		anim[2] += delta * float(anim[1])              # Avance le compteur selon sa cadence.
		spr.frame = int(anim[2]) % spr.hframes         # Passe à l'image suivante en boucle.


# Meuble l'alcôve de la crypte : piliers, torches, lit de feuilles luminescentes, gravure VII, Sept et panneau.
func meubler() -> void:
	poser("pilier_lierre", 3, 2)                       # Piliers de pierre anciens encadrant l'alcôve.
	poser("pilier_brise", 9, 3)
	poser("pilier_lierre", 1, 5)                       # Autres piliers le long de la salle.
	poser("pilier_brise", 11, 5)
	_torche_murale(1, 0)                               # Torches animées de donjon sur le mur du fond...
	_torche_murale(11, 0)
	_poser_lit_feuilles()                              # Lit de feuilles et plantes luminescentes au centre de l'alcôve.
	_poser_plantes_lumineuses()                        # Touches de plantes et cristaux lumineux aux abords.
	_poser_gravure_vii()                               # Le chiffre « VII » gravé dans la pierre près de Sept.
	_poser_sept()                                      # Sept avec son apparence APPARENCE_SEPT.
	_poser_panneau_revoir()                            # Le panneau [E] « Revoir la scène ».
	lumiere(6, 2, 130.0, Color(0.5, 0.95, 0.85), 0.75, false)   # Douce lueur émeraude sur le lit de feuilles.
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


# Pose le lit de feuilles luminescentes sous Sept (non bloquant pour qu'elle y repose et qu'on puisse l'approcher).
func _poser_lit_feuilles() -> void:
	var feuilles := [                                  # Coordonnées relatives autour de l'alcôve + type de décor.
		[Vector2i(5, 2), "herbe_haute", 2],
		[Vector2i(6, 2), "herbe_haute", 1],
		[Vector2i(7, 2), "herbe_haute", 2],
		[Vector2i(6, 1), "simples", 0],
		[Vector2i(5, 2), "fleurs_bleues", 0],
		[Vector2i(7, 2), "fleurs_blanches", 1],
		[Vector2i(6, 2), "simples", 1],
		[Vector2i(6, 3), "simples", 2],
	]
	for info in feuilles:                              # Pose chaque touffe avec une teinte luminescente.
		var c: Vector2i = info[0]
		var d := Decor.poser(self, info[1], ici(c.x, c.y), info[2], true)   # sur_un_autre=true : superposées en lit.
		if d != null and d.dessin != null:
			d.dessin.modulate = Color(0.75, 1.25, 1.05)   # Éclat doux vert-cyan sur les feuilles.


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


# Pose le chiffre « VII » gravé sur le mur de pierre, juste à droite de l'alcôve de Sept.
func _poser_gravure_vii() -> void:
	gravure_vii = Node2D.new()                         # Nœud repère pour la gravure.
	gravure_vii.name = "GravureVII"
	gravure_vii.position = Vector2(ici(CASE_GRAVURE.x, CASE_GRAVURE.y) * 32) + Vector2(16, 12)
	gravure_vii.z_index = -4                           # Au-dessus du mur (-9), sous les personnages et les effets.
	var texte := Label.new()                           # Texte gravé « VII » lisible en plan rapproché.
	texte.text = "VII"
	texte.position = Vector2(-18, -12)
	texte.size = Vector2(36, 24)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 15)
	texte.add_theme_color_override("font_color", Color(0.82, 0.92, 1.0))
	texte.add_theme_constant_override("outline_size", 3)
	texte.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.16, 0.95))
	gravure_vii.add_child(texte)
	add_child(gravure_vii)
	lumiere(CASE_GRAVURE.x, CASE_GRAVURE.y, 75.0, Color(0.65, 0.85, 1.0), 0.65, false)   # Éclairage doux sur la gravure.


# Pose Sept dans son alcôve avec son apparence choisie (VillageEssai.APPARENCE_SEPT).
func _poser_sept() -> void:
	sept = Pnj.new()                                   # Un PNJ immobile dans la crypte.
	sept.name = "Sept"
	sept.nom_affiche = "Sept"
	sept.dossier_apparence = VillageEssai.APPARENCE_SEPT
	sept.se_promene = false                            # Elle reste près du lit de feuilles.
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
	var etapes := ScenesHistoire.eveil_sept(           # Construit la liste d'étapes depuis scenes_histoire.gd.
		case_entree(),
		ici(CASE_APPROCHE.x, CASE_APPROCHE.y),
		ici(CASE_GRAVURE.x, CASE_GRAVURE.y),
		_preparer_debut,
		_reveiller_sept
	)
	if avec_fondu_initial:                             # En relecture depuis le panneau :
		etapes.push_front(["fondu", "vers_noir", 0.5]) #   passe doucement au noir avant de replacer les personnages.
	scene.finie.connect(func():                        # Quand la scène se termine proprement :
		if scene_en_cours == scene:
			scene_en_cours = null
		if is_instance_valid(scene):
			scene.queue_free()
	, CONNECT_ONE_SHOT)
	scene.jouer(etapes)                                # Démarre la lecture sans bloquer l'appelant.
	return scene


# Place le héros à l'entrée et allonge Sept dans son lit de feuilles (image la plus proche : hurt, dernière colonne).
func _preparer_debut() -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde != null and is_instance_valid(monde.heros):
		var h := monde.heros
		liberer(h.case, h)                             # Libère l'ancienne case du héros (utile en relecture).
		h.case = case_entree()
		h.position = Personnage.centre(h.case)
		occuper(h.case, h)
		h.regard = Vector2i.UP
		h.apparence.arreter(Vector2i.UP)
	if sept != null and is_instance_valid(sept) and sept.apparence != null:
		# raccourci : Sept n'a pas d'image couchée/assise dédiée dans sept/standard, donc on utilise la dernière colonne de « hurt » (allongée).
		sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "hurt")
		sept.apparence._afficher(5)                    # Dernière vignette de hurt : allongée sur les feuilles.


# Anime doucement le réveil et le lever de Sept (hurt -> debout).
func _reveiller_sept() -> void:
	if sept == null or not is_instance_valid(sept) or sept.apparence == null:
		return
	sept.apparence._afficher(3)                        # Elle commence à se redresser...
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence._afficher(1)                        # ... se met presque debout...
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(sept) or not is_inside_tree():
		return
	sept.apparence.charger(VillageEssai.APPARENCE_SEPT, "walk")   # ... puis retrouve sa posture debout normale.
	sept.regard = Vector2i.DOWN
	sept.apparence.arreter(Vector2i.DOWN)
