# combat.gd : l'ÉCRAN DE COMBAT tour par tour (écran séparé, comme Pokémon ou Final Fantasy).
# Utilisation depuis la carte :
#     var resultat := await EcranCombat.lancer(monde, ["loup", "gobelin"], {"intro": "Des loups !"})
#     → renvoie "victoire", "defaite" ou "fuite". Le héros revient sur la carte, à la même place.
#
# Déroulement :
#   1. Transition : la caméra de la carte zoome sur le héros, flash blanc, l'écran de combat apparaît
#      (fond de prairie, le héros à gauche en bas, les ennemis à droite en haut).
#   2. Chaque tour, tout le monde joue dans l'ordre de sa VITESSE (le plus rapide d'abord).
#      Le héros choisit dans le BANDEAU du bas (maquette B du 15/12, voir bandeau_combat.gd) : d'abord un TYPE en losange
#      (Z Sorts, D Arme, S Défense, Q Spéciale), E l'ouvre, puis une attaque dans les cases du milieu, E attaque, A revient.
#      Tab = Objets (ouvre et referme ; Z S : l'objet, Q D : pour qui, E : utiliser), Échap = Fuir (Échap une 2e fois pour confirmer). La souris marche aussi (clic, ennemis).
#   3. Fin : victoire (écran de BUTIN : XP, pièces, objets, « Niveau supérieur ! »), défaite (réveil au point de retour,
#      10 % des pièces perdues, jamais d'objet), ou fuite.
# Options d'un combat venu de la carte (monstre_carte.gd) : "avantage" = "avantage" (le héros joue seul au 1er tour),
# "desavantage" (les monstres jouent seuls au 1er tour) ou "" (normal).
#
# À DEUX (16/12) : un compagnon qui suit le héros (Lysa) se bat avec lui ; le joueur choisit aussi ses actions.
#   - Fiches : grande pour celui dont c'est le tour, petite ligne pour l'autre, l'ordre ne change jamais.
#   - FAIBLESSES à découvrir (Bestiaire), GARDE à briser (seule la faiblesse, ou « brise_garde », retire un bouclier ;
#     à zéro : sonné, il perd son tour et prend × 1,5), GROS COUP annoncé par un « ! » un tour avant.
#   - À terre : l'autre continue ; la potion de relève le remet debout. Perdu seulement si les deux sont à terre.
#   Ces règles ne valent que dans un combat avec un compagnon (« strategie ») : seul, rien ne change.
#
# Repris de l'ancienne version (archives/version_1/jeu/combat/combat.gd) : le zoom + flash d'entrée, l'arrivée
# des combattants en glissant, les estrades ovales, la course vers la cible puis le retour, les chiffres de dégâts
# qui montent, « CRITIQUE ! » avec tremblement, le choix de la cible avec la flèche ▼ et les autres ennemis assombris.
# Nouveau : les éléments (×2 / ×0,5), l'ordre selon la vitesse, la fiche nom + niveau + barre de chaque combattant,
# Défendre, la potion, la souris, la séparation des calculs (testables) et du dessin.

class_name EcranCombat  # Utilisable partout sous le nom « EcranCombat ».
extends CanvasLayer     # Une couche dessinée par-dessus la carte.

signal action_choisie(action: Dictionary)   # Envoyé quand le joueur a choisi ce que fait son combattant.
signal continuer                             # Envoyé quand le joueur appuie pour continuer (écran de victoire).
signal coup_porte(attaquant: Combattant, cible: Combattant)   # Envoyé à l'instant où un coup porte (pour les tests).

const SCENE := "res://jeu/combat/combat.tscn"                 # La scène de cet écran.
const TUILES := preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles de la carte (pour l'herbe du fond).
const LARGEUR := 640.0                                        # Taille de l'écran du jeu.
const HAUTEUR := 360.0
# PLACEMENT (décision du 10/12) : toujours FACE À FACE (même hauteur : le héros regarde ses ennemis). Le placement façon
# Pokémon (en diagonale) est retiré : le héros ne pouvait pas regarder les ennemis, et c'était mauvais en groupe.
# « groupe » (deux colonnes, comme Final Fantasy) reste seulement pour les essais du bac à sable.
# Les pieds de chacun (toujours au-dessus du bandeau du bas, BandeauCombat.HAUT) :
const PLACEMENTS := {
	"face_a_face": {"allies": [Vector2(180, 240), Vector2(100, 222), Vector2(96, 250)],
		"a_trois": [Vector2(212, 240), Vector2(134, 220), Vector2(62, 246)],   # À trois : plus écartés, personne n'en cache un autre.
		"ennemis": {1: [Vector2(470, 240)], 2: [Vector2(450, 226), Vector2(545, 250)], 3: [Vector2(425, 216), Vector2(505, 250), Vector2(585, 216)]},
		"estrades": [[Vector2(150, 230), Vector2(110, 24)], [Vector2(500, 230), Vector2(130, 24)]]},
	"groupe": {"allies": [Vector2(190, 232), Vector2(120, 202), Vector2(110, 250)],
		"ennemis": {1: [Vector2(470, 236)], 2: [Vector2(460, 205), Vector2(520, 250)], 3: [Vector2(440, 198), Vector2(560, 225), Vector2(450, 250)]},
		"estrades": [[Vector2(150, 224), Vector2(100, 30)], [Vector2(490, 224), Vector2(120, 30)]]},
}
const DECORS := ["prairie", "foret", "marais", "crypte"]     # Le fond change selon le lieu (décision du 08/12).
static var essai_decor := ""                                  # (bac à sable combat) un décor imposé ("" = selon le lieu).
static var essai_placement := ""                              # (bac à sable combat) un placement imposé ("" = selon la situation).
# Les touches (AZERTY) et leurs actions : le losange des types (haut, droite, bas, gauche).
const CASES_LOSANGE := [["Z", "haut"], ["D", "droite"], ["S", "bas"], ["Q", "gauche"]]
const LIGNES_LISTE := 4                                       # La liste des attaques : 4 lignes, parcourues avec Z et S (#41).
const MARGE_FICHES := 9.0                                     # L'espace entre les fiches et le bord de l'écran.
# Les TYPES d'attaques, à leur place dans le losange (la liste grandira avec le jeu) : [nom, icône, phrase].
const TYPES := [
	["Sorts", "res://assets/graphismes/lpc/objets/icones/rpg/S_Fire01.png", "Les sorts : ils coûtent des PM."],
	["Arme", "res://assets/graphismes/lpc/objets/icones/rpg/W_Sword001.png", "Les attaques de ton arme. Gratuites."],
	["Défense", "res://assets/graphismes/lpc/objets/icones/rpg/S_Buff01.png", "Se protéger pour encaisser moins."],
	["Spéciale", "res://assets/graphismes/lpc/objets/icones/rpg/S_Light01.png", "Les attaques spéciales (bientôt)."],
]
const TYPE_PAR_DEFAUT := 1                                    # À chaque tour, le losange commence sur « Arme ».
const SOIN_POTION := 20                                       # PV rendus par une potion de soin (comme dans le sac : un cœur).
const POTION := "potion_soin"                                 # L'objet du sac utilisé par le bouton « Objet ».
const RELEVE := "potion_releve"                               # La potion qui relève un compagnon à terre.
const PV_RELEVE := 20                                         # Les PV de celui qu'on relève (un cœur).
const MULTIPLICATEUR_SONNE := 1.5                             # Garde brisée : il prend × 1,5 jusqu'à son tour.
const PV_A_TROIS := 3.0                                      # À trois : × 3 (même calcul, même idée).
const PV_A_DEUX := 2.0                                        # À deux, les ennemis de la carte ont × 2 PV (leurs fiches sont réglées pour un héros seul ; simulé le 16/12).
const GARDE_NORMALE := 2                                      # Les boucliers d'un ennemi normal...
const GARDE_CHEF := 3                                         # ... et d'un chef.
const TOURS_GROS_COUP := 3                                    # Un ennemi prépare un gros coup un tour sur trois...
const MULTIPLICATEUR_GROS_COUP := 2.0                         # ... deux fois plus puissant.
const FLECHE := "res://assets/graphismes/lpc/armes/arc/fleche.png"   # La flèche de Lysa...
const DECOUPE_FLECHE := Rect2(414, 218, 36, 8)                # ... et sa place dans la planche.
const A_DISTANCE := ["arc", "magie"]                         # Ceux qui attaquent de leur place : Lysa (arc) et Sept (sorts).
const VITESSE_FLECHE := 900.0                                 # Pixels par seconde.
# Les effets qui font perdre des PV à chaque tour : durée, phrase quand on le reçoit, phrase à chaque tour, lueur, couleur du chiffre.
const EFFETS_CONTINUS := {
	"poison": [3, "%s est empoisonné !", "Le poison fait souffrir %s !", Color(1.2, 0.6, 1.6), Color(0.8, 0.5, 1.0)],
	"brulure": [2, "%s brûle !", "Les flammes brûlent %s !", Color(1.8, 1.0, 0.5), Color(1.0, 0.6, 0.25)],
}
const MULTIPLICATEUR_CRITIQUE := 1.5                          # Coup critique : dégâts × 1,5.
const ECART_DEVANT := 2.0                                     # En attaquant : l'espace (pixels) entre l'attaquant et sa cible.

var allies: Array[Combattant] = []     # Le héros (et plus tard ses compagnons).
var ennemis: Array[Combattant] = []    # Les ennemis.
var visuels := {}                      # Combattant → son dessin (CombattantVisuel).
var fiches := {}                       # Combattant → sa fiche (BarreVie).
var potions := 3                       # Les potions de test.
var options := {}                      # Les options du combat (intro, fuite possible...).
var rapide := false                    # Tests : aucune attente, aucune animation à attendre.
var choix_auto := Callable()           # Tests : une fonction qui choisit l'action du héros à la place du joueur.
var resultat := ""                     # "victoire", "defaite" ou "fuite" à la fin.
var xp_gagnee := 0                     # L'expérience gagnée.
var pieces_gagnees := 0                # Les pièces gagnées.
var journal: Array[String] = []        # Tous les messages écrits pendant le combat, dans l'ordre.
var boss := false                      # Vrai : combat de boss (le gestionnaire audio joue la musique de boss).
var objets_gagnes := {}                # Le butin des ennemis vaincus : objet → nombre.
var donner_gains := false              # Vrai (combat venu de la carte) : l'XP, les pièces et le butin vont au héros à la victoire.
var niveaux_gagnes := 0                # Les niveaux gagnés à la fin du combat (pour « Niveau supérieur ! »).
var progres: Array = []                # Ce que chacun a gagné (pour la fenêtre de victoire).
var objets_perdus := {}                # Le butin qui n'a pas trouvé de place dans le sac (plein).
var releves := 0                       # Les potions de relève.
var releves_bues := 0                  # Celles utilisées pendant le combat (retirées du sac à la fin).
var strategie := false                 # Vrai avec un compagnon : faiblesses à découvrir, garde, gros coups annoncés.
var signes := {}                       # Combattant → le signe au-dessus de sa tête (« ! » gros coup, « Sonné »).
var potions_bues := 0                  # Les potions bues pendant le combat (retirées du sac à la fin).
var hasard_butin: RandomNumberGenerator = null   # Tests : un hasard fixé pour les pièces et le butin.

# Ce qu'on voit.
var plateau: Node2D                    # Le décor et les combattants (c'est lui qui tremble).
var interface: Control                 # Les fiches, le panneau du bas, les textes flottants.
var bandeau: BandeauCombat             # Le bandeau du bas (message, losange, attaques, détails).
var combattant_menu: Combattant = null # Celui qui choisit en ce moment.
var type_montre := ""                  # Le type dont les attaques sont affichées au milieu.
var type_ouvert := ""                  # "" = on choisit un TYPE dans le losange ; sinon le type ouvert (on choisit une attaque).
var fuite_demandee := false            # Vrai après un 1er Échap : un 2e Échap fuit vraiment.
var bandeau_tours: HBoxContainer       # L'ordre des tours, en haut au centre (choix du 08/12 : toujours là).
var curseur: Label                     # La flèche ▼ au-dessus de l'ennemi visé.
var voile: ColorRect                   # Pour le flash blanc et les fondus au noir.
var texte_voile: Label                 # Le texte sur l'écran noir (« Vous vous réveillez... »).

# Le menu.
var boutons: Array[Button] = []        # Les boutons affichés.
var choix := 0                         # Le bouton choisi au clavier.
var retour_menu := Callable()          # Ce que fait « Échap » dans le menu affiché (revenir au menu d'avant).
var visee := false                     # Vrai pendant le choix de la cible.
var cibles: Array[Combattant] = []     # Les cibles possibles.
var cible := 0                         # La cible choisie.
var action_en_attente := {}            # L'attaque choisie, en attente de sa cible.
var deja_visees: Array[Combattant] = []   # Les cibles déjà choisies (Flèches jumelles : deux, une par une).
var attend_continuer := false          # Vrai sur l'écran de victoire (on attend un appui).
var actif: Combattant = null           # Le combattant dont c'est le tour.
var placement := "face_a_face"         # « face_a_face » (toujours dans le jeu) ou « groupe » (essais ; voir PLACEMENTS).
var decor := "prairie"                 # Le fond : « prairie », « foret », « marais » ou « crypte ».
var _ciel: Node2D = null               # Le ciel et le fond du décor (redessinés si la fenêtre change de taille).
var _dalles_sol: Node2D = null         # Les dalles de la crypte.
var _herbe: TileMapLayer = null        # L'herbe extérieure.
var _eau: Node2D = null                # Les flaques et roseaux du marais.
var _sol: Node2D = null                # Les estrades sous les combattants.
var _voile_decor: ColorRect = null     # La brume ou pénombre du décor.
var _victoire: Control = null          # La fenêtre de victoire affichée (centrée si l'écran change de taille).


func _ready() -> void:
	if get_viewport():
		get_viewport().size_changed.connect(_adapter_ecran)
	_adapter_ecran()


# Taille réelle de l'écran (au moins 640 × 360 si la scène n'est pas encore dans l'arbre).
func _taille_ecran() -> Vector2:
	if is_inside_tree() and get_viewport():
		return get_viewport().get_visible_rect().size
	return Vector2(LARGEUR, HAUTEUR)


# Adapte une position de combat (conçue en 640 × 360) à la taille réelle de l'écran.
func _pos_ecran(p: Vector2) -> Vector2:
	var ecran := _taille_ecran()
	return Vector2(p.x * (ecran.x / LARGEUR), 142.0 + (p.y - 142.0) * (ecran.y - 246.0) / 114.0)


# Met à jour le décor, les voiles, les combattants et l'interface quand la fenêtre change de taille.
func _adapter_ecran() -> void:
	if plateau == null or interface == null:
		return
	var ecran := _taille_ecran()
	interface.size = ecran
	if voile:
		voile.size = ecran
	if texte_voile:
		texte_voile.size = ecran
	if _voile_decor:
		_voile_decor.size = ecran + Vector2(40, 40)
	if bandeau:
		bandeau.position = Vector2(0, ecran.y - bandeau.size.y)
		bandeau.adapter_largeur(ecran.x)
	if _herbe:
		_remplir_herbe(ecran)
	for n in [_ciel, _dalles_sol, _eau, _sol]:
		if n:
			n.queue_redraw()
	for c in visuels:
		var v: CombattantVisuel = visuels[c]
		var ancienne := v.place
		v.place = _pos_ecran(v.get_meta("place_base", v.place))
		if v.position.distance_to(ancienne) < 1.0:
			v.position = v.place
		v.z_index = int(v.place.y)
	_placer_fiches()
	if bandeau_tours:
		var cadre := bandeau_tours.get_parent() as Control
		if cadre and cadre.visible:
			cadre.position = Vector2((ecran.x - cadre.get_combined_minimum_size().x) / 2, 3)
	for c in signes:
		if signes[c].visible:
			_maj_signe(c)
	if visee and not cibles.is_empty():
		_poser_curseur(cibles[clampi(cible, 0, cibles.size() - 1)])
	if is_instance_valid(_victoire):
		_victoire.position = ((ecran - _victoire.size) / 2.0).floor()


# ===========================================================================
# 1. LANCER UN COMBAT DEPUIS LA CARTE
# ===========================================================================

# Lance un combat contre une liste d'ennemis (identifiants de Combattant.ENNEMIS).
# options : "intro" (texte), "fuite_possible" (vrai par défaut), "retour_defaite" ([scène, case, regard]),
#           "rapide" et "choix_auto" (pour les tests).
static func lancer(monde: Monde, ids_ennemis: Array, opts := {}) -> String:
	var heros := monde.heros
	var case_depart := heros.case                          # On retient la place du héros sur la carte...
	var regard_depart := heros.regard                      # ... et sa direction.
	monde.en_scene = true                                  # Le héros ne bouge plus pendant le combat.
	var ecran: EcranCombat = load(SCENE).instantiate()
	ecran.rapide = opts.get("rapide", false)
	ecran.choix_auto = opts.get("choix_auto", Callable())
	ecran.hasard_butin = opts.get("hasard", null)          # (Tests : un hasard fixé pour le butin.)
	ecran.donner_gains = true                              # L'XP, les pièces et le butin iront au héros.
	var heros_combat := Progression.combattant()           # Le VRAI héros : niveau, stats, cœurs, PM, équipement.
	var equipe: Array[Combattant] = [heros_combat]
	var compagnons := compagnons_presents(monde.zone)      # Ceux qui suivent le héros se battent avec lui.
	for compagnon in compagnons:
		equipe.append(DonneesCompagnons.creer(compagnon.nom_compagnon, compagnon.pv))
	if not compagnons.is_empty():                          # À plusieurs : le chef agit en premier au 1er tour (le héros, si le chef n'est pas là).
		var noms := equipe.map(func(c): return "" if c == heros_combat else c.nom)
		equipe[maxi(0, noms.find(Equipe.chef))].chef = true
	var fois_pv: float = [1.0, PV_A_DEUX, PV_A_TROIS][mini(compagnons.size(), 2)]   # À deux, à trois : des ennemis plus solides.
	var liste_ids := ids_ennemis.slice(0, 3)               # 3 ennemis au plus.
	var pv_depart: Array = opts.get("pv_ennemis", [])      # PV conservés d'un combat précédent (si déjà blessés).
	var adversaires: Array[Combattant] = []                # Ennemis réellement présents au début du combat.
	var indices_vivants: Array[int] = []                   # Position d'origine de chaque ennemi dans le groupe.
	for i in liste_ids.size():                             # Pour chaque ennemi prévu dans le groupe :
		var adv := Combattant.ennemi(liste_ids[i])         # Crée le combattant d'après sa fiche.
		if i < pv_depart.size():                           # Si des PV restants ont été fournis :
			var pv_restant := clampi(int(pv_depart[i]), 0, adv.pv_max)   # Borne entre 0 et PV max.
			if pv_restant <= 0:                            # Déjà vaincu dans un combat précédent :
				continue                                   #   on ne le remet pas debout.
			adv.pv = pv_restant                            # Repart avec ses PV restants.
		adv.pv_max = roundi(adv.pv_max * fois_pv)
		adv.pv = roundi(adv.pv * fois_pv)
		adversaires.append(adv)                            # Ajoute l'ennemi vivant à l'écran de combat.
		indices_vivants.append(i)                          # Retient son index d'origine.
	if adversaires.is_empty() and not liste_ids.is_empty():   # Sécurité si tous les PV fournis étaient à 0 :
		adversaires.append(Combattant.ennemi(liste_ids[0]))   #   remet au moins le premier ennemi.
		indices_vivants.append(0)                          #   Index du premier ennemi.
	if not opts.has("decor"):                              # Le fond : celui du lieu où l'on se bat.
		opts["decor"] = decor_du_lieu(monde.zone)
	if not opts.has("boss"):                               # Boss ? (sinon d'après les identifiants des ennemis : voir sons.gd.)
		opts["boss"] = Sons.est_boss(ids_ennemis)
	ecran.preparer(equipe, adversaires, opts, heros.dossier_apparence, heros.look)
	ecran.potions = Sac.compter(POTION)                    # Les potions : celles du sac.
	ecran.releves = Sac.compter(RELEVE)
	monde.add_child(ecran)
	Sons.jouer_effet("rencontre")                          # Le son de rencontre (la musique de combat arrive en fondu).
	await ecran.entree(heros.camera)                       # Zoom + flash.
	var fin: String = await ecran.deroulement()            # Le combat lui-même.
	var pv_fin: Array[int] = []                            # PV restants de chaque ennemi à la fin du combat.
	for _i in liste_ids.size():                            # Prépare une case par ennemi du groupe.
		pv_fin.append(0)                                   # Par défaut 0 pour ceux déjà vaincus.
	for k in adversaires.size():                           # Recopie les PV finaux de chaque ennemi engagé.
		pv_fin[indices_vivants[k]] = ceili(adversaires[k].pv / fois_pv)     # (Remis à l'échelle de la carte.) Range à son index d'origine.
	opts["pv_fin_ennemis"] = pv_fin                        # Transmet les PV de fin à l'appelant (ex. MonstreCarte).
	for k in compagnons.size():                            # Les compagnons gardent aussi leurs PV (à terre : relevés avec un cœur ; défaite : soignés).
		if is_instance_valid(compagnons[k]):
			compagnons[k].definir_pv(compagnons[k].pv_max if fin == "defaite" else pv_apres_combat(equipe[k + 1]))
	EtatHeros.pv = heros_combat.pv if fin == "defaite" else pv_apres_combat(heros_combat)   # Le héros garde la vie qui lui reste (ses cœurs sur la carte)...
	Progression.pm = heros_combat.pm                       # ... ses PM...
	if ecran.potions_bues > 0:                             # ... et les potions bues sont retirées du sac.
		Sac.retirer(POTION, ecran.potions_bues)
	if ecran.releves_bues > 0:
		Sac.retirer(RELEVE, ecran.releves_bues)
	await ecran.fondu(1.0)                                 # Noir.
	heros.camera.remettre_zoom()                           # La caméra de la carte reprend le zoom choisi par le joueur.
	if fin == "defaite":                                   # DÉFAITE : réveil au point de retour (ou celui du combat).
		var perte := Progression.perte_defaite(EtatHeros.pieces)   # 10 % des pièces perdues (jamais d'objet).
		EtatHeros.pieces -= perte
		EtatHeros.soigner_tout()                           # Il se réveille en pleine forme (PV et PM).
		monde.voile.color.a = 1.0                          # (L'écran du monde reste noir pendant le voyage.)
		ecran.queue_free()
		var r: Array = opts.get("retour_defaite", Progression.point_de_retour)
		await monde.voyager(r[0], r[1], r[2])
		monde.en_scene = false
		monde.dialogue.ouvrir([texte_reveil(opts.has("retour_defaite"), perte)])
		return fin
	if heros.case != case_depart:                          # (Sécurité : le héros retrouve exactement sa case.)
		heros.position = Personnage.centre(case_depart)
	heros.regard = regard_depart
	heros.apparence.arreter(regard_depart)
	ecran.cacher_tout()                                    # On ne garde que le voile noir...
	await ecran.fondu(0.0)                                 # ... qui s'efface : la carte réapparaît.
	ecran.queue_free()
	monde.en_scene = false
	if fin == "victoire" and ecran.niveaux_gagnes > 0 and not ecran.rapide:   # Un niveau de plus : la fenêtre du Système s'ouvre.
		FenetreStats.ouvrir(monde, true)
	return fin


# Les compagnons de la carte qui se battent avec le héros : ceux qui le suivent, debout et connus de DonneesCompagnons (2 au plus).
static func compagnons_presents(zone: Node) -> Array:
	return Equipe.compagnons(zone).filter(func(n): return not n.en_attente and n.pv > 0)


# Les PV gardés après un combat gagné (ou fui) : celui qui était à terre se relève avec un cœur.
static func pv_apres_combat(c: Combattant) -> int:
	return c.pv if c.est_vivant() else PV_RELEVE


# Le décor du combat d'après la carte : elle le dit (« decor_combat », zone.gd), sinon d'après son lieu de météo.
static func decor_du_lieu(zone: Node) -> String:
	if essai_decor != "":                                  # (bac à sable : imposé)
		return essai_decor
	if zone == null:
		return "prairie"
	var dit := str(zone.get("decor_combat"))               # La carte le dit elle-même ?
	if dit in DECORS:
		return dit
	if zone.get("donjon") == true:                         # Un donjon : la crypte.
		return "crypte"
	if zone.get("exterieur") == false:                     # Dans une maison : le sol de dalles de la crypte (pas d'herbe dedans).
		return "crypte"
	if str(zone.get("meteo")) == "lisiere":                # La lisière : la forêt (les lieux de meteo.gd).
		return "foret"
	return "prairie"


# Le placement (décision du 10/12) : toujours face à face, quels que soient le nombre et le chef.
# Seul le bac à sable peut en imposer un autre (« groupe »).
static func placement_auto() -> String:
	if essai_placement != "":                              # (bac à sable : imposé)
		return essai_placement
	return "face_a_face"                                   # Sinon, toujours face à face.


# Les pieds des alliés pour le placement choisi.
func places_allies() -> Array:
	var p: Dictionary = PLACEMENTS[placement]
	return p.get("a_trois", p["allies"]) if allies.size() > 2 else p["allies"]


# Le message du réveil après une défaite (entraînement ou vrai combat, avec les pièces perdues).
static func texte_reveil(entrainement: bool, perte: int) -> String:
	var texte := "Vous vous réveillez, un peu sonné... L'entraînement, ça forge !" if entrainement else "Vous vous réveillez, le corps endolori. Quelqu'un vous a ramené à l'abri..."
	if perte > 0:                                          # Les pièces perdues (10 %).
		texte += " (%d pièce%s perdue%s)" % [perte, "s" if perte > 1 else "", "s" if perte > 1 else ""]
	return texte


# ===========================================================================
# 2. FABRIQUER L'ÉCRAN
# ===========================================================================

# Prépare l'écran pour une équipe et des ennemis.
func preparer(equipe: Array[Combattant], adversaires: Array[Combattant], opts := {}, dossier := "", look: ApparenceHeros = null) -> void:
	allies = equipe
	ennemis = adversaires
	options = opts
	strategie = opts.get("strategie", allies.size() > 1)   # À deux : les règles de stratégie.
	add_to_group("ecran_combat")                           # (Le gestionnaire audio joue la musique de combat tant qu'il est là.)
	layer = 50                                             # Au-dessus de la carte et de son interface.
	plateau = Node2D.new()
	add_child(plateau)
	boss = opts.get("boss", false)                         # Boss ? (lancer() le calcule d'après les ennemis.)
	var d := str(opts.get("decor", ""))                    # Le fond demandé...
	decor = d if d in DECORS else "prairie"                # ... ou la prairie.
	var p := str(opts.get("placement", ""))                # La place de chacun : demandée, ou selon la situation.
	placement = p if p in PLACEMENTS else placement_auto()
	_dessiner_fond()
	var pa := places_allies()
	for i in allies.size():                                # Le héros (et ses compagnons), à gauche.
		_ajouter_visuel(allies[i], pa[mini(i, pa.size() - 1)], dossier, look)
	var places: Array = PLACEMENTS[placement]["ennemis"][clampi(ennemis.size(), 1, 3)]
	for i in ennemis.size():                               # Les ennemis, à droite en haut.
		_ajouter_visuel(ennemis[i], places[i])
	var ecran := _taille_ecran()
	interface = Control.new()                              # Tout ce qui est « interface », par-dessus.
	interface.size = ecran
	interface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interface.z_index = 1500                               # Toujours devant les combattants (même celui qui attaque).
	add_child(interface)
	for c in allies + ennemis:                             # La fiche de chaque combattant.
		var f := BarreVie.new()
		interface.add_child(f)
		f.preparer(c, c.est_allie)                         # (« PV 45 / 80 » seulement pour les alliés.)
		fiches[c] = f
		if strategie and not c.est_allie:                  # Les boucliers de garde, et ce qu'on sait de ses faiblesses.
			c.garde_max = GARDE_CHEF if DonneesMonstres.FICHES.get(c.id, {}).get("boss", false) else GARDE_NORMALE
			c.garde = c.garde_max
			_maj_garde(c)
	_construire_panneau()
	curseur = _etiquette("▼", 16, Color(1, 0.9, 0.4))      # La flèche de visée.
	curseur.visible = false
	interface.add_child(curseur)
	voile = ColorRect.new()                                # Le voile (flash, fondus).
	voile.size = ecran
	voile.color = Color(1, 1, 1, 0)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile.z_index = 2000                                   # Par-dessus TOUT (combattants et interface).
	add_child(voile)
	texte_voile = _etiquette("", 16, Color(0.95, 0.9, 0.8))
	texte_voile.size = ecran
	texte_voile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte_voile.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte_voile.z_index = 2001
	add_child(texte_voile)
	_montrer_equipe(allies[0])


# Le fond selon le DÉCOR (prairie, forêt, marais, crypte), puis les estrades ovales sous chaque camp (comme les vieux Pokémon).
func _dessiner_fond() -> void:
	var c: Dictionary = COULEURS_DECOR[decor]              # Les couleurs de ce décor.
	var ecran := _taille_ecran()
	_ciel = Node2D.new()
	_ciel.draw.connect(_peindre_ciel.bind(_ciel, c))       # Dessiné à la taille de l'écran.
	plateau.add_child(_ciel)
	if decor == "crypte":                                  # Le sol de la crypte : des dalles (dessinées).
		_dalles_sol = Node2D.new()
		_dalles_sol.draw.connect(func(): _dalles(_dalles_sol))
		plateau.add_child(_dalles_sol)
	else:                                                  # Dehors : les tuiles d'herbe de la carte, teintées selon le lieu.
		_herbe = TileMapLayer.new()
		_herbe.tile_set = TUILES
		_remplir_herbe(ecran)
		_herbe.position = Vector2(0, 8)                    # (L'herbe commence juste sous les arbres.)
		_herbe.modulate = c["herbe"]
		plateau.add_child(_herbe)
		if decor == "marais":                              # Le marais : des flaques d'eau et des roseaux sur l'herbe.
			_eau = Node2D.new()
			_eau.draw.connect(func(): _flaques_marais(_eau))
			plateau.add_child(_eau)
	_sol = Node2D.new()                                    # Les deux estrades ovales.
	_sol.draw.connect(func():
		var t := _taille_ecran()
		var ech := Vector2(t.x / LARGEUR, clampf((t.y - 246.0) / 114.0, 1.0, 1.35))
		for e in PLACEMENTS[placement]["estrades"]:
			_ovale(_sol, _pos_ecran(e[0]), e[1] * ech, c["estrade"]))
	plateau.add_child(_sol)
	if (c.get("voile", Color.TRANSPARENT) as Color).a > 0.0:   # Brume (marais) ou pénombre (crypte) par-dessus tout le plateau.
		_voile_decor = ColorRect.new()
		_voile_decor.color = c["voile"]
		_voile_decor.position = Vector2(-20, -20)
		_voile_decor.size = ecran + Vector2(40, 40)
		_voile_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_voile_decor.z_index = 1000                        # (par-dessus les combattants, sous l'interface)
		plateau.add_child(_voile_decor)


# Remplit les tuiles d'herbe pour couvrir toute la taille de l'écran (avec marge pour les tremblements).
func _remplir_herbe(ecran: Vector2) -> void:
	var max_x := ceili((ecran.x + 32.0) / 32.0) + 1
	var max_y := ceili((ecran.y + 32.0) / 32.0) + 1
	for x in range(-1, max_x):
		for y in range(4, max_y):
			_herbe.set_cell(Vector2i(x, y), 0, Vector2i(21 + (x + y) % 3, 11))


# Le ciel (ou la voûte) en bandes dégradées, puis le fond propre au décor.
func _peindre_ciel(ciel: Node2D, c: Dictionary) -> void:
	var l := _taille_ecran().x
	for y in 14:
		var t := y / 13.0
		ciel.draw_rect(Rect2(-20, y * 8 - 20 * int(y == 0), l + 40, 8 + 20 * int(y == 0)), (c["ciel_haut"] as Color).lerp(c["ciel_bas"], t))   # (Plus large que l'écran : rien ne se voit derrière quand il tremble.)
	if decor == "crypte":
		_fond_crypte(ciel)
	elif decor == "foret":
		_fond_foret(ciel, c)
	else:
		_fond_ouvert(ciel, c)


# Les couleurs de chaque décor (« voile » : brume ou pénombre par-dessus tout, seulement s'il est donné).
const COULEURS_DECOR := {
	"prairie": {"ciel_haut": Color(0.45, 0.68, 0.92), "ciel_bas": Color(0.93, 0.92, 0.78), "collines": Color(0.48, 0.62, 0.62),
		"arbres": Color(0.2, 0.38, 0.24), "herbe": Color.WHITE, "estrade": Color(0.12, 0.2, 0.08, 0.35)},
	"foret": {"ciel_haut": Color(0.16, 0.3, 0.2), "ciel_bas": Color(0.42, 0.55, 0.38),
		"arbres": Color(0.08, 0.17, 0.1), "herbe": Color(0.5, 0.62, 0.5), "estrade": Color(0.06, 0.12, 0.05, 0.45)},
	"marais": {"ciel_haut": Color(0.55, 0.6, 0.62), "ciel_bas": Color(0.8, 0.82, 0.78), "collines": Color(0.5, 0.55, 0.52),
		"arbres": Color(0.3, 0.36, 0.3), "herbe": Color(0.78, 0.76, 0.52), "estrade": Color(0.15, 0.18, 0.1, 0.4), "voile": Color(0.85, 0.88, 0.9, 0.22)},
	"crypte": {"ciel_haut": Color(0.06, 0.05, 0.08), "ciel_bas": Color(0.2, 0.18, 0.22),
		"estrade": Color(0.4, 0.35, 0.5, 0.35), "voile": Color(0.05, 0.02, 0.1, 0.25)},
}


# Dehors, à découvert (prairie, marais) : des collines au loin et une lisière d'arbres.
func _fond_ouvert(sur: Node2D, c: Dictionary) -> void:
	var l := _taille_ecran().x
	var collines := PackedVector2Array([Vector2(-20, 112)])
	for x in range(-20, int(l) + 41, 20):
		collines.append(Vector2(x, 96 + sin(x * 0.013) * 10 + sin(x * 0.041) * 4))
	collines.append(Vector2(l + 20, 140))
	collines.append(Vector2(-20, 140))
	sur.draw_colored_polygon(collines, c["collines"])
	var marais := decor == "marais"                        # (marais : des arbres plus bas, clairsemés)
	for k in ceili((l + 40.0) / 20.0) + 1:                 # Une lisière d'arbres (des ronds serrés).
		if marais and k % 3 == 0:
			continue
		var x := k * 20.0 - 20.0 + fmod(k * 7.0, 11.0)
		var r := (13.0 + fmod(k * 5.0, 7.0)) * (0.6 if marais else 1.0)
		sur.draw_circle(Vector2(x, 122 - fmod(k * 3.0, 6.0)), r, c["arbres"])
	sur.draw_rect(Rect2(-20, 122, l + 40, 20), c["arbres"])


# La forêt : des troncs serrés derrière, un feuillage épais en haut, des rayons de lumière.
func _fond_foret(sur: Node2D, c: Dictionary) -> void:
	var l := _taille_ecran().x
	for k in ceili((l + 40.0) / 25.0) + 1:                 # Les troncs, de plus en plus sombres vers le fond.
		var x := k * 25.0 - 10.0 + fmod(k * 13.0, 17.0)
		var l_tronc := 10.0 + fmod(k * 7.0, 9.0)
		sur.draw_rect(Rect2(x, 20, l_tronc, 125), Color(0.2, 0.14, 0.1).darkened(fmod(k * 0.37, 0.5)))
	for k in ceili((l + 40.0) / 17.0) + 2:                 # Le feuillage, en haut (des ronds serrés).
		var x := k * 17.0 - 20.0 + fmod(k * 11.0, 13.0)
		sur.draw_circle(Vector2(x, 12 + fmod(k * 5.0, 22.0)), 22.0 + fmod(k * 3.0, 10.0), c["arbres"].lightened(fmod(k * 0.11, 0.12)))
	for k in 4:                                            # Quelques rayons de lumière obliques.
		var x := (90.0 + k * 150.0) * (l / LARGEUR)
		sur.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 18, 0), Vector2(x - 40, 150), Vector2(x - 70, 150)]), Color(1, 0.95, 0.7, 0.07))
	sur.draw_rect(Rect2(-20, 128, l + 40, 14), c["arbres"])   # Le pied des arbres.


# La crypte : un mur de pierres taillées, des piliers, des torches.
func _fond_crypte(sur: Node2D) -> void:
	var l := _taille_ecran().x
	sur.draw_rect(Rect2(-20, 0, l + 40, 142), Color(0.17, 0.15, 0.2))   # Le mur.
	var nb_pierres := ceili((l + 40.0) / 30.0) + 1
	for rang in 9:                                         # Les pierres, en quinconce.
		for k in nb_pierres:
			var x := k * 30.0 - 20.0 + (15.0 if rang % 2 else 0.0)
			sur.draw_rect(Rect2(x, rang * 16.0, 29, 15), Color(0.22, 0.2, 0.26).darkened(fmod((k * 7 + rang * 3) * 0.05, 0.25)))
	for x in [70.0 * l / LARGEUR, l * 0.5, l - 70.0 * l / LARGEUR]:   # Trois piliers...
		sur.draw_rect(Rect2(x - 16, 0, 32, 142), Color(0.28, 0.26, 0.32))
		sur.draw_rect(Rect2(x - 20, 128, 40, 14), Color(0.32, 0.3, 0.36))
	for x in [195.0 * l / LARGEUR, l - 195.0 * l / LARGEUR]:   # ... et deux torches entre eux, avec leur halo.
		for r in [40.0, 26.0, 14.0]:
			sur.draw_circle(Vector2(x, 70), r, Color(1.0, 0.6, 0.2, 0.08))
		sur.draw_rect(Rect2(x - 2, 70, 4, 14), Color(0.35, 0.22, 0.12))
		sur.draw_circle(Vector2(x, 66), 5, Color(1.0, 0.75, 0.3))


# Le sol de la crypte : des dalles grises, plus sombres au fond.
func _dalles(sur: Node2D) -> void:
	var ecran := _taille_ecran()
	var nb_rangs := ceili((ecran.y + 40.0 - 142.0) / 16.0)
	var nb_cols := ceili((ecran.x + 40.0) / 32.0) + 1
	for rang in nb_rangs:
		var y := 142.0 + rang * 16.0
		for k in nb_cols:
			var x := k * 32.0 - 20.0 + (16.0 if rang % 2 else 0.0)
			sur.draw_rect(Rect2(x, y, 31, 15), Color(0.3, 0.28, 0.33).darkened(0.25 - rang * 0.015 + fmod((k * 5 + rang) * 0.04, 0.12)))


# Le marais : des flaques d'eau sombre et des roseaux.
func _flaques_marais(sur: Node2D) -> void:
	var ecran := _taille_ecran()
	var ech := Vector2(ecran.x / LARGEUR, ecran.y / HAUTEUR)
	for f in [[Vector2(320, 160), Vector2(70, 10)], [Vector2(80, 190), Vector2(50, 9)], [Vector2(600, 300), Vector2(60, 12)], [Vector2(330, 330), Vector2(90, 14)]]:
		_ovale(sur, f[0] * ech, f[1] * ech, Color(0.25, 0.38, 0.42, 0.85))
		_ovale(sur, f[0] * ech + Vector2(-f[1].x * ech.x * 0.3, -2), f[1] * ech * 0.4, Color(0.6, 0.72, 0.75, 0.35))   # (un reflet)
	for r_base in [Vector2(250, 160), Vector2(262, 158), Vector2(395, 163), Vector2(40, 188), Vector2(640, 298), Vector2(560, 302)]:   # Les roseaux.
		var r: Vector2 = r_base * ech
		sur.draw_line(r, r + Vector2(2, -22), Color(0.3, 0.4, 0.2), 2.0)
		sur.draw_rect(Rect2(r + Vector2(0, -24), Vector2(4, 8)), Color(0.45, 0.25, 0.15))


# Dessine un ovale plein.
func _ovale(sur: Node2D, centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for k in 40:
		var angle := TAU * k / 40.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	sur.draw_colored_polygon(points, couleur)


# Ajoute le dessin d'un combattant à sa place.
func _ajouter_visuel(c: Combattant, ou: Vector2, dossier := "", look: ApparenceHeros = null) -> void:
	var v := CombattantVisuel.new()
	v.preparer(c, dossier, look)
	v.set_meta("place_base", ou)                           # Place de référence en 640 × 360.
	v.place = _pos_ecran(ou)
	v.position = v.place
	v.z_index = int(v.place.y)                             # Les plus bas à l'écran sont dessinés devant.
	plateau.add_child(v)
	visuels[c] = v


# L'ordre des tours (en haut, au centre) et le bandeau du bas (voir bandeau_combat.gd).
# (Le grand panneau du bas a été refusé le 08/12 : on garde la vue dégagée, comme la maquette choisie.)
func _construire_panneau() -> void:
	var cadre_tours := PanelContainer.new()                # L'ordre des tours, tout en haut (choix du 08/12).
	var st := _style(Color(0.07, 0.06, 0.1, 0.9), Color(0.42, 0.35, 0.2))
	st.set_corner_radius_all(8)
	st.content_margin_left = 6
	st.content_margin_right = 6
	cadre_tours.add_theme_stylebox_override("panel", st)
	cadre_tours.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre_tours.visible = false                            # Caché tant que l'ordre des tours n'est pas rempli (pas de coin vide en haut à gauche).
	interface.add_child(cadre_tours)
	bandeau_tours = HBoxContainer.new()
	bandeau_tours.add_theme_constant_override("separation", 4)
	cadre_tours.add_child(bandeau_tours)
	var ecran := _taille_ecran()
	bandeau = BandeauCombat.new()                          # Le bandeau du bas.
	bandeau.position = Vector2(0, ecran.y - bandeau.size.y)
	bandeau.adapter_largeur(ecran.x)
	interface.add_child(bandeau)


# Une étiquette de texte avec contour sombre.
func _etiquette(texte: String, taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.text = texte
	e.add_theme_font_size_override("font_size", taille)
	e.add_theme_color_override("font_color", couleur)
	e.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	e.add_theme_constant_override("outline_size", 4)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e


# Place les fiches dans les coins du haut, les unes sous les autres, dans leur ordre à l'écran : l'équipe à gauche
# (le plus haut à l'écran a la fiche du haut, #47), les ennemis à droite (de gauche à droite).
func _placer_fiches() -> void:
	var largeur := _taille_ecran().x
	var equipe := allies.duplicate()
	equipe.sort_custom(func(a, b): return visuels[a].place.y < visuels[b].place.y)
	var adversaires := ennemis.duplicate()
	adversaires.sort_custom(func(a, b): return visuels[a].place.x < visuels[b].place.x)
	for camp in [equipe, adversaires]:
		var y := MARGE_FICHES
		for c in camp:
			var f: BarreVie = fiches[c]
			f.effets_a_gauche = not c.est_allie            # (Au bord droit, les icônes d'effets passent à gauche de la fiche.)
			f.position = Vector2(MARGE_FICHES if c.est_allie else largeur - MARGE_FICHES - f.size.x, y)
			y += f.size.y + 4.0


# L'équipe : la grande fiche pour celui qui joue, une petite ligne pour les autres (l'ordre ne change jamais).
func _montrer_equipe(joueur: Combattant) -> void:
	if allies.size() > 1:
		for c in allies:
			fiches[c].reduire(c != joueur)
	_placer_fiches()


# La garde d'un ennemi et ses faiblesses DÉCOUVERTES, sur sa fiche.
func _maj_garde(c: Combattant) -> void:
	fiches[c].definir_garde(c.garde, c.garde_max, Bestiaire.connues(c.id).filter(func(e): return Elements.multiplicateur(e, c.element) > 1.0))


# Le signe à côté de la tête d'un ennemi : « ! » (il prépare un gros coup) ou « Sonné » (garde brisée).
func _maj_signe(c: Combattant) -> void:
	if not signes.has(c):
		var s := _etiquette("", 12, Color.WHITE)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		interface.add_child(s)
		signes[c] = s
	var signe: Label = signes[c]
	signe.visible = c.est_vivant() and (c.prepare != null or c.sonne)
	if not signe.visible:
		return
	signe.text = "Sonné" if c.sonne else "!"
	var pastille := StyleBoxFlat.new()                     # Une pastille : rouge pour le danger, sombre pour « Sonné ».
	pastille.bg_color = Color(0.2, 0.17, 0.3, 0.9) if c.sonne else Color(0.85, 0.12, 0.1)
	pastille.border_color = Color(1, 0.9, 0.5)
	pastille.set_border_width_all(1)
	pastille.set_corner_radius_all(8)
	pastille.content_margin_left = 7
	pastille.content_margin_right = 7
	signe.add_theme_stylebox_override("normal", pastille)
	signe.reset_size()
	var v: CombattantVisuel = visuels[c]
	signe.position = v.place + Vector2(-signe.size.x / 2, -v.hauteur() - signe.size.y - 4)   # Au-dessus de sa tête...
	for e in ennemis:
		if Rect2(fiches[e].position, fiches[e].size).intersects(Rect2(signe.position, signe.size)):
			signe.position = v.place + Vector2(-signe.size.x - 14, -v.hauteur())   # ... ou à gauche, s'il cachait une fiche.
			break


# Un style de cadre : fond + bordure.
func _style(fond: Color, bord: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s


# Cache tout sauf le voile (pour le fondu de sortie).
func cacher_tout() -> void:
	plateau.visible = false
	interface.visible = false
	texte_voile.text = ""


# ===========================================================================
# 3. ENTRÉE ET FONDUS
# ===========================================================================

# La transition d'entrée : la caméra de la carte zoome sur le héros, flash blanc, l'écran de combat apparaît.
func entree(camera: Camera2D) -> void:
	if rapide:
		_message("Le combat commence !")
		if camera:
			camera.zoom *= 3.0                             # (Le zoom, d'un coup : les tests vérifient qu'il revient à la normale.)
		return
	plateau.visible = false                                # D'abord on voit encore la carte...
	interface.visible = false
	if camera:
		var z := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		z.tween_property(camera, "zoom", camera.zoom * 3.0, 0.45)   # ... la caméra fonce sur le héros...
		var flash := create_tween()
		flash.tween_interval(0.25)
		flash.tween_property(voile, "color", Color(1, 1, 1, 1), 0.2)   # ... tout devient blanc...
		await z.finished
	else:
		voile.color = Color(1, 1, 1, 1)
	plateau.visible = true                                 # ... et le combat apparaît derrière le flash.
	interface.visible = true
	for c in visuels:                                      # Les combattants arrivent en glissant (repris de l'ancienne version).
		var v: CombattantVisuel = visuels[c]
		v.position = v.place + Vector2(-220 if c.est_allie else 240, 0)
		v.jouer("marche", true, 12.0)
		var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(v, "position", v.place, 0.55)
		t.tween_callback(v.jouer.bind("attente", true, 4.0))
	var fin_flash := create_tween()
	fin_flash.tween_property(voile, "color", Color(1, 1, 1, 0), 0.4)
	await _attendre(0.65)


# Fondu vers le noir (opacite = 1) ou retour à l'image (opacite = 0).
func fondu(opacite: float) -> void:
	voile.color = Color(0, 0, 0, voile.color.a if voile.color.r < 0.5 else 0.0)   # (Le voile devient noir.)
	if rapide:
		voile.color.a = opacite
		return
	var t := create_tween()
	t.tween_property(voile, "color:a", opacite, 0.35)
	await t.finished


# ===========================================================================
# 4. LES CALCULS (sans rien afficher : testés par tests/test_combat.gd)
# ===========================================================================

# Les dégâts d'une attaque. "tirage" permet aux tests d'imposer le hasard :
#   "precision" (1 à 100 ; plus grand que la précision de l'attaque = raté),
#   "critique" (1 à 100 ; inférieur ou égal à la chance de critique = critique), "variation" (0,9 à 1).
# Renvoie {"rate": bool, "degats": int, "multiplicateur": float, "critique": bool}.
static func calculer_degats(attaquant: Combattant, defenseur: Combattant, attaque: Attaque, tirage := {}) -> Dictionary:
	if TerminalDev.invincible and defenseur.est_allie:                               # Invincibilité (terminal dev) : le héros ne perd pas de PV.
		return {"rate": false, "degats": 0, "multiplicateur": 1.0, "critique": false}
	if TerminalDev.force_infinie and attaquant.est_allie and not defenseur.est_allie:   # Force infinie (terminal dev) : chaque coup met l'ennemi à 0 PV.
		return {"rate": false, "degats": maxi(1, defenseur.pv), "multiplicateur": Elements.multiplicateur(attaque.element, defenseur.element), "critique": false}
	var esquive := Progression.esquive(defenseur.vitesse, attaquant.vitesse)       # Plus rapide que l'attaquant : il esquive parfois (2 % par point, 20 % au plus).
	if int(tirage.get("precision", randi_range(1, 100))) > attaque.precision - esquive:   # Raté (ou esquivé) !
		return {"rate": true, "degats": 0, "multiplicateur": 1.0, "critique": false}
	var mult := Elements.multiplicateur(attaque.element, defenseur.element)       # ×2, ×1 ou ×0,5.
	var critique: bool = int(tirage.get("critique", randi_range(1, 100))) <= attaque.chance_critique + attaquant.bonus_critique   # (+ l'Agilité du héros)
	var variation: float = tirage.get("variation", randf_range(0.9, 1.0))         # Un peu de hasard (90 à 100 %).
	var physique := attaque.element == Elements.NEUTRE                            # Un coup physique (Force contre Défense)...
	var bonus := attaquant.force if physique else attaquant.esprit                # ... ou un coup d'élément (Esprit contre Résistance).
	var protection := defenseur.defense if physique else defenseur.resistance
	var base := maxf(1.0, (attaque.puissance + bonus) * Progression.part_recue(protection, defenseur.niveau))   # La protection réduit les dégâts, par rapport à la vie (17/12).
	var degats := base * mult * variation
	if critique:
		degats *= MULTIPLICATEUR_CRITIQUE                  # Critique : × 1,5.
	if defenseur.sonne:
		degats *= MULTIPLICATEUR_SONNE                     # Garde brisée : × 1,5.
	if defenseur.en_defense:
		degats *= 1.0 - minf(0.9, 0.5 + defenseur.parade / 100.0)   # Il se défend : ÷ 2 (plus avec un bouclier : voir « parade »).
	return {"rate": false, "degats": maxi(1, roundi(degats)), "multiplicateur": mult, "critique": critique}


# L'ordre de jeu d'un tour : du plus RAPIDE au plus lent (à vitesse égale : les alliés d'abord).
# Les combattants à terre ne jouent pas.
# Au 1er tour, le chef de l'équipe passe devant tout le monde (décision du 08/12).
static func ordre_des_tours(tous: Array, tour := 2) -> Array:
	var vivants := []
	for i in tous.size():
		if tous[i].est_vivant():
			vivants.append([tous[i], i])                   # (On garde la place d'origine pour départager.)
	vivants.sort_custom(func(a, b):
		if tour == 1 and a[0].chef != b[0].chef:
			return a[0].chef                               # 1er tour : le chef d'abord.
		if a[0].vitesse != b[0].vitesse:
			return a[0].vitesse > b[0].vitesse             # Le plus rapide d'abord.
		if a[0].est_allie != b[0].est_allie:
			return a[0].est_allie                          # Égalité : l'allié d'abord.
		return a[1] < b[1])                                # Sinon : l'ordre d'origine.
	return vivants.map(func(p): return p[0])


# La chance de fuir, en % : 60 %, plus 5 % par point de vitesse d'avance sur l'ennemi le plus rapide (25 à 95 %).
static func chance_de_fuite(equipe: Array, adversaires: Array) -> int:
	var v_equipe := 0
	for c in equipe:
		if c.est_vivant():
			v_equipe = maxi(v_equipe, c.vitesse)
	var v_adv := 0
	for c in adversaires:
		if c.est_vivant():
			v_adv = maxi(v_adv, c.vitesse)
	return clampi(60 + (v_equipe - v_adv) * 5, 25, 95)


# "victoire" si tous les ennemis sont à terre, "defaite" si toute l'équipe est à terre, sinon "".
static func etat(equipe: Array, adversaires: Array) -> String:
	if not adversaires.any(func(c): return c.est_vivant()):
		return "victoire"
	if not equipe.any(func(c): return c.est_vivant()):
		return "defaite"
	return ""


# ===========================================================================
# 5. LA BOUCLE DU COMBAT
# ===========================================================================

func deroulement() -> String:
	await _dire(options.get("intro", _intro_par_defaut()), 1.2)
	var tour := 0                                          # Le numéro du tour.
	while true:
		tour += 1
		for c in ordre_des_tours(allies + ennemis, tour):      # Chacun son tour, selon la vitesse.
			if not c.est_vivant():                         # (Tombé pendant ce tour : il ne joue plus.)
				continue
			if tour == 1 and not joue_au_premier_tour(c, options.get("avantage", "")):   # Surprise : un camp ne joue pas au 1er tour.
				continue
			actif = c
			if c.est_allie:
				_montrer_equipe(c)                         # Sa fiche grandit, l'autre se réduit.
			maj_ordre_des_tours(tour)                      # Le bandeau du haut : qui joue, et qui suit.
			c.en_defense = false                           # La défense ne dure que jusqu'à son tour suivant.
			_maj_fiche(c)
			var action: Dictionary = await _choisir_action(c) if c.est_allie else _action_ennemie(c)
			var r: String = await _executer(c, action)
			if r == "fuite":
				return await _fin("fuite")
			await _effets_fin_de_tour(c)                   # Le poison...
			var e := etat(allies, ennemis)
			if e != "":
				return await _fin(e)
	return ""


# Le bandeau « Tours : » en haut : ceux qui jouent encore ce tour, dans l'ordre ; celui qui joue est en doré.
func maj_ordre_des_tours(tour := 2) -> void:
	for n in bandeau_tours.get_children():
		bandeau_tours.remove_child(n)                      # (retiré tout de suite : la taille du cadre suit)
		n.queue_free()
	var taille_tours := BandeauCombat.police(8, 10)
	bandeau_tours.add_child(_etiquette("Tours :", taille_tours, Color(0.66, 0.61, 0.5)))
	var ordre := ordre_des_tours(allies + ennemis, tour)
	var debut := maxi(ordre.find(actif), 0)              # On commence à celui qui joue...
	for k in ordre.size():                                 # ... puis les suivants (et le tour d'après, en boucle).
		var c: Combattant = ordre[(debut + k) % ordre.size()]
		if not c.est_vivant() or (tour == 1 and not joue_au_premier_tour(c, options.get("avantage", ""))):
			continue
		var nom := _etiquette(c.nom, taille_tours, Color(0.07, 0.06, 0.1) if c == actif else Color(0.93, 0.9, 0.84))
		var fond := StyleBoxFlat.new()                     # Une pastille : dorée pour celui qui joue.
		fond.bg_color = Color(0.85, 0.7, 0.4) if c == actif else (Color(0.16, 0.13, 0.22) if c.est_allie else Color(0.25, 0.12, 0.12))
		fond.set_corner_radius_all(6)
		fond.content_margin_left = 4
		fond.content_margin_right = 4
		nom.add_theme_stylebox_override("normal", fond)
		if c == actif:
			nom.add_theme_constant_override("outline_size", 0)
		bandeau_tours.add_child(nom)
	var cadre := bandeau_tours.get_parent() as Control     # Le cadre reste centré en haut.
	cadre.visible = true                                   # Maintenant rempli : on l'affiche.
	cadre.reset_size()
	cadre.position = Vector2((_taille_ecran().x - cadre.get_combined_minimum_size().x) / 2, 3)


# Au 1er tour : "avantage" → seuls les alliés jouent ; "desavantage" → seuls les ennemis ; sinon tout le monde.
static func joue_au_premier_tour(c: Combattant, avantage: String) -> bool:
	if avantage == "avantage":
		return c.est_allie                                 # Le héros a surpris les monstres.
	if avantage == "desavantage":
		return not c.est_allie                             # Les monstres ont surpris le héros.
	return true


const MONSTRES_FEMININS := ["slime", "chauve_souris", "araignee"]   # Identifiants des monstres à nom féminin.


# Le texte d'introduction selon les ennemis.
func _intro_par_defaut() -> String:
	if ennemis.size() == 1:
		var article := "Une" if ennemis[0].id in MONSTRES_FEMININS else "Un"   # Accorde l'article au genre du monstre.
		return "%s %s apparaît !" % [article, ennemis[0].nom.to_lower()]   # Phrase d'entrée accordée.
	return "%d ennemis approchent !" % ennemis.size()


# L'action d'un ennemi : une de ses attaques au hasard, sur un allié encore debout.
# À deux : sonné, il perd son tour ; un tour sur trois, il PRÉPARE son attaque la plus forte, qui part au tour suivant.
func _action_ennemie(c: Combattant) -> Dictionary:
	var vivants := allies.filter(func(a): return a.est_vivant())
	if strategie:
		if c.sonne:
			return {"type": "sonne"}
		c.tours_joues += 1
		if c.prepare != null:                              # Le gros coup part.
			var gros := c.prepare
			c.prepare = null
			_maj_signe(c)
			return {"type": "attaque", "attaque": gros, "cible": vivants.pick_random()}
		if (c.tours_joues + ennemis.find(c)) % TOURS_GROS_COUP == 0:   # (Décalé : ils ne préparent pas tous en même temps.)
			return {"type": "preparer"}
	return {"type": "attaque", "attaque": c.attaques.pick_random(), "cible": vivants.pick_random()}


# Joue une action. Renvoie "fuite" si l'équipe a fui, sinon "".
func _executer(c: Combattant, action: Dictionary) -> String:
	match action.get("type", ""):
		"attaque":
			var a: Attaque = action["attaque"]
			if a.cout_pm > 0:                              # Un sort : il coûte des PM.
				c.pm = maxi(0, c.pm - a.cout_pm)
				fiches[c].definir_pm(c.pm)
			var plusieurs: Array = action.get("cibles", [])   # (Flèches jumelles : les ennemis choisis.)
			if a.a_tous:
				await _attaquer_plusieurs(c, a, ennemis if c.est_allie else allies)
			elif plusieurs.size() > 1:
				await _attaquer_plusieurs(c, a, plusieurs)
			else:
				await _attaquer(c, a, action["cible"])
		"preparer":                                        # Un ennemi annonce son gros coup.
			var forte: Attaque = c.attaques[0]
			for a in c.attaques:
				if a.puissance > forte.puissance:
					forte = a
			c.prepare = forte.renforcee(MULTIPLICATEUR_GROS_COUP)
			visuels[c].clignoter(Color(1.8, 0.7, 0.6), 0.4)
			_maj_signe(c)
			await _dire("%s prépare un gros coup !" % nom_avec_article(c), 1.1)
		"sonne":                                           # Garde brisée : il perd son tour, puis se remet en garde.
			await _dire("%s est sonné : il perd son tour !" % nom_avec_article(c), 1.0)
			c.sonne = false
			c.garde = c.garde_max
			_maj_garde(c)
			_maj_signe(c)
		"defendre":
			c.en_defense = true
			Sons.jouer_effet("defendre")                   # Bruit de garde.
			_maj_fiche(c)
			visuels[c].clignoter(Color(0.6, 0.8, 1.6), 0.4)  # Lueur bleue : il se met en garde.
			await _dire("%s se met en garde !" % c.nom, 0.9)
		"objet":
			var sur: Combattant = action.get("cible", c)   # Pour lui-même, sauf s'il le donne à l'autre.
			var releve: bool = action.get("objet", POTION) == RELEVE
			if releve:
				releves -= 1
				releves_bues += 1
			else:
				potions -= 1
				potions_bues += 1                          # (Retirée du sac à la fin du combat.)
			Sons.jouer_effet("potion")                     # Glouglou de la potion.
			var soin := sur.soigner(PV_RELEVE if releve else SOIN_POTION)
			fiches[sur].definir_pv(sur.pv)
			visuels[sur].clignoter(Color(0.6, 1.6, 0.7), 0.5) # Lueur verte : soigné.
			_texte_flottant(visuels[sur], "+%d" % soin, Color(0.45, 1.0, 0.5), 14)
			if releve:
				visuels[sur].jouer("attente", true, 4.0)   # Il se remet debout.
				await _dire("%s se relève avec %d PV !" % [sur.nom, soin], 1.0)
			elif sur != c:
				await _dire("%s donne une potion à %s : +%d PV." % [c.nom, sur.nom, soin], 1.0)
			else:
				await _dire("%s boit une potion : +%d PV." % [c.nom, soin], 1.0)
		"fuir":
			if not _peut_fuir():                           # Combat de boss : fuite interdite.
				await _dire("Impossible de fuir !", 0.9)   # Message réservé aux combats où la fuite est impossible.
				return ""
			var chance := chance_de_fuite(allies, ennemis)   # Calcule les chances de fuite.
			if action.get("reussite", randi_range(1, 100) <= chance):   # Tirage réussi (ou forcé par les tests) :
				Sons.jouer_effet("fuite")                  # Bruit de fuite.
				await _dire("Vous prenez la fuite !", 0.9)
				return "fuite"
			await _dire("La fuite a échoué !", 0.9)        # Fuite autorisée mais ratée au hasard.
	return ""


# Une attaque : l'attaquant avance, frappe, la cible encaisse (chiffres, recul, clignotement), il revient.
func _attaquer(c: Combattant, attaque: Attaque, visee_cible: Combattant) -> void:
	if not visee_cible.est_vivant():                       # (Cible déjà à terre : on en prend une autre.)
		var camp := ennemis if c.est_allie else allies     # Le camp d'en face.
		var autres := camp.filter(func(x): return x.est_vivant())
		if autres.is_empty():
			return
		visee_cible = autres[0]
	var v: CombattantVisuel = visuels[c]
	var vc: CombattantVisuel = visuels[visee_cible]
	if c.est_allie:
		_message("%s : %s !" % [c.nom, attaque.nom])
	else:                                                  # Le tour d'un ennemi est annoncé : « Le loup attaque ! »
		await _dire("%s attaque !" % nom_avec_article(c), 0.6)
		_message("%s : %s !" % [nom_avec_article(c), attaque.nom])
	if c.arme in A_DISTANCE:                               # De loin : il tire (ou lance son sort) de sa place.
		await _tirer(v, [vc], attaque)
		coup_porte.emit(c, visee_cible)
		await _encaisser(visee_cible, calculer_degats(c, visee_cible, attaque), attaque)
		await _fin_du_tir(v)
		return
	var arrivee := position_d_attaque(v, vc)               # Juste DEVANT la cible (selon sa vraie largeur).
	if not rapide:                                         # Il court vers sa cible...
		v.jouer("marche", true, 16.0)
		v.z_index = 1000                                   # (devant tout le monde pendant l'attaque)
		var aller := create_tween()
		aller.tween_property(v, "position", arrivee, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await aller.finished
		v.jouer("attaque", false, 14.0)                    # ... et frappe.
		await _attendre(v.image_du_coup() / 14.0)          # (Le temps d'arriver à l'image du coup.)
		v.montrer_image(v.image_du_coup())                 # Le coup porte : l'épée (ou la lance) passe devant.
		coup_porte.emit(c, visee_cible)
	var r := calculer_degats(c, visee_cible, attaque)
	await _encaisser(visee_cible, r, attaque)
	if not rapide:
		await v.attendre_fin()
		v.jouer("marche", true, 16.0)                      # Il revient à sa place (à reculons, comme dans les vieux RPG).
		var retour := create_tween()
		retour.tween_property(v, "position", v.place, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await retour.finished
		v.z_index = int(v.place.y)
		v.jouer("attente", true, 4.0)
	await _attendre(0.25)


# Une attaque qui touche PLUSIEURS ennemis debout (tous, ou ceux qu'on a choisis) : chacun encaisse à son tour.
func _attaquer_plusieurs(c: Combattant, attaque: Attaque, sur: Array) -> void:
	var touches := sur.filter(func(x): return x.est_vivant())
	_message("%s : %s !" % [c.nom, attaque.nom])
	await _tirer(visuels[c], touches.map(func(x): return visuels[x]), attaque)
	for x in touches:
		coup_porte.emit(c, x)
		await _encaisser(x, calculer_degats(c, x, attaque), attaque)
	await _fin_du_tir(visuels[c])


# Le tir : il bande son arc, puis une flèche part vers chaque cible (enflammée si l'attaque est de Feu).
func _tirer(v: CombattantVisuel, vers: Array, attaque: Attaque) -> void:
	if rapide:
		return
	v.jouer("attaque", false, 14.0)
	await _attendre(v.image_du_coup() / 14.0)              # (Le temps de bander l'arc.)
	v.montrer_image(v.image_du_coup())
	var plus_long := 0.0                                   # On attend la flèche la plus lointaine.
	for vc in vers:
		var f := Sprite2D.new()
		var sort: bool = v.donnees.arme == "magie"         # Un sort : l'icône de son élément vole à la place de la flèche.
		f.texture = load(Elements.ICONE.get(attaque.element, Elements.ICONE[Elements.NEUTRE]) if sort else FLECHE)
		f.region_enabled = not sort
		f.region_rect = DECOUPE_FLECHE
		f.scale = Vector2.ONE * (1.0 if sort else CombattantVisuel.ECHELLE_HEROS)
		f.z_index = v.z_index + 1                          # (Devant Lysa, mais derrière le héros : pas sur son visage.)
		f.position = v.position + Vector2(30, -64)         # Elle part de l'arc...
		if attaque.element == Elements.FEU and not sort:   # ... avec une flamme à la pointe.
			var flamme := Sprite2D.new()
			flamme.texture = load(Elements.ICONE[Elements.FEU])
			flamme.scale = Vector2.ONE * 0.4
			flamme.position = Vector2(15, 0)
			f.add_child(flamme)
		plateau.add_child(f)
		var but: Vector2 = vc.rectangle().get_center()     # ... vers le milieu de la cible.
		f.rotation = (but - f.position).angle()
		var duree := f.position.distance_to(but) / VITESSE_FLECHE
		plus_long = maxf(plus_long, duree)
		var vol := create_tween()
		vol.tween_property(f, "position", but, duree)
		vol.tween_callback(f.queue_free)
	await _attendre(plus_long)


# Après le tir : il finit son geste et se remet en attente.
func _fin_du_tir(v: CombattantVisuel) -> void:
	if not rapide:
		await v.attendre_fin()
		v.jouer("attente", true, 4.0)
	await _attendre(0.25)


# Où l'attaquant s'arrête pour frapper : JUSTE DEVANT sa cible, sans la recouvrir.
# On mesure les vrais rectangles des dessins (pixels non transparents) : celui de l'attaquant à l'image du coup,
# celui de la cible à sa place. Le héros se pose à GAUCHE de l'ennemi ; un ennemi se pose à DROITE du héros.
func position_d_attaque(v: CombattantVisuel, vc: CombattantVisuel) -> Vector2:
	var anim_avant := v.anim                               # (On remettra son animation après la mesure.)
	var boucle_avant := v.en_boucle
	v.jouer("attaque", false)                              # L'attaquant à l'image du coup (bras ou lance en avant)...
	v.montrer_image(v.image_du_coup())
	var r_attaquant := v.rectangle()                       # ... et son rectangle.
	v.jouer(anim_avant, boucle_avant, 4.0)                 # (Rien ne s'est vu : l'image n'a pas encore été dessinée.)
	var r_cible := vc.rectangle()
	var decalage_cible := vc.place.x - vc.position.x       # (Si la cible recule encore, on vise sa vraie place.)
	var y := minf(vc.place.y + (6.0 if v.donnees.est_allie else 0.0), BandeauCombat.HAUT - 4.0)   # Le héros un peu plus bas (devant l'ennemi), sans passer sous le bandeau.
	if v.donnees.est_allie:                                # Le héros : son bord DROIT contre le bord GAUCHE de la cible.
		var bord_gauche_cible := r_cible.position.x + decalage_cible
		var droite_attaquant := r_attaquant.end.x - v.position.x   # Du centre de ses pieds à son bord droit.
		return Vector2(bord_gauche_cible - ECART_DEVANT - droite_attaquant, y)
	var bord_droit_cible := r_cible.end.x + decalage_cible       # Un ennemi : son bord GAUCHE contre le bord DROIT du héros.
	var gauche_attaquant := v.position.x - r_attaquant.position.x
	return Vector2(bord_droit_cible + ECART_DEVANT + gauche_attaquant, y)


# Le nom d'un combattant avec « Le » devant, pour les phrases (« Le chef gobelin attaque ! »).
static func nom_avec_article(c: Combattant) -> String:
	if c.est_allie:
		return c.nom                                       # Le héros : son nom tout seul.
	return "Le " + c.nom.to_lower()


# La cible encaisse le résultat d'une attaque.
func _encaisser(c: Combattant, r: Dictionary, attaque: Attaque) -> void:
	var v: CombattantVisuel = visuels[c]
	if r["rate"]:                                          # Raté : la cible esquive d'un petit saut.
		Sons.jouer_effet("rate")                           # (le « whoosh » de l'esquive)
		_texte_flottant(v, "Raté !", Color(0.8, 0.8, 0.85), 12)
		var saut := create_tween()
		saut.tween_property(v, "position:y", v.place.y - 16, 0.12).set_ease(Tween.EASE_OUT)
		saut.tween_property(v, "position:y", v.place.y, 0.15).set_ease(Tween.EASE_IN)
		await _attendre(0.5)
		return
	Sons.jouer_effet("coup" if attaque.element == Elements.NEUTRE else "sort_" + attaque.element)   # Le coup (ou le sort de son élément)...
	if r["critique"]:                                      # ... et en plus, pour un critique,
		Sons.jouer_effet("coup_critique")                  # une entaille bien sonore.
	var perdus := c.perdre_pv(r["degats"])
	fiches[c].definir_pv(c.pv)                             # La barre va descendre en douceur.
	if perdus * 4 >= c.pv_max:                             # Un gros coup (un quart de la vie ou plus) : la fiche tremble.
		fiches[c].trembler()
	_eclat(v, Elements.COULEUR.get(attaque.element, Color.WHITE), 18 if r["multiplicateur"] > 1.0 else 10)   # Des éclats de la couleur de l'élément.
	v.clignoter(Color(3, 3, 3) if not r["critique"] else Color(3, 1.6, 1.2))   # Flash blanc (orangé si critique).
	v.reculer(20.0 if r["critique"] else 12.0)
	if v.anim == "attente":
		v.jouer("touche", false, 8.0)
	var couleur_chiffre := Color(1, 0.4, 0.3) if r["critique"] else Color.WHITE
	_texte_flottant(v, str(r["degats"]), couleur_chiffre, 18 if r["critique"] else 15)   # Le chiffre qui monte.
	var lignes := []                                       # Ce qu'on écrit en plus.
	if r["critique"]:
		_texte_flottant(v, "Critique !", Color(1, 0.8, 0.2), 12, 16)
		_secouer(7.0)
		lignes.append("Coup critique !")
	else:
		_secouer(3.0)
	var efficacite := Elements.texte_efficacite(r["multiplicateur"])
	if efficacite != "":                                   # « Super efficace ! » / « Pas très efficace... »
		var couleur_eff := Color(1, 0.6, 0.25) if r["multiplicateur"] > 1.0 else Color(0.65, 0.7, 0.85)
		_texte_flottant(v, efficacite, couleur_eff, 12, 30 if r["critique"] else 16)
		lignes.append(efficacite)
	if attaque.effet in EFFETS_CONTINUS and c.est_vivant() and not c.effets.has(attaque.effet) and randi_range(1, 100) <= attaque.chance_effet:
		c.effets[attaque.effet] = EFFETS_CONTINUS[attaque.effet][0]   # Empoisonné, ou en feu !
		lignes.append(EFFETS_CONTINUS[attaque.effet][1] % c.nom)
		_maj_fiche(c)
	if strategie and not c.est_allie:                      # À deux : la faiblesse découverte, et la garde.
		lignes.append_array(_toucher_la_garde(c, r, attaque))
	if not lignes.is_empty():
		await _dire(" ".join(lignes), 0.9)
	else:
		await _attendre(0.45)
	if not c.est_vivant():                                 # À terre !
		await _mettre_a_terre(c)


# Un ennemi touché : on retient l'élément essayé, et sa garde perd un bouclier (faiblesse, ou attaque qui brise la garde). Renvoie ce qu'il faut dire.
func _toucher_la_garde(c: Combattant, r: Dictionary, attaque: Attaque) -> Array:
	var lignes := []
	if attaque.element != Elements.NEUTRE and Bestiaire.noter(c.id, attaque.element) and r["multiplicateur"] > 1.0:
		lignes.append("Faiblesse découverte : %s !" % attaque.element)
	var retire := maxi(attaque.brise_garde, 1 if r["multiplicateur"] > 1.0 else 0)
	if retire > 0 and c.garde > 0 and c.est_vivant():
		c.garde = maxi(0, c.garde - retire)
		if c.garde == 0:                                   # Garde brisée : sonné, et son gros coup est annulé.
			c.sonne = true
			c.prepare = null
			_secouer(6.0)
			_maj_signe(c)
			lignes.append("Garde brisée !")
	_maj_garde(c)
	return lignes


# Un combattant tombe : animation de chute, il s'efface, sa fiche disparaît.
func _mettre_a_terre(c: Combattant) -> void:
	var v: CombattantVisuel = visuels[c]
	v.jouer("mort", false, 9.0)
	c.effets.clear()
	c.prepare = null
	if signes.has(c):                                      # (Plus de signe au-dessus de lui.)
		_maj_signe(c)
	if not c.est_allie:
		Sons.jouer_effet("ennemi_vaincu")                  # L'ennemi tombe.
		xp_gagnee += c.xp                                  # Son butin (donné à la fin, si on gagne) : XP...
		pieces_gagnees += DonneesMonstres.tirer_pieces(c.id, hasard_butin) if c.id != "" else c.pieces   # ... pièces (tirées au hasard)...
		var butin := DonneesMonstres.tirer_butin(c.id, hasard_butin)   # ... et objets (chacun sa chance).
		for objet in butin:
			objets_gagnes[objet] = int(objets_gagnes.get(objet, 0)) + int(butin[objet])
		var t := create_tween()
		t.tween_interval(0.5)
		t.tween_property(v, "modulate:a", 0.0, 0.5)        # Il s'efface...
		t.parallel().tween_property(fiches[c], "modulate:a", 0.0, 0.5)   # ... avec sa fiche.
	await _dire("%s est vaincu !" % c.nom if not c.est_allie else "%s est à terre..." % c.nom, 1.0)


# Fin du tour d'un combattant : le poison et les flammes lui retirent chacun 1/10 de sa vie.
func _effets_fin_de_tour(c: Combattant) -> void:
	for effet in EFFETS_CONTINUS:
		if c.est_vivant() and c.effets.has(effet):
			await _souffrir(c, effet)


# Un effet qui dure (poison, brûlure) : il perd des PV, et l'effet perd un tour.
func _souffrir(c: Combattant, effet: String) -> void:
	var infos: Array = EFFETS_CONTINUS[effet]
	var perte := 0 if (TerminalDev.invincible and c.est_allie) else maxi(1, c.pv_max / 10)   # Invincibilité : le poison ne retire pas de PV au héros.
	c.perdre_pv(perte)
	fiches[c].definir_pv(c.pv)
	visuels[c].clignoter(infos[3], 0.4)                   # Lueur violette (poison) ou orange (flammes).
	_texte_flottant(visuels[c], str(perte), infos[4], 14)
	c.effets[effet] -= 1
	if c.effets[effet] <= 0:
		c.effets.erase(effet)                              # L'effet s'en va.
	_maj_fiche(c)
	await _dire(infos[2] % c.nom, 0.9)
	if not c.est_vivant():
		await _mettre_a_terre(c)


# La fin du combat : victoire (XP et pièces), défaite (écran noir) ou fuite.
func _fin(r: String) -> String:
	resultat = r
	_vider_menu()
	match r:
		"victoire":
			Sons.jouer_effet("victoire")                   # Petite fanfare.
			if donner_gains:                               # Venu de la carte : le héros reçoit tout.
				donner_les_gains()
			_message("Victoire !")
			for c in allies:
				if c.est_vivant():
					visuels[c].jouer("attente", true, 4.0)
			_panneau_victoire()
			if not rapide:
				attend_continuer = true                    # On attend que le joueur appuie.
				await continuer
		"defaite":
			Sons.jouer_effet("defaite")                    # Petit air triste.
			if not rapide:
				var t := create_tween()
				t.tween_property(voile, "color", Color(0, 0, 0, 1), 0.8)
				await t.finished
			voile.color = Color(0, 0, 0, 1)
			texte_voile.text = "Vous vous réveillez..."
			await _attendre(1.6)
		"fuite":
			for c in allies:                               # Le héros se retourne et s'en va vers la gauche.
				var v: CombattantVisuel = visuels[c]
				v.scale.x = -absf(v.scale.x)
				v.jouer("marche", true, 16.0)
				create_tween().tween_property(v, "position:x", v.place.x - 240, 0.5)
			await _attendre(0.5)
	return r


# La victoire venue de la carte : le héros reçoit l'XP (et peut-être un niveau), les pièces et le butin.
func donner_les_gains() -> void:
	for c in allies:                                       # L'XP, la même pour chacun (Lysa aussi, 16/12)...
		progres.append(Progression.progres(_personne(c), xp_gagnee))
		if _personne(c) == "":                             # ... et les niveaux du héros (3 points chacun).
			niveaux_gagnes = progres[-1]["niveau"] - progres[-1]["niveau_avant"]
	EtatHeros.pieces += pieces_gagnees                     # Les pièces.
	for objet in objets_gagnes:                            # Le butin, dans le sac...
		var reste := Sac.ajouter(objet, int(objets_gagnes[objet]))
		if reste > 0:                                      # ... sac plein : ce qui ne rentre pas est noté.
			objets_perdus[objet] = reste
	if niveaux_gagnes > 0:
		Sons.jouer_effet("niveau_superieur")               # La fanfare du niveau.


# La personne de l'équipe derrière ce combattant : "Lysa", ou "" pour le héros.
static func _personne(c: Combattant) -> String:
	return c.nom if DonneesCompagnons.FICHES.has(c.nom) else ""


# LA FENÊTRE DE VICTOIRE (fenetre_victoire.gd) : une fiche par personnage, et le butin dessous.
func _panneau_victoire() -> void:
	var gains := progres                                   # Les progrès de chacun...
	if gains.is_empty():                                   # ... ou, sans gains (combat d'essai), leur état d'aujourd'hui.
		gains = allies.map(func(c): return Progression.progres(_personne(c), 0))
	var f := FenetreVictoire.creer(gains, xp_gagnee, pieces_gagnees, objets_gagnes, objets_perdus)
	_victoire = f
	bandeau.dire("")                                       # La fenêtre dit déjà « Victoire ! » : le texte du bas dépassait dessous sur un grand écran.
	interface.add_child(f)
	f.reset_size()
	f.position = ((_taille_ecran() - f.size) / 2.0).floor()   # Au milieu de l'écran.


# ===========================================================================
# 6. LE MENU DU JOUEUR (clavier, manette, souris)
# ===========================================================================

# Attend que le joueur choisisse l'action de son combattant.
func _choisir_action(c: Combattant) -> Dictionary:
	if choix_auto.is_valid():                              # Tests : l'action est choisie par une fonction.
		return choix_auto.call(self, c)
	_menu_principal(c)
	var action: Dictionary = await action_choisie
	_vider_menu()
	return action


# Le 1er menu : les TYPES d'action en losange. Les attaques du type choisi se voient déjà au milieu.
func _menu_principal(c: Combattant) -> void:
	_message("Que doit faire %s ?" % c.nom)
	_vider_menu()
	combattant_menu = c
	type_ouvert = ""
	fuite_demandee = false
	retour_menu = Callable()                               # (A ne fait rien ici : on est déjà au début.)
	boutons = _cases_des_types(c)
	bandeau.touches.text = "E : ouvrir · Tab : objets%s" % ("\nÉchap : fuir" if _peut_fuir() else "")
	_focus(TYPE_PAR_DEFAUT)


# Les 4 cases du losange. Un clic sur un type l'ouvre (même si un autre est déjà ouvert).
func _cases_des_types(c: Combattant) -> Array[Button]:
	var liste: Array[Button] = []
	for i in TYPES.size():
		var t: Array = TYPES[i]
		var n := entrees_du_type(c, t[0]).size()           # Combien d'attaques dans ce type...
		var b := bandeau.case_type(i, CASES_LOSANGE[i][0], t[0], t[1])
		b.disabled = n == 0                                # ... aucune : la case est grisée.
		b.set_meta("aide", t[2] if n > 0 else "Rien ici pour l'instant.")
		_brancher(b, _ouvrir_type.bind(c, t[0]))
		liste.append(b)
	return liste


# Ce que contient un type, pour ce combattant : des entrées {nom, puissance, cout, aide, quoi, actif, couleur} (4 au plus).
func entrees_du_type(c: Combattant, type: String) -> Array:
	var liste := []
	match type:
		"Arme", "Sorts", "Spéciale":                       # Arme = attaques gratuites ; Sorts = celles qui coûtent des PM ; Spéciale à part.
			for a in c.attaques:
				if type != ("Spéciale" if a.speciale else ("Sorts" if a.cout_pm > 0 else "Arme")):
					continue
				var puissance := a.puissance + (c.force if a.element == Elements.NEUTRE else c.esprit)   # La même contre tous : la liste ne dévoile pas les faiblesses.
				liste.append({"nom": a.nom, "puissance": "Puiss. %d" % puissance, "cout": "%d PM" % a.cout_pm,
					"aide": "%s\nPuiss. %d · Précision %d %%" % [a.description, puissance, a.precision],
					"quoi": _choisir_cible.bind(c, a), "actif": c.peut_lancer(a), "couleur": Elements.COULEUR.get(a.element, Color.WHITE)})
		"Défense":
			liste.append({"nom": "Se protéger", "puissance": "", "cout": "0 PM", "aide": "Dégâts reçus divisés par 2 jusqu'à ton prochain tour.",
				"quoi": func(): action_choisie.emit({"type": "defendre"}), "actif": true, "couleur": Color.WHITE})
	return liste.slice(0, LIGNES_LISTE)


# Ceux qui peuvent recevoir cet objet : à terre pour la potion de relève, debout pour les autres.
func _allies_pour(objet: String) -> Array[Combattant]:
	return allies.filter(func(a): return a.est_vivant() == (objet != RELEVE))


# Les dégâts à attendre (sans critique ni hasard) sur la cible visée.
func degats_prevus(c: Combattant, a: Attaque, sur: Combattant) -> int:
	return calculer_degats(c, sur, a, {"precision": -100, "critique": 1000, "variation": 1.0})["degats"]


# Les 4 cases du milieu : les attaques d'un type (les places libres sont grisées).
func _cases_des_attaques(c: Combattant, type: String) -> Array[Button]:
	bandeau.vider_cases("attaque")
	type_montre = type
	var liste: Array[Button] = []
	var entrees := entrees_du_type(c, type)
	for i in LIGNES_LISTE:
		var e: Dictionary = entrees[i] if i < entrees.size() else {"nom": "(vide)", "puissance": "", "cout": "",
			"aide": "Case libre : une attaque apprise plus tard viendra ici.", "quoi": Callable(), "actif": false, "couleur": Color.WHITE}
		var b := bandeau.case_attaque(i, e["nom"], e["puissance"], e["cout"], e["couleur"])
		b.disabled = not e["actif"]                        # Vide, ou pas assez de PM : grisée.
		b.set_meta("aide", e["aide"])
		_brancher(b, e["quoi"], i)
		bandeau.styliser(b, false)
		liste.append(b)
	return liste


# E (ou clic) sur un type : on passe au choix de l'attaque.
func _ouvrir_type(c: Combattant, type: String) -> void:
	_menu_attaques(c, type)


# Le 2e menu : les attaques du type ouvert, au milieu (A = retour aux types).
func _menu_attaques(c: Combattant, type := "Arme") -> void:
	_message("%s : quelle attaque ?" % type)
	_vider_menu()
	combattant_menu = c
	type_ouvert = type
	fuite_demandee = false
	retour_menu = _menu_principal.bind(c)                  # A : retour aux types.
	for b in _cases_des_types(c):                          # Le losange reste visible : le type ouvert allumé, les autres éteints.
		bandeau.styliser(b, b.text == type)
		b.modulate.a = 1.0 if b.text == type else 0.5
	boutons = _cases_des_attaques(c, type)
	bandeau.touches.text = "Z S : choisir · E : attaquer · A : retour\nTab : objets%s" % (" · Échap : fuir" if _peut_fuir() else "")
	_focus(0)


# Tab : ouvre les OBJETS (#42, #44, #48) ; Tab encore (ou A) : les referme et revient où on était.
#   À gauche les potions (grisées quand il n'y en a plus), au milieu celui qui la reçoit, à droite les détails.
func _objets() -> void:
	if type_ouvert == "Objets":                            # Déjà ouverts : on referme.
		Sons.jouer_effet("menu_retour")
		retour_menu.call()
		return
	var c := combattant_menu
	var retour := _menu_principal.bind(c) if type_ouvert == "" else _menu_attaques.bind(c, type_ouvert)   # (Le losange, ou la liste d'attaques.)
	_vider_menu()
	type_ouvert = "Objets"
	fuite_demandee = false
	retour_menu = retour
	for id in ([POTION] if allies.size() == 1 else [POTION, RELEVE]):   # (Seul, personne à relever.)
		var reste: int = releves if id == RELEVE else potions
		var b := bandeau.case_objet(boutons.size(), CatalogueObjets.nom(id), CatalogueObjets.icone(id), reste)
		b.disabled = reste <= 0 or _allies_pour(id).is_empty()
		b.set_meta("objet", id)
		b.set_meta("aide", CatalogueObjets.fiche(id)["description"] if reste > 0 else "Tu n'en as plus.")
		_brancher(b, _utiliser_objet.bind(id), boutons.size())
		boutons.append(b)
	_focus(0)


# L'objet choisi : qui peut le recevoir ? (Celui qui joue d'abord ; on garde la même personne d'un objet à l'autre si possible.)
func _choisir_receveur() -> void:
	var avant: Combattant = cibles[cible] if cible < cibles.size() else combattant_menu
	cibles = _allies_pour(boutons[choix].get_meta("objet"))
	cible = maxi(0, cibles.find(avant))
	_montrer_receveur()


# Au milieu : le nom de celui qui reçoit l'objet, sa vie avec ce qu'il gagne, ses PM. Sa fiche s'allume, avec la flèche au-dessus de lui.
func _montrer_receveur() -> void:
	_arreter_visee()                                       # (La flèche et la fiche d'avant s'éteignent.)
	bandeau.vider_cases("receveur")
	var b := boutons[choix]
	bandeau.touches.text = "A ou Tab : retour" if b.disabled else "Z S : choisir · E : utiliser\nA ou Tab : retour"
	if cibles.is_empty():                                  # La potion de relève, quand tout le monde est debout.
		bandeau.montrer_receveur("Personne à relever", "")
		return
	var c := cibles[cible]
	var gain := 0 if b.disabled else mini(PV_RELEVE if b.get_meta("objet") == RELEVE else SOIN_POTION, c.pv_max - c.pv)
	bandeau.montrer_receveur(c.nom, "Q D : changer" if cibles.size() > 1 else "", c, gain)
	if allies.size() > 1:                                  # (Seul, pas besoin de montrer qui c'est.)
		fiches[c].choisir(true)
		_poser_curseur(c)


# E : celui qui joue utilise l'objet, pour la personne montrée au milieu.
func _utiliser_objet(id: String) -> void:
	action_choisie.emit({"type": "objet", "objet": id, "cible": cibles[cible]})


# Vrai si ce combat permet la fuite (pas contre un chef).
func _peut_fuir() -> bool:
	return options.get("fuite_possible", true)


# Échap : fuir. Un 1er appui demande, le 2e fuit (pour ne pas fuir par erreur).
func _demander_fuite() -> void:
	if not _peut_fuir():                                   # Un chef : on le dit tout de suite, sans perdre le tour.
		Sons.jouer_effet("menu_retour")
		bandeau.montrer_detail("Fuir ?", "Impossible de fuir ce combat.")
		return
	if fuite_demandee:
		fuite_demandee = false
		action_choisie.emit({"type": "fuir"})
		return
	fuite_demandee = true
	bandeau.montrer_detail("Fuir ?", "%d %% de chances. Échap encore : fuir. Une autre touche : rester." % chance_de_fuite(allies, ennemis))


# Après le choix de l'attaque : choisir la cible (s'il y a plusieurs ennemis debout).
func _choisir_cible(c: Combattant, a: Attaque) -> void:
	var vivants: Array[Combattant] = []
	for e in ennemis:
		if e.est_vivant():
			vivants.append(e)
	if vivants.size() == 1 or a.a_tous:                    # Un seul ennemi, ou tous à la fois : pas besoin de viser.
		action_choisie.emit({"type": "attaque", "attaque": a, "cible": vivants[0]})
		return
	action_en_attente = {"type": "attaque", "attaque": a}
	cibles = vivants
	cibles.sort_custom(func(x, y): return visuels[x].place.x < visuels[y].place.x)   # De gauche à droite, comme à l'écran.
	deja_visees.clear()
	_commencer_visee(c)


# On choisit parmi « cibles » ; A revient à la liste d'où l'on vient.
func _commencer_visee(c: Combattant) -> void:
	cible = 0
	var type := type_ouvert
	_vider_menu()
	retour_menu = _menu_attaques.bind(c, type)             # A : retour aux attaques du même type.
	visee = true
	_afficher_visee()


# Montre clairement la cible visée : la flèche au-dessus, les autres assombris (repris de l'ancienne version).
func _afficher_visee() -> void:
	var visee_c: Combattant = cibles[cible]
	for e in cibles:
		var retenue: bool = e == visee_c or e in deja_visees   # (Une cible déjà choisie reste claire elle aussi.)
		visuels[e].self_modulate = Color.WHITE if retenue or not visee else Color(0.5, 0.5, 0.55)
		fiches[e].choisir(retenue)                         # Sa fiche s'allume aussi.
	var a: Attaque = action_en_attente["attaque"]
	var mult := Elements.multiplicateur(a.element, visee_c.element)
	var prevus := degats_prevus(combattant_menu, a, visee_c)
	if strategie and mult != 1.0 and not Bestiaire.connait(visee_c.id, a.element):   # Pas encore essayé : on ne dévoile rien.
		prevus = maxi(1, roundi(prevus / mult))
		mult = 1.0
	var indice := "   (%s)" % Elements.texte_efficacite(mult) if mult != 1.0 else ""
	var combien := _cibles_a_choisir(a)
	var rang := " (cible %d sur %d)" % [deja_visees.size() + 1, combien] if combien > 1 else ""
	_message("%s%s sur %s : environ %d dégâts%s" % [a.nom, rang, visee_c.nom, prevus, indice])
	var derniere := deja_visees.size() + 1 >= combien      # Vrai : E fait partir l'attaque.
	bandeau.dire(bandeau.message.text, "◀ ▶ : changer de cible · E ou clic : %s · A : %s" % ["frapper" if derniere else "choisir", "retour" if deja_visees.is_empty() else "cible d'avant"])
	_poser_curseur(visee_c)


# Combien de cibles choisir pour cette attaque (jamais plus que d'ennemis debout).
func _cibles_a_choisir(a: Attaque) -> int:
	return mini(a.cibles, deja_visees.size() + cibles.size())


# La flèche ▼ au-dessus d'un combattant.
func _poser_curseur(visee_c: Combattant) -> void:
	var v: CombattantVisuel = visuels[visee_c]
	curseur.visible = true
	curseur.position = v.place + Vector2(-6, -v.hauteur() - 24)   # Juste au-dessus de sa tête...
	var signe: Control = signes.get(visee_c)
	if signe and signe.visible and signe.position.y < v.place.y - v.hauteur() - 4:
		curseur.position.y -= signe.size.y + 2             # ... et au-dessus de son signe, s'il en a un là.


# Fin de la visée : tout le monde reprend ses couleurs.
func _arreter_visee() -> void:
	visee = false
	curseur.visible = false
	for e in allies + ennemis:
		visuels[e].self_modulate = Color.WHITE
		fiches[e].choisir(false)


# Relie une case à la souris. "quoi" : ce qui se passe quand on la valide ; "rang" : sa place dans la liste des attaques (-1 = un type).
func _brancher(b: Button, quoi: Callable, rang := -1) -> void:
	b.set_meta("quoi", quoi)
	b.mouse_entered.connect(func():                        # Survol : elle devient le choix (si c'est son menu).
		if b in boutons:
			_focus(boutons.find(b)))
	b.pressed.connect(func():                              # Clic :
		if b in boutons:
			_focus(boutons.find(b))
		elif rang < 0:                                     # ... un autre type pendant le choix de l'attaque : on l'ouvre ;
			quoi.call()
			return
		else:                                              # ... une attaque pendant le choix du type : on ouvre, puis on la prend.
			_ouvrir_type(combattant_menu, type_montre)
			_focus(rang)
		_valider_case())


# Met le choix sur une case, et montre ses détails. Sur un type : ses attaques s'affichent au milieu.
func _focus(i: int) -> void:
	if boutons.is_empty():
		return
	choix = clampi(i, 0, boutons.size() - 1)
	for k in boutons.size():
		bandeau.styliser(boutons[k], k == choix)
	if type_ouvert == "" and type_montre != boutons[choix].text:
		_cases_des_attaques(combattant_menu, boutons[choix].text)
	if type_ouvert == "Objets":                            # Un objet : qui le reçoit, au milieu.
		_choisir_receveur()
	bandeau.montrer_detail(boutons[choix].text, boutons[choix].get_meta("aide", ""))


# E (ou clic) : on valide la case choisie, si elle n'est pas grisée.
func _valider_case() -> void:
	if boutons.is_empty() or boutons[choix].disabled:
		Sons.jouer_effet("menu_retour")                    # (petit son « non »)
		return
	var quoi: Callable = boutons[choix].get_meta("quoi")
	if quoi.is_valid():
		Sons.jouer_effet("menu_valider")
		quoi.call()


# Enlève toutes les cases (le message du combat reprend la place).
func _vider_menu() -> void:
	if type_ouvert == "Objets":                            # Les objets se ferment : plus de flèche ni de fiche allumée.
		_arreter_visee()
	boutons = []
	type_montre = ""
	if bandeau:
		bandeau.vider()


# Les touches et la souris. On passe AVANT l'interface de Godot (_input) pour que « Entrée » ne valide pas deux fois.
func _input(event: InputEvent) -> void:
	if attend_continuer:                                   # Écran de victoire : un appui pour continuer.
		var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if event.is_action_pressed("interagir") or clic:
			attend_continuer = false
			get_viewport().set_input_as_handled()
			continuer.emit()
		return
	if visee:
		_touches_visee(event)
		return
	if type_ouvert == "Objets" and not boutons.is_empty() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var sous := _ennemi_sous(event.position)           # Objets ouverts : un clic sur le héros ou Lysa choisit qui reçoit la potion.
		if sous >= 0:
			cible = sous
			_montrer_receveur()
		return
	if boutons.is_empty() or event is InputEventMouse:     # (La souris est gérée par les cases elles-mêmes.)
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion) or not event.is_pressed():
		return
	if event.is_action_pressed("menu"):                    # Échap : fuir (2 appuis).
		get_viewport().set_input_as_handled()
		_demander_fuite()
		return
	if fuite_demandee:                                     # Une autre touche après le 1er Échap : on reste.
		fuite_demandee = false
		_focus(choix)
	if type_ouvert != "":                                  # Dans la liste (Z / S, flèches ou manette) : monter, descendre (seul A revient, #45).
		var pas := int(event.is_action_pressed("bas")) - int(event.is_action_pressed("haut"))
		if pas != 0:
			get_viewport().set_input_as_handled()
			Sons.jouer_effet("menu_deplacer")
			_focus(posmod(choix + pas, boutons.size()))
			return
		var cote := int(event.is_action_pressed("droite")) - int(event.is_action_pressed("gauche"))
		if type_ouvert == "Objets" and cote != 0:          # Objets : Q et D changent celui qui reçoit la potion.
			get_viewport().set_input_as_handled()
			if cibles.size() > 1:
				Sons.jouer_effet("menu_deplacer")
				cible = posmod(cible + cote, cibles.size())
				_montrer_receveur()
			return
	for i in CASES_LOSANGE.size():                         # Dans le losange : Z, Q, S, D choisissent directement une case.
		if type_ouvert == "" and event.is_action_pressed(CASES_LOSANGE[i][1]) and i < boutons.size():
			get_viewport().set_input_as_handled()
			if i != choix:
				Sons.jouer_effet("menu_deplacer")
			_focus(i)
			return
	if event.is_action_pressed("interagir"):               # E : valider.
		get_viewport().set_input_as_handled()
		_valider_case()
	elif event.is_action_pressed("grand_menu") or event.is_action_pressed("sac"):   # Tab (ou I) : les objets.
		get_viewport().set_input_as_handled()
		_objets()
	elif _retour_appuye(event):                            # A : retour aux types.
		get_viewport().set_input_as_handled()
		if retour_menu.is_valid():
			Sons.jouer_effet("menu_retour")
			retour_menu.call()


# Les touches et la souris pendant le choix de la cible.
func _touches_visee(event: InputEvent) -> void:
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		var sous := _ennemi_sous(event.position)           # L'ennemi sous la souris devient la cible...
		if sous >= 0 and sous != cible:
			cible = sous
			_afficher_visee()
		if event is InputEventMouseButton and sous >= 0:   # ... et un clic dessus le frappe.
			_valider_visee()
		return
	if event.is_action_pressed("gauche") or event.is_action_pressed("haut"):
		cible = (cible + cibles.size() - 1) % cibles.size()
		_afficher_visee()
	elif event.is_action_pressed("droite") or event.is_action_pressed("bas"):
		cible = (cible + 1) % cibles.size()
		_afficher_visee()
	elif event.is_action_pressed("interagir"):
		_valider_visee()
	elif _retour_appuye(event):
		if deja_visees.is_empty():
			_arreter_visee()
			retour_menu.call()
		else:                                              # Une cible déjà choisie : on revient dessus.
			var derniere: Combattant = deja_visees.pop_back()
			cibles.append(derniere)
			cibles.sort_custom(func(x, y): return visuels[x].place.x < visuels[y].place.x)
			cible = cibles.find(derniere)
			_afficher_visee()
	else:
		return
	get_viewport().set_input_as_handled()


# Vrai pour la touche « retour » : A (choix du 08/12), Retour arrière ou bouton B (« annuler »), ou Échap pendant la visée.
func _retour_appuye(event: InputEvent) -> bool:
	return event.is_action_pressed("retour") or event.is_action_pressed("annuler") or (visee and event.is_action_pressed("menu"))


# La cible est choisie : l'attaque part.
func _valider_visee() -> void:
	var visee_c: Combattant = cibles[cible]
	var combien := _cibles_a_choisir(action_en_attente["attaque"])
	deja_visees.append(visee_c)
	if deja_visees.size() < combien:                       # Il en manque : on choisit la suivante, parmi les autres.
		cibles.erase(visee_c)
		cible = mini(cible, cibles.size() - 1)
		_afficher_visee()
		return
	_arreter_visee()
	var action := action_en_attente.duplicate()
	action["cible"] = deja_visees[0]
	action["cibles"] = deja_visees.duplicate()             # (Toutes, dans l'ordre choisi.)
	deja_visees.clear()
	action_choisie.emit(action)


# L'index (dans "cibles") du combattant sous ce point de l'écran, ou -1.
func _ennemi_sous(point: Vector2) -> int:
	var p := point                                         # (Les événements arrivent déjà en pixels du jeu, 640 × 360.)
	for i in cibles.size():
		var v: CombattantVisuel = visuels[cibles[i]]
		var zone := Rect2(v.place.x - 30, v.place.y - v.hauteur() - 4, 60, v.hauteur() + 16)   # Le rectangle de son dessin.
		if zone.has_point(p):
			return i
	return -1


# ===========================================================================
# 7. PETITS EFFETS
# ===========================================================================

# Écrit un message dans le panneau du bas.
func _message(texte: String) -> void:
	bandeau.dire(texte)
	journal.append(texte)                                  # (On garde la liste des messages : les tests la relisent.)


# Écrit un message et attend un moment pour qu'on puisse le lire.
func _dire(texte: String, duree: float) -> void:
	_message(texte)
	await _attendre(duree)


# Attend un moment (rien du tout en mode rapide, pour les tests).
func _attendre(duree: float) -> void:
	if rapide or duree <= 0.0:
		return
	await get_tree().create_timer(duree).timeout


# Un texte qui MONTE au-dessus d'un combattant puis s'efface (chiffre de dégâts, « Critique ! »...).
func _texte_flottant(v: CombattantVisuel, texte: String, couleur: Color, taille: int, decalage := 0.0) -> void:
	var e := _etiquette(texte, taille, couleur)
	e.size = Vector2(120, 20)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.position = v.place + Vector2(-60, -v.hauteur() * 0.7 - 10 + decalage)   # À mi-corps (pas sur sa fiche).
	e.z_index = 10
	interface.add_child(e)
	var t := create_tween()
	t.tween_property(e, "position:y", e.position.y - 22, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(e, "modulate:a", 0.0, 0.4).set_delay(0.6)
	t.tween_callback(e.queue_free)


# Des éclats colorés qui jaillissent de la cible (la couleur de l'élément de l'attaque : orange pour le Feu...).
func _eclat(v: CombattantVisuel, couleur: Color, nombre: int) -> void:
	var centre := v.place + Vector2(0, -v.hauteur() * 0.5)  # Le milieu de son corps.
	for k in nombre:
		var point := ColorRect.new()                       # Un petit carré...
		point.size = Vector2(3, 3)
		point.color = couleur
		point.position = centre
		point.mouse_filter = Control.MOUSE_FILTER_IGNORE
		interface.add_child(point)
		var direction := Vector2.from_angle(randf() * TAU) * randf_range(14.0, 34.0)   # ... lancé dans une direction au hasard...
		var t := create_tween()
		t.tween_property(point, "position", centre + direction, 0.35).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(point, "modulate:a", 0.0, 0.35).set_delay(0.15)   # ... qui s'efface.
		t.tween_callback(point.queue_free)


# Fait trembler tout le décor.
func _secouer(force: float) -> void:
	var t := create_tween()
	for k in 4:
		t.tween_property(plateau, "position", Vector2(randf_range(-force, force), randf_range(-force, force) * 0.5), 0.035)
	t.tween_property(plateau, "position", Vector2.ZERO, 0.05)


# Met à jour les icônes d'effets d'un combattant (poison, défense).
func _maj_fiche(c: Combattant) -> void:
	fiches[c].maj_effets(c.effets, c.en_defense)
