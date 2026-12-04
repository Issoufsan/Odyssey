# conversation.gd : le déroulement d'une discussion entre le héros et un villageois.
#
# 1. L'OUVERTURE : le PNJ parle en premier, selon ce dont il se SOUVIENT :
#    première rencontre (il se présente et te demande ton prénom), insulte pas pardonnée,
#    rumeur entendue sur toi, longue absence, ce que tu lui as confié la dernière fois...
# 2. Les CHOIX (de 1 à 6) : sujets propres au PNJ (métier, histoires, missions...),
#    "Lui confier quelque chose", "Saluer", "Insulter" / "S'excuser", "Au revoir".
#    Les choix proposés dépendent de la relation, de l'heure, de son activité et de ce qui s'est déjà passé.
# 3. Les CONSÉQUENCES : la relation monte ou baisse, le PNJ retient des faits,
#    et les témoins (les villageois proches) voient tout... et le raconteront aux autres.
#
# Les textes sont dans donnees/villageois.json (propres à chaque PNJ)
# et donnees/conversations.json (communs à tous).

class_name Conversation  # Nom du script, utilisable partout sous le nom "Conversation".
extends RefCounted       # RefCounted = un objet simple, effacé tout seul quand on ne s'en sert plus.

const MAX_CHOIX := 6           # Jamais plus de 6 choix à l'écran.
var DISTANCE_TEMOINS: int = Donnees.reglage("distance_temoins", 5)   # Les villageois à cette distance voient ce qui se passe (reglages_jeu.csv).

var pnj: Villageois            # Le villageois à qui on parle.
var heros: Node2D              # Le héros.
var id: String                 # La clé du villageois (ex : "bram").
var infos: Dictionary          # Ses données (villageois.json).
var communs: Dictionary        # Les textes communs (conversations.json).
var abordage: Dictionary        # Si c'est LUI qui est venu te parler : la raison (sinon vide).
var a_salue := false           # Le héros a déjà salué pendant cette discussion.
var a_confie := false          # Le héros a déjà confié quelque chose pendant cette discussion.
var finie := false             # Devient vrai quand la discussion est terminée.


# Création de la conversation (appelée par villageois.gd).
func _init(le_pnj: Villageois, le_heros: Node2D, la_raison: Dictionary) -> void:
	pnj = le_pnj
	heros = le_heros
	id = le_pnj.identifiant
	infos = le_pnj.infos
	communs = Donnees.conversations
	abordage = la_raison


# Déroule toute la discussion. On l'attend avec "await" : elle se termine quand le héros dit au revoir.
func derouler() -> void:
	await _ouverture()                                   # Le PNJ parle en premier.
	while not finie:                                     # Tant que la discussion n'est pas finie :
		var options := _construire_choix()               # on prépare les choix possibles,
		var textes: Array = options.map(func(o): return o["texte"])  # leurs textes,
		var index: int = await Dialogue.choisir(pnj.nom, _f(_question()), textes)  # le joueur choisit,
		await _executer(options[index])                  # et on applique son choix.
	Memoire.noter(id + ":derniere_visite", Horloge.jour) # Il retient le jour de cette visite.
	Dialogue.fermer()                                    # On ferme la boîte.


# ---------------------------------------------------------------------------
# 1. L'OUVERTURE
# ---------------------------------------------------------------------------

func _ouverture() -> void:
	if not Memoire.sait(id + ":rencontre"):                     # PREMIÈRE RENCONTRE
		Memoire.noter(id + ":rencontre")
		await _dire(infos.get("dialogues", {}).get("presentation", ["Bonjour."]))  # Il se présente.
		if Memoire.connait(id, "rumeur:nom"):                   # Quelqu'un lui a déjà dit ton prénom :
			await _dire(["Tu dois être {joueur}. " + _nom_de(Memoire.source(id, "rumeur:nom")) + " m'a parlé de toi."])
		elif infos.get("demande_nom", true):                    # Sinon, il te demande ton prénom.
			await _demander_nom()
		return
	if not abordage.is_empty():                                 # C'EST LUI QUI EST VENU TE PARLER
		await _dire(abordage.get("intro", []))                  # Il dit pourquoi...
		var sujet := _sujet_par_id(abordage.get("sujet", ""))
		if not sujet.is_empty():                                # ... et enchaîne sur le sujet qui l'amène.
			await _traiter_sujet(sujet)
		return
	if Memoire.sait(id + ":insulte") and not Memoire.sait(id + ":excuse"):  # TU L'AS INSULTÉ (et pas d'excuses)
		await _dire([_reaction("rancune")])
		return
	if Memoire.sait(id + ":ignore"):                            # TU L'AS IGNORÉ quand il t'appelait
		Memoire.oublier(id + ":ignore")
		await _dire([_reaction("ignore")])
		return
	for rumeur in Memoire.rumeurs_de(id):                       # UNE RUMEUR SUR TOI qu'il n'a pas encore évoquée
		var source := Memoire.source(id, rumeur)
		if source == "" or Memoire.sait(id + ":evoque:" + rumeur):
			continue                                            # (s'il l'a vécue lui-même, il n'en parle pas comme d'une rumeur)
		var lignes := _lignes_rumeur(rumeur, source)
		if lignes.is_empty():
			continue
		Memoire.noter(id + ":evoque:" + rumeur)                 # Il ne la répétera pas.
		await _dire(lignes)
		return
	if Horloge.jour - Memoire.valeur(id + ":derniere_visite", Horloge.jour) >= 2:  # LONGUE ABSENCE
		await _dire([_au_hasard(communs.get("retrouvailles", ["Ça faisait longtemps !"]))])
		return
	var confidence: String = Memoire.valeur(id + ":confidence", "")
	if confidence != "" and randf() < 0.35:                     # IL SE SOUVIENT DE CE QUE TU LUI AS CONFIÉ
		var conf := _confidence_par_id(confidence)
		if conf.has("rappel"):
			await _dire([_au_hasard(conf["rappel"])])
			return
	var accueil := _reaction("accueil")                         # SINON : un mot selon votre relation...
	var lignes: Array = pnj.replique_du_moment()                # ... puis une réplique selon son activité.
	if accueil != "":
		lignes = [accueil] + lignes
	await _dire(lignes)


# Le PNJ demande le prénom du héros. Le joueur peut le donner... ou garder le mystère.
func _demander_nom() -> void:
	var choix: int = await Dialogue.choisir(pnj.nom, "Et toi, comment tu t'appelles ?", ["Dire mon prénom", "Garder le mystère"])
	if choix == 0:
		await _se_presenter()
	else:
		Memoire.noter(id + ":mystere")
		await _dire([_reaction("mystere")])


# Le héros dit son prénom au PNJ (s'il ne l'a jamais dit à personne, le joueur l'écrit).
func _se_presenter() -> void:
	var nom := Memoire.nom_du_heros()
	if nom == "":                                              # Première fois du jeu : le joueur écrit son prénom.
		nom = await Dialogue.saisir("Toi", "Mon prénom, c'est...")
		Memoire.noter("joueur:nom", nom)
	else:                                                      # Sinon, le héros le dit simplement.
		await Dialogue.parler(nom, ["Je m'appelle " + nom + "."])
	Memoire.apprendre(id, "rumeur:nom")                        # Le PNJ le sait maintenant... et pourra le répéter.
	Memoire.oublier(id + ":mystere")
	Memoire.changer_relation(id, 1)                            # Se présenter, c'est poli : +1.
	await _dire([_reaction("enchante")])


# ---------------------------------------------------------------------------
# 2. LES CHOIX
# ---------------------------------------------------------------------------

# Prépare la liste des choix (de 1 à 6). Chaque choix : {"texte": ..., "action": ..., "sujet": ...}.
func _construire_choix() -> Array:
	var relation := Memoire.relation(id)
	var fache := Memoire.sait(id + ":insulte") and not Memoire.sait(id + ":excuse")
	var autres: Array = []                                      # Les choix "communs".
	if fache and relation <= -4:                                # Il est très fâché : il ne veut plus parler.
		return [{"texte": "S'excuser", "action": "excuse"}, {"texte": "Au revoir", "action": "au_revoir"}]
	if not Memoire.connait(id, "rumeur:nom"):                   # Il ne connaît pas ton prénom :
		autres.append({"texte": "Me présenter", "action": "nom"})
	if not a_confie:
		autres.append({"texte": "Lui confier quelque chose...", "action": "confier"})
	if not a_salue:
		autres.append({"texte": "Saluer", "action": "saluer"})
	if fache:
		autres.append({"texte": "S'excuser", "action": "excuse"})
	else:
		autres.append({"texte": "Insulter", "action": "insulter"})
	autres.append({"texte": "Au revoir", "action": "au_revoir"})
	var sujets: Array = []                                      # Les sujets propres à ce PNJ (en premier).
	for sujet in infos.get("sujets", []):
		if sujets.size() + autres.size() >= MAX_CHOIX:          # Plus de place : on s'arrête.
			break
		if _sujet_disponible(sujet):
			sujets.append({"texte": sujet["choix"], "action": "sujet", "sujet": sujet})
	var tous: Array = sujets + autres
	while tous.size() > MAX_CHOIX:                              # Toujours trop ? On retire "Saluer", puis "Me présenter".
		for action in ["saluer", "nom", "confier"]:
			var trouve := tous.filter(func(o): return o["action"] == action)
			if not trouve.is_empty():
				tous.erase(trouve[0])
				break
	return tous


# Vrai si un sujet peut être proposé maintenant (conditions, relation, activité, déjà vu...).
func _sujet_disponible(sujet: Dictionary) -> bool:
	if sujet.get("unique", false) and Memoire.sait(id + ":sujet:" + sujet["id"]):  # Sujet unique déjà abordé.
		return false
	if Memoire.relation(id) < sujet.get("relation_min", -99):    # Il ne t'apprécie pas encore assez pour en parler.
		return false
	if sujet.has("activite") and pnj.activite.get("activite") != sujet["activite"]:  # Pas le bon moment.
		return false
	for rumeur in sujet.get("connait", []):                      # Il doit savoir certaines choses sur toi.
		if not Memoire.connait(id, rumeur):
			return false
	return Memoire.conditions_remplies(sujet.get("si", []))      # Et les faits demandés doivent être vrais.


# La question posée au-dessus des choix, selon la relation.
func _question() -> String:
	var relation := Memoire.relation(id)
	var questions: Dictionary = communs.get("questions", {})
	if relation >= 4:
		return _au_hasard(questions.get("ami", ["Autre chose ?"]))
	if relation <= -2:
		return _au_hasard(questions.get("froid", ["Quoi ?"]))
	return _au_hasard(questions.get("neutre", ["Autre chose ?"]))


# Applique le choix du joueur.
func _executer(option: Dictionary) -> void:
	match option["action"]:
		"sujet":
			await _traiter_sujet(option["sujet"])
		"nom":
			await _se_presenter()
		"confier":
			await _confier()
		"saluer":
			await _saluer()
		"insulter":
			await _insulter()
		"excuse":
			await _s_excuser()
		"au_revoir":
			await _dire([_reaction("au_revoir")])
			finie = true


# Un sujet propre au PNJ : il répond, les conséquences s'appliquent,
# puis éventuellement de nouveaux choix s'ouvrent (une discussion en profondeur).
func _traiter_sujet(sujet: Dictionary) -> void:
	Memoire.noter(id + ":sujet:" + sujet.get("id", ""))         # Il se souvient que vous en avez parlé.
	if sujet.has("heros"):                                       # Ce que dit le héros (facultatif).
		await Dialogue.parler(_nom_heros(), _formater(sujet["heros"]))
	await _dire(sujet.get("reponse", []))                        # Sa réponse.
	await _appliquer(sujet.get("effets", {}))                    # Les conséquences.
	var suites: Array = sujet.get("options", []).filter(func(s): return _sujet_disponible(s))
	if suites.is_empty():                                        # Pas de suite : retour aux choix principaux.
		return
	var textes: Array = suites.map(func(s): return s["choix"])
	var index: int = await Dialogue.choisir(pnj.nom, _f(sujet.get("question", "...")), textes)
	await _traiter_sujet(suites[index])                          # La suite choisie (qui peut avoir ses propres suites).


# Les conséquences d'un sujet : relation, faits retenus, rumeurs, annonce (mission...), fin de discussion.
func _appliquer(effets: Dictionary) -> void:
	Memoire.changer_relation(id, effets.get("relation", 0))
	for fait in effets.get("noter", []):
		Memoire.noter(fait)
	for fait in effets.get("oublier", []):
		Memoire.oublier(fait)
	for rumeur in effets.get("rumeurs", []):        # Il apprend quelque chose qu'il pourra raconter.
		Memoire.apprendre(id, rumeur)
	if effets.has("annonce"):                        # Message spécial (ex : "Nouvelle mission : ...").
		await Dialogue.parler("", ["★ " + effets["annonce"]])
	if effets.get("fin", false):                     # Le PNJ met fin à la discussion.
		finie = true


# Saluer : poli, +1 de relation (une seule fois par jour, sinon ça ferait bizarre).
func _saluer() -> void:
	a_salue = true
	await Dialogue.parler(_nom_heros(), ["Bonjour, " + pnj.nom + " !"])
	if Memoire.valeur(id + ":salue_le_jour", -1) != Horloge.jour:
		Memoire.noter(id + ":salue_le_jour", Horloge.jour)
		Memoire.changer_relation(id, 1)
	await _dire([_reaction("salut")])


# Insulter : la relation chute selon son caractère, il s'en souviendra, et les témoins aussi.
func _insulter() -> void:
	await Dialogue.parler(_nom_heros(), [_au_hasard(communs.get("insultes", ["Espèce de... !"]))])
	var caractere: String = infos.get("caractere", "calme")
	var nombre: int = Memoire.valeur(id + ":nb_insultes", 0) + 1     # Combien de fois tu l'as insulté.
	Memoire.noter(id + ":nb_insultes", nombre)
	Memoire.noter(id + ":insulte")
	Memoire.oublier(id + ":excuse")                                  # Les excuses précédentes ne comptent plus.
	Memoire.changer_relation(id, communs.get("perte_insulte", {}).get(caractere, -2))
	Memoire.apprendre(id, "rumeur:insulte:" + id)                    # Il pourra le raconter.
	_prevenir_les_temoins("rumeur:insulte:" + id, "temoins_insulte")
	var reactions: Dictionary = communs.get("reactions_insulte", {}).get(caractere, {})
	if nombre >= 2 and reactions.has("encore"):                      # Récidive : réaction plus forte.
		await _dire([_au_hasard(reactions["encore"])])
	else:
		await _dire([_au_hasard(reactions.get("premiere", ["..."]))])
	if caractere == "timide" or Memoire.relation(id) <= -4 or nombre >= 3:
		finie = true                                                 # Il te tourne le dos.
		pnj.regarder(-pnj.regard)


# S'excuser : il pardonne plus ou moins, selon son caractère et le nombre d'insultes.
func _s_excuser() -> void:
	await Dialogue.parler(_nom_heros(), ["Je suis désolé pour tout à l'heure."])
	var nombre: int = Memoire.valeur(id + ":nb_insultes", 1)
	if nombre >= 3 and randf() < 0.5:                               # Trop c'est trop : il ne pardonne pas encore.
		await _dire([_reaction("pardon_refuse")])
		finie = true
		return
	Memoire.noter(id + ":excuse")
	Memoire.changer_relation(id, 2)
	await _dire([_reaction("pardon")])


# Confier quelque chose : le héros raconte un peu de lui. Le PNJ s'en souviendra
# (et pourra le répéter : "Mira m'a dit que tu cherches du travail...").
func _confier() -> void:
	a_confie = true
	var liste: Array = communs.get("confidences", [])
	var textes: Array = liste.map(func(c): return c["choix"])
	textes.append("Rien, finalement.")                               # Toujours un moyen de se rétracter.
	var index: int = await Dialogue.choisir(pnj.nom, "Je t'écoute.", textes)
	if index >= liste.size():                                        # "Rien, finalement."
		await _dire(["Comme tu veux."])
		return
	var conf: Dictionary = liste[index]
	await Dialogue.parler(_nom_heros(), _formater(conf.get("heros", [])))
	Memoire.noter(id + ":confidence", conf["id"])                    # Il retient ce que tu lui as dit...
	Memoire.noter(id + ":confie:" + conf["id"])
	Memoire.apprendre(id, "rumeur:confidence:" + conf["id"])         # ... et pourra le répéter.
	var personnelle: Array = infos.get("reactions_confidences", {}).get(conf["id"], [])  # Réaction propre à ce PNJ ?
	await _dire(personnelle if not personnelle.is_empty() else [_au_hasard(conf.get("reaction", ["Je vois."]))])
	Memoire.changer_relation(id, 1)                                  # Se confier rapproche.


# Les villageois proches voient la scène : ils l'apprennent et réagissent dans une bulle.
func _prevenir_les_temoins(rumeur: String, liste_phrases: String) -> void:
	for autre in pnj.get_tree().get_nodes_in_group("villageois"):
		if autre == pnj or autre.cache:
			continue
		var ecart: Vector2i = autre.case - pnj.case
		if abs(ecart.x) + abs(ecart.y) > DISTANCE_TEMOINS:
			continue
		Memoire.apprendre(autre.identifiant, rumeur, "temoin")       # Il a tout vu.
		Memoire.changer_relation(autre.identifiant, -1)              # Ça ne lui plaît pas non plus.
		autre.regarder_vers(heros)
		autre.dire(_au_hasard(communs.get(liste_phrases, ["!"])), 3.0)


# ---------------------------------------------------------------------------
# OUTILS
# ---------------------------------------------------------------------------

# Le PNJ dit des lignes dans la boîte de dialogue (avec les mots-clés remplacés).
func _dire(lignes: Array) -> void:
	await Dialogue.parler(pnj.nom, _formater(lignes))


# Une réaction commune (conversations.json -> "reactions"), adaptée à la relation : "ami", "neutre" ou "froid".
func _reaction(nom: String) -> String:
	var possibles: Dictionary = communs.get("reactions", {}).get(nom, {})
	var relation := Memoire.relation(id)
	var humeur := "ami" if relation >= 4 else ("froid" if relation <= -2 else "neutre")
	var phrases: Array = possibles.get(humeur, possibles.get("neutre", []))
	return _au_hasard(phrases) if not phrases.is_empty() else ""


# Les lignes que dit le PNJ à propos d'une rumeur (ex : "Bram m'a dit que tu l'avais insulté.").
func _lignes_rumeur(rumeur: String, source: String) -> Array:
	var morceaux := rumeur.split(":")                     # "rumeur:insulte:bram" -> ["rumeur", "insulte", "bram"]
	if morceaux.size() < 2:
		return []
	var type := morceaux[1]                               # "insulte", "nom", "confidence"...
	var detail := morceaux[2] if morceaux.size() > 2 else ""  # "bram", "travail"...
	if type == "insulte" and detail == id:                # Une rumeur sur une insulte qui le visait : il le sait déjà.
		return []
	var liste := "rumeurs_vues" if source == "temoin" else "rumeurs_au_heros"  # Vu de ses yeux, ou entendu dire ?
	var modeles: Array = communs.get(liste, {}).get(type, [])
	if type == "confidence":                              # Pour une confidence, la phrase dépend de son contenu.
		modeles = _confidence_par_id(detail).get("rumeur", [])
	if modeles.is_empty():
		return []
	var lignes: Array = []
	for ligne in modeles:
		lignes.append(ligne.replace("{source}", _nom_de(source)).replace("{cible}", _nom_de(detail)))
	return lignes


# Remplace les mots-clés dans une liste de lignes.
func _formater(lignes: Array) -> Array:
	return lignes.map(func(l): return _f(l))


# Remplace les mots-clés dans une ligne : {joueur} (ton prénom s'il le connaît), {nom}, {heure}.
func _f(texte: String) -> String:
	var prenom := Memoire.nom_du_heros() if Memoire.connait(id, "rumeur:nom") else "voyageur"
	return texte.format({"joueur": prenom, "nom": pnj.nom, "heure": Horloge.texte_heure()})


# Le nom à afficher quand le héros parle.
func _nom_heros() -> String:
	var nom := Memoire.nom_du_heros()
	return nom if nom != "" else "Toi"


# Le prénom d'un villageois à partir de sa clé ("bram" -> "Bram").
func _nom_de(cle: String) -> String:
	return Donnees.villageois.get(cle, {}).get("nom", cle)


# Retrouve un sujet de ce PNJ à partir de son identifiant.
func _sujet_par_id(cle: String) -> Dictionary:
	for sujet in infos.get("sujets", []):
		if sujet.get("id") == cle:
			return sujet
	return {}


# Retrouve une confidence (conversations.json) à partir de son identifiant.
func _confidence_par_id(cle: String) -> Dictionary:
	for conf in communs.get("confidences", []):
		if conf.get("id") == cle:
			return conf
	return {}


# Un élément au hasard dans une liste (ou "" si la liste est vide).
func _au_hasard(liste: Array) -> String:
	return liste.pick_random() if not liste.is_empty() else ""
