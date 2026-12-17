# fabriquer_nains.gd : génère les 4 images LPC pour la page « À quoi ressemblent les Nains ? ».
# Crée nain_humain.png, nain_A.png, nain_B.png et nain_C.png (256 x 256 px, fond transparent, sans flou).
# Lancer en headless : godot --headless --path . --script outils/choix_personnages/fabriquer_nains.gd

extends SceneTree                                                               # Script autonome exécuté sans scène.

const Catalogue := preload("res://jeu/personnages/catalogue_apparence.gd")     # Les palettes et couleurs de base du jeu.
const DOSSIER_CREATEUR := "res://assets/graphismes/lpc/personnages/createur/"   # Calques du créateur de personnage.
const DOSSIER_COMPLEMENTS := "res://assets/graphismes/lpc/packs_personnages/ulpc_complements/"   # Calques complémentaires.
const DOSSIER_SORTIE := "res://outils/choix_personnages/"                      # Dossier où enregistrer les 4 images.
const TAILLE := 64                                                              # Taille d'une vignette LPC (64 x 64 px).
const RANGEE_FACE := 2                                                          # Rangée 2 = personnage tourné de face.
const FACTEUR := 4                                                              # Agrandissement x4 sans flou (256 x 256 px).
const TAILLE_FINALE := TAILLE * FACTEUR                                         # Largeur et hauteur finales (256 px).
const TOLERANCE := 0.035                                                        # Même tolérance que palette.gdshader.

const PEAU_PIERRE := [                                                          # Palette grise de pierre (6 tons du plus sombre au plus clair).
	Color("#1a1c22"), Color("#3e4450"), Color("#626978"),
	Color("#848c9c"), Color("#a6aebf"), Color("#c7cfd9"),
]


# Retourne les couleurs d'une palette nommée ou la palette spéciale « Pierre ».
func _palette(liste: Array, nom: String) -> Array:
	if nom == "Pierre":                                                         # Cas particulier : peau grise de pierre pour la proposition C.
		return PEAU_PIERRE                                                      # Retourne les 6 tons gris de pierre.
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
	if reglage.has("cheveux"):                                                  # Recoloration des cheveux, sourcils ou barbe.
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


# Ajoute quelques pixels de cristal bleu clair sur les bras et le visage (proposition C).
func _ajouter_cristaux(image: Image) -> void:
	var clair := Color("#a8f4ff")                                               # Reflet très clair du cristal.
	var vif := Color("#42c6f5")                                                 # Bleu cristal principal.
	var pixels: Array = [                                                       # Coordonnées (x, y, couleur) en 64x64 de face.
		[21, 41, vif], [22, 41, clair], [21, 42, vif],                          # Éclat sur le bras droit (à gauche de l'image).
		[42, 41, vif], [42, 42, clair], [41, 42, vif],                          # Éclat sur le bras gauche (à droite de l'image).
		[25, 30, clair], [26, 30, vif], [25, 31, vif],                          # Petit cristal sur la joue.
	]
	for p: Array in pixels:                                                     # Pose chaque pixel si la zone n'est pas vide.
		var x: int = p[0]                                                       # Abscisse sur la vignette 64x64.
		var y: int = p[1]                                                       # Ordonnée sur la vignette 64x64.
		if image.get_pixel(x, y).a > 0.0:                                       # On ne dessine que sur le corps ou le visage.
			image.set_pixel(x, y, p[2])                                         # Applique la couleur du cristal.


# Trouve l'ordonnée du pixel opaque le plus bas d'une image (pour aligner les pieds).
func _bas_opaque(image: Image) -> int:
	for y: int in range(image.get_height() - 1, -1, -1):                        # On remonte depuis le bord inférieur.
		for x: int in range(image.get_width()):                                 # On balaie toute la ligne.
			if image.get_pixel(x, y).a > 0.1:                                   # Pixel visible trouvé :
				return y                                                        # c'est le bas de la silhouette.
	return image.get_height() - 1                                               # Valeur de secours si image vide.


# Compose les calques 64x64, redimensionne sans flou et aligne les pieds sur « bas_cible ».
func _fabriquer(nom_fichier: String, recette: Dictionary, bas_cible: int) -> int:
	var calques: Array = (recette["calques"] as Array).duplicate()              # Copie pour trier sans modifier l'original.
	calques.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["profondeur"] < b["profondeur"])
	var toile64: Image = Image.create_empty(TAILLE, TAILLE, false, Image.FORMAT_RGBA8)   # Toile transparente 64x64.
	for entree: Dictionary in calques:                                          # Du calque le plus bas au plus haut :
		var vignette: Image = _charger_vignette(entree["chemin"], entree.get("couleurs", {}))
		if vignette == null:                                                    # Un calque manque :
			return -1                                                           # on signale l'échec.
		if entree.get("nettoyer_bords", false):                                 # Supprime un éventuel pixel isolé sur les bords.
			for y: int in range(TAILLE):                                        # Parcourt les lignes de la vignette.
				for x: int in range(TAILLE):                                    # Parcourt les colonnes de la vignette.
					if x < 16 or x >= 48:                                       # En dehors de la silhouette centrale :
						vignette.set_pixel(x, y, Color(0, 0, 0, 0))             # efface le pixel parasite.
		toile64.blend_rect(vignette, Rect2i(0, 0, TAILLE, TAILLE), Vector2i.ZERO)   # Superposition alpha.
	if recette.get("cristaux", false):                                          # Cas de la proposition C :
		_ajouter_cristaux(toile64)                                              # ajoute les pixels de cristal bleu clair.
	var larg: int = roundi(float(TAILLE_FINALE) * float(recette["largeur"]))    # Largeur finale mise à l'échelle.
	var haut: int = roundi(float(TAILLE_FINALE) * float(recette["hauteur"]))    # Hauteur finale mise à l'échelle.
	toile64.resize(larg, haut, Image.INTERPOLATE_NEAREST)                       # Agrandissement net (pixel art sans flou).
	var bas_actuel: int = _bas_opaque(toile64)                                  # Position des pieds dans l'image agrandie.
	if bas_cible < 0:                                                           # Premier personnage (humain de référence) :
		bas_cible = bas_actuel                                                  # il fixe la ligne de sol commune.
	var dec_x: int = (TAILLE_FINALE - larg) / 2                                 # Centrage horizontal dans le carré 256x256.
	var dec_y: int = bas_cible - bas_actuel                                     # Décalage vertical pour aligner les pieds.
	var resultat: Image = Image.create_empty(TAILLE_FINALE, TAILLE_FINALE, false, Image.FORMAT_RGBA8)
	resultat.blend_rect(toile64, Rect2i(0, 0, larg, haut), Vector2i(dec_x, dec_y))   # Pose sur la toile 256x256.
	var sortie: String = ProjectSettings.globalize_path(DOSSIER_SORTIE + nom_fichier)   # Chemin PNG final.
	var err: Error = resultat.save_png(sortie)                                  # Écriture du fichier PNG.
	if err != OK:                                                               # Erreur d'écriture :
		push_error("Impossible d'écrire " + sortie)                             # message clair.
		return -1                                                               # Échec.
	print("OK : " + nom_fichier)                                                # Confirmation dans la sortie console.
	return bas_cible                                                            # Renvoie la ligne de sol pour les suivants.


# Helper court pour définir un calque du dossier createur/.
func _c(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {"chemin": DOSSIER_CREATEUR + sous_chemin + "/walk.png", "profondeur": profondeur, "couleurs": couleurs}


# Helper court pour définir un calque du dossier ulpc_complements/.
func _u(sous_chemin: String, profondeur: int, couleurs: Dictionary = {}) -> Dictionary:
	return {"chemin": DOSSIER_COMPLEMENTS + sous_chemin + "/walk.png", "profondeur": profondeur, "couleurs": couleurs}


# Définit l'humain témoin et les trois propositions de Nains (A, B, C).
func _recettes() -> Array:
	return [
		{
			"fichier": "nain_humain.png",                                       # Humain ordinaire à l'échelle 100 %.
			"largeur": 1.0,                                                     # Largeur normale.
			"hauteur": 1.0,                                                     # Hauteur normale.
			"calques": [
				_c("shadow/adult", 0),                                          # Ombre au sol.
				_c("body/bodies/male", 10, {"peau": "Claire"}),                 # Corps humain.
				_c("legs/pants/male", 20, {"tissu": "Brun"}),                   # Pantalon simple.
				_c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),              # Bottes en cuir.
				_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),   # Chemise claire.
				_c("torso/waist/belt_leather/male", 70),                        # Ceinture en cuir.
				_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Marron"}),   # Tête et yeux.
				_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Marron"}), # Visage neutre.
				_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Châtains"}),  # Sourcils.
				_c("hair/curtains/adult", 120, {"cheveux": "Châtains"}),        # Coiffure simple.
			],
		},
		{
			"fichier": "nain_A.png",                                            # Proposition A « Trapus » : très large (+15 %), presque taille humaine.
			"largeur": 1.15,                                                    # Élargi de 15 % pour l'effet trapu et musclé.
			"hauteur": 0.95,                                                    # Presque la taille d'un humain.
			"calques": [
				_c("shadow/adult", 0),                                          # Ombre au sol.
				_c("body/bodies/male", 10, {"peau": "Ambrée"}),                 # Peau hâlée.
				_c("legs/pants/male", 20, {"tissu": "Charbon"}),                # Pantalon sombre.
				_c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),              # Bottes épaisses.
				_c("torso/clothes/shortsleeve/shortsleeve/male", 35, {"tissu": "Beige"}),   # Manches courtes (bras visibles).
				{"chemin": DOSSIER_COMPLEMENTS + "torso/aprons/overalls/male/leather/walk.png", "profondeur": 50, "nettoyer_bords": true},   # Tablier de cuir de forgeron.
				_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),      # Tête hâlée.
				_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),    # Visage neutre.
				_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Brun foncé"}),# Sourcils épais.
				_u("beards/beard/winter/male", 110, {"cheveux": "Brun foncé"}), # Longue barbe épaisse.
				_c("hair/halfmessy/adult", 120, {"cheveux": "Brun foncé"}),     # Cheveux bruns.
			],
		},
		{
			"fichier": "nain_B.png",                                            # Proposition B « Petits et barbus » : 75 % de hauteur, barbe rousse.
			"largeur": 0.88,                                                    # Assez large pour garder une silhouette robuste.
			"hauteur": 0.75,                                                    # Environ 75 % de la hauteur d'un humain.
			"calques": [
				_c("shadow/adult", 0),                                          # Ombre au sol.
				_c("body/bodies/male", 10, {"peau": "Claire"}),                 # Peau claire.
				_c("legs/pants/male", 20, {"tissu": "Brun"}),                   # Pantalon simple.
				_c("feet/boots/basic/male", 25, {"tissu": "Cuir"}),             # Bottes simples.
				_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),   # Tunique simple.
				_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Brun"}),# Gilet simple brun.
				_c("torso/waist/belt_leather/male", 70),                        # Ceinture en cuir.
				_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Verts"}),      # Tête claire.
				_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),    # Visage neutre.
				_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}),      # Sourcils roux.
				_u("beards/beard/winter/male", 110, {"cheveux": "Roux"}),       # Grande barbe rousse.
				_c("hair/messy1/adult", 120, {"cheveux": "Roux"}),              # Cheveux roux.
			],
		},
		{
			"fichier": "nain_C.png",                                            # Proposition C « Peau de pierre » : taille humaine, peau grise, cristaux.
			"largeur": 1.0,                                                     # Taille humaine.
			"hauteur": 1.0,                                                     # Hauteur humaine.
			"cristaux": true,                                                   # Ajoute quelques pixels de cristal bleu clair.
			"calques": [
				_c("shadow/adult", 0),                                          # Ombre au sol.
				_c("body/bodies/male", 10, {"peau": "Pierre"}),                 # Corps gris de pierre.
				_c("legs/pants/male", 20, {"tissu": "Charbon"}),                # Pantalon de mineur.
				_c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),            # Grosses bottes de mineur.
				_c("torso/clothes/shortsleeve/shortsleeve/male", 35, {"tissu": "Ardoise"}), # Maillot gris (bras visibles).
				_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Cuir"}),# Gilet de mineur en cuir.
				_c("torso/waist/belt_leather/male", 70),                        # Ceinture de mineur.
				_c("head/heads/human/male", 100, {"peau": "Pierre", "yeux": "Bleus"}),      # Tête de pierre, yeux bleus.
				_c("head/faces/male/neutral", 101, {"peau": "Pierre", "yeux": "Bleus"}),    # Visage neutre sans barbe.
				_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Gris"}),      # Sourcils gris.
				_c("hair/buzzcut/adult", 120, {"cheveux": "Gris"}),             # Cheveux ras gris pierre.
			],
		},
	]


# Point d'entrée appelé par Godot au lancement en ligne de commande.
func _init() -> void:
	var succes: bool = true                                                     # Reste vrai si toutes les images réussissent.
	var bas_cible: int = -1                                                     # Ordonnée des pieds de l'humain de référence.
	for recette: Dictionary in _recettes():                                     # Génère d'abord l'humain, puis A, B, C.
		var resultat: int = _fabriquer(recette["fichier"], recette, bas_cible)  # Composition et alignement des pieds.
		if resultat < 0:                                                        # Une erreur est survenue :
			succes = false                                                      # on note l'échec.
		else:
			bas_cible = resultat                                                # Conserve la ligne de sol commune.
	quit(0 if succes else 1)                                                    # Fin propre avec code de retour.
