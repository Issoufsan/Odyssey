# test_interface.gd : la BOÎTE DE DIALOGUE (bugs trouvés le 2026-12-05) et le PETIT AFFICHAGE (cœurs, pièces).
# On vérifie :
#   - la boîte ne change JAMAIS de taille pendant une réplique (ni pendant l'écriture, ni quand le triangle
#     « ▼ » clignote, ni quand les réponses apparaissent) ;
#   - elle a la bonne taille dès l'image où elle s'ouvre (pas celle de la réplique d'avant) ;
#   - elle ne sort jamais de l'écran, même en zoom « proche » avec le texte « très grand » ;
#   - les cœurs et la pièce ont une taille cohérente avec le texte de l'étiquette « [E] Parler »,
#     à chaque taille du texte (règle d'échelle commune : Reglages.taille_interface).

extends TestBase                                     # La base des tests (verifier, egal...).

const LONGUE := "Ah, te voilà enfin ! Le vieux Maître Aldren te cherche depuis ce matin. Il dit que le ciel s'est fendu cette nuit, au-dessus de la Crypte des Racines, et que personne d'autre que toi ne doit y aller. Prends ta besace et file avant la tombée de la nuit."
const PRAIRIE := "res://jeu/essai/essai_prairie.tscn"   # Une petite carte d'essai.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"


# Change la taille du texte sans toucher au fichier du joueur.
func _taille(t: String) -> void:
	Reglages.taille_texte = t                                    # (dialogues)
	Reglages.taille_menus = t                                    # (tout le reste)
	Reglages.taille_texte_changee.emit()


# Une boîte de dialogue toute neuve, ajoutée au jeu le temps du test.
func _boite() -> BoiteDialogue:
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	return boite


# Pendant TOUTE une réplique (écriture lettre par lettre, puis triangle qui clignote ou réponses qui
# apparaissent), le cadre garde exactement la même place et la même taille. Avant : il sautait d'une
# ligne à chaque clignotement du triangle (104 ↔ 127 pixels), et grandissait quand les réponses venaient.
func test_boite_ne_saute_pas() -> void:
	var avant := Reglages.taille_texte
	var boite := _boite()
	await arbre().process_frame
	for t in ["petit", "normal", "tres_grand"]:
		_taille(t)
		for cas in [[["Bonjour."], "Léna", []], [[LONGUE], "", []], [["Dormir jusqu'au matin ?"], "", ["Oui", "Non"]]]:
			boite.ouvrir(cas[0], cas[1], cas[2])
			await arbre().process_frame
			var depart := boite.cadre.get_global_rect()
			var changements := []
			var alphas := {}
			var apres_ecriture := 0
			for k in 600:                            # Jusqu'à 130 images APRÈS la fin de l'écriture.
				boite.ecrites += 3.0                 # (On écrit un peu plus vite que le jeu, pour aller vite.)
				await arbre().process_frame
				var r := boite.cadre.get_global_rect()
				if r != depart and changements.size() < 3:
					changements.append("image %d : %s → %s" % [k, str(depart), str(r)])
				if boite.ecrit_en_entier():
					alphas[boite.suite.modulate.a] = true
					apres_ecriture += 1
					if apres_ecriture > 130:
						break
			var nom := "%s, « %s »" % [t, str(cas[0][0]).left(12)]
			verifier(changements.is_empty(), nom + " : le cadre change de taille pendant la réplique " + str(changements))
			if cas[2].is_empty():
				verifier(alphas.size() == 2, nom + " : le triangle devrait clignoter (visible puis caché)")
			else:
				verifier(boite.ligne_choix.visible, nom + " : les réponses devraient être affichées")
			boite.fermer()
	_taille(avant)


# À l'ouverture, la boîte a TOUT DE SUITE sa bonne taille. Avant : pendant 2 images, elle gardait
# la taille de la réplique d'avant (elle s'ouvrait grande, puis rapetissait d'un coup).
func test_boite_bonne_taille_des_l_ouverture() -> void:
	var boite := _boite()
	await arbre().process_frame
	boite.ouvrir([LONGUE], "Bram", ["Oui", "Non"])   # Une grande boîte...
	boite.texte.visible_characters = -1              # Tout écrit (les réponses apparaissent).
	boite.ecrites = 99999.0
	for i in 5:
		await arbre().process_frame
	boite.fermer()
	boite.ouvrir(["Bonjour."], "Léna")               # ... puis une petite.
	var a_l_ouverture := boite.cadre.get_global_rect()   # (Ce que la 1re image va montrer.)
	for i in 5:
		await arbre().process_frame
	var ensuite := boite.cadre.get_global_rect()
	egal(a_l_ouverture, ensuite, "Dès l'ouverture, la boîte devrait avoir sa taille finale")
	boite.fermer()
	await arbre().process_frame
	verifier(not boite.cadre.visible, "Fermée, la boîte doit disparaître")


# Zoom « proche » (image de 480 × 270) et texte « très grand » : une très longue réplique, avec un nom
# et des réponses, reste ENTIÈREMENT dans l'écran (avant : le haut du cadre sortait de l'écran, nom coupé).
func test_boite_jamais_hors_de_l_ecran() -> void:
	var avant_taille := Reglages.taille_texte
	var avant_zoom := Reglages.zoom
	var boite := _boite()
	for zoom in Reglages.ZOOMS:
		Reglages.zoom = zoom                             # (Sans enregistrer : le fichier du joueur ne change pas.)
		Reglages.appliquer()
		for t in Reglages.TAILLES_TEXTE:
			_taille(t)
			boite.ouvrir([LONGUE + " " + LONGUE], "Maître Aldren", ["Oui", "Non"])
			boite.texte.visible_characters = -1          # Tout écrit d'un coup (les réponses apparaissent).
			boite.ecrites = 99999.0
			for i in 3:
				await arbre().process_frame
			var ecran := boite.get_viewport().get_visible_rect()
			var cadre := boite.cadre.get_global_rect()
			var nom := "%s / %s" % [zoom, t]
			verifier(ecran.encloses(cadre), "%s : la boîte sort de l'écran %s (écran %s)" % [nom, str(cadre), str(ecran.size)])
			verifier(boite.texte.get_content_height() <= boite.texte.size.y + 1, nom + " : texte coupé")
			verifier(cadre.encloses(boite.nom.get_global_rect()), nom + " : le nom déborde du cadre")
			for b in boite.ligne_choix.get_children():
				verifier(cadre.encloses(b.get_global_rect()), nom + " : une réponse sort du cadre")
			boite.fermer()
	Reglages.zoom = avant_zoom
	Reglages.appliquer()
	_taille(avant_taille)


# Les cœurs et la pièce du petit affichage ont une hauteur COHÉRENTE avec le texte de l'étiquette
# « [E] Parler » (entre 70 % et 130 % de la hauteur d'une ligne), à chaque taille du texte, et grandissent
# avec elle. Avant : des cœurs de 8 pixels pour un texte de 14 (57 %), « trop petits ».
func test_coeurs_et_pieces_lisibles() -> void:
	var avant := Reglages.taille_texte
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(PRAIRIE, Vector2i(10, 8), Vector2i.DOWN, HEROS)
	var etiquette := EtiquetteAction.new()
	lanceur.add_child(etiquette)
	var hud := monde.hud
	var precedente := 0.0
	Reglages.echelle_forcee = 3.0                    # Comme un écran 1920 × 1080 en zoom normal (3 pixels d'écran par pixel).
	for t in Reglages.TAILLES_TEXTE:
		_taille(t)
		await arbre().process_frame
		await arbre().process_frame
		var police: int = etiquette.verbe.get_theme_font_size("font_size")
		var ligne := etiquette.verbe.get_theme_font("font").get_height(police)   # La hauteur du texte « Parler ».
		var coeur: float = ligne * hud.vie.chiffres.get_theme_font_size("font_size") / police   # (la hauteur des chiffres de la vie, à la même échelle)
		var piece := hud.icone_piece.size.y
		var rapport_coeur := coeur / ligne
		var rapport_piece := piece / ligne
		verifier(rapport_coeur >= 0.7 and rapport_coeur <= 1.3, "%s : chiffres de la vie de %.1f px pour un texte de %.1f px (rapport %.2f)" % [t, coeur, ligne, rapport_coeur])
		verifier(rapport_piece >= 0.7 and rapport_piece <= 1.3, "%s : pièce de %.1f px pour un texte de %.1f px (rapport %.2f)" % [t, piece, ligne, rapport_piece])
		verifier(coeur > precedente, "%s : la barre de vie devrait grandir avec la taille du texte (%.1f px)" % [t, coeur])
		precedente = coeur
		verifier(hud.texte_pieces.get_theme_font_size("font_size") >= police, t + " : le nombre de pièces devrait être au moins aussi grand que l'étiquette")
		var ecran := hud.get_viewport().get_visible_rect()
		verifier(ecran.encloses(hud.vie.get_global_rect()) and ecran.encloses(hud.texte_pieces.get_global_rect()), t + " : le petit affichage sort de l'écran")
		verifier(hud.icone_piece.get_global_rect().position.y >= hud.vie.get_global_rect().end.y, t + " : la pièce chevauche la barre de vie")
	Reglages.echelle_forcee = 0.0
	# Une très longue réplique en très gros texte, zoom « proche » : la boîte monte haut. Le petit affichage
	# ne doit pas s'écrire PAR-DESSUS la boîte (avant : le nombre de pièces chevauchait le bord doré).
	var avant_zoom := Reglages.zoom
	Reglages.zoom = "proche"
	Reglages.appliquer()
	_taille("tres_grand")
	monde.dialogue.ouvrir([LONGUE + " " + LONGUE], "Maître Aldren")
	for i in 3:
		await arbre().process_frame
	var dessus := monde.dialogue.cadre.get_global_rect().intersects(hud.get_global_rect())
	verifier(not (dessus and hud.visible), "Le petit affichage ne doit pas se voir par-dessus la boîte de dialogue")
	monde.dialogue.fermer()
	for i in 2:
		await arbre().process_frame
	verifier(hud.visible, "Boîte fermée : le petit affichage revient")
	Reglages.zoom = avant_zoom
	Reglages.appliquer()
	_taille(avant)
