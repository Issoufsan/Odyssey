# rune_remise.gd : une PIERRE À RUNE qui REMET les caisses d'une énigme à leur place de départ.
# Décision du 08/12 (une caisse poussée contre un mur restait coincée) : on peut TIRER (F), et dans les énigmes
# une rune « Remettre » ramène les caisses au début. Pas de remise automatique partout : dans un village, ça se verrait.
# Pour en poser une : RuneRemise.poser(zone, case, [caisse1, caisse2...]) : elle retient où chaque caisse commence.
# E devant la pierre : chaque caisse revient sur sa case de départ (si cette case est libre ; sinon elle reste et
# la pierre le dit). Une petite rune bleue brille sur la pierre, et s'illumine un instant quand on s'en sert.

class_name RuneRemise   # Utilisable partout sous le nom « RuneRemise ».
extends Node2D          # Le dessin de la rune (posé sur la pierre).

const COULEUR := Color(0.55, 0.8, 1.0)              # Le bleu de la rune (calme).
const COULEUR_FORTE := Color(0.9, 0.97, 1.0)        # Quand on s'en sert : presque blanche.
const MESSAGE_FAIT := "Les caisses reviennent à leur place."
const MESSAGE_GENE := "Quelque chose gêne : une caisse ne peut pas revenir."
const MESSAGE_RIEN := "Tout est déjà à sa place."

var pierre: Decor                                   # La pierre levée qui porte la rune.
var caisses: Array = []                             # Les caisses suivies : [[caisse, case de départ], ...].
var eclat := 0.0                                    # L'illumination (1 = au plus fort, retombe à 0).


# Pose la pierre à rune sur cette case, pour ces caisses (leur case actuelle = leur départ). Renvoie la rune (ou null).
static func poser(z: Zone, c: Vector2i, objets: Array) -> RuneRemise:
	var p := Decor.poser(z, "menhir", c, 0)            # La pierre levée (refusée si la place est prise).
	if p == null:
		return null
	var r := RuneRemise.new()                          # La rune, dessinée sur la pierre...
	r.name = "RuneRemise"
	r.pierre = p
	for o in objets:                                   # ... qui retient le départ de chaque caisse.
		if o != null:
			r.caisses.append([o, o.case_objet()])
	p.add_child(r)
	p.verbe_perso = "Remettre"                         # « [E] Remettre » au-dessus de la pierre...
	p.sur_action = r.remettre                          # ... E : les caisses reviennent.
	return r


# E devant la pierre : chaque caisse revient sur sa case de départ. Renvoie le message montré.
func remettre() -> String:
	var deplacees := 0                                 # Combien sont revenues...
	var genees := 0                                    # ... et combien n'ont pas pu.
	for paire in caisses:
		var o = paire[0]
		var depart: Vector2i = paire[1]
		if not is_instance_valid(o) or o.zone == null or o.en_glisse:   # (partie, ou en train de glisser : on la laisse)
			continue
		var ici: Vector2i = o.case_objet()
		if ici == depart:                              # Déjà à sa place.
			continue
		if not ObjetMobile.case_libre_pour_objet(o.zone, depart):   # Sa place est prise (le héros dessus, une autre caisse...).
			genees += 1
			continue
		o._changer_case(ici, depart)                   # Elle quitte sa case et reprend la sienne...
		o.position = Vector2(depart.x * ObjetMobile.CASE, (depart.y + 1) * ObjetMobile.CASE)   # ... d'un coup (magie de la rune).
		deplacees += 1
	var texte := MESSAGE_GENE if genees > 0 else (MESSAGE_FAIT if deplacees > 0 else MESSAGE_RIEN)
	if deplacees > 0:                                  # Quelque chose a bougé :
		eclat = 1.0                                    #   la rune s'illumine,
		set_process(true)
		if Sons.has_method("jouer_effet"):
			Sons.jouer_effet("menu_valider", 0.7)      #   un petit son clair,
		var ombres := pierre.zone.get_node_or_null("Ombres") if pierre.zone else null
		if ombres:                                     #   (les ombres des caisses suivent)
			ombres._a_recenser = true
	if pierre.zone:
		MessageFlottant.montrer(pierre.zone, pierre.position + Vector2(16, -64), texte)
	queue_redraw()
	return texte


func _process(delta: float) -> void:
	eclat = maxf(eclat - delta * 1.5, 0.0)             # L'illumination retombe doucement...
	queue_redraw()
	if eclat <= 0.0:
		set_process(false)                             # ... puis on se rendort.


# La rune : une petite flèche qui tourne en rond (« revenir »), gravée au milieu de la pierre.
func _draw() -> void:
	var c := COULEUR.lerp(COULEUR_FORTE, eclat)        # Bleue, plus claire quand elle s'illumine.
	var centre := Vector2(12, -30)                     # (le milieu de la pierre levée, 24 px de large)
	draw_arc(centre, 5.0, PI * 0.2, PI * 1.8, 12, c, 1.0)          # Le rond presque fermé...
	draw_line(centre + Vector2(4, -3), centre + Vector2(6, -6), c, 1.0)   # ... et la pointe de la flèche.
	draw_line(centre + Vector2(4, -3), centre + Vector2(1, -4), c, 1.0)
	if eclat > 0.0:                                    # Un halo quand elle s'illumine.
		draw_circle(centre, 8.0 * eclat + 2.0, Color(COULEUR_FORTE, 0.25 * eclat))
