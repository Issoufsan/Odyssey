# maquette_objets.gd : l'IMAGE demandée pour les objets en combat (#42) : liste à gauche, bénéfices au milieu, détails à droite.
# Ce n'est PAS dans le jeu : on dessine par-dessus le vrai écran de combat, pour choisir avant de coder.
# Lancer : godot --path . res://outils/captures/maquette_objets.tscn   → outils/choix_site/images/nouveau/objets_combat_*.png
extends Node

const DOSSIER := "res://outils/choix_site/images/nouveau/"                # Les images du site des choix.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
const PV := 25                                                            # La vie du héros sur l'image...
const PV_MAX := 60                                                        # ... et son maximum.
# [nom de l'image, objets (identifiant, nombre), touches affichées]
const IMAGES := [
	["A", [["potion_soin", 3]]],
	["B", [["potion_soin", 3], ["gateau", 2], ["pain", 4], ["pomme", 6]]],
	["vide", [["potion_soin", 0]]],
]


func _ready() -> void:
	for image in IMAGES:
		var heros := Progression.combattant()                             # Le héros, blessé (pour voir ce que l'objet rend).
		heros.pv_max = PV_MAX
		heros.pv = PV
		var equipe: Array[Combattant] = [heros]
		var ennemis: Array[Combattant] = [Combattant.ennemi("loup")]
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.rapide = true                                                   # (Pas d'attente ni de musique.)
		e.preparer(equipe, ennemis, {"decor": "prairie", "placement": "face_a_face"}, HEROS)
		add_child(e)
		e.actif = heros
		e.maj_ordre_des_tours()
		_dessiner(e.bandeau, image[1])
		for i in 15:                                                      # Le temps que tout s'affiche.
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(DOSSIER + "objets_combat_%s.png" % image[0])
		e.queue_free()
		await get_tree().process_frame
	get_tree().quit()


# Dessine les 3 parties du bandeau pour cette liste d'objets (le premier est choisi).
func _dessiner(b: BandeauCombat, objets: Array) -> void:
	var fiche := CatalogueObjets.fiche(objets[0][0])                      # L'objet choisi...
	var reste: int = objets[0][1]                                         # ... et combien il en reste.
	b.montrer_detail(fiche["nom"], str(fiche["description"]) if reste > 0 else "Tu n'en as plus. Ysolde en prépare.")
	b.touches.text = "Z S : choisir · E : utiliser\nA ou Tab : retour" if reste > 0 else "A ou Tab : retour"
	for i in objets.size():                                               # À GAUCHE : la liste des objets.
		var f := CatalogueObjets.fiche(objets[i][0])
		var ligne := b._case("attaque", f["nom"], Rect2(8, 8 + 23 * i, 206, 21), "", BandeauCombat.OR, BandeauCombat.police(9, 13))
		var tex := AtlasTexture.new()                                     # Son icône.
		tex.atlas = load(f["icone"])
		tex.region = f["region"] if f.has("region") else Rect2(Vector2.ZERO, tex.atlas.get_size())
		ligne.icon = tex
		ligne.add_theme_constant_override("icon_max_width", 16)
		ligne.disabled = objets[i][1] == 0                                # Plus aucun : la ligne est grisée.
		b._colonne(ligne, "×%d" % objets[i][1], Rect2(150, 0, 50, 21), BandeauCombat.PALE)
		b.styliser(ligne, i == 0)
	var soin: int = fiche["soin"]                                         # AU MILIEU : ce que l'objet apporte.
	b._texte(b.cases, Rect2(234, 6, 220, 18), BandeauCombat.police(9, 13), BandeauCombat.PALE).text = "Ce que ça t'apporte"
	var vert := Color("7fe08a") if reste > 0 else Color(BandeauCombat.PALE, 0.5)
	b._texte(b.cases, Rect2(234, 24, 220, 24), BandeauCombat.police(13, 18), vert).text = "+%d PV" % soin
	var barre := Control.new()                                            # La barre de vie : maintenant (rouge), puis ce qu'elle gagne (vert).
	barre.position = Vector2(234, 54)
	b.cases.add_child(barre)
	barre.draw.connect(func():
		barre.draw_rect(Rect2(0, 0, 218, 12), Color.BLACK)
		barre.draw_rect(Rect2(1, 1, 216, 10), Color("3a2226"))
		barre.draw_rect(Rect2(1, 1, 216.0 * PV / PV_MAX, 10), Color("e23b35"))
		if reste > 0:
			barre.draw_rect(Rect2(1 + 216.0 * PV / PV_MAX, 1, 216.0 * soin / PV_MAX, 10), Color("6fd07a")))
	b._texte(b.cases, Rect2(234, 70, 220, 18), BandeauCombat.police(9, 13), Color.WHITE).text = ("PV : %d → %d / %d" % [PV, PV + soin, PV_MAX]) if reste > 0 else "PV : %d / %d" % [PV, PV_MAX]
