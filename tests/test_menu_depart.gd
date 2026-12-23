# test_menu_depart.gd : le MENU DE DÉPART (jeu/interface/menu_depart.gd) et le démarrage du jeu (jeu/jeu.gd).
# Vérifie :
#   - le menu s'affiche sur paysage vivant sans grande boîte, choix selon sauvegarde, petit « Développeur » ;
#   - la page Développeur mène au village d'essai, à Valcreux (libre) et aux étapes ;
#   - « Nouvelle partie » : l'ouverture, le créateur pendant le noir, puis Valcreux au matin ;
#   - le look enregistré par le créateur est rechargé au lancement ;
#   - F1..F12, clavier, souris, manette et menu pause (affichage du jeu caché derrière) fonctionnent.

extends TestBase                                                        # La base des tests (verifier, egal...).

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"             # Le vrai jeu.
const VILLAGE := VillageEssai.CHEMIN                                     # Le village d'essai.
const FICHIER_TEST := "user://test_menu_apparence.tres"                  # Un look enregistré, rien que pour ces tests.
const FICHIER_ABSENT := "user://test_menu_aucun_look.tres"               # Un fichier qui n'existe pas (aucun look enregistré).
const CartePartie := preload("res://jeu/interface/carte_partie.gd")     # Les cartes de partie.

var _sauve_horloge := []                                                 # L'horloge d'avant le test (rendue à la fin).
var quitte := false                                                      # Vrai si « Quitter » a été demandé.


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 4.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)               # L'heure limite.
	while Time.get_ticks_msec() < fin:                                    # Tant qu'on a le temps...
		if condition.call():                                              # ... c'est bon ?
			return true
		await arbre().process_frame                                       # ... sinon, image suivante.
	return condition.call()                                               # Dernier essai.


# La vraie scène de départ du jeu, avec le menu. "fichier" : où chercher le look enregistré.
func _jeu(fichier := FICHIER_ABSENT) -> Node:
	if _sauve_horloge.is_empty():                                         # (on note l'horloge, une fois par test)
		_sauve_horloge = [Horloge.heure, Horloge.jour, Horloge.en_pause]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FICHIER_ABSENT))   # (sûr : ce fichier n'existe pas)
	Sauvegarde.dossier = Sauvegarde.DOSSIER_TESTS                         # Les parties : celles des tests (jamais les vraies)...
	for f in DirAccess.get_files_at(Sauvegarde.DOSSIER_TESTS):           # ... et aucune au départ (pas de « Continuer »).
		DirAccess.remove_absolute(Sauvegarde.DOSSIER_TESTS + f)
	var jeu: Node = load("res://jeu/jeu.tscn").instantiate()              # La scène de départ...
	jeu.fichier_apparence = fichier                                       # (le look : celui du test)
	jeu.quitter_le_jeu = func(): quitte = true                            # (« Quitter » ne ferme pas les tests)
	lanceur.add_child(jeu)                                                # ... lancée.
	return jeu


# Remet tout comme avant le test (horloge, vitesse, pause, fichier de test).
func _remettre() -> void:
	Engine.time_scale = 1.0                                               # Vitesse normale.
	arbre().paused = false                                                # Pas de pause.
	if not _sauve_horloge.is_empty():                                     # L'horloge d'avant.
		Horloge.heure = _sauve_horloge[0]
		Horloge.jour = _sauve_horloge[1]
		Horloge.en_pause = _sauve_horloge[2]
	_sauve_horloge = []                                                   # (prêt pour le test suivant)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FICHIER_TEST))   # Le fichier de test s'en va.
	Sauvegarde.emplacement_actif = 0                                      # Plus de partie en cours (« Nouvelle partie » en a créé une)...
	for f in DirAccess.get_files_at(Sauvegarde.DOSSIER_TESTS):           # ... et ses sauvegardes de test s'en vont.
		DirAccess.remove_absolute(Sauvegarde.DOSSIER_TESTS + f)


# « Nouvelle partie » dans l'emplacement 1 (comme le joueur : le choix, puis l'emplacement) : l'histoire commence.
func _nouvelle_partie(jeu: Node) -> void:
	jeu.menu.activer(_numero(jeu.menu, "nouvelle"))                       # « Nouvelle partie »...
	jeu.menu.activer(_numero(jeu.menu, "nouvelle:1"))                     # ... emplacement 1 (vide).


# Le chemin de la carte affichée (ou "" s'il n'y a pas encore de monde).
func _carte(jeu: Node) -> String:
	var monde: Monde = jeu.monde                                          # Le monde du jeu...
	if monde == null or monde.zone == null:                               # (pas encore de monde)
		return ""
	return monde.zone.scene_file_path                                     # ... et sa carte.


# Le numéro d'un choix (par son nom) dans la page affichée du menu.
func _numero(menu: MenuDepart, id: String) -> int:
	for i in menu.entrees.size():                                         # On cherche dans la liste...
		if menu.entrees[i]["id"] == id:                                   # ... le bon nom.
			return i
	return -1                                                             # (Pas trouvé.)


# Simule l'appui d'une touche, envoyé au jeu comme un vrai appui (il passe par l'interface, puis par le jeu).
func _touche(touche: Key) -> void:
	var appui := InputEventKey.new()                                      # Un appui de touche...
	appui.keycode = touche                                                # ... sur cette touche...
	appui.physical_keycode = touche                                       # ... (même place sur le clavier)...
	appui.pressed = true                                                  # ... enfoncée.
	lanceur.get_viewport().push_input(appui)                              # Le jeu le reçoit.


# Un look reconnaissable (corps féminin, coiffure n° 5), enregistré dans le fichier de test.
func _look_enregistre() -> ApparenceHeros:
	var look := ApparenceHeros.par_defaut()                               # Le look de base...
	look.choix["corps"] = 1                                               # ... corps féminin...
	look.choix["coiffure"] = 5                                            # ... coiffure n° 5.
	look.construire()                                                     # (liste des calques)
	look.sauver(FICHIER_TEST)                                             # Enregistré.
	return look


# ------------------------------------------------------------------ LE MENU AU DÉMARRAGE

# Au lancement : paysage vivant sans grande boîte, choix selon sauvegarde, et page Développeur pour les raccourcis.
func test_menu_au_demarrage() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu                                       # Le menu du jeu.
	verifier(menu != null and is_instance_valid(menu) and menu.is_inside_tree(), "Le menu de départ ne s'affiche pas au lancement")
	verifier(jeu.monde == null, "Le monde démarre derrière le menu (il doit attendre le choix)")
	if menu == null:
		_remettre()
		return
	egal(menu.page, "principal", "Le menu ne s'ouvre pas sur la page principale")
	verifier(menu.paysage_vivant != null and menu.fond_decor != null and menu.fond_decor.visible, "Le paysage vivant doit être visible derrière le menu")
	verifier(menu.accueil_conteneur.visible and not menu.centre.visible, "L'accueil doit s'afficher sans grande boîte")
	egal(menu.accueil_titre.text, "ODYSSEY", "Le grand titre sur le paysage")
	var noms := menu.entrees.map(func(e): return e["texte"])              # Les textes des choix.
	egal(noms, ["Nouvelle partie", "Charger une partie", "Réglages", "Quitter", "Développeur"], "Les choix du menu sans sauvegarde")
	egal(menu.entrees[menu.choix]["id"], "nouvelle", "« Nouvelle partie » doit être choisie d'avance sans sauvegarde")
	verifier(not menu.entrees[_numero(menu, "charger")]["actif"], "« Charger une partie » doit être désactivé sans sauvegarde")
	egal(menu.boutons.size(), 5, "Il n'y a pas un bouton par choix")
	var version := MenuDepart.texte_version()                              # La version (VERSION.txt)...
	verifier(version.begins_with("v0.") and "mise à jour" in version, "La version du jeu n'est pas lue dans VERSION.txt : « %s »" % version)
	verifier(version in menu.aide.text, "La version n'est pas affichée dans l'aide du menu")
	egal(MenuDepart.texte_version("res://fichier_absent.txt"), "", "Sans VERSION.txt, rien ne doit s'afficher")
	verifier(menu.accueil_triangle.visible, "La petite flèche doit être visible devant le choix actif")
	egal(menu.titre.text, "ODYSSEY", "Le titre du menu")
	_remettre()


# Page Développeur : Village d'essai est choisi d'avance ; Entrée le lance tout de suite.
func test_entree_lance_le_village() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	jeu.menu.activer(_numero(jeu.menu, "developpeur"))                    # Ouvre la page Développeur.
	await arbre().process_frame
	egal(jeu.menu.page, "developpeur", "« Développeur » n'ouvre pas sa page")
	egal(jeu.menu.entrees.map(func(e): return e["id"]), ["village", "valcreux", "etapes", "retour"], "Les choix de la page Développeur")
	egal(jeu.menu.entrees[jeu.menu.choix]["id"], "village", "« Village d'essai » n'est pas choisi d'avance dans Développeur")
	_touche(KEY_ENTER)                                                    # Entrée...
	var ok: bool = await _attendre(func(): return _carte(jeu) == VILLAGE) # ... le village d'essai ?
	verifier(ok, "Entrée sur Développeur ne lance pas le village d'essai (carte : « %s »)" % _carte(jeu))
	await arbre().process_frame
	verifier(jeu.menu == null, "Le menu reste ouvert après le choix")
	if jeu.monde:
		egal(jeu.monde.heros.case, VillageEssai.DEPART, "Mauvaise case d'arrivée dans le village")
	_remettre()


# Flèche du bas sur Développeur puis Entrée : Valcreux (libre) ; et navigation principale saute Charger grisé.
func test_fleches_puis_entree() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	_touche(KEY_DOWN)                                                     # Sur principal sans sauvegarde : saute Charger grisé -> Réglages.
	await arbre().process_frame
	egal(jeu.menu.entrees[jeu.menu.choix]["id"], "reglages", "La flèche du bas ne saute pas Charger grisé vers Réglages")
	jeu.menu.activer(_numero(jeu.menu, "developpeur"))                    # Page Développeur.
	await arbre().process_frame
	_touche(KEY_DOWN)                                                     # Bas : « Valcreux (libre) »...
	await arbre().process_frame
	egal(jeu.menu.entrees[jeu.menu.choix]["id"], "valcreux", "La flèche du bas ne passe pas à Valcreux (libre)")
	_touche(KEY_ENTER)                                                    # ... Entrée.
	var ok: bool = await _attendre(func(): return _carte(jeu) == VALCREUX)
	verifier(ok, "Bas puis Entrée ne lance pas Valcreux (carte : « %s »)" % _carte(jeu))
	_remettre()


# Chaque choix de la page Développeur et Quitter mènent au bon endroit.
func test_chaque_choix() -> void:
	var attendus := {"village": VILLAGE, "valcreux": VALCREUX}            # Choix -> carte d'arrivée.
	for id in attendus:
		var jeu := _jeu()
		await arbre().process_frame
		jeu.menu.activer(_numero(jeu.menu, "developpeur"))
		await arbre().process_frame
		jeu.menu.activer(_numero(jeu.menu, id))                           # On valide ce choix (comme un clic).
		var ok: bool = await _attendre(func(): return _carte(jeu) == attendus[id])
		verifier(ok, "« %s » ne mène pas à %s (carte : « %s »)" % [id, attendus[id], _carte(jeu)])
		verifier(ok and not jeu.monde.heros_bloque(), "« %s » : le héros est bloqué en arrivant" % id)
		jeu.free()                                                        # (On range avant le choix suivant.)
	var jeu := _jeu()                                                     # « Quitter » : le jeu se ferme.
	await arbre().process_frame
	quitte = false
	jeu.menu.activer(_numero(jeu.menu, "quitter"))
	verifier(quitte, "« Quitter » ne ferme pas le jeu")
	_remettre()


# « Aller à une étape » (dans Développeur) : une page avec « (bientôt) » (grisé) et « Retour » ; Retour revient à Développeur puis au menu.
func test_page_etapes() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	menu.activer(_numero(menu, "developpeur"))
	await arbre().process_frame
	menu.activer(_numero(menu, "etapes"))                                 # On ouvre la page des étapes.
	egal(menu.page, "etapes", "« Aller à une étape » n'ouvre pas sa page")
	var bientot := _numero(menu, "")                                      # Le message « (bientôt) »...
	verifier(bientot >= 0 and menu.entrees[bientot]["texte"] == "(bientôt)" and menu.boutons[bientot].disabled, "Pas de « (bientôt) » grisé dans la page des étapes")
	egal(menu.entrees[menu.choix]["id"], "retour", "La page des étapes ne se place pas sur « Retour »")
	menu.deplacer(1)                                                      # (On ne peut pas aller sur le message grisé.)
	egal(menu.entrees[menu.choix]["id"], "retour", "On peut choisir « (bientôt) »")
	verifier(jeu.monde == null, "La page des étapes lance le jeu")
	_touche(KEY_BACKSPACE)                                                # Retour arrière : page Développeur...
	await arbre().process_frame
	egal(menu.page, "developpeur", "Retour arrière depuis étapes ne revient pas à Développeur")
	egal(menu.entrees[menu.choix]["id"], "etapes", "En revenant, le choix n'est pas « Aller à une étape »")
	_touche(KEY_BACKSPACE)                                                # Retour arrière : page principale...
	await arbre().process_frame
	egal(menu.page, "principal", "Retour arrière depuis Développeur ne revient pas à la page principale")
	_remettre()


# « Réglages » : la taille du texte et le zoom changent (et le menu suit la taille du texte).
func test_page_reglages() -> void:
	var sauve := [Reglages.taille_texte, Reglages.taille_menus, Reglages.zoom]   # Les réglages d'avant (rendus à la fin).
	Reglages.changer_taille_texte("petit")                                # (On part de « petit ».)
	Reglages.changer_taille_menus("petit")
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	menu.activer(_numero(menu, "reglages"))                               # La page des réglages.
	await arbre().process_frame
	var taille_avant: int = menu.boutons[0].get_theme_font_size("font_size")   # La police des choix en « petit ».
	egal(menu.page, "reglages", "« Réglages » n'ouvre pas sa page")
	egal(menu.entrees[menu.choix]["id"], "taille_texte", "La page des réglages ne commence pas par le texte des dialogues")
	_touche(KEY_RIGHT)                                                    # Droite : la taille suivante.
	await arbre().process_frame
	egal(Reglages.taille_texte, "normal", "Droite ne change pas la taille du texte")
	verifier(menu.boutons[0].text.contains("Normal"), "Le choix ne montre pas la nouvelle taille (« %s »)" % menu.boutons[0].text)
	verifier(menu.boutons[0].get_theme_font_size("font_size") == taille_avant, "Le menu ne doit pas changer quand taille_texte change")
	verifier(menu._apercu_exemple_dialogues.text.contains("Normal"), "L'aperçu des dialogues ne se met pas à jour")
	menu.deplacer(1)                                                      # Ligne suivante : texte des menus.
	egal(menu.entrees[menu.choix]["id"], "taille_menus", "La deuxième ligne n'est pas le texte des menus")
	_touche(KEY_RIGHT)                                                    # Droite : menus -> Normal.
	await arbre().process_frame
	egal(Reglages.taille_menus, "normal", "Droite ne change pas le texte des menus")
	verifier(menu.boutons[1].text.contains("Normal"), "Le choix menus ne montre pas la nouvelle taille (« %s »)" % menu.boutons[1].text)
	verifier(menu.boutons[1].get_theme_font_size("font_size") > taille_avant, "Le menu ne suit pas taille_menus")
	menu.deplacer(1)                                                      # Le zoom...
	var zoom_avant := Reglages.zoom
	menu.activer(menu.choix)                                              # ... Entrée : le zoom suivant.
	verifier(Reglages.zoom != zoom_avant, "Le zoom ne change pas")
	menu.activer(_numero(menu, "retour"))                                 # Retour.
	egal(menu.page, "principal", "« Retour » ne revient pas à la page principale")
	Reglages.changer_taille_texte(sauve[0])                               # On rend les réglages.
	Reglages.changer_taille_menus(sauve[1])
	Reglages.changer_zoom(sauve[2])
	_remettre()


# ------------------------------------------------------------------ LE LOOK ENREGISTRÉ

# Le look enregistré par le créateur est rechargé au lancement (village comme Valcreux).
func test_look_recharge_au_lancement() -> void:
	var look := _look_enregistre()                                        # Un look enregistré...
	for id in ["village", "valcreux"]:
		var jeu := _jeu(FICHIER_TEST)                                     # ... et le jeu lancé avec ce fichier.
		await arbre().process_frame
		jeu.menu.activer(_numero(jeu.menu, "developpeur"))
		await arbre().process_frame
		jeu.menu.activer(_numero(jeu.menu, id))
		await arbre().process_frame
		var heros: Heros = jeu.monde.heros if jeu.monde else null
		verifier(heros != null and heros.look != null, "« %s » : le look enregistré n'est pas rechargé" % id)
		if heros and heros.look:
			egal(heros.look.choix, look.choix, "« %s » : le héros n'a pas le look enregistré" % id)
		jeu.free()
	var jeu := _jeu(FICHIER_ABSENT)                                       # Aucun look enregistré : le dessin de base.
	await arbre().process_frame
	jeu.menu.activer(_numero(jeu.menu, "developpeur"))
	await arbre().process_frame
	jeu.menu.activer(_numero(jeu.menu, "village"))
	await arbre().process_frame
	verifier(jeu.monde.heros.look == null and jeu.monde.heros.dossier_apparence == jeu.DESSIN_HEROS, "Sans look enregistré, le héros n'a pas le dessin de base")
	_remettre()


# ------------------------------------------------------------------ COMMENCER L'HISTOIRE

# « Commencer l'histoire » : noir tout de suite, l'ouverture de nuit, le créateur PENDANT le noir,
# puis Valcreux au matin, avec le look choisi (enregistré), et le héros libre.
func test_commencer_histoire() -> void:
	var jeu := _jeu(FICHIER_TEST)
	await arbre().process_frame
	Engine.time_scale = 8.0                                               # (En accéléré : la scène dure ~30 secondes.)
	_nouvelle_partie(jeu)                                                 # On commence l'histoire (nouvelle partie).
	egal(_carte(jeu), VALCREUX, "L'histoire ne commence pas à Valcreux")
	var scene: Cinematique = jeu.monde.zone.get_node_or_null("SceneOuverture") if jeu.monde else null
	verifier(scene != null and scene.en_cours, "La scène d'ouverture ne se joue pas")
	if scene == null:
		_remettre()
		return
	verifier(scene.voile.color.a >= 0.99, "On voit Valcreux avant la scène (l'écran devrait être noir tout de suite)")
	var createur := [null]                                                # Le créateur, quand il s'ouvre.
	var createur_ouvert := func():                                        # (Le créateur est-il ouvert ?)
		for n in jeu.monde.get_children():
			if n is CreateurPersonnage:
				createur[0] = n
		return createur[0] != null
	var ok: bool = await _attendre(createur_ouvert, 8.0)
	verifier(ok, "Le créateur de personnage ne s'ouvre pas pendant l'ouverture")
	if not ok:
		_remettre()
		return
	verifier(scene.journal.has("sept_lumieres") and scene.journal.has("texte_ecran"), "Le créateur s'ouvre avant les sept lumières et « Pardonnez-nous. »")
	verifier(not scene.journal.has("emote"), "Le créateur s'ouvre après le réveil du héros (il doit venir pendant le noir)")
	verifier(scene.voile.color.a >= 0.99, "L'écran n'est pas noir derrière le créateur")
	var look := ApparenceHeros.par_defaut()                               # Le joueur choisit un look...
	look.choix["coiffure"] = 9                                            # (coiffure n° 9)
	look.construire()
	createur[0].look = look
	createur[0].commencer()                                               # ... et appuie sur « Commencer ».
	var numero_scene := scene.get_instance_id()                           # (Le numéro de la scène : elle sera rangée à la fin.)
	var finie: bool = await _attendre(func(): return instance_from_id(numero_scene) == null or not (instance_from_id(numero_scene) as Cinematique).en_cours, 8.0)
	Engine.time_scale = 1.0
	verifier(finie, "La scène d'ouverture ne finit pas après le créateur")
	verifier(absf(Horloge.heure - 7.0) < 0.25, "Ce n'est pas le matin à la fin de l'ouverture (heure : %s)" % Horloge.heure)
	verifier(not jeu.monde.heros_bloque(), "Le héros est bloqué après l'ouverture")
	egal(jeu.monde.heros.look.choix.get("coiffure"), 9, "Le héros n'a pas le look choisi dans le créateur")
	var relu := ApparenceHeros.charger_fichier(FICHIER_TEST)              # Le look est enregistré ?
	verifier(relu != null and relu.choix.get("coiffure") == 9, "Le look choisi n'est pas enregistré")
	verifier((jeu.monde.hud.get_parent() as CanvasLayer).visible, "Les cœurs ne reviennent pas après le créateur")
	_remettre()


# ------------------------------------------------------------------ F1 / F2 PARTOUT

# F2 depuis le menu : le village d'essai ; F1 pendant l'ouverture : Valcreux, scène arrêtée, héros libre.
func test_touches_depuis_le_menu_et_l_histoire() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	_touche(KEY_F2)                                                       # F2 dans le menu...
	var ok: bool = await _attendre(func(): return _carte(jeu) == VILLAGE)
	verifier(ok, "F2 ne marche pas depuis le menu (carte : « %s »)" % _carte(jeu))
	verifier(jeu.menu == null, "Le menu reste ouvert après F2")
	jeu.free()
	jeu = _jeu()                                                          # L'histoire...
	await arbre().process_frame
	_nouvelle_partie(jeu)
	await arbre().create_timer(0.5).timeout                               # ... déjà commencée...
	_touche(KEY_F1)                                                       # ... F1 au milieu.
	ok = await _attendre(func(): return not jeu.monde.en_voyage and arbre().get_nodes_in_group("cinematiques").is_empty())
	verifier(ok, "F1 n'arrête pas la scène d'ouverture")
	verifier(not jeu.monde.heros_bloque(), "Après F1 au milieu de l'ouverture, le héros est bloqué")
	egal(_carte(jeu), VALCREUX, "F1 pendant l'ouverture ne mène pas à Valcreux")
	egal(Horloge.en_pause, _sauve_horloge[2], "Après F1 au milieu de l'ouverture, l'horloge reste arrêtée")
	_remettre()


# Bug signalé le 2026-12-07 : le cadre noir s'agrandissait sur « Aller à une étape de l'histoire ».
# Tous les boutons d'une sous-page encadrée doivent garder la même largeur.
func test_cadre_ne_change_pas_de_largeur() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	menu.afficher_page("developpeur")
	await arbre().process_frame
	var largeurs := []                                                    # La largeur des boutons pour chaque choix.
	for i in menu.boutons.size():                                         # On passe sur chaque choix...
		menu.choix = i
		menu._maj_selection()
		largeurs.append(menu.boutons[0].custom_minimum_size.x)            # ... et on note la largeur.
		for b in menu.boutons:                                            # (Le texte tient dans le bouton.)
			var police: Font = b.get_theme_font("font")
			var texte := police.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
			verifier(texte <= b.custom_minimum_size.x, "Le texte « %s » dépasse de son bouton" % b.text)
	egal(largeurs.min(), largeurs.max(), "La largeur du cadre change selon le choix")
	_remettre()


# Rapport du 08/12 : toutes les sous-pages encadrées gardent la même taille (titre et choix).
func test_meme_taille_sur_toutes_les_pages() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	MenuDepart._ajustements_communs.clear()                               # (on repart de zéro)
	menu.afficher_page("developpeur")
	await arbre().process_frame
	var titre_ref: int = menu.titre.get_theme_font_size("font_size")     # ... sa taille de titre...
	var choix_ref: int = menu.boutons[0].get_theme_font_size("font_size") # ... et de choix.
	menu.ajustement = 1.0                                                 # (une page plus courte voudrait grandir...)
	for p in ["reglages", "son", "charger", "etapes"]:                    # Chaque autre sous-page :
		menu.afficher_page(p)
		await arbre().process_frame
		egal(menu.titre.get_theme_font_size("font_size"), titre_ref, "Page « %s » : le titre n'a pas la même taille" % p)
		egal(menu.boutons[0].get_theme_font_size("font_size"), choix_ref, "Page « %s » : les choix n'ont pas la même taille" % p)
	_remettre()


# 23/12 : changer de choix (survol ou clavier) ne doit JAMAIS déplacer un bouton.
func test_survol_ne_deplace_rien() -> void:
	var jeu := _jeu()                                                     # Le jeu, avec son menu.
	for nom in ["principal", "developpeur", "reglages", "son", "etapes"]: # Toutes les pages.
		jeu.menu.afficher_page(nom)
		for _i in 3:                                                      # (les conteneurs se rangent)
			await arbre().process_frame
		var avant: Array = jeu.menu.boutons.map(func(b): return b.get_global_rect())   # Où sont les boutons.
		for i in jeu.menu.boutons.size():                                 # La souris passe sur chacun.
			jeu.menu._survol(i)
		for _i in 3:
			await arbre().process_frame
		for i in avant.size():
			var apres: Rect2 = jeu.menu.boutons[i].get_global_rect()
			verifier(absf(apres.position.y - avant[i].position.y) < 1.5 and absf(apres.size.y - avant[i].size.y) < 1.5, "Page « %s » : le bouton %d bouge au survol (%s puis %s)" % [nom, i, avant[i], apres])
	jeu.queue_free()                                                      # On range.
	_remettre()


# 23/12 (trouvé par le robot joueur) : « Nouvelle partie » ouvrait une page VIDE, la boîte défilante avait une hauteur de 0.
# On vérifie ce que le joueur VOIT : chaque carte et chaque bouton tient dans la partie visible de la boîte défilante.
func test_cartes_visibles_a_l_ecran() -> void:
	var jeu := _jeu()                                                     # Le jeu, avec son menu.
	await arbre().process_frame
	for nom in ["nouvelle", "charger", "effacer"]:                        # Les pages qui montrent les parties.
		jeu.menu.afficher_page(nom)
		for _i in 3:                                                      # (les conteneurs se rangent)
			await arbre().process_frame
		var visible_ici: Rect2 = jeu.menu.scroll_liste.get_global_rect().grow(1.0)   # Ce que la boîte laisse voir.
		for b in jeu.menu.boutons:
			verifier(visible_ici.encloses(b.get_global_rect()), "Page « %s » : un choix est caché (%s hors de %s)" % [nom, b.get_global_rect(), visible_ici])
	jeu.queue_free()                                                      # On range.
	_remettre()


# Grandes cartes de parties : image du lieu, équipe, pastille Jour/Nuit, emplacement vide, navigation ← → et très grand texte.
func test_cartes_parties() -> void:
	var sauve_texte := Reglages.taille_menus                             # Réglage du texte des menus d'avant.
	var jeu := _jeu()                                                     # Lance le menu (dans le dossier de test).
	await arbre().process_frame
	var look := _look_enregistre()                                        # Un look de héros enregistré.
	var d1 := Sauvegarde.donnees_actuelles("zone")                        # Partie 1 : de jour, auto, avec Lysa.
	d1["emplacement"] = 1
	d1["zone"] = {"chemin": VALCREUX, "nom": "Valcreux", "donjon": false}
	d1["horloge"] = {"jour": 2, "heure": 15.584}
	d1["duree_jeu"] = 0.0
	d1["apparence"] = {"choix": look.choix.duplicate(true)}
	d1["etat_heros"] = {"pv": 60, "coeurs_max": 3, "systemes": {"Progression": {"compagnons": {"Lysa": {"niveau": 1, "xp": 0}}}}}
	Sauvegarde.ecrire(Sauvegarde.chemin(1), d1)
	var d2 := Sauvegarde.donnees_actuelles("manuelle")                    # Partie 2 : de nuit, sans compagnon.
	d2["emplacement"] = 2
	d2["zone"] = {"chemin": VALCREUX, "nom": "Champs · le moulin", "donjon": false}
	d2["horloge"] = {"jour": 1, "heure": 22.0}
	d2["duree_jeu"] = 2880.0
	Sauvegarde.ecrire(Sauvegarde.chemin(2), d2)
	var menu: MenuDepart = jeu.menu
	menu.afficher_page("nouvelle")                                        # Page « nouvelle » : 3 cartes + Retour.
	await arbre().process_frame
	verifier(menu.boutons[0] is CartePartie and menu.boutons[1] is CartePartie and menu.boutons[2] is CartePartie, "Les 3 emplacements ne sont pas des CartePartie")
	verifier(not (menu.boutons[3] is CartePartie), "Le bouton Retour ne doit pas être une carte")
	var c1 := menu.boutons[0] as CartePartie
	var c2 := menu.boutons[1] as CartePartie
	var c3 := menu.boutons[2] as CartePartie
	egal(c1._label_pastille.text, "☀ Jour", "La partie de jour n'affiche pas « ☀ Jour »")
	verifier(c1._label_lieu.text.contains("Valcreux") and c1._label_lieu.text.contains("(auto)"), "Le lieu ou « (auto) » manque sur la carte 1")
	verifier(c1._label_details.text.contains("Jour 2, 15:35") and c1._label_details.text.contains("0 min de jeu"), "Les détails de la carte 1 sont faux")
	egal(c1._equipe_noeud.get_child_count(), 2, "La carte 1 doit afficher le héros et Lysa")
	egal(c2._label_pastille.text, "☾ Nuit", "La partie de nuit n'affiche pas « ☾ Nuit »")
	verifier(c2._voile_nuit != null, "La carte de nuit n'est pas assombrie")
	egal(c2._equipe_noeud.get_child_count(), 1, "La carte 2 ne doit afficher que le héros")
	verifier(c3.est_vide and c3._label_vide.text == "+ Nouvelle partie", "L'emplacement vide sur « nouvelle » n'affiche pas « + Nouvelle partie »")
	_touche(KEY_RIGHT)                                                    # Navigation ← → entre les cartes.
	await arbre().process_frame
	egal(menu.choix, 1, "Flèche droite ne passe pas à la carte suivante")
	_touche(KEY_LEFT)
	await arbre().process_frame
	egal(menu.choix, 0, "Flèche gauche ne revient pas à la carte précédente")
	menu.afficher_page("charger")                                         # Page « charger » : vide grisé.
	await arbre().process_frame
	var c3_charger := menu.boutons[2] as CartePartie
	verifier(c3_charger.est_vide and c3_charger.disabled and c3_charger._label_vide.text == "Vide", "Sur « charger », l'emplacement vide doit être grisé et afficher « Vide »")
	Reglages.changer_taille_menus("tres_grand")                           # Très grand texte : tout tient dans l'écran.
	await arbre().process_frame
	var besoin := menu.colonne.get_combined_minimum_size()
	var ecran := menu.get_viewport().get_visible_rect().size
	verifier(besoin.x <= ecran.x and besoin.y <= ecran.y + menu.centre.offset_bottom, "En très grand texte, la page des cartes dépasse de l'écran")
	Reglages.changer_taille_menus(sauve_texte)
	_remettre()


# 22/12 (Issouf : menus gros et lisibles) : sur l'accueil sans boîte et chaque sous-page, à chaque taille de texte
# et sur 3 formes d'écran, tout reste dans l'écran, aucune page ne défile, et le texte ne descend jamais sous 9 px.
func test_rien_ne_sort_de_l_ecran() -> void:
	var avant := Reglages.taille_menus                                    # La taille des menus d'avant (rendue à la fin).
	for ecran in [Vector2i(640, 360), Vector2i(640, 400), Vector2i(768, 432)]:   # Les 3 écrans d'Issouf.
		var vue := SubViewport.new()                                      # Un écran imposé.
		vue.size = ecran
		lanceur.add_child(vue)
		for t in Reglages.TAILLES_TEXTE:                                  # Chaque taille de texte :
			Reglages.taille_menus = t                                     # (sans enregistrer)
			var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # le menu, dans cet écran.
			vue.add_child(menu)
			menu.afficher_page("principal")
			for i in 3:
				await arbre().process_frame
			var nom_acc := "%s / %s / principal" % [str(ecran), t]
			verifier(Rect2(Vector2.ZERO, ecran).encloses(menu.accueil_titre.get_global_rect()), "%s : titre sort de l'écran" % nom_acc)
			for b in menu.boutons:
				verifier(Rect2(Vector2.ZERO, ecran).encloses(b.get_global_rect().grow(-1.0)), "%s : « %s » sort de l'écran" % [nom_acc, b.text])
				verifier(b.get_theme_font_size("font_size") >= 9, "%s : texte sous 9 px" % nom_acc)
			for page in ["developpeur", "reglages", "affichage", "son"]:  # Chaque sous-page encadrée :
				menu.afficher_page(page)
				for i in 3:                                               # (le temps de se mettre en place)
					await arbre().process_frame
				var nom := "%s / %s / %s" % [str(ecran), t, page]         # Pour savoir où ça casse.
				var cadre := menu.cadre.get_global_rect()                 # Le cadre de la page.
				verifier(Rect2(Vector2.ZERO, ecran).encloses(cadre), "%s : le cadre sort de l'écran %s" % [nom, str(cadre)])
				verifier(menu.liste.get_combined_minimum_size().y <= menu.scroll_liste.size.y + 1.0, "%s : la page défile alors que tout doit tenir (liste=%s, scroll=%s)" % [nom, menu.liste.get_combined_minimum_size().y, menu.scroll_liste.size.y])
				for n in menu.entrees.size():                             # On passe sur tous les choix, avec la flèche du bas :
					menu.deplacer(1)
					for i in 2:
						await arbre().process_frame
					var b := menu.boutons[menu.choix].get_global_rect().grow(-1.0)   # Le choix en cours (à 1 pixel près).
					verifier(cadre.encloses(b), "%s : « %s » sort du cadre" % [nom, menu.entrees[menu.choix]["id"]])
					verifier(menu.boutons[menu.choix].get_theme_font_size("font_size") >= 9, "%s : texte sous 9 px" % nom)
					if menu.scroll_liste.is_ancestor_of(menu.boutons[menu.choix]):   # Dans la partie qui défile :
						verifier(menu.scroll_liste.get_global_rect().encloses(b), "%s : « %s » est coupé" % [nom, menu.entrees[menu.choix]["id"]])
			menu.free()                                                   # On range.
		vue.free()
	Reglages.taille_menus = avant                                         # La taille d'avant revient.
	Reglages.taille_texte_changee.emit()


# 23/12 : le cadre garde la même largeur et la même place sur toutes les sous-pages (il ne bouge pas).
func test_cadre_fixe_entre_pages() -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i(640, 360)
	lanceur.add_child(vue)
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	vue.add_child(menu)
	menu.afficher_page("developpeur")
	await arbre().process_frame
	await arbre().process_frame
	var rect_ref := menu.cadre.get_global_rect()                          # Cadre de référence (sous-page).
	for p in ["reglages", "affichage", "son", "etapes", "confirmer"]:
		menu.afficher_page(p)
		await arbre().process_frame
		await arbre().process_frame
		var rect_p := menu.cadre.get_global_rect()
		verifier(rect_ref.position.distance_to(rect_p.position) <= 1.0 and rect_ref.size.distance_to(rect_p.size) <= 1.0, "Page « %s » : le cadre a bougé (%s au lieu de %s)" % [p, str(rect_p), str(rect_ref)])
	vue.free()


# 23/12 : après Réglages, le menu principal garde la même taille de texte (pas rétréci).
func test_retour_reglages_garde_taille() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	var taille_avant: int = menu.boutons[0].get_theme_font_size("font_size")
	var titre_avant: int = menu.accueil_titre.get_theme_font_size("font_size")
	menu.activer(_numero(menu, "reglages"))
	await arbre().process_frame
	menu.activer(_numero(menu, "retour"))
	await arbre().process_frame
	egal(menu.boutons[0].get_theme_font_size("font_size"), taille_avant, "Après Réglages, la taille des boutons a changé")
	egal(menu.accueil_titre.get_theme_font_size("font_size"), titre_avant, "Après Réglages, la taille du titre a changé")
	_remettre()


# 23/12 : l'aperçu du zoom a son pivot centré sur la boîte quand elle prend sa taille.
func test_apercu_zoom_centre() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	menu.activer(_numero(menu, "reglages"))
	await arbre().process_frame
	await arbre().process_frame
	var attendu := menu._apercu_boite_carte.size * 0.5
	verifier(attendu.x > 0.0 and attendu.y > 0.0, "La boîte d'aperçu n'a pas pris sa taille")
	verifier(menu._apercu_image.pivot_offset.distance_to(attendu) <= 0.5, "Le pivot de l'aperçu n'est pas centré (%s vs %s)" % [str(menu._apercu_image.pivot_offset), str(attendu)])
	_remettre()


# 23/12 : en pause à 640x360 en très grand, toutes les entrées tiennent sans défiler.
func test_pause_sans_defilement() -> void:
	var avant := Reglages.taille_menus
	Reglages.taille_menus = "tres_grand"
	var vue := SubViewport.new()
	vue.size = Vector2i(640, 360)
	lanceur.add_child(vue)
	var pause: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	pause.mode = "pause"
	vue.add_child(pause)
	await arbre().process_frame
	await arbre().process_frame
	verifier(Rect2(Vector2.ZERO, Vector2(640, 360)).encloses(pause.cadre.get_global_rect()), "Pause : le cadre sort de l'écran")
	verifier(pause.liste.get_combined_minimum_size().y <= pause.scroll_liste.size.y + 1.0, "Pause : la liste défile alors que tout doit tenir")
	pause.fermer()
	vue.free()
	Reglages.taille_menus = avant
	Reglages.taille_texte_changee.emit()


# 23/12 : en « normal », les boutons des sous-pages font 14 px, ~60 % du cadre (centrés sur Développeur/Pause),
# et les lignes se partagent la hauteur libre ; l'accueil reste sans grande boîte.
func test_boutons_60_pourcent_et_partage_hauteur() -> void:
	var avant := Reglages.taille_menus
	Reglages.taille_menus = "normal"
	var vue := SubViewport.new()
	vue.size = Vector2i(640, 360)
	lanceur.add_child(vue)
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	vue.add_child(menu)
	await arbre().process_frame
	await arbre().process_frame
	verifier(menu.accueil_conteneur.visible and not menu.centre.visible, "L'accueil principal doit rester sans grande boîte")
	menu.afficher_page("developpeur")
	await arbre().process_frame
	await arbre().process_frame
	egal(menu.boutons[0].get_theme_font_size("font_size"), 14, "En normal, les boutons doivent faire 14 px")
	var l_cadre := menu.cadre.size.x
	for b in menu.boutons:
		if b.get_parent() == menu.liste:
			verifier(absf(b.size.x - l_cadre * 0.60) <= 2.0, "Développeur : bouton doit faire ~60 %% du cadre (%s vs %s)" % [b.size.x, l_cadre * 0.60])
			verifier(b.size.y <= 34.5, "Développeur : hauteur de ligne > 34 px (%s)" % b.size.y)
	egal(menu.liste.alignment, BoxContainer.ALIGNMENT_CENTER, "Développeur : les lignes doivent être centrées en hauteur")
	menu.afficher_page("reglages")
	await arbre().process_frame
	await arbre().process_frame
	egal(menu.liste.alignment, BoxContainer.ALIGNMENT_BEGIN, "Réglages : les lignes doivent être collées en haut")
	menu.free()
	var pause: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	pause.mode = "pause"
	vue.add_child(pause)
	await arbre().process_frame
	await arbre().process_frame
	for b in pause.boutons:
		verifier(absf(b.size.x - pause.cadre.size.x * 0.60) <= 2.0, "Pause : bouton doit faire ~60 %% du cadre")
		verifier(absf(b.size.y - 34.0) <= 0.5, "Pause (5 lignes) : hauteur de ligne doit être 34 px (%s)" % b.size.y)
	egal(pause.liste.alignment, BoxContainer.ALIGNMENT_CENTER, "Pause : les lignes doivent être centrées en hauteur")
	pause.fermer()
	vue.free()
	Reglages.taille_menus = avant
	Reglages.taille_texte_changee.emit()


# Point 4 : F1 à F12 fonctionnent toujours depuis le menu de départ (Valcreux, village, bacs, météo, heure).
func test_f1_a_f12_depuis_le_menu() -> void:
	var sauve_forcee := Meteo.forcee
	var jeu := _jeu()
	await arbre().process_frame
	var h_avant := Horloge.heure
	_touche(KEY_F12)
	await arbre().process_frame
	verifier(absf(fposmod(Horloge.heure - h_avant, 24.0) - 2.0) < 0.25, "F12 depuis le menu doit avancer l'horloge de 2 heures")
	var m_avant := Meteo.forcee
	_touche(KEY_F11)
	await arbre().process_frame
	verifier(Meteo.forcee != m_avant, "F11 depuis le menu doit changer la météo forcée")
	_touche(KEY_F3)
	var ok_f3: bool = await _attendre(func(): return _carte(jeu) == "res://jeu/essai/bac_a_sable.tscn")
	verifier(ok_f3, "F3 depuis le menu doit lancer le bac à sable principal")
	Meteo.forcee = sauve_forcee
	jeu.free()
	_remettre()


# Point 5 : le menu pause cache tout l'affichage du jeu derrière lui et le rétablit à la fermeture.
func test_pause_cache_affichage_du_jeu() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	jeu.menu.activer(_numero(jeu.menu, "developpeur"))
	await arbre().process_frame
	jeu.menu.activer(_numero(jeu.menu, "village"))
	var ok: bool = await _attendre(func(): return _carte(jeu) == VILLAGE and not jeu.monde.en_voyage)
	verifier(ok, "Impossible de lancer le village d'essai pour tester la pause")
	if ok:
		Quetes.ajouter("chapeau_lena")
		await arbre().process_frame
		var pause := MenuDepart.ouvrir_pause(jeu.monde)
		await arbre().process_frame
		verifier(not (jeu.monde.hud.get_parent() as CanvasLayer).visible, "La pause doit cacher le HUD")
		verifier(not jeu.monde.cadre_taches.visible, "La pause doit cacher le cadre des tâches")
		verifier(not jeu.monde.bandeau_objectif.visible, "La pause doit cacher le bandeau d'objectif")
		pause.fermer()
		await arbre().process_frame
		verifier((jeu.monde.hud.get_parent() as CanvasLayer).visible, "Fermer la pause doit réafficher le HUD")
		verifier(jeu.monde.cadre_taches.visible, "Fermer la pause doit réafficher le cadre des tâches")
		verifier(jeu.monde.bandeau_objectif.visible, "Fermer la pause doit réafficher le bandeau d'objectif")
		Quetes.reinitialiser()
		Emotes.reinitialiser()
	jeu.free()
	_remettre()


# Point 5 : manette (actions joypad) et clavier naviguent et valident sur l'accueil et les sous-pages.
func test_manette_et_clavier_navigation() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	var menu: MenuDepart = jeu.menu
	for action in ["bas", "interagir", "annuler"]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = true
		menu._unhandled_input(ev)
	egal(menu.page, "principal", "Bas (Réglages) -> Interagir (ouvre Réglages) -> Annuler (revient à l'accueil)")
	egal(menu.entrees[menu.choix]["id"], "reglages", "Le curseur revient sur Réglages")
	_remettre()


# Point 4 : Continuer apparaît en premier seulement s'il y a une sauvegarde, et charge la plus récente.
func test_continuer_avec_et_sans_sauvegarde() -> void:
	var jeu := _jeu()
	await arbre().process_frame
	verifier(_numero(jeu.menu, "continuer") < 0, "Sans sauvegarde, Continuer ne doit pas apparaître")
	jeu.free()
	var d := Sauvegarde.donnees_actuelles("manuelle")
	d["emplacement"] = 2
	d["zone"] = {"chemin": VALCREUX, "nom": "Valcreux", "donjon": false}
	d["heros"] = {"case": [6, 16], "regard": [0, 1]}
	d["horloge"] = {"jour": 3, "heure": 14.0}
	Sauvegarde.ecrire(Sauvegarde.chemin(2), d)
	jeu = load("res://jeu/jeu.tscn").instantiate()
	jeu.fichier_apparence = FICHIER_ABSENT
	jeu.quitter_le_jeu = func(): quitte = true
	lanceur.add_child(jeu)
	await arbre().process_frame
	egal(jeu.menu.entrees[0]["id"], "continuer", "Avec sauvegarde, Continuer doit être en premier")
	egal(jeu.menu.choix, 0, "Avec sauvegarde, Continuer doit être sélectionné par défaut")
	verifier(jeu.menu.paysage_vivant != null and jeu.menu.paysage_config.get("decor") == "village", "Le paysage suit le lieu de la sauvegarde")
	jeu.menu.activer(0)
	var ok: bool = await _attendre(func(): return _carte(jeu) == VALCREUX)
	verifier(ok, "Continuer doit charger la partie la plus récente")
	jeu.free()
	_remettre()
