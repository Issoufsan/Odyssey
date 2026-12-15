# reves.gd : les RÊVES du héros (choix d'Issouf, 14/12 : « certaines nuits, un rêve court, lié à l'histoire »).
# Textes écrits par Gemini (docs/brouillons/reves_prologue.md), à relire par Issouf : les corriger ICI.
# Un rêve vient UNE seule fois, la première nuit après son moment de l'histoire (son drapeau, levé par la scène).
# Dans un bac à sable (jeu/essai/), les rêves viennent l'un après l'autre, sans drapeau, pour les essayer.

class_name Reves     # Utilisable partout sous le nom « Reves ».
extends RefCounted   # De simples données et règles.

const DUREE_MIN := 4.0   # Une sieste de moins de 4 heures : pas de rêve.

# Chaque rêve : son nom, le drapeau d'histoire qui le permet, et ses phrases (60 lettres au plus, une par une).
const LISTE := [
	{"id": "clairiere", "drapeau": "prologue_3", "phrases": ["Tu marches dans une forêt sans bruit.",
		"Les feuilles sous tes pas sont froides.", "Au loin, une lumière pâle tremble.", "Tu tends la main, mais elle recule."]},
	{"id": "chemin", "drapeau": "prologue_4", "phrases": ["Tu portes un sac trop lourd pour toi.",
		"Des voix rient derrière ton dos.", "Quand tu te retournes, il n'y a personne.", "Le sentier devant toi s'enfonce sous terre."]},
	{"id": "brume", "drapeau": "prologue_5", "phrases": ["Tu cours dans une brume épaisse.",
		"Des ombres grondent tout près de toi.", "Tu cherches un visage ami, en vain.", "Le sol devient mou sous tes bottes."]},
	{"id": "herse", "drapeau": "prologue_6", "phrases": ["Une grille de fer tombe devant toi.",
		"Tu frappes le métal sans faire de bruit.", "La pierre se fissure sous tes pieds.", "Tu tombes longtemps dans le noir."]},
	{"id": "eveil", "drapeau": "prologue_7", "phrases": ["Des signes brillent sur un mur froid.",
		"Une main de pierre se lève dans l'ombre.", "Ton cœur bat au rythme des glyphes.", "Quelque chose s'éveille en toi."]},
	{"id": "yeux_or", "drapeau": "prologue_8", "phrases": ["Tu vois des feuilles qui brillent doucement.",
		"Deux yeux d'or s'ouvrent dans la nuit.", "Un chiffre gravé luit sur la pierre.", "Tu rentres chez toi sous les étoiles."]},
]

static var essai := 0    # Bacs à sable : le numéro du prochain rêve à montrer.


# Les phrases du rêve de cette nuit (liste vide = une nuit sans rêve). Le rêve est alors marqué comme vu (et sauvegardé).
static func de_la_nuit(zone: Node, heures: float) -> Array:
	if heures < DUREE_MIN:                                          # Trop court pour rêver.
		return []
	if zone and zone.scene_file_path.begins_with("res://jeu/essai/"):   # Bac à sable : chacun son tour.
		essai += 1
		return LISTE[(essai - 1) % LISTE.size()]["phrases"]
	for r in LISTE:                                                 # Le jeu : le premier rêve permis et pas encore vu.
		var vu: String = "reve_" + r["id"]                          # (retenu avec les drapeaux : donc sauvegardé)
		if Dialogues.drapeaux.get(r["drapeau"], false) and not Dialogues.drapeaux.get(vu, false):
			Dialogues.drapeaux[vu] = true
			return r["phrases"]
	return []
