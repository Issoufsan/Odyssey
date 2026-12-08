# bac_a_sable_emotes.gd : le BAC À SABLE des ÉMOTES et des MARQUEURS DE QUÊTE (on y va depuis le village d'essai, F2).
# Une petite carte d'essai avec des villageois qui ont chacun leur caractère :
#   - la Chanteuse (♪), le Grincheux (💢, ...), l'Inquiète (💧), la Rêveuse (✦, ?) : émotes « de vie » automatiques ;
#   - le Garde : 💧 quand le héros s'approche ; tout le monde : « ! » si le héros passe en COURANT tout près ;
#   - le Dormeur, dans sa maison : des « Z » sortent de sa porte ;
#   - trois villageois à marqueur : « ! » doré (mission, caché DERRIÈRE une maison : le signe passe au-dessus du toit),
#     « ? » doré (rendre compte), « ! » gris (pas encore).
# COMMANDES (² puis essai N) : 1 à 9 = le héros montre chaque émote ; 0 = les marqueurs changent ; F12 = +2 heures.
# (Essai seulement : ce qui marche ici va ensuite dans Valcreux, les champs et la lisière.)

extends Zone
const AIDE_ESSAI := "² puis essai 1 à 9 : émotes du héros · essai 0 : marqueurs suivants"   # Commandes de ce bac à sable, affichées en haut à gauche (aide_essai.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_emotes.tscn"           # Cette carte (le village d'essai y mène).
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur la rue).
const LARGEUR := 30                                                 # Taille de la carte, en cases.
const HAUTEUR := 20                                                 # (20 cases de haut.)
const RETOUR_VILLAGE := VillageEssai.RETOUR_EMOTES                  # Où l'on arrive dans le village d'essai en repartant (à côté de sa sortie ouest).
const EMOTES_ESSAI := ["!", "?", "...", "♥", "♪", "💢", "💧", "💤", "✦"]   # Les émotes des essais 1 à 9 (dans l'ordre).
const CYCLE_MARQUEURS := ["mission", "rendre", "plus_tard", ""]     # L'essai 0 fait passer chaque marqueur au suivant.

var marques: Array[Pnj] = []                                        # Les villageois à marqueur (pour l'essai 0 et les tests).


func _init() -> void:
	nom_de_la_zone = "Bac à sable : émotes (test)"      # Le nom affiché en arrivant.
	meteo = "village"                                  # Dehors : la météo marche ici aussi (décision du 08/12 ; F11 la force).
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()                # Un calque de tuiles...
		couche.name = nom                               # ... avec son nom...
		couche.tile_set = TUILES                        # ... et les tuiles LPC.
		add_child(couche)


func _ready() -> void:
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)                   # la grande rue (gauche-droite),
	Terrain.chemin(terre, [Vector2(5.5, 8), Vector2(5.5, 11)], 1.4)                     # le chemin de la maison du Dormeur,
	Terrain.chemin(terre, [Vector2(14.5, 8), Vector2(14.5, 11)], 1.4)                   # celui de l'atelier.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	super()                                            # La suite normale d'une zone (calques, tri...).
	# Les 2 maisons, AVANT les villageois (le Dormeur a besoin de sa porte).
	_maison("MaisonDormeur", 3, 8, 5, 2)               # La maison du Dormeur (porte en (5, 7)).
	_maison("Atelier", 12, 8, 6, 2)                    # L'atelier : le Messager est caché DERRIÈRE.
	var aide := Decor.poser(self, "panneau", Vector2i(8, 13), 0)   # Le panneau d'aide.
	aide.texte_perso = "Terminal (²) puis essai 1 à 9 : ton héros montre chaque émote. essai 0 : les marqueurs changent. Cours (Maj) tout près d'un villageois : « ! ». F12 : +2 heures (la nuit : des « Z » sortent de la maison du Dormeur)."   # Texte mis à jour sans touches chiffres.
	Decor.poser(self, "enclume", Vector2i(10, 15), 0)              # L'enclume de la Chanteuse (elle travaille).
	Decor.poser(self, "tonneau", Vector2i(19, 15), 0)              # Un tonneau.
	# Les villageois À CARACTÈRE (émotes de vie, plus souvent qu'au village pour bien les voir).
	_pnj("Chanteuse", "lena", Vector2i(11, 15), ["Je chante en travaillant ! ♪ (une note de temps en temps)"], ["♪"], 6.0)
	_pnj("Grincheux", "roland", Vector2i(14, 14), ["Hmpf. (colère ou silence gêné, de temps en temps)"], ["💢", "..."], 7.0)
	var inquiete := _pnj("Inquiète", "ysolde", Vector2i(18, 14), ["J'ai peur du Bois... (goutte de sueur ; la nuit, encore plus)"], ["💧", "..."], 7.0)
	inquiete.emotes_nuit.assign(["💧"])                # La nuit : seulement la goutte (elle a peur du noir).
	_pnj("Rêveuse", "sana", Vector2i(22, 14), ["J'ai plein d'idées ! (étincelle ou question)"], ["✦", "?"], 8.0)
	var garde := _pnj("Garde", "willem", Vector2i(26, 13), ["Approche-toi : je m'inquiète (goutte) quand tu viens par ici."], [], 25.0)
	garde.emote_approche = "💧"                        # Le garde s'inquiète quand on s'approche (comme Willem à la barrière).
	# Le DORMEUR : il dort toujours, dans sa maison (des « Z » sortent de la porte).
	var dormeur := _pnj("Dormeur", "homme", Vector2i(5, 9), ["Zzz..."], [], 25.0)
	dormeur.horaire = [[0.0, "MaisonDormeur", "dormir"]]   # (Un horaire : il dort jour et nuit.)
	dormeur.etape = -1
	dormeur._se_placer_selon_horaire()                 # Il est tout de suite dans sa maison.
	# Les villageois À MARQUEUR (API : pnj.marqueur = "mission" / "rendre" / "plus_tard" / "").
	marques.append(_pnj("Messager", "bram", Vector2i(14, 4), ["Mon « ! » doré passe AU-DESSUS du toit : on me trouve de loin."], [], 25.0))
	marques.append(_pnj("Rapporteur", "mira", Vector2i(21, 8), ["« ? » doré : tu dois me rendre compte de ta mission."], [], 25.0))
	marques.append(_pnj("Patient", "gaspard", Vector2i(25, 8), ["« ! » gris : j'aurai une mission pour toi... plus tard."], [], 25.0))
	for i in marques.size():                           # Chacun son marqueur :
		marques[i].marqueur = CYCLE_MARQUEURS[i]       # mission, rendre, plus_tard.
	BAC_A_SABLE.ajouter_retour_village(self, RETOUR_VILLAGE, Vector2i.RIGHT, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# Actions du bac à sable via « essai <n> » : 1 à 9 (émotes du héros), 0 (les marqueurs changent).
func essai(n: int) -> String:
	if n == 0:                                         # 0 : chaque marqueur passe au suivant.
		changer_marqueurs()                            # Fait tourner les marqueurs des 3 PNJ.
		return "Marqueurs de quête changés."           # Confirme la mise à jour au terminal.
	if n >= 1 and n <= EMOTES_ESSAI.size():            # 1 à 9 : une émote au-dessus du héros.
		var heros := get_tree().get_first_node_in_group("heros") as Node2D   # Cherche le héros actif.
		if heros == null:                              # Sécurité si aucun héros n'est présent :
			return "Aucun héros en jeu."               #   renvoie un message clair.
		var symbole: String = EMOTES_ESSAI[n - 1]      # Récupère l'émote demandée.
		Emotes.bulle_sur(heros, symbole, 1.6)          # Affiche la bulle au-dessus du héros.
		return "Émote du héros : %s." % symbole        # Indique l'émote déclenchée.
	return "Essai %d inconnu ici (0 à 9)." % n         # Numéro hors plage 0..9.











# Chaque villageois à marqueur passe au marqueur suivant (mission → rendre → plus tard → rien → mission...).
func changer_marqueurs() -> void:
	for p in marques:
		var i := CYCLE_MARQUEURS.find(p.marqueur)      # Son marqueur actuel...
		p.marqueur = CYCLE_MARQUEURS[(i + 1) % CYCLE_MARQUEURS.size()]   # ... le suivant.


# Une couche de terrain (terre, eau...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Pose une maison fermée : son nom (les horaires l'utilisent), la case du coin bas-gauche, sa largeur, la colonne de la porte.
func _maison(nom: String, x: int, bas: int, largeur: int, porte: int) -> Maison:
	var m := Maison.new()
	m.name = nom                                       # Le nom écrit dans les horaires (ex : "MaisonDormeur").
	m.largeur = largeur
	m.porte_colonne = porte
	m.fenetres.assign([0, largeur - 1])                # Une fenêtre à chaque bout.
	m.porte_ouvrable = false                           # Porte fermée : on frappe (« ... dort »).
	m.position = Vector2(x, bas) * Personnage.TAILLE_CASE
	add_child(m)
	return m


# Pose un villageois immobile avec son caractère : ses émotes et leur rythme (secondes en moyenne).
func _pnj(nom: String, dessin: String, c: Vector2i, lignes: Array, emotes: Array, intervalle: float) -> Pnj:
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.se_promene = false                               # Il reste à sa place (on le retrouve facilement).
	p.repliques.assign(lignes)
	p.emotes_caractere.assign(emotes)                  # Ses émotes de caractère...
	p.intervalle_emotes = intervalle                   # ... et leur rythme.
	p.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(p)
	p._avant_emote = randf_range(0.3, 1.0) * intervalle   # Sa 1re émote : bientôt (selon SON rythme).
	return p
