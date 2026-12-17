# anciens_choix.py : retrouver TOUS les anciens choix d'Issouf sur un sujet, même les plus vieux (17/12).
# Pourquoi : le 17/12, une maquette avait oublié le choix du 10/12 sur les qualités (rangé sous le mot « raretés »).
# Usage : python outils/anciens_choix.py qualité arme      (chaque mot cherche aussi ses synonymes)
# Le site des choix s'en sert aussi : une page « à choisir » sans rappel des anciens choix est refusée (verifier_page).

import json                                                              # Lire les rappels écrits pour chaque page.
import re                                                                # Découper les textes et trouver les dates.
import sys                                                               # Les mots donnés dans la commande.
import unicodedata                                                       # Enlever les accents.
from pathlib import Path                                                 # Les chemins des fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Le dossier du projet.
RAPPELS = RACINE / "outils" / "odyssey_donnees" / "rappels_choix.json"   # Pour chaque page à choisir : les anciens choix relus.
TEXTES = ["docs/DECISIONS.md", "archives/ARCHIVES.md", "docs/OBJECTIF_V1.md", "bible/01_monde.md", "bible/02_personnages.md", "bible/03_scenario.md"]   # Où vivent les décisions écrites.
SYNONYMES = [                                                            # Des mots différents pour la même chose : chercher l'un trouve les autres.
	("qualite", "rarete", "commune", "atypique", "epique", "legendaire"),
	("insigne", "medaille", "ecusson", "embleme"),
	("maitrise", "expertise"),
	("sac", "inventaire", "besace"),
	("vie", "coeur", "pv"),
	("defense", "armure", "protection"),
	("xp", "experience", "niveau"),
	("element", "affinite elementaire", "tenebres", "ombre"),
	("race", "peuple", "espece", "nain", "elfe", "gobelin"),
	("compagnon", "allie", "equipe", "accompagnant", "suiveur"),
	("maison", "batiment", "interieur"),
	("village", "valcreux", "hameau"),
	("carte", "parchemin"),
	("quete", "mission", "tache", "journal"),
	("dialogue", "bulle", "discussion"),
	("sort", "magie", "pm"),
	("attaque", "coup", "competence"),
	("systeme", "fenetre de statut", "points de stats"),
	("son", "musique", "bruitage"),
	("meteo", "pluie", "saison", "brouillard"),
]


# Écrit un texte sans accents ni majuscules, pour comparer.
def simple(texte: str) -> str:
	plat = unicodedata.normalize("NFD", texte.lower().replace("œ", "oe"))  # Sépare les lettres de leurs accents.
	return "".join(c for c in plat if unicodedata.category(c) != "Mn")   # Garde seulement les lettres.


# Le mot demandé et tous ses synonymes.
def famille(mot: str) -> set:
	m = simple(mot)                                                      # Le mot sans accent...
	m = m[:-1] if len(m) > 3 and m[-1] in "sx" else m                    # ... ni pluriel.
	trouves = {m}                                                        # On cherche toujours le mot lui-même.
	for groupe in SYNONYMES:                                             # Puis ses synonymes.
		if m in groupe:
			trouves |= set(groupe)
	return trouves


# Vrai si le texte contient ce mot, au singulier ou au pluriel (« sac » ne trouve pas « sacré »).
def contient(texte: str, mots: set) -> bool:
	return any(re.search(r"\b" + re.escape(m) + r"(s|x|es)?\b", texte) for m in mots)


# Tous les choix faits : [(date, où, texte)], ceux du site des choix d'abord.
def tous_les_choix(passes: list) -> list:
	liste = [(d, "site des choix", f"{titre} : {choix}" + (f" ({remarque})" if remarque else ""))   # Les choix faits sur maquettes.
			for _, l in passes for titre, d, choix, remarque in l]
	for chemin in TEXTES:                                                # Puis les décisions écrites.
		date = ""                                                        # La date de la dernière décision titrée.
		for ligne in (RACINE / chemin).read_text(encoding="utf-8").splitlines():
			trouvee = re.search(r"\b(\d\d/\d\d)\b|2026-(\d\d)-(\d\d)", ligne)   # « 10/12 » ou « 2026-12-10 ».
			if trouvee:
				date = trouvee.group(1) or f"{trouvee.group(3)}/{trouvee.group(2)}"
			if len(ligne.strip()) > 15 and not ligne.startswith(("#", ">", "|---")):   # Ni titre, ni consigne de lecture.
				liste.append((date, chemin, ligne.strip(" -*")))
	return liste


# Les choix qui parlent de ces mots (tous les mots, ou au moins un si « un_seul »).
def chercher(mots: list, passes: list, un_seul: bool = False) -> list:
	familles = [famille(m) for m in mots]                                # Chaque mot avec ses synonymes.
	test = any if un_seul else all                                       # Un seul mot suffit, ou tous.
	return [c for c in tous_les_choix(passes) if test(contient(simple(c[2]), f) for f in familles)]


# Les problèmes d'une page « à choisir » : pas de rappel, rappel inventé, ou ancien choix (site et DECISIONS.md) pas relu. [] = tout va bien.
def verifier_page(page: str, passes: list) -> list:
	rappels = json.loads(RAPPELS.read_text(encoding="utf-8")) if RAPPELS.exists() else {}   # Ce que Claude a relu.
	r = rappels.get(page)                                                # Pour cette page.
	if not r or not r.get("mots"):
		return [f"page « {page} » : aucun rappel des anciens choix. Lancer : python outils/anciens_choix.py <mots du sujet>, puis remplir {RAPPELS.name}"]
	connus = simple(" ".join(t for _, _, t in tous_les_choix(passes)))   # Tout ce qui a vraiment été choisi.
	soucis = [f"page « {page} » : ce rappel n'existe dans aucun ancien choix : {x['preuve']}" for x in r.get("gardes", []) if simple(x["preuve"]) not in connus]
	vus = [simple(x["preuve"]) for x in r.get("gardes", [])] + [simple(x) for x in r.get("sans_rapport", [])]   # Relus : gardés, ou sans rapport.
	for date, ou, texte in chercher(r["mots"], passes, un_seul=True):    # Les choix sur ce sujet (un titre seul, fini par « : », ne compte pas)...
		if ou in ("site des choix", "docs/DECISIONS.md") and not texte.endswith(":") and not any(v in simple(texte) for v in vus):   # ... doivent tous avoir été relus.
			soucis.append(f"page « {page} » : ancien choix pas relu ({date}) : {texte[:110]}")
	return soucis


# Les anciens choix respectés par cette page, à montrer dessus (Issouf peut vérifier d'un coup d'œil).
def rappels_de(page: str) -> list:
	rappels = json.loads(RAPPELS.read_text(encoding="utf-8")) if RAPPELS.exists() else {}
	return [x["dit"] for x in rappels.get(page, {}).get("gardes", [])]


# La commande : affiche les anciens choix trouvés, ceux faits sur maquettes en premier.
def main() -> None:
	sys.stdout.reconfigure(encoding="utf-8")                             # Les accents s'affichent bien.
	sys.path.insert(0, str(RACINE / "outils"))                           # Pour lire les choix du site.
	from fabriquer_choix import CHOIX_PASSES                             # La liste des choix faits sur maquettes.
	mots = sys.argv[1:]                                                  # Les mots cherchés.
	if not mots:
		sys.exit("Usage : python outils/anciens_choix.py <mot> [autre mot]")
	trouves = chercher(mots, CHOIX_PASSES)                               # Ceux qui contiennent tous les mots.
	print(f"{len(trouves)} ancien(s) choix pour : {' + '.join(mots)}")
	for date, ou, texte in trouves[:60]:                                 # 60 lignes au plus.
		print(f"[{date or '?'}] {ou} : {texte[:230]}")
	if len(trouves) > 60:                                                # Trop long : on le dit, rien n'est caché en silence.
		print(f"... et {len(trouves) - 60} autres : ajouter un mot pour préciser.")


if __name__ == "__main__":
	main()
