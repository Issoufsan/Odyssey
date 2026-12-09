# fabriquer_choix.py : fabrique le SITE DES CHOIX d'Odyssey (une page web, un onglet par sujet).
# Avant de coder ce qui se voit, Claude y montre plusieurs maquettes (A, B, C) ; l'utilisateur choisit.
# Les choix faits restent visibles (onglet « Choix passés »), avec la remarque de l'utilisateur.
# Les maquettes sont dessinées ici en HTML (taille d'écran du jeu : 960 x 540), avec les VRAIS sprites du jeu.
# Lancer : python outils/fabriquer_choix.py   → écrit outils/choix_site/ (index.html + images/), que Claude publie.
# Pour ajouter un choix : écrire ses maquettes (fonctions « maquette_... »), puis l'ajouter dans PAGES plus bas.
import sys as _sys; _sys.path.insert(0, str(__import__('pathlib').Path(__file__).resolve().parent))   # (Pour trouver animations.py.)
from animations import animer       # Les animations communes aux 3 sites.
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
def onglets(actif: str = "Sac") -> str:
    h = ""
    for nom in ("Sac", "Héros", "Journal"):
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
    cases = "".join(
        f'<div style="width:56px;height:56px;position:relative;background:{CASE};border:2px solid {OR2 if t == "1" else BORD};border-radius:6px;display:flex;align-items:center;justify-content:center">'
        f'{icone(i, 36)}<span style="position:absolute;left:4px;top:1px;font-size:13px;color:{OR2}">{t}</span><span style="position:absolute;right:4px;bottom:0;font-size:12px">{n}</span></div>'
        for t, i, n in (("1", "potion", "3"), ("2", "pain", "2"), ("3", "pomme", "5"), ("4", "", "")))
    decor = ('<div style="position:absolute;left:0;right:0;top:300px;height:70px;background:#b89a62"></div>'
             '<div style="position:absolute;left:600px;top:160px;width:140px;height:110px;background:#7a4a2e;border-radius:4px"></div>'
             '<div style="position:absolute;left:585px;top:130px;width:170px;height:50px;background:#a8452c;border-radius:6px 6px 0 0"></div>'
             '<img src="images/heros.png" alt="" style="position:absolute;left:400px;top:250px;width:120px;height:120px;image-rendering:pixelated">'
             '<div style="position:absolute;left:20px;top:16px;font-size:24px;color:#e0414f;letter-spacing:3px">♥♥♥♥♡</div>')
    barre = f'<div style="position:absolute;left:50%;bottom:16px;transform:translateX(-50%);display:flex;gap:6px;padding:6px;background:rgba(18,15,26,.85);border:2px solid {OR};border-radius:8px">{cases}</div>'
    return ecran(decor + barre, "#3d6b34", voile=False)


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
        ("Flaques", "08/12", "3 tailles, surtout sur les chemins ; elles sèchent plus vite au soleil.", ""),
        ("Herbes hautes", "08/12", "Deux fois plus serrées, en touffes ; elles s'écartent au passage.", ""),
        ("Météo", "08/12", "Dans tous les lieux dehors, jamais à l'intérieur.", ""),
        ("Ombres", "08/12", "Une ombre douce sous tout ce qui est posé.", ""),
    ]),
    ("Combat", [
        ("Placement", "08/12", "Mélange : face à face ou façon Pokémon selon la situation et les ennemis ; l'ordre des tours toujours en haut.", "MIX : face à face et façon Pokémon, dépend des situations, ennemis. Ordre des tours"),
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
        ("Jin", "08/12", "Allure A : cheveux roux hérissés, foulard rouge, gros sac carré.", ""),
        ("Lysa", "08/12", "Allure C : capuche bleue, cape usée ; elle garde la capuche au chapitre 1.", "Lysa C car j'aime pas les autres, elle sera avec la capuche dans le CH1"),
        ("Sept", "08/12", "AB1 : tête de A (cheveux blancs, yeux dorés) + tenue de B (robe blanche et verte).", "Sept : AB, puis AB1 sur le site"),
        ("Contraste", "09/12", "A : comme maintenant (couleurs LPC d'origine), pour tous les personnages.", ""),
        ("Chef d'équipe", "08/12", "Choisi hors combat : il marche devant et attaque en premier ; ensuite l'Agilité décide l'ordre.", ""),
    ]),
    ("Histoire (chapitre 1)", [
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


# Les onglets du site. « choisir » = propositions en attente ; « faits » = déjà décidé ; « bientot » = prochains choix.
def pages() -> list:
    return [
        {"id": "combat", "nom": "Combat", "titre": "L'écran de combat : décors et placements",
         "intro": "Décidé le 08/12 (ton choix « mélange ») : le placement change selon le combat (face à face, façon Pokémon, ou en groupe), l'ordre des tours est toujours en haut, et le décor change selon le lieu. Menu d'attaque choisi : la croix, avec ZQSD. Tout le monde a une barre de vie façon Pokémon, en combat comme dehors.",
         "choisir": [
             proposition("A", "Prairie, façon Pokémon (1 loup)", "FAIT (vraie capture) : le décor des champs et des villages ; l'ennemi au loin en haut, le héros devant.", captures("prairie_pokemon.png", dossier="combats"), options=["A me va"]),
             proposition("B", "Forêt, en groupe (3 loups)", "FAIT : troncs serrés, feuillage, rayons de lumière ; à 3 ennemis (ou avec des compagnons), deux colonnes face à face.", captures("foret_groupe.png", dossier="combats"), options=["B me va"]),
             proposition("C", "Marais, façon Pokémon (2 loups)", "FAIT : herbe jaunie, flaques, roseaux, brume pâle (Terres basses).", captures("marais_pokemon.png", dossier="combats"), options=["C me va"]),
             proposition("D", "Crypte, face à face (chef)", "FAIT : mur de pierres, piliers, torches, dalles ; contre un chef, les deux camps à la même hauteur.", captures("crypte_face.png", dossier="combats"), options=["D me va"]),
         ],
         "faits": [
             proposition("✓", "Menu : la croix (B), 1. les types d'attaques", "Choisi le 08/12 : le dessin B (comme Sea of Stars). ZQSD choisit un TYPE d'attaque (Arme, Sorts, Spéciale, Défense ; il y en aura d'autres), E l'ouvre. Tab = Objets, Échap = Fuir.", maquette_combat_types(), "choisi"),
             proposition("✓", "Menu : la croix (B), 2. les attaques du type", "Après E sur « Arme » : ses attaques dans la même croix, avec la bulle de détails. E attaque, A revient aux types.", maquette_combat_attaques(), "choisi"),
             proposition("✓", "Placement : le mélange", "Choisi le 08/12 : face à face ou façon Pokémon selon la situation et les ennemis ; en groupe avec l'ordre des tours.", maquette_combat_c(), "choisi"),
             proposition("✗", "Pokémon classique, attaques en grand", "Non retenu le 08/12 : la croix (B) a été préférée.", maquette_pokemon_grand(), "non"),
             proposition("✗", "Pokémon récent, attaques à droite", "Non retenu le 08/12 : la croix (B) a été préférée.", maquette_pokemon_droite(), "non"),
             proposition("✗", "Les cartes d'attaque", "Non retenu le 08/12 : tu préfères le style Pokémon.", maquette_menu_cartes(), "non"),
             proposition("✗", "La barre d'actions", "Non retenu le 08/12 : tu préfères le style Pokémon.", maquette_menu_icones(), "non"),
             proposition("✗", "La roue autour du héros", "Non retenu le 08/12 : pas autour du héros.", maquette_menu_roue(), "non"),
             proposition("✗", "La liste à côté du héros", "Non retenu le 08/12 : menu déroulant, pas intéressant.", maquette_menu_liste(), "non"),
             proposition("✗", "Ancien menu en bas", "Non retenu : le grand panneau en bas de l'écran.", maquette_combat_a(), "non"),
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
        {"id": "objets", "nom": "Objets", "titre": "Les objets", "bientot": "Les icônes des vêtements et armures (tête, corps, jambes, pieds, bague, collier) pour le grand menu ; les couleurs des raretés."},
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
        {"id": "icones_pages", "nom": "Icônes : pages", "titre": "Les icônes du tableau des testeurs et des sites",
         "intro": "Ta remarque du 09/12 : les émojis partout font « IA ». Trois styles pour remplacer les émojis du tableau des testeurs (onglets, cartes, journal, podium) et des sites. Mélange possible (ex. A pour le podium, B ailleurs).",
         "choisir": [
             proposition("A", "Les icônes du jeu (pixel art)", "Les vraies icônes du jeu (pack de 496 icônes de 7Soul1, libre) : parchemin pour le journal, médailles or, argent et bronze pour le podium, loupe pour « à vérifier », potions de couleur pour la gravité. Le tableau ressemble au jeu.", maquette_icones_pages("A")),
             proposition("B", "Petites icônes dessinées, une couleur", "Des icônes simples dessinées en pixels, toutes dorées (rouge, orange ou vert pour la gravité). Plus sobre, comme les menus d'un vieux RPG.", maquette_icones_pages("B")),
             proposition("C", "Presque pas d'icônes", "Du texte et des pastilles de couleur (BLOQUANT, GÊNANT, DÉTAIL), « 1er / 2e / 3e » au podium. Le plus calme et le plus lisible.", maquette_icones_pages("C")),
         ]},
        {"id": "icones_jeu", "nom": "Icônes : jeu", "titre": "Les bulles d'émotion au-dessus des personnages",
         "intro": "Dans le jeu, les bulles d'émotion (cœur, colère, sueur, sommeil, chant, éclat) sont aujourd'hui des caractères de police ou des émojis (C) : ils ne ressemblent pas au reste du jeu. Deux styles en pixel art, dessinés à la taille du jeu.",
         "choisir": [
             proposition("A", "Dans une bulle blanche", "Le symbole dans une petite bulle blanche avec sa pointe, comme dans Pokémon et Stardew Valley. Très lisible sur tous les décors.", maquette_bulles("A")),
             proposition("B", "Symbole seul, cerné", "Le symbole en pixels, avec un contour sombre, sans bulle. Plus discret, laisse voir le décor.", maquette_bulles("B")),
             proposition("C", "Comme maintenant", "Les caractères et émojis actuels (rendu de Windows) : ce que tu trouves trop « IA ».", maquette_bulles("C")),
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
            f'{pastille}</summary><div class="corps-prop"><p>{e(p["texte"])}</p><div class="cadre"><div class="echelle">{p["maquette"]}</div></div></div></details>')


# Le cadre où l'utilisateur répond sur le site : un bouton par option, une remarque, « Envoyer » (Claude lit la réponse ensuite).
def cadre_reponse(p: dict) -> str:
    options = [o for x in p["choisir"] for o in x["options"]] + ["Mélange / autre"]
    boutons = "".join(f'<button type="button" class="opt" data-v="{e(o)}">{e(o)}</button>' for o in options)
    return (f'<form class="reponse" data-sujet="{e(p["id"])}"><h2>Ta réponse</h2>'
            f'<div class="opts" role="group" aria-label="Ton choix">{boutons}</div>'
            '<label>Ta remarque, ton mélange, ce qu\'il faut changer<textarea rows="3" placeholder="Ex. : B, mais avec la flèche de C"></textarea></label>'
            '<div class="bas"><button type="submit" class="envoyer">Envoyer à Claude</button><span class="etat" aria-live="polite"></span></div></form>')


# ------------------------------------------------------------------ 6. BUGS ET IDÉES DES TESTEURS (page « À valider »)
# Lit le journal de TABLEAU_EQUIPE.md (tous les points) et A_VALIDER.md (ce que Claude propose) ;
# pour chaque point : ta décision, l'importance et ton commentaire (base « reponses », document « bug-<numéro> »).
def points_testeurs() -> list:
    import fabriquer_equipe                                                              # Bloc commun : la MÊME lecture du journal que le tableau
    points = [{"n": re.sub(r"\D", "", r["num"]), "idee": "💡" in r["num"], "date": r["date"], "par": r["par"],   # des testeurs (colonnes lues
               "version": r.get("version", ""), "zone": r.get("zone", ""), "gravite": r["gravite"], "quoi": r["quoi"],   # par leur nom : ajouter une
               "etat": r["etat"], "propose": ""} for r in fabriquer_equipe.lire()["journal"]]                          # colonne ne casse plus rien).
    valider = (RACINE / "A_VALIDER.md").read_text(encoding="utf-8")                     # Ce que Claude propose pour les points en attente.
    for bloc in valider.split("\n### #")[1:]:                                           # Un bloc par point en attente.
        m = re.match(r"(\d+)", bloc)                                                    # Son numéro...
        if not m:                                                                        # (le modèle « #N » du haut n'en a pas).
            continue
        n = m.group(1)
        prop = bloc.split("Ce que Claude propose", 1)[-1].split("Issouf :", 1)[0] if "Ce que Claude propose" in bloc else ""
        verifie = bloc.split("Ce que Claude a vérifié :", 1)[-1].split("\n", 1)[0].strip() if "Ce que Claude a vérifié" in bloc else ""
        for p in points:
            if p["n"] == n:
                p["propose"] = (verifie + "\n" + prop.lstrip(" (au choix):\n")).strip()  # Le texte montré sous le point.
    return points


def cadre_point(p: dict) -> str:
    lettres = re.findall(r"\*\*([A-Z])\. ", p["propose"])                                  # Point à plusieurs choix (A, B, C) ?
    choix = (lettres + ["✏️ Autre", "⏸️ Plus tard"]) if lettres else ["✅ Oui", "❌ Non", "✏️ Oui mais", "⏸️ Plus tard"]
    decision = "".join(f'<button type="button" class="opt" data-groupe="choix" data-v="{e(o)}">{e(o)}</button>' for o in choix)
    gravite = "".join(f'<button type="button" class="opt" data-groupe="gravite" data-v="{o}">{o}</button>' for o in ["🔴", "🟠", "🟢"])
    attente = "✋" in p["etat"]                                                           # En attente de ta décision ?
    propose = "".join(f"<p>{e(l.replace('**', ''))}</p>" for l in p["propose"].splitlines() if l.strip())   # Sans les ** du markdown.
    rang = {"🔴": 3, "🟠": 2, "🟢": 1}.get(p["gravite"][:1], 0)                             # Pour trier par importance.
    jour = "".join(reversed(p["date"].split("/")))                                          # « 09/12 » → « 1209 », pour trier par date.
    etat_court = re.sub(r"\s*[:(;].*", "", p["etat"])                                        # « ✋ en attente de décision » ; sans la suite.
    # Le titre (toujours visible) : numéro, PRÉNOM, ce qui est signalé, importance, état. Le reste se déplie (repli par défaut).
    return (f'<details class="point{" attente" if attente else ""}" data-par="{e(p["par"])}" data-n="{p["n"]}" data-grav="{rang}" data-date="{jour}">'
            f'<summary><span class="num-p">#{p["n"]}</span><span class="qui-p">{e(p["par"])}</span>'
            f'<span class="quoi-p">{"💡 " if p["idee"] else ""}{e(p["quoi"])}</span>'
            f'<span class="tags-p"><span>{e(p["gravite"])}</span><span>{e(etat_court)}</span></span></summary>'
            f'<form class="reponse" data-sujet="bug-{p["n"]}">'
            f'<p class="meta-p">Le {e(p["date"])}{" (" + e(p["version"]) + ")" if p["version"] else ""}{" · zone : " + e(p["zone"]) if p["zone"] else ""}</p><p>État : {e(p["etat"])}</p>{propose}'
            f'<p class="groupe">Ta décision</p><div class="opts" role="group" aria-label="Ta décision">{decision}</div>'
            f'<p class="groupe">Importance (🔴 bloquant · 🟠 gênant · 🟢 détail)</p><div class="opts" role="group" aria-label="Importance">{gravite}</div>'
            '<label>Ton commentaire<textarea rows="2" placeholder="Ex. : oui, mais seulement à la course"></textarea></label>'
            '<div class="bas"><button type="submit" class="envoyer">Envoyer à Claude</button><span class="etat" aria-live="polite"></span></div></form></details>')


def page_bugs() -> tuple:
    points = points_testeurs()
    attente = [p for p in points if "✋" in p["etat"]]
    autres = [p for p in points if "✋" not in p["etat"]]
    corps = ('<section class="vue" id="v-bugs"><h2 class="titre">Bugs et idées des testeurs</h2>'
             '<p class="grand">Les points qui changent le jeu attendent ta décision (✋) : Claude ne les traite pas avant. '
             'Touche un point pour l\'ouvrir : sa description, ta décision, l\'importance et ton commentaire. Claude lit tes réponses au début de chaque séance.</p>'
             + '<div class="outils-p"><div class="opts" role="group" aria-label="Qui a signalé" id="filtre-par"><button type="button" class="opt" data-par="" aria-pressed="true">Tous</button>'
             + "".join(f'<button type="button" class="opt" data-par="{e(n)}" aria-pressed="false">{e(n)}</button>' for n in sorted({p["par"] for p in points}))
             + '</div><label class="tri-p">Trier <select id="tri-points"><option value="n">Plus récents</option><option value="ancien">Plus anciens</option>'
             '<option value="grav">Plus graves</option><option value="par">Par personne</option></select></label>'
             '<button type="button" class="opt" id="tout-ouvrir">Tout ouvrir</button></div>'
             '<h2>À valider</h2><div class="liste-points">' + ("".join(cadre_point(p) for p in attente) or '<div class="vide"><strong>Rien en attente.</strong></div>')
             + '</div><h2>Tous les autres points</h2><div class="liste-points">' + "".join(cadre_point(p) for p in autres) + '</div></section>')
    lien = f'<a href="#bugs">Bugs et idées{" ●" if attente else ""}</a>'
    return lien, corps, attente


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
    nav = '<a href="#accueil">Accueil</a>' + "".join(f'<a href="#{p["id"]}">{e(p["nom"])}{" ●" if p.get("choisir") else ""}</a>' for p in liste) + '<a href="#passes">Choix passés</a>'
    # L'accueil : ce qui attend ton choix, puis les derniers choix.
    attente = "".join(f'<a class="carte" href="#{p["id"]}"><strong>{e(p["titre"])}</strong><span>{len(p["choisir"])} propositions : '
                      + ", ".join(e(x["lettre"] + " " + x["titre"].lower()) for x in p["choisir"]) + '</span><em>Voir et choisir →</em></a>' for p in liste if p.get("choisir"))
    recents = "".join(f'<li><b>{e(n)}</b> <span class="date">✓ {d}</span><br>{e(q)}</li>' for n, d, q, _ in CHOIX_PASSES[0][1][:3])
    corps = (f'<section class="vue" id="v-accueil"><h2>À choisir maintenant</h2><div class="cartes">{attente}</div>'
             f'<h2>Choisi récemment</h2><ul class="liste">{recents}</ul>'
             '<h2>Comment répondre</h2><p class="grand">Sur chaque page, en bas : « Ta réponse ». Choisis une lettre (ou « Mélange / autre »), écris ta remarque si tu veux, puis « Envoyer à Claude ». Claude lit tes réponses au début de chaque étape ; pas besoin de les redire dans le chat.</p></section>')
    for p in liste:
        contenu = f'<p class="grand">{e(p.get("intro", ""))}</p>' if p.get("intro") else ""
        if p.get("choisir") or p.get("faits"):                                       # Un bouton pour tout déplier d'un coup.
            contenu += '<button type="button" class="opt tout-props">Tout ouvrir</button>'
        if p.get("choisir"):
            contenu += '<h2>À choisir</h2>' + "".join(bloc_proposition(x) for x in p["choisir"]) + cadre_reponse(p)
        if p.get("faits"):
            contenu += '<h2>Déjà choisi</h2>' + "".join(bloc_proposition(x) for x in p["faits"])
        if p.get("bientot"):
            contenu += f'<div class="vide"><strong>Rien à choisir pour l\'instant.</strong><p>Prochains choix ici : {e(p["bientot"])}</p></div>'
        corps += f'<section class="vue" id="v-{p["id"]}"><h2 class="titre">{e(p["titre"])}</h2>{contenu}</section>'
    passes = ""
    for sujet, liste_choix in CHOIX_PASSES:
        passes += f'<h2>{e(sujet)}</h2><ul class="liste">' + "".join(
            f'<li><b>{e(n)}</b> <span class="date">✓ {d}</span><br>{e(q)}' + (f'<br><span class="remarque">Ta remarque : « {e(r)} »</span>' if r else "") + "</li>"
            for n, d, q, r in liste_choix) + "</ul>"
    lien_bugs, corps_bugs, bugs_attente = page_bugs()                     # La page des bugs et idées des testeurs.
    nav = nav.replace('<a href="#passes">', lien_bugs + '<a href="#passes">')
    corps += corps_bugs
    if bugs_attente:                                                    # Sur l'accueil : une carte pour les points qui attendent ta décision.
        carte = (f'<a class="carte" href="#bugs"><strong>Bugs et idées des testeurs</strong><span>{len(bugs_attente)} point(s) attendent ta décision : '
                 + ", ".join(e("#" + p["n"] + " " + p["quoi"]) for p in bugs_attente) + '</span><em>Voir et décider →</em></a>')
        corps = corps.replace('<h2>À choisir maintenant</h2><div class="cartes">', '<h2>À choisir maintenant</h2><div class="cartes">' + carte, 1)
    corps += f'<section class="vue" id="v-passes"><h2 class="titre">Choix passés</h2><p class="grand">Le détail complet est dans docs/DECISIONS.md.</p>{passes}</section>'
    modele = (Path(__file__).resolve().parent / "choix_modele.html").read_text(encoding="utf-8")
    page = modele.replace("<!--NAV-->", nav).replace("<!--CORPS-->", corps).replace("<!--SUIVI-->", LIEN_SUIVI)
    (SORTIE / "index.html").write_text(animer(page), encoding="utf-8")   # (Avec les animations communes.)
    print("Site des choix fabriqué :", SORTIE)


if __name__ == "__main__":
    fabriquer()
