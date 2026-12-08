# bac_a_sable_combat.gd : le BAC À SABLE du COMBAT COMPLET (on y va depuis le village d'essai, F2, sortie sud-ouest).
# Tout ce qu'il faut pour essayer le combat avant de le mettre dans le jeu :
#   - des MONSTRES VISIBLES qui errent, voient le héros (cône), le poursuivent, abandonnent (un de chaque sorte) ;
#   - des HAUTES HERBES (en haut à gauche) où l'on tombe sur des monstres au hasard ;
#   - le MAÎTRE D'ARMES, qui donne de l'XP (pour essayer les niveaux et la fenêtre du Système, touche C),
#     soigne, ou remet le héros au niveau 1 ;
#   - GORN, le mini-boss, tout au bout du chemin (à droite) : il faut s'y préparer !
#
# PLAN (40 x 24 cases) :
#     [hautes herbes]   slime     chauve-souris     araignée
#   ← retour ═══════════════════ chemin ═════════════════════ Gorn
#     maître d'armes
#     loup        sanglier        2 gobelins      squelette

extends Zone  # Une carte du monde (zone.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_combat.tscn"           # Cette carte.
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur le chemin).
const LARGEUR := 40                                                 # Taille de la carte, en cases.
const HAUTEUR := 24
const HERBES := Rect2i(2, 2, 9, 6)                                  # Les hautes herbes : x 2 à 10, y 2 à 7.
# Les monstres visibles : [nom du nœud, groupe, case, zone de promenade, regard].
const MONSTRES := [
	["Slime", ["slime"], Vector2i(16, 4), Rect2i(14, 2, 6, 6), Vector2i.DOWN],
	["ChauveSouris", ["chauve_souris", "chauve_souris"], Vector2i(24, 4), Rect2i(22, 2, 6, 6), Vector2i.LEFT],
	["Araignee", ["araignee"], Vector2i(33, 4), Rect2i(30, 2, 7, 6), Vector2i.DOWN],
	["Loup", ["loup"], Vector2i(7, 18), Rect2i(4, 15, 7, 6), Vector2i.RIGHT],
	["Sanglier", ["sanglier"], Vector2i(17, 18), Rect2i(14, 15, 7, 6), Vector2i.UP],
	["Gobelins", ["gobelin", "gobelin"], Vector2i(27, 18), Rect2i(24, 15, 7, 6), Vector2i.LEFT],
	["Squelette", ["squelette"], Vector2i(36, 18), Rect2i(34, 15, 5, 6), Vector2i.UP],
	["Gorn", ["gorn"], Vector2i(37, 10), Rect2i(36, 9, 3, 3), Vector2i.LEFT],
]

var maitre: Pnj                                                     # Le maître d'armes (pour les tests).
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
	for m in MONSTRES:                                 # Les monstres visibles.
		_monstre(m[0], m[1], m[2], m[3], m[4])
	_maitre_d_armes()
	var aide := Decor.poser(self, "panneau", Vector2i(3, 9), 0)   # Le panneau d'aide, au bord du chemin.
	if aide:
		aide.texte_perso = "COMBAT : les monstres voient devant eux (cône). Touche-les PAR DERRIÈRE ou frappe (E) avant d'être vu : tu joues le premier. Pris dans le dos : eux d'abord. Cours (Maj) pour leur échapper. Hautes herbes : rencontres au hasard. C : fenêtre du Système. F12 : +2 h (les monstres battus reviennent après 6 h)."
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_COMBAT, Vector2i.UP, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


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


# Le MAÎTRE D'ARMES : il donne de l'XP, soigne, ou remet au niveau 1 (pour essayer les niveaux).
func _maitre_d_armes() -> void:
	maitre = MaitreArmes.new()
	maitre.name = "MaitreArmes"
	maitre.nom_affiche = "Maître d'armes"
	maitre.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/willem/standard"
	maitre.se_promene = false
	maitre.repliques.assign(["Je t'entraîne. Que veux-tu ?"])
	maitre.position = Vector2(4, 13) * Personnage.TAILLE_CASE
	add_child(maitre)


# Une couche de terrain (terre, herbe haute), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Le maître d'armes : après sa réplique, un choix (XP, soin, remise à zéro).
class MaitreArmes extends Pnj:
	const CHOIX := ["+20 XP", "+150 XP", "Soigne-moi", "Niveau 1"]   # Les réponses possibles.

	func fin_de_discussion() -> void:
		super()
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde == null:
			return
		monde.dialogue.ouvrir(["Choisis ton entraînement."], nom_affiche, CHOIX)
		monde.dialogue.choisi.connect(func(i: int): choisir(monde, i), CONNECT_ONE_SHOT)

	# Applique le choix ; une montée de niveau ouvre la fenêtre du Système.
	func choisir(monde: Monde, i: int) -> void:
		match i:
			0, 1:
				var gagnes := Progression.gagner_xp(20 if i == 0 else 150)   # De l'XP...
				if gagnes > 0:                                               # ... un niveau : la fenêtre du Système.
					FenetreStats.ouvrir(monde, true)
			2:
				EtatHeros.soigner_tout()                                     # Vie et PM pleins.
			3:
				var pieces := EtatHeros.pieces                               # (On garde les pièces.)
				Progression.reinitialiser()                                  # Niveau 1, stats à 5.
				EtatHeros.pv = EtatHeros.pv_max()
				EtatHeros.pieces = pieces
