# etat_heros.gd : ce que le héros GARDE d'un moment à l'autre du jeu : sa vie (en cœurs), ses pièces.
# Toutes les valeurs sont « static » : il n'en existe qu'une seule copie, que tout le jeu lit avec « EtatHeros. ».
#
# RÈGLE DE LA VIE (décidée le 2026-12-05, inspirée de Minecraft, écrite aussi dans bible/01_monde.md) :
#   - 1 cœur = 20 PV, donc 1 demi-cœur = 10 PV.
#   - Le héros commence avec 3 cœurs = 60 PV. Plus tard, des objets rares ajoutent des cœurs (+20 PV chacun).
#   - On affiche les cœurs ARRONDIS AU DEMI-CŒUR SUPÉRIEUR : tant qu'il reste 1 PV, on voit au moins un demi-cœur.
#   - Pas d'armure à part (16/12) : ce qu'on porte donne de la DÉFENSE (voir equipement.gd).
#   - Hors combat, la vie remonte doucement : 1 PV toutes les 3 secondes (un demi-cœur en 30 secondes).

class_name EtatHeros   # Utilisable partout sous le nom « EtatHeros ».
extends RefCounted     # De simples données (rien à afficher).

const PV_PAR_COEUR := 20           # 1 cœur = 20 PV.
const COEURS_DEPART := 3           # Le héros commence avec 3 cœurs.
const SECONDES_PAR_PV := 3.0       # Hors combat : 1 PV regagné toutes les 3 secondes.

static var coeurs_max := COEURS_DEPART      # Le nombre de cœurs (il augmentera avec des objets rares).
static var pv := COEURS_DEPART * PV_PAR_COEUR   # Les PV actuels (60 au départ).
static var pieces := 0                      # Les pièces d'or.
static var _temps_repos := 0.0              # Le temps passé depuis le dernier PV regagné.


# Les PV maximum : le nombre de cœurs × 20.
static func pv_max() -> int:
	return coeurs_max * PV_PAR_COEUR + Progression.bonus_pv()   # (+ un demi-cœur tous les 3 points d'Endurance, voir progression.gd)


# Remet tout comme au début d'une partie (3 cœurs pleins, 0 pièce).
static func reinitialiser() -> void:
	Progression.reinitialiser()                 # Niveau 1, stats de départ, PM pleins (voir progression.gd).
	coeurs_max = COEURS_DEPART
	pv = pv_max()
	pieces = 0
	_temps_repos = 0.0


# Remet la vie au maximum (ex : réveil après une défaite).
static func soigner_tout() -> void:
	pv = pv_max()
	Progression.pm = Progression.pm_max()       # (Les PM aussi reviennent : nuit de sommeil, réveil après une défaite.)


# Le nombre de DEMI-cœurs à montrer pleins pour une vie donnée (arrondi au-dessus : 1 PV = un demi-cœur).
static func demi_coeurs(vie: int) -> int:
	return ceili(maxi(0, vie) / float(PV_PAR_COEUR / 2))


# Hors combat : la vie remonte doucement (appelée à chaque image par le petit affichage de la carte).
static func regenerer(delta: float) -> void:
	Progression.regenerer_pm(delta)             # Les PM remontent aussi doucement (voir progression.gd).
	if pv >= pv_max():
		_temps_repos = 0.0
		return
	_temps_repos += delta
	while _temps_repos >= SECONDES_PAR_PV and pv < pv_max():   # Un PV toutes les 3 secondes.
		_temps_repos -= SECONDES_PAR_PV
		pv += 1
