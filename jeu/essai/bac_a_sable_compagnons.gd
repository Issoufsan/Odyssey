# bac_a_sable_compagnons.gd : le BAC À SABLE « COMPAGNONS » (F2 = village d'essai, sortie nord-est).
# On y essaie :
#   - Lysa qui suit le héros librement (2 à 3 cases, un peu de côté), contourne les obstacles, le laisse passer ;
#   - à l'arrêt : elle vient à côté de lui, regarde autour d'elle, réagit aux animaux et aux fleurs, puis s'assoit ;
#   - Lysa qui revient près du héros si elle est trop loin ou bloquée ;
#   - E sur Lysa : « Parler » (dialogues à choix + affinité), « Donner un objet » (♥ / 💢), « Attends ici » / « Suis-moi » ;
#   - le COMBAT À DEUX : parler à un monstre au nord de la rue (loup, gelées, gobelins), potions de relève dans le coffre ;
#   - un petit cadre parchemin en haut à droite affichant son état (Suit / Attend ici) et son palier de lien.

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")      # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")         # (pour ajouter_retour_village)
const CHEMIN := "res://jeu/essai/bac_a_sable_compagnons.tscn"          # Cette carte.
const LARGEUR := 30                                                    # Largeur en cases.
const HAUTEUR := 20                                                    # Hauteur en cases.
const DEPART := Vector2i(1, 11)                                        # Case d'arrivée depuis le village d'essai.
const CASE_LYSA := Vector2i(2, 10)                                     # Place de départ de Lysa (près de l'entrée).
const APPARENCE_LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"   # Planches de Lysa C.

# Commandes et touches de ce bac à sable (affichées par aide_essai.gd sous les cœurs).
const AIDE_ESSAI := "E sur Lysa : parler, donner, attendre · E sur un monstre : combat avec elle · R : réinitialiser"

var lysa: Compagnon                                                    # La compagne Lysa.
var cadre_compagnon: CadreCompagnon                                    # Le petit cadre parchemin d'état.


func _init() -> void:
	nom_de_la_zone = "Bac à sable : compagnons (test)"                 # Nom affiché en arrivant et dans l'aide.
	meteo = "village"                                                  # Météo en plein air comme les autres bacs.
	for nom in ["Sol", "Obstacles"]:                                   # Les deux calques attendus par zone.gd.
		var couche := TileMapLayer.new()
		couche.name = nom
		couche.tile_set = TUILES
		add_child(couche)


func _ready() -> void:
	var sol: TileMapLayer = $Sol                                       # Le calque du sol.
	for x in LARGEUR:                                                  # De l'herbe partout.
		for y in HAUTEUR:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3))
	var terre := {}                                                    # Les chemins de terre :
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)  # la grande rue gauche-droite,
	Terrain.chemin(terre, [Vector2(6.5, 8.5), Vector2(10.5, 8.5)], 2.0)  # l'espace du coffre,
	Terrain.chemin(terre, [Vector2(8.5, 8.5), Vector2(8.5, 11.5)], 1.5)  # son accès depuis la rue,
	Terrain.chemin(terre, [Vector2(15.5, 7.0), Vector2(15.5, 16.0)], 1.4)  # le passage autour de la clôture.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)            # Terre peinte sous les personnages.
	super()                                                            # Calques, ombres, météo.
	_poser_decors_et_cadeaux()                                         # Clôture à contourner, arbres, rochers, coffre, objets.
	_poser_lysa()                                                      # Pose la compagne Lysa.
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_COMPAGNONS, Vector2i.LEFT, Rect2i(0, 10, 1, 3))
	cadre_compagnon = CadreCompagnon.new(lysa)                         # Petit cadre parchemin d'état en haut à droite.
	cadre_compagnon.name = "CadreCompagnon"
	add_child(cadre_compagnon)


# Pose la chicane d'obstacles, le campement, le coffre aux cadeaux et les objets au sol.
func _poser_decors_et_cadeaux() -> void:
	Decor.poser_ligne(self, "cloture", Vector2i(15, 9), Vector2i(15, 13))   # Clôture au milieu de la rue : Lysa doit la contourner.
	Decor.poser(self, "rocher", Vector2i(19, 8), 0)                    # Quelques rochers sur le parcours.
	Decor.poser(self, "rocher", Vector2i(19, 14), 1)
	Decor.poser(self, "banc", Vector2i(7, 8), 0)                       # Un banc près du coffre.
	Decor.poser(self, "fleurs_rouges", Vector2i(23, 9), 0)             # Des fleurs et une poule : Lysa y réagit à l'arrêt.
	Animal.placer(self, "poule", Vector2i(24, 15), Rect2i(23, 14, 3, 2))
	Decor.poser(self, "lampadaire", Vector2i(11, 8), 0)                # Un lampadaire pour la nuit.
	for c in [Vector2i(4, 4), Vector2i(26, 4), Vector2i(4, 17), Vector2i(26, 17)]:   # Quelques chênes au bord...
		Decor.poser(self, "chene", c, 0)
	for c in [Vector2i(11, 4), Vector2i(21, 4)]:                        # ... et des pommiers.
		Decor.poser(self, "pommier", c, 0)
	Decor.poser_enclos(self, Rect2i(22, 13, 5, 4), 1)                  # Petit enclos d'essai en bas à droite.
	Rangement.poser_coffre(self, Vector2i(9, 8), "coffre_compagnons",  # Coffre garni de cadeaux (aimés et refusés).
		[["pomme", 3], ["pain", 2], ["potion_soin", 2], ["potion_releve", 3], ["couteau", 1], ["croc_loup", 2], ["fromage", 2], ["trefle", 1], ["dague_rouillee", 1]],
		"Coffre aux cadeaux")
	_mannequin("Loup solitaire", Vector2i(18, 6), ["loup"], "loup",              # Un loup seul au nord de la rue.
		"Un loup solitaire (Ténèbres). Parle-lui pour te battre avec Lysa !")
	_mannequin("Duo de gelées vertes", Vector2i(20, 6), ["slime", "slime"], "slime",   # Deux gelées vertes au nord de la rue.
		"Deux gelées vertes (Plante). Parle-leur pour te battre avec Lysa !")
	_mannequin("Bande de gobelins", Vector2i(22, 6), ["gobelin", "gobelin", "gobelin"], "gobelin",   # Trois gobelins au nord de la rue.
		"Trois gobelins (Plante). Parle-leur pour te battre avec Lysa !")
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(6, 13), "comp_pomme")           # Aimé (♥).
	ObjetAuSol.poser_objet(self, "couteau", Vector2i(8, 13), "comp_couteau")       # Aimé (♥).
	ObjetAuSol.poser_objet(self, "fromage", Vector2i(10, 13), "comp_fromage")      # Refusé (💢).
	ObjetAuSol.poser_objet(self, "trefle", Vector2i(12, 13), "comp_trefle")        # Refusé (💢).
	ObjetAuSol.poser_objet(self, "potion_soin", Vector2i(17, 13), "comp_potion")   # Aimé (♥).
	var panneau := Decor.poser(self, "panneau", Vector2i(5, 13), 1)    # Panneau explicatif.
	panneau.name = "PanneauCompagnons"
	panneau.texte_perso = "COMPAGNONS (essai) : Lysa te suit à 2-3 cases et te laisse passer. Arrête-toi : elle vient près de toi, regarde autour, puis s'assoit.\nAppuie sur E devant elle : Parler, Donner un objet (♥ ou 💢), Attends ici / Suis-moi.\nParle aux monstres pour te battre avec Lysa.\n² puis essai 1 : éloigne Lysa · essai 2 : cadeaux dans le sac · essai 3 : blesser/soigner · R : réinitialiser."   # Texte mis à jour avec la commande essai et les combats.


# Pose un mannequin de combat : on lui parle, il présente l'ennemi puis propose de se battre avec Lysa.
func _mannequin(nom: String, c: Vector2i, liste: Array, dessin: String, texte: String) -> Mannequin:
	var m := Mannequin.new()                                           # Crée le mannequin.
	m.name = nom                                                       # Nom du nœud.
	m.nom_affiche = nom                                                # Nom affiché dans la bulle.
	m.ennemis = liste                                                  # Liste des ennemis du combat.
	m.dessin = dessin                                                  # Apparence du mannequin sur la carte.
	m.repliques.assign([texte])                                        # Phrase d'introduction avant le combat.
	m.retour_defaite = [CHEMIN, DEPART, Vector2i.RIGHT]                # Défaite : réveil à l'entrée du bac.
	m.regard = Vector2i.DOWN                                           # Regarde vers la rue.
	m.position = Vector2(c) * Personnage.TAILLE_CASE                   # Place le mannequin sur sa case d'herbe.
	add_child(m)                                                       # Ajoute le mannequin à la carte.
	return m                                                           # Renvoie le mannequin créé.


# Pose Lysa dans la carte.
func _poser_lysa() -> void:
	lysa = Compagnon.new()                                             # Crée la compagne.
	lysa.name = "Lysa"
	lysa.nom_compagnon = "Lysa"
	lysa.nom_affiche = "Lysa"
	lysa.dossier_apparence = APPARENCE_LYSA
	lysa.regard = Vector2i.DOWN
	lysa.position = Vector2(CASE_LYSA) * Personnage.TAILLE_CASE
	add_child(lysa)


# Cache le cadre parchemin pendant une scène animée (même règle que hud.gd).
func _process(delta: float) -> void:
	super(delta)
	var monde := _monde()
	if cadre_compagnon:
		cadre_compagnon.visible = monde == null or not monde.en_scene


# Actions du bac à sable via « essai <n> » : 1 = rappel ; 2 = cadeaux dans le sac ; 3 = blesser/soigner Lysa.
func essai(n: int) -> String:
	var monde := _monde()                                              # Cherche le monde actif (peut être null en test isolé).
	match n:                                                           # Choisit l'action selon le numéro.
		1:                                                             # 1 : éloigne Lysa à l'autre bout pour tester le rappel.
			return _eloigner_lysa(monde)                               # Déplace Lysa et renvoie le compte-rendu.
		2:                                                             # 2 : ajoute des cadeaux d'essai dans le sac.
			for id in ["pomme", "couteau", "fromage", "trefle"]:       # Ajoute un exemplaire de chaque cadeau de test.
				Sac.ajouter(id, 1)
			return "Cadeaux ajoutés au sac (pomme, couteau, fromage, trèfle)."
		3:                                                             # 3 : fait varier les PV de Lysa pour tester sa barre de vie.
			return _basculer_pv_lysa()                                 # Vert -> jaune -> rouge -> pleine forme (cachée).
		_:                                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 à 3)." % n                 # Indique les essais disponibles.


# Touche propre au bac à sable : R = réinitialiser (les chiffres passent par « essai <n> » dans le terminal).
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var monde := _monde()
	if monde == null or monde.heros_bloque() or get_tree().paused:     # Rien pendant un dialogue ou un menu.
		return
	if event.keycode == KEY_R:                                         # R : remet Lysa en suivi près du héros et oublie ses choix.
		_reinitialiser_essai(monde)
		get_viewport().set_input_as_handled()                          # Consomme uniquement la touche R.


# Place Lysa loin du héros et active le suivi pour observer son retour automatique.
func _eloigner_lysa(monde: Monde) -> String:
	var heros := monde.heros if monde else get_tree().get_first_node_in_group("heros") as Heros   # Retrouve le héros.
	if lysa == null or heros == null:                                  # Sécurité si Lysa ou le héros manque :
		return "Impossible d'éloigner Lysa sans héros."
	var coin := Vector2i(28, 17) if heros.case.x < 15 else Vector2i(2, 17)   # Coin opposé au héros.
	var libre := Horaire.case_libre_pres_de(self, coin, lysa)
	liberer(lysa.case, lysa)
	liberer(lysa.case_visee, lysa)
	lysa.en_mouvement = false
	lysa.progres = 0.0
	lysa.chemin.clear()
	lysa.case = libre
	lysa.case_visee = libre
	lysa.position = Personnage.centre(libre)
	occuper(libre, lysa)
	lysa.suivre()                                                      # Reprend le suivi : comme dist > 10, elle rejoint aussitôt.
	return "Lysa était trop loin : elle te rejoint !"                 # Message affiché dans le terminal.


# Remet Lysa en mode suivi près du héros et réinitialise son lien / ses drapeaux de test.
func _reinitialiser_essai(monde: Monde) -> void:
	Amitie.valeurs.erase("Lysa")
	Amitie.rencontres.erase("Lysa")
	for cle in Dialogues.vus.keys():
		if cle.begins_with("Lysa|"):
			Dialogues.vus.erase(cle)
	for d in ["lysa_route", "lysa_garde", "lysa_arc"]:
		Dialogues.drapeaux.erase(d)
	if lysa:
		lysa.soigner(lysa.pv_max)                                      # Remet Lysa en pleine forme (cache la barre de vie).
		lysa.suivre()
		if monde.heros:
			lysa._rejoindre_heros(monde.heros)
	_message_heros(monde, "Compagne réinitialisée")


# Fait tourner les PV de Lysa (70 % vert -> 40 % jaune -> 20 % rouge -> 100 % cachée) pour essayer la barre.
func _basculer_pv_lysa() -> String:
	if lysa == null:                                                   # Sécurité si Lysa est absente :
		return "Lysa est absente."                                     #   renvoie un message clair.
	var part := float(lysa.pv) / float(maxi(1, lysa.pv_max))           # Proportion actuelle de vie.
	if lysa.pv >= lysa.pv_max:                                         # Pleine forme :
		lysa.definir_pv(maxi(1, roundi(lysa.pv_max * 0.7)))            #   passe à 70 % (barre verte).
	elif part > 0.5:                                                   # Au-dessus de la moitié :
		lysa.definir_pv(maxi(1, roundi(lysa.pv_max * 0.4)))            #   passe à 40 % (barre jaune).
	elif part > 0.25:                                                  # Entre 25 % et 50 % :
		lysa.definir_pv(maxi(1, roundi(lysa.pv_max * 0.2)))            #   passe à 20 % (barre rouge).
	else:                                                              # Sous 25 % :
		lysa.soigner(lysa.pv_max)                                      #   revient à 100 % (barre cachée).
	return "Lysa : %d / %d PV." % [lysa.pv, lysa.pv_max]               # Renvoie les PV actuels pour le terminal.


# Petit message flottant au-dessus du héros.
func _message_heros(monde: Monde, texte: String) -> void:
	if monde and monde.heros:
		MessageFlottant.montrer(self, monde.heros.position + Vector2(0, -40), texte)


func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde


# Une couche de terrain (terre...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10
	add_child(c)
	return c


# ------------------------------------------------------------------ PETIT CADRE PARCHEMIN D'ÉTAT

# Cadre parchemin discret en haut à droite (même style que aide_essai.gd), montrant si Lysa suit ou attend.
class CadreCompagnon:
	extends CanvasLayer

	var compagne: Compagnon
	var fond: PanelContainer
	var titre: Label
	var etat: Label
	var lien: Label

	func _init(cible: Compagnon) -> void:
		compagne = cible
		layer = 50                                                     # Même couche que aide_essai.gd (pas assombri la nuit).
		fond = PanelContainer.new()
		var style := StyleBoxFlat.new()                                # Même style parchemin que aide_essai.gd.
		style.bg_color = Color(0.93, 0.86, 0.70, 0.78)
		style.border_color = Color(0.55, 0.40, 0.20, 0.9)
		style.set_border_width_all(1)
		style.set_content_margin_all(5)
		style.set_corner_radius_all(4)
		fond.add_theme_stylebox_override("panel", style)
		add_child(fond)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		fond.add_child(col)
		titre = _creer_label("Compagne : Lysa")
		etat = _creer_label("État : Suit")
		lien = _creer_label("Lien : Inconnu")
		col.add_child(titre)
		col.add_child(etat)
		col.add_child(lien)
		Reglages.taille_texte_changee.connect(_appliquer_taille)
		_appliquer_taille()
		_maj()

	func _creer_label(texte_initial: String) -> Label:
		var l := Label.new()
		l.text = texte_initial
		l.add_theme_color_override("font_color", Color(0.25, 0.15, 0.07))   # Encre brune.
		return l

	func _appliquer_taille() -> void:
		var taille := Reglages.police(8)
		for l in [titre, etat, lien]:
			l.add_theme_font_size_override("font_size", taille)

	func _process(_delta: float) -> void:
		_maj()
		fond.reset_size()
		var ecran := get_viewport().get_visible_rect().size
		fond.position = Vector2(ecran.x - fond.size.x - 6.0, 5.0)    # En haut à droite.

	func _maj() -> void:
		if compagne and is_instance_valid(compagne):
			etat.text = "État : Attend ici" if compagne.en_attente else "État : Suit"
			etat.add_theme_color_override("font_color", Color(0.65, 0.28, 0.08) if compagne.en_attente else Color(0.18, 0.45, 0.18))
			lien.text = "Lien : %s" % Amitie.palier(compagne.nom_compagnon)
