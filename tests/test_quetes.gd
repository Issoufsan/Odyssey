# test_quetes.gd : le SYSTÈME DE QUÊTES (jeu/systemes/quetes.gd), le JOURNAL (touche J, journal_quetes.gd),
# le BANDEAU d'objectif (bandeau_objectif.gd), les MARQUEURS qui suivent la quête,
# et la quête de démonstration « Le chapeau de Léna » branchée dessus (même comportement visible qu'avant).

extends TestBase

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const BAC := "res://jeu/essai/bac_a_sable_boutique.tscn"


# Tout comme au début.
func _remettre() -> void:
	Emotes.reinitialiser()                                     # (remet aussi les quêtes et les marqueurs du début)
	Sac.reinitialiser()
	EtatHeros.reinitialiser()
	Boutique.reinitialiser()
	Amitie.reinitialiser()
	arbre().paused = false


# ------------------------------------------------------------------ LE SYSTÈME

# Ajouter, avancer d'étape, terminer : l'état, l'objectif, les marqueurs de chaque étape, le gain.
func test_etapes_et_marqueurs() -> void:
	_remettre()
	egal(Emotes.marqueur_de("Maëlle"), "mission", "Avant la quête : « ! » doré (marqueurs « avant »)")
	verifier(not Quetes.est_connue("essai_gateau"), "Au début, la quête est inconnue")
	verifier(Quetes.ajouter("essai_gateau"), "ajouter() doit commencer la quête")
	verifier(not Quetes.ajouter("essai_gateau"), "ajouter() deux fois ne la recommence pas")
	egal(Quetes.etape("essai_gateau"), 0, "Elle commence à l'étape 0")
	egal(Quetes.objectif_actuel("essai_gateau"), "Achète un gâteau au miel chez la Marchande d'essai.", "L'objectif de l'étape 0")
	egal(Emotes.marqueur_de("Maëlle"), "", "Étape 0 : Maëlle n'a plus de marqueur")
	egal(Quetes.en_cours(), ["essai_gateau"], "Elle est en cours")
	Quetes.avancer("essai_gateau")
	egal(Quetes.etape("essai_gateau"), 1, "avancer() : étape 1")
	egal(Emotes.marqueur_de("Maëlle"), "rendre", "Étape 1 : Maëlle a un « ? » doré")
	Quetes.aller_a_etape("essai_gateau", 0)
	egal(Quetes.etape("essai_gateau"), 1, "On ne revient jamais en arrière")
	egal(Quetes.nombre_etapes("essai_gateau"), 2, "La quête d'essai n'a que 2 étapes (acheter, donner)")
	Quetes.avancer("essai_gateau")                             # Après la dernière étape (donner) : terminée.
	verifier(Quetes.est_terminee("essai_gateau"), "Après la dernière étape, la quête est terminée")
	egal(Quetes.objectif_actuel("essai_gateau"), "Quête terminée.", "L'objectif d'une quête terminée")
	egal(Emotes.marqueur_de("Maëlle"), "", "Terminée : plus de marqueur (Maëlle)")
	egal(Emotes.marqueur_de("Marchande d'essai"), "", "Terminée : la marchande n'a jamais de « ? »")
	egal(Sac.pieces(), 10, "Le gain : 10 pièces")
	egal(Amitie.de("Maëlle"), 6, "Le gain : +1 d'amitié avec Maëlle")
	egal(Quetes.en_cours(), [], "Plus en cours")
	egal(Quetes.terminees(), ["essai_gateau"], "Dans les quêtes terminées")
	Quetes.avancer("essai_gateau")                             # Terminée : plus rien ne bouge (pas deux gains).
	egal(Sac.pieces(), 10, "Pas deux fois le gain")
	_remettre()


# Les marqueurs dessinés au-dessus d'un villageois suivent la quête (pnj.marqueur lit l'état rangé par Emotes).
func test_marqueur_du_villageois_suit_la_quete() -> void:
	_remettre()
	var z := creer_zone()
	var p := Pnj.new()
	p.nom_affiche = "Maëlle"
	p.se_promene = false
	ajouter(z, p, Vector2i(5, 5))
	await arbre().process_frame
	egal(p.marqueur, "mission", "Avant la quête : « ! » doré au-dessus de Maëlle")
	verifier(p.marqueur_noeud != null, "Maëlle doit avoir son dessin de marqueur")
	Quetes.aller_a_etape("essai_gateau", 1)
	egal(p.marqueur, "rendre", "À l'étape « apporte le gâteau » : « ? » doré")
	if p.marqueur_noeud:
		p.marqueur_noeud._process(0.0)
		egal(p.marqueur_noeud.etat, "rendre", "Le dessin du marqueur suit (« ? »)")
	Quetes.terminer("essai_gateau")
	egal(p.marqueur, "", "Quête finie : plus de marqueur")
	_remettre()


# La quête d'essai jouée par les dialogues : accepter → acheter (étape finie toute seule) → donner → rendre compte.
func test_quete_essai_par_dialogues() -> void:
	_remettre()
	Sac.ajouter(Sac.PIECES, 30)
	egal(Emotes.paroles("Maëlle"), DonneesQuetes.QUETES["essai_gateau"]["accepter"]["paroles"], "Maëlle propose la quête")
	egal(Emotes.apres_discussion("Maëlle"), "✦", "Après lui avoir parlé, la quête commence")
	verifier(Quetes.est_en_cours("essai_gateau"), "La quête doit être en cours")
	var i := -1                                                # Le gâteau dans le stock de la marchande.
	for k in Boutique.stock("essai").taille():
		var pile = Boutique.stock("essai").pile_a(k)
		if pile != null and pile["id"] == "gateau":
			i = k
	Boutique.acheter("essai", i, 1)                            # On l'achète...
	egal(Quetes.etape("essai_gateau"), 1, "Acheter le gâteau finit l'étape toute seule")
	Sac.retirer("gateau", 1)                                   # Sans le gâteau, Maëlle le réclame, rien n'avance.
	egal(Emotes.paroles("Maëlle"), DonneesQuetes.QUETES["essai_gateau"]["etapes"][1]["paroles_sans"], "Sans le gâteau : « Tu n'as plus le gâteau ? »")
	Emotes.apres_discussion("Maëlle")
	egal(Quetes.etape("essai_gateau"), 1, "Sans le gâteau, l'étape ne finit pas")
	Sac.ajouter("gateau", 1)
	egal(Emotes.apres_discussion("Maëlle"), "♥", "Le gâteau donné : quête finie (un cœur)")
	egal(Sac.compter("gateau"), 0, "Le gâteau est donné (retiré du sac)")
	verifier(Quetes.est_terminee("essai_gateau"), "Donner le gâteau TERMINE la quête (pas d'étape « le dire à la marchande »)")
	egal(Emotes.marqueur_de("Marchande d'essai"), "", "Pas de « ? » sur la marchande")
	verifier(not ("marchande" in Quetes.objectif_actuel("essai_gateau").to_lower()), "Le journal ne parle pas de la marchande")
	var amitie_avant := Amitie.de("Marchande d'essai")
	egal(Emotes.paroles("Marchande d'essai"), DonneesQuetes.QUETES["essai_gateau"]["apres"]["paroles"], "Après la quête, la marchande a une petite réplique")
	egal(Emotes.apres_discussion("Marchande d'essai"), "♥", "La marchande est contente (un cœur)")
	egal(Amitie.de("Marchande d'essai"), amitie_avant + 1, "Petit bonus d'amitié avec la marchande")
	egal(Emotes.paroles("Marchande d'essai"), [], "La petite réplique ne vient qu'une fois")
	Emotes.apres_discussion("Marchande d'essai")
	egal(Amitie.de("Marchande d'essai"), amitie_avant + 1, "Le bonus d'amitié ne vient qu'une fois")
	verifier(Quetes.est_terminee("essai_gateau"), "La quête doit être terminée")
	_remettre()


# La sauvegarde (prévue) : l'état des quêtes et les marqueurs reviennent pareils.
func test_sauvegarde_quetes() -> void:
	_remettre()
	Quetes.aller_a_etape("essai_gateau", 1)
	Quetes.ajouter("chapeau_lena")
	var d := Quetes.vers_donnees()
	_remettre()
	Quetes.depuis_donnees(d)
	egal(Quetes.etape("essai_gateau"), 1, "L'étape revient")
	egal(Quetes.en_cours(), ["essai_gateau", "chapeau_lena"], "Les quêtes reviennent, dans l'ordre")
	egal(Emotes.marqueur_de("Maëlle"), "rendre", "Les marqueurs reviennent")
	egal(Emotes.marqueur_de("Léna"), "mission", "Les marqueurs reviennent (Léna)")
	_remettre()


# ------------------------------------------------------------------ « LE CHAPEAU DE LÉNA » BRANCHÉ SUR LES QUÊTES

# Même chemin qu'avant (Aldren → Léna → épouvantail → Léna), et la quête suit à chaque étape.
func test_chapeau_lena_suit_la_quete() -> void:
	_remettre()
	egal(Emotes.marqueur_de("Maître Aldren"), "mission", "Au début : Aldren « ! » doré")
	egal(Emotes.marqueur_de("Léna"), "plus_tard", "Au début : Léna « ! » gris")
	verifier(not Quetes.est_connue("chapeau_lena"), "Au début, la quête n'est pas dans le journal")
	Emotes.apres_discussion("Maître Aldren")
	egal(Quetes.etape("chapeau_lena"), 0, "Après Aldren : quête en cours, étape 0")
	egal(Emotes.marqueur_de("Léna"), "mission", "Après Aldren : Léna « ! » doré")
	Emotes.apres_discussion("Léna")
	egal(Quetes.etape("chapeau_lena"), 1, "Après Léna : étape 1 (chercher le chapeau)")
	var z := creer_zone()
	var epouvantail := Decor.poser(z, "epouvantail", Vector2i(3, 3), 0, true)
	epouvantail.souvenir = "chapeau"
	epouvantail.texte()                                        # On regarde l'épouvantail.
	egal(Quetes.etape("chapeau_lena"), 2, "Après l'épouvantail : étape 2 (le dire à Léna)")
	egal(Emotes.marqueur_de("Léna"), "rendre", "Après l'épouvantail : Léna « ? » doré")
	egal(Emotes.apres_discussion("Léna"), "♥", "Léna remercie avec un cœur")
	verifier(Quetes.est_terminee("chapeau_lena"), "La quête est terminée")
	egal(Emotes.marqueur_de("Léna"), "", "Plus de marqueur (Léna)")
	egal(Emotes.marqueur_de("Maître Aldren"), "", "Plus de marqueur (Aldren)")
	egal(Emotes.paroles("Léna"), Emotes.PAROLES_APRES["chapeau_rendu"]["Léna"], "Après la quête, Léna dit merci")
	_remettre()


# Cas rare gardé comme avant : l'épouvantail vu AVANT de parler à Aldren.
func test_chapeau_vu_avant_aldren() -> void:
	_remettre()
	Emotes.souvenir_vu("chapeau")
	egal(Emotes.marqueur_de("Léna"), "rendre", "Léna a tout de suite son « ? » doré")
	egal(Emotes.marqueur_de("Maître Aldren"), "mission", "Aldren garde son « ! » doré (comme avant)")
	egal(Quetes.etape("chapeau_lena"), 2, "La quête est dans le journal, à l'étape « dis-le à Léna »")
	Emotes.apres_discussion("Maître Aldren")
	egal(Emotes.marqueur_de("Maître Aldren"), "", "Aldren n'a plus de marqueur")
	egal(Emotes.marqueur_de("Léna"), "rendre", "Léna garde son « ? »")
	egal(Quetes.etape("chapeau_lena"), 2, "La quête ne recule pas")
	_remettre()


# ------------------------------------------------------------------ LE BANDEAU ET LE JOURNAL

# Quand l'objectif change, il s'affiche brièvement en haut de l'écran.
func test_bandeau_objectif() -> void:
	_remettre()
	var monde := Monde.new()
	lanceur.add_child(monde)
	await arbre().process_frame
	verifier(monde.bandeau_objectif != null, "Le monde doit avoir un bandeau d'objectif")
	if monde.bandeau_objectif == null:
		return
	verifier(not monde.bandeau_objectif.est_visible(), "Au début, pas de bandeau")
	Quetes.ajouter("essai_gateau")
	verifier(monde.bandeau_objectif.est_visible(), "Nouvelle quête : le bandeau s'affiche")
	verifier("Achète un gâteau" in monde.bandeau_objectif.texte.text, "Le bandeau montre l'objectif (%s)" % monde.bandeau_objectif.texte.text)
	verifier("Un gâteau pour Maëlle" in monde.bandeau_objectif.titre.text, "Le bandeau montre le titre")
	Quetes.avancer("essai_gateau")                             # Un 2e objectif : il attend son tour.
	egal(monde.bandeau_objectif.file.size(), 1, "Le 2e objectif attend dans la file")
	monde.bandeau_objectif._process(BandeauObjectif.DUREE + 1.0)   # Le temps passe...
	verifier("Apporte le gâteau" in monde.bandeau_objectif.texte.text, "Puis le 2e objectif s'affiche")
	monde.bandeau_objectif._process(BandeauObjectif.DUREE + 1.0)
	verifier(not monde.bandeau_objectif.est_visible(), "Puis le bandeau s'efface")
	_remettre()


# Le journal : J l'ouvre (jeu en pause) ; en cours / terminées ; titre, donneur, objectif, récompense ; J le ferme.
func test_journal() -> void:
	_remettre()
	verifier(InputMap.has_action("journal"), "L'action « journal » doit exister (project.godot)")
	var touche_j := false
	var manette := false
	for e in InputMap.action_get_events("journal"):
		touche_j = touche_j or (e is InputEventKey and e.physical_keycode == KEY_J)
		manette = manette or e is InputEventJoypadButton
	verifier(touche_j, "La touche J doit ouvrir le journal")
	verifier(manette, "Un bouton de manette doit ouvrir le journal")
	Quetes.ajouter("chapeau_lena")
	Quetes.ajouter("essai_gateau")
	Quetes.terminer("essai_gateau")
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.RIGHT, HEROS)
	await arbre().process_frame
	var appui := InputEventAction.new()                        # J...
	appui.action = "journal"
	appui.pressed = true
	monde.heros._unhandled_input(appui)
	var j := arbre().get_first_node_in_group("journal_quetes") as JournalQuetes
	verifier(j != null, "J n'ouvre pas le journal")
	if j == null:
		_remettre()
		return
	verifier(arbre().paused, "Le jeu doit être en pause derrière le journal")
	egal(j.fiches.size(), 1, "Onglet « en cours » : une quête")
	var texte := _textes(j.fiche_detail)
	for attendu in ["Le chapeau de Léna", "Maître Aldren", "Va voir Léna"]:
		verifier(attendu in texte, "La fiche doit montrer « %s » (%s)" % [attendu, texte])
	verifier(not ("Récompense" in texte), "Pas de récompense annoncée pour Léna : rien d'écrit")
	verifier("1 / 2" in j.compteur.text, "Le compteur des quêtes terminées (%s)" % j.compteur.text)
	j.changer_onglet(JournalQuetes.TERMINEES)
	egal(j.fiches.size(), 1, "Onglet « terminées » : une quête")
	texte = _textes(j.fiche_detail)
	for attendu in ["Un gâteau pour Maëlle", "Maëlle", "10 pièces", "Récompense"]:
		verifier(attendu in texte, "La fiche terminée doit montrer « %s » (%s)" % [attendu, texte])
	j._input(appui)                                            # J de nouveau : fermé.
	verifier(not j.is_inside_tree(), "J doit fermer le journal")
	verifier(not arbre().paused, "Le jeu doit reprendre")
	_remettre()


# Le journal rangé par lieu : compteur à 0 au départ, après une quête terminée, lieu affiché même vide, repli avec E.
func test_journal_par_lieu() -> void:
	_remettre()
	var lieux_depart := Quetes.lieux()                         # Au départ : seul Valcreux est montré (Bac à sable inconnu).
	egal(lieux_depart.size(), 1, "Au départ : un seul lieu affiché (Valcreux)")
	egal(lieux_depart[0]["nom"], "Valcreux", "Le lieu de départ est Valcreux")
	egal(lieux_depart[0]["terminees"], 0, "Compteur à 0 au départ")
	egal(lieux_depart[0]["total"], 1, "Une quête à Valcreux")
	var j := JournalQuetes.ouvrir(lanceur)
	await arbre().process_frame
	egal(j.entetes_lieux.size(), 1, "Un en-tête de lieu affiché même sans quête")
	var texte_entete := _textes(j.entetes_lieux[0])
	verifier("Valcreux" in texte_entete and "0 / 1" in texte_entete, "En-tête au départ : Valcreux 0 / 1 (%s)" % texte_entete)
	verifier(j.vide_cadre.visible, "Aucune quête en cours : le cadre court est visible")
	verifier("Rien en cours." in j.vide.text and not ("Aucune" in j.vide.text), "Message court quand rien en cours (%s)" % j.vide.text)
	j.changer_onglet(JournalQuetes.TERMINEES)
	egal(j.vide.text, "Aucune quête terminée.", "Message court quand aucune quête terminée")
	Quetes.terminer("chapeau_lena")                            # On termine la quête de Valcreux.
	j.changer_onglet(JournalQuetes.EN_COURS)
	egal(j.entetes_lieux.size(), 1, "Valcreux reste affiché dans « En cours » même sans quête en cours")
	texte_entete = _textes(j.entetes_lieux[0])
	verifier("1 / 1" in texte_entete, "Compteur après une quête terminée : 1 / 1 (%s)" % texte_entete)
	Quetes.ajouter("essai_gateau")                             # Une quête d'essai connue : Bac à sable apparaît.
	egal(j.entetes_lieux.size(), 2, "Bac à sable apparaît quand sa quête est connue")
	egal(j.fiches.size(), 1, "Une quête visible (essai_gateau)")
	var appui_e := InputEventAction.new()                      # E : replie le lieu de la quête choisie (Bac à sable).
	appui_e.action = "interagir"
	appui_e.pressed = true
	j._input(appui_e)
	verifier(j.lieux_replies.get("Bac à sable", false), "E replie le lieu de la quête choisie")
	egal(j.fiches.size(), 0, "Lieu replié : sa quête est cachée")
	verifier("▸ Bac à sable" in _textes(j.entetes_lieux[1]), "Flèche ▸ devant le lieu replié")
	j._input(appui_e)                                          # E de nouveau : déplie le lieu.
	verifier(not j.lieux_replies.get("Bac à sable", false), "E déplie le lieu")
	egal(j.fiches.size(), 1, "Lieu déplié : sa quête revient")
	verifier("▾ Bac à sable" in _textes(j.entetes_lieux[1]), "Flèche ▾ devant le lieu déplié")
	j.fermer()
	_remettre()


# Deux colonnes fixes, la fiche de droite suit le choix, aucune étape future montrée, et tout tient en « tres_grand ».
func test_journal_deux_colonnes_et_etapes() -> void:
	_remettre()
	var taille_avant := Reglages.taille_texte
	Quetes.ajouter("chapeau_lena")
	Quetes.ajouter("essai_gateau")
	var j := JournalQuetes.ouvrir(lanceur)
	j._process(0.0)
	await arbre().process_frame
	await arbre().process_frame
	var rect_gauche := Rect2(j.defile.position, j.defile.size)
	var rect_droite := Rect2(j.fiche_detail.position, j.fiche_detail.size)
	verifier(rect_gauche.size.x > 0 and rect_droite.size.x > rect_gauche.size.x, "Deux colonnes (gauche < droite)")
	# Étape 0 de chapeau_lena : seule l'étape actuelle est montrée, pas les étapes futures.
	var texte_0 := _textes(j.fiche_detail)
	verifier("▸ | Va voir Léna" in texte_0, "Étape actuelle montrée avec ▸ (%s)" % texte_0)
	verifier(not ("Cherche le chapeau rouge" in texte_0), "Étape future 1 cachée")
	verifier(not ("Retourne voir Léna" in texte_0), "Étape future 2 cachée")
	# Avancer à l'étape 1 : l'étape 0 passe en ✓, l'étape 1 en ▸, l'étape 2 reste cachée.
	Quetes.avancer("chapeau_lena")
	await arbre().process_frame
	var texte_1 := _textes(j.fiche_detail)
	verifier("✓ | Va voir Léna" in texte_1, "Étape finie montrée avec ✓ (%s)" % texte_1)
	verifier("▸ | Cherche le chapeau rouge" in texte_1, "Nouvelle étape actuelle avec ▸")
	verifier(not ("Retourne voir Léna" in texte_1), "Étape future 2 toujours cachée")
	# Déplacer le choix vers la 2e quête : la fiche de droite suit, les deux colonnes ne bougent pas.
	await j.choisir(1)
	await arbre().process_frame
	var texte_2 := _textes(j.fiche_detail)
	verifier("Un gâteau pour Maëlle" in texte_2 and "10 pièces" in texte_2, "La fiche suit la 2e quête (%s)" % texte_2)
	egal(Rect2(j.defile.position, j.defile.size), rect_gauche, "Colonne gauche immobile au changement de choix")
	egal(Rect2(j.fiche_detail.position, j.fiche_detail.size), rect_droite, "Colonne droite immobile au changement de choix")
	# En taille « tres_grand », la fenêtre tient dans la taille visible de l'écran.
	Reglages.changer_taille_texte("tres_grand")
	j._process(0.0)
	await arbre().process_frame
	var taille_vue := j.get_viewport().get_visible_rect().size # Vraie taille vue de l'écran (aspect expand).
	verifier(j.cadre.position.x >= 0 and j.cadre.position.y >= 0, "Fenêtre dans l'écran en très grand")
	verifier(j.cadre.position.x + j.cadre.size.x <= taille_vue.x and j.cadre.position.y + j.cadre.size.y <= taille_vue.y, "Fenêtre tient dans l'écran en très grand")
	Reglages.changer_taille_texte(taille_avant)
	j.fermer()
	_remettre()


# Tous les textes d'une fiche du journal, mis bout à bout.
func _textes(n: Node) -> String:
	var t := ""
	if n is Label:
		t += n.text + " | "
	elif n is RichTextLabel:
		t += n.get_parsed_text() + " | "
	for e in n.get_children():
		t += _textes(e)
	return t
