# horloge.gd : l'heure du jeu (jour, heures, minutes).
# Chargé automatiquement au lancement (autoload "Horloge") : tout le jeu peut demander l'heure.
# Les villageois s'en servent pour suivre leur routine, et la lumière pour passer du jour à la nuit.

extends Node  # Un simple "Node" : ce script ne dessine rien, il compte le temps.

signal nouvelle_minute(minutes: int)  # Signal envoyé à chaque nouvelle minute de jeu (pour l'affichage de l'heure).

var MINUTES_PAR_SECONDE: float = Donnees.reglage("minutes_par_seconde", 2.0)  # Vitesse du temps (reglages_jeu.csv).
var HEURE_DE_DEPART: int = vers_minutes(Donnees.reglage("heure_depart", "07:00"))  # Heure de départ, en minutes depuis minuit (reglages_jeu.csv).
const MINUTES_PAR_JOUR := 24 * 60 # Une journée = 1440 minutes.

var jour := 1                                     # Numéro du jour en cours (commence au jour 1).
var minutes_ecoulees: float = HEURE_DE_DEPART     # Minutes écoulées depuis minuit (avec des décimales pour la fluidité).


# Appelée à chaque image du jeu. "delta" = temps réel écoulé depuis l'image précédente (en secondes).
func _process(delta: float) -> void:
	var minute_avant := minutes()                         # On note la minute actuelle (sans décimales).
	minutes_ecoulees += delta * MINUTES_PAR_SECONDE       # On fait avancer le temps du jeu.
	if minutes_ecoulees >= MINUTES_PAR_JOUR:              # Si on dépasse minuit...
		minutes_ecoulees -= MINUTES_PAR_JOUR              # ... on repart de 0 h 00,
		jour += 1                                         # et on passe au jour suivant.
	if minutes() != minute_avant:                         # Si on a changé de minute,
		nouvelle_minute.emit(minutes())                   # on prévient ceux qui écoutent (l'affichage de l'heure).


# Renvoie l'heure actuelle en minutes entières depuis minuit (ex : 8 h 30 -> 510).
func minutes() -> int:
	return int(minutes_ecoulees)


# Renvoie l'heure sous forme de texte, par exemple "08:30".
func texte_heure() -> String:
	return "%02d:%02d" % [minutes() / 60, minutes() % 60]  # %02d = nombre sur 2 chiffres (8 -> "08").


# Transforme un texte "HH:MM" (ex : "18:30") en minutes depuis minuit (ex : 1110).
func vers_minutes(texte: String) -> int:
	var morceaux := texte.split(":")                       # "18:30" -> ["18", "30"]
	return int(morceaux[0]) * 60 + int(morceaux[1])        # 18 × 60 + 30 = 1110
