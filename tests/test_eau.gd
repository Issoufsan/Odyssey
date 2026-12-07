# test_eau.gd : L'EAU ANIMÉE (jeu/monde/eau.gdshader et Terrain.animer_eau).
# On vérifie que Terrain.animer_eau pose bien le ShaderMaterial de l'eau (raccord monde MODEL_MATRIX et pixel art floor),
# et que le calque « Eau » du bac à sable, de Valcreux, des Champs et de la Lisière est bien peint et animé.

extends TestBase

# Les quatre cartes extérieures qui possèdent un calque d'eau animée.
const CARTES: Array[String] = [
	"res://jeu/essai/bac_a_sable.tscn",            # Le bac à sable d'essai (ruisseau et pont).
	"res://jeu/cartes/valcreux/valcreux.tscn",     # Le village de Valcreux (ruisseau à l'ouest).
	"res://jeu/cartes/valcreux/champs.tscn",       # Champs et moulin (ruisseau, bief et étang).
	"res://jeu/cartes/valcreux/lisiere.tscn",      # La Lisière (ruisseau et gué de pierres).
]


# Vérifie que Terrain.animer_eau pose le ShaderMaterial avec SHADER_EAU sur un TileMapLayer neuf.
func test_animer_eau_pose_le_materiau() -> void:
	Terrain.animer_eau(null)                                     # Un appel sans calque ne doit pas planter.
	var couche := TileMapLayer.new()                             # Un calque de tuiles tout neuf.
	verifier(couche.material == null, "Un calque neuf ne doit pas encore avoir de matériau")
	Terrain.animer_eau(couche)                                   # On active l'eau animée sur ce calque.
	verifier(couche.material is ShaderMaterial, "Terrain.animer_eau doit poser un ShaderMaterial sur le calque")
	if couche.material is ShaderMaterial:                        # Si le matériau est bien un ShaderMaterial :
		var materiau := couche.material as ShaderMaterial        # On le récupère avec son type précis.
		egal(materiau.shader, Terrain.SHADER_EAU, "Le matériau du calque doit utiliser Terrain.SHADER_EAU")
	var code: String = Terrain.SHADER_EAU.code                   # Le code source du shader d'eau.
	verifier("MODEL_MATRIX" in code, "Le shader d'eau doit utiliser MODEL_MATRIX pour raccorder les tuiles")
	verifier("floor(" in code, "Le shader d'eau doit arrondir avec floor( pour garder le style pixel art")
	couche.free()                                                # On libère le calque créé pour le test.


# Vérifie que chacune des 4 cartes a un calque « Eau » peint et équipé du shader d'eau animée.
func test_calque_eau_de_chaque_carte() -> void:
	var heure_avant: float = Horloge.heure                       # On note l'heure avant le test.
	var jour_avant: int = Horloge.jour                           # On note le jour avant le test.
	var pause_avant: bool = Horloge.en_pause                     # On note si l'horloge était en pause.
	Horloge.en_pause = true                                      # On fige l'horloge pendant le chargement des cartes.
	for chemin: String in CARTES:                                # On parcourt le bac à sable et les 3 cartes de Valcreux :
		var scene := load(chemin) as PackedScene                 # On charge la scène de la carte.
		verifier(scene != null, "Impossible de charger la scène %s" % chemin)
		if scene == null:                                        # Si la scène manque, on passe à la suivante.
			continue                                             # (l'échec est déjà enregistré ci-dessus)
		var carte: Node = scene.instantiate()                    # On crée une instance de la carte.
		lanceur.add_child(carte)                                 # On l'ajoute à l'arbre pour exécuter son _ready().
		var noeud_eau: Node = carte.get_node_or_null("Eau")      # On cherche son calque nommé « Eau ».
		verifier(noeud_eau is TileMapLayer, "Le nœud Eau manque ou n'est pas un TileMapLayer dans %s" % chemin)
		if noeud_eau is TileMapLayer:                            # Si le calque existe avec le bon type :
			var eau := noeud_eau as TileMapLayer                 # On le manipule en tant que TileMapLayer.
			verifier(not eau.get_used_cells().is_empty(), "Le calque Eau n'a aucune case peinte dans %s" % chemin)
			verifier(eau.material is ShaderMaterial, "Le calque Eau n'a pas de ShaderMaterial dans %s" % chemin)
			if eau.material is ShaderMaterial:                   # Si un ShaderMaterial est bien présent :
				var materiau := eau.material as ShaderMaterial   # On vérifie quel shader lui est branché.
				egal(materiau.shader, Terrain.SHADER_EAU, "Le calque Eau n'utilise pas Terrain.SHADER_EAU dans %s" % chemin)
		carte.free()                                             # On détruit tout de suite la carte après vérification.
	Horloge.heure = heure_avant                                  # On remet l'heure d'origine.
	Horloge.jour = jour_avant                                    # On remet le jour d'origine.
	Horloge.en_pause = pause_avant                               # On remet l'état de pause d'origine.
