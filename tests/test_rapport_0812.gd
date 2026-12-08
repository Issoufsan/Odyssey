# test_rapport_0812.gd : les corrections du rapport du 08/12 (hors Échap, testé dans test_sauvegarde.gd).
#   - le cadre d'aide des bacs à sable (nom du lieu + touches), absent du vrai jeu ;
#   - la météo dans tous les bacs à sable en plein air ;
#   - l'ombre de contact sous les petits objets (coffre, tonneau, objet à ramasser), pas sous une touffe d'herbe ;
#   - l'ombre du chat couché, collée sous lui ;
#   - le portail de l'enclos qui s'ouvre quand le héros arrive, puis se referme ;
#   - les mannequins qui respirent (leur dessin bouge).

extends TestBase


# Charge une carte dans l'arbre de test (elle se construit) et la renvoie.
func _carte(chemin: String) -> Zone:
	var carte := (load(chemin) as PackedScene).instantiate() as Zone   # La carte...
	lanceur.add_child(carte)                                     # ... ajoutée (elle se construit).
	return carte


# CADRE D'AIDE : un bac à sable est reconnu (et son texte a son nom et ses touches) ; le vrai jeu (Valcreux) non.
func test_cadre_aide_bac_a_sable() -> void:
	var bac := _carte("res://jeu/essai/bac_a_sable_boutique.tscn")
	verifier(AideEssai.est_bac_a_sable(bac), "Le bac à sable boutique n'est pas reconnu comme bac à sable")
	var texte := AideEssai.texte_pour(bac)
	verifier(texte.contains(bac.nom_de_la_zone), "Le cadre ne montre pas le nom du lieu : %s" % texte)
	verifier(texte.contains("+50 pièces"), "Le cadre ne montre pas les touches du bac à sable : %s" % texte)
	verifier(texte.contains("F2"), "Le cadre ne montre pas les touches de partout (F2...) : %s" % texte)
	var cadre := AideEssai.montrer(lanceur, bac)                  # Affiché :
	verifier(cadre != null and cadre.visible, "Le cadre n'est pas affiché dans un bac à sable")
	var faux_hud := Control.new()                                 # Des « cœurs » en haut à gauche (6, 5), 100 x 40 pixels :
	lanceur.add_child(faux_hud)
	faux_hud.position = Vector2(6, 5)
	faux_hud.size = Vector2(100, 40)
	cadre.hud = faux_hud
	egal(cadre.position_voulue(), Vector2(6, 5 + 40 + AideEssai.ECART_SOUS_HUD), "Le cadre est en haut à gauche, juste SOUS les cœurs (décision du 08/12)")
	var touche := InputEventKey.new()                             # H : plier...
	touche.keycode = KEY_H
	touche.pressed = true
	cadre._unhandled_input(touche)
	verifier(cadre.plie and cadre.texte.text.contains(bac.nom_de_la_zone) and not cadre.texte.text.contains("F2"), "H plie le cadre (le nom du lieu seul)")
	cadre._unhandled_input(touche)                                # ... H encore : déplier.
	verifier(not cadre.plie and cadre.texte.text.contains("F2"), "H encore déplie le cadre")
	faux_hud.free()
	bac.free()
	var vrai := _carte("res://jeu/cartes/valcreux/valcreux.tscn")
	verifier(not AideEssai.est_bac_a_sable(vrai), "Valcreux (le vrai jeu) est pris pour un bac à sable")
	AideEssai.montrer(lanceur, vrai)                              # Dans le vrai jeu : caché.
	verifier(not cadre.visible, "Le cadre reste affiché dans le vrai jeu")
	vrai.free()


# MÉTÉO : chaque bac à sable en plein air a la météo (avant : seulement 3 sur 10).
func test_meteo_dans_les_bacs_dehors() -> void:
	for nom in ["bac_a_sable", "bac_a_sable_boutique", "bac_a_sable_combat", "bac_a_sable_emotes",
			"bac_a_sable_horaires", "bac_a_sable_sauvegarde", "bac_a_sable_scenes"]:
		var carte := _carte("res://jeu/essai/%s.tscn" % nom)
		verifier(carte.meteo != "", "%s : pas de météo (« meteo » vide)" % nom)
		verifier(carte.get_node_or_null("Meteo") != null, "%s : la météo n'est pas installée" % nom)
		carte.free()


# OMBRES DE CONTACT : la règle (oui pour un coffre ou un tonneau, non pour une touffe d'herbe ou un objet plat).
func test_regle_ombre_de_contact() -> void:
	verifier(Ombres.a_une_ombre_de_contact(CatalogueDecors.fiche("tonneau")), "Un tonneau doit avoir une ombre de contact")
	verifier(not Ombres.a_une_ombre_de_contact(CatalogueDecors.fiche("herbe_haute")), "Une touffe d'herbe a déjà son ombre dans son dessin")
	verifier(not Ombres.a_une_ombre_de_contact({}), "Sans fiche (animal) : il a sa propre ombre")
	verifier(not Ombres.a_une_ombre_de_contact({"au_sol": true}), "Un objet tout plat n'a pas d'ombre")
	verifier(not Ombres.a_une_ombre_de_contact(CatalogueDecors.fiche("cloture_h")), "Une clôture n'a pas de tache d'ombre sous chaque morceau")


# OMBRES DE CONTACT dans une carte : le bac à sable a des ombres, et ses petits objets (dont la pomme à ramasser) en ont une.
func test_ombres_de_contact_dans_le_bac_a_sable() -> void:
	var carte := _carte("res://jeu/essai/bac_a_sable.tscn")
	var ombres := carte.get_node_or_null("Ombres") as Ombres
	verifier(ombres != null, "Le bac à sable n'a pas d'ombres")
	if ombres == null:
		carte.free()
		return
	ombres.recenser()                                            # La liste des ombres, maintenant.
	verifier(ombres.contacts.size() > 0, "Aucune ombre de contact sous les petits objets")
	var objets_au_sol := 0                                       # Chaque objet à ramasser doit avoir la sienne.
	for enfant in carte.get_children():
		if enfant is ObjetAuSol:
			objets_au_sol += 1
			var trouve := false
			for c in ombres.contacts:
				if (c["centre"] as Vector2).distance_to(enfant.position + Ombres.PIED_OBJET_AU_SOL) < 1.0:
					trouve = true
			verifier(trouve, "L'objet à ramasser %s n'a pas d'ombre" % enfant.name)
	verifier(objets_au_sol > 0, "(Le bac à sable devrait avoir au moins un objet à ramasser)")
	carte.free()


# LES OMBRES PARTOUT : une carte sans réglage (ex : le bac à sable des émotes) a maintenant des ombres.
func test_ombres_par_defaut() -> void:
	var carte := _carte("res://jeu/essai/bac_a_sable_emotes.tscn")
	verifier(carte.get_node_or_null("Ombres") != null, "Les ombres ne sont pas là par défaut")
	carte.free()


# LE CHAT COUCHÉ : son ombre remonte sous son ventre et s'élargit (avant : 3-4 px trop bas, il « flottait »).
func test_ombre_du_chat_couche() -> void:
	var carte := _carte("res://jeu/essai/bac_a_sable_emotes.tscn")
	var chat := Animal.placer(carte, "chat", Vector2i(20, 3))
	verifier(chat != null, "Le chat n'a pas pu être posé")
	if chat == null:
		carte.free()
		return
	chat.etat = "pause"
	chat._afficher()
	egal(chat.ombre_sol.position.y, float(Animal.PIED), "Chat debout : l'ombre sous les pattes")
	chat.etat = "dort"
	chat._afficher()
	egal(chat.ombre_sol.position.y, float(Animal.PIED - Animal.CHAT_COUCHE_REMONTE), "Chat couché : l'ombre remonte sous son ventre")
	verifier(chat.ombre_sol.scale.x > 18.0 / 32.0, "Chat couché : l'ombre doit être plus large que debout")
	carte.free()


# LE PORTAIL : fermé quand le héros est loin ; il s'ouvre (battant replié) quand il arrive, puis se referme.
func test_portail_s_ouvre_et_se_referme() -> void:
	var d := Decor.new()
	d.type = "portail"
	d.position = Vector2(5 * Decor.CASE, 6 * Decor.CASE)
	lanceur.add_child(d)
	verifier(d.battant != null, "Le portail n'a pas de battant")
	if d.battant == null:
		d.free()
		return
	var passage := d.battant.global_position + Vector2(16, 26)   # Le passage, au sol.
	d.maj_transparence(passage + Vector2(0, 120))                 # Héros loin :
	for i in 30:
		d._process(1.0 / 60.0)
	egal(d.battant.scale.x, 1.0, "Héros loin : le portail est fermé")
	d.maj_transparence(passage + Vector2(0, 30))                  # Il arrive juste devant :
	for i in 30:                                                  # (une demi-seconde)
		d._process(1.0 / 60.0)
	verifier(d.battant.scale.x <= Decor.BATTANT_OUVERT + 0.01, "Héros devant : le portail ne s'ouvre pas (battant %s)" % d.battant.scale.x)
	d.maj_transparence(passage + Vector2(0, -120))                # Il est passé, loin derrière :
	for i in 30:
		d._process(1.0 / 60.0)
	egal(d.battant.scale.x, 1.0, "Après le passage : le portail se referme")
	d.free()


# LES MANNEQUINS : leur dessin respire (sa hauteur change avec le temps), les pieds restent au sol.
func test_mannequin_respire() -> void:
	var carte := _carte("res://jeu/essai/bac_a_sable.tscn")
	var mannequin: Mannequin = null
	for enfant in carte.get_children():
		if enfant is Mannequin:
			mannequin = enfant
			break
	verifier(mannequin != null, "Pas de mannequin dans le bac à sable")
	if mannequin == null:
		carte.free()
		return
	var hauteurs := {}                                            # Les hauteurs vues pendant 2 secondes.
	for i in 24:
		mannequin._process(1.0 / 12.0)
		hauteurs[snappedf(mannequin.image.scale.y, 0.001)] = true
	verifier(hauteurs.size() > 3, "Le mannequin ne respire pas (toujours la même hauteur)")
	egal(mannequin.image.position.y, float(Ombres.PIED_PERSO), "Les pieds du mannequin doivent rester sur son ombre")
	carte.free()
