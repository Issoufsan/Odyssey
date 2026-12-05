# panneau_direction.gd : le texte des PANNEAUX DE DIRECTION, calculé d'après la vraie carte.
# (Demande du 2026-12-06 : « les panneaux ne servent à rien, ils devraient montrer la vraie direction ».)
#
# Comment ? Le panneau connaît sa propre case. Pour chaque endroit à montrer :
#   - chaque SORTIE de la carte (son nom de destination, sa place au bord de la carte),
#   - et quelques LIEUX importants donnés par la carte (« Chez Maître Aldren » et la case de sa porte...),
# on regarde la différence de position entre l'endroit et le panneau :
#   plus à droite que haut/bas → « → », plus à gauche → « ← », plus haut → « ↑ », plus bas → « ↓ ».
# Les endroits qui tombent dans la même direction partagent la même flèche (une flèche par direction).
# Le texte ne peut donc jamais être faux : si on déplace une sortie, le panneau change tout seul.
#
# Exemple : PanneauDirection.poser(zone, Vector2i(24, 18), [["Chez Maître Aldren", Vector2(6, 15)]])
#   → « ↑ La Lisière
#       ← Chez Maître Aldren
#       → La Vieille Route (vers Hautegarde)
#       ↓ Champs et moulin »

class_name PanneauDirection
extends RefCounted

const FLECHES := {Vector2i.UP: "↑", Vector2i.LEFT: "←", Vector2i.RIGHT: "→", Vector2i.DOWN: "↓"}   # Une flèche par direction.
const ORDRE := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]   # L'ordre des lignes sur le panneau.


# Pose un panneau de direction sur une case, avec son texte calculé. Renvoie le décor (ou null si la place est prise).
# lieux : les lieux importants en plus des sorties, sous la forme [[nom, case (Vector2)], ...].
static func poser(z: Zone, c: Vector2i, lieux: Array = [], variante := 0) -> Decor:
	var d := Decor.poser(z, "panneau", c, variante)                    # Le poteau indicateur.
	if d == null:                                                      # Place prise : pas de panneau.
		return null
	var cibles := cibles_de(z, lieux)                                  # Tout ce qu'il doit montrer.
	d.texte_perso = texte(Vector2(c), cibles)                          # Son texte, calculé.
	d.set_meta("cibles", cibles)                                       # (gardé pour le test : chaque flèche est vérifiée)
	d.add_to_group("panneau_direction")                                # (pour retrouver tous les panneaux)
	return d                                                           # Renvoyé.


# Tout ce qu'un panneau doit montrer : les sorties de la carte, puis les lieux donnés. [[nom, position], ...]
static func cibles_de(z: Zone, lieux: Array) -> Array:
	var liste := []                                                    # La liste à remplir.
	for s in z.get_children():                                         # Chaque sortie de la carte...
		if s is Sortie and s.nom_destination != "":
			var milieu := Vector2(s.cases.position) + Vector2(s.cases.size - Vector2i.ONE) / 2.0   # ... son milieu (en cases),
			liste.append([s.nom_destination, milieu])                  # ... avec son nom.
	for l in lieux:                                                    # Puis les lieux importants.
		liste.append([l[0], Vector2(l[1])])
	return liste                                                       # La liste.


# La direction (une des 4) d'un endroit vu depuis le panneau : on garde le plus grand écart.
static func direction(depuis: Vector2, vers: Vector2) -> Vector2i:
	var ecart := vers - depuis                                         # La différence de position.
	if absf(ecart.x) >= absf(ecart.y):                                 # Plutôt de côté :
		return Vector2i.RIGHT if ecart.x > 0 else Vector2i.LEFT        #   à droite ou à gauche.
	return Vector2i.DOWN if ecart.y > 0 else Vector2i.UP               # Plutôt en bas ou en haut.


# Le texte du panneau : une ligne par direction, avec tous les endroits de cette direction.
static func texte(depuis: Vector2, cibles: Array) -> String:
	var par_direction := {}                                            # direction -> les noms.
	for cible in cibles:                                               # Chaque endroit...
		var d := direction(depuis, cible[1])                           # ... sa direction,
		if not par_direction.has(d):
			par_direction[d] = []
		par_direction[d].append(cible[0])                              # ... rangé avec les autres de cette direction.
	var lignes: Array[String] = []                                     # Les lignes du panneau.
	for d in ORDRE:                                                    # Dans l'ordre ↑ ← → ↓...
		if par_direction.has(d):                                       # ... s'il y a quelque chose par là :
			lignes.append(FLECHES[d] + " " + ", ".join(par_direction[d]))   # « → Champs et moulin, Chez Aldren ».
	return "\n".join(lignes)                                           # Une ligne par flèche.
