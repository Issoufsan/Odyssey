# amitie.gd : l'AFFINITÉ (l'amitié) entre le héros et chaque personnage, une valeur simple de 0 à 10.
#   - 5 = neutre (la valeur de départ de tout le monde) ;
#   - 10 = lien très fort ; 0 = il ne t'aime pas du tout.
# Le joueur ne voit JAMAIS le chiffre : il voit des PALIERS NOMMÉS (dans le journal, onglet « Liens ») :
#   jamais parlé = « Inconnu » ; 0-2 = « Brouillé » ; 3-4 = « Distant » ; 5 = « Connaissance » ;
#   6-7 = « Ami » ; 8-9 = « Proche » ; 10 = « Lié ».
# ... et une réaction quand elle change : un cœur « ♥ » (elle monte) ou « 💢 » (elle baisse) sur le personnage
#     (c'est jeu/systemes/dialogues.gd qui la montre, après un choix de réponse).
# À quoi elle sert :
#   - les PRIX des marchands (voir boutique.gd). RÈGLE : au-delà de 5, le prix d'ACHAT baisse de 1 % par point
#     (amitié 10 = -5 %). En dessous de 5 : prix normal ;
#   - les RÉPLIQUES et les CHOIX débloqués (conditions « affinite_min », « palier_min »... dans jeu/dialogues/).
# Tout est « static » : une seule copie, lue partout avec « Amitie. ».
# SAUVEGARDE : vers_donnees() / depuis_donnees() gardent AUSSI l'état des dialogues (drapeaux, choix déjà vus).

class_name Amitie    # Utilisable partout sous le nom « Amitie ».
extends RefCounted   # De simples données.

const MINI := 0          # L'amitié la plus basse.
const MAXI := 10         # L'amitié la plus haute.
const DEPART := 5        # Tout le monde commence à 5 (neutre).

# Les paliers : [valeur minimale, nom]. Du plus bas au plus haut (« Inconnu » = jamais parlé, à part).
const INCONNU := "Inconnu"
const PALIERS := [
	[0, "Brouillé"],         # 0 à 2 : il t'en veut.
	[3, "Distant"],          # 3 et 4 : il se méfie un peu.
	[5, "Connaissance"],     # 5 : neutre (le départ).
	[6, "Ami"],              # 6 et 7.
	[8, "Proche"],           # 8 et 9.
	[10, "Lié"],             # 10 : le lien le plus fort.
]
# Une petite phrase par palier (le journal l'écrit sous le nom : pas de chiffre).
const PHRASES := {
	"Inconnu": "Vous ne vous êtes jamais parlé.",
	"Brouillé": "Il vaut mieux se faire oublier un moment...",
	"Distant": "Un peu de méfiance entre vous.",
	"Connaissance": "Vous vous connaissez, sans plus.",
	"Ami": "Content de te voir, à chaque fois.",
	"Proche": "La confiance est là.",
	"Lié": "Un lien solide, qui compte pour vous deux.",
}

static var valeurs := {}      # Nom affiché du personnage -> son amitié (absent = DEPART).
static var rencontres := {}   # Nom affiché -> vrai : le héros lui a déjà parlé (sinon : « Inconnu »).
static var lieux := {}        # Nom affiché -> le lieu de la 1re rencontre (« Valcreux », « La Lisière »...) : filtre du journal.


# Remet tout le monde à 5 et oublie les rencontres (nouvelle partie, tests). Les dialogues aussi.
static func reinitialiser() -> void:
	valeurs.clear()                                              # Plus personne n'est noté : tous à 5.
	rencontres.clear()                                           # Personne n'a encore parlé au héros.
	lieux.clear()                                                # (ni nulle part)
	Dialogues.reinitialiser()                                    # Ni drapeaux, ni choix déjà vus.


# L'amitié d'un personnage (5 s'il n'a jamais changé).
static func de(nom: String) -> int:
	return int(valeurs.get(nom, DEPART))                         # Sa valeur, ou 5.


# Donne une amitié précise (gardée entre 0 et 10).
static func regler(nom: String, valeur: int) -> void:
	valeurs[nom] = clampi(valeur, MINI, MAXI)                    # Bornée entre 0 et 10.
	rencontres[nom] = true                                       # (S'il a une amitié, on le connaît.)


# Ajoute (ou retire, si négatif) des points d'amitié. Renvoie le changement VRAI (0 si déjà au bout).
static func ajouter(nom: String, points: int) -> int:
	var avant := de(nom)                                         # L'ancienne valeur...
	regler(nom, avant + points)                                  # ... plus les points (bornée).
	return de(nom) - avant                                       # Ce qui a vraiment changé.


# Le héros a parlé à ce personnage : il n'est plus « Inconnu ».
# lieu : où ils se parlent (gardé seulement la 1re fois : c'est là qu'on l'a rencontré).
static func rencontrer(nom: String, lieu := "") -> void:
	rencontres[nom] = true
	if lieu != "" and not lieux.has(nom):                        # La 1re rencontre avec un lieu connu :
		lieux[nom] = lieu                                        #   on retient où.


# Le lieu de la 1re rencontre (« Ailleurs » s'il n'est pas connu).
static func lieu_de_rencontre(nom: String) -> String:
	return str(lieux.get(nom, "Ailleurs"))


# Les lieux où le héros a rencontré quelqu'un (sans doublon, par ordre alphabétique) : les filtres du journal.
static func lieux_connus() -> Array:
	var liste := {}                                              # (un dictionnaire : pas de doublon)
	for n in connus():
		liste[lieu_de_rencontre(n)] = true
	var resultat := liste.keys()
	resultat.sort()
	return resultat


# Les personnages rencontrés, POUR LE JOURNAL : les plus proches en haut (Lié, Proche, Ami...), puis par nom ;
# filtre_lieu : seulement ceux rencontrés là ("" = tout le monde). Décision du 08/12.
static func connus_tries(filtre_lieu := "") -> Array:
	var liste := connus().filter(func(n): return filtre_lieu == "" or lieu_de_rencontre(n) == filtre_lieu)
	liste.sort_custom(func(a, b):                                # Le tri :
		if de(a) != de(b):
			return de(a) > de(b)                                 #   la plus grande amitié d'abord,
		return a < b)                                            #   à égalité : ordre alphabétique.
	return liste


# Vrai si le héros lui a déjà parlé.
static func connu(nom: String) -> bool:
	return rencontres.has(nom) or valeurs.has(nom)


# Le nom du palier d'une VALEUR (0 à 10) : « Brouillé », « Distant », « Connaissance »...
static func palier_de_valeur(valeur: int) -> String:
	var nom_palier: String = PALIERS[0][1]                       # Au plus bas : le 1er palier...
	for p in PALIERS:                                            # ... puis on monte tant que la valeur le permet.
		if valeur >= int(p[0]):
			nom_palier = p[1]
	return nom_palier


# Le palier d'un personnage (« Inconnu » si le héros ne lui a jamais parlé).
static func palier(nom: String) -> String:
	if not connu(nom):
		return INCONNU
	return palier_de_valeur(de(nom))


# Le rang d'un palier (0 = Brouillé... 5 = Lié ; -1 = Inconnu ou nom inconnu). Sert aux conditions « palier_min ».
static func rang_palier(nom_palier: String) -> int:
	for i in PALIERS.size():                                     # Chaque palier, du plus bas au plus haut...
		if PALIERS[i][1] == nom_palier:
			return i                                             # ... c'est lui : son rang.
	return -1                                                    # (Inconnu.)


# Les personnages déjà rencontrés, par ordre alphabétique (pour l'onglet « Liens » du journal).
static func connus() -> Array:
	var noms := {}                                               # (un dictionnaire : pas de doublon)
	for n in rencontres:
		noms[n] = true
	for n in valeurs:
		noms[n] = true
	var liste := noms.keys()
	liste.sort()                                                 # Ordre alphabétique.
	return liste


# Pour la sauvegarde : les valeurs, les rencontres et l'état des dialogues (copies).
static func vers_donnees() -> Dictionary:
	return {"valeurs": valeurs.duplicate(), "rencontres": rencontres.duplicate(), "lieux": lieux.duplicate(), "dialogues": Dialogues.vers_donnees()}


# Recharge depuis la sauvegarde. (Accepte aussi l'ancien format : un simple dictionnaire nom -> valeur.)
static func depuis_donnees(d: Dictionary) -> void:
	if not d.has("valeurs"):                                     # Ancien format (avant les paliers) :
		valeurs = d.duplicate()                                  #   seulement les valeurs.
		rencontres = {}
		lieux = {}
		return
	valeurs = (d.get("valeurs", {}) as Dictionary).duplicate()   # Les valeurs,
	rencontres = (d.get("rencontres", {}) as Dictionary).duplicate()   # les rencontres,
	lieux = (d.get("lieux", {}) as Dictionary).duplicate()       # les lieux des rencontres (vide dans une vieille sauvegarde),
	Dialogues.depuis_donnees(d.get("dialogues", {}))             # et les dialogues.
