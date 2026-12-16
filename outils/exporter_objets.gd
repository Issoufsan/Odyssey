# exporter_objets.gd : écrit la liste des objets du jeu (catalogue_objets.gd) pour l'atelier du site Odyssey.
# Lancé par outils/objets_atelier.py : godot --headless --path . -s res://outils/exporter_objets.gd -- <fichier.json> <dossier des images>
extends SceneTree


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()                        # Le fichier à écrire, et le dossier des images.
	var lignes := FileAccess.get_file_as_string("res://jeu/objets/catalogue_objets.gd").split("\n")   # Pour donner le numéro de ligne.
	var liste := []
	for cle: String in CatalogueObjets.OBJETS:
		var f: Dictionary = CatalogueObjets.OBJETS[cle]
		var rpg: bool = str(f["icone"]).begins_with(CatalogueObjets.RPG)   # Une icône de la planche commune ?
		if not rpg:                                              # Sinon : sa propre petite image.
			CatalogueObjets.icone(cle).get_image().save_png(args[1].path_join("objet_%s.png" % cle))
		var ligne := 0                                           # La ligne de sa fiche dans le catalogue.
		for i in lignes.size():
			if lignes[i].begins_with('\t"%s": {' % cle) or cle == CatalogueObjets.PIECES and lignes[i].begins_with("\tPIECES: "):
				ligne = i + 1
		liste.append({"cle": cle, "nom": f["nom"], "categorie": f.get("categorie", ""), "description": f.get("description", ""),
			"icone": str(f["icone"]).get_file().get_basename() if rpg else "", "soin": f.get("soin", 0), "releve": f.get("releve", false),
			"taille_sac": f.get("taille_sac", 0), "emplacement": f.get("emplacement", ""), "bonus": f.get("bonus", {}),
			"max": CatalogueObjets.max_pile(cle), "source": "jeu/objets/catalogue_objets.gd:%d" % ligne})
	FileAccess.open(args[0], FileAccess.WRITE).store_string(JSON.stringify(liste))
	quit()
