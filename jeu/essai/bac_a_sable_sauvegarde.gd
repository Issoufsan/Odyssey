# bac_a_sable_sauvegarde.gd : le BAC À SABLE de la SAUVEGARDE (on y va depuis le village d'essai, F2, sortie sud : « Sauvegarde »).
#   - un AUTEL (statue d'ange) : « [E] Prier » soigne, fait la lumière, retient le point de retour et sauvegarde ;
#   - un COFFRE et des OBJETS AU SOL : on change des choses, on sauvegarde, on recharge, et tout doit être pareil
#     (les objets ramassés ne reviennent pas, le coffre garde ce qu'on y a mis) ;
#   - à droite, l'entrée de la CRYPTE D'ESSAI : une zone « donjon » (bac_a_sable_sauvegarde_donjon.gd) où
#     « Sauvegarder » du menu pause est grisé, sauf près de son autel ;
#   - Échap : le menu pause (Reprendre / Sauvegarder / Journal / Réglages / Retour au menu principal).
# COMMANDES (² puis essai N) : 1 = perdre un cœur (pour voir l'autel soigner) ; 2 = sauvegarde « avant un boss »
#                               (Sauvegarde.auto("boss")) ; 3 = afficher la partie en cours et le point de retour.

extends Zone
const AIDE_ESSAI := "² puis essai 1 : perdre 20 PV · essai 2 : sauvegarde « avant un boss » · essai 3 : infos de la partie"   # Commandes de ce bac à sable, affichées en haut à gauche (aide_essai.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_sauvegarde.tscn"       # Cette carte (le village d'essai y mène).
const DONJON := "res://jeu/essai/bac_a_sable_sauvegarde_donjon.tscn"   # La crypte d'essai (zone « donjon »).
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur la rue).
const LARGEUR := 30                                                 # Taille de la carte, en cases.
const HAUTEUR := 20                                                 # (20 cases de haut.)
const RETOUR_VILLAGE := VillageEssai.RETOUR_SAUVEGARDE              # Où l'on arrive dans le village d'essai en repartant.
const CASE_AUTEL := Vector2i(9, 8)                                  # L'autel, au bord de la rue.
const CASE_COFFRE := Vector2i(15, 8)                                # Le coffre d'essai.
const ENTREE_DONJON := Rect2i(29, 10, 1, 3)                         # La sortie vers la crypte (bord droit).
const RETOUR_DONJON := Vector2i(28, 11)                             # Où l'on revient de la crypte (à côté de la sortie).
# Les objets au sol : [identifiant de l'objet, case, identifiant de l'endroit, nombre].
const OBJETS := [
	["pomme", Vector2i(12, 14), "pomme_1", 2],
	["pain", Vector2i(18, 14), "pain_1", 1],
	["pieces", Vector2i(22, 7), "pieces_1", 15],
	["potion_soin", Vector2i(6, 14), "potion_1", 1],
]

var autel: Autel                                                    # L'autel (pour les tests).
var coffre: Rangement                                               # Le coffre (pour les tests).


func _init() -> void:
	nom_de_la_zone = "Bac à sable : sauvegarde (test)"  # Le nom affiché en arrivant.
	meteo = "village"                                  # Dehors : la météo marche ici aussi (décision du 08/12 ; F11 la force).
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()                # Un calque de tuiles...
		couche.name = nom                               # ... avec son nom...
		couche.tile_set = TUILES                        # ... et les tuiles LPC.
		add_child(couche)                               # (ajouté à la carte)


func _ready() -> void:
	var sol: TileMapLayer = $Sol                       # Le calque du sol.
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))   # (la tuile d'herbe)
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)   # la grande rue (gauche-droite),
	Terrain.chemin(terre, [Vector2(9.5, 9.5), Vector2(9.5, 11.5)], 1.4) # le petit chemin de l'autel,
	Terrain.chemin(terre, [Vector2(15.5, 9.5), Vector2(15.5, 11.5)], 1.4)   # et celui du coffre.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)   # On peint la terre, avec de jolis bords.
	super()                                            # La suite normale d'une zone (calques, tri...).
	autel = Autel.poser_autel(self, CASE_AUTEL)        # L'AUTEL (on prie en se tenant juste en dessous, en (9, 9)).
	coffre = Rangement.poser_coffre(self, CASE_COFFRE, "coffre_essai", [["pomme", 3], ["pain", 2], ["pieces", 10]], "Coffre d'essai")   # Le COFFRE.
	for o in OBJETS:                                   # Les OBJETS AU SOL (ils ne reviennent pas une fois ramassés).
		ObjetAuSol.poser_objet(self, o[0], o[1], o[2], o[3])
	for c in [Vector2i(27, 9), Vector2i(27, 13)]:      # Deux colonnes de pierre de chaque côté de l'entrée de la crypte.
		Decor.poser(self, "colonne", c, 0)
	Decor.poser(self, "torche", Vector2i(26, 9), 0)    # Une torche à l'entrée.
	for c in [Vector2i(3, 4), Vector2i(24, 4), Vector2i(4, 17), Vector2i(25, 17)]:   # Des arbres au bord.
		Decor.poser(self, "chene", c, 0)
	var aide := Decor.poser(self, "panneau", Vector2i(5, 9), 0)   # Le panneau d'aide.
	aide.name = "PanneauAide"
	aide.texte_perso = "SAUVEGARDE : Échap = menu pause (Sauvegarder, 3 emplacements). L'AUTEL (statue) : « Prier » soigne et sauvegarde. Le coffre et les objets au sol restent comme tu les as laissés. À droite : la CRYPTE (donjon) : là, on ne sauvegarde qu'à son autel. Terminal (²) puis essai : 1 = perdre 20 PV ; 2 = sauvegarde « avant un boss » ; 3 = partie en cours et point de retour."   # Texte mis à jour sans touches chiffres.
	BAC_A_SABLE.ajouter_retour_village(self, RETOUR_VILLAGE, Vector2i.UP, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.
	var vers_donjon := Sortie.new()                    # La sortie vers la crypte (bord droit).
	vers_donjon.name = "VersCrypte"
	vers_donjon.cases = ENTREE_DONJON
	vers_donjon.zone_cible = DONJON
	vers_donjon.case_arrivee = Vector2i(9, 10)         # (l'entrée de la crypte, juste au-dessus de sa porte)
	vers_donjon.regard_arrivee = Vector2i.UP
	vers_donjon.nom_destination = "Crypte d'essai (donjon)"
	add_child(vers_donjon)


# Actions du bac à sable via « essai <n> » : 1 (perdre un cœur), 2 (sauvegarde « avant un boss »), 3 (infos).
func essai(n: int) -> String:
	match n:                                           # Choisit l'action selon le numéro saisi.
		1:                                             # Perdre un cœur (pas en dessous d'un demi-cœur).
			EtatHeros.pv = maxi(10, EtatHeros.pv - EtatHeros.PV_PAR_COEUR)   # Retire un cœur en gardant au moins 10 PV.
			return "Aïe ! Il te reste %d PV sur %d. Prie à l'autel pour tout récupérer." % [EtatHeros.pv, EtatHeros.pv_max()]
		2:                                             # Sauvegarde automatique « avant un boss ».
			var ok := Sauvegarde.auto("boss")          # Tente une sauvegarde automatique.
			return "Sauvegarde automatique « avant un boss » : faite." if ok else "Pas de sauvegarde automatique : aucune partie en cours (sauvegarde d'abord avec Échap ou à l'autel)."
		3:                                             # Infos : partie en cours, point de retour.
			var p := Sauvegarde.point_de_retour()      # Lit la zone et la case de retour enregistrées.
			return "Partie en cours : %s. Point de retour après une défaite : %s, case %s." % [str(Sauvegarde.emplacement_actif) if Sauvegarde.emplacement_actif > 0 else "aucune", str(p["zone"]).get_file().get_basename(), p["case"]]
		_:                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 à 3)." % n   # Indique les essais reconnus.


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()                        # Un nouveau calque...
	c.name = nom                                       # (son nom)
	c.tile_set = TUILES                                # (les tuiles LPC)
	c.z_index = -10                                    # ... toujours sous les personnages.
	add_child(c)                                       # (ajouté à la carte)
	return c                                           # (renvoyé)
