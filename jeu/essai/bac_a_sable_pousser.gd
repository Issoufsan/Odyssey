# bac_a_sable_pousser.gd : le BAC À SABLE « POUSSER ET PORTER » (on y va depuis le village d'essai, F2, sortie sud-ouest).
# Décision du 2026-12-08. On y essaie :
#   - des CAISSES à pousser case par case (marcher contre elles un court instant) : une contre le mur de la remise
#     (bloquée), une au bord de la mare (l'eau refuse), d'autres libres ;
#   - une petite ÉNIGME : pousser la caisse de droite sur le BOUTON AU SOL ouvre la barrière de l'enclos (une pomme dedans) ;
#   - 3 OBJETS PORTABLES (seau, sac, sac de grain « objet de quête ») : E pour soulever, E pour poser ;
#   - un GROS ROCHER : « Trop lourd… » (plus tard : une force ou un objet) ;
#   - une PORTE (la remise) et une VILLAGEOISE pour vérifier les refus en portant (« Pose d'abord ce que tu portes ») ;
#   - le nom du lieu et l'aide des touches, toujours affichés en haut à droite (AIDE_ESSAI). Touche R : tout remettre en place.
# (Essai seulement : PAS encore dans Valcreux.)

extends Zone

const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles LPC.
const BAC_A_SABLE := preload("res://jeu/essai/bac_a_sable.gd")      # (pour sa fonction « sortie vers le village d'essai »)
const CHEMIN := "res://jeu/essai/bac_a_sable_pousser.tscn"          # Cette carte (le village d'essai y mène).
const DEPART := Vector2i(1, 11)                                     # Où l'on arrive (au bord gauche, sur la rue).
const LARGEUR := 30                                                 # Taille de la carte, en cases.
const HAUTEUR := 20                                                 # (20 cases de haut.)
const RETOUR_VILLAGE := VillageEssai.RETOUR_POUSSER                 # Où l'on arrive dans le village d'essai en repartant.

# L'énigme : la caisse, le bouton, l'enclos (et sa barrière) avec la récompense.
const CASE_CAISSE_ENIGME := Vector2i(19, 14)                        # La caisse à pousser : 2 cases à droite, puis 2 vers le haut...
const CASE_BOUTON := Vector2i(21, 12)                               # ... pour arriver sur le bouton.
const ENCLOS := Rect2i(22, 2, 7, 6)                                 # L'enclos (cases 22 à 28, rangées 2 à 7) ; barrière en bas.
const COLONNE_BARRIERE := 2                                         # La barrière (le portail) : 3 cases, depuis la 3e colonne de l'enclos.
const MESSAGE_BARRIERE_FERMEE := "Fermé. La même rune est gravée sur le bouton au sol."

# Les touches de ce bac à sable : toujours affichées en haut à droite, avec le nom du lieu (cadre commun aide_essai.gd).
const AIDE_ESSAI := "Marche contre une caisse · F : agripper / lâcher (+ recule : tirer) · E : soulever / poser\nCaisse sur le bouton : l'enclos s'ouvre · pierre à rune ou R : remettre"

var caisses: Array[ObjetMobile] = []         # Les caisses (pour les tests).
var portables: Array[ObjetMobile] = []       # Les objets portables.
var rocher: ObjetMobile                      # Le gros rocher.
var bouton: BoutonSol                        # Le bouton au sol de l'énigme.
var barriere: Decor                          # La barrière (le portail de l'enclos), qui s'ouvre avec le bouton.
var rune_barriere: RuneBarriere              # La petite rune dessinée sur le battant de la barrière.
var rune_remise: RuneRemise                  # La pierre à rune « Remettre » : la caisse de l'énigme revient au départ.
const CASE_RUNE_REMISE := Vector2i(18, 13)  # Sa place : sur l'herbe, au-dessus du départ de la caisse de l'énigme (loin de la mare).
var remise: Maison                           # La remise (sa porte sert à tester le refus en portant).
var villageoise: Pnj                         # La villageoise (pareil).


func _init() -> void:
	nom_de_la_zone = "Bac à sable : pousser et porter"   # Le nom annoncé en arrivant.
	meteo = "village"                                   # Décision du 2026-12-08 : la météo dans tous les lieux dehors (bacs à sable compris).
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
	Terrain.chemin(terre, [Vector2(0, 11.5), Vector2(30, 11.5)], 2.0)   # la grande rue (gauche-droite),
	Terrain.chemin(terre, [Vector2(5.5, 8), Vector2(5.5, 11)], 1.4)     # le chemin de la porte de la remise.
	Terrain.peindre(_couche("Terre"), terre, Terrain.TERRE)
	var eau := {}                                      # La petite mare (en bas, au milieu) :
	Terrain.tache(eau, Vector2(15, 17), Vector2(2.2, 1.6), 3)
	var calque_eau := _couche("Eau")
	var masques: Dictionary = Terrain.peindre(calque_eau, eau, Terrain.EAU)   # l'eau et ses berges arrondies,
	Terrain.animer_eau(calque_eau)                     # le courant et les reflets.
	super()                                            # La suite normale d'une zone (calques, tri, météo...).
	for c in Terrain.cases_couvertes(masques, Terrain.COINS_EAU_BLOQUANTE):      # L'eau bloque (on ne marche pas dedans, on n'y pousse rien).
		occuper(c, self)
	_lieux()                                           # La remise, la villageoise, le panneau.
	_objets()                                          # Les caisses, les objets portables, le rocher.
	_enigme()                                          # Le bouton, l'enclos et sa barrière.
	BAC_A_SABLE.ajouter_retour_village(self, RETOUR_VILLAGE, Vector2i.RIGHT, Rect2i(0, 10, 1, 3))   # Sortie à gauche : retour au village d'essai.


# La remise (porte fermée), la villageoise et le panneau d'aide.
func _lieux() -> void:
	remise = Maison.new()                              # La remise...
	remise.name = "Remise"
	remise.largeur = 5
	remise.porte_colonne = 2                           # (porte en (5, 7) ; on se tient en (5, 8) pour frapper)
	remise.fenetres.assign([0, 4])
	remise.porte_ouvrable = false                      # Porte fermée : on frappe... sauf en portant (refus).
	remise.nom_lieu = "Remise"
	remise.position = Vector2(3, 8) * Personnage.TAILLE_CASE
	add_child(remise)
	villageoise = Pnj.new()                            # La villageoise...
	villageoise.name = "Porteuse"
	villageoise.nom_affiche = "Aude"                   # (un nom unique : les marqueurs de quête suivent le nom)
	villageoise.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/mira/standard"
	villageoise.se_promene = false                     # (elle reste à sa place)
	villageoise.repliques.assign(["Les caisses glissent si tu forces un peu contre elles.", "Et si tu portes quelque chose, pose-le avant de venir me parler !"])
	villageoise.position = Vector2(10, 9) * Personnage.TAILLE_CASE
	add_child(villageoise)
	var panneau := Decor.poser(self, "panneau", Vector2i(3, 13), 0)   # Le panneau d'aide.
	panneau.texte_perso = "Pousse les caisses en marchant contre elles. E devant un seau ou un sac pour le soulever, E pour le poser. F face à une caisse pour l'agripper (F encore pour la lâcher) + flèche opposée : la tirer. Caisse coincée : la pierre à rune la remet au départ. En portant, on marche plus lentement et on ne peut ni entrer ni parler."


# Les caisses à pousser, les objets à porter et le gros rocher.
func _objets() -> void:
	for c in [Vector2i(8, 6), Vector2i(12, 7), Vector2i(14, 5), Vector2i(11, 16), CASE_CAISSE_ENIGME]:
		caisses.append(ObjetMobile.poser_mobile(self, "caisse", c, "caisse", "Caisse"))   # (8,6) touche la remise ; (11,16) sur l'herbe, juste à gauche de la mare (poussée à droite : refusée).
	portables.append(ObjetMobile.poser_mobile(self, "seau", Vector2i(5, 14), "portable", "Seau"))
	portables.append(ObjetMobile.poser_mobile(self, "sac", Vector2i(7, 15), "portable", "Sac"))
	portables.append(ObjetMobile.poser_mobile(self, "sac", Vector2i(9, 14), "portable", "Sac de grain (quête)", 1))
	rocher = ObjetMobile.poser_mobile(self, "rocher", Vector2i(16, 8), "lourd", "Gros rocher")


# L'énigme : un bouton au sol, un enclos fermé par une barrière, une pomme dedans.
func _enigme() -> void:
	bouton = BoutonSol.poser(self, CASE_BOUTON)                     # Le bouton au sol...
	bouton.active.connect(ouvrir_barriere)                          # ... qui ouvre la barrière.
	for morceau in Decor.poser_enclos(self, ENCLOS, COLONNE_BARRIERE):   # L'enclos (avec sa barrière en bas).
		if morceau and morceau.type == "portail":
			barriere = morceau
			barriere.verrouiller(true)                              # Fermée à clé : le passage est bloqué, le battant ne s'ouvre pas.
			barriere.texte_perso = MESSAGE_BARRIERE_FERMEE          # E devant la barrière fermée : explique le lien avec le bouton.
			rune_barriere = RuneBarriere.new()                      # Petite rune éteinte sur le poteau de la barrière (même motif que le bouton).
			rune_barriere.name = "RuneBarriere"
			barriere.add_child(rune_barriere)
	ObjetAuSol.poser_objet(self, "pomme", Vector2i(25, 4), "enigme_pomme")   # La récompense, dans l'enclos.
	var caisse_enigme = occupants.get(CASE_CAISSE_ENIGME)          # La caisse de l'énigme (posée avant, dans _objets)...
	rune_remise = RuneRemise.poser(self, CASE_RUNE_REMISE, [caisse_enigme])   # ... et la pierre qui la remet au départ.


# Le bouton est enfoncé : la barrière se déverrouille (le passage du milieu est libre, le battant s'ouvre quand on arrive).
func ouvrir_barriere() -> void:
	if barriere == null or not is_instance_valid(barriere) or not barriere.verrouille:   # Déjà ouverte : rien à faire.
		return
	barriere.verrouiller(false)                            # Plus fermée à clé : on passe par le milieu, comme un vrai portail.
	barriere.texte_perso = ""                              # Plus de message « Fermé » une fois la barrière déverrouillée.
	if rune_barriere != null and is_instance_valid(rune_barriere):
		rune_barriere.allumer(true)                        # La rune de la barrière s'allume en or comme celle du bouton.
	if Sons.has_method("jouer_effet"):
		Sons.jouer_effet("porte_ouvrir", 1.0, 0.8)         # Un grincement de bois.
	MessageFlottant.montrer(self, barriere.position + Vector2(48, -40), "La barrière s'ouvre !")


# Les touches de ce bac à sable : R = tout remettre en place (on recharge la carte).
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde and not monde.heros_bloque():             # (pas pendant un dialogue, un combat ou une scène)
			monde.voyager(CHEMIN, DEPART, Vector2i.RIGHT)  # On revient au départ : caisses, objets et barrière comme au début.
			get_viewport().set_input_as_handled()


# Une couche de terrain (terre, eau...), sous les personnages.
func _couche(nom: String) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nom
	c.tile_set = TUILES
	c.z_index = -10                                    # Toujours sous les personnages.
	add_child(c)
	return c


# La petite rune gravée sur la barrière (éteinte tant qu'elle est fermée, dorée dès qu'elle s'ouvre).
class RuneBarriere extends Node2D:
	var allumee := false                               # État de la rune : faux = éteinte, vrai = allumée en or.

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # Pixel net, comme BoutonSol.

	# Allume ou éteint la rune et demande de la redessiner.
	func allumer(oui: bool) -> void:
		allumee = oui
		if allumee:                                    # Allumée : la lueur dorée reste bien visible la nuit.
			var brillant := CanvasItemMaterial.new()
			brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			material = brillant
		else:
			material = null
		queue_redraw()

	# Dessine un petit sceau de pierre gravé sur le poteau droit de la barrière (toujours visible, même ouverte).
	func _draw() -> void:
		draw_rect(Rect2(62, -25, 11, 11), BoutonSol.PIERRE_SOMBRE)  # Le contour sombre du sceau sur le poteau droit.
		draw_rect(Rect2(63, -24, 9, 9), BoutonSol.PIERRE)           # Le fond de pierre grise, comme la dalle au sol.
		var encre := BoutonSol.RUNE_ALLUMEE if allumee else BoutonSol.RUNE_ETEINTE
		draw_rect(Rect2(67, -23, 1, 7), encre)                      # Trait vertical de la rune.
		draw_rect(Rect2(64, -20, 7, 1), encre)                      # Trait horizontal de la rune.
		draw_rect(Rect2(65, -22, 1, 1), encre)                      # Quatre points aux coins, en écho à BoutonSol.
		draw_rect(Rect2(69, -22, 1, 1), encre)
		draw_rect(Rect2(65, -18, 1, 1), encre)
		draw_rect(Rect2(69, -18, 1, 1), encre)
