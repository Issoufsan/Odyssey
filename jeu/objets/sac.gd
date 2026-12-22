# sac.gd : le SAC du héros, et ce que la partie doit retenir sur les objets.
#   - le sac : au début, la BESACE de 10 cases (elle grandira : sacs, puis le stockage du Système) ;
#   - les PIÈCES : à part, dans un compteur (EtatHeros.pieces, montré en haut à gauche) ;
#   - les objets déjà RAMASSÉS (par carte + identifiant) : ils ne reviennent pas ;
#   - le contenu de chaque COFFRE et BIBLIOTHÈQUE : gardé même quand on change de carte.
# Tout est « static » : une seule copie, que tout le jeu lit avec « Sac. » (comme EtatHeros).
# Prévu pour la sauvegarde : vers_donnees() / depuis_donnees().

class_name Sac       # Utilisable partout sous le nom « Sac ».
extends RefCounted   # De simples données.

const TAILLE_BESACE := 10                       # La besace du début : 10 cases (2 rangées de 5, choix du 16/12).
const PIECES := CatalogueObjets.PIECES          # L'identifiant des pièces.

static var contenu := Inventaire.new(TAILLE_BESACE)   # Les cases du sac (son signal « change » prévient l'affichage).
static var ramasses := {}                       # Objets ramassés : "carte/identifiant" -> combien on en a déjà pris.
static var rangements := {}                     # Coffres et bibliothèques : "carte/identifiant" -> leur Inventaire.


# Remet tout comme au début d'une partie : besace vide, 0 pièce, rien ramassé, coffres pleins.
static func reinitialiser() -> void:
	contenu.tout_vider(TAILLE_BESACE)                            # La besace, vide.
	EtatHeros.pieces = 0                                         # Plus de pièces.
	ramasses.clear()                                             # Les objets sont de retour au sol.
	rangements.clear()                                           # Les coffres retrouvent leur contenu de départ.
	Equipement.reinitialiser()                                   # Le héros ne porte rien.
	BarreRapide.reinitialiser()                                  # La barre rapide est vide.
	Equipe.reinitialiser()                                       # Le héros est le chef.


# Ajoute des objets au sac (les pièces vont dans le compteur). Renvoie ce qui n'a pas trouvé de place.
static func ajouter(id: String, n := 1) -> int:
	if id == PIECES:                                             # Des pièces :
		EtatHeros.pieces += n                                    #   dans le compteur (jamais plein),
		contenu.change.emit()                                    #   on prévient l'affichage,
		return 0                                                 #   tout est pris.
	return contenu.ajouter(id, n)                                # Sinon : dans les cases.


# Retire des objets du sac (ou des pièces). Faux s'il n'y en a pas assez.
static func retirer(id: String, n := 1) -> bool:
	if id == PIECES:                                             # Des pièces :
		if EtatHeros.pieces < n:                                 #   pas assez :
			return false                                         #   refusé.
		EtatHeros.pieces -= n                                    #   payé,
		contenu.change.emit()                                    #   on prévient l'affichage.
		return true
	return contenu.retirer(id, n)                                # Sinon : dans les cases.


# Combien de cet objet le héros a (les pièces : le compteur).
static func compter(id: String) -> int:
	return EtatHeros.pieces if id == PIECES else contenu.compter(id)   # Le compte.


# Le nombre de pièces.
static func pieces() -> int:
	return EtatHeros.pieces                                      # Le compteur.


# UTILISE un objet du sac (Espace dans le sac, ou sa touche de la barre rapide) : équipement = le porter,
# meilleur sac = le sac grandit, nourriture / potion = des PV. Renvoie le message à montrer.
static func utiliser(id: String) -> String:
	if compter(id) < 1:                                          # Plus rien dans le sac.
		return "Plus de %s dans le sac." % CatalogueObjets.nom(id)
	if Equipement.emplacement_de(id) != "":                      # Un équipement : le héros le porte.
		if not Equipement.equiper(id):
			return "Plus de place dans le sac pour ce que tu portais !"
		Sons.jouer_effet("sac_fermer")                           #   (un bruit de cuir)
		return "%s : équipé." % CatalogueObjets.nom(id)
	if int(CatalogueObjets.fiche(id).get("taille_sac", 0)) > 0:  # Un meilleur sac : le sac grandit.
		return utiliser_sac(id)
	var soin := CatalogueObjets.soin(id)
	if soin > 0:                                                 # Une potion, de la nourriture :
		if EtatHeros.pv >= EtatHeros.pv_max():                   #   déjà en pleine forme : on la garde.
			return "Tu es déjà en pleine forme. Garde-la pour plus tard."
		EtatHeros.pv = mini(EtatHeros.pv_max(), EtatHeros.pv + soin)   #   des PV en plus,
		retirer(id, 1)                                           #   un objet en moins.
		return "%s : +%d PV." % [CatalogueObjets.nom(id), soin]
	return "Tu ne peux rien faire de cet objet pour l'instant."


# Utilise un meilleur sac (objet avec « taille_sac ») : le sac grandit et l'objet est consommé. Renvoie un message.
static func utiliser_sac(id: String) -> String:
	var nouvelle := int(CatalogueObjets.fiche(id).get("taille_sac", 0))   # Les cases de ce sac.
	if nouvelle <= contenu.taille():                             # Pas plus grand que le sien :
		return "Ton sac est déjà aussi grand."
	retirer(id, 1)                                               # Le vieux sac est vidé dans le nouveau...
	agrandir(nouvelle)                                           # ... qui a plus de cases.
	return "%s : ton sac a maintenant %d cases !" % [CatalogueObjets.nom(id), nouvelle]


# Le sac grandit (nouvelle taille en cases).
static func agrandir(nouvelle_taille: int) -> void:
	contenu.agrandir(nouvelle_taille)                            # Les nouvelles cases sont vides.


# ------------------------------------------------------------------ OBJETS RAMASSÉS ET RANGEMENTS

# Le nom court d'une carte, pour les clés (« valcreux », « maison_aldren », « bac_a_sable »...).
static func cle_carte(carte: Node) -> String:
	if carte == null:                                            # Pas de carte :
		return "?"
	if carte.scene_file_path != "":                              # Une carte chargée d'un fichier :
		return carte.scene_file_path.get_file().get_basename()  #   le nom du fichier.
	return str(carte.name)                                       # Sinon (tests) : son nom.


# Combien d'objets ont déjà été pris à cet endroit (0 = jamais ramassé).
static func deja_pris(cle: String) -> int:
	return int(ramasses.get(cle, 0))                             # Le nombre noté.


# Note que le héros a pris « n » objets à cet endroit (ils ne reviendront pas).
static func noter_pris(cle: String, n: int) -> void:
	ramasses[cle] = deja_pris(cle) + n                           # Ajouté à ce qui était déjà pris.


# Le contenu d'un coffre ou d'une bibliothèque : créé la 1re fois avec son contenu de départ, puis GARDÉ.
# depart : une liste de [identifiant, nombre].
static func rangement(cle: String, taille: int, depart: Array) -> Inventaire:
	if not rangements.has(cle):                                  # Première ouverture :
		var inv := Inventaire.new(taille)                        #   une grille vide...
		for e in depart:                                         #   ... remplie du contenu de départ.
			inv.ajouter(e[0], e[1])
		rangements[cle] = inv                                    #   Gardée.
	return rangements[cle]                                       # Le même contenu, à chaque fois.


# ------------------------------------------------------------------ SAUVEGARDE (prévu)

# Tout ce qu'il faut retenir, sous forme de données simples.
static func vers_donnees() -> Dictionary:
	var coffres := {}                                            # Le contenu des rangements déjà ouverts.
	for cle in rangements:
		coffres[cle] = (rangements[cle] as Inventaire).vers_donnees()
	return {"sac": contenu.vers_donnees(), "pieces": EtatHeros.pieces, "ramasses": ramasses.duplicate(), "rangements": coffres,
		"equipement": Equipement.vers_donnees(), "barre": BarreRapide.vers_donnees(),   # Ce que le héros porte, sa barre rapide,
		"equipement_autres": Equipement.autres_vers_donnees(), "chef": Equipe.chef,   # ce que portent les compagnons, le chef,
		"compagnons": Equipe.etats.duplicate(true), "invites": Equipe.invites.duplicate()}   # les compagnons et les invités.


# Recharge tout depuis des données simples.
static func depuis_donnees(d: Dictionary) -> void:
	contenu.depuis_donnees(d.get("sac", []))                     # Le sac.
	Equipement.depuis_donnees(d.get("equipement", []))          # Ce que le héros porte (rien dans une vieille partie).
	Equipement.autres_depuis_donnees(d.get("equipement_autres", {}))   # Ce que portent les compagnons.
	Equipe.chef = str(d.get("chef", ""))                         # Le chef (le héros dans une vieille partie).
	Equipe.etats = (d.get("compagnons", {}) as Dictionary).duplicate(true)   # La vie des compagnons, et ceux qui attendent.
	Equipe.invites.clear()                                       # Aucun invité dans une vieille sauvegarde.
	var invites_bruts: Variant = d.get("invites", {})            # Invités enregistrés dans la sauvegarde.
	if invites_bruts is Dictionary:                              # Ignore les données abîmées si ce n'est pas un dictionnaire.
		for nom_inv in invites_bruts:                            # Vérifie chaque entrée lue :
			if not (nom_inv is String and DonneesCompagnons.FICHES.has(nom_inv)):
				continue                                         #   nom inconnu ou invalide : ignoré.
			var val: Variant = invites_bruts[nom_inv]            #   niveau lu pour cet invité.
			if not (val is int or val is float):                 #   niveau non numérique : ignoré.
				continue
			var niv := int(val)                                  #   convertit en entier (JSON lit parfois en float).
			if niv >= 1:                                         #   niveau valide (>= 1) : conservé.
				Equipe.invites[nom_inv] = niv
	BarreRapide.depuis_donnees(d.get("barre", []))               # La barre rapide (vide dans une vieille partie).
	EtatHeros.pieces = int(d.get("pieces", 0))                   # Les pièces.
	ramasses = (d.get("ramasses", {}) as Dictionary).duplicate()  # Ce qui a été ramassé.
	rangements.clear()                                           # Les coffres :
	var coffres: Dictionary = d.get("rangements", {})
	for cle in coffres:                                          # chacun retrouve son contenu.
		var inv := Inventaire.new(0)
		inv.depuis_donnees(coffres[cle])
		rangements[cle] = inv
