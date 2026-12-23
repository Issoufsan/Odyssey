# pnj.gd : un personnage non joueur (villageois...).
# SANS horaire : il se promène au hasard (ou reste sur place si se_promene est faux), comme avant.
# AVEC horaire (voir horaire.gd) : il suit son emploi du temps : il marche jusqu'à son travail,
# flâne sur la place, rentre chez lui le soir (il disparaît par la porte) et dort la nuit.
# Plus tard : discussions selon l'heure, mémoire (étape « PNJ »).

class_name Pnj
extends Personnage

@export var nom_affiche := "Villageois"   # Le nom montré dans la boîte de dialogue.
@export var repliques: Array[String] = ["Bonjour."]   # Ce qu'il dit (une réplique par appui).
@export var se_promene := true            # Faux = il reste à sa place (marchand, garde...).
@export var horaire: Array = []           # Son emploi du temps : [[heure, lieu, action], ...] (vide = pas d'horaire).
@export var repliques_soir: Array[String] = []   # Ce qu'il dit le soir et la nuit (vide = toujours les mêmes répliques).

var en_discussion := false         # Vrai pendant qu'il parle au héros (il ne bouge plus).
var chemin: Array[Vector2i] = []   # Les prochaines cases à parcourir.
var attente := 1.0                 # Secondes de pause avant de repartir.
var regard_de_depart := Vector2i.DOWN   # La direction où il regardait avant qu'on lui parle (il la reprend après).
var _tourne_pour_parler := false   # Vrai s'il s'est tourné vers le héros (pas pour une scène animée, qui choisit sa direction).
var _coup_d_oeil := 1.5            # Secondes avant de regarder ailleurs, pendant une pause (comme dans Pokémon).
var _pas_avant_pause := 8          # Sur un trajet d'horaire : nombre de pas avant une petite pause.

const VITESSE_PNJ := 64.0          # Pixels par seconde : 2 cases/s (le héros marche à 120 et court à 200).
const DUREE_PORTE := 0.3           # Secondes du fondu quand il passe une porte (il entre ou il sort).
const MONTEE_PORTE := 16.0         # Pixels : il avance d'une demi-case dans l'embrasure pendant le fondu.

# --- Ce qui sert seulement aux PNJ qui ont un horaire ---
var etape := -1                    # Le numéro de l'étape de l'horaire qu'il suit en ce moment.
var dedans: Maison = null          # La maison où il est entré (null = il est dehors, visible).
var dort := false                  # Vrai s'il dort (dans sa maison).
var _action := ""                  # L'action de l'étape en cours ("aller", "flaner", "entrer", "dormir").
var _lieu := Vector2i.ZERO         # La case du lieu de l'étape (pour une maison : la case devant sa porte).
var _maison_visee: Maison = null   # La maison de l'étape (si le lieu est une maison).
var _but := Vector2i.ZERO          # La case où il marche MAINTENANT (le lieu, ou un coin de la place s'il flâne).
var _anim_porte := 0.0             # Secondes restantes du passage de porte (0 = pas de passage en cours).
var _anim_entre := true            # Vrai : il entre (il s'efface) ; faux : il sort (il apparaît).
var _anim_maison: Maison = null    # La maison dont il passe la porte.
var a_l_abri := false              # Vrai s'il est rentré chez lui à cause de la pluie (voir doit_s_abriter).

# --- LES ÉMOTES (bulles d'émotion au-dessus de la tête, voir emotes.gd et bulle_emote.gd) ---
@export var emotes_caractere: Array[String] = []   # Ses émotions de tous les jours, choisies au hasard (ex : ["♪"] = il chante en travaillant).
@export var emotes_nuit: Array[String] = []        # La nuit, à la place (ex : ["💧"] = inquiète quand il fait noir).
@export var intervalle_emotes := 25.0              # Secondes en moyenne entre deux de ses émotes (plus petit = plus souvent).
@export var emote_approche := ""                   # Une émote quand le héros s'approche (ex : "💧" : Willem, près de la barrière).
@export var rayon_approche := 3                    # (À combien de cases le héros « s'approche ».)
@export var surpris_si_on_court := true            # « ! » si le héros passe en COURANT tout près de lui (comme dans Pokémon).
@export var souvenir_qui_calme := ""               # Quand le héros a vu ce souvenir (Emotes.souvenirs), ses émotes de caractère s'arrêtent.
var marqueur: String:                              # Son marqueur de quête : "mission", "rendre", "plus_tard" ou "" (voir marqueur_quete.gd).
	get:                                           # (Rangé dans emotes.gd, par son nom : le même villageois dehors
		return Emotes.marqueur_de(nom_affiche)     #  et dans sa maison garde le même marqueur.)
	set(etat):
		Emotes.changer_marqueur(nom_affiche, etat)
var marqueur_noeud: MarqueurQuete                  # Le dessin de son marqueur (posé sur la carte, pas dans le villageois).
var marchand := ""                                 # S'il tient une boutique : son identifiant (donnees_boutiques.gd), ex : "odile". "" = pas marchand.
var _avant_emote := 0.0                            # Secondes avant sa prochaine émote « de vie ».
var _avant_surprise := 0.0                         # Secondes avant de pouvoir être surpris de nouveau.
var _a_parle_de_la_quete := false                  # Vrai s'il vient de dire ses répliques de quête (voir repliques_pour).
var _heros_etait_pres := false                     # Le héros était-il près de lui à l'image d'avant ? (pour emote_approche)
const DISTANCE_SURPRISE := 2.0                     # Cases : le héros qui court à 2 cases ou moins le surprend.
const PAUSE_SURPRISE := 10.0                       # Secondes : on n'est pas surpris deux fois de suite.
const INTERVALLE_SOMMEIL := 9.0                    # Secondes en moyenne entre deux « Z » d'un dormeur (dans sa maison).
const HAUTEUR_BULLE_PORTE := -20.0                 # La bulle « Z » d'un dormeur : sa pointe, au-dessus de la case de la porte.
const DECALAGE_ASSIS_Y := -16.0                    # Décalage visuel (en pixels) pour poser le personnage sur l'assise d'un banc.
const COLONNE_ASSIS_BANC := 2                      # Colonne 2 de la planche LPC « sit » : assis sur banc/chaise.
const PORTEE_CHAT_VOISIN := 2.2                    # Distance maximale (en cases) pour bavarder avec un voisin.

# --- VIE DU VILLAGE (bancs, discussions silencieuses entre voisins, artisanat forgeron/jardinier) ---
var assis_banc := false                            # Vrai quand le villageois est assis sur un banc libre.
var _banc_vise: Decor = null                       # Le banc visé pour aller s'asseoir (ou occupé).
var _case_banc := Vector2i.ZERO                    # Case précise du banc sur laquelle ce PNJ est assis.
var _temps_assis := 0.0                            # Secondes restantes assis (pendant une flânerie).
var _cooldown_banc := 0.0                          # Pause avant de chercher un autre banc.
var _en_anim_sit := false                          # Vrai si la planche LPC « sit » est actuellement chargée.

var _en_chat_voisin := false                       # Vrai pendant une courte discussion silencieuse entre deux voisins.
var _partenaire_chat: Pnj = null                   # Le voisin avec qui il discute.
var _temps_chat := 0.0                             # Secondes restantes de discussion entre voisins.
var _temps_reponse_chat := -1.0                    # Délai avant la seconde bulle muette de réponse.
var _cooldown_chat := 0.0                          # Pause avant une nouvelle discussion entre voisins.

var _metier := ""                                  # Métier détecté à son poste : "forgeron", "jardinier" ou "".
var _cible_travail := Vector2i.ZERO                # Case de l'enclume ou de la culture travaillée.
var _en_geste_travail := false                     # Vrai pendant un coup de marteau ou geste de jardinage.
var _temps_geste := 0.0                            # Avancée du geste en cours (en secondes).
var _pause_travail := 1.2                          # Pause avant le prochain geste ou série.
var _coups_restants := 0                           # Coups restants dans la série du forgeron.
var _son_coup_joue := false                        # Vrai une fois le son du marteau déclenché sur ce geste.
var _mode_jardin := "arroser"                      # Alterne "arroser" et "becher" pour le jardinier.
var _en_anim_action := false                       # Vrai si la planche LPC « slash » est chargée pour le geste.
var _effets_travail: Node2D = null                 # Petit nœud dessinant étincelles, gouttes d'eau ou mottes de terre.
var _particules_travail: Array[Dictionary] = []    # Particules pixel art de l'artisanat en cours.
var nb_coups_forge := 0                            # Compteur de coups frappés sur l'enclume (pour les tests).
var nb_gestes_jardin := 0                          # Compteur de gestes de jardinage (pour les tests).


func _ready() -> void:
	vitesse = VITESSE_PNJ          # Plus lent que le héros qui marche (120), bien plus que la course (200).
	var depart := Vector2i((position / TAILLE_CASE).floor())   # La case où on l'a posé.
	var ancien: Node = null        # Celui qui occupait déjà cette case (un autre PNJ déjà placé...).
	if not horaire.is_empty():
		if zone == null:
			zone = _zone_parente()     # SA carte (pas l'ancienne, encore en train d'être détruite pendant un changement de carte).
		ancien = zone.occupants.get(depart)
		if not is_instance_valid(ancien):  # Un occupant déjà détruit ne compte pas.
			ancien = null
	super()                        # (Cela occupe la case de départ, même si quelqu'un y était déjà.)
	if not horaire.is_empty():     # S'il a un horaire, on le pose tout de suite là où il doit être à cette heure-ci
		if ancien != null and ancien != self:
			zone.occuper(depart, ancien)  # (d'abord on rend la case de départ à celui qui y était : bug vu sur une capture,
		_se_placer_selon_horaire() # deux villageois sur la même case) ; comme Stardew Valley quand on arrive sur une carte.
	_avant_emote = randf_range(0.3, 1.0) * intervalle_emotes   # Sa 1re émote : dans un moment (pas tous en même temps).
	marqueur_noeud = MarqueurQuete.new()           # Son marqueur de quête (caché s'il n'en a pas)...
	marqueur_noeud.pnj = self
	get_parent().add_child.call_deferred(marqueur_noeud)   # ... posé sur la carte, à côté de lui (après son arrivée).
	_effets_travail = Node2D.new()                 # Calque léger pour étincelles de forge, eau d'arrosoir et terre bêchée.
	_effets_travail.name = "EffetsTravail"
	_effets_travail.z_index = 2
	_effets_travail.draw.connect(_dessiner_effets_travail)
	add_child(_effets_travail)
	_detecter_metier()                             # Vérifie tout de suite s'il se tient devant une enclume ou un jardin.


func _process(delta: float) -> void:
	super(delta)                                   # Le déplacement commun (personnage.gd).
	_maj_particules_travail(delta)                 # Fait vivre étincelles, gouttes d'arrosoir ou mottes de terre.
	vivre_emotes(delta)                            # Ses émotes : chant, sommeil, surprise... (voir plus bas).
	if _anim_porte > 0.0:                          # Il passe une porte (fondu) : il ne fait rien d'autre.
		_animer_porte(delta)
		return
	_cooldown_banc = maxf(0.0, _cooldown_banc - delta)
	_cooldown_chat = maxf(0.0, _cooldown_chat - delta)
	if _vivre_assis_banc(delta):                   # Assis sur un banc : reste posé le temps prévu.
		return
	if _vivre_chat_voisin(delta):                  # En discussion silencieuse avec un voisin proche.
		return
	if _vivre_travail_manuel(delta):               # Forgeron qui frappe l'enclume ou jardinier qui arrose/bêche.
		return
	_regarder_autour(delta)                        # Pendant une pause, il regarde de temps en temps autour de lui.
	if not horaire.is_empty():                     # Avec un horaire : il suit son emploi du temps...
		_vivre_selon_horaire(delta)
		return                                     # ... et ne se promène PAS au hasard.
	if en_mouvement or en_discussion or not se_promene:
		if not en_mouvement and not en_discussion and not se_promene and _metier == "":
			_detecter_metier()                     # Au cas où l'enclume ou le jardin a été posé après le PNJ.
		return
	attente -= delta
	if attente > 0.0:
		return
	_tenter_chat_voisin()                          # Avant de repartir, regarde si un voisin proche veut discuter.
	if _en_chat_voisin:
		return
	if chemin.is_empty():                          # Plus de chemin : il choisit une ligne droite de 2 à 4 cases.
		var dir: Vector2i = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random()
		for i in randi_range(2, 4):
			chemin.append(dir)
		attente = randf_range(0.5, 1.5)
		return
	if not tenter_pas(chemin.pop_front()):         # Bloqué : il oublie ce chemin.
		chemin.clear()


# À la fin d'un pas : s'il a encore du chemin, il enchaîne SANS s'arrêter.
func _continuer() -> bool:
	if chemin.is_empty() and not horaire.is_empty():   # Avec un horaire : arrivé au bout du chemin,
		attente = 0.0                                  # il fait ce qu'il a à faire sans attendre.
		return false
	if chemin.is_empty():                              # Promeneur au bout de sa ligne : une vraie pause
		attente = randf_range(2.5, 5.0)                # de quelques secondes (il regarde autour de lui).
		return false
	if not horaire.is_empty():                         # Sur un trajet d'horaire : de temps en temps,
		_pas_avant_pause -= 1                          # une petite pause (il souffle, il regarde autour).
		if _pas_avant_pause <= 0:
			_pas_avant_pause = randi_range(6, 12)      # La prochaine pause, dans 6 à 12 pas.
			attente = randf_range(0.8, 2.0)            # Une pause de 0,8 à 2 secondes.
			return false
	if not tenter_pas(chemin.pop_front()):             # Quelqu'un ou quelque chose lui barre la route :
		chemin.clear()                                 #   il oublie ce chemin (il en cherchera un autre),
		attente = 0.4                                  #   après une petite pause.
		return false                                   #   Et il s'arrête là pour ce pas.
	return true                                        # Le pas suivant est lancé.


# Vrai si une scène animée (cinématique) est en cours dans le monde.
func _monde_en_scene() -> bool:
	var monde := get_tree().get_first_node_in_group("monde") if is_inside_tree() else null
	return monde != null and monde.get("en_scene") == true


# Pendant une pause (assez longue), il tourne la tête de temps en temps : à gauche, à droite...
func _regarder_autour(delta: float) -> void:
	if en_mouvement or en_discussion or assis_banc or _en_chat_voisin or _en_geste_travail or _metier != "" or attente < 0.6 or not visible or not pas_imposes.is_empty():   # Il marche, il parle,
		return                                         # il est assis/travaille/discute, une scène le dirige, ou la pause finit : non.
	if _monde_en_scene():                              # Pendant une scène animée, personne ne tourne la tête tout seul.
		return
	if horaire.is_empty() and not se_promene:          # Un PNJ immobile sans horaire (marchand, garde) garde sa direction.
		return
	_coup_d_oeil -= delta
	if _coup_d_oeil > 0.0:
		return
	_coup_d_oeil = randf_range(0.8, 1.8)               # Le prochain coup d'œil, dans un moment.
	regard = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random()   # Il regarde ailleurs...
	apparence.arreter(regard)                          # ... sans bouger.



# Le héros lui parle : il s'arrête et se tourne vers lui.
func parler(heros: Personnage) -> void:
	_se_lever_banc()                               # S'il était assis sur un banc, il se redresse pour parler.
	_terminer_chat_voisin()                        # S'il discutait avec un voisin, il s'interrompt aussitôt.
	_arreter_travail_manuel()                      # S'il martelait ou jardinait, il pose l'outil.
	if not _tourne_pour_parler:                    # (Une seule fois par discussion :)
		regard_de_depart = regard                  # il retient où il regardait, pour s'y remettre après.
		_tourne_pour_parler = true
	en_discussion = true
	chemin.clear()
	var vers := heros.case - case                  # La direction du héros...
	vers = Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))  # ... réduite à haut/bas/gauche/droite.
	if vers != Vector2i.ZERO and not en_mouvement:
		regard = vers
		apparence.arreter(regard)


# Ce qu'il dit : 1. sa quête ; 2. ses répliques de jeu/dialogues/ (selon l'heure, la météo, l'affinité...) ;
# 3. le soir (19 h - 5 h 30), ses répliques du soir s'il en a ; 4. sinon les répliques habituelles.
# (Les conversations À CHOIX passent par Dialogues.lancer, appelé par le héros avant celle-ci.)
func repliques_pour(_heros: Personnage) -> Array:
	var speciales := Emotes.paroles(nom_affiche)                                # Il a un marqueur de quête (ou une quête finie) :
	if not speciales.is_empty():                                                #   il parle de la quête.
		_a_parle_de_la_quete = true                                             #   (à la fin, la quête avancera)
		return speciales
	Amitie.rencontrer(nom_affiche, Dialogues.lieu_de(self))                     # (Le héros lui parle : plus « Inconnu » ; on retient où.)
	var variees := Dialogues.repliques_de(nom_affiche, Dialogues.lieu_de(self)) # Ses répliques de jeu/dialogues/, s'il en a ici.
	if not variees.is_empty():
		return variees
	if not repliques_soir.is_empty() and Horaire.est_le_soir(Horloge.heure):   # C'est le soir et il a quelque chose à dire :
		return repliques_soir                                                   #   ses répliques du soir.
	return repliques                                                            # Sinon : comme d'habitude.


# La discussion est finie : il reprend sa vie, après une petite pause.
func fin_de_discussion() -> void:
	en_discussion = false
	attente = 1.5
	_coup_d_oeil = 1.2                             # (Il ne regarde pas ailleurs tout de suite.)
	if _tourne_pour_parler and not en_mouvement:   # Il s'était tourné vers le héros : il se remet dans sa direction de départ
		regard = regard_de_depart                  # (le garde regarde de nouveau la route, le marchand son étal...).
		apparence.arreter(regard)
	_tourne_pour_parler = false                    # (Après une scène animée, il garde la direction choisie par la scène.)
	if _a_parle_de_la_quete:                       # Il vient de parler de sa quête (pas après une scène animée) :
		_a_parle_de_la_quete = false
		var reaction := Emotes.apres_discussion(nom_affiche)   # la quête avance (son marqueur change)...
		if reaction != "":
			emote(reaction)                        # ... et il réagit : un cœur s'il est content, une étincelle...


# ================================================================== LES ÉMOTES (bulles d'émotion)
# Inspiré de Stardew Valley (émotions de la journée, avec parcimonie) et de Pokémon (« ! » quand on le remarque).
# Les règles communes (au plus 3 bulles à l'écran, une à la fois) sont dans emotes.gd.

# Montre une émote au-dessus de sa tête TOUT DE SUITE (réaction à une action du héros : merci, surprise...).
# Renvoie la bulle (null s'il est invisible ou a déjà une bulle).
func emote(symbole: String, duree := Emotes.DUREE_VIE) -> BulleEmote:
	if not visible or not is_inside_tree():                   # Invisible (dans une maison) : pas de bulle.
		return null
	return Emotes.bulle_sur(self, symbole, duree)


# Le héros lui a rendu un service : un cœur au-dessus de sa tête (comme un cadeau aimé dans Stardew Valley).
func remercier() -> BulleEmote:
	return emote("♥", 1.8)


# Appelée à chaque image : décide s'il montre une émote (surprise, approche, ou émote « de vie »).
func vivre_emotes(delta: float) -> void:
	_avant_surprise = maxf(0.0, _avant_surprise - delta)      # Le temps passe pour la surprise...
	_avant_emote -= delta                                     # ... et pour la prochaine émote de vie.
	if en_discussion or Emotes.monde_occupe(self):            # Il parle, ou une scène / un dialogue est en cours : rien.
		return
	var heros := _heros_ici()                                 # Le héros, s'il est sur la même carte.
	if heros != null and visible and dedans == null:
		var distance := Vector2(heros.case - case).length()   # À combien de cases est le héros ?
		# 1. SURPRISE : le héros passe en courant tout près (« ! », et il se tourne vers lui, comme dans Pokémon).
		if surpris_si_on_court and _avant_surprise <= 0.0 and heros_court(heros) and distance <= DISTANCE_SURPRISE:
			if Emotes.bulles_a_l_ecran(self) < Emotes.MAX_A_L_ECRAN and emote("!", 0.9) != null:
				_avant_surprise = PAUSE_SURPRISE              # (Pas deux fois de suite, seulement si la bulle s'affiche.)
				_se_tourner_vers(heros)                       # Il regarde qui l'a surpris.
				return
		# 2. APPROCHE : le héros vient d'entrer dans son rayon (Willem s'inquiète quand on approche de la barrière).
		var pres := distance <= rayon_approche
		if emote_approche != "" and pres and not _heros_etait_pres and Emotes.place_libre(self):
			_heros_etait_pres = true
			emote(emote_approche)
			return
		_heros_etait_pres = pres
	# 3. ÉMOTE DE VIE : de temps en temps, selon son caractère (chant, colère...) ou son sommeil.
	if _avant_emote > 0.0:
		return
	var symbole := emote_de_vie()                             # Quelle émote, en ce moment ? ("" = aucune)
	if symbole == "":
		_avant_emote = intervalle_emotes * randf_range(0.6, 1.4)   # Rien à montrer : on réessaiera plus tard.
		return
	if not Emotes.place_libre(self):                          # Trop de bulles à l'écran, ou une toute nouvelle :
		_avant_emote = randf_range(1.0, 3.0)                  #   on réessaie bientôt.
		return
	if dort and dedans != null:                               # Il dort dans sa maison : les « Z » sortent de sa porte.
		Emotes.bulle_a(get_parent(), position + Vector2(0, HAUTEUR_BULLE_PORTE), "💤")
		_avant_emote = INTERVALLE_SOMMEIL * randf_range(0.6, 1.4)
		return
	emote(symbole)                                            # Sinon : la bulle au-dessus de sa tête.
	_avant_emote = intervalle_emotes * randf_range(0.6, 1.4)  # La prochaine, dans un moment (± 40 % : pas de rythme régulier).


# L'émote « de vie » qu'il montrerait maintenant ("" = aucune).
func emote_de_vie() -> String:
	if dedans != null:                                        # Dans une maison : seulement les « Z » s'il dort.
		return "💤" if dort else ""
	if not visible or en_mouvement or passe_la_porte():       # Il marche ou on ne le voit pas : pas d'émote.
		return ""
	if not emotes_nuit.is_empty() and Horloge.est_nuit():     # La nuit, il a ses émotes de nuit (inquiet...).
		return emotes_nuit.pick_random()
	if emotes_caractere.is_empty():                           # Pas d'émotes de caractère.
		return ""
	if souvenir_qui_calme != "" and Emotes.souvenirs.get(souvenir_qui_calme, false):   # Le héros a vu ce qui le rassure :
		return ""                                             #   il ne s'inquiète plus.
	return emotes_caractere.pick_random()                     # Une de ses émotes, au hasard.


# Vrai si le héros est en train de COURIR (en plein pas, à la vitesse de course).
static func heros_court(heros: Personnage) -> bool:
	return heros.en_mouvement and heros.vitesse >= Heros.VITESSE_COURSE - 1.0


# Le héros, s'il est sur la même carte que lui (sinon null).
func _heros_ici() -> Personnage:
	var heros := get_tree().get_first_node_in_group("heros") as Personnage
	if heros == null or heros.get_parent() != get_parent():   # Pas de héros, ou il est ailleurs.
		return null
	return heros


# Il se tourne vers le héros (sans bouger), s'il est arrêté.
func _se_tourner_vers(heros: Personnage) -> void:
	if en_mouvement:                                          # En plein pas : il garde sa direction.
		return
	var vers := heros.case - case                             # La direction du héros...
	vers = Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))   # ... réduite à haut/bas/gauche/droite.
	if vers != Vector2i.ZERO:
		regard = vers
		apparence.arreter(regard)
		_coup_d_oeil = 2.0                                    # (Il le regarde un moment avant de regarder ailleurs.)


# ================================================================== L'EMPLOI DU TEMPS (horaire)

# Appelée à chaque image (pour un PNJ qui a un horaire).
func _vivre_selon_horaire(delta: float) -> void:
	var e := Horaire.etape_a(horaire, Horloge.heure)          # L'étape qui correspond à l'heure actuelle.
	if e != etape or doit_s_abriter(e) != a_l_abri:           # L'heure de changer d'activité (ou la pluie commence / s'arrête) !
		_se_lever_banc()
		_terminer_chat_voisin()
		_arreter_travail_manuel()
		etape = e
		_preparer_etape()
	if dedans:                                                # Il est dans une maison :
		if Horaire.entre_dedans(_action) and _maison_visee == dedans:
			dort = _action == "dormir"                        #   il y reste (et dort si c'est l'heure) ;
		else:
			_sortir()                                         #   sinon il sort (s'il peut : la porte doit être libre).
		return
	if en_mouvement or en_discussion:                         # En plein pas, ou il parle : on ne décide rien.
		return
	attente -= delta                                          # Une petite pause ?
	if attente > 0.0:
		return
	if case == _but:                                          # Arrivé là où il voulait aller :
		_arrive()
		return
	if chemin.is_empty():                                     # Pas encore de chemin : on le cherche.
		chemin = Horaire.chemin(zone, case, _but, self)       # D'abord en contournant aussi les gens...
		if chemin.is_empty():
			chemin = Horaire.chemin(zone, case, _but, self, false)  # ... sinon en espérant qu'ils bougent.
		if chemin.is_empty():                                 # Vraiment aucun chemin : il réessaiera plus tard.
			attente = 1.0
			return
	if not tenter_pas(chemin.pop_front()):                    # Quelqu'un ou quelque chose lui barre la route :
		chemin.clear()                                        #   il oublie ce chemin (il en cherchera un autre),
		attente = 0.4                                         #   après une petite pause.
		if case + regard == _but and not Horaire.entre_dedans(_action):  # Quelqu'un est SUR sa case de travail :
			_but = Horaire.case_libre_pres_de(zone, _but, self)          #   il se met juste à côté.


# Lit l'étape en cours de l'horaire : où aller et quoi y faire.
func _preparer_etape() -> void:
	_se_lever_banc()
	_terminer_chat_voisin()
	_arreter_travail_manuel()
	_metier = ""
	_banc_vise = null
	var e: Array = horaire[etape]                             # [heure, lieu, action]
	_action = e[2]
	_maison_visee = null
	if e[1] is String:                                        # Le lieu est une maison (son nom dans la carte) :
		_maison_visee = zone.get_node_or_null(e[1]) as Maison
		_lieu = _maison_visee.case_porte() if _maison_visee else case   # on va devant sa porte.
	else:                                                     # Le lieu est une case :
		_lieu = e[1]
	a_l_abri = doit_s_abriter(etape)                          # Il pleut et il flâne sans raison : il rentre chez lui.
	if a_l_abri:
		_action = "entrer"                                    # (il entre, réveillé : il ressortira quand la pluie cessera)
		_maison_visee = chez_lui()
		_lieu = _maison_visee.case_porte()
	_but = _lieu                                              # C'est là qu'il marche.
	chemin.clear()                                            # L'ancien chemin ne sert plus.
	attente = 0.0                                             # Il part tout de suite.


# LA PLUIE (voir meteo.gd) : vrai s'il doit rentrer chez lui à cette étape de son horaire.
# Règle simple : il pleut dehors ici, il FLÂNE (dehors sans raison : pas son travail), il a une maison sur cette
# carte, et il n'a pas de quête en cours (marqueur « ! » ou autre : il reste là, pour ne pas casser la quête).
func doit_s_abriter(e: int) -> bool:
	if e < 0 or e >= horaire.size() or horaire[e][2] != "flaner":   # Il travaille, ou il est déjà dedans : non.
		return false
	return marqueur == "" and chez_lui() != null and Meteo.pluie_sur(zone)


# Sa maison : celle où il dort (la 1re étape « dormir » de son horaire), si elle est sur cette carte (sinon null).
func chez_lui() -> Maison:
	for e in horaire:
		if e[2] == "dormir" and e[1] is String and zone:
			return zone.get_node_or_null(e[1]) as Maison
	return null


# Il est arrivé à sa case : il fait l'action de l'étape.
func _arrive() -> void:
	match _action:
		"entrer", "dormir":                                   # Devant la porte : il entre.
			if _maison_visee:
				_entrer(_maison_visee)
		"flaner":                                             # Sur la place : il s'assoit sur le banc visé, bavarde, ou choisit un coin.
			if _banc_vise != null and is_instance_valid(_banc_vise) and case == _case_banc + Vector2i.DOWN and _place_banc_libre(_case_banc):
				_s_asseoir_banc(_banc_vise, _case_banc, randf_range(4.0, 8.0))
				_banc_vise = null
				return
			_banc_vise = null
			_tenter_chat_voisin()                             # Regarde si un autre flâneur est tout près pour discuter.
			if _en_chat_voisin:
				return
			_but = _coin_de_flanerie()
			attente = randf_range(2.5, 6.0)                   # Après une pause de quelques secondes (il regarde autour).
		_:                                                    # "aller" : reste à son poste (banc, forge ou jardin s'il y en a un).
			_detecter_metier()
			if _metier != "":
				_orienter_vers_case(_cible_travail)
				attente = 0.2
				return
			var banc := _banc_derriere(case)                  # S'il est juste devant un banc libre (ex : Roland), il s'assoit.
			if banc != null and _place_banc_libre(case + Vector2i.UP):
				_s_asseoir_banc(banc, case + Vector2i.UP, -1.0)
				return
			regard = Vector2i.DOWN
			apparence.arreter(regard)
			attente = randf_range(2.0, 5.0)                   # (Pendant ce temps, il jette parfois un coup d'œil autour.)


# Une case libre au hasard, à 2 cases au plus du lieu de flânerie (ou un banc libre tout proche).
func _coin_de_flanerie() -> Vector2i:
	if _cooldown_banc <= 0.0 and randf() < 0.45:              # Cherche parfois un banc libre à portée de flânerie :
		var choix := _chercher_banc_libre()
		if not choix.is_empty():
			_banc_vise = choix[0]
			_case_banc = choix[1]
			return _case_banc + Vector2i.DOWN
	for i in 8:                                               # 8 essais au hasard.
		var r := Horaire.RAYON_FLANERIE
		var c := _lieu + Vector2i(randi_range(-r, r), randi_range(-r, r))
		if zone.est_libre(c, self) and not cache_par_une_maison(zone, c):   # Une case libre, où on le voit :
			return c                                          # on la prend.
	return case                                               # Rien de libre : il reste où il est.


# Vrai si un personnage debout sur cette case serait caché derrière une maison (sous son toit).
# (Vu sur une capture : Sana jouait « sous » le toit de la forge, on ne voyait que sa tête.)
static func cache_par_une_maison(z: Zone, c: Vector2i) -> bool:
	var pieds := z.to_global(centre(c))                       # Ses pieds, en pixels du monde.
	for m in z.get_children():                                # Chaque maison de la carte...
		if m is Maison and pieds.y < m.origine_tri() and m.rect_dessin().has_point(pieds + Vector2(0, -6)):
			return true                                       # ... ses pieds sont derrière son dessin : caché.
	return false


# Il entre dans une maison : la porte s'ouvre, il avance dans l'embrasure en s'effaçant (0,3 s), puis la porte
# se referme. Sa case est libérée tout de suite. instantane = vrai au chargement de la carte (pas d'animation).
func _entrer(m: Maison, instantane := false) -> void:
	dedans = m
	dort = _action == "dormir"
	chemin.clear()
	zone.liberer(case, self)                                  # Sa case redevient libre (le héros peut passer).
	zone.liberer(case_visee, self)
	var devant := position                                    # Là où il est (devant la porte).
	case = m.case_de_la_porte()                               # Il est « dans la porte » (une case du mur, que personne n'occupe).
	case_visee = case
	if instantane:                                            # Au chargement : il est déjà dedans,
		position = centre(case)
		visible = false                                       # on ne le voit pas.
		return
	position = devant                                         # Sinon : il part de devant la porte...
	regard = Vector2i.UP                                      # ... tourné vers elle,
	apparence.arreter(regard)
	_commencer_porte(m, true)                                 # ... et passe la porte en s'effaçant.


# Il ressort de la maison : il réapparaît devant la porte. Renvoie faux si la porte est bloquée.
func _sortir() -> bool:
	var porte := dedans.case_porte()                          # La case devant la porte.
	if not zone.est_libre(porte, self):                       # Quelqu'un est devant : il attend.
		return false
	var maison := dedans
	dedans = null
	dort = false
	case = porte                                              # Il ressort devant la porte (la case est à lui tout de suite)...
	case_visee = porte
	position = centre(porte)
	zone.occuper(porte, self)
	regard = Vector2i.DOWN                                    # ... tourné vers nous.
	apparence.arreter(regard)
	visible = true
	attente = 0.3                                             # Petite pause avant de partir.
	_commencer_porte(maison, false)                           # La porte s'ouvre et il apparaît en fondu.
	return true


# Commence le passage de la porte : la porte s'ouvre, le fondu démarre.
func _commencer_porte(m: Maison, entre: bool) -> void:
	_anim_maison = m
	_anim_entre = entre
	_anim_porte = DUREE_PORTE
	m.ouvrir_porte()                                          # La porte s'ouvre (elle s'assombrit : on voit le noir dedans).
	_animer_porte(0.0)                                        # La 1re image du fondu tout de suite.


# Une image du passage de porte : il glisse d'une demi-case et s'efface (il entre) ou apparaît (il sort).
func _animer_porte(delta: float) -> void:
	_anim_porte = maxf(0.0, _anim_porte - delta)
	var k := 1.0 - _anim_porte / DUREE_PORTE                  # L'avancement : de 0 (début) à 1 (fin).
	var bas := centre(_anim_maison.case_porte())              # Devant la porte.
	var haut := bas + Vector2(0, -MONTEE_PORTE)               # Une demi-case plus haut, dans l'embrasure.
	if _anim_entre:                                           # Il entre : il monte et s'efface.
		position = bas.lerp(haut, k)
		modulate.a = 1.0 - k
	else:                                                     # Il sort : il descend et apparaît.
		position = haut.lerp(bas, k)
		modulate.a = k
	if _anim_porte <= 0.0:                                    # Fini :
		modulate.a = 1.0                                      #   (il redevient opaque pour la prochaine fois)
		if _anim_entre:
			position = centre(case)                           #   rangé dans la porte,
			visible = false                                   #   et on ne le voit plus.
		_anim_maison.fermer_porte()                           #   La porte se referme.
		_anim_maison = null


# Vrai pendant qu'il passe une porte (fondu en cours).
func passe_la_porte() -> bool:
	return _anim_porte > 0.0


# Au chargement de la carte : il est TOUT DE SUITE là où son horaire le met (dans sa maison, au travail...).
func _se_placer_selon_horaire() -> void:
	etape = Horaire.etape_a(horaire, Horloge.heure)           # L'étape de l'heure actuelle.
	_preparer_etape()
	if Horaire.entre_dedans(_action) and _maison_visee:       # Il doit être dans une maison : il y est déjà.
		_entrer(_maison_visee, true)
		return
	var c := Horaire.case_libre_pres_de(zone, _lieu, self)    # Sinon : sur son lieu (ou juste à côté si c'est pris).
	zone.liberer(case, self)                                  # Il quitte sa case de départ...
	case = c                                                  # ... pour celle du lieu.
	case_visee = c
	position = centre(c)
	zone.occuper(c, self)
	_detecter_metier()                                        # Détecte tout de suite enclume/jardin au chargement.
	if _metier != "":
		_orienter_vers_case(_cible_travail)
	elif _action == "aller":
		var banc := _banc_derriere(c)
		if banc != null and _place_banc_libre(c + Vector2i.UP):
			_s_asseoir_banc(banc, c + Vector2i.UP, -1.0)


# ================================================================== BANCS, VOISINS, FORGERON ET JARDINIER

# Vrai si ce personnage possède l'animation LPC demandée ("sit", "slash"...).
func _a_animation(nom_anim: String) -> bool:
	if look != null:
		for infos in look.calques:
			if "/body/bodies/" in str(infos["dossier"]):
				return ResourceLoader.exists(str(infos["dossier"]) + "/" + nom_anim + ".png")
		return false
	if dossier_apparence == "":
		return false
	var dir := DirAccess.open(dossier_apparence)
	if dir != null:
		return dir.dir_exists(nom_anim)
	var entrees := Array(ResourceLoader.list_directory(dossier_apparence))
	return entrees.has(nom_anim) or entrees.has(nom_anim + "/")


# Recharge la planche LPC demandée ("walk", "sit", "slash") puis affiche une direction et une colonne.
func _charger_animation(nom_anim: String, dir: Vector2i, colonne := 0) -> void:
	if apparence == null:
		return
	if look != null:
		apparence.charger_heros(look, nom_anim)
	elif dossier_apparence != "":
		apparence.charger(dossier_apparence, nom_anim)
	apparence.ligne = Apparence.LIGNE_SELON_DIRECTION.get(dir, 2)
	apparence.en_marche = false
	apparence._afficher(colonne)


# Renvoie le Decor "banc" couvrant la case juste au-dessus de c, sinon null.
func _banc_derriere(c: Vector2i) -> Decor:
	if zone == null:
		return null
	var dessus := c + Vector2i.UP
	for enfant in zone.get_children():
		if enfant is Decor and (enfant as Decor).type == "banc" and (enfant as Decor).cases_couvertes().has(dessus):
			return enfant as Decor
	return null


# Vrai si aucun autre PNJ n'est déjà assis sur cette place de banc (et pas devant une porte).
func _place_banc_libre(case_assise: Vector2i) -> bool:
	if zone == null:
		return false
	var devant := case_assise + Vector2i.DOWN
	for enfant in zone.get_children():
		if enfant is Maison and (enfant as Maison).case_porte() == devant:
			return false
		if enfant is Pnj and enfant != self and (enfant as Pnj).assis_banc and (enfant as Pnj)._case_banc == case_assise:
			return false
	return true


# Cherche un banc libre à portée de flânerie (<= RAYON_FLANERIE + 1 de _lieu). Renvoie [Decor, case_assise] ou [].
func _chercher_banc_libre() -> Array:
	if zone == null:
		return []
	var candidates := []
	for enfant in zone.get_children():
		if not (enfant is Decor) or (enfant as Decor).type != "banc":
			continue
		for c_assise in (enfant as Decor).cases_couvertes():
			var c_devant := c_assise + Vector2i.DOWN
			var ecart := maxi(absi(c_devant.x - _lieu.x), absi(c_devant.y - _lieu.y))
			if ecart > Horaire.RAYON_FLANERIE + 1:
				continue
			if zone.est_libre(c_devant, self) and not cache_par_une_maison(zone, c_devant) and _place_banc_libre(c_assise):
				candidates.append([enfant, c_assise])
	return candidates.pick_random() if not candidates.is_empty() else []


# Installe le PNJ assis sur le banc (utilise la planche LPC "sit" colonne 2 si elle existe).
func _s_asseoir_banc(banc: Decor, case_assise: Vector2i, duree: float) -> void:
	assis_banc = true
	_banc_vise = banc
	_case_banc = case_assise
	_temps_assis = duree
	regard = Vector2i.DOWN
	if _a_animation("sit"):
		_en_anim_sit = true
		_charger_animation("sit", Vector2i.DOWN, COLONNE_ASSIS_BANC)
	else:
		_en_anim_sit = false
		apparence.arreter(Vector2i.DOWN)
	apparence.position = Vector2(0.0, DECALAGE_ASSIS_Y)


# Fait se lever le PNJ du banc (avant de repartir, parler ou changer d'étape).
func _se_lever_banc() -> void:
	if not assis_banc:
		return
	assis_banc = false
	_banc_vise = null
	_temps_assis = 0.0
	if apparence != null:
		apparence.position = Vector2.ZERO
		if _en_anim_sit:
			_en_anim_sit = false
			_charger_animation("walk", regard, 0)
		apparence.arreter(regard)


# Fait s'écouler le temps assis sur le banc ; renvoie vrai tant que le PNJ reste assis.
func _vivre_assis_banc(delta: float) -> bool:
	if not assis_banc:
		return false
	if en_discussion:
		_se_lever_banc()
		return false
	if not horaire.is_empty():                                # Surveille les changements d'étape et la pluie même assis.
		var e := Horaire.etape_a(horaire, Horloge.heure)
		if e != etape or doit_s_abriter(e) != a_l_abri:
			_se_lever_banc()
			return false
	if _temps_assis > 0.0:                                    # Durée finie pour les flâneurs ; illimitée (-1) pour "aller" sur un banc.
		_temps_assis -= delta
		if _temps_assis <= 0.0:
			_se_lever_banc()
			_cooldown_banc = randf_range(8.0, 15.0)
			_but = _coin_de_flanerie()
			attente = 0.3
			return false
	return true


# Cherche un voisin proche disponible pour une courte discussion silencieuse sans texte.
func _tenter_chat_voisin() -> void:
	if zone == null or not visible or dedans != null or en_mouvement or en_discussion or assis_banc or _en_chat_voisin:
		return
	if _metier != "" or _cooldown_chat > 0.0 or Emotes.monde_occupe(self):
		return
	if horaire.is_empty() and not se_promene:                 # Un garde immobile sans horaire reste tourné vers son poste.
		return
	if not horaire.is_empty() and _action != "flaner":        # Avec horaire : seuls les flâneurs s'arrêtent bavarder.
		return
	for enfant in zone.get_children():
		if not (enfant is Pnj) or enfant == self:
			continue
		var autre := enfant as Pnj
		if not autre.visible or autre.dedans != null or autre.en_mouvement or autre.en_discussion or autre.assis_banc or autre._en_chat_voisin:
			continue
		if autre._metier != "" or autre._cooldown_chat > 0.0:
			continue
		if autre.horaire.is_empty() and not autre.se_promene:
			continue
		if not autre.horaire.is_empty() and autre._action != "flaner":
			continue
		if Vector2(autre.case - case).length() <= PORTEE_CHAT_VOISIN:
			_demarrer_chat_voisin(autre)
			return


# Lance une discussion silencieuse à deux : chacun se tourne vers l'autre avec de petites bulles muettes.
func _demarrer_chat_voisin(autre: Pnj) -> void:
	var duree := randf_range(3.5, 5.2)
	_en_chat_voisin = true
	_partenaire_chat = autre
	_temps_chat = duree
	_temps_reponse_chat = 1.6
	autre._en_chat_voisin = true
	autre._partenaire_chat = self
	autre._temps_chat = duree
	autre._temps_reponse_chat = -1.0
	_se_tourner_vers(autre)
	autre._se_tourner_vers(self)
	if Emotes.place_libre(self):
		Emotes.bulle_discussion(self, "...")                  # Petite bulle sans texte et sans son.


# Fait avancer la discussion entre deux voisins ; renvoie vrai tant qu'elle dure.
func _vivre_chat_voisin(delta: float) -> bool:
	if not _en_chat_voisin:
		return false
	if en_discussion or not is_instance_valid(_partenaire_chat) or _partenaire_chat.en_discussion or _partenaire_chat.dedans != null:
		_terminer_chat_voisin()
		return false
	if not horaire.is_empty():
		var e := Horaire.etape_a(horaire, Horloge.heure)
		if e != etape or doit_s_abriter(e) != a_l_abri:
			_terminer_chat_voisin()
			return false
	if _temps_reponse_chat >= 0.0:
		_temps_reponse_chat -= delta
		if _temps_reponse_chat < 0.0 and Emotes.place_libre(_partenaire_chat):
			Emotes.bulle_discussion(_partenaire_chat, ["...", "♪", "✦"].pick_random())
	_temps_chat -= delta
	if _temps_chat <= 0.0:
		_terminer_chat_voisin()
		return false
	return true


# Met fin proprement à la discussion entre voisins.
func _terminer_chat_voisin() -> void:
	if not _en_chat_voisin:
		return
	var partenaire := _partenaire_chat
	_en_chat_voisin = false
	_partenaire_chat = null
	_temps_chat = 0.0
	_temps_reponse_chat = -1.0
	_cooldown_chat = randf_range(12.0, 20.0)
	attente = randf_range(0.6, 1.4)
	if is_instance_valid(partenaire) and partenaire._en_chat_voisin:
		partenaire._terminer_chat_voisin()


# Détecte si le PNJ travaille juste à côté d'une enclume (forgeron) ou de cultures (jardinier).
func _detecter_metier() -> void:
	_metier = ""
	if zone == null or not visible or dedans != null:
		return
	if not horaire.is_empty() and _action != "aller":         # Seuls les postes fixes ("aller") ou PNJ dédiés travaillent.
		return
	if horaire.is_empty() and se_promene:                     # Un promeneur libre ne reste pas cloué à un outil.
		return
	var dist_enclume := 99.0
	var case_enclume := Vector2i.ZERO
	var dist_jardin := 99.0
	var case_jardin := Vector2i.ZERO
	for enfant in zone.get_children():
		if not (enfant is Decor):
			continue
		var d := enfant as Decor
		if d.type in ["enclume", "enclume_forge"]:
			for cc in d.cases_couvertes():
				var dist := Vector2(cc - case).length()
				if dist <= 2.25 and dist < dist_enclume:
					dist_enclume = dist
					case_enclume = cc
		elif d.type in ["culture", "semis", "citrouille", "chou", "mais", "ble"]:
			for cc in d.cases_couvertes():
				var dist := Vector2(cc - case).length()
				if dist <= 2.25 and dist < dist_jardin:
					dist_jardin = dist
					case_jardin = cc
	if dist_enclume < 99.0:
		_metier = "forgeron"
		_cible_travail = case_enclume
	elif dist_jardin < 99.0:
		_metier = "jardinier"
		_cible_travail = case_jardin


# Oriente le PNJ vers une case précise de la carte.
func _orienter_vers_case(cible: Vector2i) -> void:
	var vers := cible - case
	if vers == Vector2i.ZERO:
		return
	var dir := Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))
	if dir != Vector2i.ZERO:
		regard = dir
		apparence.arreter(regard)


# Fait vivre le travail du forgeron (enclume + son synchrone) ou du jardinier (arroser/bêcher).
func _vivre_travail_manuel(delta: float) -> bool:
	if _metier == "" or not visible or dedans != null or en_mouvement or en_discussion:
		return false
	if not horaire.is_empty():
		var e := Horaire.etape_a(horaire, Horloge.heure)
		if e != etape or doit_s_abriter(e) != a_l_abri:
			_arreter_travail_manuel()
			return false
	if _metier == "forgeron" and not Sons.est_heure_travail_forge(Horloge.heure):
		_arreter_travail_manuel()
		return false
	if not _en_geste_travail:
		_pause_travail -= delta
		if _pause_travail <= 0.0:
			_demarrer_geste_travail()
		return true
	_temps_geste += delta
	if _metier == "forgeron":
		_animer_geste_forgeron()
	else:
		_animer_geste_jardinier()
	return true


# Démarre un coup de marteau sur l'enclume ou une action de jardinage (arroser / bêcher).
func _demarrer_geste_travail() -> void:
	_orienter_vers_case(_cible_travail)
	_en_geste_travail = true
	_temps_geste = 0.0
	_son_coup_joue = false
	if _metier == "forgeron":
		if _coups_restants <= 0:
			_coups_restants = randi_range(3, 5)
		if not _en_anim_action and _a_animation("slash"):
			_en_anim_action = true
			_charger_animation("slash", regard, 0)
	else:
		_mode_jardin = "becher" if _mode_jardin == "arroser" else "arroser"
		if not _en_anim_action and _a_animation("slash"):
			_en_anim_action = true
			_charger_animation("slash", regard, 0)
		nb_gestes_jardin += 1


# Anime un coup de marteau sur l'enclume : le son retentit pile au moment de l'impact.
func _animer_geste_forgeron() -> void:
	const DUREE_COUP := 0.46
	const MOMENT_IMPACT := 0.23
	var k := clampf(_temps_geste / DUREE_COUP, 0.0, 1.0)
	if _en_anim_action:
		var col := mini(5, int(k * 6.0))
		apparence.ligne = Apparence.LIGNE_SELON_DIRECTION.get(regard, 2)
		apparence._afficher(col)
	else:
		var elan := sin(k * PI) * 2.5
		apparence.position = Vector2(regard) * elan
	if not _son_coup_joue and _temps_geste >= MOMENT_IMPACT:
		_son_coup_joue = true
		nb_coups_forge += 1
		Sons.jouer_marteau_forge(global_position)
		_emettre_particules_travail("etincelles")
	if _temps_geste >= DUREE_COUP:
		_en_geste_travail = false
		apparence.position = Vector2.ZERO
		_coups_restants -= 1
		if _coups_restants > 0:
			_pause_travail = randf_range(0.16, 0.28)
			if _en_anim_action:
				apparence._afficher(0)
		else:
			_pause_travail = randf_range(2.6, 4.4)
			_restaurer_pose_travail()


# Anime le jardinier : arrose avec de petites gouttes bleues ou bêche avec de la terre.
func _animer_geste_jardinier() -> void:
	const DUREE_GESTE := 0.72
	const MOMENT_EFFET := 0.32
	var k := clampf(_temps_geste / DUREE_GESTE, 0.0, 1.0)
	if _en_anim_action:
		var col := mini(5, int(k * 5.0))
		apparence.ligne = Apparence.LIGNE_SELON_DIRECTION.get(regard, 2)
		apparence._afficher(col)
	else:
		apparence.position = Vector2(regard) * (sin(k * PI) * 2.0) + Vector2(0.0, sin(k * PI) * 1.5)
	if not _son_coup_joue and _temps_geste >= MOMENT_EFFET:
		_son_coup_joue = true
		_emettre_particules_travail(_mode_jardin)
	if _temps_geste >= DUREE_GESTE:
		_en_geste_travail = false
		apparence.position = Vector2.ZERO
		_pause_travail = randf_range(2.0, 3.6)
		_restaurer_pose_travail()


# Interrompt tout geste de travail (quand le héros parle au PNJ ou à un changement d'étape).
func _arreter_travail_manuel() -> void:
	_en_geste_travail = false
	_coups_restants = 0
	_temps_geste = 0.0
	if apparence != null:
		apparence.position = Vector2.ZERO
	_restaurer_pose_travail()


# Remet la planche "walk" si "slash" était chargée pour un geste d'artisanat.
func _restaurer_pose_travail() -> void:
	if _en_anim_action:
		_en_anim_action = false
		_charger_animation("walk", regard, 0)


# Crée des particules pixel art (étincelles de forge, gouttes d'eau ou terre bêchée).
func _emettre_particules_travail(genre: String) -> void:
	var dir := Vector2(regard)
	var depart := dir * 20.0 + Vector2(0.0, -4.0)
	var nb := 6 if genre == "arroser" else 5
	for i in nb:
		var vel := Vector2(randf_range(-18.0, 18.0), randf_range(-34.0, -14.0))
		var col := Color(1.0, 0.78, 0.25)
		if genre == "arroser":
			vel = dir * randf_range(10.0, 22.0) + Vector2(randf_range(-8.0, 8.0), randf_range(-14.0, -4.0))
			col = Color(0.45, 0.78, 1.0)
		elif genre == "becher":
			col = Color(0.54, 0.36, 0.20)
		elif i % 2 == 1:
			col = Color(1.0, 0.42, 0.14)
		_particules_travail.append({"pos": depart + Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0)), "vel": vel, "age": 0.0, "duree": 0.34, "couleur": col})


# Fait avancer et disparaître les particules d'artisanat.
func _maj_particules_travail(delta: float) -> void:
	if _particules_travail.is_empty():
		return
	var actives: Array[Dictionary] = []
	for p: Dictionary in _particules_travail:
		var age: float = float(p["age"]) + delta
		if age < float(p["duree"]):
			p["age"] = age
			p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
			p["vel"] = (p["vel"] as Vector2) + Vector2(0.0, 85.0 * delta)
			actives.append(p)
	_particules_travail = actives
	if _effets_travail != null:
		_effets_travail.queue_redraw()


# Dessine les particules pixel art (étincelles, eau, terre) autour de l'outil.
func _dessiner_effets_travail() -> void:
	for p: Dictionary in _particules_travail:
		var alpha := clampf(1.0 - float(p["age"]) / float(p["duree"]), 0.0, 1.0)
		var col := Color(p["couleur"] as Color, alpha)
		_effets_travail.draw_rect(Rect2((p["pos"] as Vector2).floor(), Vector2(2, 2)), col)


# Le texte quand le héros frappe à une porte fermée : il dépend de qui est à l'intérieur.
static func texte_quand_on_frappe(maison: Maison) -> String:
	var gens: Array = []                                      # Les PNJ entrés dans cette maison.
	if maison.get_parent():
		gens = maison.get_parent().get_children().filter(func(n): return n is Pnj and n.dedans == maison)
	if gens.is_empty():                                       # Personne : le texte habituel de la maison.
		return maison.texte_porte_fermee
	for p in gens:                                            # Quelqu'un dort ?
		if p.dort:
			return "Tu frappes... Chut ! %s dort." % p.nom_affiche
	return "%s, derrière la porte : « Pas maintenant, reviens plus tard ! »" % gens[0].nom_affiche
