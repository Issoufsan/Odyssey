# bac_a_sable_meteo.gd : le BAC À SABLE de la MÉTÉO et des SAISONS (F2 = village d'essai, puis la sortie en haut à droite).
# Une petite carte d'essai : une rue, une place, 2 maisons, des arbres (dont un sapin, qui ne perd pas ses feuilles)
# et 3 villageois avec un horaire :
#   - Pia FLÂNE sur la place (dehors sans raison) : sous la pluie, elle rentre chez elle ;
#   - Tom TRAVAILLE devant son étal : il reste dehors, même sous la pluie ;
#   - Lou FLÂNE aussi, mais il a une QUÊTE en cours (marqueur) : il reste là, pour ne pas casser la quête.
# COMMANDES (² puis essai N) : 1 = clair, 2 = nuageux, 3 = pluie, 4 = brouillard, 5 = orage, 0 = le hasard du jour ; F12 = +2 h (nuit).
# En quittant le bac à sable, la météo forcée est oubliée (le jeu reprend le hasard du jour).

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const LARGEUR := 30                                                # Taille de la carte, en cases.
const HAUTEUR := 20                                                # (20 cases de haut.)
const PLACE := Vector2i(13, 15)                                    # Le milieu de la place (Pia et Lou y flânent).
const ETAL_TOM := Vector2i(19, 14)                                 # Là où Tom travaille (devant son étal).
const METEOS_ESSAI := {1: "clair", 2: "nuageux", 3: "pluie", 4: "brouillard", 5: "orage", 0: ""}   # Numéro d'essai -> temps forcé.
const NOM_LOU := "Lou (quête)"                                     # Le nom de Lou (son marqueur de quête est rangé à ce nom).

# LES EMPLOIS DU TEMPS : [heure, lieu (case ou nom de maison), action].
const HORAIRE_PIA := [
	[0.0, "MaisonPia", "dormir"],        # La nuit : elle dort.
	[6.0, PLACE, "flaner"],              # 6 h : elle flâne sur la place (toute la journée).
	[21.0, "MaisonPia", "dormir"],       # 21 h : au lit.
]
const HORAIRE_TOM := [
	[0.0, "MaisonTom", "dormir"],        # La nuit : il dort.
	[6.0, ETAL_TOM, "aller"],            # 6 h : il travaille à son étal (un vrai travail : il reste sous la pluie).
	[21.0, "MaisonTom", "dormir"],       # 21 h : au lit.
]
const HORAIRE_LOU := [
	[0.0, "MaisonPia", "dormir"],        # La nuit : il dort (chez Pia, sa sœur).
	[6.0, PLACE + Vector2i(-4, 0), "flaner"],   # 6 h : il flâne à l'ouest de la place (mais il a une quête à donner).
	[21.0, "MaisonPia", "dormir"],       # 21 h : au lit.
]

var indice: Label                                                  # Le texte d'aide en haut de l'écran (météo, touches).


func _init() -> void:
	nom_de_la_zone = "Bac à sable : météo et saisons"   # Le nom affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()                # Un calque de tuiles...
		couche.name = nom                               # ... avec son nom...
		couche.tile_set = TUILES                        # ... et les tuiles LPC.
		add_child(couche)                               # (ajouté à la carte)


func _ready() -> void:
	ombres = true                                      # Les ombres (pour voir qu'elles pâlissent par temps couvert).
	meteo = "village"                                  # LA MÉTÉO (le sujet de ce bac à sable), avec les chances du village.
	var sol: TileMapLayer = $Sol                       # Le calque du sol.
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))   # La tuile d'herbe.
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(-1, 11.5), Vector2(31, 11.5)], 2.0)      # la rue (d'un bord à l'autre),
	Terrain.chemin(terre, [Vector2(5.5, 9), Vector2(5.5, 11.5)], 1.4)       # le petit chemin de la maison de Pia,
	Terrain.chemin(terre, [Vector2(22.5, 9), Vector2(22.5, 11.5)], 1.4)     # celui de la maison de Tom,
	Terrain.chemin(terre, [Vector2(8, 15.5), Vector2(20, 15.5)], 3.0)       # la place,
	Terrain.chemin(terre, [Vector2(13.5, 11.5), Vector2(13.5, 15.5)], 2.0)  # et le chemin de la place.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)   # On peint toute la terre, avec de jolis bords.
	super()                                            # La suite normale d'une zone (calques, tri, ombres, MÉTÉO...).
	_maison("MaisonPia", 4, 8, 4, 1)                   # Les 2 maisons, AVANT les villageois (ils ont besoin de leurs portes).
	_maison("MaisonTom", 20, 8, 5, 2)
	for c in [Vector2i(10, 5), Vector2i(15, 4), Vector2i(27, 5)]:             # Des chênes au nord...
		Decor.poser(self, "chene", c, 0)
	Decor.poser(self, "pommier", Vector2i(3, 17), 0)   # ... un pommier, un arbre rond, un jeune arbre au sud...
	Decor.poser(self, "arbre_rond", Vector2i(25, 18), 0)
	Decor.poser(self, "jeune_arbre", Vector2i(21, 18), 0)
	Decor.poser(self, "sapin", Vector2i(28, 16), 0)    # ... et un sapin (lui ne perd pas ses feuilles).
	Decor.poser(self, "puits", Vector2i(16, 17), 0)    # La place : un puits, un banc, un lampadaire.
	Decor.poser(self, "banc", Vector2i(11, 13), 0)
	Decor.poser(self, "lampadaire", Vector2i(17, 13), 0)
	Decor.poser(self, "caisse_legumes", Vector2i(20, 14), 0)   # L'étal de Tom : une caisse de légumes.
	add_child(Flaques.new())                           # Les flaques d'eau sur la terre : naissent sous la pluie et sèchent après.
	_pnj("Pia", "lena", PLACE, HORAIRE_PIA, ["Il fait bon, je me promène.", "S'il pleut, je rentre vite chez moi !"])
	_pnj("Tom", "bram", ETAL_TOM, HORAIRE_TOM, ["Pluie ou pas, je tiens mon étal.", "Des légumes frais !"])
	var lou := _pnj(NOM_LOU, "mira", PLACE + Vector2i(-4, 0), HORAIRE_LOU, ["J'ai quelque chose à te demander...", "Même sous la pluie, je t'attends ici."])
	lou.marqueur = "mission"                           # Lou a une quête à donner : il ne rentre pas (on ne casse pas la quête).
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_METEO, Vector2i.DOWN, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.
	_texte_d_aide()                                    # Le texte d'aide en haut de l'écran.


func _exit_tree() -> void:
	Meteo.forcee = ""                                  # On quitte le bac à sable : la météo forcée est oubliée.
	Emotes.changer_marqueur(NOM_LOU, "")               # (et le marqueur d'essai de Lou aussi)


# Commandes « essai 1 » à « essai 5 » et « essai 0 » : forcer un temps (ou revenir au hasard du jour).
func essai(n: int) -> String:
	if not METEOS_ESSAI.has(n):                        # Numéro inconnu :
		return "Essai %d inconnu ici (0 à 5)." % n     #   indique la plage attendue.
	Meteo.forcee = METEOS_ESSAI[n]                     # Le temps choisi (fondu de quelques secondes).
	if Meteo.forcee == "":                             # 0 : retour au hasard du jour.
		return "Météo remise au hasard du jour (%s)." % Meteo.temps_actuel()
	return "Météo forcée : %s." % Meteo.forcee         # Confirme la météo forcée.


func _process(delta: float) -> void:
	super(delta)                                       # (la transparence automatique de zone.gd)
	if indice:                                         # Le texte d'aide : le temps et l'heure de maintenant.
		var m := get_node_or_null("Meteo") as Meteo
		var etat := m.temps_visible() if m else "?"
		indice.text = "Météo : %s   (%s)   %s\n² puis essai : 1 clair · 2 nuageux · 3 pluie · 4 brouillard · 5 orage · 0 hasard · F12 +2 h" % [Meteo.texte(meteo), etat, Horloge.texte()]   # Aide mise à jour avec essai.


# Le texte d'aide, en haut de l'écran (une couche au-dessus du jeu : pas assombri la nuit).
func _texte_d_aide() -> void:
	var couche := CanvasLayer.new()                    # Une couche au-dessus du jeu...
	couche.layer = 95
	add_child(couche)
	indice = Label.new()                               # ... avec un texte.
	indice.position = Vector2(6, 44)                     # (sous les cœurs et les pièces)
	indice.add_theme_font_size_override("font_size", 10)
	indice.add_theme_constant_override("outline_size", 4)
	indice.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	couche.add_child(indice)


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()                        # Un nouveau calque...
	c.name = nom                                       # (son nom)
	c.tile_set = TUILES                                # (les tuiles LPC)
	c.z_index = -10                                    # ... toujours sous les personnages.
	add_child(c)                                       # (ajouté à la carte)
	return c                                           # (renvoyé)


# Pose une maison fermée (on frappe) : son nom (les horaires l'utilisent), le coin bas-gauche, sa largeur, la colonne de la porte.
func _maison(nom: String, x: int, bas: int, largeur: int, porte: int) -> Maison:
	var m := Maison.new()                              # Une maison...
	m.name = nom                                       # (le nom écrit dans les horaires)
	m.largeur = largeur                                # (sa largeur)
	m.porte_colonne = porte                            # (la colonne de sa porte)
	m.fenetres.assign([0, largeur - 1])                # (une fenêtre à chaque bout)
	m.porte_ouvrable = false                           # (porte fermée : on frappe)
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE   # (sa place, en pixels)
	add_child(m)                                       # ... posée dans la carte.
	return m                                           # (renvoyée)


# Pose un villageois avec son horaire.
func _pnj(nom: String, dessin: String, c: Vector2i, son_horaire: Array, lignes: Array) -> Pnj:
	var p := Pnj.new()                                 # Un villageois...
	p.name = nom.split(" ")[0]                         # (son nom de nœud : « Pia », « Tom », « Lou »)
	p.nom_affiche = nom                                # (son nom affiché)
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin   # (son dessin)
	p.horaire = son_horaire.duplicate(true)            # (sa copie de l'emploi du temps)
	p.repliques.assign(lignes)                         # (ce qu'il dit)
	p.position = Vector2(c) * Personnage.TAILLE_CASE   # (sa case de départ)
	add_child(p)                                       # ... posé dans la carte.
	return p                                           # (renvoyé)
