# auberge.gd : l'intérieur de l'auberge « La Lanterne Basse », le cœur du village.
# Une grande salle : le comptoir et ses tonneaux, la cheminée, des tables et des bancs,
# des bougies partout, et deux portes au fond vers les chambres.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Auberge « La Lanterne Basse »"  # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.52, 0.44, 0.38)  # Pénombre de taverne : les bougies font le reste.
	largeur = 16                              # 16 cases de large...
	profondeur = 8                            # ... 8 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 8                                 # La porte, au milieu.
	case_dehors = Vector2i(34, 19)            # Devant l'auberge, dans Valcreux.
	style_mur = Vector2i(20, 29)              # Pierre et poutres, lambris de bois en bas.
	style_bord = Vector2i(8, 7)               # Dessus des murs en bois sombre.
	style_sol = Vector2i(4, 43)               # Plancher sombre et usé.
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LE COMPTOIR (à gauche) ---
	poser("tonneaux_couches", 0, 0)           # Les tonneaux de bière contre le mur...
	poser("placard", 2, 0, 2)                 # ... le vaisselier (chopes et assiettes),
	poser("tonneau_debout", 3, 0)             # ... un tonneau,
	poser("placard", 4, 0, 3)                 # ... un meuble à tiroirs.
	comptoir(1, 3, 5)                         # Le comptoir (5 cases) ; on passe derrière par la gauche.
	poser_sur("bouteilles", 1, 3, Vector2(0, -26))  # Des bouteilles...
	poser_sur("bougie_animee", 3, 3, Vector2(0, -26))      # ... une bougie,
	poser_sur("bouteilles", 5, 3, Vector2(0, -26), 1)  # ... une bouteille.
	lumiere(3, 1, 120.0, Color(1.0, 0.78, 0.45), 0.8)   # Une lanterne pendue au-dessus du comptoir.
	poser("tabouret", 2, 4)                   # Les tabourets devant le comptoir.
	poser("tabouret", 4, 4, 1)  # Encore un tabouret.
	accrocher("sacs_suspendus", 1, 44)        # Des jambons et des sacs pendus...
	accrocher("horloge_murale", 3, 46)        # ... la petite horloge.
	# --- LE FOND : les portes des chambres ---
	accrocher("porte_close", 6, 0)            # Porte vers les chambres...
	accrocher("fenetre", 8, 34)               # (une fenêtre)
	accrocher("porte_close", 15, 0, 1)        # ... et vers la réserve.
	# --- LA CHEMINÉE ---
	cheminee(11, 0)                           # La cheminée allumée.
	accrocher("epees_murales", 10, 40, 1)     # Une vieille hache au mur, souvenir d'un client.
	accrocher("bouclier", 13, 40)             # Et un bouclier.
	poser("tapis", 11, 2, 1)                  # Le tapis devant le feu...
	poser("chaise", 10, 2, 2)                 # ... deux chaises tournées vers le feu.
	poser("chaise", 13, 2, 3)  # Encore une chaise.
	poser("bois_de_chauffage", 14, 0)         # Les bûches.
	# --- LES TABLES ---
	poser("table_ronde", 7, 4)                # Table ronde (près du comptoir)...
	poser_sur("bougie_animee", 7, 4, Vector2(16, -30))  # Encore une bougie, posée dessus.
	poser("chaise", 6, 4, 2)                  # ... ses chaises.
	poser("chaise", 9, 4, 3)  # Encore une chaise.
	poser("table_longue", 11, 6)              # La longue table des habitués...
	poser_sur("bougie_animee", 12, 6, Vector2(0, -22))  # Encore une bougie, posée dessus.
	poser_sur("pain", 11, 6, Vector2(8, -22), 2)  # Encore du pain, posé dessus.
	poser_sur("bouteilles", 13, 6, Vector2(-4, -22))  # Encore des bouteilles, posées dessus.
	poser("banc_long", 11, 5)                 # ... un banc derrière,
	poser("banc_long", 11, 7)                 # ... un banc devant.
	poser("table_ronde", 2, 7)                # Une table dans le coin, près de la porte...
	poser_sur("bougie_animee", 2, 7, Vector2(16, -30))  # Encore une bougie, posée dessus.
	poser("chaise", 1, 7, 2)                  # ... ses chaises.
	poser("chaise", 4, 7, 3)  # Encore une chaise.
	# --- LES COINS ---
	poser("tonneaux", 14, 3)                  # Des tonneaux entassés...
	poser("candelabre", 15, 6)                # ... un grand chandelier,
	poser("tonneau_debout", 0, 5)             # ... et un tonneau près du comptoir.
	poser("tapis_long", 7, 7, 1)              # Le tapis de l'entrée.
	poser("tache", 5, 6)                      # (de la bière renversée)
	# --- L'HABITANT ---
	var hugo := habitant("Hugo l'aubergiste", "homme", 3, 2, ["Bienvenue à la Lanterne Basse !", "Les voyageurs disent que la route de Hautegarde n'est plus sûre. Des gobelins, paraît-il."], Vector2i.DOWN, HorairesValcreux.HUGO, "Auberge")   # Là de 7 h à 23 h 30.
	hugo.repliques_soir.assign(["Le soir, c'est l'heure des histoires ! Assieds-toi près du feu.", "Pas de cidre pour toi, petit. Un lait chaud, à la rigueur."])   # Le soir, il dit autre chose.
	# --- LES CLIENTS (seulement aux heures où leur emploi du temps les met à l'auberge : voir horaires_valcreux.gd) ---
	var bram := habitant("Bram", "bram", 8, 5, ["Tiens, le petit d'Aldren ! Tu viens écouter les histoires ?"], Vector2i.UP, HorairesValcreux.BRAM, "Auberge")   # Le soir (18 h - 21 h).
	bram.repliques_soir.assign(["Une bonne soupe après les moutons, rien de tel !", "Il se fait tard, petit. Aldren doit t'attendre."])
	var roland := habitant("Roland", "roland", 12, 3, ["Hmpf."], Vector2i.UP, HorairesValcreux.ROLAND, "Auberge")   # Le soir (18 h 30 - 21 h), près du feu.
	roland.repliques_soir.assign(["Il se fait tard, petit. Ce n'est pas un endroit pour toi.", "De mon temps, les jeunes étaient couchés à cette heure-ci. Hmpf."])
	habitant("Brunn le forgeron", "gaspard", 14, 5, ["Rien de tel qu'un ragoût après une matinée à l'enclume.", "Le métal, c'est comme les gens : il faut le chauffer pour voir ce qu'il vaut."], Vector2i.LEFT, HorairesValcreux.BRUNN, "Auberge")   # À midi et le soir (19 h - 21 h).
