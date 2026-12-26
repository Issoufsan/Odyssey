# cocon.gd : le COCON de racines anciennes et de feuilles luminescentes où dort Sept.
# Généré en pixels nets par le code (aucune image externe), avec 4 états visuels :
#   0 = FERME     : racines entrelacées autour des feuilles lumineuses, lueur qui bat comme un cœur ;
#   1 = FISSURE   : des fêlures de lumière vive traversent l'écorce et les feuilles ;
#   2 = MI_OUVERT : les pétales supérieurs s'écartent et laissent voir Sept allongée dedans ;
#   3 = OUVERT    : éclos comme une fleur posée au sol derrière elle.

class_name Cocon                                          # Utilisable partout sous le nom "Cocon".
extends Node2D                                            # Élément 2D posé sur le sol de la crypte.

enum Etat { FERME = 0, FISSURE = 1, MI_OUVERT = 2, OUVERT = 3 }   # Les 4 étapes d'ouverture du cocon.

const LARGEUR := 120                                      # Largeur de la vignette (~3,75 cases pour un grand berceau).
const HAUTEUR := 88                                       # Hauteur de la vignette (~2,75 cases).
const CENTRE := Vector2i(60, 44)                          # Centre du cocon dans la vignette.
const TRAME := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]   # Trame de Bayer 4 x 4 pour halo net.

const C_CONTOUR := Color(0.10, 0.06, 0.05)                # Contour sombre des racines.
const C_RACINE_FONCE := Color(0.22, 0.14, 0.10)           # Écorce ancienne dans l'ombre.
const C_RACINE_MOYEN := Color(0.35, 0.23, 0.15)           # Écorce moyenne.
const C_RACINE_CLAIR := Color(0.49, 0.34, 0.22)           # Reflet chaud sur les racines.
const C_MOUSSE := Color(0.18, 0.36, 0.22)                 # Touches de mousse ancienne.
const C_FEUILLE_FONCE := Color(0.11, 0.40, 0.30)          # Feuillage profond.
const C_FEUILLE_VIVE := Color(0.24, 0.72, 0.56)           # Feuille luminescente.
const C_FEUILLE_ECLAT := Color(0.56, 0.96, 0.82)          # Nervure et bordure lumineuse.
const C_COEUR_LUEUR := Color(0.84, 1.0, 0.96)             # Fissure et cœur de lumière pure.
const C_SILHOUETTE := Color(0.76, 0.88, 0.94, 0.55)       # Reflet pâle devinant Sept endormie dedans.

var etat := Etat.FERME                                    # État courant du cocon.
var branches_restantes := 3                               # Nombre d'étapes de branches encore intactes (3 -> 2 -> 1 -> 0).
var images_etats: Array[ImageTexture] = []                # Les 4 images complètes (0..3), prêtes dès _ready().
var temps := 0.0                                          # Temps écoulé pour le battement de cœur et les spores.
var rythme_battement := 1.15                              # Battements par seconde (accélère avant l'éclosion).

var _fonds: Array[ImageTexture] = []                      # Partie arrière (sous Sept).
var _devants: Array[ImageTexture] = []                    # Partie avant (devant Sept quand fermé/fissuré).
var _devants_branches: Array[ImageTexture] = []           # Variantes avant du dôme selon branches_restantes (0..3).
var _sprite_fond: Sprite2D                                # Sprite posé sous les personnages.
var _sprite_devant: Sprite2D                              # Sprite posé devant Sept quand le cocon est clos.
var _sprite_lueur: Sprite2D                               # Halo pulsant en pixels nets (addition).
var _couche_particules: Node2D                            # Petites feuilles et lueurs qui flottent tout le temps.
var _particules: Array = []                               # Liste de particules : [pos, vit, phase, taille, est_feuille].
var _hasard := RandomNumberGenerator.new()                # Graine fixe pour un motif reproductible.


# Prépare les 4 textures pixel art, les sprites avant/arrière, la lueur et les particules flottantes.
func _ready() -> void:
	_hasard.seed = 77                                     # Graine fixe (liée à Sept).
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST    # Pixels nets sans aucun flou.
	_construire_textures()                                # Dessine les 4 états en pixel art.
	_creer_sprites()                                      # Monte les sprites arrière, lueur, avant et particules.
	_initialiser_particules()                             # Crée les petites feuilles et lueurs flottantes.
	definir_etat(etat, false)                             # Applique l'état initial sans à-coup.


# Fait battre la lueur comme un cœur et flotter les feuilles/spores lumineuses en continu.
func _process(delta: float) -> void:
	temps += delta                                        # Avance l'horloge locale.
	_animer_battement()                                   # Pulse la lueur douce façon battement cardiaque.
	_animer_particules(delta)                             # Déplace les feuilles et lueurs flottantes.


# Change l'état du cocon (0 = fermé, 1 = fissuré, 2 = à moitié ouvert, 3 = ouvert en fleur).
func definir_etat(nouvel_etat: int, anime := true) -> void:
	etat = clampi(nouvel_etat, Etat.FERME, Etat.OUVERT) as Etat   # Borne l'état entre 0 et 3.
	if etat == Etat.FERME:                                # Retour à l'état initial : toutes les branches sont intactes.
		branches_restantes = 3
	rythme_battement = 1.9 if etat == Etat.FISSURE else (1.45 if etat == Etat.MI_OUVERT else 1.1)   # Le cœur accélère à l'éveil.
	if _sprite_fond and etat < _fonds.size():             # Met à jour la couche arrière...
		_sprite_fond.texture = _fonds[etat]
	if _sprite_devant and etat < _devants.size():         # ... et la couche avant.
		if (etat == Etat.FERME or etat == Etat.FISSURE) and branches_restantes < _devants_branches.size():
			_sprite_devant.texture = _devants_branches[branches_restantes]
		else:
			_sprite_devant.texture = _devants[etat]
		_sprite_devant.visible = etat != Etat.OUVERT
	if anime and is_inside_tree():                        # Léger frémissement organique à chaque ouverture.
		var anim := create_tween()
		anim.tween_property(self, "scale", Vector2(1.06, 0.95), 0.12).set_trans(Tween.TRANS_SINE)
		anim.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_SINE)


# Casse les branches du cocon étape par étape (3 -> 2 -> 1 -> 0), avec tremblement et éclats de bois.
func frapper_branches(nouveau_niveau: int) -> void:
	branches_restantes = clampi(nouveau_niveau, 0, 3)     # Met à jour le palier de branches restantes.
	if _sprite_devant and branches_restantes < _devants_branches.size():
		_sprite_devant.texture = _devants_branches[branches_restantes]   # Affiche le dôme avec moins de branches.
		_sprite_devant.visible = true
	if branches_restantes <= 1 and etat == Etat.FERME:    # Dès les dernières branches, les fissures brillent.
		etat = Etat.FISSURE
		rythme_battement = 1.9
		if _sprite_fond and etat < _fonds.size():
			_sprite_fond.texture = _fonds[etat]
	eclats_bois()                                         # Projette des éclats de bois autour du cocon.
	trembler()                                            # Fait trembler le cocon sous le coup.


# Fait trembler brièvement le cocon sous l'impact d'un coup.
func trembler() -> void:
	if not is_inside_tree():
		return
	for spr in [_sprite_fond, _sprite_devant]:            # Secoue les deux couches sans déplacer la position du nœud.
		if spr == null:
			continue
		var anim := create_tween()
		anim.tween_property(spr, "position", Vector2(-2.0, 0.5), 0.04)
		anim.tween_property(spr, "position", Vector2(2.0, -0.5), 0.05)
		anim.tween_property(spr, "position", Vector2(-1.0, 0.0), 0.04)
		anim.tween_property(spr, "position", Vector2.ZERO, 0.04)


# Projette des éclats d'écorce et de bois quand le héros frappe les branches.
func eclats_bois() -> void:
	if not is_inside_tree():
		return
	for i in 8:                                           # 8 petits éclats de bois en pixels nets :
		var eclat := Node2D.new()
		eclat.z_index = 5
		eclat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var couleur := C_RACINE_CLAIR if i % 3 == 0 else (C_RACINE_MOYEN if i % 3 == 1 else C_RACINE_FONCE)
		eclat.draw.connect(func():
			eclat.draw_rect(Rect2(Vector2(-1, -1), Vector2(3, 1)), couleur)
			eclat.draw_rect(Rect2(Vector2(0, 0), Vector2(2, 1)), C_CONTOUR)
		)
		var ang := float(i) * TAU / 8.0 + _hasard.randf_range(-0.3, 0.3)
		var depart := Vector2(cos(ang) * 18.0 - 12.0, sin(ang) * 8.0 - 4.0)   # Part surtout du côté frappé.
		var arrivee := depart + Vector2(cos(ang) * _hasard.randf_range(16.0, 28.0), sin(ang) * _hasard.randf_range(10.0, 18.0) + 6.0)
		eclat.position = depart
		add_child(eclat)
		var anim := create_tween().set_parallel()
		anim.tween_property(eclat, "position", arrivee, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		anim.tween_property(eclat, "modulate:a", 0.0, 0.38).set_delay(0.14)
		anim.chain().tween_callback(eclat.queue_free)


# Calcule un double battement doux (boum-boum ... pause) pour la lueur du cocon.
func _animer_battement() -> void:
	if _sprite_lueur == null:                             # Sécurité si pas encore prêt.
		return
	var cycle := fmod(temps * rythme_battement, 1.0)      # Avancée dans un battement (0 à 1).
	var pic1 := exp(-pow((cycle - 0.16) * 11.0, 2.0))     # Premier battement (systole).
	var pic2 := exp(-pow((cycle - 0.34) * 13.0, 2.0)) * 0.72   # Second battement plus doux.
	var base := 0.22 if etat == Etat.OUVERT else (0.65 if etat == Etat.FISSURE else 0.38)
	var amp := 0.18 if etat == Etat.OUVERT else (0.48 if etat == Etat.FISSURE else 0.42)
	var intensite := clampf(base + (pic1 + pic2) * amp, 0.0, 1.0)
	_sprite_lueur.modulate = Color(0.55, 1.0, 0.88, intensite)   # Lueur émeraude-cyan douce.
	var echelle := 0.92 + (pic1 + pic2) * 0.14            # Le halo respire légèrement.
	_sprite_lueur.scale = Vector2(echelle, echelle)


# Déplace en boucle douce les petites feuilles et particules lumineuses autour du cocon.
func _animer_particules(delta: float) -> void:
	for p in _particules:                                 # Pour chaque particule flottante :
		p["pos"] += p["vit"] * delta                      #   monte et dérive doucement...
		p["pos"].x += sin(temps * 1.6 + float(p["phase"])) * 4.0 * delta   # ... en oscillant comme une feuille.
		if p["pos"].y < -38.0:                            #   Si elle monte trop haut :
			p["pos"].y = _hasard.randf_range(10.0, 26.0)  #     repart doucement depuis le bas du berceau.
			p["pos"].x = _hasard.randf_range(-46.0, 46.0)
	if _couche_particules:
		_couche_particules.queue_redraw()                 # Redessine les particules en pixels nets.


# Fait dériver doucement quelques feuilles autour du berceau quand le cocon s'ouvre (sans explosion).
func eclat_feuilles() -> void:
	for i in 8:                                           # 8 feuilles légères qui s'écartent doucement :
		var feuille := Node2D.new()
		feuille.z_index = 4
		feuille.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var est_claire := i % 2 == 0
		feuille.draw.connect(func():
			var c1 := C_FEUILLE_ECLAT if est_claire else C_FEUILLE_VIVE
			var c2 := C_COEUR_LUEUR if est_claire else C_FEUILLE_ECLAT
			feuille.draw_rect(Rect2(Vector2(-2, -1), Vector2(4, 2)), c1)
			feuille.draw_rect(Rect2(Vector2(-1, -2), Vector2(2, 1)), c2)
		)
		var ang := float(i) * TAU / 8.0 + _hasard.randf_range(-0.25, 0.25)
		var depart := Vector2(cos(ang) * 16.0, sin(ang) * 8.0 - 2.0)
		var arrivee := Vector2(cos(ang) * _hasard.randf_range(26.0, 38.0), sin(ang) * _hasard.randf_range(12.0, 20.0) - 6.0)
		feuille.position = depart
		add_child(feuille)
		var anim := create_tween().set_parallel()
		anim.tween_property(feuille, "position", arrivee, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		anim.tween_property(feuille, "modulate:a", 0.0, 0.75).set_delay(0.25)
		anim.chain().tween_callback(feuille.queue_free)


# Dessine les petites feuilles lumineuses et spores en carrés de 1 ou 2 pixels.
func _dessiner_particules() -> void:
	for p in _particules:                                 # Chaque particule :
		var alpha := 0.45 + 0.4 * sin(temps * 2.4 + float(p["phase"]))   # Scintillement doux.
		var pos: Vector2 = p["pos"].round()               # Toujours alignée sur un pixel entier.
		if p["feuille"]:                                  # Petite feuille luminescente (3 x 2 px) :
			_couche_particules.draw_rect(Rect2(pos, Vector2(2, 1)), Color(C_FEUILLE_ECLAT.r, C_FEUILLE_ECLAT.g, C_FEUILLE_ECLAT.b, alpha))
			_couche_particules.draw_rect(Rect2(pos + Vector2(1, 1), Vector2(2, 1)), Color(C_FEUILLE_VIVE.r, C_FEUILLE_VIVE.g, C_FEUILLE_VIVE.b, alpha * 0.9))
		else:                                             # Spore de lumière (1 ou 2 px) :
			var t := float(p["taille"])
			_couche_particules.draw_rect(Rect2(pos, Vector2(t, t)), Color(C_COEUR_LUEUR.r, C_COEUR_LUEUR.g, C_COEUR_LUEUR.b, alpha))


# Crée les nœuds d'affichage (fond sous Sept, devant au-dessus d'elle, lueur, particules).
func _creer_sprites() -> void:
	_sprite_fond = Sprite2D.new()                         # Dessiné au sol, derrière Sept et derrière elle à la fin.
	_sprite_fond.z_index = -5
	_sprite_fond.offset = Vector2(0, -4)
	_sprite_fond.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite_fond)

	_sprite_lueur = Sprite2D.new()                        # Halo tramé additif centré sur le cocon.
	_sprite_lueur.z_index = -4
	_sprite_lueur.offset = Vector2(0, -2)
	_sprite_lueur.texture = _creer_halo_texture(112, 80)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_sprite_lueur.material = mat
	_sprite_lueur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite_lueur)

	_sprite_devant = Sprite2D.new()                       # Partie avant du cocon (au-dessus de Sept tant qu'il est clos).
	_sprite_devant.z_index = 2
	_sprite_devant.offset = Vector2(0, -2)
	_sprite_devant.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite_devant)

	_couche_particules = Node2D.new()                     # Petites feuilles et spores toujours en mouvement.
	_couche_particules.z_index = 3
	_couche_particules.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_couche_particules.draw.connect(_dessiner_particules)
	add_child(_couche_particules)


# Crée une douzaine de feuilles et lueurs flottantes autour du cocon.
func _initialiser_particules() -> void:
	_particules.clear()
	for i in 18:                                          # 18 particules réparties autour du grand berceau :
		_particules.append({
			"pos": Vector2(_hasard.randf_range(-46.0, 46.0), _hasard.randf_range(-34.0, 24.0)),
			"vit": Vector2(_hasard.randf_range(-3.5, 3.5), _hasard.randf_range(-11.0, -5.0)),
			"phase": _hasard.randf_range(0.0, TAU),
			"taille": 1 if i % 3 != 0 else 2,
			"feuille": i % 4 == 0,                        # Un quart sont de minuscules feuilles lumineuses.
		})


# Génère les 4 états en images pixel art séparées (fond + devant) et combinées (images_etats).
func _construire_textures() -> void:
	_fonds.clear()
	_devants.clear()
	_devants_branches.clear()
	images_etats.clear()
	for b in 4:                                           # Prépare les 4 paliers de branches (0 = toutes cassées .. 3 = intactes).
		var img_b := Image.create(LARGEUR, HAUTEUR, false, Image.FORMAT_RGBA8)
		_dessiner_dome_ferme(img_b, b <= 1, b)
		_devants_branches.append(ImageTexture.create_from_image(img_b))
	for e in 4:                                           # Pour chaque état (0..3) :
		var img_fond := Image.create(LARGEUR, HAUTEUR, false, Image.FORMAT_RGBA8)
		var img_devant := Image.create(LARGEUR, HAUTEUR, false, Image.FORMAT_RGBA8)
		_dessiner_etat(e, img_fond, img_devant)           #   dessine les pixels nets de cet état.
		_fonds.append(ImageTexture.create_from_image(img_fond))
		_devants.append(ImageTexture.create_from_image(img_devant))
		var img_complete := img_fond.duplicate() as Image #   Combine fond + devant pour exposition publique.
		img_complete.blend_rect(img_devant, Rect2i(0, 0, LARGEUR, HAUTEUR), Vector2i.ZERO)
		images_etats.append(ImageTexture.create_from_image(img_complete))


# Dessine un état donné du cocon dans ses deux calques pixel art (fond et devant).
func _dessiner_etat(e: int, fond: Image, devant: Image) -> void:
	_dessiner_ombre_sol(fond)                             # Ombre douce et lit de mousse sur la pierre.
	match e:
		Etat.FERME:
			_dessiner_base_berceau(fond, false)           # Base de racines au sol.
			_dessiner_dome_ferme(devant, false)           # Dôme tressé avec fente devinant Sept.
		Etat.FISSURE:
			_dessiner_base_berceau(fond, true)            # Base de racines éclairée.
			_dessiner_dome_ferme(devant, true)            # Dôme fendu de raies de lumière.
		Etat.MI_OUVERT:
			_dessiner_fleur_ouverte(fond, false)          # Pétales à demi déployés derrière Sept.
			_dessiner_rebord_avant(devant)                # Bas des racines devant ses pieds seulement.
		Etat.OUVERT:
			_dessiner_fleur_ouverte(fond, true)           # Fleur grand ouverte posée au sol derrière elle.


# Pose l'ombre au sol et les premières radicelles autour du grand berceau (3 x 2 cases).
func _dessiner_ombre_sol(img: Image) -> void:
	_ellipse_pleine(img, CENTRE + Vector2i(0, 10), 48, 22, Color(0.05, 0.08, 0.09, 0.55))
	for a in 12:                                          # Petites racines rampantes tout autour du berceau.
		var ang := float(a) * TAU / 12.0 + 0.18
		var p1 := Vector2(CENTRE) + Vector2(cos(ang) * 34.0, sin(ang) * 16.0 + 6.0)
		var p2 := Vector2(CENTRE) + Vector2(cos(ang) * 49.0, sin(ang) * 23.0 + 8.0)
		_racine_epaisse(img, Vector2i(p1.round()), Vector2i(p2.round()), 1)


# Dessine le socle arrière du cocon fermé ou fissuré.
func _dessiner_base_berceau(img: Image, lumineux: bool) -> void:
	_ellipse_pleine(img, CENTRE + Vector2i(0, 5), 42, 22, C_RACINE_FONCE)
	_ellipse_pleine(img, CENTRE, 37, 18, C_FEUILLE_VIVE if lumineux else C_FEUILLE_FONCE)


# Dessine le dôme allongé fermé de feuilles luminescentes cerclées de racines (avec fentes si fissuré).
func _dessiner_dome_ferme(img: Image, fissure: bool, niveau_branches := 3) -> void:
	var c := CENTRE + Vector2i(0, -2)
	# Corps de feuilles luminescentes en grand berceau horizontal (environ 3 cases x 2 cases).
	for y in range(c.y - 26, c.y + 27):
		for x in range(c.x - 45, c.x + 46):
			var dx := float(x - c.x) / 43.0
			var dy := float(y - c.y) / 24.0
			var d := dx * dx + dy * dy
			if d > 1.0:
				continue
			if d > 0.87:
				_poser_pixel(img, x, y, C_CONTOUR)
			elif d > 0.68:
				_poser_pixel(img, x, y, C_FEUILLE_FONCE)
			elif d > 0.36:
				_poser_pixel(img, x, y, C_FEUILLE_VIVE)
			else:
				_poser_pixel(img, x, y, C_FEUILLE_ECLAT if fissure else C_FEUILLE_VIVE)
	# Reflet pâle allongé au cœur pour deviner la silhouette endormie de Sept en travers.
	_ellipse_pleine(img, c + Vector2i(0, -2), 20, 7, C_SILHOUETTE)
	# Nervures lumineuses le long du berceau.
	for nx in range(-28, 29, 9):
		_ligne(img, c + Vector2i(nx, 0), c + Vector2i(nx - 4, -14), C_FEUILLE_ECLAT)
		_ligne(img, c + Vector2i(nx, 0), c + Vector2i(nx - 4, 14), C_FEUILLE_ECLAT)
	# Racines anciennes entrelacées autour du berceau (disparaissent en 3 temps sous les coups).
	if niveau_branches >= 3:
		_racine_epaisse(img, c + Vector2i(-36, 12), c + Vector2i(14, -21), 2)
		_racine_epaisse(img, c + Vector2i(-40, -4), c + Vector2i(28, 16), 2)
	if niveau_branches >= 2:
		_racine_epaisse(img, c + Vector2i(36, 12), c + Vector2i(-14, -21), 2)
		_racine_epaisse(img, c + Vector2i(40, -4), c + Vector2i(-28, 16), 2)
	if niveau_branches >= 1:
		_racine_epaisse(img, c + Vector2i(-32, 18), c + Vector2i(32, 16), 2)
	_poser_touffes_mousse(img, c)                         # Touches de mousse sur l'écorce.
	if niveau_branches == 2:                              # Première fente légère dès le premier coup :
		_ligne_epaisse(img, c + Vector2i(-26, -2), c + Vector2i(-10, 4), 1, C_COEUR_LUEUR)
	if fissure:                                           # Fissures de lumière vive quand le cocon commence à céder :
		var f := [
			[c + Vector2i(-26, -2), c + Vector2i(-10, 4)],
			[c + Vector2i(-10, 4), c + Vector2i(6, -3)],
			[c + Vector2i(6, -3), c + Vector2i(24, 3)],
			[c + Vector2i(-10, 4), c + Vector2i(-4, 15)],
			[c + Vector2i(6, -3), c + Vector2i(12, -16)],
		]
		for seg in f:
			_ligne_epaisse(img, seg[0], seg[1], 1, C_COEUR_LUEUR)


# Dessine le grand berceau ouvert (à demi ou pleinement éclos en fleur au sol).
func _dessiner_fleur_ouverte(img: Image, complet: bool) -> void:
	var c := CENTRE + Vector2i(0, 1)
	var rx := 49.0 if complet else 44.0                    # Largeur ~3 cases pour allonger Sept en entier.
	var ry := 28.0 if complet else 24.0                    # Hauteur ~2 cases.
	var nb_petales := 8
	for i in nb_petales:                                  # 8 pétales de feuilles + racines en corolle allongée :
		var ang := float(i) * TAU / float(nb_petales) - PI / 2.0
		if not complet and sin(ang) > 0.45:               # À moitié ouvert : les pétales du devant restent sur le rebord.
			continue
		var dir := Vector2(cos(ang) * rx, sin(ang) * ry)
		var pointe := c + Vector2i(dir.round())
		var gauche := Vector2(-dir.y, dir.x).normalized()
		_dessiner_petale(img, c, pointe, gauche, complet)
	# Lit sombre et profond au centre pour détacher nettement Sept couchée dessus.
	_ellipse_pleine(img, c, 40, 21, C_RACINE_FONCE)
	_ellipse_pleine(img, c, 37, 18, C_FEUILLE_FONCE)
	_ellipse_pleine(img, c, 28, 12, C_FEUILLE_VIVE)
	if complet:                                           # Au cœur de la fleur : fine touche lumineuse sans éblouir.
		_ellipse_pleine(img, c, 10, 4, C_FEUILLE_ECLAT)


# Dessine un pétale composé d'une feuille luminescente bordée d'une racine recourbée.
func _dessiner_petale(img: Image, base: Vector2i, pointe: Vector2i, cote: Vector2, complet: bool) -> void:
	var milieu := Vector2i(((Vector2(base) + Vector2(pointe)) * 0.5).round())
	var largeur := 9 if complet else 8
	for t in range(1, 11):
		var u := float(t) / 10.0
		var centre_seg := Vector2(base).lerp(Vector2(pointe), u)
		var r := maxi(1, int(sin(u * PI) * float(largeur)))
		_cercle_plein(img, Vector2i(centre_seg.round()), r + 1, C_CONTOUR)
	for t in range(1, 11):
		var u := float(t) / 10.0
		var centre_seg := Vector2(base).lerp(Vector2(pointe), u)
		var r := maxi(1, int(sin(u * PI) * float(largeur)))
		_cercle_plein(img, Vector2i(centre_seg.round()), r, C_FEUILLE_VIVE if u < 0.7 else C_FEUILLE_ECLAT)
	var bord := Vector2i((Vector2(milieu) + cote * float(largeur)).round())
	_racine_epaisse(img, base, bord, 1)                   # Racine sombre qui soutient le pétale.
	_racine_epaisse(img, bord, pointe, 1)


# Dessine uniquement le rebord avant des racines et feuilles (cache le bas de Sept assise sans cacher son corps allongé).
func _dessiner_rebord_avant(img: Image) -> void:
	var c := CENTRE + Vector2i(0, 16)
	_racine_epaisse(img, c + Vector2i(-34, -3), c + Vector2i(0, 6), 2)
	_racine_epaisse(img, c + Vector2i(34, -3), c + Vector2i(0, 6), 2)
	_ellipse_pleine(img, c + Vector2i(-18, 2), 11, 5, C_FEUILLE_FONCE)
	_ellipse_pleine(img, c + Vector2i(18, 2), 11, 5, C_FEUILLE_FONCE)
	_ellipse_pleine(img, c + Vector2i(-16, 1), 8, 3, C_FEUILLE_VIVE)
	_ellipse_pleine(img, c + Vector2i(16, 1), 8, 3, C_FEUILLE_VIVE)
	_ellipse_pleine(img, c + Vector2i(0, 4), 10, 4, C_FEUILLE_VIVE)


# Ajoute quelques points de mousse ancienne sur les racines.
func _poser_touffes_mousse(img: Image, c: Vector2i) -> void:
	for decalage in [Vector2i(-24, -10), Vector2i(22, -11), Vector2i(-18, 12), Vector2i(20, 10)]:
		_cercle_plein(img, c + decalage, 2, C_MOUSSE)


# Trace une racine avec contour sombre et cœur texturé d'écorce.
func _racine_epaisse(img: Image, a: Vector2i, b: Vector2i, rayon: int) -> void:
	_ligne_epaisse(img, a, b, rayon + 1, C_CONTOUR)
	_ligne_epaisse(img, a, b, rayon, C_RACINE_MOYEN)
	_ligne(img, a + Vector2i(0, -1), b + Vector2i(0, -1), C_RACINE_CLAIR)


# Dessine une ligne épaisse en pixels nets.
func _ligne_epaisse(img: Image, a: Vector2i, b: Vector2i, rayon: int, couleur: Color) -> void:
	var pas := maxi(1, int(Vector2(a).distance_to(Vector2(b)) * 2.0))
	for i in pas + 1:
		var p := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / float(pas)).round())
		_cercle_plein(img, p, rayon, couleur)


# Trace une ligne fine d'un pixel d'épaisseur.
func _ligne(img: Image, a: Vector2i, b: Vector2i, couleur: Color) -> void:
	var pas := maxi(1, int(Vector2(a).distance_to(Vector2(b)) * 2.0))
	for i in pas + 1:
		var p := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / float(pas)).round())
		_poser_pixel(img, p.x, p.y, couleur)


# Remplit un petit disque plein en pixels nets.
func _cercle_plein(img: Image, centre: Vector2i, rayon: int, couleur: Color) -> void:
	for dy in range(-rayon, rayon + 1):
		for dx in range(-rayon, rayon + 1):
			if dx * dx + dy * dy <= rayon * rayon:
				_poser_pixel(img, centre.x + dx, centre.y + dy, couleur)


# Remplit une ellipse pleine en pixels nets.
func _ellipse_pleine(img: Image, centre: Vector2i, rx: int, ry: int, couleur: Color) -> void:
	for dy in range(-ry, ry + 1):
		for dx in range(-rx, rx + 1):
			var nx := float(dx) / float(maxi(rx, 1))
			var ny := float(dy) / float(maxi(ry, 1))
			if nx * nx + ny * ny <= 1.0:
				_poser_pixel(img, centre.x + dx, centre.y + dy, couleur)


# Pose un pixel dans les limites de l'image.
func _poser_pixel(img: Image, x: int, y: int, couleur: Color) -> void:
	if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
		img.set_pixel(x, y, couleur)


# Crée une tache lumineuse ronde tramée en pixel art (trame de Bayer 4 x 4).
func _creer_halo_texture(largeur: int, hauteur: int) -> ImageTexture:
	var img := Image.create(largeur, hauteur, false, Image.FORMAT_RGBA8)
	var cx := float(largeur) / 2.0
	var cy := float(hauteur) / 2.0
	for y in hauteur:
		for x in largeur:
			var dx := (float(x) + 0.5 - cx) / cx
			var dy := (float(y) + 0.5 - cy) / cy
			var d := sqrt(dx * dx + dy * dy)
			if d >= 1.0:
				continue
			var force := pow(1.0 - d, 1.8)
			if force * 16.0 > float(TRAME[y & 3][x & 3]):
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, force * 0.7))
	return ImageTexture.create_from_image(img)
