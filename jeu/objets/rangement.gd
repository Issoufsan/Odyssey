# rangement.gd : un COFFRE ou une BIBLIOTHÈQUE qu'on ouvre (« [E] Ouvrir », « [E] Fouiller »), comme dans Minecraft.
# Une fenêtre s'ouvre : son contenu en haut, le sac en bas (voir jeu/interface/fenetre_inventaire.gd).
# Le contenu est GARDÉ dans le Sac (Sac.rangement), donc il ne change pas quand on quitte la carte et qu'on revient.
#
#   Coffre : dessin LPC animé (le couvercle se lève quand on l'ouvre, se ferme quand on ferme la fenêtre).
#   Bibliothèque : le meuble « placard » à livres du catalogue des décors (variante 1).
#
# Pour en poser un :  Rangement.poser_coffre(self, Vector2i(16, 6), "coffre_1", [["pomme", 5]], "Coffre d'essai")
#                     Rangement.poser_bibliotheque(self, case, "biblio", [["livre_guilde", 1]], "Bibliothèque")
#   L'identifiant ("coffre_1") doit être UNIQUE dans la carte.

class_name Rangement  # Utilisable partout sous le nom « Rangement ».
extends Decor         # Un décor (il bloque sa case, se trie devant/derrière).

const IMAGE_COFFRE := "res://assets/graphismes/lpc/decors/Atlas/base_out_atlas.png"   # La planche LPC du coffre.
const COFFRE_FERME := Rect2(672, 544, 32, 32)   # Le coffre fermé.
const COFFRE_OUVERT := Rect2(672, 576, 32, 32)  # Le coffre ouvert (couvercle levé).
const TAILLE_COFFRE := 18                       # Un coffre : 18 cases (3 rangées de 6).
const TAILLE_BIBLIOTHEQUE := 6                  # Une bibliothèque : 6 cases (une étagère), comme celle de Minecraft.

var genre := "coffre"            # "coffre" ou "bibliotheque".
var cle := ""                    # « carte/identifiant » : où le Sac garde son contenu.
var titre := "Coffre"            # Le titre de la fenêtre (« Coffre d'Aldren »).
var taille_contenu := TAILLE_COFFRE   # Le nombre de cases.
var contenu_depart: Array = []   # Ce qu'il y a dedans la première fois : [[identifiant, nombre], ...].
var ouvert := false              # Vrai pendant que sa fenêtre est ouverte.


# Pose un coffre (refusé si la case est prise).
static func poser_coffre(z: Zone, c: Vector2i, identifiant: String, contenu: Array, nom_coffre := "Coffre") -> Rangement:
	var r := Rangement.new()                                     # Un nouveau rangement...
	r.type = "coffre_anime"                                      # ... dessiné par lui-même (pas de fiche),
	r.genre = "coffre"                                           # ... un coffre,
	r.taille_contenu = TAILLE_COFFRE
	return _poser(z, r, c, identifiant, contenu, nom_coffre)     # ... posé.


# Pose une bibliothèque (le meuble à livres, refusé si la case est prise).
static func poser_bibliotheque(z: Zone, c: Vector2i, identifiant: String, contenu: Array, nom_meuble := "Bibliothèque", num_variante := 1) -> Rangement:
	var r := Rangement.new()                                     # Un nouveau rangement...
	r.type = "placard"                                           # ... avec le dessin du meuble à livres,
	r.variante = num_variante
	r.genre = "bibliotheque"                                     # ... une bibliothèque,
	r.taille_contenu = TAILLE_BIBLIOTHEQUE
	return _poser(z, r, c, identifiant, contenu, nom_meuble)     # ... posée.


# Règle et pose le rangement dans la carte (sauf si la place est prise).
static func _poser(z: Zone, r: Rangement, c: Vector2i, identifiant: String, contenu: Array, nom_affiche: String) -> Rangement:
	r.name = "Rangement_" + identifiant                          # Un nom clair (tests).
	r.cle = Sac.cle_carte(z) + "/" + identifiant                 # Où le Sac gardera son contenu.
	r.titre = nom_affiche                                        # Le titre de la fenêtre.
	r.contenu_depart = contenu                                   # Le contenu de départ.
	r.position = Vector2(c.x * CASE, (c.y + 1) * CASE)           # Au coin bas-gauche de la case.
	for cc in r.cases_bloquees():                                # Jamais un objet dans un autre :
		var deja = z.occupants.get(cc)
		if deja is Decor or deja is Maison or deja is Pont:
			r.free()                                             #   place prise : rien.
			return null
	z.add_child(r)                                               # Dans la carte.
	return r                                                     # Renvoyé.


# Le dessin : le coffre LPC (2 images), ou le meuble du catalogue.
func construire() -> void:
	if genre != "coffre":                                        # Une bibliothèque :
		super()                                                  #   le dessin du catalogue des décors.
		return
	fiche = {}                                                   # Le coffre : pas de fiche de décor.
	dessin = _ajouter_morceau("Dessin", _texture(IMAGE_COFFRE), COFFRE_FERME, Vector2(0, -32))   # Fermé, posé sur sa case.


# Toujours « interactif » : on l'ouvre.
func est_interactif() -> bool:
	return true


# Le verbe de l'étiquette : on OUVRE un coffre, on FOUILLE une bibliothèque.
func verbe() -> String:
	return "Ouvrir" if genre == "coffre" else "Fouiller"


# Son contenu (gardé par le Sac, le même à chaque ouverture).
func inventaire() -> Inventaire:
	return Sac.rangement(cle, taille_contenu, contenu_depart)


# Ouvre (le couvercle se lève, petit rebond) ou ferme le dessin. L'animation marche même jeu en pause.
func animer_ouverture(oui: bool) -> void:
	ouvert = oui                                                 # Ouvert ou fermé.
	Sons.jouer_effet(("coffre_" if genre == "coffre" else "livre_") + ("ouvrir" if oui else "fermer"))   # Le coffre grince (ou le livre s'ouvre).
	if genre != "coffre" or dessin == null:                      # Une bibliothèque ne bouge pas.
		return
	dessin.region_rect = COFFRE_OUVERT if oui else COFFRE_FERME  # Le couvercle levé, ou baissé.
	var rebond := create_tween()                                 # Un petit rebond :
	rebond.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)             #   (même pendant la pause de la fenêtre)
	dessin.scale = Vector2(1.0, 0.9)                             #   un peu écrasé...
	dessin.position.y = -32 + 3.2                                #   (le bas reste sur le sol)
	rebond.set_parallel(true)
	rebond.tween_property(dessin, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)   # ... puis il reprend sa forme.
	rebond.tween_property(dessin, "position:y", -32.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
