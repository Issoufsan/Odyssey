# fabriquer_sept_ab.gd : génère les deux mélanges sept_AB1.png et sept_AB2.png.
# Utilise la même méthode que fabriquer_personnages.gd sans toucher aux 9 images existantes.
# Lancer en headless : godot --headless --path . --script outils/choix_personnages/fabriquer_sept_ab.gd

extends SceneTree																# Script autonome exécuté sans scène.

const Catalogue := preload("res://jeu/personnages/catalogue_apparence.gd")		# Palettes et couleurs de base du jeu.
const DOSSIER_CREATEUR := "res://assets/graphismes/lpc/personnages/createur/"	# Calques du créateur de personnage.
const DOSSIER_COMPLEMENTS := "res://assets/graphismes/lpc/packs_personnages/ulpc_complements/"	# Calques complémentaires.
const DOSSIER_SORTIE := "res://outils/choix_personnages/"						# Dossier de sortie des PNG.
const TAILLE := 64																# Taille d'une case LPC (64 x 64 px).
const RANGEE_FACE := 2															# Rangée 2 = personnage de face.
const FACTEUR := 4																# Agrandissement x4 net (256 x 256 px).
const TOLERANCE := 0.035														# Même tolérance que palette.gdshader.


# Point d'entrée appelé par Godot au lancement en ligne de commande.
func _init() -> void:
	var succes: bool = true														# Reste vrai si les deux images passent.
	var recettes: Dictionary = _melanges()										# Recettes des deux mélanges pour Sept.
	for nom_fichier: String in recettes:										# Pour chaque image à générer :
		var calques: Array = recettes[nom_fichier]								# Liste typée des calques du mélange.
		if not _fabriquer(nom_fichier, calques):								# Composition et écriture du PNG.
			succes = false														# Enregistre un échec éventuel.
	quit(0 if succes else 1)													# Quitte avec le code de statut adapté.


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


# Remplace sur une vignette 64x64 les pixels proches de « sources » par « cibles ».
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


# Charge un calque PNG, découpe la pose immobile de face et applique sa palette.
func _charger_vignette(chemin_res: String, reglage: Dictionary) -> Image:
	var chemin_reel: String = ProjectSettings.globalize_path(chemin_res)		# Convertit res:// en chemin disque.
	var planche: Image = Image.load_from_file(chemin_reel)						# Charge la planche LPC complète.
	if planche == null or planche.is_empty():									# Si le chargement a échoué :
		push_error("Image impossible à charger : " + chemin_res)				# affiche le chemin fautif.
		return null																# interrompt ce calque proprement.
	planche.convert(Image.FORMAT_RGBA8)											# Assure le format RGBA8 pour fusionner.
	var zone := Rect2i(0, RANGEE_FACE * TAILLE, TAILLE, TAILLE)					# Case immobile de face (col 0, lig 2).
	var vignette: Image = planche.get_region(zone)								# Extrait la vignette 64x64.
	var tables: Dictionary = _tables_couleurs(reglage)							# Prépare les tables de recoloration.
	var sources: Array[Color] = tables["sources"]								# Extrait la liste typée des sources.
	var cibles: Array[Color] = tables["cibles"]									# Extrait la liste typée des cibles.
	_recolorer(vignette, sources, cibles)										# Recolore la vignette pixel par pixel.
	return vignette																# Renvoie la vignette prête à empiler.


# Empile les calques triés par profondeur et enregistre le PNG agrandi x4.
func _fabriquer(nom_fichier: String, calques: Array) -> bool:
	var tries: Array = calques.duplicate()										# Copie la liste avant de la trier.
	tries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:				# Trie du calque le plus bas au plus haut.
		return a["profondeur"] < b["profondeur"]								# Compare les profondeurs d'empilement.
	)																			# Fin du critère de tri.
	var resultat: Image = Image.create_empty(TAILLE, TAILLE, false, Image.FORMAT_RGBA8)	# Toile vide 64x64.
	for entree: Dictionary in tries:											# Pour chaque calque dans l'ordre :
		var chemin: String = entree["chemin"]									# Chemin res:// du fichier walk.png.
		var couleurs: Dictionary = entree.get("couleurs", {})					# Réglage couleur optionnel du calque.
		var vignette: Image = _charger_vignette(chemin, couleurs)				# Charge et recolore la vignette.
		if vignette == null:													# Si un calque manque :
			return false														# annule cette image avec erreur.
		resultat.blend_rect(vignette, Rect2i(0, 0, TAILLE, TAILLE), Vector2i.ZERO)	# Superpose le calque en alpha.
	resultat.resize(TAILLE * FACTEUR, TAILLE * FACTEUR, Image.INTERPOLATE_NEAREST)	# Agrandit x4 sans flou pixel art.
	var sortie: String = ProjectSettings.globalize_path(DOSSIER_SORTIE + nom_fichier)	# Chemin de sortie sur disque.
	var err: Error = resultat.save_png(sortie)									# Écrit le fichier PNG final.
	if err != OK:																# Si l'écriture a échoué :
		push_error("Impossible d'écrire " + sortie)								# signale l'erreur dans la console.
		return false															# retourne un échec.
	print("OK : " + nom_fichier)												# Confirme la génération du PNG.
	return true																	# Retourne un succès.


# Raccourci pour un calque du dossier createur/.
func _c(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {																	# Décrit un calque du créateur LPC.
		"chemin": DOSSIER_CREATEUR + sous_chemin + "/walk.png",					# Chemin complet de la planche marche.
		"profondeur": profondeur,												# Ordre d'empilement du calque.
		"couleurs": couleurs,													# Couleurs cibles à appliquer.
	}																			# Fin du dictionnaire de calque.


# Raccourci pour un calque du dossier ulpc_complements/.
func _u(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {																	# Décrit un calque complémentaire.
		"chemin": DOSSIER_COMPLEMENTS + sous_chemin + "/walk.png",				# Chemin complet de la planche marche.
		"profondeur": profondeur,												# Ordre d'empilement du calque.
		"couleurs": couleurs,													# Couleurs cibles à appliquer.
	}																			# Fin du dictionnaire de calque.


# Définit les deux mélanges demandés pour Sept (AB1 et AB2).
func _melanges() -> Dictionary:
	return {																	# Dictionnaire nom de fichier -> calques.
		"sept_AB1.png": [														# Cheveux, yeux, visage A + tenue B.
			_c("shadow/adult", 0),												# Ombre portée au sol.
			_c("hair/xlong/adult/bg", 9, {"cheveux": "Blancs"}),				# Arrière des longs cheveux blancs (A).
			_c("body/bodies/female", 10, {"peau": "Claire"}),					# Corps féminin peau claire.
			_c("feet/shoes/ghillies/thin", 15, {"tissu": "Brun"}),				# Chaussons bruns (B).
			_c("legs/skirts/plain/thin", 20, {"tissu": "Forêt"}),				# Jupe vert forêt (B).
			_u("legs/skirts/overskirt/thin", 22, {"tissu": "Vert"}),			# Surjupe verte (B).
			_c("torso/clothes/sleeveless/sleeveless2/female", 35, {"tissu": "Blanc"}),	# Haut blanc sans manches (B).
			_u("dress/sash/female/white", 48),									# Écharpe de robe blanche (B).
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),	# Tête et yeux dorés (A).
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),	# Visage neutre yeux dorés (A).
			_c("head/nose/button/adult", 105, {"peau": "Claire"}),				# Petit nez bouton (A).
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),			# Sourcils fins gris (A).
			_c("hair/xlong/adult/fg", 120, {"cheveux": "Blancs"}),				# Avant des longs cheveux blancs (A).
		],																		# Fin de sept_AB1.png.
		"sept_AB2.png": [														# Cheveux, yeux B + tenue A.
			_c("shadow/adult", 0),												# Ombre portée au sol.
			_c("hair/wavy/adult/bg", 9, {"cheveux": "Platine"}),				# Arrière des cheveux platine ondulés (B).
			_c("body/bodies/female", 10, {"peau": "Claire"}),					# Corps féminin peau claire.
			_c("feet/shoes/ghillies/thin", 15, {"tissu": "Beige"}),				# Chaussons beige (A).
			_c("legs/skirts/plain/thin", 20, {"tissu": "Ciel"}),				# Jupe bleu ciel (A).
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Blanc"}),	# Haut blanc manches longues (A).
			_u("dress/bodice/female/white", 45),								# Bustier blanc (A).
			_c("torso/waist/sash/female", 65, {"tissu": "Ciel"}),				# Écharpe à la taille bleu ciel (A).
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Verts"}),	# Tête et yeux verts (B).
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),	# Visage neutre yeux verts (B).
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Sable"}),			# Sourcils fins sable (B).
			_c("hair/wavy/adult/fg", 120, {"cheveux": "Platine"}),				# Avant des cheveux platine ondulés (B).
		],																		# Fin de sept_AB2.png.
	}																			# Fin des deux recettes.
