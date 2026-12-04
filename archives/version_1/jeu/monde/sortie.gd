# sortie.gd : une sortie de carte (le bout d'une route, l'entrée d'une forêt...).
# Quand le héros marche dessus, on lui demande s'il veut vraiment partir. Si oui : écran de chargement.

class_name Sortie  # Nom du script, utilisable partout sous le nom "Sortie".
extends Node2D    # Un élément du monde 2D.

@export var destination := ""                     # Le lieu où mène la sortie (ex : "foret_est", voir voyage.gd).
@export var arrivee := ""                         # Le Lieu où le héros apparaît là-bas (ex : "entree_ouest").
@export var cases: Array[Vector2i] = [Vector2i.ZERO]  # Les cases de la sortie (relatives à sa position).

var deja_demande := false                         # Vrai tant que le héros reste sur la sortie (on ne redemande pas).


# Appelée à chaque image : le héros est-il sur la sortie ?
func _process(_delta: float) -> void:
	var heros = get_tree().get_first_node_in_group("joueur")
	if heros == null or heros.en_mouvement or Voyage.en_cours or Dialogue.est_ouvert:
		return
	var ancrage := Vector2i((position / Carte.TAILLE_CASE).floor())
	var dessus: bool = (heros.case - ancrage) in cases
	if not dessus:
		deja_demande = false                      # Il est reparti : on pourra redemander.
		return
	if deja_demande:
		return
	deja_demande = true
	var infos: Dictionary = Voyage.LIEUX.get(destination, {})
	var nom: String = infos.get("titre", destination)
	var reponse := await Dialogue.choisir("", "La route continue vers : %s.\nVeux-tu y aller ?" % nom, ["Oui, en route !", "Pas maintenant"])
	Dialogue.fermer()
	if reponse == 0:
		Voyage.aller_a(destination, arrivee)
