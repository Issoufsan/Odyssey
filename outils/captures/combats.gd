# combats.gd : photographie l'écran de combat dans chaque DÉCOR (prairie, forêt, marais, crypte) et chaque PLACEMENT
# (face à face, en groupe), pour le site des choix.
# Lancer : godot --path . res://outils/captures/combats.tscn   → captures/combat_bandeau/*.png
extends Node

const DOSSIER := "res://captures/menus_combat/"                   # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
const TAILLES_ECRAN := [Vector2i(640, 360), Vector2i(640, 400), Vector2i(768, 432)]   # Les 3 résolutions vérifiées.
const TAILLES_TEXTE := ["normal", "tres_grand"]                     # Les 2 tailles de texte vérifiées.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	var taille_avant: String = Reglages.taille_menus
	var fenetre := get_window()
	var fenetre_avant := fenetre.size
	for res in TAILLES_ECRAN:
		fenetre.size = res
		await get_tree().process_frame
		for txt in TAILLES_TEXTE:
			Reglages.taille_menus = txt                             # (Sans enregistrer dans user://reglages.cfg.)
			for mode in ["combat", "victoire"]:
				var equipe: Array[Combattant] = [Progression.combattant(), DonneesCompagnons.creer("Lysa", 40), DonneesCompagnons.creer("Sept", 35)]
				var adversaires: Array[Combattant] = [Combattant.ennemi("loup"), Combattant.ennemi("gobelin"), Combattant.ennemi("squelette")]
				var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
				e.rapide = true
				e.preparer(equipe, adversaires, {"decor": "prairie", "placement": "face_a_face"}, HEROS)
				add_child(e)
				e._montrer_equipe(equipe[0])                            # Comme au vrai début d'un tour : grande fiche pour lui, petites lignes pour les autres.
				e.actif = equipe[0]
				e.maj_ordre_des_tours()
				if mode == "combat":
					e._menu_attaques(equipe[0], "Sorts")
				else:
					e.xp_gagnee = 48
					e.pieces_gagnees = 24
					e.objets_gagnes = {"potion_soin": 2, "pain": 1, "pomme": 1, "potion_mana": 1}
					e.progres = [
						{"qui": "", "niveau_avant": 2, "xp_avant": 40, "niveau": 3, "xp": 18},
						{"qui": "Lysa", "niveau_avant": 2, "xp_avant": 25, "niveau": 3, "xp": 10},
						{"qui": "Sept", "niveau_avant": 2, "xp_avant": 15, "niveau": 3, "xp": 5},
					]
					e._message("Victoire !")
					e._panneau_victoire()
				for i in 10:
					await get_tree().process_frame
				var nom := "%s_%dx%d_%s.png" % [mode, res.x, res.y, txt]
				get_viewport().get_texture().get_image().save_png(DOSSIER + nom)
				e.queue_free()
				await get_tree().process_frame
	fenetre.size = fenetre_avant
	Reglages.taille_menus = taille_avant
	get_tree().quit()
