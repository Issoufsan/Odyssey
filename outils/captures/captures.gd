# captures.gd : PHOTOGRAPHIE AUTOMATIQUEMENT tout le jeu, comme le joueur le voit (vraie caméra, vrai écran).
# Pour chaque carte : l'arrivée par chaque sortie, devant chaque porte, l'intérieur de chaque bâtiment,
# le héros au milieu de chaque pont, de jour ET de nuit. Les images vont dans le dossier "captures/".
# But : vérifier le rendu (à l'œil ou par un agent IA) AVANT de donner le jeu à tester.
# Lancement : outils/lancer_captures.bat (ou godot --path . res://outils/captures/captures.tscn).

extends Node

const DOSSIER := "res://captures/"                          # Où on range les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const CARTES := [                                           # Les cartes à photographier.
	"res://jeu/cartes/valcreux/valcreux.tscn",
	"res://jeu/essai/bac_a_sable.tscn",
	"res://jeu/essai/village_essai.tscn",                    # Le village d'essai (F2) : le carrefour des bacs à sable.
	"res://jeu/cartes/valcreux/lisiere.tscn",
	"res://jeu/cartes/valcreux/champs.tscn",
	"res://jeu/essai/provisoire_route.tscn",
]

# Des points de vue en plus, par carte : [case du héros, regard, nom de la photo] (lieux importants, secrets).
const VUES := {
	"champs": [
		[Vector2i(14, 12), Vector2i.LEFT, "moulin_roue"],      # Le moulin et sa roue à aubes.
		[Vector2i(29, 14), Vector2i.UP, "epouvantail"],        # L'épouvantail au chapeau de Léna.
		[Vector2i(2, 9), Vector2i.RIGHT, "ponton"],            # Le ponton de pêche (le vieux Tobias).
		[Vector2i(1, 10), Vector2i.DOWN, "pierre_secrete"],    # La pierre aux 7 glyphes, derrière les buissons.
		[Vector2i(11, 21), Vector2i.DOWN, "lavoir"],           # Le lavoir et Pia.
		[Vector2i(31, 23), Vector2i.UP, "cour_ferme"],         # La cour de la ferme, le poulailler, la meule.
		[Vector2i(37, 22), Vector2i.RIGHT, "barriere"],        # La barrière fermée de l'est.
		[Vector2i(3, 17), Vector2i.DOWN, "verger_ruches"],     # Le verger et les ruches.
	],
	"lisiere": [
		[Vector2i(30, 7), Vector2i.UP, "willem_barriere"],     # Willem devant la barrière et la guérite.
		[Vector2i(26, 17), Vector2i.LEFT, "vieux_chene"],      # Le carrefour sous le Vieux Chêne.
		[Vector2i(3, 4), Vector2i.UP, "clairiere"],          # La clairière cachée (oratoire, champignons).
		[Vector2i(11, 5), Vector2i.LEFT, "gue"],               # Le gué de pierres plates.
		[Vector2i(33, 22), Vector2i.UP, "coupe_osric"],        # La coupe de bois et la cabane d'Osric.
		[Vector2i(9, 21), Vector2i.LEFT, "jardin_ysolde"],     # Le jardin de simples et le chaudron.
	],
}

var monde: Monde                                             # Le vrai monde du jeu.
var nombre := 0                                              # Combien de photos prises.
var filtre := ""                                             # (Facultatif) seulement les cartes dont le nom contient ce mot : godot ... -- champs
var dossier := DOSSIER                                       # Où vont les photos (un sous-dossier si on filtre).


func _ready() -> void:
	for a in OS.get_cmdline_user_args():                    # Un filtre donné après « -- » ?
		filtre = a
		dossier = DOSSIER + a + "/"                          #   Ses photos vont dans captures/<filtre>/ (on ne vide pas les autres).
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))   # Le dossier des photos.
	for f in DirAccess.get_files_at(dossier):               # On vide les anciennes photos.
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dossier + f))
	Horloge.en_pause = true                                  # L'heure ne bouge pas pendant les photos.
	monde = Monde.new()
	add_child(monde)
	monde.demarrer(CARTES[0], Vector2i(6, 16), Vector2i.DOWN, HEROS)
	await _images(10)
	if filtre == "menus":                                    # « -- menus » : seulement le grand menu (Tab), onglet par onglet.
		for id in ["epee_bois", "casque_cuir", "armure_cuir", "tunique", "pantalon", "bottes", "pomme"]:   # De quoi remplir le héros et le sac.
			Sac.ajouter(id, 3 if id == "pomme" else 1)
		for id in ["epee_bois", "armure_cuir", "bottes"]:    # Il en porte une partie.
			Equipement.equiper(id)
		BarreRapide.assigner(0, "pomme")                     # Une pomme sur la touche 1 de la barre rapide.
		await _images(2)
		await _photo("barre_rapide")                         # La barre en bas de l'écran, avant d'ouvrir le menu.
		for i in GrandMenu.ONGLETS.size():
			var f: Node = GrandMenu.ouvrir_onglet(monde, i)  # L'onglet numéro i...
			await _images(4)
			await _photo("grand_menu_%d_%s" % [i, GrandMenu.ONGLETS[i].to_lower()])   # ... photographié...
			f.fermer()                                       # ... puis refermé.
			await _images(2)
		get_tree().quit()
		return
	for heure in [12.0, 23.0]:                               # De jour, puis de nuit.
		Horloge.regler(heure)
		monde._maj_lumiere()
		monde._allumer_eclairages(Horloge.est_nuit())
		var moment := "jour" if heure < 20 else "nuit"
		for carte in CARTES:
			if filtre != "" and not filtre in carte:          # (filtre : on saute les autres cartes)
				continue
			await _plan(carte, moment)                       # La carte entière, vue de haut.
			await _photographier_carte(carte, moment)
	print("CAPTURES : %d photos dans %s" % [nombre, ProjectSettings.globalize_path(DOSSIER)])
	get_tree().quit()


# Toutes les photos d'une carte.
func _photographier_carte(carte: String, moment: String) -> void:
	var nom := carte.get_file().get_basename()
	var zone: Zone = load(carte).instantiate()               # On lit la carte pour savoir où aller.
	add_child(zone)
	var sorties := zone.get_children().filter(func(n): return n is Sortie)
	var arrivees := []                                       # [case, regard, nom de la photo]
	for s in sorties:                                        # À côté de chaque sortie.
		arrivees.append([_case_libre(zone, s.cases.get_center() - _vers_interieur(zone, s)), Vector2i.DOWN, "%s_%s_sortie_%s" % [moment, nom, s.name]])
	var portes := []
	for m in zone.get_children().filter(func(n): return n is Maison):
		arrivees.append([m.case_porte(), Vector2i.UP, "%s_%s_porte_%d_%d" % [moment, nom, m.case_porte().x, m.case_porte().y]])
		if m.porte_ouvrable and m.interieur != "":
			portes.append([m.case_porte(), m.interieur])        # (On garde les infos : la carte sera libérée.)
	for p in zone.get_children().filter(func(n): return n is Pont):
		arrivees.append([Vector2i((p.debut + p.fin) / 2, p.rangee), Vector2i.RIGHT, "%s_%s_pont" % [moment, nom]])
	for v in VUES.get(nom, []):                              # Les points de vue en plus de cette carte.
		arrivees.append([v[0], v[1], "%s_%s_%s" % [moment, nom, v[2]]])
	zone.free()
	for a in arrivees:
		await _aller(carte, a[0], a[1])
		await _photo(a[2])
	if moment == "jour":                                     # Les intérieurs (lumière fixe : une seule fois).
		for m in portes:
			await _aller(carte, m[0], Vector2i.UP)
			monde.heros.interagir()                          # On entre avec E, comme le joueur.
			await _images(3)
			while monde.en_voyage:
				await _images(1)
			await _photo("interieur_" + m[1].get_file().get_basename())


# La carte ENTIÈRE vue de haut (plan_jour_xxx.png) : pour vérifier d'un coup d'œil les superpositions et les zones vides.
# Elle est dessinée dans une image à part (SubViewport) de la taille de la carte, avec la lumière du moment.
func _plan(carte: String, moment: String) -> void:
	var vue := SubViewport.new()                             # Une image à part...
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vue)
	var zone: Zone = load(carte).instantiate()               # ... la carte dedans,
	vue.add_child(zone)
	var bords := zone.bords_en_pixels()
	vue.size = bords.size                                    # ... de la taille de toute la carte.
	var teinte := CanvasModulate.new()                       # La lumière du moment (jour ou nuit).
	teinte.color = monde.lumiere.color
	vue.add_child(teinte)
	for n in get_tree().get_nodes_in_group("eclairage_nuit"):   # Lanternes et fenêtres allumées la nuit.
		if zone.is_ancestor_of(n) and n.has_method("allumer"):
			n.allumer(Horloge.est_nuit())
	var camera := Camera2D.new()                             # Une caméra fixée sur le coin haut-gauche.
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	camera.position = bords.position
	vue.add_child(camera)
	camera.make_current()
	await _images(4)
	vue.get_texture().get_image().save_png(dossier + "plan_%s_%s.png" % [moment, carte.get_file().get_basename()])
	nombre += 1
	vue.queue_free()                                         # On jette l'image à part.
	await _images(1)


# Direction qui va de la sortie vers l'intérieur de la carte.
func _vers_interieur(zone: Zone, s: Sortie) -> Vector2i:
	var b := zone.bords_en_cases()
	var c := s.cases.get_center()
	if c.y <= b.position.y + 1: return Vector2i(0, -2)
	if c.y >= b.end.y - 2: return Vector2i(0, 2)
	if c.x <= b.position.x + 1: return Vector2i(-2, 0)
	return Vector2i(2, 0)


# La case libre la plus proche (pour ne pas poser le héros dans un arbre).
func _case_libre(zone: Zone, c: Vector2i) -> Vector2i:
	for r in 6:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				var essai := c + Vector2i(dx, dy)
				if zone.est_libre(essai) and zone.sortie_a(essai) == null:
					return essai
	return c


func _aller(carte: String, c: Vector2i, regard: Vector2i) -> void:
	monde.voyager(carte, c, regard)
	await _images(2)
	while monde.en_voyage:
		await _images(1)
	await _images(8)


func _photo(nom: String) -> void:
	monde.nom_du_lieu.modulate.a = 0.0                       # Sans le nom du lieu par-dessus.
	await _images(2)
	get_viewport().get_texture().get_image().save_png(dossier + nom + ".png")
	nombre += 1


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame
