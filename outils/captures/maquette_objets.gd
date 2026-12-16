# maquette_objets.gd : l'IMAGE demandée pour les objets en combat (#42) : liste à gauche, bénéfices au milieu, détails à droite.
# Ce n'est PAS dans le jeu : on dessine par-dessus le vrai écran de combat, pour choisir avant de coder.
# Lancer : godot --path . res://outils/captures/maquette_objets.tscn   → outils/choix_site/images/nouveau/objets_combat_*.png
extends Node

const DOSSIER := "res://outils/choix_site/images/nouveau/"                # Les images du site des choix.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.
const PV := 25                                                            # La vie du héros sur l'image...
const PV_MAX := 60                                                        # ... et son maximum.
const PM := 6                                                             # Ses PM...
const PM_MAX := 10                                                        # ... et leur maximum.
# [nom de l'image, objets (identifiant, nombre), combat à deux ?]
const IMAGES := [
	["seul_2", [["potion_soin", 3]], false],
	["deux_2", [["potion_soin", 3], ["potion_releve", 1]], true],
	["vide_2", [["potion_soin", 0]], false],
]


func _ready() -> void:
	for image in IMAGES:
		var heros := Progression.combattant()                             # Le héros, blessé (pour voir ce que l'objet rend).
		heros.pv_max = PV_MAX
		heros.pv = PV
		heros.pm_max = PM_MAX
		heros.pm = PM
		var equipe: Array[Combattant] = [heros]
		if image[2]:                                                      # À deux : Lysa est là aussi.
			equipe.append(DonneesCompagnons.creer("Lysa", 45))
		var ennemis: Array[Combattant] = [Combattant.ennemi("loup")]
		var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
		e.rapide = true                                                   # (Pas d'attente ni de musique.)
		e.preparer(equipe, ennemis, {"decor": "prairie", "placement": "face_a_face"} if not image[2] else {"decor": "prairie"}, HEROS)
		add_child(e)
		e.actif = heros
		e.maj_ordre_des_tours()
		_dessiner(e.bandeau, image[1], image[2])
		for i in 15:                                                      # Le temps que tout s'affiche.
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(DOSSIER + "objets_combat_%s.png" % image[0])
		e.queue_free()
		await get_tree().process_frame
	get_tree().quit()


# Dessine les 3 parties du bandeau pour cette liste d'objets (le premier est choisi).
func _dessiner(b: BandeauCombat, objets: Array, a_deux: bool) -> void:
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
	var soin: int = fiche["soin"] if reste > 0 else 0                     # AU MILIEU, en petit : qui le reçoit...
	b._texte(b.cases, Rect2(234, 8, 220, 18), BandeauCombat.police(9, 13), BandeauCombat.OR).text = "Héros"
	if a_deux:                                                            # (À deux : Q et D changent de personnage.)
		b._texte(b.cases, Rect2(330, 8, 124, 18), BandeauCombat.police(8, 12), BandeauCombat.PALE).text = "Q D : pour Lysa"
	_jauge(b, 32, "PV", PV, PV_MAX, soin, Color("e23b35"))                # ... sa vie, avec ce qu'elle gagne...
	_jauge(b, 54, "PM", PM, PM_MAX, 0, Color("4682dc"))                   # ... et ses PM, toujours visibles.


# Une ligne du milieu : le nom, une barre fine (le gain en vert), puis les chiffres.
func _jauge(b: BandeauCombat, y: float, nom: String, valeur: int, maxi_: int, gain: int, couleur: Color) -> void:
	b._texte(b.cases, Rect2(234, y, 24, 16), BandeauCombat.police(8, 12), BandeauCombat.PALE).text = nom
	var barre := Control.new()                                            # La barre, dessinée à la main.
	barre.position = Vector2(258, y + 5)
	b.cases.add_child(barre)
	barre.draw.connect(func():
		barre.draw_rect(Rect2(0, 0, 92, 8), Color.BLACK)
		barre.draw_rect(Rect2(1, 1, 90, 6), Color("2a2230"))
		barre.draw_rect(Rect2(1, 1, 90.0 * valeur / maxi_, 6), couleur)
		if gain > 0:
			barre.draw_rect(Rect2(1 + 90.0 * valeur / maxi_, 1, 90.0 * gain / maxi_, 6), Color("6fd07a")))
	var texte := "%d / %d" % [valeur + gain, maxi_]                       # Les chiffres après l'objet...
	b._texte(b.cases, Rect2(357, y, 62, 16), BandeauCombat.police(8, 12), Color.WHITE).text = texte
	if gain > 0:                                                          # ... et le gain, en vert.
		b._texte(b.cases, Rect2(418, y, 40, 16), BandeauCombat.police(8, 12), Color("7fe08a")).text = "+%d" % gain
