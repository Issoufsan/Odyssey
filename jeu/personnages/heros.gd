# heros.gd : le héros, contrôlé au clavier ou à la manette.
# Il a tout ce qu'a un Personnage (personnage.gd), plus : lire les touches, courir, la caméra.

class_name Heros
extends Personnage

const VITESSE_MARCHE := 120.0   # Pixels par seconde en marchant.
const VITESSE_COURSE := 200.0   # Pixels par seconde en courant (touche Maj / bouton X).


func _ready() -> void:
	add_to_group("heros")
	super()                                   # Le démarrage commun (personnage.gd).
	camera = CameraJeu.new()                  # Une caméra qui le suit.
	add_child(camera)
	halo = Lumiere.new()                      # La nuit : une lueur douce autour de lui, pour voir où il marche.
	halo.rayon = 72.0
	halo.puissance = 0.45
	halo.couleur_lumiere = Color(0.85, 0.85, 1.0)   # Lumière froide, comme la lune.
	halo.position = Vector2(0, -8)
	add_child(halo)
	etiquette = EtiquetteAction.new()         # L'étiquette « [E] Parler » au-dessus de ce qu'on peut utiliser.
	add_child(etiquette)


var halo: Lumiere
var etiquette: EtiquetteAction                # « [E] Parler », « [E] Regarder »... au-dessus de la cible.


var camera: CameraJeu


# Entre dans une zone : la caméra se cale sur les bords de la nouvelle carte.
func entrer_dans(nouvelle_zone: Zone, c: Vector2i, direction: Vector2i) -> void:
	super(nouvelle_zone, c, direction)
	camera.ajuster_aux_bords(zone)
	camera.reset_physics_interpolation()      # Pas de glissement de caméra entre deux cartes.


# Fin d'un pas : s'il arrive sur une sortie (qu'on traverse en marchant), il voyage.
func _finir_pas() -> void:
	super()
	Sons.jouer_pas(zone, case, vitesse > VITESSE_MARCHE)      # Un bruit de pas selon le sol (herbe, terre, bois...).
	var sortie := zone.sortie_a(case)
	if sortie and not sortie.demande_action:                  # (Rare : sortie où l'on part en marchant dessus.)
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde:
			monde.voyager(sortie.cible(), sortie.case_arrivee, sortie.regard_arrivee, sortie.trajet_long, sortie.nom_destination)


# Vrai si le héros ne doit pas bouger (passage entre zones, dialogue ouvert...).
func bloque() -> bool:
	var monde := _monde()
	return monde != null and monde.heros_bloque()


func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde


# ------------------------------------------------------------------ INTERAGIR (touche E)

# Appui sur « interagir » : on agit avec ce qui est juste devant le héros.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir") and not en_mouvement and not bloque():
		if interagir():
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("sac") and not bloque():       # I / Tab : ouvrir le sac.
		var monde := _monde()
		if monde:
			FenetreInventaire.ouvrir(monde)                       # La fenêtre du sac (le jeu se met en pause).
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("stats") and not bloque():     # C : la fenêtre du Système (niveau, stats, points à répartir).
		var monde_stats := _monde()
		if monde_stats:
			FenetreStats.ouvrir(monde_stats)                      # (le jeu se met en pause)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("journal") and not bloque():   # J (manette : Select) : le journal de quêtes.
		var monde := _monde()
		if monde:
			JournalQuetes.ouvrir(monde)                           # Le parchemin du journal (le jeu se met en pause).
			get_viewport().set_input_as_handled()


# Ce qui est devant le héros, s'il y a quelque chose avec quoi agir, sinon null :
# villageois (même derrière un comptoir), objet à regarder, porte, sortie.
func cible_devant() -> Node:
	if zone == null:
		return null
	var devant := case + regard
	var qui = zone.occupants.get(devant)
	if qui is Pnj:
		return qui
	if qui is MonstreCarte:                                   # Un monstre sur la carte : on peut l'attaquer (avantage s'il ne nous a pas vus).
		return qui
	if qui is Decor and qui.type == "comptoir":               # Un comptoir : on parle à celui qui est derrière.
		var derriere = zone.occupants.get(devant + regard)
		if derriere is Pnj:
			return derriere
	if qui is Maison and qui.case_de_la_porte() == devant:   # Face à une porte.
		return qui
	var objet := zone.objet_interactif_a(devant)              # Un objet (même accroché au mur ou posé sur une table).
	if objet:
		return objet
	var sortie := zone.sortie_a(devant)                       # Face à une sortie (porte d'un intérieur)...
	if sortie == null:
		sortie = zone.sortie_a(case)                          # ... ou debout dessus (bord de la carte).
	if sortie and sortie.demande_action:
		return sortie
	return null


# Agit avec ce qui est devant. Renvoie vrai s'il s'est passé quelque chose.
func interagir() -> bool:
	var cible := cible_devant()
	var monde := _monde()
	if cible == null or monde == null:
		return false
	if cible is Pnj:
		cible.parler(self)                                    # Le villageois se tourne vers le héros et parle.
		if Dialogues.lancer(monde.dialogue, cible):           # Une conversation de jeu/dialogues/ (avec choix...) : elle s'occupe de tout.
			return true
		var boutique: bool = cible.marchand != "" and Emotes.paroles(cible.nom_affiche).is_empty()   # Un marchand (sans quête à dire) :
		monde.dialogue.ouvrir(cible.repliques_pour(self), cible.nom_affiche, ["Acheter / vendre", "Au revoir"] if boutique else [])
		monde.dialogue.fini.connect(cible.fin_de_discussion, CONNECT_ONE_SHOT)
		if boutique:                                          #   « Acheter / vendre » ouvre sa boutique (fenetre_boutique.gd).
			var id_marchand: String = cible.marchand
			monde.dialogue.choisi.connect(func(i): if i == 0: FenetreBoutique.ouvrir_boutique(monde, id_marchand), CONNECT_ONE_SHOT)
	elif cible is MonstreCarte:                               # Un monstre : on l'attaque (E), le combat commence.
		cible.attaque_du_heros(self)
	elif cible is ObjetAuSol:                                 # Un objet par terre : on le ramasse.
		cible.ramasser(monde)
		_dernier_etat = []                                    # (l'étiquette « Ramasser » disparaît tout de suite)
	elif cible is Rangement:                                  # Un coffre, une bibliothèque : la fenêtre s'ouvre.
		FenetreInventaire.ouvrir(monde, cible)
	elif cible is Decor:
		if cible.sur_action.is_valid():                       # Un objet qui a sa propre fonction (ex : « Taille du texte ») :
			cible.sur_action.call()                           #   on l'appelle.
		elif cible.action == "dormir":                        # Un lit : on propose de dormir.
			monde.dialogue.ouvrir(["Dormir jusqu'au matin ?"], "", ["Oui", "Non"])
			monde.dialogue.choisi.connect(func(i): if i == 0: monde.dormir(), CONNECT_ONE_SHOT)
		else:
			monde.dialogue.ouvrir([cible.texte()])            # Panneau, bibliothèque, cheminée... : un petit texte.
	elif cible is Maison:
		if cible.sur_entree.is_valid():                       # Une porte qui a sa propre fonction (ex : l'Atelier du créateur) :
			cible.sur_entree.call()                           #   on l'appelle.
		elif cible.porte_ouvrable and cible.interieur != "":
			entrer(cible)
		else:
			monde.dialogue.ouvrir([Pnj.texte_quand_on_frappe(cible)]) # Porte fermée : on frappe (« ... dort » si un villageois dort dedans).
	elif cible is Sortie:
		partir(cible)
	return true


# Entre dans un bâtiment (fondu, puis on apparaît à l'intérieur).
func entrer(maison: Maison) -> void:
	var monde := _monde()
	if monde:
		Sons.jouer_effet("porte_ouvrir")                      # La porte s'ouvre (on l'entend).
		monde.voyager(maison.interieur, maison.case_interieur, Vector2i.UP)


# Prend une sortie (bord de carte, porte d'un intérieur).
func partir(sortie: Sortie) -> void:
	var monde := _monde()
	if monde:
		if zone and not zone.exterieur:                       # On sort d'un bâtiment : la porte se referme derrière nous.
			Sons.jouer_effet("porte_fermer")
		monde.voyager(sortie.cible(), sortie.case_arrivee, sortie.regard_arrivee, sortie.trajet_long, sortie.nom_destination)


# Le texte du bandeau en bas de l'écran pour la cible (vide = pas de bandeau).
func texte_bandeau(cible: Node) -> String:
	if cible is Sortie:
		return cible.texte_bandeau() + "   [E]"
	if cible is Maison:
		if cible.sur_entree.is_valid():                       # Porte à fonction : son nom (« Atelier du créateur [E] »).
			return cible.nom_lieu + "   [E]"
		if cible.porte_ouvrable and cible.interieur != "":
			return (cible.nom_lieu if cible.nom_lieu != "" else "Entrer") + "   [E]"
		return "Frapper   [E]"
	return ""


func _process(delta: float) -> void:
	super(delta)                              # D'abord le déplacement commun.
	_maj_indice()
	if not en_mouvement and not bloque():     # Entre deux pas (et pas pendant un passage) :
		var direction := lire_direction()
		if direction != Vector2i.ZERO:
			_regler_vitesse()
			tenter_pas(direction)


# À la fin d'un pas : si une direction est toujours appuyée, il repart AUSSITÔT.
func _continuer() -> bool:
	if bloque():                              # Un passage commence : il s'arrête.
		return false
	var direction := lire_direction()
	if direction == Vector2i.ZERO:
		return false
	_regler_vitesse()
	return tenter_pas(direction)


# Marche ou course, selon la touche "courir".
func _regler_vitesse() -> void:
	vitesse = VITESSE_COURSE if Input.is_action_pressed("courir") else VITESSE_MARCHE


# La direction appuyée (une seule à la fois : pas de diagonale), ou ZERO.
func lire_direction() -> Vector2i:
	if Input.is_action_pressed("haut"):
		return Vector2i.UP
	if Input.is_action_pressed("bas"):
		return Vector2i.DOWN
	if Input.is_action_pressed("gauche"):
		return Vector2i.LEFT
	if Input.is_action_pressed("droite"):
		return Vector2i.RIGHT
	return Vector2i.ZERO


# Affiche le « E » au-dessus de ce qu'on peut utiliser, et le bandeau (destination, nom du lieu).
# (Recalculé seulement quand le héros change de case ou de direction : rapide, même avec 400 objets.)
var _dernier_etat := []


func _maj_indice() -> void:
	var etat := [case, regard, en_mouvement, bloque(), zone]
	if etat == _dernier_etat:
		return
	_dernier_etat = etat
	var cible := cible_devant() if not en_mouvement and not bloque() else null
	var action := verbe_action(cible) if cible else ""
	if action != "" and texte_bandeau(cible) == "":           # (porte, sortie : c'est le bandeau en bas qui le dit)
		var haut := _haut_de(cible)
		haut.y = minf(haut.y, global_position.y - 50)            # Cible sous le héros : la bulle passe au-dessus de sa tête (sinon elle cache son corps).
		etiquette.montrer(action, haut - global_position + Vector2(0, -2))
	else:
		etiquette.cacher()
	var monde := _monde()
	if monde:
		monde.montrer_bandeau(texte_bandeau(cible) if cible else "")


# Le verbe de l'action : ce qui va se passer si on appuie sur E.
func verbe_action(cible: Node) -> String:
	if cible is MonstreCarte:                                    # Un monstre sur la carte : « Attaquer ».
		return "Attaquer"
	if cible is Mannequin:                                       # Un mannequin de l'arène : on vient pour se battre.
		return "Combattre"
	if cible is Pnj:
		return "Parler"
	if cible is ObjetAuSol:                                      # Un objet par terre.
		return "Ramasser"
	if cible is Rangement:                                       # « Ouvrir » un coffre, « Fouiller » une bibliothèque.
		return cible.verbe()
	if cible is Decor:
		if cible.sur_action.is_valid() and cible.verbe_perso != "":   # Un objet à fonction : son propre mot.
			return cible.verbe_perso
		if cible.action == "dormir":
			return "Dormir"
		if cible.type in ["panneau", "tableau_quetes", "tableau_affichage", "carte_murale"]:
			return "Lire"
		return "Regarder"
	if cible is Maison:
		return "Entrer" if cible.sur_entree.is_valid() or (cible.porte_ouvrable and cible.interieur != "") else "Frapper"
	if cible is Sortie:
		return "Partir"
	return ""


# Le haut du dessin de la cible (en pixels du monde) : l'étiquette se pose juste au-dessus.
func _haut_de(cible: Node2D) -> Vector2:
	if cible is Personnage:
		return cible.global_position + Vector2(0, -50)            # Au-dessus de la tête.
	var haut := INF
	for s in cible.find_children("*", "Sprite2D", true, false):
		var sp := s as Sprite2D
		if sp.visible and sp.texture:
			haut = minf(haut, (sp.get_global_transform() * sp.get_rect()).position.y)
	var c := Personnage.centre(case + regard)
	return Vector2(c.x, haut if haut < INF else c.y - 24)
