# forge.gd : l'intérieur de la forge de Brunn.
# Chaud, sombre et bruyant : le foyer rougeoyant, la forge et sa cheminée, l'enclume,
# les râteliers d'armes, les outils au mur, le charbon.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Forge de Brunn"         # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.44, 0.37, 0.34)  # Sombre : le feu de la forge éclaire tout.
	largeur = 12                              # 12 cases de large...
	profondeur = 8                            # ... 8 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 6                                 # La porte.
	case_dehors = Vector2i(33, 28)            # Devant la forge, dans Valcreux.
	style_mur = Vector2i(0, 29)               # Gros blocs de pierre grise.
	style_bord = Vector2i(8, 7)               # Dessus des murs en bois sombre.
	style_sol = Vector2i(24, 62)              # Pavés sombres.
	motif_sol = Vector2i(2, 1)                # (motif de 2 x 1 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LE FEU (à gauche) ---
	poser("forge", 0, 1)                      # La forge et sa cheminée (2 x 2)...
	poser("foyer_forge", 3, 1)                # ... le foyer aux braises (2 x 2),
	poser("charbon", 6, 1)                    # ... le tas de charbon (3 cases : une case d'écart avec le foyer),
	poser("bac_trempe", 0, 3)                 # ... le bac d'eau pour tremper le fer.
	poser("enclume_forge", 3, 3)              # L'enclume, devant le foyer.
	# --- LES ARMES ET LES OUTILS (à droite) ---
	accrocher("planche_outils", 7, 34)        # Les outils accrochés au mur...
	accrocher("outils_muraux", 6, 50, 1)      # ... des marteaux au-dessus du charbon.
	poser("ratelier_armes", 10, 3)            # Le chevalet d'épées et de haches, sous la caisse (dégagé du charbon)...
	poser("ratelier_lances", 9, 0)            # ... les lances,
	poser("grande_caisse", 10, 0)  # Encore une caisse de fer.
	poser("tonneaux", 0, 5)                   # Des tonneaux de charbon de bois.             # ... une caisse de fer.
	poser("table_outils", 8, 5)               # L'établi couvert d'outils.
	poser("ratelier_fers", 0, 7)              # Le râtelier de pinces et de fers à cheval.
	poser("ratelier_armes", 10, 7, 1)          # Un autre chevalet, près de la porte.
	poser("tonneau", 8, 7)                    # Un tonneau d'eau.
	poser("tache", 2, 5)                      # De la suie par terre.
	accrocher("epees_murales", 6, 40)         # Des épées finies, accrochées au mur.
	lumiere(3, 3, 90.0, Color(1.0, 0.5, 0.25), 0.7, true)   # La lueur du métal chaud sur l'enclume.
	# --- L'HABITANT ---
	var brunn := habitant("Brunn le forgeron", "gaspard", 5, 3, ["*Clang* *Clang*", "Le métal, c'est comme les gens : il faut le chauffer pour voir ce qu'il vaut."], Vector2i.DOWN, HorairesValcreux.BRUNN, "Forge")   # Pas là à midi ni le soir (il est à l'auberge).
	brunn.marchand = "brunn"                      # Il vend des outils : torches, couteau, hachette (donnees_boutiques.gd).
