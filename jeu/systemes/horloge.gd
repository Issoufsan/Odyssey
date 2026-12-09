# horloge.gd : l'heure du jeu (jour / nuit). C'est un "autoload" : tout le jeu l'appelle avec "Horloge.".
# 1 journée du jeu = 24 minutes réelles (1 heure du jeu = 1 minute réelle).

extends Node

signal heure_changee(heure: int)      # Envoyé à chaque nouvelle heure pleine (8 h, 9 h...).
signal nuit_changee(est_nuit: bool)   # Envoyé quand la nuit tombe ou que le jour se lève.

const MINUTES_REELLES_PAR_JOUR := 24.0  # Durée d'une journée du jeu, en minutes réelles.
const DEBUT_NUIT := 20.5                # La nuit commence à 20 h 30...
const FIN_NUIT := 5.5                   # ... et finit à 5 h 30.

# La couleur de la lumière selon l'heure (on passe en douceur d'une étape à l'autre).
# Ton sombre voulu : la nuit est bleutée et assez sombre, mais on voit toujours le chemin.
const ETAPES := [
	[0.0, Color(0.32, 0.34, 0.58)],     # Minuit : bleu nuit.
	[4.5, Color(0.32, 0.34, 0.58)],     # Encore la nuit.
	[6.0, Color(0.95, 0.72, 0.68)],     # Aube : rose orangé.
	[8.0, Color(1.0, 1.0, 1.0)],        # Plein jour : couleurs normales.
	[17.5, Color(1.0, 1.0, 1.0)],       # Toujours le jour.
	[19.5, Color(1.0, 0.72, 0.55)],     # Coucher du soleil : orange.
	[21.0, Color(0.38, 0.38, 0.62)],    # Crépuscule.
	[24.0, Color(0.32, 0.34, 0.58)],    # Minuit (= 0 h).
]

var heure := 8.0          # L'heure actuelle (8.5 = 8 h 30).
var jour := 1             # Le numéro du jour.
var en_pause := false     # Vrai = le temps ne passe plus (menus, dialogues, combats, intérieurs...).


func _process(delta: float) -> void:
	if not en_pause:
		avancer(delta * 24.0 / (MINUTES_REELLES_PAR_JOUR * 60.0))   # Secondes réelles -> heures du jeu.


# Fait passer le temps d'un certain nombre d'heures du jeu.
func avancer(heures: float) -> void:
	var avant_heure := int(heure)          # L'heure pleine avant.
	var avant_nuit := est_nuit()           # Était-ce la nuit ?
	heure += heures
	while heure >= 24.0:                   # Minuit passé : nouveau jour.
		heure -= 24.0
		jour += 1
	if int(heure) != avant_heure:
		heure_changee.emit(int(heure))
	if est_nuit() != avant_nuit:
		nuit_changee.emit(est_nuit())


# Met l'horloge à une heure précise (ex : se réveiller à 7 h).
func regler(nouvelle_heure: float) -> void:
	var avant_nuit := est_nuit()
	heure = fposmod(nouvelle_heure, 24.0)  # Toujours entre 0 et 24.
	heure_changee.emit(int(heure))
	if est_nuit() != avant_nuit:
		nuit_changee.emit(est_nuit())


func est_nuit() -> bool:
	return heure >= DEBUT_NUIT or heure < FIN_NUIT


# LA LUNE : un cycle de 8 nuits (nouvelle lune -> pleine lune -> nouvelle lune).
# Une nuit commence à midi et finit le midi suivant : la lune ne change donc jamais en pleine nuit.
const NUITS_PAR_CYCLE := 8
const CLARTE_PLEINE_LUNE := 0.16   # De combien la pleine lune éclaircit la nuit.


# La clarté de la lune cette nuit : 0 = nouvelle lune (nuit noire), 1 = pleine lune.
func clarte_lune(numero_jour := -1, h := -1.0) -> float:
	if numero_jour < 0:
		numero_jour = jour
	if h < 0.0:
		h = heure
	var nuit := numero_jour if h >= 12.0 else numero_jour - 1   # Le numéro de la nuit en cours.
	var phase := float(posmod(nuit, NUITS_PAR_CYCLE)) / NUITS_PAR_CYCLE
	return (1.0 - cos(phase * TAU)) / 2.0                       # 0 -> 1 -> 0 en douceur.


# La couleur de la lumière pour une heure (par défaut : maintenant), lune comprise.
func couleur(h := -1.0, numero_jour := -1) -> Color:
	if h < 0.0:
		h = heure
	var base := _couleur_ciel(h)
	var sombre := 1.0 - base.get_luminance()                    # Plus il fait sombre, plus la lune compte.
	var bonus := clarte_lune(numero_jour, h) * CLARTE_PLEINE_LUNE * sombre
	return base.lerp(Color(0.75, 0.8, 1.0), bonus)              # La lune éclaircit en bleu argenté.


# La couleur du ciel seul (sans la lune).
func _couleur_ciel(h: float) -> Color:
	for i in ETAPES.size() - 1:            # On cherche les deux étapes qui entourent l'heure...
		var a: Array = ETAPES[i]
		var b: Array = ETAPES[i + 1]
		if h >= a[0] and h <= b[0]:
			var t: float = (h - a[0]) / (b[0] - a[0])   # ... et on mélange leurs couleurs.
			return (a[1] as Color).lerp(b[1], t)
	return Color.WHITE


# L'heure affichable, ex : "08:30".
func texte() -> String:
	return "%02d:%02d" % [int(heure), int(fmod(heure, 1.0) * 60.0)]
