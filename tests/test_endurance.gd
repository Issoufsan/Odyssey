# test_endurance.gd : l'ENDURANCE du héros (endurance.gd, jauge_endurance.gd ; décision du 08/12).
# On vérifie : courir vide la jauge ; vide = marche forcée jusqu'au tiers ; elle remonte après un petit souffle ;
# pousser et porter fatiguent aussi ; le héros épuisé ne court plus ; le choix rond / barre est un réglage.

extends TestBase

const IMAGE := 1.0 / 60.0           # La durée d'une image (60 images par seconde).
const DOSSIER_HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Un dessin simple pour le héros.


# Fait avancer l'endurance de « secondes » avec cette activité, image par image.
func _faire(e: Endurance, activite: String, secondes: float) -> void:
	var t := 0.0
	while t < secondes:
		e.avancer(IMAGE, activite)
		t += IMAGE


# Courir vide la jauge ; vide = épuisé (pas de course) jusqu'au tiers ; elle remonte après un petit souffle.
func test_course_vide_puis_remonte() -> void:
	var e := Endurance.new()
	verifier(e.pleine() and e.peut_courir(), "Au départ : jauge pleine, on peut courir")
	_faire(e, "course", 2.0)
	verifier(e.valeur < Endurance.MAXI and e.valeur > 0.0, "Courir 2 s fait baisser la jauge sans la vider")
	_faire(e, "course", 10.0)
	egal(e.valeur, 0.0, "Courir longtemps vide la jauge (jamais sous zéro)")
	verifier(e.epuise and not e.peut_courir(), "Jauge vide : épuisé, plus de course (marche forcée)")
	var avant := e.valeur
	_faire(e, "repos", Endurance.DELAI_RECUPERATION * 0.5)
	egal(e.valeur, avant, "Juste après l'effort : elle ne remonte pas encore (il reprend son souffle)")
	_faire(e, "marche", Endurance.DELAI_RECUPERATION + 0.5)
	verifier(e.valeur > 0.0 and e.epuise, "En marchant, elle remonte, mais il est encore épuisé sous le tiers")
	_faire(e, "repos", 3.0)
	verifier(e.valeur >= Endurance.SEUIL_REPRISE and not e.epuise and e.peut_courir(), "Au tiers : il peut recourir")
	_faire(e, "repos", 10.0)
	egal(e.valeur, Endurance.MAXI, "Au repos, elle remonte jusqu'au plein (jamais au-dessus)")
	e.free()


# Pousser et porter fatiguent aussi (moins que courir pour porter) ; nager et grimper sont prévus.
func test_pousser_porter_fatiguent() -> void:
	for activite in ["pousser", "porter", "nager", "grimper"]:
		var e := Endurance.new()
		_faire(e, activite, 1.0)
		verifier(e.valeur < Endurance.MAXI, "« %s » doit fatiguer" % activite)
		e.free()
	verifier(Endurance.COUTS["porter"] < Endurance.COUTS["course"], "Porter fatigue moins que courir")


# Le héros épuisé ne court plus, même avec la touche « courir » ; son activité est bien reconnue.
func test_heros_epuise_marche() -> void:
	var zone := creer_zone(12, 8)
	var h := ajouter(zone, Heros.new(), Vector2i(3, 3), DOSSIER_HEROS) as Heros
	if h.endurance == null:                                       # (sans _ready dans ce test : on la crée comme le héros)
		h.endurance = Endurance.new(h)
		h.add_child(h.endurance)
	Input.action_press("courir")
	h._regler_vitesse()
	egal(h.vitesse, Heros.VITESSE_COURSE, "Jauge pleine : il court")
	h.endurance.valeur = 0.0                                      # Jauge vide...
	h.endurance.epuise = true
	h._regler_vitesse()
	egal(h.vitesse, Heros.VITESSE_MARCHE, "Épuisé : marche forcée, même avec « courir »")
	Input.action_release("courir")
	egal(h.activite(), "repos", "Arrêté : il se repose")


# Le choix rond / barre est un réglage ; une valeur inconnue est refusée.
func test_reglage_de_la_jauge() -> void:
	var avant := Reglages.jauge_endurance
	verifier(avant in Reglages.JAUGES_ENDURANCE, "Le réglage a une valeur connue")
	Reglages.jauge_endurance = "barre"                            # (sans enregistrer : on ne touche pas au fichier du joueur)
	var barre := JaugeEndurance.Barre.new()
	lanceur.add_child(barre)
	barre._process(IMAGE)
	verifier(barre.visible, "Réglage « barre » : la barre est visible")
	var e := Endurance.new()
	var rond := JaugeEndurance.rond(e)
	lanceur.add_child(rond)
	rond._process(1.0)
	verifier(not rond.visible, "Réglage « barre » : pas de rond")
	Reglages.jauge_endurance = "rond"
	barre._process(IMAGE)
	verifier(not barre.visible, "Réglage « rond » : pas de barre")
	rond._process(1.0)
	verifier(not rond.visible, "Jauge pleine : le rond se cache")
	e.valeur = 50.0
	rond._process(1.0)
	verifier(rond.visible, "Jauge entamée : le rond se montre")
	Reglages.jauge_endurance = avant
	barre.free()
	rond.free()
	e.free()
