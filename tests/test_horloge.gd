# test_horloge.gd : l'heure du jeu et la lumière jour / nuit.

extends TestBase


# La lumière change EN DOUCEUR : jamais de saut brutal de couleur d'une minute à l'autre.
func test_couleurs_sans_saut() -> void:
	var avant := Horloge.couleur(0.0)
	var h := 0.0
	while h <= 24.0:
		var c := Horloge.couleur(h)
		var ecart := absf(c.r - avant.r) + absf(c.g - avant.g) + absf(c.b - avant.b)
		verifier(ecart < 0.08, "Saut de lumière à %.2f h (%.3f)" % [h, ecart])
		avant = c
		h += 0.05
	# Sur 16 jours de suite (2 cycles de lune) : aucun saut, même à minuit ou à midi.
	var precedente := Horloge.couleur(0.0, 1)
	for jour in range(1, 17):
		var hh := 0.0
		while hh < 24.0:
			var c2 := Horloge.couleur(hh, jour)
			var e2 := absf(c2.r - precedente.r) + absf(c2.g - precedente.g) + absf(c2.b - precedente.b)
			verifier(e2 < 0.08, "Saut de lumière jour %d à %.2f h (%.3f)" % [jour, hh, e2])
			precedente = c2
			hh += 0.1
	egal(Horloge.couleur(12.0), Color.WHITE, "À midi, les couleurs doivent être normales")
	egal(Horloge.couleur(0.0, 5), Horloge.couleur(24.0, 4), "Minuit et 24 h la veille n'ont pas la même lumière")


# La nuit est plus sombre que le jour, mais pas noire (on doit voir le chemin).
func test_nuit_sombre_mais_visible() -> void:
	var nuit := Horloge.couleur(1.0)
	verifier(nuit.get_luminance() < 0.5, "La nuit n'est pas assez sombre")
	verifier(nuit.get_luminance() > 0.2, "La nuit est trop noire")


func test_jour_nuit_et_nouveau_jour() -> void:
	var sauve := [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	Horloge.regler(22.0)
	verifier(Horloge.est_nuit(), "22 h devrait être la nuit")
	Horloge.regler(12.0)
	verifier(not Horloge.est_nuit(), "Midi devrait être le jour")
	var jour := Horloge.jour
	Horloge.avancer(24.0)
	egal(Horloge.jour, jour + 1, "24 heures plus tard, le jour n'a pas changé")
	egal(Horloge.texte(), "12:00", "Heure affichée")
	# Les signaux : 3 heures qui passent par petits morceaux = 3 « nouvelle heure ».
	var compte := [0]
	var f := func(_h): compte[0] += 1
	Horloge.heure_changee.connect(f)
	for i in 180:
		Horloge.avancer(1.0 / 60.0)
	Horloge.heure_changee.disconnect(f)
	egal(compte[0], 3, "Nombre de « nouvelle heure » en 3 heures")
	Horloge.heure = sauve[0]
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]


# Pleine lune = nuit plus claire que nouvelle lune ; le jour, la lune ne change rien.
func test_lune() -> void:
	var claires := []
	for j in range(1, 9):
		claires.append(Horloge.couleur(1.0, j).get_luminance())
	verifier(claires.max() - claires.min() > 0.04, "La lune ne change presque rien à la nuit")
	verifier(claires.min() > 0.2, "Nuit sans lune trop noire")
	for j in range(1, 9):
		egal(Horloge.couleur(12.0, j), Color.WHITE, "La lune change la lumière à midi (jour %d)" % j)
