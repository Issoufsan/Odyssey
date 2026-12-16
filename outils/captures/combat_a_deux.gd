# combat_a_deux.gd : photographie le COMBAT À DEUX (héros + Lysa) : fiches, attaques, garde, gros coup, objets, tir filmé.
# Lancer : godot --path . res://outils/captures/combat_a_deux.tscn   → captures/combat_a_deux/*.png
extends Node

const DOSSIER := "res://captures/combat_a_deux/"                    # Où vont les photos.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Le dessin du héros.

var ecran: EcranCombat                                              # L'écran photographié.
var heros: Combattant                                               # Le héros...
var lysa: Combattant                                                # ... et Lysa.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	Bestiaire.reinitialiser()
	await _ouvrir(["loup"])                                         # 1. Au tour du héros.
	ecran._menu_principal(heros)
	await _photo("1_tour_du_heros")
	_tour_de(lysa)                                                  # 2. Au tour de Lysa : sa fiche grandit.
	ecran._menu_attaques(lysa, "Arme")
	await _photo("2_tour_de_lysa")
	ecran._menu_attaques(lysa, "Spéciale")                          # 3. Sa Spéciale.
	await _photo("3_speciale")
	heros.pv = 25                                                   # Les objets (Tab, #42) : Lysa donne une potion au héros blessé.
	ecran.fiches[heros].definir_pv(25)
	ecran.releves = 1
	ecran._menu_principal(lysa)
	ecran._objets()
	ecran.cible = ecran.cibles.find(heros)
	ecran._montrer_receveur()
	await _photo("3b_objets")
	ecran.potions = 0                                               # ... puis sans potion.
	ecran._objets()
	ecran._objets()
	await _photo("3c_objets_vide")
	await _ouvrir(["gobelin", "gobelin", "gobelin"])                # 4. Garde entamée, gros coup annoncé, un ennemi sonné.
	var g := ecran.ennemis
	ecran._toucher_la_garde(g[0], {"multiplicateur": 2.0}, lysa.attaques[2])
	ecran._toucher_la_garde(g[1], {"multiplicateur": 2.0}, lysa.attaques[2])
	ecran._toucher_la_garde(g[1], {"multiplicateur": 2.0}, lysa.attaques[2])
	await ecran._executer(g[2], {"type": "preparer"})
	g[0].effets["brulure"] = 2
	ecran._maj_fiche(g[0])
	_tour_de(lysa)
	ecran._menu_attaques(lysa, "Sorts")
	ecran._valider_case()
	await _photo("4_garde_et_gros_coup")
	ecran._arreter_visee()
	lysa.pv = 0                                                     # 5. Lysa à terre : la potion de relève.
	ecran.fiches[lysa].definir_pv(0)
	ecran.visuels[lysa].jouer("mort", false, 60.0)
	_tour_de(heros)
	ecran.potions = 2
	ecran.releves = 1
	ecran.combattant_menu = heros
	ecran._objets()
	ecran._focus(1)
	await get_tree().create_timer(1.0).timeout
	await _photo("5_lysa_a_terre")
	await _ouvrir(["gobelin", "gobelin", "gobelin"])                # 6. Le tir, filmé image par image.
	ecran.rapide = false
	_tour_de(lysa)
	ecran._executer(lysa, {"type": "attaque", "attaque": lysa.attaques[3], "cible": ecran.ennemis[0]})
	for k in 14:
		await _photo("6_pluie_%02d" % k, 4)
	get_tree().quit()


# Ouvre un nouvel écran de combat à deux.
func _ouvrir(ids: Array) -> void:
	if ecran:
		ecran.queue_free()
		await get_tree().process_frame
	heros = Progression.combattant()
	lysa = DonneesCompagnons.creer("Lysa", 45)
	var equipe: Array[Combattant] = [heros, lysa]
	var adversaires: Array[Combattant] = []
	for id in ids:
		adversaires.append(Combattant.ennemi(id))
	ecran = load(EcranCombat.SCENE).instantiate()
	ecran.rapide = true
	ecran.preparer(equipe, adversaires, {"decor": "prairie"}, HEROS)
	add_child(ecran)
	_tour_de(heros)


# C'est à lui de jouer.
func _tour_de(c: Combattant) -> void:
	ecran.actif = c
	ecran._montrer_equipe(c)
	ecran.maj_ordre_des_tours()


# Attend un peu, puis prend la photo.
func _photo(nom: String, images := 15) -> void:
	for i in images:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
