# test_dialogues.gd : les DIALOGUES À CHOIX (jeu/systemes/dialogues.gd, jeu/dialogues/) et les AFFINITÉS (amitie.gd).
# On vérifie : les choix affichés (en liste, sous la réplique, flèches), les conséquences appliquées (une seule fois),
# les conditions (moment, météo, affinité, drapeau, quête), les paliers, les émotes ♥ / 💢, la sauvegarde,
# l'onglet « Liens » du journal, la boîte qui tient dans l'écran à chaque taille, et la quête de Léna intacte.

extends TestBase

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const BAC := "res://jeu/essai/bac_a_sable_dialogues.tscn"
const LONGUE := "Voici une très longue réplique pour vérifier que la boîte de dialogue reste dans l'écran, même avec trois réponses en dessous et le texte en très grand : elle doit tout montrer sans rien couper, ni le nom, ni le texte, ni les choix."
const TROIS := ["Je vous tiens compagnie, si vous voulez.", "Vous étiez quoi, vous, avant ?", "Vous êtes toujours aussi aimable ?"]


# Tout comme au début.
func _remettre() -> void:
	Emotes.reinitialiser()                                     # (les quêtes et les marqueurs du début)
	Sac.reinitialiser()
	Amitie.reinitialiser()                                     # (les dialogues aussi)
	Meteo.forcee = "clair"                                     # Un temps connu (pas de pluie).
	Horloge.regler(9.0)                                        # Le matin.
	arbre().paused = false


# Remet l'heure et la météo normales après un test.
func _finir() -> void:
	Meteo.forcee = ""
	Horloge.regler(8.0)
	Amitie.reinitialiser()
	Emotes.reinitialiser()
	Sac.reinitialiser()


func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Le monde, dans le bac à sable des dialogues, le héros face à un personnage (en dessous de lui, regard vers le haut).
func _monde(devant: Vector2i) -> Monde:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, devant + Vector2i.DOWN, Vector2i.UP, HEROS)
	await arbre().process_frame
	return monde


# Avance la boîte jusqu'à ce que les réponses s'affichent (ou qu'elle se ferme). Vrai si des réponses sont là.
func _jusqu_aux_choix(boite: BoiteDialogue) -> bool:
	for i in 30:
		if not boite.ouverte or boite.choix_affiches():
			break
		boite.texte.visible_characters = -1                    # Tout le texte d'un coup...
		boite.ecrites = 99999.0
		await arbre().process_frame                            # (les réponses apparaissent)
		if not boite.choix_affiches() and boite.ouverte:
			boite._ouverte_depuis = -1                          # (pas le même appui qu'à l'ouverture)
			boite.avancer()                                    # ... réplique suivante.
	return boite.ouverte and boite.choix_affiches()


# Lit jusqu'à la fermeture.
func _jusqu_a_la_fin(boite: BoiteDialogue) -> void:
	for i in 30:
		if not boite.ouverte:
			return
		if boite.choix_affiches():
			return
		boite.texte.visible_characters = -1
		boite.ecrites = 99999.0
		boite._ouverte_depuis = -1
		await arbre().process_frame
		if boite.ouverte and not boite.choix_affiches():
			boite.avancer()


# Choisit la réponse n° i (avec les flèches, comme un joueur), puis E.
func _choisir(boite: BoiteDialogue, i: int) -> void:
	var bas := InputEventAction.new()
	bas.action = "bas"
	bas.pressed = true
	for k in i:
		boite._unhandled_input(bas)                            # Flèche bas : la réponse suivante.
	boite._ouverte_depuis = -1
	boite.avancer()                                            # E : valider.
	await arbre().process_frame


# La bulle au-dessus d'un personnage ("" s'il n'en a pas).
func _bulle(p: Node) -> String:
	for b in p.get_children():
		if b is BulleEmote and not b.is_queued_for_deletion():
			return b.symbole
	return ""


# ------------------------------------------------------------------ AFFINITÉ ET PALIERS

func test_paliers_et_bornes() -> void:
	_remettre()
	egal(Amitie.palier("Quelqu'un"), "Inconnu", "Jamais parlé : « Inconnu »")
	Amitie.rencontrer("Quelqu'un")
	egal(Amitie.palier("Quelqu'un"), "Connaissance", "Après une rencontre (5) : « Connaissance »")
	var attendus := {0: "Brouillé", 2: "Brouillé", 3: "Distant", 4: "Distant", 5: "Connaissance", 6: "Ami", 7: "Ami", 8: "Proche", 9: "Proche", 10: "Lié"}
	for v in attendus:
		egal(Amitie.palier_de_valeur(v), attendus[v], "Palier de %d" % v)
	Amitie.regler("Quelqu'un", 9)
	egal(Amitie.ajouter("Quelqu'un", 3), 1, "ajouter() renvoie le vrai changement (9 → 10)")
	egal(Amitie.ajouter("Quelqu'un", 1), 0, "Déjà à 10 : aucun changement")
	verifier(Amitie.rang_palier("Ami") > Amitie.rang_palier("Connaissance"), "« Ami » est au-dessus de « Connaissance »")
	verifier("Quelqu'un" in Amitie.connus(), "Un personnage rencontré est dans la liste des liens")
	_finir()


# Onglet « Liens » : les plus proches en haut, puis par nom ; filtre par lieu de 1re rencontre ; sauvegardé (décision du 08/12).
func test_liens_tries_et_filtres() -> void:
	_remettre()
	Amitie.rencontrer("Bram", "Champs et moulin")
	Amitie.rencontrer("Aldren", "Valcreux")
	Amitie.rencontrer("Elen", "Valcreux")
	Amitie.rencontrer("Elen", "La Lisière")                       # (revue ailleurs : le lieu de la 1re rencontre reste)
	Amitie.regler("Elen", 9)                                      # Proche
	Amitie.regler("Bram", 6)                                      # Ami
	egal(Amitie.connus_tries(), ["Elen", "Bram", "Aldren"], "Les plus proches en haut")
	egal(Amitie.connus_tries("Valcreux"), ["Elen", "Aldren"], "Filtre « Valcreux » : seulement ceux rencontrés là")
	egal(Amitie.lieux_connus(), ["Champs et moulin", "Valcreux"], "Les lieux du filtre")
	var donnees := Amitie.vers_donnees()                          # Sauvegarde puis rechargement :
	Amitie.reinitialiser()
	Amitie.depuis_donnees(donnees)
	egal(Amitie.lieu_de_rencontre("Bram"), "Champs et moulin", "Le lieu de rencontre est sauvegardé")
	var journal := JournalQuetes.new()                            # Le journal : E change le filtre, chacun son tour.
	journal.onglet = journal.LIENS
	journal.changer_filtre()
	egal(journal.filtre_lieu, "Champs et moulin", "E : 1er lieu")
	journal.changer_filtre()
	egal(journal.filtre_lieu, "Valcreux", "E : 2e lieu")
	journal.changer_filtre()
	egal(journal.filtre_lieu, "", "E : retour à « partout »")
	journal.free()
	_finir()


# ------------------------------------------------------------------ LES CONDITIONS

func test_conditions_moment_et_meteo() -> void:
	_remettre()
	var attendus := {7.0: "matin", 12.0: "midi", 15.0: "apres_midi", 19.5: "soir", 23.0: "nuit", 3.0: "nuit"}
	for h in attendus:
		egal(Dialogues.moment(h), attendus[h], "Moment de %.1f h" % h)
	for h in attendus:                                         # Dame Horace parle de son moment.
		Horloge.regler(h)
		var lignes := Dialogues.repliques_de("Dame Horace")
		verifier(lignes.size() > 0 and ("= " + attendus[h]) in str(lignes) or (attendus[h] == "nuit" and "nuit noire" in str(lignes)), "%.1f h : Dame Horace ne parle pas du bon moment (%s)" % [h, str(lignes)])
	Horloge.regler(9.0)
	Meteo.forcee = "pluie"
	verifier("pluie" in str(Dialogues.repliques_de("Dame Horace")), "Sous la pluie : sa réplique de pluie")
	Meteo.forcee = "orage"
	verifier("pluie" in str(Dialogues.repliques_de("Dame Horace")), "L'orage compte comme la pluie")
	Meteo.forcee = "clair"
	verifier(not "pluie" in str(Dialogues.repliques_de("Dame Horace")), "Beau temps : pas de réplique de pluie")
	_finir()


func test_conditions_affinite_drapeau_quete() -> void:
	_remettre()
	Amitie.regler("Nella", 1)
	verifier("Brouillé" in str(Dialogues.repliques_de("Nella")), "Nella à 1 : réplique « Brouillé »")
	Amitie.regler("Nella", 4)
	verifier("Distant" in str(Dialogues.repliques_de("Nella")), "Nella à 4 : réplique « Distant »")
	Amitie.regler("Nella", 5)
	verifier("Connaissance" in str(Dialogues.repliques_de("Nella")), "Nella à 5 : réplique « Connaissance »")
	Amitie.regler("Nella", 6)
	egal(Dialogues.entree_pour("Nella")["donnees"].get("id", ""), "confidence", "Nella « Ami » : le choix de la confidence s'ouvre")
	Amitie.regler("Nella", 10)
	verifier("Lié" in str(Dialogues.repliques_de("Nella")), "Nella à 10 : réplique « Lié »")
	verifier(Dialogues.conditions_ok({"pas_drapeau": "x"}, "A"), "Drapeau pas levé")
	Dialogues.drapeaux["x"] = true
	verifier(Dialogues.conditions_ok({"drapeau": "x"}, "A") and not Dialogues.conditions_ok({"pas_drapeau": "x"}, "A"), "Drapeau levé")
	verifier(Dialogues.conditions_ok({"pas_quete": "chapeau_lena"}, "A"), "Quête pas commencée")
	Quetes.ajouter("chapeau_lena")
	verifier(Dialogues.conditions_ok({"quete_etape": ["chapeau_lena", 0], "quete_en_cours": "chapeau_lena"}, "A"), "Quête en cours, étape 0")
	verifier(not Dialogues.conditions_ok({"lieu": "Valcreux"}, "A", "La Lisière"), "Condition de lieu")
	_finir()


# Toutes les données de dialogue sont valides : conditions connues, 2 ou 3 choix, choix courts (40 lettres).
func test_donnees_valides() -> void:
	_remettre()
	var conditions := ["moment", "pas_moment", "meteo", "pas_meteo", "jour", "jour_min", "drapeau", "pas_drapeau", "souvenir", "pas_souvenir", "quete_en_cours", "quete_terminee", "pas_quete", "quete_etape", "affinite_min", "affinite_max", "palier_min", "lieu", "pas_lieu"]
	var nb_choix := 0
	var a_verifier := []                                       # Les conversations et les choix (avec les choix en chaîne).
	for f in Dialogues.FICHIERS:
		for nom in f.PERSONNAGES:
			for e in f.PERSONNAGES[nom]:
				a_verifier.append([nom, e])
	while not a_verifier.is_empty():
		var n: Array = a_verifier.pop_back()
		var e: Dictionary = n[1]
		for c in e.get("si", {}):
			verifier(c in conditions, "%s : condition inconnue « %s »" % [n[0], c])
		var liste: Array = e.get("choix", [])
		if liste.is_empty():
			continue
		nb_choix += 1
		verifier(liste.size() >= 2 and liste.size() <= 3, "%s : %d choix (il en faut 2 ou 3)" % [n[0], liste.size()])
		for c in liste:
			verifier(str(c.get("dire", "")).length() <= 40, "%s : choix trop long « %s »" % [n[0], c.get("dire", "")])
			a_verifier.append([n[0], c])
	verifier(nb_choix >= 8, "Il devrait y avoir au moins 8 conversations à choix (%d)" % nb_choix)
	var avec_choix := 0                                        # Au moins 4 villageois de Valcreux ont un vrai choix.
	for nom in Dialogues.FICHIERS[0].PERSONNAGES:
		if Dialogues.FICHIERS[0].PERSONNAGES[nom].any(func(e): return e.has("choix")):
			avec_choix += 1
	verifier(avec_choix >= 4, "Au moins 4 villageois avec un vrai choix (%d)" % avec_choix)
	_finir()


# ------------------------------------------------------------------ LES CHOIX, EN JEU

# Pell : sa question en liste (3 réponses sous la réplique) ; « Occupe-toi de tes affaires » : -1 et 💢 ;
# la 2e fois, la réponse déjà vue est plus pâle et ne compte plus ; la 3e réponse ouvre un 2e choix (le pain, ♥).
func test_choix_et_consequences() -> void:
	_remettre()
	var monde: Monde = await _monde(Vector2i(9, 9))           # Pell est en (9, 9).
	var boite := monde.dialogue
	var pell: Pnj = monde.zone.get_node("Pell")
	verifier(monde.heros.interagir(), "E ne fait rien face à Pell")
	egal(boite.nom.text, "Pell", "Le nom de Pell")
	verifier(await _jusqu_aux_choix(boite), "Les réponses de Pell ne s'affichent pas")
	verifier(boite.liste_choix.visible and not boite.ligne_choix.visible, "Des phrases : les réponses vont en liste")
	egal(boite.liste_choix.get_child_count(), 3, "3 réponses")
	verifier(boite.liste_choix.get_global_rect().position.y > boite.texte.get_global_rect().position.y, "Les réponses sont SOUS la réplique")
	verifier(pell.en_discussion, "Pell attend la réponse (il ne repart pas)")
	await _choisir(boite, 1)                                   # « Occupe-toi de tes affaires. »
	egal(Amitie.de("Pell"), 4, "Réponse sèche : affinité -1")
	egal(_bulle(pell), "💢", "Affinité qui baisse : 💢 au-dessus de Pell")
	verifier(boite.ouverte and "Pardon" in boite.texte.text, "Pell répond après le choix")
	await _jusqu_a_la_fin(boite)
	verifier(not boite.ouverte, "La conversation se ferme")
	verifier(not pell.en_discussion, "Pell reprend sa vie après la conversation")
	await _images(2)
	verifier(monde.heros.interagir(), "On peut lui reparler")
	verifier(await _jusqu_aux_choix(boite), "Les réponses reviennent")
	var b1 := boite.liste_choix.get_child(1) as Button
	var b0 := boite.liste_choix.get_child(0) as Button
	egal(b1.get_theme_color("font_color"), BoiteDialogue.COULEUR_CHOIX_VU, "La réponse déjà vue est plus pâle")
	egal(b0.get_theme_color("font_color"), BoiteDialogue.COULEUR_CHOIX, "Une réponse jamais vue : couleur normale")
	await _choisir(boite, 1)                                   # La même réponse : ne compte plus.
	egal(Amitie.de("Pell"), 4, "Une réponse déjà vue ne change plus l'affinité")
	await _jusqu_a_la_fin(boite)
	await _images(2)
	monde.heros.interagir()
	await _jusqu_aux_choix(boite)
	await _choisir(boite, 2)                                   # « Pose-moi une autre question. » → un 2e choix.
	verifier(await _jusqu_aux_choix(boite), "Le 2e choix (en chaîne) s'affiche")
	egal(boite.liste_choix.get_child_count(), 2, "2 réponses au 2e choix")
	var pains := Sac.compter("pain")
	await _choisir(boite, 0)                                   # « Le pain, bien chaud. » : un pain et +1.
	egal(Sac.compter("pain"), pains + 1, "Le choix donne un pain")
	egal(Amitie.de("Pell"), 5, "Affinité +1")
	egal(_bulle(pell), "♥", "Affinité qui monte : ♥ au-dessus de Pell")
	await _jusqu_a_la_fin(boite)
	monde.free()
	_finir()


# Flèches et souris : haut / bas changent la réponse choisie ; les courtes réponses restent en ligne (Oui / Non).
func test_fleches_et_reponses_courtes() -> void:
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	boite.ouvrir(["Question ?"], "Test", TROIS, [false, true, false])
	await _jusqu_aux_choix(boite)
	egal(boite.choix_actuel(), 0, "La 1re réponse est choisie au départ")
	var bas := InputEventAction.new()
	bas.action = "bas"
	bas.pressed = true
	boite._unhandled_input(bas)
	egal(boite.choix_actuel(), 1, "Flèche bas : la 2e réponse")
	boite._unhandled_input(bas)
	boite._unhandled_input(bas)
	egal(boite.choix_actuel(), 2, "On ne dépasse pas la dernière")
	var haut := InputEventAction.new()
	haut.action = "haut"
	haut.pressed = true
	boite._unhandled_input(haut)
	egal(boite.choix_actuel(), 1, "Flèche haut : on remonte")
	(boite.liste_choix.get_child(2) as Button).mouse_entered.emit()   # La souris passe sur la 3e.
	egal(boite.choix_actuel(), 2, "La souris choisit la réponse survolée")
	(boite.liste_choix.get_child(0) as Button).pressed.emit()          # Clic sur la 1re.
	egal(boite.choix_fait, 0, "Le clic valide la réponse")
	verifier(not boite.ouverte, "La boîte se ferme après le choix")
	boite.ouvrir(["Dormir ?"], "", ["Oui", "Non"])             # Des réponses courtes : en ligne, comme avant.
	await _jusqu_aux_choix(boite)
	verifier(boite.ligne_choix.visible and not boite.liste_choix.visible, "« Oui » / « Non » restent côte à côte")
	boite.fermer()
	egal(boite.choix_fait, -1, "Fermée sans choisir : aucun choix")


# À chaque taille du texte : une longue réplique + 3 choix tiennent dans l'écran (rien ne déborde du cadre).
func test_liste_tient_dans_l_ecran() -> void:
	var avant := Reglages.taille_texte
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	var ecran := boite.get_viewport().get_visible_rect()
	for t in Reglages.TAILLES_TEXTE:
		Reglages.taille_texte = t
		Reglages.taille_texte_changee.emit()
		boite.ouvrir([LONGUE], "Maître Aldren", TROIS)
		await _jusqu_aux_choix(boite)
		await _images()
		var cadre := boite.cadre.get_global_rect()
		verifier(ecran.encloses(cadre), "%s : la boîte sort de l'écran (%s)" % [t, cadre])
		verifier(boite.texte.get_content_height() <= boite.texte.size.y + 1, t + " : texte coupé")
		verifier(cadre.encloses(boite.nom.get_global_rect()), t + " : le nom déborde")
		for b in boite.liste_choix.get_children():
			verifier(cadre.encloses(b.get_global_rect()), "%s : la réponse « %s » déborde du cadre" % [t, b.text])
			egal(b.get_theme_font_size("font_size"), Reglages.police(12), t + " : police des réponses")
		boite.fermer()
	Reglages.taille_texte = avant                              # (Le réglage de l'utilisateur, comme avant.)
	Reglages.taille_texte_changee.emit()


# La place du portrait est prévue (caché pour l'instant) ; montré, le texte se pousse à droite sans déborder.
func test_place_du_portrait() -> void:
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	verifier(boite.portrait != null and not boite.portrait.visible, "Le portrait est prévu, mais caché")
	boite.portrait.visible = true
	boite.ouvrir([LONGUE], "Léna")
	await _images()
	verifier(boite.texte.get_global_rect().position.x >= boite.portrait.get_global_rect().end.x, "Le texte commence après le portrait")
	verifier(boite.cadre.get_global_rect().encloses(boite.texte.get_global_rect()), "Avec le portrait, le texte reste dans le cadre")
	boite.fermer()


# ------------------------------------------------------------------ ÉMOTES, SAUVEGARDE, JOURNAL

func test_emote_au_changement() -> void:
	_remettre()
	var z := creer_zone()
	var p: Pnj = ajouter(z, Pnj.new(), Vector2i(5, 5))
	p.nom_affiche = "Testeur"
	p.emote("♪")                                               # Une bulle de vie déjà là...
	Dialogues.appliquer({"affinite": 1}, "Testeur", p)
	egal(_bulle(p), "♥", "+1 : un cœur (il remplace la note)")
	Dialogues.appliquer({"affinite": -2}, "Testeur", p)
	egal(_bulle(p), "💢", "-2 : 💢")
	egal(Amitie.de("Testeur"), 4, "5 + 1 - 2 = 4")
	for b in p.get_children():
		if b is BulleEmote:
			b.free()
	Amitie.regler("Testeur", 10)
	Dialogues.appliquer({"affinite": 1}, "Testeur", p)         # Déjà au maximum : rien ne change...
	egal(_bulle(p), "", "... donc pas de cœur")
	Dialogues.appliquer({"drapeau": ["a", "b"], "quete_commencer": "chapeau_lena", "pieces": 3}, "Testeur", p)
	verifier(Dialogues.drapeaux.get("a", false) and Dialogues.drapeaux.get("b", false), "Les drapeaux sont levés")
	verifier(Quetes.est_en_cours("chapeau_lena"), "La quête commence")
	egal(Sac.pieces(), 3, "Les pièces sont données")
	z.free()
	_finir()


func test_sauvegarde_des_affinites() -> void:
	_remettre()
	Amitie.regler("Roland", 8)
	Amitie.rencontrer("Léna")
	Dialogues.drapeaux["roland_banc"] = true
	Dialogues.vus["Roland|banc/0"] = true
	var d: Dictionary = JSON.parse_string(JSON.stringify(Amitie.vers_donnees()))   # (comme dans un fichier de sauvegarde)
	Amitie.reinitialiser()
	egal(Amitie.palier("Roland"), "Inconnu", "Après réinitialisation : oublié")
	Amitie.depuis_donnees(d)
	egal(Amitie.de("Roland"), 8, "L'affinité revient")
	egal(Amitie.palier("Roland"), "Proche", "Le palier revient")
	egal(Amitie.palier("Léna"), "Connaissance", "Les rencontres reviennent")
	verifier(Dialogues.drapeaux.get("roland_banc", false), "Les drapeaux reviennent")
	verifier(Dialogues.vus.has("Roland|banc/0"), "Les choix vus reviennent")
	Amitie.depuis_donnees({"Mira": 7})                         # L'ancien format (avant les paliers) marche encore.
	egal(Amitie.de("Mira"), 7, "Ancien format de sauvegarde accepté")
	_finir()


func test_journal_onglet_liens() -> void:
	_remettre()
	Amitie.regler("Roland", 6)
	Amitie.rencontrer("Léna")
	var j := JournalQuetes.ouvrir(lanceur)
	await _images(2)
	var droite := InputEventAction.new()
	droite.action = "droite"
	droite.pressed = true
	j._input(droite)
	j._input(droite)                                           # → → : le 3e onglet.
	await _images(2)
	egal(j.onglet, JournalQuetes.LIENS, "→ → : l'onglet « Liens »")
	egal(j.fiches.size(), 2, "Une fiche par personnage rencontré")
	var textes := ""
	for f in j.fiches:
		for l in f.find_children("*", "", true, false):
			if l is Label:
				textes += l.text + " "
			elif l is RichTextLabel:
				textes += l.get_parsed_text() + " "
	verifier("Roland" in textes and "Ami" in textes, "Roland : palier « Ami » (%s)" % textes)
	verifier("Léna" in textes and "Connaissance" in textes, "Léna : « Connaissance »")
	var chiffres := RegEx.create_from_string("[0-9]")
	verifier(chiffres.search(textes) == null, "Aucun chiffre dans les liens : " + textes)
	j.fermer()
	_finir()


# ------------------------------------------------------------------ VALCREUX ET LA QUÊTE DE LÉNA

# Valcreux : des répliques selon l'heure et la pluie ; la quête de Léna passe AVANT tout (comme avant).
func test_valcreux_et_quete_de_lena() -> void:
	_remettre()
	var z := creer_zone()
	var boite := BoiteDialogue.new()
	lanceur.add_child(boite)
	var lena: Pnj = ajouter(z, Pnj.new(), Vector2i(5, 5))
	lena.nom_affiche = "Léna"
	var aldren: Pnj = ajouter(z, Pnj.new(), Vector2i(8, 5))
	aldren.nom_affiche = "Maître Aldren"
	verifier(not Dialogues.lancer(boite, aldren), "Aldren a sa mission : la quête parle d'abord")
	egal(Dialogues.entree_pour("Léna")["donnees"].get("id", ""), "vent", "Léna, avant la quête : son choix du vent")
	Emotes.apres_discussion("Maître Aldren")                   # Aldren donne la quête.
	verifier(not Dialogues.lancer(boite, lena), "Léna a son « ! » doré : la quête parle d'abord")
	Emotes.apres_discussion("Léna")
	egal(Quetes.etape("chapeau_lena"), 1, "La quête avance comme avant")
	verifier(Dialogues.lancer(boite, lena), "Pendant la recherche : Léna a une réplique de jeu/dialogues/")
	verifier("potager" in str(boite.repliques) and not ("sud" in str(boite.repliques)) and not ("champs" in str(boite.repliques)), "Elle rappelle où chercher (potager, ni sud ni champs) : " + str(boite.repliques))
	var obj_chapeau: String = DonneesQuetes.QUETES["chapeau_lena"]["etapes"][1]["objectif"]
	verifier("potager" in obj_chapeau and not ("sud" in obj_chapeau) and not ("champs" in obj_chapeau), "L'objectif de quête indique le potager (ni sud ni champs) : " + obj_chapeau)
	boite.fermer()
	Emotes.souvenir_vu("chapeau")
	egal(Emotes.marqueur_de("Léna"), "rendre", "Après l'épouvantail : « ? » doré")
	verifier(not Dialogues.lancer(boite, lena), "« ? » doré : la quête parle d'abord")
	egal(Emotes.apres_discussion("Léna"), "♥", "Léna remercie avec un cœur")
	verifier(Quetes.est_terminee("chapeau_lena"), "La quête est terminée")
	verifier(not Dialogues.lancer(boite, lena), "Après la quête : son merci (emotes.gd) d'abord")
	verifier(Dialogues.lancer(boite, aldren), "Aldren, après la quête : sa conversation à choix")
	boite.fermer()
	Dialogues.drapeaux["willem_poste"] = true                  # (Willem a déjà posé sa question.)
	Meteo.forcee = "pluie"                                     # La pluie change ce que disent les villageois.
	for nom in ["Mira", "Willem", "Gilles", "Bram"]:
		verifier("pluie" in str(Dialogues.repliques_de(nom)).to_lower() or "pleut" in str(Dialogues.repliques_de(nom)), "%s ne parle pas de la pluie" % nom)
	Meteo.forcee = "clair"
	Horloge.regler(12.0)
	verifier("pause" in str(Dialogues.repliques_de("Mira")), "Mira, à midi : sa pause")
	Horloge.regler(7.0)
	verifier("désherbe" in str(Dialogues.repliques_de("Gilles")), "Gilles, le matin : il désherbe")
	Amitie.regler("Roland", 7)
	Dialogues.drapeaux["roland_banc"] = true
	verifier("assez grand pour deux" in str(Dialogues.repliques_de("Roland", "Valcreux")), "Roland « Ami » : il partage son banc")
	Amitie.regler("Roland", 2)
	verifier("Passe ton chemin" in str(Dialogues.repliques_de("Roland", "Valcreux")), "Roland « Brouillé » : il te renvoie")
	z.free()
	_finir()


# Après « recommencer » dans le bac à sable des dialogues, Amitie.lieux n'a plus Pell, Dame Horace ni Nella.
func test_bac_recommencer_efface_lieux() -> void:
	_remettre()                                                # Remet l'état de départ propre.
	var bac: Node = load(BAC).instantiate()                    # Charge le bac à sable des dialogues.
	lanceur.add_child(bac)                                     # L'ajoute à l'arbre de scène.
	for nom in ["Pell", "Dame Horace", "Nella"]:               # Enregistre un lieu de rencontre pour chacun.
		Amitie.rencontrer(nom, "Bac à sable")
		verifier(Amitie.lieux.has(nom), "%s a un lieu avant recommencer" % nom)
	var msg: String = bac.essai(4)                             # Lance « essai 4 » (tout recommencer).
	verifier("Inconnu" in msg, "Le message indique le retour à « Inconnu » : " + msg)
	for nom in ["Pell", "Dame Horace", "Nella"]:               # Vérifie que les trois lieux ont été effacés.
		verifier(not Amitie.lieux.has(nom), "%s n'a plus de lieu après recommencer" % nom)
	bac.free()                                                 # Libère le bac à sable.
	_finir()
