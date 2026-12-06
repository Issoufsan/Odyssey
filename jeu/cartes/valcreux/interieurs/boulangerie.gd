# boulangerie.gd : l'intérieur de la boulangerie de Mère Odile.
# Ça sent le pain chaud : le grand four de briques, le comptoir couvert de miches, les sacs de farine.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Boulangerie de Mère Odile"  # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.62, 0.52, 0.42)  # Chaude et dorée (le four).
	largeur = 10                              # 10 cases de large...
	profondeur = 7                            # ... 7 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 4                                 # La porte.
	case_dehors = Vector2i(21, 16)            # Devant la boulangerie, dans Valcreux.
	style_mur = Vector2i(16, 26)              # Briques et poutres, lambris de bois en bas.
	style_bord = Vector2i(0, 7)               # Dessus des murs en bois.
	style_sol = Vector2i(21, 53)              # Dalles de pierre claire (on ne craint pas la farine).
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LE FOND : le four et le plan de travail ---
	poser("placard", 0, 0, 2)                 # Le vaisselier (plats et moules).
	cheminee(1, 0)                            # Le grand four à pain (2 cases), allumé.
	poser("four_fonte", 3, 0)                 # Un petit four de fonte, à côté.
	comptoir(5, 0, 5, {1: 5, 3: 6})           # Le plan de travail contre le mur (planche, boîte à pain).
	poser_sur("pain", 5, 0, Vector2(0, -26), 0)   # Des pains qui refroidissent dessus...
	poser_sur("pain", 7, 0, Vector2(0, -26), 4)  # Encore du pain, posé dessus.
	poser_sur("pain", 9, 0, Vector2(0, -26), 3)  # Encore du pain, posé dessus.
	accrocher("fenetre", 4, 34)               # Une fenêtre au-dessus du petit four.
	accrocher("sacs_suspendus", 6, 46)        # Des sacs pendus au-dessus du plan de travail.
	accrocher("horloge_murale", 8, 46)        # La petite horloge (on se lève tôt).
	# --- LE COMPTOIR DE VENTE ---
	comptoir(3, 3, 4)                         # Le comptoir où Mère Odile sert ses clients.
	poser_sur("pain", 3, 3, Vector2(0, -26), 1)   # Des miches...
	poser_sur("pain", 4, 3, Vector2(0, -26), 3)   # ... des pains...
	poser_sur("pain", 5, 3, Vector2(0, -26), 5)   # ... une tarte,
	poser_sur("bougie", 6, 3, Vector2(0, -24))    # ... et une bougie.
	# --- LES RÉSERVES (à gauche) ---
	poser("sacs", 0, 6)                       # Les sacs de farine...
	poser("sac", 0, 5, 1)                     # ... un sac de grain ouvert,
	poser("tonneau_debout", 1, 3)             # ... un tonneau.
	# --- LE COIN DES CLIENTS (à droite) ---
	poser("petite_table", 8, 4)               # Une petite table pour goûter...
	poser_sur("pain", 8, 4, Vector2(0, -16), 5)   # ... une tarte dessus,
	poser("chaise", 7, 4, 2)                  # ... deux chaises.
	poser("chaise", 9, 4, 3)  # Encore une chaise.
	poser("tapis_long", 3, 6, 0)              # Un tapis à l'entrée.
	poser("caisse", 9, 6)                     # Une caisse de farine, dans le coin.
	# --- L'HABITANTE ---
	var odile := habitant("Mère Odile", "lena", 4, 2, ["Bonjour, mon petit ! Le pain sort du four.", "Dis à Aldren que sa miche est prête, il l'oublie toujours."], Vector2i.DOWN, HorairesValcreux.ODILE, "Boulangerie")   # Là de 5 h à 6 h et de 7 h 30 à 20 h.
	odile.emotes_caractere.assign(["♪"])          # Elle chante en pétrissant (une note de temps en temps : voir pnj.gd).
	odile.intervalle_emotes = 18.0                # (Toutes les 18 secondes environ.)
	odile.marchand = "odile"                      # Elle vend pain et gâteaux (E, puis « Acheter / vendre » : donnees_boutiques.gd).
