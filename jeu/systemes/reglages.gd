# reglages.gd : les réglages du joueur (zoom de l'image, plein écran...), gardés d'une partie à l'autre.
# C'est un "autoload" : Godot le crée au lancement, et tout le jeu peut l'appeler avec "Reglages.".

extends Node  # Un simple nœud, sans image.

signal zoom_change  # Envoyé quand le zoom change (la caméra et l'interface s'adaptent).
signal taille_texte_changee  # Envoyé quand la taille du texte change (dialogues, bandeau, étiquettes s'adaptent).
signal volume_change  # Envoyé quand un volume change (le gestionnaire audio Sons règle ses bus).
signal jauge_endurance_changee  # Envoyé quand on choisit une autre façon de voir l'endurance (rond / barre).

const FICHIER := "user://reglages.cfg"  # Où on enregistre les réglages (dossier du joueur, géré par Godot).

# Les 3 zooms possibles : la taille de l'image du jeu AVANT agrandissement à l'écran.
# Plus l'image est petite, plus les pixels sont gros (on voit moins de cases autour du héros).
const ZOOMS := {
	"proche": Vector2i(480, 270),   # ~15 x 8 cases : très gros pixels.
	"normal": Vector2i(640, 360),   # ~20 x 11 cases : comme les vieux Pokémon.
	"large": Vector2i(960, 540),    # ~30 x 17 cases : on voit loin, persos plus petits.
}

# Les 4 tailles du texte (dialogues surtout) : chaque taille de police est multipliée par ce nombre.
# « Petit » = l'ancienne taille (jugée trop petite à côté des jeux du genre) ; « Normal » est 25 % plus grand.
const TAILLES_TEXTE := ["petit", "normal", "grand", "tres_grand"]   # Dans l'ordre (le panneau « Taille du texte » du village d'essai passe à la suivante).
const NOMS_TAILLES_TEXTE := {"petit": "Petit", "normal": "Normal", "grand": "Grand", "tres_grand": "Très grand"}
const FACTEURS_TEXTE := {"petit": 1.0, "normal": 1.25, "grand": 1.5, "tres_grand": 1.8}

var zoom := "normal"          # Le zoom choisi.
var taille_texte := "normal"  # La taille du texte choisie.
var echelle_forcee := 0.0     # Utilisé SEULEMENT par les tests (qui tournent sans fenêtre) : simule un écran.
var plein_ecran := false      # Vrai = le jeu prend tout l'écran.
const JAUGES_ENDURANCE := ["rond", "barre"]   # Où voir l'endurance : un rond près du héros, ou une barre sous les cœurs (décision du 08/12).
var jauge_endurance := "rond" # Le choix du joueur (réglage).
const BUS_SON := ["Musique", "Ambiance", "Effets", "Voix"]   # Les 4 volumes du son (un bus audio chacun, voir sons.gd).
var volumes := {"Musique": 0.8, "Ambiance": 0.8, "Effets": 0.8, "Voix": 0.8}   # Leur volume, de 0 (muet) à 1 (plein).


# Appelée au lancement : on relit les réglages enregistrés, puis on les applique.
func _ready() -> void:
	var fichier := ConfigFile.new()                          # Un fichier de réglages (format simple "clé = valeur").
	if fichier.load(FICHIER) == OK:                          # S'il existe déjà :
		zoom = fichier.get_value("ecran", "zoom", zoom)      #   on relit le zoom,
		plein_ecran = fichier.get_value("ecran", "plein_ecran", plein_ecran)  # et le plein écran,
		taille_texte = fichier.get_value("interface", "taille_texte", taille_texte)   # et la taille du texte.
		for nom_bus in BUS_SON:                              # Les volumes du son, un par un.
			volumes[nom_bus] = clampf(float(fichier.get_value("son", nom_bus, volumes[nom_bus])), 0.0, 1.0)
		jauge_endurance = fichier.get_value("interface", "jauge_endurance", jauge_endurance)   # Et la jauge d'endurance.
		if not jauge_endurance in JAUGES_ENDURANCE:          # (Valeur inconnue : le rond.)
			jauge_endurance = "rond"
		if not taille_texte in TAILLES_TEXTE:                # (Valeur inconnue : taille normale.)
			taille_texte = "normal"
	appliquer()


# Applique les réglages à la fenêtre du jeu.
func appliquer() -> void:
	get_window().content_scale_size = ZOOMS.get(zoom, ZOOMS["normal"])   # Taille de l'image du jeu.
	get_window().mode = Window.MODE_FULLSCREEN if plein_ecran else Window.MODE_WINDOWED
	zoom_change.emit()                                       # On prévient ceux que ça intéresse.


# Combien de pixels de l'écran pour un pixel du jeu (ex : 4 sur un écran 2560 px en zoom normal).
func echelle() -> float:
	if echelle_forcee > 0.0:
		return echelle_forcee
	var base := get_window().content_scale_size
	return maxf(1.0, floorf(minf(float(get_window().size.x) / base.x, float(get_window().size.y) / base.y)))


# Change le zoom ("proche", "normal" ou "large"), l'applique et l'enregistre.
func changer_zoom(nouveau: String) -> void:
	zoom = nouveau
	appliquer()
	enregistrer()


# Change la façon de voir l'endurance ("rond" ou "barre"), prévient le jeu et l'enregistre.
func changer_jauge_endurance(nouvelle: String) -> void:
	if not nouvelle in JAUGES_ENDURANCE:                     # (Valeur inconnue : on ne change rien.)
		return
	jauge_endurance = nouvelle
	jauge_endurance_changee.emit()                           # La jauge se montre au nouvel endroit.
	enregistrer()


# Écrit les réglages dans le fichier.
func enregistrer() -> void:
	var fichier := ConfigFile.new()
	fichier.set_value("ecran", "zoom", zoom)
	fichier.set_value("ecran", "plein_ecran", plein_ecran)
	fichier.set_value("interface", "taille_texte", taille_texte)
	fichier.set_value("interface", "jauge_endurance", jauge_endurance)
	for nom_bus in BUS_SON:                                  # Les volumes du son.
		fichier.set_value("son", nom_bus, volumes[nom_bus])
	fichier.save(FICHIER)


# ---------------------------------------------------------------- RÈGLE D'ÉCHELLE DE L'INTERFACE
# Demande du 2026-12-05 : « veille à tenir la cohérence des tailles dans le jeu ».
# Règle commune : TOUT ce qui est interface (textes, cœurs, pièces, cadres) est prévu en taille « petit »,
# puis multiplié par le MÊME facteur (le réglage « taille du texte »). Le zoom, lui, agrandit déjà toute
# l'image du jeu (interface comprise) de la même façon : les rapports de taille restent donc les mêmes.
const HAUTEUR_ICONES := 11.0  # La hauteur des cœurs et des pièces en « petit » (≈ la hauteur du texte de l'étiquette « [E] Parler »).


# Le facteur de taille de l'interface (1 en « petit », 1,25 en « normal »...).
func facteur_interface() -> float:
	return FACTEURS_TEXTE.get(taille_texte, 1.25)


# Une taille d'interface (en pixels du jeu) prévue en "taille_de_base" (en « petit »), pour le réglage actuel.
func taille_interface(taille_de_base: float) -> float:
	return taille_de_base * facteur_interface()


# Arrondit une longueur au pixel de l'ÉCRAN le plus proche (sinon les petits carrés d'un dessin pixel
# n'auraient pas tous la même largeur à l'écran). Jamais moins d'un pixel d'écran.
# "vers_le_haut" : on arrondit au pixel d'écran du DESSUS (pour ne jamais être plus petit que prévu).
func pixel_net(longueur: float, vers_le_haut := false) -> float:
	var e := echelle()                                       # Pixels d'écran par pixel du jeu.
	var pixels := ceilf(longueur * e - 0.01) if vers_le_haut else roundf(longueur * e)
	return maxf(1.0, pixels) / e


# La taille de police à utiliser pour un texte prévu en "taille_de_base" (en taille « petit »).
# Ex : un dialogue prévu en 12 → 15 en « normal », 18 en « grand », 22 en « très grand ».
func police(taille_de_base: int) -> int:
	return roundi(taille_interface(taille_de_base))


# Change la taille du texte ("petit", "normal", "grand" ou "tres_grand"), prévient tout le jeu et l'enregistre.
func changer_taille_texte(nouvelle: String) -> void:
	taille_texte = nouvelle if nouvelle in TAILLES_TEXTE else "normal"
	taille_texte_changee.emit()
	enregistrer()


# Passe à la taille de texte suivante (après « très grand » : on revient à « petit »).
func taille_texte_suivante() -> void:
	var i := TAILLES_TEXTE.find(taille_texte)
	changer_taille_texte(TAILLES_TEXTE[(i + 1) % TAILLES_TEXTE.size()])


# Change un volume ("Musique", "Ambiance", "Effets" ou "Voix") : de 0 (muet) à 1 (plein). Appliqué et enregistré.
func changer_volume(nom_bus: String, valeur: float) -> void:
	if not nom_bus in BUS_SON:                               # Bus inconnu : rien.
		return
	volumes[nom_bus] = clampf(snappedf(valeur, 0.1), 0.0, 1.0)   # Arrondi à 10 % près, entre 0 et 1.
	volume_change.emit()                                     # Le gestionnaire audio règle le bus.
	enregistrer()                                            # Gardé pour la prochaine fois.
