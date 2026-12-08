# monstre_carte.gd : un MONSTRE VISIBLE SUR LA CARTE (décision du 2026-12-06 : on voit les monstres, comme Chrono Trigger
# ou Dragon Quest XI ; et des rencontres au hasard dans les hautes herbes, voir hautes_herbes.gd).
#
# CE QU'IL FAIT :
#   - ERRER : il se promène lentement dans sa zone (quelques cases autour de sa place), avec des pauses.
#   - VOIR : il voit le héros dans un CÔNE devant lui (5 cases, environ 120°), si rien ne cache la vue
#            (arbre, maison, mur). Il ENTEND aussi le héros qui court tout près (2 cases) : il se retourne.
#   - POURSUIVRE : « ! » au-dessus de lui, il court vers le héros (moins vite que le héros qui court :
#            on peut lui échapper en courant).
#   - ABANDONNER : si le héros est loin (9 cases) ou si lui-même s'éloigne trop de sa place (12 cases) : « ? »,
#            il rentre chez lui.
#   - CONTACT = COMBAT (écran séparé, EcranCombat.lancer) :
#       · le héros le touche PAR DERRIÈRE, ou l'attaque (E) AVANT D'ÊTRE VU → AVANTAGE : le héros joue seul au 1er tour ;
#       · le monstre surprend le héros PAR DERRIÈRE → DÉSAVANTAGE : les monstres jouent seuls au 1er tour ;
#       · sinon, combat normal.
#   - APRÈS : victoire → il disparaît, et revient 6 heures de jeu plus tard (le lendemain matin si l'on dort) ;
#             fuite → il reste étourdi quelques secondes ; défaite → le héros se réveille au point de retour.

class_name MonstreCarte  # Utilisable partout sous le nom « MonstreCarte ».
extends Personnage       # Une case, un regard, des pas fluides (comme les villageois).

const PORTEE_VUE := 5.0              # Il voit jusqu'à 5 cases devant lui...
const COSINUS_VUE := 0.5             # ... dans un cône d'environ 120° (cosinus de 60°).
const PORTEE_OUIE := 2.0             # Il entend le héros qui court à 2 cases ou moins.
const PORTEE_ABANDON := 9.0          # Le héros à plus de 9 cases : il abandonne.
const LAISSE := 12.0                 # Il ne s'éloigne jamais à plus de 12 cases de sa place.
const RAYON_ERRANCE := 3             # Sans zone donnée : il erre à 3 cases au plus de sa place.
const VITESSE_ERRANCE := 44.0        # Pixels par seconde quand il se promène (plus lent qu'un villageois).
const HEURES_REAPPARITION := 6.0     # Il revient 6 heures de jeu après sa défaite.
const SECONDES_ETOURDI := 4.0        # Après une fuite : il ne poursuit plus pendant 4 secondes.


@export var groupe: Array = ["slime"]    # Les ennemis du combat (identifiants de DonneesMonstres), 3 au plus.
@export var zone_errance := Rect2i()     # Les cases où il se promène (vide = autour de sa place).

var etat := "errer"                  # "errer", "poursuivre", "retour", "etourdi", "combat" ou "vaincu".
var maison := Vector2i.ZERO          # Sa place de départ (il y revient).
var image: ApparenceMonstre          # Son dessin.
var cle := ""                        # Son nom unique dans le jeu (pour se souvenir qu'il a été battu).
var hasard := RandomNumberGenerator.new()   # Son hasard (les tests peuvent le fixer).
var auto := true                     # Faux (tests) : il ne lance pas le combat tout seul, il le signale seulement.
var dernier_contact := ""            # Tests : le dernier contact vu ("avantage", "desavantage", "normal").
var _attente := 1.0                  # Secondes avant son prochain pas (en se promenant).
var _etourdi := 0.0                  # Secondes d'étourdissement restantes.
var pv_max := 20                     # Points de vie maximum du monstre (ou du groupe) sur la carte.
var pv := 20                         # Points de vie actuels sur la carte.
var pv_groupe: Array[int] = []       # PV restants de chaque monstre du groupe (gardés après une fuite).
var barre_vie: BarreVieCarte = null  # Petite barre au-dessus de la tête (visible seulement si blessé).
var _direction_barre := ""           # Dernière direction utilisée pour placer la barre au-dessus de la tête.


# Au démarrage : son dessin, sa place, et s'il a été battu il y a peu, il reste caché.
func _ready() -> void:
	dossier_apparence = ""                                 # (Pas de calques de villageois : on dessine le monstre.)
	super()                                                # Case, occupation, apparence vide (personnage.gd).
	add_to_group("monstres_carte")                         # (Pour les tests et les captures.)
	maison = case                                          # Sa place de départ.
	vitesse = VITESSE_ERRANCE                              # Il se promène lentement.
	var f := DonneesMonstres.fiche(groupe[0])              # La fiche du premier monstre du groupe (son dessin).
	image = ApparenceMonstre.new()                         # Son dessin...
	image.preparer(f.get("dessin", "slime"), DonneesMonstres.DIRECTIONS.get(regard, "bas"))
	image.scale = Vector2.ONE * float(f.get("taille", 1.0))   # ... à sa taille...
	image.position = Vector2(0, Ombres.PIED_PERSO)         # ... les pieds en bas de la case (comme les villageois), pas au milieu.
	image.self_modulate = f.get("teinte", Color.WHITE)     # ... avec sa teinte.
	add_child(image)
	_reinitialiser_pv()                                    # Initialise les PV du groupe depuis leurs fiches.
	barre_vie = BarreVieCarte.new()                        # Crée la petite barre de vie sur la carte.
	barre_vie.name = "BarreVieCarte"                       # Nom du nœud pour le retrouver facilement.
	barre_vie.position = Vector2(0.0, _hauteur_barre())    # Place la barre juste au-dessus de la tête.
	_direction_barre = image.direction                     # Retient la direction mesurée pour éviter les recalculs inutiles.
	add_child(barre_vie)                                   # Accroche la barre au monstre.
	barre_vie.definir(pv, pv_max)                          # Cachée tant que le monstre est en pleine forme.
	cle = Sac.cle_carte(zone) + "/" + str(name)            # Son nom unique : « lisiere/Slime1 ».
	hasard.randomize()                                     # Un hasard différent pour chacun.
	_attente = hasard.randf_range(0.5, 2.0)                # (Ils ne partent pas tous en même temps.)
	if est_encore_vaincu():                                # Battu il y a moins de 6 heures : caché.
		_cacher()


# L'heure absolue du jeu, en heures depuis le début (jour 1 à 0 h = 24).
static func heure_absolue() -> float:
	return Horloge.jour * 24.0 + Horloge.heure


# Vrai s'il a été battu il y a moins de 6 heures de jeu.
func est_encore_vaincu() -> bool:
	if not Progression.monstres_vaincus.has(cle):                               # Jamais battu (ou revenu) :
		return false
	if heure_absolue() - float(Progression.monstres_vaincus[cle]) >= HEURES_REAPPARITION:   # Le temps est passé :
		Progression.monstres_vaincus.erase(cle)                                 #   on l'oublie, il revient.
		return false
	return true


# ------------------------------------------------------------------ CHAQUE IMAGE

func _process(delta: float) -> void:
	super(delta)                                           # D'abord le pas en cours (personnage.gd).
	_maj_dessin()                                          # Son dessin suit sa direction et sa marche.
	_maj_barre_vie()                                       # Met à jour la barre de vie si les PV ou la direction ont changé.
	if etat == "vaincu":                                   # Caché : il attend son retour.
		if not est_encore_vaincu():
			_revenir()
		return
	if etat == "combat" or _monde_bloque():                # Combat, dialogue, passage : il ne fait rien.
		return
	if etat == "etourdi":                                  # Étourdi après une fuite :
		_etourdi -= delta
		if _etourdi <= 0.0:
			etat = "retour"                                #   il rentre chez lui.
		return
	var h := _heros()                                      # Le héros, s'il est sur cette carte.
	if h:
		_regarder_le_heros(h)                              # Le voit-il ? L'a-t-il perdu ?
		if _verifier_contact(h):                           # Contact : combat !
			return
	if not en_mouvement:                                   # Entre deux pas : que faire ?
		_attente -= delta
		if _attente <= 0.0 or etat != "errer":
			_decider()


# Juste à la fin d'un pas : il continue tout de suite s'il poursuit ou rentre (pas d'arrêt entre deux cases).
func _continuer() -> bool:
	if etat in ["poursuivre", "retour"] and not _monde_bloque():
		return _decider()
	return false


# Choisit son prochain pas selon son état. Renvoie vrai si un pas commence.
func _decider() -> bool:
	match etat:
		"poursuivre":
			var h := _heros()
			if h == null:                                  # Le héros est parti : il rentre.
				etat = "retour"
				return false
			vitesse = vitesse_poursuite()                  # Il court !
			return _pas_vers(h.case)
		"retour":
			vitesse = VITESSE_ERRANCE
			if case == maison:                             # Arrivé chez lui : il se promène de nouveau.
				etat = "errer"
				return false
			if not _pas_vers(maison):                      # Bloqué en rentrant : il attend un peu et réessaie.
				_attente = 0.6
			return en_mouvement
		_:
			vitesse = VITESSE_ERRANCE
			_attente = hasard.randf_range(1.2, 3.0)        # Une pause avant le pas d'après.
			var directions := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
			var d: Vector2i = directions[hasard.randi_range(0, 3)]   # Une direction au hasard...
			if hasard.randf() < 0.3:                       # ... parfois il regarde seulement ailleurs.
				regard = d
				return false
			if not dans_sa_zone(case + d):                 # Jamais hors de sa zone.
				regard = d
				return false
			return tenter_pas(d)


# La vitesse quand il poursuit : selon sa vitesse de combat (slime ~ 92, loup ~ 116, chauve-souris ~ 124 pixels/s).
# Le héros marche à 120 et court à 200 : en courant, on lui échappe toujours.
func vitesse_poursuite() -> float:
	var v: int = int(DonneesMonstres.fiche(groupe[0]).get("vitesse", 5))   # Sa vitesse de combat...
	return minf(80.0 + v * 4.0, 150.0)                    # ... donne sa vitesse de course.


# Vrai si cette case est dans sa zone de promenade.
func dans_sa_zone(c: Vector2i) -> bool:
	if zone_errance.size != Vector2i.ZERO:                 # Une zone donnée :
		return zone_errance.has_point(c)
	return absi(c.x - maison.x) <= RAYON_ERRANCE and absi(c.y - maison.y) <= RAYON_ERRANCE   # Sinon : autour de sa place.


# Un pas vers une case : d'abord sur l'axe le plus long, sinon sur l'autre. Renvoie vrai si un pas commence.
func _pas_vers(but: Vector2i) -> bool:
	var ecart := but - case
	if ecart == Vector2i.ZERO:
		return false
	var principal := Vector2i(signi(ecart.x), 0) if absi(ecart.x) >= absi(ecart.y) else Vector2i(0, signi(ecart.y))
	var second := Vector2i(0, signi(ecart.y)) if principal.x != 0 else Vector2i(signi(ecart.x), 0)
	for d in [principal, second]:                          # L'axe le plus long d'abord...
		if d != Vector2i.ZERO and case + d != but and zone.est_libre(case + d, self):
			return tenter_pas(d)
	regard = principal                                     # (Collé à sa cible, ou bloqué : il la regarde.)
	return false


# ------------------------------------------------------------------ VOIR ET ENTENDRE

# Vrai si, depuis la case "depuis" en regardant vers "direction", on voit la case "cible" (cône + rien qui cache la vue).
static func voit(z: Zone, depuis: Vector2i, direction: Vector2i, cible: Vector2i) -> bool:
	var ecart := Vector2(cible - depuis)                   # Le vecteur vers la cible.
	var distance := ecart.length()
	if distance == 0.0 or distance > PORTEE_VUE:           # Trop loin (ou sur lui) : non.
		return false
	if ecart.normalized().dot(Vector2(direction)) < COSINUS_VUE:   # Hors du cône (sur le côté ou derrière) : non.
		return false
	return vue_degagee(z, depuis, cible)                   # Dans le cône : si rien ne cache la vue.


# Vrai si rien ne cache la vue entre deux cases (on regarde les cases sur la ligne qui les relie).
static func vue_degagee(z: Zone, depuis: Vector2i, cible: Vector2i) -> bool:
	if z == null:
		return true
	var pas := int(ceil(Vector2(cible - depuis).length() * 2.0))   # Deux points par case de distance.
	for k in range(1, pas):
		var p := Vector2(depuis).lerp(Vector2(cible), k / float(pas))   # Un point sur la ligne...
		var c := Vector2i(roundi(p.x), roundi(p.y))        # ... sa case.
		if c == depuis or c == cible:
			continue
		if z.obstacles and z.obstacles.get_cell_source_id(c) != -1:   # Un mur, un rocher...
			return false
		var qui = z.occupants.get(c)                       # ... un arbre, une maison, un objet haut.
		if qui is Decor or qui is Maison:
			return false
	return true


# Regarde le héros : le voit-il (« ! », il poursuit) ? L'entend-il courir ? L'a-t-il perdu (« ? ») ?
func _regarder_le_heros(h: Personnage) -> void:
	var distance := Vector2(h.case - case).length()
	match etat:
		"errer", "retour":
			if distance <= PORTEE_OUIE and Pnj.heros_court(h) and not voit(zone, case, regard, h.case):   # Il l'entend courir :
				regard = _direction_vers(h.case)           #   il se retourne.
			if voit(zone, case, regard, h.case):           # Il le VOIT :
				alerter()
		"poursuivre":
			if distance > PORTEE_ABANDON or Vector2(case - maison).length() > LAISSE:   # Trop loin :
				etat = "retour"                            #   il abandonne et rentre.
				_bulle("?", 1.2)


# Il a vu le héros : « ! » et poursuite.
func alerter() -> void:
	if etat == "poursuivre":
		return
	etat = "poursuivre"
	_bulle("!", 1.0)                                       # Le « ! » juste au-dessus de sa tête.
	Sons.jouer_effet("emote_exclamation", 0.8)             # (Le petit « bong » de la surprise.)


# Montre une bulle (« ! », « ? ») placée juste au-dessus de la vraie hauteur de ce monstre.
func _bulle(symbole: String, duree: float) -> void:
	var b := Emotes.bulle_sur(self, symbole, duree)        # Crée la bulle...
	if b != null:                                          # ... et règle sa hauteur (Gorn ou Slime n'ont pas la même taille).
		b.hauteur = _hauteur_barre() + 1.0
		b.position.y = b.hauteur


# La direction (une des 4) vers une case.
func _direction_vers(c: Vector2i) -> Vector2i:
	var e := c - case
	if absi(e.x) >= absi(e.y):
		return Vector2i(signi(e.x), 0)
	return Vector2i(0, signi(e.y))


# ------------------------------------------------------------------ LE CONTACT

# Le type de contact entre le monstre (case, regard) et le héros (case, regard), selon QUI engage :
#   le héros engage : "avantage" si le monstre ne l'avait pas vu, ou s'il le touche PAR DERRIÈRE ; sinon "normal".
#   le monstre engage : "desavantage" s'il arrive DANS LE DOS du héros ; sinon "normal".
static func type_de_contact(qui_engage: String, case_monstre: Vector2i, regard_monstre: Vector2i, alerte: bool, case_heros: Vector2i, regard_heros: Vector2i) -> String:
	if qui_engage == "heros":
		var par_derriere := case_heros == case_monstre - regard_monstre   # Le héros est dans le dos du monstre.
		return "avantage" if (not alerte or par_derriere) else "normal"
	var dans_le_dos := case_monstre == case_heros - regard_heros            # Le monstre est dans le dos du héros.
	return "desavantage" if dans_le_dos else "normal"


# Regarde s'il y a contact avec le héros (cases voisines). Renvoie vrai si un combat commence.
func _verifier_contact(h: Personnage) -> bool:
	if en_mouvement or h.en_mouvement:                     # (Seulement entre deux pas : les cases sont sûres.)
		return false
	if h is Heros and h.bloque():                          # Le héros soulève ou pose un objet : on attend la fin de son geste.
		return false
	var e := h.case - case
	if absi(e.x) + absi(e.y) != 1:                         # Pas collés : pas de contact.
		return false
	if etat == "poursuivre":                               # Il poursuivait le héros : c'est lui qui engage.
		engager("monstre", h)
		return true
	var pousse: bool = h.regard == -e and h.has_method("lire_direction") and h.call("lire_direction") == h.regard   # Le héros marche contre lui.
	if pousse:                                             # Le héros le touche (souvent par derrière) : c'est lui qui engage.
		engager("heros", h)
		return true
	return false


# Le héros l'attaque avec E (« [E] Attaquer »), face à lui.
func attaque_du_heros(h: Personnage) -> void:
	if etat in ["combat", "vaincu"]:
		return
	engager("heros", h)


# Le combat commence : qui a l'avantage, puis l'écran de combat.
func engager(qui: String, h: Personnage) -> void:
	dernier_contact = type_de_contact(qui, case, regard, etat == "poursuivre", h.case, h.regard)
	etat = "combat"
	if not auto:                                           # (Tests : on s'arrête là.)
		return
	regard = _direction_vers(h.case)                       # Le monstre se tourne vers le héros...
	var monde := _monde()
	if monde == null:
		etat = "errer"
		return
	MonstreCarte._combat(monde, self, groupe.duplicate(), dernier_contact)   # ... et l'écran de combat s'ouvre.


# Le combat lui-même (fonction « static » : elle continue même si le monstre disparaît pendant le combat).
static func _combat(monde: Monde, monstre: MonstreCarte, ids: Array, contact: String) -> void:
	var opts := {"avantage": contact}                      # Avantage, désavantage ou normal.
	if monstre.pv < monstre.pv_max and not monstre.pv_groupe.is_empty():   # Monstre déjà blessé sur la carte :
		opts["pv_ennemis"] = monstre.pv_groupe.duplicate() #   reprend le combat avec ses PV restants.
	if contact == "avantage":
		opts["intro"] = "Attaque surprise ! Vous frappez le premier."
	elif contact == "desavantage":
		opts["intro"] = "Pris par surprise ! Les monstres attaquent les premiers."
	if ids.any(func(i): return DonneesMonstres.est_boss(i)):   # Un boss : pas de fuite.
		opts["fuite_possible"] = false
	var fin: String = await EcranCombat.lancer(monde, ids, opts)
	if not is_instance_valid(monstre):                     # (Défaite : la carte a changé, le monstre n'existe plus.)
		return
	monstre.apres_combat(fin, opts.get("pv_fin_ennemis", []))   # Transmet les PV restants de la fin du combat.


# Après le combat : victoire → il disparaît ; fuite → étourdi ; défaite → il rentre chez lui.
func apres_combat(fin: String, pv_fin: Array = []) -> void:
	match fin:
		"victoire":
			Progression.monstres_vaincus[cle] = heure_absolue()                 # On retient l'heure de sa défaite...
			_cacher()                                      # ... et il disparaît.
		"fuite":
			_appliquer_pv_fin(pv_fin)                      # Garde les PV de la fin du dernier combat.
			etat = "etourdi"
			_etourdi = SECONDES_ETOURDI
			Emotes.bulle_sur(self, "...", 1.5)             # Il cherche le héros, un peu perdu.
		_:
			_appliquer_pv_fin(pv_fin)                      # Garde les PV de la fin du dernier combat si encore sur la carte.
			etat = "retour"


# Disparaît (battu) : il ne prend plus de case et on ne le voit plus.
func _cacher() -> void:
	etat = "vaincu"
	visible = false
	zone.liberer(case, self)
	zone.liberer(case_visee, self)
	en_mouvement = false


# Revient à sa place, 6 heures après sa défaite (si sa place est libre).
func _revenir() -> void:
	if not zone.est_libre(maison, self):                   # Quelqu'un sur sa place : il attend.
		return
	case = maison
	position = Personnage.centre(maison)
	zone.occuper(case, self)
	visible = true
	etat = "errer"
	_reinitialiser_pv()                                    # Un monstre qui réapparaît revient en pleine forme.
	_maj_barre_vie()                                       # Cache sa barre de vie.


# ------------------------------------------------------------------ POINTS DE VIE SUR LA CARTE

# Remet les PV du monstre (ou de son groupe) au maximum d'après DonneesMonstres.
func _reinitialiser_pv() -> void:
	pv_groupe.clear()                                      # Vide l'ancien tableau de PV.
	pv_max = 0                                             # Recalcule le total maximum.
	for id in groupe.slice(0, 3):                          # Jusqu'à 3 ennemis dans le groupe :
		var pv_ennemi: int = maxi(1, int(DonneesMonstres.fiche(str(id)).get("pv", 20)))   # PV de sa fiche.
		pv_groupe.append(pv_ennemi)                        # Chaque ennemi commence plein.
		pv_max += pv_ennemi                                # Additionne au total du groupe.
	pv_max = maxi(1, pv_max)                               # Sécurité si le groupe était vide.
	pv = pv_max                                            # En pleine forme au départ.


# Règle directement les PV totaux du monstre sur la carte et répartit dans pv_groupe.
func definir_pv(nouveaux_pv: int) -> void:
	pv = clampi(nouveaux_pv, 0, pv_max)                    # Borne les PV entre 0 et le maximum.
	var reste := pv                                        # PV à répartir sur les ennemis du groupe.
	for i in pv_groupe.size():                             # Remplit chaque ennemi à tour de rôle.
		var cap: int = maxi(1, int(DonneesMonstres.fiche(str(groupe[i])).get("pv", 20)))   # Max de cet ennemi.
		var part_ennemi := mini(reste, cap)                # Ce qui lui revient.
		pv_groupe[i] = part_ennemi                         # Met à jour cet ennemi.
		reste -= part_ennemi                               # Retire ce qui a été attribué.
	_maj_barre_vie()                                       # Actualise la barre au-dessus de la tête.


# Retire des PV au monstre sur la carte et renvoie les PV perdus.
func blesser(degats: int) -> int:
	var avant := pv                                        # Mémorise les PV avant le coup.
	definir_pv(pv - maxi(0, degats))                       # Retire les dégâts et actualise la barre.
	return avant - pv                                      # Renvoie la perte réelle.


# Rend des PV au monstre sur la carte et renvoie les PV regagnés.
func soigner(soin: int) -> int:
	var avant := pv                                        # Mémorise les PV avant le soin.
	definir_pv(pv + maxi(0, soin))                         # Ajoute le soin et actualise la barre.
	return pv - avant                                      # Renvoie le gain réel.


# Applique les PV relevés à la fin du dernier combat.
func _appliquer_pv_fin(pv_fin: Array) -> void:
	if pv_fin.is_empty():                                  # Rien à appliquer si le combat n'a pas renvoyé de PV.
		return                                             # Garde les PV précédents.
	var total := 0                                         # Somme des PV restants.
	for i in mini(pv_groupe.size(), pv_fin.size()):        # Pour chaque ennemi du groupe :
		var cap: int = maxi(1, int(DonneesMonstres.fiche(str(groupe[i])).get("pv", 20)))   # Son maximum.
		var restant := clampi(int(pv_fin[i]), 0, cap)      # Borne les PV reçus.
		pv_groupe[i] = restant                             # Sauvegarde pour le prochain combat.
		total += restant                                   # Ajoute au total du groupe.
	pv = clampi(total, 0, pv_max)                          # Met à jour le total sur la carte.
	_maj_barre_vie()                                       # Affiche la barre si blessé.


# Calcule la position verticale (Y) juste au-dessus de la tête du monstre.
func _hauteur_barre() -> float:
	if image == null:                                      # Si le dessin n'est pas encore prêt :
		return BarreVieCarte.HAUTEUR_PERSO                 #   hauteur standard par défaut.
	return image.position.y - image.hauteur_visible() * image.scale.y - BarreVieCarte.ECART_TETE   # Juste au-dessus de la tête.


# Synchronise la barre de vie (valeur et hauteur si le monstre change de direction).
func _maj_barre_vie() -> void:
	if barre_vie == null:                                  # Barre pas encore prête :
		return                                             #   rien à faire.
	if image and image.direction != _direction_barre:      # La direction a changé (ex. loup de côté vs face) :
		_direction_barre = image.direction                 #   mémorise la nouvelle direction...
		barre_vie.position.y = _hauteur_barre()            #   ... et ajuste la hauteur au-dessus de la tête.
	if barre_vie.pv != pv or barre_vie.pv_max != pv_max:   # Si les PV ont changé :
		barre_vie.definir(pv, pv_max)                      #   actualise la largeur, la couleur et la visibilité.


# ------------------------------------------------------------------ PETITS OUTILS

# Son dessin : tourné dans sa direction, qui marche ou qui attend.
func _maj_dessin() -> void:
	if image == null:
		return
	image.tourner(regard)
	var voulu := "marche" if en_mouvement else "attente"
	if image.anim != voulu:
		image.jouer(voulu, true, vitesse / 10.0 if voulu == "marche" else 4.0)
	queue_redraw()


# Son ombre au sol (ovale sombre sous ses pieds ; plus petite sous une chauve-souris qui vole).
func _draw() -> void:
	if image == null:
		return
	var largeur: float = DonneesMonstres.APPARENCES.get(image.dessin, {}).get("ombre", 14.0) * image.scale.x
	var points := PackedVector2Array()
	for k in 20:
		var angle := TAU * k / 20.0
		points.append(Vector2(cos(angle) * largeur * 0.6, sin(angle) * 3.5 - 1.0 + Ombres.PIED_PERSO))   # (sous ses pieds, en bas de la case)
	draw_colored_polygon(points, Color(0, 0, 0, 0.28))


# Le monde (pour la boîte de dialogue, le combat...).
func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde


# Vrai si le monde est occupé (dialogue, passage, scène, combat) : le monstre ne bouge pas.
func _monde_bloque() -> bool:
	var monde := _monde()
	return monde != null and monde.heros_bloque()


# Le héros, s'il est sur la même carte que ce monstre (sinon null).
func _heros() -> Personnage:
	var h := get_tree().get_first_node_in_group("heros") as Personnage
	if h == null or h.zone != zone or not h.visible:
		return null
	return h
