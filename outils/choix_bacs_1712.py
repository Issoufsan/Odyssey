# choix_bacs_1712.py : page « Ranger les bacs à sable » (étape 3) pour le site des choix.

import html                                                                  # Échappe les textes injectés dans le HTML.
import json                                                                  # Sérialise la liste des bacs pour le script de la page.
import fabriquer_choix as f                                                  # Blocs communs et gabarits du site des choix.

ACTIONS = ("Garder", "Renommer", "Mettre en pause", "Retirer")               # Les 4 décisions possibles pour chaque bac à sable.

BACS = (                                                                     # Tous les bacs à sable et cartes de test de jeu/essai/.
	{
		"id": "bac_a_sable",                                                 # Identifiant unique de la carte.
		"nom": "Bac principal",                                              # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable.gd (.tscn)",                       # Chemin du fichier dans le projet.
		"acces": "Touche F3 · F2 puis est · terminal : aller principal",     # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (arène, sac, animaux, ombres, vitesse)",        # État lu dans docs/BACS_A_SABLE.md.
		"tests": 14,                                                         # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "C'est le bac à sable principal et 14 tests s'en servent.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_combat",                                          # Identifiant unique de la carte.
		"nom": "Combat",                                                     # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_combat.gd (.tscn)",                # Chemin du fichier dans le projet.
		"acces": "Touche F4 · F2 puis sud-ouest · terminal : aller combat",  # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (combat complet : monstres, herbes, niveaux)",  # État lu dans docs/BACS_A_SABLE.md.
		"tests": 3,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Le combat évolue encore et 3 tests l'utilisent.",         # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_boutique",                                        # Identifiant unique de la carte.
		"nom": "Boutique",                                                   # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_boutique.gd (.tscn)",              # Chemin du fichier dans le projet.
		"acces": "Touche F7 · F2 puis sud-est · terminal : aller boutique",  # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (boutique, journal de quêtes)",                 # État lu dans docs/BACS_A_SABLE.md.
		"tests": 5,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Sert encore pour la boutique et le journal, avec 5 tests.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_pousser",                                         # Identifiant unique de la carte.
		"nom": "Pousser et porter",                                          # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_pousser.gd (.tscn)",               # Chemin du fichier dans le projet.
		"acces": "F2 puis ouest · terminal : aller pousser",                 # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (caisses, objets portés, énigme)",              # État lu dans docs/BACS_A_SABLE.md.
		"tests": 2,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Mécanique d'énigme encore en essai, utilisée par 2 tests.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_compagnons",                                      # Identifiant unique de la carte.
		"nom": "Compagnons",                                                 # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_compagnons.gd (.tscn)",            # Chemin du fichier dans le projet.
		"acces": "F2 puis est-nord-est · terminal : aller compagnons",       # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (Lysa, Sept, Jin : suivi, combat à 2 et à 3)", # État lu dans docs/BACS_A_SABLE.md.
		"tests": 6,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Combat à 2 et à 3 encore à tester, et 6 tests l'utilisent.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_faim",                                            # Identifiant unique de la carte.
		"nom": "Faim",                                                       # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_faim.gd (.tscn)",                  # Chemin du fichier dans le projet.
		"acces": "F2 puis nord · terminal : aller faim",                     # Raccourci ou commande pour y aller.
		"etat": "🧪 En essai (en attente : pas développée pour l'instant)", # État lu dans docs/BACS_A_SABLE.md.
		"tests": 2,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "La faim est en attente, mais 2 tests s'en servent donc on ne le retire pas.", # Explication de la proposition.
	},
	{
		"id": "village_essai",                                               # Identifiant unique de la carte.
		"nom": "Village d'essai",                                            # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/village_essai.gd (.tscn)",                     # Chemin du fichier dans le projet.
		"acces": "Touche F2",                                                # Raccourci ou commande pour y aller.
		"etat": "🧪 Carrefour central des bacs en essai",                    # État dans le projet.
		"tests": 4,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Point d'entrée F2 vers les bacs en essai, utilisé par 4 tests.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_dialogues",                                       # Identifiant unique de la carte.
		"nom": "Dialogues",                                                  # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_dialogues.gd (.tscn)",             # Chemin du fichier dans le projet.
		"acces": "Touche F5 · terminal : aller dialogues",                   # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (dialogues à choix, affinités)",                    # État lu dans docs/BACS_A_SABLE.md.
		"tests": 2,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 2 tests s'en servent encore.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_meteo",                                           # Identifiant unique de la carte.
		"nom": "Météo et saisons",                                           # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_meteo.gd (.tscn)",                 # Chemin du fichier dans le projet.
		"acces": "Touche F6 · terminal : aller meteo",                       # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (pluie, brouillard, orage, saisons)",               # État lu dans docs/BACS_A_SABLE.md.
		"tests": 3,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "La météo est dans le vrai jeu, mais 3 tests l'utilisent.", # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_sauvegarde",                                      # Identifiant unique de la carte.
		"nom": "Sauvegarde",                                                 # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_sauvegarde.gd (.tscn)",            # Chemin du fichier dans le projet.
		"acces": "Touche F8 · terminal : aller sauvegarde",                  # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (autel, coffre)",                                   # État lu dans docs/BACS_A_SABLE.md.
		"tests": 2,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 2 tests s'appuient dessus.",  # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_sauvegarde_donjon",                               # Identifiant unique de la carte.
		"nom": "Crypte de sauvegarde (donjon)",                              # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_sauvegarde_donjon.gd (.tscn)",     # Chemin du fichier dans le projet.
		"acces": "Droite de Sauvegarde (F8) · terminal : aller donjon",      # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (zone donjon liée à la sauvegarde)",                 # État lu dans docs/BACS_A_SABLE.md.
		"tests": 1,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Va avec le bac Sauvegarde et sert à 1 test.",             # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_horaires",                                        # Identifiant unique de la carte.
		"nom": "Horaires des PNJ",                                           # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_horaires.gd (.tscn)",              # Chemin du fichier dans le projet.
		"acces": "Touche F9 · terminal : aller horaires",                    # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (horaires des PNJ)",                                # État lu dans docs/BACS_A_SABLE.md.
		"tests": 4,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 4 tests s'en servent.",       # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_scenes",                                          # Identifiant unique de la carte.
		"nom": "Scènes animées",                                             # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_scenes.gd (.tscn)",                # Chemin du fichier dans le projet.
		"acces": "Touche F10 · terminal : aller scenes",                     # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (scènes animées)",                                  # État lu dans docs/BACS_A_SABLE.md.
		"tests": 3,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 3 tests s'en servent.",       # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_emotes",                                          # Identifiant unique de la carte.
		"nom": "Émotes",                                                     # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_emotes.gd (.tscn)",                # Chemin du fichier dans le projet.
		"acces": "Terminal : aller emotes (aucune touche directe)",          # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (émotes, marqueurs de quête)",                      # État lu dans docs/BACS_A_SABLE.md.
		"tests": 3,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 3 tests l'utilisent.",        # Explication de la proposition.
	},
	{
		"id": "bac_a_sable_interieur",                                       # Identifiant unique de la carte.
		"nom": "Intérieur des maisons",                                      # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/bac_a_sable_interieur.gd (.tscn)",             # Chemin du fichier dans le projet.
		"acces": "Terminal : aller interieur (aucune touche directe)",       # Raccourci ou commande pour y aller.
		"etat": "✅ Fini (intérieurs des maisons)",                          # État lu dans docs/BACS_A_SABLE.md.
		"tests": 2,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Mettre en pause",                                           # Proposition de décision.
		"raison": "Fini dans le vrai jeu, mais 2 tests s'en servent.",       # Explication de la proposition.
	},
	{
		"id": "essai_prairie",                                               # Identifiant unique de la carte.
		"nom": "Carte de test : Prairie",                                    # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/essai_prairie.tscn",                           # Chemin du fichier dans le projet.
		"acces": "Aucun raccourci (utilisée par les tests)",                 # Raccourci ou commande pour y aller.
		"etat": "🧪 Carte de test automatique",                              # État dans le projet.
		"tests": 7,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Carte de test très utilisée (7 tests s'en servent).",     # Explication de la proposition.
	},
	{
		"id": "essai_bois",                                                  # Identifiant unique de la carte.
		"nom": "Carte de test : Bois",                                       # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/essai_bois.tscn",                              # Chemin du fichier dans le projet.
		"acces": "Aucun raccourci (utilisée par les tests)",                 # Raccourci ou commande pour y aller.
		"etat": "🧪 Carte de test automatique",                              # État dans le projet.
		"tests": 1,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Carte de test utilisée par 1 test automatique.",          # Explication de la proposition.
	},
	{
		"id": "provisoire_route",                                            # Identifiant unique de la carte.
		"nom": "Route provisoire",                                           # Nom clair affiché sur la carte.
		"fichier": "jeu/essai/provisoire_route.tscn",                        # Chemin du fichier dans le projet.
		"acces": "Sortie est de Valcreux dans le jeu",                       # Raccourci ou commande pour y aller.
		"etat": "🗺️ Sert au vrai jeu (provisoire)",                          # État dans le projet.
		"tests": 0,                                                          # Nombre de fichiers tests/test_*.gd qui s'en servent.
		"reco": "Garder",                                                    # Proposition de décision.
		"raison": "Sert au vrai jeu (sortie est de Valcreux) : à garder tant que la vraie route n'est pas prête.", # Explication.
	},
)

CSS_BACS = """<style>
.bac-barre{display:flex;flex-wrap:wrap;gap:10px;align-items:center;margin:0 0 12px}
.bac-infos{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:8px;margin:8px 0 12px}
.bac-info{background:#120f1a;border:1px solid #3d3350;border-radius:8px;padding:8px 10px;font-size:15px}
.bac-info b{display:block;color:#f2cc73;font-size:13px;margin-bottom:2px}
.bac-reco{background:#1c1726;border:1px solid #dab867;border-radius:8px;padding:10px 12px;margin:0 0 12px;font-size:15px}
.bac-actions{display:flex;flex-wrap:wrap;gap:8px;align-items:center}
.bac-btn{padding:8px 14px;border-radius:8px;border:1px solid #3d3350;background:#1c1726;color:#ebe6d9;font-size:15px;cursor:pointer}
.bac-btn[aria-pressed="true"]{background:#251d33;border-color:#f2cc73;color:#f2cc73;font-weight:700}
.bac-renommer{display:none;margin-top:8px;gap:8px;align-items:center}
.bac-renommer.actif{display:flex}
.bac-renommer input{flex:1;min-width:200px;padding:8px 10px;border-radius:6px;border:1px solid #3d3350;background:#120f1a;color:#ebe6d9;font-size:15px}
.bac-badge{display:inline-block;margin-left:8px;padding:2px 9px;border-radius:999px;font-size:13px;background:#251d33;border:1px solid #f2cc73;color:#f2cc73}
</style>"""                                                                    # Styles locaux pour les cartes des bacs à sable.


# Aucune image externe à copier pour cette page.
def images() -> None:
	return None                                                              # Rien à copier dans images/.


# Construit le contenu HTML d'une carte repliable de bac à sable.
def _carte_bac(bac: dict, index: int, avec_script: bool) -> str:
	e = html.escape                                                          # Raccourci pour sécuriser les chaînes HTML.
	nb = bac["tests"]                                                        # Nombre de tests utilisant ce bac.
	txt_tests = f"{nb} test{'s' if nb > 1 else ''}" if nb else "Aucun test"  # Libellé lisible du nombre de tests.
	boutons = "".join(                                                       # Les 4 boutons de choix pour ce bac.
		f'<button type="button" class="bac-btn" data-bac="{e(bac["id"])}" data-action="{e(act)}" aria-pressed="false">{e(act)}</button>'
		for act in ACTIONS
	)
	barre = ""                                                               # Barre d'action globale ajoutée sur la première carte.
	if index == 0:                                                           # Affiche le bouton « tout pré-remplir » en tête de la première carte.
		barre = '<div class="bac-barre"><button type="button" class="opt" id="bac-tout-reco">Appliquer toutes les propositions de Claude</button></div>'
	corps = (                                                                # Corps complet de la carte repliable.
		f'{barre}'
		f'<div class="bac-infos">'
		f'<div class="bac-info"><b>Fichier</b>{e(bac["fichier"])}</div>'
		f'<div class="bac-info"><b>Accès</b>{e(bac["acces"])}</div>'
		f'<div class="bac-info"><b>État</b>{e(bac["etat"])}</div>'
		f'<div class="bac-info"><b>Tests</b>{e(txt_tests)}</div>'
		f'</div>'
		f'<div class="bac-reco"><b style="color:#f2cc73">Proposition : {e(bac["reco"])}</b> — {e(bac["raison"])}</div>'
		f'<div class="bac-actions" data-bac-groupe="{e(bac["id"])}">{boutons}</div>'
		f'<div class="bac-renommer" data-bac-renom="{e(bac["id"])}">'
		f'<input type="text" placeholder="Nouveau nom souhaité pour ce bac…"></div>'
	)
	if not avec_script:                                                      # Renvoie seulement le HTML de la carte pour les cartes suivantes.
		return corps
	donnees = json.dumps([{"id": b["id"], "nom": b["nom"], "reco": b["reco"]} for b in BACS], ensure_ascii=False)   # Données JS des 18 bacs.
	script = (                                                               # Script qui relie les boutons des cartes au formulaire « Ta réponse ».
		"<script>(function(){"
		f"const bacs={donnees};"
		"const vue=document.getElementById('v-bacs_a_sable');if(!vue)return;"
		"const form=vue.querySelector('form.reponse[data-sujet=\"bacs_a_sable\"]');"
		"const zone=form?form.querySelector('textarea'):null;"
		"const etat={};"
		"const maj=()=>{if(!zone)return;"
		"const lignes=bacs.map(b=>{const c=etat[b.id];if(!c)return null;"
		"const inp=vue.querySelector('[data-bac-renom=\"'+b.id+'\"] input');"
		"const prec=(c==='Renommer'&&inp&&inp.value.trim())?' → '+inp.value.trim():'';"
		"return '- '+b.nom+' : '+c+prec;}).filter(Boolean);"
		"zone.value=lignes.join('\\n');"
		"if(lignes.length&&form&&!form.querySelector('.opt[aria-pressed=\"true\"]')){"
		"const m=form.querySelector('.opt[data-v=\"Mélange / autre\"]');if(m)m.click();}};"
		"const choisir=(id,act)=>{etat[id]=act;"
		"vue.querySelectorAll('.bac-btn[data-bac=\"'+id+'\"]').forEach(x=>x.setAttribute('aria-pressed',x.dataset.action===act?'true':'false'));"
		"const r=vue.querySelector('[data-bac-renom=\"'+id+'\"]');if(r)r.classList.toggle('actif',act==='Renommer');"
		"const g=vue.querySelector('[data-bac-groupe=\"'+id+'\"]');"
		"const det=g?g.closest('details.prop'):null;"
		"if(det){const sum=det.querySelector('summary');let bg=sum.querySelector('.bac-badge');"
		"if(!bg){bg=document.createElement('span');bg.className='bac-badge';sum.appendChild(bg);}"
		"bg.textContent=act;}maj();};"
		"vue.addEventListener('click',ev=>{const b=ev.target.closest('.bac-btn');"
		"if(b){choisir(b.dataset.bac,b.dataset.action);}"
		"if(ev.target.id==='bac-tout-reco'){bacs.forEach(b=>choisir(b.id,b.reco));}});"
		"vue.addEventListener('input',ev=>{if(ev.target.closest('.bac-renommer'))maj();});"
		"})();</script>"
	)
	return CSS_BACS + corps + script                                         # Ajoute le style et le script une seule fois sur la page.


# Renvoie la page « Ranger les bacs à sable » pour le site des choix.
def pages() -> list:
	p = lambda *a, **kw: dict(f.proposition(*a, **kw), libre=True)           # Chaque carte s'affiche librement sans cadre 960 x 540.
	cartes = [                                                               # Une carte repliable par bac à sable de jeu/essai/.
		p(
			str(i + 1),                                                      # Numéro de la carte.
			f"{b['nom']} — {b['reco']} ({b['tests']} test{'s' if b['tests'] > 1 else ''})" if b["tests"] else f"{b['nom']} — {b['reco']} (0 test)",
			f"{b['etat']} · {b['acces']}",                                   # Résumé court visible en haut de la carte dépliée.
			_carte_bac(b, i, i == len(BACS) - 1),                            # Contenu HTML de la carte, avec script sur la dernière.
			options=["Tout selon les propositions de Claude"] if i == 0 else [], # Évite de répéter 18 boutons identiques en bas.
		)
		for i, b in enumerate(BACS)                                          # Parcourt les 18 bacs à sable et cartes de test.
	]
	return [{                                                                # Page unique ajoutée au site des choix.
		"id": "bacs_a_sable",                                                # Clé unique demandée pour la page.
		"nom": "Ranger les bacs à sable",                                    # Nom court dans la liste des pages.
		"titre": "Ranger les bacs à sable",                                  # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du tri à faire pour Issouf.
			"Chaque carte ci-dessous correspond à un fichier de jeu/essai/. "
			"Ouvre une carte pour voir comment y aller, son état, combien de tests l'utilisent et la proposition de Claude, "
			"puis choisis : Garder, Renommer, Mettre en pause ou Retirer."
		),
		"choisir": cartes,                                                   # Les 18 cartes repliables à décider.
	}]
