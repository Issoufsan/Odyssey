# moulin.gd : l'intérieur du moulin à eau de Bertrand (zone « Champs et moulin »).
# Une salle de pierre pleine de farine : les meules au milieu, la trémie où attend le grain,
# des sacs de farine partout (pour la boulangerie de Mère Odile), des outils, une petite table pour la pause.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Moulin de Bertrand"     # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.60, 0.55, 0.48)  # Une lumière poussiéreuse (la farine vole partout).
	largeur = 11                              # 11 cases de large...
	profondeur = 7                            # ... 7 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 2                                 # La porte (comme dehors : 3e case du mur).
	case_dehors = Vector2i(15, 11)            # Devant le moulin, dans les champs.
	zone_dehors = "res://jeu/cartes/valcreux/champs.tscn"   # La porte ramène aux champs (pas à Valcreux).
	style_mur = Vector2i(0, 29)               # Gros blocs de pierre grise (comme la forge).
	style_bord = Vector2i(0, 7)               # Dessus des murs en bois clair.
	style_sol = Vector2i(4, 37)               # Vieux plancher cloué.
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LES MEULES (au milieu) : le cœur du moulin ---
	poser("grande_caisse", 5, 0)              # La trémie : le grain y attend son tour...
	poser("meule_pierre", 4, 2)               # ... les deux meules de pierre, en dessous,
	poser("meule_pierre", 5, 2)  # (la deuxième meule)
	poser("meule_a_aiguiser", 6, 2)           # ... la meule à aiguiser les outils,
	poser("sac", 4, 1, 1)                     # ... un sac de grain ouvert,
	poser("seau", 6, 1)                       # ... et un seau de farine.
	lumiere(5, 2, 110.0, Color(1.0, 0.82, 0.55), 0.9)   # Une lanterne pendue au-dessus des meules.
	# --- LES SACS DE FARINE (à gauche) ---
	poser("sacs", 0, 0)                       # Des piles de sacs contre le mur...
	poser("sacs", 0, 2, 1)                    # ... d'autres sacs, ouverts,
	poser("sac", 2, 0)                        # ... un sac tout seul,
	poser("sac", 0, 5, 1)                     # Un sac de grain ouvert près de la porte...
	poser("sac", 1, 5)                        # ... et un sac fermé à côté.
	accrocher("fenetre", 2, 30)               # Une fenêtre : on voit la roue tourner dehors.
	accrocher("cordes", 0, 40)                # Des cordes pour hisser les sacs.
	# --- LE FOND À DROITE : les outils et les réserves ---
	accrocher("planche_outils", 8, 34)        # Les outils du meunier, accrochés au mur...
	accrocher("sacs_suspendus", 7, 44)        # ... des sacs vides qui pendent,
	accrocher("horloge_murale", 10, 46)       # ... la petite horloge (Bertrand livre à l'heure !).
	poser("tonneaux", 9, 0)                   # Des tonneaux (de l'eau, du cidre).
	poser("tonneau_debout", 8, 0)             # Encore un tonneau.
	# --- LA TABLE (à droite) : la pause de Bertrand ---
	poser("table_ronde", 8, 4)                # La petite table ronde (2 x 2)...
	poser_sur("bougie_animee", 8, 4, Vector2(16, -30))   # ... une bougie,
	poser_sur("pain", 9, 4, Vector2(-8, -28), 1)  # ... une miche de Mère Odile, faite avec SA farine.
	poser("chaise", 7, 4, 2)                  # ... une chaise.
	poser("candelabre", 10, 6)                # Un grand chandelier dans le coin.
	poser("coffre_bois", 10, 2)               # Le coffre de Bertrand.
	# --- PAR TERRE ---
	poser("tache", 3, 4)                      # De la farine renversée...
	poser("tache", 6, 5)                      # ... encore de la farine.
	poser("tapis_long", 1, 6, 0)              # Le paillasson de l'entrée.
	# --- CE QU'ON LIT EN REGARDANT ---
	textes = {
		"meule_pierre": "Les meules de pierre. Elles écrasent le grain en une farine fine et blanche. Elles tournent grâce à la roue, dehors.",
		"meule_a_aiguiser": "Une meule pour aiguiser les faucilles. Les moissons approchent.",
		"grande_caisse": "La trémie. Le blé des Gaudin y attend son tour.",
		"sacs": "Des sacs de farine, marqués d'un « O » : ils partent chez Mère Odile, à la boulangerie.",
		"sac": "Du grain doré, tout juste battu.",
		"fenetre": "Par la fenêtre, on voit la grande roue tourner dans l'eau de l'étang.",
		"coffre_bois": "Le coffre de Bertrand. Il est fermé, et couvert de farine.",
		"tonneaux": "Du cidre des Gaudin. Bertrand l'échange contre de la farine.",
	}
	# --- L'HABITANT ---
	habitant("Bertrand", "gaspard", 5, 4, ["Ho ho ! Bienvenue au moulin, petit ! Attention, tu vas ressortir tout blanc de farine.", "Toute la farine de Mère Odile vient d'ici. Sans ma roue, pas de pain à Valcreux !", "Ma Pia traîne encore au lavoir, je parie. Elle pose des questions sur le ciel toute la journée..."])
