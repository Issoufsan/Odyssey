# bac_a_sable_sauvegarde_donjon.gd : la CRYPTE D'ESSAI, une petite zone « DONJON » du bac à sable de la sauvegarde.
#   - zone.donjon = vrai : dans le menu pause, « Sauvegarder » est GRISÉ...
#   - ... sauf près de l'AUTEL (au fond à gauche, à 2 cases au plus) : là, on peut sauvegarder (ou prier).
#   - un coffre, et la porte du bas qui ramène au bac à sable.
# C'est une pièce construite comme un intérieur (interieur.gd), en pierre sombre.

extends Interieur   # Une pièce fermée (la base est dans interieur.gd).

const CHEMIN := "res://jeu/essai/bac_a_sable_sauvegarde_donjon.tscn"   # Cette carte.
const CASE_AUTEL := Vector2i(1, 0)                 # L'autel, au fond à gauche (coordonnées de la pièce).

var autel: Autel                                   # L'autel (pour les tests).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Crypte d'essai (donjon)"     # Le nom affiché en entrant.
	donjon = true                                  # UN DONJON : sauvegarde seulement près de l'autel.
	exterieur = false                              # Dedans : lumière fixe...
	lumiere_interieure = Color(0.3, 0.3, 0.4)      # ... sombre et froide.
	largeur = 11                                   # 11 cases de large...
	profondeur = 7                                 # ... 7 de profondeur.
	hauteur_mur = 3                                # Un haut mur de pierre.
	porte = 5                                      # La porte, au milieu du bas.
	zone_dehors = "res://jeu/essai/bac_a_sable_sauvegarde.tscn"   # La porte ramène au bac à sable...
	case_dehors = Vector2i(28, 11)                 # ... devant l'entrée de la crypte.
	style_mur = Vector2i(32, 20)                   # Pierre claire avec des arcs (comme la chapelle).
	style_bord = Vector2i(0, 17)                   # Dessus des murs en pierre.
	style_sol = Vector2i(12, 55)                   # Dalles de pierre grise.
	motif_sol = Vector2i(2, 2)                     # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	autel = Autel.poser_autel(self, ici(CASE_AUTEL.x, CASE_AUTEL.y))   # L'AUTEL, au fond à gauche.
	poser("candelabre", 4, 0)                      # Deux chandeliers au fond...
	poser("candelabre", 8, 0)                      # ... (la seule lumière, avec l'autel).
	Rangement.poser_coffre(self, ici(9, 1), "coffre_crypte", [["potion_soin", 1], ["pieces", 20]], "Coffre de la crypte")   # Un coffre.
	lumiere(4, 0, 80.0, Color(1.0, 0.75, 0.45), 0.6, true, Vector2(0, -24))   # La lueur des chandeliers.
	lumiere(8, 0, 80.0, Color(1.0, 0.75, 0.45), 0.6, true, Vector2(0, -24))
