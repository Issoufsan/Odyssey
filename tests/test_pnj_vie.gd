# test_pnj_vie.gd : les PNJ ont l'air vivants (demandes de l'utilisateur après son test du 2026-12-05) :
#   1. après une discussion, un PNJ reprend la direction où il regardait avant ;
#   2. les PNJ marchent plus lentement que le héros ;
#   3. ils font des pauses (promenade ET trajets d'horaire) et regardent autour d'eux pendant les pauses ;
#   4. ils passent les portes : la porte s'ouvre, ils s'effacent en entrant (0,3 s), et l'inverse en sortant.

extends TestBase

const IMAGE := 1.0 / 60.0                  # La durée d'une image (60 images par seconde).

var _sauve := []                           # L'heure d'avant le test (rendue à la fin).


func _regler_heure(heure: float) -> void:
	if _sauve.is_empty():                  # On retient l'heure d'avant (une seule fois).
		_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true                # Le temps ne passe que quand le test le décide.
	Horloge.regler(heure)


func _remettre_horloge() -> void:
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]
	_sauve = []


# Fait vivre un PNJ pendant « secondes ».
func _faire_vivre(p: Pnj, secondes: float) -> void:
	for i in int(secondes * 60.0):
		p._process(IMAGE)


# 1. Le garde regarde à gauche ; on lui parle d'en bas (il se tourne vers nous) ; après, il regarde de nouveau à gauche.
func test_reprend_sa_direction_apres_la_discussion() -> void:
	var zone := creer_zone()
	var garde := Pnj.new()
	garde.se_promene = false
	garde.regard = Vector2i.LEFT
	ajouter(zone, garde, Vector2i(5, 5))
	var heros := ajouter(zone, Pnj.new(), Vector2i(5, 7))     # (n'importe quel personnage fait l'affaire)
	garde.parler(heros)
	egal(garde.regard, Vector2i.DOWN, "Le garde devrait se tourner vers le héros pour parler")
	garde.parler(heros)                                        # (une 2e réplique : il ne doit pas oublier sa direction)
	garde.fin_de_discussion()
	egal(garde.regard, Vector2i.LEFT, "Après la discussion, le garde devrait regarder de nouveau à gauche")
	_faire_vivre(garde, 5.0)
	egal(garde.regard, Vector2i.LEFT, "Le garde immobile ne doit pas regarder ailleurs tout seul")


# 2. Les PNJ marchent plus lentement que le héros (marche), et nettement plus lentement que la course.
func test_pnj_plus_lents_que_le_heros() -> void:
	var zone := creer_zone()
	var p := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	verifier(p.vitesse < Heros.VITESSE_MARCHE * 0.8, "Un PNJ (%.0f px/s) devrait marcher plus lentement que le héros (%.0f)" % [p.vitesse, Heros.VITESSE_MARCHE])
	verifier(p.vitesse <= Heros.VITESSE_COURSE * 0.5, "Un PNJ (%.0f px/s) devrait être bien plus lent que la course (%.0f)" % [p.vitesse, Heros.VITESSE_COURSE])


# 3a. Un promeneur fait de vraies pauses (au moins 2 s) et regarde autour de lui pendant ses pauses.
func test_promeneur_fait_des_pauses_et_regarde_autour() -> void:
	seed(7)                                                    # (le hasard est toujours le même : test stable)
	var zone := creer_zone(30, 30)
	var p := ajouter(zone, Pnj.new(), Vector2i(15, 15)) as Pnj
	var arret := 0.0                                           # Temps passé sans bouger, d'affilée.
	var plus_longue_pause := 0.0
	var total_arret := 0.0
	var coups_d_oeil := 0                                      # Changements de regard sans bouger.
	for i in 60 * 60:                                          # Une minute.
		var regard_avant := p.regard
		var case_avant := p.case
		p._process(IMAGE)
		if not p.en_mouvement and p.case == case_avant:
			arret += IMAGE
			total_arret += IMAGE
			if p.regard != regard_avant:
				coups_d_oeil += 1
		else:
			arret = 0.0
		plus_longue_pause = maxf(plus_longue_pause, arret)
	verifier(plus_longue_pause >= 2.0, "Le promeneur ne s'arrête jamais plus de %.1f s" % plus_longue_pause)
	verifier(total_arret >= 20.0, "Le promeneur ne fait pas assez de pauses (%.0f s d'arrêt sur 60)" % total_arret)
	verifier(coups_d_oeil >= 3, "Pendant ses pauses, le promeneur ne regarde pas autour de lui (%d coups d'œil)" % coups_d_oeil)


# 3b. Sur un long trajet d'horaire, il s'arrête de temps en temps (petites pauses), puis arrive quand même.
func test_trajet_d_horaire_avec_petites_pauses() -> void:
	_regler_heure(10.0)
	var zone := creer_zone(40, 5)
	var p := Pnj.new()
	p.horaire = [[0.0, Vector2i(35, 2), "aller"]]
	ajouter(zone, p, Vector2i(35, 2))                          # Posé directement à son lieu...
	zone.liberer(p.case, p)                                    # ... puis on le ramène au début du chemin.
	p.case = Vector2i(2, 2)
	p.case_visee = p.case
	p.position = Personnage.centre(p.case)
	zone.occuper(p.case, p)
	p._preparer_etape()
	var pauses := 0
	var arret := 0.0
	for i in 60 * 60:
		var avant := p.case
		p._process(IMAGE)
		if p.case == Vector2i(35, 2):
			break
		if not p.en_mouvement and p.case == avant:
			arret += IMAGE
		else:
			if arret >= 0.5:                                   # Une vraie petite pause (au moins une demi-seconde).
				pauses += 1
			arret = 0.0
	egal(p.case, Vector2i(35, 2), "Le PNJ n'arrive pas au bout de son trajet")
	verifier(pauses >= 1, "Sur 33 cases de trajet, le PNJ ne fait aucune petite pause")
	_remettre_horloge()


# Petite zone d'essai avec une maison et Bram (horaire jour dehors / nuit dedans).
func _zone_maison() -> Array:
	var zone := creer_zone(20, 20)
	var maison := Maison.new()
	maison.name = "MaisonBram"
	maison.largeur = 5
	maison.porte_colonne = 2
	maison.position = Vector2(6, 7) * Personnage.TAILLE_CASE
	zone.add_child(maison)
	var bram := Pnj.new()
	bram.name = "Bram"
	bram.horaire = [[6.0, Vector2i(8, 12), "flaner"], [19.0, "MaisonBram", "dormir"]]
	ajouter(zone, bram, Vector2i(8, 12))
	bram.set_process(false)
	bram.apparence.set_process(false)
	return [zone, bram, maison]


# 4a. Il ENTRE : la porte s'ouvre (elle s'assombrit), il s'efface en 0,3 s (pas de téléportation), la porte se referme.
func test_entre_par_la_porte_en_fondu() -> void:
	_regler_heure(18.0)
	var z := _zone_maison()
	var zone: Zone = z[0]
	var bram: Pnj = z[1]
	var maison: Maison = z[2]
	Horloge.regler(20.0)
	var commence := false
	for i in 60 * 60:                                          # Il marche jusqu'à sa porte...
		bram._process(IMAGE)
		if bram.dedans == maison:
			commence = true
			break
	verifier(commence, "Bram ne rentre pas chez lui")
	verifier(bram.visible, "Bram disparaît d'un coup (téléportation) au lieu de passer la porte")
	verifier(bram.passe_la_porte(), "Bram devrait être en train de passer la porte")
	verifier(maison.porte_ouverte(), "La porte devrait s'ouvrir quand Bram entre")
	verifier(not zone.occupants.values().has(bram), "Pendant qu'il entre, Bram ne doit plus bloquer de case")
	var depart := bram.position
	_faire_vivre(bram, 0.15)                                   # À mi-chemin du fondu :
	verifier(bram.modulate.a > 0.2 and bram.modulate.a < 0.8, "À mi-fondu, Bram devrait être à moitié transparent (%.2f)" % bram.modulate.a)
	verifier(bram.position.y < depart.y, "Bram devrait avancer dans l'embrasure de la porte")
	maison._process(0.5)
	verifier(maison.porte.modulate.r < 0.5, "La porte ouverte devrait être sombre (on voit l'intérieur)")
	_faire_vivre(bram, 0.2)                                    # Fondu fini :
	verifier(not bram.visible, "Après le fondu, on ne devrait plus voir Bram")
	verifier(not maison.porte_ouverte(), "La porte devrait se refermer derrière Bram")
	egal(bram.modulate.a, 1.0, "Bram doit redevenir opaque (pour la prochaine sortie)")
	maison._process(1.0)
	verifier(maison.porte.modulate.is_equal_approx(Color.WHITE), "La porte refermée doit reprendre sa couleur")
	_remettre_horloge()


# 4b. Il SORT : la porte s'ouvre, il apparaît en fondu (0,3 s) en descendant de l'embrasure, la porte se referme.
func test_sort_par_la_porte_en_fondu() -> void:
	_regler_heure(5.0)
	var z := _zone_maison()
	var bram: Pnj = z[1]
	var maison: Maison = z[2]
	var zone: Zone = z[0]
	verifier(not bram.visible and bram.dedans == maison, "À 5 h, Bram devrait être chez lui")
	Horloge.regler(6.5)
	for i in 60 * 5:
		bram._process(IMAGE)
		if bram.visible:
			break
	verifier(bram.visible and bram.passe_la_porte(), "Bram devrait sortir en passant la porte")
	verifier(bram.modulate.a < 0.5, "Bram devrait apparaître en fondu, pas d'un coup (%.2f)" % bram.modulate.a)
	verifier(maison.porte_ouverte(), "La porte devrait s'ouvrir quand Bram sort")
	egal(zone.occupants.get(maison.case_porte()), bram, "En sortant, Bram occupe tout de suite la case devant la porte")
	var depart := bram.position
	_faire_vivre(bram, 0.35)
	egal(bram.modulate.a, 1.0, "Après le fondu, Bram devrait être opaque")
	verifier(bram.position.y > depart.y, "Bram devrait descendre de l'embrasure vers la rue")
	verifier(not maison.porte_ouverte(), "La porte devrait se refermer derrière Bram")
	_remettre_horloge()


# 5. Bug vu sur les captures (2026-12-06) : pendant un changement de carte, l'ancienne carte existe encore.
#    Un personnage doit se ranger dans SA carte (son parent), pas dans la 1re carte trouvée (l'ancienne).
func test_personnage_dans_sa_propre_carte() -> void:
	var ancienne := creer_zone()                               # L'ancienne carte (encore là)...
	var nouvelle := creer_zone()                               # ... et la nouvelle.
	var p := ajouter(nouvelle, Pnj.new(), Vector2i(4, 4)) as Pnj   # Un PNJ posé dans la nouvelle.
	verifier(p.zone == nouvelle, "Le PNJ s'est rangé dans l'ancienne carte au lieu de la sienne")
	verifier(ancienne.occupants.get(Vector2i(4, 4)) == null, "Le PNJ occupe une case de l'ancienne carte")
