# test_cris_ennemis.gd : vérifie les cris d'ennemis quand ils repèrent le héros (choix D d'Issouf).
# Chaque monstre a son cri (ou « emote_exclamation » en secours), et un seul cri joue à la fois pour toute la meute.

extends TestBase


# Remet l'état audio à zéro avant chaque test.
func _debut() -> void:
	Sons.auto = false                                              # Pas de musique automatique pendant le test.
	Sons.arreter_cri_ennemi()                                      # Efface tout cri en cours.
	Sons.derniers_effets.clear()                                   # Vide l'historique des effets joués.


# Remet l'audio normal après le test.
func _fin() -> void:
	Sons.arreter_cri_ennemi()                                      # Stoppe le cri de test.
	Sons.derniers_effets.clear()                                   # Vide l'historique.
	Sons.auto = true                                               # Rétablit le suivi automatique.


# Fabrique un monstre sur la carte pour les tests (sans combat automatique).
func _monstre(z: Zone, id: String, pos: Vector2i) -> MonstreCarte:
	var m := MonstreCarte.new()                                    # Un nouveau monstre sur la carte.
	m.groupe = [id]                                                # Son identifiant dans DonneesMonstres.
	m.auto = false                                                 # Pas de combat automatique.
	ajouter(z, m, pos)                                             # Placé sur la carte.
	return m


# (1) Chaque monstre de DonneesMonstres a son propre cri, et le fichier existe à volume doux.
func test_bon_cri_par_ennemi() -> void:
	_debut()
	for id in DonneesMonstres.FICHES:                              # Pour chaque monstre connu du jeu :
		var nom_effet := Sons.effet_cri_ennemi(id)                 # Le nom de son cri...
		egal(nom_effet, "cri_" + id, "Le monstre « %s » doit avoir son propre cri" % id)
		verifier(Sons.EFFETS.has(nom_effet), "Effet manquant dans Sons.EFFETS : %s" % nom_effet)
		var info: Array = Sons.EFFETS[nom_effet]                   # [volume_db, fichiers].
		verifier(float(info[0]) <= -8.0, "Le cri « %s » doit avoir un volume doux (<= -8 dB)" % nom_effet)
		for chemin in info[1]:                                     # Chaque fichier cité existe bien :
			verifier(ResourceLoader.exists(Sons.DOSSIER + chemin), "Fichier cri introuvable : %s" % chemin)
	var z := creer_zone()                                          # Une carte de test.
	var loup := _monstre(z, "loup", Vector2i(2, 2))                # Un loup...
	loup.alerter()                                                 # ... repère le héros :
	egal(Sons.derniers_effets.back(), "cri_loup", "alerter() sur un loup doit jouer cri_loup")
	Sons.arreter_cri_ennemi()                                      # Laisse le cri suivant jouer.
	var gobelin := _monstre(z, "gobelin", Vector2i(6, 2))          # Un gobelin...
	gobelin._s_affoler("fuir")                                     # ... s'affole :
	egal(Sons.derniers_effets.back(), "cri_gobelin", "_s_affoler() sur un gobelin doit jouer cri_gobelin")
	_fin()


# (2) Un ennemi sans cri connu garde le son de secours « emote_exclamation ».
func test_son_de_secours() -> void:
	_debut()
	egal(Sons.effet_cri_ennemi("monstre_inconnu"), "emote_exclamation", "Un monstre inconnu doit utiliser emote_exclamation")
	var z := creer_zone()                                          # Une carte de test.
	var inconnu := _monstre(z, "monstre_inconnu", Vector2i(3, 3))  # Un monstre sans cri dédié.
	inconnu.alerter()                                              # Il repère le héros :
	egal(Sons.derniers_effets.back(), "emote_exclamation", "alerter() sans cri connu doit jouer emote_exclamation")
	_fin()


# (3) Une meute de 4 loups alertée en même temps ne joue qu'UN SEUL cri, mais garde la bulle « ! » sur chacun.
func test_meute_un_seul_cri() -> void:
	_debut()
	var z := creer_zone()                                          # Une carte de test.
	var loups: Array[MonstreCarte] = []                            # Les 4 loups de la meute.
	for i in 4:                                                    # Placés côte à côte (à portée d'appel) :
		loups.append(_monstre(z, "loup", Vector2i(2 + i, 5)))
	loups[0].alerter()                                             # Le premier repère le héros et alerte la meute.
	for loup in loups:                                             # Tous les 4 poursuivent et ont leur bulle « ! » :
		egal(loup.etat, "poursuivre", "Toute la meute doit passer en poursuite")
		verifier(Emotes.a_une_bulle(loup), "Chaque loup de la meute doit garder sa bulle « ! »")
	var cris := Sons.derniers_effets.filter(func(n: String) -> bool: return n.begins_with("cri_"))
	egal(cris.size(), 1, "Une meute de 4 alertée ne doit jouer qu'un seul cri")
	egal(cris[0], "cri_loup", "Le seul cri joué par la meute doit être cri_loup")
	var gobelin := _monstre(z, "gobelin", Vector2i(10, 10))        # Un autre ennemi pendant que le cri joue encore :
	gobelin.alerter()                                              # Il s'alerte aussi...
	cris = Sons.derniers_effets.filter(func(n: String) -> bool: return n.begins_with("cri_"))
	egal(cris.size(), 1, "Tant qu'un cri joue encore, un autre ennemi doit se taire")
	verifier(Emotes.a_une_bulle(gobelin), "Le gobelin silencieux garde quand même sa bulle « ! »")
	Sons.arreter_cri_ennemi()                                      # Une fois le cri terminé :
	var slime := _monstre(z, "slime", Vector2i(12, 10))            # Un autre ennemi peut crier à nouveau :
	slime.alerter()
	cris = Sons.derniers_effets.filter(func(n: String) -> bool: return n.begins_with("cri_"))
	egal(cris.size(), 2, "Après la fin du cri précédent, le cri suivant peut jouer")
	egal(cris[1], "cri_slime", "Le nouveau cri doit être cri_slime")
	_fin()
