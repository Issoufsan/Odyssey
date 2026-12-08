# ferme.gd : l'intérieur de la ferme des Gaudin (zone « Champs et moulin »).
# Une grande pièce de vie, chaude et pleine : la cuisine, la cheminée, la grande table de famille,
# les lits au fond, la baratte et la presse à fromage, les légumes du jour dans leurs caisses.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Ferme des Gaudin"       # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.56, 0.48, 0.40)  # Une pénombre chaude : le feu et les bougies comptent.
	largeur = 12                              # 12 cases de large...
	profondeur = 7                            # ... 7 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 2                                 # La porte (comme dehors : 3e case du mur).
	case_dehors = Vector2i(32, 21)            # Devant la ferme, dans les champs.
	zone_dehors = "res://jeu/cartes/valcreux/champs.tscn"   # La porte ramène aux champs (pas à Valcreux).
	style_mur = Vector2i(24, 20)              # Mur de plâtre et de colombages.
	style_bord = Vector2i(8, 7)               # Dessus des murs en bois sombre.
	style_sol = Vector2i(4, 43)               # Plancher sombre et usé.
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LA CUISINE (à gauche, contre le mur du fond) ---
	comptoir(0, 0, 4, {1: 4, 2: 3})           # Le plan de travail : un fourneau et un évier au milieu.
	poser_sur("pain", 0, 0, Vector2(0, -24), 3)   # Les pains de la semaine...
	poser_sur("bouteilles", 3, 0, Vector2(0, -24))   # ... et des bouteilles de lait.
	accrocher("sacs_suspendus", 1, 46)        # Des jambons et des herbes qui sèchent...
	accrocher("sacs_suspendus", 3, 46)        # ... au-dessus de la cuisine.
	poser("caisse_legumes", 0, 2, 0)          # Les légumes du jour : carottes...
	poser("caisse_legumes", 0, 3, 1)          # ... choux,
	poser("caisse_legumes", 0, 4, 3)          # ... pommes de terre.
	# --- LA CHEMINÉE ---
	cheminee(5, 0)                            # La cheminée allumée (2 cases).
	poser("bois_de_chauffage", 7, 0)          # Les bûches.
	poser("tapis", 5, 2)                      # Un tapis devant le feu.
	poser("chaise", 4, 2, 2)                  # Le fauteuil de Margot, tourné vers le feu.
	# --- LE LAIT : la baratte et la presse à fromage ---
	poser("baratte", 8, 0)                    # La baratte à beurre...
	poser("presse_fromage", 9, 0)             # ... et la presse à fromage.
	# --- LES LITS (au fond à droite) ---
	poser("lit", 10, 1, 1)                    # Le lit de Margot (couverture rouge)...
	poser("lit", 11, 1, 0)                    # ... et celui de son mari, parti aux prés.
	accrocher("fenetre", 10, 34, 0, 16)       # Une fenêtre au-dessus des lits.
	poser("coffre_bois", 11, 3)               # Le coffre au pied des lits.
	# --- LA GRANDE TABLE DE FAMILLE ---
	poser("grande_table", 5, 5)               # La grande table (2 x 2)...
	poser_sur("bougie_animee", 5, 5, Vector2(2, -46))    # ... une bougie à gauche,
	poser_sur("pain", 6, 5, Vector2(0, -34), 5)          # ... une tarte aux pommes à droite (loin de la bougie),
	poser("chaise", 4, 5, 2)                  # ... des chaises tout autour.
	poser("chaise", 7, 5, 3)                  # (la chaise de droite)
	poser("tabouret", 6, 6)                   # Un tabouret devant la table (dégagé du plateau).
	# --- LES COINS ---
	poser("placard", 9, 3, 2)                 # Le vaisselier.
	accrocher("horloge_murale", 4, 46)        # La petite horloge.
	poser("sacs", 10, 6)                      # Des sacs de grain près de la porte...
	poser("tonneau_debout", 0, 6)             # ... un tonneau d'eau,
	poser("panier_laine", 1, 6, 1)            # ... un panier de laine (les moutons !).
	poser("candelabre", 11, 5)                # Un grand chandelier.
	poser("tapis_long", 2, 5, 1)              # Le tapis de l'entrée.
	# --- CE QU'ON LIT EN REGARDANT ---
	textes = {
		"baratte": "La baratte. Margot y fait le meilleur beurre du Val d'Aube, paraît-il.",
		"presse_fromage": "Une presse à fromage. Ça sent fort... mais bon.",
		"caisse_legumes": "Les légumes du jour, tout juste ramassés dans les champs.",
		"panier_laine": "De la laine de mouton, prête à être filée.",
		"placard": "Le vaisselier des Gaudin : des bols de terre, des cruches, un vieux plat en étain.",
		"lit": "Un lit bien bordé. Ce n'est pas le tien.",
		"coffre_bois": "Un coffre de linge. Fermé.",
	}
	# --- L'HABITANTE ---
	habitant("Margot Gaudin", "mira", 3, 3, ["Margot Gaudin. Si tu viens pour traîner, la porte est derrière toi. Si tu viens pour aider, il y a toujours à faire !", "Mes moutons sont aux prés de l'est. Un jour, il faudra que quelqu'un m'aide à les compter... ils ne tiennent jamais en place.", "Et si tu croises Gilles sous le grand chêne, dis-lui que la sieste est finie depuis midi !"])
