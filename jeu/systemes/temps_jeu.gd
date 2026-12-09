# temps_jeu.gd : compte le VRAI temps de jeu (décision du 09/12 : visible sur le tableau, compte au classement).
# C'est un "autoload" : Godot le crée au lancement ; il tourne tout seul, rien à appeler.
# Le temps ne compte QUE si le joueur est là :
#   - la fenêtre du jeu est au premier plan (pas réduite, pas derrière une autre fenêtre) ;
#   - une touche, un clic ou un bouton de manette depuis moins de 2 minutes (jeu laissé ouvert = ne compte plus).
# Résultat dans user://temps_jeu.json : les secondes par jour et par carte. Envoyer_rapport le joint au rapport.

extends Node  # Un simple nœud, sans image.

const FICHIER := "user://temps_jeu.json"   # Où on enregistre (dossier du joueur, géré par Godot).
const INACTIF_APRES := 120.0               # Sans rien toucher pendant 2 minutes : le temps s'arrête.
const ENREGISTRER_TOUTES := 30.0           # On enregistre toutes les 30 secondes (et en quittant).

var jours: Dictionary = {}       # "AAAA-MM-JJ" → secondes jouées ce jour-là.
var zones: Dictionary = {}       # Nom de la carte → secondes jouées dedans.
var fichier := FICHIER           # (Les tests en mettent un autre, pour ne pas toucher au vrai.)
var au_premier_plan := true      # Faux quand la fenêtre du jeu n'est plus devant.
var sans_rien := INACTIF_APRES   # Secondes depuis la dernière action (au départ : rien compté avant une 1re touche).
var _a_enregistrer := 0.0        # Secondes comptées depuis le dernier enregistrement.


# Au lancement : relit le fichier, puis écoute toutes les touches de la fenêtre.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                  # Compte aussi pendant les menus (le joueur est là).
	if DisplayServer.get_name() == "headless":               # Tests automatiques (sans fenêtre) : on ne compte rien.
		set_process(false)
		return
	charger()                                                # Le temps déjà joué.
	get_window().window_input.connect(action)                # Chaque touche, clic... de la fenêtre (avant tout le reste).


# Une action du joueur : remet à zéro le délai d'inactivité (bouger la souris ne compte pas : trop facile par hasard).
func action(evenement: InputEvent) -> void:
	if evenement is InputEventKey or evenement is InputEventMouseButton or evenement is InputEventJoypadButton:
		if evenement.is_pressed():                           # Seulement quand on appuie (pas quand on relâche).
			sans_rien = 0.0
	elif evenement is InputEventJoypadMotion and absf(evenement.axis_value) > 0.5:   # Le joystick bien poussé.
		sans_rien = 0.0


# La fenêtre passe devant ou derrière.
func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_APPLICATION_FOCUS_IN:            # Revenue devant.
		au_premier_plan = true
	elif quoi == NOTIFICATION_APPLICATION_FOCUS_OUT:         # Partie derrière (ou réduite).
		au_premier_plan = false
	elif quoi == NOTIFICATION_WM_CLOSE_REQUEST:              # On ferme le jeu : on enregistre.
		enregistrer()


# À chaque image : compte le temps si le joueur est là.
func _process(delta: float) -> void:
	avancer(delta, Time.get_date_string_from_system(), _carte_actuelle())


# Le cœur du compteur (séparé pour les tests) : ajoute « delta » secondes au jour et à la carte, si le joueur est là.
func avancer(delta: float, jour: String, carte: String) -> void:
	var present := au_premier_plan and sans_rien < INACTIF_APRES   # Fenêtre devant, et une action il y a moins de 2 min.
	sans_rien += delta                                       # Le temps passe depuis la dernière action.
	if not present:                                          # Fenêtre derrière, ou plus personne : rien ne compte.
		return
	jours[jour] = float(jours.get(jour, 0.0)) + delta        # Le temps de ce jour.
	if carte != "":                                          # Et celui de la carte (s'il y en a une).
		zones[carte] = float(zones.get(carte, 0.0)) + delta
	_a_enregistrer += delta
	if _a_enregistrer >= ENREGISTRER_TOUTES:                 # De temps en temps : on enregistre (si le jeu plante, peu perdu).
		enregistrer()


# Le total joué, en secondes.
func total() -> float:
	var somme := 0.0
	for j: String in jours:
		somme += float(jours[j])
	return somme


# La carte où est le héros : le nom de son fichier (valcreux), ou de son script (cartes faites par le code), ou "".
func _carte_actuelle() -> String:
	var z: Node = Sons.zone_actuelle()                       # (Le bloc commun qui trouve la carte du héros.)
	if z == null:
		return ""                                            # Pas de carte : menus, écran titre.
	var nom := Sons.cle_zone(z)
	if nom == "" and z.get_script():                         # Carte faite par le code (bacs à sable) : son script.
		nom = (z.get_script() as Script).resource_path.get_file().get_basename()
	return nom


# Écrit le fichier (secondes arrondies).
func enregistrer() -> void:
	_a_enregistrer = 0.0
	var f := FileAccess.open(fichier, FileAccess.WRITE)
	if f == null:
		return                                               # Impossible d'écrire : tant pis, on réessaiera.
	f.store_string(JSON.stringify({"jours": _arrondi(jours), "zones": _arrondi(zones)}, "\t"))


# Relit le fichier (s'il existe).
func charger() -> void:
	jours = {}
	zones = {}
	if not FileAccess.file_exists(fichier):
		return
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	if donnees is Dictionary:                                # Fichier abîmé : on repart de zéro (sans planter).
		jours = donnees.get("jours", {}) if donnees.get("jours") is Dictionary else {}
		zones = donnees.get("zones", {}) if donnees.get("zones") is Dictionary else {}


# Les secondes arrondies (le fichier reste lisible).
static func _arrondi(d: Dictionary) -> Dictionary:
	var r := {}
	for k: String in d:
		r[k] = roundi(float(d[k]))
	return r
