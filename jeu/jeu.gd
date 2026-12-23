# jeu.gd : la scène de départ du jeu.
# Au lancement : le MENU DE DÉPART (voir jeu/interface/menu_depart.gd).
# Selon le choix : on CONTINUE la dernière partie, on en CHARGE une, on commence une NOUVELLE partie
# (scène d'ouverture, créateur de personnage, puis Valcreux), ou (développeur) le village d'essai / Valcreux libre.
# En jeu, Échap ouvre le MENU PAUSE (le même menu, en mode pause) ; « Retour au menu principal » revient ici.
# Pour sauter le menu (tests, outils) : menu_au_demarrage = false, ou lancer Godot avec « -- --sans-menu ».

extends Node

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le vrai jeu.
const DEPART_VALCREUX := Vector2i(6, 16)                      # La case de départ à Valcreux.
const DESSIN_HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros si aucun look n'est enregistré.
const MENU := "res://jeu/interface/menu_depart.tscn"          # Le menu de départ.
const CREATEUR := "res://jeu/interface/createur_personnage.tscn"   # Le créateur de personnage.
# Touches F3 à F10 (demande du 2026-12-07) : on va TOUT DE SUITE dans un bac à sable, sans passer par le village d'essai.
# On arrive à côté de sa sortie de gauche (celle qui ramène au village d'essai), en regardant vers la droite.
const RACCOURCIS_BACS := {
	KEY_F3: ["res://jeu/essai/bac_a_sable.tscn", Vector2i(1, 10)],             # F3 : bac à sable principal (arène, sac, animaux, herbes).
	KEY_F4: ["res://jeu/essai/bac_a_sable_combat.tscn", Vector2i(1, 11)],      # F4 : combat (monstres, hautes herbes, niveaux).
	KEY_F5: ["res://jeu/essai/bac_a_sable_faim.tscn", Vector2i(1, 11)],        # F5 : faim (héros et Sept).
	KEY_F6: ["res://jeu/essai/bac_a_sable_pousser.tscn", Vector2i(1, 11)],     # F6 : pousser et porter (caisses, énigme).
	KEY_F7: ["res://jeu/essai/bac_a_sable_boutique.tscn", Vector2i(1, 11)],    # F7 : boutique et journal de quêtes.
	KEY_F8: ["res://jeu/essai/bac_a_sable_compagnons.tscn", Vector2i(1, 11)],  # F8 : compagnons (Lysa).
	KEY_F9: ["res://jeu/essai/bac_a_sable_interieur.tscn", Vector2i(9, 9)],   # F9 : intérieur (case d'entrée devant la porte).
	KEY_F10: ["res://jeu/essai/village_essai.tscn", Vector2i(13, 9)],          # F10 : village d'essai.
}
const ARGUMENT_SANS_MENU := "--sans-menu"                     # L'argument (après « -- ») qui saute le menu : on démarre à Valcreux.

@export var menu_au_demarrage := true                         # Vrai : le menu s'ouvre au lancement. Faux : directement Valcreux.
var fichier_apparence := ApparenceHeros.FICHIER               # Où est enregistré le look du créateur (les tests en changent).
var fichier_touches_bacs := VillageEssai.FICHIER_TOUCHES_BACS   # Où sont enregistrées les touches F3-F10 (les tests en changent).
var quitter_le_jeu := func(): get_tree().quit()               # Ce que fait « Quitter » (les tests le remplacent : ils ne ferment pas tout).
var menu: MenuDepart = null                                   # Le menu de départ (null s'il est fermé).
var monde: Monde = null                                       # Le monde (null tant qu'on est dans le menu).


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                   # Les touches F1 / F2 / F12 marchent même quand le jeu est en pause.
	add_to_group("jeu")                                       # (Le menu pause le retrouve : « Retour au menu principal ».)
	if ARGUMENT_SANS_MENU in OS.get_cmdline_user_args():      # « --sans-menu » donné au lancement ?
		menu_au_demarrage = false                             # (Alors pas de menu.)
	if menu_au_demarrage:                                     # Avec menu :
		ouvrir_menu()                                         # le menu de départ...
	else:                                                     # Sans menu :
		lancer("valcreux")                                    # ... directement le vrai jeu.


# ------------------------------------------------------------------ LE MENU

# Ouvre le menu de départ (au lancement).
func ouvrir_menu() -> void:
	menu = load(MENU).instantiate()                           # Le menu...
	menu.choisi.connect(_sur_choix)                           # (on est prévenu du choix)
	add_child(menu)                                           # ... s'affiche.


# Le joueur a choisi dans le menu : on ferme le menu et on lance ce qu'il a choisi.
func _sur_choix(id: String) -> void:
	if id == "quitter":                                       # « Quitter » : on ferme le jeu.
		quitter_le_jeu.call()
		return
	fermer_menu()                                             # Le menu s'en va...
	lancer(id)                                                # ... et on lance le choix.


# Ferme le menu (s'il est ouvert).
func fermer_menu() -> void:
	if menu and is_instance_valid(menu):                      # Le menu est là :
		menu.queue_free()                                     # il s'en va.
	menu = null                                               # (plus de menu)


# Lance un choix du menu : "continuer", "nouvelle:2", "charger:1", "village", "valcreux" ou "histoire".
func lancer(id: String) -> void:
	var n := int(id.get_slice(":", 1)) if id.contains(":") else 0   # (l'emplacement : 2 pour « nouvelle:2 »)
	match id.get_slice(":", 0):
		"continuer":                                          # La dernière partie sauvegardée.
			charger_partie(Sauvegarde.plus_recente())
		"charger":                                            # Une partie choisie.
			charger_partie(n)
		"nouvelle":                                           # Une nouvelle partie dans l'emplacement n : tout recommence...
			Sauvegarde.effacer(n)                             # (l'ancienne partie de cet emplacement s'en va)
			Sauvegarde.nouvelle_partie(n)
			commencer_histoire()                              # ... avec l'histoire depuis le début.
		"village":                                            # Le village d'essai (pas une partie : pas de sauvegarde auto).
			Sauvegarde.emplacement_actif = 0
			aller(VillageEssai.CHEMIN, VillageEssai.DEPART, VillageEssai.DEPART_REGARD)
		"valcreux":                                           # Valcreux, libre (sans histoire, pas une partie).
			Sauvegarde.emplacement_actif = 0
			aller(VALCREUX, DEPART_VALCREUX, Vector2i.DOWN)
		"histoire":                                           # L'histoire depuis le début (sans emplacement).
			commencer_histoire()


# CHARGE la partie n : tout l'état du jeu est remis (Sauvegarde.charger), puis le monde est refait
# avec le héros à sa place (zone, case, direction) et son look. Faux si la partie est vide.
func charger_partie(n: int) -> bool:
	var d := Sauvegarde.charger(n)                            # L'état du jeu (sac, quêtes, heure...).
	if d.is_empty():                                          # Rien à charger : retour au menu.
		if monde == null and menu == null:
			ouvrir_menu()
		return false
	_fermer_ecrans()                                          # (Tout ce qui était ouvert se ferme.)
	if monde:                                                 # Un ancien monde : il s'en va.
		_retirer_monde()
	var lieu := Sauvegarde.lieu_de(d)                         # Où remettre le héros...
	_creer_monde(lieu["zone"], lieu["case"], lieu["regard"], Sauvegarde.apparence_de(d))   # ... avec son look.
	return true


# Le menu pause : « Retour au menu principal » (après confirmation). La partie se ferme, le menu de départ revient.
func retour_menu_principal() -> void:
	_fermer_ecrans()                                          # Tout ce qui était ouvert se ferme (et la pause s'arrête).
	if monde:                                                 # Le monde s'en va.
		_retirer_monde()
	Sauvegarde.emplacement_actif = 0                          # Plus de partie en cours.
	Horloge.en_pause = false                                  # (l'horloge repart au prochain lancement)
	ouvrir_menu()                                             # Le menu de départ revient.


# Retire le monde tout de suite (plus dans le groupe "monde"), puis le détruit.
func _retirer_monde() -> void:
	remove_child(monde)                                       # Hors du jeu tout de suite...
	monde.queue_free()                                        # ... et détruit.
	monde = null


# Va dans une carte : crée le monde la première fois (avec le look enregistré), sinon fait un voyage normal.
func aller(carte: String, case: Vector2i, regard: Vector2i) -> void:
	if monde == null:                                         # Pas encore de monde : on le crée.
		_creer_monde(carte, case, regard)
	else:                                                     # Déjà un monde : un voyage (fondu au noir).
		monde.voyager(carte, case, regard)


# Crée le monde et y pose le héros. Son look : "look" s'il est donné (une partie chargée : un ApparenceHeros
# ou un dossier de calques), sinon celui enregistré par le créateur, s'il existe (sinon le dessin de base).
func _creer_monde(carte: String, case: Vector2i, regard: Vector2i, look_donne: Variant = null) -> void:
	monde = Monde.new()                                       # Le monde (zones, héros, jour/nuit).
	monde.name = "Monde"                                      # (Son nom : les tests le retrouvent avec get_node("Monde").)
	monde.process_mode = Node.PROCESS_MODE_PAUSABLE           # Lui s'arrête quand le jeu est en pause (créateur, sac).
	add_child(monde)                                          # (ajouté au jeu)
	if look_donne != null:                                    # Le look de la partie chargée :
		monde.demarrer(carte, case, regard, look_donne)
		return
	var look := ApparenceHeros.charger_fichier(fichier_apparence)   # Le look enregistré (null s'il n'y en a pas)...
	monde.demarrer(carte, case, regard, look if look else DESSIN_HEROS)   # ... sinon le dessin de base.


# ------------------------------------------------------------------ L'HISTOIRE

# « Commencer l'histoire » : la scène d'ouverture (ciel qui se fend, « Pardonnez-nous. »), puis, pendant le noir,
# le créateur de personnage, puis « Valcreux, au matin » : le héros se réveille et on joue.
func commencer_histoire() -> void:
	Horloge.regler(23.5)                                      # Nuit noire dès le départ : évite le faux départ audio du village.
	aller(VALCREUX, DEPART_VALCREUX, Vector2i.DOWN)           # Le héros à Valcreux...
	var scene := Cinematique.new()                            # ... et le « metteur en scène »...
	scene.name = "SceneOuverture"                             # (son nom, pour les tests)
	monde.zone.add_child(scene)                               # ... posé dans la carte.
	var etapes := ScenesHistoire.ouverture("", choisir_look)  # L'ouverture, avec le créateur pendant le noir.
	etapes.push_front(["fondu", "vers_noir", 0.0])            # (Noir tout de suite : on ne voit pas Valcreux avant le ciel.)
	await scene.jouer(etapes)                                 # La scène se joue jusqu'au bout...
	if is_instance_valid(scene):                              # ... puis on la range.
		scene.queue_free()
	if is_instance_valid(monde) and monde.is_inside_tree():   # Le héros se réveille : première sauvegarde automatique.
		Sauvegarde.auto("debut")


# Le créateur de personnage, pendant la scène d'ouverture. On attend qu'il soit fermé.
# « Commencer » : le héros prend ce look (enregistré). « Retour » : il garde son look actuel.
func choisir_look() -> void:
	var createur: CreateurPersonnage = load(CREATEUR).instantiate()   # L'écran du créateur...
	createur.preparer(monde.heros.look)                       # ... qui part du look actuel du héros (s'il en a un).
	var couche := monde.hud.get_parent() as CanvasLayer       # La couche des cœurs et du nom du lieu...
	couche.visible = false                                    # ... cachée pendant le créateur.
	var resultat := []                                        # (Le look choisi, s'il y en a un.)
	createur.fini.connect(func(look: ApparenceHeros): resultat.append(look))   # « Commencer » : on garde le look.
	monde.add_child(createur)                                 # L'écran s'affiche...
	createur.layer = 95                                       # ... par-dessus le noir de la scène.
	await createur.tree_exited                                # On attend qu'il se ferme (Commencer ou Retour).
	if not is_instance_valid(monde) or not monde.is_inside_tree():   # (Le jeu s'est fermé entre-temps : plus rien à faire.)
		return
	couche.visible = true                                     # L'affichage revient.
	if not resultat.is_empty():                               # « Commencer » :
		monde.heros.habiller(resultat[0])                     # le héros prend le nouveau look...
		resultat[0].sauver(fichier_apparence)                 # ... gardé dans un fichier (rechargé au prochain lancement).


# ------------------------------------------------------------------ TOUCHES DE TEST

# Touches de TEST (seulement pendant le développement). Elles marchent partout (menu, jeu, scène, créateur, sac) :
#   F1  : va dans le VRAI JEU (Valcreux) ;
#   F2  : va dans le VILLAGE D'ESSAI : de là, on marche vers chaque bac à sable
#         (bac à sable principal, horaires, scènes animées), l'Atelier du créateur et le panneau « Taille du texte » ;
#   F12 : avance l'horloge de 2 heures ;
#   F11 : force la météo suivante (hasard → clair → nuageux → pluie → brouillard → orage → hasard), voir meteo.gd ;
#   ²   : ouvre ou ferme le terminal de développeur (commandes rapides).
# Échap (en jeu seulement) : le MENU PAUSE.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu") and peut_ouvrir_pause():   # Échap en jeu : le menu pause.
		MenuDepart.ouvrir_pause(monde)
		get_viewport().set_input_as_handled()
		return
	if not (OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo):   # Seulement un appui (pas la répétition).
		return
	if event.physical_keycode == KEY_QUOTELEFT:               # ² : ouvre ou ferme le terminal de développeur.
		preload("res://jeu/interface/terminal_dev.gd").basculer(self)
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_F1:                                               # F1 : le vrai jeu.
			_fermer_ecrans()                                  # (Menu, scène, créateur, sac : tout se ferme.)
			aller(VALCREUX, DEPART_VALCREUX, Vector2i.DOWN)   # (Valcreux.)
		KEY_F2:                                               # F2 : le village d'essai.
			_fermer_ecrans()                                  # (Tout se ferme.)
			aller(VillageEssai.CHEMIN, VillageEssai.DEPART, VillageEssai.DEPART_REGARD)   # (Le village d'essai.)
		KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10:   # F3 à F10 : un bac à sable directement.
			_fermer_ecrans()                                  # (Tout se ferme.)
			Sauvegarde.emplacement_actif = 0                  # Pas une partie en cours (pas de sauvegarde auto).
			var dest := _destination_touche(event.keycode)    # [la carte, la case d'arrivée, le regard]
			aller(dest[0], dest[1], dest[2])                  # (On y va.)
		KEY_F12:                                              # F12 : +2 heures.
			Horloge.avancer(2.0)
		KEY_F11:                                              # F11 : la météo suivante (forcée).
			Meteo.forcer_suivant()
			if monde and monde.heros and monde.zone:          # (le nom du temps s'affiche au-dessus du héros)
				MessageFlottant.montrer(monde.zone, monde.heros.position + Vector2(0, -40), "Météo : " + Meteo.texte(monde.zone.meteo if monde.zone.meteo != "" else "village"))
		_:                                                    # Une autre touche : pas pour nous.
			return
	get_viewport().set_input_as_handled()                     # (La touche est utilisée ici.)


# Renvoie [carte, case_arrivee, regard] pour une touche F3 à F10, en lisant user://touches_bacs.cfg (ou les défauts).
func _destination_touche(touche: Key) -> Array:
	var reglage := VillageEssai.lire_touches_bacs(fichier_touches_bacs)   # Lit le fichier de réglage (ou les défauts).
	var chemin: String = RACCOURCIS_BACS[touche][0]           # Bac par défaut de cette touche.
	for info in VillageEssai.TOUCHES_F:                       # Cherche le nom de la touche ("F3"..."F10").
		if info["code"] == touche:                            # Trouvé :
			chemin = reglage.get(info["cle"], chemin)         #   prend le chemin enregistré s'il existe.
			break
	if chemin == VillageEssai.CHEMIN:                         # Cas du village d'essai lui-même :
		return [chemin, VillageEssai.DEPART, VillageEssai.DEPART_REGARD]
	for bac in RACCOURCIS_BACS.values():                      # Cherche la case d'arrivée connue dans RACCOURCIS_BACS...
		if bac[0] == chemin:
			return [chemin, bac[1], Vector2i.RIGHT]
	for bac in TerminalDev.BACS.values():                     # ... sinon dans la liste du terminal de développeur...
		if bac[0] == chemin:
			return [chemin, bac[1], bac[2]]
	return [chemin, Vector2i(1, 11), Vector2i.RIGHT]          # ... sinon une case sûre à gauche, regard vers la droite.


# Vrai si Échap peut ouvrir le menu pause : en jeu (pas dans le menu de départ), rien d'autre d'ouvert,
# pas de pause en cours (sac, journal, boutique...), pas de dialogue, de voyage ni de scène animée.
func peut_ouvrir_pause() -> bool:
	return monde != null and menu == null and not get_tree().paused and not monde.heros_bloque() \
		and get_tree().get_nodes_in_group("menu_pause").is_empty()


# Ferme tout ce qui est ouvert par-dessus le jeu, pour qu'un voyage F1 / F2 marche n'importe quand :
# le menu de départ, une scène animée en cours, le créateur de personnage, le sac ou un coffre.
func _fermer_ecrans() -> void:
	fermer_menu()                                             # Le menu de départ.
	for pause in get_tree().get_nodes_in_group("menu_pause"): # Le menu pause.
		pause.queue_free()
	for scene in get_tree().get_nodes_in_group("cinematiques"):   # Une scène animée en cours : arrêtée net.
		scene.arreter()
	for fenetre in get_tree().get_nodes_in_group("fenetre_inventaire"):   # Le sac ou un coffre : fermé.
		fenetre.fermer()
	if monde:                                                 # Le monde est là :
		for enfant in monde.get_children():                   # le créateur de personnage se ferme sans rien changer...
			if enfant is CreateurPersonnage:
				enfant.queue_free()
		(monde.hud.get_parent() as CanvasLayer).visible = true   # ... et les cœurs et le nom du lieu reviennent.
	get_tree().paused = false                                 # Le jeu reprend (le créateur ou le sac l'avait mis en pause).
