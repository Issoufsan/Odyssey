# photos.gd : des photos du vrai jeu, à la demande (contrôler une correction, fabriquer les maquettes du site des choix).
# Une ligne de PHOTOS = [nom, carte, case du héros, ce qu'on fait avant la photo]. Résultat : captures/photos/<nom>.png
# Lancement : godot --path . res://outils/captures/photos.tscn   (ou -- nom1 nom2 pour quelques photos seulement)

extends Node

const DOSSIER := "res://captures/photos/"                     # Où ranger les photos.
const VILLAGE := "res://jeu/cartes/valcreux/valcreux.tscn"
const ESSAI := "res://jeu/essai/"
const PHOTOS := [
	["place", VILLAGE, Vector2i(26, 24), ""],                 # La place de Valcreux (route dégagée ?).
	["pont", VILLAGE, Vector2i(12, 15), ""],                  # Le pont vers chez Aldren (aligné sur la route ?).
	["linge", VILLAGE, Vector2i(2, 12), ""],                  # La corde à linge.
	["caisses", VILLAGE, Vector2i(41, 30), ""],               # Les caisses au bord de la ruelle (elles ne la barrent pas).
	["barre_haut", ESSAI + "bac_a_sable_pousser.tscn", Vector2i(12, 19), ""],   # #40 : héros tout en bas, la barre rapide passe en haut.
	["compagnons", ESSAI + "bac_a_sable_compagnons.tscn", Vector2i(5, 11), ""],   # Lysa et Sept suivent, Jin attend, et le cadre d'état.
	["combat_lysa", ESSAI + "bac_a_sable_compagnons.tscn", Vector2i(19, 8), ""],   # Les monstres du combat à deux.
	["faim", ESSAI + "bac_a_sable_faim.tscn", Vector2i(15, 12), ""],          # Le panneau de la faim et l'aide.
	["boutique", ESSAI + "bac_a_sable_boutique.tscn", Vector2i(12, 10), ""],  # Les tables et les bancs.
	["sac", VILLAGE, Vector2i(26, 24), "sac"],                # Le grand menu : les 3 onglets.
	["heros", VILLAGE, Vector2i(26, 24), "heros"],
	["journal", VILLAGE, Vector2i(26, 24), "journal"],
	["voyage", VILLAGE, Vector2i(26, 24), "voyage"],          # La liste « Se rendre ».
	["equipe", VILLAGE, Vector2i(26, 24), "equipe"],          # Le héros avec tout l'équipement.
	["village_0", VILLAGE, Vector2i(26, 22), "village"],      # La place aujourd'hui, puis 3 idées de rangement (maquettes).
	["village_A", VILLAGE, Vector2i(26, 22), "village"],
	["village_B", VILLAGE, Vector2i(26, 22), "village"],
	["village_C", VILLAGE, Vector2i(26, 22), "village"],
	["lisiere", "res://jeu/cartes/valcreux/lisiere.tscn", Vector2i(22, 16), "propre"],   # Un fond sans interface (maquettes).
	["chambre_propre", "res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn", Vector2i(10, 8), "propre"],
	["chambre", "res://jeu/cartes/valcreux/interieurs/maison_aldren.tscn", Vector2i(3, 6), ""],   # Les lits.
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	var choisies := OS.get_cmdline_user_args()                # Les noms demandés (aucun = toutes).
	Horloge.en_pause = true                                   # Le plein jour, sans bouger.
	Horloge.regler(12.0)
	for p in PHOTOS:
		if choisies.is_empty() or p[0] in choisies:
			await _photo(p)
	get_tree().quit()


# Les 3 idées pour la place : [objet, case, variante]. (Les objets d'aujourd'hui sont d'abord enlevés.)
const IDEES := {
	"village_A": [["puits", Vector2i(26, 21), 0], ["etal_marchand", Vector2i(21, 22), 0], ["etal_marchand", Vector2i(27, 26), 1],
		["caisse_legumes", Vector2i(19, 22), 0], ["caisse_legumes", Vector2i(20, 22), 1], ["banc", Vector2i(23, 18), 0], ["banc", Vector2i(28, 18), 0], ["statue", Vector2i(21, 19), 0], ["tableau_quetes", Vector2i(18, 20), 0], ["lampadaire", Vector2i(29, 22), 0]],
	"village_B": [["puits", Vector2i(26, 21), 0], ["bac_a_fleurs", Vector2i(24, 21), 0], ["bac_a_fleurs", Vector2i(28, 21), 0], ["banc", Vector2i(28, 18), 0], ["statue", Vector2i(24, 19), 0], ["lampadaire", Vector2i(29, 23), 0],
		["banc", Vector2i(21, 21), 0], ["banc", Vector2i(21, 18), 0], ["etal_marchand", Vector2i(16, 22), 0], ["etal_marchand", Vector2i(27, 26), 1], ["tableau_quetes", Vector2i(30, 22), 0]],
	"village_C": [["statue", Vector2i(26, 21), 0], ["bac_a_fleurs", Vector2i(25, 21), 0], ["bac_a_fleurs", Vector2i(27, 21), 0], ["puits", Vector2i(28, 25), 0], ["lampadaire", Vector2i(27, 27), 0],
		["etal_marchand", Vector2i(21, 22), 0], ["etal_marchand", Vector2i(16, 22), 1], ["banc", Vector2i(23, 18), 0], ["banc", Vector2i(28, 18), 0], ["tableau_quetes", Vector2i(30, 22), 0]],
}


# Enlève les objets de la place, puis pose ceux de l'idée (rien à enlever pour « village_0 » : la place d'aujourd'hui).
func _ranger_la_place(z: Zone, nom: String) -> void:
	if not IDEES.has(nom):
		return
	for d in z.get_children():
		if d is Decor and d.type in ["puits", "etal_marchand", "caisse_legumes", "banc", "statue", "tableau_quetes", "tonneau", "lampadaire"] and not d.case_ancrage().x in [19, 30] and Rect2i(18, 17, 14, 11).has_point(d.case_ancrage()):
			for c in z.occupants.keys():                      # Ses cases redeviennent libres.
				if z.occupants[c] == d:
					z.occupants.erase(c)
			d.free()
	for o in IDEES[nom]:
		if Decor.poser(z, o[0], o[1], o[2]) == null:
			print(nom, " : place prise pour ", o[0], " ", o[1])


# Cache toute l'interface et le héros : il ne reste que le décor.
func _cacher_interface(monde: Monde, heros_aussi := true) -> void:
	for n in monde.find_children("*", "CanvasLayer", true, false):
		n.visible = false
	if monde.hud:
		monde.hud.modulate.a = 0.0
	monde.heros.visible = not heros_aussi


# Une photo : le monde, le héros à sa place, l'action, puis l'image.
func _photo(p: Array) -> void:
	var monde := Monde.new()
	add_child(monde)
	monde.demarrer(p[1], p[2], Vector2i.DOWN, ApparenceHeros.par_defaut())
	await _attendre(20)
	match p[3]:
		"sac":
			GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
		"heros":
			GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
		"journal":
			GrandMenu.ouvrir_onglet(monde, GrandMenu.JOURNAL)
		"propre":
			_cacher_interface(monde)
		"village":
			_ranger_la_place(monde.zone, p[0])
			_cacher_interface(monde, false)
		"voyage":
			monde.add_child(load("res://jeu/interface/fenetre_voyage.gd").new())
		"equipe":                                             # Tout ce qui se porte.
			for id in ["tunique", "epee_bois", "pantalon", "bottes", "casque_cuir", "armure_cuir"]:
				Sac.contenu.ajouter(id, 1)
				Equipement.equiper(id)
			GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _attendre(20)
	get_viewport().get_texture().get_image().save_png(DOSSIER + p[0] + ".png")
	get_tree().paused = false
	monde.free()
	Equipement.reinitialiser()                                # (rien ne reste porté pour la photo suivante)
	await _attendre(2)


# Laisse passer n images.
func _attendre(n: int) -> void:
	for i in n:
		await get_tree().process_frame
