# sons.gd : le GESTIONNAIRE AUDIO du jeu. C'est un "autoload" : tout le jeu l'appelle avec "Sons.".
# Il s'occupe de tout ce qu'on entend :
#   - la MUSIQUE : choisie tout seul selon l'endroit (zone) et l'heure (jour / nuit), avec un FONDU ENCHAÎNÉ
#     (l'ancienne baisse pendant que la nouvelle monte). Combat, boss et menu de départ passent avant ;
#   - les AMBIANCES superposées : oiseaux le jour, grillons la nuit, rivière près de l'eau, feu à l'auberge,
#     et celles de la météo (pluie, orage, vent) demandées par meteo.gd avec Sons.jouer_ambiance("pluie") ;
#   - les EFFETS ponctuels (pas, portes, coffres, menus, combat, animaux...), chacun avec une légère
#     variation de hauteur pour ne pas sonner « robot » ;
#   - les petits « BLIPS » de voix pendant qu'un villageois parle (une voix et une hauteur par villageois).
# 4 bus de volume (réglés dans la page « Réglages » du menu de départ) : Musique, Ambiance, Effets, Voix.
# Sans carte son (tests « headless »), tout marche pareil : on n'entend simplement rien.

extends Node  # Un simple nœud, sans image.

const DOSSIER := "res://assets/sons/"          # Le dossier de tous les sons (1 703 fichiers, crédits dans chaque pack).
const SILENCE_DB := -80.0                      # Le volume « muet », en décibels.
const VARIATION_HAUTEUR := 0.06                # Effets : la hauteur change au hasard de ± 6 % à chaque fois.
const DUREE_FONDU_ZONE := 1.5                  # Secondes de fondu enchaîné en changeant de lieu.
const DUREE_FONDU_MENU := 2.0                  # Secondes de fondu en quittant ou en ouvrant le menu.
const DUREE_FONDU_HEURE := 5.0                 # Secondes de fondu quand le jour se lève ou que la nuit tombe (tout doux).
const DUREE_FONDU_COMBAT := 0.6                # Secondes de fondu en entrant ou en sortant d'un combat (rapide).
const VITESSE_AMBIANCE := 0.5                  # Les ambiances montent ou baissent de 50 % par seconde (pas d'à-coup).
const NB_LECTEURS_EFFETS := 12                 # Combien d'effets peuvent sonner en même temps.
const PORTEE_RIVIERE := 7                      # On entend la rivière à moins de 7 cases de l'eau.
const PORTEE_LIEU := 8 * 32.0                  # Portée des sons localisés (forge, brasero, fontaine, vent) : 8 cases.
const PORTEE_MARCHE := 5 * 32.0                # Portée plus courte du marché (5 cases) pour rester sur la place.
const PORTEE_ANIMAUX := 5 * 32                 # On entend un animal à moins de 5 cases (en pixels).
const HEURES_TRAVAIL_FORGE := Vector2(6.5, 19.0)   # Heures de travail de la forge (6 h 30 à 19 h 00).
const HEURES_MARCHE := Vector2(7.0, 19.5)      # Heures du marché de jour (7 h 00 à 19 h 30).
const VENT_METEO := {"clair": 0.30, "nuageux": 0.60, "brouillard": 0.55, "pluie": 0.85, "orage": 1.0}   # Force du vent dans les feuilles selon le temps.

# ------------------------------------------------------------------ LA TABLE DES MUSIQUES (facile à changer)
# Lieu → musique du jour / musique de la nuit (chemins à partir de assets/sons/musiques/).
# Le lieu = le nom du fichier de la carte (valcreux.tscn → "valcreux"). Pour changer une musique : changer la ligne.
# Lieux spéciaux : "menu" (menu de départ), "combat", "boss", "interieur" (tout intérieur sans ligne à lui),
# "defaut" (tout extérieur sans ligne à lui : bacs à sable...).
const TABLE_MUSIQUES := {
	"menu": {"jour": "cattus_heroic_journey/1. Main theme (Peace of a Journey).ogg", "nuit": "cattus_heroic_journey/1. Main theme (Peace of a Journey).ogg"},
	"createur": {"jour": "alkakrab_vol2/Light Ambient 2 (Loop).ogg", "nuit": "alkakrab_vol2/Light Ambient 2 (Loop).ogg"},
	"valcreux": {"jour": "cattus_heroic_journey/2. Town theme (Streets of the Common).ogg", "nuit": "alkakrab_vol2/Night Ambient 2 (Loop).ogg"},
	"champs": {"jour": "matthew_pablo/Pleasant Creek Loop.ogg", "nuit": "alkakrab_vol2/Night Ambient 3 (Loop).ogg"},
	"lisiere": {"jour": "alkakrab_vol2/Light Ambient 2 (Loop).ogg", "nuit": "alkakrab_vol2/Night Ambient 4 (Loop).ogg"},
	"auberge": {"jour": "davidkbd_path_of_legends/DavidKBD - Path of Legends - Tavern.ogg", "nuit": "davidkbd_path_of_legends/DavidKBD - Path of Legends - Tavern.ogg"},
	"chapelle": {"jour": "alkakrab_vol3/Ambience 2.ogg", "nuit": "alkakrab_vol3/Ambience 2.ogg"},
	"interieur": {"jour": "alkakrab_medieval/Medieval Vol. 2 4 (Loop).mp3", "nuit": "alkakrab_vol2/Night Ambient 5 (Loop).ogg"},
	"village_essai": {"jour": "davidkbd_path_of_legends/DavidKBD - Path of Legends - Vilacargol.ogg", "nuit": "alkakrab_vol2/Night Ambient 3 (Loop).ogg"},
	"defaut": {"jour": "cattus_heroic_journey/3. Exploration Theme (Off the Horizon).ogg", "nuit": "alkakrab_vol2/Night Ambient 5 (Loop).ogg"},
	"combat": {"jour": "cattus_heroic_journey/5. Normal Battle Theme (Familiar Obstacles).ogg", "nuit": "cattus_heroic_journey/5. Normal Battle Theme (Familiar Obstacles).ogg"},
	"boss": {"jour": "cattus_heroic_journey/6. Boss Battle Theme (Great Conquerors).ogg", "nuit": "cattus_heroic_journey/6. Boss Battle Theme (Great Conquerors).ogg"},
}
const ENNEMIS_BOSS := ["chef_gobelin"]         # Les ennemis qui lancent la musique de boss (identifiants de Combattant.ENNEMIS).

# ------------------------------------------------------------------ LES AMBIANCES (boucles superposées)
# Nom → [fichier (à partir de assets/sons/), volume de base en décibels].
const AMBIANCES := {
	"oiseaux": ["ambiances/leohpaz_forgotten_plains/13_Birds_loop.ogg", -10.0],     # Le jour, dehors.
	"grillons": ["ambiances/leohpaz_forgotten_plains/11_Crickets_2_loop.ogg", -9.0], # La nuit, dehors.
	"riviere": ["ambiances/ruisseau_kurt/stream1.ogg", -8.0],                       # Près de l'eau.
	"feu": ["ambiances/feu/fire.ogg", -12.0],                                       # Cheminée (auberge, maison d'Aldren).
	"feu_forge": ["ambiances/feu/fire.ogg", -14.0],                                 # Feu du foyer de la forge (heures de travail).
	"feu_brasero": ["ambiances/feu/fire.ogg", -15.0],                               # Brasero extérieur (jour et nuit).
	"fontaine": ["ambiances/leohpaz_forgotten_plains/09_Water_1_loop.ogg", -12.0],  # Clapotis de la fontaine.
	"vent_feuilles": ["ambiances/vent_ignasd/Wind.ogg", -16.0],                     # Vent léger dans les feuilles (plus fort par mauvais temps).
	"pluie": ["ambiances/pluie_ylmir/1.ogg", -11.0],                                # Météo (-5 dB pour laisser entendre musique et ruisseau).
	"orage": ["ambiances/nature_antoinemax/AmbientNatureStormRainThunder02.ogg", -5.0],   # Météo.
	"vent": ["ambiances/leohpaz_forgotten_plains/14_Wind_loop.ogg", -8.0],          # Météo.
}
const LIEUX_AVEC_FEU := ["auberge", "maison_aldren"]   # Les intérieurs où crépite une cheminée.

# ------------------------------------------------------------------ LES EFFETS
# Nom → [volume en décibels, [fichiers possibles (à partir de assets/sons/) : un est tiré au hasard]].
const P := "pas/tommusic_pas/"                 # (raccourci : le dossier des pas de TomMusic)
const C := "combat/leohpaz_essentials/"        # (raccourci : les sons de combat de Leohpaz)
const UI := "interface/kenney_interface/"      # (raccourci : les petits sons d'interface de Kenney)
const EFFETS := {
	# Le tonnerre de l'orage (demandé par meteo.gd après chaque éclair).
	"tonnerre": [-6.0, ["effets/rubberduck_100_v2/sfx100v2_thunder_01.ogg"]],
	# Les pas, selon le sol.
	"pas_herbe": [-13.0, ["pas/herbe_antoinemax/FootstepGrass01.wav", "pas/herbe_antoinemax/FootstepGrass02.wav", "pas/herbe_antoinemax/FootstepGrass03.wav", "pas/herbe_antoinemax/FootstepGrass04.wav", "pas/herbe_antoinemax/FootstepGrass05.wav", "pas/herbe_antoinemax/FootstepGrass06.wav"]],
	"pas_terre": [-12.0, [P + "Dirt Walk 1.ogg", P + "Dirt Walk 2.ogg", P + "Dirt Walk 3.ogg", P + "Dirt Walk 4.ogg", P + "Dirt Walk 5.ogg"]],
	"pas_pierre": [-12.0, [P + "Stone Walk 1.ogg", P + "Stone Walk 2.ogg", P + "Stone Walk 3.ogg", P + "Stone Walk 4.ogg", P + "Stone Walk 5.ogg"]],
	"pas_bois": [-11.0, [P + "Wood Walk 1.ogg", P + "Wood Walk 2.ogg", P + "Wood Walk 3.ogg", P + "Wood Walk 4.ogg", P + "Wood Walk 5.ogg"]],
	"pas_flaque": [-11.0, [P + "Water Walk 1.ogg", P + "Water Walk 2.ogg", P + "Water Walk 3.ogg", P + "Water Walk 4.ogg", P + "Water Walk 5.ogg"]],
	"pas_interieur": [-12.0, ["effets/kenney_rpg/footstep00.ogg", "effets/kenney_rpg/footstep01.ogg", "effets/kenney_rpg/footstep02.ogg", "effets/kenney_rpg/footstep03.ogg", "effets/kenney_rpg/footstep04.ogg"]],
	# Sons localisés (forge, marché).
	"marteau_forge": [-9.0, ["ambiances/forge/blacksmithhammer.wav", "ambiances/forge/blacksmith_1.wav", "ambiances/forge/blacksmith_2.wav", "ambiances/forge/blacksmith_3.wav"]],
	"murmure_marche": [-33.0, ["voix/csaf_blip00/peddler_blip_01.ogg", "voix/csaf_blip00/youth_blip_01.ogg", "voix/csaf_blip00/innkeeper_blip_01.ogg", "voix/csaf_blip00/classmate_blip_01.ogg"]],
	# Portes, coffres, sac, livres, ramasser.
	"porte_ouvrir": [-6.0, ["effets/tommusic_objets/Door Open 1.ogg", "effets/tommusic_objets/Door Open 2.ogg"]],
	"porte_fermer": [-6.0, ["effets/tommusic_objets/Door Close 1.ogg", "effets/tommusic_objets/Door Close 2.ogg"]],
	"coffre_ouvrir": [-6.0, ["effets/tommusic_objets/Chest Open 1.ogg", "effets/tommusic_objets/Chest Open 2.ogg"]],
	"coffre_fermer": [-6.0, ["effets/tommusic_objets/Chest Close 1.ogg", "effets/tommusic_objets/Chest Close 2.ogg"]],
	"livre_ouvrir": [-6.0, ["effets/kenney_rpg/bookOpen.ogg"]],
	"livre_fermer": [-6.0, ["effets/kenney_rpg/bookClose.ogg"]],
	"sac_ouvrir": [-8.0, ["interface/lrsf_jingles_objets/Inventory_Open_00.wav", "interface/lrsf_jingles_objets/Inventory_Open_01.wav"]],
	"sac_fermer": [-8.0, ["effets/kenney_rpg/handleSmallLeather.ogg", "effets/kenney_rpg/handleSmallLeather2.ogg"]],
	"ramasser": [-6.0, ["interface/artisticdude_inventaire/bubble.wav", "interface/artisticdude_inventaire/bubble2.wav", "interface/artisticdude_inventaire/bubble3.wav"]],   # Son par défaut en ramassant un objet.
	"ramasser_nourriture": [-7.0, ["effets/rubberduck_100/plop_01.ogg", "effets/rubberduck_100/plop_02.ogg"]],                                                # Nourriture (pomme, pain, champignon...).
	"ramasser_plante": [-7.0, ["pas/tinyworlds/leaves01.ogg", "pas/tinyworlds/leaves02.ogg"]],                                                                # Plante (sauge, trèfle...).
	"ramasser_bois": [-8.0, ["effets/rubberduck_80_rpg/item_wood_01.ogg", "effets/rubberduck_80_rpg/item_wood_02.ogg", "effets/rubberduck_80_rpg/item_wood_03.ogg"]],   # Bois (torche...).
	"ramasser_metal": [-8.0, ["interface/artisticdude_inventaire/metal-small1.wav", "interface/artisticdude_inventaire/metal-small2.wav", "interface/artisticdude_inventaire/metal-small3.wav"]],   # Métal, arme ou outil.
	"ramasser_papier": [-7.0, ["effets/kenney_rpg/bookPlace1.ogg", "effets/kenney_rpg/bookPlace2.ogg", "effets/kenney_rpg/bookPlace3.ogg"]],                  # Papier, livre ou carnet.
	"ramasser_pierre": [-8.0, ["effets/rubberduck_80_rpg/item_stone_02.ogg", "effets/rubberduck_80_rpg/item_stone_03.ogg", "effets/rubberduck_80_rpg/item_stone_04.ogg"]],   # Pierre, minéral ou os.
	"ramasser_verre": [-8.0, ["interface/artisticdude_inventaire/bottle.wav", "interface/kenney_interface/glass_001.ogg", "interface/kenney_interface/glass_002.ogg"]],   # Verre ou potion.
	"ramasser_tissu": [-7.0, ["interface/artisticdude_inventaire/cloth.wav", "interface/artisticdude_inventaire/cloth-heavy.wav", "effets/kenney_rpg/cloth2.ogg", "effets/kenney_rpg/cloth3.ogg", "effets/kenney_rpg/cloth4.ogg"]],   # Tissu, cuir ou plume.
	"pieces": [-8.0, ["interface/lrsf_jingles_objets/Pickup_Gold_00.wav", "interface/lrsf_jingles_objets/Pickup_Gold_01.wav", "interface/lrsf_jingles_objets/Pickup_Gold_02.wav"]],
	# Menus.
	"menu_deplacer": [-16.0, [UI + "tick_001.ogg", UI + "tick_002.ogg", UI + "tick_004.ogg"]],
	"menu_valider": [-8.0, [UI + "confirmation_001.ogg", UI + "confirmation_002.ogg"]],
	"menu_retour": [-8.0, [UI + "back_001.ogg", UI + "back_002.ogg"]],
	# Émotes.
	"emote_exclamation": [-6.0, [UI + "bong_001.ogg"]],
	"emote_question": [-8.0, [UI + "question_001.ogg", UI + "question_002.ogg"]],
	# Cris des ennemis (quand ils repèrent le héros ; volume doux).
	"cri_slime": [-10.0, ["combat/artisticdude_armes_monstres/slime/slime1.wav", "combat/artisticdude_armes_monstres/slime/slime2.wav", "combat/artisticdude_armes_monstres/slime/slime3.wav"]],
	"cri_chauve_souris": [-10.0, ["combat/artisticdude_armes_monstres/shade/shade2.wav", "combat/artisticdude_armes_monstres/shade/shade3.wav"]],
	"cri_araignee": [-10.0, ["combat/artisticdude_armes_monstres/beetle/bite-small.wav", "combat/artisticdude_armes_monstres/beetle/bite-small2.wav", "combat/artisticdude_armes_monstres/beetle/bite-small3.wav"]],
	"cri_loup": [-10.0, ["combat/artisticdude_armes_monstres/misc/wolfman.wav"]],
	"cri_sanglier": [-10.0, ["combat/artisticdude_armes_monstres/gutteral_beast/mnstr1.wav", "combat/artisticdude_armes_monstres/gutteral_beast/mnstr2.wav"]],
	"cri_gobelin": [-10.0, ["combat/lrsf_creatures_sorts/Goblin_00.wav"]],
	"cri_squelette": [-10.0, ["combat/artisticdude_armes_monstres/shade/shade1.wav", "combat/artisticdude_armes_monstres/shade/shade4.wav"]],
	"cri_gorn": [-10.0, ["combat/artisticdude_armes_monstres/ogre/ogre1.wav", "combat/artisticdude_armes_monstres/ogre/ogre2.wav"]],
	"cri_chef_gobelin": [-10.0, ["combat/artisticdude_armes_monstres/ogre/ogre3.wav", "combat/artisticdude_armes_monstres/ogre/ogre4.wav"]],
	# Combat.
	"rencontre": [-6.0, [C + "10_Battle_SFX/55_Encounter_02.ogg"]],
	"coup": [-5.0, ["combat/tommusic_combat/Sword Impact Hit 1.ogg", "combat/tommusic_combat/Sword Impact Hit 2.ogg", "combat/tommusic_combat/Sword Impact Hit 3.ogg"]],
	"coup_critique": [-3.0, [C + "10_Battle_SFX/22_Slash_04.wav"]],
	"rate": [-6.0, [C + "10_Battle_SFX/35_Miss_Evade_02.wav"]],
	"defendre": [-7.0, [C + "10_Battle_SFX/39_Block_03.wav"]],
	"potion": [-7.0, ["interface/leohpaz_essentials_menus/051_use_item_01.wav"]],
	"fuite": [-7.0, [C + "10_Battle_SFX/51_Flee_02.wav"]],
	"ennemi_vaincu": [-7.0, [C + "10_Battle_SFX/69_Enemy_death_01.wav"]],
	"victoire": [-4.0, ["musiques/alkakrab_vol2/Victory.ogg"]],
	"defaite": [-4.0, ["musiques/alkakrab_vol2/Death.ogg"]],
	"niveau_superieur": [-4.0, ["interface/lrsf_jingles_objets/Jingle_Achievement_00.ogg"]],   # « Niveau supérieur ! » (fenêtre du Système).
	# Un sort par élément (les noms viennent de elements.gd).
	"sort_Feu": [-5.0, ["combat/tommusic_combat/Fireball 1.ogg", "combat/tommusic_combat/Fireball 2.ogg", "combat/tommusic_combat/Fireball 3.ogg"]],
	"sort_Eau": [-5.0, ["combat/tommusic_combat/Waterspray 1.ogg", "combat/tommusic_combat/Waterspray 2.ogg"]],
	"sort_Plante": [-5.0, [C + "8_Atk_Magic_SFX/46_Poison_01.wav"]],
	"sort_Terre": [-5.0, ["combat/tommusic_combat/Rock Meteor Throw 1.ogg", "combat/tommusic_combat/Rock Meteor Throw 2.ogg"]],
	"sort_Foudre": [-5.0, ["combat/sorts_divers/qubodupElectricityDamage01.ogg", "combat/sorts_divers/qubodupElectricityDamage02.ogg"]],
	"sort_Lumière": [-5.0, [C + "8_Buffs_Heals_SFX/02_Heal_02.wav"]],
	"sort_Ombre": [-5.0, [C + "8_Buffs_Heals_SFX/21_Debuff_01.wav"]],
	# Animaux (quand on passe près d'eux).
	"poule": [-12.0, ["animaux/poule_imadeit/Chicken Sound Effect.ogg"]],
	"coq": [-12.0, ["animaux/poule_imadeit/Chicken Sound Effect.ogg"]],
	"mouton": [-10.0, ["animaux/ferme_mudchute/Mudchute_sheep_1.ogg", "animaux/mouton_antumdeluge/sheep_baa_0.ogg"]],
	"chat": [-10.0, ["animaux/chat/Meow.ogg", "animaux/chat/cat_softmew.wav", "animaux/chat/cat_mewfood.wav"]],
}
const HAUTEUR_ANIMAL := {"coq": 0.8, "poule": 1.1}   # Le coq : plus grave ; la poule : un peu plus aiguë.

# ------------------------------------------------------------------ LES VOIX (blips, style Animal Crossing)
const DOSSIER_VOIX := "voix/csaf_blip00/"      # Les petits blips de voix (un timbre par « métier »).
const TIMBRES := ["youth", "classmate", "peddler", "innkeeper", "blacksmith", "knight", "principal", "envoy", "fae", "rival", "mail"]   # Les timbres tirés pour un villageois quelconque.
# Quelques voix choisies à la main : nom affiché → [timbre, hauteur].
const VOIX_PNJ := {
	"Sept": ["automaton", 1.0],                # Le Système : voix d'automate.
	"Aldren": ["principal", 0.85],             # Le vieil Aldren : grave.
}
const VOLUME_BLIP_DB := -10.0                  # Le volume des blips (discrets).
const VOLUME_MUSIQUE_DB := -12.0               # La musique, plus bas que les bruitages (rapport du 08/12 : « trop forte même à 10 % »).

var lecteurs_musique: Array[AudioStreamPlayer] = []   # Les 2 lecteurs de musique (pour le fondu enchaîné).
var lecteur_actif := 0                         # Le lecteur de la musique qui monte (ou qui joue).
var fichier_musique := ""                      # Le fichier de la musique voulue en ce moment ("" = silence).
var fondu := 1.0                               # L'avancée du fondu enchaîné : 0 = début, 1 = fini.
var duree_fondu := DUREE_FONDU_ZONE            # La durée du fondu en cours (secondes).
var _volume_depart_ancien := 1.0               # Le volume (0 à 1) de l'ancienne musique quand le fondu a commencé.
var _volume_depart_nouveau := 0.0              # Le volume (0 à 1) de la nouvelle musique quand le fondu commence (0 sauf reprise en cours de fondu).
var situation := ["", "jour"]                  # Le lieu de la table et le moment ("jour" / "nuit") de la musique actuelle.
var musique_jukebox := ""                      # Le fichier choisi au juke-box ("" = la musique normale du lieu).
var _zone_jukebox: Node = null                 # La carte où le juke-box a été lancé (on revient à la normale en la quittant).
var auto := true                               # Vrai : la musique et les ambiances suivent le jeu tout seuls (les tests le coupent parfois).

var lecteurs_ambiance := {}                    # Nom d'ambiance → son lecteur (créé la 1re fois).
var cibles_ambiance := {}                      # Nom → volume voulu (0 à 1), calculé selon le lieu et l'heure.
var ambiances_imposees := {}                   # Nom → volume demandé par le jeu (météo : pluie, orage, vent).
var niveaux_ambiance := {}                     # Nom → volume actuel (0 à 1), qui suit la cible en douceur.

var lecteurs_effets: Array[AudioStreamPlayer] = []    # Les lecteurs d'effets (plusieurs effets en même temps).
var _prochain_lecteur := 0                     # Le prochain lecteur d'effets à utiliser (chacun son tour).
var derniers_effets: Array[String] = []        # Les derniers effets joués (pour les tests et le bac à sable).
var lecteur_cri_ennemi: AudioStreamPlayer      # Le lecteur unique des cris d'ennemis (un seul cri à la fois).
var _fin_cri_ennemi_ms := 0                    # Heure (en ms) où le cri d'ennemi en cours se termine.
var lecteur_voix: AudioStreamPlayer            # Le lecteur des blips de voix.
var blips_joues := 0                           # Combien de blips ont été joués (pour les tests).
var derniere_voix := []                        # La dernière voix utilisée : [timbre, hauteur] (pour les tests).

var _minuterie := 0.0                          # Le temps avant la prochaine vérification du lieu et de l'heure.
var _cris_animaux := {}                        # Animal (son identifiant) → moment (ms) où il pourra crier à nouveau.
var _sons_charges := {}                        # Chemin → son déjà chargé (chargé une seule fois).
var niveau_marche := 0.0                       # Proximité du marché le jour (0 à 1), utilisée pour le murmure discret.
var _avant_murmure := 0.4                      # Secondes restantes avant le prochain murmure discret du marché.
var _niveau_forge := 0.0                       # Proximité de la forge active (0 à 1), pour les séries de marteau sans forgeron visible.
var _coups_forge_restants := 0                 # Coups restants dans la série de marteau en cours.
var _avant_coup_forge := 1.2                   # Secondes avant le prochain coup (ou prochaine série) à la forge.
var _dernier_coup_pnj_ms := 0                  # Heure (ms) du dernier coup frappé directement par un PNJ forgeron.


# Appelée au lancement : on crée les bus, les lecteurs, et on applique les volumes des réglages.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                  # La musique continue pendant la pause (sac, créateur...).
	for nom_bus in Reglages.BUS_SON:                         # Les 4 bus : Musique, Ambiance, Effets, Voix.
		if AudioServer.get_bus_index(nom_bus) == -1:         # (S'il n'existe pas encore...)
			AudioServer.add_bus()                            #   un nouveau bus, à la fin...
			var i := AudioServer.bus_count - 1               #   (son numéro)
			AudioServer.set_bus_name(i, nom_bus)             #   ... avec son nom...
			AudioServer.set_bus_send(i, "Master")            #   ... qui envoie le son au bus principal.
	for i in 2:                                              # Les 2 lecteurs de musique :
		var l := AudioStreamPlayer.new()                     # un lecteur...
		l.bus = "Musique"                                    # ... sur le bus Musique...
		l.volume_db = SILENCE_DB                             # ... muet au départ.
		add_child(l)                                         # (ajouté)
		lecteurs_musique.append(l)                           # (gardé)
	for i in NB_LECTEURS_EFFETS:                             # Les lecteurs d'effets :
		var l := AudioStreamPlayer.new()                     # un lecteur...
		l.bus = "Effets"                                     # ... sur le bus Effets.
		add_child(l)                                         # (ajouté)
		lecteurs_effets.append(l)                            # (gardé)
	lecteur_cri_ennemi = AudioStreamPlayer.new()             # Le lecteur unique pour les cris d'ennemis...
	lecteur_cri_ennemi.bus = "Effets"                        # ... sur le bus Effets.
	add_child(lecteur_cri_ennemi)                            # (ajouté)
	lecteur_voix = AudioStreamPlayer.new()                   # Le lecteur des voix...
	lecteur_voix.bus = "Voix"                                # ... sur le bus Voix.
	add_child(lecteur_voix)                                  # (ajouté)
	appliquer_volumes()                                      # Les volumes des réglages...
	Reglages.volume_change.connect(appliquer_volumes)        # ... et à chaque changement.


# À la fermeture du jeu : vide l'ambiance météo mémorisée pour éviter l'appel différé orphelin sur un nœud libéré.
func _exit_tree() -> void:
	Meteo._ambiance_lancee = ""                              # Empêche Meteo._exit_tree() de planifier un appel différé sur Sons déjà libéré.
	for l: AudioStreamPlayer in lecteurs_musique:            # Coupe proprement les lecteurs de musique.
		if is_instance_valid(l):
			l.stop()
	for l: Variant in lecteurs_ambiance.values():            # Coupe proprement les lecteurs d'ambiance.
		if is_instance_valid(l):
			(l as AudioStreamPlayer).stop()


# Met le volume de chaque bus d'après les réglages (0 = muet, 1 = plein volume).
func appliquer_volumes() -> void:
	for nom_bus in Reglages.BUS_SON:                         # Chaque bus...
		var i := AudioServer.get_bus_index(nom_bus)          # (son numéro)
		if i == -1:                                          # (Pas de bus : rien à faire.)
			continue
		var v: float = Reglages.volumes.get(nom_bus, 1.0)    # ... son volume réglé (0 à 1)...
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))   # ... en décibels...
		AudioServer.set_bus_mute(i, v <= 0.0)                # ... et coupé tout à fait à 0.


# Charge un son (une seule fois). "chemin" : complet (res://...) ou à partir de assets/sons/.
func charger(chemin: String) -> AudioStream:
	var complet := chemin if chemin.begins_with("res://") else DOSSIER + chemin   # Le chemin complet.
	if not _sons_charges.has(complet):                       # Pas encore chargé :
		_sons_charges[complet] = load(complet) if ResourceLoader.exists(complet) else null   # on le charge (null s'il manque).
	return _sons_charges[complet]                            # Le son (ou null).


# ------------------------------------------------------------------ À CHAQUE IMAGE

func _process(delta: float) -> void:
	maj_fondu(minf(delta, 0.05))                             # Le fondu enchaîné avance (plafonné pour survivre aux pics de chargement).
	maj_ambiances(delta)                                     # Les ambiances suivent leur cible en douceur.
	_maj_sons_ponctuels_lieu(delta)                          # Murmure discret du marché et séries de marteau de la forge.
	_minuterie -= delta                                      # Le temps passe...
	if _minuterie <= 0.0 and auto:                           # ... 4 fois par seconde :
		_minuterie = 0.25                                    # (prochaine fois dans 0,25 s)
		actualiser()                                         # on regarde où on est et quelle heure il est.


# Regarde le lieu et l'heure : bonne musique, bonnes ambiances, cris des animaux proches.
func actualiser() -> void:
	var z := zone_actuelle()                                 # La carte où est le héros.
	if musique_jukebox != "" and z != _zone_jukebox:         # On a quitté la carte du juke-box :
		musique_jukebox = ""                                 # retour à la musique normale.
	var nouvelle := situation_actuelle()                     # Le lieu et le moment voulus.
	var fichier := musique_voulue(nouvelle)                  # La musique qui va avec.
	if fichier != fichier_musique:                           # Elle change :
		var duree := DUREE_FONDU_ZONE                        # (fondu normal entre deux lieux)
		if nouvelle[0] == situation[0]:                      # Même lieu, autre moment : le jour se lève ou la nuit tombe...
			duree = DUREE_FONDU_HEURE                        # ... fondu très doux.
		if situation[0] == "menu" or nouvelle[0] == "menu":   # Entrée en jeu depuis le menu : fondu doux.
			duree = DUREE_FONDU_MENU
		if nouvelle[0] in ["combat", "boss"] or situation[0] in ["combat", "boss"]:   # Entrée ou sortie de combat :
			duree = DUREE_FONDU_COMBAT                       # ... fondu rapide.
		jouer_musique(fichier, duree)                        # On lance le fondu enchaîné.
	situation = nouvelle                                     # (On retient où on en est.)
	_calculer_ambiances(z, nouvelle[0])                      # Les ambiances du lieu et de l'heure.
	_animaux_proches(z)                                      # Les animaux tout près crient parfois.


# La carte où se trouve le héros (ou, sans héros, la dernière carte du jeu), ou null.
func zone_actuelle() -> Zone:
	var heros := get_tree().get_first_node_in_group("heros")   # Le héros...
	if heros and is_instance_valid(heros) and heros.get("zone") is Zone and is_instance_valid(heros.zone) and heros.zone.is_inside_tree():
		return heros.zone                                    # ... est dans une carte : c'est elle.
	var cartes := get_tree().get_nodes_in_group("zone")      # Sinon : les cartes du jeu...
	for i in range(cartes.size() - 1, -1, -1):               # ... la dernière arrivée...
		if not cartes[i].is_queued_for_deletion():           # ... qui n'est pas en train de partir.
			return cartes[i] as Zone
	return null                                              # (Aucune carte.)


# Le nom d'une carte pour la table : le nom de son fichier (valcreux.tscn → "valcreux"), ou "" (carte faite par le code).
static func cle_zone(z: Node) -> String:
	if z == null:                                            # Pas de carte :
		return ""                                            # rien.
	return z.scene_file_path.get_file().get_basename()       # Le nom du fichier, sans « .tscn ».


# Le lieu de la table pour une carte : sa ligne si elle en a une, sinon "interieur" ou "defaut".
static func lieu_de_la_table(z: Zone) -> String:
	var cle := cle_zone(z)                                   # Le nom de la carte.
	if TABLE_MUSIQUES.has(cle):                              # Elle a sa ligne :
		return cle                                           # c'est elle.
	return "defaut" if z.exterieur else "interieur"          # Sinon : extérieur ou intérieur quelconque.


# Le lieu et le moment voulus en ce moment : [lieu de la table, "jour" ou "nuit"].
# Ordre : combat (ou boss) > menu de départ > la carte du héros.
func situation_actuelle() -> Array:
	var combat := get_tree().get_first_node_in_group("ecran_combat")   # Un combat en cours ?
	if combat and not combat.is_queued_for_deletion():       # Oui :
		return ["boss" if combat.get("boss") else "combat", "jour"]   # musique de combat (ou de boss).
	var createur := get_tree().get_first_node_in_group("createur_personnage")   # Le créateur de personnage est ouvert ?
	if createur and not createur.is_queued_for_deletion():   # Oui :
		return ["createur", "jour"]                          # sa musique calme.
	var menu := get_tree().get_first_node_in_group("menu_depart")      # Le menu de départ est ouvert ?
	if menu and not menu.is_queued_for_deletion():           # Oui :
		return ["menu", "jour"]                              # son thème.
	var z := zone_actuelle()                                 # Sinon : la carte du héros.
	if z == null:                                            # (Aucune carte : silence.)
		return ["", "jour"]
	return [lieu_de_la_table(z), "nuit" if Horloge.est_nuit() else "jour"]   # Son lieu, et le moment de la journée.


# Le fichier de musique pour un lieu et un moment (ou le juke-box, s'il joue). "" = silence.
func musique_voulue(quoi: Array) -> String:
	if musique_jukebox != "" and not quoi[0] in ["combat", "boss"]:   # Le juke-box passe avant (sauf en combat).
		return musique_jukebox
	return musique_de(quoi[0], quoi[1])                      # Sinon : la table.


# Le fichier complet de la table pour un lieu et un moment ("" si le lieu n'existe pas).
static func musique_de(lieu: String, moment: String) -> String:
	if not TABLE_MUSIQUES.has(lieu):                         # Lieu inconnu :
		return ""                                            # silence.
	return DOSSIER + "musiques/" + str(TABLE_MUSIQUES[lieu].get(moment, TABLE_MUSIQUES[lieu]["jour"]))   # Le chemin complet.


# Vrai si un de ces ennemis est un boss (musique de boss).
static func est_boss(ids_ennemis: Array) -> bool:
	for id in ids_ennemis:                                   # Chaque ennemi...
		if id in ENNEMIS_BOSS or DonneesMonstres.est_boss(id):   # ... est-il un boss ? (liste, ou « boss » dans sa fiche : Gorn...)
			return true
	return false


# ------------------------------------------------------------------ LA MUSIQUE ET LE FONDU ENCHAÎNÉ

# Lance une musique avec un fondu enchaîné de "duree" secondes ("" = silence en fondu ; 0 s = tout de suite).
func jouer_musique(fichier: String, duree := DUREE_FONDU_ZONE) -> void:
	if fichier == fichier_musique:                           # C'est déjà elle : rien à faire.
		return
	fichier_musique = fichier                                # La nouvelle musique voulue.
	var ancien := lecteurs_musique[lecteur_actif]            # Le lecteur qui jouait jusque-là...
	_volume_depart_ancien = db_to_linear(ancien.volume_db - VOLUME_MUSIQUE_DB) if ancien.playing else 0.0   # (son volume à cet instant, sans la base)
	lecteur_actif = 1 - lecteur_actif                        # ... on passe à l'autre lecteur.
	var nouveau := lecteurs_musique[lecteur_actif]           # Le lecteur de la nouvelle musique.
	var flux := charger(fichier) if fichier != "" else null   # Le morceau voulu (ou rien).
	if flux != null and nouveau.playing and nouveau.stream == flux:   # Il jouait déjà ce morceau (ex : arrêt du juke-box pendant son fondu) :
		_volume_depart_nouveau = clampf(db_to_linear(nouveau.volume_db - VOLUME_MUSIQUE_DB), 0.0, 1.0)   # on repart de son volume actuel, sans couper.
	else:
		nouveau.stop()                                       # (Il jouait peut-être encore la fin d'un vieux fondu.)
		nouveau.stream = flux                                # Son morceau...
		nouveau.volume_db = SILENCE_DB                       # ... muet au départ...
		_volume_depart_nouveau = 0.0                         # ... et part de zéro.
		if nouveau.stream:                                   # ... et il démarre.
			nouveau.play()
	duree_fondu = maxf(duree, 0.0)                           # La durée du fondu.
	fondu = 0.0 if duree_fondu > 0.0 else 1.0                # On part du début (ou tout de suite à la fin si 0 s).
	_appliquer_fondu()                                       # Les volumes de départ.


# Fait avancer le fondu enchaîné (appelée à chaque image, et par les tests).
func maj_fondu(delta: float) -> void:
	if fondu >= 1.0:                                         # Fondu fini : rien à faire.
		return
	fondu = minf(1.0, fondu + delta / maxf(duree_fondu, 0.001))   # Il avance selon le temps écoulé.
	_appliquer_fondu()                                       # Les nouveaux volumes.


# Les volumes des 2 lecteurs selon l'avancée du fondu : la nouvelle monte, l'ancienne baisse.
func _appliquer_fondu() -> void:
	var nouveau := lecteurs_musique[lecteur_actif]           # La musique qui monte...
	var ancien := lecteurs_musique[1 - lecteur_actif]        # ... et celle qui baisse.
	nouveau.volume_db = linear_to_db(maxf(lerpf(_volume_depart_nouveau, 1.0, fondu), 0.0001)) + VOLUME_MUSIQUE_DB   # Volume « linéaire » du départ à 1, en décibels (+ la base, plus basse).
	ancien.volume_db = linear_to_db(maxf(_volume_depart_ancien * (1.0 - fondu), 0.0001)) + VOLUME_MUSIQUE_DB   # L'ancienne part de là où elle était.
	if fondu >= 1.0:                                         # Fondu fini :
		ancien.stop()                                        # l'ancienne s'arrête pour de bon.


# Le lecteur de la musique actuelle (pour les tests et le juke-box).
func lecteur_musique() -> AudioStreamPlayer:
	return lecteurs_musique[lecteur_actif]


# Le juke-box joue ce fichier ("" = arrête le juke-box : retour à la musique du lieu).
func choisir_jukebox(fichier: String) -> void:
	musique_jukebox = fichier                                # Le morceau choisi...
	_zone_jukebox = zone_actuelle()                          # ... sur cette carte.
	jouer_musique(musique_voulue(situation_actuelle()), 0.8) # Fondu court vers lui (ou vers la musique du lieu).


# Toutes les musiques du jeu (pour le juke-box) : [[nom lisible, fichier complet], ...], rangées par dossier.
static func toutes_les_musiques() -> Array:
	var liste := []                                          # La liste à remplir.
	var racine := DOSSIER + "musiques/"                      # Le dossier des musiques.
	var dossiers := []                                       # Ses sous-dossiers (un par pack, via ResourceLoader pour le jeu exporté)...
	for entree in ResourceLoader.list_directory(racine):     # ... chaque entrée du dossier :
		if entree.ends_with("/"):                            # (un sous-dossier finit par « / »)
			dossiers.append(entree.trim_suffix("/"))         # on garde son nom sans le « / ».
	dossiers.sort()                                          # ... dans l'ordre.
	for d in dossiers:                                       # Chaque pack...
		var fichiers := Array(ResourceLoader.list_directory(racine + d + "/"))   # ... ses fichiers (marche aussi dans le jeu exporté)...
		fichiers.sort()                                      # (dans l'ordre)
		for f in fichiers:                                   # ... chaque musique :
			if f.get_extension().to_lower() in ["ogg", "mp3", "wav"]:   # (seulement les sons)
				liste.append([_nom_lisible(d, f), racine + d + "/" + f])   # son nom lisible et son chemin.
	return liste


# Un nom lisible pour le juke-box : « Cattus — Town theme (Streets of the Common) ».
static func _nom_lisible(dossier: String, fichier: String) -> String:
	var auteur := dossier.split("_")[0].capitalize()         # L'auteur : le début du nom du dossier.
	var titre := fichier.get_basename().replace("DavidKBD - Path of Legends - ", "").replace("_", " ")   # Le titre : le nom du fichier, nettoyé.
	return "%s — %s" % [auteur, titre]                       # Les deux ensemble.


# ------------------------------------------------------------------ LES AMBIANCES

# Calcule le volume voulu de chaque ambiance automatique selon le lieu et l'heure.
func _calculer_ambiances(z: Zone, lieu: String) -> void:
	for nom in AMBIANCES:                                    # Tout à zéro d'abord...
		cibles_ambiance[nom] = 0.0
	niveau_marche = 0.0                                      # Par défaut : aucun murmure de marché.
	_niveau_forge = 0.0                                      # Par défaut : aucune forge active à portée.
	if z == null or lieu in ["menu", "combat", "boss"]:      # Menu ou combat : pas d'ambiance de carte.
		return
	var h := Horloge.heure                                   # L'heure actuelle du jeu.
	var pos_heros := _pos_ecoute(z)                          # Position d'écoute (le héros sur cette carte, sinon Vector2.INF).
	if z.exterieur:                                          # DEHORS :
		if h >= 5.5 and h < 20.0:                            # le jour : les oiseaux (plus doux à l'aube et au soir)...
			cibles_ambiance["oiseaux"] = 0.8 if h >= 7.0 and h < 19.0 else 0.45
		if h >= 19.5 or h < 6.0:                             # le soir et la nuit : les grillons.
			cibles_ambiance["grillons"] = 0.85
		cibles_ambiance["riviere"] = volume_riviere(z)       # La rivière, si l'eau est proche.
		cibles_ambiance["vent_feuilles"] = _volume_vent_feuilles(z, pos_heros)   # Vent léger dans les feuilles (plus fort par mauvais temps).
	elif cle_zone(z) in LIEUX_AVEC_FEU:                      # DEDANS, avec une cheminée :
		cibles_ambiance["feu"] = 0.7                         # le feu crépite.
	# Sons localisés (forge, brasero, fontaine, marché) selon la proximité du héros :
	if pos_heros != Vector2.INF:                             # Si le héros est bien dans cette carte :
		if est_heure_travail_forge(h):                       # Forge : seulement aux heures de travail.
			var prox_forge := _proximite_noeud(z, pos_heros, func(n: Node) -> bool: return n is Decor and n.type == "forge")
			cibles_ambiance["feu_forge"] = prox_forge        # Feu de forge plus fort quand on approche, nul au loin.
			_niveau_forge = prox_forge                       # Sert aux séries de coups de marteau (si aucun PNJ ne tape déjà).
		cibles_ambiance["feu_brasero"] = _proximite_noeud(z, pos_heros, func(n: Node) -> bool: return n is Decor and n.type == "brasero")
		cibles_ambiance["fontaine"] = _proximite_noeud(z, pos_heros, _est_fontaine)
		if z.exterieur and h >= HEURES_MARCHE.x and h < HEURES_MARCHE.y:   # Murmure discret du marché seulement le jour :
			niveau_marche = _proximite_noeud(z, pos_heros, _est_etal_marche, PORTEE_MARCHE)


# Vrai pendant les heures de travail de la forge.
static func est_heure_travail_forge(h: float) -> bool:
	return h >= HEURES_TRAVAIL_FORGE.x and h < HEURES_TRAVAIL_FORGE.y   # De 6 h 30 à 19 h 00.


# Position d'écoute du héros s'il se trouve sur la carte z, sinon Vector2.INF.
func _pos_ecoute(z: Zone) -> Vector2:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros != null and is_instance_valid(heros) and heros.get_parent() == z:
		return heros.position
	return Vector2.INF


# Proximité normalisée (1 tout près, 0 à portee ou plus) vers le nœud le plus proche validant le filtre.
static func _proximite_noeud(z: Zone, pos_heros: Vector2, filtre: Callable, portee := PORTEE_LIEU) -> float:
	if z == null or pos_heros == Vector2.INF:
		return 0.0
	var dist_min := portee + 1.0                             # Distance minimale trouvée en pixels.
	for enfant in z.get_children():
		if enfant is Node2D and is_instance_valid(enfant) and not enfant.is_queued_for_deletion() and filtre.call(enfant):
			dist_min = minf(dist_min, (enfant as Node2D).position.distance_to(pos_heros))
	return clampf(1.0 - dist_min / portee, 0.0, 1.0)         # Linéaire de 1 (collé) à 0 (hors portée).


# Vrai si ce nœud est une fontaine (Decor ou ElementMarche WaterFountain).
static func _est_fontaine(n: Node) -> bool:
	if n is Decor and n.type in ["fontaine", "vasque"]:
		return true
	var dessin: Variant = n.get("dessin")
	if dessin is Sprite2D and (dessin as Sprite2D).texture != null:
		return "WaterFountain" in (dessin as Sprite2D).texture.resource_path
	return false


# Vrai si ce nœud est un étal de marché (Decor ou ElementMarche bazar_marche).
static func _est_etal_marche(n: Node) -> bool:
	if n is Decor and n.type in ["etal", "etal_marchand"]:
		return true
	var dessin: Variant = n.get("dessin")
	if dessin is Sprite2D and (dessin as Sprite2D).texture != null:
		return "bazaar_table" in (dessin as Sprite2D).texture.resource_path
	return false


# Vent léger dans les feuilles près des arbres/buissons (plus fort par mauvais temps).
func _volume_vent_feuilles(z: Zone, pos_heros: Vector2) -> float:
	if z == null or not z.exterieur or pos_heros == Vector2.INF:
		return 0.0
	var prox := _proximite_noeud(z, pos_heros, func(n: Node) -> bool:
		return n is Decor and (n.type in Decor.ARBRES_VENT or n.type.begins_with("buisson"))
	)
	if prox <= 0.0:
		return 0.0
	var temps := Meteo.temps_actuel(z.meteo) if z.meteo != "" else "clair"   # Temps actuel de la carte.
	return prox * float(VENT_METEO.get(temps, 0.30))         # Plus fort par temps nuageux, pluie ou orage.


# Fait entendre le murmure discret du marché (de jour) et les séries de marteau de forge (si aucun PNJ ne tape déjà).
func _maj_sons_ponctuels_lieu(delta: float) -> void:
	if not situation.is_empty() and situation[0] in ["menu", "combat", "boss"]:
		return
	var z := zone_actuelle()
	if z == null:
		return
	if niveau_marche > 0.05 and not Emotes.monde_occupe(z):   # Murmure discret du marché (coupé pendant les dialogues) :
		_avant_murmure -= delta
		if _avant_murmure <= 0.0:
			_avant_murmure = randf_range(0.65, 1.60)         # Petits murmures irréguliers et discrets.
			jouer_effet("murmure_marche", niveau_marche * randf_range(0.45, 0.80), randf_range(0.55, 0.78))
	if _niveau_forge > 0.05 and est_heure_travail_forge(Horloge.heure):   # Séries de marteau si aucun PNJ ne frappe déjà :
		if Time.get_ticks_msec() - _dernier_coup_pnj_ms > 2000:
			_avant_coup_forge -= delta
			if _avant_coup_forge <= 0.0:
				if _coups_forge_restants <= 0:               # Nouvelle série de 3 à 5 coups :
					_coups_forge_restants = randi_range(3, 5)
				jouer_effet("marteau_forge", _niveau_forge)
				_coups_forge_restants -= 1
				if _coups_forge_restants > 0:
					_avant_coup_forge = randf_range(0.42, 0.62)   # Coup suivant dans la série.
				else:
					_avant_coup_forge = randf_range(2.6, 4.8)     # Pause entre deux séries.


# Joué par le PNJ forgeron au moment exact où son marteau touche l'enclume (atténué par la distance).
func jouer_marteau_forge(pos_monde: Vector2) -> void:
	_dernier_coup_pnj_ms = Time.get_ticks_msec()             # Évite que l'ambiance forge ne double le son.
	var vol := 1.0                                           # Plein volume par défaut (ex : en test sans héros).
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros != null and is_instance_valid(heros):
		var dist := heros.global_position.distance_to(pos_monde)
		vol = clampf(1.0 - dist / PORTEE_LIEU, 0.0, 1.0)     # Plus fort quand on approche, silencieux au loin.
	if vol > 0.0:
		jouer_effet("marteau_forge", vol)


# Le volume de la rivière (0 à 1) selon la distance entre le héros et l'eau la plus proche (calque « Eau »).
func volume_riviere(z: Zone) -> float:
	var eau := z.get_node_or_null("Eau") as TileMapLayer     # Le calque de l'eau...
	var heros := get_tree().get_first_node_in_group("heros") as Node2D   # ... et le héros.
	if eau == null or heros == null or heros.get_parent() != z:   # (Pas d'eau, ou pas de héros ici : rien.)
		return 0.0
	var ici := Vector2i((heros.position / Personnage.TAILLE_CASE).floor())   # La case du héros.
	var plus_proche := 999.0                                 # La distance de l'eau la plus proche (en cases).
	for dx in range(-PORTEE_RIVIERE, PORTEE_RIVIERE + 1):    # On regarde les cases autour...
		for dy in range(-PORTEE_RIVIERE, PORTEE_RIVIERE + 1):
			if eau.get_cell_source_id(ici + Vector2i(dx, dy)) != -1:   # ... celle-ci a de l'eau :
				plus_proche = minf(plus_proche, Vector2(dx, dy).length())   # (la plus proche gagne)
	return clampf(1.0 - plus_proche / PORTEE_RIVIERE, 0.0, 1.0)   # Tout près = 1, à 7 cases = 0.


# MÉTÉO (pour meteo.gd) : fait entendre une ambiance ("pluie", "orage", "vent") à ce volume (0 à 1), en fondu.
func jouer_ambiance(nom: String, volume := 1.0) -> void:
	if not AMBIANCES.has(nom):                               # Ambiance inconnue : on prévient.
		push_warning("Sons : ambiance inconnue « %s »" % nom)
		return
	ambiances_imposees[nom] = clampf(volume, 0.0, 1.0)       # Elle sera entendue (dedans : plus faible).


# MÉTÉO : arrête une ambiance demandée avec jouer_ambiance (elle baisse en douceur).
func arreter_ambiance(nom: String) -> void:
	ambiances_imposees.erase(nom)                            # Plus demandée : elle va s'éteindre doucement.


# Fait suivre à chaque ambiance son volume voulu, en douceur, et règle ses lecteurs.
func maj_ambiances(delta: float) -> void:
	var coupe: bool = not situation.is_empty() and situation[0] in ["menu", "combat", "boss"]   # Au menu ou en combat : pas d'ambiance météo non plus.
	var dedans := false                                      # Le héros est-il à l'intérieur ?
	var z := zone_actuelle() if (not coupe and not ambiances_imposees.is_empty()) else null   # (seulement utile s'il y a de la météo hors menu/combat)
	if z and not z.exterieur:                                # Dedans : la pluie s'entend à travers les murs, plus faible.
		dedans = true
	for nom in AMBIANCES:                                    # Chaque ambiance...
		var cible: float = cibles_ambiance.get(nom, 0.0)     # ... son volume voulu (lieu et heure)...
		if not coupe and ambiances_imposees.has(nom):        # ... ou celui de la météo (hors menu et combat), s'il est plus fort.
			cible = maxf(cible, ambiances_imposees[nom] * (0.3 if dedans else 1.0))
		var niveau: float = niveaux_ambiance.get(nom, 0.0)   # Son volume actuel...
		niveau = move_toward(niveau, cible, VITESSE_AMBIANCE * delta)   # ... va vers la cible, sans à-coup.
		niveaux_ambiance[nom] = niveau                       # (retenu)
		if niveau <= 0.0 and not lecteurs_ambiance.has(nom): # Muette et jamais lancée : rien à faire.
			continue
		var l := _lecteur_ambiance(nom)                      # Son lecteur.
		if niveau <= 0.0:                                    # Muette :
			if l.playing:                                    # on l'arrête.
				l.stop()
			continue
		l.volume_db = float(AMBIANCES[nom][1]) + linear_to_db(niveau)   # Son volume de base, baissé selon le niveau.
		if not l.playing and l.stream:                       # Pas encore lancée :
			l.play()                                         # elle démarre (les fichiers bouclent tout seuls).


# Le lecteur d'une ambiance (créé la 1re fois).
func _lecteur_ambiance(nom: String) -> AudioStreamPlayer:
	if not lecteurs_ambiance.has(nom):                       # Pas encore créé :
		var l := AudioStreamPlayer.new()                     # un lecteur...
		l.bus = "Ambiance"                                   # ... sur le bus Ambiance...
		l.stream = charger(AMBIANCES[nom][0])                # ... avec sa boucle.
		add_child(l)                                         # (ajouté)
		lecteurs_ambiance[nom] = l                           # (gardé)
	return lecteurs_ambiance[nom]


# ------------------------------------------------------------------ LES EFFETS

# Joue un effet ("porte_ouvrir", "coup"...), avec une légère variation de hauteur.
# "volume" : 0 à 1 (ex : un animal lointain) ; "hauteur" : 1 = normal, 2 = une octave plus haut.
func jouer_effet(nom: String, volume := 1.0, hauteur := 1.0) -> void:
	if not EFFETS.has(nom):                                  # Effet inconnu : on prévient (sans planter).
		push_warning("Sons : effet inconnu « %s »" % nom)
		return
	var info: Array = EFFETS[nom]                            # [volume en dB, fichiers possibles].
	var son := charger(info[1].pick_random())                # Un des fichiers, au hasard.
	derniers_effets.append(nom)                              # (On le note : tests et bac à sable.)
	if derniers_effets.size() > 30:                          # (On garde seulement les 30 derniers.)
		derniers_effets.pop_front()
	if son == null or volume <= 0.0:                         # (Fichier manquant ou muet : rien à jouer.)
		return
	var l := lecteurs_effets[_prochain_lecteur]              # Le lecteur suivant (chacun son tour)...
	_prochain_lecteur = (_prochain_lecteur + 1) % lecteurs_effets.size()
	l.stream = son                                           # ... reçoit le son...
	l.volume_db = float(info[0]) + linear_to_db(volume)      # ... à son volume...
	l.pitch_scale = hauteur * randf_range(1.0 - VARIATION_HAUTEUR, 1.0 + VARIATION_HAUTEUR)   # ... avec une hauteur un peu différente...
	l.play()                                                 # ... et joue.


# Retourne le nom de l'effet sonore pour le cri d'un ennemi (ou « emote_exclamation » s'il n'en a pas).
static func effet_cri_ennemi(id_monstre: String) -> String:
	var nom := "cri_" + id_monstre                           # Le nom de l'effet cherché pour ce monstre.
	return nom if EFFETS.has(nom) else "emote_exclamation"   # Son cri connu, ou le « bong » de secours.


# Joue le cri d'un ennemi, mais un seul à la fois : si un cri joue encore, les suivants se taisent.
func jouer_cri_ennemi(id_monstre: String, volume := 0.8) -> void:
	if (lecteur_cri_ennemi != null and lecteur_cri_ennemi.playing) or Time.get_ticks_msec() < _fin_cri_ennemi_ms:   # Un cri joue déjà :
		return                                               #   les autres ennemis se taisent.
	var nom := effet_cri_ennemi(id_monstre)                  # Le cri de cet ennemi (ou le son de secours).
	var info: Array = EFFETS[nom]                            # [volume en dB, fichiers possibles].
	var son := charger(info[1].pick_random())                # Un des fichiers, au hasard.
	derniers_effets.append(nom)                              # (On le note : tests et bac à sable.)
	if derniers_effets.size() > 30:                          # (On garde seulement les 30 derniers.)
		derniers_effets.pop_front()
	if son == null or volume <= 0.0:                         # (Fichier manquant ou muet : rien à jouer.)
		return
	lecteur_cri_ennemi.stream = son                          # Le lecteur unique reçoit le cri...
	lecteur_cri_ennemi.volume_db = float(info[0]) + linear_to_db(volume)   # ... à son volume doux...
	lecteur_cri_ennemi.pitch_scale = randf_range(1.0 - VARIATION_HAUTEUR, 1.0 + VARIATION_HAUTEUR)   # ... avec une légère variation...
	lecteur_cri_ennemi.play()                                # ... et joue.
	var duree_ms := maxi(int(son.get_length() * 1000.0 / lecteur_cri_ennemi.pitch_scale), 100)   # Durée estimée du cri en ms.
	_fin_cri_ennemi_ms = Time.get_ticks_msec() + duree_ms    # Bloque les autres cris jusqu'à la fin de celui-ci.


# Arrête le cri d'ennemi en cours (utile pour remettre à zéro entre deux tests).
func arreter_cri_ennemi() -> void:
	if lecteur_cri_ennemi != null:                           # Si le lecteur existe :
		lecteur_cri_ennemi.stop()                            #   on l'arrête.
	_fin_cri_ennemi_ms = 0                                   # Le prochain cri pourra jouer tout de suite.


# Un pas du héros : le son dépend du sol sous ses pieds. "course" : un peu plus fort et plus vif.
func jouer_pas(z: Zone, c: Vector2i, course := false) -> void:
	jouer_effet("pas_" + sol_a(z, c), 1.0 if course else 0.75, 1.08 if course else 1.0)


# Le sol d'une case : "flaque", "herbe", "terre", "pierre", "bois" (pont, plancher) ou "interieur".
static func sol_a(z: Zone, c: Vector2i) -> String:
	if z == null:                                            # Pas de carte : de l'herbe.
		return "herbe"
	var flaques := z.get_node_or_null("Flaques") as Flaques   # Une flaque d'eau sous les pieds ?
	if flaques != null and flaques.a_flaque(c):
		return "flaque"                                      # Éclaboussure dans la flaque.
	for enfant in z.get_children():                          # Un pont sous les pieds ?
		if enfant is Pont and c.x >= enfant.debut and c.x <= enfant.fin and c.y >= enfant.rangee and c.y < enfant.rangee + enfant.largeur:
			return "bois"                                    # Des planches.
	if not z.exterieur:                                      # Dedans :
		return "pierre" if cle_zone(z) in ["chapelle", "forge"] else "interieur"   # dalles à la chapelle et à la forge, plancher ailleurs.
	for nom in ["Pave", "Pierre", "Dalles"]:                 # Un calque de pierre (s'il y en a un un jour) :
		var pierre := z.get_node_or_null(nom) as TileMapLayer
		if pierre and pierre.get_cell_source_id(c) != -1:
			return "pierre"
	for nom in ["Terre", "Labour"]:                          # Un chemin de terre ou un champ labouré :
		var terre := z.get_node_or_null(nom) as TileMapLayer
		if terre and terre.get_cell_source_id(c) != -1:
			return "terre"
	return "herbe"                                           # Sinon : de l'herbe.


# Les animaux tout près du héros crient de temps en temps (pas la nuit : ils dorment).
func _animaux_proches(z: Zone) -> void:
	if z == null or Horloge.est_nuit():                      # Pas de carte, ou la nuit : silence.
		return
	var heros := get_tree().get_first_node_in_group("heros") as Node2D   # Le héros.
	if heros == null or heros.get_parent() != z:             # (Pas de héros ici : rien.)
		return
	var maintenant := Time.get_ticks_msec()                  # L'heure réelle (millisecondes).
	for enfant in z.get_children():                          # Chaque animal de la carte...
		if not enfant is Animal or not EFFETS.has(enfant.espece):   # (seulement les animaux qui ont un cri)
			continue
		if enfant.etat == "dort":                            # Un animal endormi ne fait pas de bruit.
			continue
		var distance: float = enfant.position.distance_to(heros.position)   # ... à quelle distance ?
		if distance > PORTEE_ANIMAUX or maintenant < _cris_animaux.get(enfant.get_instance_id(), 0):   # Trop loin, ou il vient de crier.
			continue
		if randf() < 0.05:                                   # Une chance sur 20 à chaque coup d'œil (4 fois par seconde) :
			jouer_effet(enfant.espece, 1.0 - distance / PORTEE_ANIMAUX * 0.6, HAUTEUR_ANIMAL.get(enfant.espece, 1.0))   # il crie (moins fort s'il est loin)...
			_cris_animaux[enfant.get_instance_id()] = maintenant + randi_range(5000, 10000)   # ... puis se tait 5 à 10 secondes.


# ------------------------------------------------------------------ LES VOIX (blips)

# La voix d'un villageois : [timbre, hauteur]. Toujours la même pour un même nom.
static func voix_de(qui: String) -> Array:
	if VOIX_PNJ.has(qui):                                    # Une voix choisie à la main :
		return VOIX_PNJ[qui]
	var h := absi(hash(qui))                                 # Un nombre tiré du nom (toujours le même pour ce nom).
	var timbre: String = TIMBRES[h % TIMBRES.size()]         # Un timbre...
	var hauteur := 0.8 + float((h / 7) % 50) / 100.0         # ... et une hauteur entre 0,8 et 1,29.
	return [timbre, hauteur]


# Un petit blip de voix (appelé par la boîte de dialogue pendant que le texte s'écrit). "qui" : le nom affiché.
func blip(qui: String) -> void:
	if qui == "":                                            # Pas de nom (panneau, message) : pas de voix.
		return
	var voix := voix_de(qui)                                 # Sa voix.
	derniere_voix = voix                                     # (retenue pour les tests)
	blips_joues += 1                                         # (comptée pour les tests)
	var son := charger(DOSSIER_VOIX + voix[0] + "_blip_01.ogg")   # Le blip de ce timbre.
	if son == null:                                          # (Fichier manquant : rien.)
		return
	lecteur_voix.stream = son                                # Le blip...
	lecteur_voix.volume_db = VOLUME_BLIP_DB                  # ... discret...
	lecteur_voix.pitch_scale = float(voix[1]) * randf_range(0.97, 1.03)   # ... à la hauteur de ce villageois (un poil variée)...
	lecteur_voix.play()                                      # ... joue (il coupe le blip d'avant : c'est voulu).
