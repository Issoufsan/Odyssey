# test_coffres.gd : les COFFRES et les BIBLIOTHÈQUES (fenêtre façon Minecraft), la fenêtre du SAC, LIRE un livre.
# Essayé dans le bac à sable : coffre « vivres » en (14, 13), bibliothèque en (15, 13), coffre « bric-à-brac » en (16, 13).

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const H := FenetreInventaire.HAUT
const B := FenetreInventaire.BAS


# Un monde sur le bac à sable (sac vide, coffres pleins), le héros sous ce rangement, regardant vers le haut.
func _monde(x := 14) -> Monde:
	Sac.reinitialiser()
	EtatHeros.reinitialiser()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(x, 14), Vector2i.UP, HEROS)
	await arbre().process_frame
	return monde


# Ouvre le rangement devant le héros (E), et renvoie la fenêtre.
func _ouvrir(monde: Monde) -> FenetreInventaire:
	monde.heros.interagir()
	await arbre().process_frame
	return arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire


# Ferme proprement (le jeu ne doit pas rester en pause pour les tests suivants).
func _finir(f: FenetreInventaire) -> void:
	if is_instance_valid(f) and f.is_inside_tree():
		f.fermer()
	arbre().paused = false
	Sac.reinitialiser()


# Le numéro de la case du coffre qui contient cet objet (-1 s'il n'y est pas).
func _case_de(inv: Inventaire, id: String) -> int:
	for i in inv.taille():
		var p = inv.pile_a(i)
		if p != null and p["id"] == id:
			return i
	return -1


# Les verbes : « Ouvrir » un coffre, « Fouiller » une bibliothèque.
func test_verbes_ouvrir_et_fouiller() -> void:
	var monde: Monde = await _monde(14)
	var h := monde.heros
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Ouvrir", "Face à un coffre : « Ouvrir »")
	h.quitter_zone()
	h.entrer_dans(monde.zone, Vector2i(15, 14), Vector2i.UP)
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Fouiller", "Face à une bibliothèque : « Fouiller »")
	Sac.reinitialiser()


# E ouvre la fenêtre : le jeu se met en pause, le couvercle se lève ; Échap ferme et baisse le couvercle.
func test_ouvrir_et_fermer() -> void:
	var monde: Monde = await _monde(14)
	var coffre := monde.zone.get_node("Rangement_coffre_vivres") as Rangement
	var f: FenetreInventaire = await _ouvrir(monde)
	verifier(f != null, "La fenêtre du coffre ne s'ouvre pas")
	if f == null:
		return
	egal(f.rangement, coffre, "La fenêtre ne montre pas le bon coffre")
	verifier(arbre().paused, "Le jeu doit être en pause pendant la fenêtre")
	verifier(coffre.ouvert and coffre.dessin.region_rect == Rangement.COFFRE_OUVERT, "Le couvercle ne se lève pas")
	egal(f.cases_haut.size(), 20, "Le coffre doit avoir 20 cases")
	egal(f.cases_sac.size(), 10, "Le sac doit avoir 10 cases")
	var echap := InputEventAction.new()                       # Échap (l'action « menu ») ferme.
	echap.action = "menu"
	echap.pressed = true
	f._input(echap)
	verifier(not f.is_inside_tree(), "Échap ne ferme pas la fenêtre")
	verifier(not arbre().paused, "Le jeu reste en pause après la fermeture")
	verifier(not coffre.ouvert and coffre.dessin.region_rect == Rangement.COFFRE_FERME, "Le couvercle ne se baisse pas")
	_finir(f)


# Clic sur une case : on prend TOUTE la pile ; clic sur une case vide : on la pose. Même objet : on complète. Autre : on échange.
func test_clic_prendre_et_poser() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	var coffre := f.inv(H)
	var i_pommes := _case_de(coffre, "pomme")
	f.cliquer(H, i_pommes)
	egal(f.main, {"id": "pomme", "n": 10}, "Le clic doit prendre toute la pile")
	verifier(coffre.pile_a(i_pommes) == null, "La case du coffre doit se vider")
	f.cliquer(B, 0)
	egal(Sac.contenu.pile_a(0), {"id": "pomme", "n": 10}, "Le clic doit poser la pile dans le sac")
	verifier(f.main == null, "La main doit être vide après avoir posé")
	Sac.contenu.mettre(1, Inventaire.pile("pomme", 93))       # Encore 93 pommes : on complète la 1re pile (max 99).
	f.cliquer(B, 1)
	f.cliquer(B, 0)
	egal(Sac.contenu.pile_a(0), {"id": "pomme", "n": 99}, "La pile doit se compléter jusqu'à 99")
	egal(f.main, {"id": "pomme", "n": 4}, "Le reste (4) doit rester en main")
	var i_pain := _case_de(coffre, "pain")
	f.cliquer(H, i_pain)                                      # Sur le pain : échange.
	egal(coffre.pile_a(i_pain), {"id": "pomme", "n": 4}, "Échange : les pommes vont à la place du pain")
	egal(f.main, {"id": "pain", "n": 3}, "Échange : le pain passe en main")
	_finir(f)


# Maj+clic : la pile part d'un coup dans l'autre grille. Les pièces vont au compteur.
func test_maj_clic_transfert_rapide() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	var coffre := f.inv(H)
	f.transfert_rapide(H, _case_de(coffre, "potion_soin"))
	egal(Sac.compter("potion_soin"), 2, "Maj+clic : les 2 potions doivent aller dans le sac")
	egal(_case_de(coffre, "potion_soin"), -1, "Les potions doivent quitter le coffre")
	f.transfert_rapide(H, _case_de(coffre, "pieces"))
	egal(Sac.pieces(), 12, "Maj+clic sur les pièces : elles vont au compteur")
	f.transfert_rapide(B, _case_de(Sac.contenu, "potion_soin"))
	egal(coffre.compter("potion_soin"), 2, "Maj+clic dans le sac : retour dans le coffre")
	egal(Sac.compter("potion_soin"), 0, "Les potions doivent quitter le sac")
	_finir(f)


# Glisser-déposer : on appuie sur une case, on relâche sur une autre.
func test_glisser_deposer() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	var coffre := f.inv(H)
	var i_pain := _case_de(coffre, "pain")
	f.appuyer(H, i_pain)
	verifier(f.glisse, "Appuyer sur une pile doit commencer un glisser")
	f.relacher(B, 5)
	egal(Sac.contenu.pile_a(5), {"id": "pain", "n": 3}, "Le pain doit être déposé dans la case 6 du sac")
	verifier(f.main == null and not f.glisse, "Après le dépôt, la main doit être vide")
	_finir(f)


# La VRAIE souris : clic, Maj+clic, glisser (événements envoyés à l'écran, à l'endroit des cases).
func test_vraie_souris() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	await arbre().process_frame                               # (les cases ont leur place à l'écran)
	var coffre := f.inv(H)
	var i_cle := _case_de(coffre, "cle_rouillee")
	_souris(f, f._rect_case([H, i_cle]).get_center(), true, true)   # Maj+clic sur la clé.
	egal(Sac.compter("cle_rouillee"), 1, "Maj+clic à la souris : la clé doit aller dans le sac")
	var i_pain := _case_de(coffre, "pain")
	_souris(f, f._rect_case([H, i_pain]).get_center(), true)        # Appui sur le pain...
	_souris(f, f._rect_case([B, 7]).get_center(), false)            # ... relâché sur la case 8 du sac.
	egal(Sac.contenu.pile_a(7), {"id": "pain", "n": 3}, "Glisser à la souris : le pain doit être dans la case 8")
	egal(f.case_sous(Vector2(-50, -50)), ["", -1], "Hors des cases : aucune case")
	_finir(f)


# Envoie un clic gauche (appui ou relâchement) à la fenêtre, à cet endroit.
func _souris(f: FenetreInventaire, ou: Vector2, appui: bool, maj := false) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = appui
	e.shift_pressed = maj
	e.position = ou
	e.global_position = ou
	f._input(e)


# Clavier : les flèches déplacent le curseur (du coffre vers le sac), E prend / pose.
func test_clavier_curseur() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	egal(f.curseur, [H, 0], "Le curseur commence en haut à gauche du coffre")
	f.deplacer_curseur(Vector2i.DOWN)
	egal(f.curseur, [H, 5], "Bas : la rangée suivante du coffre (5 cases par rangée)")
	f.curseur = [H, f.inv(H).taille() - 3]
	f.deplacer_curseur(Vector2i.DOWN)
	egal(f.curseur, [B, 2], "Bas depuis la dernière rangée du coffre : le sac, même colonne")
	f.deplacer_curseur(Vector2i.UP)
	egal(f.curseur, [H, f.inv(H).taille() - 3], "Haut depuis le sac : on revient dans le coffre")
	verifier(f.titre_haut.get_global_rect().end.y < f.titre_sac.get_global_rect().position.y, "Le coffre doit être au-dessus du sac (#54)")
	f.curseur = [H, 0]
	var e := InputEventAction.new()
	e.action = "interagir"
	e.pressed = true
	f._input(e)                                               # E : prendre la pile du coin.
	verifier(f.main != null, "E ne prend pas la pile sous le curseur")
	_finir(f)


# Le contenu est GARDÉ : on prend dans le coffre, on change de carte, on revient : il manque toujours.
func test_contenu_garde_apres_changement_de_carte() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	f.transfert_rapide(H, _case_de(f.inv(H), "pomme"))
	f.fermer()
	monde._installer("res://jeu/essai/essai_prairie.tscn", Vector2i(1, 10), Vector2i.RIGHT)
	monde._installer(BAC, Vector2i(14, 14), Vector2i.UP)
	var coffre := monde.zone.get_node("Rangement_coffre_vivres") as Rangement
	egal(coffre.inventaire().compter("pomme"), 0, "Les pommes sont revenues dans le coffre après un changement de carte")
	egal(coffre.inventaire().compter("pain"), 3, "Le reste du coffre doit être là")
	egal(Sac.compter("pomme"), 10, "Les pommes doivent être dans le sac")
	_finir(null)


# Fermer avec une pile en main : elle retourne à sa place (rien ne se perd).
func test_fermer_avec_une_pile_en_main() -> void:
	var monde: Monde = await _monde(14)
	var f: FenetreInventaire = await _ouvrir(monde)
	var coffre := f.inv(H)
	var i := _case_de(coffre, "pain")
	f.cliquer(H, i)
	f.fermer()
	egal(coffre.pile_a(i), {"id": "pain", "n": 3}, "La pile en main doit revenir dans sa case")
	_finir(f)


# Lire un livre : on le prend dans la bibliothèque, puis on l'ouvre depuis le SAC (clic droit / Espace).
func test_lire_un_livre() -> void:
	var monde: Monde = await _monde(15)
	var f: FenetreInventaire = await _ouvrir(monde)
	egal(f.rangement.genre, "bibliotheque", "On doit fouiller la bibliothèque")
	egal(f.cases_haut.size(), 10, "Une bibliothèque a 10 cases")
	egal(f.inv(H).compter("livre_primordiaux"), 1, "La bibliothèque doit contenir « Les Sept Primordiaux »")
	f.transfert_rapide(H, _case_de(f.inv(H), "livre_primordiaux"))
	f.fermer()
	var sac := FenetreInventaire.ouvrir(monde)                # La fenêtre du sac seul.
	await arbre().process_frame
	verifier(sac.rangement == null and not sac.grille_haut.visible, "La fenêtre du sac ne doit pas montrer de coffre")
	sac.utiliser(B, _case_de(Sac.contenu, "livre_primordiaux"))
	verifier(sac.lecture_ouverte and sac.page.visible, "Le livre ne s'ouvre pas")
	verifier("Primordiaux" in sac.page_texte.text and "Sylve" in sac.page_texte.text, "Le texte du livre n'est pas affiché")
	var e := InputEventAction.new()
	e.action = "interagir"
	e.pressed = true
	sac._input(e)
	verifier(not sac.lecture_ouverte and sac.is_inside_tree(), "E doit fermer le livre (pas la fenêtre)")
	_finir(sac)


# Utiliser une potion : des PV en plus, une potion en moins ; en pleine forme, on la garde.
func test_utiliser_une_potion() -> void:
	var monde: Monde = await _monde(14)
	Sac.ajouter("potion_soin", 2)
	var f := FenetreInventaire.ouvrir(monde)
	await arbre().process_frame
	f.curseur = [B, 0]                                         # (le curseur sur la potion : sa bulle d'info s'affiche)
	f.utiliser(B, 0)
	egal(Sac.compter("potion_soin"), 2, "En pleine forme, la potion ne doit pas être bue")
	await arbre().process_frame
	verifier(f.message.is_visible_in_tree() and not f.defile_fiche.get_global_rect().intersects(f.message.get_global_rect()), "Rapport du 08/12 : la fiche de l'objet cache le message « pleine forme »")
	EtatHeros.pv = 30
	f.utiliser(B, 0)
	egal(EtatHeros.pv, 50, "La potion doit rendre 20 PV")
	egal(Sac.compter("potion_soin"), 1, "Une potion doit être bue")
	EtatHeros.reinitialiser()
	_finir(f)


# La touche du sac (I / Tab) ouvre la fenêtre du sac, et la referme.
func test_touche_du_sac() -> void:
	var monde: Monde = await _monde(14)
	var e := InputEventAction.new()
	e.action = "sac"
	e.pressed = true
	monde.heros._unhandled_input(e)
	var f := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	verifier(f != null and f.rangement == null, "La touche du sac n'ouvre pas le sac")
	if f:
		f._input(e)
		verifier(not f.is_inside_tree(), "La touche du sac doit aussi le refermer")
	_finir(f)


# La taille du texte : la fenêtre suit le réglage, et tient toujours dans l'écran (même en « très grand »).
func test_taille_du_texte() -> void:
	var monde: Monde = await _monde(14)
	var avant := Reglages.taille_menus
	var f: FenetreInventaire = await _ouvrir(monde)
	Reglages.changer_taille_menus("tres_grand")
	await arbre().process_frame
	await arbre().process_frame
	egal(f.message.get_theme_font_size("font_size"), Reglages.police(7), "L'aide ne suit pas la taille du texte")
	var ecran := f.get_viewport().get_visible_rect()
	var r := f.cadre.get_global_transform() * Rect2(Vector2.ZERO, f.cadre.size)
	verifier(ecran.encloses(r), "En « très grand », la fenêtre dépasse de l'écran : %s" % r)
	Reglages.changer_taille_menus(avant)
	_finir(f)


# Dans le jeu : le coffre et la bibliothèque d'Aldren, la bibliothèque d'Ysolde, les objets du verger et de la Lisière.
func test_dans_le_jeu() -> void:
	Sac.reinitialiser()
	var attendus := {
		"res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn": ["Rangement_coffre_heros", "Rangement_bibliotheque"],
		"res://jeu/cartes/valcreux/interieurs/cabane_ysolde.tscn": ["Rangement_bibliotheque"],
		"res://jeu/cartes/valcreux/champs.tscn": ["Objet_verger_1", "Objet_verger_2"],
		"res://jeu/cartes/valcreux/lisiere.tscn": ["Objet_cepes", "Objet_trefle"],
	}
	for chemin in attendus:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		for nom in attendus[chemin]:
			var n := z.get_node_or_null(nom)
			verifier(n != null, "%s : « %s » manque" % [chemin.get_file(), nom])
			if n is Rangement:
				var livres := 0
				for i in n.inventaire().taille():
					var p = n.inventaire().pile_a(i)
					if p != null and CatalogueObjets.est_livre(p["id"]):
						livres += 1
				verifier(n.genre == "coffre" or livres >= 2, "%s : la bibliothèque doit avoir des livres à lire" % chemin.get_file())
		z.free()
	Sac.reinitialiser()
