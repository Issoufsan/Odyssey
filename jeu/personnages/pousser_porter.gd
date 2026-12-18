# pousser_porter.gd : ce que le HÉROS sait faire avec les objets mobiles (objet_mobile.gd). Décision du 2026-12-08.
#
# POUSSER (case par case, façon Zelda / Pokémon) :
#   le héros marche contre une caisse ; après DELAI_POUSSEE secondes d'effort, elle glisse d'UNE case
#   (si la case d'arrivée est libre) et le héros la suit, au même pas. Un gros rocher : « Trop lourd… ».
# PORTER :
#   E devant un objet portable : le héros le soulève au-dessus de sa tête (petit geste de DUREE_GESTE secondes).
#   En portant : il marche plus lentement (VITESSE_PORTE), sans courir ; E pose l'objet sur la case devant si elle
#   est libre (sinon : « Pas de place ici. ») ; pas de porte, de sortie ni de villageois : « Pose d'abord ce que tu portes. »
#   Pas de lancer (les combats sont au tour par tour).
#
# C'est un petit nœud ENFANT du héros (heros.gd l'appelle : quelques lignes seulement dans heros.gd).
# Rien ne tourne tout seul : le héros appelle avancer() à chaque image (les tests peuvent donc tout faire image par image).

class_name PousserPorter  # Utilisable partout sous le nom « PousserPorter ».
extends Node

const DELAI_POUSSEE := 0.3          # Secondes d'effort contre une caisse avant qu'elle glisse.
const DUREE_GESTE := 0.22           # Secondes pour soulever ou poser un objet.
const VITESSE_PORTE := 80.0         # Pixels par seconde en portant (marche : 120 ; pas de course).
const IMAGES_EFFORT := 5.0          # Vitesse des jambes quand il pousse sur place (lent : il force).
const HAUT_PORTE := -30.0           # Où est le BAS de l'objet porté, en pixels depuis le centre de la case du héros
                                    #   (juste au-dessus de sa tête, entre ses mains levées).
const MESSAGE_LOURD := "Trop lourd…"                       # Le rocher ne bouge pas.
const MESSAGE_FATIGUE := "Trop fatigué…"                   # Endurance épuisée : la caisse ne bouge plus (comme la course).
const MESSAGE_REFUS := "Pose d'abord ce que tu portes."     # Porte, sortie ou villageois en portant.
const MESSAGE_PAS_DE_PLACE := "Pas de place ici."           # La case devant n'est pas libre pour poser.

var heros: Heros                    # Le héros (le parent).
var porte: ObjetMobile = null       # L'objet porté en ce moment (null = les mains libres).
var agrippe: ObjetMobile = null     # La caisse agrippée en ce moment (null = aucune).
var temps_poussee := 0.0            # Secondes d'effort contre l'objet de devant.
var direction_poussee := Vector2i.ZERO   # Le sens de l'effort en cours (ZERO = il ne pousse pas).
var fatigue_signalee := false       # Vrai quand « Trop fatigué… » a déjà été montré en portant (#17).
var lourd_signale := false          # Vrai quand « Trop lourd… » a déjà été montré pour cet effort.
var geste := ""                     # Le geste en cours : "soulever", "poser" ou "" (aucun).
var temps_geste := 0.0              # Secondes écoulées depuis le début du geste.
var _geste_depart := Vector2.ZERO   # Où est l'objet au début du geste (en pixels, depuis le héros).
var _geste_arrivee := Vector2.ZERO  # Où il doit arriver à la fin du geste.
var _case_pose := Vector2i.ZERO     # La case où l'objet est posé (réservée pendant le geste).
var _case_origine := Vector2i.ZERO  # La case d'où l'objet a été soulevé (pour le rendre si le héros change de carte).
var dernier_message := ""           # Le dernier message montré (pour les tests).


func _init(son_heros: Heros = null) -> void:
	heros = son_heros               # Le héros qui pousse et qui porte.
	name = "PousserPorter"          # (son nom dans l'arbre)


# Vrai pendant un geste (soulever / poser) : le héros ne bouge pas.
func en_geste() -> bool:
	return geste != ""


# Vrai si le héros tient une caisse (agrippée avec F).
func est_agrippe() -> bool:
	return agrippe != null


# Si le jeu se met en pause (ouverture d'un menu : sac, pause, stats, journal...), il lâche la caisse.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:                              # Le jeu passe en pause :
		lacher_prise()                                           #   la prise est lâchée.


# ------------------------------------------------------------------ À CHAQUE IMAGE

# Le héros l'appelle à chaque image : vérifie la prise et fait avancer le geste en cours.
func avancer(delta: float) -> void:
	if agrippe != null:                                          # Il tient une caisse : on vérifie qu'il la garde.
		if not _prise_valide():                                  #   Éloigné, carte changée, caisse déplacée, bloqué :
			lacher_prise()                                       #     il la lâche.
		elif _trop_fatigue():                                    #   Endurance épuisée :
			montrer_message(MESSAGE_FATIGUE)                     #     « Trop fatigué… »
			Emotes.bulle_sur(heros, "💧", 1.2)                   #     goutte de sueur,
			lacher_prise()                                       #     et il la lâche.
	if geste == "" and porte != null:                            # Il porte un objet, sans geste en cours :
		porte.position = place_portee()                          #   l'objet suit ses pas et se tourne avec lui (#16).
		porte.dessin.flip_h = heros.regard == Vector2i.LEFT
	if geste == "" or porte == null:                             # Pas de geste : rien à faire.
		return
	temps_geste += delta                                         # Le temps passe...
	var t := minf(temps_geste / DUREE_GESTE, 1.0)                # ... de 0 (début) à 1 (fin).
	var douce := t * t * (3.0 - 2.0 * t)                         # (départ et arrivée en douceur)
	porte.position = _geste_depart.lerp(_geste_arrivee, douce).round()   # L'objet monte ou descend (au pixel près).
	if geste == "soulever" and t >= 0.5:                         # À mi-chemin de la montée : l'objet passe DEVANT le héros
		porte.z_index = 0                                        #   (il était peut-être derrière lui, s'il regardait en haut),
		heros.apparence.changer_pose("porter")                   #   et les bras passent au-dessus de la tête.
	if geste == "poser" and t >= 0.5:                            # À mi-chemin de la descente : les bras redescendent devant lui,
		if heros.regard == Vector2i.UP:                          #   et s'il regarde en haut, l'objet passe derrière lui.
			porte.z_index = -1
		heros.apparence.changer_pose("pousser")
	if t >= 1.0:                                                 # Le geste est fini :
		if geste == "poser":
			_finir_pose()                                        #   l'objet est au sol.
		geste = ""
		temps_geste = 0.0
		heros._dernier_etat = []                                 #   (l'étiquette « [E] ... » est recalculée)


# Où est l'objet porté en ce moment (depuis le héros) : au-dessus de la tête, un peu en avant quand il est de profil,
# et il monte d'un pixel à chaque foulée (sinon il a l'air cloué en l'air).
func place_portee() -> Vector2:
	var foulee := 0.0                                            # À l'arrêt : il ne bouge pas.
	if heros.en_mouvement:
		foulee = -1.0 if fmod(heros.progres, 16.0) >= 8.0 else 0.0   # Deux petits rebonds par case.
	return Vector2(-Decor.CASE / 2.0 + heros.regard.x * 2.0, HAUT_PORTE + foulee)


# #17 : en portant, endurance vidée = il s'arrête et souffle (il peut toujours se tourner et POSER) ;
# il repart quand la jauge remonte au tiers, comme pour la course et les caisses.
func peut_marcher_charge() -> bool:
	if porte == null or not _trop_fatigue():
		fatigue_signalee = false                                 # (reposé : le message pourra revenir)
		return true
	if not fatigue_signalee:
		fatigue_signalee = true
		montrer_message(MESSAGE_FATIGUE)                         # « Trop fatigué… » (une seule fois).
	return false


# ------------------------------------------------------------------ POUSSER

# Le joueur appuie vers « direction » et le héros est arrêté. S'il y a un objet poussable (ou lourd) devant,
# on s'en occupe et on renvoie VRAI (le héros ne doit pas essayer de marcher) ; sinon FAUX.
func pousser(direction: Vector2i, delta: float) -> bool:
	if porte != null or en_geste() or heros.zone == null:        # Les mains prises (ou pas de carte) : on ne pousse pas.
		relacher()
		return false
	var objet = heros.zone.occupants.get(heros.case + direction) # Ce qui est devant, dans ce sens.
	if not (objet is ObjetMobile and (objet.poussable() or objet.lourd())) or objet.en_glisse:
		relacher()                                               # Rien à pousser (ou il glisse encore) : on arrête l'effort.
		return false
	if direction != direction_poussee:                           # Un nouvel effort (ou un autre sens) :
		direction_poussee = direction                            #   on note le sens,
		temps_poussee = 0.0                                      #   on repart de zéro,
		lourd_signale = false                                    #   (le message pourra revenir)
		heros.regard = direction                                 #   il se tourne vers l'objet,
		heros.apparence.changer_pose("pousser")                  #   bras tendus,
		heros.apparence.images_par_seconde = IMAGES_EFFORT       #   et ses jambes forcent sur place, lentement.
		heros.apparence.marcher(direction)
	temps_poussee += delta                                       # L'effort dure...
	if temps_poussee < DELAI_POUSSEE:                            # ... pas encore assez longtemps.
		return true
	if objet.lourd():                                            # Un gros rocher : il ne bouge pas.
		if not lourd_signale:
			lourd_signale = true
			montrer_message(MESSAGE_LOURD)                       #   « Trop lourd… »,
			Emotes.bulle_sur(heros, "💧", 1.2)                   #   et une goutte de sueur (petit geste manga).
		return true
	if _trop_fatigue():                                          # Endurance épuisée : il force sur place, rien ne bouge
		if not lourd_signale:                                    #   (il repoussera quand la jauge remonte au tiers, comme la course).
			lourd_signale = true
			montrer_message(MESSAGE_FATIGUE)                     #   « Trop fatigué… »,
			Emotes.bulle_sur(heros, "💧", 1.2)                   #   et une goutte de sueur.
		return true
	lourd_signale = false                                        # (reposé : le message pourra revenir la prochaine fois)
	if objet.glisser(direction):                                 # La caisse part (case libre) :
		heros.vitesse = ObjetMobile.VITESSE_GLISSE               #   le héros la suit, au même pas qu'elle...
		heros.tenter_pas(direction)                              #   ... dans la case qu'elle vient de libérer.
		temps_poussee = 0.0                                      #   (pour la case suivante : un nouvel effort)
		direction_poussee = Vector2i.ZERO
		heros.apparence.changer_pose("pousser")                  #   (toujours les bras tendus pendant ce pas)
	return true                                                  # Bloquée (mur, eau...) : il continue de forcer, sans rien dire.


# Vrai si le héros est trop fatigué pour pousser (jauge vidée, pas encore remontée au tiers ; jamais en course infinie).
func _trop_fatigue() -> bool:
	if heros.endurance == null or TerminalDev.sprint_infini:
		return false
	return heros.endurance.epuise


# ------------------------------------------------------------------ TIRER (touche F)
# Décision du 08/12 (une caisse poussée contre un mur restait coincée) : comme dans Zelda, on AGRIPPE la caisse
# avec UN appui sur F (un 2e appui la lâche), puis on appuie dans le sens OPPOSÉ : après le même petit effort que pour pousser,
# le héros recule d'une case (toujours tourné vers elle) et la caisse le suit. Même coût d'endurance que pousser ;
# lâchée si le héros s'éloigne, change de carte, ouvre un menu ou si l'endurance est épuisée.

# Appui sur F : agrippe la caisse devant le héros, ou la lâche s'il la tient déjà.
func sur_touche_agripper() -> bool:
	if porte != null or en_geste() or heros.zone == null:        # Les mains prises : on n'agrippe rien.
		return false
	if agrippe != null:                                          # Il tient déjà la caisse :
		if heros.en_mouvement:                                   #   (en plein pas : il finit ce pas, puis relâche)
			agrippe = null
		else:
			lacher_prise()                                       #   un nouvel appui la lâche.
		return true
	if heros.en_mouvement:                                       # En train de marcher : on n'agrippe pas en route.
		return false
	var objet = heros.zone.occupants.get(heros.case + heros.regard)   # Ce qui est juste devant le héros.
	if not (objet is ObjetMobile and objet.poussable()) or objet.en_glisse:   # Seulement une caisse au repos.
		return false
	if _trop_fatigue():                                          # Endurance épuisée : il ne peut pas agripper.
		montrer_message(MESSAGE_FATIGUE)
		Emotes.bulle_sur(heros, "💧", 1.2)
		return true
	agrippe = objet                                              # Il saisit cette caisse.
	temps_poussee = 0.0                                          # L'effort part de zéro.
	direction_poussee = Vector2i.ZERO
	lourd_signale = false
	heros.apparence.changer_pose("pousser")                      # Les mains posées sur la caisse.
	heros.apparence.arreter(heros.regard)
	return true


# Vrai si la caisse agrippée est toujours juste devant le héros, dans la même carte.
func _prise_valide() -> bool:
	if agrippe == null or not is_instance_valid(agrippe) or not agrippe.is_inside_tree():
		return false                                             # Caisse supprimée ou hors carte.
	if heros == null or heros.zone == null or agrippe.zone != heros.zone:
		return false                                             # Pas de carte ou pas la même carte.
	if porte != null or en_geste() or heros.bloque():            # Mains prises ou héros bloqué (dialogue, scène...) :
		return false                                             #   il lâche.
	var case_heros: Vector2i = heros.case_visee if heros.en_mouvement else heros.case   # Case actuelle (ou visée pendant un pas).
	return heros.zone.occupants.get(case_heros + heros.regard) == agrippe   # Toujours juste devant lui (sinon il s'est éloigné).


# Le héros agrippe une caisse. direction = la flèche appuyée (ZERO = aucune). Renvoie VRAI s'il tient la caisse
# (il ne doit alors pas marcher) ; FAUX s'il n'agrippe rien, s'il va de côté (il lâche) ou vers la caisse (il pousse).
func tirer(direction: Vector2i, delta: float) -> bool:
	if not _prise_valide():                                      # Plus devant la caisse (ou bloqué, ou parti) :
		lacher_prise()                                           #   il lâche.
		return false
	if _trop_fatigue():                                          # Épuisé : il lâche la caisse.
		montrer_message(MESSAGE_FATIGUE)
		Emotes.bulle_sur(heros, "💧", 1.2)
		lacher_prise()
		return true
	var face := heros.regard                                     # Il regarde toujours vers la caisse.
	var objet := agrippe                                         # La caisse tenue.
	if direction != Vector2i.ZERO and direction != face and direction != -face:   # Flèche de côté : il lâche la caisse
		lacher_prise()                                           #   (et peut marcher dans cette direction).
		return false
	if objet.en_glisse:                                          # Elle finit encore de glisser : il attend.
		return true
	if direction == face:                                        # Vers la caisse : c'est pousser (géré à part).
		return false
	heros.apparence.changer_pose("pousser")                      # Les mains sur la caisse.
	if direction != -face:                                       # Aucune flèche : il tient la caisse, sans tirer.
		temps_poussee = 0.0
		direction_poussee = Vector2i.ZERO
		heros.apparence.arreter(face)
		return true
	if direction_poussee != direction:                           # Un nouvel effort de tirage :
		direction_poussee = direction                            #   (l'endurance le compte comme « pousser »)
		temps_poussee = 0.0
		lourd_signale = false
		heros.apparence.images_par_seconde = IMAGES_EFFORT       #   ses jambes forcent sur place, lentement.
		heros.apparence.marcher(face)
	temps_poussee += delta                                       # L'effort dure...
	if _trop_fatigue():                                          # Épuisé : il tient la caisse mais rien ne bouge.
		if not lourd_signale:
			lourd_signale = true
			montrer_message(MESSAGE_FATIGUE)
			Emotes.bulle_sur(heros, "💧", 1.2)
		return true
	if temps_poussee < DELAI_POUSSEE:
		return true
	var derriere: Vector2i = heros.case + direction              # La case où le héros recule :
	if not heros.zone.est_libre(derriere, heros) or heros.zone.sortie_a(derriere) != null:   # prise (ou une sortie) :
		return true                                              #   il tient la caisse, sans bouger.
	if not ObjetMobile.case_libre_pour_objet(heros.zone, heros.case, heros):   # La case quittée refuse l'objet (ex : berge de mare) :
		return true                                              #   il tient la caisse, sans bouger.
	heros.vitesse = ObjetMobile.VITESSE_GLISSE                   # Il recule au pas de la caisse...
	if not heros.tenter_pas(direction):
		return true
	heros.regard = face                                          # ... toujours tourné vers elle (il recule),
	heros.apparence.changer_pose("pousser")
	heros.apparence.marcher(face)
	objet.glisser(direction, heros)                              # ... et elle prend la case qu'il quitte.
	temps_poussee = 0.0                                          # (pour la case suivante : un nouvel effort)
	direction_poussee = Vector2i.ZERO
	return true


# Lâche la caisse agrippée et remet les bras le long du corps.
func lacher_prise() -> void:
	if agrippe == null:                                          # Rien d'agrippé : rien à faire.
		return
	agrippe = null                                               # On oublie la caisse.
	relacher()                                                   # Les bras reviennent le long du corps.


# Le joueur ne pousse plus (touche lâchée, autre direction libre...) : fin de l'effort.
func relacher() -> void:
	if direction_poussee == Vector2i.ZERO and (heros == null or heros.apparence == null or heros.apparence.pose != "pousser"):
		return                                                   # Il ne poussait pas : rien à faire (le cas courant, très rapide).
	direction_poussee = Vector2i.ZERO                            # Plus d'effort...
	temps_poussee = 0.0
	if agrippe != null:                                          # S'il agrippe encore la caisse : il garde les mains dessus.
		if not heros.en_mouvement:
			heros.apparence.arreter(heros.regard)
		return
	if porte == null:                                            # ... les bras reviennent le long du corps
		heros.apparence.changer_pose("")
	if not heros.en_mouvement:                                   # ... et il se tient debout.
		heros.apparence.arreter(heros.regard)


# ------------------------------------------------------------------ PORTER

# Appui sur E. Renvoie VRAI si cette touche a servi ici (soulever, poser, ou refus) ; FAUX sinon (le héros agit normalement).
func sur_touche_action() -> bool:
	if en_geste():                                               # Pendant un geste : E ne fait rien d'autre.
		return true
	if agrippe != null:                                          # En tenant une caisse : E ne fait rien d'autre.
		return true
	if porte != null:                                            # LES MAINS PRISES :
		if refus_devant():                                       #   porte, sortie, villageois : on refuse,
			montrer_message(MESSAGE_REFUS)
		elif peut_poser():                                       #   case libre : on pose,
			commencer_pose()
		elif heros.cible_devant() != null:                       #   un panneau, un coffre, un objet à ramasser : il faut poser d'abord,
			montrer_message(MESSAGE_REFUS)
		else:                                                    #   sinon : pas de place.
			montrer_message(MESSAGE_PAS_DE_PLACE)
		return true
	var cible := heros.cible_devant()                            # LES MAINS LIBRES : un objet portable devant ?
	if cible is ObjetMobile and cible.portable():
		commencer_soulever(cible)                                #   On le soulève.
		return true
	return false                                                 # Sinon : E fait ce qu'il fait d'habitude (parler...).


# Vrai si, en portant, ce qui est devant (ou sous les pieds) est une chose interdite : villageois, monstre, porte, sortie.
func refus_devant() -> bool:
	var z := heros.zone
	if z == null:
		return false
	var devant := heros.case + heros.regard                      # La case devant le héros.
	var qui = z.occupants.get(devant)                            # Qui est dessus ?
	if qui is Pnj or qui is MonstreCarte:                        # Un villageois, un monstre : on ne leur parle pas en portant.
		return true
	if qui is Decor and qui.type == "comptoir" and z.occupants.get(devant + heros.regard) is Pnj:
		return true                                              # (un marchand derrière son comptoir aussi)
	if qui is Maison and qui.case_de_la_porte() == devant:       # Une porte.
		return true
	var sortie := z.sortie_a(devant)                             # Une sortie devant...
	if sortie == null and not ObjetMobile.case_libre_pour_objet(z, devant):
		sortie = z.sortie_a(heros.case)                          # ... ou sous ses pieds, face au bord (si la case devant est libre, il peut poser).
	return sortie != null and sortie.demande_action


# Vrai si l'objet porté peut être posé sur la case devant le héros.
func peut_poser() -> bool:
	return porte != null and not refus_devant() and ObjetMobile.case_libre_pour_objet(heros.zone, heros.case + heros.regard)


# Le héros commence à soulever cet objet (il passe du sol à ses bras).
func commencer_soulever(objet: ObjetMobile) -> void:
	porte = objet                                                # C'est lui qu'on porte.
	_case_origine = objet.case_objet()                           # (d'où il vient)
	var depart := objet.global_position - heros.global_position  # Sa place au sol, vue depuis le héros.
	objet.quitter_le_sol()                                       # Sa case redevient libre ; il quitte la carte...
	heros.add_child(objet)                                       # ... et passe dans les bras du héros (il le suit partout).
	objet.position = depart                                      # (au départ : toujours à la même place à l'écran)
	objet.z_index = -1 if heros.regard == Vector2i.UP else 0     # Soulevé DERRIÈRE le héros (il regarde en haut) : d'abord caché par lui.
	geste = "soulever"                                           # Le geste commence :
	temps_geste = 0.0
	_geste_depart = depart                                       #   du sol...
	_geste_arrivee = Vector2(-Decor.CASE / 2.0 + heros.regard.x * 2.0, HAUT_PORTE)   #   ... jusqu'au-dessus de sa tête (décalé de profil comme place_portee).
	heros.apparence.changer_pose("pousser")                      # D'abord les bras tendus pour le saisir (ils montent à mi-geste).
	heros.apparence.arreter(heros.regard)                        # (debout pendant le geste)
	heros._dernier_etat = []                                     # (l'étiquette change : « Poser »)
	if Sons.has_method("jouer_effet"):
		Sons.jouer_effet("ramasser")                             # Un petit bruit de prise.


# Le héros commence à poser l'objet sur la case devant lui (réservée tout de suite).
func commencer_pose() -> void:
	_case_pose = heros.case + heros.regard                       # La case devant.
	heros.zone.occuper(_case_pose, porte)                        # Réservée : personne ne s'y met pendant le geste.
	geste = "poser"                                              # Le geste commence :
	temps_geste = 0.0
	_geste_depart = porte.position                               #   d'au-dessus de sa tête...
	_geste_arrivee = Vector2(heros.regard * Decor.CASE) + Vector2(-Decor.CASE / 2.0, Decor.CASE / 2.0)   # ... au sol, devant.


# Fin du geste « poser » : l'objet revient dans la carte, sur sa case.
func _finir_pose() -> void:
	var objet := porte
	porte = null                                                 # Les mains sont libres.
	objet.dessin.flip_h = false                                  # (il reprend son sens normal)
	objet.revenir_au_sol(heros.zone, _case_pose)                 # L'objet est au sol, sur sa case (de nouveau bloquée).
	heros.apparence.changer_pose("")                             # Les bras redescendent.
	heros.apparence.arreter(heros.regard)
	if Sons.has_method("jouer_effet"):
		Sons.jouer_effet("pas_bois", 1.0, 0.8)                   # Un petit « toc » sur le sol.


# Le héros quitte la carte (voyage, touche de test...) en portant quelque chose : l'objet est rendu à sa carte,
# à sa place d'origine si elle est libre (sinon il disparaît : on ne le perd pas dans une autre carte).
func lacher_avant_depart() -> void:
	lacher_prise()                                               # S'il tenait une caisse : il la lâche avant de changer de carte.
	if porte == null:                                            # Les mains libres : rien à faire.
		return
	var objet := porte
	objet.dessin.flip_h = false                                  # (il reprend son sens normal)
	if geste == "poser" and heros.zone:                          # En train de le poser : sa case est déjà réservée,
		geste = ""                                               #   on finit la pose tout de suite (il n'est jamais perdu).
		_finir_pose()
		return
	porte = null
	geste = ""
	if heros.zone and ObjetMobile.case_libre_pour_objet(heros.zone, _case_origine):
		objet.revenir_au_sol(heros.zone, _case_origine)          # Remis à sa place.
	else:
		objet.queue_free()                                       # (place prise : il disparaît)
	heros.apparence.changer_pose("")                             # Les bras redescendent.


# ------------------------------------------------------------------ MESSAGES

# Un petit message au-dessus du héros (il monte et s'efface).
func montrer_message(texte: String) -> void:
	dernier_message = texte                                      # (retenu pour les tests)
	if heros.zone:
		MessageFlottant.montrer(heros.zone, heros.position + Vector2(0, -60), texte)
