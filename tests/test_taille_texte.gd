# test_taille_texte.gd : le réglage de la TAILLE DU TEXTE (Reglages : petit, normal, grand, très grand).
# On vérifie, à chaque taille : la boîte de dialogue prend la bonne police, garde la place de 3 lignes,
# grandit pour une longue réplique, rien n'est coupé ni ne sort de l'écran (texte, nom, réponses) ;
# l'étiquette « [E] Parler » et le bandeau suivent aussi le réglage ; « normal » est plus grand qu'avant (12).

extends TestBase                                     # La base des tests (verifier, egal...).

const LONGUE := "Ah, te voilà enfin ! Le vieux Maître Aldren te cherche depuis ce matin. Il dit que le ciel s'est fendu cette nuit, au-dessus de la Crypte des Racines, et que personne d'autre que toi ne doit y aller. Prends ta besace et file avant la tombée de la nuit."
const COURTE := "Bonjour."

var _avant := ""                                     # La taille du joueur avant le test (rendue à la fin).


# Change la taille du texte sans toucher au fichier du joueur.
func _taille(t: String) -> void:
	Reglages.taille_texte = t                                    # (dialogues)
	Reglages.taille_menus = t                                    # (tout le reste)
	Reglages.taille_texte_changee.emit()


# Attend quelques images (le temps que les cadres prennent leur taille).
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Le rectangle d'un élément de l'interface, à l'écran.
func _rect(c: Control) -> Rect2:
	return c.get_global_rect()


# « Normal » est plus grand que l'ancienne taille, et les tailles vont croissant.
func test_tailles_croissantes() -> void:
	_avant = Reglages.taille_texte
	var precedente := 0
	for t in Reglages.TAILLES_TEXTE:
		_taille(t)
		var p := Reglages.police(12)
		verifier(p > precedente, "Taille « %s » : police %d pas plus grande que la précédente" % [t, p])
		precedente = p
	_taille("normal")
	verifier(Reglages.police(12) >= 15, "« Normal » devrait être nettement plus grand que l'ancien 12 (%d)" % Reglages.police(12))
	_taille("petit")
	egal(Reglages.police(12), 12, "« Petit » = l'ancienne taille")
	_taille(_avant)


# À chaque taille : la boîte de dialogue s'adapte (longue réplique avec nom et réponses, puis courte).
func test_boite_de_dialogue_a_chaque_taille() -> void:
	_avant = Reglages.taille_texte
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	var ecran := boite.get_viewport().get_visible_rect()
	var hauteur_courte := {}
	for t in Reglages.TAILLES_TEXTE:
		_taille(t)
		boite.ouvrir([LONGUE], "Léna", ["Oui", "Non"])
		boite.texte.visible_characters = -1          # Tout le texte écrit d'un coup...
		boite.ecrites = 99999.0
		await _images()                              # (les réponses apparaissent, les cadres se calent)
		var police: int = boite.texte.get_theme_font_size("normal_font_size")
		egal(police, Reglages.police_dialogue(12), t + " : police du texte")
		egal(boite.nom.get_theme_font_size("font_size"), Reglages.police_dialogue(12), t + " : police du nom")
		verifier(boite.ligne_choix.visible, t + " : les réponses devraient être affichées")
		var cadre := _rect(boite.cadre)
		verifier(ecran.encloses(cadre), "%s : la boîte sort de l'écran %s" % [t, str(cadre)])
		verifier(boite.texte.get_content_height() <= boite.texte.size.y + 1, "%s : texte coupé (%d px de texte pour %d px)" % [t, boite.texte.get_content_height(), boite.texte.size.y])
		verifier(cadre.encloses(_rect(boite.texte)), t + " : le texte déborde du cadre")
		verifier(boite.nom.size.y >= boite.nom.get_combined_minimum_size().y, t + " : nom coupé")
		verifier(cadre.encloses(_rect(boite.nom)), t + " : le nom déborde du cadre")
		for b in boite.ligne_choix.get_children():
			verifier(cadre.encloses(_rect(b)), "%s : réponse « %s » hors du cadre" % [t, b.text])
			egal(b.get_theme_font_size("font_size"), Reglages.police_dialogue(12), t + " : police des réponses")
		verifier(cadre.end.y <= ecran.size.y * 0.97 and cadre.end.y >= ecran.size.y * 0.95, t + " : la boîte devrait être collée en bas")
		boite.fermer()
		boite.ouvrir([COURTE])                       # Une courte réplique : la boîte rapetisse (3 lignes au moins).
		await _images()
		var ligne := boite.texte.get_theme_font("normal_font").get_height(police)
		verifier(boite.texte.size.y >= ligne * 3.0 - 1, t + " : la boîte devrait garder la place de 3 lignes")
		verifier(boite.cadre.size.y < cadre.size.y, t + " : la boîte devrait rapetisser pour une courte réplique")
		hauteur_courte[t] = boite.cadre.size.y
		boite.fermer()
	verifier(hauteur_courte["tres_grand"] > hauteur_courte["petit"], "La boîte devrait être plus haute en « très grand »")
	_taille(_avant)


# L'étiquette « [E] Parler » et le bandeau du monde suivent le réglage.
func test_etiquette_et_bandeau() -> void:
	_avant = Reglages.taille_texte
	var etiquette := EtiquetteAction.new()
	lanceur.add_child(etiquette)
	var monde := Monde.new()
	lanceur.add_child(monde)
	var largeurs := []
	for t in Reglages.TAILLES_TEXTE:
		_taille(t)
		etiquette.montrer("Regarder", Vector2(100, 100))
		await _images(1)
		egal(etiquette.verbe.get_theme_font_size("font_size"), Reglages.police(10), t + " : police de l'étiquette")
		egal(monde.texte_du_bandeau.get_theme_font_size("font_size"), Reglages.police(11), t + " : police du bandeau")
		verifier(etiquette.cadre.size.x >= etiquette.cadre.get_combined_minimum_size().x, t + " : étiquette coupée")
		largeurs.append(etiquette.cadre.size.x)
	verifier(largeurs[3] > largeurs[0], "L'étiquette devrait s'élargir avec le texte")
	_taille(_avant)


# Le réglage s'enregistre et se relit ; une valeur inconnue redevient « normal ».
func test_enregistrement_taille() -> void:
	_avant = Reglages.taille_texte
	Reglages.changer_taille_texte("grand")
	var f := ConfigFile.new()
	egal(f.load(Reglages.FICHIER), OK, "Le fichier de réglages n'est pas écrit")
	egal(f.get_value("interface", "taille_texte", ""), "grand", "La taille du texte n'est pas enregistrée")
	Reglages.changer_taille_texte("enorme")
	egal(Reglages.taille_texte, "normal", "Une taille inconnue devrait redevenir « normal »")
	Reglages.taille_texte = "tres_grand"
	Reglages.taille_texte_suivante()
	egal(Reglages.taille_texte, "petit", "Après « très grand » : retour à « petit »")
	Reglages.changer_taille_texte(_avant)        # On remet le réglage du joueur.
