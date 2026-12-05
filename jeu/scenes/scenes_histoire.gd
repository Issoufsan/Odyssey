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
