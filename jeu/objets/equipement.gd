# equipement.gd : ce que le HÉROS PORTE (grand menu, onglet Sac : le héros au milieu, ses 8 emplacements autour).
# Décisions du 08/12 : 8 emplacements façon Minecraft ; « Main gauche » à la place de « Bouclier » (un bouclier y rend
# la Parade plus forte, d'autres objets pourront y aller) ; le dessin du héros change si le calque LPC existe
# (bague et collier : seulement des stats).
# Un objet s'équipe s'il a un « emplacement » dans sa fiche (catalogue_objets.gd), et ses « bonus » comptent en combat.
# Les emplacements sont rangés dans un Inventaire de 8 cases (une par emplacement, dans l'ordre d'EMPLACEMENTS) :
# la fenêtre du sac peut donc les afficher comme une grille de plus.
# Tout est « static », comme le Sac. Sauvegarde : vers_donnees() / depuis_donnees().
class_name Equipement  # Utilisable partout sous le nom « Equipement ».
extends RefCounted     # De simples données.

const EMPLACEMENTS := ["tete", "corps", "jambes", "pieds", "arme", "main_gauche", "bague", "collier"]   # L'ordre des cases.
const NOMS := {"tete": "Tête", "corps": "Corps", "jambes": "Jambes", "pieds": "Pieds",
	"arme": "Arme", "main_gauche": "Main gauche", "bague": "Bague", "collier": "Collier"}                 # Les noms affichés.
const BONUS_NOMS := {"force": "Force", "defense": "Défense", "armure": "Armure", "esprit": "Esprit",
	"vitesse": "Vitesse", "parade": "Parade"}                                                             # Les bonus affichés.

static var cases := Inventaire.new(EMPLACEMENTS.size())   # Ce qui est porté (case i = EMPLACEMENTS[i]) ; « change » prévient l'affichage.


# Remet tout comme au début d'une partie : rien sur le héros.
static func reinitialiser() -> void:
	cases.tout_vider(EMPLACEMENTS.size())


# L'emplacement d'un objet ("" = il ne se porte pas).
static func emplacement_de(id: String) -> String:
	return str(CatalogueObjets.fiche(id).get("emplacement", ""))


# Le numéro de case d'un emplacement (-1 s'il n'existe pas).
static func case_de(emplacement: String) -> int:
	return EMPLACEMENTS.find(emplacement)


# Vrai si l'objet peut aller dans la case i (un casque seulement sur la tête...). Une case vide accepte « rien ».
static func accepte(i: int, id: String) -> bool:
	return id == "" or (i >= 0 and i < EMPLACEMENTS.size() and emplacement_de(id) == EMPLACEMENTS[i])


# L'objet porté à cet emplacement ("" = rien).
static func porte(emplacement: String) -> String:
	var p = cases.pile_a(case_de(emplacement))
	return "" if p == null else str(p["id"])


# Équipe un objet DU SAC : il quitte le sac ; ce qui était porté à sa place retourne dans le sac. Faux si impossible.
static func equiper(id: String) -> bool:
	var i := case_de(emplacement_de(id))
	if i < 0 or Sac.compter(id) < 1:                             # Pas un équipement, ou pas dans le sac :
		return false                                             #   refusé.
	var ancien := porte(EMPLACEMENTS[i])                         # Ce qu'il portait déjà là.
	Sac.retirer(id, 1)                                           # L'objet quitte le sac (une place se libère)...
	if ancien != "" and Sac.ajouter(ancien, 1) > 0:              # ... l'ancien y retourne (sinon : on annule tout).
		Sac.ajouter(id, 1)
		return false
	cases.mettre(i, Inventaire.pile(id, 1))                      # Le héros le porte.
	return true


# Retire ce qui est porté à cet emplacement et le range dans le sac. Faux si le sac est plein (ou rien à retirer).
static func retirer(emplacement: String) -> bool:
	var id := porte(emplacement)
	if id == "" or Sac.contenu.place_pour(id) < 1:               # Rien, ou pas de place dans le sac :
		return false
	Sac.ajouter(id, 1)                                           # Dans le sac...
	cases.vider(case_de(emplacement))                            # ... et plus sur le héros.
	return true


# Le total d'un bonus ("defense", "force", "armure", "parade"...) de tout ce qui est porté.
static func bonus(nom: String) -> int:
	var total := 0
	for i in EMPLACEMENTS.size():
		var p = cases.pile_a(i)
		if p != null:
			total += int((CatalogueObjets.fiche(str(p["id"])).get("bonus", {}) as Dictionary).get(nom, 0))
	return total


# Les bonus d'un objet en texte, pour sa fiche (« Défense +2 · Armure +2 »), ou "".
static func texte_bonus(id: String) -> String:
	var morceaux: Array = []
	var b: Dictionary = CatalogueObjets.fiche(id).get("bonus", {})
	for nom in b:
		morceaux.append("%s %+d" % [BONUS_NOMS.get(nom, nom), int(b[nom])])
	return " · ".join(morceaux)


# ------------------------------------------------------------------ SAUVEGARDE

static func vers_donnees() -> Array:
	return cases.vers_donnees()


static func depuis_donnees(d: Array) -> void:
	reinitialiser()                                              # (8 cases, même dans une vieille partie sans équipement)
	if d.size() == EMPLACEMENTS.size():
		cases.depuis_donnees(d)
