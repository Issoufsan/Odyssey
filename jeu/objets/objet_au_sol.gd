# objet_au_sol.gd : un OBJET POSÉ PAR TERRE qu'on peut ramasser (« [E] Ramasser »), comme les objets de Pokémon.
# Un petit dessin qui brille légèrement (une lueur douce + une étincelle de temps en temps).
# Une fois ramassé, il ne revient pas : c'est noté dans le Sac (carte + identifiant), prêt pour la sauvegarde.
#
# Pour en poser un dans une carte :  ObjetAuSol.poser_objet(self, "pomme", Vector2i(3, 20), "verger_1")
#   "verger_1" = son identifiant, UNIQUE dans la carte (c'est lui qu'on retient quand il est ramassé).

class_name ObjetAuSol  # Utilisable partout sous le nom « ObjetAuSol ».
extends Decor          # Un décor (il occupe sa case et se trie devant/derrière comme les autres).

const TAILLE_SOL := 16.0          # La taille du dessin par terre, en pixels.

var objet := "pomme"              # L'identifiant de l'objet (catalogue_objets.gd).
var nombre := 1                   # Combien il y en a.
var cle := ""                     # « carte/identifiant » : ce qu'on retient une fois ramassé.
var lueur: Sprite2D               # La lueur douce sous l'objet.
var etincelle: Sprite2D           # La petite étincelle qui scintille.
var _horloge_eclat := 0.0                 # Le temps qui passe (pour l'animation).
static var _texture_lueur: Texture2D       # La lueur (fabriquée une seule fois).
static var _texture_etincelle: Texture2D   # L'étincelle (fabriquée une seule fois).


# Pose un objet à ramasser sur une case (refusé si la case est prise, ou s'il a déjà été ramassé).
static func poser_objet(z: Zone, id: String, c: Vector2i, identifiant: String, n := 1) -> ObjetAuSol:
	var cle_complete := Sac.cle_carte(z) + "/" + identifiant     # Ce qu'on retiendra (ex : « champs/verger_1 »).
	var reste := n - Sac.deja_pris(cle_complete)                 # Combien il en reste (déjà ramassé = 0).
	if reste <= 0 or not CatalogueObjets.existe(id):             # Déjà ramassé (ou objet inconnu) :
		return null                                              #   rien à poser.
	if not z.est_libre(c):                                       # Case prise (objet, mur, eau, personnage...) :
		push_warning("ObjetAuSol : case %s prise, « %s » pas posé" % [c, identifiant])
		return null                                              #   on ne pose rien.
	var o := ObjetAuSol.new()                                    # Un nouvel objet...
	o.type = "objet_au_sol"                                      # ... (pas une fiche de décor),
	o.name = "Objet_" + identifiant                              # ... avec un nom clair (tests),
	o.objet = id                                                 # ... cet objet,
	o.nombre = reste                                             # ... ce nombre,
	o.cle = cle_complete                                         # ... cette clé,
	o.position = Vector2(c.x * CASE, (c.y + 1) * CASE)           # ... au coin bas-gauche de la case.
	z.add_child(o)                                               # Dans la carte (il bloque sa case).
	return o                                                     # Renvoyé.


# Le dessin : la lueur, l'objet, l'étincelle (au lieu d'une fiche du catalogue des décors).
func construire() -> void:
	fiche = {}                                                   # Pas de fiche de décor (donc pas d'ombre).
	lueur = Sprite2D.new()                                       # La lueur douce, posée sur l'herbe...
	lueur.texture = _lueur()
	lueur.position = Vector2(16, -9)                             # ... au milieu de la case, près du sol,
	lueur.material = _additif()                                  # ... elle éclaircit (sans cacher l'herbe).
	add_child(lueur)
	dessin = Sprite2D.new()                                      # L'objet...
	dessin.name = "Dessin"
	var icone := CatalogueObjets.icone(objet)                    # ... son icône,
	dessin.texture = icone
	if icone:                                                    # ... réduite à 16 pixels environ.
		var echelle := TAILLE_SOL / icone.get_size().x
		dessin.scale = Vector2(echelle, echelle)
		if echelle < 1.0:                                        # (une icône réduite : lissée, sinon des pixels sautent)
			dessin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	dessin.position = Vector2(16, -13)                           # ... centré sur la case.
	add_child(dessin)
	etincelle = Sprite2D.new()                                   # L'étincelle...
	etincelle.texture = _etincelle()
	etincelle.position = Vector2(22, -20)                        # ... en haut à droite de l'objet,
	var brillant := CanvasItemMaterial.new()                     # ... visible même la nuit.
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	brillant.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	etincelle.material = brillant
	etincelle.modulate.a = 0.0                                   # Invisible au départ.
	add_child(etincelle)
	_horloge_eclat = randf() * 3.0                                       # Tous les objets ne brillent pas en même temps.
	set_process(true)                                            # L'animation tourne.


# Toujours « interactif » : on peut le ramasser.
func est_interactif() -> bool:
	return true


# Le nom affiché (« Pomme », « 3 Pommes »), tiré du catalogue des objets.
func nom_affiche() -> String:
	if nombre > 1:                                               # Plusieurs exemplaires : on montre le nombre devant le pluriel.
		return "%d %s" % [nombre, CatalogueObjets.nom(objet, nombre)]
	return CatalogueObjets.nom(objet, 1)                         # Un seul objet : son nom du catalogue.


# L'animation : la lueur respire, l'objet flotte d'un pixel, l'étincelle scintille toutes les 3 secondes.
func _process(delta: float) -> void:
	_horloge_eclat += delta                                              # Le temps passe.
	lueur.modulate.a = 0.55 + 0.35 * sin(_horloge_eclat * 2.4)           # La lueur respire doucement.
	dessin.position.y = -13 - roundf(0.5 + 0.5 * sin(_horloge_eclat * 2.4))   # L'objet monte et descend d'un pixel.
	var cycle := fmod(_horloge_eclat, 3.0)                               # Un cycle de 3 secondes :
	var force := clampf(1.0 - absf(cycle - 0.3) / 0.3, 0.0, 1.0)  # l'étincelle brille 0,6 s au début du cycle.
	etincelle.modulate.a = force
	etincelle.scale = Vector2.ONE * (0.6 + 0.6 * force)


# Choisit l'effet sonore à jouer en ramassant cet objet (« pieces », « ramasser_<genre> », ou « ramasser » par défaut).
static func effet_ramasser(id_objet: String) -> String:
	if id_objet == Sac.PIECES:                                   # Les pièces gardent leur tintement propre.
		return "pieces"
	var genre_objet: String = CatalogueObjets.genre(id_objet)    # Le genre de l'objet (nourriture, plante, bois...).
	if genre_objet != "":                                        # Si un genre est défini...
		var effet: String = "ramasser_" + genre_objet            # ... on cherche l'effet correspondant.
		if Sons.EFFETS.has(effet):                               # S'il existe dans la table des effets...
			return effet                                         # ... on joue ce son spécialisé.
	return "ramasser"                                            # Sinon : le son par défaut.


# Le héros ramasse l'objet : il va dans le sac, un message « +1 Pomme » monte, et l'objet disparaît.
# Renvoie le nombre d'objets pris (0 = sac plein).
func ramasser(monde: Monde = null) -> int:
	var reste := Sac.ajouter(objet, nombre)                      # Dans le sac (ce qui ne rentre pas reste).
	var pris := nombre - reste                                   # Combien sont partis dans le sac.
	if pris <= 0:                                                # Rien n'est rentré :
		if monde:
			monde.dialogue.ouvrir(["Ton sac est plein. Fais de la place (touche I) pour ramasser : %s." % nom_affiche()])
		return 0
	Sac.noter_pris(cle, pris)                                    # On retient ce qui a été pris (ne reviendra pas).
	Sons.jouer_effet(effet_ramasser(objet))                      # Un son adapté au genre de l'objet (ou pièces / défaut).
	var parent := get_parent()                                   # La carte.
	MessageFlottant.montrer(parent, position + Vector2(16, -26), "+%d %s" % [pris, CatalogueObjets.nom(objet, pris)])   # « +1 Pomme ».
	if reste > 0:                                                # Il en reste par terre :
		nombre = reste                                           #   l'objet reste, avec moins.
		if monde:
			monde.dialogue.ouvrir(["Ton sac est plein : tu n'as pas pu tout prendre."])
		return pris
	parent.remove_child(self)                                    # Plus rien : il quitte la carte TOUT DE SUITE (sa case se libère)...
	queue_free()                                                 # ... et disparaît.
	return pris                                                  # Le nombre pris.


# ------------------------------------------------------------------ PETITES IMAGES (fabriquées une fois)

# La lueur : un ovale doux, blanc doré au centre, transparent au bord.
static func _lueur() -> Texture2D:
	if _texture_lueur == null:
		var degrade := Gradient.new()                            # Du centre vers le bord :
		degrade.set_color(0, Color(1.0, 0.95, 0.7, 0.5))         #   doré, à moitié transparent,
		degrade.set_color(1, Color(1.0, 0.95, 0.7, 0.0))         #   puis invisible.
		var t := GradientTexture2D.new()
		t.gradient = degrade
		t.fill = GradientTexture2D.FILL_RADIAL                   # En rond...
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 26                                             # ... aplati (un ovale sur le sol).
		t.height = 12
		_texture_lueur = t
	return _texture_lueur


# L'étincelle : une petite croix de lumière de 7 pixels.
static func _etincelle() -> Texture2D:
	if _texture_etincelle == null:
		var image := Image.create(7, 7, false, Image.FORMAT_RGBA8)   # Une petite image transparente.
		for i in 7:                                              # La croix :
			var a := 1.0 - absf(i - 3) * 0.28                    #   plus forte au centre.
			image.set_pixel(i, 3, Color(1, 1, 0.85, a))          #   la barre horizontale,
			image.set_pixel(3, i, Color(1, 1, 0.85, a))          #   la barre verticale.
		_texture_etincelle = ImageTexture.create_from_image(image)
	return _texture_etincelle


# Un matériau qui ÉCLAIRCIT ce qui est dessous (mélange « additif »).
static func _additif() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m
