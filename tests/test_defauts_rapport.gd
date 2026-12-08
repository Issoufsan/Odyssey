# test_defauts_rapport.gd : vérifie les 3 corrections du rapport :
#   1) l'étiquette d'un objet au sol montre « [E] Ramasser : <Nom> » depuis le catalogue ;
#   2) parler à un PNJ affiche son nom en titre en haut de la boîte de dialogue (toutes cartes vérifiées) ;
#   3) Sept porte bien son apparence choisie « Sept AB1 » (planches et rendu identiques à sept_AB1.png).

extends TestBase

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Dessin du héros pour les essais.
const APPARENCE_SEPT := "res://assets/graphismes/lpc/personnages/pnj/sept/standard"   # Dossier attendu pour Sept AB1.
const APERCU_SEPT_AB1 := "res://outils/choix_personnages/sept_AB1.png"    # Aperçu choisi par l'utilisateur.
const CARTES_A_VERIFIER := [
	"res://jeu/cartes/valcreux/valcreux.tscn",
	"res://jeu/cartes/valcreux/champs.tscn",
	"res://jeu/cartes/valcreux/lisiere.tscn",
	"res://jeu/cartes/valcreux/interieurs/auberge.tscn",
	"res://jeu/cartes/valcreux/interieurs/boulangerie.tscn",
	"res://jeu/cartes/valcreux/interieurs/cabane_ysolde.tscn",
	"res://jeu/cartes/valcreux/interieurs/chapelle.tscn",
	"res://jeu/cartes/valcreux/interieurs/echoppe.tscn",
	"res://jeu/cartes/valcreux/interieurs/ferme.tscn",
	"res://jeu/cartes/valcreux/interieurs/forge.tscn",
	"res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn",
	"res://jeu/cartes/valcreux/interieurs/moulin.tscn",
	"res://jeu/essai/village_essai.tscn",
	"res://jeu/essai/bac_a_sable.tscn",
	"res://jeu/essai/bac_a_sable_boutique.tscn",
	"res://jeu/essai/bac_a_sable_compagnons.tscn",
	"res://jeu/essai/bac_a_sable_dialogues.tscn",
	"res://jeu/essai/bac_a_sable_emotes.tscn",
	"res://jeu/essai/bac_a_sable_faim.tscn",
	"res://jeu/essai/bac_a_sable_horaires.tscn",
	"res://jeu/essai/bac_a_sable_interieur.tscn",
	"res://jeu/essai/bac_a_sable_meteo.tscn",
	"res://jeu/essai/bac_a_sable_pousser.tscn",
	"res://jeu/essai/bac_a_sable_scenes.tscn",
	"res://jeu/essai/essai_prairie.tscn",
]


# 1) Objet au sol : l'étiquette montre « [E] Ramasser : <Nom du catalogue> » (singulier et pluriel).
func test_etiquette_objet_au_sol_affiche_nom() -> void:
	Sac.reinitialiser()                                                    # Sac propre (aucun objet déjà pris).
	var monde := Monde.new()                                               # Monde d'essai sur le grand bac à sable.
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable.tscn", Vector2i(10, 13), Vector2i.UP, HEROS)
	await arbre().process_frame
	var h := monde.heros
	h._maj_indice()                                                        # Devant la pomme en (10, 12) :
	verifier(h.etiquette.visible, "L'étiquette doit être visible devant la pomme")
	egal(h.etiquette.touche.text, "E", "La touche affichée doit être E")
	egal(h.etiquette.verbe.text, "Ramasser : Pomme", "L'étiquette doit dire « Ramasser : Pomme »")
	h.quitter_zone()                                                       # Quitte la case précédente avant de replacer le héros.
	h.entrer_dans(monde.zone, Vector2i(10, 14), Vector2i.DOWN)             # Devant le pain en (10, 15) :
	h._dernier_etat = []
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Ramasser : Miche de pain", "L'étiquette doit dire « Ramasser : Miche de pain »")
	h.quitter_zone()
	h.entrer_dans(monde.zone, Vector2i(15, 15), Vector2i.DOWN)             # Devant les 5 pièces en (15, 16) :
	h._dernier_etat = []
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Ramasser : 5 pièces", "L'étiquette doit dire « Ramasser : 5 pièces »")
	monde._installer("res://jeu/cartes/valcreux/champs.tscn", Vector2i(5, 20), Vector2i.UP)   # 2 pommes dans le verger des champs :
	await arbre().process_frame
	h._dernier_etat = []
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Ramasser : 2 Pommes", "L'étiquette doit dire « Ramasser : 2 Pommes »")
	Sac.reinitialiser()


# 2) Boîte de dialogue : tous les PNJ (Valcreux, champs, lisière, bacs à sable) ont un vrai nom affiché en titre.
func test_nom_pnj_dans_boite_dialogue_toutes_cartes() -> void:
	var sauve := [Horloge.heure, Horloge.en_pause]                         # On garde l'horloge du test.
	Horloge.en_pause = true
	Horloge.regler(10.0)                                                   # Matin : les habitants sont actifs.
	Emotes.reinitialiser()
	Amitie.reinitialiser()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(CARTES_A_VERIFIER[0], Vector2i(20, 20), Vector2i.DOWN, HEROS)
	await arbre().process_frame
	var verifications_dialogue := 0                                        # Compte les dialogues réellement ouverts.
	for chemin in CARTES_A_VERIFIER:                                       # Parcourt chaque carte :
		monde._installer(chemin, Vector2i(2, 2), Vector2i.DOWN)
		await arbre().process_frame
		var pnjs := monde.zone.get_children().filter(func(n): return n is Pnj and not n is Mannequin)
		for p in pnjs:
			var pnj := p as Pnj
			verifier(pnj.nom_affiche != "" and pnj.nom_affiche != "Villageois", "%s : %s n'a pas de nom affiché (%s)" % [chemin.get_file(), pnj.name, pnj.nom_affiche])
		var visibles := pnjs.filter(func(n): return n.visible and n.dedans == null)   # Seulement ceux visibles dehors.
		if not visibles.is_empty():                                        # Ouvre la boîte sur le 1er PNJ visible de la carte :
			var cible: Pnj = visibles[0] as Pnj
			var libre := _case_voisine_libre(monde.zone, cible.case)
			if libre != Vector2i(-1, -1):
				monde.heros.quitter_zone()                                 # Retire le héros avant de le placer face au PNJ.
				monde.heros.entrer_dans(monde.zone, libre, cible.case - libre)
				verifier(monde.heros.interagir(), "%s : impossible de parler à %s" % [chemin.get_file(), cible.nom_affiche])
				await arbre().process_frame
				verifier(monde.dialogue.ouverte, "%s : la boîte ne s'ouvre pas pour %s" % [chemin.get_file(), cible.nom_affiche])
				verifier(monde.dialogue.nom.visible, "%s : le nom de %s est caché" % [chemin.get_file(), cible.nom_affiche])
				egal(monde.dialogue.nom.text, cible.nom_affiche, "%s : mauvais nom dans la boîte" % chemin.get_file())
				verifier(monde.dialogue.separateur_nom.visible, "%s : le trait sous le titre doit être visible" % chemin.get_file())
				verifier(monde.dialogue.nom.global_position.y < monde.dialogue.texte.global_position.y, "%s : le nom doit être en haut au-dessus du texte" % chemin.get_file())
				verifier(monde.dialogue.cadre.get_global_rect().encloses(monde.dialogue.nom.get_global_rect()), "%s : le titre sort du cadre" % chemin.get_file())
				monde.dialogue.fermer()
				await arbre().process_frame
				verifications_dialogue += 1
	verifier(verifications_dialogue >= 15, "Pas assez de cartes à PNJ testées (%d)" % verifications_dialogue)
	monde.dialogue.ouvrir(["Un simple panneau."])                          # Sans nom (panneau) : titre et trait cachés.
	verifier(not monde.dialogue.nom.visible and not monde.dialogue.separateur_nom.visible, "Un panneau ne doit montrer ni nom ni trait")
	monde.dialogue.fermer()
	Horloge.heure = sauve[0]
	Horloge.en_pause = sauve[1]
	Emotes.reinitialiser()
	Amitie.reinitialiser()


# 3) Sept porte son apparence choisie « Sept AB1 » dans le bac à sable faim (et ses calques collent à sept_AB1.png).
func test_sept_apparence_ab1() -> void:
	var sauve_pause := Horloge.en_pause
	Horloge.en_pause = true
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_faim.tscn", Vector2i(15, 10), Vector2i.UP, HEROS)
	await arbre().process_frame
	var sept := monde.zone.get_node_or_null("Sept") as Pnj
	verifier(sept != null, "Sept doit être présente dans le bac à sable faim")
	if sept == null:
		Horloge.en_pause = sauve_pause
		return
	egal(sept.dossier_apparence, APPARENCE_SEPT, "Sept doit utiliser son dossier d'apparence Sept AB1")
	egal(sept.apparence.calques.size(), 13, "Sept AB1 doit charger ses 13 calques")
	# Recompose la vignette de face immobile (col 0, lig 2) depuis les calques et la compare à sept_AB1.png.
	var rendu := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for calque: Sprite2D in sept.apparence.calques:
		var img: Image = calque.texture.get_image()
		if img.get_format() != Image.FORMAT_RGBA8:
			img = img.duplicate()
			img.convert(Image.FORMAT_RGBA8)
		var vignette: Image = img.get_region(Rect2i(0, 2 * 64, 64, 64))
		rendu.blend_rect(vignette, Rect2i(0, 0, 64, 64), Vector2i.ZERO)
	var apercu := Image.load_from_file(ProjectSettings.globalize_path(APERCU_SEPT_AB1))
	verifier(apercu != null and not apercu.is_empty(), "L'aperçu sept_AB1.png doit exister")
	if apercu != null:
		var ecarts := 0
		for y in 64:
			for x in 64:
				var c_rendu: Color = rendu.get_pixel(x, y)
				var c_apercu: Color = apercu.get_pixel(x * 4 + 1, y * 4 + 1)
				if not c_rendu.is_equal_approx(c_apercu):
					ecarts += 1
		egal(ecarts, 0, "Le rendu de face de Sept doit correspondre exactement à sept_AB1.png (%d pixels différents)" % ecarts)
	Horloge.en_pause = sauve_pause


# Renvoie une case libre adjacente à « c » (ou (-1, -1) si aucune).
func _case_voisine_libre(z: Zone, c: Vector2i) -> Vector2i:
	for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var essai: Vector2i = c + d
		if z.est_libre(essai):
			return essai
	return Vector2i(-1, -1)
