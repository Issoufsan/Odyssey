# bulle_emote.gd : la petite bulle au-dessus de la tête d'un personnage, comme dans Stardew Valley ou Pokémon :
# une bulle blanche à bord sombre, une icône dessinée dedans. Dessinée pixel par pixel (aucune police : toujours nette).
# Elle apparaît en « pop » (elle gonfle, rebondit), reste un moment, puis disparaît en fondu en montant un peu.
# Les icônes : « ! » surprise, « ? » question, « ... » gêne, « ♥ » affection, « ♪ » il chante, « 💢 » colère,
# « 💧 » peur / inquiétude (goutte de sueur), « 💤 » sommeil, « ✦ » idée.
# (Les symboles ne sont que des NOMS : l'icône est dessinée ici, pas écrite avec une police d'emoji.)
# Utilisation : var b := BulleEmote.new("!") ; personnage.add_child(b) ; await b.jouer(1.0)
# (Pour les émotes automatiques des villageois, voir jeu/personnages/emotes.gd.)

class_name BulleEmote                                       # Utilisable partout sous le nom "BulleEmote".
extends Node2D                                              # Un dessin 2D (accroché au personnage).

# Le dessin de chaque icône, rangée par rangée. Chaque caractère = un pixel :
#   "#" = la couleur de l'icône, "d" = sa couleur sombre (l'ombre), "+" = sa couleur claire (le reflet), "." = rien.
const DESSINS := {                                          # Symbole -> dessin.
	"!": [                                                  # Le point d'exclamation (surprise).
		"+#d",
		"##d",
		"##d",
		"##d",
		"##d",
		".#d",
		"...",
		"+#d",
		"#dd",
	],
	"?": [                                                  # Le point d'interrogation (question).
		".+##d.",
		"##dd##",
		"dd..##",
		"...##d",
		"..##d.",
		"..##..",
		"......",
		"..+#..",
		"..#d..",
	],
	"...": [                                                # Les trois points (gêne, réflexion, silence).
		"+#.+#.+#",
		"#d.#d.#d",
	],
	"♥": [                                                  # Le cœur (affection, merci).
		".##.##.",
		"#+#####",
		"#######",
		"######d",
		".####d.",
		"..##d..",
		"...d...",
	],
	"♪": [                                                  # La note de musique (il chante, il fredonne).
		"...#..",
		"...##.",
		"...#d#",
		"...#.d",
		"...#..",
		".+##..",
		"####..",
		"###d..",
		".dd...",
	],
	"💢": [                                                  # La « veine de colère » des mangas (quatre coins recourbés autour d'un vide).
		"..#...#..",
		"...#.#...",
		"#..#.#..#",
		".##d.d##.",
		".........",
		".##d.d##.",
		"#..#.#..#",
		"...#.#...",
		"..#...#..",
	],
	"💧": [                                                  # La goutte de sueur (peur, inquiétude).
		"...#...",
		"...#...",
		"..###..",
		".#+###.",
		".+####.",
		"#+####d",
		"######d",
		".####d.",
		"..ddd..",
	],
	"💤": [                                                  # Les « Z » du sommeil (un petit z, puis un grand Z).
		".....####",
		".......d.",
		"......d..",
		".....####",
		"#####....",
		"...#d....",
		"..#d.....",
		".#d......",
		"#####....",
	],
	"✦": [                                                  # L'étincelle (une idée !).
		"....#....",
		"....#....",
		"...###...",
		"..##+##..",
		"###+++###",
		"..##+##..",
		"...###...",
		"....#....",
		"....#....",
	],
}
# Les couleurs de chaque icône : [couleur, ombre, reflet].
const COULEURS := {                                         # Symbole -> [couleur, ombre, reflet] :
	"!": [Color(0.88, 0.16, 0.14), Color(0.55, 0.06, 0.08), Color(1.0, 0.55, 0.45)],     # rouge vif (surprise),
	"?": [Color(0.2, 0.42, 0.9), Color(0.1, 0.2, 0.55), Color(0.6, 0.78, 1.0)],         # bleu (question),
	"...": [Color(0.38, 0.35, 0.44), Color(0.2, 0.18, 0.25), Color(0.6, 0.58, 0.66)],   # gris (gêne),
	"♥": [Color(0.88, 0.28, 0.31), Color(0.58, 0.1, 0.14), Color(1.0, 0.7, 0.7)],       # rouge (affection ; maquette A du 10/12),
	"♪": [Color(0.95, 0.75, 0.3), Color(0.7, 0.46, 0.08), Color(1.0, 0.95, 0.7)],       # doré (chant ; maquette A),
	"💢": [Color(0.9, 0.12, 0.12), Color(0.55, 0.04, 0.06), Color(1.0, 0.5, 0.45)],      # rouge (colère),
	"💧": [Color(0.4, 0.7, 0.98), Color(0.18, 0.38, 0.75), Color(0.95, 0.99, 1.0)],     # bleu clair (sueur),
	"💤": [Color(0.5, 0.6, 0.85), Color(0.3, 0.36, 0.6), Color(0.8, 0.86, 1.0)],        # bleu pâle (sommeil ; maquette A),
	"✦": [Color(0.98, 0.76, 0.18), Color(0.72, 0.45, 0.05), Color(1.0, 0.97, 0.7)],     # doré (idée).
}
const CONTOUR := Color(0.13, 0.1, 0.16)    # Le bord de la bulle (presque noir).
const FOND := Color(1.0, 0.99, 0.95)       # L'intérieur de la bulle (blanc cassé).
const OMBRE_FOND := Color(0.84, 0.82, 0.86)   # La rangée du bas de l'intérieur, un peu grise (la bulle a du relief).
const HAUTEUR_TETE := -33                  # Où se pose la pointe de la bulle (juste au-dessus de la tête, en pixels ; vu sur les captures).
const Z_BULLE := 160                       # Ordre de dessin : au-dessus des toits, des arbres (0) et de la météo (pluie : 150), sous l'étiquette « E » (200).
const LARGEUR_INTERIEUR := 13              # L'intérieur de la bulle (le même pour toutes : les bulles ont toutes la même taille)...
const HAUTEUR_INTERIEUR := 13              # ... = la plus grande icône (9 x 9) + 2 pixels de marge de chaque côté.
const DUREE_POP := 0.22                    # Secondes de l'apparition (gonfle + rebond).
const DUREE_FONDU := 0.28                  # Secondes de la disparition (fondu en montant).
const ANIMEES := ["♪", "💤", "💧", "♥"]    # Les icônes qui bougent un peu dedans (la note sautille, les Z montent...).

var symbole := "!"                         # Le symbole montré.
var muette := false                        # Vrai = aucun son à l'apparition (l'ennemi pousse déjà son cri).
var age := 0.0                             # Secondes depuis sa naissance (emotes.gd s'en sert : pas deux bulles en même temps).
var hauteur := float(HAUTEUR_TETE)         # Où elle se pose (on peut la changer AVANT de l'ajouter : au-dessus d'une porte...).
var _decalage_icone := 0                   # 0 ou -1 : l'icône monte d'un pixel une fois sur deux (petite animation).


func _init(quel := "!") -> void:                            # Création : on choisit le symbole.
	symbole = quel if DESSINS.has(quel) else "?"   # Symbole inconnu : un « ? ».


func _ready() -> void:                                      # Quand elle arrive au-dessus du personnage :
	add_to_group("bulles_emote")                            # (emotes.gd compte les bulles à l'écran grâce à ce groupe.)
	var volume := 0.5 if not get_tree().get_nodes_in_group("cinematiques").is_empty() else 1.0   # Deux fois moins fort pendant une scène.
	if muette:                                              # Bulle sans son :
		pass                                                #   rien à jouer.
	elif symbole == "!":                                    # Un « ! » (surprise, mission) : un petit « bong ».
		Sons.jouer_effet("emote_exclamation", volume)
	elif symbole == "?":                                    # Un « ? » : un petit son interrogatif.
		Sons.jouer_effet("emote_question", volume)
	position = Vector2(position.x, hauteur)        # Au-dessus de la tête du personnage.
	z_index = Z_BULLE                              # Devant le décor, même les toits.
	z_as_relative = false                                   # (Ce z_index compte pour toute la carte, pas seulement dans le personnage.)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST      # Pixels nets.
	var brillant := CanvasItemMaterial.new()                # La nuit, la bulle n'est pas assombrie (on doit pouvoir la lire)...
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # ... comme l'étiquette « [E] Parler ».
	material = brillant
	scale = Vector2.ZERO                           # Invisible au départ (elle va « pousser »).


# Chaque image : son âge, et la petite animation de l'icône.
func _process(delta: float) -> void:
	age += delta                                            # Elle vieillit.
	if symbole in ANIMEES:                                  # Une icône qui bouge :
		var haut := -1 if int(age / 0.35) % 2 == 1 else 0   # elle monte d'un pixel toutes les 0,35 s, puis redescend.
		if haut != _decalage_icone:                         # (On ne redessine que si ça change.)
			_decalage_icone = haut
			queue_redraw()


# Joue la bulle : apparition en « pop », attente, disparition en fondu. On peut l'attendre avec await.
func jouer(duree := 1.0) -> void:                           # (voir le commentaire au-dessus)
	var animation := create_tween()                         # Une animation en plusieurs temps :
	animation.tween_property(self, "scale", Vector2(1.3, 1.3), DUREE_POP * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)   # Elle gonfle vite...
	animation.tween_property(self, "scale", Vector2(0.92, 0.92), DUREE_POP * 0.3)   # ... se tasse un peu (le rebond)...
	animation.tween_property(self, "scale", Vector2.ONE, DUREE_POP * 0.25)            # ... et prend sa taille.
	animation.tween_interval(maxf(duree - DUREE_POP - DUREE_FONDU, 0.05))            # Elle reste un moment.
	animation.tween_property(self, "modulate:a", 0.0, DUREE_FONDU)                    # Elle s'efface en fondu...
	animation.parallel().tween_property(self, "position:y", hauteur - 4.0, DUREE_FONDU)   # ... en montant un peu.
	await animation.finished                                # On attend qu'elle soit finie...
	queue_free()                                                          # Plus besoin d'elle.


# Dessin de la bulle (la pointe en bas est à la position (0, 0)) et de son icône, centrée dedans.
func _draw() -> void:                                       # (voir le commentaire au-dessus)
	peindre(self, pixels())                                 # Tous ses rectangles, dans l'ordre.


# Ce que la bulle dessine : la liste des rectangles [Rect2, couleur] (la bulle, puis l'icône). Les tests la lisent.
func pixels() -> Array:
	var dessin: Array = DESSINS[symbole]                    # Le dessin du symbole choisi.
	var l: int = dessin[0].length()                         # Largeur de l'icône (pixels)...
	var h: int = dessin.size()                              # ... et hauteur.
	var coin := coin_interieur(LARGEUR_INTERIEUR, HAUTEUR_INTERIEUR)   # Le haut-gauche de l'intérieur de la bulle.
	var depart := coin + Vector2i((LARGEUR_INTERIEUR - l + 1) / 2, (HAUTEUR_INTERIEUR - h + 1) / 2 + _decalage_icone)   # Le coin haut-gauche de l'icône (centrée).
	return rectangles_bulle(LARGEUR_INTERIEUR, HAUTEUR_INTERIEUR) + rectangles_icone(dessin, COULEURS[symbole], depart)


# ------------------------------------------------------------------ LE BLOC COMMUN DES BULLES
# Style A choisi le 10/12 (« dans une bulle blanche », comme Pokémon et Stardew Valley) : une bulle blanche à bord sombre,
# aux coins arrondis, avec sa pointe en bas qui touche (0, 0). Sert aussi aux marqueurs de quête (marqueur_quete.gd) :
# toutes les bulles du jeu se ressemblent. On fabrique une LISTE de rectangles [Rect2, couleur], puis on la peint.

# Le coin haut-gauche de l'intérieur d'une bulle (centrée au-dessus de la pointe, 4 pixels plus haut : la pointe et le bord du bas).
static func coin_interieur(largeur: int, haut_bulle: int) -> Vector2i:
	return Vector2i(-largeur / 2, -haut_bulle - 4)


# Les rectangles d'une bulle dont l'intérieur mesure largeur x haut_bulle pixels.
static func rectangles_bulle(largeur: int, haut_bulle: int) -> Array:
	var coin := coin_interieur(largeur, haut_bulle)         # Le haut-gauche de l'intérieur.
	var gauche := coin.x
	var haut := coin.y
	var bas := haut + haut_bulle                            # La 1re rangée sous l'intérieur (pour la pointe).
	return [
		# Le bord sombre : la bulle 1 pixel plus grande tout autour, aux coins arrondis (2 rectangles croisés).
		[Rect2(gauche, haut - 1, largeur, haut_bulle + 2), CONTOUR],          # Bord du haut et du bas,
		[Rect2(gauche - 1, haut, largeur + 2, haut_bulle), CONTOUR],          # bord de gauche et de droite.
		# L'intérieur blanc, aux coins arrondis (on retire les coins).
		[Rect2(gauche + 1, haut, largeur - 2, haut_bulle), FOND],             # Le milieu (haut en bas),
		[Rect2(gauche, haut + 1, largeur, haut_bulle - 2), FOND],             # le milieu (gauche à droite).
		[Rect2(gauche + 1, haut + haut_bulle - 1, largeur - 2, 1), OMBRE_FOND],   # La rangée du bas, un peu grise (relief).
		[Rect2(gauche, haut + haut_bulle - 2, 1, 1), OMBRE_FOND],             # (Et les deux coins du bas,
		[Rect2(gauche + largeur - 1, haut + haut_bulle - 2, 1, 1), OMBRE_FOND],   # pour suivre l'arrondi.)
		# La pointe (un petit triangle vers la tête) : 3 rangées, sous le milieu de la bulle.
		[Rect2(-2, bas, 5, 1), CONTOUR],                    # 1re rangée : bord de 5 pixels...
		[Rect2(-1, bas, 3, 1), OMBRE_FOND],                 # ... l'intérieur au milieu (gris, comme le bas de la bulle) ;
		[Rect2(-1, bas + 1, 3, 1), CONTOUR],                # 2e rangée : bord de 3 pixels...
		[Rect2(0, bas + 1, 1, 1), OMBRE_FOND],              # ... l'intérieur au milieu ;
		[Rect2(0, bas + 2, 1, 1), CONTOUR],                 # 3e rangée : la pointe (1 pixel).
	]


# Les rectangles d'une icône (un par pixel), à partir de « depart » (son coin haut-gauche).
# Chaque caractère = un pixel : « # » couleurs[0], « d » couleurs[1] (ombre), « + » couleurs[2] (reflet), « . » rien.
static func rectangles_icone(dessin: Array, couleurs: Array, depart: Vector2i) -> Array:
	var liste := []                                         # Les pixels de l'icône.
	for y in dessin.size():                                 # Rangée par rangée...
		var rangee: String = dessin[y]                      # (la rangée en cours)
		for x in rangee.length():                           # ... pixel par pixel :
			var c := rangee[x]                              # Le caractère de ce pixel.
			if c == ".":                                    # « . » : rien (le blanc de la bulle).
				continue
			var couleur: Color = couleurs[0]                # « # » : la couleur de l'icône,
			if c == "d":
				couleur = couleurs[1]                       # « d » : son ombre,
			elif c == "+":
				couleur = couleurs[2]                       # « + » : son reflet.
			liste.append([Rect2(depart + Vector2i(x, y), Vector2.ONE), couleur])   # Un pixel de l'icône.
	return liste


# Peint une liste de rectangles [Rect2, couleur] sur « toile » (à appeler dans son _draw).
static func peindre(toile: CanvasItem, rectangles: Array) -> void:
	for r in rectangles:                                    # Chaque rectangle, dans l'ordre (le dernier passe devant).
		toile.draw_rect(r[0], r[1])
