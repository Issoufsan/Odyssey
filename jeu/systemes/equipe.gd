# equipe.gd : l'ÉQUIPE : le héros et les compagnons présents sur la carte, et son CHEF (choisi dans le grand menu, onglet Héros, touche F).
# Une personne est désignée par son nom : "" = le héros, "Lysa" = Lysa.
# Le chef agit en premier au début des combats ; ensuite l'Agilité décide (décision du 08/12). Plus tard, il marchera devant.
# Sauvegarde : le chef et l'état des compagnons (vie, « Attends ici ») sont rangés avec le sac (sac.gd).
class_name Equipe    # Utilisable partout sous le nom « Equipe ».
extends RefCounted   # De simples données.

const TAILLE := 3    # Le héros et 2 compagnons au plus.

static var chef := ""   # Le chef ("" = le héros).
static var etats := {}  # Ce qu'on retient de chaque compagnon : {"Lysa": {"pv", "attend", "carte", "case"}}.


# Début d'une partie : le héros est le chef.
static func reinitialiser() -> void:
	chef = ""
	etats = {}


# Retient la vie d'un compagnon et s'il attend (et où) : il les retrouve en changeant de carte ou en rechargeant la partie.
static func retenir(c: Compagnon) -> void:
	var ici := c.case_visee if c.en_mouvement else c.case   # Sa case (celle où il arrive, s'il fait un pas).
	etats[c.nom_compagnon] = {"pv": c.pv, "attend": c.en_attente,
		"carte": c.zone.scene_file_path if c.zone else "", "case": [ici.x, ici.y]}


# Les compagnons présents sur cette carte (2 au plus), connus de DonneesCompagnons.
static func compagnons(zone: Node) -> Array:
	if zone == null:
		return []
	var tous := zone.get_children().filter(func(n): return n is Compagnon and DonneesCompagnons.FICHES.has(n.nom_compagnon))
	var suivent := tous.filter(func(n): return not n.en_attente)   # Ceux qui suivent passent avant ceux qui attendent.
	return (suivent + tous.filter(func(n): return n.en_attente)).slice(0, TAILLE - 1)


# Le nom affiché d'une personne.
static func nom(qui: String) -> String:
	return "Héros" if qui == "" else qui


# La personne avec ses chiffres de combat (stats et équipement).
static func combattant(qui: String) -> Combattant:
	return Progression.combattant() if qui == "" else DonneesCompagnons.creer(qui)
