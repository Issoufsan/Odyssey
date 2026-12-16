# barre_rapide.gd : la BARRE RAPIDE du héros (décisions du 08/12) : 4 cases fixes, touches 1 à 4, toujours visible
# en bas au centre de l'écran. Chaque case est un RACCOURCI vers un objet du sac (l'objet reste dans le sac) :
# appuyer sur sa touche l'utilise (nourriture, potion, équipement, sac...), comme Espace dans le sac.
# On la remplit dans le sac : touche 1 à 4 sur l'objet choisi (encore une fois : retiré) ; son numéro se voit dans sa case.
# Tout est « static », comme le Sac. Sauvegarde : vers_donnees() / depuis_donnees() (appelées par sac.gd).
class_name BarreRapide  # Utilisable partout sous le nom « BarreRapide ».
extends RefCounted      # De simples données.

const TAILLE := 4                                         # 4 cases.
const ACTIONS := ["raccourci_1", "raccourci_2", "raccourci_3", "raccourci_4"]   # Les touches 1 à 4 (project.godot).

static var cases := Inventaire.new(TAILLE)               # Les raccourcis : une pile {"id", "n": 1} par case (le nombre vrai est dans le sac).


# Remet tout comme au début d'une partie : une barre vide.
static func reinitialiser() -> void:
	cases.tout_vider(TAILLE)


# L'objet de la case i ("" = vide).
static func id_a(i: int) -> String:
	var p = cases.pile_a(i)
	return "" if p == null else str(p["id"])


# La case de cet objet (-1 = pas d'accès rapide).
static func case_de(id: String) -> int:
	for k in TAILLE:
		if id != "" and id_a(k) == id:
			return k
	return -1


# Met un objet dans la case i (il quitte les autres cases : un objet n'a qu'un raccourci).
static func assigner(i: int, id: String) -> void:
	if i < 0 or i >= TAILLE or id == "" or id == Sac.PIECES:   # (pas de raccourci vers les pièces)
		return
	for k in TAILLE:                                      # Déjà ailleurs : on l'enlève de là.
		if id_a(k) == id:
			cases.vider(k)
	cases.mettre(i, Inventaire.pile(id, 1))


# Vide la case i.
static func vider(i: int) -> void:
	cases.vider(i)


# La touche de la case i est appuyée : utilise l'objet (s'il en reste dans le sac). Renvoie le message à montrer.
static func utiliser(i: int) -> String:
	var id := id_a(i)
	if id == "":                                          # Case vide : on rappelle comment la remplir.
		return "Case %d vide : dans le sac, touche %d sur un objet." % [i + 1, i + 1]
	return Sac.utiliser(id)


# ------------------------------------------------------------------ SAUVEGARDE

static func vers_donnees() -> Array:
	return cases.vers_donnees()


static func depuis_donnees(d: Array) -> void:
	reinitialiser()                                       # (4 cases, même dans une vieille partie sans barre)
	if d.size() == TAILLE:
		cases.depuis_donnees(d)
