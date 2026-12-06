# boutique.gd : les RÈGLES des boutiques (acheter, vendre, prix). Les données sont dans donnees_boutiques.gd,
# la fenêtre dans jeu/interface/fenetre_boutique.gd.
#
# PRIX D'ACHAT = prix de base × (1 - 1 % par point d'amitié au-delà de 5), arrondi, au moins 1 pièce.
#   Exemple : une hachette (40 pièces) chez un marchand d'amitié 10 : 40 × 0,95 = 38 pièces.
# PRIX DE VENTE = 40 % du prix de base, arrondi en dessous, au moins 1 pièce (l'amitié ne change pas la vente).
# Un objet sans prix (voir DonneesBoutiques.PRIX) ne se vend pas.
# Tout est « static » : une seule copie (le stock de chaque marchand est gardé quand on change de carte).

class_name Boutique  # Utilisable partout sous le nom « Boutique ».
extends RefCounted   # De simples données.

const BAISSE_PAR_POINT := 0.01   # -1 % par point d'amitié au-delà de 5.

static var stocks := {}          # Identifiant du marchand -> son Inventaire (créé la 1re fois avec le stock de départ).


# Remet les stocks de départ (nouvelle partie, tests).
static func reinitialiser() -> void:
	stocks.clear()                                               # Chaque marchand retrouvera son stock de départ.


# Vrai si ce marchand existe dans les données.
static func existe(marchand: String) -> bool:
	return DonneesBoutiques.MARCHANDS.has(marchand)              # Présent dans la liste ?


# Le nom affiché du marchand (celui de l'amitié).
static func nom_marchand(marchand: String) -> String:
	return DonneesBoutiques.MARCHANDS.get(marchand, {}).get("nom", marchand)


# Le titre de sa fenêtre (« Boulangerie d'Odile »).
static func titre(marchand: String) -> String:
	return DonneesBoutiques.MARCHANDS.get(marchand, {}).get("titre", "Boutique")


# Le stock d'un marchand : créé la 1re fois avec son stock de départ, puis GARDÉ.
static func stock(marchand: String) -> Inventaire:
	if not stocks.has(marchand):                                 # Première visite :
		var inv := Inventaire.new(DonneesBoutiques.TAILLE_STOCK)  #   une grille vide...
		for e in DonneesBoutiques.MARCHANDS.get(marchand, {}).get("stock", []):
			inv.ajouter(e[0], e[1])                              #   ... remplie du stock de départ.
		stocks[marchand] = inv                                   #   Gardée.
	return stocks[marchand]                                      # Le même stock à chaque visite.


# Le prix de base d'un objet (0 = il n'a pas de prix : il ne se vend pas).
static func prix_de_base(objet: String) -> int:
	return int(DonneesBoutiques.PRIX.get(objet, 0))              # Le prix écrit dans les données.


# Le prix d'ACHAT d'un objet chez ce marchand (selon l'amitié). 0 = pas de prix.
static func prix_achat(objet: String, marchand: String) -> int:
	var base := prix_de_base(objet)                              # Le prix de base.
	if base <= 0:                                                # Pas de prix :
		return 0
	var points := maxi(0, Amitie.de(nom_marchand(marchand)) - Amitie.DEPART)   # Les points au-delà de 5.
	return maxi(1, roundi(base * (1.0 - BAISSE_PAR_POINT * points)))          # -1 % par point, au moins 1 pièce.


# Le prix de VENTE d'un objet (ce que le marchand en donne). 0 = il n'en veut pas.
static func prix_vente(objet: String) -> int:
	var base := prix_de_base(objet)                              # Le prix de base.
	if base <= 0:                                                # Pas de prix : invendable.
		return 0
	return maxi(1, floori(base * DonneesBoutiques.PART_VENTE))   # 40 %, arrondi en dessous, au moins 1.


# ACHETER jusqu'à « n » objets de la case « i » du stock. Renvoie {"n": combien achetés, "message": ce qu'on dit}.
# Refus (n = 0) : case vide, pas assez de pièces, sac plein.
static func acheter(marchand: String, i: int, n := 1) -> Dictionary:
	var etal := stock(marchand)                                  # Le stock du marchand.
	var p = etal.pile_a(i)                                       # La pile de cette case.
	if p == null:                                                # Case vide : rien à acheter.
		return {"n": 0, "message": ""}
	var id: String = p["id"]                                     # L'objet...
	var prix := prix_achat(id, marchand)                         # ... et son prix.
	if prix <= 0:                                                # (Objet sans prix : pas à vendre.)
		return {"n": 0, "message": "Ce n'est pas à vendre."}
	var payable := Sac.pieces() / prix                           # Combien on peut en payer.
	if payable <= 0:                                             # Pas assez de pièces :
		return {"n": 0, "message": "Pas assez de pièces : il en faut %d (tu en as %d)." % [prix, Sac.pieces()]}
	var place := Sac.contenu.place_pour(id)                      # La place dans le sac.
	if place <= 0:                                               # Sac plein :
		return {"n": 0, "message": "Ton sac est plein ! Vends ou range quelque chose d'abord."}
	var combien := mini(mini(n, int(p["n"])), mini(payable, place))   # Au plus : demandé, en stock, payable, rangeable.
	Sac.retirer(Sac.PIECES, combien * prix)                      # On paie...
	p["n"] = int(p["n"]) - combien                               # ... le stock baisse...
	etal.mettre(i, p)
	Sac.ajouter(id, combien)                                     # ... et les objets vont dans le sac.
	return {"n": combien, "message": "Acheté : %d %s pour %d pièces." % [combien, CatalogueObjets.nom(id, combien), combien * prix]}


# VENDRE jusqu'à « n » objets de la case « i » du sac. Renvoie {"n": combien vendus, "message": ...}.
# Refus (n = 0) : case vide, objet sans prix. Ce qu'on vend va dans le stock du marchand (s'il a la place).
static func vendre(marchand: String, i: int, n := 1) -> Dictionary:
	var p = Sac.contenu.pile_a(i)                                # La pile de cette case du sac.
	if p == null:                                                # Case vide : rien.
		return {"n": 0, "message": ""}
	var id: String = p["id"]                                     # L'objet...
	var prix := prix_vente(id)                                   # ... ce que le marchand en donne.
	if prix <= 0:                                                # Il n'en veut pas :
		return {"n": 0, "message": "%s : le marchand n'en veut pas." % CatalogueObjets.nom(id)}
	var combien := mini(n, int(p["n"]))                          # Au plus ce qu'il y a dans la case.
	p["n"] = int(p["n"]) - combien                               # La case du sac se vide d'autant...
	Sac.contenu.mettre(i, p)
	stock(marchand).ajouter(id, combien)                         # ... le marchand le range (ce qui n'a pas de place est perdu),
	Sac.ajouter(Sac.PIECES, combien * prix)                      # ... et il paie.
	return {"n": combien, "message": "Vendu : %d %s pour %d pièces." % [combien, CatalogueObjets.nom(id, combien), combien * prix]}


# Joue un petit son de boutique, SEULEMENT si le gestionnaire des sons existe (autoload « Sons », fait par ailleurs).
static func jouer_son(noeud: Node, nom: String) -> void:
	if noeud == null or not noeud.is_inside_tree():              # Pas dans le jeu : rien.
		return
	var sons := noeud.get_node_or_null("/root/Sons")             # Le gestionnaire des sons, s'il existe...
	if sons != null and sons.has_method("jouer_effet"):          # ... et sait jouer un effet :
		sons.jouer_effet(nom)                                    #   on joue le son (sinon : rien, sans erreur).


# Pour la sauvegarde : le stock de chaque marchand déjà visité.
static func vers_donnees() -> Dictionary:
	var d := {}                                                  # Marchand -> ses cases.
	for m in stocks:
		d[m] = (stocks[m] as Inventaire).vers_donnees()
	return d


# Recharge les stocks depuis la sauvegarde.
static func depuis_donnees(d: Dictionary) -> void:
	stocks.clear()                                               # On repart de rien...
	for m in d:                                                  # ... chaque marchand retrouve son stock.
		var inv := Inventaire.new(0)
		inv.depuis_donnees(d[m])
		stocks[m] = inv
