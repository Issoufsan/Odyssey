# scenes_histoire.gd : les SCÈNES ANIMÉES de l'histoire, écrites UNE SEULE FOIS ici (listes d'étapes pour Cinematique).
# Elles servent à deux endroits :
#   - le bac à sable des scènes (F2, chemin du sud, touche 1) : pour les essayer ;
#   - « Commencer l'histoire » dans le menu de départ (jeu/jeu.gd) : pour de vrai.

class_name ScenesHistoire   # Utilisable partout sous le nom "ScenesHistoire".
extends RefCounted          # Une simple boîte à fonctions (rien à afficher).

const MUSIQUE_EVEIL := "musiques/cattus_heroic_journey/7. Emotional Theme (Sentimental Wishes).ogg"   # Thème doux pour les répliques de Sept.

static var _lecteur_ambiance_scene: AudioStreamPlayer = null   # Lecteur temporaire du souffle de la crypte (coupé au silence).
static var _lecteurs_sons: Array[AudioStreamPlayer] = []       # Lecteurs réutilisés pour éviter de détruire des nœuds audio en cours de scène.


# Joue un fichier sonore de assets/sons/ sans modifier sons.gd, via un petit bassin de lecteurs réutilisés.
static func _jouer_son(chemin: String, volume_db := -6.0, hauteur := 1.0, bus := "Effets") -> void:
	var flux := Sons.charger(chemin)                                     # Charge le son depuis le cache de Sons.
	if flux == null:                                                     # Fichier introuvable : on passe sans planter.
		return
	var lecteur: AudioStreamPlayer = null
	for existant in _lecteurs_sons:                                      # Réutilise un lecteur libre s'il y en a un.
		if is_instance_valid(existant) and not existant.playing:
			lecteur = existant
			break
	if lecteur == null:                                                  # Sinon en crée un nouveau (gardé jusqu'à la fin).
		lecteur = AudioStreamPlayer.new()
		Sons.add_child(lecteur)
		_lecteurs_sons.append(lecteur)
	lecteur.stream = flux
	lecteur.bus = bus
	lecteur.volume_db = volume_db
	lecteur.pitch_scale = hauteur
	lecteur.play()


# Lance le souffle continu de la crypte (arrêté proprement avant le silence voulu).
static func _lancer_souffle_crypte() -> void:
	_arreter_souffle_crypte()                                            # Coupe un éventuel souffle précédent.
	var flux := Sons.charger("effets/lrsf_divers/Ambience_Cave_00.ogg")  # Souffle profond et calme de crypte.
	if flux == null:
		return
	if _lecteur_ambiance_scene == null or not is_instance_valid(_lecteur_ambiance_scene):
		_lecteur_ambiance_scene = AudioStreamPlayer.new()
		_lecteur_ambiance_scene.bus = "Ambiance"
		Sons.add_child(_lecteur_ambiance_scene)
	_lecteur_ambiance_scene.stream = flux
	_lecteur_ambiance_scene.volume_db = -14.0
	_lecteur_ambiance_scene.play()


# Coupe doucement le souffle de la crypte (pour le silence juste avant l'ouverture des yeux).
static func _arreter_souffle_crypte() -> void:
	if _lecteur_ambiance_scene != null and is_instance_valid(_lecteur_ambiance_scene):
		_lecteur_ambiance_scene.stop()


# Règle la taille et l'éclat du texte plein écran de la cinématique en cours.
static func _regler_texte_cinematique(taille: int, contour := 6, fond_sombre := 1.0) -> void:
	var arbre := Engine.get_main_loop() as SceneTree
	if arbre == null:
		return
	var cine := arbre.get_first_node_in_group("cinematiques") as Cinematique
	if cine == null:
		return
	if cine.texte != null:                                               # Ajuste la lisibilité du texte.
		cine.texte.add_theme_font_size_override("font_size", taille)
		cine.texte.add_theme_constant_override("outline_size", contour)
	if cine.effets != null:                                              # Assombrit légèrement la fissure derrière la voix.
		cine.effets.modulate = Color(fond_sombre, fond_sombre, fond_sombre, 1.0)


# Joue les bruitages du ciel qui se fend dans l'ouverture.
static func _sons_fissure_ciel() -> void:
	_jouer_son("effets/rubberduck_100_v2/sfx100v2_glass_01.ogg", -6.0, 0.72)
	_jouer_son("combat/sorts_divers/qubodupElectricityDamage01.ogg", -11.0, 0.7)


# Joue les bruitages d'impact des sept lumières dans l'ouverture.
static func _sons_sept_lumieres() -> void:
	_jouer_son("combat/tommusic_combat/Spell Impact 1.ogg", -4.0, 0.9)
	_jouer_son("combat/leohpaz_essentials/8_Buffs_Heals_SFX/30_Revive_03.ogg", -6.0, 1.0)


# Joue le craquement des racines quand le cocon commence à se fissurer.
static func _sons_fissure_cocon() -> void:
	_jouer_son("effets/leohpaz_nature/15_Hit_on_wood_1.wav", -7.0, 0.65)
	_jouer_son("effets/rubberduck_100/wooden_01.ogg", -9.0, 0.72)
	_jouer_son("effets/kenney_rpg/chop.ogg", -11.0, 0.65)


# Joue l'éclat cristallin et le froissement des feuilles à l'ouverture du cocon.
static func _sons_ouverture_cocon() -> void:
	_jouer_son("combat/leohpaz_essentials/8_Buffs_Heals_SFX/30_Revive_03.ogg", -8.0, 1.05)
	_jouer_son("effets/leohpaz_nature/01_bush_rustling_1.wav", -7.0, 1.0)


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
		["attendre", 1.2],                                               # Un moment de calme (les étoiles scintillent).
		["son", "tonnerre", 0.85, 0.78],                                 # Grondement sourd avant la déchirure du ciel.
		["appeler", _sons_fissure_ciel],
		["ensemble", [["ciel_se_fend", 3.0], ["tremblement", 1.5, 3.0]]],   # Le ciel se fend, la terre tremble un peu...
		["attendre", 0.6],                                               # ... un silence...
		["appeler", _sons_sept_lumieres],
		["son", "sort_Lumière", 0.8, 0.95],                              # Éclat lumineux qui accompagne la chute.
		["ensemble", [["flash", Color(1.0, 0.95, 0.85), 0.6], ["tremblement", 4.0, 1.0], ["sept_lumieres", 4.5]]],   # ... et sept lumières éclatent !
		["appeler", func(): _regler_texte_cinematique(26, 8, 0.55)],     # « Pardonnez-nous. » plus grand et détaché du ciel.
		["texte_ecran", "« Pardonnez-nous. »", 4.0],                     # Une voix de femme.
		["appeler", func(): _regler_texte_cinematique(20, 6, 1.0)],      # Rétablit la taille normale pour la suite.
		["fondu", "vers_noir", 1.5],                                     # Noir.
		["musique", "", 0.8],                                            # Silence pendant le noir (évite la musique du matin trop tôt).
		["fin_effets"],                                                  # (Le ciel s'en va, derrière le noir.)
	]
	if entre_deux.is_valid():                                            # Quelque chose à faire pendant le noir ?
		etapes.append(["appeler", entre_deux])                           # (La scène attend que ce soit fini.)
	etapes.append_array([
		["appeler", func(): Horloge.regler(7.0)],                        # Le matin se lève (sans lancer la musique avant l'image).
		["zoom", 1.5, 0.0],                                              # ... la caméra, tout près du héros...
		["camera_vers", "heros", 0.0],                                   # ... et centrée sur lui...
		["attendre", 0.8],                                               # ... un instant de noir...
		["texte_ecran", "Valcreux, au matin.", 2.6],                     # ... « Valcreux, au matin. »
		["ensemble", [
			["musique", Sons.musique_de("valcreux", "jour"), 2.0],       # La musique du matin démarre exactement quand l'image revient.
			["fondu", "depuis_noir", 2.0],
			["zoom", 1.0, 3.0],
		]],
		["emote", "heros", "...", 1.4],                                  # Le héros se réveille, encore perdu (jamais de « ! » sans témoin).
	])
	if temoin != "":                                                     # Un villageois regarde le ciel ?
		etapes.append(["tourner", temoin, "haut"])                       # ... il regarde le ciel...
		etapes.append(["emote", temoin, "?", 1.2])                       # ... sans comprendre.
	etapes.append(["camera_heros", 0.6])                                 # La caméra revient au héros : à lui de jouer.
	return etapes


# L'éveil de Sept dans l'alcôve de la crypte (bible/00_document_maitre.md, style manga / JRPG).
#   "case_entree"   : case de départ du héros à l'entrée de la crypte ;
#   "case_approche" : case à gauche du cocon où le héros s'approche ;
#   "case_gravure"  : case du chiffre « VII » gravé au mur, près de Sept ;
#   "sur_coucher"   : fonction pour allonger Sept dans le cocon fermé au début ;
#   "sur_reveil"    : fonction pour animer le lever de Sept (images « hurt » à l'envers) ;
#   "sept_nom"      : nom du nœud de Sept dans la carte (par défaut "Sept") ;
#   "reglages"      : dictionnaire facultatif (cases et callbacks du cocon, des gestes et du VII).
static func eveil_sept(
	case_entree := Vector2i(9, 11),
	case_approche := Vector2i(7, 6),
	case_gravure := Vector2i(11, 3),
	sur_coucher := Callable(),
	sur_reveil := Callable(),
	sept_nom := "Sept",
	reglages := {}
) -> Array:
	var actions: Dictionary = reglages.get("actions", {})
	var case_sept: Vector2i = reglages.get("case_sept", case_approche + Vector2i(2, 0))
	var case_pas_sept: Vector2i = reglages.get("case_pas_sept", case_sept + Vector2i(0, 1))
	var case_cote: Vector2i = reglages.get("case_cote", case_approche + Vector2i(0, 1))
	var case_cadre_dialogue: Vector2i = reglages.get("case_cadre_dialogue", case_sept + Vector2i(-1, 1))
	var case_cadre_vii: Vector2i = reglages.get("case_cadre_vii", case_sept + Vector2i(1, -1))
	var pos_cadre_cocon: Vector2 = Personnage.centre(case_sept) + Vector2(-16.0, -8.0)   # Centre entre le héros et le cocon, un peu plus haut pour les têtes.
	var pos_cadre_dialogue: Vector2 = Personnage.centre(case_cadre_dialogue) + Vector2(0.0, -12.0)   # Garde le cocon entier sous la bande du haut pendant le dialogue.
	var coucher: Callable = actions.get("coucher", sur_coucher)
	var reveil: Callable = actions.get("reveil", sur_reveil)
	var etapes := [
		["fondu", "vers_noir", 0.0],                                     # L'écran est noir dès le début...
		["musique", "", 0.0],                                            # Silence musical au départ : seulement le souffle de la crypte.
		["bandes", true, 0.0],                                           # Bandes noires de cinéma dès l'ouverture.
		["ombre", 0.65, 0.0],                                            # Vignette sombre mettant l'alcôve en valeur.
	]
	if coucher.is_valid():                                               # Sept dort dans son cocon fermé et le héros attend à l'entrée.
		etapes.append(["appeler", coucher])
	etapes.append_array([
		["zoom", 2.15, 0.0],                                             # Jamais de bord noir de la carte à gauche/droite.
		["camera_vers", case_entree, 0.0],                               # Démarre à l'entrée de la crypte.
		["appeler", _lancer_souffle_crypte],                             # Souffle discret de la crypte souterraine.
		["attendre", 0.6],                                               # Court souffle dans le noir.
		["fondu", "depuis_noir", 2.0],                                   # La crypte, ses torches et cristaux apparaissent doucement.
		["ensemble", [                                                   # La caméra glisse tout près du cocon qui bat comme un cœur.
			["camera_vers", case_sept, 1.6],
			["zoom", 2.6, 1.6],
		]],
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -18.0, 0.42)],   # Premier battement doux du cocon.
		["attendre", 0.7],                                               # Lueur du cocon et particules en mouvement.
		["ensemble", [                                                   # Le héros s'avance vers la gauche du cocon ; cocon et héros restent entiers entre les bandes.
			["camera_vers", pos_cadre_cocon, 2.5],                       # Cadre le cocon presque au centre sans couper la tête du héros.
			["zoom", 2.4, 2.5],                                          # Dézoome légèrement en douceur pour laisser de la marge sous la bande du haut.
			["deplacer", "heros", [case_approche], 72.0],
		]],
		["tourner", "heros", "droite"],                                  # De profil face au cocon.
		["emote", "heros", "...", 0.9],                                  # Il observe la lueur vivante.
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -16.0, 0.45)],   # Double battement qui s'accélère...
		["attendre", 0.3],
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -15.0, 0.50)],
		["attendre", 0.45],
	])
	if actions.has("fissurer"):                                          # Le cocon se fissure de lumière vive.
		etapes.append(["appeler", _sons_fissure_cocon])
		etapes.append(["animer", sept_nom, actions["fissurer"], 0.85])
	etapes.append(["ensemble", [
		["flash", Color(0.75, 0.98, 0.92, 0.55), 0.4],                   # Bref éclat émeraude transparent des fissures.
		["tremblement", 1.2, 0.4],
	]])
	var ouverture_parallele := [                                         # Le cocon s'ouvre + le héros recule + gros plan surpris.
		["son", "sort_Lumière", 0.6, 1.15],
		["appeler", _sons_ouverture_cocon],
		["gros_plan", "heros", 1.3, {"regard": "droite", "yeux": false}],   # Gros plan manga sur le héros surpris.
	]
	if actions.has("mi_ouvrir"):
		ouverture_parallele.push_front(["animer", sept_nom, actions["mi_ouvrir"], 0.6])
	if actions.has("reculer_heros"):
		ouverture_parallele.append(["animer", "heros", actions["reculer_heros"], 0.5])
	etapes.append(["ensemble", ouverture_parallele])
	etapes.append(["ensemble", [                                         # Plan rapproché sur Sept allongée, en gardant le cocon et la tête du héros entiers.
		["camera_vers", pos_cadre_cocon, 1.2],                           # Garde le cocon centré et le héros dans le cadre.
		["zoom", 2.5, 1.2],                                              # Zoom doux qui laisse la tête du héros sous la bande du haut.
	]])
	if actions.has("fremir_sept"):                                       # Sept couchée : ses doigts et sa tête frémissent.
		etapes.append(["son", "ramasser_plante", 0.55, 0.95])
		etapes.append(["animer", sept_nom, actions["fremir_sept"], 0.95])
	etapes.append_array([
		["appeler", _arreter_souffle_crypte],                            # L'UNIQUE SILENCE VOULU, juste avant l'ouverture des yeux.
		["attendre", 1.0],
		["son", "sort_Lumière", 0.65, 1.25],                             # Pur éclat cristallin au moment où ses yeux s'ouvrent.
	])
	if actions.has("ouvrir_yeux"):                                       # Ouvre ses yeux avant le gros plan pour les voir ouverts dedans et après.
		etapes.append(["animer", sept_nom, actions["ouvrir_yeux"], 0.0])
	etapes.append(["ensemble", [
		["gros_plan", sept_nom, 1.5, {"regard": "face", "yeux": true}],   # Gros plan manga sur les yeux ouverts de Sept.
		["ombre", 0.45, 0.55],
	]])
	etapes.append(["attendre", 0.6])                                     # On la voit couchée les yeux ouverts dans le berceau.
	var transition_assise := [                                           # Éclat de feuilles et léger fondu vert pour passer couchée -> assise.
		["flash", Color(0.65, 1.0, 0.85, 0.38), 0.38],
	]
	if actions.has("eclat_feuilles"):
		transition_assise.push_front(["animer", sept_nom, actions["eclat_feuilles"], 0.0])
	etapes.append(["ensemble", transition_assise])
	if reveil.is_valid():                                                # Assise dans le cocon puis debout quand il s'ouvre tout à fait.
		etapes.append(["appeler", func(): _jouer_son("effets/leohpaz_nature/01_bush_rustling_1.wav", -7.0, 1.0)])
		etapes.append(["animer", sept_nom, reveil, 2.0])
	etapes.append_array([
		["son", "pas_pierre", 0.45, 0.9],                                # Un pas mal assuré hors de la fleur au sol.
		["deplacer", sept_nom, [case_pas_sept], 36.0],
		["attendre", 0.6],                                               # Elle reprend son équilibre, debout devant la fleur.
		["ensemble", [                                                   # Le héros se place à côté d'elle ; cadre au-dessus du dialogue.
			["deplacer", "heros", [case_cote], 64.0],
			["camera_vers", pos_cadre_dialogue, 1.2],                    # Cadre un peu plus haut pour ne pas couper le haut du cocon.
			["zoom", 2.0, 1.2],                                          # Zoom adapté pour garder le cocon, Sept et le héros entiers.
		]],
		["tourner", "heros", "droite"],                                  # Il la regarde de côté.
		["tourner", sept_nom, "gauche"],                                 # Elle regarde autour d'elle, désorientée...
		["attendre", 0.5],
		["tourner", sept_nom, "droite"],
		["attendre", 0.5],
		["tourner", sept_nom, "bas"],
		["emote", sept_nom, "?", 0.8],
		["musique", MUSIQUE_EVEIL, 1.8],                                 # Musique douce et émouvante dès la première réplique.
		["dire", "???", [                                                # Textes conservés À L'IDENTIQUE :
			"... Où suis-je ?",
			"Ma tête... Tout est vide. Je ne me souviens même plus de mon nom...",
		]],
		["tourner", sept_nom, "droite"],                                 # Son regard accroche la pierre sombre du mur.
		["emote", sept_nom, "!", 0.65],
		["son", "sort_Lumière", 0.5, 1.3],                               # La gravure VII s'illumine quand elle la fixe.
	])
	var cadre_vii := [
		["camera_vers", case_cadre_vii, 1.2],                            # Garde Sept, le héros ET le « VII » dans le cadre (sans bord noir).
		["zoom", 1.75, 1.2],                                             # Dézoome assez pour que les pieds du héros et de Sept restent au-dessus de la bande du bas.
	]
	if actions.has("illuminer_vii"):
		cadre_vii.append(["animer", sept_nom, actions["illuminer_vii"], 1.0])
	etapes.append_array([
		["ensemble", cadre_vii],
		["attendre", 1.0],                                               # Temps pour contempler la gravure illuminée.
		["ensemble", [                                                   # Recentrage au-dessus de la boîte de dialogue.
			["camera_vers", pos_cadre_dialogue, 1.1],                    # Revient doucement au cadre du dialogue sans couper le cocon.
			["zoom", 2.0, 1.1],                                          # Même zoom que le dialogue précédent pour rester homogène.
		]],
		["tourner", sept_nom, "bas"],
		["dire", "???", [
			"Ce chiffre gravé dans la pierre : VII.",
			"C'est tout ce qu'il reste près de moi... Alors je m'appellerai Sept.",
		]],
		["tourner", sept_nom, "gauche"],                                 # Elle se tourne vers le héros (jamais de dos).
	])
	if actions.has("tendre_main"):                                       # Le héros tend la main vers Sept.
		etapes.append(["animer", "heros", actions["tendre_main"], 1.1])
	etapes.append_array([
		["emote", sept_nom, "...", 0.8],
		["dire", "Sept", [
			"Et toi... qui es-tu ?",
			"Comment t'appelles-tu ?",
		]],
	])
	if actions.has("baisser_main"):                                      # Il abaisse doucement la main.
		etapes.append(["animer", "heros", actions["baisser_main"], 0.5])
	etapes.append_array([
		["attendre", 0.7],
		["ensemble", [
			["ombre", 0.0, 1.2],
			["fondu", "vers_noir", 1.4],
			["musique", "", 1.3],
			["bandes", false, 0.9],
		]],
		["appeler", _arreter_souffle_crypte],
	])
	return etapes
