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


# Joue l'éclat cristallin et le froissement discret des feuilles à l'ouverture du cocon.
static func _sons_ouverture_cocon() -> void:
	_jouer_son("combat/leohpaz_essentials/8_Buffs_Heals_SFX/30_Revive_03.ogg", -8.0, 1.05)
	_jouer_son("effets/leohpaz_nature/01_bush_rustling_1.wav", -14.0, 1.0)


# Rehausse doucement le thème émotionnel après son fondu d'entrée pour qu'il domine les bruitages discrets.
static func _rehausser_musique_eveil() -> void:
	var arbre := Engine.get_main_loop() as SceneTree
	if arbre == null or Sons.fichier_musique != MUSIQUE_EVEIL:
		return
	var attente := arbre.create_tween()                                  # Attend la fin du fondu de 1,8 s...
	attente.tween_interval(1.85)
	attente.tween_callback(func():
		if Sons.fichier_musique == MUSIQUE_EVEIL and is_instance_valid(Sons.lecteur_musique()):
			var fondu_haut := arbre.create_tween()                       # ... puis monte doucement au-dessus des bruits.
			fondu_haut.tween_property(Sons.lecteur_musique(), "volume_db", -4.0, 0.8)
	)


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
	var case_cadre_dialogue: Vector2i = reglages.get("case_cadre_dialogue", case_sept + Vector2i(-1, 1))
	var case_cadre_vii: Vector2i = reglages.get("case_cadre_vii", case_sept)
	var pos_cadre_cocon: Vector2 = Personnage.centre(case_sept) + Vector2(-16.0, -8.0)   # Centre entre le héros et le cocon, sans couper la tête.
	var pos_visage_sept: Vector2 = Personnage.centre(case_sept) + Vector2(0.0, -8.0)   # Position exacte du visage de Sept couchée.
	var pos_cadre_dialogue: Vector2 = Personnage.centre(case_cadre_dialogue) + Vector2(14.0, 12.0)   # Cadre plus bas en monde -> personnages et pieds plus haut au-dessus de la boîte.
	var pos_cadre_vii: Vector2 = Personnage.centre(case_cadre_vii) + Vector2(20.0, 12.0)   # Garde le VII en haut et les pieds de Sept + héros au-dessus de la boîte.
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
		["attendre", 0.4],                                               # Court souffle dans le noir.
		["fondu", "depuis_noir", 1.5],                                   # La crypte, ses torches et cristaux apparaissent doucement.
		["attendre", 0.5],                                               # Pause avant de déplacer la caméra.
		["ensemble", [                                                   # La caméra glisse doucement vers le cocon qui bat comme un cœur.
			["camera_vers", case_sept, 1.8],
			["zoom", 2.45, 1.8],
		]],
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -18.0, 0.42)],   # Premier battement doux du cocon.
		["attendre", 0.8],                                               # Temps calme pour observer la respiration du cocon.
	])
	var entree_heros: Array = [                                          # Caméra et entrée naturelle du héros (sans angle droit).
		["camera_vers", pos_cadre_cocon, 2.2],
		["zoom", 2.25, 2.2],
	]
	if actions.has("entrer_heros"):
		entree_heros.append(["animer", "heros", actions["entrer_heros"], 1.8])
	else:
		entree_heros.append(["deplacer", "heros", [case_approche], 72.0])
	etapes.append(["ensemble", entree_heros])
	etapes.append(["attendre", 0.55])                                    # Le héros s'arrête un instant et respire.
	if actions.has("repartir_heros"):                                    # Puis repart à petits pas prudents devant le cocon.
		etapes.append(["animer", "heros", actions["repartir_heros"], 1.2])
	etapes.append_array([
		["tourner", "heros", "droite"],                                  # Il regarde le cocon de profil.
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -16.0, 0.45)],   # Double battement qui s'accélère...
		["attendre", 0.3],
		["appeler", func(): _jouer_son("effets/rubberduck_100/hit_01.ogg", -15.0, 0.50)],
		["attendre", 0.45],
	])
	if actions.has("frapper_branches"):                                  # Le héros frappe les branches en 3 temps (geste + bruit synchronisés).
		etapes.append(["animer", "heros", actions["frapper_branches"], 1.8])
	if actions.has("fissurer"):                                          # Le cocon se fissure de lumière vive.
		if not actions.has("frapper_branches"):
			etapes.append(["appeler", _sons_fissure_cocon])
		etapes.append(["animer", sept_nom, actions["fissurer"], 0.65])
	var sursaut_fissures := [                                            # Éclair sous les bandes + sursaut et recul du héros yeux sur le cocon.
		["flash", Color(0.75, 0.98, 0.92, 0.5), 0.45],
		["tremblement", 1.2, 0.45],
	]
	if actions.has("sursaut_recul_heros"):
		sursaut_fissures.append(["animer", "heros", actions["sursaut_recul_heros"], 0.75])
	etapes.append(["ensemble", sursaut_fissures])
	etapes.append(["attendre", 0.5])                                     # Pause tendue avant l'ouverture.
	if actions.has("mi_ouvrir"):                                         # Le cocon s'ouvre doucement sans gros plan manga.
		etapes.append(["son", "sort_Lumière", 0.55, 1.15])
		etapes.append(["appeler", _sons_ouverture_cocon])
		etapes.append(["animer", sept_nom, actions["mi_ouvrir"], 0.75])
	etapes.append_array([
		["appeler", _arreter_souffle_crypte],                            # Silence juste avant l'ouverture des yeux.
		["attendre", 0.6],
		["ensemble", [                                                   # La caméra s'approche très lentement du visage de Sept.
			["camera_vers", pos_visage_sept, 2.2],
			["zoom", 3.5, 2.2],
		]],
		["attendre", 0.35],                                              # Pause sur son visage endormi.
		["son", "sort_Lumière", 0.55, 1.25],                             # Doux éclat cristallin à l'éveil du regard.
	])
	if actions.has("ouvrir_et_cligner_yeux"):                            # Paupières qui s'ouvrent puis clignent deux fois dans le jeu.
		etapes.append(["animer", sept_nom, actions["ouvrir_et_cligner_yeux"], 1.35])
	etapes.append(["attendre", 0.35])                                    # Pause avant que la caméra recule.
	var recul_cam := [                                                   # La caméra recule doucement ; le héros ose se rapprocher d'un pas.
		["camera_vers", pos_cadre_cocon, 1.8],
		["zoom", 2.15, 1.8],
		["ombre", 0.45, 1.2],
	]
	if actions.has("rapprocher_heros"):
		recul_cam.append(["animer", "heros", actions["rapprocher_heros"], 0.9])
	etapes.append(["ensemble", recul_cam])
	etapes.append(["attendre", 0.45])                                    # Pause avant les premiers mouvements de Sept.
	if actions.has("bouger_main_couchee"):                               # Couchée : elle respire et bouge doucement la main.
		etapes.append(["son", "ramasser_plante", 0.30, 0.95])
		etapes.append(["animer", sept_nom, actions["bouger_main_couchee"], 1.0])
	if actions.has("asseoir_sept"):                                      # Elle s'assoit tête baissée avec un temps d'arrêt.
		etapes.append(["appeler", func(): _jouer_son("effets/leohpaz_nature/01_bush_rustling_1.wav", -14.0, 1.0)])
		etapes.append(["animer", sept_nom, actions["asseoir_sept"], 3.2])
	if actions.has("poser_pieds_bord"):                                  # Le cocon s'ouvre au sol et elle pose les pieds au bord.
		etapes.append(["animer", sept_nom, actions["poser_pieds_bord"], 1.5])
	if actions.has("aider_heros"):                                       # Le héros approche et tend la main avant qu'elle ne se lève.
		etapes.append(["animer", "heros", actions["aider_heros"], 1.1])
	if actions.has("lever_vaciller_sept"):                               # Elle regarde la main puis se lève doucement pendant qu'elle est tendue.
		etapes.append(["animer", sept_nom, actions["lever_vaciller_sept"], 2.45])
	elif reveil.is_valid():
		etapes.append(["animer", sept_nom, reveil, 2.45])
	if actions.has("baisser_main"):                                      # Une fois stabilisée, le héros baisse la main.
		etapes.append(["appeler", actions["baisser_main"]])
	etapes.append(["son", "pas_pierre", 0.45, 0.9])                      # Elle sort du cocon en marchant, pieds au sol.
	if actions.has("sortir_marcher_sept"):
		etapes.append(["animer", sept_nom, actions["sortir_marcher_sept"], 0.7])
	else:
		etapes.append(["deplacer", sept_nom, [case_pas_sept], 45.0])
	etapes.append(["attendre", 0.45])                                    # Pause avant le cadrage du dialogue.
	etapes.append(["ensemble", [                                         # Cadre plus haut au-dessus de la boîte de dialogue (pieds visibles).
		["camera_vers", pos_cadre_dialogue, 1.2],
		["zoom", 1.85, 1.2],
	]])
	etapes.append(["attendre", 0.35])                                    # Pause avant ses gestes.
	etapes.append_array([
		["tourner", sept_nom, "gauche"],                                 # Elle regarde autour d'elle, désorientée...
		["attendre", 0.35],
		["tourner", sept_nom, "droite"],
		["attendre", 0.35],
		["tourner", sept_nom, "bas"],
	])
	if actions.has("regarder_mains"):                                    # Elle regarde ses propres mains (sans bulle « ? »).
		etapes.append(["animer", sept_nom, actions["regarder_mains"], 0.8])
	etapes.append(["musique", MUSIQUE_EVEIL, 1.8])                       # Musique douce et émouvante dès la première réplique.
	etapes.append(["appeler", _rehausser_musique_eveil])                 # Monte légèrement le thème après le fondu.
	var dlg1: Array = [
		["dire", "???", [                                                # Textes conservés À L'IDENTIQUE :
			"... Où suis-je ?",
			"Ma tête... Tout est vide. Je ne me souviens même plus de mon nom...",
		]],
	]
	if actions.has("animer_dialogue_1"):                                 # Respiration, regards et main à la tête sur « Ma tête... ».
		dlg1.append(["animer", sept_nom, actions["animer_dialogue_1"], 0.0])
	etapes.append(["ensemble", dlg1])
	etapes.append(["tourner", sept_nom, "droite"])                       # Elle aperçoit la gravure « VII » (sans bulle « ! »).
	if actions.has("suivre_regard_heros"):                               # Le héros suit son regard vers la pierre.
		etapes.append(["animer", "heros", actions["suivre_regard_heros"], 0.35])
	etapes.append(["son", "sort_Lumière", 0.48, 1.3])                    # La gravure VII s'illumine quand elle la fixe.
	if actions.has("illuminer_vii"):
		etapes.append(["animer", sept_nom, actions["illuminer_vii"], 0.45])
	var vers_vii := [                                                    # Elle marche vers le VII, il la suit, la caméra accompagne leur marche.
		["camera_vers", pos_cadre_vii, 2.4],
		["zoom", 1.62, 2.4],
	]
	if actions.has("marcher_vers_vii"):
		vers_vii.append(["animer", sept_nom, actions["marcher_vers_vii"], 2.9])
	etapes.append(["ensemble", vers_vii])
	etapes.append(["attendre", 0.8])                                     # Temps calme : elle lève les yeux vers la pierre illuminée.
	etapes.append(["tourner", sept_nom, "gauche"])                       # Puis elle se tourne vers le héros, à sa gauche, pour parler.
	var dlg2: Array = [                                                  # Elle dit sa réplique devant la pierre (de profil, jamais de dos).
		["dire", "???", [
			"Ce chiffre gravé dans la pierre : VII.",
			"C'est tout ce qu'il reste près de moi... Alors je m'appellerai Sept.",
		]],
	]
	if actions.has("animer_dialogue"):
		dlg2.append(["animer", sept_nom, actions["animer_dialogue"], 0.0])
	etapes.append(["ensemble", dlg2])
	etapes.append(["tourner", sept_nom, "gauche"])                       # Elle regarde le héros, juste à sa gauche.
	etapes.append(["attendre", 0.35])
	var dlg3: Array = [
		["dire", "Sept", [
			"Et toi... qui es-tu ?",
			"Comment t'appelles-tu ?",
		]],
	]
	if actions.has("animer_dialogue"):
		dlg3.append(["animer", sept_nom, actions["animer_dialogue"], 0.0])
	etapes.append(["ensemble", dlg3])
	if actions.has("fin_scene"):
		etapes.append(["appeler", actions["fin_scene"]])
	etapes.append_array([
		["attendre", 0.5],
		["ensemble", [
			["ombre", 0.0, 1.2],
			["fondu", "vers_noir", 1.3],
			["musique", "", 1.2],
			["bandes", false, 0.9],
		]],
		["appeler", _arreter_souffle_crypte],
	])
	return etapes
