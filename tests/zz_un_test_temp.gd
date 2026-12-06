extends Node
# Lance seulement les fichiers de test donnés dans la variable d'environnement TESTS (séparés par des virgules).
func _ready() -> void:
	await get_tree().process_frame
	var total := 0
	var rates := 0
	for fichier in OS.get_environment("TESTS").split(","):
		var script: GDScript = load("res://tests/" + fichier)
		print("== ", fichier)
		for m in script.get_script_method_list():
			var nom: String = m["name"]
			if not nom.begins_with("test_"):
				continue
			var test: TestBase = script.new()
			test.lanceur = self
			await test.call(nom)
			for e in get_children():
				e.free()
			total += 1
			if test.echecs.is_empty():
				print("  OK     ", nom)
			else:
				rates += 1
				print("  ÉCHEC  ", nom)
				for e in test.echecs:
					print("     - ", e)
	print("RÉSULTAT : %d tests, %d échoués" % [total, rates])
	get_tree().quit()
