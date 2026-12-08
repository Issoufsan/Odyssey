# chapelle.gd : l'intérieur de la Chapelle de l'Aube.
# Un lieu calme et un peu sombre : les bancs face à l'autel, les grands vitraux,
# les chandeliers allumés, l'orgue. La lumière colorée des vitraux tombe sur la pierre.

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Chapelle de l'Aube"     # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.33, 0.32, 0.41)  # Pénombre froide et solennelle.
	largeur = 13                              # 13 cases de large (allées latérales dégagées)...
	profondeur = 7                            # ... 7 de profondeur (avant 10 : l'autel était hors de l'écran en entrant).
	hauteur_mur = 3                           # Un haut mur de pierre.
	porte = 6                                 # La porte, au bout de l'allée centrale.
	case_dehors = Vector2i(40, 15)            # Devant la chapelle, dans Valcreux.
	style_mur = Vector2i(32, 20)              # Pierre claire avec des arcs, boiseries en bas.
	style_bord = Vector2i(0, 17)              # Dessus des murs en pierre claire.
	style_sol = Vector2i(12, 55)              # Dalles de pierre grise.
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LE CHŒUR (au fond) ---
	poser("tapis_rouge", 5, 2)                # Le grand tapis rouge devant l'autel.
	poser("table_longue", 5, 1)               # L'autel (3 cases)...
	poser_sur("bougie_animee", 5, 1, Vector2(6, -22))   # ... deux bougies,
	poser_sur("bougie_animee", 7, 1, Vector2(-6, -22))  # Encore une bougie, posée dessus.
	poser_sur("bouteilles", 6, 1, Vector2(0, -22), 1)  # ... la fiole d'huile sainte.
	poser("candelabre", 4, 0)                 # Un chandelier de chaque côté.
	poser("candelabre", 8, 0)                 # Encore un chandelier.
	accrocher("vitrail", 1, 20)               # Les vitraux...
	accrocher("vitrail", 6, 22)               # Encore un vitrail, au mur.
	accrocher("vitrail", 11, 20)              # Encore un vitrail, au mur.
	poser("orgue", 0, 1)                      # L'orgue, à gauche.
	poser("placard", 12, 0, 1)                # ... et ses livres.
	# La lumière colorée des vitraux (bleue et dorée).
	lumiere(1, 0, 90.0, Color(0.55, 0.65, 1.0), 0.45, false, Vector2(0, -8))  # Une lumière colorée (vitrail).
	lumiere(6, 1, 110.0, Color(1.0, 0.85, 0.55), 0.45, false, Vector2(0, -8))  # Une lumière colorée (vitrail).
	lumiere(11, 0, 90.0, Color(0.75, 0.55, 1.0), 0.45, false, Vector2(0, -8))  # Une lumière colorée (vitrail).
	# --- LES BANCS (de chaque côté de l'allée) ---
	for y in [3, 5]:                          # Deux rangées (avec des allées entre elles)...
		poser("banc_eglise", 2, y)            # ... à gauche,
		poser("banc_eglise", 8, y)            # ... à droite.
	poser("candelabre", 0, 6)                 # Un chandelier près de la porte...
	Autel.poser_autel(self, ici(12, 6))       # ... et, de l'autre côté (dégagé du banc), la statue d'ange : l'AUTEL où l'on prie (soin + sauvegarde + point de retour).
	# --- L'HABITANT ---
	habitant("Frère Anselme", "roland", 10, 1, ["Que l'Aube te garde, mon enfant.", "On dit que les Primordiaux veillaient sur nous, autrefois. Je prie pour qu'ils reviennent."], Vector2i.DOWN, HorairesValcreux.ANSELME, "Chapelle")   # Pas là pendant qu'il est au cimetière, ni la nuit.
