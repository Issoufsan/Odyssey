# menu_heros.gd : photographie l'onglet Héros du grand menu (équipe, équipement, sac) et les fenêtres qui partagent son code
# (coffre, boutique, « donner à »), dans le bac à sable des compagnons. Les photos vont dans captures/menu_heros/.
# Lancement : godot --path . res://outils/captures/menu_heros.tscn
extends Node

const DOSSIER := "res://captures/menu_heros/"                   # Où ranger les photos.
const CARTE := "res://jeu/essai/bac_a_sable_compagnons.tscn"    # Lysa est là.

var monde: Monde                                                # Le vrai monde du jeu.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	Horloge.en_pause = true                                     # Plein jour.
	Horloge.regler(12.0)
	var taille := Reglages.taille_menus                         # (remise à la fin)
	monde = Monde.new()
	add_child(monde)
	monde.demarrer(CARTE, Vector2i(3, 11), Vector2i.RIGHT, ApparenceHeros.par_defaut())
	await _images(20)
	for o in [["epee_bois", 1], ["armure_cuir", 1], ["potion_soin", 3], ["pain", 9], ["casque_cuir", 1], ["pomme", 12]]:
		Sac.ajouter(o[0], o[1])
	BarreRapide.assigner(0, "potion_soin")                      # Accès rapide 1 et 2.
	BarreRapide.assigner(1, "pain")
	Equipement.equiper("epee_bois")
	var f := GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS) as FenetreInventaire
	f.curseur = [f.BAS, Sac.contenu.cases.find_custom(func(p): return p != null and p["id"] == "armure_cuir")]
	f._maj()
	await _photo("1_heros")                                     # Le héros, la fiche de l'armure de cuir.
	f.curseur = [f.POINTS, 1]
	f._maj()
	await _photo("2_defense")                                   # L'explication de la Défense.
	f.curseur = [f.EQUIPE, 0]
	f.deplacer_curseur(Vector2i.DOWN)                           # Lysa.
	Equipement.equiper("casque_cuir", "Lysa")
	f.choisir_chef("Lysa")
	await _photo("3_lysa")
	Sac.ajouter("epee_bois")                                    # Une épée : Lysa la refuse, et la fiche dit pourquoi (#57).
	f.curseur = [f.BAS, Sac.contenu.cases.find_custom(func(p): return p != null and p["id"] == "epee_bois")]
	f._maj()
	await _photo("3b_lysa_refuse")
	f.fermer()
	Sac.agrandir(30)                                            # Un grand sac, plein : il défile et se trie.
	for id in ["livre_guilde", "os", "bottes", "pantalon", "croc_loup", "plume", "sauge", "couteau", "gateau", "fromage", "gourde", "torche"]:
		Sac.ajouter(id)
	f = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	f.trier()
	f.curseur = [f.BAS, 11]
	f.deplacer_curseur(Vector2i.DOWN)
	await _photo("4_grand_sac")
	Reglages.changer_taille_menus("tres_grand")
	await _photo("5_tres_grand")                                # Le plus grand texte.
	Reglages.changer_taille_menus(taille)
	f.fermer()
	var coffre := Rangement.poser_coffre(monde.zone, Vector2i(6, 9), "coffre_photo", [["pomme", 10], ["tunique", 1], ["cle_rouillee", 1], ["pieces", 12]])
	f = FenetreInventaire.ouvrir(monde, coffre)
	f.curseur = [f.HAUT, 1]
	f._maj()
	await _photo("6_coffre")
	f.fermer()
	f = FenetreBoutique.ouvrir_boutique(monde, "odile")
	await _photo("7_boutique")
	f.fermer()
	f = FenetreInventaire.choisir_cadeau(monde, "Lysa", func(_id): pass)
	await _photo("8_cadeau")
	f.fermer()
	for o in [[GrandMenu.SYSTEME, "9_systeme"], [GrandMenu.JOURNAL, "9_journal"]]:   # Les deux autres onglets : la même bande en haut.
		var fenetre := GrandMenu.ouvrir_onglet(monde, o[0])
		await _photo(o[1])
		fenetre.fermer()
	get_tree().paused = false
	get_tree().quit()


# Attend n images.
func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# Une photo de l'écran.
func _photo(nom: String) -> void:
	await _images(6)
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
