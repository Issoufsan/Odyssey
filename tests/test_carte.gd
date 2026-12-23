# test_carte.gd : vérifie la carte du monde (lieux dessinés, navigation, plaque et taille « tres_grand »).
extends TestBase


# Attend quelques images que la fenêtre et ses placements se stabilisent.
func _images(n := 3) -> void:
	for i in n:                                                          # Boucle sur le nombre d'images.
		await arbre().process_frame                                      # Attend la fin de la frame.


# Simule l'appui sur une touche clavier dans le Viewport.
func _touche(touche: Key) -> void:
	var appui := InputEventKey.new()                                     # Crée l'événement clavier.
	appui.keycode = touche                                               # Définit la touche logique.
	appui.physical_keycode = touche                                      # Définit la touche physique.
	appui.pressed = true                                                 # Touche enfoncée.
	lanceur.get_viewport().push_input(appui)                             # Envoie au jeu.


# 1. Un lieu inconnu n'apparaît pas dans la liste des lieux dessinés.
func test_lieux_inconnus_absents() -> void:
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Decouvertes.reinitialiser()                                          # Seul Valcreux est connu.
	var carte := FenetreCarte.ouvrir(lanceur)                            # Ouvre la carte.
	await _images()                                                      # Laisse l'interface se placer.
	var dessines := carte.lieux_dessines()                               # Récupère la liste des lieux dessinés.
	egal(dessines, ["valcreux"], "Seul Valcreux doit être dessiné au début")
	verifier(not ("lisiere" in dessines), "La Lisière inconnue ne doit pas être dessinée")
	verifier(not ("champs" in dessines), "Les Champs inconnus ne doivent pas être dessinés")
	Decouvertes.arriver("res://jeu/cartes/valcreux/lisiere.tscn")        # Découvre La Lisière.
	dessines = carte.lieux_dessines()                                    # Relit les lieux dessinés.
	verifier("lisiere" in dessines and not ("champs" in dessines), "Seuls Valcreux et La Lisière doivent être dessinés")
	carte.fermer()                                                       # Ferme la carte.
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	arbre().paused = false                                               # Rétablit la pause.


# 2. Le choix passe seulement par les lieux connus, sans rien faire bouger.
func test_choix_lieux_connus_et_plaque_fixe() -> void:
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Decouvertes.reinitialiser()                                          # Remet à zéro (Valcreux seul).
	Decouvertes.arriver("res://jeu/cartes/valcreux/lisiere.tscn")        # Découvre La Lisière (champs reste inconnu).
	var carte := FenetreCarte.ouvrir(lanceur)                            # Ouvre la carte.
	await _images()                                                      # Attend le placement initial.
	var taille_plaque := carte.plaque.size                               # Mémorise la taille de la plaque.
	var pos_plaque := carte.plaque.position                              # Mémorise la position de la plaque.
	egal(carte.lieu_choisi, "lisiere", "La sélection démarre sur le lieu du héros")
	_touche(KEY_RIGHT)                                                   # Appuie sur → pour passer à l'autre lieu connu.
	await _images()                                                      # Laisse l'interface réagir.
	egal(carte.lieu_choisi, "valcreux", "→ doit passer à Valcreux (et sauter les champs inconnus)")
	egal(carte.plaque.size, taille_plaque, "La plaque ne doit pas changer de taille quand le choix bouge")
	egal(carte.plaque.position, pos_plaque, "La plaque ne doit pas bouger quand le choix change")
	_touche(KEY_LEFT)                                                    # Appuie sur ← pour revenir.
	await _images()                                                      # Laisse l'interface réagir.
	egal(carte.lieu_choisi, "lisiere", "← doit revenir à La Lisière sans passer par un lieu inconnu")
	carte.fermer()                                                       # Ferme la carte.
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	arbre().paused = false                                               # Rétablit la pause.


# 3. En taille « tres_grand », la plaque et les textes tiennent dans l'écran sans déborder.
func test_plaque_tient_en_tres_grand() -> void:
	var taille_avant := Reglages.taille_menus                            # Sauvegarde la taille de texte.
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Reglages.changer_taille_menus("tres_grand")                          # Passe en très grand texte.
	Decouvertes.reinitialiser()                                          # Remet à zéro.
	Decouvertes.arriver("res://jeu/cartes/valcreux/champs.tscn")         # Découvre le nom le plus long.
	var carte := FenetreCarte.ouvrir(lanceur)                            # Ouvre la carte.
	await _images(4)                                                     # Attend le calcul des tailles.
	var ecran := lanceur.get_viewport().get_visible_rect()               # Rectangle de l'écran (640 x 360).
	var rect_plaque := carte.plaque.get_global_rect()                    # Rectangle réel de la plaque à l'écran.
	verifier(ecran.encloses(rect_plaque), "La plaque doit tenir dans l'écran en très grand texte (%s)" % str(rect_plaque))
	verifier(ecran.encloses(carte.cadre.get_global_rect()), "Le cadre de la carte doit tenir dans l'écran")
	carte.fermer()                                                       # Ferme la carte.
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	Reglages.changer_taille_menus(taille_avant)                          # Restaure la taille de texte.
	arbre().paused = false                                               # Rétablit la pause.


# La touche M d'un clavier FRANÇAIS ouvre la carte : elle est à la place du « ; » américain, donc c'est la LETTRE qui compte (#60).
func test_touche_m_clavier_francais() -> void:
	var appui := InputEventKey.new()                                     # L'appui sur M, comme Windows l'envoie en France...
	appui.keycode = KEY_M                                                # ... la lettre M...
	appui.physical_keycode = KEY_SEMICOLON                               # ... à la place du « ; » américain.
	appui.pressed = true                                                 # Touche enfoncée.
	verifier(appui.is_action_pressed("carte"), "M ne marche pas sur un clavier français")
	var virgule := InputEventKey.new()                                   # La touche « , » française est à la place du M américain...
	virgule.keycode = KEY_COMMA
	virgule.physical_keycode = KEY_M
	virgule.pressed = true
	verifier(not virgule.is_action_pressed("carte"), "La touche « , » ouvre la carte")   # ... elle ne doit rien ouvrir.


# Simule un clic gauche de souris à une position de l'écran.
func _clic(pos: Vector2) -> void:
	var appui := InputEventMouseButton.new()                             # Crée l'événement souris.
	appui.button_index = MOUSE_BUTTON_LEFT                               # Bouton gauche.
	appui.pressed = true                                                 # Enfoncé.
	appui.position = pos                                                 # Position sur l'écran.
	appui.global_position = pos                                          # Position globale.
	lanceur.get_viewport().push_input(appui)                             # Envoie au jeu.


# Mode attente : choix validé -> retour("valcreux") appelé une fois après fermeture et pause rendue.
func test_attente_validee_et_pause_rendue() -> void:
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Decouvertes.reinitialiser()                                          # Seul Valcreux est connu.
	arbre().paused = false                                               # Jeu non en pause avant ouverture.
	var appels: Array[String] = []                                       # Enregistre les appels au retour.
	var carte := FenetreCarte.choisir_attente(lanceur, "Lysa", func(id: String) -> void:
		verifier(not arbre().paused, "La pause doit être rendue avant d'appeler retour")
		verifier(lanceur.get_tree().get_nodes_in_group("fenetre_carte").is_empty(), "La carte doit être fermée avant d'appeler retour")
		appels.append(id)                                                # Stocke le résultat.
	)
	await _images()                                                      # Laisse l'interface se placer.
	verifier(arbre().paused, "Le jeu doit être en pause pendant le choix")
	egal(carte.get_node_or_null("BandeOnglets"), null, "Pas de bande d'onglets en mode attente")
	_touche(KEY_TAB)                                                     # Tab ne doit rien faire en mode attente.
	await _images()
	verifier(carte.is_inside_tree(), "Tab ne doit pas fermer la carte en mode attente")
	_touche(KEY_E)                                                       # E ouvre le cadre de confirmation.
	await _images()
	verifier(carte._cadre_confirm.visible, "E doit ouvrir le petit cadre de confirmation")
	_touche(KEY_ESCAPE)                                                  # Échap dans le cadre = retour à la carte.
	await _images()
	verifier(not carte._cadre_confirm.visible and carte.is_inside_tree(), "Échap dans le cadre doit revenir à la carte")
	_touche(KEY_ENTER)                                                   # Entrée rouvre le cadre de confirmation.
	await _images()
	verifier(carte._cadre_confirm.visible, "Entrée doit ouvrir le petit cadre de confirmation")
	_touche(KEY_E)                                                       # Valide « On se retrouve là-bas » (choisi au départ).
	await _images()
	egal(appels, ["valcreux"], "retour doit être appelé une seule fois avec valcreux")
	verifier(not arbre().paused, "La pause doit rester rendue après validation")
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	arbre().paused = false                                               # Rétablit la pause.


# Mode attente : Échap sur la carte annule -> retour("") une fois, pause rendue, et lieu inconnu jamais choisi.
func test_attente_annulee_et_lieu_inconnu_jamais_choisi() -> void:
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Decouvertes.reinitialiser()                                          # Seul Valcreux est connu (champs, lisiere, vieille_route inconnus).
	arbre().paused = false                                               # Jeu non en pause avant ouverture.
	var appels: Array[String] = []                                       # Enregistre les appels au retour.
	var carte := FenetreCarte.choisir_attente(lanceur, "Lysa", func(id: String) -> void:
		appels.append(id)                                                # Stocke le résultat.
	)
	await _images()                                                      # Laisse l'interface se placer.
	_touche(KEY_RIGHT)                                                   # Flèche droite ne doit jamais choisir un lieu inconnu.
	await _images()
	egal(carte.lieu_choisi, "valcreux", "Un lieu inconnu ne doit jamais être choisi au clavier")
	var pos_inconnu := carte.dessin.get_global_rect().position + carte._position_lieu("vieille_route", carte.dessin.size)
	_clic(pos_inconnu)                                                   # Clic sur un lieu inconnu : ne fait rien.
	await _images()
	egal(carte.lieu_choisi, "valcreux", "Un lieu inconnu ne doit jamais être choisi à la souris")
	verifier(not carte._cadre_confirm.visible, "Cliquer un lieu inconnu ne doit pas ouvrir la confirmation")
	_touche(KEY_ESCAPE)                                                  # Échap sur la carte = tout annuler.
	await _images()
	egal(appels, [""], "retour doit être appelé une seule fois avec \"\"")
	verifier(not arbre().paused, "La pause doit être rendue après annulation")
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	arbre().paused = false                                               # Rétablit la pause.


# Mode attente en « tres_grand » : rien ne sort de l'écran et la carte normale garde ses onglets.
func test_attente_tres_grand_et_carte_normale_onglets() -> void:
	var taille_avant := Reglages.taille_menus                            # Sauvegarde la taille de texte.
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde les découvertes.
	Reglages.changer_taille_menus("tres_grand")                          # Passe en très grand texte.
	Decouvertes.reinitialiser()                                          # Remet à zéro.
	Decouvertes.arriver("res://jeu/cartes/valcreux/champs.tscn")         # Découvre le nom le plus long.
	var carte := FenetreCarte.choisir_attente(lanceur, "Lysa", func(_id: String) -> void: pass)
	await _images(4)                                                     # Laisse tout se placer.
	_touche(KEY_E)                                                       # Ouvre le petit cadre de confirmation.
	await _images(3)                                                     # Laisse le cadre se placer.
	var ecran := lanceur.get_viewport().get_visible_rect()               # Rectangle de l'écran (640 x 360).
	verifier(ecran.encloses(carte.cadre.get_global_rect()), "Le cadre mode attente doit tenir dans l'écran")
	verifier(ecran.encloses(carte.plaque.get_global_rect()), "La plaque mode attente doit tenir dans l'écran")
	verifier(ecran.encloses(carte._cadre_confirm.get_global_rect()), "Le cadre de confirmation doit tenir dans l'écran")
	carte.fermer()                                                       # Ferme la carte attente.
	await _images()
	var normale := FenetreCarte.ouvrir(lanceur)                          # Ouvre la carte normale.
	await _images(3)                                                     # Laisse la bande d'onglets s'ajouter (deferred).
	verifier(normale.get_node_or_null("BandeOnglets") != null, "La carte normale doit garder sa bande d'onglets")
	normale.fermer()                                                     # Ferme la carte normale.
	Decouvertes.depuis_donnees(avant)                                    # Restaure les découvertes.
	Reglages.changer_taille_menus(taille_avant)                          # Restaure la taille de texte.
	arbre().paused = false                                               # Rétablit la pause.


# Bug 4 & 7 : La note en bas à droite reste dans le cadre (pas de sortie par le haut) et la carte suit taille_texte_changee.
func test_note_dans_cadre_et_taille_texte_dynamique() -> void:
	var taille_avant := Reglages.taille_menus                            # Sauvegarde la taille de texte.
	Reglages.changer_taille_menus("normal")                              # Démarre en taille normale.
	var carte := FenetreCarte.ouvrir(lanceur)                            # Ouvre la carte.
	await _images(3)
	verifier(carte.dessin.get_global_rect().encloses(carte._label_note.get_global_rect()), "La note déborde du parchemin en normal (%s)" % str(carte._label_note.get_global_rect()))
	var police_avant := carte._label_note.get_theme_font_size("font_size")
	Reglages.changer_taille_menus("tres_grand")                          # Change la taille de texte pendant que la carte est ouverte.
	await _images(3)
	var police_apres := carte._label_note.get_theme_font_size("font_size")
	verifier(police_apres > police_avant, "La carte n'a pas suivi Reglages.taille_texte_changee")
	verifier(carte.dessin.get_global_rect().encloses(carte._label_note.get_global_rect()), "La note déborde du parchemin en tres_grand (%s)" % str(carte._label_note.get_global_rect()))
	carte.fermer()                                                       # Ferme la carte.
	Reglages.changer_taille_menus(taille_avant)                          # Restaure la taille de texte.
	arbre().paused = false                                               # Rétablit la pause.
