# choix_atelier_1612.py : 3 maquettes de « l'Atelier » (demande d'Issouf, 16/12) : il modifie lui-même les personnages et leurs attaques.
# Les données sont les vraies (outils/odyssey_donnees/atelier.json) ; rien n'est envoyé depuis la maquette. Appelé par fabriquer_choix.py.
# La page elle-même : outils/atelier_maquette.js et .css (écrits par Gemini, relus par Claude).

import json

from PIL import Image

import fabriquer_choix as f                                                # Les blocs communs.

OUTILS = f.RACINE / "outils"                                               # Le dossier des outils.
SORTIE = f.IMAGES / "atelier"                                              # Les images de ces maquettes.
LPC = f.RACINE / "assets" / "graphismes" / "lpc"                           # Les planches du jeu.
# Le dossier de dessin de chaque personnage qui existe déjà dans le jeu (les autres n'ont pas encore d'image).
PNJ = {"lysa": "lysa", "sept": "sept", "jin": "jin", "maitre_aldren": "aldric", "maitre_gaspard": "gaspard", "lena": "lena", "osric": "osric",
       "roland": "roland", "sana": "sana", "willem": "willem", "mere_ysolde": "ysolde", "margot_gaudin": "mira"}
# Les monstres : planche, colonne et ligne de l'image de face (voir DonneesMonstres.APPARENCES).
MONSTRES = {"slime": ("monstres_lpc/slime.png", 0, 2), "chauve_souris": ("monstres_lpc/bat.png", 2, 2), "araignee": ("araignees/spider01.png", 4, 2),
            "sanglier": ("sanglier/Boar/Boar Walk.png", 0, 2), "gobelin": ("gobelins/goblinsword_0.png", 0, 0), "squelette": ("squelette/skeleton_3.png", 0, 10),
            "gorn": ("gobelins/goblinsword_0.png", 0, 0), "chef_gobelin": ("gobelins/goblinsword_0.png", 0, 0)}
LOUP = (320, 96, 384, 128)                                                          # Le loup de profil (marche à droite) : sa planche a des images de tailles différentes.


# Recadre une image sur le dessin, la pose en bas d'un carré et l'agrandit sans flou.
def _carre(image: Image.Image, nom: str) -> None:
    image = image.crop(image.getbbox())                                    # Sans le vide autour.
    cote = max(image.size) + 2                                             # Le carré qui la contient.
    carre = Image.new("RGBA", (cote, cote))
    carre.alpha_composite(image, ((cote - image.width) // 2, cote - image.height - 1))
    carre.resize((cote * 3, cote * 3), Image.NEAREST).save(SORTIE / f"{nom}.png")


# Les images des personnages qui ont déjà un dessin dans le jeu.
def images() -> None:
    SORTIE.mkdir(parents=True, exist_ok=True)
    _carre(Image.open(f.IMAGES / "nouveau" / "heros_face.png").convert("RGBA").resize((64, 64), Image.NEAREST), "heros")
    for cle, dossier in PNJ.items():                                       # Les PNJ : debout, de face.
        _carre(f.sprite_dossier(LPC / "personnages" / "pnj" / dossier / "standard" / "walk", taille=64), cle)
    for cle, (planche, x, y) in MONSTRES.items():                          # Les monstres, de face.
        _carre(Image.open(LPC / "monstres" / planche).convert("RGBA").crop((x * 64, y * 64, x * 64 + 64, y * 64 + 64)), cle)
    _carre(Image.open(LPC / "monstres" / "loups" / "wolfsheet6_0.png").convert("RGBA").crop(LOUP), "loup")


# La page du site des choix.
def pages() -> list:
    donnees = json.loads((f.RACINE / "outils" / "odyssey_donnees" / "atelier.json").read_text(encoding="utf-8"))
    avec_image = {"heros", "loup"} | PNJ.keys() | MONSTRES.keys()
    for p in donnees["personnages"]:
        p["img"] = f"images/atelier/{p['cle']}.png" if p["cle"] in avec_image else None
    style = "<style>" + (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8") + "</style>"
    script = ("<script>window.ATELIER=" + json.dumps(donnees, ensure_ascii=False).replace("</", "<\\/") + ";</script><script>"
              + (OUTILS / "atelier_maquette.js").read_text(encoding="utf-8") + "</script>")
    boite = lambda lettre: f'<div class="at" data-style="{lettre}"></div>'
    p = lambda *a: dict(f.proposition(*a), libre=True)                     # « libre » : une vraie page, pas un écran de jeu réduit.
    return [{"id": "atelier", "nom": "L'atelier du jeu", "titre": "L'atelier : tes personnages et leurs attaques",
             "intro": "Tout est cliquable, avec les vrais personnages et les vraies attaques du jeu. C'est un essai : rien n'est envoyé ni changé dans le jeu. "
                      "Dans la vraie page, tu changes ce que tu veux, puis tu envoies tout en une fois. Les objets viendront ensuite.",
             "choisir": [
                 p("A", "La liste et la fiche", "La liste à gauche, la fiche complète à droite. Le plus rapide pour passer d'un personnage à l'autre, mais le moins imagé.", style + boite("A")),
                 p("B", "Les cartes", "Chaque personnage est une carte à jouer, avec sa grande image et ses chiffres. Touche une carte pour la modifier. On compare bien, mais il faut faire défiler.", boite("B")),
                 p("C", "L'arène", "Ton personnage face à un adversaire : tu changes un chiffre et tu vois tout de suite combien de coups il faut pour gagner. C'est une idée de Claude : tu peux aussi la demander en plus de A ou B.", boite("C") + script)]}]
