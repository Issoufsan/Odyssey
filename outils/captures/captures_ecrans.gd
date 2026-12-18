# captures_ecrans.gd : photographie le jeu à plusieurs tailles d'écran et zooms, et signale les bandes noires.
# Lancement : godot --path . res://outils/captures/captures_ecrans.tscn

extends Node

const DOSSIER := "res://captures/ecrans/"                      # Où ranger les photos d'écrans.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Apparence du héros.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Carte principale pour les tests d'écran.
const MENU := "res://jeu/interface/menu_depart.tscn"          # Scène du menu de départ.
const TAILLES := [                                            # Tailles de fenêtre à vérifier.
	Vector2i(2560, 1600),
	Vector2i(1920, 1080),
	Vector2i(1680, 1050),
	Vector2i(1600, 900),
	Vector2i(1366, 768),
]
const ZOOMS := ["proche", "normal", "large"]                  # Les trois zooms du jeu.

var monde: Monde = null                                       # Monde courant pendant les photos en jeu.
var nombre := 0                                               # Compteur de photos enregistrées.


func _ready() -> void:
	var zoom_avant := Reglages.zoom                           # Sauvegarde du zoom du joueur.
	var taille_avant := Reglages.taille_texte                 # Sauvegarde de la taille du texte du joueur.
	var plein_ecran_avant := Reglages.plein_ecran             # Sauvegarde du mode plein écran du joueur.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier de sortie.
	for f in DirAccess.get_files_at(DOSSIER):                 # Nettoie les anciennes captures.
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DOSSIER + f))
	Horloge.en_pause = true                                   # Fige l'heure du jeu pendant les photos.
	Horloge.regler(12.0)                                      # Place la lumière en plein jour.
	await _images(2)                                          # Laisse Reglages finir son appliquer() différé.
	_preparer_inventaire_et_quetes()                          # Ajoute des objets et une quête pour remplir les menus.
	for taille in TAILLES:                                    # Pour chaque résolution demandée :
		await _photographier_taille(taille, taille_avant)     #   prend toutes les photos de cette taille.
	Reglages.taille_texte = taille_avant                      # Restaure la taille du texte du joueur.
	Reglages.zoom = zoom_avant                                # Restaure le zoom du joueur.
	Reglages.plein_ecran = plein_ecran_avant                  # Restaure le plein écran du joueur.
	Reglages.appliquer()                                      # Réapplique les réglages d'origine.
	Reglages.enregistrer()                                    # Réenregistre les réglages d'origine.
	print("CAPTURES ECRANS : %d photos dans %s" % [nombre, ProjectSettings.globalize_path(DOSSIER)])
	get_tree().quit()                                         # Quitte proprement après la série.


# Remplit le sac, la barre rapide et le journal pour que les menus ne soient pas vides.
func _preparer_inventaire_et_quetes() -> void:
	for id in ["epee_bois", "armure_cuir", "pomme"]:           # Ajoute des objets pour remplir le sac.
		Sac.ajouter(id, 3 if id == "pomme" else 1)
	BarreRapide.assigner(0, "pomme")                          # Met une pomme en accès rapide.
	Quetes.ajouter("chapeau_lena")                            # Ajoute une quête pour remplir le journal.


# Prend toutes les photos demandées pour une taille de fenêtre donnée.
func _photographier_taille(taille: Vector2i, taille_texte_base: String) -> void:
	var nom_taille := "%dx%d" % [taille.x, taille.y]          # Préfixe de nom de fichier.
	await _appliquer_fenetre("normal", taille)                # Place la fenêtre en zoom normal.
	var menu: MenuDepart = load(MENU).instantiate()           # Ouvre le menu de départ seul.
	add_child(menu)
	await _images(6)
	await _photo("%s_normal_menu_depart" % nom_taille, taille)   # Photo du menu de départ.
	menu.queue_free()                                         # Ferme le menu de départ.
	await _images(2)
	monde = Monde.new()                                       # Crée le monde à Valcreux.
	add_child(monde)
	monde.demarrer(VALCREUX, Vector2i(6, 16), Vector2i.DOWN, HEROS)
	await _images(10)
	for z in ZOOMS:                                           # Photographie Valcreux avec HUD pour chaque zoom.
		await _appliquer_fenetre(z, taille)
		_forcer_hud_visible()                                 # Garde le HUD visible pour la photo.
		await _images(6)
		await _photo("%s_%s_valcreux" % [nom_taille, z], taille)
	await _appliquer_fenetre("normal", taille)                # Revient en zoom normal pour les interfaces.
	_forcer_hud_visible()
	var sac: Node = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # Ouvre l'onglet Sac / Héros.
	await _images(6)
	await _photo("%s_normal_sac" % nom_taille, taille)
	sac.fermer()                                              # Ferme le Sac.
	await _images(3)
	Reglages.changer_taille_texte("tres_grand")               # Passe le texte en « très grand » pour le Journal.
	var journal: Node = GrandMenu.ouvrir_onglet(monde, GrandMenu.JOURNAL)   # Ouvre le Journal.
	await _images(6)
	await _photo("%s_normal_journal" % nom_taille, taille)
	journal.fermer()                                          # Ferme le Journal.
	Reglages.changer_taille_texte(taille_texte_base)          # Remet la taille de texte précédente.
	await _images(3)
	monde.dialogue.ouvrir(["Bonjour voyageur ! Bienvenue à Valcreux, le village au creux du vallon."], "Léna", ["Merci !", "À plus tard."])   # Ouvre un dialogue avec choix.
	monde.dialogue.ecrites = 9999.0                           # Affiche tout le texte tout de suite.
	monde.dialogue.texte.visible_characters = -1
	await _images(6)
	await _photo("%s_normal_dialogue" % nom_taille, taille)
	monde.dialogue.cadre.visible = false                      # Referme la boîte de dialogue.
	monde.dialogue.ouverte = false
	monde.queue_free()                                        # Libère le monde avant la taille suivante.
	monde = null
	await _images(3)


# Applique un zoom et force la fenêtre à la taille demandée (sans enregistrer sur le disque).
func _appliquer_fenetre(z: String, taille: Vector2i) -> void:
	var fenetre := get_window()                               # Fenêtre principale du jeu.
	Reglages.plein_ecran = false                              # Désactive le plein écran.
	Reglages.zoom = z                                         # Règle le zoom courant.
	var base: Vector2i = Reglages.ZOOMS.get(z, Reglages.ZOOMS["normal"])   # Base logique du zoom demandé.
	fenetre.content_scale_size = Reglages.taille_image(base, taille)       # Calcule la taille d'image adaptée à la fenêtre.
	fenetre.borderless = false                                # Garde une fenêtre classique.
	fenetre.mode = Window.MODE_WINDOWED                       # Passe en mode fenêtré.
	fenetre.size = taille                                     # Fixe la taille de fenêtre demandée.
	Reglages.zoom_change.emit()                               # Prévient l'interface du changement.
	await _images(4)                                          # Laisse le moteur recalculer le rendu.


# Garde les barres du HUD visibles pendant la capture même en mode auto.
func _forcer_hud_visible() -> void:
	if monde == null:
		return
	monde.nom_du_lieu.modulate.a = 0.0                        # Cache le grand titre du lieu.
	if monde.hud != null:
		monde.hud._temps_vie = 60.0                           # Empêche la barre de vie de s'estomper.
		monde.hud._temps_pieces = 60.0                        # Empêche les pièces de s'estomper.
		monde.hud.vie.modulate.a = 1.0
		monde.hud.ligne_pieces.modulate.a = 1.0


# Enregistre une capture et vérifie l'absence de bande noire sur les 4 bords.
func _photo(nom: String, taille_voulue: Vector2i) -> void:
	if monde != null:
		monde.nom_du_lieu.modulate.a = 0.0                    # Cache le nom du lieu avant la photo.
	await _images(2)
	var img := get_viewport().get_texture().get_image()       # Récupère l'image rendue à l'écran.
	var chemin := DOSSIER + nom + ".png"                      # Chemin de sauvegarde.
	img.save_png(chemin)                                      # Écrit le fichier PNG.
	nombre += 1
	var taille_reelle := img.get_size()                       # Vérifie la taille réellement capturée.
	var fenetre_taille := get_window().size                   # Taille réelle de la fenêtre OS.
	var base: Vector2i = Reglages.ZOOMS.get(Reglages.zoom, Reglages.ZOOMS["normal"])   # Base logique du zoom actif.
	var facteur: int = Reglages.facteur_image(base, taille_voulue)   # Facteur entier utilisé pour cette fenêtre.
	var manque_surface := (taille_voulue.x - taille_reelle.x) >= facteur or (taille_voulue.y - taille_reelle.y) >= facteur   # Bande noire si au moins un facteur entier manque.
	if manque_surface or _a_bande_noire(img):                 # Signale toute bande entièrement noire.
		print("BANDE NOIRE : %s (image=%s fenetre=%s voulue=%s)" % [nom, taille_reelle, fenetre_taille, taille_voulue])
	else:
		print("OK : %s (image=%s)" % [nom, taille_reelle])


# Vrai si une ligne ou colonne complète sur un des 4 bords est entièrement noire.
func _a_bande_noire(img: Image) -> bool:
	var w := img.get_width()                                  # Largeur de l'image en pixels.
	var h := img.get_height()                                 # Hauteur de l'image en pixels.
	if w <= 0 or h <= 0:
		return true
	if _ligne_noire(img, 0, w) or _ligne_noire(img, h - 1, w):   # Bande noire en haut ou en bas.
		return true
	if _colonne_noire(img, 0, h) or _colonne_noire(img, w - 1, h):   # Bande noire à gauche ou à droite.
		return true
	return false


# Vrai si toute la ligne y est noire.
func _ligne_noire(img: Image, y: int, w: int) -> bool:
	for x in w:
		if not _pixel_noir(img.get_pixel(x, y)):
			return false
	return true


# Vrai si toute la colonne x est noire.
func _colonne_noire(img: Image, x: int, h: int) -> bool:
	for y in h:
		if not _pixel_noir(img.get_pixel(x, y)):
			return false
	return true


# Vrai si un pixel est noir (tolérance minime pour l'arrondi).
func _pixel_noir(c: Color) -> bool:
	return c.r <= 0.01 and c.g <= 0.01 and c.b <= 0.01


# Attend n images de rendu.
func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame
