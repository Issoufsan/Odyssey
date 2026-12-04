# lumiere_du_jour.gd : assombrit la carte la nuit et la colore au lever et au coucher du soleil.
# Un "CanvasModulate" teinte tout ce qui est dessiné dans le monde (mais pas les menus ni les dialogues).

extends CanvasModulate  # CanvasModulate = un filtre de couleur posé sur toute la carte.

# Les couleurs du ciel selon l'heure. Chaque ligne : [heure en minutes, couleur].
# Entre deux lignes, la couleur change progressivement.
const ETAPES := [
	[0, Color(0.30, 0.33, 0.55)],          # 00:00 : nuit (bleu sombre)
	[5 * 60, Color(0.30, 0.33, 0.55)],     # 05:00 : toujours la nuit
	[6 * 60 + 30, Color(1.0, 0.85, 0.75)], # 06:30 : lever du soleil (rosé)
	[8 * 60, Color(1.0, 1.0, 1.0)],        # 08:00 : plein jour (aucun filtre)
	[18 * 60, Color(1.0, 1.0, 1.0)],       # 18:00 : toujours le plein jour
	[19 * 60 + 30, Color(1.0, 0.75, 0.6)], # 19:30 : coucher du soleil (orangé)
	[21 * 60, Color(0.30, 0.33, 0.55)],    # 21:00 : la nuit tombe
	[24 * 60, Color(0.30, 0.33, 0.55)],    # 24:00 : nuit (pour boucler la journée)
]


# Appelée à chaque image : on calcule la couleur qui correspond à l'heure actuelle.
func _process(_delta: float) -> void:
	var maintenant: float = Horloge.minutes_ecoulees          # L'heure actuelle, en minutes.
	for i in ETAPES.size() - 1:                               # On cherche entre quelles étapes on se trouve.
		var debut: Array = ETAPES[i]                          # L'étape juste avant maintenant,
		var fin: Array = ETAPES[i + 1]                        # et l'étape juste après.
		if maintenant >= debut[0] and maintenant <= fin[0]:   # Si l'heure est entre les deux :
			var avancement: float = (maintenant - debut[0]) / float(fin[0] - debut[0])  # de 0 (début) à 1 (fin),
			color = debut[1].lerp(fin[1], avancement) * Meteo.teinte  # on mélange les deux couleurs, assombries par la météo.
			return                                            # Trouvé : on s'arrête là.
