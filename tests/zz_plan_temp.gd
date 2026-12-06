extends Node
func _ready():
	await get_tree().process_frame
	var z = load("res://jeu/cartes/valcreux/interieurs/chapelle.tscn").instantiate()
	add_child(z)
	var vues := {z.case_entree(): true}
	var file := [z.case_entree()]
	while not file.is_empty():
		var c: Vector2i = file.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if not vues.has(n) and z.est_libre(n) and z.sortie_a(n) == null:
				vues[n] = true
				file.append(n)
	var p: Rect2i = z.rect_plancher()
	for y in range(p.position.y, p.end.y):
		var l := ""
		for x in range(p.position.x, p.end.x):
			var o = z.occupants.get(Vector2i(x, y))
			l += "r" if vues.has(Vector2i(x,y)) else ("A" if o is Autel else ("P" if o is Pnj else ("." if z.est_libre(Vector2i(x,y)) else "#")))
		print(l)
	get_tree().quit()
