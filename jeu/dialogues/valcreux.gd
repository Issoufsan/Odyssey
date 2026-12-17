# valcreux.gd : les DIALOGUES des habitants de Valcreux (et des champs, de la Lisière). Moment : AVANT la Crypte.
# Le héros est « le petit d'Aldren », « le Sans-Talent ». Il parle SEULEMENT par des choix (2 ou 3 réponses).
#
# ======================================================================== LE FORMAT (à lire une fois)
# PERSONNAGES = { "Nom affiché" : [ conversation, conversation, ... ] }
# Le jeu prend la PREMIÈRE conversation de la liste dont les conditions (« si ») sont toutes vraies.
#   → Mettre les plus PRÉCISES en haut (un choix important, la pluie...) et les plus générales en bas.
#   → Si AUCUNE ne va, le personnage dit ses répliques habituelles (celles écrites dans sa carte).
#
# UNE CONVERSATION :
#   {"id": "banc",                       # (facultatif) un nom court, pour se souvenir des choix déjà vus
#    "si": {"moment": "matin"},          # (facultatif) les conditions (voir plus bas) ; pas de « si » = toujours
#    "dire": ["Réplique 1.", "Réplique 2."],   # ce qu'il dit (une réplique par appui sur E)
#    "choix": [ choix, choix ],          # (facultatif) 2 ou 3 réponses du héros, après la dernière réplique
#    "une_fois": true}                   # (facultatif) dite une seule fois dans la partie
#
# UN CHOIX (une réponse du héros : à la 1re personne, courte, 40 lettres au plus) :
#   {"dire": "Je vous tiens compagnie.",       # le texte du choix
#    "reponse": ["Hmpf. Assieds-toi."],        # ce que le personnage répond
#    "affinite": 1,                            # son affinité : +1 (♥ au-dessus de sa tête) ou -1 (💢)
#    "affinite_de": {"Maître Aldren": 1},      # l'affinité d'AUTRES personnes (sans réaction visible)
#    "drapeau": "roland_banc",                 # lève un drapeau d'histoire (ou une liste de drapeaux)
#    "enlever_drapeau": "x",                   # baisse un drapeau
#    "quete_commencer": "id",  "quete_avancer": "id",  "quete_etape": ["id", 2],   # les quêtes
#    "objet": ["pain", 1],  "pieces": 5,       # donne un objet / des pièces au héros
#    "si": {...},                              # le choix n'apparaît que si ces conditions sont vraies
#    "une_fois": true,                         # le choix disparaît une fois pris
#    "choix": [ ... ]}                         # d'autres choix juste après la réponse
#   L'affinité, les objets et les pièces ne comptent qu'à la 1re fois (un choix déjà vu est écrit plus pâle).
#
# LES CONDITIONS (dans « si ») : on peut en mettre plusieurs ; une liste [a, b] = l'une ou l'autre.
#   "moment": "matin" / "midi" / "apres_midi" / "soir" / "nuit"   (5h30 / 11h30 / 14h / 18h30 / 21h30)
#   "meteo": "pluie" (pluie ou orage) / "clair" / "nuageux" / "brouillard" / "orage"
#   "jour": 1 (le 1er jour) ;  "jour_min": 3 (à partir du 3e jour)
#   "drapeau": "x" (levé) ;  "pas_drapeau": "x" (pas levé)
#   "souvenir": "chapeau" (le héros a vu cette chose) ;  "pas_souvenir": "cercle"
#   "quete_en_cours": "id" ;  "quete_terminee": "id" ;  "pas_quete": "id" (pas commencée) ;  "quete_etape": ["id", 1]
#   "affinite_min": 6 ;  "affinite_max": 3   (l'affinité, de 0 à 10, de CELUI QUI PARLE)
#   "palier_min": "Ami"   (Brouillé < Distant < Connaissance < Ami < Proche < Lié ; voir amitie.gd)
#   "lieu": "Valcreux" (le nom de la carte : « Valcreux », « La Lisière », « Champs et moulin »...) ;  "pas_lieu"
#   Toutes les conditions ont aussi leur « pas_... » pour moment, meteo et lieu.
# ========================================================================

extends RefCounted  # Un simple rangement de données (rien à dessiner).

const PERSONNAGES := {
	# ------------------------------------------------------------ MAÎTRE ALDREN (le père adoptif ; chez lui, ou chez le doyen)
	# Sa quête (le chapeau de Léna) passe AVANT tout ceci (emotes.gd).
	"Maître Aldren": [
		{"id": "sans_talent", "si": {"pas_drapeau": "aldren_sans_talent"},       # UN VRAI CHOIX (une fois).
			"dire": ["Hmm ? Tu fais une drôle de tête, petit.", "... Roland t'a encore appelé « le Sans-Talent », c'est ça ?"],
			"choix": [
				{"dire": "Il a raison. Je ne sers à rien.", "drapeau": "aldren_sans_talent", "affinite": 1,
					"reponse": ["Hé. Regarde-moi.", "Un Talent, ça ne fait pas un homme. J'ai connu des gens bénis par les dieux qui ne valaient pas un clou."]},
				{"dire": "Un jour, je leur montrerai.", "drapeau": "aldren_sans_talent", "affinite": 1,
					"reponse": ["Ha ! Voilà mon petit.", "Mais pas en allant à la lisière, compris ? Le Bois n'est pas un endroit pour faire ses preuves."]},
				{"dire": "Je me fiche de ce vieux grincheux.", "drapeau": "aldren_sans_talent", "affinite": -1,
					"reponse": ["Hmpf. On ne parle pas comme ça d'un ancien. Roland a ses raisons d'être grincheux.", "... Mais tu as le droit d'avoir de la peine, tu sais."]},
			]},
		{"si": {"palier_min": "Proche"},
			"dire": ["Tu sais, petit... je suis fier de toi.", "Et ne va pas le répéter, hein. J'ai une réputation de vieux bourru à tenir."]},
		{"si": {"meteo": "pluie"},
			"dire": ["Sale temps. Mon genou me l'avait dit dès ce matin.", "Reste au sec, petit. Et ne traîne pas dehors."]},
		{"si": {"moment": ["soir", "nuit"]},
			"dire": ["Il est tard. Va te coucher, petit. Demain, il y a du travail."]},
		{"si": {"moment": "matin", "pas_lieu": "Valcreux"},
			"dire": ["Bien dormi ? Il y a du pain sur la table... enfin, s'il en reste.", "Mange, et va donner un coup de main au village."]},
	],
	# ------------------------------------------------------------ MÈRE ODILE (la boulangère ; elle vend dans sa boulangerie)
	"Mère Odile": [
		{"id": "brioche", "si": {"pas_drapeau": "odile_brioche"},                 # UN VRAI CHOIX (une fois).
			"dire": ["Oh, mon petit ! Tiens, goûte-moi ça : la première brioche aux pommes de la saison.", "Alors ? Dis-moi franchement."],
			"choix": [
				{"dire": "Délicieuse ! La meilleure du village.", "drapeau": "odile_brioche", "affinite": 1,
					"reponse": ["Flatteur, va ! ... Mais ça me fait plaisir."]},
				{"dire": "Un peu trop cuite, non ?", "drapeau": "odile_brioche", "affinite": -1,
					"reponse": ["Trop cuite ?! ...", "Hmpf. Bon. Peut-être un tout petit peu. Sur le dessous."]},
				{"dire": "J'en garde pour Aldren ?", "drapeau": "odile_brioche", "affinite": 1, "objet": ["pain", 1],
					"reponse": ["Quel bon petit ! Tiens, prends aussi une miche : il oublie toujours la sienne."]},
			]},
		{"si": {"palier_min": "Ami"},
			"dire": ["Mon petit préféré ! Le pain est encore tout chaud, sers-toi des yeux."]},
		{"si": {"meteo": "pluie"},
			"dire": ["Avec ce temps humide, la pâte lève mal... et les clients restent chez eux."]},
		{"si": {"moment": "nuit"},
			"dire": ["Il est bien tard pour du pain, mon petit ! Reviens demain matin."]},
	],
	# ------------------------------------------------------------ LÉNA (sa quête du chapeau passe AVANT : emotes.gd, donnees_quetes.gd)
	"Léna": [
		{"id": "vent", "si": {"pas_quete": "chapeau_lena", "pas_drapeau": "lena_vent"},   # UN VRAI CHOIX (avant la quête).
			"dire": ["Dis... tu crois que le vent emporte les chapeaux exprès ?"],
			"choix": [
				{"dire": "Oui. Il adore les chapeaux rouges.", "drapeau": "lena_vent", "affinite": 1,
					"reponse": ["Hi hi ! Alors je vais lui en tricoter un, rien que pour lui."]},
				{"dire": "Tu n'as qu'à mieux le tenir.", "drapeau": "lena_vent", "affinite": -1,
					"reponse": ["... Méchant. Je le tenais bien, d'abord !"]},
				{"dire": "Tu veux que je t'aide ?", "drapeau": "lena_vent", "affinite": 1,
					"reponse": ["C'est gentil... Mais Maître Aldren te cherchait, tu sais. Va le voir d'abord !"]},
			]},
		{"si": {"quete_etape": ["chapeau_lena", 1]},                             # Pendant qu'on cherche le chapeau.
			"dire": ["Tu l'as trouvé ? ... Non ?", "Le vent l'a emporté vers le potager de Maître Aldren, à l'ouest après le pont. Il est rouge, avec un ruban !"]},
		{"si": {"meteo": "pluie", "pas_moment": ["soir", "nuit"]},
			"dire": ["Il pleut... Mon chapeau va être tout mouillé, où qu'il soit."]},
	],
	# ------------------------------------------------------------ ROLAND (le vieux grincheux, sur son banc)
	"Roland": [
		{"id": "banc", "si": {"pas_drapeau": "roland_banc", "lieu": "Valcreux"},  # UN VRAI CHOIX (une fois).
			"dire": ["Hmpf. Encore toi.", "Un Sans-Talent qui traîne, au lieu d'aider à la forge..."],
			"choix": [
				{"dire": "Je peux m'asseoir avec vous ?", "drapeau": "roland_banc", "affinite": 1,
					"reponse": ["... Hmpf. Le banc est à tout le monde.", "Mais tu te tais. Les jeunes parlent trop."]},
				{"dire": "Vous étiez quoi, vous, avant ?", "drapeau": "roland_banc", "affinite": 1,
					"reponse": ["Moi ? Soldat. Trente ans aux Cols, contre les bêtes des Brèches.", "Mon Talent ? « Tenir bon ». Ça n'a l'air de rien. Ça m'a gardé en vie."]},
				{"dire": "Vous êtes toujours aussi aimable ?", "drapeau": "roland_banc", "affinite": -1,
					"reponse": ["Insolent ! De mon temps, on respectait les anciens !"]},
			]},
		{"si": {"affinite_max": 3},
			"dire": ["Hmpf. Passe ton chemin."]},
		{"si": {"palier_min": "Ami", "lieu": "Valcreux"},
			"dire": ["Ah, c'est toi. Assieds-toi, petit. Le banc est assez grand pour deux.", "... Et ne dis rien. On est bien, là."]},
		{"si": {"meteo": "pluie"},
			"dire": ["Hmpf. La pluie. Mes vieux os la sentaient venir depuis hier."]},
		{"si": {"moment": "matin", "lieu": "Valcreux"},
			"dire": ["Le matin, je regarde qui travaille et qui traîne.", "Devine dans quelle colonne tu es."]},
	],
	# ------------------------------------------------------------ BRAM (le maraîcher bavard) : des NOUVELLES à choisir (on peut revenir)
	"Bram": [
		{"id": "nouvelles", "si": {"lieu": "Valcreux", "pas_moment": ["soir", "nuit"], "pas_meteo": "pluie"},
			"dire": ["Tiens, le petit d'Aldren ! Tu veux les nouvelles du jour ?"],
			"choix": [
				{"dire": "Quoi de neuf à Hautegarde ?",
					"reponse": ["La Guilde cherche des porteurs pour ses expéditions. Des costauds, hein. Pas pour toi !", "Ha ha ! Je plaisante. ... À moitié."]},
				{"dire": "Il se passe quoi, à la lisière ?",
					"reponse": ["Willem dit qu'on entend des choses, la nuit, du côté de la Crypte.", "Moi, je dis que c'est le vent. Mais je ne vais pas vérifier !"]},
				{"dire": "Une autre fois, Bram.",
					"reponse": ["Comme tu veux ! Mais les nouvelles, ça n'attend pas, hein."]},
			]},
		{"si": {"meteo": "pluie"},
			"dire": ["Avec cette pluie, mes salades sont contentes. Moi, beaucoup moins."]},
	],
	# ------------------------------------------------------------ MIRA (la marchande du marché)
	"Mira": [
		{"si": {"palier_min": "Ami"},
			"dire": ["Te voilà ! Je t'ai gardé une pomme bien rouge...", "Non, je plaisante : elles sont toutes vendues. Mais l'intention y était !"]},
		{"si": {"meteo": "pluie"},
			"dire": ["Pluie ou pas, le marché reste ouvert ! Bon... j'ai mis une bâche."]},
		{"si": {"moment": "midi"},
			"dire": ["Ma pause ! Le meilleur moment de la journée.", "Avec la fermeture, bien sûr."]},
	],
	# ------------------------------------------------------------ SANA (la petite-fille de la mère Ysolde)
	"Sana": [
		{"id": "bois", "si": {"pas_drapeau": "sana_bois", "pas_moment": ["soir", "nuit"]},   # UN VRAI CHOIX (une fois).
			"dire": ["Dis... tu es déjà allé dans le Bois des Murmures, toi ?"],
			"choix": [
				{"dire": "Jamais. Willem garde la route.", "drapeau": "sana_bois",
					"reponse": ["Tant mieux. Ma grand-mère dit que les arbres écoutent ce qu'on dit."]},
				{"dire": "Pas encore...", "drapeau": ["sana_bois", "sana_inquiete"],
					"reponse": ["« Pas encore » ?! Tu ne vas pas y aller, hein ?", "Ma grand-mère dit qu'on n'en revient pas toujours."]},
				{"dire": "Ça te fait peur ?", "drapeau": "sana_bois", "affinite": 1,
					"reponse": ["Un peu... La nuit, j'entends comme des chuchotements, là-bas.", "Ne le dis pas à ma grand-mère, d'accord ?"]},
			]},
		{"si": {"drapeau": "sana_inquiete"}, "une_fois": true,                    # (Elle s'en souvient, une fois.)
			"dire": ["Tu n'es pas allé dans le Bois, hein ? J'ai fait un cauchemar, cette nuit..."]},
		{"si": {"meteo": "pluie", "pas_moment": ["soir", "nuit"]},
			"dire": ["Il pleut ! Les escargots sortent. J'en ai compté vingt-trois."]},
	],
	# ------------------------------------------------------------ WILLEM (le garde de la Lisière)
	"Willem": [
		{"id": "poste", "si": {"pas_drapeau": "willem_poste", "pas_moment": "nuit"},   # UN VRAI CHOIX (une fois).
			"dire": ["Halte-là, petit. Qu'est-ce qui t'amène si près du Bois ?"],
			"choix": [
				{"dire": "Je me promène, c'est tout.", "drapeau": "willem_poste",
					"reponse": ["Alors promène-toi du côté du village. Ici, c'est la route de la Brèche."]},
				{"dire": "Je veux voir la Crypte.", "drapeau": "willem_poste", "affinite": -1,
					"reponse": ["Certainement pas ! Une Brèche, ce n'est pas un jeu.", "Rang E ou pas, des gens en sont revenus en morceaux. Ordre de la Guilde : personne n'y va seul."]},
				{"dire": "Je vous tiens compagnie.", "drapeau": "willem_poste", "affinite": 1,
					"reponse": ["Ha ! Ça, ça ne se refuse pas. Les journées sont longues, à ce poste.", "Aldren aussi me tenait compagnie, dans le temps. Avant son genou."]},
			]},
		{"si": {"meteo": "pluie"},
			"dire": ["Cette pluie... Le Bois boit, et il grandit.", "On dirait qu'il se rapproche un peu plus chaque année."]},
		{"si": {"palier_min": "Ami", "pas_moment": "nuit"},
			"dire": ["Te revoilà, petit. Toujours personne sur la route. Tant mieux.", "Pas sans la Guilde, hein. Je te connais."]},
	],
	# ------------------------------------------------------------ GILLES (le valet de ferme, champs et moulin)
	"Gilles": [
		{"si": {"meteo": "pluie"},
			"dire": ["La pluie ? Parfait : pas besoin d'arroser.", "Je retourne à ma sieste... euh, à ma surveillance."]},
		{"si": {"moment": "matin"},
			"dire": ["Je désherbe, je désherbe...", "Enfin, je réfléchis à la meilleure façon de désherber. C'est presque pareil."]},
	],
	# ------------------------------------------------------------ MÈRE YSOLDE (dans sa cabane, à la Lisière)
	# Quand le héros a vu le cercle de champignons, elle dit ses répliques « après » (lisiere.gd) : d'où « pas_souvenir ».
	"Mère Ysolde": [
		{"si": {"pas_souvenir": "cercle", "meteo": "pluie"},
			"dire": ["La pluie... Les champignons de la Lisière vont pousser, cette nuit.", "Et pas seulement eux, mon petit."]},
		{"si": {"pas_souvenir": "cercle", "moment": ["soir", "nuit"]},
			"dire": ["Il fait noir, dehors. Ferme bien la porte derrière toi, mon petit.", "Et ne passe pas par le Bois pour rentrer."]},
	],
	# ------------------------------------------------------------ LES AUTRES (seulement la pluie)
	"Joren l'apprenti": [
		{"si": {"meteo": "pluie"}, "dire": ["Avec la pluie, le feu de la forge crache et fume.", "Maître Brunn va encore râler..."]},
	],
	"Frère Anselme": [
		{"si": {"meteo": "pluie"}, "dire": ["Même la pluie est une prière, mon enfant. Celle du ciel pour la terre."]},
	],
	"Hugo l'aubergiste": [
		{"si": {"meteo": "pluie"}, "dire": ["La pluie, c'est bon pour les affaires : tout le monde vient se sécher ici !"]},
	],
	"Pia": [
		{"si": {"meteo": "pluie"}, "dire": ["Ma barque en papier a coulé... La pluie, c'est nul !"]},
	],
}
