# choix_histoire_1712.py : 3 maquettes de « La route de l'histoire » pour le site des choix (propositions A, B, C).

import json                                                                  # Pour charger et réécrire proprement les données JSON.
import fabriquer_choix as f                                                  # Blocs communs et chemins du site des choix.

OUTILS = f.RACINE / "outils"                                                 # Dossier des outils du projet.
DONNEES = OUTILS / "odyssey_donnees" / "histoire.json"                       # Fichier source des actes, lieux et missions.


# Aucune image externe à copier pour cette page.
def images() -> None:
	pass                                                                     # Tout est dessiné en SVG et HTML/CSS.


# Lit le fichier JSON de l'histoire et le prépare sans casser la balise script.
def _donnees_js() -> str:
	brut = json.loads(DONNEES.read_text(encoding="utf-8"))                   # Charge les données JSON depuis le disque.
	return json.dumps(brut, ensure_ascii=False).replace("</", "<\\/")        # Réécrit en JSON sûr pour l'HTML.


# La page du site des choix « La route de l'histoire ».
def pages() -> list:
	css_atelier = (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8")   # Styles communs de l'atelier.
	css_route = (OUTILS / "choix_histoire_1712.css").read_text(encoding="utf-8")  # Styles propres à cette page.
	js_route = (OUTILS / "choix_histoire_1712.js").read_text(encoding="utf-8")    # Script complet lu depuis le fichier .js.
	style = "<style>" + css_atelier + "\n" + css_route + "</style>"          # Regroupe les styles une seule fois.
	donnees = "<script>window.RH_DONNEES = " + _donnees_js() + ";</script>"  # Injecte les données une seule fois.
	script = "<script>\n" + js_route + "\n</script>"                         # Injecte le script une seule fois.
	bloc_a = style + '<div id="rh-a"></div>' + donnees + script              # Cadre A avec style, données et script.
	bloc_b = '<div id="rh-b"></div>'                                         # Cadre B rempli au chargement.
	bloc_c = '<div id="rh-c"></div>'                                         # Cadre C rempli au chargement.
	p = lambda *a: dict(f.proposition(*a), libre=True)                       # Pleine largeur 960 px sans cadre étroit.
	return [{                                                                # Renvoie la page unique avec A, B et C.
		"id": "route_histoire",                                              # Identifiant de la page dans le site des choix.
		"nom": "La route de l'histoire",                                     # Nom court affiché dans l'onglet.
		"titre": "La route de l'histoire : voir et organiser les missions",  # Titre affiché en haut de la page.
		"intro": "Trois façons de voir et d'organiser les missions principales, secondaires et annexes : modifier une fiche, déplacer, ajouter ou retirer une mission, et diviser la route avec des choix.",   # Phrase d'introduction simple.
		"choisir": [                                                         # Les trois propositions A, B et C.
			p("A", "La route qui se divise", "Un plan de métro vertical par acte : la route dorée au milieu, les secondaires en bleu à droite, les annexes en vert à gauche, et les choix qui coupent la route en deux.", bloc_a),   # Proposition A.
			p("B", "Trois rangées", "Une frise horizontale par acte qui défile de gauche à droite, avec trois rangées de cartes (Principales, Secondaires, Annexes).", bloc_b),   # Proposition B.
			p("C", "Le plan du livre", "À gauche un plan repliable par acte avec les filtres par sorte et par lieu ; à droite la fiche complète en grand.", bloc_c),   # Proposition C.
		],
	}]
