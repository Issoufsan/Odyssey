# parametres.gd : les réglages du joueur (plein écran, volume, vitesse du texte...).
# Ils sont enregistrés dans un fichier (user://parametres.cfg) et rechargés à chaque lancement.
# Chargé automatiquement au lancement (autoload "Parametres").
# Utilisation : Parametres.valeur("tremblements")  ->  la valeur choisie par le joueur.

extends Node  # Un simple nœud, sans rien à afficher.

signal modifie  # Signal envoyé quand un réglage change (pour l'appliquer tout de suite).

const FICHIER := "user://parametres.cfg"   # Où on enregistre les réglages (dossier personnel du joueur).

# La liste des réglages : nom -> {titre affiché, choix possibles, choix par défaut (numéro)}.
const REGLAGES := {
	"plein_ecran": {"titre": "Plein écran", "choix": ["Non", "Oui"], "defaut": 0},
	"taille_texte": {"titre": "Taille des textes", "choix": ["Petite", "Normale", "Grande", "Très grande"], "defaut": 1},
	"bordure_texte": {"titre": "Contour des textes (lisibilité)", "choix": ["Non", "Oui"], "defaut": 0},
	"volume": {"titre": "Volume", "choix": ["0 %", "25 %", "50 %", "75 %", "100 %"], "defaut": 3},
	"vitesse_texte": {"titre": "Vitesse du texte", "choix": ["Lente", "Normale", "Rapide", "Instantanée"], "defaut": 1},
	"tremblements": {"titre": "Tremblements de l'écran", "choix": ["Non", "Réduits", "Normaux"], "defaut": 2},
	"effets_meteo": {"titre": "Effets de météo", "choix": ["Non", "Oui"], "defaut": 1},
	"bulles": {"titre": "Bavardages des villageois", "choix": ["Non", "Oui"], "defaut": 1},
}

var choix := {}  # Les choix actuels : nom du réglage -> numéro du choix.


# Appelée une fois au démarrage : on lit le fichier et on applique les réglages.
func _ready() -> void:
	var fichier := ConfigFile.new()
	var lu := fichier.load(FICHIER) == OK                  # Le fichier existe-t-il déjà ?
	for nom in REGLAGES:
		choix[nom] = fichier.get_value("reglages", nom, REGLAGES[nom]["defaut"]) if lu else REGLAGES[nom]["defaut"]
	appliquer()


# Change un réglage (sens = +1 pour le choix suivant, -1 pour le précédent), l'applique et l'enregistre.
func changer(nom: String, sens: int) -> void:
	var nombre: int = REGLAGES[nom]["choix"].size()
	choix[nom] = (choix[nom] + sens + nombre) % nombre      # On tourne en boucle dans la liste des choix.
	appliquer()
	enregistrer()


# Le texte du choix actuel (ex : "Rapide").
func texte(nom: String) -> String:
	return REGLAGES[nom]["choix"][choix[nom]]


# La valeur utile pour le jeu (un nombre, ou vrai/faux).
func valeur(nom: String):
	match nom:
		"taille_texte":
			return [0.85, 1.0, 1.2, 1.4][choix[nom]]        # Multiplie la taille de tous les textes.
		"plein_ecran", "effets_meteo", "bulles", "bordure_texte":
			return choix[nom] == 1                          # Vrai si "Oui".
		"volume":
			return choix[nom] * 0.25                        # De 0.0 à 1.0.
		"vitesse_texte":
			return [22.0, 45.0, 90.0, 10000.0][choix[nom]]  # Lettres par seconde.
		"tremblements":
			return [0.0, 0.4, 1.0][choix[nom]]              # Multiplie la force des tremblements.
	return choix.get(nom, 0)


# Applique les réglages qui touchent la fenêtre et le son.
func appliquer() -> void:
	if not DisplayServer.get_name() == "headless":          # (pas de fenêtre en mode test)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if valeur("plein_ecran") else DisplayServer.WINDOW_MODE_WINDOWED)
	var volume: float = valeur("volume")
	AudioServer.set_bus_volume_db(0, linear_to_db(max(volume, 0.0001)))  # Volume général.
	AudioServer.set_bus_mute(0, volume <= 0.0)
	if is_inside_tree():                                    # Tous les textes déjà affichés changent de taille.
		_actualiser_polices(get_tree().root)
	modifie.emit()


# Donne sa taille à un texte, en tenant compte du réglage "Taille des textes".
# On retient sa taille "normale" pour pouvoir la recalculer si le joueur change le réglage.
func regler_police(controle: Control, taille: int) -> void:
	controle.set_meta("taille_normale", taille)
	controle.add_theme_font_size_override("font_size", int(roundf(taille * valeur("taille_texte"))))
	if valeur("bordure_texte") and controle is Label and not controle.has_theme_constant_override("outline_size"):
		controle.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))  # Contour sombre autour des lettres.
		controle.add_theme_constant_override("outline_size", 3)
		controle.set_meta("contour_ajoute", true)
	elif not valeur("bordure_texte") and controle.has_meta("contour_ajoute"):
		controle.remove_theme_constant_override("outline_size")
		controle.remove_meta("contour_ajoute")


# Parcourt tous les nœuds du jeu et remet à jour la taille de leurs textes.
func _actualiser_polices(noeud: Node) -> void:
	if noeud is Control and noeud.has_meta("taille_normale"):
		regler_police(noeud, noeud.get_meta("taille_normale"))
	for enfant in noeud.get_children():
		_actualiser_polices(enfant)


# Enregistre les réglages dans le fichier.
func enregistrer() -> void:
	var fichier := ConfigFile.new()
	for nom in choix:
		fichier.set_value("reglages", nom, choix[nom])
	fichier.save(FICHIER)
