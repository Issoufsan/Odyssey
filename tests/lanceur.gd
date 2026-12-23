# lanceur.gd : lance TOUS les tests du dossier tests/ et affiche le résultat.
# Pour l'utiliser : double-clic sur "lancer_tests.bat" à la racine du projet.
# Le résultat est aussi écrit dans tests/resultats.txt.

extends Node

const DOSSIER := "res://tests/"


func _ready() -> void:
	await get_tree().process_frame                 # On laisse le jeu (et les autoloads) démarrer.
	var reglages_du_joueur: Variant = _garder_reglages_du_joueur()   # Les vrais réglages, remis à la fin (22/12).
	var lignes: Array[String] = []
	var total := 0
	var rates := 0
	var fichiers := Array(DirAccess.get_files_at(DOSSIER)).filter(func(f): return f.begins_with("test_") and f.ends_with(".gd") and f != "test_base.gd")
	fichiers.sort()
	var seul := OS.get_cmdline_user_args()                  # (Facultatif) « -- test_herbes » : seulement ce fichier (plus rapide).
	if not seul.is_empty():
		fichiers = fichiers.filter(func(f): return f.get_basename() in seul)
	for fichier in fichiers:
		var script: GDScript = load(DOSSIER + fichier)
		lignes.append("== " + fichier)
		if script == null or not script.can_instantiate():     # Fichier de test avec une erreur d'écriture.
			lignes.append("  ÉCHEC  le fichier ne se charge pas (erreur dans le code)")
			total += 1
			rates += 1
			continue
		for methode in script.get_script_method_list():
			var nom: String = methode["name"]
			if not nom.begins_with("test_"):
				continue
			var test: TestBase = script.new()
			test.lanceur = self
			var depart := Time.get_ticks_msec()
			await test.call(nom)                   # (await : certains tests attendent des images)
			for enfant in get_children():          # On nettoie ce que le test a créé.
				enfant.free()
			total += 1
			var duree := Time.get_ticks_msec() - depart
			if test.echecs.is_empty():
				lignes.append("  OK     %s (%d ms)" % [nom, duree])
			else:
				rates += 1
				lignes.append("  ÉCHEC  %s" % nom)
				for e in test.echecs.slice(0, 8):
					lignes.append("           - " + e)
				if test.echecs.size() > 8:
					lignes.append("           - ... et %d autres" % (test.echecs.size() - 8))
	lignes.append("")
	lignes.append("RÉSULTAT : %d tests, %d réussis, %d échoués." % [total, total - rates, rates])
	var texte := "\n".join(lignes)
	print(texte)
	var f := FileAccess.open(OS.get_environment("RESULTATS_TESTS") if OS.has_environment("RESULTATS_TESTS") else DOSSIER + "resultats.txt", FileAccess.WRITE)   # (tests_court.bat donne un fichier à lui : plusieurs séries en même temps ne se mélangent plus)
	f.store_string(texte)
	_remettre_reglages_du_joueur(reglages_du_joueur)   # Le joueur retrouve ses réglages, comme avant les tests.
	get_tree().quit(1 if rates > 0 else 0)


# Les tests ne dépendent pas des réglages du joueur (22/12 : son zoom « très proche » faisait échouer 6 tests) :
# on garde son fichier de côté et on met des réglages fixes, les mêmes sur toutes les machines.
func _garder_reglages_du_joueur() -> Variant:
	var contenu: Variant = null                                  # null = le joueur n'avait pas de fichier.
	if FileAccess.file_exists(Reglages.FICHIER):                 # S'il a déjà des réglages enregistrés...
		contenu = FileAccess.get_file_as_string(Reglages.FICHIER)   # ... on les garde de côté.
	Reglages.zoom = "normal"                                     # Zoom fixe pour les tests.
	Reglages.taille_menus = "normal"                             # (Et celle des menus.)
	Reglages.taille_texte = "normal"                             # Taille du texte fixe.
	Reglages.plein_ecran = false                                 # Jamais de plein écran pendant les tests.
	Reglages.appliquer()                                         # La taille de l'image suit ce zoom.
	return contenu                                               # Pour les remettre à la fin.


# Remet le fichier de réglages du joueur exactement comme avant les tests (ou l'efface s'il n'en avait pas).
func _remettre_reglages_du_joueur(contenu: Variant) -> void:
	if contenu == null:                                          # Pas de fichier avant les tests :
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Reglages.FICHIER))   # on efface celui écrit par les tests.
		return
	var f := FileAccess.open(Reglages.FICHIER, FileAccess.WRITE)  # Sinon on réécrit l'ancien contenu.
	f.store_string(contenu)                                      # Tel quel.
	f.close()                                                    # Bien enregistré sur le disque.
