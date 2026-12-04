# rencontre.gd : un groupe d'ennemis posé sur la carte (gobelins qui bloquent la route, meute de loups...).
# On les voit de loin, ils bougent, ils parlent (bulles). On s'approche et on appuie sur E :
#   - les gobelins du péage demandent de l'argent : Combattre / Payer / Partir ;
#   - les loups grognent : Combattre / Reculer.
# Une fois vaincus, le jeu s'en souvient (fait dans la mémoire) : ils ne reviennent pas
# (sauf les loups, qui reviennent le lendemain si "revient_chaque_jour" est coché).

class_name Rencontre  # Nom du script, utilisable partout sous le nom "Rencontre".
extends Node2D       # Un élément du monde 2D.

@export var ennemis: Array[String] = ["gobelin"]   # Les ennemis du combat (identifiants de donnees/ennemis.json).
@export var cases: Array[Vector2i] = [Vector2i.ZERO]  # Où se tiennent les ennemis (cases relatives à la rencontre).
@export var genre := "peage"                       # "peage" (gobelins qui font payer) ou "meute" (loups).
@export var fait := ""                             # Le nom du souvenir noté une fois vaincus (ex : "vaincu:peage_est").
@export var prix := 5                              # Le prix du péage.
@export var revient_chaque_jour := false           # Vrai : ils reviennent le lendemain (les loups).
@export var barricades: Array[Vector2i] = []       # Cases bloquées par des tonneaux (pour barrer une route avec peu de gobelins).

const IMAGE_TONNEAU := "res://assets/graphismes/lpc/decors/Atlas/base_out_atlas.png"   # Les tonneaux de la barricade.


var carte: Carte                                    # La carte où se trouve la rencontre.
var sprites: Array[Combattant] = []                 # Les ennemis visibles sur la carte.
var sprites_barricade: Array[Sprite2D] = []         # Les tonneaux de la barricade.
var occupe := false                                 # Vrai pendant la discussion ou le combat.
var minuteur_parole := 3.0                          # Secondes avant la prochaine bulle.
var bulle: Bulle                                    # La bulle de parole du groupe.


# Appelée une fois au démarrage.
func _ready() -> void:
	carte = get_tree().get_first_node_in_group("carte")
	if _deja_vaincus():                             # Déjà battus (et ils ne reviennent pas) :
		queue_free()                                # ils ne sont plus là.
		return
	for i in cases.size():                          # Un ennemi sur chaque case.
		var e := Combattant.new()
		e.preparer_ennemi(ennemis[min(i, ennemis.size() - 1)])
		e.scale = e.scale / Combattant.ECHELLE_MONSTRE  # Taille normale sur la carte (pas agrandi comme en combat).
		e.position = Vector2(cases[i] * Carte.TAILLE_CASE) + Vector2(16, 20)
		e.respiration = randf() * 5.0               # Ils ne respirent pas tous en même temps.
		add_child(e)
		sprites.append(e)
		carte.occuper(case_ancrage() + cases[i], self)   # Ils bloquent le passage.
	for case in barricades:                         # Des tonneaux qui barrent le reste de la route.
		var tonneau := Sprite2D.new()
		tonneau.texture = load(IMAGE_TONNEAU)
		tonneau.region_enabled = true
		tonneau.region_rect = Rect2(576, 448, 32, 64)
		tonneau.centered = false
		tonneau.position = Vector2(case * Carte.TAILLE_CASE) + Vector2(0, -32)   # Le bas du tonneau sur le bas de la case.
		add_child(tonneau)
		sprites_barricade.append(tonneau)
		carte.occuper(case_ancrage() + case, self)
	if genre == "voleur":                           # Le voleur tourne le dos (il fouille le champ).
		for e in sprites:
			e.scale.x = -absf(e.scale.x)
	bulle = Bulle.new()
	add_child(bulle)


# Vrai s'ils ont déjà été vaincus (et ne sont pas revenus).
func _deja_vaincus() -> bool:
	if fait == "" or not Memoire.sait(fait):
		return false
	return not revient_chaque_jour or Memoire.valeur(fait) == Horloge.jour


# La case de la rencontre (sa position ÷ 32).
func case_ancrage() -> Vector2i:
	return Vector2i((position / Carte.TAILLE_CASE).floor())


# Appelée à chaque image : ils s'agitent et parlent.
func _process(delta: float) -> void:
	if occupe:
		return
	minuteur_parole -= delta
	if minuteur_parole <= 0.0:
		minuteur_parole = randf_range(4.0, 8.0)
		var parleur: Combattant = sprites.pick_random()
		bulle.position = parleur.position + Vector2(0, -4)
		var paroles := Donnees.phrases("bulle_" + genre)   # Leurs phrases (textes.csv, type "bulle_peage", "bulle_meute"...).
		bulle.montrer(paroles.pick_random() if not paroles.is_empty() else "...", 2.2)
		var saut := create_tween()                  # Celui qui parle sautille.
		saut.tween_property(parleur, "position:y", parleur.position.y - 5, 0.1)
		saut.tween_property(parleur, "position:y", parleur.position.y, 0.12)


# L'endroit où s'affiche la touche "E" (au-dessus du premier ennemi).
func point_indicateur() -> Vector2:
	return global_position + sprites[0].position + Vector2(0, -44)


# Le héros appuie sur E devant eux.
func interagir(_heros) -> void:
	if occupe:
		return
	occupe = true
	bulle.cacher()
	var reponse := 0
	if genre == "peage":
		reponse = await Dialogue.choisir("Gobelin", "Halte-là, humain ! Ici c'est le péage des gobelins. %d pièces pour passer... ou on te tape !" % prix,
			["Combattre !", "Payer %d pièces" % prix, "Partir"])
		if reponse == 1:                                         # Payer.
			Dialogue.fermer()
			if Heros.pieces >= prix:
				Heros.ajouter_pieces(-prix)
				await Dialogue.parler("Gobelin", ["Hé hé hé ! Merci, le pigeon ! Passe, passe...", "(Les gobelins s'écartent en ricanant. Ils restent là, à attendre le prochain voyageur.)"])
				Dialogue.fermer()
				Memoire.noter("peage:paye")
				_disparaitre(false)
				return
			await Dialogue.parler("Gobelin", ["Quoi ?! T'as même pas %d pièces ? Pauvre et ridicule !" % prix, "ON LE TAPE !"])
			reponse = 0
	elif genre == "voleur":
		reponse = await Dialogue.choisir("", "Un gobelin fouille dans les légumes du champ ! Il ne t'a pas encore vu...",
			["Attaquer par surprise !", "Lui crier dessus", "Le laisser faire"])
		if reponse == 1:                                         # Crier : il s'enfuit, sans combat.
			Dialogue.fermer()
			await Dialogue.parler("Gobelin", ["IIIIH ! Un humain !", "(Le gobelin lâche ses carottes et détale à toutes jambes.)"])
			Dialogue.fermer()
			Memoire.noter("voleur_champ:chasse", Horloge.jour)        # Léna (le champ) pourrait s'en souvenir...
			Hud.notifier("Tu as chassé le voleur du champ !")
			if fait != "":
				Memoire.noter(fait, Horloge.jour)
			_disparaitre(false)
			return
	else:
		reponse = await Dialogue.choisir("", "Des loups ! Ils montrent les crocs et grognent en te fixant.", ["Combattre !", "Reculer lentement"])
		if reponse == 1:
			reponse = 2
	Dialogue.fermer()
	if reponse == 2:                                             # Partir : on recule.
		occupe = false
		return
	var options := {"point": global_position + sprites[0].position, "intro": _intro()}
	if genre == "voleur":
		options["surprise"] = true                               # Attaque surprise : il perd son premier tour.
	var resultat: String = await Combat.lancer(ennemis, options)
	if resultat == "victoire":
		if fait != "":
			Memoire.noter(fait, Horloge.jour)
		_disparaitre(true)
	else:
		occupe = false


# Le texte au début du combat.
func _intro() -> String:
	if genre == "peage":
		return "Les gobelins du péage attaquent !"
	if genre == "voleur":
		return "Attaque surprise ! Le gobelin est pris la main dans le sac !"
	return "La meute se jette sur toi !"


# Ils quittent la carte : en fumée (vaincus) ou en s'enfuyant (payés).
func _disparaitre(vaincus: bool) -> void:
	for case in cases + barricades:
		carte.liberer(case_ancrage() + case, self)               # La route est libre.
	var anim := create_tween().set_parallel(true)
	for tonneau in sprites_barricade:                            # Les tonneaux sont emportés aussi.
		anim.tween_property(tonneau, "modulate:a", 0.0, 0.8)
	for e in sprites:
		if vaincus:
			anim.tween_property(e, "modulate:a", 0.0, 0.4)
		else:
			e.scale.x = -absf(e.scale.x)                         # Il se retourne vers la droite...
			e.jouer("marche", true, 10.0)                        # ... et s'enfuit en courant.
			anim.tween_property(e, "position:x", e.position.x + 200, 1.6)
			anim.tween_property(e, "modulate:a", 0.0, 1.6)
	anim.chain().tween_callback(queue_free)
