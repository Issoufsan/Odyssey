# faim.gd : le système de FAIM (essai seulement, dans le bac à sable « Faim »).
# Le héros et sa compagne Sept ont chacun une jauge de 0 à 100 qui baisse doucement avec le temps du jeu.
# Manger un objet de nourriture du sac (pain, pomme, fromage...) remonte la jauge selon sa valeur nutritive.
#
# CHOIX À FAIRE QUAND LA FAIM ATTEINT 0 (proposé et commenté) :
#   Choix retenu ici : PERTE D'ENDURANCE (épuisement doux), plutôt que perte de vie (PV).
#   Pourquoi ?
#   1. Cohérence avec endurance.gd (« doux : on ne perd jamais de vie » hors combat) : le héros ne risque pas
#      de mourir bêtement en se promenant au village alors qu'aucun écran de défaite hors combat n'existe.
#   2. Conséquence claire et immédiate en jeu : à 0 de faim, l'endurance baisse plus vite qu'elle ne remonte
#      au repos ; le héros finit en marche forcée (goutte 💦, plus de course ni de poussée rapide) jusqu'à
#      ce qu'il mange. De plus, l'endurance existe déjà sur le héros sans modifier EtatHeros.
#   3. Alternative possible si Claude préfère la vie : remplacer le bloc dans appliquer_faim_nulle() par un
#      retrait lent de PV (ex : -1 PV toutes les 2 s, borné à 10 PV = un demi-cœur, pour alerter sans tuer).

class_name Faim    # Utilisable partout sous le nom « Faim ».
extends RefCounted # De simples données et règles (rien à dessiner ici).

const MINI := 0.0                                          # Jauge vide.
const MAXI := 100.0                                        # Jauge pleine.
const DEPART := 100.0                                      # Valeur au début d'une partie.
const MINUTES_REELLES_PAR_JOUR := 24.0                     # Même rythme que horloge.gd : 1 h du jeu = 1 min réelle.
const HEURES_PAR_SECONDE_REELLE := 24.0 / (MINUTES_REELLES_PAR_JOUR * 60.0)   # Heures du jeu par seconde réelle (1/60).
const BAISSE_HEROS_PAR_HEURE := 8.0                        # Points perdus par heure du jeu par le héros (~12,5 h de 100 à 0).
const BAISSE_SEPT_PAR_HEURE := 7.0                         # Points perdus par heure du jeu par Sept (~14,3 h de 100 à 0).
const PERTE_ENDURANCE_PAR_SECONDE := 36.0                  # À 0 de faim : bat la récup au repos (28/s) -> épuisement progressif.

# Points de faim rendus par chaque aliment du catalogue (voir catalogue_objets.gd).
const NUTRITION := {
	"champignon": 10.0,   # Petit encas.
	"pomme": 20.0,        # Fruit frais.
	"fromage": 28.0,      # Fromage nourrissant.
	"pain": 35.0,         # Miche de pain consistante.
	"gateau": 50.0,       # Gâteau au miel très riche.
}

static var faim_heros := DEPART                            # Faim actuelle du héros (0 = affamé, 100 = rassasié).
static var faim_sept := DEPART                             # Faim actuelle de Sept (0 = affamée, 100 = rassasiée).


# Remet les deux jauges pleines (nouvelle partie, tests).
static func reinitialiser() -> void:
	faim_heros = DEPART                                    # Héros rassasié.
	faim_sept = DEPART                                     # Sept rassasiée.


# Vrai si cet objet du catalogue est une nourriture mangeable.
static func est_nourriture(id: String) -> bool:
	return CatalogueObjets.categorie(id) == "nourriture"   # Catégorie « nourriture » du catalogue.


# Combien de points de faim rend cet objet (0 si ce n'est pas de la nourriture).
static func apport(id: String) -> float:
	if not est_nourriture(id):                             # Pas mangeable :
		return 0.0                                         #   aucun apport.
	if NUTRITION.has(id):                                  # Valeur prévue dans la table :
		return float(NUTRITION[id])                        #   on la renvoie.
	return maxf(10.0, float(CatalogueObjets.soin(id)) * 3.0)   # Secours pour un futur aliment du catalogue.


# Liste les aliments actuellement présents dans le sac du héros (sans doublon, dans l'ordre du sac).
static func aliments_dans_sac() -> Array[Dictionary]:
	var vus := {}                                          # Identifiants déjà listés.
	var liste: Array[Dictionary] = []                      # Le résultat à renvoyer.
	for i in Sac.contenu.taille():                         # On parcourt chaque case du sac.
		var p: Variant = Sac.contenu.pile_a(i)             # La pile dans cette case (ou null).
		if p == null:                                      # Case vide :
			continue                                       #   on passe.
		var id: String = str(p["id"])                      # L'identifiant de l'objet.
		if est_nourriture(id) and not vus.has(id):         # C'est un aliment pas encore ajouté :
			vus[id] = true                                 #   on le marque vu,
			liste.append({                                 #   et on ajoute sa fiche utile.
				"id": id,
				"nom": CatalogueObjets.nom(id),
				"n": Sac.compter(id),
				"faim": apport(id),
			})
	return liste                                           # La liste des aliments disponibles.


# Fait baisser les deux jauges selon le temps du jeu écoulé (en heures du jeu).
# Si la faim du héros est à 0 et qu'un héros est fourni, la pénalité d'épuisement s'applique.
static func avancer(heures_jeu: float, heros: Node = null) -> void:
	if heures_jeu <= 0.0:                                  # Temps nul ou négatif :
		return                                             #   on ne fait rien.
	faim_heros = maxf(MINI, faim_heros - BAISSE_HEROS_PAR_HEURE * heures_jeu)   # Le héros a un peu plus faim.
	faim_sept = maxf(MINI, faim_sept - BAISSE_SEPT_PAR_HEURE * heures_jeu)      # Sept aussi.
	if faim_heros <= MINI:                                 # Héros à 0 de faim :
		appliquer_faim_nulle(heures_jeu / HEURES_PAR_SECONDE_REELLE, heros)     #   il s'épuise.


# Variante pratique en secondes réelles (convertit au rythme de l'horloge du jeu).
static func avancer_secondes(delta: float, heros: Node = null) -> void:
	avancer(delta * HEURES_PAR_SECONDE_REELLE, heros)      # Secondes réelles -> heures du jeu.


# Effet quand la faim du héros est à 0 : perte progressive d'endurance jusqu'à la marche forcée.
static func appliquer_faim_nulle(delta_secondes: float, heros: Node) -> void:
	if delta_secondes <= 0.0 or faim_heros > MINI:         # Pas à 0 ou pas de temps :
		return                                             #   rien à faire.
	if heros == null:                                      # Pas de héros passé :
		return                                             #   rien à modifier.
	var e := heros.get("endurance") as Endurance           # L'endurance du héros.
	if e == null:                                          # Pas de nœud d'endurance :
		return                                             #   rien à modifier.
	var avant := e.valeur                                  # Valeur avant la perte.
	e.valeur = maxf(0.0, e.valeur - PERTE_ENDURANCE_PAR_SECONDE * delta_secondes)   # L'endurance baisse.
	if e.valeur <= 0.0 and not e.epuise:                   # Elle vient de tomber à zéro :
		e.epuise = true                                    #   marche forcée activée,
		e.epuisee.emit()                                   #   signal envoyé,
		if e.heros and e.heros.is_inside_tree():           #   et petite goutte de sueur si visible.
			Emotes.bulle_sur(e.heros, "💦", Endurance.DUREE_BULLE)
	if e.valeur != avant:                                  # La valeur a bougé :
		e.changee.emit(e.valeur)                           #   les jauges d'endurance se mettent à jour.


# Le héros mange 1 exemplaire d'un aliment de son sac. Renvoie faux s'il n'en a pas, si ce n'est pas
# mangeable, ou s'il est déjà rassasié (jauge à 100).
static func manger_heros(id: String) -> bool:
	if not est_nourriture(id):                             # Pas un aliment :
		return false                                       #   refusé.
	if faim_heros >= MAXI:                                 # Déjà plein :
		return false                                       #   on ne gaspille pas la nourriture.
	if not Sac.retirer(id, 1):                             # Absent du sac :
		return false                                       #   impossible de manger.
	faim_heros = minf(MAXI, faim_heros + apport(id))       # La faim remonte (bornée à 100).
	var soin := CatalogueObjets.soin(id)                   # Un aliment rend aussi ses PV habituels si blessé.
	if soin > 0 and EtatHeros.pv < EtatHeros.pv_max():
		EtatHeros.pv = mini(EtatHeros.pv_max(), EtatHeros.pv + soin)
	return true                                            # Repas réussi.


# Donne 1 exemplaire d'un aliment du sac à Sept. Renvoie faux si pas mangeable, absent du sac, ou rassasiée.
static func nourrir_sept(id: String) -> bool:
	if not est_nourriture(id):                             # Pas un aliment :
		return false                                       #   refusé.
	if faim_sept >= MAXI:                                  # Sept est déjà rassasiée :
		return false                                       #   elle refuse poliment.
	if not Sac.retirer(id, 1):                             # Absent du sac :
		return false                                       #   impossible de donner.
	faim_sept = minf(MAXI, faim_sept + apport(id))         # La faim de Sept remonte (bornée à 100).
	return true                                            # Sept a mangé.


# Entier propre pour l'affichage (0 seulement à 0 ; sinon au moins 1 ; 100 seulement à 100).
static func afficher_valeur(valeur: float) -> int:
	if valeur <= MINI:                                     # Tout à fait vide :
		return 0                                           #   0.
	if valeur >= MAXI:                                     # Tout à fait pleine :
		return int(MAXI)                                   #   100.
	return maxi(1, floori(valeur))                         # Entre deux : descend dès que ça baisse, jamais 0 avant 0.


# Petit mot d'état pour décrire un niveau de faim.
static func etat_texte(valeur: float) -> String:
	if valeur <= MINI:
		return "Épuisé"
	if valeur < 20.0:
		return "Affamé"
	if valeur < 50.0:
		return "Creux"
	if valeur < 85.0:
		return "Bien"
	return "Rassasié"


# Pour la sauvegarde (si le système est branché plus tard dans sauvegarde.gd).
static func vers_donnees() -> Dictionary:
	return {"faim_heros": faim_heros, "faim_sept": faim_sept}


# Recharge les jauges depuis une sauvegarde.
static func depuis_donnees(d: Dictionary) -> void:
	faim_heros = clampf(float(d.get("faim_heros", DEPART)), MINI, MAXI)
	faim_sept = clampf(float(d.get("faim_sept", DEPART)), MINI, MAXI)
