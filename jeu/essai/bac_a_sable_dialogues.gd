# bac_a_sable_dialogues.gd : le BAC À SABLE des DIALOGUES À CHOIX et des AFFINITÉS (village d'essai, F2 : sortie nord-ouest).
# Trois personnages de démonstration (leurs textes : jeu/dialogues/essai.gd) :
#   - Pell le bavard : une question à 3 réponses (♥ si l'affinité monte, 💢 si elle baisse), et un 2e choix en chaîne ;
#   - Dame Horace : elle dit autre chose selon le MOMENT de la journée et la PLUIE ;
#   - Nella : ce qu'elle dit dépend de l'AFFINITÉ ; un choix « confidence » ne s'ouvre qu'au palier « Ami ».
# J : le journal, onglet « Liens » (→ deux fois) : le palier de chaque personnage, sans chiffre.
# COMMANDES (² puis essai N) : 1 = moment suivant (matin, midi, après-midi, soir, nuit) ; 2 = pluie / beau temps ;
#                               3 = affinité de Nella +1 ; 5 = affinité de Nella -1 ; 4 = tout recommencer.

extends Zone
const AIDE_ESSAI := "² puis essai 1 : moment · essai 2 : pluie · essai 3 : Nella +1 · essai 5 : Nella −1 · essai 4 : recommencer"   # Commandes de ce bac à sable, affichées en haut à gauche (aide_essai.gd).

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_dialogues.tscn"        # Cette carte (le village d'essai y mène).
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur la rue).
const LARGEUR := 30                                                 # Taille de la carte, en cases.
const HAUTEUR := 20                                                 # (20 cases de haut.)
const PELL := "Pell"                                                # Les noms (les mêmes que dans jeu/dialogues/essai.gd).
const HORACE := "Dame Horace"
const NELLA := "Nella"
const CASE_PELL := Vector2i(9, 9)                                   # Leurs places, au bord de la rue.
const CASE_HORACE := Vector2i(15, 9)
const CASE_NELLA := Vector2i(21, 9)
const HEURES := [7.0, 12.0, 15.0, 19.5, 23.0]                       # Essai 1 : une heure de chaque moment de la journée.

var pell: Pnj                                                       # Les trois personnages (pour les tests).
var horace: Pnj
var nella: Pnj


func _init() -> void:
	nom_de_la_zone = "Bac à sable : dialogues et affinités (test)"   # Le nom affiché en arrivant.
	meteo = "village"                                  # La météo du village (la pluie se voit ; essai 2).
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
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)   # la grande rue (gauche-droite).
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	super()                                            # La suite normale d'une zone (calques, tri...).
	Decor.poser(self, "banc", Vector2i(12, 8), 0)                   # Un banc entre Pell et Dame Horace.
	Decor.poser(self, "lampadaire", Vector2i(18, 8), 0)             # Un lampadaire (pour voir la nuit).
	Decor.poser(self, "tonneau", Vector2i(24, 8), 0)                # Un tonneau à côté de Nella.
	for c in [Vector2i(4, 4), Vector2i(26, 4), Vector2i(5, 17), Vector2i(27, 17)]:   # Des arbres au bord.
		Decor.poser(self, "chene", c, 0)
	var aide := Decor.poser(self, "panneau", Vector2i(6, 13), 0)   # Le panneau d'aide.
	aide.name = "PanneauAide"
	aide.texte_perso = "DIALOGUES : parle à Pell (un vrai choix), Dame Horace (l'heure, la pluie) et Nella (l'affinité). Flèches ou souris pour choisir, E pour valider. J puis → → : l'onglet « Liens ». Terminal (²) puis essai : 1 = moment suivant ; 2 = pluie ; 3 = Nella +1 ; 5 = Nella -1 ; 4 = tout recommencer."   # Texte mis à jour sans touches chiffres.
	pell = _pnj(PELL, "bram", CASE_PELL)
	horace = _pnj(HORACE, "mira", CASE_HORACE)
	nella = _pnj(NELLA, "sana", CASE_NELLA)
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_DIALOGUES, Vector2i.DOWN, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# Actions du bac à sable via « essai <n> » dans le terminal dev.
func essai(n: int) -> String:
	match n:                                           # Choisit l'action selon le numéro saisi.
		1:                                             # 1 : le moment suivant.
			var m := moment_suivant()                  # D'abord on change l'heure...
			return "Il est maintenant %s (moment : %s)." % [Horloge.texte(), m]   # ... puis on renvoie l'heure et le moment.
		2:                                             # 2 : pluie / beau temps.
			Meteo.forcee = "" if Meteo.forcee == "pluie" else "pluie"   # Bascule la pluie forcée.
			return "Météo : %s." % Meteo.texte()       # Renvoie la météo résultante.
		3:                                             # 3 : Nella +1.
			return _changer_nella(1)                   # Augmente l'affinité de Nella et renvoie son palier.
		5:                                             # 5 : Nella -1.
			return _changer_nella(-1)                  # Baisse l'affinité de Nella et renvoie son palier.
		4:                                             # 4 : tout recommencer.
			recommencer()                              # Réinitialise affinités, choix, heure et météo.
			return "Tout recommence : affinités à « Inconnu », choix oubliés, heure et météo normales."
		_:                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 à 5)." % n   # Indique les numéros reconnus.


# Passe au moment suivant de la journée (matin → midi → après-midi → soir → nuit → matin). Renvoie son nom.
func moment_suivant() -> String:
	var actuel := Dialogues.moment(Horloge.heure)      # Le moment de maintenant...
	var noms := HEURES.map(func(h): return Dialogues.moment(h))   # (le moment de chaque heure de la liste)
	var i := (noms.find(actuel) + 1) % HEURES.size()   # ... et le suivant.
	Horloge.regler(HEURES[i])
	return Dialogues.moment(Horloge.heure)


# Change l'affinité de Nella (avec sa réaction ♥ / 💢) et renvoie son palier (pas de chiffre, comme dans le jeu).
func _changer_nella(points: int) -> String:
	var change := Amitie.ajouter(NELLA, points)        # Applique le changement d'affinité.
	if change != 0:                                    # Si l'affinité a bougé :
		Dialogues.reagir(nella, change)                #   montre l'émote ♥ ou 💢 sur Nella.
	return "Lien avec Nella : %s." % Amitie.palier(NELLA)   # Renvoie le palier actuel.


# Tout recommence : les affinités des 3 personnages, leurs choix vus, l'heure et la météo.
func recommencer() -> void:
	for nom in [PELL, HORACE, NELLA]:
		Amitie.valeurs.erase(nom)                      # Retour à 5...
		Amitie.rencontres.erase(nom)                   # ... et « Inconnu ».
		Amitie.lieux.erase(nom)                        # ... et lieu de rencontre oublié.
		for cle in Dialogues.vus.keys():               # Leurs choix déjà vus sont oubliés.
			if cle.begins_with(nom + "|"):
				Dialogues.vus.erase(cle)
	Meteo.forcee = ""                                  # La météo normale.
	Horloge.regler(8.0)                                # 8 h du matin.


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# Pose un personnage immobile (ce qu'il dit vient de jeu/dialogues/essai.gd).
func _pnj(nom: String, dessin: String, c: Vector2i) -> Pnj:
	var p := Pnj.new()
	p.name = nom.replace(" ", "")
	p.nom_affiche = nom
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % dessin
	p.se_promene = false                               # Il reste à sa place.
	p.repliques.assign(["..."])                        # (Jamais dit : jeu/dialogues/essai.gd a toujours quelque chose.)
	p.regard = Vector2i.DOWN
	p.position = Vector2(c) * Personnage.TAILLE_CASE
	add_child(p)
	return p
