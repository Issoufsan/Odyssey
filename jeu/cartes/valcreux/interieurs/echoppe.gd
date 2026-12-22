# echoppe.gd : l'intérieur de l'échoppe de Tessa (la marchande du village).
# Une petite boutique pleine à craquer : le comptoir, les étagères, les tissus, les caisses et les paniers.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Échoppe de Tessa"       # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.58, 0.50, 0.43)  # Chaude, un peu sombre.
	largeur = 10                              # 10 cases de large...
	profondeur = 7                            # ... 7 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 4                                 # La porte.
	case_dehors = Vector2i(23, 32)            # Devant l'échoppe, dans Valcreux.
	style_mur = Vector2i(24, 26)              # Briques et poutres, lambris de bois en bas.
	style_bord = Vector2i(0, 7)               # Dessus des murs en bois.
	style_sol = Vector2i(6, 38)               # Plancher de planches.
	motif_sol = Vector2i(2, 1)                # (motif de 2 x 1 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LES ÉTAGÈRES DU FOND ---
	poser("placard", 0, 0, 1)                 # Livres...
	poser("placard", 1, 0, 2)                 # ... vaisselle,
	poser("placard", 2, 0, 3)                 # ... tiroirs,
	accrocher("fenetre", 4, 34)               # (une fenêtre)
	poser("tissus", 6, 0)                     # ... rouleaux de tissu,
	poser("tissus", 7, 0)  # Encore des tissus.
	poser("placard", 8, 0)                    # ... un placard,
	poser("grande_caisse", 9, 0)              # ... une haute caisse.
	accrocher("horloge_murale", 3, 46)        # La petite horloge.
	accrocher("cordes", 5, 34)                # Des cordes à vendre.
	# --- LE COMPTOIR ---
	comptoir(2, 3, 5)                         # Le comptoir de Tessa.
	poser_sur("bouteilles", 2, 3, Vector2(0, -26))     # Des fioles...
	poser_sur("panier_laine", 3, 3, Vector2(0, -24))   # ... un panier de laine,
	poser_sur("bougie", 5, 3, Vector2(0, -26))         # ... une bougie,
	poser_sur("bouteilles", 6, 3, Vector2(0, -26), 1)  # ... une bouteille.
	# --- LES MARCHANDISES ---
	poser("caisse_legumes", 0, 6, 3)          # Des légumes...
	poser("caisse_legumes", 1, 6, 1)  # Encore des légumes.
	poser("sacs", 0, 3)                       # ... des sacs,
	poser("caisse", 8, 6)                     # Une caisse dans le coin...
	poser("coffre", 9, 6)                     # ... et un coffre à côté.
	poser("tonneau", 9, 3)                    # ... un tonneau,
	poser("panier_laine", 8, 3, 1)            # ... des paniers de pelotes,
	poser("panier_laine", 7, 6, 2)  # Encore un panier de laine.
	poser("rouet", 9, 1)                      # ... et le rouet de Tessa.
	poser("seau", 2, 6)                       # Un seau.
	poser("tapis_long", 3, 6, 2)              # Le tapis de l'entrée.
	lumiere(7, 2, 110.0, Color(1.0, 0.8, 0.5), 0.6, true)   # Une lanterne pendue au plafond.
	# --- L'HABITANTE ---
	var tessa := habitant("Tessa", "sana", 4, 2, ["Bonjour ! Tissus, laine, poteries... Jette un œil à mon étal !", "Tu trouveras ici de tout pour la route."], Vector2i.DOWN, HorairesValcreux.TESSA, "Echoppe")   # Là de 8 h à 20 h.
	tessa.marchand = "tessa"                  # Elle vend des objets de tous les jours (E, puis « Acheter / vendre » : donnees_boutiques.gd).
