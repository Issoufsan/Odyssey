# cabane_ysolde.gd : l'intérieur de la cabane de la mère Ysolde, l'herboriste de la Lisière (grand-mère de Sana).
# Une petite pièce sombre qui sent les herbes : des bouquets qui sèchent au mur, la marmite (le « chaudron »)
# dans la cheminée, une table d'herboriste avec son alambic, des fioles partout, des bocaux sur les étagères.

extends Interieur  # Un intérieur (la base est dans interieur.gd).

const LISIERE := preload("res://jeu/cartes/valcreux/lisiere.gd")   # La Lisière (ses souvenirs et ses petites classes).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Cabane de la mère Ysolde"   # Le nom affiché en entrant.
	exterieur = false                             # Dedans : lumière fixe.
	lumiere_interieure = Color(0.46, 0.44, 0.36)  # Une pénombre verdâtre : le feu et la coupelle éclairent.
	largeur = 10                                  # 10 cases de large...
	profondeur = 6                                # ... 6 de profondeur.
	hauteur_mur = 3                               # Un mur de 3 cases de haut.
	porte = 5                                     # La porte, au milieu du mur du bas.
	zone_dehors = "res://jeu/cartes/valcreux/lisiere.tscn"   # La porte ramène dans la Lisière...
	case_dehors = Vector2i(6, 18)                 # ... devant la cabane.
	style_mur = Vector2i(24, 20)                  # Mur de plâtre et de colombages.
	style_bord = Vector2i(8, 7)                   # Dessus des murs en bois sombre.
	style_sol = Vector2i(4, 37)                   # Vieux plancher.
	motif_sol = Vector2i(2, 2)                    # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LA CHEMINÉE ET LE CHAUDRON (à gauche) ---
	cheminee(0, 0)                                # La cheminée allumée (2 cases)...
	poser_sur("marmite", 0, 0, Vector2(16, -18)).texte_perso = "La marmite d'Ysolde bouillonne. Une odeur de menthe et de terre mouillée. Mieux vaut ne pas goûter."  # ... la marmite pendue au-dessus du feu.
	accrocher("herbes_sechees", 2, 44, 0)         # Des bouquets d'herbes qui sèchent près du feu...
	accrocher("herbes_sechees", 2, 20, 1)         # (un deuxième, plus bas)
	accrocher("herbes_sechees", 3, 44, 2, 6)      # (et un troisième)
	accrocher("carte_murale", 3, 20, 0, 4)        # ... ses recettes épinglées au mur,
	poser("bois_de_chauffage", 2, 0)              # ... et les bûches prêtes.
	# --- LA TABLE D'HERBORISTE (au fond, au milieu) ---
	poser("alambic", 4, 0)                        # La table et son alambic (2 cases).
	accrocher("fenetre", 6, 30)                   # Une petite fenêtre, à côté de la table.
	# --- LES ÉTAGÈRES (à droite) ---
	poser("placard", 7, 0, 0)                     # Des étagères de bocaux...
	Rangement.poser_bibliotheque(self, ici(8, 0), "bibliotheque", [["herbier_ysolde", 1], ["remedes_ysolde", 1], ["sauge", 3]], "Les livres d'Ysolde")   # ... et de vieux livres (« [E] Fouiller »).
	accrocher("sacs_suspendus", 9, 40)            # Des sacs d'herbes pendus.
	poser("lit", 9, 2, 1)                         # Le lit d'Ysolde, dans le coin.
	# --- LA TABLE DU MILIEU (fioles, mortier) ---
	poser("table_ronde", 4, 3)                    # La table ronde (2 x 2)...
	poser_sur("fioles", 4, 3, Vector2(10, -30), 0)   # ... des fioles vertes et bleues,
	poser_sur("mortier", 5, 3, Vector2(-6, -30))  # ... le mortier et son pilon,
	poser_sur("fioles", 5, 3, Vector2(-2, -40), 1)   # ... un sac d'herbes et des bocaux.
	poser("chaise", 6, 3, 3)                      # Sa chaise.
	poser("petite_table", 1, 3)                   # Une petite table ronde (complète)...
	poser_sur("bougie_animee", 1, 3, Vector2(0, -18))   # ... avec une bougie allumée.
	# --- LE BAS DE LA PIÈCE ---
	poser("tonneau_debout", 0, 5)                 # Un tonneau d'eau de pluie...
	poser("sacs", 1, 5, 1)                        # ... des sacs de racines,
	poser("panier_laine", 8, 5, 2)                # ... un panier (de champignons, cette fois),
	poser("coffre_bois", 9, 5)                    # ... un coffre,
	poser("tapis_long", 4, 5, 1)                  # ... et un tapis vert à l'entrée.
	# --- CE QU'ON LIT EN REGARDANT ---
	textes = {
		"placard": "Des bocaux étiquetés d'une écriture penchée : « racine de lune », « mousse de Sylve », « ne pas ouvrir ».",
		"alambic": "L'alambic d'Ysolde. Un liquide vert pâle goutte lentement dans une fiole.",
		"fioles": "Des fioles de toutes les couleurs. Une étiquette dit : « Pour Sana — contre la toux ».",
		"mortier": "Un mortier plein de feuilles écrasées. Ça pique le nez.",
		"herbes_sechees": "Des bouquets d'herbes qui sèchent, la tête en bas : sauge, thym, et d'autres que tu ne connais pas.",
		"carte_murale": "Des recettes d'une écriture penchée. L'une dit : « Racine de lune : JAMAIS après le coucher du soleil ».",
		"sacs_suspendus": "Des gourdes et des sacs de graines, pendus loin des souris. « L'eau qui vient du Bois soigne mieux », dit Ysolde.",
		"petite_table": "Une bougie où brûlent des herbes. La fumée sent la forêt après la pluie.",
		"bougie_animee": "Une bougie où brûlent des herbes. La fumée sent la forêt après la pluie.",
		"panier_laine": "Un panier de champignons de la Lisière. Certains brillent un peu dans l'ombre.",
		"lit": "Le lit d'Ysolde, sous un édredon rapiécé.",
	}
	# --- L'HABITANTE : la mère Ysolde (petit détail vivant n° 2 : le cercle de champignons de la clairière) ---
	var ysolde := LISIERE.PnjSouvenir.new()       # Une habitante qui se souvient...
	ysolde.name = "Ysolde"
	ysolde.nom_affiche = "Mère Ysolde"
	ysolde.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/ysolde/standard"
	ysolde.se_promene = false                     # Elle reste à sa table.
	ysolde.regard = Vector2i.DOWN
	ysolde.repliques.assign([
		"Entre, entre... et ne touche à rien qui fume.",
		"Je suis Ysolde. Ma petite Sana t'a parlé de moi, je parie.",
		"Retiens bien ça : n'entre jamais dans le Bois la nuit. Les racines bougent, là-bas. Je les ai vues.",
		"Sylve dort sous ces arbres, mon petit. Et ce qui dort finit toujours par se réveiller.",
		"Si tu passes par le vieux gué, au nord du ruisseau, dis-moi si les champignons ont refait leur cercle.",
	])
	ysolde.cle = "cercle"                         # Quand le héros a vu le cercle de champignons...
	ysolde.repliques_apres = [                    # ... elle dit autre chose.
		"Le cercle est complet ? ... Alors Sylve veille encore sur la clairière.",
		"Garde ça pour toi. Les gens du village n'aiment pas qu'on parle de ces choses-là.",
	]
	ysolde.memoire = LISIERE.souvenirs            # Les souvenirs de la Lisière.
	ysolde.emotes_nuit.assign(["💧"])             # La nuit, elle s'inquiète (« les racines bougent, là-bas ») : une goutte de sueur.
	ysolde.intervalle_emotes = 16.0               # (Toutes les 16 secondes environ, la nuit.)
	ysolde.zone = self
	ysolde.position = Vector2(ici(3, 2)) * 32     # Entre la cheminée et sa table.
	add_child(ysolde)
