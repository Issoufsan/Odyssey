# captures.gd : PHOTOGRAPHIE AUTOMATIQUEMENT tout le jeu, comme le joueur le voit (vraie caméra, vrai écran).
# Pour chaque carte : l'arrivée par chaque sortie, devant chaque porte, l'intérieur de chaque bâtiment,
# le héros au milieu de chaque pont, de jour ET de nuit. Les images vont dans le dossier "captures/".
# But : vérifier le rendu (à l'œil ou par un agent IA) AVANT de donner le jeu à tester.
# Lancement : lancer_captures.bat (ou godot --path . res://outils/captures/captures.tscn).

extends Node

const DOSSIER := "res://captures/"                          # Où on range les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const CARTES := [                                           # Les cartes à photographier.
	"res://jeu/cartes/valcreux/valcreux.tscn",
	"res://jeu/essai/bac_a_sable.tscn",
	"res://jeu/essai/provisoire_lisiere.tscn",
	"res://jeu/essai/provisoire_champs.tscn",
	"res://jeu/essai/provisoire_route.tscn",
]

var monde: Monde                                             # Le vrai monde du jeu.
var nombre := 0                                              # Combien de photos prises.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Le dossier des photos.
	for f in DirAccess.get_files_at(DOSSIER):               # On vide les anciennes photos.
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DOSSIER + f))
	Horloge.en_pause = true                                  # L'heure ne bouge pas pendant les photos.
	monde = Monde.new()
	add_child(monde)
	monde.demarrer(CARTES[0], Vector2i(6, 16), Vector2i.DOWN, HEROS)
	await _images(10)
	for heure in [12.0, 23.0]:                               # De jour, puis de nuit.
		Horloge.regler(heure)
		monde._maj_lumiere()
		monde._allumer_eclairages(Horloge.est_nuit())
		var moment := "jour" if heure < 20 else "nuit"
		for carte in CARTES:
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
	zone.free()
	for a in arrivees:
		await _aller(carte, a[0], a[1])
		await _photo(a[2])
	if moment == "jour":                                     # Les intérieurs (lumière fixe : une seule fois).
		for m in portes:
			await _aller(carte, m[0], Vector2i.UP)
			monde.heros.tenter_pas(Vector2i.UP)              # On entre en marchant dans la porte, comme le joueur.
			await _images(3)
			while monde.en_voyage:
				await _images(1)
			await _photo("interieur_" + m[1].get_file().get_basename())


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
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
	nombre += 1


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame
