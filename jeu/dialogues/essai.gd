# essai.gd : des dialogues d'essai pour les tests (test_dialogues ; leur bac à sable est effacé depuis le 18/12).
# Le format est expliqué en tête de jeu/dialogues/valcreux.gd. Trois personnages de démonstration :
#   - Pell le bavard : un VRAI CHOIX (3 réponses), qui fait monter ou baisser l'affinité (♥ ou 💢) ;
#   - Dame Horace : des répliques qui changent selon le MOMENT de la journée et la PLUIE (² puis essai 1/2) ;
#   - Nella : ce qu'elle dit dépend de l'AFFINITÉ (Inconnu → Lié), et un choix qui ne s'ouvre qu'entre amis.

extends RefCounted  # Un simple rangement de données.

const PERSONNAGES := {
	# PELL : une question à 3 réponses. On peut la reposer (touche 4 = tout recommencer) ; les réponses déjà
	# choisies s'écrivent plus pâles, et leur affinité ne compte qu'une fois.
	"Pell": [
		{"id": "question",
			"dire": ["Salut ! Moi, c'est Pell. On dit que tu es le Sans-Talent du village...", "C'est vrai, ce qu'on raconte ?"],
			"choix": [
				{"dire": "Oui. Et alors ?",                                   # Une réponse franche : il apprécie.
					"reponse": ["Ha ! J'aime les gens francs. Sans Talent, mais pas sans courage."], "affinite": 1},
				{"dire": "Occupe-toi de tes affaires.",                       # Une réponse sèche : il se vexe.
					"reponse": ["Oh là... Pardon d'avoir demandé."], "affinite": -1},
				{"dire": "Pose-moi une autre question.",                      # Un 2e choix, juste après.
					"reponse": ["D'accord ! Tu préfères le pain ou les gâteaux ?"],
					"choix": [
						{"dire": "Le pain, bien chaud.", "reponse": ["Moi aussi ! Tiens, j'en ai un de trop."], "objet": ["pain", 1], "affinite": 1},
						{"dire": "Les gâteaux, évidemment.", "reponse": ["Bon choix. Mais je n'en ai pas, désolé !"]},
					]},
			]},
	],
	# DAME HORACE : la 1re conversation dont les conditions sont vraies est dite (l'ordre compte : la pluie d'abord).
	"Dame Horace": [
		{"si": {"meteo": "pluie"}, "dire": ["Quelle pluie ! Je ne sors pas sans mon châle. (condition : météo = pluie)"]},
		{"si": {"moment": "matin"}, "dire": ["Bonjour ! Le matin, je compte mes poules. (condition : moment = matin)"]},
		{"si": {"moment": "midi"}, "dire": ["Il est midi, la soupe chauffe. (condition : moment = midi)"]},
		{"si": {"moment": "apres_midi"}, "dire": ["L'après-midi, je tricote au soleil. (condition : moment = apres_midi)"]},
		{"si": {"moment": "soir"}, "dire": ["Bonsoir ! Le soleil se couche déjà. (condition : moment = soir)"]},
		{"dire": ["Il fait nuit noire... Rentre vite chez toi. (aucune condition : ce qu'elle dit sinon)"]},
	],
	# NELLA : selon l'affinité (² puis essai 3 = +1, essai 5 = -1). Le choix « confidence » n'apparaît qu'au palier « Ami ».
	"Nella": [
		{"si": {"affinite_max": 2}, "dire": ["... Je n'ai rien à te dire. (palier : Brouillé)"]},
		{"si": {"affinite_max": 4}, "dire": ["Hmm. Qu'est-ce que tu veux ? (palier : Distant)"]},
		{"si": {"palier_min": "Lié"}, "dire": ["Te voilà ! Mon ami le plus cher. (palier : Lié)"]},
		{"id": "confidence", "si": {"palier_min": "Ami"},
			"dire": ["Ah, c'est toi ! Je peux te confier quelque chose ? (palier : Ami ou Proche)"],
			"choix": [
				{"dire": "Bien sûr, je t'écoute.", "reponse": ["J'ai peur du Bois, la nuit. Ne le dis à personne !"], "affinite": 1},
				{"dire": "Pas maintenant, désolé.", "reponse": ["Oh. Une autre fois, alors."]},
			]},
		{"dire": ["Bonjour. On ne se connaît pas beaucoup, toi et moi. (palier : Connaissance)"]},
	],
}
