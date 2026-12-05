# bulle_emote.gd : la petite bulle au-dessus de la tête d'un personnage (« ! », « ? », « ... », « ♥ »),
# comme dans Pokémon ou Stardew Valley. Dessinée pixel par pixel (aucune police : toujours nette).
# Elle apparaît d'un coup (petit rebond), reste un moment, puis disparaît toute seule.
# Utilisation : var b := BulleEmote.new("!") ; personnage.add_child(b) ; await b.jouer(1.0)

class_name BulleEmote                                       # Utilisable partout sous le nom "BulleEmote".
extends Node2D                                              # Un dessin 2D (accroché au personnage).

# Le dessin de chaque symbole : "#" = un pixel de couleur, "." = rien.
const DESSINS := {                                          # (Chaque ligne de texte = une rangée de pixels.)
	"!": ["##", "##", "##", "##", "##", "..", "##"],        # le point d'exclamation (2 pixels de large),
	"?": [".###.", "##.##", "...##", "..##.", "..##.", ".....", "..##."], # le point d'interrogation,
	"...": ["##.##.##", "##.##.##"],                        # les trois points,
	"♥": [".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."], # le cœur.
}
# La couleur de chaque symbole.
const COULEURS := {                                         # Symbole -> couleur :
	"!": Color(0.85, 0.14, 0.14),                           # rouge vif (surprise),
	"?": Color(0.18, 0.36, 0.85),                           # bleu (question),
	"...": Color(0.25, 0.22, 0.3),                          # gris sombre (silence),
	"♥": Color(0.92, 0.22, 0.38),                           # rose (affection).
}
const CONTOUR := Color(0.13, 0.1, 0.16)    # Le bord de la bulle (presque noir).
const FOND := Color(1.0, 0.99, 0.95)       # L'intérieur de la bulle (blanc cassé).
const HAUTEUR_TETE := -41                  # Où se pose la pointe de la bulle (au-dessus de la tête, en pixels).

var symbole := "!"                         # Le symbole montré.


func _init(quel := "!") -> void:                            # Création : on choisit le symbole.
	symbole = quel if DESSINS.has(quel) else "?"   # Symbole inconnu : un « ? ».


func _ready() -> void:                                      # Quand elle arrive au-dessus du personnage :
	position = Vector2(0, HAUTEUR_TETE)            # Au-dessus de la tête du personnage.
	z_index = 50                                   # Devant tout le reste de la carte.
	z_as_relative = false                                   # (Ce z_index compte pour toute la carte, pas seulement dans le personnage.)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST      # Pixels nets.
	scale = Vector2.ZERO                           # Invisible au départ (elle va « pousser »).


# Joue la bulle : apparition avec rebond, attente, disparition. On peut l'attendre avec await.
func jouer(duree := 1.0) -> void:                           # (voir le commentaire au-dessus)
	var animation := create_tween()                         # Une animation en plusieurs temps :
	animation.tween_property(self, "scale", Vector2(1.25, 1.25), 0.09)    # Elle gonfle vite...
	animation.tween_property(self, "scale", Vector2.ONE, 0.08)            # ... revient à sa taille...
	animation.parallel().tween_property(self, "position:y", HAUTEUR_TETE - 3.0, 0.08)   # ... en sautant un peu...
	animation.tween_property(self, "position:y", float(HAUTEUR_TETE), 0.08)            # ... et retombe.
	animation.tween_interval(maxf(duree - 0.35, 0.05))                    # Elle reste un moment.
	animation.tween_property(self, "scale", Vector2(1.0, 0.0), 0.1)       # Elle s'écrase et disparaît.
	await animation.finished                                # On attend qu'elle soit finie...
	queue_free()                                                          # Plus besoin d'elle.


# Dessin de la bulle (la pointe en bas est à la position (0, 0)).
func _draw() -> void:                                       # (voir le commentaire au-dessus)
	var dessin: Array = DESSINS[symbole]                    # Le dessin du symbole choisi.
	var l: int = dessin[0].length()                 # Largeur du symbole (pixels)...
	var h: int = dessin.size()                      # ... et hauteur.
	var largeur := maxi(l + 6, 11)                  # La bulle : le symbole + une marge (au moins 11 pixels).
	var hauteur := h + 6                                    # (Et 3 pixels de marge en haut et en bas.)
	var gauche := -largeur / 2                      # Le coin haut-gauche de la bulle.
	var haut := -hauteur - 3                        # (3 pixels de pointe en dessous.)
	# Le contour : la bulle 1 pixel plus grande, aux coins coupés (arrondis).
	draw_rect(Rect2(gauche, haut - 1, largeur, hauteur + 2), CONTOUR) # (un peu plus haute,
	draw_rect(Rect2(gauche - 1, haut, largeur + 2, hauteur), CONTOUR) # un peu plus large : coins coupés.)
	# L'intérieur blanc, coins coupés aussi.
	draw_rect(Rect2(gauche + 1, haut, largeur - 2, hauteur), FOND) # (pareil, 1 pixel plus petit,
	draw_rect(Rect2(gauche, haut + 1, largeur, hauteur - 2), FOND) # dans les deux sens.)
	# La pointe (un petit triangle vers la tête) : 3 rangées.
	draw_rect(Rect2(-2, haut + hauteur, 5, 1), CONTOUR)     # 1re rangée : bord de 5 pixels...
	draw_rect(Rect2(-1, haut + hauteur, 3, 1), FOND)        # ... blanc au milieu ;
	draw_rect(Rect2(-1, haut + hauteur + 1, 3, 1), CONTOUR) # 2e rangée : bord de 3 pixels...
	draw_rect(Rect2(0, haut + hauteur + 1, 1, 1), FOND)     # ... blanc au milieu ;
	draw_rect(Rect2(0, haut + hauteur + 2, 1, 1), CONTOUR)  # 3e rangée : la pointe (1 pixel).
	# Le symbole, centré dans la bulle, pixel par pixel.
	var depart := Vector2i(gauche + (largeur - l) / 2, haut + (hauteur - h) / 2) # Le coin haut-gauche du symbole (centré).
	for y in h:                                             # Rangée par rangée...
		for x in l:                                         # ... pixel par pixel :
			if dessin[y][x] == "#":                         # un « # » = un pixel coloré.
				draw_rect(Rect2(depart + Vector2i(x, y), Vector2.ONE), COULEURS[symbole]) # Un pixel du symbole.
