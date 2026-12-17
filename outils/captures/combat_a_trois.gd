# combat_a_trois.gd : photographie le COMBAT À TROIS : les places, les fiches, le choix de deux ennemis, et les gestes de Sept et Jin.
# Lancer : godot --path . res://outils/captures/combat_a_trois.tscn   → captures/combat_a_trois/*.png
extends Node

const DOSSIER := "res://captures/combat_a_trois/"                        # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.

var ecran: EcranCombat                                                  # L'écran photographié.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	await _ouvrir(["Lysa", "Sept"], ["gobelin", "gobelin", "gobelin"])
	_tour_de(ecran.allies[0])                                           # 1. Au tour du héros.
	ecran._menu_principal(ecran.allies[0])
	await _photo("1_tour_du_heros")
	var lysa: Combattant = ecran.allies[1]                              # 2. Flèches jumelles : la 2e cible à choisir.
	_tour_de(lysa)
	ecran._menu_attaques(lysa, "Arme")
	await _photo("2_attaques_de_lysa")
	ecran._choisir_cible(lysa, lysa.attaques.filter(func(a): return a.nom == "Flèches jumelles")[0])
	ecran._valider_visee()
	await _photo("3_deuxieme_cible")
	ecran._arreter_visee()
	await _filmer(ecran.allies[2], 1, "4_sept")                         # 4. Sept lance un sort.
	await _ouvrir(["Lysa", "Jin"], ["gobelin", "loup"])
	await _filmer(ecran.allies[2], 1, "5_jin")                          # 5. Jin court frapper.
	for c in [ecran.allies[1], ecran.allies[2]]:                        # 6. Lysa et Jin à terre.
		c.pv = 0
		ecran.fiches[c].definir_pv(0)
		ecran.visuels[c].jouer("mort", false, 60.0)
	await get_tree().create_timer(0.6).timeout
	await _photo("6_a_terre")
	get_tree().quit()


# Ouvre un combat avec ces compagnons contre ces ennemis.
func _ouvrir(noms: Array, ids: Array) -> void:
	if ecran:
		ecran.queue_free()
		await get_tree().process_frame
	var equipe: Array[Combattant] = [Progression.combattant()]
	for nom in noms:
		equipe.append(DonneesCompagnons.creer(nom))
	var adversaires: Array[Combattant] = []
	for id in ids:
		adversaires.append(Combattant.ennemi(id))
	ecran = load(EcranCombat.SCENE).instantiate()
	ecran.rapide = true
	ecran.preparer(equipe, adversaires, {"decor": "prairie"}, HEROS)
	add_child(ecran)


# C'est à lui de jouer.
func _tour_de(c: Combattant) -> void:
	ecran.actif = c
	ecran.combattant_menu = c
	ecran._montrer_equipe(c)
	ecran.maj_ordre_des_tours()


# Filme une attaque, image par image.
func _filmer(c: Combattant, numero: int, nom: String) -> void:
	_tour_de(c)
	ecran.rapide = false
	ecran._executer(c, {"type": "attaque", "attaque": c.attaques[numero], "cible": ecran.ennemis[0]})
	for k in 12:
		await _photo("%s_%02d" % [nom, k], 5)
	await get_tree().create_timer(2.5).timeout
	ecran.rapide = true


# Une photo de l'écran.
func _photo(nom: String, images := 8) -> void:
	for k in images:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
