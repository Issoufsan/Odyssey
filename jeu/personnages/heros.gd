# heros.gd : le héros, contrôlé au clavier ou à la manette.
# Il a tout ce qu'a un Personnage (personnage.gd), plus : lire les touches, courir, la caméra.

class_name Heros
extends Personnage

const VITESSE_MARCHE := 120.0   # Pixels par seconde en marchant.
const VITESSE_COURSE := 200.0   # Pixels par seconde en courant (touche Maj / bouton X).
# ESSAI #7 (10/12, choix B « plus réactif ») : la vitesse de marche, changée seulement par le terminal (² puis « vitesse 1-4 »)
# pour comparer. Elle revient à VITESSE_MARCHE à chaque lancement du jeu : la vitesse du vrai jeu ne change pas.
const DELAI_TOURNER := 0.09       # #15 : à l'arrêt, un appui plus court que ça (secondes) tourne le héros sans le faire marcher.
static var vitesse_marche := VITESSE_MARCHE   # La marche du héros en ce moment (pixels par seconde).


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
	pousser_porter = PousserPorter.new(self)  # Pousser les caisses, porter les objets (pousser_porter.gd).
	add_child(pousser_porter)
	endurance = Endurance.new(self)           # L'endurance : courir, pousser, porter fatiguent (endurance.gd).
	add_child(endurance)
	add_child(JaugeEndurance.rond(endurance)) # Le petit rond près du héros (si le réglage le demande).


var halo: Lumiere
var endurance: Endurance                      # L'endurance du héros (endurance.gd).
var etiquette: EtiquetteAction                # « [E] Parler », « [E] Regarder »... au-dessus de la cible.


var camera: CameraJeu
var pousser_porter: PousserPorter             # Pousser les caisses, porter les objets (voir pousser_porter.gd).


# Quitte la carte : s'il porte un objet, il le rend d'abord à la carte (on ne l'emporte jamais ailleurs).
func quitter_zone() -> void:
	if pousser_porter:
		pousser_porter.lacher_avant_depart()
	super()


# Entre dans une zone : la caméra se cale sur les bords de la nouvelle carte.
func entrer_dans(nouvelle_zone: Zone, c: Vector2i, direction: Vector2i) -> void:
	super(nouvelle_zone, c, direction)
	camera.ajuster_aux_bords(zone)
	camera.reset_physics_interpolation()      # Pas de glissement de caméra entre deux cartes.


# Fin d'un pas : s'il arrive sur une sortie (qu'on traverse en marchant), il voyage.
func _finir_pas() -> void:
	super()
	Sons.jouer_pas(zone, case, vitesse >= VITESSE_COURSE)     # Un bruit de pas selon le sol (herbe, terre, bois...) ; plus fort en courant.
	var sortie := zone.sortie_a(case)
	if sortie and not sortie.demande_action and pousser_porter.porte != null:   # En portant : on ne part pas.
		pousser_porter.montrer_message(PousserPorter.MESSAGE_REFUS)
	elif sortie and not sortie.demande_action:                # (Rare : sortie où l'on part en marchant dessus.)
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde:
			monde.voyager(sortie.cible(), sortie.case_arrivee, sortie.regard_arrivee, sortie.trajet_long, sortie.nom_destination)


# Vrai si le héros ne doit pas bouger (passage entre zones, dialogue ouvert...).
func bloque() -> bool:
	if pousser_porter and pousser_porter.en_geste():          # Il soulève ou pose un objet : il attend la fin du geste.
		return true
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
	elif event.is_action_pressed("agripper") and not bloque():   # F : agrippe ou lâche la caisse devant soi.
		if pousser_porter.sur_touche_agripper():
			get_viewport().set_input_as_handled()
	elif (event.is_action_pressed("sac") or event.is_action_pressed("grand_menu")) and not bloque():   # I, ou Tab (le grand menu) : le sac.
		var monde := _monde()
		if monde:
			pousser_porter.lacher_prise()                         # Un menu s'ouvre : il lâche la caisse.
			FenetreInventaire.ouvrir(monde)                       # La fenêtre du sac (le jeu se met en pause).
			get_viewport().set_input_as_handled()
	elif _touche_barre(event) >= 0 and not bloque():            # 1 à 4 : l'objet de la barre rapide.
		var texte := BarreRapide.utiliser(_touche_barre(event))
		MessageFlottant.montrer(get_parent(), position + Vector2(0, -40), texte)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("stats") and not bloque():     # C : la fenêtre du Système (niveau, stats, points à répartir).
		var monde_stats := _monde()
		if monde_stats:
			pousser_porter.lacher_prise()                         # Un menu s'ouvre : il lâche la caisse.
			FenetreStats.ouvrir(monde_stats)                      # (le jeu se met en pause)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("carte") and not bloque():     # M : la carte du monde.
		var monde_carte := _monde()
		if monde_carte:
			pousser_porter.lacher_prise()                         # Un menu s'ouvre : il lâche la caisse.
			FenetreCarte.ouvrir(monde_carte)                      # (le jeu se met en pause)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("journal") and not bloque():   # J (manette : Select) : le journal de quêtes.
		var monde := _monde()
		if monde:
			pousser_porter.lacher_prise()                         # Un menu s'ouvre : il lâche la caisse.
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
	if pousser_porter.sur_touche_action():                    # Soulever, poser (ou refus en portant) : c'est réglé là.
		_dernier_etat = []                                    # (l'étiquette change tout de suite)
		return true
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
			var id_marchand: String = cible.marchand          # Mémorise l'identifiant du marchand pour la boutique.
			var sur_choix := func(i: int) -> void:            # Garde la référence exacte pour pouvoir la déconnecter si besoin.
				if i == 0:                                    # Si le joueur choisit « Acheter / vendre » :
					FenetreBoutique.ouvrir_boutique(monde, id_marchand) #   ouvre la boutique de ce marchand.
			monde.dialogue.choisi.connect(sur_choix, CONNECT_ONE_SHOT) # Branche le choix du joueur (une seule fois).
			monde.dialogue.fini.connect(_sur_menu_marchand_ferme.bind(monde, sur_choix), CONNECT_ONE_SHOT) # Débranche le choix si le dialogue ferme sans choix.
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
			monde.dormir()                                    #   il choisit l'heure du réveil (ecran_sommeil.gd).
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


# Déconnecte le choix de boutique si la boîte de dialogue est fermée sans choix (ex. Échap ou fermer()).
func _sur_menu_marchand_ferme(monde: Monde, sur_choix: Callable) -> void:
	if monde.dialogue.choix_fait >= 0:                        # Un choix a été validé : sur_choix va prendre le relais.
		return                                                #   Ne rien déconnecter ici.
	if monde.dialogue.choisi.is_connected(sur_choix):         # Si le signal de choix est encore branché :
		monde.dialogue.choisi.disconnect(sur_choix)           #   le déconnecte pour éviter d'ouvrir la boutique plus tard.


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
	_suivre_touches()                         # Quelle flèche a été appuyée en dernier ? (avant le pas : il peut finir dans cette image)
	super(delta)                              # D'abord le déplacement commun.
	pousser_porter.avancer(delta)             # Le geste en cours (soulever, poser), s'il y en a un.
	if endurance:
		endurance.avancer(delta, activite())  # L'endurance baisse (effort) ou remonte (repos).
	_maj_indice()
	if not en_mouvement and not bloque():     # Entre deux pas (et pas pendant un passage) :
		var direction := lire_direction()
		if pousser_porter.est_agrippe() and pousser_porter.tirer(direction, delta):   # F a agrippé une caisse : il la tient (et la tire).
			pass
		elif direction != Vector2i.ZERO:
			_regler_vitesse()
			if _se_tourne(direction, delta):                   # #15 : appui tout court à l'arrêt : il se tourne seulement.
				pass
			elif not pousser_porter.peut_marcher_charge():     # #17 : épuisé en portant : il souffle avant de repartir.
				pass
			elif not pousser_porter.pousser(direction, delta):   # Une caisse devant ? Il la pousse (effort, puis elle glisse).
				tenter_pas(direction)                          # Sinon : un pas normal.
		else:
			_temps_tourne = 0.0                                # Touche lâchée : le prochain appui court pourra le tourner.
			_en_train_de_tourner = false
			pousser_porter.relacher()                          # Il arrête de pousser.
	elif bloque():                                             # Un dialogue, un combat, une scène commence pendant l'effort :
		pousser_porter.lacher_prise()                          #   il lâche la caisse...
		pousser_porter.relacher()                              #   ... et arrête de pousser (pas figé bras tendus).


# Un pas : si un animal est devant, il s'écarte d'abord (sinon il peut nous enfermer).
func tenter_pas(direction: Vector2i) -> bool:
	var devant = zone.occupants.get(case + direction) if zone else null
	if devant is Animal and not en_mouvement:
		devant.s_ecarter(case, direction)
	if super(direction):                      # Le pas commence : rien d'autre à faire.
		return true
	var cote := _pas_vers_pont(direction)     # Il bute contre le bout d'une rambarde : l'entrée du pont est juste à côté ?
	return cote != Vector2i.ZERO and super(cote)   #   Alors il se décale d'une case (la touche tenue le fait ensuite traverser).


# Le pas de côté (haut ou bas) qui met le héros en face du pont quand il bute sur le bout de sa rambarde ; zéro sinon.
# (23/12 : en sortant de chez Aldren et en marchant tout droit, on butait sur la rambarde, une rangée trop bas.)
func _pas_vers_pont(direction: Vector2i) -> Vector2i:
	if en_mouvement or direction.x == 0 or zone == null:   # Les ponts sont horizontaux : seulement en marchant à gauche ou à droite.
		return Vector2i.ZERO
	var devant = zone.occupants.get(case + direction)      # Ce qui bloque la case de devant.
	if not devant is Pont:                                 # Pas une rambarde : il reste bloqué, comme avant.
		return Vector2i.ZERO
	var tablier: Array[Vector2i] = devant.cases_tablier()  # Les cases où l'on marche sur ce pont.
	for cote: Vector2i in [Vector2i.UP, Vector2i.DOWN]:    # L'entrée est juste au-dessus, ou juste au-dessous ?
		if case + direction + cote in tablier and zone.est_libre(case + cote, self):
			return cote
	return Vector2i.ZERO


# À la fin d'un pas : si une direction est toujours appuyée, il repart AUSSITÔT.
func _continuer() -> bool:
	if bloque():                              # Un passage commence : il s'arrête.
		return false
	var direction := lire_direction()
	if pousser_porter.est_agrippe():          # Il tient une caisse (F) :
		if direction != Vector2i.ZERO and direction != regard and direction != -regard:   # Flèche de côté : il lâche et marche.
			pousser_porter.lacher_prise()
			_regler_vitesse()
			return tenter_pas(direction)
		if apparence.pose == "pousser":       # Il vient de tirer/pousser en tenant une caisse : il s'arrête
			return false                      #   (la case suivante demande un nouvel effort).
	if pousser_porter.porte == null and apparence.pose == "pousser":   # Il vient de suivre une caisse (ou de lâcher F) :
		pousser_porter.relacher()                              #   les bras reviennent (sinon il marcherait bras tendus).
	if direction == Vector2i.ZERO or not pousser_porter.peut_marcher_charge():   # Rien d'appuyé, ou épuisé en portant (#17) : il s'arrête.
		return false
	_regler_vitesse()
	return tenter_pas(direction)


# Marche ou course, selon la touche "courir".
func _regler_vitesse() -> void:
	if pousser_porter.porte != null:          # Il porte un objet : plus lent, et pas de course.
		vitesse = PousserPorter.VITESSE_PORTE
		return
	var veut_courir := Input.is_action_pressed("courir")
	vitesse = VITESSE_COURSE if veut_courir and (endurance == null or endurance.peut_courir()) else vitesse_marche   # Épuisé : marche forcée.


# Ce que fait le héros en ce moment, pour l'endurance : "pousser", "porter", "course", "marche" ou "repos".
func activite() -> String:
	if bloque():                              # Dialogue, scène, geste : il se repose.
		return "repos"
	if pousser_porter.direction_poussee != Vector2i.ZERO:   # Il force contre une caisse.
		return "pousser"
	if not en_mouvement:
		return "repos"
	if pousser_porter.porte != null:          # Il marche en portant.
		return "porter"
	return "course" if vitesse >= VITESSE_COURSE else "marche"


# Les 4 directions et leur touche.
const TOUCHES := {"haut": Vector2i.UP, "bas": Vector2i.DOWN, "gauche": Vector2i.LEFT, "droite": Vector2i.RIGHT}
var _touches: Array[String] = []              # Les flèches appuyées en ce moment, dans l'ordre (la dernière appuyée est à la fin).
var _temps_tourne := 0.0                      # Depuis combien de temps il se tourne sur place (secondes).
var _en_train_de_tourner := false             # Vrai pendant l'attente « tourner ou marcher ? ».


# Tient à jour la liste des flèches appuyées : lâchée = retirée ; nouvelle = ajoutée à la fin.
func _suivre_touches() -> void:
	for t in TOUCHES:
		if not Input.is_action_pressed(t):
			_touches.erase(t)
		elif not t in _touches:
			_touches.append(t)


# La direction appuyée (une seule à la fois : pas de diagonale), ou ZERO.
# La DERNIÈRE touche appuyée gagne, dans les 4 sens (avant, Q gagnait sur D et Z sur S, mais jamais l'inverse).
func lire_direction() -> Vector2i:
	_suivre_touches()
	return Vector2i.ZERO if _touches.is_empty() else TOUCHES[_touches.back()]


# #15 : à l'arrêt, une flèche vers un AUTRE côté le tourne d'abord ; il ne marche que si on la garde appuyée (comme Pokémon).
# Renvoie vrai tant qu'il ne fait que se tourner. (En marche, _continuer enchaîne les pas : aucun délai.)
func _se_tourne(direction: Vector2i, delta: float) -> bool:
	if direction != regard and _temps_tourne == 0.0:          # Nouvel appui vers un autre côté :
		regard = direction                                    #   il se tourne tout de suite,
		apparence.arreter(regard)
		_dernier_etat = []                                    #   (l'étiquette « [E] ... » suit)
		_en_train_de_tourner = true                           #   et on attend de voir si la touche reste appuyée.
	_temps_tourne += delta
	if _en_train_de_tourner and _temps_tourne >= DELAI_TOURNER:   # Touche gardée : il marche.
		_en_train_de_tourner = false
	return _en_train_de_tourner


# #13 : la touche « courir » restait parfois enfoncée pour le jeu (Maj relâchée pendant une capture Windows+Maj+S,
# un changement de fenêtre...). Si une touche du clavier arrive SANS Maj, ou si la fenêtre perd la main, on la relâche.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode != KEY_SHIFT and not event.shift_pressed \
			and Input.is_action_pressed("courir") and not _manette_court():
		Input.action_release("courir")


# La fenêtre du jeu perd la main : plus aucune touche n'est appuyée (sinon il court ou marche tout seul au retour).
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		for action in ["courir"] + TOUCHES.keys():
			Input.action_release(action)


# Vrai si c'est la manette (bouton X) qui fait courir : le clavier n'a rien à relâcher.
func _manette_court() -> bool:
	for m in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(m, JOY_BUTTON_X):
			return true
	return false


# Affiche le « E » au-dessus de ce qu'on peut utiliser, et le bandeau (destination, nom du lieu).
# (Recalculé seulement quand le héros change de case ou de direction : rapide, même avec 400 objets.)
var _dernier_etat := []


func _maj_indice() -> void:
	var devant_moi = zone.occupants.get(case + regard) if zone else null   # Qui est sur la case devant (un PNJ ou une caisse peut arriver ou partir).
	var etat := [case, regard, en_mouvement, bloque(), zone, pousser_porter.porte, devant_moi]
	if etat == _dernier_etat:
		return
	_dernier_etat = etat
	if pousser_porter.porte != null:                          # Il porte un objet : la seule action est « Poser » (si on peut).
		if not en_mouvement and not bloque() and pousser_porter.peut_poser():
			var haut_objet := pousser_porter.porte.rect_dessin().position.y - global_position.y   # Le haut de l'objet porté...
			etiquette.montrer("Poser", Vector2(0, haut_objet - 2))                                  # ... l'étiquette juste au-dessus (jamais sur le héros).
		else:
			etiquette.cacher()
		var monde_porte := _monde()
		if monde_porte:
			monde_porte.montrer_bandeau("")                   # (pas de bandeau « porte », « sortie » : on ne peut pas y aller)
		return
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
	if cible is ObjetAuSol:                                      # Un objet par terre : son nom vient du catalogue.
		return "Ramasser : " + cible.nom_affiche()
	if cible is ObjetMobile and cible.portable():                # Un pot, un seau, un sac : on peut le soulever.
		return "Soulever"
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


# La case de la barre rapide dont la touche (1 à 4) est appuyée, ou -1.
func _touche_barre(event: InputEvent) -> int:
	for k in BarreRapide.TAILLE:
		if event.is_action_pressed(BarreRapide.ACTIONS[k]):
			return k
	return -1
