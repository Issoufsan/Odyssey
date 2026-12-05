# bac_a_sable_scenes.gd : le BAC À SABLE des SCÈNES ANIMÉES (cinématiques) : F2 = village d'essai, puis le chemin du sud.
# Une petite place de village avec 2 maisons, un puits, et 2 villageois : Mira (qui attend devant chez elle)
# et Bram (qui se promène). Deux scènes d'essai, écrites avec Cinematique (jeu/scenes/cinematique.gd) :
#   touche 1 : « Ouverture » : la nuit, le ciel se fend, sept lumières éclatent, une voix : « Pardonnez-nous. »,
#              noir, puis Valcreux au matin (prologue, étape 1 de bible/03_scenario.md) ;
#   touche 2 : « Rencontre » : Mira voit le héros (« ! »), marche jusqu'à lui (la caméra la suit), lui parle, et repart.
# (Essai seulement : les scènes iront dans le vrai jeu après validation.)

extends Zone                                                # Une carte (zone.gd), construite par le code.

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const LARGEUR := 30                                                # Taille de la carte, en cases.
const HAUTEUR := 20                                         # (20 cases de haut.)
const PLACE_MIRA := Vector2i(19, 9)                                # Là où Mira attend (devant sa maison).

var mira: Pnj                                                      # La villageoise de la scène « Rencontre ».
var bram: Pnj                                                      # Le villageois qui se promène.
var scene_en_cours: Cinematique = null                             # La scène qui se joue (null = aucune).


func _init() -> void:
	nom_de_la_zone = "Bac à sable : scènes animées (touches 1 et 2)"   # Le nom affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()                # Un calque de tuiles...
		couche.name = nom                               # ... avec son nom...
		couche.tile_set = TUILES                        # ... et les tuiles LPC.
		add_child(couche)                                   # (ajouté à la carte)


func _ready() -> void:
	var sol: TileMapLayer = $Sol                       # Le calque du sol.
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3)) # La tuile d'herbe.
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11), Vector2(30, 11)], 2.0)            # la grande rue (de gauche à droite),
	for porte_x in [8.5, 19.5]:                        # un petit chemin de chaque porte jusqu'à la rue,
		Terrain.chemin(terre, [Vector2(porte_x, 9), Vector2(porte_x, 11)], 1.4) # (chemin étroit, 1,4 case)
	Terrain.chemin(terre, [Vector2(10.5, 14.5), Vector2(19, 14.5)], 3.0)     # et la place, en bas.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE) # On peint toute la terre, avec de jolis bords.
	super()                                            # La suite normale d'une zone (calques, tri...).
	_maison("MaisonBram", 6, 8, 5, 2)                  # Les 2 maisons (portes fermées : on frappe).
	_maison("MaisonMira", 17, 8, 5, 2)                      # (Mira habite à droite, Bram à gauche.)
	Decor.poser(self, "puits", Vector2i(15, 16), 0)    # La place : un puits, un banc, un lampadaire.
	Decor.poser(self, "banc", Vector2i(11, 16), 0)          # (le banc)
	Decor.poser(self, "lampadaire", Vector2i(18, 13), 0)    # (le lampadaire, à l'écart de la case d'arrivée du héros)
	Decor.poser(self, "tonneau", Vector2i(22, 9), 0)   # Un tonneau à côté de chez Mira.
	mira = _pnj("Mira", "mira", PLACE_MIRA, false, ["Touche 2 : je viens te parler (scène « Rencontre »)."])   # Mira reste à sa place.
	bram = _pnj("Bram", "bram", Vector2i(10, 15), true, ["Touche 1 : la scène d'ouverture du jeu."])          # Bram se promène.
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_SCENES, Vector2i.UP, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# Les touches 1 et 2 lancent les scènes (sauf si une scène, un dialogue ou un passage est déjà en cours).
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):   # Seulement un appui de touche.
		return
	if event.keycode != KEY_1 and event.keycode != KEY_2 and event.keycode != KEY_KP_1 and event.keycode != KEY_KP_2: # (1 et 2 en haut du clavier, ou sur le pavé numérique)
		return                                         # Une autre touche : pas pour nous.
	var monde := get_tree().get_first_node_in_group("monde") as Monde # Le monde (pour savoir si le héros est occupé).
	if scene_en_cours != null or (monde and monde.heros_bloque()):   # Déjà occupé : on ignore.
		return
	get_viewport().set_input_as_handled()              # (La touche est utilisée ici.)
	if event.keycode == KEY_1 or event.keycode == KEY_KP_1: # Touche 1 ?
		jouer(scene_ouverture())                       # Touche 1 : l'ouverture.
	else:                                                   # Sinon : touche 2.
		jouer(scene_rencontre())                       # Touche 2 : la rencontre.


# Joue une scène (liste d'étapes) et attend qu'elle soit finie. Renvoie quand le héros a repris la main.
func jouer(etapes: Array) -> void:
	scene_en_cours = Cinematique.new()                 # Le « metteur en scène »...
	add_child(scene_en_cours)                          # ... posé dans la carte...
	await scene_en_cours.jouer(etapes)                 # ... joue toutes les étapes, l'une après l'autre.
	scene_en_cours.queue_free()                        # Fini : on le range.
	scene_en_cours = null                                   # Plus de scène en cours : les touches marchent de nouveau.


# ================================================================== SCÈNE 1 : OUVERTURE

# Le prologue, étape 1 : « un ciel qui se fend, sept lumières qui éclatent, une voix de femme :
# « Pardonnez-nous. » Noir. Puis Valcreux, au matin. »
func scene_ouverture() -> Array:
	return [
		["fondu", "vers_noir", 0.8],                                     # L'écran devient noir...
		["appeler", func(): Horloge.regler(23.5)],                       # ... il fait nuit noire...
		["ciel_nocturne"],                                               # ... le ciel étoilé au-dessus de Valcreux qui dort.
		["fondu", "depuis_noir", 2.0],                                   # Le ciel apparaît doucement.
		["attendre", 1.5],                                               # Un moment de calme (les étoiles scintillent).
		["ensemble", [["ciel_se_fend", 3.0], ["tremblement", 1.5, 3.0]]],   # Le ciel se fend, la terre tremble un peu...
		["attendre", 0.6],                                               # ... un silence...
		["ensemble", [["flash", Color(1.0, 0.95, 0.85), 0.6], ["tremblement", 4.0, 1.0], ["sept_lumieres", 4.5]]],   # ... et sept lumières éclatent !
		["texte_ecran", "« Pardonnez-nous. »", 4.0],                     # Une voix de femme.
		["fondu", "vers_noir", 1.5],                                     # Noir.
		["fin_effets"],                                                  # (Le ciel s'en va, derrière le noir.)
		["appeler", func(): Horloge.regler(7.0)],                        # Le matin se lève...
		["zoom", 1.5, 0.0],                                              # ... la caméra, tout près du héros...
		["camera_vers", "heros", 0.0],                      # ... et centrée sur lui...
		["attendre", 0.8],                                  # ... un instant de noir...
		["texte_ecran", "Valcreux, au matin.", 2.6],                     # ... « Valcreux, au matin. »
		["ensemble", [["fondu", "depuis_noir", 2.0], ["zoom", 1.0, 3.0]]],   # L'image revient en reculant doucement.
		["emote", "heros", "...", 1.4],                                  # Le héros se réveille, encore perdu...
		["tourner", "Bram", "haut"],                                     # ... Bram regarde le ciel...
		["emote", "Bram", "?", 1.2],                                     # ... sans comprendre.
		["camera_heros", 0.6],                                           # La caméra revient au héros : à lui de jouer.
	]


# ================================================================== SCÈNE 2 : RENCONTRE

# Mira voit le héros, s'étonne, marche jusqu'à lui (la caméra la suit), lui parle, puis retourne à sa place.
func scene_rencontre() -> Array:
	var heros := (get_tree().get_first_node_in_group("heros") as Heros)   # Le héros (où qu'il soit sur la carte).
	var but := case_a_cote(heros.case, mira.case)      # La case à côté du héros, du côté de Mira.
	return [
		["tourner", mira, heros],                      # Mira se tourne vers le héros...
		["emote", mira, "!", 1.0],                     # ... « ! » : elle l'a vu.
		["camera_suivre", mira],                       # La caméra la suit...
		["deplacer", mira, [but], 96.0],               # ... pendant qu'elle marche jusqu'à lui.
		["tourner", mira, heros],                      # Elle le regarde...
		["tourner", "heros", mira],                    # ... et lui aussi.
		["zoom", 1.3, 0.6],                            # La caméra s'approche un peu.
		["dire", "Mira", ["Ah, te voilà ! Je te cherchais partout.", "Bram dit qu'il a vu des lumières tomber du ciel cette nuit...", "Tu crois qu'il a encore trop bu ?"]], # Elle lui parle (on attend la fin du dialogue).
		["emote", "heros", "...", 1.0],                # Le héros ne sait pas quoi répondre.
		["emote", mira, "♥", 0.9],                     # Mira sourit.
		["dire", "Mira", ["Bon ! Passe me voir plus tard."]], # Le mot de la fin.
		["zoom", 1.0, 0.5],                            # La caméra recule...
		["deplacer", mira, [PLACE_MIRA], 96.0],        # ... Mira retourne devant chez elle...
		["tourner", mira, "bas"],                      # ... et se remet face à la rue.
		["camera_heros", 0.6],                         # La caméra revient sur le héros.
	]


# La case à côté de "cible", du côté de "depuis". On arrive de préférence PAR LE CÔTÉ : les deux personnages
# se voient de profil (plus joli que l'un caché derrière l'autre). Le chemin (d'abord en largeur, puis en hauteur)
# ne passe ainsi jamais par la case de "cible" elle-même.
static func case_a_cote(cible: Vector2i, depuis: Vector2i) -> Vector2i:
	if depuis.x != cible.x:                            # Pas dans la même colonne : on arrive par le côté.
		return cible + Vector2i(signi(depuis.x - cible.x), 0) # (la case à gauche ou à droite, du côté d'où il vient)
	return cible + Vector2i(0, signi(depuis.y - cible.y))   # Même colonne : par le dessus ou le dessous.


# ================================================================== OUTILS DE LA CARTE

# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()                        # Un nouveau calque...
	c.name = nom                                            # (son nom)
	c.tile_set = TUILES                                     # (les tuiles LPC)
	c.z_index = -10                                    # ... toujours sous les personnages.
	add_child(c)                                            # (ajouté à la carte)
	return c


# Pose une maison : son nom, la case du coin bas-gauche, sa largeur, la colonne de la porte.
func _maison(nom: String, x: int, bas: int, largeur: int, porte: int) -> Maison:
	var m := Maison.new()                              # Une maison...
	m.name = nom                                            # (son nom)
	m.largeur = largeur                                     # (sa largeur en cases)
	m.porte_colonne = porte                                 # (la colonne de sa porte)
	m.fenetres.assign([0, largeur - 1])                # ... une fenêtre à chaque bout...
	m.porte_ouvrable = false                           # ... porte fermée (on frappe).
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE   # (sa place, en pixels)
	add_child(m)                                            # (ajoutée à la carte)
	return m


# Pose un villageois : son nom, son dessin, sa case, s'il se promène, ce qu'il dit.
func _pnj(nom: String, dessin: String, c: Vector2i, promeneur: bool, lignes: Array) -> Pnj:
	var p := Pnj.new()                                 # Un villageois...
	p.name = nom                                       # (Son nom : la scène le retrouve grâce à lui.)
	p.nom_affiche = nom                                     # (le nom dans la boîte de dialogue)
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin # (son dessin LPC)
	p.se_promene = promeneur                           # ... qui se promène, ou reste à sa place...
	p.repliques.assign(lignes)                         # ... et ce qu'il dit quand on lui parle.
	p.position = Vector2(c) * Personnage.TAILLE_CASE        # (sa case, en pixels)
	add_child(p)                                            # (ajouté à la carte)
	return p
