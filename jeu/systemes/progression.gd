# progression.gd : la PROGRESSION du héros (le Système) : niveau, expérience (XP), points de stats, PM,
# et le POINT DE RETOUR après une défaite. Toutes les valeurs sont « static » : une seule copie, lue partout
# avec « Progression. ». (EtatHeros garde la vie et les pièces ; il demande ici le bonus de PV.)
#
# ============================================================================================
# 1. LA COURBE D'EXPÉRIENCE (décidée le 2026-12-06)
#    XP pour passer du niveau n au niveau n + 1 = 5 × n × (n + 3)
#      Nv 1 → 2 :  20 XP      (total depuis le début :    20)   ≈ 3 slimes
#      Nv 2 → 3 :  50 XP      (total :    70)
#      Nv 3 → 4 :  90 XP      (total :   160)
#      Nv 4 → 5 : 140 XP      (total :   300)
#      Nv 5 → 6 : 200 XP      (total :   500)
#      Nv 6 → 7 : 270 XP      (total :   770)   ← niveau conseillé pour Gorn : 7 à 8
#      Nv 7 → 8 : 350 XP      (total : 1 120)
#      Nv 8 → 9 : 440 XP      (total : 1 560)
#      Nv 9 → 10 : 540 XP     (total : 2 100)
#    Un monstre donne environ 5 XP par niveau (voir donnees_monstres.gd) : 3 à 4 combats par niveau au début,
#    6 à 8 vers le niveau 8. L'XP en trop passe au niveau suivant (on peut gagner 2 niveaux d'un coup).
#
# 2. LES 4 STATS (5 points chacune au niveau 1 ; +3 POINTS À RÉPARTIR à chaque niveau, fenêtre du Système, touche C)
#    - FORCE     : dégâts des coups PHYSIQUES (Coup d'épée) : +1 dégât par point (avant la défense de la cible).
#    - AGILITÉ   : vitesse (le plus rapide agit d'abord dans le tour) ; ESQUIVE : +2 % par point d'avance
#                  sur la vitesse de l'attaquant (20 % au plus) ; CRITIQUE : +1 % tous les 2 points (50 % au plus).
#    - ENDURANCE : défense PHYSIQUE (réduit les dégâts, voir la partie 4) ; PV max : +1 DEMI-CŒUR (10 PV)
#                  tous les 3 points au-dessus de 5 (5 → 0, 8 → +10 PV, 11 → +20 PV...).
#    - ESPRIT    : dégâts des attaques d'ÉLÉMENT (Lame ardente, Éclat d'aube) : +1 par point ;
#                  défense contre les éléments (même calcul que la défense) ; PM max = 2 × Esprit.
#    Les sorts coûtent des PM (4 PM chacun) ; le Coup d'épée est gratuit. Les PM remontent hors combat
#    (1 PM toutes les 6 secondes) et d'un coup en dormant.
#
# 3. LA DÉFAITE (jamais de perte d'objet) : réveil au POINT DE RETOUR (la maison d'Aldren pour l'instant ;
#    plus tard le dernier autel : la sauvegarde appelle definir_point_de_retour), tous les PV et PM rendus,
#    et 10 % des pièces perdues (arrondi en dessous).
#
# 4. LA VIE DE RÉFÉRENCE (17/12, demande d'Issouf : les bonus se calculent par rapport à la vie)
#    La vie d'un héros ordinaire : 60 PV au niveau 1, puis 10 PV tous les 3 niveaux (90 au niveau 10, 157 au niveau 30, 386 au niveau 99).
#    - DÉFENSE : part des dégâts reçue = vie de référence / (vie de référence + 3 × défense). Jamais invincible.
#      Niveau 1 : défense 5 → 80 %, défense 13 → 61 %, défense 28 → 42 %.
#    - BONUS D'UN OBJET : une part de cette vie, selon sa qualité : Commune 5 %, Atypique 8 %, Rare 11 %, Épique 15 %
#      (une fois et demie pour l'armure du corps). Niveau 1 : 3, 5, 7, 9 ; armure du corps : 5, 7, 10, 14.
# ============================================================================================

class_name Progression  # Utilisable partout sous le nom « Progression ».
extends RefCounted      # De simples données (rien à afficher).

const NIVEAU_MAX := 99                     # Le niveau 100 existera, à débloquer par quelque chose de spécial, plus tard.
const CRITIQUE_MAX := 50                   # Critique plafonné à 50 % (sinon un héros niveau 99 ferait toujours un critique).
const POINTS_PAR_NIVEAU := 3               # Points de stats gagnés à chaque niveau.
const STAT_DEPART := 5                     # Chaque stat vaut 5 au niveau 1.
const STATS := ["force", "agilite", "endurance", "esprit"]   # Les 4 stats, dans l'ordre de la fenêtre.
const NOMS := {"force": "Force", "agilite": "Agilité", "endurance": "Endurance", "esprit": "Esprit"}   # Leurs noms affichés.
const EFFETS := {                          # L'effet de chaque stat, en une phrase (fenêtre du Système).
	"force": "Dégâts des coups physiques : +1 par point.",
	"agilite": "Agir plus tôt, esquiver (+2 % par point d'avance), critiques (+1 % / 2 points).",
	"endurance": "Défense physique ; +10 PV de vie tous les 3 points.",
	"esprit": "Dégâts et défense des éléments ; PM max = 2 × Esprit.",
}
const POINTS_PAR_DEMI_COEUR := 3           # Endurance : +1 demi-cœur (10 PV) tous les 3 points au-dessus de 5.
const VIE_REFERENCE := 60.0                # La vie d'un héros ordinaire au niveau 1...
const VIE_REFERENCE_PAR_NIVEAU := 10.0 / 3.0   # ... et ce qu'elle gagne à chaque niveau (10 PV tous les 3 niveaux).
const POIDS_DEFENSE := 3.0                 # Le poids d'un point de défense face à cette vie.
const PM_PAR_ESPRIT := 2                   # PM max = 2 × Esprit.
const COUT_SORT := 4                       # Un sort (attaque d'élément) coûte 4 PM.
const SECONDES_PAR_PM := 6.0               # Hors combat : 1 PM regagné toutes les 6 secondes.
const PART_PERDUE_DEFAITE := 0.10          # Défaite : 10 % des pièces perdues.
const RETOUR_PAR_DEFAUT := ["res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn", Vector2i(-1, -1), Vector2i.UP]   # Chez Aldren, à l'entrée.

static var niveau := 1                     # Le niveau actuel.
static var xp := 0                         # L'XP gagnée DEPUIS le début du niveau actuel.
static var stats := {"force": STAT_DEPART, "agilite": STAT_DEPART, "endurance": STAT_DEPART, "esprit": STAT_DEPART}   # Les 4 stats.
static var compagnons := {}                # Les compagnons : nom → {"niveau", "xp"} (ils gagnent de l'XP comme le héros, 16/12).
static var points := 0                     # Les points pas encore répartis.
static var pm := 10                        # Les PM actuels (points de magie).
static var point_de_retour: Array = RETOUR_PAR_DEFAUT.duplicate()   # Où l'on se réveille après une défaite : [scène, case, regard].
static var monstres_vaincus := {}          # Les monstres de la carte battus : "carte/nom" → l'heure absolue de leur défaite (voir monstre_carte.gd).
static var _temps_pm := 0.0                # Le temps passé depuis le dernier PM regagné.


# Remet tout comme au début d'une partie (niveau 1, stats à 5, aucun point, PM pleins, retour chez Aldren).
static func reinitialiser() -> void:
	niveau = 1
	xp = 0
	for s in STATS:                         # Chaque stat revient à 5.
		stats[s] = STAT_DEPART
	compagnons.clear()
	points = 0
	pm = pm_max()
	point_de_retour = RETOUR_PAR_DEFAUT.duplicate()
	monstres_vaincus.clear()                # Tous les monstres de la carte sont là.
	Bestiaire.reinitialiser()               # Oublie les faiblesses découvertes.
	_temps_pm = 0.0


# ------------------------------------------------------------------ EXPÉRIENCE ET NIVEAUX

# L'XP qu'il faut pour passer du niveau n au niveau n + 1 (voir la table en haut).
static func xp_pour_niveau(n: int) -> int:
	return 5 * n * (n + 3)


# L'XP totale qu'il faut depuis le début pour atteindre le niveau n (niveau 1 = 0).
static func xp_totale_pour(n: int) -> int:
	var total := 0
	for k in range(1, n):                   # La somme des marches d'avant.
		total += xp_pour_niveau(k)
	return total


# Gagne de l'XP. Renvoie le nombre de niveaux gagnés (0, 1, parfois 2...). Chaque niveau donne 3 points.
static func gagner_xp(quantite: int) -> int:
	var apres := _monter(niveau, xp, quantite)
	var gagnes: int = apres[0] - niveau
	niveau = apres[0]
	xp = apres[1]
	points += gagnes * POINTS_PAR_NIVEAU    # 3 points à répartir par niveau.
	return gagnes


# Le niveau et l'XP après un gain : [niveau, xp]. (Le même calcul pour le héros et ses compagnons.)
static func _monter(n: int, x: int, quantite: int) -> Array:
	if quantite <= 0 or n >= NIVEAU_MAX:
		return [n, x]
	x += quantite
	while n < NIVEAU_MAX and x >= xp_pour_niveau(n):   # Assez pour monter :
		x -= xp_pour_niveau(n)              #   on « paie » la marche,
		n += 1                              #   un niveau de plus.
	return [n, 0 if n >= NIVEAU_MAX else x] # (Au niveau maximum, la barre reste vide.)


# Accède aux fiches des compagnons sans boucle de chargement entre classes.
static func _fiches_compagnons() -> Dictionary:
	return load("res://jeu/combat/donnees_compagnons.gd").FICHES


# Vérifie si un compagnon est invité sans boucle de chargement entre classes.
static func _est_invite(nom: String) -> bool:
	return load("res://jeu/systemes/equipe.gd").est_invite(nom)


# Crée un dictionnaire de points répartis à zéro pour les 4 stats.
static func _repartis_vides() -> Dictionary:
	var d := {}                             # Dictionnaire vide.
	for s in STATS:                         # Pour chacune des 4 stats :
		d[s] = 0                            #   0 point réparti.
	return d


# Calcule la somme des points déjà répartis dans un dictionnaire.
static func _somme_repartis(repartis: Dictionary) -> int:
	var total := 0                          # Somme des points placés.
	for s in STATS:                         # Additionne uniquement les 4 stats connues :
		total += maxi(0, int(repartis.get(s, 0)))
	return total


# La progression d'un compagnon. La 1re fois, il a le niveau du héros (il arrive prêt à se battre).
static func compagnon(nom: String) -> Dictionary:
	if not compagnons.has(nom):             # Première création du compagnon :
		compagnons[nom] = {
			"niveau": niveau,               #   commence au niveau du héros,
			"xp": 0,                        #   0 XP dans ce niveau,
			"auto": true,                   #   répartition automatique activée par défaut,
			"repartis": _repartis_vides(),  #   aucun point encore placé.
		}
		placer_auto(nom)                    # Place les points si le héros est déjà au-dessus du niveau 1.
	return compagnons[nom]


# Donne de l'XP à une personne ("" = le héros) et dit ce qui a changé (pour la fenêtre de victoire).
static func progres(qui: String, quantite: int) -> Dictionary:
	var r := {"qui": qui, "niveau_avant": niveau, "xp_avant": xp}
	if qui == "":
		gagner_xp(quantite)
		r.merge({"niveau": niveau, "xp": xp})
		return r
	var c := compagnon(qui)
	r["niveau_avant"] = c["niveau"]
	r["xp_avant"] = c["xp"]
	if _est_invite(qui):                    # Un invité garde son niveau d'histoire et ne gagne pas d'XP.
		r.merge({"niveau": c["niveau"], "xp": c["xp"], "invite": true})
		return r
	var apres := _monter(c["niveau"], c["xp"], quantite)
	c["niveau"] = apres[0]
	c["xp"] = apres[1]
	if apres[0] > r["niveau_avant"]:        # S'il a gagné au moins un niveau :
		placer_auto(qui)                    #   place ses nouveaux points s'il est en automatique.
	r.merge({"niveau": apres[0], "xp": apres[1]})
	return r


# Nombre total de points de stats gagnés par un compagnon selon son niveau.
static func points_gagnes_de(nom: String) -> int:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return 0                            #   0 point, sans planter.
	return POINTS_PAR_NIVEAU * maxi(0, int(compagnon(nom)["niveau"]) - 1)   # 3 points par niveau au-dessus de 1.


# Nombre de points de stats encore disponibles pour un compagnon (calculé, jamais négatif).
static func points_de(nom: String) -> int:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return 0                            #   0 point, sans planter.
	var c := compagnon(nom)                 # Récupère ses données.
	var places := _somme_repartis(c.get("repartis", {}))   # Compte les points déjà placés.
	return maxi(0, points_gagnes_de(nom) - places)   # Reste = gagnés - placés, jamais négatif.


# Valeur actuelle d'une stat d'un compagnon (fiche de base + points répartis).
static func valeur_de(nom: String, stat: String) -> int:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return STAT_DEPART                  #   valeur de départ sûre, sans planter.
	var fiche: Dictionary = _fiches_compagnons()[nom]   # Fiche du compagnon.
	var base := int(fiche.get(stat, STAT_DEPART))   # Valeur de base dans la fiche.
	if not stat in STATS:                   # Stat inconnue :
		return base                         #   renvoie la base sans chercher dans repartis.
	var rep: Dictionary = compagnon(nom).get("repartis", {})   # Points déjà répartis.
	return base + int(rep.get(stat, 0))     # Somme de la base et des points ajoutés.


# Place automatiquement tous les points restants d'un compagnon selon son style (si auto est actif).
static func placer_auto(nom: String) -> void:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return                              #   ne fait rien.
	var c := compagnon(nom)                 # Récupère les données du compagnon.
	if not bool(c.get("auto", true)):       # Mode manuel :
		return                              #   on ne touche pas aux points.
	var style: Array = _fiches_compagnons()[nom].get("style", [])   # Suite des stats du compagnon.
	if style.is_empty():                    # Style vide :
		return                              #   rien à placer.
	var restants := points_de(nom)          # Nombre de points à placer.
	if restants <= 0:                       # Aucun point disponible :
		return                              #   terminé.
	var rep: Dictionary = c["repartis"]     # Dictionnaire des points répartis.
	var deja_places := _somme_repartis(rep) # Le rang dans la boucle = le nombre de points déjà placés.
	for i in restants:                      # Pour chaque point restant :
		var stat: String = style[(deja_places + i) % style.size()]   #   stat suivante dans la boucle.
		rep[stat] = int(rep.get(stat, 0)) + 1   #   ajoute 1 point à cette stat.


# Active ou désactive le placement automatique pour un compagnon.
static func regler_auto(nom: String, oui: bool) -> void:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return                              #   ne fait rien.
	var c := compagnon(nom)                 # Récupère les données du compagnon.
	c["auto"] = oui                         # Enregistre le réglage.
	if oui:                                 # En repassant en automatique :
		placer_auto(nom)                    #   les points déjà placés restent, les restants se placent.


# Répartit manuellement des points pour un compagnon (faux si trop de points, stat inconnue ou nombre négatif).
static func repartir_de(nom: String, repartition: Dictionary) -> bool:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return false                        #   refusé sans planter.
	var total := 0                          # Total des points demandés.
	for s in repartition:                   # Vérifie d'abord chaque entrée :
		if not s in STATS or int(repartition[s]) < 0:   #   stat inconnue ou valeur négative :
			return false                    #   refusé.
		total += int(repartition[s])        #   cumule les points.
	if total > points_de(nom):              # Trop de points demandés :
		return false                        #   refusé.
	var rep: Dictionary = compagnon(nom)["repartis"]   # Dictionnaire des points du compagnon.
	for s in repartition:                   # Applique chaque ajout :
		rep[s] = int(rep.get(s, 0)) + int(repartition[s])
	return true                             # Répartition acceptée.


# Remet à zéro tous les points répartis d'un compagnon, puis place en auto si activé.
static func reinitialiser_points(nom: String) -> void:
	if not _fiches_compagnons().has(nom):   # Nom inconnu de FICHES :
		return                              #   ne fait rien.
	var c := compagnon(nom)                 # Récupère les données du compagnon.
	c["repartis"] = _repartis_vides()       # Efface tous les points placés.
	placer_auto(nom)                        # En automatique, replace tout ; à la main, tout reste à placer.


# ------------------------------------------------------------------ LES STATS ET LEURS EFFETS

# La valeur d'une stat ("force", "agilite", "endurance", "esprit").
static func valeur(stat: String) -> int:
	return int(stats.get(stat, STAT_DEPART))


# Répartit des points : {"force": 2, "esprit": 1}. Refusé (faux) si on n'a pas assez de points ou une stat inconnue.
static func repartir(repartition: Dictionary) -> bool:
	var total := 0
	for s in repartition:                   # On vérifie d'abord tout...
		if not s in STATS or int(repartition[s]) < 0:
			return false
		total += int(repartition[s])
	if total > points:
		return false
	var pv_avant := bonus_pv()              # (Pour donner la vie gagnée avec l'Endurance.)
	var pm_avant := pm_max()
	for s in repartition:                   # ... puis on applique.
		stats[s] = valeur(s) + int(repartition[s])
	points -= total
	EtatHeros.pv += bonus_pv() - pv_avant   # Les PV et PM max gagnés arrivent pleins (comme un cœur trouvé).
	pm += pm_max() - pm_avant
	return true


# Les PV en plus grâce à l'Endurance : +10 PV (un demi-cœur) tous les 3 points au-dessus de 5.
static func bonus_pv_pour(endurance: int) -> int:
	return 10 * (maxi(0, endurance - STAT_DEPART) / POINTS_PAR_DEMI_COEUR)


static func bonus_pv() -> int:
	return bonus_pv_pour(valeur("endurance"))


# La vie d'un héros ordinaire de ce niveau : la mesure des bonus et de la défense (voir la partie 4 en haut).
static func vie_reference(n: int) -> float:
	return VIE_REFERENCE + VIE_REFERENCE_PAR_NIVEAU * (maxi(1, n) - 1)


# La part des dégâts reçue avec cette protection (1 = tout), pour quelqu'un de ce niveau.
static func part_recue(protection: float, n: int) -> float:
	var vie := vie_reference(n)                 # La vie de référence de son niveau.
	return vie / (vie + POIDS_DEFENSE * maxf(0.0, protection))   # Plus il est protégé, moins il reçoit (jamais 0).


# Les PM maximum : 2 × Esprit.
static func pm_max_pour(esprit: int) -> int:
	return PM_PAR_ESPRIT * esprit


static func pm_max() -> int:
	return pm_max_pour(valeur("esprit"))


# Le bonus de coup critique (en %) : +1 % tous les 2 points d'Agilité, plafonné à 50 %.
static func bonus_critique_pour(agilite: int) -> int:
	return mini(CRITIQUE_MAX, maxi(0, agilite) / 2)   # Jamais au-dessus de 50 % (ni négatif).


# La chance d'esquive (en %) d'un défenseur contre un attaquant : +2 % par point de vitesse d'avance (20 % au plus).
static func esquive(vitesse_defenseur: int, vitesse_attaquant: int) -> int:
	return clampi((vitesse_defenseur - vitesse_attaquant) * 2, 0, 20)


# Hors combat : les PM remontent doucement (appelée avec la vie, par EtatHeros.regenerer).
static func regenerer_pm(delta: float) -> void:
	if pm >= pm_max():
		_temps_pm = 0.0
		return
	_temps_pm += delta
	while _temps_pm >= SECONDES_PAR_PM and pm < pm_max():   # Un PM toutes les 6 secondes.
		_temps_pm -= SECONDES_PAR_PM
		pm += 1


# ------------------------------------------------------------------ LE HÉROS DE COMBAT

# Le héros pour un combat, avec ses VRAIS chiffres : niveau, stats, vie (cœurs + Endurance), PM, équipement.
static func combattant() -> Combattant:
	var c := Combattant.new()
	c.nom = "Héros"
	c.niveau = niveau
	c.est_allie = true
	c.dessin = "heros"
	appliquer_stats(c, valeur("force"), valeur("agilite"), valeur("endurance"), valeur("esprit"))
	c.pv_max = EtatHeros.pv_max()                       # Les cœurs + le bonus d'Endurance.
	c.pv = clampi(EtatHeros.pv, 1, c.pv_max)            # La vie qui lui reste.
	c.pm = clampi(pm, 0, c.pm_max)                      # Les PM qui lui restent.
	appliquer_equipement(c)                             # Les bonus de ce qu'il porte.
	ajouter_attaques(c)
	return c


# Ajoute les bonus de l'équipement porté par cette personne ("" = le héros, sinon le nom du compagnon).
static func appliquer_equipement(c: Combattant, qui := "") -> void:
	c.force += Equipement.bonus("force", qui)           # L'épée, les gants...
	c.defense += Equipement.bonus("defense", qui)       # ... le casque, l'armure de cuir...
	c.esprit += Equipement.bonus("esprit", qui)
	c.vitesse += Equipement.bonus("vitesse", qui)
	c.parade = Equipement.bonus("parade", qui)          # Un bouclier en main gauche : la Parade bloque plus.


# Traduit les 4 stats en chiffres de combat (voir la partie 2 en haut).
static func appliquer_stats(c: Combattant, force: int, agilite: int, endurance: int, esprit: int) -> void:
	c.force = force                                     # Force → dégâts physiques.
	c.vitesse = agilite                                 # Agilité → ordre du tour et esquive...
	c.bonus_critique = bonus_critique_pour(agilite)     # ... et critiques.
	c.defense = endurance                               # Endurance → défense physique.
	c.esprit = esprit                                   # Esprit → dégâts d'élément...
	c.resistance = esprit                               # ... défense contre les éléments...
	c.pm_max = pm_max_pour(esprit)                      # ... et PM max.


# Les attaques du héros (plus tard : selon son arme et ses compétences).
static func ajouter_attaques(c: Combattant) -> void:
	c.attaques.clear()
	c.attaques.append(Attaque.creer("Coup d'épée", Elements.NEUTRE, 8, 95, 10, "", 0, "Un coup simple et sûr (Force). Gratuit."))
	var flamme := Attaque.creer("Lame ardente", Elements.FEU, 8, 90, 10, "", 0, "La lame s'enflamme (Esprit). Forte contre Plante.")
	flamme.cout_pm = COUT_SORT                          # Un sort : 4 PM.
	c.attaques.append(flamme)
	var aube := Attaque.creer("Éclat d'aube", Elements.LUMIERE, 8, 90, 10, "", 0, "Un éclair de lumière (Esprit). Fort contre Ombre.")
	aube.cout_pm = COUT_SORT
	c.attaques.append(aube)


# ------------------------------------------------------------------ LA DÉFAITE ET LE POINT DE RETOUR

# Change l'endroit où l'on se réveille après une défaite (ex : la sauvegarde, à chaque autel touché).
static func definir_point_de_retour(scene: String, case: Vector2i, regard := Vector2i.DOWN) -> void:
	point_de_retour = [scene, case, regard]


# Les pièces perdues lors d'une défaite : 10 % (arrondi en dessous). Les objets, eux, ne sont jamais perdus.
static func perte_defaite(pieces: int) -> int:
	return int(floor(maxi(0, pieces) * PART_PERDUE_DEFAITE))


# ------------------------------------------------------------------ SAUVEGARDE (pour l'agent « sauvegarde »)

# Tout ce qu'il faut retenir, en données simples (les cases en tableaux de 2 nombres).
static func vers_donnees() -> Dictionary:
	var retour: Array = [point_de_retour[0], [point_de_retour[1].x, point_de_retour[1].y], [point_de_retour[2].x, point_de_retour[2].y]]
	return {"niveau": niveau, "xp": xp, "stats": stats.duplicate(), "points": points, "pm": pm,
		"compagnons": compagnons.duplicate(true),
		"point_de_retour": retour, "monstres_vaincus": monstres_vaincus.duplicate(),
		"bestiaire": Bestiaire.vers_donnees()}   # Sauve les faiblesses découvertes.


# Recharge tout depuis des données simples (ce qui manque garde sa valeur de départ).
static func depuis_donnees(d: Dictionary) -> void:
	reinitialiser()
	niveau = int(d.get("niveau", 1))
	xp = int(d.get("xp", 0))
	var s: Dictionary = d.get("stats", {})
	for nom in STATS:
		stats[nom] = int(s.get(nom, STAT_DEPART))
	points = int(d.get("points", 0))
	var amis: Dictionary = d.get("compagnons", {})      # (vide sur une vieille sauvegarde)
	for nom in amis:
		var entree: Dictionary = amis[nom] if amis[nom] is Dictionary else {}   # Données du compagnon.
		var rep_brute: Dictionary = entree.get("repartis", {}) if entree.get("repartis", {}) is Dictionary else {}   # Points lus (vides si vieille sauvegarde).
		var rep := _repartis_vides()                    # Prépare les 4 stats à 0.
		var abime := false                              # Devient vrai si le fichier contient des chiffres impossibles.
		for stat in STATS:                              # Relit chaque stat :
			var v := int(rep_brute.get(stat, 0))
			if v < 0:                                   #   nombre négatif : fichier abîmé.
				abime = true
			rep[stat] = maxi(0, v)                      #   garde une valeur positive ou nulle.
		compagnons[nom] = {
			"niveau": maxi(1, int(entree.get("niveau", 1))),   # Niveau du compagnon (au moins 1).
			"xp": maxi(0, int(entree.get("xp", 0))),           # XP dans le niveau.
			"auto": bool(entree.get("auto", true)),            # Vieille sauvegarde sans clé = automatique.
			"repartis": rep,                                   # Points déjà répartis.
		}
		if abime or _somme_repartis(rep) > points_gagnes_de(nom):   # Total trop grand ou négatif :
			reinitialiser_points(nom)                   #   remet à zéro (et replace en auto si actif).
		else:
			placer_auto(nom)                            # Vieille sauvegarde ou mode auto : place les points restants.
	pm = clampi(int(d.get("pm", pm_max())), 0, pm_max())
	var r: Array = d.get("point_de_retour", [])
	if r.size() == 3:                                   # [scène, [x, y], [x, y]]
		point_de_retour = [str(r[0]), Vector2i(int(r[1][0]), int(r[1][1])), Vector2i(int(r[2][0]), int(r[2][1]))]
	monstres_vaincus = (d.get("monstres_vaincus", {}) as Dictionary).duplicate()
	Bestiaire.depuis_donnees(d.get("bestiaire", {}))   # Recharge le bestiaire (vide sur vieille sauvegarde).
