# bac_a_sable_boutique.gd : le BAC À SABLE de la BOUTIQUE et du JOURNAL DE QUÊTES (on y va depuis le village d'essai, F2).
#   - la Marchande d'essai, devant son étal : E, puis « Acheter / vendre » ouvre la boutique (fenêtre façon Minecraft) ;
#   - Maëlle, la garde, a un « ! » doré : la quête d'essai en 2 étapes « Un gâteau pour Maëlle »
#     (acheter un gâteau → le lui apporter : la quête est FINIE, 10 pièces). En plus, sans étape ni « ? » :
#     dire ensuite à la marchande que le gâteau a plu (une réplique, +1 d'amitié, une seule fois) ;
#   - J : le journal de quêtes ; en haut de l'écran, le nouvel objectif s'affiche quelques secondes.
# On reçoit 60 pièces en arrivant la première fois.
# COMMANDES (² puis essai N) : 1 = +50 pièces ; 2 = amitié de la marchande +1 (de 0 à 10, puis on revient à 0) ;
#                               3 = tout recommencer (quête, stock, amitié).

extends Zone
const AIDE_ESSAI := "² puis essai 1 : +50 pièces · essai 2 : amitié +1 · essai 3 : tout recommencer"   # Commandes de ce bac à sable, affichées en haut à gauche (aide_essai.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_boutique.tscn"         # Cette carte (le village d'essai y mène).
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur la rue).
const LARGEUR := 30                                                 # Taille de la carte, en cases.
const HAUTEUR := 20                                                 # (20 cases de haut.)
const RETOUR_VILLAGE := VillageEssai.RETOUR_BOUTIQUE                # Où l'on arrive dans le village d'essai en repartant.
const PIECES_DEPART := 60                                           # Les pièces données à la première visite.
const MARCHANDE := "Marchande d'essai"                              # Les noms (les mêmes que dans donnees_quetes.gd).
const GARDE := "Maëlle"
const QUETE := "essai_gateau"                                       # La quête d'essai.
const CASE_MARCHANDE := Vector2i(12, 9)                             # Devant son étal.
const CASE_GARDE := Vector2i(21, 9)                                 # Maëlle, au bord de la rue.

static var pieces_donnees := false                                  # Vrai quand les 60 pièces ont déjà été données.

var marchande: Pnj                                                  # La marchande (pour les tests).
var garde: Pnj                                                      # Maëlle.


func _init() -> void:
	nom_de_la_zone = "Bac à sable : boutique et journal (test)"   # Le nom affiché en arrivant.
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
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)   # la grande rue (gauche-droite),
	Terrain.chemin(terre, [Vector2(10, 9.5), Vector2(23, 9.5)], 2.0)    # la petite place devant l'étal.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	super()                                            # La suite normale d'une zone (calques, tri...).
	Decor.poser(self, "etal_marchand", Vector2i(10, 8), 0)          # L'étal garni de la marchande (nourriture).
	Decor.poser(self, "caisse_legumes", Vector2i(15, 8), 2)         # Une caisse de légumes à côté.
	Decor.poser(self, "tonneau", Vector2i(16, 8), 0)                # Un tonneau.
	Decor.poser(self, "lampadaire", Vector2i(19, 8), 0)             # Un lampadaire sur la place.
	Decor.poser(self, "banc", Vector2i(24, 14), 0)                  # Un banc.
	for c in [Vector2i(4, 4), Vector2i(26, 4), Vector2i(5, 17), Vector2i(27, 17)]:   # Des arbres au bord.
		Decor.poser(self, "chene", c, 0)
	var aide := Decor.poser(self, "panneau", Vector2i(6, 13), 0)   # Le panneau d'aide.
	aide.name = "PanneauAide"
	aide.texte_perso = "BOUTIQUE : parle à la marchande (E), puis « Acheter / vendre ». Clic ou E : acheter (en haut) ou vendre (en bas) ; Maj : toute une pile. JOURNAL : touche J. Terminal (²) puis essai : 1 = +50 pièces ; 2 = amitié de la marchande +1 (prix -1 % par point au-delà de 5) ; 3 = tout recommencer."   # Texte mis à jour sans touches chiffres.
	marchande = _pnj(MARCHANDE, "lena", CASE_MARCHANDE, ["Bonjour ! Du bon pain, des gâteaux, des potions... Regarde donc !"])
	marchande.marchand = "essai"                       # Elle tient la boutique « essai » (donnees_boutiques.gd).
	garde = _pnj(GARDE, "mira", CASE_GARDE, ["Je monte la garde. Rien à signaler !"])
	BAC_A_SABLE.ajouter_retour_village(self, RETOUR_VILLAGE, Vector2i.RIGHT, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.
	if not pieces_donnees:                             # Première visite : des pièces pour essayer.
		pieces_donnees = true
		Sac.ajouter(Sac.PIECES, PIECES_DEPART)


# Actions du bac à sable via « essai <n> » dans le terminal dev : 1 (+50 pièces), 2 (amitié +1), 3 (tout recommencer).
func essai(n: int) -> String:
	match n:                                           # Choisit l'action selon le numéro demandé.
		1:                                             # 1 : ajoute 50 pièces au sac.
			Sac.ajouter(Sac.PIECES, 50)                # Ajoute les 50 pièces.
			return "+50 pièces (tu en as %d)." % Sac.pieces()   # Renvoie le nouveau total.
		2:                                             # 2 : augmente l'amitié de la marchande (retour à 0 après 10).
			var a := Amitie.de(MARCHANDE) + 1          # Calcule le palier suivant.
			Amitie.regler(MARCHANDE, 0 if a > Amitie.MAXI else a)   # Applique la nouvelle affinité.
			return "Amitié avec la marchande : %d / 10. Un gâteau (15 pièces) coûte %d pièces." % [Amitie.de(MARCHANDE), Boutique.prix_achat("gateau", "essai")]
		3:                                             # 3 : remet quête, stock et amitié à zéro.
			recommencer()                              # Réinitialise le bac à sable.
			return "Tout recommence : quête, stock de la marchande, amitié."   # Confirme la remise à zéro.
		_:                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 à 3)." % n   # Indique les numéros reconnus.


# Remet la quête d'essai, le stock et l'amitié comme au début (les autres quêtes ne bougent pas).
func recommencer() -> void:
	Quetes.etats.erase(QUETE)                          # La quête d'essai redevient inconnue...
	Emotes.changer_marqueur(GARDE, "mission")          # ... Maëlle a de nouveau son « ! » doré...
	Emotes.changer_marqueur(MARCHANDE, "")
	Quetes.annonces.quetes_changees.emit()
	Boutique.stocks.erase("essai")                     # ... la marchande retrouve son stock...
	Amitie.regler(MARCHANDE, Amitie.DEPART)            # ... et l'amitié revient à 5.


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Pose un villageois immobile.
func _pnj(nom: String, dessin: String, c: Vector2i, lignes: Array) -> Pnj:
	var p := Pnj.new()
	p.name = nom
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.se_promene = false                               # Il reste à sa place.
	p.repliques.assign(lignes)
	p.regard = Vector2i.DOWN
	p.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(p)
	return p
