# cinematique.gd : joue une SCÈNE ANIMÉE (cinématique) écrite comme une simple LISTE D'ÉTAPES.
# Comme les « événements » de RPG Maker ou les scripts de Stardew Valley (move / speak / emote / pause) :
# les étapes se jouent l'une après l'autre, et chacune est ATTENDUE jusqu'au bout avant la suivante.
#
# Une étape = un petit tableau : [ "nom de l'étape", réglage 1, réglage 2... ]. Exemple :
#   var scene := [
#       ["emote", mira, "!"],                          # une bulle « ! » au-dessus de Mira
#       ["deplacer", mira, [Vector2i(10, 8)], 96],     # elle marche jusqu'à la case (10, 8)
#       ["dire", "Mira", ["Te voilà !", "Viens vite."]],   # elle parle (boîte de dialogue)
#       ["fondu", "vers_noir", 1.0],                   # l'écran devient noir en 1 seconde
#   ]
#   var c := Cinematique.new() ; add_child(c) ; await c.jouer(scene)
#
# Un personnage peut être donné directement (mira) ou par son nom dans la carte ("Mira"), ou "heros".
# Pendant la scène : le héros ne bouge plus, l'heure s'arrête, la caméra appartient à la scène.
# Seuls les dialogues peuvent être accélérés (touche E, comme d'habitude) : la scène elle-même ne se saute pas.
#
# LES ÉTAPES (entre crochets : réglage facultatif, sa valeur par défaut) :
#   ["attendre", secondes]
#   ["camera_vers", case / personnage / position en pixels, [durée 1.0]]   la caméra glisse jusque-là
#   ["camera_suivre", personnage]                  la caméra suit ce personnage (jusqu'au prochain camera_...)
#   ["camera_heros", [durée 0.6]]                  la caméra revient sur le héros et le suit
#   ["zoom", facteur, [durée 0.5]]                 1 = normal, 1.5 = plus près
#   ["tremblement", [force 2], [durée 0.5]]        l'écran tremble (force en pixels)
#   ["deplacer", personnage, [cases], [vitesse]]   il marche case par case jusqu'à chaque case, dans l'ordre
#   ["tourner", personnage, direction]             "haut", "bas", "gauche", "droite", Vector2i, ou un autre personnage
#   ["emote", personnage, symbole, [durée 1.0]]    "!", "?", "...", "♥"
#   ["dire", nom, lignes]                          la boîte de dialogue ; on attend qu'elle soit fermée
#   ["fondu", "vers_noir" ou "depuis_noir", [durée 1.0]]
#   ["flash", [couleur blanche], [durée 0.4]]
#   ["texte_ecran", texte, [durée 3.0]]            un texte au milieu de l'écran (« Pardonnez-nous. »)
#   ["ciel_nocturne", [durée 0]]                   le ciel de nuit plein écran (scène d'ouverture)
#   ["ciel_se_fend", [durée 2.5]]                  une fissure de lumière s'ouvre dans le ciel
#   ["sept_lumieres", [durée 3.0]]                 sept lumières jaillissent de la fissure et éclatent
#   ["fin_effets", [durée 0]]                      enlève le ciel et ses effets
#   ["son", nom, [volume 1.0], [hauteur 1.0]]      joue un effet sonore (ne bloque pas)
#   ["musique", fichier, [fondu 1.5]]              joue une musique en fondu ("" = silence), la zone revient à la fin
#   ["bandes", montrer, [durée 0.6]]               bandes noires de cinéma (11 % haut et bas) qui glissent
#   ["gros_plan", qui, [durée 1.5], [options {}]]  bandeau manga avec visage x6 (options : regard, yeux)
#   ["ombre", force, [durée 0.5]]                  assombrit l'écran sauf un halo doux autour de la cible
#   ["animer", qui, fonction, durée]               appelle la fonction et attend la durée
#   ["ensemble", [ [étape], [étape]... ]]          plusieurs étapes EN MÊME TEMPS (on attend la plus longue)
#   ["appeler", fonction]                          n'importe quel code (ex : régler l'heure)

class_name Cinematique                       # Utilisable partout sous le nom "Cinematique".
extends Node                                 # Un simple nœud (il crée lui-même sa caméra et ses couches).

signal finie                                 # Envoyé quand la scène est finie et que le héros a repris la main.
signal etape_commencee(nom: String)          # Envoyé au début de chaque étape (utile pour les tests).

const COUCHE_EFFETS := 40                    # Les effets plein écran (ciel) : sous la boîte de dialogue (50)...
const COUCHE_BANDES := 45                    # ... les bandes de cinéma et gros plans : sous la boîte de dialogue (50)...
const COUCHE_VOILE := 90                     # ... le voile noir et le texte : au-dessus (sous le voile du monde, 100).
const HAUTEUR_BANDE := 0.11                  # Hauteur de chaque bande noire de cinéma (11 % de l'écran).
const DECALAGE_TETE := Vector2(0, -16)       # La caméra vise le milieu du corps d'un personnage, pas ses pieds.
const DIRECTIONS := {"haut": Vector2i.UP, "bas": Vector2i.DOWN, "gauche": Vector2i.LEFT, "droite": Vector2i.RIGHT}   # Les mots -> les directions.

var en_cours := false                        # Vrai pendant la scène.
var journal: Array[String] = []              # Les noms des étapes jouées, dans l'ordre (pour vérifier).
var attente_max_bloque := 3.0                # Secondes qu'un personnage attend devant un obstacle avant d'abandonner ce trajet.

var monde: Monde                             # Le monde (pour bloquer le héros et trouver la boîte de dialogue).
var heros: Heros                             # Le héros.
var camera: Camera2D                         # La caméra de la scène (celle du héros reprend à la fin).
var couche_effets: CanvasLayer               # La couche du ciel et de ses effets.
var couche_bandes: CanvasLayer               # La couche des bandes de cinéma et des gros plans manga.
var couche_voile: CanvasLayer                # La couche du voile, du flash et du texte.
var bande_haut: ColorRect                    # La bande noire du haut (cinéma).
var bande_bas: ColorRect                     # La bande noire du bas (cinéma).
var ombre_vignette: ColorRect                # Le voile d'ombre avec halo doux autour de la cible.
var voile: ColorRect                         # Le voile noir (fondus).
var eclair: ColorRect                        # Le flash de couleur.
var texte: Label                             # Le texte au milieu de l'écran.
var effets: EffetsCiel = null                # Le ciel de l'ouverture (seulement quand on en a besoin).

var _point_vise := Vector2.ZERO              # Le point que la caméra veut montrer au centre de l'écran.
var _cible_suivie: Node2D = null             # Le personnage que la caméra suit (null = aucun).
var _secousse_force := 0.0                   # La force du tremblement en cours (0 = aucun).
var _secousse_reste := 0.0                   # Le temps de tremblement qui reste...
var _secousse_duree := 1.0                   # ... sur combien au total.
var _secousse_prochaine := 0.0               # Quand changer de position (le tremblement ne change pas à chaque image).
var _figes: Array = []                       # Les villageois arrêtés par la scène (ils reprennent leur vie à la fin).
var _horloge_en_pause := false               # L'état de l'horloge avant la scène (rendu à la fin).
var _dialogue_local: BoiteDialogue = null    # Une boîte de dialogue à nous, s'il n'y a pas de monde (tests).
var _bandes_visibles := false                # Vrai quand les bandes noires de cinéma sont affichées.
var _ombre_force := 0.0                      # Force actuelle de la vignette d'ombre (0 à 1).
var _musique_imposee := false                # Vrai si la scène a pris le contrôle de la musique.
var _ancien_sons_auto := true                # L'état de Sons.auto avant la scène (rendu à la fin).


# ================================================================== JOUER UNE SCÈNE

# Joue toutes les étapes, dans l'ordre, puis rend la main au héros. On peut l'attendre avec await.
func jouer(etapes: Array) -> void:
	if en_cours:                                 # Déjà une scène en cours : on ignore.
		return
	en_cours = true                              # La scène commence.
	add_to_group("cinematiques")                 # (Les touches F1 / F2 retrouvent ainsi la scène en cours, pour l'arrêter.)
	journal.clear()                              # Un journal tout neuf.
	_preparer()                                  # Héros bloqué, heure arrêtée, caméra et couches prêtes.
	for etape in etapes:                         # Chaque étape...
		await _jouer_etape(etape)                # ... attendue jusqu'au bout avant la suivante.
		if not en_cours or not is_inside_tree(): # (Scène arrêtée ou retirée de l'arbre : on s'arrête là.)
			return
	await _rendre_la_main()                      # Tout revient à la normale.
	en_cours = false                             # La scène est finie...
	finie.emit()                                 # ... on le dit à qui veut l'entendre.


# Arrête la scène TOUT DE SUITE (ex : touche F1 ou F2 au milieu) : le héros, l'heure, la caméra et les villageois
# reviennent à la normale, sans attendre, puis la scène disparaît (les étapes restantes ne seront jamais jouées).
func arreter() -> void:
	if not en_cours:                             # Pas de scène en cours : rien à faire.
		return
	en_cours = false                             # La scène est finie.
	if is_in_group("cinematiques"):              # (Plus de scène en cours pour BulleEmote et IconeSauvegarde.)
		remove_from_group("cinematiques")
	_restaurer_musique()                         # La musique de la zone peut revenir.
	_bandes_visibles = false                     # Les bandes disparaissent avec la couche.
	for p in _figes:                             # Les villageois reprennent leur vie.
		if is_instance_valid(p):
			p.pas_imposes.clear()                # (Plus de pas imposés...)
			p.fin_de_discussion()                # (... il repart après une petite pause.)
	_figes.clear()                               # (La liste est vide.)
	Horloge.en_pause = _horloge_en_pause         # L'heure repart (si elle tournait avant).
	if monde and is_instance_valid(monde):       # Le monde est encore là :
		monde.en_scene = false                   # le héros peut de nouveau bouger,
		monde.nom_du_lieu.visible = true         # le nom du lieu pourra de nouveau s'afficher.
		if monde.dialogue and monde.dialogue.ouverte:   # Une réplique était ouverte :
			monde.dialogue.fermer()              # on ferme aussi la boîte de dialogue.
	if heros and is_instance_valid(heros) and heros.is_inside_tree():   # Le héros est là :
		heros.camera.make_current()              # sa caméra reprend.
	queue_free()                                 # La scène disparaît (avec ses couches et sa caméra).


# Joue UNE étape : on appelle la fonction "_etape_" + son nom, avec ses réglages.
func _jouer_etape(etape: Array) -> void:
	var nom: String = etape[0]                   # Le nom de l'étape (ex : "emote").
	var methode := "_etape_" + nom               # La fonction qui la joue (ex : "_etape_emote").
	journal.append(nom)                          # On la note dans le journal...
	etape_commencee.emit(nom)                    # ... et on prévient qu'elle commence.
	if not has_method(methode):                  # Faute de frappe dans le nom : on le dit, et on passe.
		push_error("Cinématique : étape inconnue « %s »" % nom)
		return
	await callv(methode, etape.slice(1))         # On l'appelle avec ses réglages (await : on attend qu'elle soit finie).


# Avant la première étape : on bloque le héros, on arrête l'heure, on installe la caméra et les couches.
func _preparer() -> void:
	monde = get_tree().get_first_node_in_group("monde") as Monde   # Le monde (s'il y en a un).
	heros = monde.heros if monde else get_tree().get_first_node_in_group("heros") as Heros   # Le héros.
	if monde:
		monde.en_scene = true                    # Le héros ne bouge plus (voir Monde.heros_bloque).
		monde.montrer_bandeau("")                # Pas de bandeau « [E] » pendant la scène...
		monde.nom_du_lieu.visible = false        # ... ni de nom du lieu par-dessus.
	_horloge_en_pause = Horloge.en_pause         # On note si l'heure tournait...
	Horloge.en_pause = true                      # ... et on l'arrête pendant la scène.
	couche_effets = CanvasLayer.new()            # La couche du ciel (au-dessus de la carte)...
	couche_effets.layer = COUCHE_EFFETS
	add_child(couche_effets)
	ombre_vignette = _creer_vignette()           # La vignette d'ombre (sur la couche des effets, sous les dialogues).
	eclair = _rectangle_plein_ecran(Color(1, 1, 1, 0), couche_effets)  # Le flash, transparent au départ (sous les bandes noires).
	couche_bandes = CanvasLayer.new()            # La couche des bandes noires et gros plans (sous la boîte de dialogue, 50).
	couche_bandes.layer = COUCHE_BANDES
	add_child(couche_bandes)
	bande_haut = _creer_bande(-HAUTEUR_BANDE, 0.0)       # Bande du haut, cachée au-dessus de l'écran.
	bande_bas = _creer_bande(1.0, 1.0 + HAUTEUR_BANDE)   # Bande du bas, cachée en dessous de l'écran.
	couche_voile = CanvasLayer.new()             # ... et celle du voile et du texte (encore au-dessus).
	couche_voile.layer = COUCHE_VOILE
	add_child(couche_voile)
	voile = _rectangle_plein_ecran(Color(0, 0, 0, 0))   # Le voile noir, transparent au départ.
	texte = Label.new()                          # Le texte au milieu de l'écran :
	texte.set_anchors_preset(Control.PRESET_FULL_RECT)          # il couvre tout l'écran,
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER    # centré en largeur,
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER        # et en hauteur ;
	texte.add_theme_font_size_override("font_size", 18)         # assez grand,
	texte.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85))   # blanc chaud,
	texte.add_theme_constant_override("outline_size", 6)        # avec un contour...
	texte.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2, 0.9))   # ... violet très sombre ;
	texte.modulate.a = 0.0                       # invisible au départ.
	couche_voile.add_child(texte)                # (Ajouté après le voile : il reste lisible sur le noir.)
	camera = Camera2D.new()                      # La caméra de la scène...
	camera.position_smoothing_enabled = false    # (pas de lissage : pixels nets, comme la caméra du héros)
	camera.zoom = Vector2.ONE * Reglages.facteur_camera()   # (au zoom choisi par le joueur)
	add_child(camera)
	_point_vise = _centre_actuel()               # ... qui part de ce que l'écran montre déjà...
	camera.position = _point_vise
	camera.offset = CameraJeu.decalage_demi_pixel(camera)   # Aligne la vue sur un pixel entier si la taille est impaire.
	camera.make_current()                        # ... et devient la caméra active.


# Un rectangle de couleur qui couvre tout l'écran (sur la couche demandée, par défaut celle du voile).
func _rectangle_plein_ecran(couleur: Color, couche: CanvasLayer = null) -> ColorRect:
	var r := ColorRect.new()                     # Un rectangle...
	r.color = couleur                            # ... de cette couleur...
	r.set_anchors_preset(Control.PRESET_FULL_RECT)   # ... qui couvre tout l'écran...
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE     # ... sans bloquer la souris.
	(couche if couche != null else couche_voile).add_child(r)   # Placé sur la couche choisie.
	return r


# Un rectangle noir pour une bande de cinéma (sur couche_bandes).
func _creer_bande(haut: float, bas: float) -> ColorRect:
	var r := ColorRect.new()                     # Un rectangle noir...
	r.color = Color.BLACK                        # ... opaque...
	r.anchor_left = 0.0                          # ... sur toute la largeur...
	r.anchor_right = 1.0
	r.anchor_top = haut                          # ... à la hauteur demandée...
	r.anchor_bottom = bas
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE # ... sans bloquer la souris.
	couche_bandes.add_child(r)
	return r


# La vignette d'ombre avec halo doux autour de la cible de la caméra.
func _creer_vignette() -> ColorRect:
	var r := ColorRect.new()                     # Un rectangle plein écran...
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false                            # ... caché tant que force == 0.
	var shader := Shader.new()                   # Petit shader de vignette radiale autour du centre.
	shader.code = "shader_type canvas_item;\nuniform float force : hint_range(0.0, 1.0) = 0.0;\nuniform vec2 centre = vec2(0.5, 0.5);\nvoid fragment() {\n\tvec2 d = UV - centre;\n\td.x *= 1.7777;\n\tfloat halo = smoothstep(0.18, 0.65, length(d));\n\tCOLOR = vec4(0.0, 0.0, 0.0, halo * force);\n}\n"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	r.material = mat
	couche_effets.add_child(r)
	return r


# Restaure la gestion automatique de la musique à la fin de la scène.
func _restaurer_musique() -> void:
	if not _musique_imposee:                     # La scène n'avait pas touché à la musique.
		return
	_musique_imposee = false                     # On rend la main à Sons...
	Sons.auto = _ancien_sons_auto
	if Sons.auto:                                # ... et on relance tout de suite la musique de la zone.
		Sons.actualiser()


# Après la dernière étape : tout revient à la normale, et le héros reprend la main.
func _rendre_la_main() -> void:
	if is_in_group("cinematiques"):              # (Plus de scène en cours pour BulleEmote et IconeSauvegarde.)
		remove_from_group("cinematiques")
	_restaurer_musique()                         # La musique de la zone revient.
	if _bandes_visibles:                         # Toujours enlever les bandes de cinéma à la fin.
		await _etape_bandes(false, 0.3)
	if ombre_vignette and ombre_vignette.visible:   # Enlève la vignette d'ombre.
		await _etape_ombre(0.0, 0.2)
	if effets:                                   # Le ciel de l'ouverture s'en va.
		effets.queue_free()
		effets = null
	texte.modulate.a = 0.0                       # Plus de texte...
	eclair.color.a = 0.0                         # ... ni de flash.
	if voile.color.a > 0.0:                      # L'écran est resté noir : on revient doucement à l'image.
		await _etape_fondu("depuis_noir_doux", 0.4)
	if heros and is_instance_valid(heros) and heros.is_inside_tree():   # Le héros est bien là :
		var animation := create_tween().set_parallel()   # la caméra revient sur lui, au zoom normal, en même temps.
		_cible_suivie = null
		animation.tween_property(self, "_point_vise", _position_de(heros), 0.4).set_trans(Tween.TRANS_SINE)
		animation.tween_property(camera, "zoom", Vector2.ONE * Reglages.facteur_camera(), 0.4).set_trans(Tween.TRANS_SINE)
		await animation.finished
		heros.camera.make_current()              # La caméra du héros reprend...
		heros.camera.reset_physics_interpolation()   # ... sans glisser depuis son ancienne place.
	for p in _figes:                             # Les villageois reprennent leur vie.
		if is_instance_valid(p):
			p.pas_imposes.clear()                # (Plus de pas imposés...)
			p.fin_de_discussion()                # (... il repart après une petite pause.)
	_figes.clear()
	Horloge.en_pause = _horloge_en_pause         # L'heure repart (si elle tournait avant).
	if monde:
		monde.en_scene = false                   # Le héros peut de nouveau bouger.
		monde.nom_du_lieu.visible = true         # (Le nom du lieu pourra de nouveau s'afficher.)
	couche_effets.queue_free()                   # On range tout ce que la scène avait créé.
	couche_bandes.queue_free()
	couche_voile.queue_free()
	camera.queue_free()
	if _dialogue_local:
		_dialogue_local.queue_free()


# ================================================================== LA CAMÉRA

# À chaque image : la caméra suit sa cible, reste dans la carte, et tremble s'il le faut.
func _process(delta: float) -> void:
	if camera == null or not is_instance_valid(camera):   # Pas (ou plus) de scène : rien à faire.
		return
	if _cible_suivie and is_instance_valid(_cible_suivie):
		_point_vise = _cible_suivie.global_position + DECALAGE_TETE   # Elle colle au personnage suivi.
	var p := _dans_la_carte(_point_vise, camera.zoom.x)              # Sans montrer le dehors de la carte.
	var e := Reglages.echelle_interface() * camera.zoom.x             # Pixels d'écran par pixel du jeu.
	camera.position = (p * e).round() / e                             # Arrondi au pixel de l'écran (pas de tremblote).
	_maj_centre_vignette()                                            # Garde le halo centré sur la cible.
	_trembler(delta)                                                  # Et le tremblement, s'il y en a un.


# Garde le halo de la vignette centré sur la cible de la caméra.
func _maj_centre_vignette() -> void:
	if ombre_vignette == null or not ombre_vignette.visible:          # Pas d'ombre active : rien à faire.
		return
	var mat := ombre_vignette.material as ShaderMaterial
	if mat == null or get_viewport() == null:
		return
	var taille_vue := get_viewport().get_visible_rect().size          # Taille visible de l'écran.
	if taille_vue.x <= 0.0 or taille_vue.y <= 0.0:
		return
	var centre_cam := camera.get_screen_center_position()             # Centre réel de la caméra (même près des bords).
	var uv := ((_point_vise - centre_cam) * camera.zoom) / taille_vue + Vector2(0.5, 0.5)
	mat.set_shader_parameter("centre", uv)


# Le point le plus proche de "p" que la caméra peut montrer sans sortir de la carte (comme la caméra du héros).
func _dans_la_carte(p: Vector2, zoom: float) -> Vector2:
	if heros == null or not is_instance_valid(heros) or heros.camera == null:   # Pas de héros : pas de limites connues.
		return p
	var c := heros.camera                                             # Les bords de la carte sont réglés sur sa caméra.
	var demi := get_viewport().get_visible_rect().size / zoom / 2.0   # La moitié de ce que l'écran montre.
	# En largeur : si la carte est plus large que l'écran, on reste dedans ; sinon on centre la carte.
	var x := clampf(p.x, c.limit_left + demi.x, c.limit_right - demi.x) if c.limit_right - c.limit_left > demi.x * 2.0 else (c.limit_left + c.limit_right) / 2.0
	# Pareil en hauteur.
	var y := clampf(p.y, c.limit_top + demi.y, c.limit_bottom - demi.y) if c.limit_bottom - c.limit_top > demi.y * 2.0 else (c.limit_top + c.limit_bottom) / 2.0
	return Vector2(x, y)


# Ce que l'écran montre maintenant (le centre), pour que la caméra de la scène parte du même endroit.
func _centre_actuel() -> Vector2:
	var actuelle := get_viewport().get_camera_2d()                    # La caméra active (celle du héros, d'habitude).
	if actuelle and actuelle != camera:
		return actuelle.get_screen_center_position()                  # Le centre de ce qu'elle montre.
	return heros.global_position if heros else Vector2.ZERO          # Sinon : le héros.


# Le tremblement : la caméra (et le ciel) sautent de quelques pixels, de moins en moins fort.
func _trembler(delta: float) -> void:
	var decalage := CameraJeu.decalage_demi_pixel(camera)   # Demi-pixel de base si la vue est impaire.
	if _secousse_reste <= 0.0:                   # Pas (ou plus) de tremblement : tout reste en place.
		camera.offset = decalage
		couche_effets.offset = Vector2.ZERO
		return
	_secousse_reste -= delta                     # Le temps passe...
	_secousse_prochaine -= delta
	if _secousse_prochaine > 0.0:                # On change de position environ 25 fois par seconde.
		return
	_secousse_prochaine = 0.04
	var force := roundf(_secousse_force * clampf(_secousse_reste / _secousse_duree, 0.0, 1.0) + 0.49)   # Elle diminue jusqu'à la fin.
	var saut := Vector2(randf_range(-force, force), randf_range(-force, force)).round()   # Des pixels entiers.
	camera.offset = decalage + saut              # La carte saute tout en gardant le demi-pixel d'alignement.
	couche_effets.offset = saut * camera.zoom    # ... et le ciel aussi (à l'échelle de l'écran).


# Où se trouve une cible : une case, une position en pixels, un personnage (ou son nom).
func _position_de(cible: Variant) -> Vector2:
	if cible is Vector2i:
		return Personnage.centre(cible)                     # Une case : son centre.
	if cible is Vector2:
		return cible                                        # Déjà des pixels.
	var noeud := _qui(cible)                                # Un personnage :
	return noeud.global_position + DECALAGE_TETE if noeud else _point_vise   # le milieu de son corps.


# ================================================================== LES ÉTAPES

# ["attendre", secondes] : on ne fait rien pendant ce temps.
func _etape_attendre(secondes: float) -> void:
	if not is_inside_tree():                                # Hors de l'arbre (ex : fermeture du jeu) : on n'attend pas.
		return
	await get_tree().create_timer(secondes).timeout


# ["camera_vers", cible, durée] : la caméra glisse en douceur jusqu'à la cible.
func _etape_camera_vers(cible: Variant, duree := 1.0) -> void:
	_cible_suivie = null                                    # Elle arrête de suivre qui que ce soit...
	var but := _position_de(cible)                          # La destination.
	if duree <= 0.0:                                        # Durée 0 : déplacement immédiat.
		_point_vise = but
		return
	var animation := create_tween()
	# ... et glisse (en partant de ce que l'écran montre vraiment, même près d'un bord de la carte).
	animation.tween_property(self, "_point_vise", but, duree).from(_dans_la_carte(_point_vise, camera.zoom.x)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await animation.finished


# ["camera_suivre", personnage, durée] : glisse en douceur vers lui s'il est loin, puis le suit à chaque image.
func _etape_camera_suivre(cible: Variant, duree := 0.5) -> void:
	var noeud := _qui(cible)                                # Le personnage à suivre.
	if noeud == null:                                       # Introuvable : on arrête de suivre.
		_cible_suivie = null
		return
	if duree > 0.0 and _dans_la_carte(_point_vise, camera.zoom.x).distance_to(_dans_la_carte(_position_de(noeud), camera.zoom.x)) > 2.0:   # Trop loin :
		await _etape_camera_vers(noeud, duree)              # on glisse d'abord en douceur jusqu'à lui...
	_cible_suivie = noeud                                   # ... puis la caméra le suit à chaque image.


# ["camera_heros", durée] : retour sur le héros, puis la caméra le suit.
func _etape_camera_heros(duree := 0.6) -> void:
	await _etape_camera_vers(heros, duree)                  # Elle revient sur le héros...
	_cible_suivie = heros                                   # ... et le suit.


# ["zoom", facteur, durée] : la caméra s'approche (facteur > 1) ou recule (1 = le zoom choisi par le joueur).
func _etape_zoom(facteur: float, duree := 0.5) -> void:
	facteur *= Reglages.facteur_camera()                    # On part du zoom de ses réglages.
	if duree <= 0.0:                                        # Durée 0 : zoom immédiat.
		camera.zoom = Vector2(facteur, facteur)
		return
	var animation := create_tween()
	animation.tween_property(camera, "zoom", Vector2(facteur, facteur), duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await animation.finished


# ["tremblement", force, durée] : l'écran tremble (voir _trembler), de moins en moins fort.
func _etape_tremblement(force := 2.0, duree := 0.5) -> void:
	_secousse_force = force                                 # La force de départ (pixels)...
	_secousse_duree = duree                                 # ... la durée totale...
	_secousse_reste = duree                                 # ... tout reste à faire...
	_secousse_prochaine = 0.0                               # ... et le premier saut tout de suite.
	await get_tree().create_timer(duree).timeout


# ["deplacer", personnage, cases, vitesse] : il marche case par case jusqu'à chaque case de la liste, dans l'ordre.
func _etape_deplacer(qui: Variant, cases: Variant, vitesse := 0.0) -> void:
	var p := _qui(qui)                                      # Le personnage.
	if p == null:
		return
	_figer(p)                                               # (Un villageois arrête de vivre sa vie.)
	while p.en_mouvement:                                   # S'il finissait un pas : on attend qu'il soit sur sa case.
		await get_tree().process_frame
	var ancienne_vitesse := p.vitesse                       # Sa vitesse habituelle (rendue à la fin).
	if vitesse > 0.0:
		p.vitesse = vitesse                                 # La vitesse demandée par la scène.
	p.pas_imposes.assign(_pas_vers(p.case, cases if cases is Array else [cases]))   # La liste des pas à faire.
	var bloque := 0.0                                       # Depuis combien de temps il attend devant un obstacle.
	while true:
		if not p.en_mouvement:                              # Entre deux pas (normalement, il enchaîne sans s'arrêter) :
			if p.pas_imposes.is_empty():
				break                                       #   arrivé !
			if p._pas_impose():                             #   le pas suivant commence ;
				bloque = 0.0
			else:                                           #   quelqu'un barre la route : il attend un peu...
				bloque += get_process_delta_time()
				if bloque > attente_max_bloque:             #   ... trop longtemps : il abandonne ce trajet.
					push_warning("Cinématique : %s est bloqué, il n'arrive pas à destination." % p.name)
					p.pas_imposes.clear()
					break
		await get_tree().process_frame                      # (On regarde de nouveau à l'image suivante.)
	p.vitesse = ancienne_vitesse                            # Il retrouve sa vitesse habituelle.


# Les pas (haut, bas, gauche, droite) pour aller d'une case à chaque case de la liste : d'abord en largeur, puis en hauteur.
func _pas_vers(depart: Vector2i, cases: Array) -> Array[Vector2i]:
	var pas: Array[Vector2i] = []                           # La liste des pas.
	var ici := depart                                       # Où il en est (en pensée).
	for but in cases:                                       # Pour chaque case à atteindre :
		while ici.x != but.x:                               #   d'abord vers la gauche ou la droite...
			var d := Vector2i(signi(but.x - ici.x), 0)
			pas.append(d)
			ici += d
		while ici.y != but.y:                               #   ... puis vers le haut ou le bas.
			var d := Vector2i(0, signi(but.y - ici.y))
			pas.append(d)
			ici += d
	return pas


# ["tourner", personnage, direction] : il se tourne (vers une direction ou vers un autre personnage).
func _etape_tourner(qui: Variant, direction: Variant) -> void:
	var p := _qui(qui)                                      # Le personnage.
	if p == null:
		return
	_figer(p)
	while p.en_mouvement:                                   # On attend la fin de son pas.
		await get_tree().process_frame
	var d := Vector2i.ZERO                                  # La direction choisie :
	if direction is Vector2i:
		d = direction                                       #   donnée directement ;
	elif direction is String and DIRECTIONS.has(direction):
		d = DIRECTIONS[direction]                           #   un mot ("haut"...) ;
	else:                                                   #   un autre personnage : il se tourne vers lui.
		var autre := _qui(direction)
		if autre:
			var vers := autre.case - p.case                 # La direction de l'autre...
			d = Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))   # ... réduite à haut/bas/gauche/droite.
	if d != Vector2i.ZERO:
		p.regard = d                                        # Il regarde par là...
		p.apparence.arreter(d)                              # ... debout, tourné dans ce sens.


# ["emote", personnage, symbole, durée] : une bulle « ! », « ? », « ... » ou « ♥ » au-dessus de sa tête.
func _etape_emote(qui: Variant, symbole: String, duree := 1.0) -> void:
	var p := _qui(qui)
	if p == null:
		return
	_figer(p)
	var bulle := BulleEmote.new(symbole)                    # La bulle...
	p.add_child(bulle)                                      # ... accrochée au personnage (elle le suit s'il bouge)...
	await bulle.jouer(duree)                                # ... apparaît, reste, disparaît.


# ["dire", nom, lignes] : la boîte de dialogue ; la scène attend que le joueur ait tout lu (touche E).
func _etape_dire(nom: String, lignes: Variant) -> void:
	var boite := _boite_dialogue()
	boite.ouvrir(lignes if lignes is Array else [lignes], nom)   # (Une seule ligne peut être donnée sans crochets.)
	await boite.fini                                        # Signal envoyé quand la dernière réplique est fermée.


# La boîte de dialogue du jeu (ou une à nous, s'il n'y a pas de monde).
func _boite_dialogue() -> BoiteDialogue:
	if monde and monde.dialogue:
		return monde.dialogue                               # Celle du jeu.
	if _dialogue_local == null:                             # Sinon, on en crée une (une seule fois).
		_dialogue_local = BoiteDialogue.new()
		add_child(_dialogue_local)
	return _dialogue_local


# ["fondu", "vers_noir" ou "depuis_noir", durée] : l'écran devient noir, ou revient du noir.
func _etape_fondu(sens: String, duree := 1.0) -> void:
	if sens == "depuis_noir":
		voile.color.a = 1.0                                 # « Depuis le noir » : on part d'un écran noir.
	var opacite := 1.0 if sens == "vers_noir" else 0.0     # Où on va : noir (1) ou transparent (0).
	if duree <= 0.0:
		voile.color.a = opacite                             # Durée 0 : tout de suite.
		return
	var animation := create_tween()
	animation.tween_property(voile, "color:a", opacite, duree)   # Sinon : petit à petit.
	await animation.finished


# ["flash", couleur, durée] : l'écran se remplit d'un coup de couleur, puis elle s'efface.
func _etape_flash(couleur := Color.WHITE, duree := 0.4) -> void:
	eclair.color = couleur                                  # Garde la transparence voulue par la couleur.
	var animation := create_tween()
	animation.tween_property(eclair, "color:a", 0.0, duree).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)   # ... puis elle s'efface.
	await animation.finished


# ["texte_ecran", texte, durée] : un texte au milieu de l'écran, lettre par lettre, qui s'efface à la fin.
func _etape_texte_ecran(contenu: String, duree := 3.0) -> void:
	texte.text = contenu
	texte.visible_ratio = 0.0                               # Les lettres apparaissent une à une...
	texte.modulate.a = 1.0
	var animation := create_tween()
	animation.tween_property(texte, "visible_ratio", 1.0, minf(contenu.length() * 0.06, duree * 0.4))
	animation.tween_interval(maxf(duree * 0.45, 0.1))       # ... le texte reste...
	animation.tween_property(texte, "modulate:a", 0.0, duree * 0.25)   # ... puis s'efface.
	await animation.finished


# ["ciel_nocturne", durée] : le ciel de nuit plein écran (il cache la carte), en douceur si durée > 0.
func _etape_ciel_nocturne(duree := 0.0) -> void:
	if effets == null:                                      # (S'il n'est pas déjà là.)
		effets = EffetsCiel.new()
		couche_effets.add_child(effets)
	if duree > 0.0:                                         # Il apparaît en douceur...
		effets.modulate.a = 0.0
		var animation := create_tween()
		animation.tween_property(effets, "modulate:a", 1.0, duree)
		await animation.finished


# ["ciel_se_fend", durée] : la fissure court d'un bout à l'autre du ciel, puis s'ouvre.
func _etape_ciel_se_fend(duree := 2.5) -> void:
	await _etape_ciel_nocturne()                            # (Le ciel, s'il n'est pas déjà là.)
	var animation := create_tween()
	animation.tween_property(effets, "ouverture", 1.0, duree)   # "ouverture" va de 0 à 1 (voir effets_ciel.gd).
	await animation.finished


# ["sept_lumieres", durée] : les sept lumières jaillissent de la fissure, éclatent et tombent.
func _etape_sept_lumieres(duree := 3.0) -> void:
	await _etape_ciel_nocturne()                            # (Le ciel, s'il n'est pas déjà là.)
	effets.lancer_lumieres()                                # Elles partent...
	await get_tree().create_timer(duree).timeout            # ... et on les regarde pendant ce temps.


# ["fin_effets", durée] : le ciel et ses effets s'en vont (en douceur si durée > 0).
func _etape_fin_effets(duree := 0.0) -> void:
	if effets == null:                                      # Rien à enlever.
		return
	if duree > 0.0:                                         # Il s'efface petit à petit...
		var animation := create_tween()
		animation.tween_property(effets, "modulate:a", 0.0, duree)
		await animation.finished
	effets.queue_free()                                     # ... puis disparaît.
	effets = null


# ["ensemble", [étapes]] : plusieurs étapes EN MÊME TEMPS ; on attend que la dernière soit finie.
func _etape_ensemble(etapes: Array) -> void:
	var restantes := [etapes.size()]                        # Combien ne sont pas encore finies (dans un tableau : partagé).
	for etape in etapes:
		_jouer_en_parallele(etape, restantes)               # Lancées toutes en même temps (sans await).
	while restantes[0] > 0:                                 # On attend la dernière.
		await get_tree().process_frame


# Joue une étape de « ensemble », puis compte une étape finie de plus.
func _jouer_en_parallele(etape: Array, restantes: Array) -> void:
	await _jouer_etape(etape)
	restantes[0] -= 1


# ["appeler", fonction] : n'importe quel code (ex : func(): Horloge.regler(7.0)).
func _etape_appeler(fonction: Callable) -> void:
	await fonction.call()                                   # (Si la fonction attend quelque chose, on l'attend aussi.)


# ["son", nom, volume, hauteur] : joue un effet sonore sans bloquer la suite de la scène.
func _etape_son(nom: String, volume := 1.0, hauteur := 1.0) -> void:
	Sons.jouer_effet(nom, volume, hauteur)                  # Joue l'effet demandé immédiatement.


# ["musique", fichier, fondu] : joue une musique ("" = silence) ; la musique de zone ne revient qu'à la fin.
func _etape_musique(fichier: String, fondu := 1.5) -> void:
	if not _musique_imposee:                                # Première fois : on retient l'état automatique...
		_ancien_sons_auto = Sons.auto
		_musique_imposee = true
	Sons.auto = false                                       # ... et on empêche la zone de reprendre le dessus.
	Sons.jouer_musique(fichier, fondu)                      # Lance le morceau en fondu.


# ["bandes", montrer, duree] : deux bandes noires (11 % haut et bas) qui entrent ou sortent en glissant.
func _etape_bandes(montrer: bool, duree := 0.6) -> void:
	_bandes_visibles = montrer                              # Retient l'état pour le nettoyage final.
	var haut_t := 0.0 if montrer else -HAUTEUR_BANDE        # Ancres cibles de la bande du haut.
	var haut_b := HAUTEUR_BANDE if montrer else 0.0
	var bas_t := 1.0 - HAUTEUR_BANDE if montrer else 1.0    # Ancres cibles de la bande du bas.
	var bas_b := 1.0 if montrer else 1.0 + HAUTEUR_BANDE
	if duree <= 0.0:                                        # Durée 0 : placement immédiat.
		bande_haut.anchor_top = haut_t
		bande_haut.anchor_bottom = haut_b
		bande_bas.anchor_top = bas_t
		bande_bas.anchor_bottom = bas_b
		return
	var anim := create_tween().set_parallel()               # Les deux bandes glissent ensemble en douceur.
	anim.tween_property(bande_haut, "anchor_top", haut_t, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	anim.tween_property(bande_haut, "anchor_bottom", haut_b, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	anim.tween_property(bande_bas, "anchor_top", bas_t, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	anim.tween_property(bande_bas, "anchor_bottom", bas_b, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await anim.finished


# ["ombre", force, duree] : assombrit l'écran sauf un halo doux autour de la cible de la caméra.
func _etape_ombre(force: float, duree := 0.5) -> void:
	force = clampf(force, 0.0, 1.0)                         # Force bornée entre 0 et 1.
	var depart := _ombre_force                              # Valeur de départ pour l'interpolation.
	_ombre_force = force
	var mat := ombre_vignette.material as ShaderMaterial
	if duree <= 0.0:                                        # Durée 0 : immédiat.
		mat.set_shader_parameter("force", force)
		ombre_vignette.visible = force > 0.0
		return
	ombre_vignette.visible = true                           # Visible pendant la transition.
	_maj_centre_vignette()
	var anim := create_tween()
	anim.tween_method(func(v: float): mat.set_shader_parameter("force", v), depart, force, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await anim.finished
	if force <= 0.0:                                        # Complètement effacée : on la cache.
		ombre_vignette.visible = false


# ["animer", qui, fonction, duree] : appelle la fonction (Callable) et attend "duree".
func _etape_animer(qui: Variant, fonction: Callable, duree := 0.0) -> void:
	if fonction.is_valid():                                 # Si la fonction est valide :
		var p := _qui(qui) if qui != null else null         #   on cherche le personnage...
		if fonction.get_argument_count() > 0 and p != null: #   ... et on le passe si elle attend un paramètre.
			fonction.call(p)
		else:
			fonction.call()
	if duree > 0.0:                                         # On attend la durée demandée.
		await get_tree().create_timer(duree).timeout


# ["gros_plan", qui, duree, options] : bandeau manga avec le visage (x6) ou les yeux (x9) en pixels nets.
func _etape_gros_plan(qui: Variant, duree := 1.5, options := {}) -> void:
	var p := _qui(qui)                                      # Le personnage à montrer en gros plan.
	if p == null or p.apparence == null:                    # Introuvable ou sans apparence : on passe.
		return
	var yeux_seulement := bool(options.get("yeux", false))  # Vrai = cadré uniquement sur les yeux.
	var ligne := _ligne_regard(options.get("regard", "face"))   # Ligne LPC (face ou côté).
	var taille_vue := get_viewport().get_visible_rect().size if get_viewport() else Vector2(640, 360)
	var largeur := taille_vue.x if taille_vue.x > 0.0 else 640.0
	var hauteur := 72.0 if yeux_seulement else 128.0        # Bandeau plus serré pour les yeux seuls.
	var haut_y := (taille_vue.y - hauteur) * 0.5            # Centre le bandeau verticalement dans la fenêtre.
	var bandeau := Control.new()                            # Le bandeau découpé qui traverse l'écran.
	bandeau.clip_contents = true
	bandeau.anchor_top = 0.0                                # Ancres fixes : la position en Y reste centrée.
	bandeau.anchor_bottom = 0.0
	bandeau.offset_top = haut_y
	bandeau.offset_bottom = haut_y + hauteur
	bandeau.size = Vector2(largeur, hauteur)
	bandeau.position = Vector2(-largeur, haut_y)
	bandeau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche_bandes.add_child(bandeau)
	_remplir_fond_manga(bandeau, largeur, hauteur)          # Fond sombre dégradé + fines lignes de vitesse.
	var echelle := 9.0 if yeux_seulement else 6.0           # Yeux agrandis davantage (x9), visage entier en x6.
	var portrait := Node2D.new()                            # Conteneur des calques LPC agrandis en pixels nets.
	portrait.scale = Vector2(echelle, echelle)              # Zoom net sans flou.
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var decalage_y := 4.5 if yeux_seulement else 6.0        # Place les yeux au milieu du bandeau (ou tout le visage).
	portrait.position = Vector2(largeur / 2.0, hauteur / 2.0 + decalage_y * echelle)
	bandeau.add_child(portrait)
	for calque in p.apparence.calques:                      # Copie tous les vrais calques LPC visibles.
		if not is_instance_valid(calque) or not calque.visible or calque.texture == null:
			continue
		var c := Sprite2D.new()
		c.texture = calque.texture
		c.hframes = calque.hframes
		c.vframes = calque.vframes
		c.material = calque.material
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.frame_coords = Vector2i(0, mini(ligne, calque.vframes - 1))
		portrait.add_child(c)
	var t_entree := minf(0.22, duree * 0.25)                # Durée d'entrée...
	var t_sortie := minf(0.22, duree * 0.25)                # ... et de sortie.
	var t_reste := maxf(0.0, duree - t_entree - t_sortie)   # Temps d'arrêt au centre.
	var anim := create_tween()
	anim.tween_property(bandeau, "position:x", 0.0, t_entree).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if t_reste > 0.0:
		anim.tween_interval(t_reste)
	anim.tween_property(bandeau, "position:x", largeur, t_sortie).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await anim.finished
	if is_instance_valid(bandeau):                          # Nettoyage du bandeau après sortie.
		bandeau.queue_free()


# Ligne de planche LPC correspondant à un mot ou une direction ("face", "gauche", "droite", "cote"...).
func _ligne_regard(regard: Variant) -> int:
	if regard is Vector2i:
		return Apparence.LIGNE_SELON_DIRECTION.get(regard, 2)
	match str(regard).to_lower():
		"haut", "dos":
			return 0
		"gauche":
			return 1
		"droite", "cote", "côté":
			return 3
		_:
			return 2                                        # Par défaut : de face.


# Dessine le fond sombre dégradé et les fines lignes de vitesse du bandeau manga.
func _remplir_fond_manga(bandeau: Control, largeur: float, hauteur: float) -> void:
	var degrade := Gradient.new()                           # Dégradé sombre bleu-violet nuit.
	degrade.colors = PackedColorArray([Color(0.04, 0.03, 0.08, 0.94), Color(0.14, 0.1, 0.24, 0.96), Color(0.04, 0.03, 0.08, 0.94)])
	degrade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = degrade
	tex.width = 64
	tex.height = 64
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	var fond := TextureRect.new()
	fond.texture = tex
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.size = Vector2(largeur, hauteur)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bandeau.add_child(fond)
	var lignes := Control.new()                             # Fines lignes de vitesse horizontales et bordures.
	lignes.size = Vector2(largeur, hauteur)
	lignes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lignes.draw.connect(func():
		lignes.draw_line(Vector2(0, 1), Vector2(largeur, 1), Color(0.95, 0.92, 1.0, 0.85), 2.0)
		lignes.draw_line(Vector2(0, hauteur - 1), Vector2(largeur, hauteur - 1), Color(0.95, 0.92, 1.0, 0.85), 2.0)
		for i in 14:                                        # 14 fines lignes de vitesse réparties sur la hauteur.
			var y := (float(i) + 0.5) * (hauteur / 14.0)
			var x1 := fmod(float(i * 97), largeur * 0.4)
			var long_l := 90.0 + fmod(float(i * 53), 180.0)
			var alpha := 0.15 + fmod(float(i * 19), 0.25)
			lignes.draw_line(Vector2(x1, y), Vector2(minf(largeur, x1 + long_l), y), Color(0.9, 0.94, 1.0, alpha), 1.0)
			var x2 := fmod(float(i * 131 + 260), largeur * 0.85)
			lignes.draw_line(Vector2(x2, y + 1.0), Vector2(minf(largeur, x2 + long_l * 0.7), y + 1.0), Color(0.85, 0.9, 1.0, alpha * 0.8), 1.0)
	)
	bandeau.add_child(lignes)


# ================================================================== OUTILS

# Retrouve un personnage : donné directement, par son nom dans la carte, ou "heros".
func _qui(x: Variant) -> Personnage:
	if x is Personnage:
		return x                                            # Donné directement.
	if x is String:
		if x == "heros":
			return heros                                    # Le héros.
		var zone := monde.zone if monde else get_tree().get_first_node_in_group("zone") as Zone   # La carte actuelle...
		if zone:
			return zone.get_node_or_null(x) as Personnage   # ... où on le cherche par son nom.
	return null                                             # Introuvable.


# Un villageois qui joue dans la scène s'arrête de vivre sa vie (il ne part pas se promener au milieu).
func _figer(p: Personnage) -> void:
	if p is Pnj and not _figes.has(p):
		p.en_discussion = true                              # (Comme quand on lui parle : il ne décide plus rien.)
		p.chemin.clear()                                    # Il oublie où il allait.
		_figes.append(p)                                    # On le note (il reprendra sa vie à la fin).
