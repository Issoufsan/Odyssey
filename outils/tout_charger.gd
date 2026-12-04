# tout_charger.gd : charge TOUS les scripts et scènes du jeu, pour faire apparaître les erreurs
# (utilisé par le contrôle automatique de Claude Code après chaque modification).
# Lancement : godot --headless --path . res://outils/tout_charger.tscn
# (une vraie scène : les systèmes globaux Horloge, Reglages... sont chargés, pas de fausses erreurs)
extends Node


func _ready() -> void:
	var n := _charger("res://jeu") + _charger("res://tests")
	print("CHARGES : %d fichiers" % n)
	get_tree().quit()


# Charge chaque .gd et .tscn du dossier (et des sous-dossiers). Renvoie le nombre de fichiers.
func _charger(dossier: String) -> int:
	var n := 0
	for sous in DirAccess.get_directories_at(dossier):
		n += _charger(dossier + "/" + sous)
	for f in DirAccess.get_files_at(dossier):
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			load(dossier + "/" + f)
			n += 1
	return n
