# bac_a_sable_combat.gd : le BAC À SABLE du COMBAT COMPLET (on y va depuis le village d'essai, F2, sortie sud-ouest).
# Tout ce qu'il faut pour essayer le combat avant de le mettre dans le jeu :
#   - des MONSTRES VISIBLES qui errent, voient le héros (cône), le poursuivent, abandonnent (un de chaque sorte) ;
#   - des HAUTES HERBES (en haut à gauche) où l'on tombe sur des monstres au hasard ;
#   - GORN, le mini-boss, tout au bout du chemin (à droite) : il faut s'y préparer !
#
# PLAN (40 x 24 cases) :
#     [hautes herbes]   slime     chauve-souris     araignée
#   ← retour ═══════════════════ chemin ═════════════════════ Gorn
#     2 loups     sanglier   gobelin seul → 2 gobelins   squelette     (la nuit : le chef gobelin, tout en bas)
#   Au milieu du chemin, des herbes pour se CACHER (sans rencontre) : x 12 à 15, y 13 à 15.

extends Zone  # Une carte du monde (zone.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_combat.tscn"           # Cette carte.
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur le chemin).
const LARGEUR := 40                                                 # Taille de la carte, en cases.
const HAUTEUR := 24
const HERBES := Rect2i(2, 2, 9, 6)                                  # Les hautes herbes : x 2 à 10, y 2 à 7.
const AIDE_ESSAI := "² puis essai 1 : blesser/soigner les monstres · essai 2 : décor · essai 3 : placement · Fuite : les PV restent"   # Aide affichée sous les cœurs.
# Les monstres visibles : [nom du nœud, groupe, case, zone de promenade, regard].
const MONSTRES := [
	["Slime", ["slime"], Vector2i(16, 4), Rect2i(14, 2, 6, 6), Vector2i.DOWN],
	["ChauveSouris", ["chauve_souris", "chauve_souris"], Vector2i(24, 4), Rect2i(22, 2, 6, 6), Vector2i.LEFT],
	["Araignee", ["araignee"], Vector2i(33, 4), Rect2i(30, 2, 7, 6), Vector2i.DOWN],
	["Loup", ["loup"], Vector2i(7, 18), Rect2i(4, 15, 7, 4), Vector2i.RIGHT],
	["Loup2", ["loup"], Vector2i(5, 20), Rect2i(4, 19, 7, 2), Vector2i.UP],
	["GobelinSeul", ["gobelin"], Vector2i(21, 15), Rect2i(20, 14, 4, 4), Vector2i.UP],
	["ChefGobelin", ["chef_gobelin"], Vector2i(30, 21), Rect2i(28, 20, 5, 2), Vector2i.UP],
	["Sanglier", ["sanglier"], Vector2i(17, 18), Rect2i(14, 15, 7, 6), Vector2i.UP],
	["Gobelins", ["gobelin", "gobelin"], Vector2i(27, 18), Rect2i(24, 15, 7, 6), Vector2i.LEFT],
	["Squelette", ["squelette"], Vector2i(36, 18), Rect2i(34, 15, 5, 6), Vector2i.UP],
	["Gorn", ["gorn"], Vector2i(37, 10), Rect2i(36, 9, 3, 3), Vector2i.LEFT],
]

var herbes: HautesHerbes                                            # La zone de rencontres au hasard.


func _init() -> void:
	nom_de_la_zone = "Bac à sable : combat (test)"    # Le nom affiché en arrivant.
	meteo = "village"                                  # Dehors : la météo marche ici aussi (décision du 08/12 ; F11 la force).
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	var sol: TileMapLayer = $Sol
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	var terre := {}                                    # Le chemin de terre, de gauche à droite.
	Terrain.chemin(terre, [Vector2(-1, 11.5), Vector2(41, 11.5)], 2.0)
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	var herbe := {}                                    # Les hautes herbes (herbe foncée et touffue).
	for x in range(HERBES.position.x, HERBES.end.x + 1):
		for y in range(HERBES.position.y, HERBES.end.y + 1):
			herbe[Vector2i(x, y)] = true
	var masques := Terrain.peindre(_couche("HerbeHaute"), herbe, Terrain.HERBE_HAUTE)
	super()                                            # La suite normale d'une zone (calques, tri...).
	var cases_herbe := Terrain.cases_couvertes(masques, 4)   # Les cases entièrement dans l'herbe haute.
	herbes = HautesHerbes.poser(self, cases_herbe, 12, [[["slime"], 50], [["slime", "slime"], 25], [["chauve_souris"], 15], [["slime", "chauve_souris", "slime"], 10]])
	for c in cases_herbe:                              # Quelques touffes (on marche dedans, elles cachent les pieds).
		if (c.x * 7 + c.y * 3) % 4 == 0:
			Decor.poser(self, "herbe_haute", c, 0)
	_herbes_cachette()
	for m in MONSTRES:                                 # Les monstres visibles.
		_monstre(m[0], m[1], m[2], m[3], m[4])
	var aide := Decor.poser(self, "panneau", Vector2i(3, 9), 0)   # Le panneau d'aide, au bord du chemin.
	if aide:
		aide.texte_perso = "COMBAT : observe les monstres avant d'approcher. Les loups chassent à deux, le gobelin seul court prévenir les autres, les faibles s'enfuient si tu es fort, le chef sort la nuit. Cache-toi dans les herbes. Touche-les PAR DERRIÈRE ou frappe (E) avant d'être vu : tu joues le premier. Pris dans le dos : eux d'abord. Cours (Maj) pour leur échapper. Hautes herbes : rencontres au hasard. C : fenêtre du Système. F12 : +2 h (les monstres battus reviennent après 6 h)."
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_COMBAT, Vector2i.UP, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# Des hautes herbes pour se cacher des monstres, sans rencontre au hasard.
func _herbes_cachette() -> void:
	var cases := {}
	for x in range(12, 16):
		for y in range(13, 16):
			cases[Vector2i(x, y)] = true
			Decor.poser(self, "herbe_haute", Vector2i(x, y), 0)
	HautesHerbes.poser(self, cases.keys(), 0)                 # (0 % : aucune rencontre ici)


# Pose un monstre visible.
func _monstre(nom: String, groupe: Array, c: Vector2i, zone_promenade: Rect2i, regard_depart: Vector2i) -> MonstreCarte:
	var m := MonstreCarte.new()
	m.name = nom
	m.groupe = groupe                                  # Les ennemis du combat.
	m.zone_errance = zone_promenade                    # Où il se promène.
	m.regard = regard_depart                           # Où il regarde au début.
	m.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(m)
	return m


# Une couche de terrain (terre, herbe haute), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Commandes « essai 2 » et « essai 3 » : fait tourner le décor (selon le lieu → prairie → forêt → marais → crypte) ou le placement
# (selon la situation = face à face → face à face → groupe) imposés au prochain combat. Renvoie le message à montrer.
static func _changer_essai_combat(decor: bool) -> String:
	if decor:
		EcranCombat.essai_decor = _suivant(EcranCombat.DECORS, EcranCombat.essai_decor)
		return "Décor du combat : " + (EcranCombat.essai_decor if EcranCombat.essai_decor != "" else "selon le lieu")
	EcranCombat.essai_placement = _suivant(EcranCombat.PLACEMENTS.keys(), EcranCombat.essai_placement)
	return "Placement : " + (EcranCombat.essai_placement if EcranCombat.essai_placement != "" else "selon la situation")


# La valeur après « actuel » dans [« », liste...] (on revient à « » après la dernière).
static func _suivant(liste: Array, actuel: String) -> String:
	var tour := [""] + liste
	return tour[(tour.find(actuel) + 1) % tour.size()]


# Actions du bac à sable via « essai <n> » : 1 (blesser/soigner les monstres), 2 (décor), 3 (placement).
func essai(n: int) -> String:
	if n == 2 or n == 3:                                                    # 2 et 3 : décor ou placement du prochain combat.
		return _changer_essai_combat(n == 2)                                # Change le réglage et renvoie le libellé.
	if n != 1:                                                              # Autre numéro : non géré ici.
		return "Essai %d inconnu ici (1 à 3)." % n                          # Indique les numéros reconnus.
	var palier := 1.0                                                       # Palier appliqué aux monstres visibles.
	for enfant in get_children():                                           # Cherche le premier monstre visible...
		if enfant is MonstreCarte and enfant.visible:                       # ... pour décider l'étape du cycle.
			var p := float(enfant.pv) / float(maxi(1, enfant.pv_max))       # Proportion actuelle de vie.
			if enfant.pv >= enfant.pv_max:                                  # Pleine forme :
				palier = 0.7                                                #   passe à 70 % (vert).
			elif p > 0.5:                                                   # Plus de la moitié :
				palier = 0.4                                                #   passe à 40 % (jaune).
			elif p > 0.25:                                                  # Entre 25 % et 50 % :
				palier = 0.2                                                #   passe à 20 % (rouge).
			else:                                                           # Sous 25 % :
				palier = 1.0                                                #   revient à 100 % (barre cachée).
			break                                                           # Un seul monstre suffit pour fixer le palier.
	for enfant in get_children():                                           # Applique ce palier à tous les monstres visibles.
		if enfant is MonstreCarte and enfant.visible:                       # Ignore les monstres déjà battus ou cachés.
			enfant.definir_pv(maxi(1, roundi(enfant.pv_max * palier)))      # Règle les PV et met la barre à jour.
	return "Monstres en pleine forme (barres cachées)." if palier >= 1.0 else "Monstres à %d %% PV." % roundi(palier * 100.0)   # Message pour le terminal.
