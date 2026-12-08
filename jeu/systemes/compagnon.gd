# compagnon.gd : un COMPAGNON qui accompagne le héros sur la carte (essai : Lysa).
# Ce qu'il sait faire :
#   1. SUIVRE le héros (1 à 2 cases derrière lui), contourner les obstacles (AStarGrid2D) et s'arrêter avec lui ;
#   2. REVENIR près du héros s'il est trop loin ou bloqué sans chemin ;
#   3. MENU [E] : « Parler » (dialogues à choix + affinité), « Donner un objet » (réaction ♥ / 💢), « Attends ici » / « Suis-moi ».

class_name Compagnon
extends Pnj

const DISTANCE_SUIVI_MIN := 1                  # Distance voulue derrière le héros (en cases).
const DISTANCE_SUIVI_MAX := 2                  # Distance maximale acceptable avant de se rapprocher.
const DISTANCE_TROP_LOIN := 10                 # Au-delà de cette distance (cases), le compagnon rejoint le héros.
const DELAI_BLOQUE := 1.0                      # Secondes bloqué sans passage avant de rejoindre le héros.
const VITESSE_SUIVI := Heros.VITESSE_MARCHE    # Vitesse normale (égale à la marche du héros).
const VITESSE_RATTRAPAGE := Heros.VITESSE_COURSE   # Vitesse de rattrapage quand il est loin ou que le héros court.
const PV_DEPART := 60                          # Points de vie de départ du compagnon (3 cœurs = 60 PV).

# Objets du catalogue que Lysa apprécie (♥, +1 affinité) et sa réplique de remerciement.
const CADEAUX_AIMES := {
	"croc_loup": "Bon tranchant. Ça fera des pointes solides pour mes flèches. Merci.",
	"couteau": "Bonne lame, bien équilibrée. Toujours utile sur la route. Merci.",
	"soie_araignee": "Solide. Parfait pour réparer une sangle ou renforcer une corde.",
	"fourrure_loup": "Chaud et discret. Pour les nuits de garde dehors, ça servira.",
	"potion_soin": "Prudent. On ne sait jamais quand le prochain coup tombera. Merci.",
	"sauge": "Contre la fatigue de la marche ? Pratique. Je la garde.",
	"pomme": "Simple, pas encombrant, ça tient au ventre sans ralentir. Merci.",
	"pain": "De quoi tenir jusqu'au soir. Merci pour la ration.",
	"livre_val_aube": "... Il y a des cartes dessinées là-dedans. Ça me sera utile.",
	"herbier_ysolde": "Reconnaître ce qui soigne et ce qui tue en forêt... Bon réflexe.",
	"livre_breches": "... Vieille encre, mais de bonnes notes de terrain. Je le lirai ce soir.",
}

# Objets du catalogue que Lysa refuse sèchement (💢, -1 affinité) et sa réplique.
const CADEAUX_REFUSES := {
	"dague_rouillee": "Une lame rouillée casse au premier choc. Ne me refile pas ça.",
	"cle_rouillee": "Une clé qui n'ouvre rien ? Je ne porte pas de ferraille inutile.",
	"os": "... Garde tes trophées de crypte pour toi.",
	"gelee_verte": "Gluant sur le cuir et sur la corde... Éloigne ça de mon arc.",
	"aile_chauve_souris": "Ça pue la cave et ça ne sert à rien sur la route. Non.",
	"fromage": "Tu veux attirer toutes les bêtes à trois lieues avec cette odeur ? Garde-le.",
	"viande_crue": "On ne campe pas pour rôtir un sanglier en pleine reconnaissance. Range ça.",
	"trefle": "La chance ne sauve personne quand une flèche part. Je n'en veux pas.",
	"plume": "Trop molle pour empenner une flèche, et le blanc se voit de loin. Inutile.",
	"livre_primordiaux": "Des images et des prières ? Tu te trompes de personne.",
	"contes_lisiere": "Je n'ai plus l'âge des histoires pour dormir. Garde ton livre.",
	"livre_guilde": "Un guide pour les débutants... Tu te moques de moi ?",
}

# Objets personnels ou spéciaux qu'on ne propose jamais en cadeau.
const OBJETS_EXCLUS := ["pieces", "gourde", "tunique", "carnet_arpenteur", "insigne_gorn"]

@export var nom_compagnon := "Lysa"            # Nom utilisé pour les dialogues, l'affinité et le menu.
@export var pv_max := PV_DEPART                # Points de vie maximum du compagnon hors combat.

var pv := PV_DEPART                            # Points de vie actuels du compagnon sur la carte.
var barre_vie: BarreVieCarte = null            # Petite barre de vie au-dessus de la tête (visible seulement si blessé).
var en_attente := false                        # Vrai quand le compagnon garde sa position (« Attends ici »).
var _veut_suivre := false                      # Vrai quand il doit se rapprocher ou se replacer derrière le héros.
var _derniere_case_heros := Vector2i(-999, -999)   # Dernière case connue du héros (pour repérer ses déplacements).
var _dernier_but := Vector2i(-999, -999)       # Dernière case visée par la recherche de chemin.
var _temps_bloque := 0.0                       # Temps passé bloqué sans chemin libre.
var _heros_interlocuteur: Personnage = null    # Le héros en cours de discussion.


# Prépare le compagnon (immobile par défaut hors suivi, vitesse alignée sur le héros).
func _ready() -> void:
	se_promene = false                         # Un compagnon ne flâne pas au hasard.
	surpris_si_on_court = false                # Il ne s'étonne pas quand le héros court près de lui.
	nom_affiche = nom_compagnon                # Le nom affiché dans les dialogues et le journal.
	super()                                    # Initialisation commune du PNJ et de son apparence.
	vitesse = VITESSE_SUIVI                    # Vitesse de marche alignée sur celle du héros.
	pv_max = maxi(1, pv_max)                   # Garantit un maximum d'au moins 1 PV.
	pv = clampi(pv, 0, pv_max)                 # Garde les PV dans les bornes valides.
	barre_vie = BarreVieCarte.new()            # Crée la petite barre de vie sur la carte.
	barre_vie.name = "BarreVieCarte"           # Nom du nœud pour le retrouver facilement.
	barre_vie.position = Vector2(0.0, BarreVieCarte.HAUTEUR_PERSO)   # Place la barre juste au-dessus de la tête.
	add_child(barre_vie)                       # Accroche la barre au compagnon pour qu'elle le suive.
	barre_vie.definir(pv, pv_max)              # Règle l'état initial (cachée si en pleine forme).


# Met à jour le mouvement commun puis la logique de suivi du héros.
func _process(delta: float) -> void:
	super(delta)                               # Déplacement case par case et émotes du PNJ.
	_maj_barre_vie()                           # Synchronise la barre si les PV ont changé.
	if en_attente or en_discussion or not pas_imposes.is_empty() or _monde_en_scene() or zone == null:
		_temps_bloque = 0.0                    # Pas de suivi en attente, en dialogue ou en scène.
		return
	var heros := _heros_ici()                  # Cherche le héros sur la même carte.
	if heros == null:                          # Pas de héros ici :
		return                                 #   rien à suivre.
	_suivre_heros(delta, heros)                # Avance, contourne ou rejoint le héros.


# À la fin d'un pas : enchaîne immédiatement le pas suivant vers le héros si besoin.
func _continuer() -> bool:
	if en_attente or en_discussion or _monde_en_scene() or zone == null:
		return false                           # Arrêt net en attente, en dialogue ou en scène.
	var heros := _heros_ici()                  # Le héros sur la même carte.
	if heros == null:                          # Pas de héros :
		return false                           #   on s'arrête.
	var dist := _distance_cases(case, heros.case)   # Distance actuelle en cases.
	if dist > DISTANCE_TROP_LOIN:              # Trop loin :
		_rejoindre_heros(heros)                #   revient tout de suite près de lui.
		return false                           #   (pas de pas supplémentaire).
	var cible := _case_cible(heros)            # La case voulue derrière le héros.
	if case == cible or (not _veut_suivre and dist <= DISTANCE_SUIVI_MAX):
		_veut_suivre = false                   # Arrivé à bonne distance :
		chemin.clear()                         #   vide le chemin restant,
		_se_tourner_vers(heros)                #   regarde le héros,
		return false                           #   et s'arrête.
	return _avancer_vers_cible(heros, cible)   # Enchaîne le pas suivant sans pause.


# Met le compagnon en attente sur place.
func attendre() -> void:
	en_attente = true                          # Passe en mode attente.
	_veut_suivre = false                       # Ne cherche plus à suivre.
	_temps_bloque = 0.0                        # Réinitialise le compteur de blocage.
	chemin.clear()                             # Oublie le chemin en cours.


# Demande au compagnon de reprendre le suivi du héros.
func suivre() -> void:
	en_attente = false                         # Quitte le mode attente.
	_veut_suivre = true                        # Reprend la marche vers le héros.
	_temps_bloque = 0.0                        # Réinitialise le compteur de blocage.


# Règle directement les PV du compagnon (et son maximum si donné) puis met sa barre à jour.
func definir_pv(nouveaux_pv: int, nouveau_max := -1) -> void:
	if nouveau_max > 0:                        # Si un nouveau maximum est fourni :
		pv_max = nouveau_max                   #   met à jour le maximum.
	pv = clampi(nouveaux_pv, 0, pv_max)        # Borne les PV entre 0 et le maximum.
	_maj_barre_vie()                           # Actualise la barre de vie sur la carte.


# Retire des PV au compagnon (jamais sous 0) et renvoie les PV perdus.
func blesser(degats: int) -> int:
	var avant := pv                            # Mémorise les PV avant le coup.
	definir_pv(pv - maxi(0, degats))           # Retire les dégâts et actualise la barre.
	return avant - pv                          # Renvoie la perte réelle.


# Rend des PV au compagnon (jamais au-dessus du max) et renvoie les PV regagnés.
func soigner(soin: int) -> int:
	var avant := pv                            # Mémorise les PV avant le soin.
	definir_pv(pv + maxi(0, soin))             # Ajoute le soin et actualise la barre.
	return pv - avant                          # Renvoie le gain réel.


# Met la barre de vie en accord avec les PV actuels du compagnon.
func _maj_barre_vie() -> void:
	if barre_vie == null:                      # Si la barre n'est pas encore créée :
		return                                 #   rien à faire.
	if barre_vie.pv != pv or barre_vie.pv_max != pv_max:   # Si les PV ont changé :
		barre_vie.definir(pv, pv_max)          #   met à jour l'affichage et la visibilité.


# Ouvre le menu du compagnon quand le héros appuie sur E devant lui.
func parler(heros: Personnage) -> void:
	nom_affiche = nom_compagnon                # Assure le bon nom avant l'ouverture du menu.
	super.parler(heros)                        # Arrête le compagnon et le tourne vers le héros.
	_heros_interlocuteur = heros               # Mémorise l'interlocuteur pour les sous-menus.
	var monde := _monde()                      # Le monde (pour la boîte de dialogue).
	if monde == null:                          # Sans monde (test isolé) :
		return                                 #   on s'arrête là.
	var libelle_suivi := "Suis-moi" if en_attente else "Attends ici"   # Troisième choix selon l'état.
	var accroche := _phrase_accueil()          # Petite phrase d'accueil selon son état et son lien.
	monde.dialogue.ouvrir([accroche], nom_compagnon, ["Parler", "Donner un objet", libelle_suivi, "Au revoir"])
	monde.dialogue.choisi.connect(_sur_choix_menu.bind(monde, heros), CONNECT_ONE_SHOT)
	nom_affiche = ""                           # Empêche heros.gd d'écraser le menu via Dialogues.lancer().
	set_deferred("nom_affiche", nom_compagnon) # Restaure le nom même si repliques_pour() n'est pas appelé.


# Restaure le nom affiché et renvoie [] pour laisser parler() gérer le menu.
func repliques_pour(_heros: Personnage) -> Array:
	nom_affiche = nom_compagnon                # Restaure immédiatement le nom complet du compagnon.
	return []                                  # Vide : heros.gd n'ouvre rien par-dessus le menu.


# Liste les objets du sac qu'on peut offrir (sans doublon, hors objets exclus).
func objets_a_donner() -> Array[Dictionary]:
	var vus := {}                              # Identifiants déjà listés.
	var liste: Array[Dictionary] = []          # Liste renvoyée au menu.
	for i in Sac.contenu.taille():             # Parcourt chaque emplacement du sac.
		var p: Variant = Sac.contenu.pile_a(i) # La pile dans la case (ou null).
		if p == null:                          # Case vide :
			continue                           #   on passe.
		var id := str(p["id"])                 # Identifiant de l'objet.
		if id in OBJETS_EXCLUS or vus.has(id): # Exclu ou déjà listé :
			continue                           #   on passe.
		vus[id] = true                         # Marque cet objet comme déjà vu.
		liste.append({                         # Ajoute les infos utiles pour le menu.
			"id": id,
			"nom": CatalogueObjets.nom(id),
			"n": Sac.compter(id),
		})
	return liste                               # Retourne les cadeaux possibles.


# Fait réagir le compagnon à un objet offert depuis le sac (affinité + ♥/💢 + réplique).
func recevoir_cadeau(id_objet: String) -> Dictionary:
	if id_objet in OBJETS_EXCLUS or Sac.compter(id_objet) <= 0:
		return {"ok": false, "delta": 0, "emote": "", "texte": ""}
	Amitie.rencontrer(nom_compagnon, Dialogues.lieu_de(self))   # Enregistre la rencontre dans le journal.
	if CADEAUX_AIMES.has(id_objet):            # Objet apprécié :
		Sac.retirer(id_objet, 1)               #   l'objet est pris du sac,
		Amitie.ajouter(nom_compagnon, 1)       #   l'affinité monte,
		_montrer_reaction("♥")                 #   cœur au-dessus de sa tête.
		return {"ok": true, "delta": 1, "emote": "♥", "texte": str(CADEAUX_AIMES[id_objet])}
	if CADEAUX_REFUSES.has(id_objet):          # Objet refusé :
		Amitie.ajouter(nom_compagnon, -1)      #   l'affinité baisse (objet gardé dans le sac),
		_montrer_reaction("💢")                #   contrariété au-dessus de sa tête.
		return {"ok": true, "delta": -1, "emote": "💢", "texte": str(CADEAUX_REFUSES[id_objet])}
	return {"ok": true, "delta": 0, "emote": "", "texte": "Pas besoin pour l'instant, garde-le dans ton sac."}


# ------------------------------------------------------------------ LOGIQUE DE SUIVI


# Pilote le suivi du héros : avance, contourne, s'arrête ou téléporte si trop loin / bloqué.
func _suivre_heros(delta: float, heros: Personnage) -> void:
	var dist := _distance_cases(case, heros.case)   # Distance en cases jusqu'au héros.
	if _derniere_case_heros == Vector2i(-999, -999):
		_derniere_case_heros = heros.case      # Première mesure : retient la case de départ.
		_veut_suivre = dist > DISTANCE_SUIVI_MAX
	elif heros.case != _derniere_case_heros:   # Le héros vient de changer de case :
		_derniere_case_heros = heros.case      #   mémorise sa nouvelle case,
		_veut_suivre = true                    #   et active le suivi.
	if dist > DISTANCE_SUIVI_MAX:              # Trop écartée (même si le héros est immobile) :
		_veut_suivre = true                    #   se rapproche de lui.
	if dist > DISTANCE_TROP_LOIN and not en_mouvement:
		_rejoindre_heros(heros)                # Distance excessive : revient aussitôt près de lui.
		return
	if en_mouvement:                           # Un pas est déjà en cours :
		_temps_bloque = 0.0                    #   pas bloquée, on laisse le pas finir.
		return
	if not _veut_suivre and dist <= DISTANCE_SUIVI_MAX:
		_temps_bloque = 0.0                    # Déjà à portée et héros immobile :
		if not heros.en_mouvement:             #   reste tranquille et regarde le héros.
			_se_tourner_vers(heros)
		return
	var cible := _case_cible(heros)            # La meilleure case derrière le héros.
	if case == cible:                          # Déjà sur la bonne case :
		_veut_suivre = false                   #   suivi terminé pour l'instant,
		_temps_bloque = 0.0
		chemin.clear()
		_se_tourner_vers(heros)                #   regarde le héros.
		return
	if _avancer_vers_cible(heros, cible):      # Un pas a commencé :
		_temps_bloque = 0.0                    #   tout va bien.
		return
	_temps_bloque += delta                     # Impossible d'avancer (obstacle ou mur complet) :
	if _temps_bloque >= DELAI_BLOQUE:          # Bloquée trop longtemps :
		_rejoindre_heros(heros)                #   revient directement sur une case libre près de lui.


# Calcule le chemin si besoin et tente le prochain pas vers « cible ».
func _avancer_vers_cible(heros: Personnage, cible: Vector2i) -> bool:
	var dist := _distance_cases(case, heros.case)   # Distance au héros pour ajuster la vitesse.
	vitesse = VITESSE_RATTRAPAGE if (dist > DISTANCE_SUIVI_MAX or heros_court(heros)) else VITESSE_SUIVI
	if chemin.is_empty() or cible != _dernier_but:
		_dernier_but = cible                   # Mémorise la destination demandée.
		chemin = Horaire.chemin(zone, case, cible, self, true)   # Contourne obstacles et gens.
		if chemin.is_empty():                  # Chemin barré par quelqu'un :
			chemin = Horaire.chemin(zone, case, cible, self, false)  #   essaie en comptant sur le passage.
	if chemin.is_empty():                      # Aucun chemin disponible :
		return false                           #   bloquée.
	var dir: Vector2i = chemin.pop_front()     # Prochaine direction à prendre.
	if tenter_pas(dir):                        # Tente ce pas :
		return true                            #   réussi.
	chemin.clear()                             # Case bloquée au dernier moment : recalculera.
	return false


# Choisit la meilleure case libre autour du héros : 1 case derrière, puis 2 cases derrière, puis à côté.
func _case_cible(heros: Personnage) -> Vector2i:
	var dir := heros.regard if heros.regard != Vector2i.ZERO else Vector2i.DOWN
	var perp := Vector2i(-dir.y, dir.x)        # Direction perpendiculaire (droite/gauche du héros).
	var candidates: Array[Vector2i] = [        # Ordre de préférence des places :
		heros.case - dir,                      #   1. juste 1 case derrière le héros,
		heros.case - dir * 2,                  #   2. 2 cases derrière le héros,
		heros.case + perp,                     #   3. sur un flanc (1 case),
		heros.case - perp,                     #   4. sur l'autre flanc (1 case),
		heros.case - dir + perp,               #   5. en diagonale arrière (1),
		heros.case - dir - perp,               #   6. en diagonale arrière (2),
		heros.case + dir,                      #   7. devant lui en dernier recours.
	]
	for c in candidates:                       # Retient la première case praticable.
		if zone.est_libre(c, self):
			return c
	return Horaire.case_libre_pres_de(zone, heros.case - dir, self)   # Secours plus large.


# Téléporte proprement le compagnon sur une case libre près du héros (trop loin ou bloqué).
func _rejoindre_heros(heros: Personnage) -> void:
	var dest := _case_cible(heros)             # Cherche une case libre juste à côté du héros.
	if not zone.est_libre(dest, self):         # Aucune case libre trouvée :
		return                                 #   on évite d'écraser un obstacle.
	zone.liberer(case, self)                   # Libère l'ancienne case...
	zone.liberer(case_visee, self)             # ... et la case éventuellement réservée.
	en_mouvement = false                       # Interrompt un éventuel pas en cours.
	progres = 0.0
	chemin.clear()
	case = dest                                # Place le compagnon sur la nouvelle case.
	case_visee = dest
	position = centre(dest)
	zone.occuper(dest, self)                   # Réserve la case d'arrivée.
	_veut_suivre = false                       # Il est revenu près du héros.
	_temps_bloque = 0.0                        # Réinitialise le compteur de blocage.
	_se_tourner_vers(heros)                    # Se tourne vers le héros.


# Distance de grille (Manhattan) entre deux cases.
static func _distance_cases(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# ------------------------------------------------------------------ MENU D'INTERACTION (E)


# Phrase d'accueil courte affichée au-dessus des choix du menu.
func _phrase_accueil() -> String:
	if en_attente:
		return "Je garde la position. On repart quand tu veux."
	if Amitie.de(nom_compagnon) <= 2:
		return "Quoi encore ? Fais vite."
	return "Tu as besoin de quelque chose ?"


# Traite le choix principal : « Parler », « Donner un objet », « Attends ici » / « Suis-moi », « Au revoir ».
func _sur_choix_menu(index: int, monde: Monde, heros: Personnage) -> void:
	nom_affiche = nom_compagnon                # Garantit le bon nom pour la suite.
	if index == 0:                             # « Parler » :
		super.parler(heros)                    #   maintient le compagnon en discussion face au héros.
		if not Dialogues.lancer(monde.dialogue, self):
			monde.dialogue.ouvrir(repliques, nom_compagnon)
			monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
	elif index == 1:                           # « Donner un objet » :
		super.parler(heros)                    #   maintient le compagnon en discussion face au héros.
		_ouvrir_menu_cadeau(monde, heros)
	elif index == 2:                           # « Attends ici » / « Suis-moi » :
		super.parler(heros)                    #   maintient le compagnon en discussion le temps de répondre.
		monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
		if en_attente:
			suivre()                           #   Reprend le suivi.
			monde.dialogue.ouvrir(["Bien. Passe devant, je te couvre."], nom_compagnon)
		else:
			attendre()                         #   Reste sur place.
			monde.dialogue.ouvrir(["Entendu. Je garde la position ici."], nom_compagnon)


# Ouvre le SAC en mode « donner » (rapport du 08/12 : on voit l'image et la fiche de chaque objet, pas une liste de mots).
func _ouvrir_menu_cadeau(monde: Monde, heros: Personnage) -> void:
	if objets_a_donner().is_empty():           # Aucun objet à offrir :
		monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
		monde.dialogue.ouvrir(["Ton sac ne contient rien à m'offrir. Ouvre le coffre ou ramasse un objet par terre."], nom_compagnon)
		return
	FenetreInventaire.choisir_cadeau(monde, nom_compagnon, _sur_cadeau_choisi.bind(monde, heros), OBJETS_EXCLUS)


# Applique le don choisi dans le sac ("" = annulé) et montre la réaction du compagnon.
func _sur_cadeau_choisi(id_objet: String, monde: Monde, heros: Personnage) -> void:
	if id_objet == "":                         # Annulé (Échap) : la discussion est finie.
		fin_de_discussion()
		return
	super.parler(heros)                        # Garde le compagnon en discussion pendant sa réponse.
	var res := recevoir_cadeau(id_objet)       # Applique affinité + émote.
	monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
	monde.dialogue.ouvrir([str(res["texte"])], nom_compagnon)


# Remplace une éventuelle bulle précédente et affiche ♥ ou 💢 au-dessus du compagnon.
func _montrer_reaction(symbole: String) -> void:
	for b in get_children():                   # Enlève toute ancienne bulle pour laisser voir la réaction.
		if b is BulleEmote:
			b.queue_free()
	emote(symbole, 1.8)                        # Montre la bulle ♥ ou 💢.


func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde if is_inside_tree() else null
