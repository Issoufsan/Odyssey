# village_essai.gd : le VILLAGE D'ESSAI (touche F2 en jeu), le carrefour de tous les bacs à sable.
# Décision du 2026-12-06 (rapport « Touches et bac à sable ») : chaque fonction garde SON petit bac à sable
# (les agents travaillent en même temps sans se gêner, les cartes restent petites et rapides),
# et ce village les relie : on MARCHE vers chacun, comme d'un village à l'autre (distances courtes).
#
# PLAN (30 x 20 cases) :
#                                   ↑ Nord : Faim         → Est-nord-est : Compagnons
#      Atelier du créateur        (accueil) (puits)
#  ================================+=========== → Est : Bac à sable (arène · sac · animaux)
#  ← Ouest-sud-ouest : Pousser       (panneau de direction, juke-box)
#            ↓ Sud-ouest : Combat              ↓ Sud-est : Boutique
# Retirés du village le 08/12 (rapport : trop chargé ; finis et dans le vrai jeu) : horaires, scènes, émotes,
# météo, sauvegarde, dialogues. Leur bac à sable existe toujours : touches F5, F6, F8, F9, F10 ou terminal « aller ».
# Chaque bac à sable a une sortie à GAUCHE (bord ouest) qui ramène ici.

class_name VillageEssai
extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const LARGEUR := 30                                                # Taille de la carte, en cases.
const HAUTEUR := 20                                                # (20 cases de haut.)

const CHEMIN := "res://jeu/essai/village_essai.tscn"               # Ce village (les bacs à sable y renvoient).
const DEPART := Vector2i(13, 9)                                    # Où l'on arrive avec F2 : devant le panneau d'accueil.
const DEPART_REGARD := Vector2i.UP                                 # (on regarde le panneau)

# Les bacs à sable et leurs sorties : [nom du nœud, cases de la sortie, carte, case d'arrivée là-bas, nom affiché].
const BAC := "res://jeu/essai/bac_a_sable.tscn"                    # Le grand bac à sable (arène, sac, animaux, ombres...).
const HORAIRES := "res://jeu/essai/bac_a_sable_horaires.tscn"      # Le bac à sable des horaires.
const SCENES := "res://jeu/essai/bac_a_sable_scenes.tscn"          # Le bac à sable des scènes animées.
const NOM_BAC := "Bac à sable (arène · sac · animaux)"               # Les noms affichés (bandeau, panneaux).
const NOM_HORAIRES := "Horaires des villageois"
const NOM_SCENES := "Scènes animées"
const EMOTES := "res://jeu/essai/bac_a_sable_emotes.tscn"          # Le bac à sable des émotes et des marqueurs de quête.
const NOM_EMOTES := "Émotes et marqueurs"
const SORTIES := [
	["VersBacASable", Rect2i(29, 9, 1, 3), BAC, Vector2i(1, 10), NOM_BAC],              # À droite (est).
	["VersBoutique", Rect2i(24, 19, 3, 1), BOUTIQUE, Vector2i(1, 11), NOM_BOUTIQUE],   # En bas à droite (sud-est).
	["VersCombat", Rect2i(7, 19, 3, 1), COMBAT, Vector2i(1, 11), NOM_COMBAT],          # En bas à gauche (sud-ouest).
	["VersPousser", Rect2i(0, 14, 1, 3), POUSSER, Vector2i(1, 11), NOM_POUSSER],       # À gauche, plus bas (ouest-sud-ouest).
	["VersFaim", Rect2i(19, 0, 3, 1), FAIM, Vector2i(1, 11), NOM_FAIM],                # En haut (nord).
	["VersCompagnons", Rect2i(29, 3, 1, 3), COMPAGNONS, Vector2i(1, 11), NOM_COMPAGNONS],   # À droite, au nord-est.
]
const COMPAGNONS := "res://jeu/essai/bac_a_sable_compagnons.tscn"    # Le bac à sable des compagnons (Lysa).
const NOM_COMPAGNONS := "Compagnons (Lysa)"
const RETOUR_COMPAGNONS := Vector2i(28, 4)                           # Depuis les compagnons : à droite, juste à côté de la sortie.
const FAIM := "res://jeu/essai/bac_a_sable_faim.tscn"              # Le bac à sable de la faim (héros et Sept).
const NOM_FAIM := "Faim (héros et Sept)"
const RETOUR_FAIM := Vector2i(20, 1)                               # Depuis la faim : en haut, juste sous la sortie.
const POUSSER := "res://jeu/essai/bac_a_sable_pousser.tscn"        # Le bac à sable « pousser et porter » (caisses, objets, énigme).
const NOM_POUSSER := "Pousser et porter"
const RETOUR_POUSSER := Vector2i(1, 15)                            # Depuis « pousser et porter » : bord gauche, juste à côté de la sortie.
const COMBAT := "res://jeu/essai/bac_a_sable_combat.tscn"          # Le bac à sable du combat complet (monstres, herbes, niveaux).
const NOM_COMBAT := "Combat et monstres"
const RETOUR_COMBAT := Vector2i(8, 18)                             # Depuis le combat : en bas à gauche, juste au-dessus de la sortie.
const DIALOGUES := "res://jeu/essai/bac_a_sable_dialogues.tscn"    # Le bac à sable des dialogues à choix et des affinités.
const NOM_DIALOGUES := "Dialogues et affinités"
const RETOUR_DIALOGUES := Vector2i(5, 1)                           # Depuis les dialogues : en haut à gauche.
const SAUVEGARDE := "res://jeu/essai/bac_a_sable_sauvegarde.tscn"  # Le bac à sable de la sauvegarde (autel, coffre, crypte « donjon »).
const NOM_SAUVEGARDE := "Sauvegarde et autels"
const RETOUR_SAUVEGARDE := Vector2i(20, 18)                        # Depuis la sauvegarde : en bas, juste au-dessus de la sortie.
const BOUTIQUE := "res://jeu/essai/bac_a_sable_boutique.tscn"      # Le bac à sable de la boutique et du journal de quêtes.
const NOM_BOUTIQUE := "Boutique et journal"
const RETOUR_BOUTIQUE := Vector2i(25, 18)                          # Depuis la boutique : en bas à droite.
const METEO := "res://jeu/essai/bac_a_sable_meteo.tscn"            # Le bac à sable de la météo et des saisons.
const NOM_METEO := "Météo et saisons"
const RETOUR_METEO := Vector2i(27, 1)                              # Depuis la météo : en haut à droite.
# Où l'on revient dans le village, en venant de chaque bac à sable (juste à côté de la sortie, jamais dessus).
const RETOUR_BAC := Vector2i(28, 10)                               # Depuis le bac à sable : bord droit.
const RETOUR_HORAIRES := Vector2i(15, 1)                           # Depuis les horaires : en haut.
const RETOUR_SCENES := Vector2i(15, 18)                            # Depuis les scènes : en bas.
const RETOUR_EMOTES := Vector2i(1, 10)                             # Depuis les émotes : bord gauche.

# Le « lieu » de l'ouest (ce n'est pas une sortie : il agit sur place). La taille du texte : Échap > Réglages (panneau retiré le 08/12).
const ATELIER_X := 3                                               # La maison de l'atelier : sa colonne de gauche...
const ATELIER_BAS := 8                                             # ... sa rangée du sol (la porte est en (5, 7), on se tient en (5, 8)).
const NOM_ATELIER := "Atelier du créateur"                         # Le nom sur la porte.
const CASE_ACCUEIL := Vector2i(13, 8)                              # Le panneau d'accueil (au bord de la place).
const CASE_TOUCHES := Vector2i(12, 8)                              # Le panneau « Touches F3-F10 », juste à gauche de l'accueil.
const CASE_DIRECTION := Vector2i(18, 13)                           # Le panneau de direction (calculé).
const FICHIER_TOUCHES_BACS := "user://touches_bacs.cfg"            # Fichier de réglage des touches F3 à F10.
const SECTION_TOUCHES := "touches"                                 # Section du ConfigFile pour les touches.
const DOSSIER_ESSAI := "res://jeu/essai"                           # Dossier où chercher les bacs à sable (*.tscn).
const BACS_PAR_PAGE := 6                                           # Nombre de bacs à sable affichés par page dans la boîte de choix.
const TOUCHES_F: Array[Dictionary] = [                             # Ordre et valeurs par défaut des touches F3 à F10.
	{"cle": "F3", "code": KEY_F3, "chemin": "res://jeu/essai/bac_a_sable.tscn"},
	{"cle": "F4", "code": KEY_F4, "chemin": "res://jeu/essai/bac_a_sable_combat.tscn"},
	{"cle": "F5", "code": KEY_F5, "chemin": "res://jeu/essai/bac_a_sable_dialogues.tscn"},
	{"cle": "F6", "code": KEY_F6, "chemin": "res://jeu/essai/bac_a_sable_meteo.tscn"},
	{"cle": "F7", "code": KEY_F7, "chemin": "res://jeu/essai/bac_a_sable_boutique.tscn"},
	{"cle": "F8", "code": KEY_F8, "chemin": "res://jeu/essai/bac_a_sable_sauvegarde.tscn"},
	{"cle": "F9", "code": KEY_F9, "chemin": "res://jeu/essai/bac_a_sable_horaires.tscn"},
	{"cle": "F10", "code": KEY_F10, "chemin": "res://jeu/essai/bac_a_sable_scenes.tscn"},
]
const APPARENCE_JIN := "res://assets/graphismes/lpc/personnages/pnj/jin/standard"     # Apparence choisie pour Jin (A).
const APPARENCE_LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"   # Apparence choisie pour Lysa (C).
const APPARENCE_SEPT := "res://assets/graphismes/lpc/personnages/pnj/sept/standard"   # Apparence choisie pour Sept (AB1).
const CASE_JIN := Vector2i(17, 9)                                  # Place de Jin sur la place (à l'est).
const CASE_LYSA := Vector2i(14, 13)                                # Place de Lysa sur la place (au sud).
const CASE_SEPT := Vector2i(15, 8)                                 # Place de Sept près du panneau d'accueil.
const REPLIQUES_JIN: Array[String] = [                             # Courte présentation de Jin (E).
	"Hé, inutile de fixer mon sac : moi, c'est Jin !",
	"Ne traîne pas en chemin : je serai rang S avant toi !",
]
const REPLIQUES_LYSA: Array[String] = [                            # Courte présentation de Lysa (E).
	"... Appelle-moi Lysa, et ne cherche pas à voir sous cette capuche.",
	"Mes flèches parlent pour moi ; mon passé ne regarde personne.",
]
const REPLIQUES_SEPT: Array[String] = [                            # Courte présentation de Sept (E).
	"... Je m'appelle Sept — tout s'est effacé avant mon réveil, sauf ce chiffre.",
	"L'air frémit doucement autour de nous... Tu le sens aussi ?",
]

var atelier: Maison                                                # L'Atelier du créateur.
var panneau_accueil: Decor                                         # Le panneau d'accueil.
var panneau_touches: Decor                                         # Le panneau « Touches F3-F10 ».
var panneau_direction: Decor                                       # Le panneau de direction.
var fichier_touches_bacs := FICHIER_TOUCHES_BACS                   # Chemin du fichier utilisé (les tests peuvent le changer).
var jin: Pnj                                                       # Le compagnon Jin (choix A).
var lysa: Pnj                                                      # La compagne Lysa (choix C).
var sept: Pnj                                                      # La compagne Sept (AB1).


func _init() -> void:
	nom_de_la_zone = "Village d'essai"                 # Le nom affiché en arrivant.
	for nom in ["Sol", "Obstacles"]:                    # Les deux calques que zone.gd cherche par leur nom.
		var couche := TileMapLayer.new()                # Un calque de tuiles...
		couche.name = nom                               # ... avec son nom...
		couche.tile_set = TUILES                        # ... et les tuiles LPC.
		add_child(couche)                               # (ajouté à la carte)


func _ready() -> void:
	var sol: TileMapLayer = $Sol                       # Le calque du sol.
	for x in LARGEUR:                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))   # La tuile d'herbe.
	var terre := {}                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(1, 10.5), Vector2(31, 10.5)], 2.0)      # la grande rue (de l'ouest jusqu'au bord est),
	Terrain.chemin(terre, [Vector2(12, 10.5), Vector2(19, 10.5)], 4.0)     # la place, au carrefour,
	Terrain.chemin(terre, [Vector2(5.5, 8), Vector2(5.5, 10.5)], 1.4)      # le petit chemin de la porte de l'atelier.
	Terrain.chemin(terre, [Vector2(25.5, 10.5), Vector2(25.5, 21)], 2.0)   # le chemin du sud-est (boutique et journal).
	Terrain.chemin(terre, [Vector2(8.5, 10.5), Vector2(8.5, 21)], 2.0)     # le chemin du sud-ouest (combat et monstres).
	Terrain.chemin(terre, [Vector2(1.5, 10.5), Vector2(1.5, 15.5), Vector2(-1, 15.5)], 1.4)   # le sentier de l'ouest-sud-ouest (pousser et porter).
	Terrain.chemin(terre, [Vector2(20.5, 10.5), Vector2(20.5, -1)], 1.4)   # le sentier du nord (faim).
	Terrain.chemin(terre, [Vector2(28.5, 10.5), Vector2(28.5, 4.5), Vector2(31, 4.5)], 1.4)   # le sentier de l'est-nord-est (compagnons).
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)   # On peint toute la terre, avec de jolis bords.
	super()                                            # La suite normale d'une zone (calques, tri...).
	_sorties()                                         # D'abord les sorties (le panneau de direction les lit).
	_atelier()                                         # L'Atelier du créateur (à gauche, en haut).
	_decors()                                          # Un peu de vie : puits, banc, lampadaires, arbres.
	_panneaux()                                        # Le panneau d'accueil et le panneau de direction.
	_juke_box()                                        # Le juke-box (un orgue) : écouter toutes les musiques.
	_personnages()                                     # Les 3 compagnons choisis : Jin, Lysa et Sept.


# Les 3 sorties vers les bacs à sable (on part avec E, comme entre deux villages).
func _sorties() -> void:
	for info in SORTIES:                               # Chaque sortie de la liste...
		var s := Sortie.new()                          # ... une nouvelle sortie...
		s.name = info[0]                               # (son nom)
		s.cases = info[1]                              # (ses cases)
		s.zone_cible = info[2]                         # (le bac à sable où elle mène)
		s.case_arrivee = info[3]                       # (la case d'arrivée là-bas : au bord gauche, sur la rue)
		s.regard_arrivee = Vector2i.RIGHT              # (on arrive en regardant vers l'intérieur de la carte)
		s.nom_destination = info[4]                    # (le nom dans le bandeau et sur le panneau)
		add_child(s)                                   # ... posée dans le village.


# L'ATELIER DU CRÉATEUR : une petite maison. « Entrer » ouvre le créateur de personnage (par-dessus le jeu).
func _atelier() -> void:
	atelier = Maison.new()                             # Une maison...
	atelier.name = "AtelierCreateur"                   # (son nom)
	atelier.largeur = 5                                # (5 cases de large)
	atelier.porte_colonne = 2                          # (la porte au milieu)
	atelier.fenetres.assign([0, 4])                    # (une fenêtre à chaque bout)
	atelier.style_mur = "blanc"                        # (murs blancs : on la reconnaît)
	atelier.nom_lieu = NOM_ATELIER                     # Le nom dans le bandeau : « Atelier du créateur [E] ».
	atelier.sur_entree = ouvrir_createur               # « Entrer » = ouvrir le créateur.
	atelier.position = Vector2(ATELIER_X, ATELIER_BAS) * Personnage.TAILLE_CASE   # (sa place, en pixels)
	add_child(atelier)                                 # ... posée dans le village.


# Ouvre le créateur de personnage par-dessus le jeu (le jeu est en pause derrière).
# « Commencer » : le héros prend le nouveau look, et reste devant l'atelier. « Retour » : rien ne change.
func ouvrir_createur() -> CreateurPersonnage:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde (il a le héros).
	if monde == null:                                  # (Pas de monde : rien à faire.)
		return null
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()   # L'écran du créateur...
	createur.preparer(monde.heros.look)                # ... qui part du look actuel du héros (s'il en a un).
	get_tree().paused = true                           # Le jeu s'arrête derrière l'écran.
	var couche := monde.hud.get_parent() as CanvasLayer   # La couche du HUD, du nom du lieu et du bandeau (au-dessus du créateur)...
	couche.visible = false                             # ... cachée pendant le créateur (sinon le bandeau et les cœurs passent par-dessus).
	var jeu := get_tree().get_first_node_in_group("jeu")   # Le jeu principal (il porte le chemin du fichier de look).
	var chemin_look: String = jeu.fichier_apparence if jeu != null else ApparenceHeros.FICHIER   # Même chemin que jeu.gd (pour isoler les tests).
	createur.fini.connect(func(look: ApparenceHeros):  # « Commencer » :
		get_tree().paused = false                      #   le jeu reprend,
		couche.visible = true                          #   l'affichage revient,
		monde.heros.habiller(look)                     #   le héros prend le nouveau look,
		look.sauver(chemin_look))                      #   (gardé dans le fichier configuré, pour plus tard)
	createur.annule.connect(func():                    # « Retour » :
		get_tree().paused = false                      #   le jeu reprend,
		couche.visible = true)                         #   l'affichage revient, rien d'autre ne change.
	monde.add_child(createur)                          # L'écran s'affiche (il marche même pendant la pause).
	return createur                                    # (renvoyé pour les tests)


# Un peu de vie sur la place : un puits, un banc, deux lampadaires, des arbres au bord.
func _decors() -> void:
	Decor.poser(self, "puits", Vector2i(19, 7), 0)          # Le puits, au nord-est de la place.
	Decor.poser(self, "banc", Vector2i(10, 8), 0)           # Un banc, au nord-ouest.
	Decor.poser(self, "lampadaire", Vector2i(12, 13), 0)    # Un lampadaire au sud-ouest de la place...
	Decor.poser(self, "lampadaire", Vector2i(18, 8), 0)     # ... et un au nord-est.
	Decor.poser(self, "tonneau", Vector2i(8, 7), 0)         # Un tonneau à côté de l'atelier.
	for c in [Vector2i(24, 4), Vector2i(27, 15), Vector2i(3, 17), Vector2i(10, 17), Vector2i(22, 17)]:   # Des chênes au bord...
		Decor.poser(self, "chene", c, 0)
	for c in [Vector2i(9, 3), Vector2i(21, 3), Vector2i(26, 7)]:                                         # ... et des pommiers.
		Decor.poser(self, "pommier", c, 0)


# Le JUKE-BOX : un orgue au sud-est de la place. E ouvre la liste de toutes les musiques du jeu (voir juke_box.gd).
const CASE_JUKE_BOX := Vector2i(21, 14)                           # Sa case (l'orgue fait 3 cases de large et 2 de haut).
var juke_box: Decor                                               # L'orgue du juke-box.


func _juke_box() -> void:
	juke_box = Decor.poser(self, "orgue", CASE_JUKE_BOX, 0)       # L'orgue...
	if juke_box == null:                                          # (Place prise : pas de juke-box, le test le dira.)
		return
	juke_box.name = "JukeBox"                                     # (son nom)
	juke_box.verbe_perso = "Écouter"                              # Le mot au-dessus : « [E] Écouter ».
	juke_box.sur_action = func():                                 # E : la fenêtre du juke-box s'ouvre.
		var monde := get_tree().get_first_node_in_group("monde")  # (dans le monde, au-dessus du jeu)
		JukeBox.ouvrir(monde if monde else self)


# Le PANNEAU D'ACCUEIL (la liste des zones) et le PANNEAU DE DIRECTION (calculé d'après la carte).
func _panneaux() -> void:
	panneau_accueil = Decor.poser(self, "panneau", CASE_ACCUEIL, 1)   # Le grand panneau, au bord de la place...
	panneau_accueil.name = "PanneauAccueil"            # (son nom)
	panneau_accueil.texte_perso = texte_accueil()      # ... avec la liste des zones (gardée pour les tests et le terminal)...
	panneau_accueil.verbe_perso = "Se rendre"          # ... mais E ouvre la fenêtre « Se rendre » :
	panneau_accueil.sur_action = func():               #   on choisit n'importe quel bac à sable, et on y est.
		var monde := get_tree().get_first_node_in_group("monde")
		FenetreVoyage.ouvrir(monde if monde else self)
	panneau_touches = Decor.poser(self, "panneau", CASE_TOUCHES, 0)   # Le panneau des touches F3-F10, près de l'arrivée.
	if panneau_touches != null:                        # (Posé seulement si la case est libre.)
		panneau_touches.name = "PanneauTouches"        # (son nom)
		panneau_touches.texte_perso = "Touches F3-F10 : choisir le bac à sable de chaque touche."   # Texte de secours.
		panneau_touches.verbe_perso = "Touches F3-F10"   # Le mot au-dessus : « [E] Touches F3-F10 ».
		panneau_touches.sur_action = _ouvrir_menu_touches   # E : ouvre le menu de choix dans la boîte de dialogue.
	panneau_direction = PanneauDirection.poser(self, CASE_DIRECTION, lieux())   # Le panneau de direction.
	panneau_direction.name = "PanneauDirection"        # (son nom)


# Renvoie le nom lisible d'un fichier de bac à sable (depuis FenetreVoyage.NOMS si connu, sinon son nom de fichier).
static func nom_du_bac(chemin: String) -> String:
	for cle in TerminalDev.BACS:                       # On cherche si le chemin correspond à un bac connu du terminal.
		if TerminalDev.BACS[cle][0] == chemin:         # Trouvé :
			return FenetreVoyage.NOMS.get(cle, cle)    #   on renvoie son nom lisible.
	return chemin.get_file().get_basename()            # Sinon, le nom du fichier sans « .tscn ».


# Lit le fichier de réglage des touches F3-F10 et renvoie { "F3": chemin, ... } avec les défauts si absent.
static func lire_touches_bacs(fichier := FICHIER_TOUCHES_BACS) -> Dictionary:
	var resultat := {}                                 # Dictionnaire final : nom de touche -> chemin de scène.
	for info in TOUCHES_F:                             # On commence avec les bacs à sable par défaut.
		resultat[info["cle"]] = info["chemin"]
	var cfg := ConfigFile.new()                        # Le fichier de réglage Godot.
	if cfg.load(fichier) != OK:                        # S'il n'existe pas encore :
		return resultat                                #   on garde les bacs par défaut.
	for info in TOUCHES_F:                             # Pour chaque touche F3 à F10 :
		var cle: String = info["cle"]                  #   nom de la touche (ex : "F3").
		var lu: String = str(cfg.get_value(SECTION_TOUCHES, cle, ""))   # Chemin enregistré, ou vide.
		if lu != "" and ResourceLoader.exists(lu):     # Si la scène existe bien :
			resultat[cle] = lu                         #   elle remplace le bac par défaut.
	return resultat                                    # Renvoie la table complète.


# Enregistre immédiatement le bac à sable choisi pour une touche dans le fichier ConfigFile.
static func sauver_touche_bac(cle: String, chemin: String, fichier := FICHIER_TOUCHES_BACS) -> Error:
	var cfg := ConfigFile.new()                        # Un objet ConfigFile...
	cfg.load(fichier)                                  # ... qui charge les autres touches déjà réglées (si le fichier existe).
	cfg.set_value(SECTION_TOUCHES, cle, chemin)        # Écrit la nouvelle scène pour cette touche.
	return cfg.save(fichier)                           # Enregistre tout de suite sur le disque.


# Liste tous les fichiers de bacs à sable existants dans res://jeu/essai/*.tscn (triés).
static func lister_bacs_existants() -> Array[String]:
	var chemins: Array[String] = []                    # Liste des chemins complets trouvés.
	var dir := DirAccess.open(DOSSIER_ESSAI)           # Ouvre le dossier des essais.
	if dir == null:                                    # Sécurité si le dossier est introuvable.
		return chemins
	dir.list_dir_begin()                               # Début du parcours du dossier.
	var f := dir.get_next()                            # Premier fichier.
	while f != "":                                     # Tant qu'il reste des entrées :
		var nom := f.trim_suffix(".remap")             #   Gère un éventuel suffixe d'export.
		if not dir.current_is_dir() and nom.ends_with(".tscn"):   # Uniquement les scènes .tscn.
			chemins.append("%s/%s" % [DOSSIER_ESSAI, nom])        # Ajoute le chemin complet.
		f = dir.get_next()                             # Entrée suivante.
	dir.list_dir_end()                                 # Fin du parcours.
	chemins.sort()                                     # Tri alphabétique stable.
	return chemins                                     # Renvoie la liste.


# Ouvre le menu « Touches F3-F10 » dans la boîte de dialogue du jeu (sans créer de nouvelle fenêtre).
func _ouvrir_menu_touches() -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Récupère le monde pour sa boîte de dialogue.
	if monde == null:                                  # Sécurité hors monde.
		return
	var reglage := lire_touches_bacs(fichier_touches_bacs)   # Lit les touches actuelles.
	var options: Array[String] = []                    # Les 8 lignes F3 à F10 proposées au joueur.
	for info in TOUCHES_F:                             # Pour chaque touche :
		var cle: String = info["cle"]                  #   ex : "F3".
		options.append("%s : %s" % [cle, nom_du_bac(reglage[cle])])   # ex : "F3 : Bac à sable principal (...)".
	monde.dialogue.ouvrir(["Choisis une touche à régler (F3 à F10)."], "Touches F3-F10", options)   # Affiche la liste.
	_brancher_choix(monde, _sur_touche_choisie.bind(monde))   # Branche le choix de touche et le nettoyage.


# Branche un callback de choix sur la boîte de dialogue, avec nettoyage si le joueur ferme sans choisir.
func _brancher_choix(monde: Monde, sur_choix: Callable) -> void:
	monde.dialogue.choisi.connect(sur_choix, CONNECT_ONE_SHOT)   # Écoute le choix une seule fois.
	monde.dialogue.fini.connect(_deconnecter_si_annule.bind(monde, sur_choix), CONNECT_ONE_SHOT)   # Nettoie si annulé.


# Si la boîte de dialogue se ferme sans choix (ex : Échap), débranche le signal choisi.
func _deconnecter_si_annule(monde: Monde, sur_choix: Callable) -> void:
	if monde.dialogue.choix_fait >= 0:                 # Un choix vient d'être fait : le callback va tourner.
		return
	if monde.dialogue.choisi.is_connected(sur_choix):  # Sinon, on débranche le callback resté en attente.
		monde.dialogue.choisi.disconnect(sur_choix)


# Une touche F3-F10 a été choisie : ouvre la liste paginée des bacs à sable existants (jeu/essai/*.tscn).
func _sur_touche_choisie(index: int, monde: Monde) -> void:
	if index < 0 or index >= TOUCHES_F.size():         # Indice invalide : on s'arrête.
		return
	var cle: String = TOUCHES_F[index]["cle"]          # La touche choisie (ex : "F3").
	_ouvrir_liste_bacs(monde, cle, 0)                  # Ouvre la première page des bacs à sable.


# Affiche une page des bacs à sable existants pour associer la touche "cle" à l'un d'eux.
func _ouvrir_liste_bacs(monde: Monde, cle: String, page: int) -> void:
	var bacs := lister_bacs_existants()                # Tous les fichiers jeu/essai/*.tscn.
	if bacs.is_empty():                                # Sécurité si aucun fichier trouvé.
		return
	var debut := page * BACS_PAR_PAGE                  # Premier indice de cette page.
	var fin := mini(debut + BACS_PAR_PAGE, bacs.size())   # Dernier indice (exclus) de cette page.
	var options: Array[String] = []                    # Libellés affichés dans la boîte de dialogue.
	var actions: Array[Dictionary] = []                # Ce que fait chaque option ("bac", "precedent" ou "suivant").
	for i in range(debut, fin):                        # Ajoute les bacs de cette page.
		var chemin: String = bacs[i]
		options.append(nom_du_bac(chemin))
		actions.append({"type": "bac", "chemin": chemin})
	if page > 0:                                       # Bouton pour revenir à la page précédente.
		options.append("← Page précédente")
		actions.append({"type": "precedent"})
	if fin < bacs.size():                              # Bouton pour voir la page suivante.
		options.append("Page suivante →")
		actions.append({"type": "suivant"})
	monde.dialogue.ouvrir(["%s : choisis le bac à sable." % cle], "Touches F3-F10", options)   # Ouvre la liste.
	_brancher_choix(monde, _sur_bac_choisi.bind(monde, cle, page, actions))   # Branche le choix du bac.


# Traite le choix dans la liste des bacs à sable : change de page ou enregistre la touche tout de suite.
func _sur_bac_choisi(index: int, monde: Monde, cle: String, page: int, actions: Array[Dictionary]) -> void:
	if index < 0 or index >= actions.size():           # Indice invalide : rien à faire.
		return
	var action: Dictionary = actions[index]            # L'action choisie.
	if action["type"] == "precedent":                  # Page précédente :
		_ouvrir_liste_bacs(monde, cle, page - 1)
		return
	if action["type"] == "suivant":                    # Page suivante :
		_ouvrir_liste_bacs(monde, cle, page + 1)
		return
	var chemin: String = action["chemin"]              # Un bac à sable choisi :
	sauver_touche_bac(cle, chemin, fichier_touches_bacs)   # Enregistré tout de suite dans user://touches_bacs.cfg.
	monde.dialogue.ouvrir(["%s réglée sur : %s (enregistré)." % [cle, nom_du_bac(chemin)]], "Touches F3-F10")   # Confirmation.


# Les lieux de l'ouest, montrés sur le panneau de direction : [[nom, case], ...].
func lieux() -> Array:
	return [[NOM_ATELIER, Vector2(atelier.case_de_la_porte())]]


# Le texte du panneau d'accueil : une ligne par zone (les noms viennent des vraies sorties et des vrais lieux).
func texte_accueil() -> String:
	var lignes: Array[String] = ["VILLAGE D'ESSAI : un chemin vers chaque essai."]   # Le titre.
	var details := {                                    # Ce qu'on trouve dans chaque zone.
		NOM_BAC: "combat, sac et coffres, ombres, pont",
		NOM_HORAIRES: "leur journée (F12 = +2 h)",
		NOM_SCENES: "touches 1 et 2",
		NOM_EMOTES: "touches 1 à 9 et 0",
		NOM_METEO: "touches 1 à 5 et 0, F12 = +2 h",
		NOM_BOUTIQUE: "acheter, vendre ; J = journal",
		NOM_SAUVEGARDE: "Échap = pause, autel, crypte",
		NOM_DIALOGUES: "choix, affinités ; touches 1 à 5",
		NOM_COMBAT: "monstres, herbes, niveaux ; C = stats",
		NOM_POUSSER: "caisses, objets à porter, énigme ; R",
		NOM_FAIM: "jauges de faim, manger du sac, nourrir Sept ; M",
		NOM_COMPAGNONS: "Lysa suit, parle, reçoit des cadeaux ; E",
		NOM_ATELIER: "créer son personnage",
	}
	for info in SORTIES:                                # Les bacs à sable...
		lignes.append("· %s : %s." % [info[4], details[info[4]]])
	for l in lieux():                                   # ... puis les lieux de l'ouest.
		lignes.append("· %s : %s." % [l[0], details[l[0]]])
	lignes.append("Le panneau de direction montre où aller. F1 : le vrai jeu.")   # Le mot de la fin.
	return "\n".join(lignes)                            # Une ligne par zone.


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()                        # Un nouveau calque...
	c.name = nom                                       # (son nom)
	c.tile_set = TUILES                                # (les tuiles LPC)
	c.z_index = -10                                    # ... toujours sous les personnages.
	add_child(c)                                       # (ajouté à la carte)
	return c                                           # (renvoyé)


# Pose les 3 personnages choisis (Jin A, Lysa C, Sept AB1) sur la place, sans bloquer les chemins ni les sorties.
func _personnages() -> void:
	jin = _poser_pnj("Jin", CASE_JIN, APPARENCE_JIN, REPLIQUES_JIN)                   # Pose Jin à l'est de la place.
	lysa = _poser_pnj("Lysa", CASE_LYSA, APPARENCE_LYSA, REPLIQUES_LYSA)              # Pose Lysa au sud de la place.
	sept = _poser_pnj("Sept", CASE_SEPT, APPARENCE_SEPT, REPLIQUES_SEPT)              # Pose Sept près du panneau d'accueil.


# Crée et pose un PNJ immobile avec son nom, son apparence LPC et ses répliques de présentation.
func _poser_pnj(nom: String, ou: Vector2i, apparence_pnj: String, lignes: Array[String]) -> Pnj:
	var pnj := PnjPresentation.new()                                                  # Crée le PNJ de présentation.
	pnj.name = nom                                                                    # Nom du nœud dans la scène.
	pnj.nom_affiche = nom                                                             # Nom affiché dans la boîte de dialogue.
	pnj.dossier_apparence = apparence_pnj                                             # Dossier des planches de marche LPC.
	pnj.repliques.assign(lignes)                                                      # Copie les répliques de présentation.
	pnj.se_promene = false                                                            # Reste à sa place sur la place.
	pnj.regard = Vector2i.DOWN                                                        # Regarde vers le bas (de face).
	pnj.position = Vector2(ou) * Personnage.TAILLE_CASE                               # Position en pixels de la case.
	add_child(pnj)                                                                    # Ajoute le PNJ à la carte.
	return pnj                                                                        # Renvoie le PNJ créé.


# PNJ de présentation : ouvre ses propres répliques avec son nom (évite les dialogues d'essai de Lysa).
class PnjPresentation:
	extends Pnj

	var _nom_presentation := ""                                                       # Nom affiché en haut de la boîte.

	# Mémorise le nom d'affichage avant toute interaction.
	func _ready() -> void:
		_nom_presentation = nom_affiche                                               # Garde le nom choisi (Jin, Lysa, Sept).
		super()                                                                       # Initialise le PNJ et son apparence.

	# Ouvre directement les répliques de présentation avec le bon nom quand le héros appuie sur E.
	func parler(heros: Personnage) -> void:
		super.parler(heros)                                                           # S'arrête et se tourne vers le héros.
		var monde := get_tree().get_first_node_in_group("monde") as Monde           # Cherche le monde pour la boîte de dialogue.
		if monde:                                                                     # Si le jeu complet est actif :
			monde.dialogue.ouvrir(repliques, _nom_presentation)                       # affiche le nom et la présentation.
		nom_affiche = ""                                                              # Empêche Dialogues.lancer() de remplacer le texte.
		set_deferred("nom_affiche", _nom_presentation)                                # Restaure le nom pour la suite.

	# Restaure le nom et renvoie [] pour laisser parler() gérer la boîte de dialogue.
	func repliques_pour(_heros: Personnage) -> Array:
		nom_affiche = _nom_presentation                                               # Restaure immédiatement le nom complet.
		return []                                                                     # Vide : heros.gd n'écrase pas la boîte.
