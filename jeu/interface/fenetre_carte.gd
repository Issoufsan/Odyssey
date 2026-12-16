# fenetre_carte.gd : LA CARTE DU MONDE (touche M, et 4e onglet du grand menu), un parchemin dessiné à la main (choix A du 10/12).
# Seuls les lieux découverts sont dessinés (voir jeu/systemes/decouvertes.gd). Le jeu est en pause pendant qu'elle est ouverte.

class_name FenetreCarte   # Utilisable partout sous le nom « FenetreCarte ».
extends CanvasLayer       # Une couche d'interface, au-dessus du jeu.

signal ferme              # Envoyé quand elle se ferme.

const PARCHEMIN_CENTRE := Color("e8d5a8")   # Couleur crème au centre du parchemin.
const PARCHEMIN_BORD := Color("b8965c")     # Couleur plus sombre aux bords du parchemin.
const ENCRE := Color("4a3520")              # Couleur de l'encre pour les traits et les noms.
const RIVIERE := Color("5b8fb9")            # Couleur bleue de la rivière.
const ARBRES := Color("4a7a3a")             # Couleur verte des arbres.
const TOITS := Color("a8452e")              # Couleur rouge-tuile des toits des maisons.
const BLE := Color("d9b04a")                # Couleur dorée du blé dans les champs.
const GRAINE_HASARD := 4219                 # Graine fixe : le dessin du parchemin ne bouge jamais.

var cadre: PanelContainer          # La fenêtre.
var dessin: Control                # Le parchemin dessiné par _draw().
var plaque: PanelContainer         # La petite plaque en bas au centre.
var lieu_choisi := ""              # L'identifiant du lieu actuellement sélectionné.
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?
var _temps := 0.0                  # Temps écoulé pour faire battre le repère du héros.
var _label_nom: Label              # Nom du lieu dans la plaque.
var _label_quetes: Label           # Nombre de quêtes terminées dans la plaque.
var _label_ici: Label              # Mention « Tu es ici » dans la plaque.
var _label_note: Label             # Texte discret en bas à droite.
var _label_touches: Label          # Rappel des touches tout en bas.


# Ouvre la carte (une seule à la fois).
static func ouvrir(parent: Node) -> FenetreCarte:
	for deja in parent.get_tree().get_nodes_in_group("fenetre_carte"):   # Si la carte est déjà ouverte...
		return deja                                                      # ... on la réutilise.
	var f := FenetreCarte.new()                                          # Crée la nouvelle fenêtre.
	parent.add_child(f)                                                  # L'ajoute au parent.
	if not GrandMenu.changement:                                         # Pas de bruit de livre en changeant d'onglet.
		Sons.jouer_effet("livre_ouvrir")                                 # Joue le son d'ouverture.
	return f                                                             # Renvoie la fenêtre ouverte.


func _ready() -> void:
	add_to_group("fenetre_carte")                                        # Permet de retrouver la fenêtre ouverte.
	layer = 110                                                          # Au-dessus de tout (comme le sac et le journal).
	process_mode = Node.PROCESS_MODE_ALWAYS                              # Elle marche pendant la pause.
	_pause_avant = get_tree().paused                                     # Retient si le jeu était déjà en pause.
	get_tree().paused = true                                             # Met le jeu en pause.
	GrandMenu.ajouter_bande.call_deferred(self, GrandMenu.CARTE)         # La bande d'onglets, en haut.
	var fond := ColorRect.new()                                          # Un voile sombre derrière.
	fond.color = StyleMenu.VOILE                                         # Couleur commune du voile.
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)                    # Couvre tout l'écran.
	add_child(fond)                                                      # Ajoute le voile.
	cadre = PanelContainer.new()                                         # La fenêtre : le cadre commun à tous les menus.
	cadre.add_theme_stylebox_override("panel", StyleMenu.fenetre())      # Style commun de fenêtre.
	add_child(cadre)                                                     # Ajoute le cadre.
	dessin = Control.new()                                               # Zone de dessin du parchemin.
	dessin.clip_contents = true                                          # Coupe tout ce qui dépasserait du cadre.
	dessin.draw.connect(_dessiner_parchemin)                             # Relie la fonction de dessin.
	cadre.add_child(dessin)                                              # Place le parchemin dans le cadre.
	_construire_interfaces()                                             # Crée la plaque, la note et les touches.
	_initialiser_choix()                                                 # Choisit le lieu de départ.
	_actualiser_plaque()                                                 # Met à jour le texte de la plaque.


# Crée les éléments d'interface posés sur le parchemin.
func _construire_interfaces() -> void:
	plaque = PanelContainer.new()                                        # Petite plaque en bas au centre.
	plaque.add_theme_stylebox_override("panel", StyleMenu.carte(true, false, 4.0))   # Style carte commune.
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE                    # Ne bloque pas la souris.
	dessin.add_child(plaque)                                             # Pose la plaque sur le parchemin.
	var boite := VBoxContainer.new()                                     # Empile nom et ligne d'infos.
	boite.add_theme_constant_override("separation", 1)                   # Espacement serré.
	plaque.add_child(boite)                                              # Ajoute la boîte dans la plaque.
	_label_nom = StyleMenu.texte("", 8, StyleMenu.OR)                    # Nom doré du lieu.
	_label_nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER        # Centré dans la plaque.
	boite.add_child(_label_nom)                                          # Ajoute le nom.
	var infos := HBoxContainer.new()                                     # Ligne : quêtes et « Tu es ici ».
	infos.alignment = BoxContainer.ALIGNMENT_CENTER                      # Centrée horizontalement.
	infos.add_theme_constant_override("separation", 8)                   # Espace entre les deux infos.
	boite.add_child(infos)                                               # Ajoute la ligne d'infos.
	_label_quetes = StyleMenu.texte("", 7, StyleMenu.TEXTE_PALE)         # Nombre de quêtes terminées.
	infos.add_child(_label_quetes)                                       # Ajoute le compteur de quêtes.
	_label_ici = StyleMenu.texte("Tu es ici", 7, StyleMenu.VERT)         # Repère du lieu actuel.
	infos.add_child(_label_ici)                                          # Ajoute la mention « Tu es ici ».
	_label_touches = StyleMenu.texte("← → : choisir  ·  M ou Tab : fermer", 7, StyleMenu.TEXTE_PALE)   # Aide des touches, dans la plaque (lisible partout).
	_label_touches.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER    # Centrée en bas.
	boite.add_child(_label_touches)                                      # Sous les infos du lieu.
	_label_note = StyleMenu.texte("Le reste se dessinera quand tu y iras.", 7, Color(ENCRE, 0.7))   # Note discrète.
	_label_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT        # Alignée à droite.
	_label_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART           # Passe à la ligne si très grand texte.
	dessin.add_child(_label_note)                                        # Ajoute la note en bas à droite.
	_figer_taille_plaque()                                               # Fixe la taille pour qu'elle ne bouge jamais.


# Calcule une taille fixe pour la plaque afin que rien ne bouge au changement de lieu.
func _figer_taille_plaque() -> void:
	var police_nom := ThemeDB.fallback_font                              # Police utilisée par les labels.
	var t_nom := Reglages.police(8)                                      # Taille du nom.
	var t_info := Reglages.police(7)                                     # Taille des infos.
	var larg_max := 0.0                                                  # Plus grande largeur de nom possible.
	for id in Decouvertes.LIEUX:                                         # Parcourt tous les lieux connus ou non.
		var nom := str(Decouvertes.LIEUX[id]["nom"])                     # Nom du lieu.
		var w := police_nom.get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, t_nom).x   # Largeur du nom.
		larg_max = maxf(larg_max, w)                                     # Garde le maximum.
	var larg_info := police_nom.get_string_size("Quêtes : 99 / 99  Tu es ici", HORIZONTAL_ALIGNMENT_LEFT, -1, t_info).x   # Largeur max des infos.
	plaque.custom_minimum_size.x = ceilf(maxf(larg_max, larg_info) + 18.0)   # Largeur fixe avec marges.


func _process(delta: float) -> void:
	_temps += delta                                                      # Avance l'horloge du battement.
	var zone := GrandMenu.zone_libre(self)                               # Tout l'écran sous la bande d'onglets.
	cadre.size = (zone.size - Vector2(8, 8)).floor()                     # Taille du cadre avec une marge.
	cadre.position = (zone.position + (zone.size - cadre.size) / 2.0).floor()   # Centre le cadre dans la zone.
	GrandMenu.coller_bande(self, cadre)                                  # Colle la bande d'onglets au cadre.
	_placer_interfaces()                                                 # Positionne plaque, note et touches.
	dessin.queue_redraw()                                                # Redessine pour animer le repère du héros.


# Positionne la plaque, les touches et la note dans le cadre sans déborder.
func _placer_interfaces() -> void:
	var taille := dessin.size                                            # Taille utile du parchemin.
	if taille.x <= 0.0 or taille.y <= 0.0:                               # Pas encore dimensionné.
		return
	plaque.reset_size()                                                  # Met à jour la taille minimale de la plaque.
	var y_plaque := taille.y - plaque.size.y - 8.0                       # Tout en bas du parchemin.
	plaque.position = Vector2(floorf((taille.x - plaque.size.x) / 2.0), floorf(y_plaque))   # Centrée au bas du parchemin.
	var larg_note := maxf(80.0, taille.x - (plaque.position.x + plaque.size.x) - 14.0)   # Place libre à droite de la plaque.
	_label_note.custom_minimum_size.x = larg_note                        # Largeur de retour à la ligne.
	_label_note.size.x = larg_note                                       # Applique la largeur.
	_label_note.reset_size()                                             # Recalcule la hauteur après retour à la ligne.
	_label_note.position = Vector2(floorf(taille.x - _label_note.size.x - 6.0), floorf(taille.y - _label_note.size.y - 10.0))   # En bas à droite.


# Ferme la carte : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():                                             # Déjà retirée de l'arbre.
		return
	get_tree().paused = _pause_avant                                     # Rétablit la pause précédente.
	if not GrandMenu.changement:                                         # Son normal sauf changement d'onglet.
		Sons.jouer_effet("livre_fermer")                                 # Joue le son de fermeture.
	ferme.emit()                                                         # Prévient les écouteurs.
	get_parent().remove_child(self)                                      # Elle quitte l'écran tout de suite...
	queue_free()                                                         # ... et sera détruite.


func _input(event: InputEvent) -> void:
	if not is_inside_tree() or GrandMenu.touche(self, event, GrandMenu.CARTE):   # Tab : fermer ; I, C, J : les autres onglets.
		return
	if event.is_action_pressed("carte") or event.is_action_pressed("annuler") or event.is_action_pressed("menu"):   # M ou Échap : fermer.
		get_viewport().set_input_as_handled()                            # Consomme l'événement.
		fermer()                                                         # Ferme la carte.
		return
	if event.is_action_pressed("gauche") or event.is_action_pressed("haut") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):   # Précédent.
		get_viewport().set_input_as_handled()                            # Consomme l'événement.
		choisir_lieu(-1)                                                 # Passe au lieu connu précédent.
	elif event.is_action_pressed("droite") or event.is_action_pressed("bas") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):   # Suivant.
		get_viewport().set_input_as_handled()                            # Consomme l'événement.
		choisir_lieu(1)                                                  # Passe au lieu connu suivant.


# Renvoie la liste ordonnée des identifiants de lieux découverts (de haut en bas).
func lieux_dessines() -> Array[String]:
	var liste: Array[String] = []                                        # Liste résultat.
	for id in Decouvertes.LIEUX:                                         # Parcourt les lieux définis.
		if Decouvertes.est_connu(id):                                    # Garde uniquement ceux découverts.
			liste.append(id)                                             # Ajoute l'identifiant.
	liste.sort_custom(func(a: String, b: String) -> bool:                # Trie du haut vers le bas, puis gauche à droite.
		var pa: Vector2 = Decouvertes.LIEUX[a]["place"]                  # Position du lieu a.
		var pb: Vector2 = Decouvertes.LIEUX[b]["place"]                  # Position du lieu b.
		return pa.y < pb.y if not is_equal_approx(pa.y, pb.y) else pa.x < pb.x   # Ordre vertical puis horizontal.
	)
	return liste                                                         # Renvoie la liste triée.


# Choisit le lieu de départ à l'ouverture (où est le héros, sinon le premier connu).
func _initialiser_choix() -> void:
	var connus := lieux_dessines()                                       # Liste des lieux découverts.
	if Decouvertes.ici in connus:                                        # Si le lieu du héros est connu...
		lieu_choisi = Decouvertes.ici                                    # ... on le sélectionne.
	elif not connus.is_empty():                                          # Sinon, s'il y a au moins un lieu connu...
		lieu_choisi = connus[0]                                          # ... on prend le premier.


# Déplace la sélection parmi les lieux connus uniquement.
func choisir_lieu(decalage: int) -> void:
	var connus := lieux_dessines()                                       # Seuls les lieux connus sont accessibles.
	if connus.is_empty():                                                # Aucun lieu connu : rien à faire.
		return
	var idx := connus.find(lieu_choisi)                                  # Position actuelle dans la liste.
	if idx == -1:                                                        # Si introuvable...
		idx = 0                                                          # ... repart du début.
	else:
		idx = posmod(idx + decalage, connus.size())                      # Boucle sur les lieux connus.
	if lieu_choisi != connus[idx]:                                       # Si le choix change vraiment...
		lieu_choisi = connus[idx]                                        # ... met à jour le lieu choisi...
		Sons.jouer_effet("menu_deplacer")                                # ... joue un petit son de curseur...
		_actualiser_plaque()                                             # ... met à jour la plaque...
		dessin.queue_redraw()                                            # ... et redessine le cadre doré.


# Met à jour le texte de la plaque du bas pour le lieu choisi.
func _actualiser_plaque() -> void:
	if not Decouvertes.LIEUX.has(lieu_choisi):                           # Aucun lieu choisi.
		_label_nom.text = ""                                             # Efface le nom.
		_label_quetes.text = ""                                          # Efface les quêtes.
		_label_ici.modulate.a = 0.0                                      # Cache sans changer la taille.
		return
	var nom_lieu := str(Decouvertes.LIEUX[lieu_choisi]["nom"])           # Nom du lieu sélectionné.
	_label_nom.text = nom_lieu                                           # Affiche le nom.
	_label_quetes.text = _texte_quetes_lieu(nom_lieu)                    # Affiche « Quêtes : x / y » si présent.
	_label_ici.modulate.a = 1.0 if lieu_choisi == Decouvertes.ici else 0.0   # Montre « Tu es ici » seulement ici.


# Cherche le compteur de quêtes d'un lieu dans Quetes.lieux().
func _texte_quetes_lieu(nom_lieu: String) -> String:
	for d in Quetes.lieux():                                             # Parcourt les lieux connus du journal.
		if str(d.get("nom", "")) == nom_lieu:                            # Si le nom correspond...
			return "Quêtes : %d / %d" % [int(d["terminees"]), int(d["total"])]   # ... formate le texte.
	return ""                                                            # Aucune quête rattachée à ce lieu.


# Calcule la position en pixels d'un lieu sur le parchemin (garde de la place en bas pour la plaque).
func _position_lieu(id: String, taille: Vector2) -> Vector2:
	var p: Vector2 = Decouvertes.LIEUX[id]["place"]                      # Coordonnées relatives (0..1).
	var haut_utile := maxf(80.0, taille.y - 54.0)                        # Réserve le bas pour la plaque et les touches.
	return Vector2(p.x * taille.x, p.y * haut_utile).round()             # Position arrondie au pixel.


# Fonction principale de dessin du parchemin.
func _dessiner_parchemin() -> void:
	var taille := dessin.size                                            # Dimensions du parchemin.
	if taille.x <= 2.0 or taille.y <= 2.0:                               # Trop petit pour dessiner.
		return
	var rng := RandomNumberGenerator.new()                               # Hasard déterministe.
	rng.seed = GRAINE_HASARD                                             # Graine constante : dessin figé.
	_dessiner_fond_parchemin(taille, rng)                                # Dégradé crème, taches et bord irrégulier.
	_dessiner_riviere(taille)                                            # Rivière à gauche de Valcreux.
	_dessiner_routes(taille)                                             # Routes connues et pointillés inconnus.
	for id in lieux_dessines():                                          # Uniquement les lieux découverts.
		_dessiner_lieu(id, taille, rng)                                  # Dessin du lieu, nom et éventuel repère.
	_dessiner_rose_des_vents(Vector2(28.0, taille.y - 26.0))             # Rose des vents en bas à gauche.


# Dessine le dégradé crème du parchemin, quelques taches et un bord irrégulier sombre.
func _dessiner_fond_parchemin(taille: Vector2, rng: RandomNumberGenerator) -> void:
	dessin.draw_rect(Rect2(Vector2.ZERO, taille), PARCHEMIN_BORD)        # Fond de base couleur bord.
	var centre := taille * 0.5                                           # Centre du parchemin.
	var etapes := 20                                                     # Nombre d'anneaux pour un dégradé doux.
	var etirement := Vector2(1.0, taille.y / maxf(1.0, taille.x))        # Étire le cercle en ellipse.
	dessin.draw_set_transform(centre, 0.0, etirement)                    # Applique la transformation elliptique.
	for i in etapes:                                                     # De l'extérieur vers le centre.
		var t := float(i) / float(etapes - 1)                            # Progression de 0 (bord) à 1 (centre).
		var rayon := taille.x * 0.65 * (1.0 - t * 0.92)                  # Rayon décroissant.
		var col := PARCHEMIN_BORD.lerp(PARCHEMIN_CENTRE, t)              # Mélange progressif vers le crème.
		dessin.draw_circle(Vector2.ZERO, rayon, col)                     # Dessine l'ellipse du dégradé.
	dessin.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)            # Rétablit le repère normal.
	for i in 10:                                                         # Dix taches légères fixes.
		var pos := Vector2(rng.randf_range(20.0, taille.x - 20.0), rng.randf_range(16.0, taille.y - 16.0))   # Position fixe.
		var r := rng.randf_range(6.0, 18.0)                              # Rayon fixe.
		dessin.draw_circle(pos, r, Color(PARCHEMIN_BORD, 0.16))          # Tache discrète.
	var pts := PackedVector2Array()                                      # Contour irrégulier du parchemin.
	var marge := 4.0                                                     # Distance du bord.
	var pas := 22.0                                                      # Taille d'un segment de bord.
	var x := marge                                                       # Parcours du bord haut.
	while x < taille.x - marge:
		pts.append(Vector2(x, marge + rng.randf_range(-1.5, 2.0)))       # Point du haut.
		x += pas
	var y := marge                                                       # Parcours du bord droit.
	while y < taille.y - marge:
		pts.append(Vector2(taille.x - marge + rng.randf_range(-2.0, 1.5), y))   # Point de droite.
		y += pas
	x = taille.x - marge                                                 # Parcours du bord bas.
	while x > marge:
		pts.append(Vector2(x, taille.y - marge + rng.randf_range(-2.0, 1.5)))   # Point du bas.
		x -= pas
	y = taille.y - marge                                                 # Parcours du bord gauche.
	while y > marge:
		pts.append(Vector2(marge + rng.randf_range(-1.5, 2.0), y))       # Point de gauche.
		y -= pas
	pts.append(pts[0])                                                   # Referme la boucle.
	dessin.draw_polyline(pts, PARCHEMIN_BORD.darkened(0.28), 2.0, true)  # Trait irrégulier plus sombre.


# Dessine la rivière sinueuse du haut au bas à gauche de Valcreux.
func _dessiner_riviere(taille: Vector2) -> void:
	var pts := PackedVector2Array()                                      # Points de la rivière.
	var segments := 28                                                   # Nombre de tronçons.
	var x_base := taille.x * 0.435                                       # Position à gauche de Valcreux (x = 0.5).
	for i in segments + 1:                                               # Du haut (0) au bas (1).
		var t := float(i) / float(segments)                              # Hauteur relative.
		var onde := sin(t * TAU * 1.4 + 0.5) * 8.0 + cos(t * TAU * 0.7) * 4.0   # Ondulation douce.
		pts.append(Vector2(x_base + onde, t * taille.y))                 # Ajoute le point de la courbe.
	dessin.draw_polyline(pts, RIVIERE, 8.0, true)                        # Trait bleu (12 * 2/3 = 8 px).


# Dessine les routes entre lieux connus, et un court pointillé vers chaque voisin inconnu.
func _dessiner_routes(taille: Vector2) -> void:
	var brun := ENCRE.lightened(0.25)                                    # Brun des routes.
	for id in Decouvertes.LIEUX:                                         # Parcourt tous les lieux.
		if not Decouvertes.est_connu(id):                                # Ignore les départs inconnus.
			continue
		var p1 := _position_lieu(id, taille)                             # Position du lieu connu.
		for voisin in Decouvertes.LIEUX[id]["routes"]:                   # Parcourt ses voisins.
			if not Decouvertes.LIEUX.has(voisin):                        # Sécurité si voisin absent.
				continue
			var p2 := _position_lieu(voisin, taille)                     # Position du voisin.
			if Decouvertes.est_connu(voisin):                            # Deux lieux connus : route pleine.
				if id < voisin:                                          # Ne dessine chaque route qu'une seule fois.
					dessin.draw_line(p1, p2, brun, 3.5, true)            # Trait brun continu (5 * 2/3 ≈ 3.5).
			else:                                                        # Voisin inconnu : court trait en pointillés.
				var dir := (p2 - p1).normalized()                        # Direction vers le lieu inconnu.
				var dist := minf(110.0, p1.distance_to(p2) * 0.5)        # Court tronçon qui se perd.
				_dessiner_pointilles(p1, p1 + dir * dist, brun, 3.5)     # Pointillés bruns.


# Dessine une ligne en pointillés entre deux points.
func _dessiner_pointilles(depart: Vector2, fin: Vector2, couleur: Color, epaisseur: float) -> void:
	var longueur := depart.distance_to(fin)                              # Longueur totale.
	if longueur <= 1.0:                                                  # Trop court.
		return
	var dir := (fin - depart) / longueur                                 # Vecteur unitaire.
	var tiret := 6.0                                                     # Longueur d'un tiret (~10 * 2/3).
	var trou := 6.0                                                      # Espace entre deux tirets.
	var d := 8.0                                                         # Démarre un peu après le centre du lieu.
	while d < longueur:
		var fin_tiret := minf(d + tiret, longueur)                       # Fin du tiret courant.
		dessin.draw_line(depart + dir * d, depart + dir * fin_tiret, couleur, epaisseur, true)   # Trace le tiret.
		d += tiret + trou                                                # Passe au tiret suivant.


# Dessine un lieu découvert : son icône, son nom à côté, son cadre doré si choisi, et le repère du héros.
func _dessiner_lieu(id: String, taille: Vector2, rng: RandomNumberGenerator) -> void:
	var pos := _position_lieu(id, taille)                                # Position sur le parchemin.
	var icone := str(Decouvertes.LIEUX[id].get("icone", "village"))      # Type de dessin du lieu.
	match icone:                                                         # Choisit le dessin adapté.
		"village":
			_dessiner_valcreux(pos)                                      # Trois maisons.
		"foret":
			_dessiner_lisiere(pos)                                       # Groupe d'arbres.
		"champs":
			_dessiner_champs(pos, rng)                                   # Champ de blé et moulin.
		_:
			dessin.draw_circle(pos, 7.0, TOITS)                          # Secours si nouveau type.
	var police := ThemeDB.fallback_font                                  # Police du jeu.
	var t_police := Reglages.police(8)                                   # Taille texte courant (8).
	var nom := str(Decouvertes.LIEUX[id]["nom"])                         # Nom du lieu.
	var pos_nom := pos + Vector2(24.0, -6.0)                  # À droite, au-dessus de la route, à l'encre.
	dessin.draw_string(police, pos_nom, nom, HORIZONTAL_ALIGNMENT_LEFT, -1, t_police, ENCRE)   # Écrit le nom à l'encre.
	if id == lieu_choisi:                                                # Lieu actuellement sélectionné : cadre doré.
		var boite_cadre := Rect2(pos - Vector2(22.0, 18.0), Vector2(44.0, 36.0))   # Cadre autour de l'icône.
		dessin.draw_rect(boite_cadre, StyleMenu.OR_VIF, false, 2.0)      # Contour doré net.
	if id == Decouvertes.ici:                                            # Lieu où se trouve le héros.
		_dessiner_repere_heros(pos + Vector2(-14.0, 0.0))                # Repère rond rouge et blanc qui bat.


# Dessine une petite maison à la position donnée (échelle 2/3 de la maquette).
func _dessiner_maison(pos: Vector2) -> void:
	var mur := PARCHEMIN_CENTRE.darkened(0.15)                           # Couleur chaude du mur.
	var rect := Rect2(pos + Vector2(-9.0, -4.0), Vector2(18.0, 11.0))    # Corps de la maison.
	dessin.draw_rect(rect, mur)                                          # Remplit le mur.
	dessin.draw_rect(rect, ENCRE, false, 1.5)                            # Contour à l'encre.
	var toit := PackedVector2Array([pos + Vector2(-11.0, -4.0), pos + Vector2(0.0, -13.0), pos + Vector2(11.0, -4.0)])   # Triangle du toit.
	dessin.draw_colored_polygon(toit, TOITS)                             # Remplit le toit.
	toit.append(toit[0])                                                 # Ferme le contour du toit.
	dessin.draw_polyline(toit, ENCRE, 1.5, true)                         # Contour du toit à l'encre.


# Dessine Valcreux : trois maisons groupées.
func _dessiner_valcreux(pos: Vector2) -> void:
	_dessiner_maison(pos + Vector2(-5.0, -6.0))                          # Maison du haut.
	_dessiner_maison(pos + Vector2(9.0, 1.0))                            # Maison de droite.
	_dessiner_maison(pos + Vector2(-4.0, 8.0))                           # Maison du bas.


# Dessine La Lisière : un groupe d'arbres verts cerclés d'encre.
func _dessiner_lisiere(pos: Vector2) -> void:
	var decalages := [Vector2(-10, -4), Vector2(2, -10), Vector2(12, -2), Vector2(-3, 5), Vector2(9, 8)]   # Cinq arbres.
	for d in decalages:                                                  # Pour chaque arbre...
		var c: Vector2 = pos + d                                         # Centre de l'arbre.
		dessin.draw_circle(c, 7.0, ARBRES)                               # Feuillage vert (11 * 2/3 ≈ 7).
		dessin.draw_arc(c, 7.0, 0.0, TAU, 18, ENCRE, 1.5, true)          # Contour à l'encre.


# Dessine Champs et moulin : un champ de blé doré et un petit moulin à vent.
func _dessiner_champs(pos: Vector2, rng: RandomNumberGenerator) -> void:
	var champ := pos + Vector2(-5.0, 3.0)                                # Centre du champ de blé.
	dessin.draw_set_transform(champ, 0.0, Vector2(1.3, 0.85))            # Forme ovale du champ.
	dessin.draw_circle(Vector2.ZERO, 12.0, BLE)                          # Champ doré.
	dessin.draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 20, ENCRE, 1.2, true)  # Bord du champ à l'encre.
	dessin.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)            # Rétablit le repère.
	for i in 5:                                                          # Quelques brins de blé fixes.
		var bx := champ.x + rng.randf_range(-8.0, 8.0)                   # Position X du brin.
		var by := champ.y + rng.randf_range(-4.0, 5.0)                   # Position Y du brin.
		dessin.draw_line(Vector2(bx, by), Vector2(bx + 1.0, by - 5.0), ENCRE, 1.0)   # Trait de blé.
	var m := pos + Vector2(11.0, -2.0)                                   # Position du moulin à côté.
	var tour := Rect2(m + Vector2(-4.0, -4.0), Vector2(8.0, 11.0))       # Tour du moulin.
	dessin.draw_rect(tour, PARCHEMIN_CENTRE.darkened(0.15))              # Remplit la tour.
	dessin.draw_rect(tour, ENCRE, false, 1.2)                            # Contour de la tour.
	var toit := PackedVector2Array([m + Vector2(-5.0, -4.0), m + Vector2(0.0, -10.0), m + Vector2(5.0, -4.0)])   # Toit conique.
	dessin.draw_colored_polygon(toit, TOITS)                             # Toit rouge.
	var moyeu := m + Vector2(0.0, -3.0)                                  # Centre des ailes.
	dessin.draw_line(moyeu + Vector2(-6.0, -6.0), moyeu + Vector2(6.0, 6.0), ENCRE, 1.4)   # Première paire d'ailes.
	dessin.draw_line(moyeu + Vector2(-6.0, 6.0), moyeu + Vector2(6.0, -6.0), ENCRE, 1.4)   # Seconde paire d'ailes.


# Dessine le repère rond rouge et blanc du héros qui bat doucement.
func _dessiner_repere_heros(pos: Vector2) -> void:
	var battement := 1.0 + 0.16 * sin(_temps * 4.0)                      # Pulsation douce autour de 1.0.
	dessin.draw_circle(pos, 7.5 * battement, ENCRE)                      # Bord sombre extérieur.
	dessin.draw_circle(pos, 6.0 * battement, StyleMenu.TEXTE)            # Anneau blanc.
	dessin.draw_circle(pos, 4.0 * battement, StyleMenu.ROUGE)            # Cœur rouge.


# Dessine une petite rose des vents à l'encre en bas à gauche.
func _dessiner_rose_des_vents(centre: Vector2) -> void:
	var grand := 12.0                                                    # Longueur des branches principales.
	var petit := 6.0                                                     # Longueur des diagonales.
	dessin.draw_line(centre + Vector2(0, -grand), centre + Vector2(0, grand), ENCRE, 1.5)   # Axe Nord-Sud.
	dessin.draw_line(centre + Vector2(-grand, 0), centre + Vector2(grand, 0), ENCRE, 1.5)   # Axe Ouest-Est.
	dessin.draw_line(centre + Vector2(-petit, -petit), centre + Vector2(petit, petit), ENCRE, 1.0)   # Diagonale 1.
	dessin.draw_line(centre + Vector2(-petit, petit), centre + Vector2(petit, -petit), ENCRE, 1.0)   # Diagonale 2.
	var pointe := PackedVector2Array([centre + Vector2(0, -grand - 3), centre + Vector2(-3, -grand + 4), centre + Vector2(3, -grand + 4)])   # Flèche Nord.
	dessin.draw_colored_polygon(pointe, ENCRE)                           # Pointe vers le Nord.
	var police := ThemeDB.fallback_font                                  # Police du jeu.
	var t := Reglages.police(7)                                          # Petite taille (7).
	dessin.draw_string(police, centre + Vector2(-3.0, -grand - 4.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, t, ENCRE)   # Lettre N.
