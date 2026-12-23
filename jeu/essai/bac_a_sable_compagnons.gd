# bac_a_sable_compagnons.gd : le BAC À SABLE « COMPAGNONS » (F2 = village d'essai, sortie nord-est).
# On y essaie :
#   - Lysa qui suit le héros librement (2 à 3 cases, un peu de côté), contourne les obstacles, le laisse passer ;
#   - à l'arrêt : elle vient à côté de lui, regarde autour d'elle, réagit aux animaux et aux fleurs, puis s'assoit ;
#   - Lysa qui revient près du héros si elle est trop loin ou bloquée ;
#   - E sur Lysa : « Parler » (dialogues à choix + affinité), « Donner un objet » (♥ / 💢), « Attends ici » / « Suis-moi » ;
#   - le COMBAT À DEUX OU À TROIS (ceux qui suivent se battent) : parler à un monstre au nord de la rue (loup, gelées, gobelins), potions de relève dans le coffre ;
#   - un petit cadre parchemin en haut à droite affichant son état (Suit / Attend ici) et son palier de lien.

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")      # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")         # (pour ajouter_retour_village)
const CHEMIN := "res://jeu/essai/bac_a_sable_compagnons.tscn"          # Cette carte.
const LARGEUR := 30                                                    # Largeur en cases.
const HAUTEUR := 20                                                    # Hauteur en cases.
const DEPART := Vector2i(1, 11)                                        # Case d'arrivée depuis le village d'essai.
const CASE_LYSA := Vector2i(2, 10)                                     # Place de départ de Lysa (1 case devant l'arrivée, attendue par les tests).
const CASE_SEPT := Vector2i(5, 10)                                     # Place de départ de Sept (décalée à droite).
const CASE_JIN := Vector2i(4, 13)                                      # Place de départ de Jin (décalée au sud-est).
const APPARENCE_LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"   # Planches de Lysa C.
const APPARENCE_SEPT := "res://assets/graphismes/lpc/personnages/pnj/sept/standard"   # Planches de Sept.
const APPARENCE_JIN := "res://assets/graphismes/lpc/personnages/pnj/jin/standard"     # Planches de Jin.
const NIVEAU_JIN_INVITE := 3                                           # Niveau donné à Jin comme invité dans ce bac à sable.
const DRAPEAU_JIN_PERMANENT := "jin_permanent"                         # Drapeau sauvé quand Jin est devenu permanent.

# Commandes et touches de ce bac à sable (affichées par aide_essai.gd sous les cœurs).
const AIDE_ESSAI := "E : parler (Suis-moi, Attends-moi à…, Rentre) ou combattre · R : tout remettre"

var lysa: Compagnon                                                    # La compagne Lysa.
var sept: Compagnon                                                    # La compagne Sept.
var jin: Compagnon                                                     # Le compagnon Jin.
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
	lysa = _poser_compagnon("Lysa", APPARENCE_LYSA, CASE_LYSA) if not _est_ailleurs_ou_voyage("Lysa") else null   # Pose Lysa (sauf partie ailleurs / en voyage).
	sept = _poser_compagnon("Sept", APPARENCE_SEPT, CASE_SEPT) if not _est_ailleurs_ou_voyage("Sept") else null   # Pose Sept (sauf partie ailleurs / en voyage).
	jin = _poser_compagnon("Jin", APPARENCE_JIN, CASE_JIN) if not _est_ailleurs_ou_voyage("Jin") else null       # Pose Jin (sauf parti ailleurs / en voyage).
	if jin and not Equipe.etats.has("Jin"):                            # Lysa et Sept suivent ; Jin attend, sauf si on l'a déjà appelé.
		jin.attendre()
	if not Dialogues.drapeaux.get(DRAPEAU_JIN_PERMANENT, false) and not Equipe.est_invite("Jin"):   # Jin est invité niv 3 sauf s'il est déjà permanent.
		Equipe.inviter("Jin", NIVEAU_JIN_INVITE)
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_COMPAGNONS, Vector2i.LEFT, Rect2i(0, 10, 1, 3))
	cadre_compagnon = CadreCompagnon.new([lysa, sept, jin], lysa)      # Petit cadre parchemin d'état en haut à droite.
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
		"Un loup solitaire (Ombre). Parle-lui pour te battre avec Lysa !")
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
	panneau.texte_perso = "COMPAGNONS (essai) : Lysa et Sept te suivent (2 suiveurs max), Jin attend (invité niv 3). Arrête-toi : ils viennent près de toi (seule Lysa s'assoit).\nAppuie sur E devant un compagnon : Parler, Attends ici / Suis-moi, Attends-moi à… (lieu découvert), Rentre (+ Donner un objet pour Lysa).\nParle aux monstres pour te battre avec eux.\n² puis essai 1 : éloigne Lysa · essai 2 : cadeaux dans le sac · essai 3 : blesser/soigner · essai 4 : Jin permanent / invité · R : tout remettre."   # Texte mis à jour avec les ordres de rendez-vous.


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


# Vrai si ce compagnon est parti attendre sur une autre carte ou voyage déjà avec le héros (il ne faut pas le reposer ici).
func _est_ailleurs_ou_voyage(nom: String) -> bool:
	var d: Dictionary = Equipe.etats.get(nom, {})
	if d.is_empty():                                                   # Jamais vu : on le pose normalement.
		return false
	if bool(d.get("voyage", false)):                                   # Il voyage avec le héros : Equipe.poser_sur le placera près de lui.
		return true
	var lieu := str(d.get("lieu", ""))                                 # Lieu de rendez-vous éventuel.
	return lieu != "" and str(d.get("carte", "")) != CHEMIN            # Parti ailleurs (y compris autre carte).


# Pose un compagnon dans la carte sur une case libre près de « case_voulue ».
func _poser_compagnon(nom: String, dossier: String, case_voulue: Vector2i) -> Compagnon:
	var c := Compagnon.new()                                           # Crée le compagnon.
	c.name = nom                                                       # Nom du nœud dans la scène.
	c.nom_compagnon = nom                                              # Nom utilisé pour les dialogues et le menu.
	c.nom_affiche = nom                                                # Nom affiché dans la bulle.
	c.dossier_apparence = dossier                                      # Dossier des planches LPC.
	c.regard = Vector2i.DOWN                                           # Regarde vers le bas au départ.
	var libre := Horaire.case_libre_pres_de(self, case_voulue, c)      # Cherche une case libre près de la place souhaitée.
	c.carte_maison = CHEMIN                                            # Carte d'origine pour « Rentre » (essai).
	c.case_maison = libre                                              # Case d'origine pour « Rentre » (essai).
	c.position = Vector2(libre) * Personnage.TAILLE_CASE               # Place le compagnon sur la case trouvée.
	add_child(c)                                                       # Ajoute le compagnon à la carte.
	return c                                                           # Renvoie le compagnon créé.


# Cache le cadre parchemin pendant une scène animée (même règle que hud.gd).
func _process(delta: float) -> void:
	super(delta)
	var monde := _monde()
	if cadre_compagnon:
		cadre_compagnon.visible = (monde == null or not monde.en_scene) and not AideEssai.fenetre_ouverte(get_tree())   # Caché en scène ou fenêtre ouverte.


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
		4:                                                             # 4 : bascule Jin entre invité (niv 3) et permanent.
			return _basculer_jin_permanent()
		_:                                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 à 4)." % n                 # Indique les essais disponibles.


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
	if not lysa.peut_suivre():                                         # Si 2 autres compagnons suivent déjà :
		return "Impossible : 2 compagnons suivent déjà (limite atteinte)."   # Refuse sans dépasser SUIVEURS_MAX.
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


# Remet les trois compagnons dans leur état et leur place de départ, et oublie leurs liens et leurs conversations.
func _reinitialiser_essai(monde: Monde) -> void:
	for nom in ["Lysa", "Sept", "Jin"]:                                # Oublie le lien et les conversations des trois.
		Amitie.valeurs.erase(nom)
		Amitie.rencontres.erase(nom)
		for cle in Dialogues.vus.keys():
			if cle.begins_with(nom + "|"):
				Dialogues.vus.erase(cle)
	for d in ["lysa_route", "lysa_garde", "lysa_arc", "sept_route", "jin_route", DRAPEAU_JIN_PERMANENT]:
		Dialogues.drapeaux.erase(d)
	Equipe.inviter("Jin", NIVEAU_JIN_INVITE)                           # Remet Jin invité au niveau 3 comme au départ.
	for entree in [["Lysa", APPARENCE_LYSA, CASE_LYSA, true], ["Sept", APPARENCE_SEPT, CASE_SEPT, true], ["Jin", APPARENCE_JIN, CASE_JIN, false]]:
		var nom: String = entree[0]                                    # Nom du compagnon.
		var dossier: String = entree[1]                                # Dossier d'apparence.
		var case_depart: Vector2i = entree[2]                          # Sa case de départ souhaitée.
		var doit_suivre: bool = entree[3]                              # Vrai pour Lysa et Sept, faux pour Jin.
		Equipe.etats.erase(nom)                                        # Efface lieu, voyage et ancien état avant de replacer.
		var c := get_node_or_null(nom) as Compagnon                    # Cherche le compagnon s'il est déjà sur la carte.
		if c == null:                                                  # Parti ailleurs : on le recrée au départ.
			c = _poser_compagnon(nom, dossier, case_depart)
		else:
			c.soigner(c.pv_max)                                        # Remet ses PV au maximum.
			c._placer(Horaire.case_libre_pres_de(self, case_depart, c))   # Replace sur une case libre près de son départ.
		if nom == "Lysa":                                              # Met à jour les références du bac à sable.
			lysa = c
		elif nom == "Sept":
			sept = c
		else:
			jin = c
		c._regarder(Vector2i.DOWN)                                     # Remet le regard vers le bas.
		if doit_suivre:
			c.suivre()                                                 # Lysa et Sept suivent au départ.
		else:
			c.attendre()                                               # Jin attend au départ.
	if cadre_compagnon:                                                # Met à jour la liste du cadre parchemin.
		cadre_compagnon.mettre_a_jour_liste([lysa, sept, jin], lysa)
	_message_heros(monde, "Compagnons réinitialisés")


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


# Bascule Jin entre invité (niveau 3 sans XP) et permanent (garde son niveau, gagne de l'XP).
func _basculer_jin_permanent() -> String:
	if Equipe.est_invite("Jin"):                                       # Jin est invité : il devient permanent.
		Dialogues.drapeaux[DRAPEAU_JIN_PERMANENT] = true               # Retenu dans la sauvegarde.
		Equipe.devenir_permanent("Jin")                                # Garde son niveau et gagne de l'XP dès maintenant.
		return "Jin devient permanent (niveau %d, gagne maintenant de l'XP)." % Progression.compagnon("Jin")["niveau"]
	Dialogues.drapeaux.erase(DRAPEAU_JIN_PERMANENT)                    # Oublie le drapeau permanent.
	Equipe.inviter("Jin", NIVEAU_JIN_INVITE)                           # Jin redevient invité au niveau de l'histoire.
	return "Jin redevient invité (niveau %d, sans XP)." % NIVEAU_JIN_INVITE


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

# Cadre parchemin discret en haut à droite (même style que aide_essai.gd), montrant l'état de chaque compagnon et le lien de Lysa.
class CadreCompagnon:
	extends CanvasLayer

	var compagnons: Array[Compagnon] = []                              # Liste des compagnons affichés.
	var avec_lien: Compagnon = null                                    # Compagnon dont on affiche le palier de lien (Lysa).
	var lignes_etat: Dictionary = {}                                   # Associe chaque compagnon à son Label d'état.
	var fond: PanelContainer
	var titre: Label
	var etat: Label                                                    # Raccourci vers la ligne de Lysa (utilisé par les tests).
	var lien: Label

	func _init(liste: Array[Compagnon], cible_lien: Compagnon = null) -> void:
		compagnons = liste
		avec_lien = cible_lien
		layer = 50                                                     # Même couche que aide_essai.gd (pas assombri la nuit).
		process_mode = Node.PROCESS_MODE_ALWAYS                        # Se cache aussi quand le jeu est en pause.
		fond = PanelContainer.new()
		var style := StyleBoxFlat.new()                                # Même style que aide_essai.gd.
		style.bg_color = Color(StyleMenu.NOIR, 0.8)
		style.border_color = StyleMenu.BORD
		style.set_border_width_all(1)
		style.set_content_margin_all(5)
		style.set_corner_radius_all(4)
		fond.add_theme_stylebox_override("panel", style)
		add_child(fond)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		fond.add_child(col)
		titre = _creer_label("Compagnons")
		col.add_child(titre)
		for c in compagnons:                                           # Une ligne d'état par compagnon.
			if c == null:
				continue
			var l := _creer_label("%s : suit" % c.nom_compagnon)
			lignes_etat[c] = l
			col.add_child(l)
			if c == avec_lien or etat == null:                         # Garde un accès direct à la ligne de Lysa.
				etat = l
		lien = _creer_label("Lien : Inconnu")
		col.add_child(lien)
		Reglages.taille_texte_changee.connect(_appliquer_taille)
		_appliquer_taille()
		_maj()

	# Met à jour la liste des compagnons affichés (ex : après R qui ramène un compagnon parti).
	func mettre_a_jour_liste(liste: Array[Compagnon], cible_lien: Compagnon = null) -> void:
		compagnons = liste
		avec_lien = cible_lien
		for l: Label in lignes_etat.values():                          # Retire les anciennes lignes d'état.
			l.queue_free()
		lignes_etat.clear()
		etat = null
		var col := lien.get_parent()
		for c in compagnons:                                           # Recrée une ligne par compagnon présent.
			if c == null:
				continue
			var l := _creer_label("%s : suit" % c.nom_compagnon)
			lignes_etat[c] = l
			col.add_child(l)
			col.move_child(l, col.get_child_count() - 2)               # Juste avant la ligne de lien.
			if c == avec_lien or etat == null:
				etat = l
		_appliquer_taille()
		_maj()

	func _creer_label(texte_initial: String) -> Label:
		var l := Label.new()
		l.text = texte_initial
		l.add_theme_color_override("font_color", StyleMenu.TEXTE)   # Texte clair (style des menus).
		return l

	func _appliquer_taille() -> void:
		var taille := Reglages.police(8)
		titre.add_theme_font_size_override("font_size", taille)
		for l: Label in lignes_etat.values():
			l.add_theme_font_size_override("font_size", taille)
		lien.add_theme_font_size_override("font_size", taille)

	func _process(_delta: float) -> void:
		fond.visible = not AideEssai.fenetre_ouverte(get_tree())       # Caché quand une fenêtre (Donner, Boutique, Pause) est ouverte.
		if not fond.visible:                                           # Inutile de recalculer tant qu'il est caché.
			return
		_maj()
		fond.reset_size()
		var ecran := get_viewport().get_visible_rect().size
		fond.position = Vector2(ecran.x - fond.size.x - 6.0, 5.0)    # En haut à droite.

	func _maj() -> void:
		for c in compagnons:                                           # Met à jour la ligne de chaque compagnon valide.
			if not is_instance_valid(c):
				continue
			var l: Label = lignes_etat[c]
			l.text = "%s : %s" % [c.nom_compagnon, "attend" if c.en_attente else "suit"]
			l.add_theme_color_override("font_color", StyleMenu.OR if c.en_attente else StyleMenu.VERT)
		if avec_lien and is_instance_valid(avec_lien):                 # Affiche le lien uniquement pour Lysa.
			lien.text = "Lien (%s) : %s" % [avec_lien.nom_compagnon, Amitie.palier(avec_lien.nom_compagnon)]
