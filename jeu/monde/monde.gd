# monde.gd : le chef d'orchestre du monde.
# Il garde LE héros (le même objet d'une zone à l'autre), charge la zone actuelle,
# fait les passages entre zones (fondu au noir court, ou écran de chargement pour les longs trajets)
# et règle la lumière (jour / nuit dehors, lumière fixe dedans).

class_name Monde
extends Node

signal zone_changee(zone: Zone)   # Envoyé quand une nouvelle zone est installée.

const DUREE_FONDU := 0.25          # Secondes pour passer au noir (et autant pour revenir).
const DUREE_CHARGEMENT := 1.2      # Secondes d'écran de chargement pour un long trajet.

var zone: Zone                     # La zone affichée.
var heros: Heros                   # Le héros.
var en_voyage := false             # Vrai pendant un passage (le héros ne peut plus bouger).
var en_scene := false              # Vrai pendant une scène animée (cinématique) : le héros ne peut plus bouger.
var lumiere: CanvasModulate        # Teinte tout le monde (jour, nuit, intérieur).
var voile: ColorRect               # Le rectangle noir du fondu.
var titre_trajet: Label            # Le nom du lieu pendant un long trajet.
var dialogue: BoiteDialogue        # La boîte de texte (paroles, panneaux, messages).
var nom_du_lieu: Label             # Le nom du lieu affiché quelques secondes en arrivant.
var bandeau: PanelContainer        # Le bandeau en bas : « → Hautegarde [E] », « Boulangerie [E] »...
var texte_du_bandeau: Label
var hud: Hud                       # Le petit affichage en haut à gauche (cœurs, pièces).
var bandeau_objectif: BandeauObjectif   # L'objectif d'une quête qui change, affiché quelques secondes en haut.
var cadre_taches: CadreTaches           # Le petit cadre de la tâche en cours, en haut à gauche.
var _dernier_nom := ""             # Le dernier nom affiché (on ne le répète pas en revenant dans la même zone).


func _ready() -> void:
	add_to_group("monde")                                  # Le héros retrouve le monde grâce à ce groupe.
	RenderingServer.set_default_clear_color(Color.BLACK)   # Autour d'une petite pièce : du noir (pas du gris).
	lumiere = CanvasModulate.new()                         # La teinte du monde.
	add_child(lumiere)
	var couche := CanvasLayer.new()                        # Une couche AU-DESSUS du jeu (la teinte ne l'assombrit pas).
	couche.layer = 100
	add_child(couche)
	hud = Hud.new()                                        # Les cœurs et les pièces, en haut à gauche...
	couche.add_child(hud)                                  # ... sous le voile (le fondu au noir les cache aussi).
	couche.add_child(BarreRapideHud.new())                 # La barre rapide, en bas au centre (touches 1 à 4).
	voile = ColorRect.new()                                # Le voile noir, transparent au départ.
	voile.color = Color(0, 0, 0, 0)
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)     # Il couvre tout l'écran.
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE       # Il ne bloque pas la souris.
	couche.add_child(voile)
	titre_trajet = Label.new()                             # Le texte des longs trajets.
	titre_trajet.set_anchors_preset(Control.PRESET_FULL_RECT)
	titre_trajet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre_trajet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titre_trajet.visible = false
	couche.add_child(titre_trajet)
	nom_du_lieu = Label.new()                              # Le nom du lieu, en haut au centre.
	nom_du_lieu.set_anchors_preset(Control.PRESET_TOP_WIDE)
	nom_du_lieu.position.y = 24
	nom_du_lieu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nom_du_lieu.add_theme_constant_override("outline_size", 6)
	nom_du_lieu.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	nom_du_lieu.modulate.a = 0.0
	couche.add_child(nom_du_lieu)
	bandeau = PanelContainer.new()                         # Le bandeau (en bas, au centre).
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.1, 0.85)
	style.border_color = Color(0.78, 0.64, 0.38)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	bandeau.add_theme_stylebox_override("panel", style)
	bandeau.anchor_left = 0.5                              # Centré en bas de l'écran.
	bandeau.anchor_right = 0.5
	bandeau.anchor_top = 1.0
	bandeau.anchor_bottom = 1.0
	bandeau.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bandeau.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bandeau.offset_bottom = -14
	bandeau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texte_du_bandeau = Label.new()
	texte_du_bandeau.add_theme_color_override("font_color", Color(0.98, 0.9, 0.7))
	bandeau.add_child(texte_du_bandeau)
	bandeau.visible = false
	couche.add_child(bandeau)
	dialogue = BoiteDialogue.new()                         # La boîte de dialogue (une seule pour tout le jeu).
	add_child(dialogue)
	bandeau_objectif = BandeauObjectif.new()               # Le bandeau « nouvel objectif » des quêtes, en haut de l'écran.
	add_child(bandeau_objectif)
	cadre_taches = CadreTaches.new()                       # Le petit cadre des tâches, en haut à gauche sous la vie et les pièces.
	add_child(cadre_taches)
	Horloge.nuit_changee.connect(_allumer_eclairages)      # À la tombée de la nuit : lanternes et fenêtres.
	zone_changee.connect(Sauvegarde.sur_zone_changee)      # Chaque nouvelle zone : sauvegarde automatique (s'il y a une partie en cours).
	_appliquer_taille_texte()                             # Les polices du réglage « taille du texte »...
	Reglages.taille_texte_changee.connect(_appliquer_taille_texte)   # ... et à chaque changement.


# Règle les polices du nom du lieu et du bandeau selon le réglage « taille du texte ».
func _appliquer_taille_texte() -> void:
	nom_du_lieu.add_theme_font_size_override("font_size", Reglages.police(16))   # 20 en « normal ».
	texte_du_bandeau.add_theme_font_size_override("font_size", Reglages.police(11))


# Démarre le monde : crée le héros et le pose dans la première zone.
# "dessin_heros" : un dossier de calques LPC, OU un look fait dans le créateur (ApparenceHeros).
func demarrer(cible: Variant, case: Vector2i, regard: Vector2i, dessin_heros: Variant) -> void:
	heros = Heros.new()
	heros.name = "Heros"
	if dessin_heros is ApparenceHeros:
		heros.look = dessin_heros                          # Le look du créateur de personnage.
	else:
		heros.dossier_apparence = dessin_heros             # Un dossier de calques.
	_installer(cible, case, regard)


# Passage vers une autre zone, avec fondu (ou écran de chargement si le trajet est long).
func voyager(cible: Variant, case: Vector2i, regard: Vector2i, trajet_long := false, nom := "") -> void:
	if en_voyage:                                          # Déjà en route : on ignore (pas de double passage).
		return
	en_voyage = true
	await _fondu(1.0)                                      # Noir.
	if trajet_long:                                        # Long trajet : le nom du lieu s'affiche un moment.
		titre_trajet.text = "En route vers " + nom + "..."
		titre_trajet.visible = true
		await get_tree().create_timer(DUREE_CHARGEMENT).timeout
		titre_trajet.visible = false
	_installer(cible, case, regard)                        # On change de zone pendant que l'écran est noir.
	await _fondu(0.0)                                      # Retour à l'image.
	en_voyage = false


# Fait aller le voile noir vers une opacité (1 = noir, 0 = transparent).
func _fondu(opacite: float) -> void:
	var animation := create_tween()
	animation.tween_property(voile, "color:a", opacite, DUREE_FONDU)
	await animation.finished


# Remplace la zone actuelle par la nouvelle, et y pose le héros.
func _installer(cible: Variant, case: Vector2i, regard: Vector2i) -> void:
	var scene: PackedScene = cible if cible is PackedScene else load(cible)   # Un fichier ou une scène déjà chargée.
	if zone:
		heros.quitter_zone()                               # Le héros sort de l'ancienne zone (sans être détruit)...
		zone.free()                                        # ... puis l'ancienne zone disparaît tout de suite.
	zone = scene.instantiate()
	add_child(zone)
	if case.x < 0 and zone.has_method("case_entree"):     # Case (-1, -1) = « à l'entrée » (ex : en entrant dans une maison).
		case = zone.case_entree()
	heros.entrer_dans(zone, case, regard)                  # Le héros apparaît sur sa case d'arrivée.
	_maj_lumiere()
	_allumer_eclairages(Horloge.est_nuit())
	_annoncer_lieu(zone.nom_de_la_zone)
	Decouvertes.arriver(scene.resource_path)               # Un lieu de plus sur la carte du monde (touche M).
	Equipe.poser_sur(zone)                                 # Pose les compagnons attendus ici ou en voyage avec le héros.
	AideEssai.montrer(self, zone)                          # Dans un bac à sable : le nom du lieu et ses touches, toujours affichés.
	zone_changee.emit(zone)


# Affiche le nom du lieu (apparaît, reste 2 secondes, disparaît), seulement s'il a changé.
func _annoncer_lieu(nom: String) -> void:
	if nom == "" or nom == _dernier_nom:
		return
	_dernier_nom = nom
	nom_du_lieu.text = nom
	var animation := create_tween()
	animation.tween_property(nom_du_lieu, "modulate:a", 1.0, 0.6)
	animation.tween_interval(2.0)
	animation.tween_property(nom_du_lieu, "modulate:a", 0.0, 0.8)


func _process(_delta: float) -> void:
	_maj_lumiere()


# Dehors : la couleur de l'heure. Dedans : la lumière propre au lieu.
func _maj_lumiere() -> void:
	if zone:
		lumiere.color = Horloge.couleur() if zone.exterieur else zone.lumiere_interieure
		var meteo := zone.get_node_or_null("Meteo") as Meteo   # La météo de la carte (si elle en a une) :
		if meteo and zone.exterieur:                           # dehors, elle grise, assombrit, réchauffe (saison), éclaire (éclair).
			lumiere.color = meteo.teinter(lumiere.color)


# Allume (ou éteint) tout ce qui éclaire la nuit : lanternes, fenêtres...
# Chaque objet concerné est dans le groupe "eclairage_nuit" et a une fonction allumer(oui).
func _allumer_eclairages(nuit: bool) -> void:
	if not is_inside_tree():                               # Hors de l'arbre : rien à allumer.
		return
	get_tree().call_group("eclairage_nuit", "allumer", nuit)


# Vrai si le héros doit rester immobile (passage entre zones, scène animée, dialogue ouvert...).
func heros_bloque() -> bool:
	return en_voyage or en_scene or (dialogue != null and dialogue.ouverte)


# Montre le bandeau en bas avec ce texte ("" = le cache).
func montrer_bandeau(texte: String) -> void:
	texte_du_bandeau.text = texte
	bandeau.visible = texte != "" and not (dialogue and dialogue.ouverte)


# Dormir (E sur un lit) : choisir l'heure du réveil, la nuit passe, un rêve certaines nuits, puis le résumé (ecran_sommeil.gd).
func dormir() -> void:
	if en_voyage:
		return
	en_voyage = true                                       # (Le héros ne bouge plus pendant ce temps.)
	var ecran := EcranSommeil.ouvrir(self)
	var reveil: int = await ecran.choisir_heure()
	if reveil < 0:                                         # Annulé : rien ne change.
		ecran.queue_free()
		en_voyage = false
		return
	var depart := Horloge.heure                            # L'heure du coucher, et combien de temps il dort.
	var heures := EcranSommeil.heures_jusqu_a(reveil)
	await _fondu(1.0)
	Horloge.avancer(heures)
	EtatHeros.soigner_tout()                               # Dormir rend toute la vie et les PM.
	_maj_lumiere()
	_allumer_eclairages(Horloge.est_nuit())
	await ecran.montrer_ciel(depart, heures)
	var reve := Reves.de_la_nuit(zone, heures)             # Certaines nuits seulement.
	if not reve.is_empty():
		await ecran.montrer_reve(reve)
	await ecran.montrer_resume()
	ecran.queue_free()
	await _fondu(0.0)
	en_voyage = false
