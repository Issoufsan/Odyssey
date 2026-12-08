# essai_compagnons.gd : les dialogues du BAC À SABLE DES COMPAGNONS (Lysa Corvain).
# Le format est expliqué en tête de jeu/dialogues/valcreux.gd.
# Lysa : éclaireuse d'élite pragmatique, discrète et protectrice. Elle ne parle jamais de son passé.

extends RefCounted  # Un simple rangement de données (rien à dessiner).

const PERSONNAGES := {
	# ------------------------------------------------------------ LYSA CORVAIN (éclaireuse, capuche bleue, carquois)
	"Lysa": [
		# 1. Première discussion de route : comment marcher et veiller ensemble (une fois, grâce au drapeau).
		{"id": "lysa_route", "si": {"pas_drapeau": "lysa_route"},
			"dire": ["Tu poses encore le pied trop fort. Sur un sol sec, ça s'entend de loin.", "... Si on doit faire route ensemble, garde l'œil sur les lisières."],
			"choix": [
				{"dire": "Montre-moi comment faire.", "drapeau": "lysa_route", "affinite": 1,
					"reponse": ["... Tu mets ta fierté de côté pour apprendre. C'est bien.", "Déroule le pas, sans écraser les feuilles sèches. On verra ça en marchant."]},
				{"dire": "Compris. Je reste attentif.", "drapeau": "lysa_route",
					"reponse": ["Bien. Moins on se fait repérer, plus vite on passe."]},
				{"dire": "D'où tu viens, au juste ?", "drapeau": "lysa_route", "affinite": -1,
					"reponse": ["Ça ne regarde pas le contrat.", "... Reste concentré sur ce qui bouge devant nous."]},
			]},
		# 2. Affinité basse : elle reste froide et garde ses distances.
		{"si": {"affinite_max": 2},
			"dire": ["... Garde tes distances.", "Je remplis ma part du contrat. Rien de plus."]},
		{"si": {"affinite_max": 4},
			"dire": ["On marche, on surveille, on se tait.", "Je n'ai pas signé pour bavarder."]},
		# 3. Conversation débloquée au palier « Ami » (6+) : elle baisse un peu sa garde, sans parler d'elle.
		{"id": "lysa_garde", "si": {"palier_min": "Ami", "pas_drapeau": "lysa_garde"},
			"dire": ["... J'ai l'habitude de travailler seule.", "Mais à deux, on couvre mieux nos angles morts. Ne prends pas la grosse tête."],
			"choix": [
				{"dire": "On se couvre mutuellement.", "drapeau": "lysa_garde", "affinite": 1,
					"reponse": ["... Oui. C'est comme ça qu'on rentre entier.", "Si ça tourne mal, je tiendrai le flanc. Fais-moi confiance."]},
				{"dire": "Pourquoi garder cette capuche ?", "drapeau": "lysa_garde", "affinite": -1,
					"reponse": ["Parce qu'elle coupe du vent. Et des regards.", "... N'insiste pas sur ce qui ne te regarde pas."]},
				{"dire": "Prends juste le temps de souffler.", "drapeau": "lysa_garde",
					"reponse": ["... C'est rare d'entendre ça sur un contrat.", "Tu t'inquiètes toujours pour les gens autour de toi ?"],
					"choix": [
						{"dire": "C'est naturel entre compagnons.", "affinite": 1,
							"reponse": ["... Alors tâche de rester en vie. Pour nous deux."]},
						{"dire": "Un groupe soudé tient plus loin.",
							"reponse": ["Hm. Réaliste, au moins. Allez, on garde le rythme."]},
					]},
			]},
		# 4. Conversation débloquée au palier « Proche » (8+) : tactique en binôme.
		{"id": "lysa_arc", "si": {"palier_min": "Proche", "pas_drapeau": "lysa_arc"},
			"dire": ["... Mes flèches portent loin, mais en sous-sol, la place manque.", "Quand une bête charge droit sur moi, je compte sur ta lame."],
			"choix": [
				{"dire": "Reste près de moi, je tiendrai.", "drapeau": "lysa_arc", "affinite": 1,
					"reponse": ["Pas derrière toi. À deux pas sur le côté, pour l'angle de tir.", "... On forme un bon binôme."]},
				{"dire": "Tu t'en sors très bien seule.", "drapeau": "lysa_arc",
					"reponse": ["Seule, on survit. En équipe, on rentre sans casse.", "Garde ça en tête."]},
			]},
		# 5. Répliques selon la météo (pluie / orage).
		{"si": {"meteo": "pluie", "palier_min": "Ami"},
			"dire": ["La pluie détend la corde de l'arc. J'ai prévu de quoi l'essuyer.", "... Relève ton col. Ce n'est pas le moment de tomber malade."]},
		{"si": {"meteo": "pluie"},
			"dire": ["L'averse couvre les bruits de pas. Les nôtres comme ceux des bêtes.", "Garde les yeux ouverts. Par ce temps, on tire à vue."]},
		# 6. Réplique du soir ou de la nuit.
		{"si": {"moment": ["soir", "nuit"]},
			"dire": ["La lumière baisse. C'est l'heure où les éclaireurs travaillent le mieux.", "Je prends le premier tour de garde si tu veux souffler un peu."]},
		# 7. Répliques selon le palier d'affinité (de jour, par temps calme).
		{"si": {"palier_min": "Lié"},
			"dire": ["... Pas besoin de grands discours entre nous.", "Tant que je tiens mon arc, personne ne te prendra par surprise."]},
		{"si": {"palier_min": "Proche"},
			"dire": ["Tu bouges déjà mieux qu'au début.", "On tient une bonne ligne, tous les deux. Continue comme ça."]},
		{"si": {"palier_min": "Ami"},
			"dire": ["Tu as l'air prêt. Bon, on avance.", "Si tu repères quelque chose sur le flanc, fais-moi juste un signe."]},
		# 8. Réplique par défaut (palier Connaissance).
		{"dire": ["... Tu as besoin de quelque chose ?", "Les routes ne se surveillent pas toutes seules. Allons-y."]},
	],
}
