# combattant.gd : les CHIFFRES d'un combattant (le héros, un gobelin, un loup...) : nom, niveau, vie, PM,
# force, défense, esprit, résistance, vitesse, élément, attaques, effets (poison...).
# Ce script ne dessine rien : le dessin est dans combattant_visuel.gd. Comme ça, les tests peuvent
# vérifier les calculs (dégâts, ordre des tours...) sans rien afficher.
# Les FICHES des monstres sont dans donnees_monstres.gd ; les chiffres du héros viennent de progression.gd.

class_name Combattant  # Utilisable partout sous le nom « Combattant ».
extends RefCounted     # De simples données.

var id := ""                       # L'identifiant du monstre ("slime", "loup"...) : sert au butin. "" pour le héros.
var nom := "?"                     # Le nom affiché (« Gobelin »).
var niveau := 1                    # Le niveau affiché (« Nv 3 »).
var pv := 10                       # Points de vie actuels.
var pv_max := 10                   # Points de vie maximum.
var pm := 0                        # Points de magie actuels (les sorts en coûtent).
var pm_max := 0                    # Points de magie maximum (0 = il n'en a pas : les monstres).
var force := 5                     # Ajoutée à la puissance de ses coups PHYSIQUES (Neutre).
var defense := 3                   # Contre les coups physiques : réduit les dégâts en pourcentage (Progression.part_recue).
var esprit := 3                    # Ajouté à la puissance de ses attaques d'ÉLÉMENT (Feu, Lumière...).
var resistance := 2                # Contre les attaques d'élément : réduit les dégâts comme la défense.
var vitesse := 5                   # Le plus rapide joue en premier ; l'avance de vitesse donne aussi de l'esquive.
var bonus_critique := 0            # Chance de critique en plus, en % (le héros : selon son Agilité).
var element := Elements.NEUTRE     # Son élément (ses faiblesses en dépendent).
var attaques: Array[Attaque] = []  # Ses attaques (le héros choisit, les ennemis tirent au hasard).
var effets := {}                   # Effets en cours : nom → tours restants (ex : {"poison": 3}).
var en_defense := false            # Vrai s'il se défend : dégâts reçus divisés par 2 jusqu'à son prochain tour.
var parade := 0                    # Bonus de Parade en % (un bouclier en main gauche) : la défense bloque plus (50 % + parade, 90 % au plus).
var arme := "epee"                 # L'arme d'un allié : "epee" (il court frapper) ou "arc" (il tire de sa place).
var dossier := ""                  # Le dossier de calques LPC d'un compagnon ("" = celui du héros, donné par la carte).
# La STRATÉGIE du combat à deux (16/12) : la garde et le gros coup annoncé (voir combat.gd, partie 4 bis).
var garde := 0                     # Les boucliers de garde qui restent (ennemis).
var garde_max := 0                 # Les boucliers au départ (0 = pas de garde : combat en solitaire).
var sonne := false                 # Vrai quand sa garde est brisée : il perd son prochain tour et prend plus de dégâts.
var prepare: Attaque = null        # Le gros coup qu'il prépare (null = aucun) : il part à son tour suivant.
var tours_joues := 0               # Combien de tours il a joués (un gros coup de temps en temps).
var chef := false                  # Vrai pour le chef de l'équipe : il agit en premier au 1er tour (seulement à plusieurs).
var est_allie := false             # Vrai pour le héros et ses compagnons (à gauche de l'écran).
var dessin := "heros"              # Son dessin : "heros", ou un dessin de monstre (voir DonneesMonstres.APPARENCES).
var taille := 1.0                  # Taille du dessin (les chefs sont plus grands).
var teinte := Color.WHITE          # Couleur du dessin (les chefs sont plus rouges).
var xp := 0                        # Expérience gagnée en le battant.
var pieces := 0                    # Pièces gagnées en le battant (au plus).


# Un ennemi (ex : Combattant.ennemi("loup")), d'après sa fiche dans donnees_monstres.gd.
static func ennemi(identifiant: String) -> Combattant:
	return DonneesMonstres.creer(identifiant)   # (Identifiant inconnu : une gelée verte.)


# Un héros FIXE pour les tests et l'arène : niveau 5, chaque stat à 8 (5 + 12 points), 3 cœurs = 60 PV, 16 PM.
# En jeu, EcranCombat.lancer prend le VRAI héros : Progression.combattant().
static func heros_de_test() -> Combattant:
	var c := Combattant.new()                                     # Un nouveau combattant...
	c.nom = "Héros"                                               # ... son nom,
	c.niveau = 5                                                  # ... son niveau,
	c.est_allie = true                                            # ... dans le camp de gauche,
	c.dessin = "heros"                                            # ... dessiné avec ses calques.
	Progression.appliquer_stats(c, 8, 8, 8, 8)                    # Force, Agilité, Endurance, Esprit : 8.
	c.pv_max = EtatHeros.COEURS_DEPART * EtatHeros.PV_PAR_COEUR   # 3 cœurs = 60 PV (1 cœur = 20 PV).
	c.pv = c.pv_max                                               # En pleine forme.
	c.pm = c.pm_max                                               # PM pleins (16).
	Progression.ajouter_attaques(c)                               # Coup d'épée, Lame ardente, Éclat d'aube.
	return c                                                      # Le voilà.


# Vrai s'il est encore debout.
func est_vivant() -> bool:
	return pv > 0                          # Plus de 0 PV : debout.


# Perd des points de vie (jamais en dessous de 0). Renvoie les PV perdus pour de vrai.
func perdre_pv(degats: int) -> int:
	var avant := pv                        # La vie d'avant...
	pv = maxi(0, pv - degats)              # ... moins les dégâts (jamais sous 0)...
	return avant - pv                      # ... la différence.


# Regagne des points de vie (jamais au-dessus du maximum). Renvoie les PV regagnés pour de vrai.
func soigner(soin: int) -> int:
	var avant := pv                        # La vie d'avant...
	pv = mini(pv_max, pv + soin)           # ... plus le soin (jamais au-dessus du maximum)...
	return pv - avant                      # ... la différence.


# Vrai s'il a assez de PM pour cette attaque.
func peut_lancer(a: Attaque) -> bool:
	return a.cout_pm <= 0 or pm >= a.cout_pm   # Gratuite, ou assez de PM.
