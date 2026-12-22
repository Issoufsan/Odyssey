# compagnon.gd : un COMPAGNON qui accompagne le héros sur la carte (essai : Lysa).
# Ce qu'il sait faire :
#   1. SUIVRE le héros LIBREMENT (choix B, 11/12) : à 2 ou 3 cases, un peu de côté, par son propre chemin. Il part avec un
#      petit retard, marche à la vitesse du héros, court s'il est loin, et s'écarte quand le héros vient vers lui.
#      (Idées prises à The Last of Us et Uncharted 4 : ne repartir que si le héros s'est VRAIMENT éloigné, sinon il tremble.)
#   2. VIVRE à l'arrêt (choix C) : il vient à côté du héros, regarde autour de lui, réagit (animal, fleurs), puis s'assoit ;
#   3. REVENIR près du héros s'il est trop loin ou bloqué sans chemin ;
#   4. MENU [E] : « Parler » (dialogues à choix + affinité), « Donner un objet » (réaction ♥ / 💢), « Attends ici » / « Suis-moi ».

class_name Compagnon
extends Pnj

const DISTANCE_PROCHE := 2                     # Arrivé à cette distance du héros (en cases), il s'arrête.
const DISTANCE_LIBRE := 3                      # Il ne repart que si le héros est PLUS loin que ça (sinon il tremblerait à chaque pas).
const DISTANCE_COURSE := 5                     # À partir de cette distance, il court pour rattraper.
const DELAI_DEPART := 0.15                     # Secondes avant de réagir quand le héros s'éloigne (on ne part pas au même instant).
const DELAI_A_COTE := 0.8                      # Le héros est arrêté depuis ce temps : il vient à côté de lui.
const DELAI_ASSIS := 14.0                      # Le héros est arrêté depuis ce temps : il s'assoit.
const DELAI_POUSSE := 0.25                     # Le héros pousse contre lui depuis ce temps : il s'écarte.
const REPOS_REACTION := 20.0                   # Secondes au moins entre deux réactions (animal, fleurs).
const COLONNE_ASSIS := 1                       # L'image « assis par terre » de la planche LPC « sit ».
const DISTANCE_TROP_LOIN := 10                 # Au-delà de cette distance (cases), le compagnon rejoint le héros.
const MARGE_CHEMIN := 8                        # Cases fouillées autour de lui pour trouver un chemin.
const DELAI_BLOQUE := 1.0                      # Secondes bloqué sans passage avant de rejoindre le héros.
const VITESSE_SUIVI := Heros.VITESSE_MARCHE    # Vitesse normale (égale à la marche du héros).
const VITESSE_RATTRAPAGE := Heros.VITESSE_COURSE   # Vitesse de rattrapage quand il est loin ou que le héros court.
const VITESSE_PRESSEE := VITESSE_SUIVI * 1.35  # Le pas pressé, entre les deux.
const PV_DEPART := 60                          # Points de vie de départ du compagnon (3 cœurs = 60 PV).
const SUIVEURS_MAX := 2                        # Nombre maximal de compagnons qui suivent en même temps.

# Les petites phrases de chacun : en attente, lien faible, accueil, « Suis-moi », « Attends ici », « Attends-moi à… », « Rentre ».
const PHRASES := {
	"Lysa": ["Je garde la position. On repart quand tu veux.", "Quoi encore ? Fais vite.", "Tu as besoin de quelque chose ?", "Bien. Passe devant, je te couvre.", "Entendu. Je garde la position ici.", "Compris. On se retrouve là-bas.", "Je rentre. Tu sais où me trouver."],
	"Sept": ["Je t'attends ici, comme promis.", "Oui... ?", "Tu veux me montrer quelque chose ?", "Je viens avec toi !", "D'accord. Je ne bouge pas.", "D'accord, on se retrouve là-bas !", "Je rentre alors. Tu sais où me trouver !"],
	"Jin": ["Enfin ! Je prends racine, moi.", "Quoi ?", "Un souci ? Je règle ça.", "Ah, quand même ! On y va.", "Ça va, j'attends. Mais pas trois heures.", "C'est noté. On se retrouve là-bas.", "Enfin du repos ! Je rentre. Tu sais où me trouver."],
}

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
var carte_maison := ""                         # Carte d'origine où il rentre avec « Rentre » (pour l'essai, remplie par le bac à sable).
var case_maison := Vector2i.ZERO               # Case d'origine où il rentre avec « Rentre » (pour l'essai, remplie par le bac à sable).
var barre_vie: BarreVieCarte = null            # Petite barre de vie au-dessus de la tête (visible seulement si blessé).
var en_attente := false                        # Vrai quand le compagnon garde sa position (« Attends ici »).
var assis := false                             # Vrai quand il est assis (le héros ne bouge plus depuis un moment).
var _en_route := false                         # Vrai quand il marche vers sa place.
var _a_cote := false                           # Vrai quand il a rejoint sa place à côté du héros, pendant cet arrêt.
var _reaction := 0.0                           # Temps depuis que le héros est trop loin (voir DELAI_DEPART).
var _repos := 0.0                              # Temps depuis que le héros est arrêté.
var _pousse := 0.0                             # Temps depuis que le héros pousse contre lui.
var _avant_regard := 1.5                       # Secondes avant de regarder ailleurs, à l'arrêt.
var _avant_reaction := 3.0                     # Secondes avant de pouvoir réagir à ce qui est près.
var _direction_heros := Vector2i.DOWN          # La direction du dernier vrai pas du héros.
var _dernier_but := Vector2i(-999, -999)       # Dernière case visée par la recherche de chemin.
var _temps_bloque := 0.0                       # Temps passé bloqué sans chemin libre.
var _heros_interlocuteur: Personnage = null    # Le héros en cours de discussion.


# Prépare le compagnon (immobile par défaut hors suivi, vitesse alignée sur le héros).
func _ready() -> void:
	se_promene = false                         # Un compagnon ne flâne pas au hasard.
	surpris_si_on_court = false                # Il ne s'étonne pas quand le héros court près de lui.
	nom_affiche = nom_compagnon                # Le nom affiché dans les dialogues et le journal.
	if DonneesCompagnons.FICHES.has(nom_compagnon):   # Sa vie max : fiche + bonus d'Endurance gagnée.
		pv_max = DonneesCompagnons.pv_max_de(nom_compagnon)
		pv = pv_max
	zone = _zone_parente()                     # Sa carte (il la faut pour retrouver sa place).
	_retrouver_etat()                          # La vie qu'il lui restait ; là où il attendait.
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
	actualiser_pv_max()                        # Suit les gains ou réinitialisations d'Endurance.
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
	if _distance_cases(case, heros.case) > DISTANCE_TROP_LOIN:   # Trop loin :
		_rejoindre_heros(heros)                #   revient tout de suite près de lui.
		return false                           #   (pas de pas supplémentaire).
	var cible := _destination(heros)           # Où veut-il être, maintenant ?
	if case == cible:                          # Il y est :
		_arriver(heros)                        #   il s'arrête.
		return false
	return _avancer_vers_cible(heros, cible)   # Sinon, il enchaîne le pas suivant sans pause.


# Reprend ce que l'équipe a retenu de lui (voir equipe.gd) : sa vie, et sa place s'il attendait sur CETTE carte.
func _retrouver_etat() -> void:
	var d: Dictionary = Equipe.etats.get(nom_compagnon, {})
	if d.is_empty():                           # Première rencontre : rien à reprendre.
		return
	pv = int(d.get("pv", pv_max))              # Sa vie d'avant (valeur par défaut si vieille sauvegarde).
	if carte_maison == "" and d.has("carte_maison"):   # Restaure la carte maison mémorisée s'il vient d'être recréé.
		carte_maison = str(d.get("carte_maison", ""))
		var cm: Array = d.get("case_maison", [0, 0])
		case_maison = Vector2i(int(cm[0]), int(cm[1]))
	var meme_carte := zone != null and str(d.get("carte", "")) == zone.scene_file_path
	en_attente = bool(d.get("attend", false)) and meme_carte   # (Sur une autre carte, il suit.)
	if en_attente:                             # Il attendait ici : il est toujours à la même place.
		var coords: Array = d.get("case", [0, 0])
		position = Vector2(Horaire.case_libre_pres_de(zone, Vector2i(int(coords[0]), int(coords[1])), self)) * TAILLE_CASE


# Met le compagnon en attente sur place.
func attendre() -> void:
	en_attente = true                          # Passe en mode attente.
	_en_route = false                          # Ne cherche plus à suivre.
	_temps_bloque = 0.0                        # Réinitialise le compteur de blocage.
	_dernier_but = Vector2i(-999, -999)        # Oublie l'ancienne case visée.
	chemin.clear()                             # Oublie le chemin en cours.
	Equipe.retenir(self)                       # Il attendra encore après un changement de carte.
	Equipe.etats[nom_compagnon]["voyage"] = false   # N'est plus en voyage avec le héros.
	var ici := zone.scene_file_path if zone else ""   # La carte où il attend.
	Equipe.etats[nom_compagnon]["lieu"] = "" if ici in ["", carte_maison] else "ici"   # Loin de chez lui : « ici » le fait retrouver au retour (poser_sur).


# Demande au compagnon de reprendre le suivi du héros.
func suivre() -> void:
	var etait_rendez_vous := str(Equipe.etats.get(nom_compagnon, {}).get("lieu", "")) != ""   # Vrai s'il attendait à un rendez-vous.
	en_attente = false                         # Quitte le mode attente.
	_a_cote = false                            # Il reviendra à côté du héros.
	_temps_bloque = 0.0                        # Réinitialise le compteur de blocage.
	Equipe.retenir(self)                       # Il n'attend plus nulle part.
	if etait_rendez_vous:                      # Retrouvé à un rendez-vous : il suit désormais de carte en carte.
		Equipe.etats[nom_compagnon]["voyage"] = zone == null or zone.scene_file_path != carte_maison   # (Chez lui, à l'essai, il reste au bac à sable.)
		Equipe.etats[nom_compagnon]["lieu"] = ""


# Vrai s'il reste une place pour suivre (compte les autres compagnons actifs sur la même carte).
func peut_suivre() -> bool:
	if zone == null:                           # Sans carte : aucune limite à vérifier.
		return true
	var autres := 0                            # Nombre d'autres compagnons qui suivent déjà.
	for enfant in zone.get_children():         # Parcourt les nœuds de la carte.
		if enfant != self and enfant is Compagnon and not enfant.en_attente:
			autres += 1                        # Compte chaque autre compagnon actif.
	return autres < SUIVEURS_MAX               # Autorisé s'il y a moins de SUIVEURS_MAX autres suiveurs.


# Règle directement les PV du compagnon (et son maximum si donné) puis met sa barre à jour.
func definir_pv(nouveaux_pv: int, nouveau_max := -1) -> void:
	if nouveau_max > 0:                        # Si un nouveau maximum est fourni :
		pv_max = nouveau_max                   #   met à jour le maximum.
	pv = clampi(nouveaux_pv, 0, pv_max)        # Borne les PV entre 0 et le maximum.
	_maj_barre_vie()                           # Actualise la barre de vie sur la carte.
	Equipe.retenir(self)                       # Il gardera cette vie en changeant de carte.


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


# Met à jour pv_max selon l'Endurance du compagnon (la vie gagnée arrive pleine, sinon bornée).
func actualiser_pv_max() -> void:
	if not DonneesCompagnons.FICHES.has(nom_compagnon):   # Compagnon sans fiche :
		return                                 #   rien à recalculer.
	var nouveau_max := maxi(1, DonneesCompagnons.pv_max_de(nom_compagnon))   # Nouveau maximum selon l'Endurance.
	if nouveau_max == pv_max:                  # Si le maximum n'a pas changé :
		return                                 #   rien à faire.
	var gain := nouveau_max - pv_max           # Différence de PV max (positive ou négative).
	pv_max = nouveau_max                       # Applique le nouveau maximum.
	if gain > 0:                               # Endurance en plus :
		pv = mini(pv_max, pv + gain)           #   la vie gagnée arrive pleine, comme pour le héros.
	else:                                      # Après une réinitialisation :
		pv = clampi(pv, 0, pv_max)             #   les PV ne dépassent jamais pv_max.
	_maj_barre_vie()                           # Actualise la barre de vie sur la carte.


# Met la barre de vie en accord avec les PV actuels du compagnon.
func _maj_barre_vie() -> void:
	if barre_vie == null:                      # Si la barre n'est pas encore créée :
		return                                 #   rien à faire.
	if barre_vie.pv != pv or barre_vie.pv_max != pv_max:   # Si les PV ont changé :
		barre_vie.definir(pv, pv_max)          #   met à jour l'affichage et la visibilité.


# Ouvre le menu du compagnon quand le héros appuie sur E devant lui.
func parler(heros: Personnage) -> void:
	nom_affiche = nom_compagnon                # Assure le bon nom avant l'ouverture du menu.
	_se_lever()                                # On ne parle pas assis par terre.
	super.parler(heros)                        # Arrête le compagnon et le tourne vers le héros.
	_heros_interlocuteur = heros               # Mémorise l'interlocuteur pour les sous-menus.
	var monde := _monde()                      # Le monde (pour la boîte de dialogue).
	if monde == null:                          # Sans monde (test isolé) :
		return                                 #   on s'arrête là.
	var libelle_suivi := "Suis-moi" if en_attente else "Attends ici"   # Choix de suivi selon l'état.
	var accroche := _phrase_accueil()          # Petite phrase d'accueil selon son état et son lien.
	var choix := ["Parler", "Donner un objet", libelle_suivi, "Attends-moi à…", "Rentre", "Au revoir"] if nom_compagnon == "Lysa" else ["Parler", libelle_suivi, "Attends-moi à…", "Rentre", "Au revoir"]   # Don réservé à Lysa.
	monde.dialogue.ouvrir([accroche], nom_compagnon, choix)
	var sur_choix := _sur_choix_menu.bind(monde, heros, choix)   # Garde la référence exacte pour pouvoir la déconnecter si besoin.
	monde.dialogue.choisi.connect(sur_choix, CONNECT_ONE_SHOT)   # Traite la réponse choisie dans le menu.
	monde.dialogue.fini.connect(_sur_menu_ferme.bind(monde, sur_choix), CONNECT_ONE_SHOT)   # Libère le compagnon si Échap ferme le menu.
	nom_affiche = ""                           # Empêche heros.gd d'écraser le menu via Dialogues.lancer().
	set_deferred("nom_affiche", nom_compagnon) # Restaure le nom même si repliques_pour() n'est pas appelé.


# Nettoie la discussion et le signal si la boîte de dialogue est fermée sans choix (ex. Échap).
func _sur_menu_ferme(monde: Monde, sur_choix: Callable) -> void:
	if monde.dialogue.choix_fait >= 0:        # Un choix a été validé : _sur_choix_menu va prendre le relais.
		return                                 #   Ne rien déconnecter ici.
	if monde.dialogue.choisi.is_connected(sur_choix):   # Si le signal de choix est encore branché :
		monde.dialogue.choisi.disconnect(sur_choix)     #   le déconnecte pour éviter un déclenchement plus tard.
	fin_de_discussion()                        # Libère le compagnon (en_discussion = false).


# Restaure le nom affiché et renvoie [] pour laisser parler() gérer le menu.
func repliques_pour(_heros: Personnage) -> Array:
	nom_affiche = nom_compagnon                # Restaure immédiatement le nom complet du compagnon.
	return []                                  # Vide : heros.gd n'ouvre rien par-dessus le menu.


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


# Pilote le suivi : partir, marcher, s'arrêter, s'écarter, ou vivre à l'arrêt.
func _suivre_heros(delta: float, heros: Personnage) -> void:
	if heros.en_mouvement:                     # Le héros marche :
		_repos = 0.0                           #   l'arrêt est fini,
		_a_cote = false
		_direction_heros = heros.case_visee - heros.case
		_se_lever()                            #   il se lève s'il était assis.
	else:
		_repos += delta                        # Le héros est arrêté depuis un peu plus longtemps.
	var dist := _distance_cases(case, heros.case)
	if en_mouvement:                           # Un pas est déjà en cours : on le laisse finir.
		_temps_bloque = 0.0
		return
	if dist > DISTANCE_TROP_LOIN:              # Beaucoup trop loin : il revient aussitôt près du héros.
		_rejoindre_heros(heros)
		return
	if _gene_le_heros(delta, heros) and _s_ecarter(heros):   # Le héros arrive sur lui : il laisse le passage.
		return
	if not _en_route:
		_reaction = _reaction + delta if _distance_cases(case, heros.case_visee if heros.en_mouvement else heros.case) > DISTANCE_LIBRE else 0.0
		if _reaction < DELAI_DEPART and (_repos < DELAI_A_COTE or _a_cote):   # Assez près : il reste là.
			if _a_cote:
				_vivre_a_l_arret(delta, heros)
			return
		_en_route = true                       # Il se met en marche.
		_a_cote = false                        # (Le héros a pu changer de place d'un coup : il le rejoint.)
	var cible := _destination(heros)
	if case == cible:                          # Arrivé.
		_arriver(heros)
		return
	if _avancer_vers_cible(heros, cible):      # Un pas a commencé : tout va bien.
		_temps_bloque = 0.0
		return
	if dist <= DISTANCE_LIBRE:                 # Pas de chemin, mais déjà tout près : cette place ira très bien.
		_arriver(heros)
		return
	_temps_bloque += delta                     # Vraiment bloqué (mur complet) :
	if _temps_bloque >= DELAI_BLOQUE:          #   après un moment, il revient directement près du héros.
		_rejoindre_heros(heros)


# Il s'arrête à sa place. À côté du héros arrêté, il le regarde ; en chemin, il garde sa direction.
func _arriver(heros: Personnage) -> void:
	_en_route = false
	_reaction = 0.0
	_temps_bloque = 0.0
	_dernier_but = Vector2i(-999, -999)        # Ne réserve plus une ancienne case cible à l'arrêt.
	chemin.clear()
	if _repos >= DELAI_A_COTE:
		_a_cote = true
		_se_tourner_vers(heros)
		_avant_regard = randf_range(1.5, 3.0)


# La case où il veut être maintenant (sa propre case s'il est bien placé).
func _destination(heros: Personnage) -> Vector2i:
	if _repos >= DELAI_A_COTE:                 # Le héros s'est arrêté : à côté de lui.
		return case if _a_cote else _case_a_cote(heros)
	var assez_pres := DISTANCE_PROCHE - 1 if heros.en_mouvement else DISTANCE_PROCHE   # (Il marche encore : on ne s'arrête que tout près.)
	if _distance_cases(case, heros.case) <= assez_pres:
		return case
	return _case_cible(heros)                  # En marche : 2 ou 3 cases derrière, un peu de côté.


# Calcule le chemin si besoin et tente le prochain pas vers « cible ».
func _avancer_vers_cible(heros: Personnage, cible: Vector2i) -> bool:
	var dist := _distance_cases(case, heros.case)   # Sa vitesse suit celle du héros ; il court s'il est loin.
	vitesse = VITESSE_RATTRAPAGE if dist >= DISTANCE_COURSE or heros_court(heros) else VITESSE_SUIVI
	if dist == DISTANCE_COURSE - 1 and vitesse == VITESSE_SUIVI:   # Un peu loin : il presse le pas, sans courir.
		vitesse = VITESSE_PRESSEE
	if dist >= DISTANCE_COURSE and heros_court(heros):   # Le héros court et il est déjà loin : un peu plus vite que lui.
		vitesse = VITESSE_RATTRAPAGE * 1.15
	if chemin.is_empty() or cible != _dernier_but:
		_dernier_but = cible                   # Mémorise la destination demandée.
		chemin = _chemin_vers(case, cible, true)   # Contourne obstacles et gens.
		if chemin.is_empty():                  # Chemin barré par quelqu'un :
			chemin = _chemin_vers(case, cible, false)  #   essaie en comptant sur le passage.
	if chemin.is_empty():                      # Aucun chemin disponible :
		return false                           #   bloqué.
	var cote := _pas_de_cote(heros, cible)     # En file derrière le héros : il se décale d'abord (sinon, « petit train »).
	if cote != Vector2i.ZERO and tenter_pas(cote):
		chemin.clear()                         # (Le chemin repart de sa nouvelle case.)
		return true
	var dir: Vector2i = chemin.pop_front()     # Prochaine direction à prendre.
	if tenter_pas(dir):                        # Tente ce pas :
		return true                            #   réussi.
	chemin.clear()                             # Case bloquée au dernier moment : recalculera.
	return false


# Le chemin de « depart » à « cible », cherché seulement autour d'eux : sur une grande carte, tout fouiller à chaque pas
# ferait ralentir le jeu. (Un détour plus long que ça : il rejoint le héros, voir DELAI_BLOQUE.)
func _chemin_vers(depart: Vector2i, cible: Vector2i, eviter_les_gens: bool) -> Array[Vector2i]:
	var autour := Rect2i(depart, Vector2i.ONE).merge(Rect2i(cible, Vector2i.ONE)).grow(MARGE_CHEMIN)
	return Horaire.chemin(zone, depart, cible, self, eviter_les_gens, autour)


# Le pas de côté à faire tout de suite pour aller vers « cible » (ZERO s'il n'y en a pas, ou s'il rallonge le chemin).
func _pas_de_cote(heros: Personnage, cible: Vector2i) -> Vector2i:
	if not heros.en_mouvement:                 # Seulement pendant que le héros marche.
		return Vector2i.ZERO
	var vers := cible - case
	var cote := Vector2i(signi(vers.x), 0) if _direction_heros.x == 0 else Vector2i(0, signi(vers.y))   # En travers de la marche du héros.
	if cote == Vector2i.ZERO or not zone.est_libre(case + cote, self):
		return Vector2i.ZERO
	if case + cote != cible and _chemin_vers(case + cote, cible, true).size() != chemin.size() - 1:
		return Vector2i.ZERO                   # Ce pas ferait un détour.
	return cote


# En marche : la case libre la plus proche de LUI, à 2 ou 3 cases du héros, jamais devant.
# Il coupe donc les virages, et évite la file bien droite (« petit train »).
func _case_cible(heros: Personnage) -> Vector2i:
	var base := heros.case                     # D'où l'on compte : le héros...
	if heros.en_mouvement:
		base = heros.case_visee + _direction_heros   # ... ou là où il va : il marche avec lui au lieu de s'arrêter à chaque pas.
	var mieux := Vector2i(-999, -999)          # La meilleure case trouvée...
	var cout_mieux := INF                      # ... et son coût.
	for y in range(-DISTANCE_LIBRE, DISTANCE_LIBRE + 1):
		for x in range(-DISTANCE_LIBRE, DISTANCE_LIBRE + 1):
			var ecart := Vector2i(x, y)        # La place par rapport au héros.
			var loin := absi(x) + absi(y)
			var devant := ecart.x * _direction_heros.x + ecart.y * _direction_heros.y   # Plus de 0 : devant lui.
			if loin < DISTANCE_PROCHE or loin > DISTANCE_LIBRE or devant > 0 or not _place_possible(base + ecart):
				continue
			if _prise_par_autre_compagnon(base + ecart):   # Évite la case occupée ou déjà visée par un autre compagnon.
				continue
			var cout := float(_distance_cases(case, base + ecart))
			if loin == -devant:                # Juste derrière, en file : moins naturel.
				cout += 2.5
			if cout < cout_mieux:
				cout_mieux = cout
				mieux = base + ecart
	return mieux if cout_mieux < INF else Horaire.case_libre_pres_de(zone, heros.case - _direction_heros, self)


# À l'arrêt : à gauche ou à droite du héros SUR L'ÉCRAN (au-dessus ou au-dessous, l'un cacherait l'autre), jamais devant lui
# si possible ; sinon en biais, puis les places qui restent.
func _case_a_cote(heros: Personnage) -> Vector2i:
	var dir := heros.regard if heros.regard != Vector2i.ZERO else Vector2i.DOWN
	var cote := Vector2i(-dir.y, dir.x)        # Un des deux côtés du héros...
	if _distance_cases(case, heros.case - cote) < _distance_cases(case, heros.case + cote):
		cote = -cote                           # ... le plus proche de lui.
	var places := [cote, -cote, cote - dir, -cote - dir, -dir, dir]   # Il regarde en haut ou en bas : ses deux côtés d'abord.
	if dir.x != 0:                             # Il regarde à gauche ou à droite : son dos d'abord.
		places = [-dir, cote - dir, -cote - dir, cote, -cote, dir]
		if _cache_un_compagnon(heros.case + cote - dir):   # L'autre compagnon est dans son dos : en biais, un pas plus loin.
			places = [-dir, cote - 2 * dir, -cote - 2 * dir, cote, -cote, cote - dir, -cote - dir, dir]
	for ecart: Vector2i in places:
		var c := heros.case + ecart            # Case candidate à côté du héros.
		if _place_possible(c) and not _prise_par_autre_compagnon(c):
			return c
	return case                                # Aucune place : il reste où il est.


# Vrai si un autre compagnon est juste au-dessus ou au-dessous de cette case (à l'écran, l'un cacherait l'autre).
func _cache_un_compagnon(c: Vector2i) -> bool:
	return _prise_par_autre_compagnon(c + Vector2i.UP) or _prise_par_autre_compagnon(c + Vector2i.DOWN)


# Une place où il peut s'arrêter : libre, et pas sur une sortie de la carte.
func _place_possible(c: Vector2i) -> bool:
	return zone.est_libre(c, self) and zone.sortie_a(c) == null


# Vrai si un autre compagnon de la même carte occupe ou vise déjà cette case.
func _prise_par_autre_compagnon(c: Vector2i) -> bool:
	if zone == null:                           # Sans carte : personne d'autre.
		return false
	for enfant in zone.get_children():         # Parcourt les nœuds de la carte.
		if enfant == self or not (enfant is Compagnon):
			continue                           # Ignore soi-même et les non-compagnons.
		var autre := enfant as Compagnon       # Autre compagnon présent sur la carte.
		if autre.case == c or autre.case_visee == c or autre._dernier_but == c:
			return true                        # Case déjà occupée, en cours d'entrée ou visée.
	return false


# Vrai si le héros arrive sur lui en marchant, ou s'il pousse contre lui depuis un petit moment.
func _gene_le_heros(delta: float, heros: Personnage) -> bool:
	if heros.en_mouvement:                     # En marche : une ou deux cases devant le héros.
		_pousse = 0.0
		return case == heros.case_visee + _direction_heros or case == heros.case_visee + _direction_heros * 2
	var pousse := heros.case + heros.regard == case and _touche_vers(heros.regard)
	_pousse = _pousse + delta if pousse else 0.0
	return _pousse >= DELAI_POUSSE


# Vrai si le joueur appuie vers cette direction.
static func _touche_vers(direction: Vector2i) -> bool:
	var actions := {Vector2i.UP: "haut", Vector2i.DOWN: "bas", Vector2i.LEFT: "gauche", Vector2i.RIGHT: "droite"}
	return actions.has(direction) and Input.is_action_pressed(actions[direction])


# Fait un pas de côté (ou recule) pour laisser passer le héros. Dans un cul-de-sac, il passe derrière lui.
func _s_ecarter(heros: Personnage) -> bool:
	var dir := _direction_heros if heros.en_mouvement else heros.regard
	var cote := Vector2i(-dir.y, dir.x)        # D'abord sur un côté, au hasard, puis l'autre, puis tout droit.
	if randf() < 0.5:
		cote = -cote
	_se_lever()
	_pousse = 0.0
	vitesse = VITESSE_RATTRAPAGE               # Vite : le héros ne doit pas attendre.
	for pas: Vector2i in [cote, -cote, dir]:
		var cible := case + pas                # Case où le compagnon souhaite s'écarter.
		if zone.est_libre(cible, self) and not _prise_par_autre_compagnon(cible) and tenter_pas(pas):
			_en_route = false
			chemin.clear()
			return true
	if not heros.en_mouvement and zone.est_libre(heros.case - dir, self) and not _prise_par_autre_compagnon(heros.case - dir):   # Coincé au fond d'un couloir :
		_placer(heros.case - dir)              #   il se retrouve derrière le héros, qui peut avancer.
		return true
	return false


# ------------------------------------------------------------------ LA VIE À L'ARRÊT


# À côté du héros : il regarde autour de lui, réagit à ce qui est près, puis s'assoit.
func _vivre_a_l_arret(delta: float, heros: Personnage) -> void:
	if assis:                                  # Assis : il se repose.
		return
	if _repos >= DELAI_ASSIS and _peut_s_asseoir():
		_s_asseoir()
		return
	_avant_reaction -= delta
	if _avant_reaction <= 0.0:                 # Quelque chose d'intéressant tout près ?
		_avant_reaction = 2.0                  # (Rien trouvé : il cherchera encore dans 2 secondes.)
		if _reagir():
			_avant_reaction = REPOS_REACTION
			_avant_regard = 3.0                # Il regarde ça un moment.
			return
	_avant_regard -= delta
	if _avant_regard > 0.0:
		return
	_avant_regard = randf_range(1.5, 3.5)
	if randf() < 0.35:                         # De temps en temps, il regarde le héros...
		_se_tourner_vers(heros)
	else:                                      # ... sinon ailleurs.
		_regarder([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random())


# Réagit à un animal (« ! ») ou à des fleurs (« ♪ ») tout près : il se tourne vers eux, avec une petite bulle.
func _reagir() -> bool:
	if not Emotes.place_libre(self):           # Déjà trop de bulles à l'écran.
		return false
	for d in zone.get_children():
		var fleurs: bool = d is Decor and str(d.type).begins_with("fleurs")
		if not (d is Animal or fleurs) or not d.visible:
			continue
		var vers: Vector2 = d.position - position + (Vector2(16, -16) if fleurs else Vector2.ZERO)   # (Un décor est posé par le coin de sa case.)
		if vers.length() > (3.5 if fleurs else 4.0) * TAILLE_CASE or vers.length() < 4.0:
			continue
		_regarder(Vector2i(signi(int(vers.x)), 0) if absf(vers.x) >= absf(vers.y) else Vector2i(0, signi(int(vers.y))))
		emote("♪" if fleurs else "!")
		return true
	return false


# Se tourne dans une direction, sans bouger.
func _regarder(direction: Vector2i) -> void:
	if direction == Vector2i.ZERO:
		return
	regard = direction
	apparence.arreter(regard)


# Vrai si ce personnage a sa planche « assis ».
func _peut_s_asseoir() -> bool:
	return dossier_apparence != "" and look == null and ResourceLoader.exists(dossier_apparence + "/sit/010 body.png")


# S'assoit par terre (de face s'il tournait le dos).
func _s_asseoir() -> void:
	assis = true
	if regard == Vector2i.UP:
		regard = Vector2i.DOWN
	apparence.charger(dossier_apparence, "sit")
	apparence.arreter(regard)
	apparence._afficher(COLONNE_ASSIS)


# Se relève (sans effet s'il est debout).
func _se_lever() -> void:
	if not assis:
		return
	assis = false
	apparence.charger(dossier_apparence)
	apparence.arreter(regard)


# Tout pas commence debout (même imposé par une scène).
func tenter_pas(direction: Vector2i) -> bool:
	_se_lever()
	return super(direction)


# Ramène le compagnon près du héros (trop loin ou bloqué) : il apparaît en fondu.
func _rejoindre_heros(heros: Personnage) -> void:
	var dest := _case_cible(heros)             # Une place libre, 2 ou 3 cases derrière le héros.
	if not zone.est_libre(dest, self):         # Aucune case libre trouvée :
		return                                 #   on évite d'écraser un obstacle.
	_placer(dest)
	_se_tourner_vers(heros)


# Le pose directement sur une case libre, en fondu.
func _placer(dest: Vector2i) -> void:
	_se_lever()
	zone.liberer(case, self)                   # Libère l'ancienne case...
	zone.liberer(case_visee, self)             # ... et la case éventuellement réservée.
	en_mouvement = false                       # Interrompt un éventuel pas en cours.
	progres = 0.0
	chemin.clear()
	case = dest                                # Place le compagnon sur la nouvelle case.
	case_visee = dest
	position = centre(dest)
	zone.occuper(dest, self)                   # Réserve la case d'arrivée.
	_en_route = false
	_reaction = 0.0
	_temps_bloque = 0.0
	_dernier_but = Vector2i(-999, -999)        # Oublie l'ancienne case visée après placement.
	modulate.a = 0.0                           # Il apparaît doucement (pas d'un coup).
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)


# Distance de grille (Manhattan) entre deux cases.
static func _distance_cases(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# ------------------------------------------------------------------ MENU D'INTERACTION (E)


# Phrase d'accueil courte affichée au-dessus des choix du menu.
func _phrase_accueil() -> String:
	if en_attente:
		return _phrase(0)
	if Amitie.de(nom_compagnon) <= 2:
		return _phrase(1)
	return _phrase(2)


# Une phrase de ce compagnon (voir PHRASES) ; un nouveau compagnon sans phrases parle comme Lysa.
func _phrase(i: int) -> String:
	return PHRASES.get(nom_compagnon, PHRASES["Lysa"])[i]


# Traite le choix principal : « Parler », « Donner un objet » (Lysa), « Attends ici » / « Suis-moi », « Au revoir ».
func _sur_choix_menu(index: int, monde: Monde, heros: Personnage, choix: Array = []) -> void:
	nom_affiche = nom_compagnon                # Garantit le bon nom pour la suite.
	var option := str(choix[index]) if index >= 0 and index < choix.size() else ""   # Libellé du bouton choisi.
	if option == "Parler" or (choix.is_empty() and index == 0):   # « Parler » :
		super.parler(heros)                    #   maintient le compagnon en discussion face au héros.
		if not Dialogues.lancer(monde.dialogue, self):
			monde.dialogue.ouvrir(repliques, nom_compagnon)
			monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
	elif option == "Donner un objet" or (choix.is_empty() and index == 1):   # « Donner un objet » (Lysa uniquement) :
		super.parler(heros)                    #   maintient le compagnon en discussion face au héros.
		_ouvrir_menu_cadeau(monde, heros)
	elif option in ["Attends ici", "Suis-moi"] or (choix.is_empty() and index == 2):   # « Attends ici » / « Suis-moi » :
		super.parler(heros)                    #   maintient le compagnon en discussion le temps de répondre.
		monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
		if en_attente:
			if not peut_suivre():              #   Déjà SUIVEURS_MAX compagnons actifs :
				monde.dialogue.ouvrir(["Vous êtes déjà assez nombreux. Dis à quelqu'un d'attendre."], nom_compagnon)
			else:
				suivre()                       #   Reprend le suivi.
				monde.dialogue.ouvrir([_phrase(3)], nom_compagnon)
		else:
			attendre()                         #   Reste sur place.
			monde.dialogue.ouvrir([_phrase(4)], nom_compagnon)
	elif option == "Attends-moi à…":           # « Attends-moi à… » : ouvre la carte du monde pour choisir un lieu découvert.
		super.parler(heros)
		FenetreCarte.choisir_attente(monde, nom_compagnon, _sur_lieu_choisi.bind(monde, heros))
	elif option == "Rentre":                   # « Rentre » : retourne chez lui puis s'efface de la carte.
		super.parler(heros)
		Equipe.renvoyer(self)
		monde.dialogue.fini.connect(_partir_en_fondu, CONNECT_ONE_SHOT)
		monde.dialogue.ouvrir([_phrase(6)], nom_compagnon)
	else:                                      # « Au revoir » ou tout choix non traité :
		fin_de_discussion()                    #   libère le compagnon pour qu'il reprenne son suivi.


# Traite le lieu choisi sur la carte pour « Attends-moi à… » ("" = annulé).
func _sur_lieu_choisi(lieu: String, monde: Monde, heros: Personnage) -> void:
	if lieu == "":                             # Annulé (Échap) : termine la discussion.
		fin_de_discussion()
		return
	super.parler(heros)                        # Garde le compagnon en discussion pendant sa réponse.
	var scene_lieu := str(Decouvertes.LIEUX.get(lieu, {}).get("scene", ""))   # Scène du lieu choisi.
	if zone != null and scene_lieu == zone.scene_file_path:   # Déjà sur cette carte : il attend ici sans disparaître.
		attendre()
		monde.dialogue.fini.connect(fin_de_discussion, CONNECT_ONE_SHOT)
		monde.dialogue.ouvrir([_phrase(4)], nom_compagnon)
		return
	Equipe.envoyer(self, lieu)                 # Mémorise le rendez-vous sur l'autre carte.
	monde.dialogue.fini.connect(_partir_en_fondu, CONNECT_ONE_SHOT)
	monde.dialogue.ouvrir([_phrase(5)], nom_compagnon)


# Fait disparaître le compagnon en fondu (0,5 s) puis le retire de la carte après un envoi.
func _partir_en_fondu() -> void:
	en_attente = true                          # Coupe le suivi pendant le fondu.
	fin_de_discussion()                        # Libère l'état de discussion.
	if zone:                                   # Libère les cases occupées sur la carte.
		zone.liberer(case, self)
		zone.liberer(case_visee, self)
	var t := create_tween()                    # Anime la disparition progressive.
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)


# Ouvre le SAC en mode « donner », même vide : jamais un message à la place (#46) (rapport du 08/12 : on voit l'image et la fiche de chaque objet, pas une liste de mots).
func _ouvrir_menu_cadeau(monde: Monde, heros: Personnage) -> void:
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
