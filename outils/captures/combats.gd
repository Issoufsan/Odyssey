# combats.gd : photographie l'écran de combat dans chaque DÉCOR (prairie, forêt, marais, crypte) et chaque PLACEMENT
# (face à face, en groupe), pour le site des choix.
# Lancer : godot --path . res://outils/captures/combats.tscn   → captures/combat_bandeau/*.png
extends Node

const DOSSIER := "res://captures/combat_bandeau/"                   # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
# [nom de la photo, décor, placement, ennemis, menu ouvert ("types", "Arme", "Sorts", "visee", "frappe", "victoire" ou "" = message), taille du texte]
const PHOTOS := [
	["prairie_face", "prairie", "face_a_face", ["loup"], "types"],
	["prairie_attaques", "prairie", "face_a_face", ["gobelin"], "Arme"],
	["prairie_message", "prairie", "face_a_face", ["slime"], ""],
	["foret_visee", "foret", "face_a_face", ["loup", "gobelin", "squelette"], "visee"],
	["foret_groupe", "foret", "groupe", ["loup", "loup", "loup"], "types"],
	["marais_face", "marais", "face_a_face", ["sanglier", "araignee", "chauve_souris"], "Sorts"],
	["crypte_face", "crypte", "face_a_face", ["squelette"], "Sorts"],
	["prairie_frappe", "prairie", "face_a_face", ["loup"], "frappe"],
	["prairie_victoire", "prairie", "face_a_face", ["loup"], "victoire"],
	["texte_tres_grand", "prairie", "face_a_face", ["loup"], "Sorts", "tres_grand"],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	var taille_avant: String = Reglages.taille_menus
	for p in PHOTOS:
		Reglages.taille_menus = p[5] if p.size() > 5 else "normal"           # (Sans l'enregistrer.)
		var equipe: Array[Combattant] = [Progression.combattant()]          # Le héros...
		var adversaires: Array[Combattant] = []
		for id in p[3]:                                                      # ... contre ses ennemis.
			adversaires.append(Combattant.ennemi(id))
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.rapide = true                                                      # (pas d'attente ni de musique)
		e.preparer(equipe, adversaires, {"decor": p[1], "placement": p[2]}, HEROS)
		add_child(e)
		e.actif = equipe[0]                                                  # C'est au héros de jouer...
		e.maj_ordre_des_tours()
		match p[4]:                                                          # ... et voilà le menu voulu.
			"":
				e._message("Un slime apparaît !")
			"types":
				e._menu_principal(equipe[0])
			"visee":
				e._menu_attaques(equipe[0], "Sorts")
				e._valider_case()
			"frappe":                                                        # Le héros devant sa cible, à l'image du coup.
				var v: CombattantVisuel = e.visuels[equipe[0]]
				v.set_process(false)
				v.position = e.position_d_attaque(v, e.visuels[adversaires[0]])
				v.jouer("attaque", false)
				v.montrer_image(v.image_du_coup())
				e._message("Héros : Coup d'épée !")
				e.fiches[adversaires[0]].maj_effets({"poison": 2})
			"victoire":
				e.xp_gagnee = 32
				e.pieces_gagnees = 11
				e._message("Victoire !")
				e._panneau_victoire()
			_:
				e._menu_attaques(equipe[0], p[4])
		for i in 15:                                                         # Le temps que tout s'affiche.
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(DOSSIER + p[0] + ".png")
		e.queue_free()
		await get_tree().process_frame
	Reglages.taille_menus = taille_avant
	get_tree().quit()
