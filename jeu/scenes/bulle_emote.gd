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
	"♥": [Color(0.93, 0.25, 0.42), Color(0.62, 0.1, 0.25), Color(1.0, 0.72, 0.8)],      # rose (affection),
	"♪": [Color(0.42, 0.3, 0.78), Color(0.22, 0.14, 0.48), Color(0.7, 0.62, 1.0)],      # violet (chant),
	"💢": [Color(0.9, 0.12, 0.12), Color(0.55, 0.04, 0.06), Color(1.0, 0.5, 0.45)],      # rouge (colère),
	"💧": [Color(0.4, 0.7, 0.98), Color(0.18, 0.38, 0.75), Color(0.95, 0.99, 1.0)],     # bleu clair (sueur),
	"💤": [Color(0.3, 0.45, 0.85), Color(0.15, 0.22, 0.5), Color(0.6, 0.75, 1.0)],      # bleu nuit (sommeil),
	"✦": [Color(0.98, 0.76, 0.18), Color(0.72, 0.45, 0.05), Color(1.0, 0.97, 0.7)],     # doré (idée).
}
const CONTOUR := Color(0.13, 0.1, 0.16)    # Le bord de la bulle (presque noir).
const FOND := Color(1.0, 0.99, 0.95)       # L'intérieur de la bulle (blanc cassé).
const OMBRE_FOND := Color(0.84, 0.82, 0.86)   # La rangée du bas de l'intérieur, un peu grise (la bulle a du relief).
const HAUTEUR_TETE := -33                  # Où se pose la pointe de la bulle (juste au-dessus de la tête, en pixels ; vu sur les captures).
const Z_BULLE := 150                       # Ordre de dessin : au-dessus des toits et des arbres (eux sont à 0), sous l'étiquette « E » (200).
const LARGEUR_INTERIEUR := 13              # L'intérieur de la bulle (le même pour toutes : les bulles ont toutes la même taille)...
const HAUTEUR_INTERIEUR := 13              # ... = la plus grande icône (9 x 9) + 2 pixels de marge de chaque côté.
const DUREE_POP := 0.22                    # Secondes de l'apparition (gonfle + rebond).
const DUREE_FONDU := 0.28                  # Secondes de la disparition (fondu en montant).
const ANIMEES := ["♪", "💤", "💧", "♥"]    # Les icônes qui bougent un peu dedans (la note sautille, les Z montent...).

var symbole := "!"                         # Le symbole montré.
var age := 0.0                             # Secondes depuis sa naissance (emotes.gd s'en sert : pas deux bulles en même temps).
var hauteur := float(HAUTEUR_TETE)         # Où elle se pose (on peut la changer AVANT de l'ajouter : au-dessus d'une porte...).
var _decalage_icone := 0                   # 0 ou -1 : l'icône monte d'un pixel une fois sur deux (petite animation).


func _init(quel := "!") -> void:                            # Création : on choisit le symbole.
	symbole = quel if DESSINS.has(quel) else "?"   # Symbole inconnu : un « ? ».


func _ready() -> void:                                      # Quand elle arrive au-dessus du personnage :
	add_to_group("bulles_emote")                            # (emotes.gd compte les bulles à l'écran grâce à ce groupe.)
	if symbole == "!":                                      # Un « ! » (surprise, mission) : un petit « bong ».
		Sons.jouer_effet("emote_exclamation")
	elif symbole == "?":                                    # Un « ? » : un petit son interrogatif.
		Sons.jouer_effet("emote_question")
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


# Dessin de la bulle (la pointe en bas est à la position (0, 0)).
func _draw() -> void:                                       # (voir le commentaire au-dessus)
	var largeur := LARGEUR_INTERIEUR                        # L'intérieur de la bulle (pixels)...
	var haut_bulle := HAUTEUR_INTERIEUR                     # ... en largeur et en hauteur.
	var gauche := -largeur / 2                      # Le coin haut-gauche de l'intérieur (centré au-dessus de la pointe).
	var haut := -haut_bulle - 4                     # (4 pixels plus bas : la pointe et le bord du bas.)
	# Le bord sombre : la bulle 1 pixel plus grande tout autour, aux coins arrondis (2 rectangles croisés).
	draw_rect(Rect2(gauche, haut - 1, largeur, haut_bulle + 2), CONTOUR)          # Bord du haut et du bas,
	draw_rect(Rect2(gauche - 1, haut, largeur + 2, haut_bulle), CONTOUR)          # bord de gauche et de droite.
	# L'intérieur blanc, aux coins arrondis (on retire les coins).
	draw_rect(Rect2(gauche + 1, haut, largeur - 2, haut_bulle), FOND)             # Le milieu (haut en bas),
	draw_rect(Rect2(gauche, haut + 1, largeur, haut_bulle - 2), FOND)             # le milieu (gauche à droite).
	draw_rect(Rect2(gauche + 1, haut + haut_bulle - 1, largeur - 2, 1), OMBRE_FOND)   # La rangée du bas, un peu grise (relief).
	draw_rect(Rect2(gauche, haut + haut_bulle - 2, 1, 1), OMBRE_FOND)             # (Et les deux coins du bas,
	draw_rect(Rect2(gauche + largeur - 1, haut + haut_bulle - 2, 1, 1), OMBRE_FOND)   # pour suivre l'arrondi.)
	# La pointe (un petit triangle vers la tête) : 3 rangées, sous le milieu de la bulle.
	var bas := haut + haut_bulle                            # La 1re rangée sous l'intérieur.
	draw_rect(Rect2(-2, bas, 5, 1), CONTOUR)                # 1re rangée : bord de 5 pixels...
	draw_rect(Rect2(-1, bas, 3, 1), OMBRE_FOND)             # ... l'intérieur au milieu (gris, comme le bas de la bulle) ;
	draw_rect(Rect2(-1, bas + 1, 3, 1), CONTOUR)            # 2e rangée : bord de 3 pixels...
	draw_rect(Rect2(0, bas + 1, 1, 1), OMBRE_FOND)          # ... l'intérieur au milieu ;
	draw_rect(Rect2(0, bas + 2, 1, 1), CONTOUR)             # 3e rangée : la pointe (1 pixel).
	# L'icône, centrée dans la bulle, pixel par pixel.
	var dessin: Array = DESSINS[symbole]                    # Le dessin du symbole choisi.
	var l: int = dessin[0].length()                 # Largeur de l'icône (pixels)...
	var h: int = dessin.size()                      # ... et hauteur.
	var couleurs: Array = COULEURS[symbole]                 # Ses trois couleurs : [couleur, ombre, reflet].
	var depart := Vector2i(gauche + (largeur - l + 1) / 2, haut + (haut_bulle - h + 1) / 2 + _decalage_icone)   # Le coin haut-gauche de l'icône (centrée).
	for y in h:                                             # Rangée par rangée...
		for x in l:                                         # ... pixel par pixel :
			var c: String = dessin[y][x]                    # Le caractère de ce pixel.
			if c == ".":                                    # « . » : rien (le blanc de la bulle).
				continue
			var couleur: Color = couleurs[0]                # « # » : la couleur de l'icône,
			if c == "d":
				couleur = couleurs[1]                       # « d » : son ombre,
			elif c == "+":
				couleur = couleurs[2]                       # « + » : son reflet.
			draw_rect(Rect2(depart + Vector2i(x, y), Vector2.ONE), couleur)   # Un pixel de l'icône.
