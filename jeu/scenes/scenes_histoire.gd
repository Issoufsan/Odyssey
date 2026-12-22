# scenes_histoire.gd : les SCÈNES ANIMÉES de l'histoire, écrites UNE SEULE FOIS ici (listes d'étapes pour Cinematique).
# Elles servent à deux endroits :
#   - le bac à sable des scènes (F2, chemin du sud, touche 1) : pour les essayer ;
#   - « Commencer l'histoire » dans le menu de départ (jeu/jeu.gd) : pour de vrai.

class_name ScenesHistoire   # Utilisable partout sous le nom "ScenesHistoire".
extends RefCounted          # Une simple boîte à fonctions (rien à afficher).


# Le prologue, étape 1 (bible/03_scenario.md) : « un ciel qui se fend, sept lumières qui éclatent, une voix de femme :
# « Pardonnez-nous. » Noir. Puis Valcreux, au matin. »
#   "temoin"     : le nom d'un villageois de la carte qui regarde le ciel à la fin (« » = personne) ;
#   "entre_deux" : une fonction jouée PENDANT LE NOIR, juste avant le matin (ex : le créateur de personnage).
static func ouverture(temoin := "", entre_deux := Callable()) -> Array:
	var etapes := [
		["fondu", "vers_noir", 0.8],                                     # L'écran devient noir...
		["appeler", func(): Horloge.regler(23.5)],                       # ... il fait nuit noire...
		["ciel_nocturne"],                                               # ... le ciel étoilé au-dessus de Valcreux qui dort.
		["fondu", "depuis_noir", 2.0],                                   # Le ciel apparaît doucement.
		["attendre", 1.5],                                               # Un moment de calme (les étoiles scintillent).
		["ensemble", [["ciel_se_fend", 3.0], ["tremblement", 1.5, 3.0]]],   # Le ciel se fend, la terre tremble un peu...
		["attendre", 0.6],                                               # ... un silence...
		["ensemble", [["flash", Color(1.0, 0.95, 0.85), 0.6], ["tremblement", 4.0, 1.0], ["sept_lumieres", 4.5]]],   # ... et sept lumières éclatent !
		["texte_ecran", "« Pardonnez-nous. »", 4.0],                     # Une voix de femme.
		["fondu", "vers_noir", 1.5],                                     # Noir.
		["fin_effets"],                                                  # (Le ciel s'en va, derrière le noir.)
	]
	if entre_deux.is_valid():                                            # Quelque chose à faire pendant le noir ?
		etapes.append(["appeler", entre_deux])                           # (La scène attend que ce soit fini.)
	etapes.append_array([
		["appeler", func(): Horloge.regler(7.0)],                        # Le matin se lève...
		["zoom", 1.5, 0.0],                                              # ... la caméra, tout près du héros...
		["camera_vers", "heros", 0.0],                                   # ... et centrée sur lui...
		["attendre", 0.8],                                               # ... un instant de noir...
		["texte_ecran", "Valcreux, au matin.", 2.6],                     # ... « Valcreux, au matin. »
		["ensemble", [["fondu", "depuis_noir", 2.0], ["zoom", 1.0, 3.0]]],   # L'image revient en reculant doucement.
		["emote", "heros", "...", 1.4],                                  # Le héros se réveille, encore perdu...
	])
	if temoin != "":                                                     # Un villageois regarde le ciel ?
		etapes.append(["tourner", temoin, "haut"])                       # ... il regarde le ciel...
		etapes.append(["emote", temoin, "?", 1.2])                       # ... sans comprendre.
	etapes.append(["camera_heros", 0.6])                                 # La caméra revient au héros : à lui de jouer.
	return etapes


# L'éveil de Sept dans l'alcôve de la crypte (bible/00_document_maitre.md, « Rencontre avec Sept »).
#   "case_entree"   : case de départ de la caméra (et du héros) à l'entrée de la crypte ;
#   "case_approche" : case où le héros s'avance près du lit de feuilles luminescentes ;
#   "case_gravure"  : case du chiffre « VII » gravé au mur, près de Sept ;
#   "sur_coucher"   : fonction optionnelle pour allonger Sept au début (et replacer le héros) ;
#   "sur_reveil"    : fonction optionnelle pour animer le lever de Sept ;
#   "sept_nom"      : nom du nœud de Sept dans la carte (par défaut "Sept").
static func eveil_sept(
	case_entree := Vector2i(9, 11),
	case_approche := Vector2i(9, 8),
	case_gravure := Vector2i(11, 3),
	sur_coucher := Callable(),
	sur_reveil := Callable(),
	sept_nom := "Sept"
) -> Array:
	var etapes := [
		["fondu", "vers_noir", 0.0],                                     # L'écran est noir dès le début...
	]
	if sur_coucher.is_valid():                                           # ... Sept est endormie dans son lit de feuilles...
		etapes.append(["appeler", sur_coucher])                          # ... et le héros attend à l'entrée.
	etapes.append_array([
		["zoom", 1.15, 0.0],                                             # Légèrement rapproché de l'entrée...
		["camera_vers", case_entree, 0.0],                               # ... avant de dévoiler la salle.
		["attendre", 1.2],                                               # Un instant de silence dans le noir.
		["fondu", "depuis_noir", 2.5],                                   # L'alcôve apparaît doucement.
		["attendre", 1.2],                                               # Le joueur découvre la crypte.
		["ensemble", [["camera_vers", sept_nom, 4.5], ["zoom", 1.35, 4.5]]],   # La caméra glisse vers Sept endormie.
		["attendre", 2.0],                                               # On la voit sommeiller dans les feuilles luminescentes.
		["ensemble", [["camera_vers", "heros", 1.5], ["zoom", 1.15, 1.5]]],   # Retour sur le héros à l'entrée.
		["ensemble", [["camera_vers", sept_nom, 1.8], ["deplacer", "heros", [case_approche], 72.0]]],   # Il s'approche doucement.
		["tourner", "heros", sept_nom],                                  # Le héros fait face à Sept...
		["attendre", 1.0],                                               # ... en silence.
		["emote", "heros", "...", 1.5],                                  # Il observe la jeune fille.
		["ensemble", [["camera_vers", sept_nom, 1.2], ["zoom", 1.3, 1.2]]],   # La caméra se rapproche de Sept.
		["emote", sept_nom, "...", 1.5],                                 # Un frémissement : elle s'éveille.
	])
	if sur_reveil.is_valid():                                            # Elle se relève lentement de son lit de feuilles...
		etapes.append(["appeler", sur_reveil])
	etapes.append_array([
		["attendre", 0.8],                                               # Elle reprend son souffle, debout.
		["tourner", sept_nom, "gauche"],                                 # Elle regarde à gauche...
		["attendre", 1.0],
		["tourner", sept_nom, "droite"],                                 # ... puis à droite...
		["attendre", 1.0],
		["tourner", sept_nom, "bas"],                                    # ... puis devant elle.
		["emote", sept_nom, "?", 1.8],                                   # « ? » : elle ne comprend pas où elle est.
		["dire", "???", [                                                # Elle est confuse, sans souvenirs :
			"... Où suis-je ?",
			"Ma tête... Tout est vide. Je ne me souviens même plus de mon nom...",
		]],
		["tourner", sept_nom, "droite"],                                 # Son regard accroche le mur tout près.
		["emote", sept_nom, "!", 1.2],                                   # Elle remarque quelque chose.
		["ensemble", [["camera_vers", case_gravure, 2.2], ["zoom", 1.5, 2.2]]],   # La caméra montre le chiffre VII gravé près d'elle.
		["attendre", 2.8],                                               # Le joueur distingue nettement « VII » dans la pierre.
		["ensemble", [["camera_vers", sept_nom, 1.8], ["zoom", 1.25, 1.8]]],   # Retour sur la jeune fille.
		["attendre", 0.8],
		["tourner", sept_nom, "bas"],                                    # Elle baisse les yeux un instant...
		["dire", "???", [                                                # ... et choisit son nom :
			"Ce chiffre gravé dans la pierre : VII.",
			"C'est tout ce qu'il reste près de moi... Alors je m'appellerai Sept.",
		]],
		["tourner", sept_nom, "heros"],                                  # Elle se tourne vers le héros.
		["attendre", 0.8],
		["tourner", "heros", sept_nom],                                  # Le héros reste muet face à elle.
		["emote", sept_nom, "...", 1.2],                                 # Elle hésite un instant...
		["dire", "Sept", [                                               # ... puis pose sa question (fin sur la question) :
			"Et toi... qui es-tu ?",
			"Comment t'appelles-tu ?",
		]],
		["attendre", 1.2],                                               # Silence : pas de fenêtre de prénom ici.
		["fondu", "vers_noir", 2.2],                                     # Fondu au noir.
		["attendre", 1.0],                                               # Pause noire avant le retour au joueur.
	])
	return etapes
