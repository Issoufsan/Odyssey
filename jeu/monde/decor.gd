# decor.gd : un objet de décor (arbre, tonneau, clôture, lampadaire...), construit tout seul
# d'après sa fiche dans le catalogue (catalogue_decors.gd). On choisit juste son « type » et sa « variante ».
#
# OÙ EST L'OBJET ? (comme pour les maisons)
#   La position du décor est le coin BAS-GAUCHE de sa « case d'ancrage », exactement sur la ligne du sol.
#   Tout le dessin est AU-DESSUS (y négatif) : le bas de l'objet touche le sol.
#   Le tri devant/derrière (Y-sort) se fait sur ce point : un personnage plus bas est dessiné devant,
#   un personnage plus haut passe derrière (et la partie haute d'un objet « haut » devient transparente).
#
#      ┌───────┐    <- partie haute (feuillage...) : s'efface quand le héros est caché derrière
#      │       │
#      └──┬─┬──┘
#         │ │       <- le « pied » (tronc...) : reste toujours opaque
#   ======●=======  <- ligne du sol ; ● = la position du décor (bas-gauche de la case d'ancrage)
#
# Pour poser un décor dans une carte : Decor.poser(zone, "chene", Vector2i(5, 7)).
# Pour une clôture en ligne : Decor.poser_ligne(zone, "cloture", Vector2i(2, 4), Vector2i(8, 4)).

class_name Decor
extends Node2D

const CASE := 32                  # Une case = 32 x 32 pixels.
const ALPHA_TRANSPARENT := 0.45   # Opacité de la partie haute quand le héros est caché derrière (comme les toits).
const VITESSE_FONDU := 3.0        # Vitesse du fondu (opacité gagnée/perdue par seconde).
const Z_AU_SOL := -5              # Les objets tout plats : sous les personnages, mais au-dessus du sol (-10).
const PIED_PAR_DEFAUT := 32       # Hauteur (px) du bas d'un objet haut qui reste opaque, si la fiche ne le dit pas.

# HERBES QUI S'ÉCARTENT (fiche « ecarte » : les touffes de hautes herbes) : quand le héros entre dedans,
# la touffe se penche loin de lui (on penche le dessin, le pied reste au sol), reste penchée tant qu'il est dedans,
# puis se redresse en se balançant un peu quand il part (comme les herbes des RPG 2D).
const PENCHE_HERBE := 0.45        # L'inclinaison quand le héros est dedans (en radians, environ 26° ; 17° se voyait mal, rapport du 2026-12-07).
const AMORTI_ENTREE := 7.0        # Vitesse à laquelle le ressort de l'entrée se calme.
const AMORTI_HERBE := 4.0         # Vitesse à laquelle le balancement se calme après le passage.
const BALANCE_HERBE := 14.0       # Vitesse du balancement (aller-retour), en radians par seconde.
const DUREE_BALANCE := 1.2        # Après ce temps (s), la touffe est droite et se rendort.
const CONTACT_HERBE := Vector2(22, 18)   # Distance (px) héros/touffe sous laquelle on la touche (largeur, hauteur).

# PORTAIL QUI S'OUVRE (fiche « battant », rapport du 08/12) : quand le héros arrive à moins d'une case du passage,
# le battant pivote sur sa charnière (à gauche). Vu de dessus, il se replie contre son poteau ; il se referme après.
const BATTANT_OUVERT := 0.15      # Ouvert : le battant ne fait plus que 15 % de sa largeur (replié contre le poteau).
const VITESSE_BATTANT := 4.0      # Il s'ouvre ou se ferme en 1/4 de seconde.
const PORTEE_BATTANT := Vector2(30, 46)  # Distance (px) héros/passage sous laquelle il s'ouvre (largeur, hauteur : devant ou derrière).
const SHADER_VENT := preload("res://jeu/monde/vent.gdshader")   # Un seul shader de vent partagé pour tous les décors qui bougent.
const SCRIPT_FUMEE := preload("res://jeu/monde/fumee.gd")        # Émetteur de fumée et braises (preload sûr en headless).
const ARBRES_VENT := ["chene", "jeune_arbre", "pommier", "sapin", "arbre_rond", "vieux_chene"]   # Arbres dont le feuillage se balance.
const VITRE_LANTERNE := Rect2(711, 384, 18, 28)                  # Tête de lanterne allumée dans city_outside.png.

@export var type := "tonneau"     # Le nom de l'objet dans le catalogue (ex : "chene", "puits", "cloture_h").
@export var variante := 0         # Quel dessin, si l'objet en a plusieurs (0 = le premier).

var zone: Zone                    # La carte où est posé l'objet (pour bloquer ses cases).
var fiche: Dictionary             # Sa fiche dans le catalogue.
var dessin: Sprite2D              # Le dessin principal (pour un objet haut : seulement le bas, le « pied »).
var dessin_haut: Sprite2D         # Pour un objet haut : la partie haute, qui peut devenir transparente.
var lumiere: Lumiere              # Sa lumière (lampadaire, feu...), ou null.
var alpha_cible := 1.0            # L'opacité vers laquelle la partie haute se dirige doucement.
var _images: Array = []           # Les rectangles de l'animation (vide = pas d'animation).
var _image := 0                   # L'image de l'animation affichée en ce moment.
var _temps := 0.0                 # Le temps écoulé depuis le dernier changement d'image.
var _cases_prises: Array[Vector2i] = []   # Les cases que l'objet a bloquées dans la zone.
var heros_dedans := false         # (herbes) Vrai tant que le héros est dans la touffe.
var _passants_dedans: Array[Node] = []   # (herbes) Villageois ou autres passants actuellement dans la touffe.
var sens_herbe := 1.0             # (herbes) +1 = penche vers la droite, -1 = vers la gauche (loin du héros).
var temps_herbe := -1.0           # (herbes) Temps depuis la sortie du héros ; -1 = la touffe est au repos.
var battant: Sprite2D             # (portail) Le battant qui s'ouvre, ou null.
var battant_ouvert := false       # (portail) Vrai quand le héros est tout près : le battant s'ouvre.
var verrouille := false           # (portail) Vrai = fermé à clé : le battant reste fermé et le passage bloqué (énigme).
var vitre_allumee: Sprite2D       # (lampadaire) Vitre lumineuse affichée la nuit sur la lanterne.
static var _textures := {}        # Les images déjà chargées (chemin -> texture) : chargées une seule fois pour tous.
static var _materiaux_vent := {}  # Matériaux du shader de vent, partagés par image/région/réglage.
static var _force_vent_courante := 0.25   # Dernière force de vent appliquée aux matériaux.


# ------------------------------------------------------------------ POSER DES DÉCORS (fonctions pratiques)

# Pose un décor dans une carte, sur une case (sa case d'ancrage). Renvoie le décor créé.
# sur_un_autre = vrai : posé exprès SUR un meuble (pain sur un comptoir, objet au mur) ; sinon refusé si la place est prise.
static func poser(z: Zone, nom: String, c: Vector2i, num_variante := 0, sur_un_autre := false) -> Decor:
	var d := Decor.new()                                         # Un nouvel objet...
	d.type = nom                                                 # ... de ce type,
	d.variante = num_variante                                    # ... avec ce dessin,
	d.position = Vector2(c.x * CASE, (c.y + 1) * CASE)           # ... posé au coin bas-gauche de la case.
	# RÈGLE : jamais un objet DANS un autre objet ou dans le mur d'une maison (bugs vus sur les captures :
	# lampadaire dans un mur, sapin dans la maison d'Aldren...). Si la place est prise, on ne pose rien.
	for cc in ([] if sur_un_autre else d.cases_bloquees()):
		var deja = z.occupants.get(cc)
		if deja is Decor or deja is Maison or deja is Pont:
			d.free()
			return null
	z.add_child(d)                                               # Dans la carte (cela le construit et bloque ses cases).
	return d                                                     # Renvoyé, si on veut le régler encore.


# Pose une ligne de clôture (ou de palissade, de muret) entre deux cases (incluses), horizontale ou verticale.
# famille : "cloture", "palissade" ou "muret". Les bouts reçoivent les morceaux de bout, le reste des morceaux du milieu.
static func poser_ligne(z: Zone, famille: String, de: Vector2i, a: Vector2i) -> Array[Decor]:
	var liste: Array[Decor] = []                                 # Les morceaux posés.
	var nom := famille + "_h"                                    # Le morceau horizontal (ex : "cloture_h").
	if not CatalogueDecors.DECORS.has(nom):                      # (le muret n'a qu'un seul nom)
		nom = famille
	if de.y == a.y:                                              # LIGNE HORIZONTALE :
		var x0 := mini(de.x, a.x)                                #   la case la plus à gauche,
		var x1 := maxi(de.x, a.x)                                #   la plus à droite.
		for x in range(x0, x1 + 1):                              #   Chaque case de la ligne...
			var v := 1                                           #   ... reçoit un morceau du milieu,
			if x == x0 and x0 != x1:                             #   sauf la première (bout gauche)
				v = 0
			elif x == x1 and x0 != x1:                           #   et la dernière (bout droit).
				v = 2
			liste.append(poser(z, nom, Vector2i(x, de.y), v))    #   Posé.
	elif de.x == a.x:                                            # LIGNE VERTICALE :
		var nom_v := famille + "_v"                              #   le morceau vertical (ex : "cloture_v").
		if not CatalogueDecors.DECORS.has(nom_v):                #   Pas de morceau vertical pour cette famille :
			push_error("Pas de ligne verticale pour « %s »" % famille)  # on prévient.
			return liste
		var y0 := mini(de.y, a.y)                                #   La case la plus haute,
		var y1 := maxi(de.y, a.y)                                #   la plus basse.
		for y in range(y0, y1 + 1):                              #   Chaque case de la ligne...
			var v := 1                                           #   ... un morceau du milieu,
			if y == y0 and y0 != y1:                             #   sauf en haut
				v = 0
			elif y == y1 and y0 != y1:                           #   et en bas.
				v = 2
			liste.append(poser(z, nom_v, Vector2i(de.x, y), v))  #   Posé.
	else:                                                        # Ni horizontale ni verticale :
		push_error("poser_ligne : la ligne doit être droite")    # on prévient.
	return liste                                                 # Les morceaux posés.


# Pose un enclos de clôture rectangulaire (coins + côtés), avec un portail optionnel dans le côté du bas.
# rect : les cases du coin haut-gauche à la taille (au moins 3 x 3). porte : colonne du portail (depuis la gauche), -1 = aucun.
static func poser_enclos(z: Zone, rect: Rect2i, porte := -1) -> Array[Decor]:
	var liste: Array[Decor] = []                                 # Les morceaux posés.
	var g := rect.position.x                                     # Colonne de gauche.
	var d := rect.end.x - 1                                      # Colonne de droite.
	var h := rect.position.y                                     # Rangée du haut.
	var b := rect.end.y - 1                                      # Rangée du bas.
	liste.append(poser(z, "cloture_coin", Vector2i(g, h), 0))   # Coin haut-gauche.
	liste.append(poser(z, "cloture_coin", Vector2i(d, h), 1))   # Coin haut-droit.
	liste.append(poser(z, "cloture_coin", Vector2i(g, b), 2))   # Coin bas-gauche.
	liste.append(poser(z, "cloture_coin", Vector2i(d, b), 3))   # Coin bas-droit.
	for x in range(g + 1, d):                                    # Les côtés du haut et du bas (sans les coins).
		liste.append(poser(z, "cloture_h", Vector2i(x, h), 1))   # En haut.
		if porte >= 1 and x >= g + porte and x <= g + porte + 2:  # La place du portail (3 cases) :
			if x == g + porte:                                   #   posé une seule fois, à sa 1re case.
				liste.append(poser(z, "portail", Vector2i(x, b)))
		else:
			liste.append(poser(z, "cloture_h", Vector2i(x, b), 1))  # En bas.
	for y in range(h + 1, b):                                    # Les côtés gauche et droit.
		liste.append(poser(z, "cloture_v", Vector2i(g, y), 1))   # À gauche.
		liste.append(poser(z, "cloture_v", Vector2i(d, y), 1))   # À droite.
	return liste                                                 # Tous les morceaux.


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	construire()                                                 # Le dessin (et la lumière).
	zone = get_parent() as Zone                                  # La carte = le parent, d'habitude...
	if zone == null and is_inside_tree():                        # ... sinon on la cherche.
		zone = get_tree().get_first_node_in_group("zone") as Zone
	if zone:                                                     # Si on a trouvé une carte :
		for c in cases_bloquees():                               #   chaque case bloquée...
			zone.occuper(c, self)                                #   ... est prise par l'objet,
			_cases_prises.append(c)                              #   et on s'en souvient pour la rendre.


# Quand l'objet disparaît, il rend ses cases à la carte.
func _exit_tree() -> void:
	if zone:                                                     # S'il y a une carte...
		for c in _cases_prises:                                  # ... chaque case prise...
			zone.liberer(c, self)                                # ... redevient libre.
	_cases_prises.clear()                                        # Plus aucune case prise.


# Fabrique le dessin d'après la fiche du catalogue.
func construire() -> void:
	fiche = CatalogueDecors.fiche(type)                          # La fiche de l'objet.
	if fiche.is_empty():                                         # Nom inconnu :
		push_error("Décor inconnu : « %s »" % type)              #   on prévient,
		return                                                   #   et on ne dessine rien.
	if fiche.get("melange", false) and variante == 0:            # Fiche « melange » (hautes herbes) : le dessin dépend de la case,
		variante = variante_melangee(case_ancrage(), fiche.get("variantes", []).size() + 1)   # (toujours le même pour une case donnée).
	var image := _texture(fiche["image"])                        # La grande planche d'images.
	var region := CatalogueDecors.region_de(type, variante)      # Le rectangle de cet objet dans la planche.
	var coin := coin_dessin(region)                              # Où poser le coin haut-gauche du dessin.
	if fiche.get("au_sol", false):                               # Objet tout plat :
		z_index = Z_AU_SOL                                       #   toujours sous les personnages.
	if fiche.has("images"):                                      # Objet animé :
		_images = fiche["images"]                                #   ses images.
	var pied := int(fiche.get("pied", PIED_PAR_DEFAUT))          # Le bas qui reste opaque (objets hauts).
	if fiche.get("haut", false) and _images.is_empty() and region.size.y > pied:  # OBJET HAUT : deux morceaux.
		var haut := Rect2(region.position, Vector2(region.size.x, region.size.y - pied))  # Le haut du rectangle,
		var bas := Rect2(region.position + Vector2(0, haut.size.y), Vector2(region.size.x, pied))  # le bas.
		dessin_haut = _ajouter_morceau("Haut", image, haut, coin)   # La partie haute (qui s'efface).
		dessin = _ajouter_morceau("Pied", image, bas, coin + Vector2(0, haut.size.y))  # Le pied (toujours opaque).
	elif fiche.has("battant"):                                   # PORTAIL : le dessin SANS le battant, puis le battant à part (il s'ouvre).
		var b: Rect2 = fiche["battant"]                          #   Le battant, dans le dessin (ex : les 32 px du milieu).
		dessin = _ajouter_morceau("Dessin", image, Rect2(region.position, Vector2(b.position.x, region.size.y)), coin)   # À gauche du battant.
		var droite := b.end.x                                    #   Ce qui reste à droite du battant :
		_ajouter_morceau("Droite", image, Rect2(region.position + Vector2(droite, 0), Vector2(region.size.x - droite, region.size.y)), coin + Vector2(droite, 0))
		battant = _ajouter_morceau("Battant", image, Rect2(region.position + b.position, b.size), coin + b.position)   # Placé par son bord gauche = la charnière.
	else:                                                        # OBJET NORMAL : un seul morceau.
		dessin = _ajouter_morceau("Dessin", image, region, coin)
	var calque_linge: Sprite2D = null                            # Garde le dernier calque ajouté (ex : linge suspendu).
	for calque in fiche.get("calques", []):                      # Les morceaux en plus (le linge...).
		calque_linge = _ajouter_morceau("Calque", image, calque["region"], coin + calque["position"])
	if fiche.has("lumiere"):                                     # Une lumière ?
		var reglages: Dictionary = fiche["lumiere"]              #   Ses réglages.
		lumiere = Lumiere.new()                                  #   Une nouvelle lumière...
		lumiere.name = "Lumiere"
		lumiere.rayon = reglages.get("rayon", 96.0)              #   ... sa taille,
		lumiere.couleur_lumiere = reglages.get("couleur", Color(1.0, 0.78, 0.45))  # sa couleur,
		lumiere.puissance = reglages.get("puissance", 1.0)       #   son intensité,
		lumiere.scintille = reglages.get("scintille", false)     #   si elle vacille,
		lumiere.nuit_seulement = reglages.get("nuit_seulement", true)  # si elle s'éteint le jour,
		lumiere.position = reglages.get("position", Vector2(16, -16))  # sa place (depuis le pied de l'objet).
		add_child(lumiere)                                       #   Ajoutée à l'objet.
	_equiper_effets_vivants(image, calque_linge)                 # Vent, vitre de lanterne, fumée et braises (dehors seulement).
	set_process(not _images.is_empty())                          # Seuls les objets animés travaillent à chaque image.


# Retourne la Zone parente (ou null si hors carte). Utilisable même pendant construire().
func _zone_actuelle() -> Zone:
	if zone != null:
		return zone
	return get_parent() as Zone


# Équipe ce décor d'effets vivants (vent, vitre de lampadaire, fumée/braises) sans rien mettre en intérieur.
func _equiper_effets_vivants(image: Texture2D, calque_linge: Sprite2D) -> void:
	var z := _zone_actuelle()                                    # Carte qui contient l'objet (null en test isolé).
	var dehors := z == null or z.exterieur                       # Vrai dehors ; faux dans une maison.
	if type == "lampadaire" and lumiere != null and dessin_haut != null:   # Vitre lumineuse et halo centré sur la lanterne :
		vitre_allumee = _ajouter_morceau_sur(dessin_haut, "VitreAllumee", image, VITRE_LANTERNE, Vector2.ZERO)
		var mat_vitre := CanvasItemMaterial.new()                # La vitre brille la nuit sans être assombrie.
		mat_vitre.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		vitre_allumee.material = mat_vitre
		var halo_vitre := Node2D.new()                           # Lueur douce centrée sur la vitre (Node2D pour ne pas fausser les rects).
		halo_vitre.name = "HaloVitre"
		halo_vitre.position = Vector2(VITRE_LANTERNE.size.x * 0.5, 16.0)   # Centre exact du verre (x=16, y=-80 du décor).
		var mat_halo := CanvasItemMaterial.new()
		mat_halo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		mat_halo.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		halo_vitre.material = mat_halo
		halo_vitre.draw.connect(func() -> void: halo_vitre.draw_texture_rect(Lumiere._halo(), Rect2(-24, -24, 48, 48), false, Color(1.0, 0.72, 0.30, 0.55)))
		dessin_haut.add_child(halo_vitre)
		var maj_lampe := func(on: bool) -> void:                 # Allume/éteint la vitre et son petit halo en même temps que Lumiere.
			vitre_allumee.visible = on
			halo_vitre.visible = on
		maj_lampe.call(lumiere.est_allumee())
		lumiere.etat_change.connect(maj_lampe)
	if not dehors:                                               # Rien d'autre dans les intérieurs (ni vent, ni fumée).
		return
	if type in ["herbe_haute", "herbe_dense"]:                   # Hautes herbes : se balancent depuis le pied.
		appliquer_vent(dessin, 1.0, false, 2.0)
	elif type.begins_with("fleurs_"):                            # Fleurs : léger balancement depuis la base.
		appliquer_vent(dessin, 1.0, false, 1.7)
	elif type in ARBRES_VENT and dessin_haut != null:            # Arbres : seul le feuillage (Haut) bouge, le tronc (Pied) reste fixe.
		appliquer_vent(dessin_haut, 1.4, false, 1.5)
	elif type == "corde_a_linge" and calque_linge != null:       # Corde à linge : seul le linge pendu bouge, accroché par le haut.
		appliquer_vent(calque_linge, 1.8, true, 2.1)
	if type == "forge":                                          # Forge extérieure : fumée au sommet de la cheminée + braises devant le foyer.
		var fumee_forge: Node2D = SCRIPT_FUMEE.new()
		fumee_forge.name = "FumeeForge"
		fumee_forge.mode = "forge_fumee"
		fumee_forge.position = Vector2(32, -118)
		add_child(fumee_forge)
		var braises_forge: Node2D = SCRIPT_FUMEE.new()
		braises_forge.name = "BraisesForge"
		braises_forge.mode = "braises"
		braises_forge.position = Vector2(32, -26)
		add_child(braises_forge)
	elif type == "brasero":                                      # Brasero : fumée légère + petites braises.
		var fumee_brasero: Node2D = SCRIPT_FUMEE.new()
		fumee_brasero.name = "FumeeBrasero"
		fumee_brasero.mode = "brasero"
		fumee_brasero.position = Vector2(16, -24)
		add_child(fumee_brasero)
		var braises_brasero: Node2D = SCRIPT_FUMEE.new()
		braises_brasero.name = "BraisesBrasero"
		braises_brasero.mode = "braises"
		braises_brasero.position = Vector2(16, -16)
		add_child(braises_brasero)


# Applique le shader de vent partagé sur un Sprite2D découpé par région (réutilisé aussi par maison.gd pour les enseignes).
static func appliquer_vent(sprite: Sprite2D, amplitude := 1.0, fixe_haut := false, vitesse := 1.8) -> void:
	if sprite == null or sprite.texture == null or not sprite.region_enabled:
		return
	var taille_tex := sprite.texture.get_size()                  # Taille de l'atlas pour normaliser la région UV.
	if taille_tex.x <= 0.0 or taille_tex.y <= 0.0:
		return
	var r := sprite.region_rect                                  # Rectangle découpé dans l'atlas.
	var cle := "%s|%s|%.2f|%s|%.2f" % [sprite.texture.resource_path, r, amplitude, fixe_haut, vitesse]
	var mat: ShaderMaterial = _materiaux_vent.get(cle)           # Réutilise le matériau s'il existe déjà.
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = SHADER_VENT
		mat.set_shader_parameter("uv_zone", Vector4(r.position.x / taille_tex.x, r.position.y / taille_tex.y, r.size.x / taille_tex.x, r.size.y / taille_tex.y))
		mat.set_shader_parameter("taille_px", r.size)
		mat.set_shader_parameter("amplitude", amplitude)
		mat.set_shader_parameter("vitesse", vitesse)
		mat.set_shader_parameter("fixe_haut", 1.0 if fixe_haut else 0.0)
		mat.set_shader_parameter("force_vent", _force_vent_courante)
		_materiaux_vent[cle] = mat
	sprite.material = mat


# Met à jour la force du vent sur tous les matériaux partagés (appelé par Meteo).
static func regler_vent(force: float) -> void:
	if is_equal_approx(force, _force_vent_courante):             # Évite les mises à jour inutiles si la force n'a pas bougé.
		return
	_force_vent_courante = force
	for mat in _materiaux_vent.values():
		if is_instance_valid(mat):
			(mat as ShaderMaterial).set_shader_parameter("force_vent", force)


# (fiche « melange ») Le numéro du dessin pour cette case, parmi « nombre » : mélangé, mais toujours le même au même endroit.
static func variante_melangee(c: Vector2i, nombre: int) -> int:
	return posmod(c.x * 7 + c.y * 13 + (c.x * c.y) % 5, maxi(nombre, 1))   # Un calcul simple qui saute d'un dessin à l'autre.


# Où poser le coin haut-gauche du dessin (depuis la position de l'objet).
func coin_dessin(region: Rect2) -> Vector2:
	if fiche.has("decalage"):                                    # La fiche le dit : on obéit.
		return fiche["decalage"]
	if fiche.get("aligne_tuile", false):                         # Clôtures : on garde la place dans la tuile de 32 px,
		var dans_tuile := Vector2(fmod(region.position.x, CASE), fmod(region.position.y, CASE))  # (où est le dessin dans sa tuile)
		return dans_tuile + Vector2(0, -CASE + int(fiche.get("descente", 0)))  # tuile posée sur la case, un peu descendue.
	var gauche := 0                                              # Sinon : centré sur les cases de l'objet.
	var droite := 0                                              # (les colonnes extrêmes de ses cases)
	for c in fiche.get("cases", CatalogueDecors.UNE):            # Chaque case de l'objet...
		gauche = mini(gauche, c.x)                               # ... la plus à gauche,
		droite = maxi(droite, c.x)                               # ... la plus à droite.
	var milieu := (gauche + droite + 1) * CASE / 2.0             # Le milieu de ces colonnes, en pixels.
	return Vector2(floorf(milieu - region.size.x / 2.0), -region.size.y)  # Centré, et le bas posé sur le sol.


# Ajoute un morceau d'image sur un parent donné, son coin haut-gauche à cet endroit.
func _ajouter_morceau_sur(parent: Node, nom: String, image: Texture2D, region: Rect2, coin: Vector2) -> Sprite2D:
	var s := Sprite2D.new()                                      # Un nouveau morceau.
	s.name = nom                                                 # Son nom (pratique pour les tests).
	s.texture = image                                            # La planche.
	s.region_enabled = true                                      # On n'en montre qu'un rectangle...
	s.region_rect = region                                       # ... celui-ci.
	s.centered = false                                           # Placé par son coin haut-gauche.
	s.position = coin                                            # À cet endroit.
	parent.add_child(s)                                          # Ajouté au parent choisi.
	return s                                                     # Renvoyé.


# Ajoute un morceau d'image (un rectangle de la planche), son coin haut-gauche à cet endroit.
func _ajouter_morceau(nom: String, image: Texture2D, region: Rect2, coin: Vector2) -> Sprite2D:
	return _ajouter_morceau_sur(self, nom, image, region, coin)


# Charge une image une seule fois (les fois suivantes, on reprend la même).
static func _texture(chemin: String) -> Texture2D:
	if not _textures.has(chemin):                                # Pas encore chargée :
		_textures[chemin] = load(chemin)                         #   on la charge.
	return _textures[chemin]                                     # La texture.


# ------------------------------------------------------------------ CASES

# La case d'ancrage : celle dont le coin bas-gauche est la position de l'objet.
func case_ancrage() -> Vector2i:
	return Vector2i(floori(position.x / CASE), floori(position.y / CASE) - 1)  # Juste au-dessus de la ligne du sol.


# Toutes les cases couvertes par l'objet (sur la carte).
func cases_couvertes() -> Array[Vector2i]:
	var liste: Array[Vector2i] = []                              # La liste à remplir.
	for c in CatalogueDecors.fiche(type).get("cases", CatalogueDecors.UNE):  # Chaque case de la fiche...
		liste.append(case_ancrage() + c)                         # ... placée sur la carte.
	return liste


# Les cases où l'on ne peut pas marcher (sur la carte).
func cases_bloquees() -> Array[Vector2i]:
	var f := CatalogueDecors.fiche(type)                         # La fiche.
	var liste: Array[Vector2i] = []                              # La liste à remplir.
	for c in f.get("bloque", f.get("cases", CatalogueDecors.UNE)):  # Les cases bloquées (par défaut : toutes).
		liste.append(case_ancrage() + c)                         # Placées sur la carte.
	return liste


# ------------------------------------------------------------------ INTERACTION

# Vrai si le héros peut « regarder » cet objet (panneau, tableau des quêtes...).
var texte_perso := ""             # Un texte propre à CET objet (ex : la bibliothèque d'Aldren), sinon celui du catalogue.
var action := ""                  # Une action spéciale quand on appuie sur E (ex : "dormir" pour un lit).
var sur_action := Callable()      # Une fonction appelée quand on appuie sur E (ex : le panneau « Taille du texte » du village d'essai).
var verbe_perso := ""             # Le mot affiché au-dessus de l'objet pour cette fonction (ex : « Changer »).
var souvenir := ""                # Si non vide : regarder cet objet s'en « souvient » (Emotes.souvenirs ; ex : "chapeau" pour l'épouvantail).


func est_interactif() -> bool:
	return texte_perso != "" or action != "" or sur_action.is_valid() or fiche.has("texte")   # Oui s'il a un texte, une action ou une fonction.


# Le texte à afficher quand le héros regarde l'objet ("" s'il n'y en a pas).
func texte() -> String:
	if souvenir != "":                                       # Un objet dont on se souvient (le chapeau de Léna...) :
		Emotes.souvenir_vu(souvenir)                         #   le héros l'a vu (une quête peut avancer).
	return texte_perso if texte_perso != "" else fiche.get("texte", "")


# ------------------------------------------------------------------ TRANSPARENCE (objets hauts)

# Vrai pour un objet haut (arbre, puits...) qui peut cacher le héros.
func est_haut() -> bool:
	return dessin_haut != null                                   # Il a une partie haute.


# Le rectangle (en pixels du monde) de la partie haute.
func rect_haut() -> Rect2:
	if dessin_haut == null:                                      # Pas de partie haute :
		return Rect2()                                           #   rectangle vide.
	return dessin_haut.get_global_transform() * dessin_haut.get_rect()  # Son rectangle, placé dans le monde.


# Le rectangle (en pixels du monde) de tout le dessin.
func rect_dessin() -> Rect2:
	var r := dessin.get_global_transform() * dessin.get_rect()   # Le dessin principal (ou le pied).
	return r.merge(rect_haut()) if dessin_haut else r            # + la partie haute.


# Vrai si un personnage à cette position (ses pieds) est caché par la partie haute de l'objet.
func heros_cache(position_heros: Vector2) -> bool:
	if dessin_haut == null or position_heros.y >= global_position.y:  # Pas haut, ou héros devant : pas caché.
		return false
	var corps := Rect2(position_heros + Vector2(-12, -40), Vector2(24, 52))  # Son corps (comme pour les maisons).
	return corps.intersects(rect_haut())                         # Caché si son corps touche la partie haute.


# À appeler (la zone le fait toute seule) avec la position du héros : la partie haute s'efface s'il est caché derrière.
func maj_transparence(position_heros: Vector2) -> void:
	if fiche.get("ecarte", false):                               # Une touffe d'herbe : elle s'écarte peut-être.
		maj_herbe(position_heros)
	if battant:                                                  # Un portail : il s'ouvre peut-être.
		maj_battant(position_heros)
	if dessin_haut == null:                                      # Objet bas : rien à faire.
		return
	alpha_cible = ALPHA_TRANSPARENT if heros_cache(position_heros) else 1.0  # Transparent ou opaque.
	if not is_equal_approx(dessin_haut.self_modulate.a, alpha_cible):  # Un fondu est nécessaire :
		set_process(true)                                        #   on se réveille pour le faire.


# (herbes) Le héros est-il dans la touffe ? S'il vient d'y entrer, elle se penche loin de lui.
func maj_herbe(position_heros: Vector2) -> void:
	var milieu := global_position + Vector2(CASE / 2.0, -CASE / 2.0)   # Le milieu de la case de la touffe.
	var ecart := position_heros - milieu                         # Où est le héros par rapport à elle.
	var dedans := absf(ecart.x) < CONTACT_HERBE.x and absf(ecart.y) < CONTACT_HERBE.y   # Assez près : il la touche.
	if dedans and not heros_dedans:                              # Il vient d'entrer :
		if absf(ecart.x) > 1.0:                                  #   venu de côté : elle penche de l'autre côté,
			sens_herbe = -signf(ecart.x)
		else:                                                    #   venu d'en haut ou d'en bas : un côté fixe selon la case
			sens_herbe = 1.0 if posmod(int(milieu.x / CASE) + int(milieu.y / CASE), 2) == 0 else -1.0   # (toutes ne penchent pas pareil).
	# DEVANT ou DERRIÈRE le héros (bug du 2026-12-07 : en sortant vers le bas, la touffe restait dessinée sur son ventre) :
	# héros au milieu de la case ou plus haut = la touffe cache ses pieds ; héros plus bas = il passe devant elle.
	z_index = Z_AU_SOL if (ecart.y > 2.0 and absf(ecart.x) < CASE) else 0
	if dedans != heros_dedans:                                   # Il entre ou il sort :
		heros_dedans = dedans
		temps_herbe = 0.0                                        #   le mouvement (re)commence,
		set_process(true)                                        #   on se réveille pour l'animer.


# (portail) Le héros est-il tout près du passage ? Alors le battant s'ouvre ; sinon il se referme.
func maj_battant(position_heros: Vector2) -> void:
	var passage := battant.global_position + Vector2(battant.region_rect.size.x / 2.0, battant.region_rect.size.y - 6.0)   # Le milieu du passage, au sol.
	var ecart := position_heros - passage                        # Où est le héros par rapport au passage.
	var pres := absf(ecart.x) < PORTEE_BATTANT.x and absf(ecart.y) < PORTEE_BATTANT.y and not verrouille   # Assez près (et pas fermé à clé).
	if pres != battant_ouvert:                                   # Ça change :
		battant_ouvert = pres
		set_process(true)                                        #   on se réveille pour l'animer.


# (portail) Ferme à clé (vrai) ou ouvre (faux) : fermé, le passage du milieu est bloqué et le battant ne s'ouvre plus.
func verrouiller(oui: bool) -> void:
	verrouille = oui                                             # On retient l'état.
	var milieu := case_ancrage() + Vector2i(1, 0)                # La case du passage (le milieu des 3 cases du portail).
	var z := get_parent() as Zone                                # La carte.
	if z:
		if oui:
			z.occuper(milieu, self)                              # Fermé : personne ne passe.
		else:
			z.liberer(milieu, self)                              # Ouvert : le passage est libre.
	if oui and battant_ouvert:                                   # Il était ouvert : il se referme.
		battant_ouvert = false
		set_process(true)                                        # (on se réveille pour l'animer)


# (portail) La largeur voulue du battant : repliée (ouvert) ou entière (fermé).
func largeur_battant_voulue() -> float:
	return BATTANT_OUVERT if battant_ouvert else 1.0


# (herbes) Un villageois ou autre personnage passe près de la touffe : elle frémit sans perturber le suivi du héros.
func maj_passage_herbe(qui: Node, pos_monde: Vector2) -> void:
	if not fiche.get("ecarte", false) or qui == null:
		return
	var milieu := global_position + Vector2(CASE / 2.0, -CASE / 2.0)   # Le milieu de la case de la touffe.
	var ecart := pos_monde - milieu                              # Position du passant par rapport à la touffe.
	var dedans := absf(ecart.x) < CONTACT_HERBE.x and absf(ecart.y) < CONTACT_HERBE.y
	var etait := _passants_dedans.has(qui)
	if dedans and not etait:                                     # Il vient d'entrer dans la touffe :
		_passants_dedans.append(qui)
		if not heros_dedans:                                     # Le héros n'y est pas déjà : la touffe penche loin du passant.
			if absf(ecart.x) > 1.0:
				sens_herbe = -signf(ecart.x)
			else:
				sens_herbe = 1.0 if posmod(int(milieu.x / CASE) + int(milieu.y / CASE), 2) == 0 else -1.0
			temps_herbe = 0.0
			set_process(true)
	elif not dedans and etait:                                   # Il vient de sortir de la touffe :
		_passants_dedans.erase(qui)
		if not heros_dedans and _passants_dedans.is_empty():     # Plus personne dedans : elle se redresse en oscillant.
			temps_herbe = 0.0
			set_process(true)


# Vrai s'il reste au moins le héros ou un villageois dans la touffe.
func _quelqu_un_dans_herbe() -> bool:
	if heros_dedans:
		return true
	if _passants_dedans.is_empty():
		return false
	_passants_dedans = _passants_dedans.filter(func(n): return is_instance_valid(n))   # Nettoie d'éventuels nœuds supprimés.
	return not _passants_dedans.is_empty()


# (herbes) L'inclinaison voulue maintenant : penchée si quelqu'un est dedans, sinon un balancement qui se calme.
func penche_herbe() -> float:
	if _quelqu_un_dans_herbe():                                  # Quelqu'un dedans : elle se penche d'un coup, dépasse un peu et revient (un ressort : ça se remarque).
		return sens_herbe * PENCHE_HERBE * (1.0 - exp(-AMORTI_ENTREE * temps_herbe) * cos(BALANCE_HERBE * temps_herbe))
	return sens_herbe * PENCHE_HERBE * exp(-AMORTI_HERBE * temps_herbe) * cos(BALANCE_HERBE * temps_herbe)   # Elle se redresse en oscillant.


# À chaque image (seulement quand il y a un fondu ou une animation) : fondu doux et flammes.
func _process(delta: float) -> void:
	var occupe := false                                          # Vrai s'il reste du travail pour la prochaine image.
	if dessin_haut and not is_equal_approx(dessin_haut.self_modulate.a, alpha_cible):  # Fondu en cours :
		dessin_haut.self_modulate.a = move_toward(dessin_haut.self_modulate.a, alpha_cible, VITESSE_FONDU * delta)  # on avance un peu.
		occupe = true                                            #   (pas encore fini)
	if not _images.is_empty():                                   # Animation :
		_temps += delta                                          #   le temps passe...
		var duree := 1.0 / float(fiche.get("vitesse", 8.0))      #   durée d'une image.
		while _temps >= duree:                                   #   Assez attendu :
			_temps -= duree
			_image = (_image + 1) % _images.size()               #   image suivante (et on recommence à la fin).
			dessin.region_rect = _images[_image]                 #   affichée.
		occupe = true                                            #   (une animation ne finit jamais)
	if temps_herbe >= 0.0:                                       # Une touffe qui bouge :
		temps_herbe += delta                                     #   le temps passe,
		if _quelqu_un_dans_herbe():                              #   quelqu'un dedans : elle se penche doucement,
			skew = penche_herbe()                                #   (le ressort de l'entrée)
			occupe = temps_herbe < DUREE_BALANCE                 #   (fini quand le ressort s'est calmé)
			if not occupe:
				skew = sens_herbe * PENCHE_HERBE                 #   bien penchée, sans bouger.
		elif temps_herbe < DUREE_BALANCE:                        #   tout le monde parti : elle se balance...
			skew = penche_herbe()
			occupe = true
		else:                                                    #   ... puis elle est de nouveau droite.
			skew = 0.0
			temps_herbe = -1.0
	if battant and not is_equal_approx(battant.scale.x, largeur_battant_voulue()):   # Un portail qui s'ouvre ou se ferme :
		battant.scale.x = move_toward(battant.scale.x, largeur_battant_voulue(), VITESSE_BATTANT * delta)   # il pivote un peu.
		occupe = true                                            #   (pas encore fini)
	if not occupe:                                               # Plus rien à faire :
		set_process(false)                                       #   on se met en veille (400 objets ne coûtent rien).
