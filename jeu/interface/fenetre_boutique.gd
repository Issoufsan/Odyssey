# fenetre_boutique.gd : la FENÊTRE D'UNE BOUTIQUE, façon Minecraft. C'est la fenêtre du sac (fenetre_inventaire.gd)
# avec trois différences :
#   - à GAUCHE : le STOCK du marchand (et non un coffre), avec le PRIX D'ACHAT sur chaque case (une petite pièce
#     dessinée devant, et le prix en ROUGE quand on n'a pas assez de pièces) ;
#   - au MILIEU : le sac du héros, avec le PRIX DE VENTE sur chaque case (rien = le marchand n'en veut pas) ;
#   - un clic (ou E) n'attrape pas la pile : il ACHÈTE (en haut) ou VEND (en bas) UN objet.
#     Maj+clic (ou Maj+E, X+A à la manette) : toute une pile d'un coup.
# Au survol : la bulle d'info, dans l'ordre : NOM (« 4/99 »), PRIX (pièce + nombre, rouge si trop cher ; remise d'amitié),
# EFFETS, DESCRIPTION (demande du 2026-12-07).
# Refus clair (en rouge, en bas) : pas assez de pièces, sac plein, objet que le marchand ne veut pas.
# Les règles (prix, amitié) sont dans jeu/objets/boutique.gd ; les stocks dans jeu/objets/donnees_boutiques.gd.
#
# Pour l'ouvrir :  FenetreBoutique.ouvrir_boutique(monde, "odile")

class_name FenetreBoutique  # Utilisable partout sous le nom « FenetreBoutique ».
extends FenetreInventaire   # Tout le reste (dessin, curseur, souris, clavier, taille du texte) vient de la fenêtre du sac.

const COULEUR_ACHAT := Color(1.0, 0.86, 0.4)     # Le prix d'achat : doré.
const COULEUR_VENTE := Color(0.7, 0.95, 0.6)     # Le prix de vente : vert pâle (des pièces qu'on gagne).
const COULEUR_REFUS := Color(1.0, 0.5, 0.42)     # Un refus : rouge clair.
const COULEUR_TROP_CHER := Color(1.0, 0.3, 0.25) # Un prix qu'on ne peut pas payer : rouge vif.

var marchand := ""                    # L'identifiant du marchand ("odile", "brunn", "essai"...).
var prix_haut: Array = []             # Les étiquettes de prix des cases du stock.
var prix_sac: Array = []              # Les étiquettes de prix des cases du sac.
var pieces_cases: Array = []          # Les petites pièces dessinées devant chaque prix (stock puis sac).
var dernier_refus := ""               # Le dernier refus dit (pour les tests).


# Ouvre la boutique d'un marchand (une seule fenêtre à la fois : si une fenêtre est déjà ouverte, on la garde).
static func ouvrir_boutique(parent: Node, id_marchand: String) -> FenetreInventaire:
	for deja in parent.get_tree().get_nodes_in_group("fenetre_inventaire"):   # Déjà une fenêtre :
		return deja                                              #   on garde celle-là.
	var f := FenetreBoutique.new()                               # Une nouvelle fenêtre...
	f.marchand = id_marchand                                     # ... pour ce marchand,
	parent.add_child(f)                                          # ... affichée (le son joue dans _ready).
	return f                                                     # Renvoyée.


func _ready() -> void:
	super()                                                      # Toute la fenêtre du sac...
	Boutique.jouer_son(self, "sac_ouvrir")                       # Petit son léger à l'ouverture de la boutique.
	Boutique.stock(marchand).change.connect(_maj)                # ... qui suit aussi le stock du marchand.
	_maj()                                                       # Le contenu, avec les prix.


# Il y a toujours une grille en haut : le stock.
func a_une_grille_haut() -> bool:
	return true


# HAUT = le stock du marchand, BAS = le sac.
func inv(grille: String) -> Inventaire:
	return Boutique.stock(marchand) if grille == HAUT else Sac.contenu


# Les cases des deux grilles, chacune avec son étiquette de prix (en haut à gauche de la case).
func _creer_cases() -> void:
	for c in cases_haut + cases_sac:                             # Les anciennes cases (le sac a pu grandir) :
		c.queue_free()                                           #   on les enlève.
	cases_haut.clear()
	cases_sac.clear()
	prix_haut.clear()
	prix_sac.clear()
	pieces_cases.clear()
	_montrer_grille_haut(true)                                   # Le stock est toujours là.
	for i in inv(HAUT).taille():                                 # Une case par place du stock...
		prix_haut.append(_nouvelle_case(grille_haut, cases_haut, COULEUR_ACHAT))
	for i in Sac.contenu.taille():                               # ... et par place du sac.
		prix_sac.append(_nouvelle_case(grille_sac, cases_sac, COULEUR_VENTE))


# Crée une case dans une grille, avec son étiquette de prix (une petite pièce, puis le nombre). Renvoie l'étiquette.
func _nouvelle_case(grille: GridContainer, liste: Array, couleur: Color) -> Label:
	var c := CaseDessinee.new()                                  # La case (celle du sac)...
	grille.add_child(c)
	liste.append(c)
	var ligne := HBoxContainer.new()                             # ... et son prix, en petit, en haut à gauche :
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.add_theme_constant_override("separation", 1)
	ligne.position = Vector2(1, 0)                               # Reste bien dans la case (ne sort pas en haut).
	c.add_child(ligne)
	var piece := IconePiece.new()                                #   la petite pièce dessinée,
	ligne.add_child(piece)
	pieces_cases.append(piece)
	var l := _label(couleur)                                     #   puis le nombre.
	l.add_theme_color_override("font_outline_color", Color.BLACK)   # (bord noir : lisible sur toutes les icônes)
	l.add_theme_constant_override("outline_size", 4)
	ligne.add_child(l)
	return l


# Les polices (taille du texte) : comme le sac, plus les prix.
func appliquer_taille() -> void:
	super()                                                      # Les titres, l'aide, la bulle...
	for l in prix_haut + prix_sac:                               # ... et les prix des cases...
		l.add_theme_font_size_override("font_size", Reglages.police(8))
	for piece in pieces_cases:                                   # ... avec leur petite pièce (la hauteur du texte).
		piece.regler_hauteur(Reglages.police(8))


# Recopie tout (comme le sac), puis les titres et les prix de chaque case.
func _maj() -> void:
	if not is_inside_tree():
		return
	super()                                                      # Les cases, les pièces, la bulle.
	titre_haut.text = "%s · acheter" % Boutique.titre(marchand)  # Les titres disent ce qu'on fait dans chaque grille.
	titre_sac.text = "Ton sac · vendre"
	for i in prix_haut.size():                                   # Le prix d'achat de chaque case du stock :
		var p = inv(HAUT).pile_a(i)
		var prix := Boutique.prix_achat(p["id"], marchand) if p != null else 0
		prix_haut[i].text = str(prix) if prix > 0 else ""
		prix_haut[i].add_theme_color_override("font_color", couleur_prix(prix))   #   rouge si on n'a pas assez.
		prix_haut[i].get_parent().visible = prix > 0            #   (pas de prix : ni pièce, ni nombre)
	for i in prix_sac.size():                                    # Le prix de vente de chaque case du sac.
		var p = Sac.contenu.pile_a(i)
		var v := Boutique.prix_vente(p["id"]) if p != null else 0
		prix_sac[i].text = str(v) if v > 0 else ""               # (rien : le marchand n'en veut pas)
		prix_sac[i].get_parent().visible = v > 0
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Les pièces en haut à gauche (le jeu est en pause :
	if monde and monde.hud:                                      #  elles ne se mettraient pas à jour toutes seules).
		monde.hud._maj()


# L'aide en bas (ou un petit message).
func _dire(texte: String) -> void:
	super(texte)                                                 # Comme le sac...
	if texte == "":                                              # ... mais l'aide de la boutique.
		message.text = "E : %s · Maj+E : toute la pile\nÉchap : fermer" % ("acheter" if curseur[0] == HAUT else "vendre")


# Un refus : le message en rouge clair, et un petit son.
func _refuser(texte: String) -> void:
	dernier_refus = texte                                        # (retenu pour les tests)
	_dire(texte)                                                 # Le message...
	message.add_theme_color_override("font_color", COULEUR_REFUS)   # ... en rouge.
	Boutique.jouer_son(self, "menu_retour")


# Clic (ou E) : acheter UN objet (en haut) ou en vendre UN (en bas).
func cliquer(g: String, i: int) -> void:
	_echanger(g, i, 1)


# Maj+clic (ou Maj+E) : toute une pile (en haut : une pile pleine au plus ; en bas : toute la case).
func transfert_rapide(g: String, i: int) -> void:
	var p = inv(g).pile_a(i) if g != "" else null
	if p == null:
		return
	var n := CatalogueObjets.max_pile(p["id"]) if g == HAUT else int(p["n"])   # Combien d'un coup.
	_echanger(g, i, n)


# Achète ou vend « n » objets de cette case, et dit ce qui s'est passé.
func _echanger(g: String, i: int, n: int) -> void:
	if g == "" or i < 0 or i >= inv(g).taille():
		return
	var r: Dictionary = Boutique.acheter(marchand, i, n) if g == HAUT else Boutique.vendre(marchand, i, n)
	if int(r["n"]) > 0:                                          # C'est fait :
		_dire(r["message"])                                      #   « Acheté : 2 Miches de pain pour 12 pièces. »
		Boutique.jouer_son(self, "pieces")
	elif r["message"] != "":                                     # Refusé :
		_refuser(r["message"])                                   #   « Pas assez de pièces... », en rouge.
	_maj()


# Clic droit (ou Espace) : dans le sac, lire / utiliser comme d'habitude ; sur le stock, on rappelle comment acheter.
func utiliser(g: String, i: int) -> void:
	if g == HAUT:                                                # (On ne mange pas le stock du marchand !)
		if inv(HAUT).pile_a(i) != null:
			_dire("Clic ou E pour l'acheter (Maj : toute une pile).")
		return
	super(g, i)                                                  # Le sac : lire, manger, boire.


# La couleur d'un prix d'achat : doré si on peut le payer, ROUGE si on n'a pas assez de pièces.
func couleur_prix(prix: int) -> Color:
	return COULEUR_TROP_CHER if prix > Sac.pieces() else COULEUR_ACHAT


# Le texte du prix pour la bulle (« 38 pièces (prix d'ami, au lieu de 40) », « Vente : 2 pièces »), sans la pièce dessinée.
func texte_prix(g: String, id: String) -> String:
	if g == HAUT:                                                # Dans le stock : le prix d'achat.
		var prix := Boutique.prix_achat(id, marchand)
		var base := Boutique.prix_de_base(id)
		var texte := "%d pièce%s" % [prix, "s" if prix > 1 else ""]
		if prix < base:                                          # L'amitié fait vraiment baisser le prix : on le montre.
			texte += " (prix d'ami, au lieu de %d)" % base
		return texte
	var v := Boutique.prix_vente(id)                             # Dans le sac : le prix de vente.
	if v <= 0:
		return "Ne se vend pas."
	return "Vente : %d pièce%s" % [v, "s" if v > 1 else ""]


# Une boutique montre des prix (la bulle n'ajoute pas l'aide « Clic droit : utiliser »).
func a_des_prix() -> bool:
	return true


# La ligne du PRIX de la bulle (juste sous le nom) : la petite pièce, puis le prix ; en rouge si on n'a pas assez.
func remplir_prix(g: String, id: String) -> void:
	ligne_prix.visible = true                                    # Toujours un prix (ou « Ne se vend pas. »).
	bulle_prix.text = texte_prix(g, id)                          # Le texte.
	var a_payer := Boutique.prix_achat(id, marchand) if g == HAUT else 0   # Seul l'achat peut être trop cher.
	bulle_piece.visible = g == HAUT or Boutique.prix_vente(id) > 0   # (« Ne se vend pas. » : pas de pièce)
	if g == HAUT:
		bulle_prix.add_theme_color_override("font_color", couleur_prix(a_payer))   # Doré, ou rouge si trop cher.
	else:
		bulle_prix.add_theme_color_override("font_color", COULEUR_VENTE)          # La vente : vert pâle.
