# bac_a_sable_faim.gd : le BAC À SABLE « FAIM » (essai seulement, F2 = village d'essai, sortie nord).
# On y essaie :
#   - la jauge de faim du héros (0 à 100), qui baisse lentement avec le temps du jeu ;
#   - manger un aliment du sac (pain, pomme, fromage, gâteau...) avec M (ou via le sac I si blessé) ;
#   - l'effet quand la faim du héros atteint 0 : perte d'endurance progressive jusqu'à l'épuisement ;
#   - la jauge de faim de Sept (la compagne) : E sur elle → choix « Donner à manger » ;
#   - un petit cadre parchemin (en haut à droite) affichant les deux jauges.

extends Zone

const Faim := preload("res://jeu/systemes/faim.gd")                   # Le système de faim (chargé directement pour les tests).
const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")      # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")         # (pour ajouter_retour_village)
const CHEMIN := "res://jeu/essai/bac_a_sable_faim.tscn"                # Cette carte.
const LARGEUR := 30                                                    # Largeur en cases.
const HAUTEUR := 20                                                    # Hauteur en cases.
const DEPART := Vector2i(1, 11)                                        # Case d'arrivée depuis le village d'essai.
const CASE_SEPT := Vector2i(15, 9)                                     # Place de Sept près du feu de camp.
const APPARENCE_SEPT := "res://assets/graphismes/lpc/personnages/pnj/sept/standard"   # Apparence choisie pour Sept (AB1).

# Commandes et touches de ce bac à sable (affichées par aide_essai.gd sous les cœurs).
const AIDE_ESSAI := "M : manger · E sur Sept : nourrir · ² puis essai 1 : faim −25 · essai 2 : faim à 0 · R : réinitialiser"

var sept: Pnj                                                          # La compagne Sept (classe interne CompagneSept).
var cadre_faim: CadreFaim                                              # Le petit cadre parchemin des deux jauges.
var _derniere_heure_absolue := -1.0                                    # Dernière heure du jeu vue (pour suivre Horloge + F12).
var _dernier_stock_aliments := {}                                      # Comptes d'aliments vus (pour détecter un repas via I).
var _dernier_pv := 0                                                   # PV vus au dernier changement du sac.


func _init() -> void:
	nom_de_la_zone = "Bac à sable : faim (test)"                       # Nom affiché en arrivant et dans l'aide.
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
	Terrain.chemin(terre, [Vector2(13.0, 9.0), Vector2(18.0, 9.0)], 2.5)   # la clairière du feu de camp,
	Terrain.chemin(terre, [Vector2(15.5, 9.0), Vector2(15.5, 11.5)], 1.6)  # et son accès depuis la rue.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)            # Terre peinte sous les personnages.
	super()                                                            # Calques, ombres, météo.
	_poser_camp()                                                      # Feu, banc, coffre aux vivres, nourriture au sol, arbres.
	_poser_sept()                                                      # Sept, près du feu.
	BAC_A_SABLE.ajouter_retour_village(self, VillageEssai.RETOUR_FAIM, Vector2i.DOWN, Rect2i(0, 10, 1, 3))   # Retour à gauche.
	cadre_faim = CadreFaim.new()                                       # Le cadre parchemin des deux jauges.
	cadre_faim.name = "CadreFaim"
	add_child(cadre_faim)
	_derniere_heure_absolue = _heure_absolue()                         # Point de départ du suivi d'horloge.
	_memoriser_sac()                                                   # Point de départ pour repérer un repas via I.
	Sac.contenu.change.connect(_sur_sac_change)                        # Écoute les repas pris dans FenetreInventaire.


func _exit_tree() -> void:
	if Sac.contenu.change.is_connected(_sur_sac_change):               # On se débranche proprement en quittant la carte.
		Sac.contenu.change.disconnect(_sur_sac_change)


# Pose le campement, le coffre aux vivres, les aliments au sol et le panneau explicatif.
func _poser_camp() -> void:
	Decor.poser(self, "brasero", Vector2i(15, 7), 0)                   # Feu de camp chaleureux.
	Decor.poser(self, "banc", Vector2i(12, 8), 0)                      # Un banc à côté du feu.
	Decor.poser(self, "lampadaire", Vector2i(19, 8), 0)                # Un lampadaire pour la nuit.
	for c in [Vector2i(4, 4), Vector2i(25, 4), Vector2i(4, 17), Vector2i(25, 17)]:   # Quelques chênes au bord...
		Decor.poser(self, "chene", c, 0)
	for c in [Vector2i(9, 4), Vector2i(21, 4)]:                        # ... et des pommiers.
		Decor.poser(self, "pommier", c, 0)
	Rangement.poser_coffre(self, Vector2i(18, 9), "coffre_faim",       # Coffre garni de nourriture.
		[["pomme", 5], ["pain", 3], ["fromage", 2], ["gateau", 1], ["champignon", 3]],
		"Coffre aux vivres")
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(6, 13), "faim_pomme")           # Aliments à ramasser tout de suite.
	ObjetAuSol.poser_objet(self, "pain", Vector2i(8, 13), "faim_pain")
	ObjetAuSol.poser_objet(self, "fromage", Vector2i(10, 13), "faim_fromage")
	ObjetAuSol.poser_objet(self, "gateau", Vector2i(12, 13), "faim_gateau")
	ObjetAuSol.poser_objet(self, "champignon", Vector2i(14, 13), "faim_champignon")
	var panneau := Decor.poser(self, "panneau", Vector2i(5, 13), 1)    # Panneau d'explication.
	panneau.name = "PanneauFaim"
	panneau.texte_perso = "FAIM (essai) : ta jauge et celle de Sept baissent avec le temps (F12 = +2 h).\nRamasse des vivres ou ouvre le coffre. Touche M : manger depuis le sac. Parle à Sept (E) pour la nourrir.\nÀ 0 de faim : le héros s'épuise (perte d'endurance jusqu'à la marche forcée)."


# Pose Sept près du feu de camp.
func _poser_sept() -> void:
	sept = CompagneSept.new()
	sept.name = "Sept"
	sept.nom_affiche = "Sept"
	sept.dossier_apparence = APPARENCE_SEPT
	sept.se_promene = false                                            # Elle reste au camp pour les essais.
	sept.regard = Vector2i.DOWN
	sept.position = Vector2(CASE_SEPT) * Personnage.TAILLE_CASE
	add_child(sept)


# À chaque image : fait avancer la faim au rythme de l'horloge (temps réel + sauts F12) et cache le cadre en scène.
func _process(delta: float) -> void:
	super(delta)                                                       # Transparence des arbres/décors de zone.gd.
	var monde := _monde()
	if cadre_faim:                                                     # Même règle que hud.gd : caché pendant une scène/combat.
		cadre_faim.visible = monde == null or not monde.en_scene
	var h := _heure_absolue()
	var delta_heures := h - _derniere_heure_absolue
	_derniere_heure_absolue = h
	if delta_heures > 0.0 and (monde == null or not monde.en_scene):   # Le temps du jeu a avancé :
		var heros := monde.heros if monde else get_tree().get_first_node_in_group("heros")
		Faim.avancer(delta_heures, heros)                              #   la faim baisse (et épuise à 0).


# Actions du bac à sable via « essai <n> » : 1 = −25 faim ; 2 = faim à 0.
func essai(n: int) -> String:
	match n:                                                           # Choisit l'action selon le numéro demandé.
		1:                                                             # 1 : baisser les deux jauges de 25 (pour tester vite).
			Faim.faim_heros = maxf(Faim.MINI, Faim.faim_heros - 25.0)  # Baisse la faim du héros sans passer sous 0.
			Faim.faim_sept = maxf(Faim.MINI, Faim.faim_sept - 25.0)    # Baisse aussi la faim de Sept.
			return "Faim −25 (Héros : %d, Sept : %d)." % [Faim.afficher_valeur(Faim.faim_heros), Faim.afficher_valeur(Faim.faim_sept)]
		2:                                                             # 2 : mettre la faim du héros à 0 (pour tester l'épuisement).
			Faim.faim_heros = 0.0                                      # Vide complètement la jauge du héros.
			return "Faim du héros à 0 : épuisement !"                  # Confirme la mise à zéro.
		_:                                                             # Tout autre numéro :
			return "Essai %d inconnu ici (1 ou 2)." % n                # Indique les essais disponibles.


# Touches propres au bac à sable : M = manger depuis le sac ; R = réinitialiser.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var monde := _monde()
	if monde == null or monde.heros_bloque() or get_tree().paused:     # Rien pendant un dialogue, un menu ou un voyage.
		return
	match event.keycode:
		KEY_M:                                                         # M : choisir un aliment du sac à manger.
			ouvrir_repas_heros(monde)
		KEY_R:                                                         # R : tout remettre plein (faim + endurance).
			Faim.reinitialiser()
			if monde.heros and monde.heros.endurance:
				monde.heros.endurance.remplir()
			_message_heros(monde, "Jauges remises à 100")
		_:
			return
	get_viewport().set_input_as_handled()


# Ouvre un menu de choix avec les aliments du sac pour nourrir le héros.
func ouvrir_repas_heros(monde: Monde) -> void:
	if Faim.faim_heros >= Faim.MAXI:                                   # Déjà rassasié : inutile de gaspiller.
		monde.dialogue.ouvrir(["Tu es déjà rassasié (100/100). Attends un peu, utilise « essai 1 » (²) ou F12."], "Faim")   # Texte mis à jour sans touche 1.
		return
	var aliments := Faim.aliments_dans_sac()                           # Ce qu'il y a de mangeable dans le sac.
	if aliments.is_empty():                                            # Sac vide de nourriture :
		monde.dialogue.ouvrir(["Ton sac ne contient aucun aliment. Ramasse des vivres par terre ou ouvre le coffre !"], "Faim")
		return
	var choix: Array = []                                              # Les choix affichés dans la boîte.
	for a in aliments:
		choix.append("%s (×%d) : +%d faim" % [a["nom"], a["n"], int(a["faim"])])
	choix.append("Annuler")
	monde.dialogue.ouvrir(["Que veux-tu manger depuis ton sac ? (Faim : %d/100)" % Faim.afficher_valeur(Faim.faim_heros)], "Sac à vivres", choix)
	monde.dialogue.choisi.connect(func(i: int) -> void:
		if i < 0 or i >= aliments.size():                              # « Annuler » ou fermeture.
			return
		var a: Dictionary = aliments[i]
		if Faim.manger_heros(a["id"]):
			_memoriser_sac()                                           # (Évite de compter deux fois ce repas.)
			_message_heros(monde, "%s : +%d faim" % [a["nom"], int(a["faim"])])
	, CONNECT_ONE_SHOT)


# Si le joueur utilise de la nourriture dans le vrai écran du sac (touche I) pendant qu'il est blessé,
# la faim du héros remonte aussi ici (sans toucher à fenetre_inventaire.gd).
func _sur_sac_change() -> void:
	var fenetres := get_tree().get_nodes_in_group("fenetre_inventaire")
	if not fenetres.is_empty():
		var fenetre := fenetres[0] as FenetreInventaire
		if fenetre != null and fenetre.main == null and EtatHeros.pv > _dernier_pv:
			for id in _dernier_stock_aliments:
				if Sac.compter(id) == int(_dernier_stock_aliments[id]) - 1:
					Faim.faim_heros = minf(Faim.MAXI, Faim.faim_heros + Faim.apport(id))
					break
	_memoriser_sac()


# Retient le nombre actuel de chaque aliment du sac et les PV.
func _memoriser_sac() -> void:
	_dernier_stock_aliments.clear()
	for id in CatalogueObjets.OBJETS:
		if Faim.est_nourriture(id):
			_dernier_stock_aliments[id] = Sac.compter(id)
	_dernier_pv = EtatHeros.pv


# Heure absolue du jeu, en heures (jour × 24 + heure).
func _heure_absolue() -> float:
	return Horloge.jour * 24.0 + Horloge.heure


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


# ------------------------------------------------------------------ COMPAGNE SEPT (dialogue E : « Donner à manger »)

# Sept, en tant que Pnj du bac à sable : parler avec E ouvre le choix « Donner à manger ».
class CompagneSept:
	extends Pnj

	# Appelée par heros.gd quand le héros appuie sur E devant Sept.
	func parler(heros: Personnage) -> void:
		super.parler(heros)                                            # Elle se tourne vers le héros et s'arrête.
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde == null:
			return
		var accroche := _phrase_accueil()
		monde.dialogue.ouvrir([accroche], nom_affiche, ["Donner à manger", "Parler", "Au revoir"])
		monde.dialogue.choisi.connect(_sur_choix_principal.bind(monde), CONNECT_ONE_SHOT)

	# Renvoie une liste vide pour que heros.gd n'écrase pas le dialogue à choix ouvert dans parler().
	func repliques_pour(_heros: Personnage) -> Array:
		return []

	# Réplique selon la faim actuelle de Sept.
	func _phrase_accueil() -> String:
		if Faim.faim_sept <= Faim.MINI:
			return "Je n'ai plus de forces du tout... Tu aurais quelque chose à manger ?"
		if Faim.faim_sept < 35.0:
			return "J'ai vraiment très faim... On peut faire une petite pause repas ?"
		if Faim.faim_sept < 75.0:
			return "Mon ventre commence à gargouiller. Tu as des vivres dans ton sac ?"
		if Faim.faim_sept >= Faim.MAXI:
			return "Je n'ai pas faim du tout, merci ! Je suis en pleine forme."
		return "Je me sens bien, mais une petite collation me ferait plaisir."

	# Gère « Donner à manger », « Parler » ou « Au revoir ».
	func _sur_choix_principal(index: int, monde: Monde) -> void:
		if index == 0:                                                 # « Donner à manger » :
			_ouvrir_menu_nourriture(monde)
		elif index == 1:                                               # « Parler » :
			en_discussion = true
			monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
			monde.dialogue.ouvrir(["Ce feu de camp est bien agréable. Merci de veiller sur moi."], nom_affiche)

	# Propose les aliments du sac pour nourrir Sept.
	func _ouvrir_menu_nourriture(monde: Monde) -> void:
		en_discussion = true
		monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
		if Faim.faim_sept >= Faim.MAXI:                                # Déjà rassasiée :
			monde.dialogue.ouvrir(["Je suis déjà rassasiée (100/100) ! Garde tes vivres pour plus tard."], nom_affiche)
			return
		var aliments := Faim.aliments_dans_sac()
		if aliments.is_empty():                                        # Rien dans le sac :
			monde.dialogue.ouvrir(["Tu n'as rien à manger dans ton sac... Il y a des pommes au sol et un coffre juste à droite !"], nom_affiche)
			return
		var pas_nourriture: Array = []                                 # Le sac s'ouvre (images + fiches, rapport du 08/12) ;
		for k in Sac.contenu.taille():                                 #   seuls les aliments peuvent être donnés.
			var p = Sac.contenu.pile_a(k)
			if p != null and not Faim.est_nourriture(str(p["id"])):
				pas_nourriture.append(str(p["id"]))
		monde.dialogue.fini.disconnect(fin_de_discussion)              # (la discussion continue avec le sac)
		FenetreInventaire.choisir_cadeau(monde, nom_affiche, _sur_aliment_choisi.bind(monde), pas_nourriture)

	# Donne l'aliment choisi à Sept et montre sa réaction.
	func _sur_aliment_choisi(id_aliment: String, monde: Monde) -> void:
		if id_aliment == "":                                           # Annulé (Échap) : fini.
			fin_de_discussion()
			return
		var avant := Faim.faim_sept
		if Faim.nourrir_sept(id_aliment):
			en_discussion = true
			monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
			emote("♥", 1.8)                                            # Cœur de gratitude au-dessus de Sept.
			var merci := "Merci ! Ça me redonne vraiment des forces." if avant < 40.0 else "Merci, c'est délicieux !"
			monde.dialogue.ouvrir(["%s (Faim : %d/100)" % [merci, Faim.afficher_valeur(Faim.faim_sept)]], nom_affiche)


# ------------------------------------------------------------------ PETIT CADRE PARCHEMIN DES DEUX JAUGES

# Cadre parchemin discret en haut à droite (même style que aide_essai.gd), affichant la faim du héros et de Sept.
class CadreFaim:
	extends CanvasLayer

	var fond: PanelContainer
	var titre: Label
	var barre_heros: BarreJauge
	var label_heros: Label
	var valeur_heros: Label
	var barre_sept: BarreJauge
	var label_sept: Label
	var valeur_sept: Label
	var alerte: Label

	func _init() -> void:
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
		titre = _creer_label("Faim (essai)")
		col.add_child(titre)
		var ligne_h := _creer_ligne("Héros")
		label_heros = ligne_h[1]
		barre_heros = ligne_h[2]
		valeur_heros = ligne_h[3]
		col.add_child(ligne_h[0])
		var ligne_s := _creer_ligne("Sept")
		label_sept = ligne_s[1]
		barre_sept = ligne_s[2]
		valeur_sept = ligne_s[3]
		col.add_child(ligne_s[0])
		alerte = _creer_label("Faim à 0 : épuisement !")
		alerte.add_theme_color_override("font_color", Color(0.65, 0.12, 0.08))
		alerte.visible = false
		col.add_child(alerte)
		Reglages.taille_texte_changee.connect(_appliquer_taille)
		_appliquer_taille()
		_maj()

	# Crée une rangée : nom + petite barre + chiffre « 80/100 ».
	func _creer_ligne(qui: String) -> Array:
		var rangee := HBoxContainer.new()
		rangee.add_theme_constant_override("separation", 5)
		var nom := _creer_label(qui)
		var barre := BarreJauge.new()
		barre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var val := _creer_label("100/100")
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rangee.add_child(nom)
		rangee.add_child(barre)
		rangee.add_child(val)
		return [rangee, nom, barre, val]

	func _creer_label(texte_initial: String) -> Label:
		var l := Label.new()
		l.text = texte_initial
		l.add_theme_color_override("font_color", Color(0.25, 0.15, 0.07))   # Encre brune (comme aide_essai.gd).
		return l

	func _appliquer_taille() -> void:
		var taille := Reglages.police(8)
		for l in [titre, label_heros, valeur_heros, label_sept, valeur_sept, alerte]:
			l.add_theme_font_size_override("font_size", taille)
		var largeur_nom := Reglages.taille_interface(34.0)
		label_heros.custom_minimum_size.x = largeur_nom
		label_sept.custom_minimum_size.x = largeur_nom
		var largeur_val := Reglages.taille_interface(40.0)
		valeur_heros.custom_minimum_size.x = largeur_val
		valeur_sept.custom_minimum_size.x = largeur_val
		barre_heros.custom_minimum_size = Vector2(Reglages.taille_interface(60.0), Reglages.taille_interface(7.0))
		barre_sept.custom_minimum_size = Vector2(Reglages.taille_interface(60.0), Reglages.taille_interface(7.0))

	func _process(_delta: float) -> void:
		_maj()
		fond.reset_size()
		var ecran := get_viewport().get_visible_rect().size
		fond.position = ecran - fond.size - Vector2(6.0, 6.0)        # En bas à droite : en haut, il couvrait l'aide dépliée (rapport du 12/12).

	func _maj() -> void:
		var vh := Faim.afficher_valeur(Faim.faim_heros)
		var vs := Faim.afficher_valeur(Faim.faim_sept)
		valeur_heros.text = "%d/100" % vh
		valeur_sept.text = "%d/100" % vs
		barre_heros.part = Faim.faim_heros / Faim.MAXI
		barre_sept.part = Faim.faim_sept / Faim.MAXI
		alerte.visible = Faim.faim_heros <= Faim.MINI


# Petite barre dessinée à l'intérieur du cadre parchemin.
class BarreJauge:
	extends Control

	var part := 1.0:
		set(v):
			var borne := clampf(v, 0.0, 1.0)
			if not is_equal_approx(part, borne):
				part = borne
				queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.35, 0.25, 0.14, 0.35))                    # Fond creux.
		var couleur := Color(0.32, 0.62, 0.24)                         # Vert rassasié.
		if part <= 0.2:
			couleur = Color(0.75, 0.18, 0.12)                          # Rouge affamé.
		elif part <= 0.5:
			couleur = Color(0.84, 0.54, 0.14)                          # Ambre creux.
		if part > 0.0:
			draw_rect(Rect2(Vector2(1, 1), Vector2((size.x - 2.0) * part, size.y - 2.0)), couleur)
		draw_rect(r, Color(0.45, 0.32, 0.16, 0.9), false, 1.0)         # Cadre brun.
