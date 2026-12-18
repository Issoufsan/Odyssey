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


func _process(delta: float) -> void:
	super(delta)                                   # Le déplacement commun (personnage.gd).
	vivre_emotes(delta)                            # Ses émotes : chant, sommeil, surprise... (voir plus bas).
	if _anim_porte > 0.0:                          # Il passe une porte (fondu) : il ne fait rien d'autre.
		_animer_porte(delta)
		return
	_regarder_autour(delta)                        # Pendant une pause, il regarde de temps en temps autour de lui.
	if not horaire.is_empty():                     # Avec un horaire : il suit son emploi du temps...
		_vivre_selon_horaire(delta)
		return                                     # ... et ne se promène PAS au hasard.
	if en_mouvement or en_discussion or not se_promene:
		return
	attente -= delta
	if attente > 0.0:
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
	if en_mouvement or en_discussion or attente < 0.6 or not visible or not pas_imposes.is_empty():   # Il marche, il parle,
		return                                         # une scène animée le dirige, ou la pause finit : non.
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
		"flaner":                                             # Sur la place : il choisit un autre coin tout près.
			_but = _coin_de_flanerie()
			attente = randf_range(2.5, 6.0)                   # Après une pause de quelques secondes (il regarde autour).
		_:                                                    # "aller" : il reste là, tourné vers nous.
			regard = Vector2i.DOWN
			apparence.arreter(regard)
			attente = randf_range(2.0, 5.0)                   # (Pendant ce temps, il jette parfois un coup d'œil autour.)


# Une case libre au hasard, à 2 cases au plus du lieu de flânerie (ou le lieu lui-même).
func _coin_de_flanerie() -> Vector2i:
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
