# reglages.gd : les réglages du joueur (zoom de l'image, plein écran...), gardés d'une partie à l'autre.
# C'est un "autoload" : Godot le crée au lancement, et tout le jeu peut l'appeler avec "Reglages.".

extends Node  # Un simple nœud, sans image.

signal zoom_change  # Envoyé quand le zoom change (la caméra et l'interface s'adaptent).
signal taille_texte_changee  # Envoyé quand la taille du texte change (dialogues, bandeau, étiquettes s'adaptent).
signal volume_change  # Envoyé quand un volume change (le gestionnaire audio Sons règle ses bus).
signal jauge_endurance_changee  # Envoyé quand on choisit une autre façon de voir l'endurance (rond / barre).
signal affichage_change         # Envoyé quand un réglage d'affichage à l'écran change (auto / toujours).
signal montrer_casque_change    # Envoyé quand on choisit de montrer ou cacher le casque du héros.

const FICHIER := "user://reglages.cfg"  # Où on enregistre les réglages (dossier du joueur, géré par Godot).

# La taille de référence de l'INTERFACE (menus, dialogues, HUD) : la même pour tous les zooms (22/12).
# Avant, le zoom changeait aussi la taille des menus : en « très proche », ils sortaient de l'écran.
const BASE_INTERFACE := Vector2i(640, 360)

# Les 6 zooms possibles : ce que la CAMÉRA montre de la carte (en pixels du jeu). Ils ne changent plus les menus.
# Plus l'image est petite, plus les pixels sont gros (on voit moins de cases autour du héros).
const ZOOMS := {
	"tres_proche": Vector2i(427, 240),   # ~13 x 7 cases : très gros pixels.
	"proche": Vector2i(480, 270),        # ~15 x 8 cases : gros pixels (défaut d'un nouveau joueur).
	"normal": Vector2i(640, 360),        # ~20 x 11 cases : comme les vieux Pokémon.
	"large": Vector2i(800, 450),         # ~25 x 14 cases : vue un peu plus large.
	"tres_large": Vector2i(960, 540),    # ~30 x 17 cases : on voit loin, persos plus petits.
	"immense": Vector2i(1280, 720),      # ~40 x 22 cases : vue maximale.
}

# Les 4 tailles du texte (dialogues surtout) : chaque taille de police est multipliée par ce nombre.
# « Petit » = l'ancienne taille (jugée trop petite à côté des jeux du genre) ; « Normal » est 25 % plus grand.
const TAILLES_TEXTE := ["petit", "normal", "grand", "tres_grand"]   # Dans l'ordre (le panneau « Taille du texte » du village d'essai passe à la suivante).
const NOMS_TAILLES_TEXTE := {"petit": "Petit", "normal": "Normal", "grand": "Grand", "tres_grand": "Très grand"}
const FACTEURS_TEXTE := {"petit": 1.0, "normal": 1.25, "grand": 1.5, "tres_grand": 1.8}   # Pour les DIALOGUES.
# Les MENUS (et le combat, l'écran de marche) ont leur propre réglage (Issouf, 23/12) : mêmes noms, mais ils grossissent moins,
# car un menu plein de cases déborde vite de l'écran alors qu'une boîte de dialogue a toute la largeur.
const FACTEURS_MENUS := {"petit": 1.0, "normal": 1.25, "grand": 1.4, "tres_grand": 1.6}

var zoom := "proche"          # Le zoom choisi ("proche" par défaut pour un nouveau joueur).
var taille_texte := "normal"  # La taille du texte des DIALOGUES.
var taille_menus := "normal"  # La taille du texte des MENUS et de tout le reste de l'interface.
var echelle_forcee := 0.0     # Utilisé SEULEMENT par les tests (qui tournent sans fenêtre) : simule un écran.
var plein_ecran := false      # Vrai = le jeu prend tout l'écran.
const JAUGES_ENDURANCE := ["rond", "barre"]   # Où voir l'endurance : un rond près du héros, ou une barre sous les cœurs (décision du 08/12).
var jauge_endurance := "rond" # Le choix du joueur (réglage).
var montrer_casque := true    # Vrai = le casque équipé se voit sur le héros (oui par défaut).
const AFFICHAGES_POSSIBLES := ["auto", "toujours"]   # Les 2 façons d'afficher un élément à l'écran : discret (auto) ou permanent (toujours).
const ELEMENTS_AFFICHAGE := ["vie", "pieces", "acces_rapide", "taches", "arme"]   # Les éléments réglables de l'écran de marche (« arme » : auto = cachée en marchant).
var affichage := {"vie": "auto", "pieces": "auto", "acces_rapide": "auto", "taches": "toujours", "arme": "toujours"}   # Le mode choisi pour chaque élément.
const BUS_SON := ["Musique", "Ambiance", "Effets", "Voix"]   # Les 4 volumes du son (un bus audio chacun, voir sons.gd).
var volumes := {"Musique": 0.8, "Ambiance": 0.8, "Effets": 0.8, "Voix": 0.8}   # Leur volume, de 0 (muet) à 1 (plein).


# Appelée au lancement : on relit les réglages enregistrés, puis on les applique.
func _ready() -> void:
	var fichier := ConfigFile.new()                          # Un fichier de réglages (format simple "clé = valeur").
	if fichier.load(FICHIER) == OK:                          # S'il existe déjà :
		zoom = fichier.get_value("ecran", "zoom", zoom)      #   on relit le zoom,
		plein_ecran = fichier.get_value("ecran", "plein_ecran", plein_ecran)  # et le plein écran,
		taille_texte = fichier.get_value("interface", "taille_texte", taille_texte)   # et la taille du texte.
		taille_menus = fichier.get_value("interface", "taille_menus", taille_menus)   # Et celle des menus (absente avant le 23/12 : normale).
		for nom_bus in BUS_SON:                              # Les volumes du son, un par un.
			volumes[nom_bus] = clampf(float(fichier.get_value("son", nom_bus, volumes[nom_bus])), 0.0, 1.0)
		jauge_endurance = fichier.get_value("interface", "jauge_endurance", jauge_endurance)   # Et la jauge d'endurance.
		montrer_casque = bool(fichier.get_value("interface", "montrer_casque", montrer_casque))   # Et le casque visible ou caché.
		if not jauge_endurance in JAUGES_ENDURANCE:          # (Valeur inconnue : le rond.)
			jauge_endurance = "rond"
		for quoi in ELEMENTS_AFFICHAGE:                      # Les réglages d'affichage à l'écran, un par un.
			var val: String = str(fichier.get_value("interface", "affichage_" + quoi, affichage[quoi]))
			if val in AFFICHAGES_POSSIBLES:                  # (Valeur inconnue : on garde le choix par défaut.)
				affichage[quoi] = val
		if not ZOOMS.has(zoom):                              # (Valeur inconnue : zoom proche par défaut.)
			zoom = "proche"
		if not taille_texte in TAILLES_TEXTE:                # (Valeur inconnue : taille normale.)
			taille_texte = "normal"
		if not taille_menus in TAILLES_TEXTE:                # (Pareil pour les menus.)
			taille_menus = "normal"
	elif DisplayServer.get_name() != "headless":             # Tout premier lancement (pas de réglages) :
		var ecran := get_window().current_screen             #   l'écran du jeu,
		plein_ecran = mieux_en_plein_ecran(BASE_INTERFACE, DisplayServer.screen_get_size(ecran), DisplayServer.screen_get_usable_rect(ecran).size)   # plein écran s'il donne une plus grande image.
	get_window().size_changed.connect(_sur_taille_fenetre_changee)   # Recalcule l'image si la fenêtre change de taille.
	appliquer()


# Choisit le mode suivant si le plein écran demandé n'a pas été accepté par le système.
# Retourne MODE_EXCLUSIVE_FULLSCREEN après MODE_FULLSCREEN, puis MODE_WINDOWED (sans bordure) en dernier recours.
static func mode_plein_ecran_suivant(mode_tente: Window.Mode, mode_obtenu: Window.Mode) -> Window.Mode:
	if mode_obtenu == Window.MODE_FULLSCREEN or mode_obtenu == Window.MODE_EXCLUSIVE_FULLSCREEN:
		return mode_obtenu                                   # Déjà en plein écran : rien d'autre à tenter.
	if mode_tente == Window.MODE_FULLSCREEN:                 # Si le plein écran simple a échoué :
		return Window.MODE_EXCLUSIVE_FULLSCREEN              #   on tente le plein écran exclusif.
	return Window.MODE_WINDOWED                              # Sinon, dernier recours : fenêtre sans bordure.


# Calcule le facteur entier d'agrandissement pour qu'aucune bande noire n'apparaisse.
static func facteur_image(base: Vector2i, fenetre: Vector2i) -> int:
	var ideal := minf(float(fenetre.x) / float(base.x), float(fenetre.y) / float(base.y))   # Facteur idéal en décimal.
	var bas := maxi(1, int(floorf(ideal)))                   # Entier inférieur (au moins 1).
	var haut := bas + 1                                      # Entier supérieur candidat.
	var min_vue := Vector2(mini(base.x, 640), mini(base.y, 360))   # Place minimale voulue.
	if base != BASE_INTERFACE:                               # Un zoom de la CAMÉRA peut montrer 6 % de moins ;
		min_vue *= 0.94                                      #   les menus, jamais : ils sont dessinés pour 640 × 360 (23/12, ils débordaient).
	var vue_haut := Vector2(fenetre.x / haut, fenetre.y / haut)   # Vue réelle obtenue avec l'entier supérieur.
	if ideal - float(bas) > 0.5 and vue_haut.x >= min_vue.x and vue_haut.y >= min_vue.y:   # Plus près du haut et assez de place :
		return haut                                          #   on prend l'entier supérieur.
	return bas                                               # Sinon on garde l'entier inférieur.


# Calcule la taille d'image logique (content_scale_size) arrondie vers le bas pour remplir la fenêtre.
static func taille_image(base: Vector2i, fenetre: Vector2i) -> Vector2i:
	if fenetre.x < base.x or fenetre.y < base.y:             # Fenêtre plus petite que la base (ex. tests headless 64×64) :
		return base                                          #   on garde la taille logique prévue pour ne pas écraser l'interface.
	var facteur := facteur_image(base, fenetre)              # Facteur entier choisi pour cette fenêtre.
	return Vector2i(maxi(1, fenetre.x / facteur), maxi(1, fenetre.y / facteur))   # Arrondi vers le bas (jamais 0).


# Met à jour content_scale_size d'après la taille réelle de la fenêtre, sans rien faire si déjà bon.
func _appliquer_taille_image(fenetre: Window, base: Vector2i) -> bool:
	if fenetre.size.x <= 0 or fenetre.size.y <= 0:           # Fenêtre pas encore dimensionnée :
		return false                                         #   on attend une taille valide.
	var cible := taille_image(base, fenetre.size)            # Taille d'image adaptée à la fenêtre.
	if fenetre.content_scale_size == cible:                  # Déjà la bonne valeur :
		return false                                         #   ne rien faire (évite toute boucle).
	fenetre.content_scale_size = cible                       # Applique la nouvelle taille d'image.
	return true                                              # Indique que la valeur a changé.


# Recalcule la taille d'image quand la fenêtre change de taille.
func _sur_taille_fenetre_changee() -> void:
	var fenetre := get_window()                              # La fenêtre principale du jeu.
	if _appliquer_taille_image(fenetre, BASE_INTERFACE):     # Met à jour seulement si la valeur change.
		zoom_change.emit()                                   # Prévient la caméra et l'interface.


# Applique les réglages à la fenêtre du jeu.
func appliquer() -> void:
	var fenetre := get_window()                              # La fenêtre principale du jeu.
	var base := BASE_INTERFACE                               # L'image a toujours la taille de l'interface (le zoom est celui de la caméra).
	if not fenetre.is_node_ready():                          # Si la fenêtre n'est pas encore prête (ex. au démarrage) :
		_appliquer_taille_image(fenetre, base)               #   met déjà une taille adaptée à la fenêtre actuelle.
		appliquer.call_deferred()                            #   on reporte le changement de mode après l'ouverture.
		zoom_change.emit()                                   #   On prévient déjà pour la taille d'image.
		return                                               #   On attend l'appel différé.
	var mode_demande := Window.MODE_FULLSCREEN if plein_ecran else Window.MODE_WINDOWED   # Mode souhaité.
	fenetre.borderless = false                               # On enlève le mode sans bordure avant d'appliquer.
	fenetre.mode = mode_demande                              # On demande le mode choisi.
	if plein_ecran:                                          # En plein écran, on vérifie que le système a suivi.
		var suivant := mode_plein_ecran_suivant(mode_demande, fenetre.mode)   # Mode de secours si refusé.
		if suivant == Window.MODE_EXCLUSIVE_FULLSCREEN:      # Premier secours : plein écran exclusif.
			fenetre.mode = Window.MODE_EXCLUSIVE_FULLSCREEN  #   On essaie le mode exclusif.
			suivant = mode_plein_ecran_suivant(Window.MODE_EXCLUSIVE_FULLSCREEN, fenetre.mode)   # Vérifie encore.
		if suivant == Window.MODE_WINDOWED:                  # Dernier recours : fenêtre sans bordure.
			fenetre.mode = Window.MODE_WINDOWED              #   On reste en mode fenêtre,
			fenetre.borderless = true                        #   sans barre de titre ni bordures,
			fenetre.position = DisplayServer.screen_get_position(fenetre.current_screen)   #   placée au coin de SON écran (il peut y en avoir deux),
			fenetre.size = DisplayServer.screen_get_size(fenetre.current_screen)   #   étendue à tout l'écran.
	else:                                                    # En mode fenêtré :
		ajuster_fenetre()                                    #   la plus grande taille nette qui tient dans l'écran.
	_appliquer_taille_image(fenetre, base)                   # Calcule content_scale_size APRÈS le changement de mode.
	print("Écran : serveur=%s, demandé=%s, obtenu=%s, sans_bordure=%s" % [DisplayServer.get_name(), mode_demande, fenetre.mode, fenetre.borderless])   # Trace pour le débogage.
	zoom_change.emit()                                       # On prévient ceux que ça intéresse.


# La place gardée autour de la fenêtre : sa barre de titre (en haut) et un peu d'air (en pixels de l'écran).
const MARGE_FENETRE := Vector2i(16, 64)


# La fenêtre du jeu (10/12, vu sur la machine virtuelle d'un testeur) : une fenêtre trop grande pour l'écran
# était rétrécie par le système, et l'image (agrandie seulement 2×, 3×... pour garder les pixels nets)
# restait petite au milieu du noir. On prend donc la plus grande taille nette qui tient dans l'écran.
func ajuster_fenetre() -> void:
	if DisplayServer.get_name() == "headless" or get_window().mode != Window.MODE_WINDOWED:   # Tests, plein écran ou agrandie : rien.
		return
	var ecran := DisplayServer.screen_get_usable_rect(get_window().current_screen)   # La place libre de l'écran (sans la barre des tâches).
	var taille := taille_fenetre_ideale(BASE_INTERFACE, ecran.size)   # La meilleure taille (la même pour tous les zooms).
	if get_window().size == taille:                          # Déjà la bonne : on ne touche à rien.
		return
	get_window().size = taille                               # Nouvelle taille,
	get_window().position = ecran.position + (ecran.size - taille) / 2   # centrée dans l'écran.


# Vrai si le plein écran montre l'image plus grande (2× au lieu de 1×...) qu'une fenêtre qui tient dans l'écran.
# Ex. : écran 1920 × 1080 → fenêtre 2×, plein écran 3× : plein écran. Choisi au tout premier lancement seulement.
static func mieux_en_plein_ecran(image: Vector2i, ecran: Vector2i, place: Vector2i) -> bool:
	var fois_plein := mini(ecran.x / image.x, ecran.y / image.y)   # L'agrandissement en plein écran.
	var fois_fenetre := taille_fenetre_ideale(image, place).x / image.x   # Celui de la meilleure fenêtre.
	return fois_plein > fois_fenetre


# La plus grande taille de fenêtre « image × N » (N entier, au moins 1) qui tient dans "place", marges comprises.
# Ex. : image 640 × 360 et écran libre 1600 × 860 → 2 × → fenêtre 1280 × 720.
static func taille_fenetre_ideale(image: Vector2i, place: Vector2i) -> Vector2i:
	var libre := place - MARGE_FENETRE                       # La place sans la barre de titre ni l'air autour.
	var fois := maxi(1, mini(libre.x / image.x, libre.y / image.y))   # Combien de fois l'image entière tient.
	return image * fois                                      # La fenêtre fait exactement N fois l'image : aucune bande noire.


# Le zoom à donner à la caméra de la carte (1 = la carte a la même échelle que les menus).
# Les deux échelles sont des nombres entiers de pixels d'écran : les pixels de la carte restent donc nets.
func facteur_camera() -> float:
	var fenetre_noeud := get_window() if is_inside_tree() else null   # La fenêtre (nulle si hors de l'arbre).
	if fenetre_noeud == null:                                         # Pas de fenêtre : zoom 1 par défaut.
		return 1.0
	var fenetre := fenetre_noeud.size                                 # La vraie taille de la fenêtre.
	if fenetre.x < BASE_INTERFACE.x or fenetre.y < BASE_INTERFACE.y:   # Fenêtre minuscule (tests sans écran) :
		return 1.0                                           #   pas de zoom.
	var base: Vector2i = ZOOMS.get(zoom, ZOOMS["proche"])    # Ce que le zoom choisi doit montrer.
	return float(facteur_image(base, fenetre)) / float(facteur_image(BASE_INTERFACE, fenetre))


# Combien de pixels de l'écran pour un pixel de la CARTE (ex : 4 sur un écran 2560 px en zoom normal).
func echelle() -> float:
	if echelle_forcee > 0.0:
		return echelle_forcee
	return echelle_interface() * facteur_camera()


# Combien de pixels de l'écran pour un pixel de l'INTERFACE (ne dépend pas du zoom).
func echelle_interface() -> float:
	if echelle_forcee > 0.0:
		return echelle_forcee
	var base := get_window().content_scale_size
	return maxf(1.0, floorf(minf(float(get_window().size.x) / base.x, float(get_window().size.y) / base.y)))


# Le cran de zoom suivant (pas = 1, plus large) ou précédent (pas = -1) dans "ordre", qui CHANGE vraiment l'image.
# Sur certains écrans, deux crans donnent la même image (ex. « Large » et « Très large » en 2560 × 1600) : on saute le double.
func zoom_voisin(ordre: Array, pas: int) -> String:
	var i := ordre.find(zoom)                                # La place du zoom actuel.
	var taille := get_window().size                          # La fenêtre du jeu.
	for n in ordre.size():                                   # On avance d'un cran à la fois...
		i = posmod(i + pas, ordre.size())
		if facteur_image(ZOOMS[ordre[i]], taille) != facteur_image(ZOOMS[zoom], taille):
			return ordre[i]                                  # ... jusqu'à une image différente.
	return ordre[posmod(ordre.find(zoom) + pas, ordre.size())]   # Tous pareils (écran minuscule) : le simple voisin.


# Change le zoom (une clé de ZOOMS), l'applique et l'enregistre.
func changer_zoom(nouveau: String) -> void:
	if not ZOOMS.has(nouveau):                               # (Zoom inconnu : on ne change rien.)
		return
	zoom = nouveau                                           # Enregistre le nouveau zoom.
	zoom_change.emit()                                       # La caméra s'adapte ; la fenêtre et les menus ne bougent pas.
	enregistrer()                                            # Garde le choix pour la prochaine partie.


# Passe en plein écran (vrai) ou en fenêtre (faux), l'applique et l'enregistre.
func changer_plein_ecran(oui: bool) -> void:
	plein_ecran = oui
	appliquer()                                              # En fenêtre : la fenêtre reprend sa taille nette (ajuster_fenetre).
	enregistrer()


# Change la façon de voir l'endurance ("rond" ou "barre"), prévient le jeu et l'enregistre.
func changer_jauge_endurance(nouvelle: String) -> void:
	if not nouvelle in JAUGES_ENDURANCE:                     # (Valeur inconnue : on ne change rien.)
		return
	jauge_endurance = nouvelle
	jauge_endurance_changee.emit()                           # La jauge se montre au nouvel endroit.
	enregistrer()


# Affiche (vrai) ou cache (faux) le casque porté sur le héros, prévient le jeu et l'enregistre.
func changer_montrer_casque(oui: bool) -> void:
	montrer_casque = oui                                     # Enregistre le nouveau choix.
	montrer_casque_change.emit()                             # Le dessin du héros s'adapte tout de suite.
	enregistrer()                                            # Gardé pour la prochaine partie.


# Change l'affichage d'un élément ("vie", "pieces", "acces_rapide", "taches" ou "arme") en "auto" ou "toujours".
func changer_affichage(quoi: String, valeur: String) -> void:
	if not affichage.has(quoi) or not valeur in AFFICHAGES_POSSIBLES:   # (Élément ou valeur inconnue : rien.)
		return
	affichage[quoi] = valeur                                 # Enregistre le nouveau choix.
	affichage_change.emit()                                  # L'écran de marche s'adapte tout de suite.
	enregistrer()


# Écrit les réglages dans le fichier.
func enregistrer() -> void:
	var fichier := ConfigFile.new()
	fichier.set_value("ecran", "zoom", zoom)
	fichier.set_value("ecran", "plein_ecran", plein_ecran)
	fichier.set_value("interface", "taille_texte", taille_texte)
	fichier.set_value("interface", "taille_menus", taille_menus)   # La taille du texte des menus.
	fichier.set_value("interface", "jauge_endurance", jauge_endurance)
	fichier.set_value("interface", "montrer_casque", montrer_casque)   # Garde le choix d'affichage du casque.
	for quoi in ELEMENTS_AFFICHAGE:                          # Les réglages d'affichage à l'écran.
		fichier.set_value("interface", "affichage_" + quoi, affichage[quoi])
	for nom_bus in BUS_SON:                                  # Les volumes du son.
		fichier.set_value("son", nom_bus, volumes[nom_bus])
	fichier.save(FICHIER)


# ---------------------------------------------------------------- RÈGLE D'ÉCHELLE DE L'INTERFACE
# Demande du 2026-12-05 : « veille à tenir la cohérence des tailles dans le jeu ».
# Règle commune : TOUT ce qui est interface (textes, cœurs, pièces, cadres) est prévu en taille « petit »,
# puis multiplié par le MÊME facteur (le réglage « texte des menus » ; les dialogues ont le leur, 23/12). Le zoom ne change que la carte (22/12).
const HAUTEUR_ICONES := 11.0  # La hauteur des cœurs et des pièces en « petit » (≈ la hauteur du texte de l'étiquette « [E] Parler »).


# Le facteur de taille de l'interface (1 en « petit », 1,25 en « normal »...).
func facteur_interface() -> float:
	return FACTEURS_MENUS.get(taille_menus, 1.25)


# Une taille d'interface (en pixels du jeu) prévue en "taille_de_base" (en « petit »), pour le réglage actuel.
func taille_interface(taille_de_base: float) -> float:
	return taille_de_base * facteur_interface()


# Arrondit une longueur au pixel de l'ÉCRAN le plus proche (sinon les petits carrés d'un dessin pixel
# n'auraient pas tous la même largeur à l'écran). Jamais moins d'un pixel d'écran.
# "vers_le_haut" : on arrondit au pixel d'écran du DESSUS (pour ne jamais être plus petit que prévu).
func pixel_net(longueur: float, vers_le_haut := false) -> float:
	var e := echelle_interface()                             # Pixels d'écran par pixel de l'interface.
	var pixels := ceilf(longueur * e - 0.01) if vers_le_haut else roundf(longueur * e)
	return maxf(1.0, pixels) / e


# La taille de police à utiliser pour un texte prévu en "taille_de_base" (en taille « petit »).
# Ex : un texte prévu en 10 → 13 en « normal », 14 en « grand », 16 en « très grand ».
func police(taille_de_base: int) -> int:
	return roundi(taille_interface(taille_de_base))


# Pareil pour la boîte de DIALOGUE seulement (elle suit son propre réglage, « texte des dialogues »).
func taille_dialogue(taille_de_base: float) -> float:
	return taille_de_base * FACTEURS_TEXTE.get(taille_texte, 1.25)


# La police d'un dialogue. Ex : prévu en 12 → 15 en « normal », 18 en « grand », 22 en « très grand ».
func police_dialogue(taille_de_base: int) -> int:
	return roundi(taille_dialogue(taille_de_base))


# Change la taille du texte des dialogues ("petit", "normal", "grand" ou "tres_grand"), prévient tout le jeu et l'enregistre.
func changer_taille_texte(nouvelle: String) -> void:
	taille_texte = nouvelle if nouvelle in TAILLES_TEXTE else "normal"
	taille_texte_changee.emit()
	enregistrer()


# Change la taille du texte des menus (mêmes noms), prévient tout le jeu et l'enregistre.
func changer_taille_menus(nouvelle: String) -> void:
	taille_menus = nouvelle if nouvelle in TAILLES_TEXTE else "normal"
	taille_texte_changee.emit()                              # Le même signal : chaque écran relit ses tailles.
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
