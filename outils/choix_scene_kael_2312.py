# choix_scene_kael_2312.py : page « La trahison de Kael » (23/12) : le DÉCOUPAGE en images fixes, 3 propositions A, B, C.
# Les images sont dessinées par outils/scenes/dessiner_kael_decoupage.py (rien n'est animé, rien n'est dans le jeu).

import importlib.util                                                        # Pour charger le script de dessin (dossier voisin).
from pathlib import Path                                                     # Chemins de fichiers.
import fabriquer_choix as f                                                  # Gabarits communs du site des choix.


# Fabrique les images clés du découpage.
def images() -> None:
	chemin = Path(__file__).resolve().parent / "scenes" / "dessiner_kael_decoupage.py"   # Le script de dessin.
	spec = importlib.util.spec_from_file_location("dessiner_kael_decoupage", chemin)     # Chargé par son chemin.
	module = importlib.util.module_from_spec(spec)
	spec.loader.exec_module(module)
	module.fabriquer()                                                       # Dessine et enregistre tout.


# Les découpages : (image, titre du moment, durée en secondes, ce qui bouge, la caméra, le son).
DECOUPAGES = {
	"A": [   # Le film : on voit tout le lieu, puis la caméra se resserre.
		("effondrement", "Le plafond craque", 7, "Des pierres tombent, la poussière monte, le groupe recule.", "Plan large, la caméra tremble.", "Grondement, puis éboulis."),
		("nid", "Le nid s'ouvre", 7, "Le mur cède ; squelettes, araignées et chauves-souris en sortent.", "Elle glisse vers le trou.", "Craquement, cris, cliquetis d'os."),
		("fuite", "Ils courent", 7, "Kael file en tête vers le porche, les autres suivent ; le héros retient les bêtes.", "Elle suit les fuyards de côté.", "Pas qui courent, souffles."),
		("levier", "Le levier", 6, "La main de Kael hésite, puis abaisse le levier.", "Gros plan fixe.", "Grincement de fer, puis la chaîne se dévide."),
		("herse", "La herse tombe", 6, "La grille descend ; le héros s'élance, trop tard.", "Plan serré sur la grille, secousse au choc.", "Grand fracas de fer, puis silence."),
		("yeux_kael", "Le regard de Kael", 5, "Ses yeux tremblent, une goutte de sueur coule.", "Bande serrée sur les yeux, lente avancée.", "Un battement de cœur."),
		("brenna", "Brenna baisse les yeux", 7, "L'ombre des barreaux passe, elle baisse lentement les paupières.", "Gros plan qui ne bouge pas.", "Un souffle coupé, plus de musique."),
		("choix", "Ton choix", 6, "Le héros serre les barreaux ; les deux réponses apparaissent.", "De face, derrière la grille.", "Gouttes d'eau au loin (le temps attend le joueur)."),
		("dallage", "Le sol cède", 8, "Juste après les vagues d'ennemis jouées par le joueur, les dalles se fendent sous ses pieds.", "Elle recule et tremble de plus en plus.", "Pierre qui craque, grondement sourd."),
		("chute", "La chute", 9, "Il tombe ; les rochers défilent, des racines lumineuses approchent.", "Grand décor vertical qui défile.", "Vent, puis le noir et un tintement de cristal."),
	],
	"B": [   # Les regards : presque tout en gros plans et en silences.
		("effondrement", "Le plafond craque", 6, "Une seule secousse, la poussière retombe.", "Plan large très court.", "Grondement, puis plus rien."),
		("panique", "Kael panique", 7, "Ses yeux cherchent la sortie, il recule, il sue.", "Il remplit l'écran, traits de vertige.", "Respiration rapide, les autres sons sont étouffés."),
		("b_levier", "La main sur le levier", 9, "La main tremble, s'arrête, puis pousse d'un coup.", "Très lente avancée sur la main.", "Silence, grincement, puis claquement."),
		("yeux_heros", "Le héros comprend", 6, "Les sourcils se froncent, le regard se fige.", "Bande serrée sur ses yeux.", "Un battement de cœur, plus fort."),
		("b_herse", "La herse tombe", 5, "La grille claque entre eux et lui.", "Plan large brutal, grosse secousse.", "Fracas de fer qui résonne longtemps."),
		("brenna", "Brenna baisse les yeux", 9, "Elle ouvre la bouche, ne dit rien, baisse la tête.", "Gros plan long, immobile.", "Silence complet."),
		("b_choix", "Ton choix", 6, "Les mains du héros se crispent sur le fer.", "De face, derrière la grille.", "Une goutte d'eau, puis une autre."),
		("disparait", "Kael s'efface", 9, "Un dernier regard terrifié, puis l'ombre l'avale.", "Lente avancée à travers les barreaux.", "Ses pas s'éloignent jusqu'à disparaître."),
		("b_dallage", "Le sol cède", 7, "La dalle bascule sous lui, le héros perd l'équilibre et tombe.", "Très gros plan incliné sur son visage effrayé, la herse s'éloigne derrière.", "Craquement sec de pierre, souffle coupé."),
		("main", "La main tendue", 8, "Sa main reste tendue vers la grille qui rapetisse.", "Vue d'en haut qui s'éloigne.", "Vent, cœur qui ralentit, noir."),
	],
	"C": [   # Dans ses yeux : la caméra reste avec le héros, on garde la main plus souvent.
		("c_nid", "Le nid s'ouvre", 7, "Le mur cède d'un coup, les créatures sortent.", "La caméra reste près du héros.", "Éboulis, cris."),
		("fuite", "Tu couvres leur fuite", 12, "Tu te bats pendant que les autres passent derrière toi (le joueur a la main).", "Celle du jeu, un peu rapprochée.", "Coups d'épée, pas qui s'éloignent."),
		("c_levier", "Un bruit de fer", 5, "Coupe rapide : Kael abaisse le levier.", "Vue à travers la salle.", "Grincement qui fait sursauter."),
		("pov", "La grille devant toi", 9, "La herse vient de tomber ; tes mains la secouent, ils te regardent.", "Par les yeux du héros.", "Fer secoué, ta respiration."),
		("c_regard", "Le regard de Kael", 5, "Ses yeux rencontrent les tiens, puis fuient.", "À travers les barreaux.", "Un battement de cœur."),
		("c_brenna", "Brenna baisse les yeux", 6, "Elle détourne le regard, honteuse.", "Gros plan, comme vu par toi.", "Un souffle de vent, aucune parole."),
		("choix", "Ton choix", 6, "La caméra se retourne : on voit enfin ton visage.", "De face, derrière la grille.", "Les bêtes grattent derrière toi."),
		("vagues", "Seul contre tous", 14, "Dos à la herse, les vagues se referment (le joueur a la main).", "Elle s'élargit à chaque vague.", "Musique de combat qui monte."),
		("c_dallage", "Le sol cède", 6, "Les dalles se fendent, les bêtes tombent aussi.", "La caméra penche vers tes pieds.", "Craquement énorme."),
		("c_chute", "La chute", 9, "Le puits défile, la lueur de la herse s'éteint là-haut.", "À la première personne.", "Vent, puis tintement de cristal."),
	],
}


# Les images d'une proposition, l'une sous l'autre, avec leur phrase et leur durée.
def _planche(lettre: str) -> str:
	morceaux = []                                                            # Le code HTML, image par image.
	total = sum(m[2] for m in DECOUPAGES[lettre])                            # La durée de toute la scène.
	entete = f'<p style="font-size:21px;font-weight:700;color:{f.OR2};margin:0 0 14px">{len(DECOUPAGES[lettre])} images · durée totale : environ {total} secondes</p>'
	for n, (image, titre, duree, bouge, camera, son) in enumerate(DECOUPAGES[lettre], 1):
		morceaux.append(
			f'<figure style="margin:0 0 26px;max-width:960px">'
			f'<figcaption style="font-size:21px;font-weight:700;color:{f.OR2};margin:0 0 6px">{n}. {titre} <span style="color:#b3a9c2;font-weight:400">· {duree} s</span></figcaption>'
			f'<img src="images/scene_kael/{image}.png" alt="{titre}" loading="lazy" style="display:block;width:100%;height:auto;image-rendering:pixelated;border:2px solid {f.BORD};border-radius:6px">'
			f'<p style="font-size:19px;line-height:1.45;margin:8px 0 0">{bouge}<br><b>Caméra :</b> {camera}<br><b>Son :</b> {son}</p></figure>'
		)
	return entete + "".join(morceaux)


# Une proposition « libre » : la suite d'images n'est pas enfermée dans un écran 960 x 540.
def _proposition(lettre: str, titre: str, texte: str) -> dict:
	p = f.proposition(lettre, titre, texte, _planche(lettre))                # Le gabarit commun...
	p["libre"] = True                                                        # ... sans le cadre réduit.
	return p


# La page du site.
def pages() -> list:
	ajouts = (                                                               # Tout ce qui n'est pas écrit dans l'histoire.
		"Le visage, la coiffure et les habits de Kael, Brenna, Tomas, Garin et Elen (allure A de la page des personnages, pas encore choisie)",
		"Le héros n'est qu'un exemple : dans le jeu, ce sera le personnage créé par le joueur",
		"Les créatures : squelettes, araignées et chauves-souris (l'histoire dit seulement « créatures obscures »)",
		"Le décor exact : racines lumineuses, toiles d'araignée, ossements, chaînes de la herse, levier du côté de la sortie",
		"L'épée du héros, ses mains sur les barreaux, la main tendue pendant la chute",
		"Les gestes (sueur, tremblement, sourcils), les mouvements de caméra, les sons et les durées",
	)
	bloc = (f'<div style="margin-top:14px;padding:10px 16px;border:2px dashed {f.OR};border-radius:8px">'
			f'<strong style="color:{f.OR2}">Ajouté par Claude, pas écrit dans l\'histoire (à garder ou à retirer) :</strong>'
			'<ul style="margin:8px 0 0;padding-left:20px">' + "".join(f"<li>{a}</li>" for a in ajouts) + "</ul></div>")
	return [{
		"id": "scene_kael",
		"nom": "Scène : la trahison de Kael",
		"titre": "La trahison de Kael : le découpage en images",
		"intro": "",                                                         # Le texte d'introduction est dans « entete » (il contient une liste).
		"entete": (
			'<p class="grand">Deuxième scène d\'essai (Crypte des Racines) : la herse et la chute. Ce sont des images fixes : '
			"rien n'est encore animé ni dans le jeu. Ouvre A, B et C, puis réponds en bas. Tu peux mélanger (ex. : A, avec la main tendue de B). Dans les trois, les vagues d'ennemis sont jouées avant que le sol cède."
			"</p>" + bloc
		),
		"choisir": [
			_proposition("A", "Le film : tout le lieu, puis de plus en plus près",
						 "Ce qui la distingue : on comprend tout ce qui se passe et où chacun se trouve ; la tension monte petit à petit et finit sur le grand décor de la chute."),
			_proposition("B", "Les regards : gros plans et silences",
						 "Ce qui la distingue : presque pas d'action, tout passe par les visages, les mains et le silence ; Kael disparaît longuement dans l'ombre."),
			_proposition("C", "Dans ses yeux : on vit la trahison avec le héros",
						 "Ce qui la distingue : la caméra reste avec toi et tu gardes la manette pendant la fuite et les vagues ; la grille te tombe au nez."),
		],
	}]
