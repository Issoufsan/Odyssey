# heros.gd : tout ce que possède le héros et qui le suit d'une carte à l'autre.
#   - sa vie : 5 cœurs (comptés en demi-cœurs : 10 = 5 cœurs pleins) ;
#   - son argent (pièces) ;
#   - son sac : 2 armes maximum + 4 cases d'objets (une case peut contenir plusieurs objets identiques).
# Chargé automatiquement au lancement (autoload "Heros").

extends Node  # Un simple "Node" : ce script ne dessine rien, il retient.

signal change  # Signal envoyé dès que la vie, l'argent ou le sac changent (l'affichage se met à jour).
signal touche(perte: int)  # Signal envoyé quand le héros perd de la vie (pour faire trembler l'écran, etc.).

var PV_MAX: int = Donnees.reglage("coeurs_depart", 5) * 2         # Vie maximum en demi-cœurs (5 cœurs = 10). Réglable dans reglages_jeu.csv.
var MAX_ARMES: int = Donnees.reglage("cases_armes", 2)              # Nombre d'armes maximum (reglages_jeu.csv).
var MAX_OBJETS: int = Donnees.reglage("cases_objets", 4)            # Nombre de cases d'objets (reglages_jeu.csv).

var pv := PV_MAX                      # Vie actuelle (en demi-cœurs).
var pieces := 0                       # Argent (rempli par nouvelle_partie()).
var armes: Array = []                 # Les armes portées (identifiants de donnees/tableaux/armes.csv).
var arme_equipee := 0                 # Laquelle est en main (0 = la première). -1 = les poings.
var objets: Array = []                # Les cases d'objets : {"id": ..., "nombre": ...}.


# L'identifiant de l'arme en main ("poings" s'il n'en a aucune).
func arme() -> String:
	if arme_equipee < 0 or arme_equipee >= armes.size():
		return "poings"
	return armes[arme_equipee]


# Perd de la vie (en demi-cœurs).
func blesser(perte: int) -> void:
	pv = max(0, pv - perte)
	touche.emit(perte)
	change.emit()


# Regagne de la vie (en demi-cœurs), sans dépasser le maximum.
func soigner(gain: int) -> void:
	pv = min(PV_MAX, pv + gain)
	change.emit()


# Gagne (ou perd, si négatif) de l'argent.
func ajouter_pieces(nombre: int) -> void:
	pieces = max(0, pieces + nombre)
	change.emit()


# Essaie de ramasser une arme. Renvoie faux si les 2 places sont prises.
func ajouter_arme(identifiant: String) -> bool:
	if armes.has(identifiant):              # On l'a déjà :
		return true                         # rien à faire.
	if armes.size() >= MAX_ARMES:           # Plus de place :
		return false
	armes.append(identifiant)
	if arme() == "poings":                  # S'il se battait à mains nues, il la prend en main.
		arme_equipee = armes.size() - 1
	change.emit()
	return true


# Jette une arme (par son numéro de case).
func jeter_arme(index: int) -> void:
	armes.remove_at(index)
	arme_equipee = clampi(arme_equipee, -1, armes.size() - 1)
	if armes.is_empty():
		arme_equipee = -1
	change.emit()


# Essaie de ranger un objet dans le sac. Renvoie le nombre d'objets qui n'ont PAS trouvé de place.
func ajouter_objet(identifiant: String, nombre: int = 1) -> int:
	var pile_max: int = Donnees.objets.get(identifiant, {}).get("pile", 1)   # Combien par case.
	for case in objets:                                                     # D'abord, compléter une case existante.
		if case["id"] == identifiant and case["nombre"] < pile_max:
			var place: int = pile_max - case["nombre"]
			var mis: int = min(place, nombre)
			case["nombre"] += mis
			nombre -= mis
	while nombre > 0 and objets.size() < MAX_OBJETS:                       # Puis, prendre des cases vides.
		var mis: int = min(pile_max, nombre)
		objets.append({"id": identifiant, "nombre": mis})
		nombre -= mis
	change.emit()
	return nombre                                                           # Ce qui reste n'a pas pu être pris.


# Combien d'exemplaires d'un objet il possède.
func combien(identifiant: String) -> int:
	var total := 0
	for case in objets:
		if case["id"] == identifiant:
			total += case["nombre"]
	return total


# Retire des objets du sac (ex : quand on en vend ou qu'on en mange). Renvoie vrai si c'était possible.
func retirer_objet(identifiant: String, nombre: int = 1) -> bool:
	if combien(identifiant) < nombre:
		return false
	for i in range(objets.size() - 1, -1, -1):        # On parcourt les cases en partant de la fin.
		var case: Dictionary = objets[i]
		if case["id"] != identifiant or nombre <= 0:
			continue
		var pris: int = min(case["nombre"], nombre)
		case["nombre"] -= pris
		nombre -= pris
		if case["nombre"] <= 0:                       # Case vide : on la supprime.
			objets.remove_at(i)
	change.emit()
	return true


# Utilise l'objet d'une case (manger, boire...). Renvoie le texte à afficher.
func utiliser_objet(index: int) -> String:
	var case: Dictionary = objets[index]
	var infos: Dictionary = Donnees.objets.get(case["id"], {})
	if infos.get("soin", 0) <= 0:                     # Pas un objet qu'on consomme :
		return infos.get("description", "")           # on rappelle juste à quoi il sert.
	if pv >= PV_MAX:
		return "Tu as déjà toute ta vie."
	soigner(infos["soin"])
	retirer_objet(case["id"], 1)
	return "Tu utilises : " + infos.get("nom", "") + "."


# Le héros s'est évanoui : il se réveille avec un peu de vie, et a perdu des pièces.
func reveiller_apres_defaite() -> int:
	var perte: int = pieces * Donnees.reglage("perte_pieces_defaite", 50) / 100   # (reglages_jeu.csv)
	pieces -= perte
	pv = clampi(Donnees.reglage("coeurs_apres_defaite", 2) * 2, 1, PV_MAX)  # (reglages_jeu.csv)
	change.emit()
	return perte


# Remet le héros comme au début d'une partie (vie, pièces, armes et objets de reglages_jeu.csv).
func nouvelle_partie() -> void:
	pv = PV_MAX
	pieces = Donnees.reglage("pieces_depart", 10)
	armes = []
	for id in str(Donnees.reglage("armes_depart", "dague")).split(",", false):   # "dague, arc" -> ["dague", "arc"]
		if Donnees.armes.has(id.strip_edges()) and armes.size() < MAX_ARMES:
			armes.append(id.strip_edges())
	arme_equipee = 0 if not armes.is_empty() else -1
	objets = []
	for morceau in str(Donnees.reglage("objets_depart", "pain:2")).split(",", false):  # "pain:2, fromage:1"
		var id := morceau.get_slice(":", 0).strip_edges()
		var nombre := maxi(1, morceau.get_slice(":", 1).to_int()) if ":" in morceau else 1
		if Donnees.objets.has(id):
			ajouter_objet(id, nombre)
	change.emit()


# Appelée une fois au démarrage : le héros commence avec l'équipement de départ.
func _ready() -> void:
	nouvelle_partie()
