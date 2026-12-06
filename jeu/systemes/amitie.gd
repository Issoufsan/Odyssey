# amitie.gd : l'AMITIÉ entre le héros et chaque villageois, une valeur simple de 0 à 10.
#   - 5 = neutre (la valeur de départ de tout le monde) ;
#   - 10 = grand ami ; 0 = il ne t'aime pas du tout.
# À quoi elle sert pour l'instant : les PRIX des marchands (voir boutique.gd).
#   RÈGLE : au-delà de 5, le prix d'ACHAT baisse de 1 % par point (amitié 10 = -5 %). En dessous de 5 : prix normal.
# Plus tard : des répliques et des choix débloqués par l'amitié (feuille de route : « dialogues profonds »).
# Tout est « static » : une seule copie, lue partout avec « Amitie. ». Prévu pour la sauvegarde.

class_name Amitie    # Utilisable partout sous le nom « Amitie ».
extends RefCounted   # De simples données.

const MINI := 0          # L'amitié la plus basse.
const MAXI := 10         # L'amitié la plus haute.
const DEPART := 5        # Tout le monde commence à 5 (neutre).

static var valeurs := {}   # Nom affiché du villageois -> son amitié (absent = DEPART).


# Remet tout le monde à 5 (nouvelle partie, tests).
static func reinitialiser() -> void:
	valeurs.clear()                                              # Plus personne n'est noté : tous à 5.


# L'amitié d'un villageois (5 s'il n'a jamais changé).
static func de(nom: String) -> int:
	return int(valeurs.get(nom, DEPART))                         # Sa valeur, ou 5.


# Donne une amitié précise (gardée entre 0 et 10).
static func regler(nom: String, valeur: int) -> void:
	valeurs[nom] = clampi(valeur, MINI, MAXI)                    # Bornée entre 0 et 10.


# Ajoute (ou retire, si négatif) des points d'amitié.
static func ajouter(nom: String, points: int) -> void:
	regler(nom, de(nom) + points)                                # L'ancienne valeur + les points.


# Pour la sauvegarde : les valeurs (copie).
static func vers_donnees() -> Dictionary:
	return valeurs.duplicate()                                   # Une copie.


# Recharge depuis la sauvegarde.
static func depuis_donnees(d: Dictionary) -> void:
	valeurs = d.duplicate()                                      # Une copie.
