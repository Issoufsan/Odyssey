# fabriquer_choix.py : fabrique le SITE DES CHOIX d'Odyssey (une page web, un onglet par sujet).
# Avant de coder ce qui se voit, Claude y montre plusieurs maquettes (A, B, C) ; l'utilisateur choisit.
# Les choix faits restent visibles (onglet « Choix passés »), avec la remarque de l'utilisateur.
# Les maquettes sont dessinées ici en HTML (taille d'écran du jeu : 960 x 540), avec les VRAIS sprites du jeu.
# Lancer : python outils/fabriquer_choix.py   → écrit outils/choix_site/ (index.html + images/), que Claude publie.
# Pour ajouter un choix : écrire ses maquettes (fonctions « maquette_... »), puis l'ajouter dans PAGES plus bas.
import sys as _sys; _sys.path.insert(0, str(__import__('pathlib').Path(__file__).resolve().parent))   # (Pour trouver animations.py.)
from animations import animer       # Les animations communes aux 3 sites.
import anciens_choix                 # Vérifie que les anciens choix ont été relus avant chaque maquette (17/12).
import glob                         # Pour trouver les calques du héros.
import html                         # Pour protéger les textes (< > &).
import math                         # Pour placer les boutons de la roue.
import random                       # Pour semer des forêts denses toujours identiques.
import re                           # Pour lire le journal des testeurs (TABLEAU_EQUIPE.md).
from pathlib import Path            # Les chemins de fichiers.

from PIL import Image               # Pour découper les sprites du jeu.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SORTIE = RACINE / "outils" / "choix_site"            # Le site fabriqué (ignoré par git).
IMAGES = SORTIE / "images"                           # Les sprites découpés.
SONS = SORTIE / "sons"                               # Les extraits audio à écouter.
LIEN_SUIVI = "https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb"   # Le site principal « Odyssey » (ancien site de suivi).
LPC = RACINE / "assets" / "graphismes" / "lpc"       # Les graphismes du jeu.
CREATEUR = LPC / "personnages" / "createur"          # Les calques du créateur de personnage.
COMPLEMENTS = LPC / "packs_personnages" / "ulpc_complements"   # Les calques complémentaires.


# ------------------------------------------------------------------ 1. LES SPRITES DU JEU

# Colle les calques du héros (corps, habits, cheveux...) et garde une image de la pose immobile.
# rangee : 2 = de face, 3 = vers la droite (planches LPC : haut, gauche, bas, droite).
def sprite_heros(rangee: int, nom: str) -> None:
    calques = sorted(glob.glob(str(LPC / "personnages" / "hero1" / "standard" / "idle" / "*.png")))
    image = Image.open(calques[0]).convert("RGBA")
    for c in calques[1:]:
        image.alpha_composite(Image.open(c).convert("RGBA"))                 # Un calque par-dessus l'autre.
    image.crop((0, rangee * 64, 64, rangee * 64 + 64)).resize((256, 256), Image.NEAREST).save(IMAGES / nom)


# Le gobelin à l'épée, tourné vers la gauche (on retourne l'image), sans les pixels roses parasites.
def sprite_gobelin() -> Image.Image:
    planche = Image.open(LPC / "monstres" / "gobelin_complet" / "gobelin_casque_epee.png").convert("RGBA")
    image = planche.crop((0, 65, 65, 130)).resize((260, 260), Image.NEAREST)
    pixels = image.load()
    for x in range(image.width):
        for y in range(image.height):
            r, g, b, a = pixels[x, y]
            if a and r > 200 and b > 200 and g < 80:                         # Rose vif = reste de la planche.
                pixels[x, y] = (0, 0, 0, 0)
    res = image.transpose(Image.FLIP_LEFT_RIGHT)
    res.save(IMAGES / "gobelin.png")
    return res


# Assemble un dossier de calques LPC (ombre d'abord, puis ordre alphabétique) et garde la pose immobile.
def sprite_dossier(dossier: Path, nom_sortie: Path = None, rangee: int = 2, taille: int = 256) -> Image.Image:
    fichiers = sorted(dossier.glob("*.png"), key=lambda p: (0 if "shadow" in p.name else 1, p.name))
    image = Image.open(fichiers[0]).convert("RGBA")
    for f in fichiers[1:]:
        image.alpha_composite(Image.open(f).convert("RGBA"))
    vignette = image.crop((0, rangee * 64, 64, rangee * 64 + 64))
    if taille != 64:
        vignette = vignette.resize((taille, taille), Image.NEAREST)
    if nom_sortie:
        nom_sortie.parent.mkdir(parents=True, exist_ok=True)
        vignette.save(nom_sortie)
    return vignette


# ------------------------------------------------------------------ 1 bis. ASSEMBLAGES LPC « MANGA » (Jin, Lysa, Sept)

def _hex_rgb(code: str) -> tuple:
    c = code.lstrip("#")
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16))


def _pal(liste: list) -> list:
    return [_hex_rgb(c) for c in liste]


# Couleurs de base et palettes issues de jeu/personnages/catalogue_apparence.gd.
BASE_PEAU = _pal(["#271920", "#99423c", "#cc8665", "#e4a47c", "#f9d5ba", "#faece7"])
BASE_CHEVEUX = _pal(["#260d14", "#6a1108", "#a42600", "#bf4000", "#e55600", "#ff8a00"])
BASE_TISSU = _pal(["#281820", "#4d4a5d", "#958080", "#c4b59f", "#e5e6c7", "#ffffff"])
BASE_YEUX = _pal(["#2a3c49", "#5686ae", "#57cee4"])

PALETTES = {
    "peau": {
        "Claire": _pal(["#271920", "#99423c", "#cc8665", "#e4a47c", "#f9d5ba", "#faece7"]),
        "Ambrée": _pal(["#281716", "#9e3e37", "#d28144", "#ea9f54", "#fdd082", "#fbe7a4"]),
    },
    "yeux": {
        "Ambre": _pal(["#a45227", "#be734b", "#ea9b71"]),
        "Dorés": _pal(["#b69953", "#d9bf46", "#fedf47"]),
        "Rouges": _pal(["#532421", "#cb4a39", "#ff3d62"]),
    },
    "cheveux": {
        "Noirs": _pal(["#000000", "#080a0a", "#101414", "#1c2222", "#31313e", "#4a5057"]),
        "Roux": _pal(["#300500", "#6a1a00", "#9c3b01", "#cc6901", "#faa301", "#ffe01e"]),
        "Carotte": _pal(["#5a1500", "#8a2000", "#ac2800", "#ec673e", "#f68764", "#ffb39c"]),
        "Blancs": _pal(["#1d1d21", "#484e57", "#8b9498", "#b8bbbc", "#d8dcdc", "#ffffff"]),
        "Gris": _pal(["#0e0e0e", "#292929", "#4b4b4b", "#777777", "#aaaaaa", "#d9d9d9"]),
    },
    "tissu": {
        "Blanc": _pal(["#281820", "#4d4a5d", "#958080", "#c4b59f", "#e5e6c7", "#ffffff"]),
        "Beige": _pal(["#3e2613", "#684415", "#986a20", "#b78c41", "#b7996a", "#cfc587"]),
        "Brun": _pal(["#1d131e", "#411e05", "#4b2b13", "#62351c", "#744b30", "#996b4a"]),
        "Cuir": _pal(["#2b1c1d", "#311210", "#4b2b13", "#704325", "#75502d", "#9a6f37"]),
        "Charbon": _pal(["#000000", "#130d14", "#1c2222", "#2a3034", "#4a5057", "#6e7675"]),
        "Bordeaux": _pal(["#1d131e", "#400b1f", "#551c22", "#682121", "#832121", "#ae424a"]),
        "Forêt": _pal(["#09131d", "#07391d", "#0b1f25", "#0b2b28", "#134507", "#1b5502"]),
        "Marine": _pal(["#180716", "#20102b", "#281e41", "#322d6a", "#3c49ad", "#466ac9"]),
        "Noir": _pal(["#000000", "#101414", "#1c2222", "#22282a", "#2a3034", "#4a5057"]),
        "Rouge": _pal(["#1d131e", "#400b1f", "#651117", "#82171c", "#ab1e1e", "#cd2429"]),
        "Vert": _pal(["#101820", "#192832", "#0b5c2f", "#214437", "#2f8136", "#64a42c"]),
        "Jaune": _pal(["#301723", "#5f2f25", "#ba5b23", "#d99431", "#f3c03f", "#ffe360"]),
    },
}


# Recolore une vignette 64x64 selon le dictionnaire de matières (même tolérance que le shader du jeu).
def _recolorer_vignette(image: Image.Image, reglage: dict) -> Image.Image:
    if not reglage:
        return image
    sources, cibles = [], []
    for matiere, base, cle_pal in (
        ("peau", BASE_PEAU, "peau"),
        ("yeux", BASE_YEUX, "yeux"),
        ("cheveux", BASE_CHEVEUX, "cheveux"),
        ("tissu", BASE_TISSU, "tissu"),
    ):
        if matiere in reglage:
            sources.extend(base)
            cibles.extend(PALETTES[cle_pal][reglage[matiere]])
    seuil_carre = (0.035 * 255.0) ** 2
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            meilleur, trouve = seuil_carre, -1
            for i, (sr, sg, sb) in enumerate(sources):
                d = (r - sr) ** 2 + (g - sg) ** 2 + (b - sb) ** 2
                if d < meilleur:
                    meilleur, trouve = d, i
            if trouve >= 0:
                tr, tg, tb = cibles[trouve]
                pixels[x, y] = (tr, tg, tb, a)
    return image


def _c(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
    return (profondeur, CREATEUR / sous_chemin / "walk.png", couleurs or {})


def _u(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
    return (profondeur, COMPLEMENTS / sous_chemin / "walk.png", couleurs or {})


# Génère les 9 propositions plus « manga / anime » (Jin, Lysa, Sept) depuis les vrais calques LPC.
def fabriquer_persos_manga() -> None:
    dossier = IMAGES / "personnages"
    dossier.mkdir(parents=True, exist_ok=True)
    recettes = {
        # --- JIN (cheveux flamboyants, foulard rouge, gros sac carré) ---
        "jin_manga_A.png": [
            _c("shadow/adult", 0), _u("backpack/basket/bg/square", 4),
            _c("body/bodies/male", 10, {"peau": "Ambrée"}),
            _c("legs/pants2/male", 20, {"tissu": "Charbon"}),
            _c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),
            _c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
            _u("torso/jacket/frock/male/red", 45),
            _c("torso/waist/belt_leather/male", 70),
            _c("neck/scarf", 90, {"tissu": "Rouge"}),
            _c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Rouges"}),
            _c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Rouges"}),
            _c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),
            _c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}),
            _c("hair/spiked/adult", 120, {"cheveux": "Roux"}),
            _c("hat/headband/tied/adult", 125, {"tissu": "Noir"}),
        ],
        "jin_manga_B.png": [
            _c("shadow/adult", 0), _u("backpack/basket/bg/square", 4),
            _c("body/bodies/male", 10, {"peau": "Ambrée"}),
            _c("legs/pants2/male", 20, {"tissu": "Noir"}),
            _c("feet/boots/fold/male", 25, {"tissu": "Charbon"}),
            _c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),
            _u("torso/jacket/collared/male/charcoal", 45),
            _c("torso/waist/belt_leather/male", 70),
            _c("neck/scarf", 90, {"tissu": "Rouge"}),
            _c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
            _c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
            _c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Carotte"}),
            _c("hair/swoop/adult", 120, {"cheveux": "Carotte"}),
        ],
        "jin_manga_C.png": [
            _c("shadow/adult", 0), _u("backpack/basket/bg/square", 4),
            _c("cape/tattered/bg", 5, {"tissu": "Bordeaux"}),
            _c("body/bodies/male", 10, {"peau": "Ambrée"}),
            _c("legs/pants2/male", 20, {"tissu": "Brun"}),
            _c("feet/boots/fold/male", 25, {"tissu": "Noir"}),
            _u("torso/clothes/longsleeve/laced/male/charcoal", 35),
            _c("torso/waist/belt_leather/male", 70),
            _c("cape/tattered/fg", 85, {"tissu": "Bordeaux"}),
            _c("neck/scarf", 90, {"tissu": "Rouge"}),
            _c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
            _c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
            _c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}),
            _c("hair/halfmessy/adult", 120, {"cheveux": "Roux"}),
            _c("hat/headband/tied/adult", 125, {"tissu": "Bordeaux"}),
        ],
        # --- LYSA CORVAIN (capuche bleu marine gardée au CH1, carquois, cape) ---
        "lysa_manga_A.png": [
            _c("shadow/adult", 0), _u("quiver/quiver", 4),
            _c("cape/tattered/bg", 5, {"tissu": "Marine"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("legs/leggings/thin", 20, {"tissu": "Noir"}),
            _c("feet/boots/fold/thin", 25, {"tissu": "Charbon"}),
            _c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Charbon"}),
            _c("torso/armour/leather/female", 60),
            _u("arms/bracers/thin", 62),
            _c("cape/tattered/fg", 85, {"tissu": "Marine"}),
            _c("neck/scarf", 90, {"tissu": "Charbon"}),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Ambre"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Ambre"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}),
            _c("hair/swoop/adult", 120, {"cheveux": "Noirs"}),
            _c("hat/cloth/hood/adult", 130, {"tissu": "Marine"}),
        ],
        "lysa_manga_B.png": [
            _c("shadow/adult", 0), _u("quiver/quiver", 4),
            _c("cape/solid/bg", 5, {"tissu": "Marine"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("legs/leggings/thin", 20, {"tissu": "Noir"}),
            _c("feet/boots/rimmed/thin", 25, {"tissu": "Noir"}),
            _c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Noir"}),
            _u("torso/jacket/tabard/female/navy", 45),
            _u("arms/hands/gloves/thin", 62, {"tissu": "Cuir"}),
            _c("torso/waist/belt_double/female", 70),
            _c("cape/solid/fg", 85, {"tissu": "Marine"}),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Ambre"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Ambre"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}),
            _c("hair/bangs/adult", 120, {"cheveux": "Noirs"}),
            _c("hat/cloth/hood/adult", 130, {"tissu": "Marine"}),
        ],
        "lysa_manga_C.png": [
            _c("shadow/adult", 0), _u("quiver/quiver", 4),
            _c("cape/solid/bg", 5, {"tissu": "Marine"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("legs/leggings/thin", 20, {"tissu": "Charbon"}),
            _c("feet/boots/fold/thin", 25, {"tissu": "Cuir"}),
            _c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Charbon"}),
            _u("dress/slit/female/charcoal", 45),
            _c("torso/armour/leather/female", 60),
            _c("cape/solid/fg", 85, {"tissu": "Marine"}),
            _u("cape/trim", 86, {"tissu": "Jaune"}),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}),
            _c("hair/bangs/adult", 120, {"cheveux": "Noirs"}),
            _c("hat/cloth/hood/adult", 130, {"tissu": "Marine"}),
        ],
        # --- SEPT (longs cheveux blancs, yeux dorés, robe blanche et verte) ---
        "sept_manga_A.png": [
            _c("shadow/adult", 0),
            _c("hair/relm_xlong/adult/bg", 9, {"cheveux": "Blancs"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("feet/shoes/ghillies/thin", 15, {"tissu": "Brun"}),
            _c("legs/skirts/plain/thin", 20, {"tissu": "Forêt"}),
            _u("legs/skirts/overskirt/thin", 22, {"tissu": "Vert"}),
            _c("torso/clothes/sleeveless/sleeveless2/female", 35, {"tissu": "Blanc"}),
            _u("dress/bodice/female/white", 45),
            _u("dress/sash/female/green", 48),
            _c("neck/necklace/simple/female", 80),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
            _c("head/nose/button/adult", 105, {"peau": "Claire"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),
            _c("hair/relm_xlong/adult/fg", 120, {"cheveux": "Blancs"}),
        ],
        "sept_manga_B.png": [
            _c("shadow/adult", 0),
            _c("hair/relm_ponytail/adult/bg", 9, {"cheveux": "Blancs"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("feet/shoes/ghillies/thin", 15, {"tissu": "Brun"}),
            _c("legs/skirts/plain/thin", 20, {"tissu": "Forêt"}),
            _c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Blanc"}),
            _u("dress/slit/female/white", 45),
            _u("dress/sash/female/green", 48),
            _u("shoulders/mantal/thin", 84, {"tissu": "Vert"}),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),
            _c("hair/relm_ponytail/adult/mg", 119, {"cheveux": "Blancs"}),
            _c("hair/relm_ponytail/adult/fg", 120, {"cheveux": "Blancs"}),
        ],
        "sept_manga_C.png": [
            _c("shadow/adult", 0),
            _c("cape/solid/bg", 5, {"tissu": "Forêt"}),
            _c("hair/sara/adult/bg", 9, {"cheveux": "Blancs"}),
            _c("body/bodies/female", 10, {"peau": "Claire"}),
            _c("feet/shoes/ghillies/thin", 15, {"tissu": "Brun"}),
            _c("legs/skirts/plain/thin", 20, {"tissu": "Blanc"}),
            _c("torso/clothes/sleeveless/sleeveless2/female", 35, {"tissu": "Blanc"}),
            _u("torso/jacket/tabard/female/forest", 45),
            _c("torso/waist/sash/female", 65, {"tissu": "Jaune"}),
            _c("cape/solid/fg", 85, {"tissu": "Forêt"}),
            _c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Dorés"}),
            _c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
            _c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),
            _c("hair/sara/adult/fg", 120, {"cheveux": "Blancs"}),
        ],
    }
    for nom, calques in recettes.items():
        toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        for _, chemin, couleurs in sorted(calques, key=lambda e: e[0]):
            vignette = Image.open(chemin).convert("RGBA").crop((0, 128, 64, 192))
            toile.alpha_composite(_recolorer_vignette(vignette, couleurs))
        toile.resize((256, 256), Image.NEAREST).save(dossier / nom)


# ------------------------------------------------------------------ 1 ter. FORÊTS DENSES CH1 & VISUELS « PLUS TARD »

def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
    return planche.crop((x, y, x + l, y + h))


# Décale les tons verts d'un feuillage vers l'automne (roux/doré) ou l'hiver (givré).
def _teinter_saison(image: Image.Image, saison: str) -> Image.Image:
    res = image.copy()
    pixels = res.load()
    for y in range(res.height):
        for x in range(res.width):
            r, g, b, a = pixels[x, y]
            if a == 0 or g <= r + 8 or g <= b + 8:
                continue
            if saison == "automne":
                pixels[x, y] = (min(255, int(g * 1.15)), min(255, int(g * 0.65)), int(b * 0.45), a)
            elif saison == "hiver":
                m = int((r + g * 1.3 + b) / 2.6)
                pixels[x, y] = (min(255, m + 35), min(255, m + 42), min(255, m + 55), a)
    return res


# Fabrique 3 scènes denses de forêts du CH1 (480 x 270 x 2 = 960 x 540) à partir des vraies planches LPC.
def fabriquer_forets_ch1() -> None:
    dossier = IMAGES / "forets"
    dossier.mkdir(parents=True, exist_ok=True)
    terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")
    base = Image.open(LPC / "decors" / "Atlas" / "base_out_atlas.png").convert("RGBA")
    ak = Image.open(LPC / "batiments" / "atlas_divers" / "ak's_assets_0.png").convert("RGBA")
    panneaux = Image.open(LPC / "batiments" / "panneaux_tombes_epouvantail" / "signpost-outsidestuff_0.png").convert("RGBA")
    fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA")
    herbes = Image.open(LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")
    ferme = Image.open(LPC / "divers" / "ferme_magie_interface" / "submission_daneeklu" / "submission_daneeklu" / "tilesets" / "farming_fishing.png").convert("RGBA")
    palissade = Image.open(LPC / "divers" / "ferme_magie_interface" / "submission_daneeklu" / "submission_daneeklu" / "tilesets" / "fence_alt.png").convert("RGBA")
    feu = Image.open(LPC / "interieurs" / "cheminee" / "fireplace_0.png").convert("RGBA")

    decors = {
        "chene": _decouper(terrain, 929, 902, 95, 117),
        "chene_automne": _teinter_saison(_decouper(terrain, 929, 902, 95, 117), "automne"),
        "jeune": _decouper(terrain, 867, 931, 60, 90),
        "sapin": _decouper(terrain, 961, 5, 63, 147),
        "arbre_rond": _decouper(ak, 257, 496, 94, 153),
        "buisson": _decouper(terrain, 769, 384, 94, 80),
        "buisson_feuillu": _decouper(terrain, 355, 449, 47, 58),
        "buisson_baies": _decouper(terrain, 417, 864, 31, 30),
        "souche": _decouper(terrain, 391, 395, 50, 41),
        "souche_petite": _decouper(terrain, 740, 582, 25, 19),
        "rocher": _decouper(terrain, 834, 803, 28, 27),
        "rocher_gros": _decouper(terrain, 866, 753, 61, 43),
        "champ_brun": _decouper(terrain, 866, 898, 28, 28),
        "champ_rouge": _decouper(terrain, 834, 994, 28, 28),
        "simples": _decouper(terrain, 295, 839, 19, 21),
        "pilier_lierre": _decouper(terrain, 640, 387, 32, 93),
        "pilier_brise": _decouper(terrain, 608, 485, 32, 91),
        "panneau": _decouper(panneaux, 33, 0, 30, 32),
        "poteau": _decouper(panneaux, 1, 0, 30, 32),
        "fleur_j": _decouper(fleurs, 0, 32, 32, 32),
        "fleur_b": _decouper(fleurs, 0, 64, 32, 32),
        "fleur_r": _decouper(fleurs, 0, 0, 32, 32),
        "herbe_0": _decouper(herbes, 0, 0, 32, 24),
        "herbe_1": _decouper(herbes, 32, 0, 32, 24),
        "tonneau": _decouper(base, 578, 458, 28, 38),
        "tonneaux": _decouper(base, 608, 514, 48, 61),
        "caisses": _decouper(base, 672, 544, 64, 64),
        "coffre": _decouper(base, 608, 584, 32, 24),
        "torche": _decouper(base, 988, 719, 8, 74),
        "tas_bois": _decouper(ferme, 103, 5, 52, 55),
        "caisse": _decouper(ferme, 160, 262, 32, 36),
        "pal_g": _decouper(palissade, 0, 0, 32, 32),
        "pal_m": _decouper(palissade, 32, 0, 32, 32),
        "pal_d": _decouper(palissade, 64, 0, 32, 32),
        "brasero": _decouper(feu, 32, 0, 32, 32),
    }
    heros_spr = sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64)
    roland_spr = sprite_dossier(LPC / "personnages" / "pnj" / "roland" / "standard" / "walk", rangee=2, taille=64)
    gob_planche = Image.open(LPC / "monstres" / "gobelin_complet" / "gobelin_casque_epee.png").convert("RGBA")
    gob_spr = gob_planche.crop((0, 65, 65, 130))
    px = gob_spr.load()
    for gx in range(gob_spr.width):
        for gy in range(gob_spr.height):
            r, g, b, a = px[gx, gy]
            if a and r > 200 and b > 200 and g < 80:
                px[gx, gy] = (0, 0, 0, 0)
    gob_spr = gob_spr.transpose(Image.FLIP_LEFT_RIGHT)

    tuiles_herbe = [_decouper(terrain, 22 * 32, 3 * 32, 32, 32)] * 4 + [
        _decouper(terrain, 21 * 32, 5 * 32, 32, 32),
        _decouper(terrain, 22 * 32, 5 * 32, 32, 32),
        _decouper(terrain, 23 * 32, 5 * 32, 32, 32),
    ]
    masques_terre = {
        8: (0, 2), 12: (1, 2), 4: (2, 2),
        10: (0, 3), 15: (1, 3), 5: (2, 3),
        2: (0, 4), 3: (1, 4), 1: (2, 4),
        7: (1, 0), 11: (2, 0), 13: (1, 1), 14: (2, 1),
    }

    def composer(nom_fichier: str, chemin_cases: list, poses: list, herbes_auto: list, teinte: tuple = None) -> None:
        rng = random.Random(7)
        sol = Image.new("RGBA", (480, 288), (0, 0, 0, 255))
        for tx in range(15):
            for ty in range(9):
                sol.paste(rng.choice(tuiles_herbe), (tx * 32, ty * 32))
        coins = set()
        for cx, cy in chemin_cases:
            for dx in (0, 1):
                for dy in (0, 1):
                    coins.add((cx + dx, cy + dy))
        for tx in range(15):
            for ty in range(9):
                m = ((1 if (tx, ty) in coins else 0) | (2 if (tx + 1, ty) in coins else 0)
                     | (4 if (tx, ty + 1) in coins else 0) | (8 if (tx + 1, ty + 1) in coins else 0))
                if m:
                    col, row = masques_terre.get(m, (1, 3))
                    tuile = _decouper(terrain, (15 + col) * 32, row * 32, 32, 32)
                    sol.paste(tuile, (tx * 32, ty * 32), tuile)
        for cle, x, y in herbes_auto:
            img = decors[cle]
            sol.paste(img, (x - img.width // 2, y - img.height), img)
        objets = []
        for item in poses:
            if isinstance(item[0], str):
                img, x, y = decors[item[0]], item[1], item[2]
            else:
                img, x, y = item
            objets.append((y, x, img))
        for y, x, img in sorted(objets, key=lambda o: o[0]):
            sol.paste(img, (x - img.width // 2, y - img.height), img)
        scene = sol.crop((0, 0, 480, 270))
        if teinte:
            voile = Image.new("RGBA", (480, 270), teinte)
            scene.alpha_composite(voile)
        scene.resize((960, 540), Image.NEAREST).save(dossier / nom_fichier)

    # A. Forêt calme de Valcreux (CH1 · Prologue, H1 §5.1 : clairière boisée, herbes médicinales, panneaux, Corin)
    chemin_a = [(x, 5) for x in range(0, 6)] + [(5, 4), (6, 4), (7, 4), (8, 4), (8, 5), (9, 5), (10, 5)] + [(x, 6) for x in range(10, 15)]
    herbes_a = [("fleur_j", 160, 155), ("fleur_b", 265, 195), ("fleur_r", 315, 130), ("fleur_j", 215, 225),
                ("herbe_0", 130, 125), ("herbe_1", 190, 240), ("herbe_0", 295, 215), ("herbe_1", 345, 165), ("herbe_0", 110, 235)]
    poses_a = [
        ("chene", 45, 95), ("chene", 120, 82), ("jeune", 205, 80), ("chene", 295, 78), ("chene", 390, 92), ("jeune", 455, 86),
        ("buisson", 55, 135), ("buisson_baies", 145, 118), ("souche", 185, 138), ("simples", 215, 155), ("simples", 245, 175), ("simples", 170, 185),
        ("panneau", 312, 175), ("champ_brun", 285, 115), ("champ_rouge", 360, 145), ("buisson_feuillu", 425, 145),
        ("chene", 48, 255), ("jeune", 105, 260), ("buisson_feuillu", 165, 255), ("buisson_baies", 335, 245),
        ("chene", 425, 255), ("jeune", 375, 262), ("souche_petite", 275, 245),
        (heros_spr, 225, 175), (roland_spr, 338, 178),
    ]
    composer("foret_ch1_valcreux.png", chemin_a, poses_a, herbes_a)

    # B. Vieille Route & Bois des Murmures (CH1 · Acte I, H1 §5.1-5.2 : sapins serrés, lierre, barrage de Gorn)
    chemin_b = [(x, 5) for x in range(0, 15)] + [(x, 6) for x in range(3, 12)]
    herbes_b = [("herbe_0", 90, 130), ("herbe_1", 155, 235), ("herbe_0", 245, 240), ("herbe_1", 340, 125), ("herbe_0", 405, 240)]
    poses_b = [
        ("sapin", 32, 115), ("sapin", 82, 95), ("chene", 145, 102), ("sapin", 215, 90), ("sapin", 275, 98), ("chene", 348, 95), ("sapin", 418, 100), ("sapin", 465, 112),
        ("pilier_lierre", 185, 142), ("pilier_brise", 240, 138), ("buisson_feuillu", 118, 145), ("rocher_gros", 308, 142),
        ("poteau", 132, 172), ("tonneau", 352, 185), ("tonneaux", 386, 200), ("caisse", 338, 212), ("brasero", 368, 222),
        ("champ_rouge", 205, 242), ("champ_brun", 268, 248), ("rocher", 78, 242),
        ("sapin", 38, 265), ("sapin", 102, 268), ("buisson", 172, 265), ("sapin", 295, 268), ("chene", 372, 268), ("sapin", 448, 265),
        (heros_spr, 195, 202), (gob_spr, 318, 198),
    ]
    composer("foret_ch1_route.png", chemin_b, poses_b, herbes_b, teinte=(6, 26, 12, 48))

    # C. Sous-bois de Pierrelune & Camp de Gorn (CH1 · Actes II-III, H1 §5.3-5.4 : automne, palissades, matériel suspect)
    chemin_c = [(x, 6) for x in range(0, 8)] + [(7, 5), (8, 5), (9, 5), (10, 5), (11, 5), (12, 5)]
    herbes_c = [("herbe_1", 85, 145), ("herbe_0", 140, 238), ("fleur_r", 205, 242), ("herbe_1", 390, 238)]
    poses_c = [
        ("arbre_rond", 45, 108), ("chene_automne", 128, 98), ("sapin", 198, 96), ("arbre_rond", 278, 95), ("chene_automne", 365, 98), ("arbre_rond", 445, 105),
        ("pal_g", 256, 145), ("pal_m", 288, 145), ("pal_m", 320, 145), ("pal_d", 352, 145),
        ("caisses", 288, 185), ("tonneaux", 342, 188), ("coffre", 242, 180), ("tas_bois", 405, 165),
        ("brasero", 315, 210), ("torche", 226, 200), ("rocher_gros", 95, 165), ("souche", 155, 155),
        ("arbre_rond", 48, 262), ("chene_automne", 125, 268), ("rocher", 215, 258), ("buisson_feuillu", 280, 265), ("sapin", 365, 268), ("arbre_rond", 442, 265),
        (heros_spr, 175, 212), (gob_spr, 355, 218),
    ]
    composer("foret_ch1_pierrelune.png", chemin_c, poses_c, herbes_c, teinte=(28, 14, 4, 24))


# Copie les vraies captures et découpe les sprites LPC pour la page « Plus tard » et les pages « Sons ».
def fabriquer_plus_tard() -> None:
    dossier = IMAGES / "divers"
    dossier.mkdir(parents=True, exist_ok=True)
    for src, nom in (
        (RACINE / "captures" / "eau" / "eau_00s.png", "flaque_jeu.png"),
        (RACINE / "captures" / "interieur_auberge.png", "auberge_jeu.png"),
        (RACINE / "captures" / "valcreux" / "jour_valcreux_pont.png", "valcreux_pont.png"),
    ):
        (dossier / nom).write_bytes(src.read_bytes())

    sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "sit", dossier / "heros_assis.png", rangee=2, taille=192)
    sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "emote", dossier / "heros_emote.png", rangee=2, taille=192)
    sprite_dossier(LPC / "personnages" / "pnj" / "roland" / "standard" / "walk", dossier / "roland.png", rangee=2, taille=192)

    terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")
    ak = Image.open(LPC / "batiments" / "atlas_divers" / "ak's_assets_0.png").convert("RGBA")
    herbes = Image.open(LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")
    panneaux = Image.open(LPC / "batiments" / "panneaux_tombes_epouvantail" / "signpost-outsidestuff_0.png").convert("RGBA")
    pains = Image.open(LPC / "objets" / "nourriture" / "lpc-food-v2" / "lpc-food-v2" / "bread-pastry.png").convert("RGBA")

    _decouper(terrain, 929, 902, 95, 117).resize((190, 234), Image.NEAREST).save(dossier / "arbre_ete.png")
    _decouper(ak, 257, 496, 94, 153).resize((160, 260), Image.NEAREST).save(dossier / "arbre_automne.png")
    _teinter_saison(_decouper(terrain, 961, 5, 63, 147), "hiver").resize((126, 294), Image.NEAREST).save(dossier / "arbre_hiver.png")
    _decouper(herbes, 0, 0, 96, 24).resize((288, 72), Image.NEAREST).save(dossier / "herbe_vent.png")
    corde = _decouper(panneaux, 12, 64, 77, 32)
    linge = _decouper(panneaux, 28, 102, 50, 20)
    corde.paste(linge, (16, 6), linge)
    corde.resize((231, 96), Image.NEAREST).save(dossier / "linge_vent.png")
    _decouper(pains, 71, 7, 21, 20).resize((84, 80), Image.NEAREST).save(dossier / "pain_lpc.png")


# Copie les extraits audio réels depuis assets/sons/ vers outils/choix_site/sons/.
def copier_sons() -> None:
    SONS.mkdir(parents=True, exist_ok=True)
    racine_sons = RACINE / "assets" / "sons"
    fichiers = {
        "pnj_actuel_bong.ogg": racine_sons / "interface" / "kenney_interface" / "bong_001.ogg",
        "pnj_A_pluck.ogg": racine_sons / "interface" / "kenney_interface" / "pluck_001.ogg",
        "pnj_B_select.ogg": racine_sons / "interface" / "kenney_interface" / "select_004.ogg",
        "pnj_C_switch.ogg": racine_sons / "interface" / "kenney_interface" / "switch_002.ogg",
        "fatigue_A_souffle.wav": racine_sons / "combat" / "leohpaz_essentials" / "10_Battle_SFX" / "35_Miss_Evade_02.wav",
        "fatigue_B_baisse.ogg": racine_sons / "interface" / "kenney_interface" / "drop_002.ogg",
    }
    for nom, src in fichiers.items():
        (SONS / nom).write_bytes(src.read_bytes())


# ------------------------------------------------------------------ 2. LES PETITES ICÔNES (pixel art en SVG)

# Chaque icône = des rectangles sur une grille de 8 x 8 : (x, y, largeur, hauteur, couleur).
ICONES = {
    "potion": [(3,0,2,1,"#8a5a2b"),(3,1,2,2,"#cfe3ea"),(2,3,4,1,"#cfe3ea"),(1,4,6,3,"#d23a4a"),(2,7,4,1,"#9a1f30"),(2,4,1,1,"#ff8a95")],
    "pain": [(1,3,6,3,"#c98a3c"),(2,2,4,1,"#e0a85a"),(1,6,6,1,"#8a5a2b"),(2,3,1,1,"#f3d08a"),(4,3,1,1,"#f3d08a")],
    "epee": [(6,0,2,1,"#e8eef2"),(5,1,2,1,"#e8eef2"),(4,2,2,1,"#c3ccd4"),(3,3,2,1,"#c3ccd4"),(1,4,3,1,"#d9a83a"),(2,5,1,1,"#8a5a2b"),(1,6,1,1,"#8a5a2b"),(0,7,1,1,"#d9a83a")],
    "bouclier": [(1,0,6,5,"#7a4a24"),(2,5,4,2,"#7a4a24"),(3,7,2,1,"#7a4a24"),(3,1,2,5,"#d9a83a"),(2,2,4,1,"#d9a83a")],
    "herbe": [(3,4,1,4,"#3f7a2e"),(1,2,2,2,"#6cc04a"),(4,1,2,3,"#6cc04a"),(2,5,1,1,"#4e9a38"),(5,2,1,1,"#a6e07a")],
    "cle": [(0,2,3,3,"#d9a83a"),(1,3,1,1,"#1a1422"),(3,3,5,1,"#d9a83a"),(6,4,1,2,"#d9a83a"),(4,4,1,1,"#d9a83a")],
    "coeur": [(1,1,2,1,"#e0414f"),(5,1,2,1,"#e0414f"),(0,2,8,2,"#e0414f"),(1,4,6,1,"#e0414f"),(2,5,4,1,"#e0414f"),(3,6,2,1,"#e0414f"),(1,2,1,1,"#ff9aa4")],
    "coeur_vide": [(1,1,2,1,"#3a2a36"),(5,1,2,1,"#3a2a36"),(0,2,8,2,"#3a2a36"),(1,4,6,1,"#3a2a36"),(2,5,4,1,"#3a2a36"),(3,6,2,1,"#3a2a36")],
    "etoile": [(3,0,2,2,"#f2cc73"),(0,2,8,2,"#f2cc73"),(1,4,6,1,"#f2cc73"),(1,5,2,2,"#f2cc73"),(5,5,2,2,"#f2cc73"),(3,2,2,2,"#fff2c0")],
    "botte": [(2,0,3,5,"#8a5a2b"),(2,5,5,2,"#8a5a2b"),(2,7,6,1,"#4a2f18"),(2,1,3,1,"#b07a44")],
    "pomme": [(4,0,1,2,"#6b4a2b"),(5,1,2,1,"#6cc04a"),(1,2,6,5,"#d23a3a"),(2,7,4,1,"#9a1f20"),(2,3,1,1,"#ff9a8a")],
}


# Une icône en SVG (vide si le nom est inconnu ou « vide »).
def icone(nom: str, taille: int) -> str:
    rects = "".join(f'<rect x="{x}" y="{y}" width="{l}" height="{h}" fill="{c}"/>' for x, y, l, h, c in ICONES.get(nom, []))
    return f'<svg viewBox="0 0 8 8" width="{taille}" height="{taille}" shape-rendering="crispEdges" aria-hidden="true">{rects}</svg>'


# ------------------------------------------------------------------ 3. LES MAQUETTES (écran du jeu 960 x 540)

OR, OR2, CASE, BORD, ENCRE = "#d9b45c", "#f2cc73", "#1c1726", "#3d3350", "#ece6d8"   # Les couleurs du jeu.


# Une case d'objet (icône + nombre), avec un cadre doré si elle est choisie.
def case_objet(nom: str, n: str = "", choisie: bool = False, taille: int = 54) -> str:
    bord = OR2 if choisie else BORD
    nombre = f'<span style="position:absolute;right:4px;bottom:1px;font-size:12px">{n}</span>' if n else ""
    return (f'<div style="height:{taille}px;position:relative;background:{CASE};border:2px solid {bord};border-radius:4px;'
            f'display:flex;align-items:center;justify-content:center">{icone(nom, int(taille * 0.64))}{nombre}</div>')


# Le fond de toutes les maquettes : un bout de carte assombri (le jeu est en pause derrière le menu).
def ecran(contenu: str, fond: str = "#1f3322", voile: bool = True) -> str:
    v = '<div style="position:absolute;inset:0;background:rgba(8,6,12,.55)"></div>' if voile else ""
    return f'<div class="jeu" style="background:{fond}">{v}{contenu}</div>'


# Les onglets en haut du grand menu (le premier est l'onglet ouvert).
def onglets(actif: str = "Sac", noms: tuple = ("Sac", "Héros", "Journal")) -> str:
    h = ""
    for nom in noms:                                                     # (Page Équipe : un onglet de plus.)
        if nom == actif:
            h += f'<div style="padding:10px 26px;background:#120f1a;border:2px solid {OR};border-bottom:0;border-radius:8px 8px 0 0;font-size:18px;font-weight:700;color:{OR2}">{nom}</div>'
        else:
            h += f'<div style="padding:8px 22px;background:#0c0a12;border:2px solid #6b5a33;border-bottom:0;border-radius:8px 8px 0 0;font-size:16px;color:#a89c80">{nom}</div>'
    return (f'<div style="position:absolute;left:60px;top:30px;width:840px;display:flex;gap:6px;align-items:flex-end">{h}'
            f'<span style="margin-left:auto;padding-bottom:8px;font-size:15px;color:{OR2}">● 48 pièces</span></div>')


# Le héros au milieu, avec ses 8 emplacements d'équipement autour (comme Minecraft).
def heros_equipe() -> str:
    def colonne(places: list) -> str:
        return '<div style="display:flex;flex-direction:column;gap:8px">' + "".join(
            f'<div style="width:58px;height:58px;position:relative;background:{CASE};border:2px solid {OR2 if p == "Bouclier" else BORD};border-radius:6px;display:flex;align-items:center;justify-content:center">'
            f'{icone(i, 36)}<span style="position:absolute;left:0;right:0;bottom:1px;text-align:center;font-size:11px;color:#a89c80">{p}</span></div>'
            for p, i in places) + "</div>"
    milieu = (f'<div style="flex:1;position:relative;background:{CASE};border:2px solid {BORD};border-radius:8px;display:flex;align-items:center;justify-content:center;overflow:hidden">'
              '<div style="position:absolute;left:0;right:0;bottom:0;height:60px;background:#2a2236"></div>'
              '<img src="images/heros.png" alt="" style="position:relative;width:200px;height:200px;image-rendering:pixelated">'
              '<span style="position:absolute;left:8px;top:6px;font-size:13px;color:#a89c80">← → tourner</span></div>')
    return ('<div style="display:flex;gap:10px;height:256px">' + colonne([("Tête", ""), ("Corps", ""), ("Jambes", ""), ("Pieds", "")])
            + milieu + colonne([("Arme", "epee"), ("Bouclier", ""), ("Bague", ""), ("Collier", "")]) + "</div>")


# Les petites stats sous le héros.
def stats_courtes() -> str:
    return ('<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:6px;font-size:13px;text-align:center">' + "".join(
        f'<div style="padding:6px 2px;background:{CASE};border-radius:6px">{n}<br><strong style="font-size:17px;color:{OR2}">{v}</strong></div>'
        for n, v in (("Attaque", 7), ("Défense", 6), ("Vitesse", 5), ("Vie", 60))) + "</div>")


# La fiche d'un objet (nom, prix, effet, texte).
def fiche_objet(largeur: str = "auto") -> str:
    return (f'<div style="width:{largeur};padding:10px 12px;background:{CASE};border:2px solid #ece0b8;border-radius:6px;box-shadow:0 4px 0 rgba(0,0,0,.5)">'
            f'<div style="display:flex;gap:8px;align-items:baseline"><strong style="font-size:16px;color:#fff">Bouclier de bois</strong><span style="margin-left:auto;font-size:13px;color:{OR2}">12 pièces</span></div>'
            '<p style="margin:3px 0 0;font-size:14px;color:#9de88c">Bouclier · Défense +2</p>'
            '<p style="margin:3px 0 0;font-size:13px;color:#d8d2c4">E : le héros le porte tout de suite.</p></div>')


# Le sac : 30 cases (6 x 5), une page sur deux.
def sac_30() -> str:
    objets = [("potion", "3"), ("pain", "2"), ("pomme", "5"), ("herbe", "7"), ("cle", ""), ("", ""), ("", ""), ("", ""), ("bouclier", "")] + [("", "")] * 21
    return '<div style="display:grid;grid-template-columns:repeat(6,1fr);gap:6px">' + "".join(case_objet(i, n, k == 8) for k, (i, n) in enumerate(objets)) + "</div>"


AIDE_MENU = '<div style="position:absolute;left:0;right:0;bottom:14px;text-align:center;font-size:14px;color:#d8d2c4">Tab : onglet suivant · Échap : fermer · le jeu est en pause</div>'
PIED_SAC = '<p style="margin:auto 0 0;display:flex;justify-content:space-between;font-size:13px;color:#a89c80"><span>Flèches : choisir · E : équiper ou utiliser · F : barre T</span><span>Page 1 / 2</span></p>'


# Le cadre du grand menu, avec la partie gauche et la partie droite données.
def grand_menu(gauche: str, droite: str) -> str:
    return ecran(onglets() + f'<div style="position:absolute;left:60px;top:74px;width:840px;height:420px;background:#120f1a;border:2px solid {OR};border-radius:0 10px 10px 10px;padding:20px;display:flex;gap:22px">'
                 f'<div style="width:350px;display:flex;flex-direction:column;gap:10px">{gauche}</div>'
                 f'<div style="flex:1;display:flex;flex-direction:column;gap:12px">{droite}</div></div>' + AIDE_MENU)


# Grand menu, description en BULLE près de l'objet (choisi le 08/12).
def maquette_menu_bulle() -> str:
    droite = (f'<div style="position:relative">{sac_30()}<div style="position:absolute;left:180px;top:96px;width:250px">{fiche_objet()}</div></div>' + PIED_SAC)
    return grand_menu(heros_equipe() + stats_courtes(), droite)


# Grand menu, description SOUS le héros (non retenu).
def maquette_menu_sous_heros() -> str:
    return grand_menu(heros_equipe() + fiche_objet(), sac_30() + PIED_SAC)


# La barre rapide (T) : 4 cases, touches 1 à 4, en bas au centre (choisi le 08/12).
def maquette_barre() -> str:
    decor = ('<div style="position:absolute;left:0;right:0;top:300px;height:70px;background:#b89a62"></div>'
             '<div style="position:absolute;left:600px;top:160px;width:140px;height:110px;background:#7a4a2e;border-radius:4px"></div>'
             '<div style="position:absolute;left:585px;top:130px;width:170px;height:50px;background:#a8452c;border-radius:6px 6px 0 0"></div>'
             '<img src="images/heros.png" alt="" style="position:absolute;left:400px;top:250px;width:120px;height:120px;image-rendering:pixelated">'
             '<div style="position:absolute;left:20px;top:16px;font-size:24px;color:#e0414f;letter-spacing:3px">♥♥♥♥♡</div>')
    return ecran(decor + cases_rapides(), "#3d6b34", voile=False)        # (Les 4 cases : bloc commun avec la page Interface.)


# La fiche d'un combattant : nom, niveau, barre de vie (et de PM).
def fiche_combat(nom: str, niv: int, pv: int, pvmax: int, pm: tuple = None, large: int = 200) -> str:
    s = (f'<div style="width:{large}px;padding:8px 10px;background:rgba(18,15,26,.92);border:2px solid {OR};border-radius:6px">'
         f'<div style="display:flex;justify-content:space-between;font-size:15px"><strong style="color:#fff">{nom}</strong><span style="color:{OR2}">Niv. {niv}</span></div>'
         f'<div style="margin-top:5px;height:8px;background:#2a2236;border-radius:4px"><div style="width:{100 * pv // pvmax}%;height:8px;background:#e0414f;border-radius:4px"></div></div>'
         f'<div style="margin-top:3px;font-size:12px;color:#d8d2c4">{pv} / {pvmax} PV</div>')
    if pm:
        s += (f'<div style="margin-top:4px;height:6px;background:#2a2236;border-radius:3px"><div style="width:{100 * pm[0] // pm[1]}%;height:6px;background:#5a8fd8;border-radius:3px"></div></div>'
              f'<div style="margin-top:2px;font-size:12px;color:#d8d2c4">{pm[0]} / {pm[1]} PM</div>')
    return s + "</div>"


# Le bas de l'écran de combat : menu (Attaque, Objet, Fuir), attaques en 2 x 2 + leurs détails, et un texte.
def panneau_combat(texte: str) -> str:
    menu = "".join(
        f'<div style="padding:9px 12px;border-radius:6px;font-size:16px;{"background:#2a2036;border:2px solid " + OR + ";color:" + OR2 if i == 0 else "border:2px solid transparent;color:#d8d2c4"}">{n}</div>'
        for i, n in enumerate(("Attaque", "Objet", "Fuir")))
    attaques = "".join(
        f'<div style="padding:10px;background:{CASE};border:2px solid {OR2 if i == 0 else BORD};border-radius:6px;font-size:16px">{n}</div>'
        for i, n in enumerate(("Coup d'épée", "Coup de taille", "Parade", "Spéciale (2/4)")))
    details = '<div style="padding:8px 10px;background:#1c1726;border-radius:6px;font-size:13px;color:#d8d2c4;display:flex;gap:14px">Dégâts <b style="color:#fff">8</b> Précision <b style="color:#fff">95 %</b> PM <b style="color:#fff">0</b> Élément <b style="color:#fff">aucun</b></div>'
    return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:170px;background:rgba(18,15,26,.94);border-top:3px solid {OR};padding:16px 24px;display:flex;gap:24px">'
            f'<div style="display:flex;flex-direction:column;gap:6px;width:130px">{menu}</div>'
            f'<div style="width:500px;display:flex;flex-direction:column;gap:8px"><div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">{attaques}</div>{details}</div>'
            f'<p style="margin:0;flex:1;font-size:15px;line-height:1.4;color:#d8d2c4">{texte}</p></div>')


FOND_COMBAT = ('<div style="position:absolute;left:0;right:0;top:0;height:250px;background:#6fa3c7"></div>'
               '<div style="position:absolute;left:0;right:0;top:210px;height:70px;background:#3f6e3a"></div>'
               '<div style="position:absolute;left:0;right:0;top:260px;bottom:0;background:#5d8a3e"></div>')


# Un sprite posé, avec son ombre au sol.
def sprite(src: str, x: int, y: int, t: int, ombre: bool = True) -> str:
    o = f'<div style="position:absolute;left:{x + t * .25:.0f}px;top:{y + t * .86:.0f}px;width:{t * .5:.0f}px;height:{t * .1:.0f}px;background:rgba(0,0,0,.28);border-radius:50%"></div>' if ombre else ""
    return o + f'<img src="images/{src}" alt="" style="position:absolute;left:{x}px;top:{y}px;width:{t}px;height:{t}px;image-rendering:pixelated">'


# Combat A : face à face, de profil.
def maquette_combat_a() -> str:
    return ecran(FOND_COMBAT + sprite("heros_droite.png", 170, 150, 200) + sprite("gobelin.png", 600, 140, 210)
                 + f'<div style="position:absolute;left:150px;top:60px">{fiche_combat("Héros", 3, 46, 60, (8, 12))}</div>'
                 + f'<div style="position:absolute;left:600px;top:60px">{fiche_combat("Gobelin", 2, 18, 30)}</div>'
                 + panneau_combat("Le gobelin grogne et lève sa lame."), voile=False)


# Combat B : façon Pokémon (l'ennemi au loin en haut à droite, le héros devant en bas à gauche).
def maquette_combat_b() -> str:
    return ecran(FOND_COMBAT
                 + '<div style="position:absolute;left:560px;top:235px;width:260px;height:40px;background:#4e7a34;border-radius:50%"></div>'
                 + '<div style="position:absolute;left:90px;top:320px;width:300px;height:44px;background:#4e7a34;border-radius:50%"></div>'
                 + sprite("gobelin.png", 600, 90, 190, False) + sprite("heros_droite.png", 120, 140, 230, False)
                 + f'<div style="position:absolute;left:60px;top:40px">{fiche_combat("Gobelin", 2, 18, 30, large=240)}</div>'
                 + f'<div style="position:absolute;left:640px;top:262px">{fiche_combat("Héros", 3, 46, 60, (8, 12), 240)}</div>'
                 + panneau_combat("Un gobelin sauvage surgit !"), voile=False)


# Combat C : en groupe (Sept et plusieurs ennemis), avec l'ordre des tours en haut.
def maquette_combat_c() -> str:
    tours = "".join(f'<span style="padding:3px 8px;border-radius:10px;{"background:" + OR + ";color:#120f1a" if i == 0 else "background:#2a2236"}">{n}</span>'
                    for i, n in enumerate(("Héros", "Gobelin 1", "Sept", "Gobelin 2", "Gobelin 3")))
    return ecran(FOND_COMBAT
                 + f'<div style="position:absolute;left:50%;top:12px;transform:translateX(-50%);display:flex;gap:6px;align-items:center;padding:6px 10px;background:rgba(18,15,26,.9);border:2px solid #6b5a33;border-radius:20px;font-size:13px"><span style="color:#a89c80">Tours :</span>{tours}</div>'
                 + sprite("heros_droite.png", 150, 150, 190)
                 + sprite("gobelin.png", 520, 90, 150) + sprite("gobelin.png", 640, 150, 150) + sprite("gobelin.png", 540, 215, 150)
                 + f'<div style="position:absolute;left:598px;top:66px;color:{OR2};font-size:22px">▼</div>'
                 + f'<div style="position:absolute;left:20px;top:70px">{fiche_combat("Héros", 3, 46, 60, (8, 12), 180)}</div>'
                 + '<div style="position:absolute;right:20px;top:60px;display:flex;flex-direction:column;gap:6px">'
                 + fiche_combat("Gobelin 1", 2, 18, 30, large=150) + fiche_combat("Gobelin 2", 2, 30, 30, large=150) + fiche_combat("Gobelin 3", 1, 22, 22, large=150) + "</div>"
                 + panneau_combat("Cible : Gobelin 1 (◀ ▶ pour changer)"), voile=False)


# ------------------------------------------------------------------ 3 bis. NOUVEAUX MENUS DE COMBAT (08/12, sans panneau en bas)

# Les cœurs du héros : 1 cœur = 20 PV, rempli au quart près (46 PV sur 60 = 2 cœurs et quart).
def coeurs(pv: int, pvmax: int, t: int = 26) -> str:
    h = ""
    for i in range(pvmax // 20):                                         # Un cœur par tranche de 20 PV.
        part = max(0, min(20, pv - 20 * i)) / 20                         # Ce qui remplit ce cœur (0 à 1).
        part = round(part * 4) / 4                                       # Au quart près.
        h += (f'<div style="position:relative;width:{t}px;height:{t}px">{icone("coeur_vide", t)}'
              f'<div style="position:absolute;left:0;top:0;width:{t * part:.0f}px;height:{t}px;overflow:hidden">{icone("coeur", t)}</div></div>')
    return f'<div style="display:flex;gap:3px">{h}</div>'


# Une barre de vie façon Pokémon : verte, jaune sous la moitié, rouge sous le quart.
def barre_vie(pv: int, pvmax: int, h: int = 9) -> str:
    part = pv / pvmax
    couleur = "#58c25a" if part > .5 else "#e8c547" if part > .25 else "#e0414f"
    return (f'<div style="display:flex;align-items:center;gap:6px"><span style="font-size:11px;font-weight:700;color:{OR2}">PV</span>'
            f'<div style="flex:1;height:{h}px;background:#2a2236;border:1px solid #000;border-radius:{h}px"><div style="width:{part * 100:.0f}%;height:100%;background:{couleur};border-radius:{h}px"></div></div></div>')


# La fiche du héros : nom, niveau, barre de vie avec chiffres, PM, charge de la spéciale.
def fiche_heros(large: int = 230) -> str:
    return (f'<div style="width:{large}px;padding:8px 10px;background:rgba(18,15,26,.92);border:2px solid {OR};border-radius:6px">'
            f'<div style="display:flex;justify-content:space-between;font-size:15px;margin-bottom:5px"><strong style="color:#fff">Héros</strong><span style="color:{OR2}">Niv. 3</span></div>'
            + barre_vie(46, 60) +
            '<div style="text-align:right;font-size:12px;color:#d8d2c4">46 / 60</div>'
            '<div style="margin-top:2px;display:flex;align-items:center;gap:6px;font-size:11px;color:#d8d2c4"><b style="color:#8fb8f0">PM</b><div style="flex:1;height:6px;background:#2a2236;border-radius:3px"><div style="width:66%;height:6px;background:#5a8fd8;border-radius:3px"></div></div>8/12</div>'
            f'<div style="margin-top:4px;font-size:12px;color:#d8d2c4">Spéciale <span style="color:{OR2}">●●</span><span style="color:#4a4058">●●</span></div></div>')


# La fiche d'un ennemi : nom, niveau, barre de vie (sans chiffres, comme Pokémon).
def fiche_ennemi(nom: str, niv: int, pv: int, pvmax: int = 40, large: int = 190) -> str:
    return (f'<div style="width:{large}px;padding:6px 9px;background:rgba(18,15,26,.92);border:2px solid #8a4a4a;border-radius:6px">'
            f'<div style="display:flex;justify-content:space-between;font-size:14px;margin-bottom:4px"><strong style="color:#fff">{nom}</strong><span style="color:#e8a0a0">Niv. {niv}</span></div>'
            f'{barre_vie(pv, pvmax, 8)}</div>')


# L'ordre des tours, en haut au centre (décidé : présent dans tous les combats).
def ordre_tours(noms: tuple) -> str:
    t = "".join(f'<span style="padding:3px 8px;border-radius:10px;{"background:" + OR + ";color:#120f1a" if i == 0 else "background:#2a2236"}">{n}</span>' for i, n in enumerate(noms))
    return (f'<div style="position:absolute;left:50%;top:10px;transform:translateX(-50%);display:flex;gap:6px;align-items:center;padding:5px 10px;'
            f'background:rgba(18,15,26,.9);border:2px solid #6b5a33;border-radius:20px;font-size:13px;white-space:nowrap"><span style="color:#a89c80">Tours :</span>{t}</div>')


# Le texte du combat : une petite ligne sous l'ordre des tours (plus de grand cadre en bas).
def message(texte: str) -> str:
    return f'<div style="position:absolute;left:50%;top:48px;transform:translateX(-50%);font-size:15px;color:#fff;text-shadow:0 2px 0 #000;white-space:nowrap">{texte}</div>'


# Le décor du combat, différent selon le lieu (décidé).
def fond_lieu(lieu: str) -> str:
    if lieu == "foret":
        arbres = "".join(f'<div style="position:absolute;left:{x}px;top:{y}px;width:{t}px;height:{t}px;background:{c};border-radius:50%"></div>'
                         for x, y, t, c in ((-40, 60, 220, "#1f3a26"), (140, 20, 200, "#24442b"), (330, 70, 180, "#1f3a26"), (520, 10, 230, "#24442b"), (740, 50, 240, "#1f3a26")))
        return ('<div style="position:absolute;inset:0;background:#36553f"></div>' + arbres
                + '<div style="position:absolute;left:0;right:0;top:250px;bottom:0;background:#4d6e36"></div>'
                + '<div style="position:absolute;left:0;right:0;top:330px;height:60px;background:#7d6a45;opacity:.6"></div>')
    if lieu == "grotte":
        pics = "".join(f'<div style="position:absolute;left:{x}px;top:0;width:0;height:0;border-left:{t}px solid transparent;border-right:{t}px solid transparent;border-top:{t * 3}px solid #2b2430"></div>'
                       for x, t in ((40, 22), (210, 16), (400, 26), (610, 18), (800, 24)))
        return ('<div style="position:absolute;inset:0;background:#3d3542"></div>' + pics
                + '<div style="position:absolute;left:0;right:0;top:230px;bottom:0;background:#5b4e45"></div>'
                + '<div style="position:absolute;left:600px;top:60px;width:90px;height:90px;background:radial-gradient(#7ad0ff55,transparent 70%)"></div>')
    return FOND_COMBAT                                                        # La plaine.


# Un bouton rond de la roue (icône + nom dessous).
def bouton_rond(ic: str, nom: str, x: int, y: int, choisi: bool = False) -> str:
    t = 62 if choisi else 50
    bord = OR2 if choisi else BORD
    return (f'<div style="position:absolute;left:{x - t // 2}px;top:{y - t // 2}px;width:{t}px;height:{t}px;border-radius:50%;background:{CASE};border:3px solid {bord};'
            f'display:flex;align-items:center;justify-content:center;{"box-shadow:0 0 14px " + OR2 if choisi else ""}">{icone(ic, int(t * .55))}</div>'
            f'<div style="position:absolute;left:{x - 60}px;top:{y + t // 2 + 2}px;width:120px;text-align:center;font-size:12px;color:{OR2 if choisi else "#ece6d8"};text-shadow:0 1px 0 #000">{nom}</div>')


# Les détails de l'attaque choisie (petite bulle).
def details_attaque(nom: str, x: int, y: int, largeur: int = 230) -> str:
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:{largeur}px;padding:8px 10px;background:rgba(18,15,26,.94);border:2px solid #ece0b8;border-radius:6px">'
            f'<strong style="color:#fff;font-size:15px">{nom}</strong>'
            '<div style="margin-top:4px;display:grid;grid-template-columns:1fr 1fr;gap:2px 10px;font-size:12px;color:#d8d2c4">'
            '<span>Dégâts <b style="color:#fff">8</b></span><span>Précision <b style="color:#fff">95 %</b></span><span>PM <b style="color:#fff">0</b></span><span>Élément <b style="color:#fff">aucun</b></span></div></div>')


# Menu A : la ROUE autour du héros (comme Secret of Mana). Ici : face à face, en forêt.
def maquette_menu_roue() -> str:
    cx, cy, r = 250, 285, 135                                                 # Le centre du héros et le rayon de la roue.
    import math
    items = (("epee", "Coup d'épée", True), ("epee", "Coup de taille", False), ("etoile", "Spéciale", False),
             ("botte", "Fuir", False), ("potion", "Objet", False), ("bouclier", "Parade", False))
    roue = "".join(bouton_rond(ic, n, int(cx + r * math.sin(2 * math.pi * k / 6)), int(cy - r * math.cos(2 * math.pi * k / 6)), c) for k, (ic, n, c) in enumerate(items))
    return ecran(fond_lieu("foret") + sprite("heros_droite.png", 155, 190, 190) + sprite("gobelin.png", 610, 180, 200)
                 + ordre_tours(("Héros", "Gobelin")) + message("Le gobelin grogne et lève sa lame.")
                 + f'<div style="position:absolute;left:20px;top:20px">{fiche_heros()}</div>'
                 + f'<div style="position:absolute;right:30px;top:120px">{fiche_ennemi("Gobelin", 2, 25)}</div>'
                 + roue + details_attaque("Coup d'épée", 400, 110)
                 + '<div style="position:absolute;left:0;right:0;bottom:8px;text-align:center;font-size:13px;color:#d8d2c4;text-shadow:0 1px 0 #000">◀ ▶ tourner la roue · E : valider</div>', voile=False)


# Menu B : les FLÈCHES directes (comme Sea of Stars) : une attaque par flèche, un seul appui. Ici : façon Pokémon, dans une grotte.
def maquette_menu_fleches(touches: tuple = ("↑", "→", "↓", "←"), aide: str = "Q : Objet · Échap : Fuir",
                          cases: tuple = (("Coup de taille", "epee"), ("Coup d'épée", "epee"), ("Parade", "bouclier"), ("Spéciale", "etoile")),
                          bulle: str = "", texte: str = "Un gobelin surgit de l'ombre !") -> str:
    def touche(fleche: str, nom: str, ic: str, x: int, y: int, choisi: bool = False) -> str:
        bord = OR2 if choisi else BORD
        return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:150px;display:flex;align-items:center;gap:6px;padding:5px 8px;background:rgba(18,15,26,.92);border:2px solid {bord};border-radius:8px;{"box-shadow:0 0 12px " + OR2 if choisi else ""}">'
                f'<span style="width:24px;height:24px;border-radius:4px;background:#ece6d8;color:#120f1a;font-weight:700;display:flex;align-items:center;justify-content:center;font-size:14px">{fleche}</span>'
                f'{icone(ic, 22)}<span style="font-size:13px;color:{OR2 if choisi else "#ece6d8"}">{nom}</span></div>')
    (n0, i0), (n1, i1), (n2, i2), (n3, i3) = cases                       # Haut, droite (choisie), bas, gauche.
    croix = (touche(touches[0], n0, i0, 300, 205) + touche(touches[1], n1, i1, 395, 262, True)
             + touche(touches[2], n2, i2, 300, 319) + touche(touches[3], n3, i3, 205, 262))
    return ecran(fond_lieu("grotte")
                 + '<div style="position:absolute;left:560px;top:215px;width:260px;height:40px;background:#4a3f38;border-radius:50%"></div>'
                 + '<div style="position:absolute;left:30px;top:410px;width:280px;height:44px;background:#4a3f38;border-radius:50%"></div>'
                 + sprite("gobelin.png", 600, 70, 190, False) + sprite("heros_droite.png", 40, 230, 230, False)
                 + ordre_tours(("Héros", "Gobelin")) + message(texte)
                 + f'<div style="position:absolute;left:380px;top:90px">{fiche_ennemi("Gobelin", 2, 40, large=190)}</div>'
                 + f'<div style="position:absolute;right:20px;bottom:20px">{fiche_heros()}</div>'
                 + croix + (bulle or details_attaque("Coup d'épée", 560, 290, 210))
                 + f'<div style="position:absolute;left:210px;top:390px;font-size:12px;color:#d8d2c4;text-shadow:0 1px 0 #000">{aide}</div>', voile=False)


# Menu C : la LISTE à côté du héros (comme Octopath Traveler), avec la sous-liste qui s'ouvre. Ici : en groupe, dans la plaine.
def maquette_menu_liste() -> str:
    def ligne(nom: str, choisi: bool = False, fleche: bool = False) -> str:
        return (f'<div style="padding:5px 10px;border-radius:4px;font-size:14px;{"background:#2a2036;color:" + OR2 if choisi else "color:#ece6d8"}">'
                f'{"▶ " if choisi else ""}{nom}{" ›" if fleche else ""}</div>')
    liste = (f'<div style="position:absolute;left:250px;top:170px;width:130px;padding:6px;background:rgba(18,15,26,.94);border:2px solid {OR};border-radius:6px">'
             + ligne("Attaque", True, True) + ligne("Spéciale", fleche=True) + ligne("Objet", fleche=True) + ligne("Parade") + ligne("Fuir") + "</div>")
    sous = (f'<div style="position:absolute;left:388px;top:170px;width:190px;padding:6px;background:rgba(18,15,26,.94);border:2px solid {OR};border-radius:6px">'
            + ligne("Coup d'épée", True) + ligne("Coup de taille") + "</div>")
    return ecran(fond_lieu("plaine")
                 + sprite("heros_droite.png", 70, 170, 190)
                 + sprite("gobelin.png", 560, 110, 150) + sprite("gobelin.png", 660, 175, 150) + sprite("gobelin.png", 570, 250, 150)
                 + f'<div style="position:absolute;left:628px;top:92px;color:{OR2};font-size:22px">▼</div>'
                 + ordre_tours(("Héros", "Gobelin 1", "Gobelin 2", "Gobelin 3")) + message("Cible : Gobelin 1 (◀ ▶ pour changer)")
                 + f'<div style="position:absolute;left:20px;top:20px">{fiche_heros()}</div>'
                 + '<div style="position:absolute;right:14px;top:90px;display:flex;flex-direction:column;gap:5px">'
                 + fiche_ennemi("Gobelin 1", 2, 25, large=140) + fiche_ennemi("Gobelin 2", 2, 40, large=140) + fiche_ennemi("Gobelin 3", 1, 20, 20, 140) + "</div>"
                 + liste + sous + details_attaque("Coup d'épée", 388, 262, 190), voile=False)


# Menu D : les CARTES d'attaque (comme Slay the Spire) : posées en éventail sur la scène, la carte choisie se lève et montre ses détails.
def maquette_menu_cartes() -> str:
    def carte(ic: str, nom: str, x: int, angle: int, choisie: bool = False, cout: str = "") -> str:
        h, l = (190, 130) if choisie else (150, 104)
        y = 300 if choisie else 380
        bord = OR2 if choisie else "#8a7a55"
        details = ('<div style="margin-top:6px;font-size:11px;line-height:1.35;color:#d8d2c4">Dégâts <b style="color:#fff">8</b><br>Précision <b style="color:#fff">95 %</b><br>Élément <b style="color:#fff">aucun</b></div>' if choisie else "")
        return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:{l}px;height:{h}px;transform:rotate({angle}deg);background:linear-gradient(#2a2036,#1a1424);border:3px solid {bord};border-radius:10px;'
                f'padding:8px;text-align:center;{"box-shadow:0 0 18px " + OR2 + ";z-index:2" if choisie else "box-shadow:0 4px 0 rgba(0,0,0,.5)"}">'
                f'<div style="font-size:{14 if choisie else 12}px;color:{OR2 if choisie else "#ece6d8"};font-weight:700">{nom}</div>'
                f'<div style="margin:6px auto 0;width:{56 if choisie else 44}px;height:{56 if choisie else 44}px;background:#120f1a;border-radius:8px;display:flex;align-items:center;justify-content:center">{icone(ic, 38 if choisie else 30)}</div>'
                f'{details}{f"<div style=\'position:absolute;right:6px;top:-12px;padding:1px 6px;background:#5a8fd8;border-radius:8px;font-size:11px;color:#fff\'>{cout}</div>" if cout else ""}</div>')
    main = (carte("bouclier", "Parade", 250, -12) + carte("epee", "Coup de taille", 345, -5) + carte("etoile", "Spéciale", 535, 5, cout="2/4")
            + carte("potion", "Objet", 630, 12) + carte("epee", "Coup d'épée", 418, 0, True))
    return ecran(fond_lieu("foret") + sprite("heros_droite.png", 90, 120, 200) + sprite("gobelin.png", 650, 110, 200)
                 + ordre_tours(("Héros", "Gobelin")) + message("Le gobelin grogne et lève sa lame.")
                 + f'<div style="position:absolute;left:20px;top:20px">{fiche_heros()}</div>'
                 + f'<div style="position:absolute;right:30px;top:80px">{fiche_ennemi("Gobelin", 2, 25)}</div>'
                 + main
                 + '<div style="position:absolute;right:16px;bottom:10px;font-size:12px;color:#d8d2c4;text-shadow:0 1px 0 #000">◀ ▶ choisir · E : jouer · Échap : Fuir</div>', voile=False)


# Menu E : la BARRE D'ACTIONS (comme la barre rapide T, façon jeux d'action) : grosses icônes numérotées 1 à 6 en bas à droite, bulle de détails au-dessus de la choisie.
def maquette_menu_icones() -> str:
    actions = (("1", "epee", "Coup d'épée", True), ("2", "epee", "Coup de taille", False), ("3", "etoile", "Spéciale", False),
               ("4", "bouclier", "Parade", False), ("5", "potion", "Objet", False), ("6", "botte", "Fuir", False))
    cases = "".join(
        f'<div style="width:{68 if c else 58}px;height:{68 if c else 58}px;position:relative;background:{CASE};border:3px solid {OR2 if c else BORD};border-radius:8px;'
        f'display:flex;align-items:center;justify-content:center;{"box-shadow:0 0 14px " + OR2 + ";transform:translateY(-8px)" if c else ""}">{icone(ic, 38 if c else 32)}'
        f'<span style="position:absolute;left:4px;top:1px;font-size:13px;color:{OR2}">{t}</span></div>' for t, ic, n, c in actions)
    barre = f'<div style="position:absolute;right:24px;bottom:18px;display:flex;align-items:flex-end;gap:8px">{cases}</div>'
    return ecran(fond_lieu("grotte")
                 + '<div style="position:absolute;left:560px;top:215px;width:260px;height:40px;background:#4a3f38;border-radius:50%"></div>'
                 + sprite("gobelin.png", 600, 70, 190, False) + sprite("heros_droite.png", 40, 210, 230, False)
                 + ordre_tours(("Héros", "Gobelin")) + message("Un gobelin surgit de l'ombre !")
                 + f'<div style="position:absolute;left:380px;top:90px">{fiche_ennemi("Gobelin", 2, 40, large=190)}</div>'
                 + f'<div style="position:absolute;left:20px;bottom:20px">{fiche_heros()}</div>'
                 + details_attaque("Coup d'épée", 470, 330) + barre
                 + '<div style="position:absolute;right:24px;bottom:2px;font-size:11px;color:#d8d2c4">1 à 6 ou ◀ ▶ · E : valider</div>', voile=False)


ATTAQUES = (("Coup d'épée", "epee", "8", "95 %", "0", "Aucun", "#8d8a99"), ("Coup de taille", "epee", "12", "80 %", "0", "Aucun", "#8d8a99"),
            ("Lame ardente", "etoile", "18", "90 %", "4", "Feu", "#e0703a"), ("Parade", "bouclier", "—", "100 %", "0", "Aucun", "#8d8a99"))


# Une grande case d'attaque façon Pokémon : nom en grand, couleur de l'élément, et TOUTES ses stats dedans.
def grande_attaque(a: tuple, choisie: bool, l: int, h: int) -> str:
    nom, ic, deg, prec, pm, elem, coul = a
    bord = OR2 if choisie else "#000"
    return (f'<div style="width:{l}px;height:{h}px;position:relative;border-radius:10px;border:3px solid {bord};background:linear-gradient({coul},{coul}cc 60%,#1c1726);'
            f'padding:8px 12px;{"box-shadow:0 0 16px " + OR2 if choisie else ""}">'
            f'<div style="display:flex;align-items:center;gap:8px">{icone(ic, 28)}<strong style="font-size:18px;color:#fff;text-shadow:0 2px 0 #000;white-space:nowrap">{nom}</strong>'
            f'<span style="margin-left:auto;padding:2px 8px;border-radius:8px;background:#120f1acc;font-size:12px;color:#fff">{elem}</span></div>'
            f'<div style="margin-top:8px;display:flex;gap:12px;white-space:nowrap;font-size:12px;color:#fff;text-shadow:0 1px 0 #000">'
            f'<span>Dégâts <b style="font-size:15px">{deg}</b></span><span>Précision <b style="font-size:15px">{prec}</b></span><span>PM <b style="font-size:15px">{pm}</b></span></div></div>')


# Menu F : façon Pokémon classique, mais les 4 attaques en GRAND (2 x 2) avec leurs stats dedans ; Objet et Fuir à droite.
def maquette_pokemon_grand() -> str:
    grille = "".join(grande_attaque(a, i == 0, 330, 82) for i, a in enumerate(ATTAQUES))
    cote = "".join(f'<div style="height:{82 if i == 0 else 82}px;width:150px;border-radius:10px;border:3px solid #000;background:{c};display:flex;align-items:center;justify-content:center;gap:8px;font-size:19px;color:#fff;text-shadow:0 2px 0 #000">{icone(ic, 26)}{n}</div>'
                   for i, (n, ic, c) in enumerate((("Objet", "potion", "#3f7a52"), ("Fuir", "botte", "#4a5a8a"))))
    return ecran(fond_lieu("plaine")
                 + '<div style="position:absolute;left:560px;top:175px;width:260px;height:40px;background:#4e7a34;border-radius:50%"></div>'
                 + '<div style="position:absolute;left:60px;top:265px;width:280px;height:40px;background:#4e7a34;border-radius:50%"></div>'
                 + sprite("gobelin.png", 600, 30, 170, False) + sprite("heros_droite.png", 100, 100, 190, False)
                 + ordre_tours(("Héros", "Gobelin"))
                 + f'<div style="position:absolute;left:60px;top:50px">{fiche_ennemi("Gobelin", 2, 25)}</div>'
                 + f'<div style="position:absolute;right:40px;top:200px">{fiche_heros()}</div>'
                 + f'<div style="position:absolute;left:0;right:0;bottom:0;height:208px;background:rgba(18,15,26,.96);border-top:3px solid {OR};padding:14px 20px;display:flex;gap:12px">'
                 + f'<div style="display:grid;grid-template-columns:330px 330px;gap:10px">{grille}</div>'
                 + f'<div style="display:flex;flex-direction:column;gap:10px">{cote}</div></div>', voile=False)


# Menu G : façon Pokémon récent (Écarlate et Violet) : les 4 attaques en grandes bandes à droite, la scène reste visible.
def maquette_pokemon_droite() -> str:
    bandes = "".join(f'<div style="transform:translateX({-24 if i == 0 else 0}px)">{grande_attaque(a, i == 0, 400, 76)}</div>' for i, a in enumerate(ATTAQUES))
    return ecran(fond_lieu("foret") + sprite("heros_droite.png", 40, 170, 230) + sprite("gobelin.png", 330, 60, 180)
                 + ordre_tours(("Héros", "Gobelin")) + message("Que doit faire le héros ?")
                 + f'<div style="position:absolute;left:20px;top:20px">{fiche_ennemi("Gobelin", 2, 25)}</div>'
                 + f'<div style="position:absolute;left:20px;bottom:16px">{fiche_heros()}</div>'
                 + f'<div style="position:absolute;right:20px;top:96px;display:flex;flex-direction:column;align-items:flex-end;gap:10px">{bandes}</div>'
                 + '<div style="position:absolute;right:20px;bottom:12px;display:flex;gap:10px;font-size:14px;color:#fff">'
                 + f'<span style="padding:6px 12px;background:#3f7a52;border:2px solid #000;border-radius:8px">{icone("potion", 16)} Q : Objet</span>'
                 + f'<span style="padding:6px 12px;background:#4a5a8a;border:2px solid #000;border-radius:8px">{icone("botte", 16)} Échap : Fuir</span></div>', voile=False)


# Le menu choisi, niveau 1 : les TYPES d'attaques en croix (la liste grandira avec le jeu).
def maquette_combat_types() -> str:
    bulle = (f'<div style="position:absolute;left:560px;top:290px;width:210px;padding:8px 10px;background:rgba(18,15,26,.94);border:2px solid #ece0b8;border-radius:6px">'
             '<strong style="color:#fff;font-size:15px">Arme</strong><p style="margin:4px 0 0;font-size:12px;color:#d8d2c4">Les attaques de l\'épée de bois : 2 attaques. E pour les voir.</p></div>')
    return maquette_menu_fleches(("Z", "D", "S", "Q"), "ZQSD : choisir · E : ouvrir · Tab : Objets · Échap : Fuir",
                                 (("Sorts", "etoile"), ("Arme", "epee"), ("Défense", "bouclier"), ("Spéciale", "etoile")), bulle)


# Le menu choisi, niveau 2 : après E sur « Arme », ses attaques dans la même croix ; A revient aux types.
def maquette_combat_attaques() -> str:
    return maquette_menu_fleches(("Z", "D", "S", "Q"), "ZQSD : choisir · E : attaquer · A : retour",
                                 (("Coup de taille", "epee"), ("Coup d'épée", "epee"), ("(vide)", ""), ("(vide)", "")), "", "Arme : quelle attaque ?")


# Les 3 allures d'un personnage côte à côte (A, B, C), faites par Gemini (images dans outils/choix_personnages/).
def maquette_perso(cle: str, textes: dict) -> str:
    h = ""
    for k, (l, t) in enumerate(textes.items()):
        x = 20 + k * 315                                                  # Une colonne par allure.
        h += (f'<div style="position:absolute;left:{x + 125}px;top:16px;min-width:44px;padding:0 6px;height:44px;border-radius:8px;background:{OR};color:#120f1a;font-size:26px;font-weight:700;display:flex;align-items:center;justify-content:center">{l}</div>'
              f'<img src="images/personnages/{cle}_{l}.png" alt="" style="position:absolute;left:{x + 17}px;top:70px;width:260px;height:260px;image-rendering:pixelated">'
              f'<p style="position:absolute;left:{x}px;top:395px;width:295px;margin:0;padding:10px;background:rgba(18,15,26,.9);border-radius:6px;font-size:15px;line-height:1.35;color:#ece6d8">{t}</p>')
    return ecran('<div style="position:absolute;left:0;right:0;top:300px;bottom:0;background:#3d6b34"></div>' + h, "#6fa3c7", voile=False)


# Trio Jin, Lysa, Sept côte à côte pour comparer une variante « manga » (assemblages LPC).
def maquette_perso_trio(lettre: str, fiches: list, motif: str = "manga") -> str:   # motif : « manga » ou « contraste ».
    h = ""
    for k, (cle, nom, desc) in enumerate(fiches):
        x = 20 + k * 315
        h += (f'<div style="position:absolute;left:{x + 70}px;top:14px;width:155px;height:40px;border-radius:8px;background:{OR};color:#120f1a;font-size:24px;font-weight:700;display:flex;align-items:center;justify-content:center">{e(nom)}</div>'
              f'<img src="images/personnages/{cle}_{motif}_{lettre}.png" alt="" style="position:absolute;left:{x + 17}px;top:66px;width:260px;height:260px;image-rendering:pixelated">'
              f'<p style="position:absolute;left:{x}px;top:368px;width:295px;margin:0;padding:10px;background:rgba(18,15,26,.92);border:2px solid {BORD};border-radius:6px;font-size:14px;line-height:1.35;color:#ece6d8">{e(desc)}</p>')
    return ecran('<div style="position:absolute;left:0;right:0;top:300px;bottom:0;background:#3d6b34"></div>' + h, "#6fa3c7", voile=False)


# Scène dense de forêt du CH1 avec légende CH1 / H1 et liste des objets posés.
def maquette_foret_ch1(image: str, legende: str, objets: str) -> str:
    return ecran(
        f'<img src="images/forets/{image}" alt="" style="position:absolute;inset:0;width:960px;height:540px;image-rendering:pixelated">'
        f'<div style="position:absolute;left:16px;top:14px;padding:7px 14px;background:rgba(18,15,26,.92);border:2px solid {OR};border-radius:8px;font-size:15px;color:{OR2}">{e(legende)}</div>'
        f'<div style="position:absolute;left:16px;right:16px;bottom:14px;padding:8px 14px;background:rgba(18,15,26,.9);border:2px solid {BORD};border-radius:8px;font-size:14px;color:#ece6d8">{e(objets)}</div>',
        voile=False,
    )


# Maquette audio : approche d'un PNJ (bulle « ! »).
def maquette_son_pnj(fichier: str, titre: str, desc: str) -> str:
    scene = (
        '<img src="images/divers/valcreux_pont.png" alt="" style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
        '<div style="position:absolute;inset:0;background:rgba(12,10,18,.52)"></div>'
        '<img src="images/heros_droite.png" alt="" style="position:absolute;left:240px;top:195px;width:192px;height:192px;image-rendering:pixelated">'
        '<img src="images/divers/roland.png" alt="" style="position:absolute;left:510px;top:195px;width:192px;height:192px;image-rendering:pixelated">'
        f'<div style="position:absolute;left:584px;top:138px;width:44px;height:44px;background:#fffdf2;border:3px solid #120f1a;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:28px;font-weight:700;color:#d23a4a">!</div>'
        f'<div style="position:absolute;left:60px;right:60px;bottom:24px;padding:14px 18px;background:rgba(18,15,26,.95);border:2px solid {OR};border-radius:10px;display:flex;align-items:center;gap:18px">'
        f'<div style="flex:1"><strong style="font-size:19px;color:{OR2}">{e(titre)}</strong><p style="margin:4px 0 0;font-size:14px;color:#d8d2c4">{e(desc)}</p></div>'
        f'<div style="width:310px"><audio controls preload="metadata" src="sons/{e(fichier)}" style="width:100%;height:38px"></audio>'
        f'<div style="margin-top:4px;font-size:12px;color:#a89c80;display:flex;align-items:center;gap:8px"><span>Actuel (bong) :</span><audio controls preload="metadata" src="sons/pnj_actuel_bong.ogg" style="width:190px;height:26px"></audio></div></div></div>'
    )
    return ecran(scene, voile=False)


# Maquette audio : fatigue (endurance vide, goutte de sueur).
def maquette_son_fatigue(fichier: str, titre: str, desc: str, silencieux: bool = False) -> str:
    lecteur = (f'<div style="padding:10px 14px;background:{CASE};border:2px solid {BORD};border-radius:8px;font-size:15px;color:#9de88c">Aucun son : retour visuel seul (goutte 💧)</div>'
               if silencieux else f'<audio controls preload="metadata" src="sons/{e(fichier)}" style="width:320px;height:40px"></audio>')
    scene = (
        '<img src="images/divers/valcreux_pont.png" alt="" style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
        '<div style="position:absolute;inset:0;background:rgba(12,10,18,.52)"></div>'
        '<img src="images/heros_droite.png" alt="" style="position:absolute;left:384px;top:175px;width:192px;height:192px;image-rendering:pixelated">'
        '<div style="position:absolute;left:456px;top:125px;width:44px;height:44px;background:#fffdf2;border:3px solid #120f1a;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:24px">💧</div>'
        '<div style="position:absolute;left:532px;top:148px;width:28px;height:28px;border-radius:50%;border:5px solid #e0414f;background:rgba(18,15,26,.85)"></div>'
        f'<div style="position:absolute;left:402px;top:100px;padding:3px 10px;background:rgba(18,15,26,.9);border:1px solid {BORD};border-radius:6px;font-size:13px;color:#f2cc73">Trop fatigué…</div>'
        f'<div style="position:absolute;left:60px;right:60px;bottom:24px;padding:16px 18px;background:rgba(18,15,26,.95);border:2px solid {OR};border-radius:10px;display:flex;align-items:center;gap:18px">'
        f'<div style="flex:1"><strong style="font-size:19px;color:{OR2}">{e(titre)}</strong><p style="margin:4px 0 0;font-size:14px;color:#d8d2c4">{e(desc)}</p></div>'
        f'<div>{lecteur}</div></div>'
    )
    return ecran(scene, voile=False)


# Maquettes « Plus tard » : préparent les 6 pistes de réalisme avec de vraies images du jeu et sprites LPC.
def _carte_plus_tard(x: int, y: int, l: int, h: int, titre: str, corps: str, note: str) -> str:
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:{l}px;height:{h}px;background:rgba(18,15,26,.94);border:2px solid {OR};border-radius:10px;padding:12px;display:flex;flex-direction:column;gap:8px;overflow:hidden">'
            f'<strong style="font-size:18px;color:{OR2}">{e(titre)}</strong>'
            f'<div style="flex:1;position:relative;background:{CASE};border:1px solid {BORD};border-radius:6px;overflow:hidden;display:flex;align-items:center;justify-content:center">{corps}</div>'
            f'<p style="margin:0;font-size:13px;line-height:1.3;color:#d8d2c4">{e(note)}</p></div>')


def maquette_plus_tard_dehors() -> str:
    vent = ('<img src="images/divers/linge_vent.png" alt="" style="position:absolute;left:30px;top:16px;width:210px;image-rendering:pixelated">'
            '<img src="images/divers/herbe_vent.png" alt="" style="position:absolute;left:8px;bottom:10px;width:255px;image-rendering:pixelated">'
            f'<div style="position:absolute;right:14px;top:14px;font-size:20px;color:{OR2}">〰 〰</div>')
    sol = ('<img src="images/divers/flaque_jeu.png" alt="" style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
           '<div style="position:absolute;left:95px;bottom:28px;width:14px;height:8px;background:rgba(30,20,12,.65);border-radius:50%"></div>'
           '<div style="position:absolute;left:125px;bottom:48px;width:14px;height:8px;background:rgba(30,20,12,.65);border-radius:50%"></div>'
           '<div style="position:absolute;left:155px;bottom:68px;width:14px;height:8px;background:rgba(30,20,12,.65);border-radius:50%"></div>')
    saisons = ('<img src="images/divers/arbre_automne.png" alt="" style="position:absolute;left:10px;bottom:6px;height:185px;image-rendering:pixelated">'
               '<img src="images/divers/arbre_hiver.png" alt="" style="position:absolute;right:14px;bottom:6px;height:195px;image-rendering:pixelated">')
    return ecran(
        _carte_plus_tard(22, 24, 292, 492, "1. Le vent", vent, "Herbes, arbres et linge qui penchent ensemble (plus fort sous l'orage).")
        + _carte_plus_tard(334, 24, 292, 492, "2. Sol mouillé & traces", sol, "Pas dans la boue ou la neige qui s'effacent, sol sombre sous la pluie.")
        + _carte_plus_tard(646, 24, 292, 492, "3. Saisons", saisons, "Feuilles rousses à l'automne, neige en hiver (d'après les arbres LPC)."),
        "#1b2620", voile=False,
    )


def maquette_plus_tard_perso() -> str:
    fenetres = ('<img src="images/divers/auberge_jeu.png" alt="" style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
                '<div style="position:absolute;left:45px;top:35px;width:110px;height:210px;background:linear-gradient(155deg,rgba(255,228,140,.48),rgba(255,228,140,0));clip-path:polygon(15% 0,65% 0,100% 100%,0 100%)"></div>')
    expressions = ('<img src="images/divers/heros_emote.png" alt="" style="width:185px;height:185px;image-rendering:pixelated">'
                   f'<div style="position:absolute;left:22px;top:18px;padding:4px 8px;background:#120f1a;border:2px solid {OR};border-radius:8px;font-size:18px">! ? ♪ 💧 ♥</div>')
    anims = ('<img src="images/divers/heros_assis.png" alt="" style="position:absolute;left:18px;bottom:24px;width:160px;height:160px;image-rendering:pixelated">'
             '<img src="images/divers/pain_lpc.png" alt="" style="position:absolute;right:24px;bottom:48px;width:72px;height:72px;image-rendering:pixelated">')
    return ecran(
        _carte_plus_tard(22, 24, 292, 492, "4. Lumière des fenêtres", fenetres, "Rayon de soleil ou de lune dans les maisons, qui tourne avec l'heure.")
        + _carte_plus_tard(334, 24, 292, 492, "5. Expressions", expressions, "Visages expressifs ou bulles d'émotion pendant les dialogues.")
        + _carte_plus_tard(646, 24, 292, 492, "6. Animations", anims, "S'asseoir sur un banc ou une souche, manger un pain (pose LPC existante)."),
        "#221c2a", voile=False,
    )


def maquette_plus_tard_six() -> str:
    vignettes = (
        ("Vent", '<img src="images/divers/herbe_vent.png" alt="" style="width:210px;image-rendering:pixelated">', "Souffle léger sur herbes"),
        ("Sol & traces", '<img src="images/divers/flaque_jeu.png" alt="" style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">', "3 pas qui s'effacent"),
        ("Fenêtres", '<img src="images/divers/auberge_jeu.png" alt="" style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">', "1 rayon doré fixe"),
        ("Expressions", '<img src="images/divers/heros_emote.png" alt="" style="height:110px;image-rendering:pixelated">', "Joie / surprise"),
        ("Saisons", '<img src="images/divers/arbre_automne.png" alt="" style="height:112px;image-rendering:pixelated">', "1 arbre roux d'essai"),
        ("S'asseoir / manger", '<img src="images/divers/heros_assis.png" alt="" style="height:110px;image-rendering:pixelated"><img src="images/divers/pain_lpc.png" alt="" style="height:48px;image-rendering:pixelated">', "Pose assise LPC"),
    )
    blocs = ""
    for i, (t, img, n) in enumerate(vignettes):
        col, lig = i % 3, i // 3
        blocs += _carte_plus_tard(20 + col * 312, 20 + lig * 255, 296, 238, t, img, n)
    return ecran(blocs, "#161320", voile=False)



# ------------------------------------------------------------------ ICÔNES (demande du 09/12 : « les émojis font IA »)
ICONES_JEU = RACINE / "assets" / "graphismes" / "lpc" / "objets" / "icones" / "rpg"   # 496 icônes pixel (7Soul1, CC0).
# Pour les pages (proposition A) : le sens → l'icône du jeu.
ICONES_PAGES = {"journal": "I_Scroll", "classement": "Ac_Medal01", "versions": "I_Map", "testeurs": "I_Book",
                "verifier": "I_Mirror", "encours": "I_Clock", "corrige": "I_Key01", "idee": "S_Light01",
                "bloquant": "P_Red01", "genant": "P_Orange01", "detail": "P_Green01",
                "or": "Ac_Medal01", "argent": "Ac_Medal02", "bronze": "Ac_Medal03"}
# Pour les pages (proposition B) : petites icônes dessinées à la main, une seule couleur (grille 9 x 9, « X » = plein).
DESSINS_PAGES = {
    "journal": ["XXXXXXX..", "X.....XX.", "X.XXX..X.", "X.....X..", "X.XXX.X..", "X.....X..", "X.XX..X..", "XXXXXXXX.", ".XXXXXXX."],
    "classement": ["XXX...XXX", ".XX...XX.", "..XX.XX..", "...XXX...", "..XXXXX..", ".XX...XX.", ".X.....X.", ".XX...XX.", "..XXXXX.."],
    "versions": ["X..XX..X.", "XXX.XXX.X", "X.X.X.X.X", "X.X.X.X.X", "X.X.X.X.X", "X.X.X.X.X", "XXX.XXX.X", ".X..X..XX", "........."],
    "testeurs": ["...XXX...", "..X...X..", "..X...X..", "...XXX...", "..XXXXX..", ".X.....X.", ".X.....X.", ".XXXXXXX.", "........."],
    "verifier": ["..XXX....", ".X...X...", "X.....X..", "X.....X..", "X.....X..", ".X...X...", "..XXXXX..", "......XX.", ".......XX"],
    "encours": ["..XXXXX..", ".X..X..X.", "X...X...X", "X...X...X", "X...XXX.X", "X.......X", "X.......X", ".X.....X.", "..XXXXX.."],
    "corrige": [".........", "........X", ".......XX", "X.....XX.", "XX...XX..", ".XX.XX...", "..XXX....", "...X.....", "........."],
    "idee": ["...XXX...", "..X...X..", ".X.....X.", ".X.....X.", ".X.....X.", "..X...X..", "...XXX...", "...XXX...", "....X...."],
    "bloquant": ["..XXXXX..", ".XXXXXXX.", "XXXXXXXXX", "XXXXXXXXX", "XXXXXXXXX", "XXXXXXXXX", "XXXXXXXXX", ".XXXXXXX.", "..XXXXX.."],
}
DESSINS_PAGES["genant"] = DESSINS_PAGES["detail"] = DESSINS_PAGES["bloquant"]
DESSINS_PAGES["or"] = DESSINS_PAGES["argent"] = DESSINS_PAGES["bronze"] = DESSINS_PAGES["classement"]   # Les médailles du podium.
COULEURS_GRAVITE = {"bloquant": "#e0484f", "genant": "#f08a3c", "detail": "#6cc04a", "argent": "#c9d1d9", "bronze": "#c58a4f"}   # (or : la couleur par défaut, dorée)


# Une icône pour la maquette des pages, selon le style : A = icône du jeu, B = dessin d'une couleur, C = rien.
def icone_page(sens: str, style: str, taille: int = 22) -> str:
    if style == "A":
        return f'<img src="images/icones/{ICONES_PAGES[sens]}.png" alt="" width="{taille}" height="{taille}" style="image-rendering:pixelated;vertical-align:middle">'
    if style == "B":
        couleur = COULEURS_GRAVITE.get(sens, "#f2cc73")
        rects = "".join(f'<rect x="{x}" y="{y}" width="1" height="1"/>' for y, ligne in enumerate(DESSINS_PAGES[sens]) for x, c in enumerate(ligne) if c == "X")
        return f'<svg viewBox="0 0 9 9" width="{taille}" height="{taille}" fill="{couleur}" shape-rendering="crispEdges" style="vertical-align:middle" aria-hidden="true">{rects}</svg>'
    return ""


# La maquette d'un morceau du tableau des testeurs (onglets, carte, ligne du journal, podium) dans un style.
def maquette_icones_pages(style: str) -> str:
    i = lambda sens, t=26: icone_page(sens, style, 34 if style == "A" else t)   # Icônes du jeu : taille réelle (34 px), sinon floues.
    pastille = lambda texte, coul: f'<span style="display:inline-block;padding:1px 8px;border-radius:10px;background:{coul}33;color:{coul};font-weight:700;font-size:12px">{texte}</span>'
    grav = (lambda sens, mot: f'{i(sens, 22)} {mot}') if style != "C" else (lambda sens, mot: pastille(mot.upper(), COULEURS_GRAVITE[sens]))
    onglet = lambda sens, mot: f'<span style="border:2px solid #3d3350;border-radius:6px;padding:4px 8px;display:inline-flex;gap:6px;align-items:center">{i(sens, 24)}{mot}</span>'
    medaille = lambda sens, nom, pts, h: f'<div style="width:110px;height:{h + 20}px;border:2px solid #3d3350;border-radius:6px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px">{i(sens, 40) if style != "C" else f"<b style=\'font-size:20px;color:#f2cc73\'>{ {"or": "1er", "argent": "2e", "bronze": "3e"}[sens] }</b>"}<b>{nom}</b><small>{pts} pts</small></div>'
    return (f'<div style="background:#16121f;color:#ece6d8;font:17px Inter,sans-serif;padding:18px;height:100%;box-sizing:border-box;display:flex;flex-direction:column;justify-content:space-between;gap:10px">'
            f'<div style="display:flex;gap:6px;flex-wrap:wrap">{onglet("testeurs", "Testeurs")}{onglet("journal", "Journal")}{onglet("classement", "Classement")}{onglet("versions", "Versions")}</div>'
            f'<div style="border:2px solid #3d3350;border-left:4px solid #8fd16a;border-radius:6px;padding:8px 10px"><b style="font-size:16px">Yanis</b><br>'
            f'<span style="color:#b8afc4">3 zones · {i("encours", 22)} 2 en cours · </span><span style="color:#9fd4ff">{i("verifier", 22)} 2 à vérifier</span></div>'
            f'<div style="display:grid;grid-template-columns:auto auto 1fr auto;gap:8px;align-items:center;border-bottom:1px solid #3d3350;padding-bottom:6px">'
            f'<b style="color:#f2cc73">{i("idee", 22)}#8</b><span>{grav("genant", "gênant")}</span><span>Système de puissance trop facile</span><span>{i("encours", 22)} à décider</span>'
            f'<b style="color:#f2cc73">#3</b><span>{grav("bloquant", "bloquant")}</span><span>La barre rapide cache le dialogue</span><span>{i("corrige", 22)} corrigé</span></div>'
            f'<div style="display:flex;gap:8px;align-items:flex-end;justify-content:center">{medaille("argent", "Abd", 5, 80)}{medaille("or", "Yanis", 13, 100)}{medaille("bronze", "Denis", 2, 66)}</div></div>')


# Les bulles d'émotion du jeu, dessinées en pixel art (grille, 1 caractère = 1 pixel). « o » = contour sombre.
SYMBOLES_BULLES = {
    "coeur": (["......", ".XX.XX.", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."], "#e0484f"),
    "colere": ([".X...X.", "XX...XX", ".......", ".......", ".......", "XX...XX", ".X...X."], "#e0484f"),
    "goutte": (["..X..", "..X..", ".XXX.", "XXXXX", "XXXXX", "XXXXX", ".XXX."], "#5aa8e8"),
    "sommeil": (["XXXXX...", "...X....", "..X.....", ".X......", "XXXXX...", "....XXXX", "......X.", ".....X..", "....XXXX"], "#9fb3d9"),
    "note": (["..XXXX", "..X..X", "..X..X", "..X..X", "XXX.XXX", "XXX.XXX", "......."], "#f2cc73"),
    "eclat": (["...X...", "...X...", "..XXX..", "XXXXXXX", "..XXX..", "...X...", "...X..."], "#f2cc73"),
}


# Dessine les 6 émotions dans un style : A = dans une bulle blanche, B = symbole seul cerné de sombre,
# C = comme maintenant (le caractère de la police, rendu par Windows). Image agrandie (pixels nets).
def fabriquer_bulles() -> None:
    from PIL import ImageDraw, ImageFont
    dossier = IMAGES / "icones"
    dossier.mkdir(parents=True, exist_ok=True)
    for sens, nom in ICONES_PAGES.items():                                  # Les icônes du jeu pour la maquette A des pages.
        Image.open(ICONES_JEU / (nom + ".png")).save(dossier / (nom + ".png"))
    noms = list(SYMBOLES_BULLES)
    pnj = RACINE / "assets" / "graphismes" / "lpc" / "personnages" / "pnj"
    gens = [sprite_dossier(pnj / n / "standard" / "walk", taille=64) for n in ("aldric", "lena", "bram", "mira", "gaspard", "osric")]   # 6 villageois de face.
    for style in "ABC":
        case, zoom = 32, 5                                                   # Une case de 32 px de large (agrandie 5 fois).
        image = Image.new("RGBA", (case * len(noms), 108), (58, 92, 46, 255))   # Fond d'herbe, au format 16:9.
        for k, g in enumerate(gens):                                         # Les villageois, sous leur bulle.
            image.alpha_composite(g, (k * case - 16, 40))
        d = ImageDraw.Draw(image)
        for k, cle in enumerate(noms):
            grille, couleur = SYMBOLES_BULLES[cle]
            ox = k * case + 7                                                # La bulle (18 px) centrée sur le villageois.
            case_b = 18
            if style == "C":                                                 # Le caractère actuel (police de Windows).
                continue
            hauteur, largeur = len(grille), max(len(l) for l in grille)
            x0, y0 = ox + (case_b - largeur) // 2, 34 + (14 - hauteur) // 2
            if style == "A":                                                 # Une bulle blanche cernée, avec sa pointe.
                d.rounded_rectangle([ox + 1, 33, ox + case_b - 2, 47], radius=3, fill=(250, 248, 240, 255), outline=(40, 30, 50, 255))
                d.polygon([(ox + 7, 47), (ox + 10, 47), (ox + 8, 50)], fill=(250, 248, 240, 255))
                d.line([(ox + 7, 48), (ox + 8, 50), (ox + 10, 47)], fill=(40, 30, 50, 255))
            pixels = [(x0 + x, y0 + y) for y, l in enumerate(grille) for x, c in enumerate(l) if c == "X"]
            if style == "B":                                                 # Contour sombre autour du symbole.
                for x, y in pixels:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        d.point((x + dx, y + dy), fill=(30, 22, 40, 255))
            for x, y in pixels:
                d.point((x, y), fill=couleur)
            if cle == "goutte" or cle == "coeur":                            # Un petit reflet.
                d.point((x0 + (1 if cle == "coeur" else 1), y0 + (1 if cle == "coeur" else 3)), fill=(255, 255, 255, 255))
        image = image.resize((image.width * zoom, image.height * zoom), Image.NEAREST)
        if style == "C":                                                     # Les émojis actuels, en couleur (Segoe UI Emoji).
            d = ImageDraw.Draw(image)
            police = ImageFont.truetype("C:/Windows/Fonts/seguiemj.ttf", 60)
            for k, car in enumerate(["♥", "💢", "💧", "💤", "♪", "✦"]):
                autre = ImageFont.truetype("C:/Windows/Fonts/seguisym.ttf", 60)   # (♪ et ✦ : pas dans la police des émojis)
                d.text((k * case * zoom + 40, 34 * zoom - 10), car, font=police if car in "💢💧💤" else autre, embedded_color=car in "💢💧💤", fill=(255, 255, 255) if car != "♥" else (224, 72, 79))
        image.save(dossier / f"bulles_{style}.png")


def maquette_bulles(style: str) -> str:
    noms = "Cœur · Colère · Sueur · Sommeil · Chant · Éclat"
    return f'<div style="background:#16121f;height:100%;box-sizing:border-box;padding:6px;text-align:center;display:flex;flex-direction:column"><img src="images/icones/bulles_{style}.png" alt="" style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated;border-radius:4px"><p style="color:#b8afc4;font-size:13px;margin:6px 0 0">{noms}</p></div>'


# ------------------------------------------------------------------ 3 ter. NOUVELLES PAGES DU 10/12
# Lysa qui suit, fond du combat, interface dehors, volet des tâches, onglet Équipe, raretés, journal, parties, carte, ouverture.

NOUVEAU = IMAGES / "nouveau"                                             # Les images de ces pages.
ICONES_NOUVEAU = ("W_Sword001", "A_Clothing01", "W_Dagger001", "Ac_Ring01", "W_Bow01", "A_Armour01", "W_Sword005", "Ac_Necklace03",
                  "P_Red01", "I_C_Bread", "I_C_Mushroom", "I_Leaf", "I_GoldCoin", "I_Scroll")   # Les vraies icônes du jeu utilisées.


# Recadre une vraie capture (boîte en pixels, au format 16:9), la met à la taille voulue et la range.
def _capture(src: Path, nom: str, boite: tuple = None, taille: tuple = (960, 540)) -> None:
    image = Image.open(src).convert("RGB")                               # La capture, sans transparence.
    if boite:
        image = image.crop(boite)                                        # Le morceau voulu (ex. : sans l'ancienne interface).
    filtre = Image.LANCZOS if image.width > taille[0] else Image.NEAREST # Réduire en douceur, agrandir en pixels nets.
    image.resize(taille, filtre).save(NOUVEAU / nom)


# Prépare les images des nouvelles pages : vraies captures recadrées, sprites LPC, têtes des PNJ, icônes.
def fabriquer_nouveautes() -> None:
    from PIL import ImageEnhance, ImageStat                              # Pour éclaircir un plan trop sombre.
    NOUVEAU.mkdir(parents=True, exist_ok=True)
    cap = RACINE / "captures"                                            # Les vraies captures du jeu.
    sans_hud = (192, 108, 1920, 1080)                                    # Coupe le coin de l'ancienne interface (cœurs, pièces).
    _capture(cap / "plan_jour_lisiere.png", "lisiere_route.png", (600, 380, 1080, 650))    # La route de la Lisière (Lysa).
    _capture(cap / "plan_jour_lisiere.png", "lisiere_combat.png", (560, 600, 1040, 870))   # Un coin de Lisière (combat sur place).
    _capture(cap / "jour_valcreux_sortie_VersChamps.png", "hud_valcreux.png", sans_hud)    # Valcreux (interface, menus).
    _capture(cap / "forets" / "foret_calme.png", "foret_calme.png", sans_hud)                        # La forêt du prologue.
    _capture(cap / "combats" / "crypte_face.png", "combat_crypte.png")                       # Le face à face en crypte.
    for n in ("foret_groupe", "prairie_pokemon", "marais_pokemon", "crypte_face"):           # Les 4 fonds déjà dessinés.
        _capture(cap / "combats" / f"{n}.png", f"mini_{n}.png", taille=(240, 135))
    _capture(cap / "jour_lisiere_vieux_chene.png", "mini_chene.png", sans_hud, (192, 108))   # Les miniatures des parties.
    _capture(cap / "jour_champs_moulin_roue.png", "mini_moulin.png", sans_hud, (192, 108))
    _capture(cap / "valcreux" / "jour_valcreux_pont.png", "mini_pont.png", sans_hud, (192, 108))
    for n in ("lisiere", "valcreux", "champs"):                         # Les plans des 3 lieux (page Carte).
        plan = Image.open(cap / f"plan_jour_{n}.png").convert("RGB")
        clarte = ImageStat.Stat(plan.convert("L")).mean[0]                 # (Le plan des Champs a été pris trop sombre.)
        plan = ImageEnhance.Brightness(plan).enhance(max(1.0, 90 / clarte))   # Même clarté pour les 3 plans.
        plan.resize((200, round(200 * plan.height / plan.width)), Image.LANCZOS).save(NOUVEAU / f"plan_{n}.png")
    pnj = LPC / "personnages" / "pnj"                                    # Les PNJ du jeu.
    for rangee, sens in ((0, "haut"), (1, "gauche"), (2, "face"), (3, "droite")):
        sprite_dossier(pnj / "lysa" / "standard" / "walk", NOUVEAU / f"lysa_{sens}.png", rangee, 128)
        sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "walk", NOUVEAU / f"heros_{sens}.png", rangee, 128)
    sprite_dossier(pnj / "sept" / "standard" / "walk", NOUVEAU / "sept_face.png", 2, 128)
    for n in ("aldric", "lena", "osric", "ysolde"):                      # Les têtes des PNJ (affiches du journal).
        tete = sprite_dossier(pnj / n / "standard" / "walk", taille=64).crop((16, 8, 48, 40))
        tete.resize((96, 96), Image.NEAREST).save(NOUVEAU / f"tete_{n}.png")
    for nom in ICONES_NOUVEAU:                                           # Les icônes (34 px, pack de 7Soul1).
        Image.open(ICONES_JEU / f"{nom}.png").save(NOUVEAU / f"{nom}.png")


# Une image posée dans la maquette (pixels nets).
def _img(src: str, x: int, y: int, l: int, h: int = None, style: str = "") -> str:
    return (f'<img src="images/{src}" alt="" style="position:absolute;left:{x}px;top:{y}px;width:{l}px;height:{h or l}px;'
            f'image-rendering:pixelated;{style}">')


# L'écran du jeu avec une vraie capture en fond (voile = assombrir, filtre = flou, couleurs...).
def ecran_photo(src: str, contenu: str, voile: float = 0, filtre: str = "") -> str:
    fond = f'<img src="images/{src}" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:{filtre or "none"}">'
    v = f'<div style="position:absolute;inset:0;background:rgba(8,6,12,{voile})"></div>' if voile else ""
    return f'<div class="jeu">{fond}{v}{contenu}</div>'


# Une petite étiquette d'explication (or sur fond sombre), posée sur la maquette.
def etiquette(texte: str, x: int, y: int, largeur: int = 0) -> str:
    l = f"width:{largeur}px;" if largeur else "white-space:nowrap;"
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;{l}padding:4px 9px;background:rgba(18,15,26,.88);border:2px dashed {OR2};'
            f'border-radius:6px;font-size:14px;color:{OR2}">{texte}</div>')


# Des traces de pas (petits points) d'un point à un autre.
def traces(x1: int, y1: int, x2: int, y2: int, n: int = 8) -> str:
    return "".join(f'<div style="position:absolute;left:{x1 + (x2 - x1) * k / n - 4 + (5 if k % 2 else -5):.0f}px;top:{y1 + (y2 - y1) * k / n:.0f}px;'
                   f'width:8px;height:6px;background:rgba(255,240,170,.85);border-radius:50%"></div>' for k in range(n + 1))


# Une petite bulle blanche (comme les bulles d'émotion choisies le 10/12) avec un signe dedans.
def bulle(signe: str, x: int, y: int) -> str:
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:34px;height:30px;background:#faf8f0;border:2px solid #281e32;border-radius:8px;'
            f'display:flex;align-items:center;justify-content:center;font-size:20px;font-weight:700;color:#e0484f">{signe}</div>')


# --- Lysa qui suit le héros (route de la Lisière, vue de haut ; le héros monte vers le nord).
def maquette_compagnon(style: str) -> str:
    h = ""
    if style == "A":                                                     # Sur ta trace, une case derrière.
        h = (traces(668, 520, 668, 300) + _img("nouveau/lysa_haut.png", 625, 245, 84) + _img("nouveau/heros_haut.png", 625, 160, 84)
             + etiquette("Lysa : 1 case derrière, exactement sur tes pas", 40, 40) + etiquette("Tu t'arrêtes : elle s'arrête aussi", 40, 84))
    if style == "B":                                                     # Libre, à quelques pas.
        h = ('<div style="position:absolute;left:530px;top:110px;width:270px;height:270px;border:3px dashed rgba(255,240,170,.8);border-radius:50%"></div>'
             '<svg style="position:absolute;inset:0" width="960" height="540"><path d="M470 540 C 470 430, 560 400, 575 330" stroke="rgba(255,240,170,.9)" stroke-width="4" stroke-dasharray="10 8" fill="none"/></svg>'
             + _img("nouveau/lysa_haut.png", 532, 250, 84) + _img("nouveau/heros_haut.png", 625, 160, 84)
             + etiquette("Elle reste dans ce cercle (2 à 3 cases)", 40, 40) + etiquette("Elle prend son propre chemin et coupe les virages", 40, 84))
    if style == "C":                                                     # Sur ta trace, et vivante à l'arrêt.
        h = (_img("nouveau/heros_face.png", 625, 160, 84) + _img("nouveau/lysa_gauche.png", 548, 172, 84) + bulle("♪", 572, 140)
             + etiquette("En marchant : sur tes pas, comme A", 40, 40) + etiquette("À l'arrêt : elle vient à côté de toi et regarde autour", 40, 84)
             + etiquette("Après un long moment : elle s'assoit, s'étire, chantonne", 40, 128))
    return ecran_photo("nouveau/lisiere_route.png", h)


# --- Le fond du combat face à face, selon la zone.
def maquette_combat_fond(style: str) -> str:
    combattants = (_img("heros_droite.png", 190, 230, 170) + _img("gobelin.png", 590, 225, 175)
                   + f'<div style="position:absolute;left:40px;top:70px">{fiche_heros()}</div>'
                   + f'<div style="position:absolute;right:40px;top:70px">{fiche_ennemi("Gobelin", 2, 22, 30)}</div>' + ordre_tours(("Héros", "Gobelin")))
    if style == "A":                                                     # Un fond dessiné pour chaque type de lieu.
        minis = "".join(f'<div style="text-align:center;font-size:13px"><img src="images/nouveau/mini_{n}.png" alt="" style="width:150px;height:84px;border:2px solid {OR}"><br>{t}</div>'
                        for n, t in (("foret_groupe", "Forêt"), ("prairie_pokemon", "Prairie"), ("marais_pokemon", "Marais"), ("crypte_face", "Crypte")))
        return ecran_photo("nouveau/combat_crypte.png", f'<div style="position:absolute;left:0;right:0;bottom:0;padding:10px;background:rgba(18,15,26,.9);display:flex;gap:14px;justify-content:center">{minis}</div>'
                           + etiquette("Vraie capture : la crypte. Un fond déjà dessiné par type de lieu :", 20, 16))
    if style == "B":                                                     # La vraie carte, à l'endroit du combat.
        return ecran_photo("nouveau/lisiere_combat.png", combattants + etiquette("La vraie Lisière, à l'endroit exact du combat", 300, 480), voile=.15)
    sol = '<div style="position:absolute;left:0;right:0;top:300px;bottom:0;background:linear-gradient(rgba(70,100,46,0),rgba(70,100,46,.95) 30%,rgba(52,76,34,.98))"></div>'
    return ecran_photo("nouveau/lisiere_combat.png", sol + combattants + etiquette("Le même lieu, flouté au fond ; un sol net devant", 290, 480),
                       voile=.1, filtre="blur(4px) saturate(.8)")


# --- L'interface dehors (vie en rouge, endurance, pièces, heure, barre rapide).
def _vie_rouge(large: int = 220) -> str:
    return (f'<div style="display:flex;align-items:center;gap:8px"><div style="width:{large}px;height:16px;background:#2a1418;border:2px solid #000">'
            f'<div style="width:76%;height:100%;background:#c8323c"></div></div><span style="font-size:17px;text-shadow:0 2px 0 #000">46 / 60</span></div>')


def _pieces() -> str:
    return f'<div style="display:flex;align-items:center;gap:6px;font-size:18px;text-shadow:0 2px 0 #000"><img src="images/nouveau/I_GoldCoin.png" alt="" width="26" height="26" style="image-rendering:pixelated">48</div>'


def _rond_endurance(x: int, y: int) -> str:
    return (f'<svg style="position:absolute;left:{x}px;top:{y}px" width="34" height="34"><circle cx="17" cy="17" r="13" stroke="#2a2236" stroke-width="6" fill="none"/>'
            '<circle cx="17" cy="17" r="13" stroke="#8fd16a" stroke-width="6" fill="none" stroke-dasharray="57 82" transform="rotate(-90 17 17)"/></svg>')


# Les 4 cases de la barre rapide (touches 1 à 4), en bas au centre.
def cases_rapides() -> str:
    cases = "".join(
        f'<div style="width:56px;height:56px;position:relative;background:{CASE};border:2px solid {OR2 if t == "1" else BORD};border-radius:6px;display:flex;align-items:center;justify-content:center">'
        f'{icone(i, 36)}<span style="position:absolute;left:4px;top:1px;font-size:13px;color:{OR2}">{t}</span><span style="position:absolute;right:4px;bottom:0;font-size:12px">{n}</span></div>'
        for t, i, n in (("1", "potion", "3"), ("2", "pain", "2"), ("3", "pomme", "5"), ("4", "", "")))
    return f'<div style="position:absolute;left:50%;bottom:16px;transform:translateX(-50%);display:flex;gap:6px;padding:6px;background:rgba(18,15,26,.85);border:2px solid {OR};border-radius:8px">{cases}</div>'


def maquette_interface(style: str) -> str:
    heure = '<span style="font-size:16px;text-shadow:0 2px 0 #000">☀ 9 h 40 · Ensoleillé</span>'
    if style == "A":                                                     # Tout en haut à gauche.
        bloc = (f'<div style="position:absolute;left:14px;top:12px;display:flex;flex-direction:column;gap:6px">{_vie_rouge()}'
                '<div style="width:220px;height:7px;background:#2a2236;border:1px solid #000"><div style="width:60%;height:100%;background:#8fd16a"></div></div>'
                f'{_pieces()}{heure}</div>')
        return ecran_photo("nouveau/hud_valcreux.png", bloc + cases_rapides())
    if style == "B":                                                     # Chaque chose dans son coin (Stardew Valley).
        horloge = (f'<div style="position:absolute;right:14px;top:12px;padding:8px 14px;background:rgba(18,15,26,.88);border:2px solid {OR};border-radius:8px;'
                   f'display:flex;flex-direction:column;gap:4px;align-items:flex-end"><b style="color:{OR2};font-size:16px">Lundi 12</b>{heure}{_pieces()}</div>')
        return ecran_photo("nouveau/hud_valcreux.png", f'<div style="position:absolute;left:14px;top:12px">{_vie_rouge()}</div>' + horloge
                           + _rond_endurance(458, 350) + etiquette("Endurance : un rond près du héros, seulement quand tu cours", 505, 346, 230) + cases_rapides())
    return ecran_photo("nouveau/hud_valcreux.png",                       # Discret : n'apparaît que quand c'est utile.
                       f'<div style="position:absolute;left:14px;top:12px;opacity:.9">{_vie_rouge(160)}</div>'
                       + etiquette("La vie : seulement quand tu es blessé", 14, 50)
                       + f'<div style="position:absolute;right:20px;top:14px">{_pieces()}</div>' + etiquette("+5 pièces : s'affiche 3 s puis s'efface", 640, 52)
                       + _rond_endurance(458, 350) + etiquette("Tout le reste caché ; touche Alt = tout voir", 330, 470))


# --- Le volet des tâches (bible, prologue étape 1 : « s'affiche sur le bord gauche dès la première fleur cueillie »).
def maquette_taches(style: str) -> str:
    vie = f'<div style="position:absolute;left:14px;top:12px">{_vie_rouge()}</div>'
    if style == "A":                                                     # Un petit cadre toujours là, sous la vie.
        cadre = (f'<div style="position:absolute;left:14px;top:50px;width:270px;padding:10px 12px;background:rgba(18,15,26,.82);border:2px solid {OR};border-radius:8px">'
                 f'<b style="color:{OR2};font-size:16px">Les simples d\'Aldren</b>'
                 '<div style="margin-top:6px;font-size:15px">▸ Cueillir des simples <b style="color:#fff">3 / 5</b></div>'
                 '<div style="font-size:15px;color:#8a8296">▹ Les rapporter à Aldren</div></div>')
        return ecran_photo("nouveau/foret_calme.png", vie + cadre)
    if style == "B":                                                     # Un bandeau qui glisse puis se replie.
        bandeau = (f'<div style="position:absolute;left:50%;top:70px;transform:translateX(-50%);padding:12px 30px;background:rgba(18,15,26,.92);border-top:3px solid {OR};border-bottom:3px solid {OR};text-align:center">'
                   f'<div style="font-size:14px;color:#a89c80">Nouvelle tâche</div><b style="font-size:24px;color:{OR2}">Les simples d\'Aldren</b>'
                   '<div style="font-size:15px">Cueillir 5 simples dans la forêt</div></div>')
        onglet = (f'<div style="position:absolute;left:0;top:200px;padding:8px 8px 8px 4px;background:rgba(18,15,26,.88);border:2px solid {OR};border-left:0;border-radius:0 8px 8px 0">'
                  '<img src="images/nouveau/I_Scroll.png" alt="" width="34" height="34" style="image-rendering:pixelated"></div>')
        return ecran_photo("nouveau/foret_calme.png", vie + bandeau + onglet + etiquette("Après 4 s : il se replie dans ce petit onglet (touche J pour le rouvrir)", 60, 206, 330))
    ligne = (f'<div style="position:absolute;left:16px;top:52px;font-size:17px;text-shadow:0 2px 0 #000,0 0 4px #000">'
             f'<span style="color:{OR2}">◆</span> Cueillir des simples <b>3 / 5</b></div>')
    return ecran_photo("nouveau/foret_calme.png", vie + ligne + etiquette("Une seule ligne, sans cadre", 16, 90))


# --- L'onglet Équipe du grand menu (compagnons : Lysa, Sept).
MEMBRES = (("Héros", "nouveau/heros_face.png", 3, 46, 60, "", True, ("P_Red01", "")),
           ("Lysa", "nouveau/lysa_face.png", 3, 38, 48, "Amie", False, ("P_Red01", "I_C_Bread")),
           ("Sept", "nouveau/sept_face.png", 2, 30, 40, "Proche", False, ("", "")))


def _case_icone(nom: str, taille: int = 44, bord: str = BORD, fond: str = CASE, extra: str = "") -> str:
    ic = f'<img src="images/nouveau/{nom}.png" alt="" width="34" height="34" style="image-rendering:pixelated">' if nom else ""
    return (f'<div style="width:{taille}px;height:{taille}px;position:relative;background:{fond};border:2px solid {bord};border-radius:5px;'
            f'display:flex;align-items:center;justify-content:center">{ic}{extra}</div>')


# Le cadre du grand menu avec l'onglet ouvert (le jeu en pause derrière).
def menu_onglet(actif: str, contenu: str, noms: tuple = ("Sac", "Héros", "Équipe", "Journal")) -> str:
    return ecran_photo("nouveau/hud_valcreux.png", onglets(actif, noms)
                       + f'<div style="position:absolute;left:60px;top:74px;width:840px;height:420px;background:#120f1a;border:2px solid {OR};border-radius:0 10px 10px 10px;padding:18px">{contenu}</div>'
                       + AIDE_MENU, voile=.55)


def maquette_equipe(style: str) -> str:
    if style == "A":                                                     # Trois cartes côte à côte.
        cartes = "".join(
            f'<div style="flex:1;padding:10px;background:{CASE};border:2px solid {OR2 if n == "Lysa" else BORD};border-radius:8px;display:flex;flex-direction:column;gap:6px;align-items:center">'
            f'<div style="height:22px;font-size:14px;color:{OR2}">{"★ Chef d&#39;équipe" if chef else ""}</div>'
            f'<img src="images/{img}" alt="" style="width:128px;height:128px;image-rendering:pixelated">'
            f'<div style="width:100%;display:flex;justify-content:space-between"><b style="font-size:18px;color:#fff">{n}</b><span style="color:{OR2}">Niv. {niv}</span></div>'
            f'<div style="width:100%">{barre_vie(pv, pvmax)}</div><div style="width:100%;font-size:14px;color:#a89c80">{"Lien : " + lien if lien else "&nbsp;"}</div>'
            f'<div style="display:flex;gap:6px;align-items:center;font-size:13px;color:#a89c80">Garde : {_case_icone(o[0])}{_case_icone(o[1])}</div></div>'
            for n, img, niv, pv, pvmax, lien, chef, o in MEMBRES)
        return menu_onglet("Équipe", f'<div style="display:flex;gap:14px;height:100%">{cartes}</div>')
    if style == "B":                                                     # Une liste à gauche, la fiche à droite.
        liste = "".join(
            f'<div style="display:flex;gap:8px;align-items:center;padding:6px 8px;background:{"#2a2036" if n == "Lysa" else CASE};border:2px solid {OR2 if n == "Lysa" else BORD};border-radius:6px">'
            f'<img src="images/{img}" alt="" style="width:64px;height:64px;image-rendering:pixelated"><div style="flex:1"><b style="color:#fff">{n}{" ★" if chef else ""}</b> <span style="color:{OR2};font-size:13px">Niv. {niv}</span>{barre_vie(pv, pvmax, 7)}</div></div>'
            for n, img, niv, pv, pvmax, lien, chef, o in MEMBRES)
        stats = "".join(f'<div style="padding:5px;background:{CASE};border-radius:6px;text-align:center;font-size:13px">{s}<br><b style="font-size:17px;color:{OR2}">{v}</b></div>'
                        for s, v in (("Attaque", 5), ("Défense", 4), ("Magie", 9), ("Agilité", 7)))
        fiche = (f'<div style="flex:1;display:flex;gap:14px"><img src="images/nouveau/lysa_face.png" alt="" style="width:160px;height:160px;image-rendering:pixelated">'
                 f'<div style="flex:1;display:flex;flex-direction:column;gap:8px"><b style="font-size:24px;color:#fff">Lysa <span style="font-size:15px;color:{OR2}">Niv. 3 · Lien : Amie</span></b>'
                 f'<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:6px">{stats}</div>'
                 '<div style="font-size:15px">Attaques : <b style="color:#fff">Coup de bâton</b> · <b style="color:#fff">Soin léger</b> · <b style="color:#fff">Lumière</b></div>'
                 f'<div style="display:flex;gap:6px;align-items:center;font-size:14px;color:#a89c80">Garde : {_case_icone("P_Red01")}{_case_icone("I_C_Bread")}</div>'
                 f'<div style="font-size:14px;color:{OR2}">E : la nommer chef d\'équipe · Espace : lui donner un objet</div></div></div>')
        return menu_onglet("Équipe", f'<div style="display:flex;gap:16px;height:100%"><div style="width:270px;display:flex;flex-direction:column;gap:8px">{liste}</div>{fiche}</div>')
    entete = "".join(f'<span style="padding:4px 14px;border-radius:12px;{"background:" + OR + ";color:#120f1a;font-weight:700" if n == "Lysa" else "background:#2a2236"}">{n}</span>' for n, *_ in MEMBRES)
    contenu = (f'<div style="display:flex;gap:10px;align-items:center;justify-content:center;margin-bottom:10px;font-size:16px"><b style="color:{OR2}">◀</b>{entete}<b style="color:{OR2}">▶</b></div>'
               f'<div style="display:flex;gap:22px"><div style="width:400px">{heros_equipe().replace("images/heros.png", "images/nouveau/lysa_face.png")}</div>'
               f'<div style="flex:1;display:flex;flex-direction:column;gap:10px">{stats_courtes()}<p style="margin:0;font-size:15px">Pas d\'onglet en plus : l\'onglet Héros montre un membre à la fois, avec ses 8 emplacements, comme pour le héros.</p></div></div>')
    return menu_onglet("Héros", contenu, ("Sac", "Héros", "Journal"))


# --- Les couleurs des raretés (v1 : Commune, Atypique, Rare, Épique).
RARETES = {"Commune": "#a0a0a0", "Atypique": "#5cc04a", "Rare": "#4a8fe0", "Épique": "#b060f0"}
OBJETS_RARES = (("W_Sword001", "Commune"), ("A_Clothing01", "Commune"), ("W_Dagger001", "Atypique"), ("Ac_Ring01", "Atypique"),
                ("W_Bow01", "Rare"), ("A_Armour01", "Rare"), ("W_Sword005", "Épique"), ("Ac_Necklace03", "Épique"),
                ("P_Red01", ""), ("I_C_Bread", ""), ("I_C_Mushroom", ""), ("I_Leaf", ""))


# Une case du sac selon le style : A = bord de couleur, B = fond teinté, C = petit losange dans le coin.
def _case_rarete(nom: str, rarete: str, style: str, choisie: bool = False) -> str:
    c = RARETES.get(rarete)
    bord, fond, extra = BORD, CASE, ""
    if c and style == "A":
        bord = c
    if c and style == "B":
        fond = f"radial-gradient(circle,{c}88,{c}22 70%,{CASE})"
    if c and style == "C":
        extra = f'<span style="position:absolute;right:3px;top:3px;width:9px;height:9px;background:{c};transform:rotate(45deg);border:1px solid #000"></span>'
    if c and style == "A":
        bord += ";border-width:3px"                                      # Un bord plus épais pour bien voir la couleur.
    if choisie:                                                          # La case choisie : un cadre doré autour.
        bord += f";box-shadow:0 0 0 3px #120f1a,0 0 0 6px {OR2}"
    return _case_icone(nom, 60, bord, fond, extra)


def maquette_raretes(style: str) -> str:
    cases = "".join(_case_rarete(n, r, style, n == "W_Bow01") for n, r in OBJETS_RARES) + "".join(_case_icone("", 60) for _ in range(6))
    nom = f'<b style="font-size:19px;color:{RARETES["Rare"] if style == "C" else "#fff"}">Arc de frêne</b>'
    fiche = (f'<div style="position:absolute;left:490px;top:20px;width:240px;padding:10px 12px;background:{CASE};border:2px solid #ece0b8;border-radius:6px;box-shadow:0 4px 0 rgba(0,0,0,.5)">'
             f'{nom}<div style="font-size:14px;color:{RARETES["Rare"]}">◆ Rare</div><div style="font-size:14px;color:#9de88c">Arc · Attaque +6</div></div>')
    legende = "".join(f'<div style="display:flex;gap:6px;align-items:center">{_case_rarete("", r, style).replace("width:60px;height:60px", "width:26px;height:26px")}<span style="color:{c}">{r}</span></div>'
                      for r, c in RARETES.items())
    contenu = (f'<div style="position:relative;display:grid;grid-template-columns:repeat(6,60px);gap:10px;padding-left:40px">{cases}{fiche}</div>'
               f'<div style="margin-top:40px;display:flex;gap:26px;justify-content:center;font-size:16px">{legende}</div>')
    return menu_onglet("Sac", contenu, ("Sac", "Héros", "Journal"))


# --- Le journal de quêtes (même cadre sombre que le vrai journal du jeu).
QUETES = (("Les simples d'Aldren", "aldric", "Maître Aldren", "Valcreux · maison d'Aldren", (("Cueillir 5 simples à la Lisière", "3 / 5"), ("Les rapporter à Aldren", ""))),
          ("Le chapeau de Léna", "lena", "Léna", "Champs · l'épouvantail", (("Retrouver le chapeau", ""),)),
          ("Du bois pour Osric", "osric", "Osric", "Lisière · camp d'Osric", (("Ramasser 4 bûches", "1 / 4"),)),
          ("Les livres d'Ysolde", "ysolde", "Ysolde", "Lisière · cabane d'Ysolde", (("Rendre le livre bleu", ""),)))


def _titre_journal() -> str:
    return (f'<div style="text-align:center;font-size:26px;color:{OR2};border-bottom:2px solid {OR};padding-bottom:6px">◊ Journal de quêtes ◊</div>'
            f'<div style="display:flex;gap:22px;margin:8px 0 10px;font-size:16px"><span style="color:{OR2}">▸ En cours (4)</span><span>Terminées (12)</span><span>Liens</span>'
            f'<span style="margin-left:auto">Terminées : 12 / 40</span></div>')


def _detail_quete(q: tuple) -> str:
    titre, tete, qui, lieu, etapes = q
    lignes = "".join(f'<div style="font-size:15px;{"color:#8a8296" if not n and k else ""}">{"▸" if k == 0 else "▹"} {t} <b style="color:#fff">{n}</b></div>' for k, (t, n) in enumerate(etapes))
    return (f'<div style="flex:1;padding:12px;background:{CASE};border:2px solid {BORD};border-radius:8px;display:flex;flex-direction:column;gap:6px">'
            f'<div style="display:flex;gap:10px;align-items:center"><img src="images/nouveau/tete_{tete}.png" alt="" style="width:64px;height:64px;image-rendering:pixelated;background:#2a2236;border-radius:6px">'
            f'<div><b style="font-size:20px;color:#fff">{titre}</b><div style="font-size:14px;color:#a89c80">Donnée par {qui} · {lieu}</div></div></div>'
            f'{lignes}<div style="margin-top:auto;font-size:14px;color:{OR2}">Récompense : 20 pièces · lien avec {qui}</div></div>')


def maquette_journal(style: str) -> str:
    if style == "A":                                                     # Une liste à gauche, le détail à droite.
        liste = "".join(f'<div style="padding:7px 10px;border-radius:6px;font-size:16px;{"background:#2a2036;border:2px solid " + OR + ";color:" + OR2 if k == 0 else "border:2px solid transparent"}">{q[0]}</div>'
                        for k, q in enumerate(QUETES))
        corps = f'<div style="display:flex;gap:14px;height:300px"><div style="width:280px;display:flex;flex-direction:column;gap:4px">{liste}</div>{_detail_quete(QUETES[0])}</div>'
    elif style == "B":                                                   # Rangées par lieu, avec un compteur par lieu.
        lieux = (("Valcreux", "3 / 9", [QUETES[0]]), ("Champs", "4 / 10", [QUETES[1]]), ("Lisière", "5 / 8", [QUETES[2], QUETES[3]]), ("Bois des Murmures", "? / ?", []))
        liste = "".join(f'<div style="font-size:16px;color:{OR2};margin-top:4px">{"▾" if qs else "▸"} {l} <span style="float:right;color:#a89c80">{c}</span></div>'
                        + "".join(f'<div style="padding:3px 0 3px 22px;font-size:15px;{"color:#fff;font-weight:700" if q is QUETES[0] else ""}">{q[0]}</div>' for q in qs)
                        for l, c, qs in lieux)
        corps = f'<div style="display:flex;gap:14px;height:300px"><div style="width:300px">{liste}</div>{_detail_quete(QUETES[0])}</div>'
    else:                                                                # Des affiches épinglées, comme un tableau de quêtes.
        corps = '<div style="display:flex;gap:14px;justify-content:center">' + "".join(
            f'<div style="position:relative;width:180px;height:290px;padding:12px 10px;background:#e8d8b0;color:#3a2a1a;border:3px solid {OR2 if k == 0 else "#8a6a3a"};border-radius:4px;transform:rotate({(-2, 1.5, -1, 2)[k]}deg);text-align:center">'
            f'<div style="position:absolute;left:50%;top:-8px;width:14px;height:14px;margin-left:-7px;background:#c8323c;border-radius:50%;border:2px solid #000"></div>'
            f'<img src="images/nouveau/tete_{q[1]}.png" alt="" style="width:96px;height:96px;image-rendering:pixelated">'
            f'<b style="display:block;font-size:17px;margin:4px 0">{q[0]}</b><div style="font-size:13px">{q[3]}</div>'
            f'<div style="margin-top:10px;font-size:14px">{q[4][0][0]} <b>{q[4][0][1]}</b></div></div>' for k, q in enumerate(QUETES)) + "</div>"
    return menu_onglet("Journal", _titre_journal() + corps, ("Sac", "Héros", "Journal"))


# --- L'écran des parties (plusieurs sauvegardes, menu principal).
PARTIES = (("Partie 1", "Lisière · le Vieux Chêne", "Prologue", "3 h 12", "mini_chene.png", "10/12 à 21 h 04", "☀ Jour"),
           ("Partie 2", "Champs · le moulin", "Prologue", "0 h 48", "mini_moulin.png", "09/12 à 18 h 30", "☾ Nuit"),
           ("Partie 3", "Valcreux · le pont", "Prologue", "0 h 05", "mini_pont.png", "08/12 à 14 h 10", "☀ Jour"))


def maquette_parties(style: str) -> str:
    titre = f'<div style="position:absolute;left:0;right:0;top:18px;text-align:center;font-size:46px;font-weight:700;color:{OR2};text-shadow:0 4px 0 #000">Odyssey</div>'
    if style == "A":                                                     # 3 emplacements fixes.
        lignes = "".join(
            f'<div style="display:flex;gap:16px;align-items:center;padding:8px 16px;background:{CASE};border:2px solid {OR2 if k == 0 else BORD};border-radius:8px">'
            f'<b style="font-size:22px;color:{OR2}">{k + 1}</b><img src="images/nouveau/heros_face.png" alt="" style="width:80px;height:80px;image-rendering:pixelated">'
            f'<div style="flex:1"><b style="font-size:19px;color:#fff">{lieu}</b><div style="font-size:14px;color:#a89c80">{chap} · {temps} de jeu</div></div></div>'
            for k, (_, lieu, chap, temps, *_r) in enumerate(PARTIES[:2]))
        lignes += f'<div style="padding:22px 16px;background:{CASE};border:2px dashed {BORD};border-radius:8px;font-size:18px;color:#a89c80"><b style="color:{OR2}">3</b> &nbsp; — Vide — Nouvelle partie</div>'
        contenu = f'<div style="position:absolute;left:180px;right:180px;top:100px;display:flex;flex-direction:column;gap:12px">{lignes}</div>'
    elif style == "B":                                                   # Une liste avec l'image du lieu.
        lignes = "".join(
            f'<div style="display:flex;gap:14px;align-items:center;padding:6px;background:{CASE};border:2px solid {OR2 if k == 0 else BORD};border-radius:8px">'
            f'<img src="images/nouveau/{mini}" alt="" style="width:154px;height:86px;border-radius:4px"><div style="flex:1"><b style="font-size:18px;color:#fff">{lieu}</b>'
            f'<div style="font-size:14px;color:#a89c80">{chap} · {temps} de jeu</div><div style="font-size:13px;color:#a89c80">Sauvé le {date}</div></div></div>'
            for k, (_, lieu, chap, temps, mini, date, _m) in enumerate(PARTIES))
        contenu = (f'<div style="position:absolute;left:160px;right:160px;top:92px;display:flex;flex-direction:column;gap:8px">'
                   f'<div style="text-align:center;padding:6px;border:2px solid {OR};border-radius:8px;color:{OR2}">+ Nouvelle partie</div>{lignes}</div>')
    else:                                                                # De grandes cartes avec l'équipe.
        cartes = "".join(
            f'<div style="width:250px;background:{CASE};border:2px solid {OR2 if k == 0 else BORD};border-radius:10px;overflow:hidden">'
            f'<div style="position:relative;height:150px;background:url(images/nouveau/{mini}) center/cover">'
            f'<img src="images/nouveau/heros_face.png" alt="" style="position:absolute;left:40px;bottom:-6px;width:96px;height:96px;image-rendering:pixelated">'
            + (f'<img src="images/nouveau/sept_face.png" alt="" style="position:absolute;left:110px;bottom:-6px;width:96px;height:96px;image-rendering:pixelated">' if k == 0 else "")
            + ('<div style="position:absolute;inset:0;background:rgba(20,30,70,.55)"></div>' if "Nuit" in moment else "")   # La nuit : image assombrie.
            + f'<span style="position:absolute;right:6px;top:6px;padding:2px 8px;background:rgba(18,15,26,.85);border-radius:8px;font-size:13px">{moment}</span></div>'
            f'<div style="padding:8px 12px"><b style="font-size:17px;color:#fff">{lieu}</b><div style="font-size:14px;color:#a89c80">{chap} · {temps}</div></div></div>'
            for k, (_, lieu, chap, temps, mini, _d, moment) in enumerate(PARTIES[:2]))
        cartes += f'<div style="width:250px;border:2px dashed {BORD};border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:20px;color:#a89c80">+ Nouvelle partie</div>'
        contenu = f'<div style="position:absolute;left:0;right:0;top:130px;display:flex;gap:20px;justify-content:center;height:220px">{cartes}</div>'
    return ecran_photo("nouveau/foret_calme.png", titre + contenu + '<div style="position:absolute;left:0;right:0;bottom:16px;text-align:center;font-size:14px;color:#d8d2c4">Flèches : choisir · E : jouer · Suppr : effacer</div>', voile=.6)


# --- La carte du monde (bible : reçue à la Guilde ; ne montre que les lieux déjà visités).
def _plans(filtre: str = "") -> str:
    return "".join(f'<img src="images/nouveau/plan_{n}.png" alt="" style="position:absolute;left:380px;top:{y}px;width:200px;filter:{filtre or "none"}">'
                   for n, y in (("lisiere", 12), ("valcreux", 162), ("champs", 319)))


def _noms_carte(couleur: str, police: str) -> str:
    return "".join(f'<div style="position:absolute;left:{x}px;top:{y}px;font:italic 700 20px {police};color:{couleur}">{t}</div>'
                   for t, x, y in (("La Lisière", 600, 60), ("Valcreux", 600, 225), ("Les Champs", 600, 380)))


def maquette_carte(style: str) -> str:
    pion = '<div style="position:absolute;left:470px;top:235px;width:18px;height:18px;background:#c8323c;border:3px solid #fff;border-radius:50%;box-shadow:0 0 0 3px #000"></div>'
    if style == "A":                                                     # Parchemin dessiné à la main.
        dessin = ('<svg style="position:absolute;inset:0" width="960" height="540">'
                  '<path d="M420 0 C 400 120, 450 200, 410 300 S 440 460, 420 540" stroke="#5a8ab0" stroke-width="12" fill="none"/>'
                  '<path d="M480 40 L 480 480 M480 250 L 700 260" stroke="#8a6a3a" stroke-width="5" stroke-dasharray="2 0" fill="none"/>'
                  '<path d="M700 260 L 900 230" stroke="#8a6a3a" stroke-width="5" stroke-dasharray="10 10" fill="none"/>'
                  + "".join(f'<g transform="translate({x},{y})"><rect x="-14" y="-6" width="28" height="18" fill="#c8a070" stroke="#3a2a1a" stroke-width="2"/>'
                            f'<path d="M-18 -6 L0 -20 L18 -6 Z" fill="#a8452c" stroke="#3a2a1a" stroke-width="2"/></g>' for x, y in ((500, 230), (530, 250), (505, 268)))
                  + "".join(f'<circle cx="{x}" cy="{y}" r="11" fill="#4a7a3a" stroke="#2a4a20" stroke-width="2"/>' for x, y in ((520, 60), (545, 80), (500, 95), (560, 110), (470, 120)))
                  + '<circle cx="520" cy="420" r="16" fill="#d8b860" stroke="#8a6a3a" stroke-width="2"/></svg>')
        fond = '<div style="position:absolute;inset:0;background:radial-gradient(#f0e0b8,#d8c090 75%,#8a6a3a)"></div>'
        return f'<div class="jeu">{fond}{dessin}{_noms_carte("#3a2a1a", "Georgia,serif")}{pion}' + etiquette("Le reste est vide : il se dessine quand tu y vas", 520, 480) + "</div>"
    if style == "B":                                                     # Les vrais plans, brouillard sur l'inconnu.
        brouillard = '<div style="position:absolute;inset:0;background:radial-gradient(ellipse 260px 330px at 480px 245px,transparent 80%,rgba(10,10,16,.97))"></div>'
        return (f'<div class="jeu" style="background:#0a0a10">{_plans()}{brouillard}{_noms_carte("#fff", "Pixelify Sans,monospace")}{pion}'
                + '<div style="position:absolute;left:760px;top:240px;font-size:40px;color:#555">?</div>' + etiquette("Brouillard sur les lieux pas encore visités", 560, 480) + "</div>")
    fond = '<div style="position:absolute;inset:0;background:radial-gradient(#f0e0b8,#d8c090 75%,#8a6a3a)"></div>'   # Vrais plans, couleur parchemin.
    return (f'<div class="jeu">{fond}{_plans("sepia(.85) contrast(1.1) brightness(1.05)")}{_noms_carte("#3a2a1a", "Georgia,serif")}{pion}'
            + etiquette("Les vrais plans, teintés parchemin, noms à la plume", 520, 480) + "</div>")


# --- L'ouverture du jeu (bible, prologue étape 1 : la forêt calme de Valcreux, à l'aube, on cueille des simples).
def _case_film(contenu: str, legende: str) -> str:
    return (f'<div style="width:280px"><div style="position:relative;width:280px;height:158px;overflow:hidden;border:2px solid {OR};border-radius:4px;background:#000">{contenu}</div>'
            f'<p style="margin:8px 0 0;font-size:15px;text-align:center">{legende}</p></div>')


def maquette_ouverture(style: str) -> str:
    foret = lambda f="": f'<img src="images/nouveau/foret_calme.png" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:{f or "none"}">'
    aube = "sepia(.35) saturate(1.2) brightness(.9) hue-rotate(-10deg)"   # Une lumière d'aube.
    texte = lambda t, taille=15: f'<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;text-align:center;padding:12px;font-size:{taille}px;color:#fff;text-shadow:0 2px 0 #000">{t}</div>'
    if style == "A":
        cases = (_case_film(texte("<i>Valcreux, à la fin de l'été.<br>L'aube se lève sur la forêt…</i>"), "1. Fond noir, quelques phrases")
                 + _case_film(foret(aube) + '<div style="position:absolute;inset:0;background:rgba(0,0,0,.5)"></div>', "2. Fondu vers la forêt")
                 + _case_film(foret(aube), "3. Le héros cueille déjà : on joue"))
    elif style == "B":
        ciel = '<div style="position:absolute;inset:0;background:linear-gradient(#2a3a6a,#e8a070 80%,#f0d090)"></div>'
        cases = (_case_film(ciel + texte("ODYSSEY", 34), "1. Le titre sur le ciel de l'aube")
                 + _case_film(foret(aube).replace("object-fit:cover", "object-fit:cover;object-position:top;transform:scale(1.6)") + texte("ODYSSEY", 24), "2. La caméra descend dans les arbres")
                 + _case_film(foret(aube), "3. Elle s'arrête sur le héros : on joue"))
    else:
        cases = (_case_film(foret(aube) + texte("ZQSD : marcher", 13).replace("center;text-align", "flex-end;text-align"), "1. On joue tout de suite")
                 + _case_film(foret(aube) + '<div style="position:absolute;left:6px;top:6px;font-size:12px;color:#fff;text-shadow:0 1px 0 #000">◆ Cueillir des simples 1 / 5</div>', "2. On cueille les premières fleurs")
                 + _case_film('<img src="images/nouveau/plan_valcreux.png" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover">' + texte("ODYSSEY", 34), "3. En sortant du bois : le titre sur Valcreux"))
    return (f'<div class="jeu" style="background:#16121f"><div style="position:absolute;left:0;right:0;top:110px;text-align:center;font-size:22px;color:{OR2}">Ce qu\'on voit en lançant le jeu, dans l\'ordre</div>'
            f'<div style="position:absolute;left:30px;right:30px;top:190px;display:flex;justify-content:space-between">{cases}</div></div>')


# ------------------------------------------------------------------ 4. LE CONTENU DES PAGES

# Une proposition : lettre, titre, explication, maquette, et son état (« choisi », « non retenu » ou à choisir).
# Une ou plusieurs VRAIES captures du jeu côte à côte (dans images/menus/).
def captures(*noms: str, dossier: str = "menus") -> str:
    imgs = "".join(f'<img src="images/{dossier}/{n}" alt="" style="width:{100 // len(noms) - 1}%;image-rendering:pixelated;border:1px solid #3d3350">' for n in noms)
    return f'<div style="display:flex;gap:1%;justify-content:center">{imgs}</div>'


def proposition(lettre: str, titre: str, texte: str, maquette: str, etat: str = "", options: list = None) -> dict:
    return {"lettre": lettre, "titre": titre, "texte": texte, "maquette": maquette, "etat": etat, "options": options or [lettre]}


# Les 3 personnages (tenues déjà choisies) pour la page du contraste.
FICHES_CONTRASTE = [("jin", "Jin", "Allure A (choisie)."), ("lysa", "Lysa", "Allure C (choisie)."), ("sept", "Sept", "Allure AB1 (choisie).")]


# Fabrique les 3 niveaux de contraste (A = tel quel, B = un peu plus, C = beaucoup + contours sombres) des allures choisies.
def fabriquer_contraste() -> None:
    from PIL import ImageEnhance                                         # Pour régler contraste et couleurs.
    dossier = IMAGES / "personnages"                                     # Les images du site.
    dossier.mkdir(exist_ok=True)
    for cle, fichier in (("jin", "jin_A.png"), ("lysa", "lysa_C.png"), ("sept", "sept_AB1.png")):
        base = Image.open(RACINE / "outils" / "choix_personnages" / fichier).convert("RGBA")   # L'allure choisie.
        for lettre, force, couleur, contour in (("A", 1.0, 1.0, False), ("B", 1.25, 1.15, False), ("C", 1.5, 1.3, True)):
            rvb = base.convert("RGB")                                    # Les couleurs sans la transparence.
            rvb = ImageEnhance.Contrast(rvb).enhance(force)              # Plus de contraste...
            rvb = ImageEnhance.Color(rvb).enhance(couleur)               # ... et des couleurs plus vives.
            img = rvb.convert("RGBA")
            img.putalpha(base.getchannel("A"))                           # On remet la transparence d'origine.
            if contour:                                                  # Niveau C : on assombrit le bord du dessin.
                px, alpha = img.load(), base.load()
                l, h = img.size
                for y in range(h):
                    for x in range(l):
                        if alpha[x, y][3] == 0:
                            continue                                     # Pixel vide : rien à faire.
                        bord = any(not (0 <= x + dx < l and 0 <= y + dy < h) or alpha[x + dx, y + dy][3] == 0
                                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))   # Touche le vide = bord.
                        if bord:
                            r, g, b, a = px[x, y]
                            px[x, y] = (r // 3, g // 3, b // 3, a)        # Contour très sombre.
            img.save(dossier / f"{cle}_contraste_{lettre}.png")          # Ex. : jin_contraste_B.png.


# Les choix passés, par sujet : (nom, date, ce qui est décidé, ta remarque).
CHOIX_PASSES = [
    ("Menus et interface", [
        ("Carte du chapitre 1", "18/12", "B + C", "B = la carte dans le jeu (v0.3 : régions sans détails, zoom, liste des lieux avec recherche) ; C = un onglet « Carte » modifiable sur la page Histoire ; A jamais utilisée. Ordre : les lieux, puis le style, puis le rendu."),
        ("Ranger les bacs à sable", "18/12", "Mélange", "un seul bac principal (F2) ; la boutique et les émotes vont ailleurs dans le jeu ; un bac sans vrai but n'est pas gardé."),
        ("Forêts denses", "18/12", "Mélange", "des forêts denses où l'on marche, le héros à moitié caché ; d'autres coins trop denses, infranchissables. À revoir avec des exemples en images."),
        ("Le héros assis", "18/12", "C", "C ; replacer d'abord les personnages dans les images ; le menu assis se parcourt avec Z et S."),
        ("Mini-jeu « pousser »", "18/12", "Mélange", "une sorte de mini-jeu selon le lieu et la récompense, pas toutes à la fois."),
        ("Objets du chapitre 1", "18/12", "B", "B, avec images et texte plus gros, description à droite plus grande ; menu par catégories, boutiques spécialisées, fiche des lieux et boutiques découverts (comme GTA 6)."),
        ("Son quand on approche un PNJ", "18/12", "C", "C."),
        ("Zoom de la caméra", "18/12", "A", "A ; refaire les autres réglages et le menu principal dans ce style, gros et lisible."),
        ("Où un compagnon t'attend", "17/12", "C : sur la carte du monde.", ""),
        ("La route de l'histoire", "17/12", "A : la route qui se divise.", "Annexe = petit moment ou petite mission facile."),
        ("Qui fait quoi", "17/12", "A : le tableau par sujet.", ""),
        ("Les Nains", "17/12", "B : petits et barbus.", ""),
        ("Insigne de maîtrise", "17/12", "Aucun : d'autres modèles seront proposés après la v0.2.", "La maîtrise ne sera pas dans le chapitre 1."),
        ("L'atelier : qualité et remarques", "17/12", "B : la liste rangée par qualité, la fiche à droite.", "Les qualités du 10/12 : Commune, Atypique, Rare, Épique, avec le fond de la case teinté."),
        ("Les règles du jeu sur le site", "17/12", "B : le menu des sujets à gauche, les fiches à droite.", ""),
        ("Menu : Héros, sac et équipe", "16/12", "B, avec les grandes cases de sac de la A, 5 par ligne.", "5 x 2 au début du jeu ; menu déroulant et tri quand il y aura beaucoup d'objets ; l'accès rapide dans les cases des objets."),
        ("Objets en combat", "16/12", "A : la vie et les PM en deux lignes, potions seulement.", "Le nom « Héros » est pour les tests : sinon, le nom choisi par le joueur."),
        ("Icône de l'Esprit", "16/12", "A : la personne qui médite. L'Armure est retirée : il reste Force, Défense et Esprit.", ""),
        ("L'atelier du jeu", "16/12", "B : les cartes ; l'arène (C) dans un menu à part.", "Les chiffres du héros changent avec la progression ; pour les autres, Claude propose et je modifie."),
        ("Fenêtre de victoire", "16/12", "B : une fiche par personnage.", ""),
        ("Onglet Équipe", "16/12", "A, réuni avec le sac dans l'onglet Héros.", "Il pourrait être intégré au sac, où l'équipement du héros est affiché."),
        ("Icônes du sac, retouchées", "16/12", "Défense de la A ; Défense et Armure restent séparées ; Esprit à changer.", "Le système en place est bien ; le jeu doit l'expliquer quand on passe sur l'icône."),
        ("Fenêtre du Système", "15/12", "B + C : deux parties, lumière bleue, totaux en barres qui se remplissent.", "La fenêtre changera de couleur selon le niveau ; on garde ça pour le moment."),
        ("Icônes du sac", "15/12", "A, à retoucher : le bouclier sans croix, nouvelles icônes pour l'Armure et l'Esprit.", "Défense : changer la croix au milieu ; Armure, Esprit à changer."),
        ("La route du jeu, validée", "15/12", "A + C, « À décider » en bas et les nouvelles étapes marquées.", "Je vois directement que mes dernières demandes ont été ajoutées."),
        ("Points de force du sac", "15/12", "A : quatre plaques ; trois icônes à refaire.", "Afficher seulement ces quatre dans le sac ; le reste dans le menu Héros."),
        ("Style des menus, la suite", "15/12", "À revoir, à partir de la fenêtre du Système déjà en place.", "On ne voit pas le titre ; pas besoin d'afficher le héros."),
        ("La route du jeu", "15/12", "A + C : la carte et le tableau de bord.", "Erreur dans le choix d'avant (A + B)."),
        ("Sac et équipement", "14/12", "A : trois colonnes (héros, sac, fiche toujours à droite) ; aussi pour les coffres.", "L'affichage des points de force, je n'aime pas : faire des maquettes."),
        ("Style des menus", "14/12", "Le style actuel, amélioré.", "J'aime ce qui est déjà proposé dans le jeu, tu peux l'améliorer."),
        ("Journal vide", "14/12", "Ton choix du 10/12 : rangé par lieu, avec compteurs.", "J'avais déjà décidé cette fenêtre, trouve l'ancien choix."),
        ("Carte du monde", "10/12", "A : parchemin dessiné ; touche M et onglet du menu Tab.", ""),
        ("Interface dehors", "10/12", "C : discrète ; tout réglable dans Réglages (toujours visible ou auto).", "Comme GTA : chaque élément réglable"),
        ("Volet des tâches", "10/12", "A + C : petit cadre d'une ligne, repliable avec H.", ""),
        ("Journal de quêtes", "10/12", "B : rangé par lieu avec compteur ; onglet à part pour les longues quêtes de découverte.", ""),
        ("Compagnons dans le menu", "10/12", "B : la liste et la fiche.", ""),
        ("Raretés des objets", "10/12", "B : fond de la case teinté.", ""),
        ("Écran des parties", "10/12", "C : grandes cartes avec l'équipe, jour ou nuit.", ""),
        ("Bulles d'émotion", "10/12", "A : le symbole en pixel art dans une petite bulle blanche avec sa pointe (comme Pokémon et Stardew Valley).", ""),
        ("Grand menu (Tab)", "08/12", "Onglets en haut (Sac, Héros, Journal). Le héros est visible au milieu, avec ses 8 emplacements d'équipement autour.", "B, mais façon Minecraft : voir le héros et équiper ce qu'il porte"),
        ("Description des objets", "08/12", "Une bulle s'ouvre à côté de l'objet choisi ; le sac prend toute la hauteur (30 cases par page).", "La description est mal placée : l'inventaire va pouvoir être plus grand"),
        ("Barre rapide (T)", "08/12", "4 cases fixes choisies par le joueur, touches 1 à 4, en bas au centre.", ""),
        ("Carte", "08/12", "Elle aura sa propre touche, hors du grand menu.", ""),
        ("Terminal du développeur", "08/12", "Touche ², seulement pendant le développement.", ""),
        ("Aide des bacs à sable", "08/12", "Petit cadre parchemin en haut à gauche, sous les cœurs ; H pour le plier.", ""),
        ("Onglet Liens", "08/12", "Trié par palier, filtre par lieu ; un personnage jamais rencontré est caché.", ""),
        ("Fenêtres du Système", "06/12", "Parchemin, encre d'or et runes. Jamais de bleu futuriste.", ""),
        ("Boutique", "07/12", "Fenêtre façon Minecraft, icône de pièce, prix en rouge si trop cher.", ""),
    ]),
    ("Déplacements", [
        ("Porter", "08/12", "Touche F pour porter et poser. Le héros marche plus lentement. Pas de lancer.", ""),
        ("Pousser", "08/12", "Marcher contre l'objet : il glisse d'une case, comme dans Zelda.", ""),
        ("Endurance", "08/12", "Courir vide une jauge ; vide = marche forcée. Jauge au choix : rond près du héros ou barre sous la vie.", ""),
        ("Faim", "08/12", "Essai au bac à sable seulement (fait par Gemini) ; à 0, le héros ne peut plus courir.", ""),
    ]),
    ("Monde vivant", [
        ("Le tas de caisses", "15/12", "Aucune des 3 idées. On ne pose plus un objet sur un autre qui n'est pas prévu pour ça.", "Tu as juste à varier selon l'endroit."),
        ("Flaques", "08/12", "3 tailles, surtout sur les chemins ; elles sèchent plus vite au soleil.", ""),
        ("Herbes hautes", "08/12", "Deux fois plus serrées, en touffes ; elles s'écartent au passage.", ""),
        ("Météo", "08/12", "Dans tous les lieux dehors, jamais à l'intérieur.", ""),
        ("Ombres", "08/12", "Une ombre douce sous tout ce qui est posé.", ""),
    ]),
    ("Combat", [
        ("Écran de combat : bandeau et losange", "15/12", "A, en inversant l'aspect des deux menus.", "Rendre le menu plus joli ; dernière maquette à faire."),
        ("Écran du combat, les 2 menus", "14/12", "Le 1er menu comme la C (bandeau), puis le 2e comme la B (losange) ; maquette à venir.", "Plutôt la B, mais le premier choix doit être comme la C, puis comme la B."),
        ("Ennemis sur la carte", "14/12", "Tous les comportements (caractère, discrétion, force et heure), sans zone de vision affichée.", "On aura juste à voir le comportement d'un ennemi de loin, puis on s'approche sans passer devant lui."),
        ("Fond du combat", "11/12", "A : un fond dessiné pour chaque type de lieu.", ""),
        ("Écran du combat", "11/12", "C (tout dans les coins), avec les cases noires de la B et le 2e menu à droite ; de nouvelles propositions à venir.", "Pars de ce qui est déjà en place, puis modifie ou déplace ce que tu veux me montrer."),
        ("Placement : face à face seulement", "10/12", "Seulement le face à face (fini le combat façon Pokémon) ; un fond qui correspond le mieux possible à la zone ; les autres choix du tour par tour restent.", "On garde seulement le face à face (fini le combat façon Pokémon : le héros ne peut pas regarder les ennemis, pas bon en groupe), avec un fond qui correspond le mieux possible à la zone, et les autres choix de tour à tour"),
        ("Placement (ancien)", "08/12", "Mélange : face à face ou façon Pokémon selon la situation (remplacé le 10/12 : face à face seulement).", "MIX : face à face et façon Pokémon, dépend des situations, ennemis. Ordre des tours"),
        ("Décor du combat", "08/12", "Il change selon le lieu (forêt, grotte, plaine...).", "Le fond des combats sera différent selon les lieux"),
        ("Vie pour tous", "08/12", "Une barre de vie façon Pokémon pour tout le monde (héros, ennemis, alliés), en combat comme dehors : elle remplace les cœurs.", "C'est mieux le même système de vie pour tout le monde et tout le temps ; barre de vie comme Pokémon (rapport, point 17)"),
        ("Début du jeu", "07/12", "Épée en bois : 2 attaques simples sans élément, et Parade.", ""),
        ("Limites", "08/12", "PM pour les sorts et une attaque spéciale qui se recharge ; attaques à plusieurs cibles ; venin, brûlure, gel.", ""),
        ("Armes", "07/12", "Chaque type d'arme a ses attaques ; on en débloque par la maîtrise.", ""),
        ("Éléments", "07/12", "Ce sont des enchantements, changés chez un PNJ. 7 éléments au départ.", ""),
        ("Menu d'attaque", "08/12", "Le dessin B (comme Sea of Stars), gardé tel quel ; ZQSD pour choisir, E pour valider.", "Retour en arrière sur B, design compris, mais les attaques ne se choisissent pas juste en appuyant une flèche : ZQSD ; A et E peuvent servir pour autre chose"),
        ("Écran des attaques (ancien)", "07/12", "Grille 2 × 2 façon Pokémon (remis en question le 08/12 : nouveau menu à choisir).", "Le menu d'attaque en bas, j'aime toujours pas"),
        ("Vie (ancien)", "06/12", "3 cœurs au départ : remplacé le 08/12 par la barre de vie.", ""),
    ]),
    ("Lieux", [
        ("Plan de Valcreux", "15/12", "A : le même village, plus large.", "La forêt du début est à gauche de la maison du maître, dans une autre carte."),
        ("Ponts", "15/12", "A pour le village ; les autres modèles ailleurs.", "Décaler le pont d'un pixel vers le haut."),
        ("Plan de Valcreux", "14/12", "Tout le plan du village est à revoir, en plus grand ; maquettes à venir.", "C'est le plan de tout le village qui doit être revu, car il est trop petit."),
        ("Dormir", "14/12", "B + C : les rêves, puis l'heure du réveil et le résumé du matin.", ""),
        ("Pistes pour plus tard", "14/12", "A : l'ambiance dehors d'abord (vent, sol mouillé et traces, saisons).", ""),
        ("Les 3 forêts du CH1", "08/12", "Forêt de Valcreux, Vieille Route, Pierrelune et camp de Gorn : validées, utilisables dans différents lieux.", ""),
        ("Allure des lieux", "08/12", "Le Bois des Murmures (B) est le modèle : des lieux pleins et serrés, jamais des zones désertes.", "C'est ce genre de scénario qui sont réalisés, pas les zones déserts"),
    ]),
    ("Sons", [
        ("Bulle « ! » des PNJ", "08/12", "B, note claire ; C (petit tic) ou d'autres sons pour les autres réactions.", "Si les PNJ ont plusieurs réactions, différents sons peuvent être utilisés"),
        ("Endurance vide", "08/12", "C : aucun son, seulement la goutte.", "En attendant, on garde C"),
    ]),
    ("Menus", [
        ("Style des onglets", "08/12", "A : tout en sombre (fond sombre, bord doré), comme le sac.", ""),
    ]),
    ("Personnages", [
        ("Lysa qui suit", "11/12", "B + C : libre à 2-3 cases en marchant ; à l'arrêt, elle vient à côté de toi, regarde autour, réagit et s'assoit.", "Corrigé le 11/12 : B + C, pas A."),
        ("Jin", "08/12", "Allure A : cheveux roux hérissés, foulard rouge, gros sac carré.", ""),
        ("Lysa", "08/12", "Allure C : capuche bleue, cape usée ; elle garde la capuche au chapitre 1.", "Lysa C car j'aime pas les autres, elle sera avec la capuche dans le CH1"),
        ("Sept", "08/12", "AB1 : tête de A (cheveux blancs, yeux dorés) + tenue de B (robe blanche et verte).", "Sept : AB, puis AB1 sur le site"),
        ("Contraste", "09/12", "A : comme maintenant (couleurs LPC d'origine), pour tous les personnages.", ""),
        ("Chef d'équipe", "08/12", "Choisi hors combat : il marche devant et attaque en premier ; ensuite l'Agilité décide l'ordre.", ""),
    ]),
    ("Histoire (chapitre 1)", [
        ("Ouverture", "10/12", "A enrichie : scènes animées, puis fond noir avec le lieu, puis les touches ; titre à la fin du prologue.", "Des propositions pour chaque scène jusqu'à la fin du prologue"),
        ("Personnages", "07/12", "Sana survit, changée. Brenna et Tomas gardés. Jin remplace Maren.", ""),
        ("Fin du chapitre", "06/12", "Une Brèche déborde sur Valcreux : sauver ou poursuivre.", ""),
        ("Guilde", "07/12", "Les Arpenteurs ; rangs E à S, avec des « + ».", ""),
        ("Le héros parle", "06/12", "Seulement par des choix de réponses (2 ou 3).", ""),
    ]),
    ("Façon de travailler", [
        ("Maquettes avant de coder", "08/12", "Tout ce qui se voit passe par ce site : plusieurs propositions, vraies images du jeu.", "J'ai aimé ce site pour me faire choisir, et montrer"),
        ("Bac à sable d'abord", "05/12", "Chaque nouveauté est testée au village d'essai (F2) avant le vrai jeu.", ""),
    ]),
]


# --- L'écran de combat (#9 d'Issouf, 10/12) : 3 maquettes dessinées avec Pillow, à la vraie taille du jeu (640 x 360), agrandies x2.
COMBAT_ECRAN = IMAGES / "combat_ecran"                                  # Le dossier des 3 maquettes.
POLICE_JEU = RACINE / "assets" / "polices" / "PixelifySans.ttf"         # La police pixel du jeu.


# Le fond prairie propre : la vraie capture du combat (1920 x 1080), réduite à 640 x 360, sans les cadres ni les combattants.
def _fond_prairie_propre() -> Image.Image:
    fond = Image.open(RACINE / "captures" / "combats" / "prairie_pokemon.png").convert("RGBA").resize((640, 360), Image.NEAREST)
    bout = fond.crop((250, 210, 362, 338))                               # Un morceau d'herbe sans rien dessus (112 x 128).
    for y in range(137, 360, bout.height):                               # On recouvre toute l'herbe avec ce morceau...
        for x in range(0, 640, bout.width):
            fond.paste(bout, (x, y))                                     # ... (cela efface le héros, le loup et les ombres).
    fond.paste(fond.crop((0, 0, 320, 137)).transpose(Image.FLIP_LEFT_RIGHT), (320, 0))   # Le ciel et les collines de droite (cadre du loup) : la moitié gauche, en miroir.
    for y in range(5):
        fond.paste(fond.crop((0, 6, 640, 7)), (0, y))                    # Le petit bout de fenêtre en haut à gauche de la capture : effacé.
    return fond


# Le héros (calques du jeu) tourné vers la droite, et le loup (planche du jeu) tourné vers la gauche, en taille d'origine.
def _combattants_jeu() -> tuple:
    calques = sorted(glob.glob(str(LPC / "personnages" / "hero1" / "standard" / "idle" / "*.png")))
    heros = Image.open(calques[0]).convert("RGBA")
    for c in calques[1:]:
        heros.alpha_composite(Image.open(c).convert("RGBA"))             # Un calque par-dessus l'autre.
    heros = heros.crop((0, 3 * 64, 64, 4 * 64))                          # Rangée 3 = vers la droite, 1re image.
    loup = Image.open(LPC / "monstres" / "loups" / "wolfsheet6_0.png").convert("RGBA").crop((320, 288, 384, 320))   # Le loup qui marche vers la gauche.
    return heros, loup


# Écrit un texte en pixels nets (sans lissage), avec un contour sombre d'un pixel pour rester lisible sur l'herbe.
def _texte(d, xy: tuple, texte: str, taille: int = 10, couleur=(236, 230, 216), contour: bool = True) -> int:
    from PIL import ImageFont                                            # Pour la police du jeu.
    police = ImageFont.truetype(str(POLICE_JEU), taille)
    d.fontmode = "1"                                                     # Sans lissage : des pixels nets (tailles nettes : 10 et 12).
    x, y = xy
    if contour:
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):                # Le contour : le texte décalé d'un pixel, en sombre.
            d.text((x + dx, y + dy), texte, font=police, fill=(18, 12, 20))
    d.text((x, y), texte, font=police, fill=couleur)                     # Le texte lui-même.
    return int(d.textlength(texte, font=police))                         # Sa largeur (pour placer la suite).


# Un petit cadre sombre au bord doré (comme les menus du jeu), un peu transparent.
def _cadre(img: Image.Image, boite: tuple, opacite: int = 215, bord=(217, 180, 92)) -> None:
    from PIL import ImageDraw                                            # Pour dessiner.
    calque = Image.new("RGBA", img.size, (0, 0, 0, 0))                   # Un calque à part, pour la transparence.
    ImageDraw.Draw(calque).rounded_rectangle(boite, radius=3, fill=(22, 18, 32, opacite), outline=bord)
    img.alpha_composite(calque)


# Une barre (PV rouge, PM bleue) : fond sombre, partie pleine, bord noir.
def _barre(d, x: int, y: int, l: int, h: int, part: float, couleur: tuple) -> None:
    d.rectangle((x, y, x + l, y + h), fill=(40, 20, 24), outline=(12, 8, 12))
    if part > 0:
        d.rectangle((x + 1, y + 1, x + 1 + int((l - 2) * part), y + h - 1), fill=couleur)


# L'ombre ovale sous un combattant.
def _ombre(img: Image.Image, cx: int, cy: int, l: int, h: int) -> None:
    from PIL import ImageDraw                                            # Pour dessiner.
    calque = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(calque).ellipse((cx - l // 2, cy - h // 2, cx + l // 2, cy + h // 2), fill=(0, 0, 0, 70))
    img.alpha_composite(calque)


# Les 4 boutons du losange (Z en haut, Q à gauche, D à droite, S en bas), petits : une icône du jeu + la lettre.
# choisi = la touche montrée comme choisie (bord doré et un peu plus grande).
def _losange(img: Image.Image, cx: int, cy: int, c: int = 18, choisi: str = "S") -> None:
    from PIL import ImageDraw                                            # Pour dessiner.
    d = ImageDraw.Draw(img)
    boutons = (("Z", "S_Fire01", 0, -1), ("Q", "S_Light01", -1, 0), ("D", "W_Sword001", 1, 0), ("S", "S_Buff01", 0, 1))
    for touche, icone, dx, dy in boutons:
        x, y = cx + dx * (c + 2) - c // 2, cy + dy * (c + 2) - c // 2   # Le coin du bouton (2 px d'écart entre eux).
        bord = (242, 204, 115) if touche == choisi else (90, 80, 110)    # Doré si choisi, gris-violet sinon.
        d.rectangle((x, y, x + c, y + c), fill=(22, 18, 32), outline=bord)
        if touche == choisi:
            d.rectangle((x - 1, y - 1, x + c + 1, y + c + 1), outline=bord)   # Un 2e trait : le bouton choisi ressort.
        ic = Image.open(ICONES_JEU / f"{icone}.png").convert("RGBA").resize((c - 4, c - 4), Image.NEAREST)
        if touche == "Q":
            ic.putalpha(ic.getchannel("A").point(lambda a: a // 3))     # La Spéciale (pas encore prête) : pâle, comme dans le jeu.
        img.alpha_composite(ic, (x + 2, y + 2))                          # L'icône du jeu, réduite.
        lx, ly = x + c // 2 - 3 + dx * (c // 2 + 6), y + c // 2 - 7 + dy * (c // 2 + 7)   # La lettre, juste à l'extérieur du bouton.
        _texte(d, (lx, ly), touche, 10, (255, 255, 255))                 # (Z au-dessus, Q à gauche, D à droite, S en dessous.)


# L'ordre des tours : de petites têtes (héros, loup...) ; la 1re (celle qui joue) a un bord doré.
def _tours(img: Image.Image, x: int, y: int, ordre: str, vertical: bool = False) -> None:
    from PIL import ImageDraw                                            # Pour dessiner.
    heros, loup = _combattants_jeu()
    tetes = {"H": heros.crop((16, 8, 48, 40)).resize((14, 14), Image.NEAREST),   # La tête du héros...
             "L": loup.crop((0, 0, 24, 24)).resize((14, 14), Image.NEAREST)}     # ... et celle du loup.
    d = ImageDraw.Draw(img)
    for i, qui in enumerate(ordre):
        px, py = (x, y + i * 19) if vertical else (x + i * 19, y)        # Les unes sous les autres, ou côte à côte.
        fond = (60, 40, 70) if qui == "H" else (80, 32, 32)              # Violet = notre camp, rouge = les ennemis.
        bord = (242, 204, 115) if i == 0 else (12, 8, 12)                # Doré = celui qui joue maintenant.
        d.rectangle((px, py, px + 16, py + 16), fill=fond, outline=bord)
        img.alpha_composite(tetes[qui], (px + 1, py + 1))


# Pose le fond, les ombres, le héros (à gauche) et le loup (à droite), agrandis x2 comme dans le jeu.
def _scene_combat() -> Image.Image:
    img = _fond_prairie_propre()
    heros, loup = _combattants_jeu()
    _ombre(img, 134, 254, 70, 14)                                        # L'ombre du héros...
    _ombre(img, 510, 254, 110, 14)                                       # ... et celle du loup.
    img.alpha_composite(heros.resize((128, 128), Image.NEAREST), (70, 130))   # Le héros : pieds vers y = 254.
    img.alpha_composite(loup.resize((128, 64), Image.NEAREST), (446, 192))   # Le loup : pattes vers y = 254.
    return img


# Dessine une des 3 maquettes (« A », « B », « C ») et l'enregistre en 1280 x 720 (x2, sans flou).
def maquette_ecran_combat_image(style: str) -> Path:
    from PIL import ImageDraw                                            # Pour dessiner.
    img = _scene_combat()
    d = ImageDraw.Draw(img)
    jaune, gris, rouge, bleu = (242, 204, 115), (200, 192, 176), (214, 58, 58), (70, 130, 220)   # Les couleurs utiles.
    if style == "A":                                                     # Tout près du héros (Sea of Stars, Mario & Luigi).
        _tours(img, 6, 6, "HLHL")                                        # L'ordre des tours : petit, en haut à gauche.
        _losange(img, 134, 94, 18)                                       # Le losange au-dessus de la tête du héros.
        _cadre(img, (180, 86, 438, 103))                                 # Une bulle d'une ligne, à côté (jamais sur le loup).
        d.polygon(((180, 91), (175, 94), (180, 97)), fill=(217, 180, 92))   # La pointe de la bulle, vers le losange.
        l = _texte(d, (185, 87), "Défense", 12, jaune, False)
        _texte(d, (191 + l, 89), "Dégâts reçus ÷ 2 jusqu'à ton tour", 10, gris, False)
        _barre(d, 102, 262, 56, 4, 0.75, rouge)                          # Sous les pieds du héros : PV...
        _barre(d, 102, 270, 56, 3, 1.0, bleu)                            # ... et PM, fines.
        _texte(d, (163, 258), "45/60", 10)                               # Les chiffres, petits.
        _texte(d, (163, 268), "10/10", 10, (150, 190, 255))
        _texte(d, (478, 258), "Loup  Nv 3", 10)                          # Sous le loup : son nom et sa barre.
        _barre(d, 478, 271, 64, 4, 0.8, rouge)
    if style == "B":                                                     # Un bandeau fin en bas (Octopath Traveler, Final Fantasy VI).
        _tours(img, 6, 6, "HLHL")                                        # L'ordre des tours : en haut à gauche, comme Octopath.
        _cadre(img, (0, 280, 639, 359), 235)                             # Le bandeau : 80 pixels, sous les pieds des combattants.
        _losange(img, 40, 320, 14)                                       # Le losange, petit, à gauche du bandeau.
        _texte(d, (84, 290), "Défense", 12, jaune, False)                # Le détail : le nom...
        _texte(d, (84, 309), "Se protéger : dégâts reçus ÷ 2", 10, gris, False)   # ... et une seule ligne d'explication.
        _texte(d, (84, 334), "E valider · Tab objets · Échap fuir", 10, (140, 132, 150), False)
        d.line((350, 288, 350, 350), fill=(90, 80, 110))                 # Un trait entre le menu et les PV.
        _texte(d, (360, 290), "Héros  Nv 1", 12, contour=False)          # À droite : le héros, PV et PM (comme FF VI).
        _texte(d, (360, 310), "PV", 10, gris, False); _barre(d, 380, 313, 160, 5, 0.75, rouge); _texte(d, (548, 310), "45 / 60", 10, contour=False)
        _texte(d, (360, 328), "PM", 10, gris, False); _barre(d, 380, 331, 160, 5, 1.0, bleu); _texte(d, (548, 328), "10 / 10", 10, (150, 190, 255), False)
        _texte(d, (478, 258), "Loup  Nv 3", 10)                          # Le loup : nom et barre sous ses pattes.
        _barre(d, 478, 271, 64, 4, 0.8, rouge)
    if style == "C":                                                     # Tout dans les coins (Chrono Trigger, Dragon Quest XI).
        _cadre(img, (4, 4, 120, 40))                                     # En haut à gauche : la petite fiche du héros.
        _texte(d, (9, 5), "Héros", 10, contour=False); _texte(d, (92, 5), "Nv1", 10, gris, False)
        _barre(d, 9, 21, 76, 4, 0.75, rouge); _texte(d, (90, 17), "45", 10, contour=False)
        _barre(d, 9, 30, 76, 3, 1.0, bleu); _texte(d, (90, 27), "10", 10, (150, 190, 255), False)
        _cadre(img, (520, 4, 635, 30))                                   # En haut à droite : la fiche du loup.
        _texte(d, (525, 5), "Loup", 10, contour=False); _texte(d, (606, 5), "Nv3", 10, gris, False)
        _barre(d, 525, 21, 104, 4, 0.8, rouge)
        _tours(img, 282, 6, "HLHL")                                      # En haut au milieu : l'ordre des tours.
        _losange(img, 42, 316, 16)                                       # En bas à gauche : le losange.
        _cadre(img, (80, 326, 348, 344))                                 # À côté : la bulle du détail (une ligne).
        d.polygon(((80, 332), (75, 335), (80, 338)), fill=(217, 180, 92))   # La pointe de la bulle, vers le losange.
        l = _texte(d, (85, 327), "Défense", 12, jaune, False)
        _texte(d, (91 + l, 329), "Dégâts reçus ÷ 2 (1 tour)", 10, gris, False)
        _cadre(img, (494, 338, 635, 355), 180, (90, 80, 110))            # Les touches, en petit, en bas à droite.
        _texte(d, (499, 339), "Tab objets · Échap fuir", 10, (230, 226, 216), False)
    COMBAT_ECRAN.mkdir(parents=True, exist_ok=True)
    chemin = COMBAT_ECRAN / f"ecran_combat_{style}.png"
    img.resize((1280, 720), Image.NEAREST).save(chemin)                  # Agrandie x2, sans flou.
    return chemin


# La maquette sur la page : l'image à la taille de l'écran du jeu de la page (960 x 540), en pixels nets.
def maquette_ecran_combat(style: str) -> str:
    maquette_ecran_combat_image(style)                                   # (Elle est refaite à chaque fabrication du site.)
    return (f'<div class="jeu"><img src="images/combat_ecran/ecran_combat_{style}.png" alt="Maquette {style}" '
            'style="position:absolute;inset:0;width:100%;height:100%;image-rendering:pixelated"></div>')


# Les choix faits sur le site le 10/12 au soir : page -> (lettres gardées, phrase « Choisi le … »).
CHOISIS_10_12 = {
    "son_ennemis": ("D", "Choisi le 22/12 : D, un cri par ennemi ; s'ils sont plusieurs, un seul cri à la fois."),
    "valcreux_dense": ("Mélange", "Choisi le 22/12 : le marché de C, un village resserré, et des bâtiments en plus (grange, guérisseuse, maison commune, étable, lavoir)."),
    "vieille_route": ("C", "Choisi le 22/12 : C, 3 cartes ; autant de transitions qu'il faut entre les routes, rapides et fluides ; un chemin n'est jamais vide."),
    "premier_lancement": ("A + C", "Choisi le 22/12 : A (une page à la fois) + C (mire d'écran et luminosité sur le jeu) ; jeu caché derrière ces menus ; police lisible dans les menus et longs textes, la décorative seulement pour les titres."),
    "carte_ch1": ("B + C", "Choisi le 18/12 : B = la carte dans le jeu (v0.3 : régions sans détails, zoom, liste des lieux avec recherche) ; C = un onglet « Carte » modifiable sur la page Histoire ; A jamais utilisée. Ordre : les lieux, puis le style, puis le rendu."),
    "bacs_a_sable": ("Mélange", "Choisi le 18/12 : un seul bac principal (F2) ; la boutique et les émotes vont ailleurs dans le jeu ; un bac sans vrai but n'est pas gardé."),
    "forets_denses": ("Mélange", "Choisi le 18/12 : des forêts denses où l'on marche, le héros à moitié caché ; d'autres coins trop denses, infranchissables. À revoir avec des exemples en images."),
    "heros_assis": ("C", "Choisi le 18/12 : C ; replacer d'abord les personnages dans les images ; le menu assis se parcourt avec Z et S."),
    "minijeu_pousser": ("Mélange", "Choisi le 18/12 : une sorte de mini-jeu selon le lieu et la récompense, pas toutes à la fois."),
    "objets_ch1": ("B", "Choisi le 18/12 : B, avec images et texte plus gros, description à droite plus grande ; menu par catégories, boutiques spécialisées, fiche des lieux et boutiques découverts (comme GTA 6)."),
    "son_approche": ("C", "Choisi le 18/12 : C."),
    "zoom_camera": ("A", "Choisi le 18/12 : A ; refaire les autres réglages et le menu principal dans ce style, gros et lisible."),
    "menu_premier": ("BC", "Choisi le 23/12 : C (la crypte endormie) d'abord, B (la maison d'Aldren) gardée, A retirée, jamais le héros ; une image au hasard, d'autres paysages à venir."),
    "menu_lancement": ("AB", "Choisi le 23/12 : A et B, l'image du menu change selon le lieu de la dernière sauvegarde, en plus détaillé, dans le style de Red Dead Redemption 2."),
    "element_heros": ("A", "Choisi le 22/12 : A, une 4e plaque ; plusieurs éléments = les icônes côte à côte ; pas de plaque pour le héros, son pouvoir est à développer."),
    "points_compagnons": ("A", "Choisi le 22/12 : A, dans l'onglet Système, avec la colonne Équipe ; les points déjà placés restent, et un bouton réinitialise tout."),
    "compagnon_lieu": ("C", "Choisi le 17/12 : C, sur la carte du monde (seuls les villages découverts, puis un petit cadre pour confirmer)."),
    "qui_fait_quoi": ("A", "Choisi le 17/12 : A, le tableau par sujet."),
    "route_histoire": ("A", "Choisi le 17/12 : A, la route qui se divise."),
    "nains": ("B", "Choisi le 17/12 : B, petits et barbus."),
    "insigne_v2": ("", "Réponse du 17/12 : aucun de ces modèles. D'autres seront proposés plus tard, après la version 0.2."),
    "atelier_qualite": ("B", "Choisi le 17/12 : B, la liste rangée par qualité et la fiche à droite. Les qualités restent celles du 10/12 : Commune, Atypique, Rare, Épique, avec le fond de la case teinté."),
    "regles_jeu": ("B", "Choisi le 17/12 : B."),
    "insigne_maitrise": ("AC", "Choisi le 17/12 : la figure de la A (niveau Maître), en haut de l'arme comme la C, sans contour. Nouvelle maquette : « insigne de maîtrise (2) »."),
    "carte": ("A", "Choisi le 10/12 : A, le parchemin dessiné. Ouverture avec M, et aussi un onglet dans le menu Tab."),
    "compagnon": ("BC", "Choisi : B + C (corrigé le 11/12). Libre à 2-3 cases en marchant ; à l'arrêt, elle vient à côté de toi, regarde autour, réagit à ce qui est près et s'assoit après un moment."),
    "equipe": ("B", "Choisi le 10/12 : B, la liste et la fiche."),
    "interface": ("C", "Choisi le 10/12 : C, discrète. Tout sera réglable dans Réglages (chaque élément « toujours visible » ou « auto », place de l'endurance)."),
    "journal": ("B", "Choisi le 10/12 : B, rangé par lieu avec compteur, repliable par village. Les longues quêtes de découverte auront leur propre onglet."),
    "objets": ("B", "Choisi le 10/12 : B, le fond de la case teinté."),
    "parties": ("C", "Choisi le 10/12 : C, de grandes cartes avec l'équipe, jour ou nuit."),
    "taches": ("AC", "Choisi le 10/12 : A + C, un petit cadre d'une ligne, repliable avec H."),
    "combat_fond": ("A", "Choisi le 11/12 : A, un fond dessiné pour chaque type de lieu."),
    "combat_ecran": ("C", "Choisi le 11/12 : C, avec les cases noires de la B, le 2e menu à droite et des textes lisibles. De nouvelles propositions arriveront ici, dessinées à partir de l'écran actuel du jeu."),
    "ouverture": ("A", "Choisi le 10/12 : A, enrichie. Scènes animées qui expliquent, puis fond noir avec le lieu, puis les touches. Titre « Odyssey — Chapitre 1 » à la fin du prologue."),
    # Les choix du 14/12.
    "combat_v2": ("BC", "Choisi le 14/12 : le 1er menu comme la C (bandeau), puis le 2e comme la B (losange). Une nouvelle maquette qui réunit les deux arrive avant de coder."),
    "sac_v2": ("A", "Choisi le 14/12 : A, trois colonnes. L'affichage des points de force est à refaire : de nouvelles maquettes arrivent."),
    "menus_style": ("A", "Choisi le 14/12 : le style actuel (sombre et doré), amélioré. De nouvelles maquettes partiront du menu actuel."),
    "journal_vide": ("B", "Choisi : ton choix du 10/12 pour le journal (rangé par lieu, avec compteur). Même vide, chaque lieu reste affiché avec son compteur."),
    "ennemis": ("ABC", "Choisi le 14/12 : tous les comportements, mais SANS zone de vision affichée. On observe l'ennemi de loin, puis on s'approche sans passer devant lui."),
    "place_village": ("", "Décidé le 14/12 : aucune des 3 places. C'est le plan de tout le village qui est à revoir, car il est trop petit. De nouvelles maquettes arrivent."),
    "dormir": ("BC", "Choisi le 14/12 : B + C, les rêves certaines nuits, et l'heure du réveil avec le résumé du matin."),
    "route": ("AC", "Choisi : A + C (corrigé le 15/12). La carte pour prévoir les versions, le tableau de bord pour régler les étapes. Une nouvelle maquette qui réunit les deux arrive."),
    # Les choix du 15/12.
    "route_v2": ("", "Corrigé le 15/12 : tu voulais A + C (la carte et le tableau de bord), pas A + B. Une nouvelle maquette arrive."),
    "combat_v3": ("A", "Choisi le 15/12 : A, en inversant les deux aspects (le losange pour le 1er menu, les cases du bandeau pour le 2e). Une dernière maquette, plus jolie, arrive avant de coder."),
    "sac_force": ("A", "Choisi le 15/12 : A, quatre plaques. L'icône de l'arme reste ; des maquettes arrivent pour les trois autres. Le reste ira dans le menu Héros."),
    "menus_style2": ("", "À revoir (15/12) : la prochaine maquette partira de la fenêtre du Système déjà dans le jeu, avec son titre bien visible et sans le héros."),
    "valcreux_plan": ("A", "Choisi le 15/12 : A, le même village plus large. La forêt du début sera à gauche de la maison du maître, dans une autre carte."),
    "ponts": ("A", "Choisi le 15/12 : A pour le village, décalé d'un pixel vers le haut. Les autres modèles serviront ailleurs dans le jeu."),
    "combat_v4": ("B", "Choisi le 15/12 : B, une couleur par action. C'était la dernière maquette : il reste à le coder."),
    "menus_style3": ("BC", "Choisi le 15/12 : B + C, les deux parties avec la lumière du Système. Les totaux deviennent des barres qui se remplissent, et la couleur change selon le niveau. Version provisoire, à revoir avant la v1."),
    "route_v3": ("AC", "Validée le 15/12, avec deux changements : « À décider » passe en bas, et les étapes ajoutées récemment sont marquées « Nouveau »."),
    "sac_icones": ("A", "Choisi le 15/12 : A, à retoucher. Le bouclier perd sa croix ; l'Armure et l'Esprit auront de nouvelles icônes."),
    "tas_caisses": ("", "Décidé le 15/12 : aucune des 3. On ne pose plus un objet sur un autre qui n'est pas prévu pour ça, et les objets changent selon l'endroit."),
    # Les choix du 16/12.
    "atelier": ("BC", "Choisi le 16/12 : B, les cartes, et l'arène (C) dans un menu à part. Les chiffres du héros viennent de sa progression : on ne les règle pas là."),
    "menu_equipe": ("A", "Choisi le 16/12 : A, mais réuni avec le sac dans l'onglet Héros : voir la page « Menu : Héros, sac et équipe »."),
    "menu_heros": ("", "À revoir (16/12) : cet onglet faisait double emploi. Le menu a maintenant trois onglets, Héros (avec le sac et l'équipe), Système et Journal : voir la page « Menu : Héros, sac et équipe ». Les stats de base restent dans la fenêtre du Système."),
    "objets_combat": ("", "À revoir (16/12) : la case du milieu prend trop de place et la barre de PM doit rester. Voir la page « Combat : les objets, corrigés »."),
    "sac_icones2": ("A", "Choisi le 16/12 : la Défense de la A ; Défense et Armure restent séparées, et le jeu expliquera chaque icône. Pour l'Esprit, voir la page « Sac : l'icône de l'Esprit »."),
    "victoire": ("B", "Choisi le 16/12 : B, une fiche par personnage, avec le butin dessous."),
    "objets_combat2": ("A", "Choisi le 16/12 : A, potions seulement. C'est dans le jeu."),
    "onglet_heros": ("AB", "Choisi le 16/12 : la B, avec les grandes cases de la A, 5 par ligne (5 x 2 au début du jeu, puis défilement et tri). L'accès rapide est marqué dans la case de l'objet."),
    "esprit_icone": ("A", "Choisi le 16/12 : A, la personne qui médite. L'Armure est retirée : il reste Force, Défense et Esprit."),
    "plus_tard": ("A", "Choisi le 14/12 : A, l'ambiance dehors d'abord (vent, sol mouillé et traces de pas, saisons)."),
}

# Les maquettes que Claude prépare : montrées sur l'accueil quand il n'y a rien à choisir. À vider quand elles sont publiées.
EN_PREPARATION = []


# Les pages rangées par thème (14/12 : « le site des choix doit être mieux organisé »). Une page oubliée ici va dans « Autres ».
THEMES = [
    ("🌐 Les sites", ("bacs_a_sable", "route_histoire", "qui_fait_modes", "qui_fait_quoi", "regles_jeu", "atelier_qualite", "atelier", "route_v3", "route_v2", "route")),
    ("⚔️ Combat et ennemis", ("monstres_route", "monstres_pierrelune", "monstres_lisiere", "monstres_hautegarde", "monstres_gorn_breche", "monstres_crypte", "boss_ch1_b", "boss_ch1_a", "armes_ch1", "objets_combat2", "objets_combat", "victoire", "combat_v4", "combat_v3", "combat_v2", "ennemis", "combat_ecran", "combat_fond", "combat")),
    ("🎒 Menus et écrans", ("menu_paysages", "menu_lancement", "element_heros", "premier_lancement", "ecran_contrats_guilde", "ecran_carte_breches", "zoom_camera", "objets_ch1", "insigne_v2", "insigne_maitrise", "onglet_heros", "esprit_icone", "sac_icones2", "menu_heros", "menu_equipe", "menus_style3", "sac_icones", "sac_force", "menus_style2", "sac_v2", "menus_style", "journal_vide", "menus", "equipe", "journal", "objets", "parties", "carte", "interface", "taches")),
    ("🏘️ Monde et villages", ("vieille_route", "terres_basses", "route_pierrelune", "relais_vieux_pont", "puits_aux_rats", "pierrelune_plan", "petits_lieux", "minijeu_tir_cibles", "minijeu_sept_couronnes", "minijeu_peche_pont", "minijeu_fourneaux_taro", "minijeu_course_ruelles", "minijeu_caisses_runes", "mine_chantante", "interieur_forge_ulric", "interieur_basilique_auberges", "hautegarde_plans", "hautegarde_guilde", "forets_exemples", "foret_calme", "crypte_racines", "carte_ch1", "carriere_breche", "camp_gorn", "breche_rouge", "forets_denses", "minijeu_pousser", "tas_caisses", "valcreux_plan", "ponts", "place_village", "villages", "dormir")),
    ("🎭 Personnages et histoire", ("scene_kael", "points_compagnons", "scene_eveil_sept", "scene_dilemme_vaelor", "scene_breche_gojo", "scene_adieux_aldren", "persos_valcreux", "persos_route", "persos_rivaux", "persos_principaux", "persos_pierrelune", "persos_mechants", "persos_hautegarde", "heros_assis", "compagnon_lieu", "nains", "ouverture", "compagnon", "personnages", "icones_jeu")),
    ("🔊 Sons et idées pour plus tard", ("son_ennemis", "son_approche", "sons_pnj", "sons_fatigue", "plus_tard")),
]


# [(thème, [pages])] : les pages à choisir d'abord dans chaque thème.
def par_theme(liste: list) -> list:
    reste = {p["id"]: p for p in liste}
    groupes = [(nom, [reste.pop(i) for i in ids if i in reste]) for nom, ids in THEMES]
    if reste:
        groupes.append(("Autres", list(reste.values())))
    return [(n, sorted(l, key=lambda p: not p.get("choisir"))) for n, l in groupes if l]


# Les onglets du site, avec les choix du 10/12 rangés : la page passe de « À choisir » à « Déjà choisi ».
def pages() -> list:
    import choix_maquettes_1412                                          # Les maquettes du 14/12 (combat, sac, menus, ennemis, village, dormir).
    import choix_maquettes_1412b                                         # La 2e série du 14/12 (combat, points de force, menus, plan du village, ponts).
    import choix_maquettes_1512                                          # La 3e série, 15/12 (combat, fenêtre du Système, icônes du sac).
    import choix_route_1412                                              # La route du jeu (14/12, 3 maquettes à essayer).
    import choix_atelier_1612                                            # L'atelier du jeu (16/12, 3 maquettes à essayer).
    import choix_victoire_1612                                           # La fenêtre de victoire (16/12, 3 maquettes).
    import choix_menus_1612                                              # Les onglets Héros et Équipe du grand menu (16/12).
    import choix_menus_1612b                                             # L'onglet Héros réuni, l'Esprit, les objets en combat (16/12, soir).
    import choix_compagnon_lieu_1712                                       # Où un compagnon t'attend (17/12, A/B/C).
    import choix_points_compagnons_2212                                    # Points des compagnons (22/12, A/B/C).
    import choix_menu_lancement_2312                                       # Le menu de lancement « Paysage vivant » (23/12, A/B/C).
    import choix_menu_premier_2312                                         # Le menu du tout premier lancement et planche lieux (23/12).
    import choix_element_heros_2212                                        # L'élément dans l'onglet Héros (22/12, A/B/C).
    import choix_forets_1812                                       # Page de Gemini (18/12).
    import choix_son_ennemis_1812                                       # Page de Gemini (18/12).
    import choix_premier_lancement_1812                                       # Page de Gemini (18/12).
    import choix_valcreux_dense_2212                                          # Maquettes Valcreux plus dense et marché (22/12).
    import choix_hautegarde_plans_1812                                       # Page de Gemini (18/12).
    import choix_hautegarde_guilde_1812                                       # Page de Gemini (18/12).
    import choix_pierrelune_plan_1812                                       # Page de Gemini (18/12).
    import choix_relais_vieux_pont_1812                                       # Page de Gemini (18/12).
    import choix_foret_calme_1812                                       # Page de Gemini (18/12).
    import choix_terres_basses_1812                                       # Page de Gemini (18/12).
    import choix_carte_ch1_1812                                       # Page de Gemini (18/12).
    import choix_crypte_racines_1812                                       # Page de Gemini (18/12).
    import choix_puits_aux_rats_1812                                       # Page de Gemini (18/12).
    import choix_route_pierrelune_1812                                       # Page de Gemini (18/12).
    import choix_vieille_route_1812                                       # Page de Gemini (18/12).
    import choix_breche_rouge_1812                                       # Page de Gemini (18/12).
    import choix_camp_gorn_1812                                       # Page de Gemini (18/12).
    import choix_carriere_breche_1812                                       # Page de Gemini (18/12).
    import choix_mine_chantante_1812                                       # Page de Gemini (18/12).
    import choix_persos_hautegarde_1812                                       # Page de Gemini (18/12).
    import choix_persos_mechants_1812                                       # Page de Gemini (18/12).
    import choix_persos_principaux_1812                                       # Page de Gemini (18/12).
    import choix_persos_rivaux_1812                                       # Page de Gemini (18/12).
    import choix_persos_route_1812                                       # Page de Gemini (18/12).
    import choix_persos_valcreux_1812                                       # Page de Gemini (18/12).
    import choix_petits_lieux_1812                                       # Page de Gemini (18/12).
    import choix_persos_pierrelune_1812                                       # Page de Gemini (18/12).
    import choix_monstres_crypte_1812                                       # Page de Gemini (18/12).
    import choix_monstres_hautegarde_1812                                       # Page de Gemini (18/12).
    import choix_monstres_lisiere_1812                                       # Page de Gemini (18/12).
    import choix_monstres_pierrelune_1812                                       # Page de Gemini (18/12).
    import choix_monstres_route_1812                                       # Page de Gemini (18/12).
    import choix_armes_ch1_1812                                       # Page de Gemini (18/12).
    import choix_boss_ch1_a_1812                                       # Page de Gemini (18/12).
    import choix_boss_ch1_b_1812                                       # Page de Gemini (18/12).
    import choix_ecran_carte_breches_1812                                       # Page de Gemini (18/12).
    import choix_ecran_contrats_guilde_1812                                       # Page de Gemini (18/12).
    import choix_interieur_basilique_auberges_1812                                       # Page de Gemini (18/12).
    import choix_interieur_forge_ulric_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_caisses_runes_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_course_ruelles_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_fourneaux_taro_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_peche_pont_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_sept_couronnes_1812                                       # Page de Gemini (18/12).
    import choix_minijeu_tir_cibles_1812                                       # Page de Gemini (18/12).
    import choix_monstres_gorn_breche_1812                                       # Page de Gemini (18/12).
    import choix_scene_basilique_seraphin_1812                                       # Page de Gemini (18/12).
    import choix_scene_adieux_aldren_1812                                       # Page de Gemini (18/12).
    import choix_scene_breche_gojo_1812                                       # Page de Gemini (18/12).
    import choix_scene_dilemme_vaelor_1812                                       # Page de Gemini (18/12).
    import choix_scene_eveil_sept_1812                                       # Page de Gemini (18/12).
    import choix_assis_1712                                       # Le héros s'assoit (17/12, Gemini).
    import choix_forets_1712                                       # Forêts denses du ch1 (17/12, Gemini).
    import choix_minijeu_pousser_1712                                       # Mini-jeu pousser (17/12, Gemini).
    import choix_zoom_1712                                       # Zoom de la caméra (17/12, Gemini).
    import choix_objets_ch1_1712                                       # Armes et objets du ch1 (17/12, Gemini).
    import choix_son_approche_1712                                       # Son à l'approche d'un PNJ (17/12, Gemini).
    import choix_bacs_1712                                                 # Ranger les bacs à sable (17/12, étape 3).
    import choix_histoire_1712                                             # La page « La route de l'histoire » (17/12, A/B/C).
    import choix_quifait_modes_2212                                      # La page « Qui fait quoi par mode » (22/12, A/B/C).
    import choix_quifaitquoi_1712                                            # La page « Qui fait quoi » (17/12, A/B/C).
    import choix_regles_1712                                               # Les règles du jeu dans l'atelier (17/12, A/B/C).
    import choix_nains_1712                                                # À quoi ressemblent les Nains (17/12, A/B/C).
    import choix_atelier_1712                                            # L'atelier : qualité et remarques (17/12, A/B/C).
    import choix_insigne_1612                                            # L'insigne de maîtrise d'une arme (16/12, A/B/C).
    import choix_scene_kael_2312                                           # Découpage de la trahison de Kael (23/12, A/B/C).
    liste = choix_scene_kael_2312.pages() + choix_menu_premier_2312.pages() + choix_menu_lancement_2312.pages() + choix_element_heros_2212.pages() + choix_points_compagnons_2212.pages() + choix_valcreux_dense_2212.pages() + choix_scene_eveil_sept_1812.pages() + choix_scene_dilemme_vaelor_1812.pages() + choix_scene_breche_gojo_1812.pages() + choix_scene_adieux_aldren_1812.pages() + choix_scene_basilique_seraphin_1812.pages() + choix_monstres_gorn_breche_1812.pages() + choix_minijeu_tir_cibles_1812.pages() + choix_minijeu_sept_couronnes_1812.pages() + choix_minijeu_peche_pont_1812.pages() + choix_minijeu_fourneaux_taro_1812.pages() + choix_minijeu_course_ruelles_1812.pages() + choix_minijeu_caisses_runes_1812.pages() + choix_interieur_forge_ulric_1812.pages() + choix_interieur_basilique_auberges_1812.pages() + choix_ecran_contrats_guilde_1812.pages() + choix_ecran_carte_breches_1812.pages() + choix_boss_ch1_b_1812.pages() + choix_boss_ch1_a_1812.pages() + choix_armes_ch1_1812.pages() + choix_breche_rouge_1812.pages() + choix_camp_gorn_1812.pages() + choix_carriere_breche_1812.pages() + choix_carte_ch1_1812.pages() + choix_crypte_racines_1812.pages() + choix_foret_calme_1812.pages() + choix_hautegarde_guilde_1812.pages() + choix_hautegarde_plans_1812.pages() + choix_mine_chantante_1812.pages() + choix_monstres_crypte_1812.pages() + choix_monstres_hautegarde_1812.pages() + choix_monstres_lisiere_1812.pages() + choix_monstres_route_1812.pages() + choix_persos_hautegarde_1812.pages() + choix_persos_mechants_1812.pages() + choix_persos_pierrelune_1812.pages() + choix_persos_principaux_1812.pages() + choix_persos_rivaux_1812.pages() + choix_persos_route_1812.pages() + choix_persos_valcreux_1812.pages() + choix_petits_lieux_1812.pages() + choix_pierrelune_plan_1812.pages() + choix_premier_lancement_1812.pages() + choix_puits_aux_rats_1812.pages() + choix_relais_vieux_pont_1812.pages() + choix_route_pierrelune_1812.pages() + choix_son_ennemis_1812.pages() + choix_terres_basses_1812.pages() + choix_vieille_route_1812.pages() + choix_forets_1812.pages() + choix_assis_1712.pages() + choix_forets_1712.pages() + choix_minijeu_pousser_1712.pages() + choix_zoom_1712.pages() + choix_objets_ch1_1712.pages() + choix_son_approche_1712.pages() + choix_bacs_1712.pages() + choix_compagnon_lieu_1712.pages() + choix_histoire_1712.pages() + choix_quifait_modes_2212.pages() + choix_quifaitquoi_1712.pages() + choix_nains_1712.pages() + choix_regles_1712.pages() + choix_atelier_1712.pages() + choix_insigne_1612.pages() + choix_menus_1612b.pages() + choix_atelier_1612.pages() + choix_victoire_1612.pages() + choix_menus_1612.pages() + choix_route_1412.pages() + choix_maquettes_1512.pages() + choix_maquettes_1412b.pages() + choix_maquettes_1412.pages() + _pages_brut()
    for p in liste:
        if p["id"] in CHOISIS_10_12 and p.get("choisir"):
            lettres, phrase = CHOISIS_10_12[p["id"]]
            for x in p["choisir"]:                                       # Chaque proposition : choisie ou non retenue.
                x["etat"] = "choisi" if x["lettre"] in lettres else "non"
            p["intro"] = phrase                                          # La décision remplace l'ancien texte (« Voici 3 façons... »).
            p["faits"] = p.pop("choisir")                                # Plus rien à choisir sur cette page.
    return liste


# Les onglets du site. « choisir » = propositions en attente ; « faits » = déjà décidé ; « bientot » = prochains choix.
def _pages_brut() -> list:
    return [
        {"id": "combat", "nom": "Combat", "titre": "L'écran de combat : décors et placements",
         "intro": "Décidé le 10/12 : seulement le face à face (fini le combat façon Pokémon : le héros ne peut pas regarder les ennemis, et ce n'est pas bon en groupe), avec un fond qui correspond le mieux possible à la zone (voir la page « Combat : fond ») ; les autres choix du tour par tour restent. Menu d'attaque choisi : la croix, avec ZQSD. Tout le monde a une barre de vie, en combat comme dehors.",
         "faits": [
             proposition("✓", "Crypte, face à face", "Choisi le 10/12 : les deux camps à la même hauteur, face à face.", captures("crypte_face.png", dossier="combats"), "choisi"),
             proposition("✓", "Forêt, face à face en groupe", "Gardé le 10/12 : à plusieurs, deux colonnes face à face ; le décor de forêt.", captures("foret_groupe.png", dossier="combats"), "choisi"),
             proposition("✗", "Prairie, façon Pokémon", "Non retenu le 10/12 : fini le combat façon Pokémon (le décor des champs reste utile).", captures("prairie_pokemon.png", dossier="combats"), "non"),
             proposition("✗", "Marais, façon Pokémon", "Non retenu le 10/12 : fini le combat façon Pokémon (le décor du marais reste utile).", captures("marais_pokemon.png", dossier="combats"), "non"),
             proposition("✓", "Menu : la croix (B), 1. les types d'attaques", "Choisi le 08/12 : le dessin B (comme Sea of Stars). ZQSD choisit un TYPE d'attaque (Arme, Sorts, Spéciale, Défense ; il y en aura d'autres), E l'ouvre. Tab = Objets, Échap = Fuir.", maquette_combat_types(), "choisi"),
             proposition("✓", "Menu : la croix (B), 2. les attaques du type", "Après E sur « Arme » : ses attaques dans la même croix, avec la bulle de détails. E attaque, A revient aux types.", maquette_combat_attaques(), "choisi"),
             proposition("✗", "Placement : le mélange (ancien)", "Choisi le 08/12, remplacé le 10/12 par « face à face seulement ».", maquette_combat_c(), "non"),
             proposition("✗", "Pokémon classique, attaques en grand", "Non retenu le 08/12 : la croix (B) a été préférée.", maquette_pokemon_grand(), "non"),
             proposition("✗", "Pokémon récent, attaques à droite", "Non retenu le 08/12 : la croix (B) a été préférée.", maquette_pokemon_droite(), "non"),
             proposition("✗", "Les cartes d'attaque", "Non retenu le 08/12 : tu préfères le style Pokémon.", maquette_menu_cartes(), "non"),
             proposition("✗", "La barre d'actions", "Non retenu le 08/12 : tu préfères le style Pokémon.", maquette_menu_icones(), "non"),
             proposition("✗", "La roue autour du héros", "Non retenu le 08/12 : pas autour du héros.", maquette_menu_roue(), "non"),
             proposition("✗", "La liste à côté du héros", "Non retenu le 08/12 : menu déroulant, pas intéressant.", maquette_menu_liste(), "non"),
             proposition("✗", "Ancien menu en bas", "Non retenu : le grand panneau en bas de l'écran.", maquette_combat_a(), "non"),
         ]},
        {"id": "combat_fond", "nom": "Combat : fond", "titre": "Le fond du combat face à face, selon la zone",
         "intro": "Suite de ton choix du 10/12 (face à face seulement, avec un fond qui correspond le mieux possible à la zone) : trois façons de faire ce fond. Mélange possible (ex. C dehors, A dans les grottes et cryptes).",
         "choisir": [
             proposition("A", "Un fond dessiné par type de lieu", "Ce que tu vois : un décor à part, dessiné pour chaque type de lieu (forêt, prairie, marais, crypte, grotte, village). Les 4 premiers existent déjà (vraies captures). Comme Final Fantasy VI et Dragon Quest. + Très lisible, déjà commencé. − Le même fond pour toutes les forêts.", maquette_combat_fond("A")),
             proposition("B", "Sur place : la vraie carte", "Ce que tu vois : le combat se passe là où tu es ; la carte reste derrière, à peine assombrie. Comme Chrono Trigger et Sea of Stars. + Le fond est toujours exactement le lieu. − Arbres, maisons ou PNJ peuvent gêner la lecture.", maquette_combat_fond("B")),
             proposition("C", "Le lieu flouté + un sol net", "Ce que tu vois : la vraie carte de l'endroit, floutée au fond ; devant, une bande de sol nette où se tiennent les combattants. Proche d'Octopath Traveler. + Le vrai lieu ET une lecture claire. − Un peu plus de travail (flou, sol selon la zone).", maquette_combat_fond("C")),
         ]},
        {"id": "combat_ecran", "nom": "Combat : écran", "titre": "L'écran de combat : où mettre la vie, le losange, les détails et les tours",
         "intro": "Ton rapport du 10/12 (#9) : le losange ZQSD (Sorts, Spéciale, Défense, Arme) est bien, mais il cache le nom du loup, le cadre « Défense » cache la moitié de l'écran, tout est trop gros, et « Tours » et « Que doit faire Héros ? » prennent le haut. Déjà décidé : face à face, héros à gauche, ennemis à droite. Trois façons de ranger l'écran, à la vraie taille du jeu (640 x 360), avec les vraies images et la police du jeu. Dans les trois : rien ne cache jamais les combattants. Mélange possible (ex. le losange de A avec les tours de C).",
         "choisir": [
             proposition("A", "Tout près du héros", "Ce que tu vois : un petit losange flotte au-dessus de la tête du héros ; à côté, une bulle d'UNE ligne dit ce que fait l'attaque. Les PV et PM sont deux barres fines sous ses pieds ; le nom et la vie du loup sous ses pattes. L'ordre des tours : de petites têtes en haut à gauche. Comme Mario & Luigi (les blocs au-dessus du personnage) et Sea of Stars. Animations : le losange tourne quand on change d'attaque ; le héros fait un pas vers le loup, frappe et revient ; touché, il clignote en blanc et recule, le chiffre des dégâts saute au-dessus. + Les yeux restent sur le héros, tout est petit. − Avec 3 héros, il faudra bien placer le losange (au-dessus de celui qui joue).", maquette_ecran_combat("A")),
             proposition("B", "Un bandeau fin en bas", "Ce que tu vois : un bandeau sombre en bas de l'écran ; à gauche le losange (petit), au milieu le nom de l'attaque et une ligne d'explication, à droite les PV et PM du héros. Le haut de l'écran est libre ; les têtes de l'ordre des tours sont en haut à gauche. Comme Octopath Traveler (les tours en haut) et Final Fantasy VI (le bandeau en bas). Animations : le héros avance d'un pas, un éclair d'arme ou de sort passe sur le loup ; le loup touché clignote et tremble ; les têtes des tours glissent d'une case. + Très clair, tout est toujours au même endroit, facile avec 3 héros (une ligne chacun). − Le bandeau prend le bas de l'écran.", maquette_ecran_combat("B")),
             proposition("C", "Tout dans les coins", "Ce que tu vois : la fiche du héros en haut à gauche, celle du loup en haut à droite, l'ordre des tours en haut au milieu, le losange dans le coin en bas à gauche avec la bulle du détail à côté. Le milieu de l'écran ne contient que les combattants. Comme Dragon Quest XI (les fiches en haut) et Chrono Trigger (le combat au milieu, libre). Animations : le héros court jusqu'au loup, frappe et revient en sautant ; touché : petite secousse de l'écran et chiffre des dégâts ; le losange s'efface pendant l'attaque. + Le plus de place pour les combattants et les animations. − L'œil va d'un coin à l'autre.", maquette_ecran_combat("C")),
         ]},
        {"id": "compagnon", "nom": "Lysa te suit", "titre": "Comment Lysa (la compagne) te suit dehors",
         "intro": "Ta note du 08/12 : Lysa ne suit pas de façon naturelle. Trois façons prises dans de vrais jeux. Fond : la vraie Lisière, vue de haut (le héros monte vers le nord) ; les étiquettes expliquent.",
         "choisir": [
             proposition("A", "Pas à pas, sur ta trace", "Ce que tu vois : Lysa repasse exactement par tes cases, une case derrière toi ; tu t'arrêtes, elle s'arrête. Comme Chrono Trigger, EarthBound et le Pokémon qui suit dans Pokémon Or HeartGold. + Jamais perdue ni coincée, très lisible. − Un peu « petit train », raide.", maquette_compagnon("A")),
             proposition("B", "Libre, à quelques pas", "Ce que tu vois : elle reste à 2 ou 3 cases de toi, prend son propre chemin, coupe les virages, accélère si elle est loin. Comme Secret of Mana. + Naturel, vivant. − Elle peut se coincer derrière un arbre (elle te rejoint alors hors de l'écran).", maquette_compagnon("B")),
             proposition("C", "Sur ta trace, et vivante à l'arrêt", "Ce que tu vois : en marchant, comme A ; à l'arrêt, elle vient à côté de toi, regarde autour, réagit à ce qui est près (fleur, animal : petite bulle), s'assoit après un long moment. Comme Pokémon HeartGold (le Pokémon qui regarde autour) et Mother 3. + Lisible ET naturel. − Quelques petites animations en plus.", maquette_compagnon("C")),
         ]},
        {"id": "interface", "nom": "Interface", "titre": "Ce qui reste à l'écran dehors (vie, endurance, pièces, heure)",
         "intro": "Déjà décidé : la barre de vie rouge (avec les chiffres) remplace les cœurs, la barre rapide (1 à 4) est en bas au centre. Reste à placer le reste : endurance, pièces, heure et météo. Fond : vraie capture de Valcreux.",
         "choisir": [
             proposition("A", "Tout en haut à gauche", "Ce que tu vois : un seul bloc en haut à gauche : la vie, l'endurance juste dessous (fine barre verte), les pièces, l'heure et la météo. Comme Zelda : A Link to the Past. + Tout au même endroit. − Le coin est chargé.", maquette_interface("A")),
             proposition("B", "Chaque chose dans son coin", "Ce que tu vois : la vie en haut à gauche ; un cadre en haut à droite avec le jour, l'heure, la météo et les pièces ; l'endurance en petit rond près du héros, seulement quand tu cours. Comme Stardew Valley. + Clair, chaque chose a sa place. − L'œil va d'un coin à l'autre.", maquette_interface("B")),
             proposition("C", "Discret : seulement quand c'est utile", "Ce que tu vois : un écran presque vide ; la vie apparaît quand tu es blessé, les pièces quand tu en gagnes, l'endurance en rond quand tu cours ; une touche montre tout. Comme Zelda Breath of the Wild et Hollow Knight. + Le plus beau, on voit le monde. − Il faut s'habituer.", maquette_interface("C")),
         ]},
        {"id": "taches", "nom": "Volet des tâches", "titre": "Le volet des tâches (ce que tu dois faire maintenant)",
         "intro": "La bible (prologue, étape 1) : « dès la première fleur cueillie, le volet discret des tâches s'affiche sur le bord gauche de l'écran ». Trois façons de le montrer. Fond : vraie capture de la forêt calme.",
         "choisir": [
             proposition("A", "Un petit cadre, toujours là", "Ce que tu vois : sous la vie, un petit cadre avec la quête suivie et ses étapes (3 / 5). Comme Skyrim et beaucoup de RPG récents. + On sait toujours quoi faire. − Prend un peu de place à l'écran.", maquette_taches("A")),
             proposition("B", "Un bandeau qui se replie", "Ce que tu vois : quand une tâche change, un bandeau s'affiche au milieu en haut, puis se replie en un petit onglet au bord gauche (J pour le rouvrir). Comme Zelda Breath of the Wild. + Bien visible au bon moment, puis discret. − Il faut rouvrir pour relire.", maquette_taches("B")),
             proposition("C", "Une seule ligne, sans cadre", "Ce que tu vois : juste une ligne sous la vie : « ◆ Cueillir des simples 3 / 5 ». Comme Pokémon Légendes Arceus. + Très discret et clair. − Une seule étape à la fois.", maquette_taches("C")),
         ]},
        {"id": "menus", "nom": "Menus", "titre": "Les menus du héros",
         "intro": "NOUVEAU (vraie capture, Sac de la proposition C) : le héros et ses 8 emplacements (Tête, Corps, Jambes, Pieds, Arme, Main gauche, Bague, Collier), les bonus en vert ; Espace ou clic droit = équiper / retirer. Tab ouvre le grand menu, T montre la barre rapide. 1re étape FAITE (vraies captures ci-dessous) : Tab ouvre le Sac, puis Tab passe à Héros, Journal, et revient au Sac ; I, C, J ouvrent directement leur onglet ; on peut cliquer sur les onglets. Ensuite : le héros et ses 8 emplacements dans l'onglet Héros, et la bulle.",
         "faits": [
             proposition("✓", "Style des onglets : A, tout en sombre", "Choisi le 08/12 sur le site : les trois onglets prendront le style du sac (fond sombre, bord doré). Ci-dessous le Sac tel qu'il est (avec le héros et ses 8 emplacements).", captures("grand_menu_0_sac.png"), "choisi"),
             proposition("✗", "Tout en parchemin", "Non retenu le 08/12.", captures("grand_menu_1_heros.png"), "non"),
             proposition("✓", "Grand menu (Tab) : la bulle", "Choisi le 08/12. Le héros au milieu avec son équipement ; la description de l'objet choisi s'ouvre dans une bulle à côté de lui, comme dans Minecraft. Le sac a toute la hauteur pour grandir.", maquette_menu_bulle(), "choisi"),
             proposition("✓", "Barre rapide (T)", "Choisi le 08/12. 4 cases que tu remplis toi-même, touches 1 à 4, en bas au centre.", maquette_barre(), "choisi"),
             proposition("✗", "Description sous le héros", "Non retenu : la description restait fixe sous le héros.", maquette_menu_sous_heros(), "non"),
         ]},
        {"id": "equipe", "nom": "Menu : Équipe", "titre": "Les compagnons dans le grand menu (Tab)",
         "intro": "Prévu : un onglet « Équipe » (à confirmer) pour voir tes compagnons, leur vie, leur lien avec toi, les 1 ou 2 objets qu'ils gardent, et choisir le chef d'équipe (★). Sprites : les vrais Lysa et Sept du jeu.",
         "choisir": [
             proposition("A", "Trois cartes côte à côte", "Ce que tu vois : un onglet Équipe avec une carte par membre (sprite, niveau, vie, lien, objets gardés). Comme Chrono Trigger et Sea of Stars. + Toute l'équipe d'un coup d'œil. − Peu de place pour les détails.", maquette_equipe("A")),
             proposition("B", "Une liste et une fiche", "Ce que tu vois : la liste de l'équipe à gauche ; à droite, la fiche du membre choisi (stats, attaques, objets gardés, lien, « chef d'équipe »). Comme l'écran Équipe de Pokémon. + Tous les détails. − Un membre à la fois pour les détails.", maquette_equipe("B")),
             proposition("C", "Pas d'onglet : ◀ ▶ dans l'onglet Héros", "Ce que tu vois : l'onglet Héros montre un membre à la fois, avec ses 8 emplacements ; ◀ ▶ passent au membre suivant. Comme Dragon Quest XI. + On équipe chacun comme le héros, pas d'onglet en plus. − On ne voit pas toute l'équipe d'un coup.", maquette_equipe("C")),
         ]},
        {"id": "journal", "nom": "Journal", "titre": "Le journal de quêtes (« 12 / 40 »)",
         "intro": "Le journal existe déjà (vrai cadre sombre, en cours / terminées / liens). Il va se remplir : beaucoup de petites quêtes au chapitre 1. Trois façons de les ranger. Visages : les vrais PNJ du jeu.",
         "choisir": [
             proposition("A", "Une liste et le détail", "Ce que tu vois : les quêtes en liste à gauche ; à droite, le détail : qui la donne, où, les étapes cochées, la récompense. Comme Zelda Breath of the Wild et Skyrim. + Simple et clair. − Longue liste quand il y a 40 quêtes.", maquette_journal("A")),
             proposition("B", "Rangé par lieu", "Ce que tu vois : les quêtes rangées par lieu (Valcreux, Champs, Lisière…), avec un compteur par lieu (« 3 / 9 ») ; les lieux pas encore visités en « ? ». Comme Pokémon Légendes Arceus. + On voit où il reste des choses à faire. − Un clic de plus.", maquette_journal("B")),
             proposition("C", "Des affiches épinglées", "Ce que tu vois : chaque quête est une petite affiche avec le visage du PNJ, comme sur un tableau de quêtes. Comme Monster Hunter (et la Guilde de l'histoire). + Joli, va bien avec la Guilde. − Moins de quêtes visibles ; change un peu du style sombre choisi.", maquette_journal("C")),
         ]},
        {"id": "objets", "nom": "Objets", "titre": "Les objets : la couleur des raretés",
         "intro": "Les 4 raretés de la v1 : Commune (gris), Atypique (vert), Rare (bleu), Épique (violet). Comment les montrer dans le sac ? Icônes : les vraies icônes du jeu. Après : les icônes des vêtements et armures.",
         "choisir": [
             proposition("A", "Le bord de la case en couleur", "Ce que tu vois : la case de l'objet a un bord de la couleur de sa rareté. Comme Diablo. + Très lisible d'un coup d'œil. − Le bord doré de la case choisie se voit moins.", maquette_raretes("A")),
             proposition("B", "Le fond de la case teinté", "Ce que tu vois : un halo de la couleur de la rareté derrière l'icône. Comme Genshin Impact. + Les objets rares « brillent ». − Plus chargé.", maquette_raretes("B")),
             proposition("C", "Un petit losange et le nom en couleur", "Ce que tu vois : la case reste sombre, un petit losange de couleur dans le coin ; le nom de l'objet est en couleur dans la bulle. Comme Minecraft et World of Warcraft. + Le plus sobre. − Moins visible dans un sac plein.", maquette_raretes("C")),
         ]},
        {"id": "parties", "nom": "Parties", "titre": "L'écran des parties (plusieurs sauvegardes)",
         "intro": "Prévu pour la v0.4 : plusieurs sauvegardes dans le menu principal. Images : les vraies captures des lieux.",
         "choisir": [
             proposition("A", "3 emplacements", "Ce que tu vois : 3 places fixes : le héros, le lieu, le chapitre, le temps de jeu ; une place vide = « Nouvelle partie ». Comme Zelda : A Link to the Past. + Simple. − 3 parties au plus.", maquette_parties("A")),
             proposition("B", "Une liste avec l'image du lieu", "Ce que tu vois : autant de parties que tu veux, chacune avec une petite image de l'endroit où tu as sauvé et la date. Comme Stardew Valley. + On reconnaît tout de suite sa partie. − Une liste qui peut devenir longue.", maquette_parties("B")),
             proposition("C", "De grandes cartes avec l'équipe", "Ce que tu vois : une grande carte par partie : le lieu en fond, ton équipe devant (héros, Sept…), jour ou nuit. Comme Sea of Stars. + Très beau, vivant. − Peu de parties visibles à la fois.", maquette_parties("C")),
         ]},
        {"id": "carte", "nom": "Carte", "titre": "La carte du monde (reçue à la Guilde)",
         "intro": "La bible : la carte ne montre que les lieux déjà visités (pas de flèche magique : on s'oriente avec les panneaux). Trois styles. B et C utilisent les vrais plans de la Lisière, Valcreux et des Champs.",
         "choisir": [
             proposition("A", "Parchemin dessiné à la main", "Ce que tu vois : une carte dessinée (rivière, routes, maisons, arbres), qui se complète quand tu découvres un lieu. Comme Zelda : A Link to the Past. + Très « aventure ». − Moins précise.", maquette_carte("A")),
             proposition("B", "Les vrais lieux, brouillard sur l'inconnu", "Ce que tu vois : les vrais lieux vus de haut ; ce que tu n'as pas visité reste dans le noir. Comme Hollow Knight et GTA. + Précise, on retrouve chaque maison. − Moins médiéval.", maquette_carte("B")),
             proposition("C", "Les vrais lieux, couleur parchemin", "Ce que tu vois : les vrais plans, teintés comme un vieux parchemin, avec les noms écrits à la plume. Proche de la carte de Stardew Valley. + Précise ET dans le style. − Moins de détails dessinés à la main.", maquette_carte("C")),
         ]},
        {"id": "ouverture", "nom": "Ouverture", "titre": "L'ouverture du jeu (prologue, étape 1)",
         "intro": "Prévu pour la v0.2 : l'ouverture animée. La bible : tout commence dans la forêt calme de Valcreux, à l'aube ; le héros cueille des simples pour Maître Aldren. Trois façons d'entrer dans le jeu (images : la vraie forêt, teintée d'aube).",
         "choisir": [
             proposition("A", "Quelques phrases, puis l'aube", "Ce que tu vois : un fond noir avec 2 ou 3 phrases, un fondu vers la forêt, et tu joues. Comme Zelda : A Link to the Past. + Pose l'ambiance. − Un peu de lecture avant de jouer.", maquette_ouverture("A")),
             proposition("B", "Le titre, puis la caméra descend", "Ce que tu vois : le titre « Odyssey » sur le ciel de l'aube, puis la caméra descend à travers les arbres jusqu'au héros. Comme Sea of Stars. + Beau, cinéma. − Quelques secondes sans jouer.", maquette_ouverture("B")),
             proposition("C", "On joue tout de suite", "Ce que tu vois : tu joues dès la 1re seconde ; le titre n'apparaît qu'en sortant du bois, au-dessus de Valcreux. Comme Zelda Breath of the Wild. + On entre dans le jeu sans attendre, le titre devient un moment fort. − Moins d'explication au début.", maquette_ouverture("C")),
         ]},
        {"id": "villages", "nom": "Villages", "titre": "Les lieux du chapitre 1 : forêts denses",
         "intro": "Validé le 08/12 : les 3 forêts ci-dessous pourront servir dans différents lieux du CH1. D'après la bible (scènes vivantes, jamais désertes) : voici 3 zones boisées du CH1 avec leurs vrais objets LPC. Légende : CH1 = Chapitre 1, H1 = référence de l'histoire dans la bible.",
         "faits": [
             proposition("✓", "Validé le 08/12 · Forêt calme de Valcreux (CH1 · Prologue)", "H1 §5.1 : clairière boisée à l'aube, chênes serrés, plantes médicinales à cueillir, panneaux « Valcreux », Corin.", maquette_foret_ch1("foret_ch1_valcreux.png", "CH1 · Prologue | H1 §5.1 : Forêt calme de Valcreux", "Objets : chênes serrés, simples (herbes), buissons de baies, fleurs, souche, champignons, panneau."), "choisi"),
             proposition("✓", "Validé le 08/12 · Vieille Route & Bois des Murmures (CH1 · Acte I)", "H1 §5.1–5.2 : sapins et vieux chênes, pilier couvert de lierre près de la Crypte, barrage de Gorn et ses gobelins.", maquette_foret_ch1("foret_ch1_route.png", "CH1 · Acte I | H1 §5.1–5.2 : Vieille Route & Bois des Murmures", "Objets : sapins serrés, pilier lierre/brisé, rochers, poteau, tonneaux, caisse, feu."), "choisi"),
             proposition("✓", "Validé le 08/12 · Sous-bois de Pierrelune & Camp de Gorn (CH1 · Actes II–III)", "H1 §5.3–5.4 : arbres d'automne (fin d'été → automne), palissades pointues, caisses cerclées et matériel suspect.", maquette_foret_ch1("foret_ch1_pierrelune.png", "CH1 · Actes II–III | H1 §5.3–5.4 : Pierrelune & Camp de Gorn", "Objets : arbres dorés/roux, palissades, caisses cerclées, coffre, tas de bois, brasero, torche."), "choisi"),
         
             proposition("✓", "B : le Bois des Murmures, le modèle", "Choisi le 08/12 : « c'est ce genre de lieux qu'il faut réaliser, pas des zones désertes ». Les lieux du CH1 seront aussi pleins et serrés que celui-ci.", captures("foret_murmures.png", dossier="forets"), "choisi"),
             proposition("✗", "A : la Forêt calme, trop vide", "Pas retenue telle quelle : trop clairsemée.", captures("foret_calme.png", dossier="forets"), "non"),
             proposition("✗", "C : les Terres basses, trop vides", "Pas retenues telles quelles : trop désertes.", captures("foret_basses.png", dossier="forets"), "non"),
         ]},
        {"id": "personnages", "nom": "Personnages", "titre": "Les personnages",
         "intro": "Tout est choisi : les tenues (Jin A, Lysa C, Sept AB1) et le contraste (A, comme maintenant)",
         "faits": [
             proposition("✓", "Contraste : A, comme maintenant", "Choisi le 09/12 sur le site : on garde les couleurs LPC d'origine, pour tous les personnages.", maquette_perso_trio("A", FICHES_CONTRASTE, motif="contraste"), "choisi"),
             proposition("✓", "Jin : A", "Choisi le 08/12.", maquette_perso("jin", {"A": "Cheveux roux hérissés, foulard rouge, gros sac carré : le rival vif et franc."}), "choisi"),
             proposition("✓", "Sept : AB1", "Choisi le 08/12 sur le site : tête de A, tenue de B.", maquette_perso("sept", {"AB1": "Longs cheveux blancs, yeux dorés, robe blanche et verte."}), "choisi"),
             proposition("✓", "Lysa : C", "Choisi le 08/12 : elle garde sa capuche au chapitre 1.", maquette_perso("lysa", {"C": "Cheveux blonds, yeux violets, bustier lavande : douce et curieuse."}), "choisi"),
         ]},
        {"id": "sons_pnj", "nom": "Sons : PNJ", "titre": "Son à l'approche d'un PNJ (bulle « ! »)",
         "intro": "Choisi le 08/12 : B pour la bulle « ! », C (ou d'autres sons) pour les autres réactions des PNJ. Rapport du 08/12 : le « bong » actuel quand un villageois te remarque est à changer. Écoute chaque proposition (et compare avec le son actuel) puis choisis A, B, C ou « aucun son » en remarque.",
         "faits": [
             proposition("A", "« Plic » léger", "Court et doux, discret même quand on passe près de plusieurs villageois.", maquette_son_pnj("pnj_A_pluck.ogg", "A — Plic léger (pluck_001)", "Doux, court, sans résonance forte."), "non"),
             proposition("B", "Note claire de bulle", "Son vif et propre façon jeu de rôle quand la bulle « ! » apparaît.", maquette_son_pnj("pnj_B_select.ogg", "B — Note claire (select_004)", "Net et lisible, proche d'une bulle classique."), "choisi"),
             proposition("C", "Petit « tic » feutré", "Très court, presque comme un bruissement léger.", maquette_son_pnj("pnj_C_switch.ogg", "C — Petit tic feutré (switch_002)", "Très discret, ne coupe pas la musique."), "choisi"),
         ]},
        {"id": "sons_fatigue", "nom": "Sons : fatigue", "titre": "Son quand l'endurance est vide (goutte 💧)",
         "intro": "Choisi le 08/12 : C, aucun son (comme piste pour plus tard : dans Zelda Breath of the Wild, le héros halète et la jauge clignote en rouge). Rapport du 08/12 : « Le son quand le perso est fatigué de courir : à changer ou enlever ? ». Écoute A et B, ou choisis C pour garder uniquement la goutte 💧 sans bruit.",
         "faits": [
             proposition("A", "Souffle court", "Un léger souffle d'air quand la jauge tombe à zéro.", maquette_son_fatigue("fatigue_A_souffle.wav", "A — Souffle léger (35_Miss_Evade_02)", "Imite une petite expiration d'effort."), "non"),
             proposition("B", "Baisse douce", "Une note descendante très courte pour signaler la marche forcée.", maquette_son_fatigue("fatigue_B_baisse.ogg", "B — Baisse douce (drop_002)", "Signal discret de jauge vide."), "non"),
             proposition("C", "Aucun son (visuel seul)", "Pas de bruit : on voit seulement la goutte 💧, « Trop fatigué… » et le rond rouge.", maquette_son_fatigue("", "C — Aucun son", "Silencieux : laisse la musique et les bruits de pas tranquilles.", silencieux=True), "choisi"),
         ]},
        {"id": "icones_jeu", "nom": "Icônes : jeu", "titre": "Les bulles d'émotion au-dessus des personnages",
         "intro": "Choisi le 10/12 : A, le symbole en pixel art dans une petite bulle blanche (comme Pokémon et Stardew Valley), à la place des caractères et émojis actuels.",
         "faits": [
             proposition("✓", "Dans une bulle blanche", "Choisi le 10/12 : le symbole dans une petite bulle blanche avec sa pointe. Très lisible sur tous les décors.", maquette_bulles("A"), "choisi"),
             proposition("✗", "Symbole seul, cerné", "Non retenu le 10/12.", maquette_bulles("B"), "non"),
             proposition("✗", "Comme maintenant", "Non retenu le 10/12 : les émojis de Windows font trop « IA ».", maquette_bulles("C"), "non"),
         ]},
        {"id": "plus_tard", "nom": "Plus tard", "titre": "Plus tard : pistes de réalisme (à préparer sans urgence)",
         "intro": "Pour préparer la suite sans ralentir le chapitre 1 : vent, sol mouillé et traces, lumière des fenêtres, expressions des personnages, saisons, animations (s'asseoir, manger). Choisis par quoi préparer un petit essai en bac à sable plus tard.",
         "choisir": [
             proposition("A", "Ambiance dehors d'abord", "Préparer les essais de vent, sol mouillé + traces de pas et saisons (arbres LPC).", maquette_plus_tard_dehors()),
             proposition("B", "Personnages & intérieurs d'abord", "Préparer lumière des fenêtres, expressions en dialogue et animations s'asseoir / manger.", maquette_plus_tard_perso()),
             proposition("C", "Un mini-essai léger pour les 6", "Préparer un tout petit test simple de chaque idée dans le village d'essai, un à un après la v0.2.", maquette_plus_tard_six()),
         ]},
    ]


# ------------------------------------------------------------------ 5. LA PAGE

def e(t: str) -> str:
    return html.escape(t)


# Une proposition en grand : en-tête (lettre, titre, texte) puis la maquette sur toute la largeur.
def bloc_proposition(p: dict) -> str:
    classe = {"choisi": " choisi", "non": " non"}.get(p["etat"], "")
    pastille = {"choisi": "Choisi", "non": "Non retenu"}.get(p["etat"], "")
    pastille = f'<span class="pastille">{pastille}</span>' if pastille else ""
    # Même style que la page « Bugs et idées » (09/12) : une ligne (lettre, titre, état) ; la description et la maquette se déplient.
    return (f'<details class="prop{classe}"><summary><span class="lettre">{e(p["lettre"])}</span><span class="titre-prop">{e(p["titre"])}</span>'
            f'{pastille}</summary><div class="corps-prop"><p>{e(p["texte"])}</p>' + (p["maquette"] if p.get("libre") else f'<div class="cadre"><div class="echelle">{p["maquette"]}</div></div>') + '</div></details>')


# Le cadre où l'utilisateur répond sur le site : un bouton par option, une remarque, « Envoyer » (Claude lit la réponse ensuite).
def cadre_reponse(p: dict) -> str:
    options = [o for x in p["choisir"] for o in x["options"]] + ["Mélange / autre"]
    if p.get("multi"):                                                   # Mode à plusieurs choix possibles : chaque bouton a son groupe.
        boutons = "".join(f'<button type="button" class="opt" data-groupe="multi_{i}" data-v="{e(o)}">{e(o)}</button>' for i, o in enumerate(options))
        boutons += '<button type="button" class="opt opt-multi-val" data-groupe="choix" data-v="" hidden></button>'
        multi_attr = ' data-multi="1"'
    else:
        boutons = "".join(f'<button type="button" class="opt" data-v="{e(o)}">{e(o)}</button>' for o in options)
        multi_attr = ''
    return (f'<form class="reponse"{multi_attr} data-sujet="{e(p["id"])}"><h2>Ta réponse</h2>'
            f'<div class="opts" role="group" aria-label="Ton choix">{boutons}</div>'
            '<label>Ta remarque, ton mélange, ce qu\'il faut changer<textarea rows="3" placeholder="Ex. : B, mais avec la flèche de C"></textarea></label>'
            '<div class="bas"><button type="submit" class="envoyer">Envoyer à Claude</button><span class="etat" aria-live="polite"></span></div></form>')


# --- Réponses visibles, pastilles et priorité (10/12, demande d'Issouf) ---
# Ajouté à la fin de la page (après le script de choix_modele.html) : sous chaque « Ta réponse », ce que tu as envoyé
# et la réponse de Claude (champs « reponse » et « reponse_date », écrits par Claude quand il range le document),
# « ✓ Lu, rangé » s'il n'y en a pas, ou « ⏳ en attente ». Une réponse pas encore ouverte = une pastille sur la page,
# le point et le lien du menu (gardé dans ce navigateur : localStorage). Les boutons de priorité s'enregistrent tout de suite.
REPONSES_VISIBLES = """<style>
nav b.theme{grid-column:1/-1;color:var(--or2);font-size:18px;margin-top:6px}
.lignes-pages{display:flex!important;flex-direction:column;gap:8px}
.ligne-page{display:flex;gap:6px 16px;flex-wrap:wrap;align-items:baseline;padding:12px 16px;min-height:48px;border:2px solid var(--bord);border-radius:8px;color:var(--ink);text-decoration:none;margin-bottom:8px;font-size:19px}
.lignes-pages .ligne-page{margin:0}.ligne-page span{color:var(--doux);font-size:17px}.ligne-page.a-choisir{border-color:var(--or)}
.ligne-page:hover,.ligne-page:focus-visible{background:var(--case2);outline:none;border-color:var(--or2)}
.suivi-rep{margin:10px 0 0;padding:8px 12px;border-left:4px solid var(--or);background:#ffffff08;border-radius:6px;font-size:17px}
.suivi-rep[hidden],.tag-rep[hidden],.pastille-nav[hidden]{display:none}
.suivi-rep .envoi{color:var(--doux);display:block}.suivi-rep .att{color:var(--or2)}.suivi-rep .lu{color:var(--doux)}
details.rep{margin-top:6px;border-left:3px solid var(--vert);padding:4px 10px;background:#9de88c14;border-radius:4px}
details.rep>summary{cursor:pointer;color:var(--vert);font-weight:600;min-height:40px;display:flex;align-items:center;gap:8px;flex-wrap:wrap}
details.rep p{margin:6px 0;white-space:pre-wrap}
details.rep.anim-entree{opacity:1;transform:none} /* Une réponse ajoutée après coup s'affiche tout de suite (pas d'animation d'entrée). */
.tag-rep,.pastille-rep,.pastille-nav{display:inline-block;font:700 14px/22px Inter,sans-serif;padding:0 9px;border-radius:11px;background:var(--vert);color:#10200f;margin-left:6px}
.pastille-nav::after{content:'💬 ' attr(data-n)} /* Le nombre est dessiné par le CSS : le nom de la page (textContent) reste propre. */
</style>
<script>
{
// La clé d'une réponse : son document + sa date (une nouvelle réponse sur le même document = nouvelle pastille).
const VU = 'choix-reponses-vues';
const vus = () => { try { return JSON.parse(localStorage.getItem(VU) || '[]'); } catch (e) { return []; } };   // (Sans stockage : rien de vu.)
const marquerVu = k => { try { const l = vus(); if (!l.includes(k)) { l.push(k); localStorage.setItem(VU, JSON.stringify(l.slice(-400))); } } catch (e) {} };
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]));   // Texte de la base : jamais du HTML.
const cleVu = (id, d) => id + '|' + (d.reponse_date || '');
const nouvelle = (id, d) => !!(d.lu && d.reponse) && !vus().includes(cleVu(id, d));
const formulaires = [...document.querySelectorAll('form.reponse, .rep-seule')];   // « rep-seule » : choix déjà rangé, plus de cadre, mais la réponse reste.
// Mode à plusieurs choix possibles (data-multi="1") : bascule librement chaque bouton et regroupe les choix dans « choix ».
document.querySelectorAll('form.reponse[data-multi="1"]').forEach(f => {
  const val = f.querySelector('.opt-multi-val');
  const maj = () => {
    const coches = [...f.querySelectorAll('.opt[aria-pressed="true"]:not(.opt-multi-val)')].map(x => x.dataset.v);
    val.dataset.v = coches.join(', ');
    val.setAttribute('aria-pressed', coches.length ? 'true' : 'false');
  };
  f.querySelectorAll('.opt:not(.opt-multi-val)').forEach(b => b.addEventListener('click', ev => {
    ev.stopImmediatePropagation();
    b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') === 'true' ? 'false' : 'true');
    maj();
    const etat = f.querySelector('.etat'); if (etat) etat.textContent = '';
  }, true));
});
// Une boîte de suivi sous chaque formulaire (vide tant que rien n'a été envoyé).
formulaires.forEach(f => { const b = document.createElement('div'); b.className = 'suivi-rep'; b.hidden = true; f.after(b); });
let DOCS = {};                                                    // {id du document: données}, depuis la base.
const PRIO = {haute: '⏫ En premier', basse: '⏬ Après'};
// Le suivi d'un document : ce qui a été envoyé, puis la réponse / « Lu, rangé » / « ⏳ en attente ».
const suivi = (id, d) => {
  const envoi = [d.choix, d.gravite, d.priorite && d.priorite !== 'normale' ? PRIO[d.priorite] : '', d.remarque && '« ' + d.remarque + ' »'].filter(Boolean).join(' · ');
  const etat = !d.lu ? `<span class="att">⏳ en attente : Claude ne l’a pas encore lu</span><button type="button" class="suppr-doc" data-suppr-doc="reponses/${esc(id)}">🗑️ Supprimer</button>`   // Bloc commun repondre.py.
    : d.reponse ? `<details class="rep" data-vu="${esc(cleVu(id, d))}" data-doc="reponses/${esc(id)}" data-suite="${esc(JSON.stringify(d.suite || []))}" data-choix="${esc(JSON.stringify(d.choix_proposes || []))}" data-importance="${esc(d.importance || ((d.choix_proposes && d.choix_proposes.length) ? 1 : 3))}"><summary>💬 Réponse de Claude${d.reponse_date ? ' · ' + esc(d.reponse_date) : ''}${nouvelle(id, d) ? ' <span class="pastille-rep">nouvelle réponse</span>' : ''}</summary><p>${esc(d.reponse)}</p></details>`   // Niveau d'importance (1 par défaut si choix, sinon 3).
    : '<span class="lu">✓ Lu, rangé</span>';
  return (envoi ? `<span class="envoi">Ton envoi${d.date ? ' du ' + esc(d.date) : ''} : ${esc(envoi)}</span>` : '') + etat;
};
// Redessine les suivis et les pastilles (élément, lien du menu, bouton « Pages »).
const dessiner = () => {
  formulaires.forEach(f => {
    const id = f.dataset.sujet, d = DOCS[id], b = f.nextElementSibling;
    const html = d ? suivi(id, d) : '';
    if (b.dataset.sig !== html) { b.dataset.sig = html; b.innerHTML = html; b.hidden = !html; }   // Inchangé : rien (une réponse ouverte reste ouverte).
  });
  const parPage = {};
  Object.entries(DOCS).forEach(([id, d]) => { if (nouvelle(id, d)) { parPage[id] = (parPage[id] || 0) + 1; } });
  let total = 0;
  document.querySelectorAll('#pages a[href^="#"]').forEach(a => {
    let s = a.querySelector('.pastille-nav');
    if (!s) { s = document.createElement('span'); s.className = 'pastille-nav'; a.append(s); }
    const k = parPage[a.getAttribute('href').slice(1)] || 0; total += k;
    s.dataset.n = k; s.hidden = !k; s.title = k + ' réponse(s) de Claude pas encore ouverte(s)';
  });
  let t = document.getElementById('pastille-pages');
  if (!t) { t = document.createElement('span'); t.id = 'pastille-pages'; t.className = 'pastille-nav'; document.getElementById('ouvrir-pages').append(t); }
  t.dataset.n = total; t.hidden = !total;
};
document.addEventListener('toggle', e => { const d = e.target; if (d.matches && d.matches('details.rep') && d.open) { marquerVu(d.dataset.vu); d.querySelectorAll('.pastille-rep').forEach(x => x.remove()); dessiner(); } }, true);
dessiner();
if (typeof claude !== 'undefined') claude.use('db').then(db => {   // Hors de claude.ai : pas de base, rien à montrer.
  if (!db) return;
  db.collection('reponses').onSnapshot(s => {
    const d = {}; s.docs.forEach(x => { d[x.id] = x.data(); }); DOCS = d;   // Tous les documents (lus ou non).
    dessiner();
  }, () => {});
});
}
</script>
"""


# Un site en ligne garde 512 fichiers au plus (22/12) : les petites images (moins de 20 ko) vont DANS la page.
def _petites_images_dans_la_page(page: str) -> str:
    import base64                                                        # Pour écrire une image en texte.
    sortes = {"png": "image/png", "webp": "image/webp", "jpg": "image/jpeg"}   # Le type de chaque sorte d'image.
    def remplacer(m):                                                    # Pour chaque chemin d'image trouvé dans la page...
        chemin = SORTIE / m.group(0)                                     # ... le fichier sur le disque.
        if not chemin.is_file() or chemin.stat().st_size >= 20000:       # Absent ou trop gros : il reste un fichier à publier.
            return m.group(0)                                            # Chemin gardé tel quel.
        texte = base64.b64encode(chemin.read_bytes()).decode()           # L'image en texte.
        return f"data:{sortes[m.group(1)]};base64,{texte}"               # L'image mise dans la page.
    # « images/nouveau/ » est aussi lu par le code de la page (noms fabriqués) : ce dossier reste en fichiers.
    page = re.sub(r"images/(?!nouveau/)[A-Za-z0-9_./-]+?\.(png|webp|jpg)", remplacer, page)   # Chaque chemin d'image.
    restants = sorted(set(re.findall(r"(?:images|sons)/[A-Za-z0-9_./-]+\.(?:png|webp|jpg|gif|wav|ogg)", page)))   # Ce qui reste à publier.
    (SORTIE / "a_publier.txt").write_text("\n".join(c for c in restants if (SORTIE / c).is_file()), encoding="utf-8")   # La liste pour la publication.
    return page                                                          # La page avec ses petites images dedans.


def fabriquer() -> None:
    IMAGES.mkdir(parents=True, exist_ok=True)
    sprite_heros(2, "heros.png")
    sprite_heros(3, "heros_droite.png")
    sprite_gobelin()
    fabriquer_persos_manga()
    fabriquer_forets_ch1()
    fabriquer_plus_tard()
    copier_sons()
    (IMAGES / "personnages").mkdir(exist_ok=True)
    for f in (RACINE / "outils" / "choix_personnages").glob("*.png"):
        (IMAGES / "personnages" / f.name).write_bytes(f.read_bytes())   # Les allures faites par Gemini.
    fabriquer_contraste()                                                # Les 3 niveaux de contraste (page Personnages).
    fabriquer_bulles()                                                   # Les icônes et bulles (pages Icônes).
    import choix_maquettes_1412
    fabriquer_nouveautes()                                               # Les images des pages du 10/12 (Lysa, interface, carte...).
    import choix_maquettes_1412b
    import choix_maquettes_1512
    choix_maquettes_1412.images()                                        # Les photos du jeu pour les maquettes du 14/12.
    choix_maquettes_1512.images()                                        # Les boucliers et la fenêtre du Système (3e série).
    import choix_atelier_1612
    choix_atelier_1612.images()                                          # Les personnages et monstres de l'atelier.
    import choix_victoire_1612
    choix_victoire_1612.images()                                         # La fenêtre de victoire.
    import choix_menus_1612
    choix_menus_1612.images()                                            # Les onglets Héros et Équipe.
    import choix_menus_1612b
    choix_menus_1612b.images()                                           # L'onglet Héros réuni et l'icône de l'Esprit.
    import choix_regles_1712
    choix_regles_1712.images()                                             # Les portraits pour la page des règles du jeu.
    import choix_compagnon_lieu_1712
    choix_compagnon_lieu_1712.images()                                     # La capture de fond pour « Où un compagnon t'attend ».
    import choix_element_heros_2212
    choix_element_heros_2212.images()                                      # La capture et les icônes pour « Élément dans l'onglet Héros ».
    import choix_menu_lancement_2312
    choix_menu_lancement_2312.images()                                     # Les GIF animés des maquettes du menu de lancement.
    import choix_menu_premier_2312
    choix_menu_premier_2312.images()                                       # Les GIF animés et la planche lieux du premier lancement.
    import choix_scene_kael_2312
    choix_scene_kael_2312.images()                                         # Les images du découpage de la trahison de Kael.
    import choix_assis_1712
    choix_assis_1712.images() if hasattr(choix_assis_1712, 'images') else None   # Images de la page du héros assis.
    import choix_forets_1712
    choix_forets_1712.images() if hasattr(choix_forets_1712, 'images') else None   # Images de la page Forêts denses du ch1.
    import choix_minijeu_pousser_1712
    choix_minijeu_pousser_1712.images() if hasattr(choix_minijeu_pousser_1712, 'images') else None   # Images de la page Mini-jeu pousser.
    import choix_forets_1812
    choix_forets_1812.images() if hasattr(choix_forets_1812, 'images') else None   # Images de la page (18/12).
    import choix_son_ennemis_1812
    choix_son_ennemis_1812.images() if hasattr(choix_son_ennemis_1812, 'images') else None   # Images de la page (18/12).
    import choix_premier_lancement_1812
    choix_premier_lancement_1812.images() if hasattr(choix_premier_lancement_1812, 'images') else None   # Images de la page (18/12).
    import choix_valcreux_dense_2212
    choix_valcreux_dense_2212.images() if hasattr(choix_valcreux_dense_2212, 'images') else None   # Images de la page Valcreux dense (22/12).
    import choix_hautegarde_plans_1812
    choix_hautegarde_plans_1812.images() if hasattr(choix_hautegarde_plans_1812, 'images') else None   # Images de la page (18/12).
    import choix_hautegarde_guilde_1812
    choix_hautegarde_guilde_1812.images() if hasattr(choix_hautegarde_guilde_1812, 'images') else None   # Images de la page (18/12).
    import choix_pierrelune_plan_1812
    choix_pierrelune_plan_1812.images() if hasattr(choix_pierrelune_plan_1812, 'images') else None   # Images de la page (18/12).
    import choix_relais_vieux_pont_1812
    choix_relais_vieux_pont_1812.images() if hasattr(choix_relais_vieux_pont_1812, 'images') else None   # Images de la page (18/12).
    import choix_foret_calme_1812
    choix_foret_calme_1812.images() if hasattr(choix_foret_calme_1812, 'images') else None   # Images de la page (18/12).
    import choix_terres_basses_1812
    choix_terres_basses_1812.images() if hasattr(choix_terres_basses_1812, 'images') else None   # Images de la page (18/12).
    import choix_carte_ch1_1812
    choix_carte_ch1_1812.images() if hasattr(choix_carte_ch1_1812, 'images') else None   # Images de la page (18/12).
    import choix_crypte_racines_1812
    choix_crypte_racines_1812.images() if hasattr(choix_crypte_racines_1812, 'images') else None   # Images de la page (18/12).
    import choix_puits_aux_rats_1812
    choix_puits_aux_rats_1812.images() if hasattr(choix_puits_aux_rats_1812, 'images') else None   # Images de la page (18/12).
    import choix_route_pierrelune_1812
    choix_route_pierrelune_1812.images() if hasattr(choix_route_pierrelune_1812, 'images') else None   # Images de la page (18/12).
    import choix_vieille_route_1812
    choix_vieille_route_1812.images() if hasattr(choix_vieille_route_1812, 'images') else None   # Images de la page (18/12).
    import choix_breche_rouge_1812
    choix_breche_rouge_1812.images() if hasattr(choix_breche_rouge_1812, 'images') else None   # Images de la page (18/12).
    import choix_camp_gorn_1812
    choix_camp_gorn_1812.images() if hasattr(choix_camp_gorn_1812, 'images') else None   # Images de la page (18/12).
    import choix_carriere_breche_1812
    choix_carriere_breche_1812.images() if hasattr(choix_carriere_breche_1812, 'images') else None   # Images de la page (18/12).
    import choix_mine_chantante_1812
    choix_mine_chantante_1812.images() if hasattr(choix_mine_chantante_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_hautegarde_1812
    choix_persos_hautegarde_1812.images() if hasattr(choix_persos_hautegarde_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_mechants_1812
    choix_persos_mechants_1812.images() if hasattr(choix_persos_mechants_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_principaux_1812
    choix_persos_principaux_1812.images() if hasattr(choix_persos_principaux_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_rivaux_1812
    choix_persos_rivaux_1812.images() if hasattr(choix_persos_rivaux_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_route_1812
    choix_persos_route_1812.images() if hasattr(choix_persos_route_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_valcreux_1812
    choix_persos_valcreux_1812.images() if hasattr(choix_persos_valcreux_1812, 'images') else None   # Images de la page (18/12).
    import choix_petits_lieux_1812
    choix_petits_lieux_1812.images() if hasattr(choix_petits_lieux_1812, 'images') else None   # Images de la page (18/12).
    import choix_persos_pierrelune_1812
    choix_persos_pierrelune_1812.images() if hasattr(choix_persos_pierrelune_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_crypte_1812
    choix_monstres_crypte_1812.images() if hasattr(choix_monstres_crypte_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_hautegarde_1812
    choix_monstres_hautegarde_1812.images() if hasattr(choix_monstres_hautegarde_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_lisiere_1812
    choix_monstres_lisiere_1812.images() if hasattr(choix_monstres_lisiere_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_pierrelune_1812
    choix_monstres_pierrelune_1812.images() if hasattr(choix_monstres_pierrelune_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_route_1812
    choix_monstres_route_1812.images() if hasattr(choix_monstres_route_1812, 'images') else None   # Images de la page (18/12).
    import choix_armes_ch1_1812
    choix_armes_ch1_1812.images() if hasattr(choix_armes_ch1_1812, 'images') else None   # Images de la page (18/12).
    import choix_boss_ch1_a_1812
    choix_boss_ch1_a_1812.images() if hasattr(choix_boss_ch1_a_1812, 'images') else None   # Images de la page (18/12).
    import choix_boss_ch1_b_1812
    choix_boss_ch1_b_1812.images() if hasattr(choix_boss_ch1_b_1812, 'images') else None   # Images de la page (18/12).
    import choix_ecran_carte_breches_1812
    choix_ecran_carte_breches_1812.images() if hasattr(choix_ecran_carte_breches_1812, 'images') else None   # Images de la page (18/12).
    import choix_ecran_contrats_guilde_1812
    choix_ecran_contrats_guilde_1812.images() if hasattr(choix_ecran_contrats_guilde_1812, 'images') else None   # Images de la page (18/12).
    import choix_interieur_basilique_auberges_1812
    choix_interieur_basilique_auberges_1812.images() if hasattr(choix_interieur_basilique_auberges_1812, 'images') else None   # Images de la page (18/12).
    import choix_interieur_forge_ulric_1812
    choix_interieur_forge_ulric_1812.images() if hasattr(choix_interieur_forge_ulric_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_caisses_runes_1812
    choix_minijeu_caisses_runes_1812.images() if hasattr(choix_minijeu_caisses_runes_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_course_ruelles_1812
    choix_minijeu_course_ruelles_1812.images() if hasattr(choix_minijeu_course_ruelles_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_fourneaux_taro_1812
    choix_minijeu_fourneaux_taro_1812.images() if hasattr(choix_minijeu_fourneaux_taro_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_peche_pont_1812
    choix_minijeu_peche_pont_1812.images() if hasattr(choix_minijeu_peche_pont_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_sept_couronnes_1812
    choix_minijeu_sept_couronnes_1812.images() if hasattr(choix_minijeu_sept_couronnes_1812, 'images') else None   # Images de la page (18/12).
    import choix_minijeu_tir_cibles_1812
    choix_minijeu_tir_cibles_1812.images() if hasattr(choix_minijeu_tir_cibles_1812, 'images') else None   # Images de la page (18/12).
    import choix_monstres_gorn_breche_1812
    choix_monstres_gorn_breche_1812.images() if hasattr(choix_monstres_gorn_breche_1812, 'images') else None   # Images de la page (18/12).
    import choix_scene_basilique_seraphin_1812
    choix_scene_basilique_seraphin_1812.images() if hasattr(choix_scene_basilique_seraphin_1812, 'images') else None   # Images de la page (18/12).
    import choix_scene_adieux_aldren_1812
    choix_scene_adieux_aldren_1812.images() if hasattr(choix_scene_adieux_aldren_1812, 'images') else None   # Images de la page (18/12).
    import choix_scene_breche_gojo_1812
    choix_scene_breche_gojo_1812.images() if hasattr(choix_scene_breche_gojo_1812, 'images') else None   # Images de la page (18/12).
    import choix_scene_dilemme_vaelor_1812
    choix_scene_dilemme_vaelor_1812.images() if hasattr(choix_scene_dilemme_vaelor_1812, 'images') else None   # Images de la page (18/12).
    import choix_scene_eveil_sept_1812
    choix_scene_eveil_sept_1812.images() if hasattr(choix_scene_eveil_sept_1812, 'images') else None   # Images de la page (18/12).
    import choix_zoom_1712
    choix_zoom_1712.images() if hasattr(choix_zoom_1712, 'images') else None   # Images de la page Zoom de la caméra.
    import choix_objets_ch1_1712
    choix_objets_ch1_1712.images() if hasattr(choix_objets_ch1_1712, 'images') else None   # Images de la page Armes et objets du ch1.
    import choix_son_approche_1712
    choix_son_approche_1712.images() if hasattr(choix_son_approche_1712, 'images') else None   # Images de la page Son à l'approche d'un PNJ.
    import choix_bacs_1712
    choix_bacs_1712.images()                                               # Aucune image à copier pour « Ranger les bacs à sable ».
    import choix_nains_1712
    choix_nains_1712.images()                                              # Les 4 images LPC pour la page des Nains.
    import choix_atelier_1712
    choix_atelier_1712.images()                                          # Les icônes d'objets pour la maquette qualité.
    import choix_insigne_1612
    choix_insigne_1612.images()                                          # L'épée et les médailles de maîtrise.
    choix_maquettes_1412b.images()                                       # Les plans du village et les ponts (2e série).
    (IMAGES / "combats").mkdir(exist_ok=True)
    for f in (RACINE / "captures" / "combats").glob("*.png"):   # Les vraies captures des combats (outils/captures/combats.tscn).
        (IMAGES / "combats" / f.name).write_bytes(f.read_bytes())
    (IMAGES / "forets").mkdir(exist_ok=True)
    for f in (RACINE / "captures" / "forets").glob("*.png"):    # Les vraies captures des forêts (outils/captures/forets.tscn).
        (IMAGES / "forets" / f.name).write_bytes(f.read_bytes())
    (IMAGES / "menus").mkdir(exist_ok=True)
    for f in (RACINE / "captures" / "menus").glob("*.png"):     # Les vraies captures du grand menu (noms sans accent).
        (IMAGES / "menus" / f.name.replace("é", "e")).write_bytes(f.read_bytes())
    liste = pages()
    groupes = par_theme(liste)
    lien = lambda p: f'<a href="#{p["id"]}">{e(p["nom"])}{" ●" if p.get("choisir") else ""}</a>'
    nav = ('<a href="#accueil">Accueil</a><a href="#passes">Choix passés</a>'
           + "".join(f'<b class="theme">{n}</b>' + "".join(lien(p) for p in l) for n, l in groupes))
    # L'accueil : ce qui attend ton choix, puis les derniers choix.
    ligne = lambda p: (f'<a class="ligne-page{" a-choisir" if p.get("choisir") else ""}" href="#{p["id"]}"><strong>{e(p["nom"])}</strong><span>'
                       + (", ".join(e(x["lettre"] + " " + x["titre"].lower()) for x in p["choisir"]) if p.get("choisir") else "✓ déjà choisi") + "</span></a>")
    attente_themes = ""
    for n, l in groupes:
        l_choisir = [p for p in l if p.get("choisir") and p["id"] != "plus_tard"]
        if l_choisir:
            attente_themes += (f'<details class="prop theme-pages"><summary><span class="titre-prop">{n}</span><span class="pastille">{len(l_choisir)} à choisir</span></summary>'
                               f'<div class="corps-prop">{"".join(ligne(p) for p in l_choisir)}</div></details>')
    nb = sum(1 for p in liste if p.get("choisir") and p["id"] != "plus_tard")
    attente = (f'<button type="button" class="opt tout-section" style="margin:0 0 16px">Tout ouvrir</button><div class="attente-themes">{attente_themes}</div>' if attente_themes else "")
    if EN_PREPARATION:                                                   # Ce qui arrive bientôt, sous ce qui est à choisir.
        attente += ('<div class="vide"><strong>' + ("Bientôt ici" if nb else "Rien à choisir pour l'instant") + '</strong><p>Maquettes en préparation : '
                    + e(" · ".join(EN_PREPARATION)) + '</p></div>')
    themes = "".join(f'<details class="prop theme-pages"><summary><span class="titre-prop">{n}</span><span class="pastille">{sum(1 for p in l if p.get("choisir")) or "✓"}{" à choisir" if any(p.get("choisir") for p in l) else ""}</span></summary>'
                     f'<div class="corps-prop">{"".join(ligne(p) for p in l)}</div></details>' for n, l in groupes)
    tous = sorted((c for _, l in CHOIX_PASSES for c in l), key=lambda c: c[1].split("/")[::-1], reverse=True)   # Les plus récents d'abord (mois, puis jour).
    recents = "".join(f'<li><b>{e(n)}</b> <span class="date">✓ {d}</span><br>{e(q)}</li>' for n, d, q, _ in tous[:3])
    corps = (f'<section class="vue" id="v-accueil"><h2>À choisir maintenant ({nb})</h2>{attente}'
             f'<h2>Toutes les pages, par thème</h2><button type="button" class="opt tout-props">Tout ouvrir</button>{themes}'
             f'<h2>Choisi récemment</h2><ul class="liste">{recents}</ul>'
             '<h2>Comment répondre</h2><p class="grand">Sur chaque page, en bas : « Ta réponse ». Choisis une lettre (ou « Mélange / autre »), écris ta remarque si tu veux, puis « Envoyer à Claude ». Claude lit tes réponses au début de chaque étape ; pas besoin de les redire dans le chat.</p></section>'
             '<script>document.querySelectorAll(".tout-section").forEach(b=>b.addEventListener("click",()=>{const o=b.textContent==="Tout ouvrir";b.nextElementSibling.querySelectorAll("details.prop").forEach(d=>{d.open=o;});b.textContent=o?"Tout fermer":"Tout ouvrir";}));</script>')
    for p in liste:
        contenu = f'<p class="grand">{e(p.get("intro", ""))}</p>' if p.get("intro") else ""
        contenu += p.get("entete", "")                                           # Introduction avec mise en forme (liste des ajouts).
        if p.get("choisir") or p.get("faits"):                                       # Un bouton pour tout déplier d'un coup.
            contenu += '<button type="button" class="opt tout-props">Tout ouvrir</button>'
        rappels = anciens_choix.rappels_de(p["id"]) if p.get("choisir") else []   # Tes anciens choix, relus avant de dessiner (17/12).
        if rappels:
            contenu += "<h2>Tes anciens choix, respectés ici</h2><ul class=\"liste\">" + "".join(f"<li>{e(x)}</li>" for x in rappels) + "</ul>"
        if p.get("choisir"):
            contenu += '<h2>À choisir</h2>' + "".join(bloc_proposition(x) for x in p["choisir"]) + cadre_reponse(p)
        if p.get("faits"):
            contenu += '<h2>Déjà choisi</h2>' + "".join(bloc_proposition(x) for x in p["faits"])
        if not p.get("choisir"):                                       # Choix rangé : plus de cadre « Ta réponse », mais la réponse de Claude
            contenu = f'<div class="rep-seule" data-sujet="{e(p["id"])}"></div>' + contenu   # doit rester visible (14/12 : elle disparaissait).
        if p.get("bientot"):
            contenu += f'<div class="vide"><strong>Rien à choisir pour l\'instant.</strong><p>Prochains choix ici : {e(p["bientot"])}</p></div>'
        corps += f'<section class="vue" id="v-{p["id"]}"><h2 class="titre">{e(p["titre"])}</h2>{contenu}</section>'
    passes = ""
    for sujet, liste_choix in CHOIX_PASSES:
        passes += f'<h2>{e(sujet)}</h2><ul class="liste">' + "".join(
            f'<li><b>{e(n)}</b> <span class="date">✓ {d}</span><br>{e(q)}' + (f'<br><span class="remarque">Ta remarque : « {e(r)} »</span>' if r else "") + "</li>"
            for n, d, q, r in liste_choix) + "</ul>"
    corps += f'<section class="vue" id="v-passes"><h2 class="titre">Choix passés</h2><p class="grand">Le détail complet est dans docs/DECISIONS.md.</p>{passes}</section>'
    modele = (Path(__file__).resolve().parent / "choix_modele.html").read_text(encoding="utf-8")
    page = modele.replace("<!--NAV-->", nav).replace("<!--CORPS-->", corps).replace("<!--SUIVI-->", LIEN_SUIVI)
    page = page.replace("</body>", REPONSES_VISIBLES + "</body>", 1)    # Réponses de Claude, pastilles et priorité (10/12).
    soucis = [s for p in liste if p.get("choisir") for s in anciens_choix.verifier_page(p["id"], CHOIX_PASSES)]   # Un ancien choix oublié...
    if soucis:
        raise SystemExit("ANCIENS CHOIX : site refusé.\n" + "\n".join(soucis))   # ... bloque la fabrication du site.
    page = _petites_images_dans_la_page(animer(page))                    # Petites images mises dans la page (limite de 512 fichiers, 22/12).
    (SORTIE / "index.html").write_text(page, encoding="utf-8")           # (Avec les animations communes.)
    print("Site des choix fabriqué :", SORTIE)


if __name__ == "__main__":
    fabriquer()
