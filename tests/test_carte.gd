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
	var taille_avant := Reglages.taille_texte                            # Sauvegarde la taille de texte.
	var avant := Decouvertes.vers_donnees()                              # Sauvegarde l'état des découvertes.
	Reglages.changer_taille_texte("tres_grand")                          # Passe en très grand texte.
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
	Reglages.changer_taille_texte(taille_avant)                          # Restaure la taille de texte.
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
