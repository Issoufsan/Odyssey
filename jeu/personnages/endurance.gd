# endurance.gd : l'ENDURANCE du héros (décision du 2026-12-08).
# Courir, pousser, porter (et plus tard nager, grimper) vident la jauge ; elle remonte quand il se repose ou marche.
# Jauge VIDE = « marche forcée » : plus de course jusqu'à ce qu'elle remonte au tiers ; le héros souffle (goutte 💦).
# Comme dans les jeux du genre (Zelda Breath of the Wild, Stardew Valley) mais doux : on ne perd jamais de vie.
# Raison : des ennemis peuvent poursuivre le héros ; il ne peut pas toujours fuir en courant.
#
# C'est un petit nœud ENFANT du héros. Le héros appelle avancer(delta, activite) à chaque image
# (les tests peuvent donc tout faire image par image, sans attendre).

class_name Endurance  # Utilisable partout sous le nom « Endurance ».
extends Node

signal changee(valeur: float)   # La jauge a bougé (les affichages se mettent à jour).
signal epuisee                  # La jauge vient de tomber à zéro.

const MAXI := 100.0             # La jauge pleine.
const SEUIL_REPRISE := MAXI / 3.0   # Épuisé : on peut recourir quand la jauge remonte jusque-là (un tiers).
const DELAI_RECUPERATION := 0.6 # Secondes après un effort avant que la jauge remonte (un petit souffle).
const DUREE_BULLE := 1.5        # Secondes que reste la goutte de sueur au-dessus du héros.

# Ce que chaque activité COÛTE (points par seconde) ; négatif = la jauge remonte.
const COUTS := {
	"course": 22.0,             # Courir : environ 4,5 secondes de course avec une jauge pleine.
	"pousser": 14.0,            # Forcer contre une caisse.
	"porter": 5.0,              # Marcher en portant un objet (lent, mais ça fatigue).
	"nager": 12.0,              # (plus tard : nager)
	"grimper": 18.0,            # (plus tard : grimper)
	"marche": -14.0,            # Marcher : elle remonte doucement.
	"repos": -28.0,             # Arrêté : elle remonte vite.
}

var valeur := MAXI              # L'endurance maintenant (de 0 à MAXI).
var epuise := false             # Vrai après une jauge vide, jusqu'au tiers : pas de course.
var _souffle := 0.0             # Secondes depuis le dernier effort (la jauge remonte après DELAI_RECUPERATION).
var heros: Node2D = null        # Le héros (pour la goutte de sueur).


func _init(son_heros: Node2D = null) -> void:
	heros = son_heros           # Le héros qui se fatigue.
	name = "Endurance"          # (son nom dans l'arbre)


# Vrai si le héros a le droit de courir maintenant.
func peut_courir() -> bool:
	return TerminalDev.sprint_infini or (not epuise and valeur > 0.0)   # Course infinie : toujours autorisé.


# La part de la jauge (0 = vide, 1 = pleine) : pour les affichages.
func part() -> float:
	return valeur / MAXI


# Vrai si la jauge est pleine (le rond près du héros se cache alors).
func pleine() -> bool:
	return valeur >= MAXI


# À chaque image : l'activité du héros fait baisser (effort) ou remonter (repos, marche) la jauge.
func avancer(delta: float, activite: String) -> void:
	var cout: float = COUTS.get(activite, COUTS["repos"])   # Le coût de ce qu'il fait (inconnu = repos).
	var avant := valeur                                       # (pour savoir si elle a bougé)
	if cout > 0.0:                                            # UN EFFORT :
		if TerminalDev.sprint_infini:                         #   course infinie (terminal dev) : l'endurance ne baisse plus.
			return
		_souffle = 0.0                                        #   le souffle repart de zéro,
		valeur = maxf(valeur - cout * delta, 0.0)             #   la jauge baisse (jamais sous zéro).
		if valeur <= 0.0 and not epuise:                      #   Elle vient d'être vidée :
			epuise = true                                     #     marche forcée,
			epuisee.emit()
			if heros and heros.is_inside_tree():
				Emotes.bulle_sur(heros, "💧", DUREE_BULLE)    #     et il souffle (une goutte de sueur).
	else:                                                     # LE REPOS (ou la marche) :
		_souffle += delta                                     #   il reprend son souffle...
		if _souffle >= DELAI_RECUPERATION:                    #   ... puis la jauge remonte.
			valeur = minf(valeur - cout * delta, MAXI)
	if epuise and valeur >= SEUIL_REPRISE:                    # Remontée au tiers : il peut recourir.
		epuise = false
	if valeur != avant:                                       # Elle a bougé : on prévient les affichages.
		changee.emit(valeur)


# Remet la jauge pleine (nouvelle carte après un long voyage, sommeil, tests...).
func remplir() -> void:
	valeur = MAXI
	epuise = false
	_souffle = 0.0
	changee.emit(valeur)
