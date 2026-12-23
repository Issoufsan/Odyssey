# journal_quetes.gd : le JOURNAL DE QUÊTES (touche J ; manette : bouton Select), style sombre à l'encre dorée
# (assorti au sac : deux colonnes fixes, lieux dépliables à gauche, fiche détaillée à droite).
#
#   ┌────────────────── ◊ Journal de quêtes ◊ ──────────────────┐
#   │  ▸ En cours (1)   Terminées (0)   Liens (0)     0 / 1     │
#   │  ▾ Valcreux       0 / 1  │ [Portrait] Titre de la quête   │
#   │    Le chapeau de Léna    │            Donnée par X · lieu │
#   │  ? ? ?                   │ ✓ Étape finie                  │
#   │                          │ ▸ Étape actuelle               │
#   │                          │ Récompense : ...               │
#   │  ← → : onglet  ·  ↑ ↓ : choisir  ·  E : replier           │
#   └───────────────────────────────────────────────────────────┘
# Le jeu est EN PAUSE pendant que le journal est ouvert.
# Les quêtes viennent de jeu/systemes/quetes.gd et les liens de jeu/systemes/amitie.gd.

class_name JournalQuetes  # Utilisable partout sous le nom « JournalQuetes ».
extends CanvasLayer       # Une couche d'interface, au-dessus du jeu.

signal ferme  # Envoyé quand le journal se ferme.

const EN_COURS := "en_cours"                      # L'onglet des quêtes en cours.
const TERMINEES := "terminees"                    # L'onglet des quêtes terminées.
const LIENS := "liens"                            # L'onglet des personnages rencontrés.
const ONGLETS := [EN_COURS, TERMINEES, LIENS]     # L'ordre des onglets (← → passent de l'un à l'autre).
const TAILLE_PORTRAIT := 48                       # La taille (en pixels) de la case portrait à droite.

# Dossiers d'apparence connus des villageois, par leur nom affiché (repli hors carte).
const PORTRAITS_PNJ := {
	"Maître Aldren": "aldric",                    # Le père adoptif du héros.
	"Léna": "lena",                               # La jeune fille au chapeau.
	"Mère Odile": "lena",                         # La boulangère.
	"Roland": "roland",                           # Le vieux grincheux.
	"Frère Anselme": "roland",                    # Le prêtre au cimetière.
	"Sana": "sana",                               # La jeune fille près du bois.
	"Tessa": "sana",                              # La villageoise.
	"Joren l'apprenti": "homme",                  # L'apprenti forgeron.
	"Hugo l'aubergiste": "homme",                 # L'aubergiste.
	"Brunn le forgeron": "gaspard",               # Le forgeron.
	"Ysolde": "ysolde",                           # La guérisseuse.
	"Osric": "osric",                             # Le bûcheron.
	"Willem": "willem",                           # Le garde.
	"Le vieux Tobias": "aldric",                  # Le vieil homme des champs.
	"Lysa": "lysa",                               # La compagne d'aventure.
}

var onglet := EN_COURS             # L'onglet montré.
var choix := 0                     # La ligne choisie dans la colonne de gauche.
var _pause_avant := false          # Le jeu était-il déjà en pause avant l'ouverture ?

var cadre: PanelContainer          # La fenêtre sombre.
var titre: Label                   # « ◊ Journal de quêtes ◊ ».
var onglet_cours: Label            # « En cours (n) ».
var onglet_fini: Label             # « Terminées (n) ».
var onglet_liens: Label            # « Liens (n) ».
var filtre_lieu := ""              # Onglet « Liens » : filtre par lieu ("" = partout).
var pieces: Label                  # « ● 48 pièces », en haut à droite, à côté des onglets.
var compteur: Label                # « Terminées : n / m » ou filtre des liens.
var deux_colonnes: HBoxContainer   # Le corps : liste à gauche, fiche fixe à droite.
var defile: ScrollContainer        # La colonne de gauche, qui défile si elle est longue.
var liste: VBoxContainer           # Les lieux et titres de quêtes (ou noms de liens).
var fiche_detail: PanelContainer   # La grande carte fixe de droite.
var _detail_col: VBoxContainer     # Le contenu vertical de la fiche de droite.
var _entete_detail: HBoxContainer  # Le haut de la fiche : portrait + titre/sous-titre.
var _portrait_cadre: PanelContainer # La case du portrait (48 x 48).
var _portrait_zone: Control        # La zone découpée qui contient le dessin du personnage.
var _portrait_lettre: Label        # La première lettre du nom si l'apparence est inconnue.
var _detail_titre: Label           # Le titre de la quête (ou le nom du personnage).
var _detail_sous_titre: Label      # « Donnée par X · lieu » (ou palier du lien).
var _detail_defile: ScrollContainer # La zone qui défile pour les étapes longues.
var _detail_etapes: VBoxContainer  # Les étapes (ou la phrase du lien).
var _detail_recompense: Label      # « Récompense : ... » tout en bas de la carte.
var vide_cadre: PanelContainer     # Le cadre du texte quand l'onglet est vide.
var vide: Label                    # « Rien en cours... ».
var pied: Label                    # L'aide en bas.
var fiches: Array = []             # Les lignes de quêtes/liens affichées à gauche (dans l'ordre).
var entetes_lieux: Array = []      # Les en-têtes des lieux affichés à gauche.
var lieux_replies := {}            # Nom du lieu -> vrai s'il est replié.
var _dernier_lieu := ""            # Dernier lieu replié (pour le déplier si plus rien n'est visible).


# Ouvre le journal (un seul à la fois).
static func ouvrir(parent: Node) -> JournalQuetes:
	for deja in parent.get_tree().get_nodes_in_group("journal_quetes"):   # Déjà ouvert :
		return deja                                              #   on garde celui-là.
	var j := JournalQuetes.new()                                 # Un nouveau journal...
	parent.add_child(j)                                          # ... affiché.
	if not GrandMenu.changement:                                 # (pas de bruit de livre en changeant d'onglet)
		Boutique.jouer_son(j, "livre_ouvrir")                    # Le bruit d'un livre qu'on ouvre.
	return j                                                     # Renvoie l'instance ouverte.


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	add_to_group("journal_quetes")                               # Permet de retrouver le journal ouvert.
	layer = 110                                                  # Au-dessus de tout (comme le sac).
	process_mode = Node.PROCESS_MODE_ALWAYS                      # Il marche pendant la pause.
	_pause_avant = get_tree().paused                             # Retient l'état de pause précédent.
	get_tree().paused = true                                     # Met le jeu en pause derrière.
	var fond := ColorRect.new()                                  # Un voile sombre derrière la fenêtre.
	fond.color = StyleMenu.VOILE                                 # La couleur du voile commun.
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)            # Couvre tout l'écran.
	add_child(fond)                                              # Ajoute le voile.
	pieces = StyleMenu.texte("", 8, StyleMenu.OR)                # Les pièces, en doré (placées dans _process).
	add_child(pieces)                                            # Sur le voile, à droite des onglets.
	cadre = PanelContainer.new()                                 # La fenêtre principale.
	cadre.add_theme_stylebox_override("panel", StyleMenu.fenetre(9.0))   # Le style commun de fenêtre.
	add_child(cadre)                                             # Ajoute la fenêtre.
	var colonne := VBoxContainer.new()                           # Tout, de haut en bas.
	colonne.add_theme_constant_override("separation", 4)         # Petit espace entre chaque bande.
	cadre.add_child(colonne)                                     # Ajoute la colonne principale.
	titre = StyleMenu.texte("◊  Journal de quêtes  ◊", 11, StyleMenu.OR)   # Le titre doré.
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER     # Centré en haut.
	colonne.add_child(titre)                                     # Ajoute le titre.
	var ligne_doree := ColorRect.new()                           # Un trait doré sous le titre.
	ligne_doree.color = StyleMenu.BORD_OR                        # Le doré commun des bords.
	ligne_doree.custom_minimum_size.y = 1                        # Épaisseur de 1 pixel.
	colonne.add_child(ligne_doree)                               # Ajoute le trait.
	var ligne := HBoxContainer.new()                             # Les onglets, et le compteur à droite.
	ligne.add_theme_constant_override("separation", 10)          # Espace entre les onglets.
	colonne.add_child(ligne)                                     # Ajoute la barre d'onglets.
	onglet_cours = _creer_onglet(EN_COURS, StyleMenu.OR)         # Onglet « En cours ».
	ligne.add_child(onglet_cours)                                # Ajoute l'onglet.
	onglet_fini = _creer_onglet(TERMINEES, StyleMenu.TEXTE_PALE) # Onglet « Terminées ».
	ligne.add_child(onglet_fini)                                 # Ajoute l'onglet.
	onglet_liens = _creer_onglet(LIENS, StyleMenu.TEXTE_PALE)    # Onglet « Liens ».
	ligne.add_child(onglet_liens)                                # Ajoute l'onglet.
	compteur = StyleMenu.texte("", 8, StyleMenu.TEXTE_PALE)      # Compteur « Terminées : n / m ».
	compteur.size_flags_horizontal = Control.SIZE_EXPAND_FILL    # Pousse le compteur tout à droite.
	compteur.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT   # Aligné à droite.
	compteur.clip_text = true                                    # Ne déborde jamais.
	ligne.add_child(compteur)                                    # Ajoute le compteur.
	deux_colonnes = HBoxContainer.new()                          # Les deux colonnes fixes sous les onglets.
	deux_colonnes.add_theme_constant_override("separation", 8) # Espace entre gauche et droite.
	deux_colonnes.size_flags_vertical = Control.SIZE_EXPAND_FILL # Prend toute la hauteur disponible.
	colonne.add_child(deux_colonnes)                             # Ajoute les deux colonnes.
	defile = ScrollContainer.new()                               # La colonne de gauche (défile).
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # Jamais de barre horizontale.
	defile.size_flags_horizontal = Control.SIZE_EXPAND_FILL      # Largeur proportionnelle fixe.
	defile.size_flags_vertical = Control.SIZE_EXPAND_FILL        # Toute la hauteur des colonnes.
	defile.size_flags_stretch_ratio = 0.38                       # Environ 38 % de la largeur.
	deux_colonnes.add_child(defile)                              # Ajoute la colonne gauche.
	liste = VBoxContainer.new()                                  # La liste des lieux et quêtes à gauche.
	liste.add_theme_constant_override("separation", 2)           # Lignes serrées comme la maquette.
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL       # Remplit la largeur de gauche.
	defile.add_child(liste)                                      # Ajoute la liste dans le défilement.
	_construire_fiche_droite()                                   # Construit la grande carte fixe à droite.
	pied = StyleMenu.texte("← → : onglet  ·  ↑ ↓ : choisir  ·  E : replier  ·  J ou Échap : fermer", 7, StyleMenu.TEXTE_PALE)   # L'aide en bas.
	pied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER      # Centrée.
	pied.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART          # Revient à la ligne si texte très grand.
	colonne.add_child(pied)                                      # Ajoute l'aide.
	Quetes.annonces.quetes_changees.connect(remplir)             # Suit les changements de quêtes.
	Reglages.taille_texte_changee.connect(appliquer_taille)      # Suit le réglage de taille du texte.
	appliquer_taille()                                           # Applique les polices et remplit.
	GrandMenu.ajouter_bande(self, GrandMenu.JOURNAL)             # La bande d'onglets présente dès la 1re image.
	GrandMenu.placer(self, cadre, 4.0, false)                    # Place le cadre sans saut à l'ouverture.


# Crée un onglet cliquable du journal.
func _creer_onglet(nom_onglet: String, couleur: Color) -> Label:
	var l := StyleMenu.texte("", 8, couleur)                     # Le texte de l'onglet.
	l.mouse_filter = Control.MOUSE_FILTER_STOP                   # Accepte le clic souris.
	l.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: changer_onglet(nom_onglet))   # Clic gauche : change d'onglet.
	return l                                                     # Renvoie le label créé.


# Construit la grande carte fixe de droite (portrait, titre, étapes, récompense ou aide).
func _construire_fiche_droite() -> void:
	fiche_detail = PanelContainer.new()                          # La carte fixe de droite.
	fiche_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Largeur proportionnelle fixe.
	fiche_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL  # Toute la hauteur des colonnes.
	fiche_detail.size_flags_stretch_ratio = 0.62                 # Environ 62 % de la largeur.
	fiche_detail.add_theme_stylebox_override("panel", StyleMenu.carte(false, false, 8.0))   # Style carte commune.
	deux_colonnes.add_child(fiche_detail)                        # Ajoute la carte à droite.
	_detail_col = VBoxContainer.new()                            # Le contenu vertical de la carte.
	_detail_col.add_theme_constant_override("separation", 6)     # Espace entre en-tête, étapes et récompense.
	_detail_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL # Remplit la largeur.
	_detail_col.size_flags_vertical = Control.SIZE_EXPAND_FILL   # Remplit la hauteur.
	fiche_detail.add_child(_detail_col)                          # Ajoute le conteneur vertical.
	_entete_detail = HBoxContainer.new()                         # Portrait à gauche, titre/donneur à droite.
	_entete_detail.add_theme_constant_override("separation", 8)  # Espace entre portrait et titre.
	_detail_col.add_child(_entete_detail)                        # Ajoute l'en-tête.
	_portrait_cadre = PanelContainer.new()                       # La case du portrait.
	_portrait_cadre.custom_minimum_size = Vector2(TAILLE_PORTRAIT, TAILLE_PORTRAIT)   # Taille fixe 48 x 48.
	_portrait_cadre.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # Centrée verticalement.
	_portrait_cadre.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.CASE_VIVE, StyleMenu.BORD, 1, 0.0))   # Case commune sans marge.
	_entete_detail.add_child(_portrait_cadre)                    # Ajoute la case portrait.
	_portrait_zone = Control.new()                               # Zone interne découpée pour le sprite.
	_portrait_zone.custom_minimum_size = Vector2(TAILLE_PORTRAIT, TAILLE_PORTRAIT)   # Même taille que la case.
	_portrait_zone.clip_contents = true                          # Coupe ce qui dépasse de la case.
	_portrait_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE    # Ne gêne pas la souris.
	_portrait_cadre.add_child(_portrait_zone)                    # Ajoute la zone portrait.
	_portrait_lettre = StyleMenu.texte("", 14, StyleMenu.OR)     # Lettre de secours si pas d'apparence.
	_portrait_lettre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Centrée horizontalement.
	_portrait_lettre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER       # Centrée verticalement.
	_portrait_lettre.set_anchors_preset(Control.PRESET_FULL_RECT)         # Remplit la case portrait.
	_portrait_zone.add_child(_portrait_lettre)                   # Ajoute la lettre dans la zone.
	var bloc_titre := VBoxContainer.new()                        # Titre + sous-titre à droite du portrait.
	bloc_titre.add_theme_constant_override("separation", 2)      # Petit espace entre titre et donneur.
	bloc_titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # Prend la largeur restante.
	bloc_titre.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # Centré en face du portrait.
	_entete_detail.add_child(bloc_titre)                         # Ajoute le bloc titre.
	_detail_titre = StyleMenu.texte("", 10, StyleMenu.TEXTE)     # Le titre de la quête (ou nom).
	_detail_titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART # Revient à la ligne proprement.
	bloc_titre.add_child(_detail_titre)                          # Ajoute le titre.
	_detail_sous_titre = StyleMenu.texte("", 7, StyleMenu.TEXTE_PALE)   # « Donnée par X · lieu ».
	_detail_sous_titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Revient à la ligne si long.
	bloc_titre.add_child(_detail_sous_titre)                     # Ajoute le sous-titre.
	_detail_defile = ScrollContainer.new()                       # Zone défilante pour les étapes.
	_detail_defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # Jamais de barre horizontale.
	_detail_defile.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Remplit la largeur.
	_detail_defile.size_flags_vertical = Control.SIZE_EXPAND_FILL     # Pousse la récompense tout en bas.
	_detail_col.add_child(_detail_defile)                        # Ajoute la zone des étapes.
	_detail_etapes = VBoxContainer.new()                         # La liste verticale des étapes.
	_detail_etapes.add_theme_constant_override("separation", 4)  # Espace entre chaque étape.
	_detail_etapes.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Remplit la largeur.
	_detail_defile.add_child(_detail_etapes)                     # Ajoute la liste dans le défilement.
	_detail_recompense = StyleMenu.texte("", 7, StyleMenu.OR)    # La récompense en doré tout en bas.
	_detail_recompense.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Revient à la ligne si besoin.
	_detail_col.add_child(_detail_recompense)                    # Ajoute la récompense.
	vide_cadre = PanelContainer.new()                            # Le cadre d'aide quand il n'y a rien.
	vide_cadre.add_theme_stylebox_override("panel", StyleBoxEmpty.new())   # Transparent (la carte droite a déjà son cadre).
	vide_cadre.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # Remplit la largeur.
	vide_cadre.size_flags_vertical = Control.SIZE_EXPAND_FILL    # Remplit la hauteur.
	vide = StyleMenu.texte("", 8, StyleMenu.TEXTE_PALE)          # Le texte d'aide (« Rien en cours... »).
	vide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART          # Revient à la ligne proprement.
	vide.size_flags_horizontal = Control.SIZE_EXPAND_FILL        # Remplit la largeur.
	vide_cadre.add_child(vide)                                   # Ajoute le texte dans le cadre vide.
	_detail_col.add_child(vide_cadre)                            # Ajoute le cadre vide à droite.


# Les polices (réglage « taille du texte »).
func appliquer_taille() -> void:
	titre.add_theme_font_size_override("font_size", Reglages.police(11))       # Titre du journal.
	for l in [onglet_cours, onglet_fini, onglet_liens, compteur]:              # Barre d'onglets et compteur.
		l.add_theme_font_size_override("font_size", Reglages.police(8))        # Texte courant.
	_detail_titre.add_theme_font_size_override("font_size", Reglages.police(10))   # Titre de la fiche droite.
	_detail_sous_titre.add_theme_font_size_override("font_size", Reglages.police(7))   # Sous-titre pâle.
	_detail_recompense.add_theme_font_size_override("font_size", Reglages.police(7))   # Récompense dorée.
	_portrait_lettre.add_theme_font_size_override("font_size", Reglages.police(14))    # Lettre du portrait.
	vide.add_theme_font_size_override("font_size", Reglages.police(8))         # Texte d'aide quand vide.
	pied.add_theme_font_size_override("font_size", Reglages.police(7))         # Aide en bas.
	pieces.add_theme_font_size_override("font_size", Reglages.police(8))       # Pièces en haut à droite.
	GrandMenu.appliquer_taille(self)                             # Met à jour la bande d'onglets.
	remplir()                                                    # Met à jour la liste et la fiche.


# ------------------------------------------------------------------ CONTENU

# Les quêtes d'une liste qui appartiennent à ce lieu.
func _quetes_du_lieu(nom_lieu: String, base: Array) -> Array:
	return base.filter(func(id): return str(Quetes.fiche(id).get("lieu", "Valcreux")) == nom_lieu)   # Filtre par lieu.


# Ce que montre l'onglet : les quêtes visibles (par lieu non replié), ou les noms des personnages (« Liens »).
func quetes_montrees() -> Array:
	if onglet == LIENS:                                          # Onglet Liens :
		return Amitie.connus_tries(filtre_lieu)                  #   les personnages rencontrés, filtrés par lieu.
	var base := Quetes.en_cours() if onglet == EN_COURS else Quetes.terminees()   # Quêtes de l'onglet.
	var visibles := []                                           # Seulement les quêtes des lieux dépliés.
	for lieu in Quetes.lieux():                                  # Parcourt les lieux dans l'ordre.
		if not lieu["visite"] or lieux_replies.get(lieu["nom"], false):   # Caché si non visité ou replié.
			continue
		visibles.append_array(_quetes_du_lieu(lieu["nom"], base))   # Ajoute les quêtes de ce lieu.
	return visibles                                              # Renvoie la liste visible.


# Refait la liste de gauche et la fiche de droite selon l'onglet et le choix.
func remplir() -> void:
	if not is_inside_tree():                                     # Pas encore dans l'arbre : rien à faire.
		return
	for f in fiches:                                             # Supprime les anciennes lignes de gauche.
		f.queue_free()
	fiches.clear()                                               # Vide la liste des lignes.
	for e in entetes_lieux:                                      # Supprime les anciens en-têtes de lieux.
		e.queue_free()
	entetes_lieux.clear()                                        # Vide la liste des lieux.
	var ids := quetes_montrees()                                 # Les éléments visibles à gauche.
	var nb_cours := Quetes.en_cours().size()                     # Nombre de quêtes en cours.
	var nb_fini := Quetes.terminees().size()                     # Nombre de quêtes terminées.
	onglet_cours.text = ("▸ " if onglet == EN_COURS else "") + "En cours (%d)" % nb_cours   # Texte onglet En cours.
	onglet_fini.text = ("▸ " if onglet == TERMINEES else "") + "Terminées (%d)" % nb_fini   # Texte onglet Terminées.
	onglet_liens.text = ("▸ " if onglet == LIENS else "") + "Liens (%d)" % Amitie.connus().size()   # Texte onglet Liens.
	onglet_cours.add_theme_color_override("font_color", StyleMenu.OR if onglet == EN_COURS else StyleMenu.TEXTE_PALE)   # Couleur onglet En cours.
	onglet_fini.add_theme_color_override("font_color", StyleMenu.OR if onglet == TERMINEES else StyleMenu.TEXTE_PALE)   # Couleur onglet Terminées.
	onglet_liens.add_theme_color_override("font_color", StyleMenu.OR if onglet == LIENS else StyleMenu.TEXTE_PALE)      # Couleur onglet Liens.
	compteur.text = "Terminées : %d / %d" % [nb_fini, Quetes.lieux().reduce(func(somme, l): return somme + l["total"], 0)]   # Compteur global.
	choix = clampi(choix, 0, maxi(0, ids.size() - 1))            # Borne le curseur dans la liste.
	if onglet == LIENS:                                          # Onglet « Liens » : noms à gauche, fiche à droite.
		compteur.text = "Lieu : %s   (E : changer)" % (filtre_lieu if filtre_lieu != "" else "partout")   # Filtre affiché.
		for i in ids.size():                                     # Chaque personnage rencontré :
			var f := _ligne_liste_lien(ids[i], i == choix, i)    #   une ligne à gauche.
			liste.add_child(f)                                   # Ajoute la ligne.
			fiches.append(f)                                     # Retient la ligne.
		_afficher_detail_lien(ids[choix] if choix < ids.size() else "")   # Fiche du personnage choisi à droite.
		return
	var base := Quetes.en_cours() if onglet == EN_COURS else Quetes.terminees()   # Quêtes de l'onglet.
	var index_fiche := 0                                         # Rang parmi les lignes visibles.
	for lieu in Quetes.lieux():                                  # Un en-tête par lieu, puis ses quêtes en retrait.
		var entete := _entete_lieu(lieu)                         # Crée l'en-tête du lieu.
		liste.add_child(entete)                                  # L'ajoute à gauche.
		entetes_lieux.append(entete)                             # Retient l'en-tête.
		if lieu["visite"] and not lieux_replies.get(lieu["nom"], false):   # Si visité et déplié :
			for id in _quetes_du_lieu(lieu["nom"], base):        #   chaque quête du lieu :
				var f := _ligne_liste_quete(id, index_fiche == choix, index_fiche)   # Une ligne en retrait.
				liste.add_child(f)                               # Ajoute la ligne.
				fiches.append(f)                                 # Retient la ligne.
				index_fiche += 1                                 # Passe au rang suivant.
	_afficher_detail_quete(ids[choix] if choix < ids.size() else "", base.is_empty())   # Fiche de la quête choisie à droite.


# L'en-tête d'un lieu : flèche (▾ / ▸), nom doré et compteur « 0 / 1 » aligné à droite (ou « ? ? ? » si jamais visité).
func _entete_lieu(lieu: Dictionary) -> HBoxContainer:
	var ligne := HBoxContainer.new()                             # Une ligne horizontale.
	ligne.add_theme_constant_override("separation", 4)           # Petit espace entre nom et compteur.
	if not lieu["visite"]:                                       # Lieu jamais visité : juste « ? ? ? ».
		var inconnu := StyleMenu.texte("? ? ?", 8, StyleMenu.TEXTE_PALE)   # Texte pâle discret.
		ligne.add_child(inconnu)                                 # Ajoute le texte.
		return ligne                                             # Renvoie l'en-tête inconnu.
	var nom_lieu: String = lieu["nom"]                           # Le nom du lieu.
	var replie: bool = lieux_replies.get(nom_lieu, false)        # Est-il replié ?
	ligne.mouse_filter = Control.MOUSE_FILTER_STOP               # Clic sur l'en-tête : replie ou déplie.
	ligne.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: basculer_lieu(nom_lieu))   # Bascule au clic.
	var nom := StyleMenu.texte(("▸ " if replie else "▾ ") + nom_lieu, 8, StyleMenu.OR)   # Nom doré avec flèche.
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL         # Pousse le compteur tout à droite.
	nom.clip_text = true                                         # Coupe proprement si trop long.
	nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS # Ajoute « ... » si coupé.
	ligne.add_child(nom)                                         # Ajoute le nom du lieu.
	var compte := StyleMenu.texte("%d / %d" % [int(lieu["terminees"]), int(lieu["total"])], 7, StyleMenu.TEXTE_PALE)   # Compteur « terminées / total ».
	compte.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT     # Aligné à droite.
	ligne.add_child(compte)                                      # Ajoute le compteur.
	return ligne                                                 # Renvoie l'en-tête complet.


# Style d'une ligne de la liste de gauche (même marge choisie ou non, pour que rien ne bouge).
func _style_ligne_liste(choisie: bool) -> StyleBox:
	var s: StyleBox = StyleMenu.carte(true, true, 3.0) if choisie else StyleBoxEmpty.new()   # Carte dorée si choisie, sinon vide.
	s.content_margin_left = 10.0                                 # Retrait à gauche sous le lieu.
	s.content_margin_right = 4.0                                 # Marge droite constante.
	s.content_margin_top = 3.0                                   # Marge haute constante.
	s.content_margin_bottom = 3.0                                # Marge basse constante.
	return s                                                     # Renvoie le style.


# Une ligne de quête dans la colonne de gauche (en retrait, une seule ligne, dorée si choisie).
func _ligne_liste_quete(id: String, choisie: bool, rang: int) -> PanelContainer:
	var donnees := Quetes.fiche(id)                              # Les données de la quête.
	var f := PanelContainer.new()                                # Le fond de la ligne.
	f.add_theme_stylebox_override("panel", _style_ligne_liste(choisie))   # Fond StyleMenu.carte(true, true) si choisie.
	f.mouse_filter = Control.MOUSE_FILTER_STOP                   # Cliquable à la souris.
	f.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _selectionner(rang))   # Clic : choisit cette quête.
	var t := StyleMenu.texte(str(donnees.get("titre", id)), 8, StyleMenu.OR if choisie else StyleMenu.TEXTE)   # Titre doré si choisi.
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL           # Remplit la largeur disponible.
	t.clip_text = true                                           # Reste toujours sur une ligne.
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # Ajoute « ... » si le titre est trop long.
	f.add_child(t)                                               # Ajoute le titre.
	return f                                                     # Renvoie la ligne.


# Une ligne de lien dans la colonne de gauche (nom + palier sans chiffre, dorée si choisie).
func _ligne_liste_lien(nom: String, choisie: bool, rang: int) -> PanelContainer:
	var f := PanelContainer.new()                                # Le fond de la ligne.
	f.add_theme_stylebox_override("panel", _style_ligne_liste(choisie))   # Fond StyleMenu.carte(true, true) si choisie.
	f.mouse_filter = Control.MOUSE_FILTER_STOP                   # Cliquable à la souris.
	f.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _selectionner(rang))   # Clic : choisit ce lien.
	var ligne := HBoxContainer.new()                             # Nom à gauche, palier à droite.
	ligne.add_theme_constant_override("separation", 4)           # Petit espace entre les deux.
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE             # Laisse passer le clic au panneau.
	f.add_child(ligne)                                           # Ajoute la ligne.
	var t := StyleMenu.texte(nom, 8, StyleMenu.OR if choisie else StyleMenu.TEXTE)   # Le nom du personnage.
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL           # Prend la place disponible.
	t.clip_text = true                                           # Une seule ligne.
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # Coupe avec « ... » si long.
	ligne.add_child(t)                                           # Ajoute le nom.
	var p := StyleMenu.texte(Amitie.palier(nom), 7, StyleMenu.TEXTE_PALE)   # Palier sans aucun chiffre.
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT          # Aligné à droite.
	ligne.add_child(p)                                           # Ajoute le palier.
	return f                                                     # Renvoie la ligne.


# Choisit directement une ligne (par clic souris).
func _selectionner(rang: int) -> void:
	choix = rang                                                 # Enregistre le rang choisi.
	remplir()                                                    # Met à jour le surlignage et la fiche droite.


# Affiche la fiche détaillée de la quête choisie à droite (ou le message d'aide si aucune).
func _afficher_detail_quete(id: String, aucune_dans_onglet: bool) -> void:
	_vider_etapes()                                              # Nettoie les anciennes étapes.
	if id == "":                                                 # Aucune quête visible :
		_entete_detail.visible = false                           #   cache le portrait et le titre,
		_detail_defile.visible = false                           #   cache les étapes,
		_detail_recompense.visible = false                       #   cache la récompense,
		vide_cadre.visible = true                                #   montre le texte d'aide.
		if aucune_dans_onglet:                                   # Onglet vraiment vide : garde les phrases d'aide.
			vide.text = "Rien en cours. Cherche un villageois avec un « ! » au-dessus de la tête." if onglet == EN_COURS else "Aucune quête terminée."
		else:                                                    # Lieux tous repliés : invite à déplier.
			vide.text = "Tous les lieux sont repliés. Appuie sur E pour déplier."
		return
	vide_cadre.visible = false                                   # Cache le texte d'aide.
	_entete_detail.visible = true                                # Montre l'en-tête portrait + titre.
	_detail_defile.visible = true                                # Montre les étapes.
	var donnees := Quetes.fiche(id)                              # Les données de la quête.
	var donneur := str(donnees.get("donneur", "?"))              # Qui l'a donnée.
	var lieu := str(donnees.get("lieu", "Valcreux"))             # Le lieu de la quête.
	_dessiner_portrait(donneur)                                  # Dessine le portrait du donneur.
	_detail_titre.text = str(donnees.get("titre", id))           # Le titre de la quête.
	_detail_sous_titre.text = "Donnée par %s · %s" % [donneur, lieu]   # Sous-titre pâle.
	var etapes: Array = donnees.get("etapes", [])                # Toutes les étapes définies.
	var terminee := Quetes.est_terminee(id)                      # La quête est-elle finie ?
	var etape_actuelle := etapes.size() if terminee else Quetes.etape(id)   # Rang de l'étape actuelle.
	for i in etapes.size():                                      # Parcourt les étapes dans l'ordre :
		if not terminee and i > etape_actuelle:                  #   les étapes futures ne sont PAS montrées.
			break
		var finie := terminee or i < etape_actuelle              # Étape déjà accomplie ?
		var teinte: Color = StyleMenu.TEXTE_PALE if finie else StyleMenu.TEXTE   # Pâle si finie, clair sinon.
		var rangee := HBoxContainer.new()                        # Le signe à gauche, le texte à droite : les lignes suivantes restent alignées.
		rangee.add_theme_constant_override("separation", 4)      # Petit écart entre les deux.
		var signe := StyleMenu.texte("✓" if finie else "▸", 8, teinte)   # ✓ finie, ▸ actuelle.
		signe.custom_minimum_size.x = Reglages.police(8)         # Même largeur pour les deux signes.
		signe.size_flags_vertical = Control.SIZE_SHRINK_BEGIN    # En face de la première ligne.
		rangee.add_child(signe)
		var l := StyleMenu.texte(str(etapes[i].get("objectif", "")), 8, teinte)   # Le texte de l'étape.
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART         # Revient à la ligne proprement.
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL       # Remplit la largeur de la carte.
		rangee.add_child(l)
		_detail_etapes.add_child(rangee)                         # Ajoute l'étape à droite.
	var recompense := str(donnees.get("recompense", ""))         # Récompense annoncée (ou vide).
	_detail_recompense.visible = recompense != ""                # Cachée si aucune récompense annoncée.
	_detail_recompense.text = ("Récompense : " + recompense) if recompense != "" else ""   # Texte doré tout en bas.


# Affiche la fiche d'un personnage dans l'onglet « Liens » à droite (jamais de chiffre).
func _afficher_detail_lien(nom: String) -> void:
	_vider_etapes()                                              # Nettoie les anciens textes.
	_detail_recompense.visible = false                           # Pas de récompense dans les liens.
	_detail_recompense.text = ""                                 # Vide le texte caché.
	if nom == "":                                                # Personne dans la liste :
		_entete_detail.visible = false                           #   cache le portrait,
		_detail_defile.visible = false                           #   cache le corps,
		vide_cadre.visible = true                                #   montre le texte d'aide.
		vide.text = "Personne rencontré ici." if filtre_lieu != "" else "Tu n'as encore parlé à personne."
		return
	vide_cadre.visible = false                                   # Cache le texte d'aide.
	_entete_detail.visible = true                                # Montre l'en-tête portrait + nom.
	_detail_defile.visible = true                                # Montre le lien et sa phrase.
	var p := Amitie.palier(nom)                                  # Le palier du lien (« Connaissance », « Ami »...).
	_dessiner_portrait(nom)                                      # Dessine le portrait du personnage.
	_detail_titre.text = nom                                     # Le nom du personnage.
	_detail_sous_titre.text = "Lien : " + p                      # Le palier en sous-titre pâle.
	var phrase := StyleMenu.texte(str(Amitie.PHRASES.get(p, "")), 8, StyleMenu.TEXTE)   # La phrase du lien (sans chiffre).
	phrase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART        # Revient à la ligne proprement.
	phrase.size_flags_horizontal = Control.SIZE_EXPAND_FILL      # Remplit la largeur.
	_detail_etapes.add_child(phrase)                             # Ajoute la phrase dans la fiche.


# Vide les étapes/textes de la fiche droite.
func _vider_etapes() -> void:
	for c in _detail_etapes.get_children():                      # Chaque enfant actuel :
		c.queue_free()                                           #   est supprimé.


# Cherche le dossier d'apparence d'un PNJ (d'abord dans la carte active, sinon dans le répertoire connu).
func _dossier_pnj(nom: String) -> String:
	for noeud in get_tree().get_nodes_in_group("pnj"):           # Cherche parmi les villageois présents.
		if noeud is Pnj and noeud.nom_affiche == nom and noeud.dossier_apparence != "":
			return noeud.dossier_apparence                       # Trouvé sur la carte actuelle.
	if PORTRAITS_PNJ.has(nom):                                   # Sinon dans la table des villageois connus :
		var dossier := "res://assets/graphismes/lpc/personnages/pnj/%s/standard" % PORTRAITS_PNJ[nom]   # Chemin LPC.
		if ResourceLoader.exists(dossier + "/walk/010_body.png") or not Array(ResourceLoader.list_directory(dossier + "/walk")).is_empty():
			return dossier                                       # Dossier valide.
	return ""                                                    # Apparence inconnue : repli sur l'initiale.


# Dessine le portrait du personnage (comme CarteMembre) ou la première lettre de son nom si inconnu.
func _dessiner_portrait(nom: String) -> void:
	for c in _portrait_zone.get_children():                      # Retire l'ancien dessin (sauf la lettre).
		if c != _portrait_lettre:
			c.queue_free()
	var dossier := _dossier_pnj(nom)                             # Cherche le dossier d'apparence.
	if dossier == "":                                            # Pas d'apparence connue :
		_portrait_lettre.visible = true                          #   montre l'initiale dans la case.
		_portrait_lettre.text = nom.left(1).to_upper() if nom != "" else "?"   # Première lettre en majuscule.
		return
	_portrait_lettre.visible = false                             # Cache la lettre.
	var a := Apparence.new()                                     # Crée l'apparence LPC (comme CarteMembre).
	a.charger(dossier)                                           # Charge les calques du villageois.
	a.arreter(Vector2i.DOWN)                                     # Immobile, tourné de face.
	a.scale = Vector2(1.2, 1.2)                                  # Grossit légèrement pour cadrer tête et épaules.
	a.position = Vector2(TAILLE_PORTRAIT / 2.0, TAILLE_PORTRAIT + 4.0)   # Centre dans la case 48 x 48.
	_portrait_zone.add_child(a)                                  # Ajoute le portrait.


# ------------------------------------------------------------------ PLACE ET ACTIONS

func _process(_delta: float) -> void:
	GrandMenu.placer(self, cadre, 4.0, false)                    # Tout l'écran sous la bande, réduit si besoin.
	pieces.text = "● %d pièces" % EtatHeros.pieces              # Les pièces du héros, au bord droit de la fenêtre.
	pieces.reset_size()
	pieces.position = Vector2(cadre.position.x + cadre.size.x * cadre.scale.x - pieces.size.x - 4.0, maxf(0.0, cadre.position.y - pieces.size.y))


# Change d'onglet (en cours / terminées / liens).
func changer_onglet(nouvel: String) -> void:
	onglet = nouvel                                              # Retient le nouvel onglet.
	choix = 0                                                    # Revient au début de la liste.
	remplir()                                                    # Met à jour la liste et la fiche.
	defile.scroll_vertical = 0                                   # Remonte le défilement en haut.


# Replie ou déplie un lieu dans les onglets de quêtes.
func basculer_lieu(nom_lieu: String) -> void:
	if nom_lieu == "":                                           # Nom vide : rien à faire.
		return
	lieux_replies[nom_lieu] = not lieux_replies.get(nom_lieu, false)   # Inverse l'état replié.
	_dernier_lieu = nom_lieu                                     # Retient le dernier lieu touché.
	remplir()                                                    # Met à jour la liste et la fiche.


# Onglet « Liens » : passe au filtre suivant (partout → 1er lieu → ... → partout).
func changer_filtre() -> void:
	var filtres: Array = [""] + Amitie.lieux_connus()            # "" = partout, puis chaque lieu de rencontre.
	filtre_lieu = filtres[(filtres.find(filtre_lieu) + 1) % filtres.size()]   # Passe au filtre suivant.
	choix = 0                                                    # Revient au début de la liste.
	remplir()                                                    # Met à jour la liste et la fiche.


# Choisit la quête suivante / précédente, et fait défiler pour la montrer.
func choisir(sens: int) -> void:
	var n := quetes_montrees().size()                            # Nombre d'éléments visibles.
	if n == 0:                                                   # Liste vide : rien à choisir.
		return
	choix = clampi(choix + sens, 0, n - 1)                       # Déplace le curseur sans sortir.
	remplir()                                                    # Met à jour la liste et la fiche droite.
	await get_tree().process_frame                               # Attend que les lignes aient leur taille.
	if is_inside_tree() and choix < fiches.size():               # Si toujours ouvert :
		defile.ensure_control_visible(fiches[choix])             #   fait défiler la colonne de gauche.


# Ferme le journal : le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():                                     # Déjà fermé : rien à faire.
		return
	get_tree().paused = _pause_avant                             # Rétablit la pause précédente.
	if not GrandMenu.changement:                                 # (pas de bruit en changeant d'onglet)
		Boutique.jouer_son(self, "livre_fermer")                 # Le bruit du livre qui se ferme.
	ferme.emit()                                                 # Prévient ceux qui attendaient la fermeture.
	get_parent().remove_child(self)                              # Quitte l'écran tout de suite...
	queue_free()                                                 # ... et disparaît.


func _input(event: InputEvent) -> void:
	if not is_inside_tree():                                     # Pas dans l'arbre : ignore.
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return                                                   # Souris gérée par les contrôles.
	if GrandMenu.touche(self, event, GrandMenu.JOURNAL):         # Tab / raccourcis du grand menu.
		return
	if event.is_action_pressed("journal") or event.is_action_pressed("annuler") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()                    # Consomme l'appui.
		fermer()                                                 # Ferme le journal.
		return
	if event.is_action_pressed("gauche"):                        # ← : onglet précédent.
		changer_onglet(ONGLETS[maxi(ONGLETS.find(onglet) - 1, 0)])
	elif event.is_action_pressed("droite"):                      # → : onglet suivant.
		changer_onglet(ONGLETS[mini(ONGLETS.find(onglet) + 1, ONGLETS.size() - 1)])
	elif event.is_action_pressed("haut", true):                  # ↑ : choix précédent.
		choisir(-1)
	elif event.is_action_pressed("bas", true):                   # ↓ : choix suivant.
		choisir(1)
	elif event.is_action_pressed("interagir"):                   # E : filtre dans Liens, sinon replier le lieu.
		if onglet == LIENS:                                      # Onglet Liens :
			changer_filtre()                                     #   change le filtre de lieu.
		else:                                                    # Onglet Quêtes :
			var ids := quetes_montrees()                         #   les quêtes visibles.
			if choix >= 0 and choix < ids.size():                #   Si une quête est choisie :
				basculer_lieu(str(Quetes.fiche(ids[choix]).get("lieu", "Valcreux")))   # Replie/déplie son lieu.
			elif _dernier_lieu != "" and lieux_replies.get(_dernier_lieu, false):
				basculer_lieu(_dernier_lieu)                     # Si tout est replié, déplie le dernier lieu.
	else:                                                        # Autre touche : ne la consomme pas.
		return
	get_viewport().set_input_as_handled()                        # Touche gérée.


# Si le journal disparaît autrement (fin d'un test...), le jeu ne reste pas en pause.
func _exit_tree() -> void:
	if is_inside_tree() and get_tree().paused and not _pause_avant:
		get_tree().paused = false                                # Reprend le jeu.
