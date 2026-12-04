# vie_du_village.gd : fait vivre le village entre les habitants.
#   - Quand deux villageois disponibles sont proches, ils se tournent l'un vers l'autre
#     et discutent (bulles au-dessus de leurs têtes).
#   - Quand ils se croisent en marchant, ils se saluent.
#   - Quand le héros passe tout près, ils le saluent parfois.
# Les phrases sont dans donnees/conversations.json.

extends Node  # Un simple "Node" : ce script ne dessine rien, il organise.

const DISTANCE_DISCUSSION := 2   # Distance maximale (en cases) pour lancer une conversation.
const DISTANCE_SALUT := 2        # Distance maximale pour un salut en passant.
const PAUSE_SALUT_VILLAGEOIS := 90000  # Deux villageois ne se resaluent pas avant 90 s (en millisecondes).
const PAUSE_SALUT_JOUEUR := 60000      # Un villageois ne resalue pas le héros avant 60 s.

var minuteur := 3.0       # Temps avant la prochaine vérification (on ne vérifie pas à chaque image).
var derniers_saluts := {} # Quand chaque paire s'est saluée pour la dernière fois : "a|b" -> millisecondes.


# Appelée à chaque image : toutes les 2 à 4 secondes, on regarde qui pourrait discuter ou se saluer.
func _process(delta: float) -> void:
	minuteur -= delta
	if minuteur > 0.0:
		return
	minuteur = randf_range(2.0, 4.0)                           # Prochaine vérification dans 2 à 4 secondes.
	if not Parametres.valeur("bulles"):                         # Bavardages coupés dans les paramètres :
		return                                                  # les villageois se taisent.
	var habitants := get_tree().get_nodes_in_group("villageois")  # Tous les villageois de la carte.
	_essayer_conversation(habitants)
	_essayer_salutations(habitants)


# Cherche deux villageois disponibles et proches, et lance une conversation entre eux.
func _essayer_conversation(habitants: Array) -> void:
	var disponibles := habitants.filter(func(v): return v.peut_discuter())  # Ceux qui ne sont pas occupés.
	disponibles.shuffle()                                    # Au hasard, pour varier les couples.
	for a in disponibles:
		for b in disponibles:
			if a != b and _distance(a.case, b.case) <= DISTANCE_DISCUSSION:  # Deux villageois assez proches :
				_conversation(a, b)                          # ils discutent !
				return                                       # Une conversation à la fois suffit.


# Déroule une conversation entre deux villageois, réplique après réplique.
func _conversation(a: Villageois, b: Villageois) -> void:
	if a.identifiant > b.identifiant:      # On range les deux par ordre alphabétique,
		var temporaire := a                # pour retrouver les conversations "spécifiques"
		a = b                              # écrites pour ce couple (ex : "bram|mira").
		b = temporaire
	a.en_conversation = true               # Les deux s'arrêtent...
	b.en_conversation = true
	a.regarder_vers(b)                     # ... et se tournent l'un vers l'autre.
	b.regarder_vers(a)
	var potin := _choisir_potin(a, b)                  # L'un des deux a-t-il une nouvelle sur le héros à raconter ?
	var echange: Array = potin["echange"] if not potin.is_empty() else _choisir_echange(a, b)  # Le texte de la conversation.
	var mots := {"a": a.nom, "b": b.nom, "joueur": _prenom_heros(), "cible": potin.get("cible", "")}  # Mots-clés à remplacer.
	if not potin.is_empty() and potin["raconte_par"] == b:  # Si c'est "b" qui raconte, on inverse les rôles des répliques.
		echange = echange.map(func(r): return ["b" if r[0] == "a" else "a", r[1]])
		mots["a"] = b.nom
		mots["b"] = a.nom
	for replique in echange:                           # Chaque réplique : ["a" ou "b", "texte"].
		if not (a.en_conversation and b.en_conversation):  # Le héros a interrompu l'un des deux :
			break                                      # la conversation s'arrête.
		var orateur: Villageois = a if replique[0] == "a" else b   # Qui parle ?
		var phrase: String = replique[1].format(mots)  # {a}, {b}, {joueur}, {cible} -> les vrais noms.
		var duree: float = clamp(1.5 + phrase.length() * 0.06, 2.0, 5.0)  # Plus la phrase est longue, plus elle reste.
		orateur.dire(phrase, duree)                    # La phrase apparaît dans sa bulle.
		await get_tree().create_timer(duree + 0.4).timeout  # On attend qu'elle soit lue avant la suivante.
	if not potin.is_empty():                           # Le potin a été raconté : l'autre le sait maintenant.
		var ecouteur: Villageois = b if potin["raconte_par"] == a else a
		Memoire.apprendre(ecouteur.identifiant, potin["rumeur"], potin["raconte_par"].identifiant)
		Memoire.changer_relation(ecouteur.identifiant, potin.get("effet_relation", 0))  # Une mauvaise réputation, ça se paie.
	for habitant in [a, b]:                            # Fin de la conversation :
		habitant.en_conversation = false               # chacun reprend sa journée,
		habitant.derniere_discussion_ms = Time.get_ticks_msec()  # en notant l'heure de cette discussion,
		habitant.attente = randf_range(1.0, 3.0)       # après une petite pause.


# Choisit une conversation : spécifique à ce couple, propre au lieu, ou générale.
func _choisir_echange(a: Villageois, b: Villageois) -> Array:
	var textes: Dictionary = Donnees.conversations
	var particulieres: Array = []
	particulieres += textes.get("specifiques", {}).get(a.identifiant + "|" + b.identifiant, [])  # Écrites pour ce couple.
	particulieres += textes.get("par_lieu", {}).get(a.activite.get("lieu", ""), [])              # Écrites pour ce lieu.
	if not particulieres.is_empty() and randf() < 0.6:   # 6 fois sur 10, une conversation particulière (s'il y en a)...
		return particulieres.pick_random()
	return textes.get("generales", [[["a", "Bonjour, {b}."], ["b", "Bonjour, {a}."]]]).pick_random()  # ... sinon une générale.


# LES RUMEURS : si l'un des deux sait quelque chose sur le héros que l'autre ignore,
# il y a de bonnes chances qu'il le raconte. Renvoie {} s'il n'y a rien à raconter.
func _choisir_potin(a: Villageois, b: Villageois) -> Dictionary:
	var textes: Dictionary = Donnees.conversations.get("potins", {})
	for duo in [[a, b], [b, a]]:                                   # D'abord "a" qui raconte à "b", puis l'inverse.
		var conteur: Villageois = duo[0]
		var ecouteur: Villageois = duo[1]
		for rumeur in Memoire.rumeurs_de(conteur.identifiant):    # Tout ce que sait le conteur...
			if Memoire.connait(ecouteur.identifiant, rumeur):     # ... que l'écouteur ne sait pas encore.
				continue
			var morceaux: PackedStringArray = rumeur.split(":")   # "rumeur:insulte:bram" -> type "insulte", détail "bram".
			var type := morceaux[1] if morceaux.size() > 1 else ""
			var detail := morceaux[2] if morceaux.size() > 2 else ""
			var modeles: Array = textes.get(type + ":" + detail, textes.get(type, []))  # Texte précis, sinon général.
			if modeles.is_empty() or randf() > 0.7:               # (Il ne raconte pas tout à chaque fois.)
				continue
			return {
				"rumeur": rumeur,
				"raconte_par": conteur,
				"echange": modeles.pick_random(),
				"cible": Donnees.villageois.get(detail, {}).get("nom", detail),
				"effet_relation": -1 if type == "insulte" else 0,
			}
	return {}


# Le prénom du héros, s'il l'a dit à quelqu'un (sinon "le voyageur").
func _prenom_heros() -> String:
	var nom := Memoire.nom_du_heros()
	return nom if nom != "" else "le voyageur"


# Les villageois qui se croisent se saluent, et saluent parfois le héros.
func _essayer_salutations(habitants: Array) -> void:
	var maintenant := Time.get_ticks_msec()
	var heros = get_tree().get_first_node_in_group("joueur")
	for a in habitants:
		if a.cache or a.en_conversation or a.parle_au_joueur or a.bulle.visible:  # Occupé ou invisible :
			continue                                                              # au suivant.
		if heros != null and _distance(a.case, heros.case) <= 1:                  # Le héros est juste à côté :
			var cle: String = "joueur|" + a.identifiant
			if maintenant - derniers_saluts.get(cle, -999999) > PAUSE_SALUT_JOUEUR and randf() < 0.6:
				if not a.en_mouvement:
					a.regarder_vers(heros)                        # il se tourne vers lui,
				a.dire(_salut_au_heros(a), 2.5)                   # et le salue (selon ce qu'il pense de lui).
				derniers_saluts[cle] = maintenant
				continue
		for b in habitants:                                       # Un autre villageois croisé en chemin ?
			if a == b or b.cache or not (a.est_en_route() or b.est_en_route()):
				continue
			if _distance(a.case, b.case) > DISTANCE_SALUT:
				continue
			var cle: String = a.identifiant + "|" + b.identifiant
			var cle_inverse: String = b.identifiant + "|" + a.identifiant
			if maintenant - max(derniers_saluts.get(cle, -999999), derniers_saluts.get(cle_inverse, -999999)) < PAUSE_SALUT_VILLAGEOIS:
				continue                                          # Déjà salués il y a peu.
			a.dire(_phrase("salutations", a, b), 2.5)             # "Bonjour, Mira !"
			derniers_saluts[cle] = maintenant
			break


# Choisit une phrase au hasard dans une liste de conversations.json ("salutations"...), selon l'heure.
func _phrase(liste: String, a: Villageois, b: Villageois) -> String:
	var textes: Dictionary = Donnees.conversations
	if Horloge.minutes() >= 18 * 60 and textes.has(liste + "_soir"):  # Le soir, on dit "Bonsoir".
		liste += "_soir"
	var phrase: String = textes.get(liste, ["Bonjour !"]).pick_random()
	return phrase.format({"a": a.nom, "b": b.nom if b != null else ""})


# Le salut d'un villageois au héros : froid s'il ne l'aime pas, avec son prénom s'il le connaît.
func _salut_au_heros(a: Villageois) -> String:
	var relation := Memoire.relation(a.identifiant)
	var liste := "salutations_joueur"
	if relation <= -2:
		liste = "salutations_joueur_froid"         # "Hmph."
	elif Memoire.connait(a.identifiant, "rumeur:nom"):
		liste = "salutations_joueur_connu"         # "Salut, Issa !"
	var phrase := _phrase(liste, a, null)
	return phrase.replace("{joueur}", Memoire.nom_du_heros())


# Distance en cases entre deux cases (en ne comptant que les déplacements horizontaux et verticaux).
func _distance(c1: Vector2i, c2: Vector2i) -> int:
	return abs(c1.x - c2.x) + abs(c1.y - c2.y)
