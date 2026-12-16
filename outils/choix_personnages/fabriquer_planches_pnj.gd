# fabriquer_planches_pnj.gd : fabrique les planches complètes de Jin A et Lysa C : marcher (walk/) et, si elle existe, assis (sit/).
# Reprend la même recoloration que fabriquer_sept_ab.gd et fabriquer_personnages.gd sur toute la planche 9x4.
# Lancer en headless : godot --headless --path . --script outils/choix_personnages/fabriquer_planches_pnj.gd

extends SceneTree																# Script autonome exécuté sans scène.

const Catalogue := preload("res://jeu/personnages/catalogue_apparence.gd")		# Palettes et couleurs de base du jeu.
const DOSSIER_CREATEUR := "res://assets/graphismes/lpc/personnages/createur/"	# Calques du créateur de personnage.
const DOSSIER_COMPLEMENTS := "res://assets/graphismes/lpc/packs_personnages/ulpc_complements/"	# Calques complémentaires.
const DOSSIER_PNJ := "res://assets/graphismes/lpc/personnages/pnj/"				# Racine des dossiers d'apparence PNJ.
const ANIMATIONS: Array[String] = ["walk", "sit"]								# Marcher, et assis par terre.
const TOLERANCE := 0.035														# Même tolérance que palette.gdshader.


# Point d'entrée appelé par Godot au lancement en ligne de commande.
func _init() -> void:
	var succes: bool = true														# Reste vrai si toutes les planches passent.
	var recettes: Dictionary = _recettes()										# Recettes des PNJ à fabriquer.
	for nom_pnj: String in recettes:											# Pour chaque personnage (jin, lysa) :
		var calques: Array = recettes[nom_pnj]									# Liste des calques de ce personnage.
		for animation: String in ANIMATIONS:									# Une planche par animation.
			if not _fabriquer_pnj(nom_pnj, calques, animation):					# Génère les planches dans pnj/<nom>/standard/<animation>/.
				succes = false													# Enregistre un échec éventuel.
	quit(0 if succes else 1)													# Quitte avec le code de retour adapté.


# Fabrique et enregistre toutes les planches d'une animation d'un PNJ dans standard/<animation>/.
func _fabriquer_pnj(nom_pnj: String, calques: Array, animation: String) -> bool:
	if animation != "walk" and not _a_l_animation(calques, animation):			# Son corps n'a pas cette animation :
		return true																# rien à fabriquer.
	var dossier_sortie: String = ProjectSettings.globalize_path(DOSSIER_PNJ + nom_pnj + "/standard/" + animation + "/")	# Dossier disque cible.
	var err_dir: Error = DirAccess.make_dir_recursive_absolute(dossier_sortie)	# Crée l'arborescence si elle manque.
	if err_dir != OK:															# Échec de création du dossier :
		push_error("Impossible de créer le dossier : " + dossier_sortie)		# signale l'erreur clairement.
		return false															# interrompt ce PNJ.
	for entree: Dictionary in calques:											# Pour chaque calque de la recette :
		var chemin_res: String = entree["chemin"].replace("/walk.png", "/" + animation + ".png")	# Chemin res:// de la planche source.
		if animation != "walk" and not FileAccess.file_exists(chemin_res):		# Habit sans cette animation (cape et carquois, assis) :
			continue															# il n'est pas dessiné.
		var reglage: Dictionary = entree.get("couleurs", {})					# Réglage couleur optionnel du calque.
		var nom_sortie: String = entree["sortie"]								# Nom du fichier PNG numéroté en sortie.
		var planche: Image = _charger_et_recolorer(chemin_res, reglage)			# Charge et recolore la planche complète.
		if planche == null:														# Si le chargement a échoué :
			return false														# annule ce PNJ.
		var sortie: String = dossier_sortie + nom_sortie						# Chemin absolu du PNG de sortie.
		var err_save: Error = planche.save_png(sortie)							# Écrit la planche recolorée sur disque.
		if err_save != OK:														# Si l'écriture a échoué :
			push_error("Impossible d'écrire " + sortie)							# signale l'erreur.
			return false														# retourne un échec.
	print("OK : " + nom_pnj + "/standard/" + animation + "/ (" + str(calques.size()) + " calques)")	# Confirme la génération.
	return true																	# Tout s'est bien passé.


# Vrai si le corps de ce PNJ existe dans cette animation.
func _a_l_animation(calques: Array, animation: String) -> bool:
	for entree: Dictionary in calques:											# Cherche son calque « body ».
		if "body" in entree["sortie"]:											# Trouvé :
			return FileAccess.file_exists(entree["chemin"].replace("/walk.png", "/" + animation + ".png"))	# a-t-il la planche ?
	return false																# Pas de corps : non.


# Charge une planche complète et applique sa recoloration sur tous les pixels.
func _charger_et_recolorer(chemin_res: String, reglage: Dictionary) -> Image:
	var chemin_reel: String = ProjectSettings.globalize_path(chemin_res)		# Convertit res:// en chemin disque.
	var planche: Image = Image.load_from_file(chemin_reel)						# Charge la planche LPC complète.
	if planche == null or planche.is_empty():									# Si le chargement a échoué :
		push_error("Image impossible à charger : " + chemin_res)				# affiche le chemin fautif.
		return null																# interrompt ce calque proprement.
	planche.convert(Image.FORMAT_RGBA8)											# Assure le format RGBA8 pour éditer les pixels.
	var tables: Dictionary = _tables_couleurs(reglage)							# Prépare les tables de recoloration.
	var sources: Array[Color] = tables["sources"]								# Extrait la liste typée des sources.
	var cibles: Array[Color] = tables["cibles"]									# Extrait la liste typée des cibles.
	_recolorer(planche, sources, cibles)										# Recolore toute la planche pixel par pixel.
	return planche																# Renvoie la planche prête à enregistrer.


# Retourne les couleurs d'une palette nommée dans un tableau du catalogue.
func _palette(liste: Array, nom: String) -> Array:
	for entree: Dictionary in liste:											# Parcourt chaque entrée de palette.
		if entree["nom"] == nom:												# Palette recherchée trouvée :
			return entree["couleurs"]											# renvoie sa liste de couleurs.
	push_error("Palette introuvable : " + nom)									# Signale une palette inconnue.
	return []																	# Renvoie une liste vide par sécurité.


# Construit les tables sources et cibles pour recolorer un calque selon ses matières.
func _tables_couleurs(reglage: Dictionary) -> Dictionary:
	var sources: Array[Color] = []												# Couleurs d'origine à remplacer.
	var cibles: Array[Color] = []												# Nouvelles couleurs à appliquer.
	if reglage.has("peau"):														# Si la peau doit être recolorée :
		sources.append_array(Catalogue.BASE_PEAU)								# ajoute les tons de peau de base.
		cibles.append_array(_palette(Catalogue.PEAUX, reglage["peau"]))			# ajoute les tons de la peau choisie.
	if reglage.has("yeux"):														# Si les yeux doivent être recolorés :
		sources.append_array(Catalogue.BASE_YEUX)								# ajoute les tons bleus d'origine.
		cibles.append_array(_palette(Catalogue.YEUX, reglage["yeux"]))			# ajoute les tons d'yeux choisis.
	if reglage.has("cheveux"):													# Si les cheveux ou sourcils changent :
		sources.append_array(Catalogue.BASE_CHEVEUX)							# ajoute les tons roux d'origine.
		cibles.append_array(_palette(Catalogue.CHEVEUX, reglage["cheveux"]))	# ajoute les tons de cheveux choisis.
	if reglage.has("tissu"):													# Si le tissu doit être recoloré :
		sources.append_array(Catalogue.BASE_TISSU)								# ajoute les gris/blancs d'origine.
		cibles.append_array(_palette(Catalogue.TISSUS, reglage["tissu"]))		# ajoute les tons du tissu choisi.
	return {"sources": sources, "cibles": cibles}								# Retourne la paire de tables.


# Remplace sur une planche les pixels proches de « sources » par « cibles » (identique au shader du jeu).
func _recolorer(image: Image, sources: Array[Color], cibles: Array[Color]) -> void:
	if sources.is_empty():														# Aucune recoloration demandée :
		return																	# garde les couleurs d'origine.
	for y: int in range(image.get_height()):									# Parcourt chaque ligne de l'image.
		for x: int in range(image.get_width()):									# Parcourt chaque pixel de la ligne.
			var pixel: Color = image.get_pixel(x, y)							# Lit la couleur actuelle du pixel.
			if pixel.a <= 0.0:													# Si le pixel est transparent :
				continue														# passe directement au suivant.
			var meilleur: float = TOLERANCE										# Distance minimale acceptée jusque-là.
			var trouve: int = -1												# Indice de la meilleure correspondance.
			for i: int in range(sources.size()):								# Compare aux couleurs de base.
				var s: Color = sources[i]										# Couleur source à tester.
				var dr: float = pixel.r - s.r									# Écart sur le canal rouge.
				var dg: float = pixel.g - s.g									# Écart sur le canal vert.
				var db: float = pixel.b - s.b									# Écart sur le canal bleu.
				var dist: float = sqrt(dr * dr + dg * dg + db * db)				# Distance RGB identique au shader.
				if dist < meilleur:												# Si plus proche que les précédentes :
					meilleur = dist												# mémorise cette nouvelle distance...
					trouve = i													# ... et son indice dans la table.
			if trouve >= 0:														# Si une correspondance est trouvée :
				var c: Color = cibles[trouve]									# récupère la couleur cible...
				image.set_pixel(x, y, Color(c.r, c.g, c.b, pixel.a))			# ... et garde l'alpha d'origine.


# Raccourci pour un calque du dossier createur/.
func _c(sous_chemin: String, profondeur: int, nom_couche: String, couleurs: Dictionary = {}) -> Dictionary:
	return {																	# Décrit un calque du créateur LPC.
		"chemin": DOSSIER_CREATEUR + sous_chemin + "/walk.png",					# Chemin complet de la planche marche.
		"sortie": "%03d %s.png" % [profondeur, nom_couche],						# Nom numéroté pour l'ordre d'empilement.
		"couleurs": couleurs,													# Couleurs cibles à appliquer.
	}																			# Fin du dictionnaire de calque.


# Raccourci pour un calque du dossier ulpc_complements/.
func _u(sous_chemin: String, profondeur: int, nom_couche: String, couleurs: Dictionary = {}) -> Dictionary:
	return {																	# Décrit un calque complémentaire.
		"chemin": DOSSIER_COMPLEMENTS + sous_chemin + "/walk.png",				# Chemin complet de la planche marche.
		"sortie": "%03d %s.png" % [profondeur, nom_couche],						# Nom numéroté pour l'ordre d'empilement.
		"couleurs": couleurs,													# Couleurs cibles à appliquer.
	}																			# Fin du dictionnaire de calque.


# Définit les recettes de Jin (choix A) et Lysa (choix C).
func _recettes() -> Dictionary:
	return {																	# Dictionnaire nom du dossier pnj -> calques.
		"jin": [																# Jin A : cheveux auburn hérissés, foulard rouge, gros sac carré.
			_c("shadow/adult", 0, "shadow"),									# Ombre portée au sol.
			_u("backpack/basket/bg/square", 4, "backpack_bg"),					# Gros sac carré derrière le corps (face et côtés).
			_c("body/bodies/male", 10, "body", {"peau": "Ambrée"}),				# Corps masculin peau ambrée.
			_c("legs/pants2/male", 20, "legs", {"tissu": "Charbon"}),			# Pantalon charbon.
			_c("feet/boots/fold/male", 25, "feet", {"tissu": "Cuir"}),			# Bottes à revers couleur cuir.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, "torso", {"tissu": "Beige"}),	# Tunique beige à manches longues.
			_c("torso/clothes/vest_open/male/white", 45, "vest", {"tissu": "Brun"}),	# Gilet ouvert brun.
			_c("torso/waist/belt_leather/male", 70, "belt"),					# Ceinture en cuir.
			_c("neck/scarf", 90, "scarf", {"tissu": "Rouge"}),					# Foulard rouge autour du cou.
			_c("head/heads/human/male", 100, "head", {"peau": "Ambrée", "yeux": "Ambre"}),	# Tête peau ambrée et yeux ambre.
			_c("head/faces/male/neutral", 101, "face", {"peau": "Ambrée", "yeux": "Ambre"}),	# Visage neutre yeux ambre.
			_c("head/nose/straight/adult", 105, "nose", {"peau": "Ambrée"}),	# Nez droit peau ambrée.
			_c("eyes/eyebrows/thick/adult", 106, "eyebrows", {"cheveux": "Auburn"}),	# Sourcils épais auburn.
			_c("hair/spiked/adult", 120, "hair", {"cheveux": "Auburn"}),		# Cheveux hérissés auburn.
			_u("backpack/basket/fg/square", 125, "backpack_fg"),				# Gros sac carré devant le corps vu de dos.
		],																		# Fin de jin.
		"lysa": [																# Lysa C : capuche marine, cape usée, cuir et carquois.
			_c("shadow/adult", 0, "shadow"),									# Ombre portée au sol.
			_u("quiver/quiver", 4, "quiver"),									# Carquois dans le dos.
			_c("cape/tattered/bg", 5, "cape_bg", {"tissu": "Marine"}),			# Arrière de la cape usée bleu marine.
			_c("body/bodies/female", 10, "body", {"peau": "Claire"}),			# Corps féminin peau claire.
			_c("legs/leggings/thin", 20, "legs", {"tissu": "Noir"}),			# Jambières noires.
			_c("feet/boots/rimmed/thin", 25, "feet", {"tissu": "Charbon"}),		# Bottes à bord charbon.
			_c("torso/clothes/longsleeve/longsleeve/female", 35, "torso", {"tissu": "Charbon"}),	# Haut charbon à manches longues.
			_c("torso/armour/leather/female", 60, "armour"),					# Plastron en cuir.
			_c("cape/tattered/fg", 85, "cape_fg", {"tissu": "Marine"}),			# Avant de la cape usée bleu marine.
			_c("head/heads/human/female", 100, "head", {"peau": "Claire", "yeux": "Ambre"}),	# Tête peau claire et yeux ambre.
			_c("head/faces/female/neutral", 101, "face", {"peau": "Claire", "yeux": "Ambre"}),	# Visage neutre yeux ambre.
			_c("eyes/eyebrows/thin/adult", 106, "eyebrows", {"cheveux": "Noirs"}),	# Sourcils fins noirs.
			_c("hat/cloth/hood/adult", 130, "hood", {"tissu": "Marine"}),		# Capuche en tissu bleu marine.
		],																		# Fin de lysa.
	}																			# Fin des recettes.
