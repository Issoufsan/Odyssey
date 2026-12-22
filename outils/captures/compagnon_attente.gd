# compagnon_attente.gd : photographie « Attends-moi à… » : la carte, le petit cadre, puis Lysa retrouvée à Valcreux.
extends Node

const DOSSIER := "res://captures/compagnon_attente/"             # Où ranger les photos.
const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Le bac à sable Compagnons.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	get_window().size = Vector2i(1280, 800)                      # Même forme que l'écran d'Issouf.
	Decouvertes.connus = {"valcreux": true, "lisiere": true, "champs": true}   # Trois lieux déjà découverts.
	var monde: Monde = Monde.new()                                        # Le monde.
	add_child(monde)
	await get_tree().create_timer(0.5).timeout                   # Le temps qu'il se prépare.
	monde.demarrer(BAC, Vector2i(5, 11), Vector2i.LEFT, ApparenceHeros.par_defaut())   # Le bac à sable.
	await get_tree().create_timer(1.0).timeout
	var lysa: Compagnon = monde.zone.get_node("Lysa")            # Lysa.
	lysa.parler(monde.heros)                                     # Ouvre son menu.
	await get_tree().create_timer(1.5).timeout
	photo("1_menu")
	monde.dialogue.fermer()                                      # Ferme le menu.
	for t in ["normal", "tres_grand"]:                           # Deux tailles de texte.
		Reglages.taille_texte = t                                # (Sans enregistrer.)
		Reglages.taille_texte_changee.emit()
		var carte := FenetreCarte.choisir_attente(monde, "Lysa", func(_lieu: String) -> void: pass)   # La carte.
		await get_tree().create_timer(0.4).timeout
		photo("2_carte_" + t)
		carte._ouvrir_confirmation()                             # Le petit cadre.
		await get_tree().create_timer(0.3).timeout
		photo("3_confirmer_" + t)
		carte.fermer()
		await get_tree().process_frame
	Reglages.taille_texte = "normal"
	Reglages.taille_texte_changee.emit()
	Equipe.envoyer(lysa, "valcreux")                             # Elle part à Valcreux.
	var c: Array = Equipe.etats["Lysa"]["case"]                  # Sa case là-bas.
	monde._installer(Equipe.etats["Lysa"]["carte"], Vector2i(int(c[0]), int(c[1]) + 2), Vector2i.UP)   # Le héros arrive près d'elle.
	await get_tree().create_timer(1.5).timeout
	photo("4_valcreux")
	get_tree().quit()                                            # Fini.


# Enregistre l'image de l'écran.
func photo(nom: String) -> void:
	get_viewport().get_texture().get_image().save_png(DOSSIER + nom + ".png")
