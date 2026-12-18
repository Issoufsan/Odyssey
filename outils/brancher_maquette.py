# brancher_maquette.py : branche sur le site des choix les pages écrites par Gemini (18/12).
# Utilisation : python outils/brancher_maquette.py choix_xxx_1812 [choix_yyy_1812 ...]
# Pour chaque module : l'import, ses pages en tête de liste, ses images, et ses rappels d'anciens choix (rappels_choix.json).
import json, re, sys                                                         # Lire et écrire les fichiers.
from pathlib import Path                                                     # Les chemins.
sys.stdout.reconfigure(encoding="utf-8")                                     # Les accents s'affichent bien.
OUTILS = Path(__file__).resolve().parent                                     # Le dossier outils/.
sys.path.insert(0, str(OUTILS))                                              # Pour importer les modules des pages.
FAB = OUTILS / "fabriquer_choix.py"                                          # Le fabricant du site.
RAPPELS = OUTILS / "odyssey_donnees" / "rappels_choix.json"                  # Les anciens choix relus, page par page.
import anciens_choix                                                         # La recherche des anciens choix.
from fabriquer_choix import CHOIX_PASSES                                     # Les choix faits sur maquettes.

def brancher(mod: str) -> None:                                              # Branche un module de pages.
	t = FAB.read_text(encoding="utf-8")                                      # Le fabricant.
	if f"    import {mod} " in t:                      # Déjà branché :
		print(f"{mod} : déjà branché")                                       # (ses rappels sont quand même vérifiés plus bas)
	else:
		t = t.replace("    import choix_assis_1712 ", f"    import {mod}                                       # Page de Gemini (18/12).\n    import choix_assis_1712 ", 1)   # L'import, avec les autres.
		t = re.sub(r"(?m)^    liste = (?=choix_)", f"    liste = {mod}.pages() + ", t, count=1)   # Ses pages en tête.
		t = t.replace("    import choix_zoom_1712\n    choix_zoom_1712.images()", f"    import {mod}\n    {mod}.images() if hasattr({mod}, 'images') else None   # Images de la page (18/12).\n    import choix_zoom_1712\n    choix_zoom_1712.images()", 1)   # Ses images.
		FAB.write_text(t, encoding="utf-8")                                      # Enregistré.
	m = __import__(mod)                                                      # Le module, pour lire ses pages.
	r = json.loads(RAPPELS.read_text(encoding="utf-8"))                      # Les rappels.
	for p in m.pages():                                                      # Chaque page :
		mots = [p.get("titre", p["id"]).split(" : ")[0].lower()]   # Le sujet : le début du titre (une seule expression, 18/12).
		trouves = anciens_choix.chercher(mots, CHOIX_PASSES, un_seul=True)   # Les anciens choix sur ce sujet.
		gardes = [{"dit": f"{d} : {x[:160]}", "preuve": x[:60]} for d, ou, x in trouves if ou in ("site des choix", "docs/DECISIONS.md") and not x.endswith(":")]   # À montrer à Issouf sur la page.
		r.setdefault(p["id"], {"mots": mots, "gardes": gardes, "sans_rapport": []})   # Seulement si la page n'en a pas encore.
		print(f"{mod} → page {p['id']} ({len(gardes)} ancien(s) choix)")
	RAPPELS.write_text(json.dumps(r, ensure_ascii=False, indent=2), encoding="utf-8")   # Enregistré.

for mod in sys.argv[1:]:                                                     # Chaque module donné.
	brancher(mod.removesuffix(".py"))
