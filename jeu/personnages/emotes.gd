# emotes.gd : le CHEF DES ÉMOTES. Il décide QUAND une bulle d'émotion a le droit d'apparaître,
# et il range les MARQUEURS DE QUÊTE (« ! » doré, « ? » doré, « ! » gris) de tous les villageois.
#
# INSPIRATION :
#   - Stardew Valley : les villageois montrent de petites bulles d'émotion pendant leur journée
#     (une note quand ils sont contents, des « Z » quand ils dorment, un cœur quand on leur fait plaisir),
#     MAIS rarement : une bulle de temps en temps, jamais une pluie de bulles ;
#   - Pokémon : le « ! » au-dessus d'un personnage qui vient de te remarquer (ici : si tu cours tout près de lui) ;
#   - les RPG classiques (Dragon Quest, World of Warcraft...) : un « ! » doré au-dessus de celui qui a une mission,
#     un « ? » doré quand tu dois revenir lui parler, un « ! » gris quand la mission n'est pas encore disponible.
#
# LES RÈGLES (pour ne pas noyer l'écran) :
#   - au plus MAX_A_L_ECRAN bulles visibles en même temps à l'écran ;
#   - au moins ecart_min secondes entre deux bulles « de vie » (automatiques) ;
#   - chaque villageois a son rythme (voir pnj.gd : emotes_caractere, intervalle_emotes...).
#
# Tout est « static » : il n'en existe qu'une copie, que tout le jeu lit avec « Emotes. ».

class_name Emotes  # Utilisable partout sous le nom « Emotes ».
extends RefCounted  # Un simple rangement (rien à dessiner).

const MAX_A_L_ECRAN := 3                 # Au plus 3 bulles visibles en même temps à l'écran.
const DUREE_VIE := 1.6                   # Secondes d'une bulle « de vie » (chant, sommeil...).
const ETATS_MARQUEUR := ["", "mission", "rendre", "plus_tard"]   # Les marqueurs possibles ("" = aucun).
static var ecart_min := 1.5              # Secondes au moins entre deux bulles automatiques (les tests peuvent le changer).

# ------------------------------------------------------------------ LES MARQUEURS DE QUÊTE
# Nom affiché du villageois -> son marqueur : "mission" (« ! » doré), "rendre" (« ? » doré), "plus_tard" (« ! » gris).
# Rangé ici (et pas dans le villageois) : le même Maître Aldren existe dehors ET dans sa maison, il garde le même marqueur.
# LES MARQUEURS SUIVENT LES QUÊTES (jeu/systemes/quetes.gd) : au départ, les marqueurs « avant » de chaque quête
# (donnees_quetes.gd : Aldren « ! » doré, Léna « ! » gris), puis ceux de chaque étape. (Sauvegarde : Quetes.vers_donnees.)
static var marqueurs := Quetes.marqueurs_depart()   # Les marqueurs en ce moment.

# Les SOUVENIRS : ce que le héros a vu (ex : souvenirs["chapeau"] = vrai quand il a regardé l'épouvantail).
static var souvenirs := {}

# Ce que dit un villageois tant qu'il a un marqueur : nom -> { marqueur -> répliques }.
const PAROLES_MARQUEUR := {
	"Maître Aldren": {
		"mission": [
			"Ah, te voilà ! Bien dormi ?",
			"Avant que je parte chez le doyen, rends-moi un service.",
			"La petite Léna a encore perdu son chapeau. Va la voir dans la grand-rue, à l'est de la place : un coup de main lui fera plaisir.",
			"... mais ne t'approche pas de la lisière, compris ?",
		],
	},
	"Léna": {
		"mission": [
			"C'est Maître Aldren qui t'envoie ? Oh, merci !",
			"Mon chapeau rouge à ruban... Le vent l'a emporté vers le sud, du côté des champs.",
			"Si tu le vois, reviens me le dire, d'accord ?",
		],
		"rendre": [
			"Tu as trouvé mon chapeau ? ... Sur l'épouvantail des Gaudin ?!",
			"Ha ha ! Le vent l'a bien choisi. J'irai le chercher tout à l'heure.",
			"Merci ! Tu es gentil, toi.",
		],
	},
}
# Ce que dit le villageois APRÈS la quête (souvenir -> nom -> répliques).
const PAROLES_APRES := {
	"chapeau_rendu": {"Léna": ["Mon chapeau m'attend sur l'épouvantail. Merci encore !"]},
}


# Remet tout comme au début du jeu (nouvelle partie, tests).
static func reinitialiser() -> void:
	Quetes.reinitialiser()                                 # Aucune quête commencée...
	marqueurs = Quetes.marqueurs_depart()                  # ... les marqueurs du début...
	souvenirs = {}                                         # ... aucun souvenir...
	ecart_min = 1.5                                        # ... et l'écart normal entre deux bulles.


# Le marqueur d'un villageois ("" s'il n'en a pas).
static func marqueur_de(nom: String) -> String:
	return marqueurs.get(nom, "")


# Change le marqueur d'un villageois ("" = l'enlever).
static func changer_marqueur(nom: String, etat: String) -> void:
	if not etat in ETATS_MARQUEUR:                         # Un état inconnu : on refuse (faute de frappe ?).
		push_warning("Marqueur inconnu : " + etat)
		return
	if etat == "":
		marqueurs.erase(nom)                               # Plus de marqueur.
	else:
		marqueurs[nom] = etat                              # Le nouveau marqueur.


# Les répliques spéciales d'un villageois en ce moment (marqueur, ou après une quête), sinon un tableau vide.
static func paroles(nom: String) -> Array:
	var etat := marqueur_de(nom)                           # Son marqueur...
	if PAROLES_MARQUEUR.has(nom) and PAROLES_MARQUEUR[nom].has(etat):
		return PAROLES_MARQUEUR[nom][etat]                 # ... il a quelque chose à dire pour ce marqueur.
	var de_quete := Quetes.paroles(nom)                    # Une quête générique (donnees_quetes.gd) le fait parler ?
	if not de_quete.is_empty():
		return de_quete
	for cle in PAROLES_APRES:                              # Une quête finie qui change ce qu'il dit ?
		if souvenirs.get(cle, false) and PAROLES_APRES[cle].has(nom):
			return PAROLES_APRES[cle][nom]
	return []                                              # Rien de spécial : ses répliques habituelles.


# Le héros a vu quelque chose (un objet avec un « souvenir », voir decor.gd) : on s'en souvient.
static func souvenir_vu(cle: String) -> void:
	souvenirs[cle] = true                                  # On s'en souvient.
	if cle == "chapeau" and not souvenirs.get("chapeau_rendu", false):   # Le chapeau de Léna, pas encore rendu :
		Quetes.aller_a_etape("chapeau_lena", 2)            # « Dis-le à Léna » : son « ? » doré (marqueurs de l'étape).


# Le héros vient de finir de parler à ce villageois : la quête avance. Renvoie l'émote à jouer ("" = aucune).
static func apres_discussion(nom: String) -> String:
	var etat := marqueur_de(nom)                           # Son marqueur pendant la discussion.
	if etat == "" or not PAROLES_MARQUEUR.has(nom) or not PAROLES_MARQUEUR[nom].has(etat):
		return Quetes.apres_discussion(nom)                # Pas de réplique ici : peut-être une quête générique (donnees_quetes.gd).
	match [nom, etat]:                                     # « Le chapeau de Léna » (ses marqueurs : donnees_quetes.gd) :
		["Maître Aldren", "mission"]:                      # Aldren t'a demandé d'aller voir Léna :
			changer_marqueur("Maître Aldren", "")          #   son « ! » disparaît,
			Quetes.ajouter("chapeau_lena")                 #   la quête commence (étape 0 : Léna « ! » doré), si ce n'est déjà fait.
			return "✦"                                     #   (Petite étincelle : « bonne idée ! ».)
		["Léna", "mission"]:                               # Léna t'a expliqué : son « ! » disparaît (tu cherches le chapeau).
			Quetes.aller_a_etape("chapeau_lena", 1)
			return "💧"                                    #   (Elle est encore inquiète.)
		["Léna", "rendre"]:                                # Tu lui as dit où est son chapeau :
			souvenirs["chapeau_rendu"] = true              #   la quête est finie,
			Quetes.terminer("chapeau_lena")                #   plus de marqueur (ni Léna, ni Aldren).
			return "♥"                                     #   elle est contente : un cœur !
	return ""


# ------------------------------------------------------------------ LE DROIT D'AFFICHER UNE BULLE

# Le rectangle du monde que l'écran montre en ce moment (en pixels du monde), un peu agrandi sur les bords.
static func ecran(noeud: Node) -> Rect2:
	var vue := noeud.get_viewport()                        # La fenêtre du jeu.
	var rect := vue.get_canvas_transform().affine_inverse() * vue.get_visible_rect()   # Ce que la caméra montre.
	return rect.grow(16)                                   # (Une bulle à moitié dans l'écran compte aussi.)


# Le nombre de bulles visibles à l'écran en ce moment.
static func bulles_a_l_ecran(noeud: Node) -> int:
	if not noeud.is_inside_tree():                         # (Pas encore dans le jeu : on ne peut pas compter.)
		return 0
	var rect := ecran(noeud)                               # Ce que l'écran montre.
	var n := 0                                             # Le compte.
	for b in noeud.get_tree().get_nodes_in_group("bulles_emote"):   # Chaque bulle du jeu...
		if b.is_visible_in_tree() and rect.has_point(b.global_position):
			n += 1                                         # ... visible et à l'écran : on la compte.
	return n


# Vrai si une NOUVELLE bulle automatique peut apparaître ici : moins de 3 bulles à l'écran,
# et aucune bulle toute jeune (moins de ecart_min secondes) : les bulles arrivent une par une.
static func place_libre(noeud: Node) -> bool:
	if not noeud.is_inside_tree():
		return false
	if bulles_a_l_ecran(noeud) >= MAX_A_L_ECRAN:           # Déjà assez de bulles à l'écran.
		return false
	for b in noeud.get_tree().get_nodes_in_group("bulles_emote"):   # Une bulle vient-elle de naître ?
		if b.age < ecart_min:
			return false                                   # Oui : on attend un peu.
	return true


# Vrai si le monde est « occupé » : dialogue ouvert, scène animée, passage entre deux cartes.
# (Pas d'émotes automatiques pendant ce temps, et les marqueurs se cachent.)
static func monde_occupe(noeud: Node) -> bool:
	if not noeud.is_inside_tree():
		return false
	var monde := noeud.get_tree().get_first_node_in_group("monde") as Monde   # Le monde (s'il y en a un).
	if monde == null:                                      # Pas de monde (un test tout simple) : rien ne l'occupe.
		return false
	return monde.en_scene or monde.en_voyage or (monde.dialogue != null and monde.dialogue.ouverte)


# Montre une bulle de discussion silencieuse (sans texte ni son) au-dessus d'un villageois.
static func bulle_discussion(qui: Node2D, symbole := "...") -> BulleEmote:
	return bulle_sur(qui, symbole, 1.5, true)


# Montre une bulle au-dessus d'un personnage (elle le suit s'il bouge). Renvoie la bulle
# (ou null s'il en a déjà une : jamais deux bulles l'une sur l'autre ; et on ne coupe pas celle d'une scène animée).
static func bulle_sur(qui: Node2D, symbole: String, duree := DUREE_VIE, muette := false) -> BulleEmote:
	if a_une_bulle(qui):                                   # Il a déjà une bulle :
		return null                                        #   on n'en ajoute pas.
	var bulle := BulleEmote.new(symbole)                   # La bulle...
	bulle.muette = muette                                  # ... avec ou sans son...
	qui.add_child(bulle)                                   # ... accrochée à lui...
	bulle.jouer(duree)                                     # ... apparaît, reste, s'en va toute seule.
	return bulle


# Vrai si ce personnage a une bulle au-dessus de la tête en ce moment.
static func a_une_bulle(qui: Node) -> bool:
	for b in qui.get_children():                           # Ses enfants...
		if b is BulleEmote and not b.is_queued_for_deletion():
			return true                                    # ... une bulle (pas en train de partir).
	return false


# Montre une bulle à un endroit de la carte (ex : au-dessus de la porte d'une maison où quelqu'un dort). Renvoie la bulle.
static func bulle_a(carte: Node, ou: Vector2, symbole: String, duree := DUREE_VIE) -> BulleEmote:
	var bulle := BulleEmote.new(symbole)                   # La bulle...
	bulle.position = Vector2(ou.x, 0)                      # ... à cette colonne...
	bulle.hauteur = ou.y                                   # ... et à cette hauteur (sa pointe touche ce point).
	carte.add_child(bulle)                                 # ... posée sur la carte...
	bulle.jouer(duree)                                     # ... apparaît, reste, s'en va.
	return bulle
