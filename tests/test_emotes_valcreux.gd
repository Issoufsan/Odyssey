# test_emotes_valcreux.gd : vérifie que les ÉMOTES et les MARQUEURS DE QUÊTE fonctionnent dans le VRAI jeu
# (Valcreux, Champs et moulin, La Lisière), et pas seulement dans le bac à sable.

extends TestBase                                                              # La base des tests (verifier, egal...).

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"                   # La scène du village de Valcreux.
const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"                       # La scène des Champs et moulin.
const LISIERE := "res://jeu/cartes/valcreux/lisiere.tscn"                     # La scène de La Lisière.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"       # Le dessin du héros (pour le test d'approche).

var _sauve := []                                                              # L'horloge d'avant le test (rendue à la fin).


# Note l'horloge, l'arrête à l'heure voulue et remet les émotes et quêtes à zéro.
func _preparer(heure := 10.0) -> void:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]                  # On mémorise l'état de l'horloge.
	Horloge.en_pause = true                                                   # On met l'horloge en pause.
	Horloge.regler(heure)                                                     # On fixe l'heure pour le test.
	Emotes.reinitialiser()                                                    # On remet marqueurs et souvenirs au début.


# Rend l'horloge d'avant le test et remet les émotes à zéro.
func _remettre() -> void:
	Horloge.heure = _sauve[0]                                                 # On restaure l'heure.
	Horloge.jour = _sauve[1]                                                  # On restaure le jour.
	Horloge.en_pause = _sauve[2]                                              # On restaure l'état de pause.
	Emotes.reinitialiser()                                                    # On nettoie les émotes et marqueurs.


# Charge une carte du vrai jeu dans l'arbre de scène et attend une image pour les nœuds différés.
func _charger(chemin: String) -> Zone:
	var zone := (load(chemin) as PackedScene).instantiate() as Zone           # On instancie la carte demandée.
	lanceur.add_child(zone)                                                   # On l'ajoute au lanceur de tests.
	await arbre().process_frame                                               # On attend l'image suivante (pose des marqueurs).
	return zone                                                               # On renvoie la carte prête.


# Renvoie les bulles d'émote actuellement posées sur ce nœud.
func _bulles(n: Node) -> Array:
	return n.get_children().filter(func(b): return b is BulleEmote and not b.is_queued_for_deletion())


# Dans Valcreux, Maître Aldren a « ! » (quête à donner) et Léna « ! » gris puis « ! » doré ; les réactions s'affichent.
func test_valcreux_marqueur_quete() -> void:
	_preparer(10.0)                                                           # À 10 h, les villageois sont réveillés.
	var valcreux := await _charger(VALCREUX)                                  # On charge le vrai village de Valcreux.
	var aldren := valcreux.get_node_or_null("Maître Aldren") as Pnj           # On récupère Maître Aldren.
	var lena := valcreux.get_node_or_null("Léna") as Pnj                      # On récupère Léna.
	verifier(aldren != null and lena != null, "Aldren et Léna doivent exister dans Valcreux")
	if aldren == null or lena == null:                                        # Si l'un manque, on arrête le test ici.
		_remettre()
		return
	var marqueur_aldren := aldren.marqueur_noeud                              # Le nœud marqueur d'Aldren.
	var marqueur_lena := lena.marqueur_noeud                                  # Le nœud marqueur de Léna.
	verifier(marqueur_aldren != null and marqueur_lena != null, "Chaque PNJ de Valcreux doit avoir un MarqueurQuete")
	if marqueur_aldren == null or marqueur_lena == null:                      # Sécurité si le marqueur manque.
		_remettre()
		return
	marqueur_aldren._process(0.016)                                           # On met à jour le marqueur d'Aldren.
	marqueur_lena._process(0.016)                                             # On met à jour le marqueur de Léna.
	egal(marqueur_aldren.etat, "mission", "Au début dans Valcreux, Aldren doit avoir le marqueur mission")
	egal(marqueur_aldren._signe(), "!", "Aldren doit montrer « ! » pour sa quête à donner")
	verifier(marqueur_aldren.visible, "Le « ! » d'Aldren doit être visible dans Valcreux")
	egal(marqueur_lena.etat, "plus_tard", "Au début, Léna doit avoir le marqueur plus_tard")
	egal(marqueur_lena._signe(), "!", "Léna doit montrer « ! » gris au début")
	verifier(not aldren.repliques_pour(null).is_empty(), "Aldren doit avoir des répliques de mission")
	aldren.fin_de_discussion()                                                # On termine la discussion avec Aldren.
	egal(aldren.marqueur, "", "Après discussion, le marqueur d'Aldren doit disparaître")
	marqueur_lena._process(0.016)                                             # On rafraîchit le marqueur de Léna.
	egal(marqueur_lena.etat, "mission", "Léna doit passer au marqueur mission après Aldren")
	verifier(not lena.repliques_pour(null).is_empty(), "Léna doit avoir des répliques de mission")
	lena.fin_de_discussion()                                                  # On parle à Léna pour accepter la recherche.
	egal(lena.marqueur, "", "Après avoir parlé à Léna, son marqueur disparaît pendant la recherche")
	var bulles_lena := _bulles(lena)                                          # Les bulles de réaction sur Léna.
	egal(bulles_lena.size(), 1, "Léna doit montrer une bulle de réaction")
	if bulles_lena.size() == 1:                                               # On vérifie sa bulle d'inquiétude.
		egal(bulles_lena[0].symbole, "💧", "Léna doit réagir avec 💧")
	_remettre()                                                               # On remet l'horloge et les émotes à zéro.


# Dans Valcreux, un PNJ montre une émote de caractère, puis se calme et montre « ? » quand le chapeau est vu.
func test_valcreux_emote_caractere_et_rendu() -> void:
	_preparer(10.0)                                                           # À 10 h, Léna et Roland sont dehors.
	Emotes.ecart_min = 0.0                                                    # On retire l'attente globale pour le test.
	var valcreux := await _charger(VALCREUX)                                  # On charge Valcreux.
	var lena := valcreux.get_node_or_null("Léna") as Pnj                      # On récupère Léna.
	verifier(lena != null, "Léna doit exister dans Valcreux")
	if lena == null:                                                          # Si absente, on arrête.
		_remettre()
		return
	verifier(not lena.emotes_caractere.is_empty(), "Léna doit avoir des émotes de caractère dans Valcreux")
	lena._avant_emote = 0.0                                                   # On force le délai d'émote à zéro.
	lena.vivre_emotes(0.1)                                                    # On fait vivre ses émotes.
	var bulles := _bulles(lena)                                               # On récupère les bulles affichées sur Léna.
	egal(bulles.size(), 1, "Léna doit afficher une bulle d'émote de caractère")
	if bulles.size() == 1:                                                    # On vérifie que le symbole est bien un des siens.
		verifier(bulles[0].symbole in lena.emotes_caractere, "L'émote affichée doit venir du caractère de Léna")
		bulles[0].free()                                                      # On nettoie la bulle pour la suite du test.
	Emotes.souvenir_vu("chapeau")                                             # On simule la découverte du chapeau.
	egal(lena.emote_de_vie(), "", "Une fois le chapeau vu, Léna ne doit plus montrer d'émote d'inquiétude")
	var marqueur_lena := lena.marqueur_noeud                                  # Le marqueur de Léna.
	marqueur_lena._process(0.016)                                             # On met à jour le marqueur.
	egal(marqueur_lena.etat, "rendre", "Après avoir vu le chapeau, Léna doit passer à rendre")
	egal(marqueur_lena._signe(), "?", "Léna doit montrer « ? » pour rendre la quête")
	verifier(not lena.repliques_pour(null).is_empty(), "Léna doit avoir des répliques pour rendre la quête")
	lena.fin_de_discussion()                                                  # On rend la quête à Léna.
	egal(lena.marqueur, "", "La quête finie, Léna n'a plus de marqueur")
	var bulles_fin := _bulles(lena)                                           # On récupère sa bulle de remerciement.
	egal(bulles_fin.size(), 1, "Léna doit montrer un cœur en remerciement")
	if bulles_fin.size() == 1:                                                # On vérifie le cœur.
		egal(bulles_fin[0].symbole, "♥", "La réaction de fin de quête doit être ♥")
	_remettre()                                                               # On remet l'horloge et les émotes à zéro.


# Dans Champs et Lisière, Gilles ronfle (💤) et Willem réagit à l'approche (💧).
func test_champs_et_lisiere_emotes() -> void:
	_preparer(10.0)                                                           # À 10 h, Gilles et Willem sont à leur poste.
	Emotes.ecart_min = 0.0                                                    # Pas d'attente globale entre bulles.
	var champs := await _charger(CHAMPS)                                      # On charge les Champs et moulin.
	var gilles := champs.get_node_or_null("Gilles") as Pnj                    # On récupère Gilles.
	verifier(gilles != null, "Gilles doit exister dans les Champs")
	if gilles != null:                                                        # Si Gilles est présent, on teste son ronflement.
		verifier(gilles.emotes_caractere.has("💤"), "Gilles doit avoir l'émote 💤")
		gilles._avant_emote = 0.0                                             # On force son émote de sieste.
		gilles.vivre_emotes(0.1)                                              # On exécute vivre_emotes.
		var bulles_gilles := _bulles(gilles)                                  # On récupère les bulles de Gilles.
		egal(bulles_gilles.size(), 1, "Gilles doit afficher sa bulle 💤")
		if bulles_gilles.size() == 1:                                         # On vérifie le symbole 💤.
			egal(bulles_gilles[0].symbole, "💤", "Gilles doit montrer 💤")
	var lisiere := await _charger(LISIERE)                                    # On charge La Lisière.
	var willem := lisiere.get_node_or_null("Willem") as Pnj                   # On récupère Willem.
	verifier(willem != null, "Willem doit exister à La Lisière")
	if willem != null:                                                        # Si Willem est présent, on teste sa réaction d'approche.
		egal(willem.emote_approche, "💧", "Willem doit avoir 💧 en émote d'approche")
		var heros := ajouter(lisiere, Heros.new(), willem.case + Vector2i(0, 1), HEROS) as Heros   # On place le héros devant lui.
		heros.en_mouvement = false                                            # Le héros ne court pas (pas de surprise « ! »).
		willem.vivre_emotes(0.1)                                              # Willem détecte l'approche du héros.
		var bulles_willem := _bulles(willem)                                  # On récupère la bulle de Willem.
		egal(bulles_willem.size(), 1, "Willem doit afficher une bulle quand le héros s'approche")
		if bulles_willem.size() == 1:                                         # On vérifie le symbole 💧.
			egal(bulles_willem[0].symbole, "💧", "Willem doit montrer 💧 à l'approche du héros")
	_remettre()                                                               # On remet l'horloge et les émotes à zéro.
