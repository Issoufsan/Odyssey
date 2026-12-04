# test_performance.gd : le jeu reste rapide avec beaucoup de monde.
# But : une image doit se calculer en bien moins de 6 ms (écran 165 Hz).

extends TestBase


func test_cent_villageois() -> void:
	var zone := creer_zone(60, 40)
	var pnjs: Array[Pnj] = []
	for i in 100:
		pnjs.append(ajouter(zone, Pnj.new(), Vector2i(1 + (i * 3) % 58, 1 + (i * 7) % 38)) as Pnj)
	var depart := Time.get_ticks_usec()
	for image in 600:
		for p in pnjs:
			p._process(1.0 / 165.0)
			p.apparence._process(1.0 / 165.0)
	var par_image := (Time.get_ticks_usec() - depart) / 600.0 / 1000.0
	verifier(par_image < 2.0, "100 villageois : %.2f ms par image (trop lent)" % par_image)
	print("    (100 villageois : %.3f ms par image)" % par_image)


func test_chargement_apparence_rapide() -> void:
	var depart := Time.get_ticks_msec()
	for i in 30:
		var a := Apparence.new()
		lanceur.add_child(a)
		a.charger("res://assets/graphismes/lpc/personnages/pnj/bram/standard")
		a.free()
	var duree := Time.get_ticks_msec() - depart
	verifier(duree < 1500, "Charger 30 apparences prend %d ms" % duree)
