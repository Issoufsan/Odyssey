# test_scene_sept.gd : tests de la SCÈNE ANIMÉE « l'éveil de Sept » et du bac à sable des scènes.
# Vérifie :
#   1. la scène se lance à l'arrivée, va jusqu'au bout (Sept couchée -> réveil -> VII -> question muette),
#      et rend la main au joueur ;
#   2. le panneau [E] « Revoir la scène » permet de rejouer la scène jusqu'au bout ;
#   3. l'aller-retour depuis le village d'essai, la commande « aller bac scenes », et le panneau « Touches F3-F10 »
#      (sans modifier les touches par défaut).

extends TestBase

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Dessin du héros pour les essais.
const JEU := preload("res://jeu/jeu.tscn")                                 # Scène principale du jeu.
const TDev := preload("res://jeu/interface/terminal_dev.gd")               # Script du terminal développeur.
const FICHIER_APPARENCE_TEST := "user://test_scene_sept_look.tres"         # Look isolé pour les tests.

var _sauve := []                                                           # État de l'horloge sauvegardé.


# Sauvegarde l'horloge et accélère le temps pour jouer toute la cinématique en quelques secondes.
func _preparer_horloge(vitesse := 8.0) -> void:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]               # Retient l'état d'origine.
	Horloge.en_pause = true                                                # Fige l'heure pendant le test.
	Horloge.regler(12.0)                                                   # Fixe l'horloge à midi.
	Engine.time_scale = vitesse                                            # Accélère la scène pour les tests.


# Restaure l'horloge et la vitesse normale du jeu.
func _remettre_horloge() -> void:
	Engine.time_scale = 1.0                                                # Remet la vitesse normale.
	if _sauve.size() == 3:                                                 # Si une sauvegarde existe :
		Horloge.heure = _sauve[0]                                          #   restaure l'heure...
		Horloge.jour = _sauve[1]                                           #   ... le jour...
		Horloge.en_pause = _sauve[2]                                       #   ... et la pause.


# Attend qu'une condition devienne vraie (au plus « secondes » réelles).
func _attendre(condition: Callable, secondes := 12.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)                # Heure limite en millisecondes.
	while Time.get_ticks_msec() < fin:                                     # Tant que le délai tient :
		if condition.call():                                               #   condition satisfaite : succès.
			return true
		await arbre().process_frame                                        #   sinon image suivante.
	return condition.call()                                                # Dernier contrôle.


# Attend la fin d'une cinématique tout en fermant chaque boîte de dialogue et en mémorisant ce qui est dit.
func _attendre_fin_scene(monde: Monde, scene: Cinematique, dialogues_vus: Array, secondes := 15.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)                # Heure limite d'attente.
	while Time.get_ticks_msec() < fin:                                     # Tant qu'il reste du temps :
		if not is_instance_valid(scene) or not scene.en_cours:             #   la scène est finie :
			return true
		if monde.dialogue.ouverte:                                         #   un dialogue s'ouvre :
			dialogues_vus.append([monde.dialogue.nom.text, monde.dialogue.repliques.duplicate()])   # note le texte...
			monde.dialogue.fermer()                                        # ... puis passe au suivant.
		await arbre().process_frame                                        #   image suivante.
	return not is_instance_valid(scene) or not scene.en_cours              # État final.


# 1. À l'arrivée dans la crypte : Sept est allongée, la scène joue jusqu'au bout et rend la main au joueur.
func test_eveil_sept_va_jusqu_au_bout_et_rend_la_main() -> void:
	_preparer_horloge(8.0)                                                 # Accélère la cinématique.
	var monde := Monde.new()                                               # Crée le monde d'essai.
	lanceur.add_child(monde)                                               # L'ajoute à l'arbre.
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)   # Démarre dans la crypte des scènes.
	await arbre().process_frame                                            # Laisse _lancer_si_dans_monde démarrer.
	await arbre().process_frame
	var zone := monde.zone                                                 # La crypte chargée.
	var scene := zone.get_node_or_null("SceneEveilSept") as Cinematique    # La cinématique lancée à l'arrivée.
	verifier(scene != null and scene.en_cours, "La scène d'éveil ne se lance pas à l'arrivée")
	if scene == null:                                                      # Sécurité si absente.
		monde.free()
		_remettre_horloge()
		return
	var etapes_vues: Array[String] = scene.journal.duplicate()             # Étapes déjà jouées.
	scene.etape_commencee.connect(func(nom: String): etapes_vues.append(nom))   # Enregistre les étapes suivantes.
	var fin_recue := [false]                                               # Trace le signal finie.
	scene.finie.connect(func(): fin_recue[0] = true)
	var sept := zone.get_node_or_null("Sept") as Pnj                       # Le PNJ Sept dans l'alcôve.
	verifier(sept != null, "Sept est absente de la crypte")
	if sept != null:                                                       # Vérifie apparence et posture couchée de face tournée à 90°.
		egal(sept.dossier_apparence, VillageEssai.APPARENCE_SEPT, "Sept n'utilise pas APPARENCE_SEPT")
		var reveil := sept.get_node_or_null("ReveilSept") as Sprite2D      # La planche dessinée pour le réveil.
		verifier(reveil != null and reveil.frame <= 2, "Sept doit dormir avec la planche du réveil (images 0 à 2)")
		verifier(not sept.apparence.visible, "L'apparence normale doit être cachée pendant qu'elle dort")
		verifier(absf(sept.apparence.rotation) < 0.01, "Sept ne doit plus être une image de marche tournée")
	var cocon := zone.get_node_or_null("CoconSept") as Cocon               # Le cocon de racines et feuilles.
	verifier(cocon != null, "Le cocon de Sept manque dans la crypte")
	if cocon != null:
		verifier(cocon.images_etats.size() >= 4, "Le cocon doit avoir au moins 4 images d'états")
		egal(int(cocon.etat), int(Cocon.Etat.FERME), "Le cocon doit être fermé au début de la scène")
	var aide := monde.get_node_or_null("AideEssai") as CanvasLayer         # Cadre d'aide du bac à sable.
	verifier(aide == null or not aide.visible, "Le cadre d'aide doit être caché pendant la scène")
	verifier(zone.get_node_or_null("GravureVII") != null, "La gravure VII est absente du mur")
	verifier(zone.gravure_lueur != null and zone.gravure_lueur.modulate.a < 0.05, "La gravure VII doit être sombre au début")
	var panneau := zone.get_node_or_null("PanneauRevoirScene") as Decor    # Panneau [E] pour rejouer.
	verifier(panneau != null and panneau.verbe_perso == "Revoir la scène", "Le panneau « Revoir la scène » manque")
	verifier(panneau == null or not panneau.visible, "Le panneau « Revoir la scène » doit être caché pendant la scène")
	verifier(monde.heros_bloque(), "Le héros doit être bloqué pendant la scène")

	var dialogues_vus: Array = []                                          # Liste des dialogues affichés.
	var ok: bool = await _attendre_fin_scene(monde, scene, dialogues_vus, 15.0)
	verifier(ok, "La scène d'éveil n'est pas allée jusqu'au bout")
	verifier(fin_recue[0], "Le signal finie n'a pas été émis")
	verifier(not monde.en_scene and not monde.heros_bloque(), "Le héros reste bloqué après la scène")
	egal(arbre().root.get_viewport().get_camera_2d(), monde.heros.camera, "La caméra du héros n'est pas revenue")
	egal(monde.voile.color.a, 0.0, "L'écran reste noir après la scène")
	if sept != null:                                                       # Sept s'est levée puis avancée devant la gravure VII.
		egal(sept.apparence._animation, "walk", "Sept doit être debout (walk) après son réveil")
		verifier(absf(sept.apparence.rotation) < 0.01, "Sept doit rester sans rotation après son réveil")
		verifier(sept.apparence.visible and sept.get_node_or_null("ReveilSept") == null, "Après le réveil, la marche doit remplacer la planche")
		egal(sept.case, zone.ici(zone.CASE_SEPT_VII.x, zone.CASE_SEPT_VII.y), "Sept doit arriver devant la gravure VII à la fin de la scène")
	if cocon != null:
		egal(int(cocon.etat), int(Cocon.Etat.OUVERT), "Le cocon doit rester ouvert en fleur derrière Sept")
	verifier(zone.gravure_lueur != null and zone.gravure_lueur.modulate.a >= 0.9, "La gravure VII doit s'illuminer pendant la scène")
	verifier(aide == null or aide.visible, "Le cadre d'aide doit revenir après la scène")
	verifier(panneau == null or panneau.visible, "Le panneau « Revoir la scène » doit revenir après la scène")
	for cle in ["dire", "bandes", "ombre", "son", "musique", "animer", "flash"]:
		verifier(etapes_vues.has(cle), "L'étape « %s » manque dans la scène d'éveil" % cle)
	verifier(not etapes_vues.has("gros_plan"), "Aucun gros plan manga ne doit être utilisé dans l'éveil de Sept")
	verifier(not etapes_vues.has("emote"), "Aucune bulle emote (? / !) ne doit être affichée dans l'éveil de Sept")
	egal(dialogues_vus.size(), 3, "Les 3 dialogues exacts de la scène doivent être joués (%d)" % dialogues_vus.size())
	if dialogues_vus.size() >= 3:                                          # Vérifie les textes conservés à l'identique.
		egal(dialogues_vus[0][0], "???", "Sept doit d'abord parler sans nom (« ??? »)")
		egal(dialogues_vus[0][1], ["... Où suis-je ?", "Ma tête... Tout est vide. Je ne me souviens même plus de mon nom..."], "Premier dialogue modifié")
		egal(dialogues_vus[1][1], ["Ce chiffre gravé dans la pierre : VII.", "C'est tout ce qu'il reste près de moi... Alors je m'appellerai Sept."], "Deuxième dialogue modifié")
		egal(dialogues_vus[2][0], "Sept", "Sept doit finir sous son nouveau nom")
		egal(dialogues_vus[2][1], ["Et toi... qui es-tu ?", "Comment t'appelles-tu ?"], "Troisième dialogue modifié")
	verifier(monde.heros.tenter_pas(Vector2i.LEFT), "Le joueur ne peut plus faire marcher le héros après la scène")
	monde.free()                                                           # Nettoie le monde.
	_remettre_horloge()                                                    # Remet l'horloge.


# 1b. Pendant les fissures du cocon, le héros (tête comprise) et le cocon entier tiennent entre les deux bandes noires.
func test_heros_et_cocon_dans_le_cadre_pendant_fissures() -> void:
	_preparer_horloge(8.0)                                                 # Accélère jusqu'aux fissures.
	var monde := Monde.new()                                               # Crée le monde d'essai.
	lanceur.add_child(monde)                                               # L'ajoute à l'arbre.
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)   # Démarre dans la crypte.
	await arbre().process_frame                                            # Laisse la cinématique démarrer.
	await arbre().process_frame
	var zone := monde.zone                                                 # La crypte chargée.
	var scene := zone.get_node_or_null("SceneEveilSept") as Cinematique    # La scène d'éveil en cours.
	var cocon := zone.get_node_or_null("CoconSept") as Cocon               # Le cocon de Sept.
	verifier(scene != null and cocon != null, "Scène ou cocon introuvable")
	var fissure_atteinte := await _attendre(func(): return cocon != null and cocon.etat == Cocon.Etat.FISSURE, 10.0)   # Attend le moment des fissures.
	verifier(fissure_atteinte, "Le cocon n'a pas atteint l'état FISSURE")
	if fissure_atteinte and scene != null and scene.camera != null:        # Contrôle le cadrage entre les deux bandes noires :
		var cam := scene.camera                                            #   caméra active de la cinématique.
		var centre := cam.get_screen_center_position()                     #   centre visible en pixels du monde.
		var demi := cam.get_viewport_rect().size / cam.zoom / 2.0          #   demi-taille de l'écran en pixels du monde.
		var marge_bande := 1.0 - 2.0 * Cinematique.HAUTEUR_BANDE           #   part verticale libre entre les deux bandes (78 %).
		var haut_visible := centre.y - demi.y * marge_bande                #   limite haute sous la bande noire du haut.
		var bas_visible := centre.y + demi.y * marge_bande                 #   limite basse au-dessus de la bande noire du bas.
		var gauche_visible := centre.x - demi.x                            #   bord gauche de l'écran.
		var droite_visible := centre.x + demi.x                            #   bord droit de l'écran.
		var cocon_haut := cocon.global_position.y - Cocon.HAUTEUR * 0.5    #   sommet du cocon.
		var cocon_bas := cocon.global_position.y + Cocon.HAUTEUR * 0.5     #   bas du cocon.
		var heros_tete := monde.heros.global_position.y - 48.0             #   sommet de la tête du héros.
		var heros_pieds := monde.heros.global_position.y                   #   pieds du héros.
		verifier(cocon_haut >= haut_visible, "Haut du cocon coupé par la bande du haut (%.1f < %.1f)" % [cocon_haut, haut_visible])
		verifier(cocon_bas <= bas_visible, "Bas du cocon coupé par la bande du bas (%.1f > %.1f)" % [cocon_bas, bas_visible])
		verifier(cocon.global_position.x - Cocon.LARGEUR * 0.5 >= gauche_visible, "Cocon coupé à gauche")
		verifier(cocon.global_position.x + Cocon.LARGEUR * 0.5 <= droite_visible, "Cocon coupé à droite")
		verifier(heros_tete >= haut_visible, "Tête du héros coupée par la bande du haut (%.1f < %.1f)" % [heros_tete, haut_visible])
		verifier(heros_pieds <= bas_visible, "Pieds du héros coupés par la bande du bas (%.1f > %.1f)" % [heros_pieds, bas_visible])
		verifier(monde.heros.global_position.x - 16.0 >= gauche_visible, "Héros coupé à gauche")
		verifier(monde.heros.global_position.x + 16.0 <= droite_visible, "Héros coupé à droite")
	if scene != null and scene.en_cours:                                   # Stoppe la scène avant de libérer.
		scene.arreter()
	monde.free()                                                           # Nettoie le monde.
	_remettre_horloge()                                                    # Remet l'horloge.


# 1c. Pendant les dialogues, les pieds de Sept et du héros restent au-dessus de la boîte de dialogue (et leurs têtes sous la bande du haut).
func test_pieds_visibles_au_dessus_boite_dialogue() -> void:
	_preparer_horloge(8.0)                                                 # Accélère jusqu'aux dialogues.
	var monde := Monde.new()                                               # Crée le monde d'essai.
	lanceur.add_child(monde)                                               # L'ajoute à l'arbre.
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)
	await arbre().process_frame
	await arbre().process_frame
	var zone := monde.zone
	var scene := zone.get_node_or_null("SceneEveilSept") as Cinematique
	var sept := zone.get_node_or_null("Sept") as Pnj
	verifier(scene != null and sept != null, "Scène ou Sept introuvable")
	var dialogues_controles := 0
	var fin := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < fin and is_instance_valid(scene) and scene.en_cours:
		if monde.dialogue.ouverte and scene.camera != null:
			await arbre().process_frame                                    # Laisse BoiteDialogue mettre à jour son rectangle réel.
			await arbre().process_frame
			if not monde.dialogue.ouverte or scene.camera == null:
				continue
			dialogues_controles += 1
			var cam := scene.camera
			var xform := cam.get_viewport().get_canvas_transform()
			var haut_boite: float = monde.dialogue.cadre.get_global_rect().position.y
			var bas_bande_haut: float = scene.bande_haut.get_global_rect().end.y
			var pieds_sept_ecran: float = (xform * (sept.global_position + Vector2(0.0, 12.0))).y
			var pieds_heros_ecran: float = (xform * (monde.heros.global_position + Vector2(0.0, 12.0))).y
			var tete_sept_ecran: float = (xform * (sept.global_position + Vector2(0.0, -44.0))).y
			var tete_heros_ecran: float = (xform * (monde.heros.global_position + Vector2(0.0, -44.0))).y
			verifier(pieds_sept_ecran < haut_boite, "Pieds de Sept cachés par la boîte de dialogue (%.1f >= %.1f)" % [pieds_sept_ecran, haut_boite])
			verifier(pieds_heros_ecran < haut_boite, "Pieds du héros cachés par la boîte de dialogue (%.1f >= %.1f)" % [pieds_heros_ecran, haut_boite])
			verifier(tete_sept_ecran >= bas_bande_haut, "Tête de Sept coupée par la bande du haut (%.1f < %.1f)" % [tete_sept_ecran, bas_bande_haut])
			verifier(tete_heros_ecran >= bas_bande_haut, "Tête du héros coupée par la bande du haut (%.1f < %.1f)" % [tete_heros_ecran, bas_bande_haut])
			monde.dialogue.fermer()
		await arbre().process_frame
	egal(dialogues_controles, 3, "Les 3 dialogues doivent être contrôlés")
	if scene != null and scene.en_cours:
		scene.arreter()
	monde.free()
	_remettre_horloge()


# 1d. La planche du réveil : 40 cases dessinées, et la dernière est EXACTEMENT sa première image de marche.
func test_planche_du_reveil() -> void:
	var planche: Image = (load("res://assets/graphismes/scenes/sept_reveil.png") as Texture2D).get_image()
	planche.convert(Image.FORMAT_RGBA8)                                    # Même format que la comparaison.
	egal(planche.get_size(), Vector2i(8 * 96, 5 * 96), "La planche doit faire 8 x 5 cases de 96")
	var vides: Array = []                                                  # Les cases sans dessin.
	for i in 40:
		if planche.get_region(Rect2i(i % 8 * 96, i / 8 * 96, 96, 96)).is_invisible():
			vides.append(i)
	verifier(vides.is_empty(), "Cases vides dans la planche : %s" % [vides])
	var dossier := VillageEssai.APPARENCE_SEPT + "/walk"                   # Ses calques de marche...
	var fichiers := Array(ResourceLoader.list_directory(dossier)).filter(func(f): return f.ends_with(".png"))
	fichiers.sort()                                                        # ... du plus bas au plus haut.
	var marche := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for fichier in fichiers:                                               # Superpose l'image de face.
		var calque: Image = (load(dossier + "/" + fichier) as Texture2D).get_image()
		calque.convert(Image.FORMAT_RGBA8)
		marche.blend_rect(calque, Rect2i(0, 128, 64, 64), Vector2i.ZERO)
	var derniere := planche.get_region(Rect2i(7 * 96 + 16, 4 * 96 + 16, 64, 64))   # La case 39, recadrée.
	var ecarts := 0                                                        # Pixels différents.
	for y in 64:
		for x in 64:
			var a := marche.get_pixel(x, y)
			var b := derniere.get_pixel(x, y)
			if absf(a.a - b.a) > 0.02 or (a.a > 0.5 and (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) > 0.05):
				ecarts += 1
	egal(ecarts, 0, "La dernière image du réveil ne raccorde pas avec la marche")


# 2. Le panneau [E] « Revoir la scène » rejoue la scène complète et rend la main à la fin.
func test_rejouer_scene_avec_panneau() -> void:
	_preparer_horloge(8.0)                                                 # Accélère le déroulement.
	var monde := Monde.new()                                               # Crée le monde.
	lanceur.add_child(monde)
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)
	await arbre().process_frame                                            # Attend la scène initiale.
	await arbre().process_frame
	var zone := monde.zone                                                 # La crypte.
	var premiere := zone.get_node_or_null("SceneEveilSept") as Cinematique
	if premiere != null and premiere.en_cours:                             # Arrête la 1re lecture pour tester le panneau.
		premiere.arreter()
		await arbre().process_frame
	var place_panneau: Vector2i = zone.ici(zone.CASE_PANNEAU.x + 1, zone.CASE_PANNEAU.y)   # Case juste à droite du panneau.
	monde.heros.quitter_zone()                                             # Place le héros devant le panneau...
	monde.heros.entrer_dans(zone, place_panneau, Vector2i.LEFT)            # ... tourné vers lui.
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Revoir la scène", "Mauvais verbe devant le panneau")
	verifier(monde.heros.interagir(), "E sur le panneau ne lance pas la relecture")
	await arbre().process_frame
	var relecture := zone.get_node_or_null("SceneEveilSept") as Cinematique
	verifier(relecture != null and relecture.en_cours, "La scène ne s'est pas relancée depuis le panneau")
	if relecture != null:                                                  # Suit la relecture jusqu'à la fin.
		var dialogues_vus: Array = []
		var ok: bool = await _attendre_fin_scene(monde, relecture, dialogues_vus, 15.0)
		verifier(ok, "La scène rejouée n'est pas allée jusqu'au bout")
		verifier(dialogues_vus.size() >= 3, "Les dialogues ne se sont pas rejoués lors de la relecture")
	verifier(not monde.heros_bloque(), "Le héros reste bloqué après avoir revu la scène")
	verifier(monde.heros.tenter_pas(Vector2i.LEFT), "Le héros ne peut plus marcher après avoir revu la scène")
	monde.free()                                                           # Nettoie le monde.
	_remettre_horloge()                                                    # Remet l'horloge.


# 3. Aller-retour village d'essai <-> crypte, « aller bac scenes » dans le terminal, et panneau « Touches F3-F10 ».
func test_aller_retour_terminal_et_touches() -> void:
	_preparer_horloge(8.0)                                                 # Accélère les fondus de voyage.
	var monde := Monde.new()                                               # Monde démarré devant la porte de la crypte.
	lanceur.add_child(monde)
	monde.demarrer(VillageEssai.CHEMIN, VillageEssai.RETOUR_SCENES, Vector2i.UP, HEROS)
	var village := monde.zone as VillageEssai                              # Le village d'essai.
	verifier(village.crypte_scenes != null, "La porte de la crypte des scènes manque dans le village d'essai")
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Entrer", "On ne peut pas entrer dans la crypte avec E")
	verifier(monde.heros.interagir(), "E devant la porte de la crypte ne fait rien")
	var ok: bool = await _attendre(func(): return monde.zone.scene_file_path == VillageEssai.SCENES and not monde.en_voyage, 6.0)
	verifier(ok, "L'entrée dans la crypte depuis le village d'essai a échoué")
	if ok:                                                                 # Arrivé dans la crypte : vérifie la sortie retour.
		await arbre().process_frame
		await arbre().process_frame
		var scene := monde.zone.get_node_or_null("SceneEveilSept") as Cinematique
		if scene != null and scene.en_cours:                             # Stoppe la scène automatique pour sortir.
			scene.arreter()
			await arbre().process_frame
		monde.heros.quitter_zone()                                         # Se place à l'entrée face à la sortie du bas.
		monde.heros.entrer_dans(monde.zone, monde.zone.case_entree(), Vector2i.DOWN)
		verifier(monde.heros.interagir(), "E devant la sortie de la crypte ne ramène pas au village")
		ok = await _attendre(func(): return monde.zone.scene_file_path == VillageEssai.CHEMIN and not monde.en_voyage, 6.0)
		verifier(ok, "Le retour de la crypte vers le village d'essai a échoué")
		egal(monde.heros.case, VillageEssai.RETOUR_SCENES, "Mauvaise case de retour au village d'essai")

	for info in VillageEssai.TOUCHES_F:                                    # Vérifie que les touches F3-F10 par défaut sont intactes.
		verifier(info["chemin"] != VillageEssai.SCENES, "Aucune touche F3-F10 par défaut ne doit être changée")
	var bacs := VillageEssai.lister_bacs_existants()                       # Liste tous les bacs détectés.
	verifier(bacs.has(VillageEssai.SCENES), "bac_a_sable_scenes.tscn doit apparaître dans la liste des bacs")
	egal(VillageEssai.nom_du_bac(VillageEssai.SCENES), "Scènes animées", "Nom lisible attendu pour le nouveau bac")
	monde.heros.quitter_zone()                                             # Va devant le panneau « Touches F3-F10 ».
	monde.heros.entrer_dans(monde.zone, VillageEssai.CASE_TOUCHES + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "Impossible d'ouvrir le panneau Touches F3-F10")
	verifier(monde.dialogue.ouverte, "La boîte de dialogue Touches F3-F10 ne s'ouvre pas")
	monde.dialogue._choisir(0)                                             # Choisit F3 -> page 1 des bacs.
	await arbre().process_frame
	var trouve_dans_menu := false                                          # Cherche le nouveau bac dans les pages.
	for _page in 3:
		if "Scènes animées" in monde.dialogue.choix:                       # Trouvé sur cette page :
			trouve_dans_menu = true
			break
		var suivant := monde.dialogue.choix.find("Page suivante →")        # Sinon page suivante.
		if suivant < 0:
			break
		monde.dialogue._choisir(suivant)
		await arbre().process_frame
	verifier(trouve_dans_menu, "« Scènes animées » n'apparaît pas dans le panneau Touches F3-F10")
	if monde.dialogue.ouverte:                                             # Ferme la boîte ouverte.
		monde.dialogue.fermer()
	monde.free()                                                           # Nettoie ce monde.

	DirAccess.remove_absolute(ProjectSettings.globalize_path(FICHIER_APPARENCE_TEST))   # Isole le look du jeu de test.
	var jeu: Node = JEU.instantiate()                                      # Instancie jeu.tscn sans menu.
	jeu.menu_au_demarrage = false
	jeu.fichier_apparence = FICHIER_APPARENCE_TEST
	jeu.quitter_le_jeu = func(): pass
	lanceur.add_child(jeu)
	var t := TDev.ouvrir(jeu) as TDev                                      # Ouvre le terminal développeur.
	var rep := t.executer("aller bac scenes")                              # Exécute la commande demandée.
	verifier(rep.contains("scenes"), "« aller bac scenes » doit confirmer le voyage (%s)" % rep)
	t.fermer()                                                             # Ferme le terminal pour laisser le fondu finir.
	ok = await _attendre(func(): return jeu.monde != null and jeu.monde.zone != null and jeu.monde.zone.scene_file_path == VillageEssai.SCENES and not jeu.monde.en_voyage, 6.0)
	verifier(ok, "« aller bac scenes » n'emmène pas dans la crypte des scènes")
	if jeu.monde != null and jeu.monde.zone != null:                       # Arrête la scène lancée à l'arrivée avant de détruire.
		var s := jeu.monde.zone.get_node_or_null("SceneEveilSept") as Cinematique
		if s != null and s.en_cours:
			s.arreter()
	jeu.free()                                                             # Nettoie le jeu.
	_remettre_horloge()                                                    # Remet l'horloge.


# 23/12 : en allant vers le « VII », Sept et le héros contournent le cocon au lieu de marcher dedans.
func test_personne_ne_marche_dans_le_cocon_vers_le_vii() -> void:
	var texte := FileAccess.get_file_as_string("res://jeu/essai/bac_a_sable_scenes.gd")   # Les trajets écrits dans la scène.
	var trajets := {"sept": [Vector2i(6, 3)], "monde.heros": [Vector2i(5, 3)]}   # D'où part chacun.
	var constantes: Dictionary = (load("res://jeu/essai/bac_a_sable_scenes.gd") as Script).get_script_constant_map()
	var motif := RegEx.create_from_string("_marcher_fluide\\((sept|monde\\.heros), ici\\((?:(\\d+), (\\d+)|(CASE_\\w+)\\.x)")
	for bloc in ["func _marcher_vers_vii", "func _suivre_sept_vers_vii"]:
		var debut := texte.find(bloc)                              # Le texte de cette fonction seulement.
		for m in motif.search_all(texte.substr(debut, texte.find("\nfunc ", debut + 5) - debut)):
			trajets[m.get_string(1)].append(constantes[m.get_string(4)] if m.get_string(4) != "" else Vector2i(int(m.get_string(2)), int(m.get_string(3))))
	for qui in trajets:
		verifier(trajets[qui].size() >= 3, "Le trajet de %s vers le VII n'a pas été trouvé" % qui)
		for i in range(1, trajets[qui].size()):
			var de: Vector2i = trajets[qui][i - 1]
			var vers: Vector2i = trajets[qui][i]
			verifier(de.x == vers.x or de.y == vers.y, "%s coupe en diagonale de %s à %s" % [qui, de, vers])
			for pas in 11:                                         # Tout le long du trajet, hors du centre du cocon (rangée 2).
				var ou := Vector2(de).lerp(Vector2(vers), pas / 10.0)
				verifier(absf(ou.y - 2.0) > 0.9 or absf(ou.x - 6.0) > 1.6, "%s marche dans le cocon en %s" % [qui, ou])


# 26/12 (point 1) : à chaque coup sur les branches, le héros fait un geste et les branches cassent en 3 temps.
func test_coups_sur_branches_geste_et_paliers() -> void:
	_preparer_horloge(4.0)                                                 # Accélère la scène sans sauter les images de frappe.
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)
	await arbre().process_frame
	await arbre().process_frame
	var zone := monde.zone
	var scene := zone.get_node_or_null("SceneEveilSept") as Cinematique
	var cocon := zone.get_node_or_null("CoconSept") as Cocon
	verifier(scene != null and cocon != null, "Scène ou cocon introuvable")
	var paliers_vus: Array[int] = []                                       # Paliers de branches observés (2, 1, 0).
	var geste_a_chaque_coup := true                                        # Vrai si le héros anime une frappe à chaque palier.
	var geste_vu := false                                                  # Vrai si un geste de frappe a été vu avant ce coup.
	var dernier_palier := cocon.branches_restantes
	var fin := Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < fin and dernier_palier > 0:
		if monde.heros.apparence._animation != "walk":
			geste_vu = true
		if cocon.branches_restantes < dernier_palier:
			dernier_palier = cocon.branches_restantes
			paliers_vus.append(dernier_palier)
			if not geste_vu and monde.heros.apparence._animation == "walk":
				geste_a_chaque_coup = false
			geste_vu = false
		await arbre().process_frame
	verifier(paliers_vus == [2, 1, 0], "Les branches doivent casser en 3 temps [2, 1, 0], vu : %s" % [paliers_vus])
	verifier(geste_a_chaque_coup, "Le héros doit faire un geste de frappe à chaque coup sur les branches")
	if scene != null and scene.en_cours:
		scene.arreter()
	monde.free()
	_remettre_horloge()


# 26/12 (point 2) : le héros approche et tend la main AVANT que Sept ne commence à se lever (images 31 à 39).
func test_main_tendue_avant_lever_sept() -> void:
	_preparer_horloge(8.0)                                                 # Accélère la scène jusqu'au lever.
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(VillageEssai.SCENES, Vector2i(-1, -1), Vector2i.UP, HEROS)
	await arbre().process_frame
	await arbre().process_frame
	var zone := monde.zone
	var scene := zone.get_node_or_null("SceneEveilSept") as Cinematique
	verifier(scene != null, "Scène introuvable")
	var atteint_31 := await _attendre(func():
		return zone.planche_reveil != null and zone.planche_reveil.frame >= 31
	, 12.0)
	verifier(atteint_31, "Sept n'a pas atteint l'image 31 du lever")
	if atteint_31:
		egal(monde.heros.case, zone.ici(zone.CASE_COTE.x, zone.CASE_COTE.y), "Le héros doit être à côté de Sept avant qu'elle ne se lève")
		verifier(monde.heros.apparence._animation != "walk", "La main du héros doit être tendue AVANT le lever de Sept")
	var fin_lever := await _attendre(func():
		return zone.planche_reveil == null
	, 6.0)
	verifier(fin_lever, "Sept n'a pas fini de se lever")
	await arbre().process_frame
	egal(monde.heros.apparence._animation, "walk", "Le héros doit baisser la main une fois Sept stabilisée")
	if scene != null and scene.en_cours:
		scene.arreter()
	monde.free()
	_remettre_horloge()


# 26/12 (point 3) : les trajets du héros vers Sept puis vers le VII évitent le cocon et tous les cristaux.
func test_chemins_evitent_cocon_et_cristaux() -> void:
	var texte := FileAccess.get_file_as_string("res://jeu/essai/bac_a_sable_scenes.gd")
	var constantes: Dictionary = (load("res://jeu/essai/bac_a_sable_scenes.gd") as Script).get_script_constant_map()
	var motif := RegEx.create_from_string("_marcher_fluide\\((?:h|monde\\.heros), ici\\((?:(\\d+), (\\d+)|(CASE_\\w+)\\.x)")
	var cristaux := [Vector2i(4, 1), Vector2i(9, 1), Vector2i(0, 2), Vector2i(12, 2)]
	var departs := {
		"func _approcher_et_tendre_main_heros": Vector2i(4, 2),
		"func _suivre_sept_vers_vii": Vector2i(5, 3),
	}
	for bloc in departs:
		var debut := texte.find(bloc)
		verifier(debut >= 0, "Fonction introuvable : %s" % bloc)
		var pts: Array[Vector2i] = [departs[bloc]]
		for m in motif.search_all(texte.substr(debut, texte.find("\nfunc ", debut + 5) - debut)):
			pts.append(constantes[m.get_string(3)] if m.get_string(3) != "" else Vector2i(int(m.get_string(1)), int(m.get_string(2))))
		verifier(pts.size() >= 3, "Le contournement dans %s doit avoir au moins 2 segments" % bloc)
		for i in range(1, pts.size()):
			var de: Vector2i = pts[i - 1]
			var vers: Vector2i = pts[i]
			verifier(de.x == vers.x or de.y == vers.y, "Trajet diagonal dans %s de %s à %s" % [bloc, de, vers])
			for pas in 11:
				var ou := Vector2(de).lerp(Vector2(vers), pas / 10.0)
				verifier(absf(ou.y - 2.0) > 0.9 or absf(ou.x - 6.0) > 1.6, "Héros dans le cocon en %s (%s)" % [ou, bloc])
				for c in cristaux:
					verifier(ou.distance_to(Vector2(c)) >= 0.9, "Héros marche sur le cristal %s en %s (%s)" % [c, ou, bloc])


# 26/12 (point 4) : la musique de l'éveil est rehaussée et les bruits de feuilles sont abaissés.
func test_equilibre_sonore_eveil_sept() -> void:
	var texte := FileAccess.get_file_as_string("res://jeu/scenes/scenes_histoire.gd")
	var motif_feuilles := RegEx.create_from_string("01_bush_rustling_1\\.wav\",\\s*(-?\\d+\\.?\\d*)")
	var matches := motif_feuilles.search_all(texte)
	verifier(matches.size() >= 2, "Les bruitages de feuilles doivent être présents dans scenes_histoire.gd")
	for m in matches:
		verifier(float(m.get_string(1)) <= -12.0, "Le bruit de feuilles doit être abaissé (<= -12 dB), vu : %s" % m.get_string(1))
	verifier(texte.contains("_rehausser_musique_eveil"), "La musique Emotional Theme doit être rehaussée après son fondu")
