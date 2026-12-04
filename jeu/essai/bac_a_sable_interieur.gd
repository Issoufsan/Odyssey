# bac_a_sable_interieur.gd : l'intérieur de TEST. Il contient un exemple de tout ce qu'on peut faire dedans :
# sortir avec E face à la porte, parler à quelqu'un DERRIÈRE un comptoir, regarder un objet (bibliothèque),
# dormir dans un lit (Oui / Non).

extends Interieur


func _init() -> void:
	nom_de_la_zone = "Intérieur de test"
	exterieur = false
	lumiere_interieure = Color(0.75, 0.68, 0.6)
	largeur = 10
	profondeur = 6
	hauteur_mur = 3
	porte = 4
	zone_dehors = "res://jeu/essai/bac_a_sable.tscn"
	case_dehors = Vector2i(6, 8)                         # Devant la maison de test.


func meubler() -> void:
	comptoir(1, 2, 3)                                    # Un comptoir (rangée 2), avec la marchande derrière (rangée 1).
	habitant("Marchande", "lena", 2, 1, ["Je suis derrière le comptoir : on me parle quand même !"])
	poser("placard", 7, 0, 1)                            # Une bibliothèque à regarder.
	textes = {"placard": "Des livres de test. L'un s'appelle « Comment écrire des tests »."}
	poser("lit", 8, 3, 2).action = "dormir"              # Un lit où l'on peut dormir.
	lumiere(5, 2, 140.0, Color(1.0, 0.8, 0.55), 0.8, true)
