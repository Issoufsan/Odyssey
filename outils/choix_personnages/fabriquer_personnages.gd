# fabriquer_personnages.gd : génère les 9 propositions (A, B, C) pour Jin, Lysa et Sept.
# Utilise les calques LPC du projet (createur/ et ulpc_complements/) et les palettes de CatalogueApparence.
# Lancer en headless : godot --headless --path . --script outils/choix_personnages/fabriquer_personnages.gd

extends SceneTree                                                               # Script autonome exécuté sans scène.

const Catalogue := preload("res://jeu/personnages/catalogue_apparence.gd")     # Les palettes et couleurs de base du jeu.
const DOSSIER_CREATEUR := "res://assets/graphismes/lpc/personnages/createur/"   # Calques du créateur de personnage.
const DOSSIER_COMPLEMENTS := "res://assets/graphismes/lpc/packs_personnages/ulpc_complements/"   # Calques complémentaires.
const DOSSIER_SORTIE := "res://outils/choix_personnages/"                      # Dossier où enregistrer les 9 images.
const TAILLE := 64                                                              # Taille d'une vignette LPC (64 x 64 px).
const RANGEE_FACE := 2                                                          # Rangée 2 = personnage tourné de face.
const FACTEUR := 4                                                              # Agrandissement x4 sans flou (256 x 256 px).
const TOLERANCE := 0.035                                                        # Même tolérance que palette.gdshader.


# Retourne les couleurs d'une palette nommée dans un tableau de dictionnaires (PEAUX, YEUX, CHEVEUX, TISSUS).
func _palette(liste: Array, nom: String) -> Array:
	for entree: Dictionary in liste:                                            # On parcourt chaque palette connue.
		if entree["nom"] == nom:                                                # Palette trouvée :
			return entree["couleurs"]                                           # on renvoie sa liste de couleurs.
	push_error("Palette introuvable : " + nom)                                  # Sécurité en cas de faute de frappe.
	return []                                                                   # Liste vide par défaut.


# Construit les deux listes (sources et cibles) pour recolorer un calque selon ses matières.
func _tables_couleurs(reglage: Dictionary) -> Dictionary:
	var sources: Array[Color] = []                                              # Couleurs d'origine à chercher.
	var cibles: Array[Color] = []                                               # Nouvelles couleurs correspondantes.
	if reglage.has("peau"):                                                     # Recoloration de la peau.
		sources.append_array(Catalogue.BASE_PEAU)                               # Six tons de peau clairs d'origine.
		cibles.append_array(_palette(Catalogue.PEAUX, reglage["peau"]))         # Six tons de la peau choisie.
	if reglage.has("yeux"):                                                     # Recoloration des yeux (sur la tête).
		sources.append_array(Catalogue.BASE_YEUX)                               # Trois tons bleus d'origine.
		cibles.append_array(_palette(Catalogue.YEUX, reglage["yeux"]))          # Trois tons de la couleur d'yeux.
	if reglage.has("cheveux"):                                                  # Recoloration des cheveux ou sourcils.
		sources.append_array(Catalogue.BASE_CHEVEUX)                            # Six tons orange d'origine.
		cibles.append_array(_palette(Catalogue.CHEVEUX, reglage["cheveux"]))    # Six tons de la couleur de cheveux.
	if reglage.has("tissu"):                                                    # Recoloration d'un vêtement blanc de base.
		sources.append_array(Catalogue.BASE_TISSU)                              # Six tons gris/blanc d'origine.
		cibles.append_array(_palette(Catalogue.TISSUS, reglage["tissu"]))       # Six tons du tissu choisi.
	return {"sources": sources, "cibles": cibles}                               # Retourne la paire de tables.


# Remplace sur une image 64x64 les couleurs proches de « sources » par « cibles » (fidèle au shader du jeu).
func _recolorer(image: Image, sources: Array[Color], cibles: Array[Color]) -> void:
	if sources.is_empty():                                                      # Rien à recolorer sur ce calque :
		return                                                                  # on garde les couleurs d'origine.
	for y: int in range(image.get_height()):                                    # Chaque ligne de l'image.
		for x: int in range(image.get_width()):                                 # Chaque pixel de la ligne.
			var pixel: Color = image.get_pixel(x, y)                            # Couleur actuelle du pixel.
			if pixel.a <= 0.0:                                                  # Pixel transparent :
				continue                                                        # inutile de le traiter.
			var meilleur: float = TOLERANCE                                     # Plus petit écart trouvé jusque-là.
			var trouve: int = -1                                                # Indice de la couleur source retenue.
			for i: int in range(sources.size()):                                # On compare aux couleurs de base.
				var s: Color = sources[i]                                       # Couleur source i.
				var dr: float = pixel.r - s.r                                   # Écart sur le rouge.
				var dg: float = pixel.g - s.g                                   # Écart sur le vert.
				var db: float = pixel.b - s.b                                   # Écart sur le bleu.
				var dist: float = sqrt(dr * dr + dg * dg + db * db)             # Distance RGB identique au shader.
				if dist < meilleur:                                             # Plus proche que les précédentes :
					meilleur = dist                                             # on mémorise la distance...
					trouve = i                                                  # ... et l'indice correspondant.
			if trouve >= 0:                                                     # Une correspondance trouvée :
				var c: Color = cibles[trouve]                                   # couleur cible associée...
				image.set_pixel(x, y, Color(c.r, c.g, c.b, pixel.a))            # ... appliquée en gardant l'alpha.


# Charge un calque PNG, découpe la pose immobile de face (colonne 0, rangée 2) et le recolore.
func _charger_vignette(chemin_res: String, reglage: Dictionary) -> Image:
	var chemin_reel: String = ProjectSettings.globalize_path(chemin_res)        # Chemin absolu sur le disque.
	var planche: Image = Image.load_from_file(chemin_reel)                      # Lecture directe du PNG.
	if planche == null or planche.is_empty():                                   # Échec de lecture :
		push_error("Image impossible à charger : " + chemin_res)                # on signale l'erreur clairement.
		return null                                                             # Pas de vignette utilisable.
	planche.convert(Image.FORMAT_RGBA8)                                         # Format RGBA8 requis pour blend_rect.
	var zone := Rect2i(0, RANGEE_FACE * TAILLE, TAILLE, TAILLE)                 # Colonne 0 (immobile), rangée 2 (face).
	var vignette: Image = planche.get_region(zone)                              # Découpe de la case 64x64.
	var tables: Dictionary = _tables_couleurs(reglage)                          # Tables sources/cibles pour ce calque.
	_recolorer(vignette, tables["sources"], tables["cibles"])                   # Recoloration pixel par pixel.
	return vignette                                                             # Retourne la vignette prête.


# Assemble la liste des calques triés par profondeur et enregistre l'image agrandie x4.
func _fabriquer(nom_fichier: String, calques: Array) -> bool:
	var tries: Array = calques.duplicate()                                      # Copie pour trier sans modifier l'original.
	tries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["profondeur"] < b["profondeur"])
	var resultat: Image = Image.create_empty(TAILLE, TAILLE, false, Image.FORMAT_RGBA8)   # Toile transparente 64x64.
	for entree: Dictionary in tries:                                            # Du calque le plus bas au plus haut :
		var vignette: Image = _charger_vignette(entree["chemin"], entree.get("couleurs", {}))
		if vignette == null:                                                    # Un calque manque :
			return false                                                        # on arrête avec erreur.
		resultat.blend_rect(vignette, Rect2i(0, 0, TAILLE, TAILLE), Vector2i.ZERO)   # Superposition alpha.
	resultat.resize(TAILLE * FACTEUR, TAILLE * FACTEUR, Image.INTERPOLATE_NEAREST)   # Agrandissement x4 net (pixel art).
	var sortie: String = ProjectSettings.globalize_path(DOSSIER_SORTIE + nom_fichier)   # Chemin PNG final.
	var err: Error = resultat.save_png(sortie)                                  # Écriture du fichier PNG.
	if err != OK:                                                               # Erreur d'écriture :
		push_error("Impossible d'écrire " + sortie)
		return false
	print("OK : " + nom_fichier)                                                # Confirmation dans la sortie console.
	return true                                                                 # Tout s'est bien passé.


# Helper court pour définir un calque du dossier createur/.
func _c(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {"chemin": DOSSIER_CREATEUR + sous_chemin + "/walk.png", "profondeur": profondeur, "couleurs": couleurs}


# Helper court pour définir un calque du dossier ulpc_complements/.
func _u(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {"chemin": DOSSIER_COMPLEMENTS + sous_chemin + "/walk.png", "profondeur": profondeur, "couleurs": couleurs}


# Définit les 9 propositions (3 pour Jin, 3 pour Lysa, 3 pour Sept).
func _propositions() -> Dictionary:
	return {
		# --- JIN : jeune routard bourru au sac énorme, franc et têtu (style shōnen) ---
		"jin_A.png": [
			_c("shadow/adult", 0),
			_u("backpack/basket/bg/square", 4),
			_c("body/bodies/male", 10, {"peau": "Ambrée"}),
			_c("legs/pants2/male", 20, {"tissu": "Charbon"}),
			_c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Brun"}),
			_c("torso/waist/belt_leather/male", 70),
			_c("neck/scarf", 90, {"tissu": "Rouge"}),
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Auburn"}),
			_c("hair/spiked/adult", 120, {"cheveux": "Auburn"}),
		],
		"jin_B.png": [
			_c("shadow/adult", 0),
			_u("backpack/basket/bg/square", 4),
			_c("body/bodies/male", 10, {"peau": "Mate"}),
			_c("legs/cuffed/male", 20, {"tissu": "Bleu-gris"}),
			_c("feet/shoes/basic/male", 15, {"tissu": "Noyer"}),
			_c("torso/clothes/sleeveless/sleeveless2_vneck/male", 35, {"tissu": "Brun"}),
			_c("torso/armour/leather/male", 60),
			_c("head/heads/human/male", 100, {"peau": "Mate", "yeux": "Marron"}),
			_c("head/faces/male/neutral", 101, {"peau": "Mate", "yeux": "Marron"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Brun foncé"}),
			_c("hair/messy1/adult", 120, {"cheveux": "Brun foncé"}),
			_c("hat/headband/tied/adult", 125, {"tissu": "Bordeaux"}),
		],
		"jin_C.png": [
			_c("shadow/adult", 0),
			_u("backpack/basket/bg/square", 4),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Brun"}),
			_c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2_vneck/male", 35, {"tissu": "Ardoise"}),
			_u("torso/jacket/collared/male/forest", 45),
			_c("torso/waist/belt_leather/male", 70),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),
			_c("hair/curtains/adult", 120, {"cheveux": "Noirs"}),
		],
		# --- LYSA CORVAIN : éclaireuse d'élite, agile, discrète, tir d'appui ---
		"lysa_A.png": [
			_c("shadow/adult", 0),
			_u("quiver/quiver", 4),
			_c("cape/solid/bg", 5, {"tissu": "Forêt"}),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("legs/leggings/thin", 20, {"tissu": "Charbon"}),
			_c("feet/boots/basic/thin", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Charbon"}),
			_c("torso/armour/leather/female", 60),
			_u("arms/bracers/thin", 62),
			_u("shoulders/mantal/thin", 84, {"tissu": "Forêt"}),
			_c("cape/solid/fg", 85, {"tissu": "Forêt"}),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/nose/button/adult", 105, {"peau": "Claire"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}),
			_c("hair/bangs_bun/adult", 120, {"cheveux": "Noirs"}),
		],
		"lysa_B.png": [
			_c("shadow/adult", 0),
			_u("quiver/quiver", 4),
			_c("body/bodies/female", 10, {"peau": "Olive"}),
			_c("legs/pants/thin", 20, {"tissu": "Noir"}),
			_c("feet/boots/fold/thin", 25, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Noir"}),
			_u("torso/jacket/tabard/female/black", 45),
			_u("arms/hands/gloves/thin", 62, {"tissu": "Cuir"}),
			_c("torso/waist/belt_double/female", 70),
			_c("head/heads/human/female", 100, {"peau": "Olive", "yeux": "Gris"}),
			_c("head/faces/female/neutral", 101, {"peau": "Olive", "yeux": "Gris"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Corbeau"}),
			_c("hair/bob_side_part/adult", 120, {"cheveux": "Corbeau"}),
		],
		"lysa_C.png": [
			_c("shadow/adult", 0),
			_u("quiver/quiver", 4),
			_c("cape/tattered/bg", 5, {"tissu": "Marine"}),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("legs/leggings/thin", 20, {"tissu": "Noir"}),
			_c("feet/boots/rimmed/thin", 25, {"tissu": "Charbon"}),
			_c("torso/clothes/longsleeve/longsleeve/female", 35, {"tissu": "Charbon"}),
			_c("torso/armour/leather/female", 60),
			_c("cape/tattered/fg", 85, {"tissu": "Marine"}),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Ambre"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Ambre"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}),
			_c("hat/cloth/hood/adult", 130, {"tissu": "Marine"}),
		],
		# --- SEPT : jeune fille amnésique trouvée dans un cocon de feuilles, fragile et sensible à l'éther ---
		"sept_A.png": [
			_c("shadow/adult", 0),
			_c("hair/xlong/adult/bg", 9, {"cheveux": "Blancs"}),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("feet/shoes/ghillies/thin", 15, {"tissu": "Beige"}),
			_c("legs/skirts/plain/thin", 20, {"tissu": "Ciel"}),
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Blanc"}),
			_u("dress/bodice/female/white", 45),
			_c("torso/waist/sash/female", 65, {"tissu": "Ciel"}),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
			_c("head/nose/button/adult", 105, {"peau": "Claire"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),
			_c("hair/xlong/adult/fg", 120, {"cheveux": "Blancs"}),
		],
		"sept_B.png": [
			_c("shadow/adult", 0),
			_c("hair/wavy/adult/bg", 9, {"cheveux": "Platine"}),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("feet/shoes/ghillies/thin", 15, {"tissu": "Brun"}),
			_c("legs/skirts/plain/thin", 20, {"tissu": "Forêt"}),
			_u("legs/skirts/overskirt/thin", 22, {"tissu": "Vert"}),
			_c("torso/clothes/sleeveless/sleeveless2/female", 35, {"tissu": "Blanc"}),
			_u("dress/sash/female/white", 48),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Sable"}),
			_c("hair/wavy/adult/fg", 120, {"cheveux": "Platine"}),
		],
		"sept_C.png": [
			_c("shadow/adult", 0),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("feet/shoes/basic/thin", 15, {"tissu": "Noyer"}),
			_c("legs/skirts/plain/thin", 20, {"tissu": "Blanc"}),
			_c("torso/clothes/longsleeve/longsleeve2_vneck/female", 35, {"tissu": "Blanc"}),
			_u("dress/bodice/female/lavender", 45),
			_c("torso/waist/sash/female", 65, {"tissu": "Lavande"}),
			_c("neck/necklace/simple/female", 80),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Violets"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Violets"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Sable"}),
			_c("hair/long_straight/adult", 120, {"cheveux": "Sable"}),
		],
	}


# Point d'entrée appelé par Godot au lancement en ligne de commande.
func _init() -> void:
	var succes: bool = true                                                     # Reste vrai si toutes les images réussissent.
	var props: Dictionary = _propositions()                                     # Les 9 recettes de calques.
	for nom_fichier: String in props:                                           # Pour chaque image à générer :
		if not _fabriquer(nom_fichier, props[nom_fichier]):                     # composition et sauvegarde.
			succes = false                                                      # Une erreur est survenue.
	quit(0 if succes else 1)                                                    # Fin propre avec code de retour.
