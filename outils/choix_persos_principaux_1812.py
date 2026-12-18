# choix_persos_principaux_1812.py : maquettes du 18/12 pour « Les héros : Jin, Lysa, Sept, Maître Aldren » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_CHOIX = f.RACINE / "outils" / "choix_personnages"                    # Dossier des images de personnages fabriquées par Godot.
DOSSIER_PERSOS = f.IMAGES / "personnages"                                    # Dossier des variantes manga déjà générées dans le site.
DOSSIER_ALDRIC = (                                                           # Dossier des calques LPC de Maître Aldren (aldric) dans les assets.
	f.RACINE / "assets" / "graphismes" / "lpc" / "personnages" / "pnj" / "aldric" / "standard" / "walk"
)
CAPTURE_VALCREUX = f.RACINE / "captures" / "jour_valcreux_pont.png"          # Vraie capture de Valcreux utilisée en fond de scène.
DOSSIER_DEST = f.IMAGES / "persos_principaux"                                # Dossier cible des images copiées et découpées pour cette page.

COPIES_CHOIX = ("jin_A.png", "lysa_C.png", "sept_AB1.png")                   # Rappels des trois tenues déjà choisies sur le site.
COPIES_MANGA = (                                                             # Variantes plus « manga » pour Jin, Lysa et Sept.
	"jin_manga_A.png", "jin_manga_B.png", "jin_manga_C.png",                 # Les trois variantes manga de Jin.
	"lysa_manga_A.png", "lysa_manga_B.png", "lysa_manga_C.png",              # Les trois variantes manga de Lysa.
	"sept_manga_A.png", "sept_manga_B.png", "sept_manga_C.png",              # Les trois variantes manga de Sept.
)
CALQUES_ALDRIC = (                                                           # Ordre d'empilement des calques LPC de Maître Aldren.
	"100 shadow.png", "010 body.png", "015 feet.png", "020 legs.png",        # Ombre au sol, corps, bottes et pantalon.
	"030 torso.png", "100 head.png", "101 face.png", "120 hair.png",         # Tunique, tête, visage et cheveux/barbe.
)


# Découpe le buste et le visage depuis un sprite 256 x 256 pour créer son portrait de dialogue.
def _creer_portrait(src_png, dest_png) -> None:                              # Fabrique un portrait carré net à partir d'un sprite de face.
	from PIL import Image                                                    # Import local de Pillow pour découper en pixel art.
	if not src_png.exists():                                                 # Vérifie que le sprite source est bien présent.
		return                                                               # Abandonne sans erreur si le fichier manque encore.
	img = Image.open(src_png).convert("RGBA")                                # Ouvre le sprite en RGBA avec transparence.
	buste = img.crop((56, 24, 200, 168))                                     # Cadre la tête et les épaules au centre du sprite.
	buste.resize((128, 128), Image.NEAREST).save(dest_png)                   # Enregistre le portrait en gardant les pixels nets.


# Assemble les calques LPC d'Aldric (Maître Aldren) de face en 256 x 256.
def _fabriquer_aldren() -> None:                                             # Crée le sprite de Maître Aldren depuis les vrais calques du jeu.
	from PIL import Image                                                    # Import local de Pillow pour superposer les calques.
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64 x 64 pour une vignette LPC.
	charge = False                                                           # Indique si au moins un calque a été trouvé.
	for nom in CALQUES_ALDRIC:                                               # Parcourt chaque calque dans l'ordre du bas vers le haut.
		chemin = DOSSIER_ALDRIC / nom                                        # Chemin complet du fichier PNG du calque.
		if chemin.exists():                                                  # Vérifie l'existence du calque sur le disque.
			planche = Image.open(chemin).convert("RGBA")                     # Charge la planche complète de marche.
			vignette = planche.crop((0, 128, 64, 192))                       # Découpe la pose immobile de face (colonne 0, rangée 2).
			toile.alpha_composite(vignette)                                  # Superpose le calque sur la toile.
			charge = True                                                    # Confirme qu'un calque valide a été ajouté.
	if charge:                                                               # Enregistre seulement si le sprite a bien été assemblé.
		sortie = DOSSIER_DEST / "aldren_sprite.png"                          # Chemin de sortie du sprite d'Aldren.
		toile.resize((256, 256), Image.NEAREST).save(sortie)                 # Agrandit x4 sans flou comme les autres personnages.
		_creer_portrait(sortie, DOSSIER_DEST / "aldren_portrait.png")        # Crée aussi le portrait de dialogue d'Aldren.


# Copie toutes les vraies images du jeu et prépare les portraits de dialogue dans images/persos_principaux/.
def images() -> None:                                                        # Fonction appelée par fabriquer_choix.py avant de générer le HTML.
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_VALCREUX.exists():                                            # Vérifie que la capture de Valcreux existe bien.
		(DOSSIER_DEST / "fond_valcreux.png").write_bytes(                    # Copie la capture de Valcreux dans le dossier du site.
			CAPTURE_VALCREUX.read_bytes()                                    # Lecture brute des octets du PNG.
		)                                                                    # Fin de la copie du fond.
	for nom in COPIES_CHOIX:                                                 # Copie les 3 tenues déjà choisies (Jin A, Lysa C, Sept AB1).
		src = DOSSIER_CHOIX / nom                                            # Chemin source dans outils/choix_personnages/.
		if src.exists():                                                     # Vérifie que l'image Godot existe.
			dest = DOSSIER_DEST / nom                                        # Chemin destination dans images/persos_principaux/.
			dest.write_bytes(src.read_bytes())                               # Copie le PNG tel quel.
	for nom in COPIES_MANGA:                                                 # Copie les 9 variantes manga et crée leur portrait.
		src = DOSSIER_PERSOS / nom                                           # Chemin source dans images/personnages/.
		if src.exists():                                                     # Vérifie que l'image manga a déjà été générée.
			dest = DOSSIER_DEST / nom                                        # Chemin destination dans images/persos_principaux/.
			dest.write_bytes(src.read_bytes())                               # Copie le sprite manga.
			portrait_nom = nom.replace(".png", "_portrait.png")              # Nom du fichier portrait associé au sprite.
			_creer_portrait(dest, DOSSIER_DEST / portrait_nom)               # Découpe et enregistre le portrait de dialogue.
	_fabriquer_aldren()                                                      # Assemble le sprite et le portrait de Maître Aldren.


# Dessine une fiche personnage complète : badge, sprite, rappel éventuel et boîte de dialogue avec portrait.
def _carte_perso(x: int, fiche: dict) -> str:                                # Construit la colonne HTML d'un des 4 personnages en 960 x 540.
	rappel_html = ""                                                         # Bloc optionnel affichant le rappel du choix précédent.
	if fiche.get("rappel_img"):                                              # Ajoute la vignette de rappel pour Jin A, Lysa C et Sept AB1.
		rappel_html = (                                                      # Petit cadre en haut à droite du sprite.
			f'<div style="position:absolute;right:6px;top:4px;padding:3px;'  # Positionnement discret dans le coin.
			f'background:rgba(18,15,26,.92);border:1px solid {f.BORD};'      # Fond sombre et bord discret du jeu.
			f'border-radius:6px;text-align:center">'                         # Coins arrondis et texte centré.
			f'<img src="images/persos_principaux/{fiche["rappel_img"]}" '    # Image du choix déjà validé.
			f'alt="{fiche["rappel_nom"]}" style="width:42px;height:42px;'    # Taille compacte pour comparer sans gêner.
			f'display:block;image-rendering:pixelated">'                     # Rendu pixel art net.
			f'<span style="font-size:10px;color:{f.OR2};font-weight:700">'   # Étiquette courte du rappel.
			f'{fiche["rappel_nom"]}</span></div>'                            # Ex. « Rappel A », « Rappel C », « Rappel AB1 ».
		)                                                                    # Fin du bloc rappel.
	note_claude = ""                                                         # Pastille « proposé par Claude » si la bible le mentionne.
	if fiche.get("claude"):                                                  # Affiche l'indication exigée dès qu'un point vient de Claude.
		note_claude = (                                                      # Petit bandeau discret sous le nom.
			f'<div style="font-size:10px;color:{f.OR2};margin-top:2px">'     # Couleur dorée claire et lisible.
			f'{fiche["claude"]}</div>'                                       # Texte court précisant « proposé par Claude ».
		)                                                                    # Fin de la pastille Claude.
	return (                                                                 # Colonne complète du personnage (225 px de large).
		f'<div style="position:absolute;left:{x}px;top:48px;width:225px;'    # Position horizontale de la colonne.
		f'height:402px;background:rgba(18,15,26,.78);'                       # Fond sombre semi-transparent sur la capture.
		f'border:2px solid {f.BORD};border-radius:8px;overflow:hidden">'     # Cadre propre aligné sur StyleMenu.
		f'<div style="padding:6px 8px;background:rgba(28,23,38,.95);'        # En-tête de la fiche personnage.
		f'border-bottom:1px solid {f.BORD};text-align:center">'              # Séparateur fin sous le titre.
		f'<div style="font-size:14px;font-weight:700;color:{f.OR2}">'        # Nom du personnage et élément visible au Ch. 1.
		f'{fiche["titre"]}</div>{note_claude}</div>'                         # Affiche le titre et l'éventuelle mention Claude.
		f'<div style="position:relative;height:158px;display:flex;'          # Zone d'affichage du sprite de face.
		f'align-items:center;justify-content:center">'                       # Centre le sprite horizontalement et verticalement.
		f'<img src="images/persos_principaux/{fiche["sprite"]}" '            # Vrai sprite LPC 256 x 256.
		f'alt="{fiche["nom"]}" style="width:144px;height:144px;'             # Taille adaptée à la colonne.
		f'image-rendering:pixelated">{rappel_html}</div>'                    # Garde le pixel art net et ajoute le rappel.
		f'<div style="margin:0 8px 8px;padding:7px;background:#1c1726;'      # Mini-boîte de dialogue fidèle à boite_dialogue.gd.
		f'border:2px solid {f.OR};border-radius:6px;height:178px;'           # Bord doré et hauteur fixe pour aligner les 4 cartes.
		f'box-sizing:border-box;display:flex;flex-direction:column;gap:5px">'# Empilement titre + contenu dialogue.
		f'<div style="font-size:12px;font-weight:700;color:{f.OR2};'         # Nom de celui qui parle en haut de la boîte.
		f'border-bottom:1px solid {f.OR};padding-bottom:2px">'               # Fin trait doré sous le nom comme dans le jeu.
		f'{fiche["nom"]} · Portrait &amp; réplique</div>'                    # Rappel que le portrait va à gauche du dialogue.
		f'<div style="display:flex;gap:7px;align-items:flex-start">'         # Ligne portrait à gauche + texte à droite.
		f'<img src="images/persos_principaux/{fiche["portrait"]}" '          # Portrait de dialogue découpé du sprite.
		f'alt="Portrait {fiche["nom"]}" style="width:54px;height:54px;'      # Boîte carrée façon TAILLE_PORTRAIT.
		f'flex-shrink:0;background:#120f1a;border:2px solid {f.BORD};'       # Fond sombre et cadre du portrait.
		f'border-radius:4px;image-rendering:pixelated">'                     # Pixels nets dans le portrait.
		f'<div style="font-size:11px;line-height:1.32;color:{f.ENCRE}">'     # Texte de dialogue et traits tirés de la bible.
		f'{fiche["dialogue"]}</div></div>'                                   # Fin du bloc portrait + texte.
		f'<div style="margin-top:auto;font-size:10px;color:#b8afc7;'         # Légende courte tout en bas de la boîte.
		f'border-top:1px solid {f.BORD};padding-top:3px">'                   # Trait discret au-dessus de la légende.
		f'{fiche["legende"]}</div></div></div>'                              # Affiche la légende courte de la variante.
	)                                                                        # Fin de la carte HTML du personnage.


# Compose l'écran complet 960 x 540 pour une proposition A, B ou C.
def _maquette(bandeau: str, fiches: list, pied: str) -> str:                 # Assemble le fond de Valcreux, le bandeau, les 4 fiches et le pied.
	fond = (                                                                 # Vraie capture de Valcreux en fond de maquette.
		'<img src="images/persos_principaux/fond_valcreux.png" '             # Image copiée depuis captures/jour_valcreux_pont.png.
		'alt="Valcreux" style="position:absolute;inset:0;width:100%;'        # Remplit tout le cadre 960 x 540.
		'height:100%;object-fit:cover;image-rendering:pixelated">'           # Conserve le rendu pixel art net.
	)                                                                        # Fin de l'image de fond.
	voile = '<div style="position:absolute;inset:0;background:rgba(10,7,16,.55)"></div>'   # Voile léger pour garder les cartes lisibles.
	haut = (                                                                 # Bandeau supérieur avec le titre de la proposition.
		f'<div style="position:absolute;left:12px;right:12px;top:10px;'      # Marges alignées sur les 4 colonnes.
		f'padding:6px 12px;background:rgba(18,15,26,.92);'                   # Fond sombre lisible.
		f'border:2px solid {f.OR};border-radius:8px;font-size:13px;'         # Bordure dorée du jeu.
		f'font-weight:700;color:{f.OR2};text-align:center">{bandeau}</div>'  # Texte du bandeau centré.
	)                                                                        # Fin du bandeau haut.
	colonnes = "".join(                                                      # Place les 4 personnages côte à côte.
		_carte_perso(12 + i * 237, fiche) for i, fiche in enumerate(fiches)  # Espacement régulier (4 x 225 + 3 x 12).
	)                                                                        # Fin de la rangée des 4 personnages.
	bas = (                                                                  # Bandeau inférieur rappelant la légende et les règles d'Issouf.
		f'<div style="position:absolute;left:12px;right:12px;bottom:10px;'   # Collé en bas de l'écran 960 x 540.
		f'padding:6px 12px;background:rgba(18,15,26,.92);'                   # Fond sombre cohérent avec le reste.
		f'border:2px solid {f.BORD};border-radius:8px;font-size:11px;'       # Bord discret et texte lisible.
		f'line-height:1.35;color:{f.ENCRE}">{pied}</div>'                    # Contenu du pied de page.
	)                                                                        # Fin du bandeau bas.
	return f.ecran(fond + voile + haut + colonnes + bas, "#1f3322", voile=False)   # Renvoie la maquette complète dans le gabarit commun.


# Renvoie la page « Les héros : Jin, Lysa, Sept, Maître Aldren » pour le site des choix.
def pages() -> list:                                                         # Fonction appelée par fabriquer_choix.py pour lister les pages.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	regles_issouf = (                                                        # Rappel des règles d'Issouf exigé sur la page.
		"Règles d'Issouf : villages et cartes jamais vides (plantes et décor partout) · "
		"grandes villes en 2 ou 3 cartes (quartiers) · rues larges · "
		"tout ce qui vient de « proposé par Claude » dans la bible est marqué ainsi."
	)                                                                        # Fin du rappel des règles.
	fiches_a = [                                                             # Proposition A : style manga shōnen vif.
		{
			"nom": "Jin",
			"titre": "Jin · Feu",
			"claude": "Lieu &amp; tic proposés par Claude",
			"sprite": "jin_manga_A.png",
			"portrait": "jin_manga_A_portrait.png",
			"rappel_img": "jin_A.png",
			"rappel_nom": "Rappel A",
			"dialogue": "« Je serai rang S avant toi ! » Réajuste son foulard rouge (proposé par Claude).",
			"legende": "Veste rouge, bandeau noir, gros sac carré.",
		},
		{
			"nom": "Lysa Corvain",
			"titre": "Lysa · Ombre",
			"claude": "Moment pluie proposé par Claude",
			"sprite": "lysa_manga_A.png",
			"portrait": "lysa_manga_A_portrait.png",
			"rappel_img": "lysa_C.png",
			"rappel_nom": "Rappel C",
			"dialogue": "Garde sa capuche marine tout le Ch. 1. Tend sa 2e cape sèche à Sept (proposé par Claude).",
			"legende": "Capuche marine, écharpe charbon, brassards.",
		},
		{
			"nom": "Sept",
			"titre": "Sept · Plante",
			"claude": "Lieu, Plante &amp; tic proposés par Claude",
			"sprite": "sept_manga_A.png",
			"portrait": "sept_manga_A_portrait.png",
			"rappel_img": "sept_AB1.png",
			"rappel_nom": "Rappel AB1",
			"dialogue": "Penche la tête et touche sa manche près d'une Brèche. « Découvertes » (proposé par Claude).",
			"legende": "Longs cheveux blancs, yeux dorés, surjupe verte.",
		},
		{
			"nom": "Maître Aldren",
			"titre": "Maître Aldren · Terre",
			"claude": "Tic &amp; pain tiède proposés par Claude",
			"sprite": "aldren_sprite.png",
			"portrait": "aldren_portrait.png",
			"dialogue": "Tapote deux fois le pommeau de son épée ; glisse du pain tiède au départ (proposé par Claude).",
			"legende": "Ancien Arpenteur retiré à Valcreux (sprite LPC).",
		},
	]                                                                        # Fin des 4 fiches de la proposition A.
	fiches_b = [                                                             # Proposition B : style manga contrasté et cape.
		{
			"nom": "Jin",
			"titre": "Jin · Feu",
			"claude": "Lieu &amp; tic proposés par Claude",
			"sprite": "jin_manga_B.png",
			"portrait": "jin_manga_B_portrait.png",
			"rappel_img": "jin_A.png",
			"rappel_nom": "Rappel A",
			"dialogue": "« J'ai pris une Potion d'Anselme en trop, au cas où ! » (moment proposé par Claude).",
			"legende": "Veste charbon sur blanc, mèche carotte, foulard rouge.",
		},
		{
			"nom": "Lysa Corvain",
			"titre": "Lysa · Ombre",
			"claude": "Moment pluie proposé par Claude",
			"sprite": "lysa_manga_B.png",
			"portrait": "lysa_manga_B_portrait.png",
			"rappel_img": "lysa_C.png",
			"rappel_nom": "Rappel C",
			"dialogue": "Vérifie la corde de son arc avant chaque lieu sombre ; secrète mais chaleureuse.",
			"legende": "Tabard marine, gants de cuir, cape unie.",
		},
		{
			"nom": "Sept",
			"titre": "Sept · Plante",
			"claude": "Lieu, Plante &amp; tic proposés par Claude",
			"sprite": "sept_manga_B.png",
			"portrait": "sept_manga_B_portrait.png",
			"rappel_img": "sept_AB1.png",
			"rappel_nom": "Rappel AB1",
			"dialogue": "Éveillée sur des feuilles luminescentes près du chiffre VII ; douce et curieuse.",
			"legende": "Queue de cheval blanche, robe fendue, châle vert.",
		},
		{
			"nom": "Maître Aldren",
			"titre": "Maître Aldren · Terre",
			"claude": "Tic &amp; pain tiède proposés par Claude",
			"sprite": "aldren_sprite.png",
			"portrait": "aldren_portrait.png",
			"dialogue": "« Les auberges de la ville volent les voyageurs. » Père adoptif et mentor (proposé par Claude).",
			"legende": "Tenue sobre de Valcreux et portrait de dialogue.",
		},
	]                                                                        # Fin des 4 fiches de la proposition B.
	fiches_c = [                                                             # Proposition C : style manga voyageur et liserés.
		{
			"nom": "Jin",
			"titre": "Jin · Feu",
			"claude": "Lieu &amp; tic proposés par Claude",
			"sprite": "jin_manga_C.png",
			"portrait": "jin_manga_C_portrait.png",
			"rappel_img": "jin_A.png",
			"rappel_nom": "Rappel A",
			"dialogue": "Bourru et têtu, mais d'une loyauté sans faille dos à dos au Relais (lieu proposé par Claude).",
			"legende": "Cape bordeaux usée, tunique lacée, foulard rouge.",
		},
		{
			"nom": "Lysa Corvain",
			"titre": "Lysa · Ombre",
			"claude": "Moment pluie proposé par Claude",
			"sprite": "lysa_manga_C.png",
			"portrait": "lysa_manga_C_portrait.png",
			"rappel_img": "lysa_C.png",
			"rappel_nom": "Rappel C",
			"dialogue": "Éclaireuse d'élite rencontrée au Puits aux Rats ; capuche marine et liseré or.",
			"legende": "Cape marine à liseré or, yeux dorés, cuir sombre.",
		},
		{
			"nom": "Sept",
			"titre": "Sept · Plante",
			"claude": "Lieu, Plante &amp; tic proposés par Claude",
			"sprite": "sept_manga_C.png",
			"portrait": "sept_manga_C_portrait.png",
			"rappel_img": "sept_AB1.png",
			"rappel_nom": "Rappel AB1",
			"dialogue": "Note chaque petite découverte du quotidien dans le journal (proposé par Claude).",
			"legende": "Cheveux blancs lâchés, cape forêt, ceinture jaune.",
		},
		{
			"nom": "Maître Aldren",
			"titre": "Maître Aldren · Terre",
			"claude": "Tic &amp; pain tiède proposés par Claude",
			"sprite": "aldren_sprite.png",
			"portrait": "aldren_portrait.png",
			"dialogue": "Rude à l'entraînement mais protecteur ; remet l'Épée Scellée à la fin de l'Acte IV.",
			"legende": "Ancien Arpenteur (Aldric LPC) + portrait encadré.",
		},
	]                                                                        # Fin des 4 fiches de la proposition C.
	return [{                                                                # Renvoie la liste contenant cette unique page du site.
		"id": "persos_principaux",                                           # Identifiant unique de la page dans le site des choix.
		"nom": "Les héros : Jin, Lysa, Sept, Maître Aldren",                 # Nom court affiché dans la navigation du site.
		"titre": "Les héros : Jin, Lysa, Sept, Maître Aldren",               # Grand titre affiché en haut de la page.
		"intro": (                                                           # Texte d'introduction avec rappels, manga et règles d'Issouf.
			"Rappel des choix déjà validés : Jin A, Lysa C, Sept AB1. "      # Rappel explicite des trois choix précédents.
			"Voici trois variantes plus « manga » (étape Personnages choisis) avec leur portrait de dialogue "
			"et leur sprite sur un décor vivant de Valcreux, accompagnés de Maître Aldren. "
			"Tu peux choisir A, B, C ou les mélanger en remarque. "          # Indique qu'on peut mélanger librement.
			+ regles_issouf                                                  # Ajoute les règles d'Issouf et la mention Claude.
		),                                                                   # Fin de l'introduction.
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(                                                               # Proposition A.
				"A",                                                         # Lettre de la proposition.
				"Variante A · Manga shōnen vif",                             # Titre de la proposition A.
				"Jin en veste rouge à bandeau noir, Lysa en capuche marine et écharpe charbon, "
				"Sept à longs cheveux blancs et surjupe verte, plus Maître Aldren. "
				"Les points notés « proposé par Claude » dans la bible sont indiqués sur chaque fiche.",
				_maquette("A · Manga shōnen vif (rappel : Jin A · Lysa C · Sept AB1)", fiches_a, regles_issouf),
			),                                                               # Fin de la proposition A.
			p(                                                               # Proposition B.
				"B",                                                         # Lettre de la proposition.
				"Variante B · Manga contrasté &amp; cape",                   # Titre de la proposition B.
				"Jin en veste charbon et chemise blanche, Lysa en tabard marine et gants de cuir, "
				"Sept en queue de cheval et châle vert, plus Maître Aldren. "
				"Tu peux mélanger le sprite d'une lettre et le portrait ou la tenue d'une autre.",
				_maquette("B · Manga contrasté &amp; cape (rappel : Jin A · Lysa C · Sept AB1)", fiches_b, regles_issouf),
			),                                                               # Fin de la proposition B.
			p(                                                               # Proposition C.
				"C",                                                         # Lettre de la proposition.
				"Variante C · Manga voyageur &amp; liserés",                 # Titre de la proposition C.
				"Jin en cape bordeaux usée, Lysa en cape marine à liseré or et yeux dorés, "
				"Sept en cape forêt et ceinture jaune, plus Maître Aldren. "
				"Toutes les propositions sont prêtes à être mélangées selon tes préférences.",
				_maquette("C · Manga voyageur &amp; liserés (rappel : Jin A · Lysa C · Sept AB1)", fiches_c, regles_issouf),
			),                                                               # Fin de la proposition C.
		],                                                                   # Fin de la liste des propositions.
	}]                                                                       # Fin du retour de pages().
