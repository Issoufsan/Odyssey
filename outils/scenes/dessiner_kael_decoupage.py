# dessiner_kael_decoupage.py : les IMAGES FIXES du découpage de la scène « la trahison de Kael » (2e scène d'essai, 23/12).
# Ce sont des images de travail pour le site Choix (pas des fichiers du jeu). Dessin en 320 x 180, agrandi 4 fois (net).
# Les personnages, les monstres et les torches sont les vraies images du jeu ; les gros plans sont dessinés exprès.
# Relancer : python outils/scenes/dessiner_kael_decoupage.py   (ou outils/fabriquer_choix.py, qui l'appelle).

import glob                                                   # Pour lister les calques du héros.
import math                                                   # Courbes et angles.
import random                                                 # Variations (toujours les mêmes : graine fixe).
import sys                                                    # Pour trouver les outils voisins.
from pathlib import Path                                      # Chemins de fichiers.
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont   # Dessin.

OUTILS = Path(__file__).resolve().parent.parent               # Le dossier « outils ».
sys.path.insert(0, str(OUTILS))                               # Pour réutiliser le site des choix.
import fabriquer_choix as f                                   # Chemins, couleurs et recoloration.
import choix_persos_rivaux_1812 as rivaux                    # La recette de Kael (allure A).
import choix_persos_valcreux_1812 as valcreux                # Les recettes de Brenna, Tomas, Garin, Elen (allure A).

SORTIE = f.IMAGES / "scene_kael"                              # Les images fabriquées.
L, H = 320, 180                                               # Taille de dessin (format 16:9).
LPC = f.LPC                                                   # Les graphismes du jeu.
TRAIT = (24, 16, 22, 255)                                     # Contour sombre.
RANG = {"haut": 0, "gauche": 1, "bas": 2, "droite": 3}        # Les lignes des planches LPC.


# ================================================================== 1. LES PERSONNAGES (vraies images du jeu)
def _planche(calques: list, recolorer) -> Image.Image:        # Toute la planche de marche d'un personnage.
    feuille = None
    for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):   # Du calque le plus bas au plus haut.
        if not chemin.exists():                               # Calque absent : ignoré, comme sur la page des personnages.
            continue
        image = recolorer(Image.open(chemin).convert("RGBA"), couleurs)   # Mêmes couleurs que sur cette page.
        if feuille is None:
            feuille = Image.new("RGBA", image.size)
        feuille.alpha_composite(image.crop((0, 0) + feuille.size))
    return feuille


def _heros(anim: str) -> Image.Image:                         # Une planche du héros d'exemple (hero1).
    fichiers = sorted(glob.glob(str(LPC / "personnages" / "hero1" / "standard" / anim / "*.png")))
    feuille = Image.open(fichiers[0]).convert("RGBA")
    for chemin in fichiers[1:]:
        feuille.alpha_composite(Image.open(chemin).convert("RGBA"))
    return feuille


PLANCHES: dict = {}                                           # Les planches, chargées une seule fois.


def planches() -> dict:
    if not PLANCHES:
        PLANCHES["kael"] = _planche(rivaux._recettes()["kael_A.png"], rivaux._recolorer)
        recettes = valcreux._recettes_humaines()
        for nom in ("brenna", "tomas", "garin", "elen"):
            PLANCHES[nom] = _planche(recettes[f"{nom}_A.png"], valcreux._recolorer)
        for anim in ("walk", "run", "jump", "idle", "slash"):
            PLANCHES[f"heros_{anim}"] = _heros(anim)
    return PLANCHES


def poser(toile, nom: str, sens: str, col: int, x: int, y: int, ombre: bool = True) -> None:
    """Pose un personnage, les pieds au point (x, y)."""
    image = planches()[nom].crop((col * 64, RANG[sens] * 64, col * 64 + 64, RANG[sens] * 64 + 64))
    if ombre:
        calque = Image.new("RGBA", toile.size)
        ImageDraw.Draw(calque).ellipse([x - 11, y - 4, x + 11, y + 3], fill=(0, 0, 0, 110))
        toile.alpha_composite(calque)
    toile.alpha_composite(image, (x - 32, y - 61))


def monstre(toile, sorte: str, sens: str, col: int, x: int, y: int) -> None:
    """Pose un monstre du jeu, les pieds au point (x, y)."""
    fichier = {"squelette": "squelette/skeleton_3.png", "araignee": "araignees/spider01.png", "chauve": "monstres_lpc/bat.png"}[sorte]
    feuille = Image.open(LPC / "monstres" / fichier).convert("RGBA")
    ligne = RANG[sens] + (8 if sorte == "squelette" else 0)   # Le squelette marche aux lignes 8 à 11.
    image = feuille.crop((col * 64, ligne * 64, col * 64 + 64, ligne * 64 + 64))
    calque = Image.new("RGBA", toile.size)
    ImageDraw.Draw(calque).ellipse([x - 10, y - 3, x + 10, y + 3], fill=(0, 0, 0, 100))
    toile.alpha_composite(calque)
    toile.alpha_composite(image, (x - 32, y - (56 if sorte != "chauve" else 66)))


# ================================================================== 2. LE DÉCOR DE LA CRYPTE
def toile_vide(couleur=(14, 11, 20, 255), l=L, h=H) -> Image.Image:
    return Image.new("RGBA", (l, h), couleur)


def teinte(base: tuple, ecart: int) -> tuple:                 # Une couleur un peu plus claire ou foncée.
    return tuple(max(0, min(255, c + ecart)) for c in base[:3]) + (255,)


def mur(d, x0: int, y0: int, x1: int, y1: int, graine: int = 1, base=(92, 84, 104)) -> None:
    """Un mur de grosses pierres avec joints, reflets, fissures et mousse."""
    h = random.Random(graine)
    d.rectangle([x0, y0, x1, y1], fill=(34, 28, 42, 255))
    y, rang = y0, 0
    while y < y1:
        x = x0 - (rang % 2) * 12
        while x < x1:
            large = h.randint(19, 30)
            c = teinte(base, h.randint(-12, 10))
            a, b, e, g = max(x + 1, x0), y + 1, min(x + large - 1, x1), min(y + 12, y1)
            if e > a and g > b:
                d.rectangle([a, b, e, g], fill=c)
                d.line([(a, b), (e, b)], fill=teinte(c, 22))              # Reflet en haut.
                d.line([(a, g), (e, g)], fill=teinte(c, -22))             # Ombre en bas.
                for _ in range(3):
                    d.point((h.randint(a, e), h.randint(b, g)), fill=teinte(c, -18))
                if h.random() < 0.12:                                     # Mousse.
                    for _ in range(14):
                        d.point((h.randint(a, min(e, a + 9)), h.randint(max(b, g - 4), g)), fill=(78, 128, 82, 255))
                if h.random() < 0.08:                                     # Fissure.
                    px = h.randint(a, e)
                    d.line([(px, b), (px + h.randint(-3, 3), b + 6), (px + h.randint(-4, 4), g)], fill=(36, 28, 44, 255))
            x += large
        y += 13
        rang += 1


def sol(d, y0: int = 92, graine: int = 2, y1: int = H) -> None:
    """Un dallage en légère perspective (dalles plus grandes devant), avec cailloux et poussière."""
    h = random.Random(graine)
    d.rectangle([0, y0, L, y1], fill=(36, 29, 38, 255))
    y, haut = y0, 9
    while y < y1:
        x = -h.randint(0, 20)
        while x < L:
            large = int(haut * 2.4) + h.randint(-4, 6)
            c = teinte((106, 92, 96), h.randint(-11, 9))
            d.rectangle([x + 1, y + 1, x + large - 1, y + haut - 1], fill=c)
            d.line([(x + 1, y + 1), (x + large - 1, y + 1)], fill=teinte(c, 18))
            for _ in range(large // 4):
                d.point((x + h.randint(1, large - 1), y + h.randint(2, max(2, haut - 1))), fill=teinte(c, -20))
            x += large
        y += haut
        haut += 2
    for _ in range(90):                                       # Petits cailloux.
        x, y = h.randint(0, L), h.randint(y0 + 2, y1 - 2)
        d.rectangle([x, y, x + h.randint(1, 2), y + 1], fill=teinte((138, 122, 118), h.randint(-30, 10)))


def pilier(d, x: int, y0: int, y1: int, large: int = 18) -> None:
    """Une colonne de pierre ronde."""
    for i in range(large):
        v = int(48 * math.sin(math.pi * (i + 2) / (large + 4))) - 18
        d.line([(x + i, y0), (x + i, y1)], fill=teinte((100, 92, 108), v))
    for y in range(y0 + 14, y1, 17):
        d.line([(x, y), (x + large - 1, y)], fill=(52, 44, 62, 255))
    for haut, bas in ((y0, y0 + 6), (y1 - 6, y1)):            # Chapiteau et base.
        d.rectangle([x - 3, haut, x + large + 2, bas], fill=(126, 116, 128, 255), outline=TRAIT)


def racine(d, points: list, gros: int = 4, lueurs: int = 5, graine: int = 3) -> None:
    """Une racine noueuse avec de petites feuilles qui luisent."""
    h = random.Random(graine)
    for i in range(len(points) - 1):
        g = max(1, gros - i)
        d.line([points[i], points[i + 1]], fill=(52, 34, 30, 255), width=g + 2)
        d.line([points[i], points[i + 1]], fill=(116, 80, 56, 255), width=g)
    for _ in range(lueurs):
        i = h.randrange(len(points) - 1)
        t = h.random()
        x = points[i][0] + (points[i + 1][0] - points[i][0]) * t + h.randint(-5, 5)
        y = points[i][1] + (points[i + 1][1] - points[i][1]) * t + h.randint(-4, 4)
        d.ellipse([x - 2, y - 1, x + 2, y + 1], fill=(92, 214, 172, 255))
        d.point((int(x), int(y)), fill=(206, 255, 232, 255))


def debris(d, x: int, y: int, n: int = 10, etendue: int = 22, graine: int = 4) -> None:
    """Un tas de blocs tombés."""
    h = random.Random(graine)
    for _ in range(n):
        cx, cy, r = x + h.randint(-etendue, etendue), y + h.randint(-6, 6), h.randint(2, 7)
        pts = [(cx - r, cy + r // 2), (cx - r // 2, cy - r // 2), (cx + r // 2, cy - r), (cx + r, cy), (cx + r // 2, cy + r // 2 + 1)]
        c = teinte((112, 100, 112), h.randint(-20, 20))
        d.polygon(pts, fill=c, outline=TRAIT)
        d.line([pts[1], pts[2]], fill=teinte(c, 30))


def os_et_toiles(d, graine: int = 5) -> None:
    """Des ossements au sol et des toiles d'araignée dans les coins : la crypte n'est jamais vide."""
    h = random.Random(graine)
    for x, y in ((28, 150), (282, 164), (66, 112), (250, 108)):
        d.ellipse([x, y, x + 7, y + 6], fill=(214, 204, 182, 255), outline=TRAIT)
        d.point((x + 2, y + 3), fill=TRAIT)
        d.point((x + 5, y + 3), fill=TRAIT)
        for _ in range(3):
            a, b = x + h.randint(-12, 16), y + h.randint(2, 10)
            d.line([(a, b), (a + h.randint(5, 9), b + h.randint(-3, 3))], fill=(190, 180, 160, 255), width=2)
    for cx, sens in ((0, 1), (L - 1, -1)):
        for a in range(5):
            d.line([(cx, 0), (cx + sens * (34 - a * 6), 6 + a * 8)], fill=(150, 150, 170, 255))
        for r in (10, 20, 30):
            d.arc([cx - r, -r, cx + r, r], 0 if sens == 1 else 90, 90 if sens == 1 else 180, fill=(150, 150, 170, 255))


def torche(toile, x: int, y: int, image: int = 0) -> None:    # La torche animée du jeu.
    feuille = Image.open(LPC / "donjons" / "torche_animee" / "animated_torch_0.png").convert("RGBA")
    l = feuille.width // 9
    toile.alpha_composite(feuille.crop((image * l, 0, image * l + l, feuille.height)), (x - l // 2, y - 8))


def eclairer(toile, lumieres: list, ambiance=(92, 84, 122)) -> Image.Image:
    """Assombrit la scène puis ajoute les lumières (x, y, rayon, couleur) : torches chaudes, racines vertes."""
    carte = Image.new("RGB", toile.size, ambiance)
    for x, y, r, couleur in lumieres:
        halo = Image.new("RGB", toile.size)
        d = ImageDraw.Draw(halo)
        for i in range(14, 0, -1):
            k = (1 - i / 15) ** 0.8
            ri = r * i / 14
            d.ellipse([x - ri, y - ri * 0.82, x + ri, y + ri * 0.82], fill=tuple(int(c * k) for c in couleur))
        carte = ImageChops.add(carte, halo)
    rendu = ImageChops.multiply(toile.convert("RGB"), carte)  # L'ombre...
    rendu = Image.blend(rendu, ImageChops.screen(rendu, ImageChops.multiply(rendu, carte)), 0.55)   # ... avec des couleurs vives.
    return rendu.convert("RGBA")


def poussiere(toile, x: int, y: int, l: int, h: int, n: int, graine: int = 6, couleur=(196, 180, 164), nuages: bool = True) -> None:
    """Des nuages de poussière et des grains qui volent."""
    r = random.Random(graine)
    calque = Image.new("RGBA", toile.size)
    d = ImageDraw.Draw(calque)
    for _ in range(n // 8 if nuages else 0):
        a, b, t = x + r.randint(0, l), y + r.randint(0, h), r.randint(4, 11)
        d.ellipse([a - t, b - t * 0.6, a + t, b + t * 0.6], fill=couleur + (55,))
    for _ in range(n):
        d.point((x + r.randint(0, l), y + r.randint(0, h)), fill=couleur + (210,))
    toile.alpha_composite(calque)


TORCHES = ((58, 46), (262, 46))                               # Les deux torches de la grande salle.
ORANGE, ORANGE_DOUX, VERT = (235, 150, 80), (170, 105, 60), (50, 150, 120)


def salle(porche: bool = False, x_porche: int = 160) -> Image.Image:
    """La grande salle du porche : mur, piliers, racines, ossements, torches ; le porche est en option."""
    t = toile_vide()
    d = ImageDraw.Draw(t)
    mur(d, 0, 0, L, 92)
    sol(d)
    d.rectangle([0, 92, L, 96], fill=(34, 27, 36, 255))       # Ombre au pied du mur.
    if porche:
        arche(t, x_porche)
    for x in (22, 280):
        pilier(d, x, 0, 100)
    racine(d, [(0, 8), (30, 22), (44, 48), (38, 78), (46, 98)], 5, 9, 1)
    racine(d, [(320, 14), (300, 30), (306, 60), (292, 92), (298, 112)], 5, 8, 2)
    racine(d, [(96, 0), (104, 14), (98, 30), (106, 40)], 3, 4, 3)
    os_et_toiles(d)
    for i, (x, y) in enumerate(TORCHES):
        torche(t, x + (24 if x < 160 else -24), y, i * 4)
    return t


def lumieres_salle(plus: list = []) -> list:
    return [(82, 48, 100, ORANGE), (238, 48, 100, ORANGE), (40, 96, 46, VERT), (298, 100, 46, VERT),
            (160, 140, 150, (70, 58, 66))] + plus


def arche(t: Image.Image, cx: int, dedans=None, demi: int = 46) -> None:
    """Le porche : un passage voûté en pierre, avec le couloir de sortie derrière (dedans = ce qu'on y voit)."""
    couloir = toile_vide((16, 12, 22, 255))
    d = ImageDraw.Draw(couloir)
    mur(d, cx - demi, 20, cx + demi, 92, 9, (62, 56, 76))         # Le fond du couloir...
    d.rectangle([cx - 14, 34, cx + 14, 92], fill=(12, 9, 18, 255))   # ... et le noir tout au bout.
    sol(d, 92, 8, 106)
    torche(couloir, cx - demi + 12, 50, 2)
    couloir = eclairer(couloir, [(cx - demi + 12, 52, 46, ORANGE)], (80, 74, 110))
    if dedans:
        dedans(couloir)
    forme = Image.new("L", t.size)
    m = ImageDraw.Draw(forme)
    m.pieslice([cx - demi, 14, cx + demi, 92], 180, 360, fill=255)
    m.rectangle([cx - demi, 53, cx + demi, 105], fill=255)
    t.paste(couloir, (0, 0), forme)
    d = ImageDraw.Draw(t)
    for a in range(180, 361, 15):                             # Les pierres de la voûte.
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        c2, s2 = math.cos(math.radians(a + 14)), math.sin(math.radians(a + 14))
        if a < 360:
            d.polygon([(cx + demi * c, 53 + 39 * s), (cx + (demi + 11) * c, 53 + 50 * s), (cx + (demi + 11) * c2, 53 + 50 * s2), (cx + demi * c2, 53 + 39 * s2)],
                      fill=teinte((138, 126, 136), (a // 15) % 3 * 9), outline=TRAIT)
    for x0 in (cx - demi - 11, cx + demi):                             # Les montants.
        for y in range(53, 104, 13):
            d.rectangle([x0, y, x0 + 11, y + 12], fill=teinte((132, 120, 130), (y // 13) % 2 * 12), outline=TRAIT)


def herse(t: Image.Image, cx: int, bas: int, l: int = 92, haut: int = 14, gros: int = 3, pas: int = 12, travers: int = 22) -> None:
    """La lourde herse de fer : ses pointes sont à la hauteur « bas » (haut du cadre = relevée)."""
    calque = Image.new("RGBA", t.size)
    d = ImageDraw.Draw(calque)
    x0, x1 = cx - l // 2, cx + l // 2
    for x in range(x0 + 5, x1 - 2, pas):
        d.rectangle([x - 1, 0, x + gros, bas - 7], fill=TRAIT)
        d.rectangle([x, 0, x + gros - 2, bas - 7], fill=(128, 124, 138, 255))
        d.line([(x, 0), (x, bas - 7)], fill=(196, 188, 190, 255))
        d.polygon([(x - 2, bas - 7), (x + gros + 1, bas - 7), (x + 1, bas)], fill=(168, 160, 168, 255), outline=TRAIT)
    for y in range(bas - 18, -20, -travers):
        d.rectangle([x0, y - 1, x1, y + gros], fill=TRAIT)
        d.rectangle([x0, y, x1, y + gros - 2], fill=(116, 110, 124, 255))
        d.line([(x0, y), (x1, y)], fill=(186, 178, 182, 255))
        for x in range(x0 + 5, x1 - 2, pas):
            d.point((x + 1, y + 1), fill=(236, 214, 160, 255))    # Les rivets.
    masque = Image.new("L", t.size)
    m = ImageDraw.Draw(masque)
    r = l // 2
    m.pieslice([cx - r, haut, cx + r, haut + r * 1.7], 180, 360, fill=255)
    m.rectangle([x0, haut + r * 0.85, x1, t.height], fill=255)
    t.paste(calque, (0, 0), ImageChops.multiply(calque.getchannel("A"), masque))


def groupe_derriere(c: Image.Image) -> None:                  # L'expédition, passée de l'autre côté, qui se retourne.
    for nom, x, y in (("garin", 165, 90), ("elen", 221, 90), ("brenna", 138, 104), ("kael", 193, 106), ("tomas", 248, 104)):
        poser(c, nom, "bas", 0, x, y)


# ================================================================== 3. LES PLANS LARGES
def _poser_recule(t: Image.Image, nom: str, sens: str, col: int, x: int, y: int, angle: int) -> None:
    """Pose un personnage penché en arrière qui recule, avec poussière et traits de recul."""
    sprite = planches()[nom].crop((col * 64, RANG[sens] * 64, col * 64 + 64, RANG[sens] * 64 + 64))
    penche = sprite.rotate(angle, resample=Image.NEAREST, expand=True)   # Corps penché en arrière.
    calque = Image.new("RGBA", t.size)
    ImageDraw.Draw(calque).ellipse([x - 12, y - 4, x + 12, y + 3], fill=(0, 0, 0, 110))
    t.alpha_composite(calque)
    t.alpha_composite(penche, (x - penche.width // 2, y - penche.height + 5))
    d = ImageDraw.Draw(t)
    cote = -1 if angle > 0 else 1                                        # Côté vers lequel il recule.
    for i in range(2):                                                   # Petits traits de mouvement.
        yy = y - 34 + i * 10
        d.line([(x + cote * 16, yy), (x + cote * 24, yy - 2)], fill=(214, 204, 196, 255))
    poussiere(t, x - 10, y - 5, 20, 7, 16, x + col)


def effondrement() -> Image.Image:
    t = salle(porche=True)
    d = ImageDraw.Draw(t)
    for x, y, r in ((120, 24, 11), (196, 46, 8), (92, 66, 7), (226, 14, 9), (150, 8, 6), (250, 82, 5)):
        d.line([(x - 3, y - r - 16), (x - 3, y - r - 3)], fill=(150, 138, 140, 255))      # Traînées de chute.
        d.line([(x + 4, y - r - 12), (x + 4, y - r - 2)], fill=(150, 138, 140, 255))
        d.polygon([(x - r, y), (x - r // 2, y - r), (x + r // 2, y - r + 2), (x + r, y + 1), (x + 2, y + r)], fill=(134, 120, 128, 255), outline=TRAIT)
        d.line([(x - r // 2, y - r), (x + r // 2, y - r + 2)], fill=(196, 180, 176, 255))
    debris(d, 118, 112, 12, 20, 11)
    debris(d, 232, 106, 9, 14, 12)
    # Le groupe sursaute et recule en pas décalés, corps penchés loin des pierres.
    _poser_recule(t, "tomas", "gauche", 5, 184, 136, -10)
    _poser_recule(t, "kael", "gauche", 7, 214, 132, -12)
    _poser_recule(t, "brenna", "droite", 3, 84, 148, 10)
    _poser_recule(t, "heros_jump", "droite", 2, 126, 152, 12)
    _poser_recule(t, "garin", "gauche", 2, 242, 150, -9)
    _poser_recule(t, "elen", "gauche", 6, 266, 140, -8)
    poussiere(t, 70, 60, 200, 80, 380)
    return eclairer(t, lumieres_salle())


def nid() -> Image.Image:
    t = salle()
    d = ImageDraw.Draw(t)
    trou = [(108, 92), (104, 62), (118, 46), (114, 30), (140, 20), (160, 28), (186, 18), (204, 38), (198, 54), (214, 68), (208, 92)]
    d.polygon(trou, fill=(7, 5, 12, 255))
    d.line(trou, fill=(176, 160, 162, 255), width=2)          # Le bord cassé du mur.
    racine(d, [(120, 40), (134, 58), (126, 76), (136, 92)], 3, 3, 8)
    racine(d, [(196, 36), (184, 52), (192, 70), (180, 92)], 3, 3, 9)
    debris(d, 106, 100, 14, 20, 13)
    debris(d, 214, 100, 14, 20, 14)
    for x, y in ((142, 40), (170, 34), (184, 62), (128, 68), (158, 58)):
        d.rectangle([x, y, x + 1, y + 1], fill=(255, 92, 70, 255))
        d.rectangle([x + 5, y, x + 6, y + 1], fill=(255, 92, 70, 255))
    monstre(t, "squelette", "bas", 2, 144, 104)
    monstre(t, "squelette", "bas", 5, 184, 98)
    monstre(t, "squelette", "droite", 3, 118, 122)
    monstre(t, "araignee", "bas", 1, 166, 126)
    monstre(t, "araignee", "droite", 3, 214, 122)
    monstre(t, "araignee", "bas", 4, 96, 112)
    for i, (x, y) in enumerate(((130, 76), (200, 62), (164, 44), (232, 88), (90, 68))):
        monstre(t, "chauve", ("bas", "gauche", "droite")[i % 3], 1 + i % 4, x, y + 18)
    poussiere(t, 90, 30, 140, 90, 260)
    lum = eclairer(t, lumieres_salle([(160, 66, 66, (120, 40, 40))]))
    d = ImageDraw.Draw(lum)
    for x, y in ((142, 40), (170, 34), (184, 62), (128, 68)):     # Les yeux restent allumés dans le noir.
        for dx in (0, 5):
            d.rectangle([x + dx, y, x + dx + 1, y + 1], fill=(255, 96, 66, 255))
    return lum


def fuite() -> Image.Image:
    t = salle(porche=True, x_porche=232)
    d = ImageDraw.Draw(t)
    debris(d, 112, 100, 10, 18, 15)
    # Ils courent vers le porche, de profil, Kael devant.
    for nom, col, x, y in (("kael", 2, 222, 110), ("brenna", 6, 190, 122), ("tomas", 3, 164, 137), ("elen", 7, 142, 119), ("garin", 2, 122, 150)):
        poser(t, nom, "droite", col, x, y)
        for i in range(3):                                    # Traits de vitesse.
            d.line([(x - 30 - i * 3, y - 34 + i * 11), (x - 14 - i * 3, y - 34 + i * 11)], fill=(214, 204, 196, 255))
        poussiere(t, x - 30, y - 6, 18, 8, 26, x)
    poser(t, "heros_slash", "gauche", 4, 90, 140)
    monstre(t, "squelette", "droite", 3, 38, 138)
    monstre(t, "squelette", "droite", 6, 44, 106)
    monstre(t, "araignee", "droite", 2, 42, 162)
    monstre(t, "chauve", "droite", 2, 66, 100)
    return eclairer(t, lumieres_salle([(232, 70, 56, ORANGE_DOUX), (74, 130, 40, (90, 70, 60))]))


def claquement(bas: int = 101, heros: bool = True) -> Image.Image:
    t = salle()
    arche(t, 193, groupe_derriere, 76)
    herse(t, 193, bas, l=152, pas=22, travers=52, gros=2)
    d = ImageDraw.Draw(t)
    for x in (112, 274):                                      # Les chaînes qui filent.
        for y in range(0, 44, 5):
            d.ellipse([x - 2, y, x + 2, y + 6], outline=(182, 172, 178, 255))
    for x, dy in ((124, 24), (262, 30), (193, -10)):          # Traits : la grille vient de claquer.
        d.line([(x, bas - dy), (x, bas - dy + 8)], fill=(236, 226, 216, 255))
    if heros:
        poser(t, "heros_run", "droite", 3, 62, 148)
        for i in range(3):
            d.line([(20 - i * 3, 114 + i * 11), (36 - i * 3, 114 + i * 11)], fill=(214, 204, 196, 255))
        poussiere(t, 22, 140, 34, 10, 50)
        monstre(t, "squelette", "droite", 2, 24, 162)
    poussiere(t, 126, 96, 134, 12, 120)
    return eclairer(t, lumieres_salle([(193, 70, 84, (96, 62, 42)), (70, 132, 46, (90, 70, 60))]))


def vagues() -> Image.Image:
    t = salle()
    arche(t, 160)
    herse(t, 160, 105)
    d = ImageDraw.Draw(t)
    for sorte, sens, col, x, y in (("squelette", "droite", 2, 98, 116), ("squelette", "gauche", 5, 222, 116), ("squelette", "droite", 6, 72, 138),
                                   ("squelette", "gauche", 1, 252, 140), ("araignee", "droite", 1, 112, 152), ("araignee", "gauche", 4, 206, 154),
                                   ("squelette", "droite", 4, 36, 164), ("araignee", "gauche", 2, 284, 166), ("chauve", "droite", 3, 112, 84),
                                   ("chauve", "gauche", 1, 214, 78)):
        monstre(t, sorte, sens, col, x, y)
    poser(t, "heros_slash", "bas", 3, 160, 130)
    d.arc([130, 92, 196, 144], 300, 70, fill=(255, 244, 214, 255), width=2)     # La lame fend l'air...
    d.line([(171, 114), (189, 99)], fill=TRAIT, width=4)                        # ... une épée de milice émoussée.
    d.line([(172, 113), (188, 100)], fill=(214, 220, 232, 255), width=2)
    d.line([(169, 110), (176, 118)], fill=(196, 152, 78, 255), width=2)
    poussiere(t, 40, 130, 240, 40, 160)
    return eclairer(t, lumieres_salle([(160, 118, 58, (120, 96, 80))]))


def dallage() -> Image.Image:
    t = salle()
    d = ImageDraw.Draw(t)
    centre = (160, 138)
    trou = [(116, 128), (134, 118), (150, 124), (178, 114), (204, 126), (196, 140), (212, 156), (184, 160), (168, 176), (142, 164), (118, 166), (126, 148)]
    d.polygon(trou, fill=(8, 7, 16, 255))
    d.line(trou + [trou[0]], fill=(30, 22, 30, 255), width=3)
    for pts, c in ((((124, 134), (142, 128), (148, 140), (130, 146)), 96), (((180, 124), (198, 130), (188, 140), (176, 134)), 108),
                   (((146, 156), (166, 152), (170, 166), (152, 168)), 90), (((182, 150), (204, 154), (196, 164)), 100),
                   (((126, 158), (140, 156), (136, 172)), 84)):   # Les dalles qui basculent.
        d.polygon(pts, fill=(c + 14, c, c + 6, 255), outline=TRAIT)
        d.line(pts[:2], fill=(c + 70, c + 56, c + 56, 255))
    h = random.Random(21)
    for a in range(0, 360, 36):                               # Les fissures qui courent.
        x, y = centre[0] + 46 * math.cos(math.radians(a)), centre[1] + 24 * math.sin(math.radians(a))
        for _ in range(3):
            nx = x + 16 * math.cos(math.radians(a)) + h.randint(-7, 7)
            ny = y + 9 * math.sin(math.radians(a)) + h.randint(-5, 5)
            d.line([(x, y), (nx, ny)], fill=(20, 13, 20, 255), width=2)
            x, y = nx, ny
    poser(t, "heros_jump", "bas", 4, 160, 138, ombre=False)   # Il perd l'équilibre, bras écartés.
    monstre(t, "squelette", "droite", 2, 78, 140)
    monstre(t, "squelette", "gauche", 5, 248, 146)
    monstre(t, "araignee", "droite", 3, 96, 168)
    poussiere(t, 100, 100, 130, 70, 260)
    return eclairer(t, lumieres_salle([(160, 154, 44, VERT), (160, 118, 46, (110, 90, 76))]))


def chute() -> Image.Image:
    """Le grand décor spécial : un puits sans fond, les racines lumineuses en bas."""
    t = toile_vide((9, 9, 22, 255))
    d = ImageDraw.Draw(t)
    for y in range(H):                                        # Du noir vers le vert d'en bas.
        k = (y / H) ** 2
        d.line([(0, y), (L, y)], fill=(int(9 + 14 * k), int(9 + 64 * k), int(22 + 58 * k), 255))
    h = random.Random(31)
    for couche, (large, base) in enumerate(((112, (52, 46, 74)), (86, (76, 66, 94)), (54, (104, 92, 114)))):
        for cote in (-1, 1):                                  # Trois profondeurs de rochers de chaque côté.
            bord = 0 if cote < 0 else L
            pts = [(bord, -4)]
            for y in range(-4, H + 20, 14):
                pts.append((bord - cote * (large + h.randint(-14, 14)), y))
            pts.append((bord, H + 4))
            d.polygon(pts, fill=base + (255,))
            d.line(pts[1:-1], fill=teinte(base, 34), width=1)
            for _ in range(34):
                x = bord - cote * h.randint(4, large - 12)
                y = h.randint(0, H)
                d.line([(x, y), (x + h.randint(5, 12), y + h.randint(-2, 2))], fill=teinte(base, -20), width=2)
    racine(d, [(0, 40), (40, 56), (74, 92), (86, 140), (110, 180)], 6, 14, 41)
    racine(d, [(320, 20), (276, 50), (258, 96), (236, 124), (214, 180)], 6, 14, 42)
    racine(d, [(0, 150), (40, 146), (86, 162), (150, 178)], 4, 10, 43)
    racine(d, [(320, 140), (280, 150), (230, 170), (170, 180)], 4, 10, 44)
    for _ in range(46):                                       # Les traits de vitesse : on tombe.
        x, y = h.randint(70, 250), h.randint(0, 150)
        d.line([(x, y), (x, y + h.randint(8, 26))], fill=(120, 140, 178, 255))
    # La herse, tout en haut, très loin : un petit carré de lumière.
    d.rectangle([146, 2, 174, 20], fill=(236, 158, 82, 255), outline=(70, 50, 56, 255))
    for x in range(151, 174, 6):
        d.line([(x, 3), (x, 19)], fill=(40, 26, 30, 255))
    d.line([(147, 11), (173, 11)], fill=(40, 26, 30, 255))
    for x, y, r in ((118, 40, 6), (206, 62, 9), (96, 100, 4), (224, 140, 6), (132, 140, 3), (188, 30, 4)):
        d.polygon([(x - r, y), (x - r // 2, y - r), (x + r, y - r // 3), (x + r // 2, y + r)], fill=(128, 116, 132, 255), outline=TRAIT)
    heros_en_chute(t)
    poussiere(t, 90, 20, 140, 130, 120, 7, (170, 210, 200), False)
    return eclairer(t, [(160, 10, 54, ORANGE), (160, 96, 90, (150, 140, 160)), (50, 150, 110, VERT), (270, 140, 110, VERT), (160, 190, 130, VERT)], (112, 110, 150))


def zoom(t: Image.Image, cx: int, cy: int, k: int) -> Image.Image:
    """La caméra s'approche : on garde un morceau autour de (cx, cy), agrandi k fois (pixels nets)."""
    l, h = L // k, H // k
    x, y = max(0, min(L - l, cx - l // 2)), max(0, min(H - h, cy - h // 2))
    return t.crop((x, y, x + l, y + h)).resize((L, H), Image.NEAREST)


# ================================================================== 4. LES GROS PLANS (dessinés exprès, en plus grand)
# Chaque matière a ses tons : (contour, ombre forte, ombre, base, lumière), pris sur les couleurs des vrais sprites.
PEAU_CLAIRE = ((112, 46, 44), (176, 100, 88), (228, 164, 124), (246, 204, 172), (254, 230, 208))   # Kael et Brenna.
PEAU_AMBRE = ((68, 37, 39), (127, 76, 49), (174, 107, 63), (211, 139, 89), (240, 178, 122))        # Le héros d'exemple.
OR_CHEVEUX = ((51, 19, 19), (117, 56, 26), (172, 93, 31), (224, 158, 43), (252, 207, 86))          # La mèche blonde de Kael.
VERT_CAPUCHE = ((9, 19, 29), (8, 40, 40), (10, 57, 29), (24, 82, 8), (58, 120, 26))               # La capuche de Brenna.
BRUN_CHEVEUX = ((22, 7, 1), (49, 18, 16), (75, 43, 19), (112, 67, 37), (154, 111, 55))            # Sa frange.
NOIR_CHEVEUX = ((0, 0, 0), (8, 10, 10), (16, 20, 20), (30, 34, 40), (58, 58, 74))                 # La boule de cheveux du héros.
BLEU_KAEL = ((24, 7, 22), (40, 30, 65), (50, 45, 106), (60, 73, 173), (70, 106, 201))             # Les manches et la cape de Kael.
CUIR = ((24, 7, 22), (51, 30, 20), (75, 43, 19), (112, 67, 37), (154, 111, 55))                   # Le plastron de cuir.
CREME = ((39, 25, 32), (128, 112, 108), (196, 181, 159), (229, 230, 199), (255, 255, 240))        # La chemise du héros.
PANTALON = ((33, 20, 31), (58, 46, 56), (77, 62, 70), (110, 92, 96), (149, 128, 128))             # Son pantalon.
BOTTE = ((20, 14, 24), (34, 30, 44), (48, 41, 55), (82, 76, 76), (112, 106, 100))                 # Ses bottes.
CHAUD, FROID = (255, 150, 60), (70, 130, 240)                 # La torche (à gauche) et la lueur bleue (à droite).


def _melange(a: tuple, b: tuple, part: float) -> tuple:       # Mélange deux couleurs.
    return tuple(int(x + (y - x) * part) for x, y in zip(a[:3], b[:3])) + (255,)


def _decale(masque: Image.Image, dx: int, dy: int) -> Image.Image:   # Le même masque, déplacé (sans revenir de l'autre côté).
    autre = Image.new("L", masque.size)
    autre.paste(masque, (dx, dy))
    return autre


def volume(t: Image.Image, forme, tons: tuple, s: int = 7, contour: bool = True, reflets: bool = True) -> Image.Image:
    """Peint une forme (liste de points ou masque) avec du relief : lumière à gauche, ombres à droite, reflets chaud et bleu."""
    if isinstance(forme, list):
        masque = Image.new("L", t.size)
        ImageDraw.Draw(masque).polygon(forme, fill=255)
    else:
        masque = forme
    plein = Image.new("RGBA", t.size, tons[3] + (255,))
    def peindre(dx: int, dy: int, couleur: tuple) -> None:    # La partie de la forme qui n'est pas sous sa copie décalée.
        plein.paste(Image.new("RGBA", t.size, couleur), (0, 0), ImageChops.subtract(masque, _decale(masque, dx, dy)))
    peindre(s // 2 + 1, s // 2 + 1, tons[4] + (255,))        # La lumière, en haut à gauche.
    peindre(-s, -s // 2, tons[2] + (255,))                    # L'ombre, à droite et en bas.
    peindre(-max(2, s // 3), -max(1, s // 6), tons[1] + (255,))   # L'ombre forte, au bord.
    if reflets:
        peindre(2, 0, _melange(tons[4], CHAUD, 0.45))         # Le bord éclairé par la torche.
        peindre(-2, 0, _melange(tons[2], FROID, 0.45))        # Le bord éclairé par la lueur bleue.
    if contour:                                               # Un contour de couleur (jamais noir pur).
        interieur = masque.filter(ImageFilter.MinFilter(3))
        plein.paste(Image.new("RGBA", t.size, tons[0] + (255,)), (0, 0), ImageChops.subtract(masque, interieur))
    t.paste(plein, (0, 0), masque)
    return masque


def membre(t: Image.Image, points: list, large: int, tons: tuple, s: int = 4) -> None:
    """Un bras, une jambe ou un doigt : un trait épais aux bouts ronds, avec du relief."""
    masque = Image.new("L", t.size)
    d = ImageDraw.Draw(masque)
    d.line(points, fill=255, width=large, joint="curve")
    r = large / 2 - 0.5
    for x, y in points:
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    volume(t, masque, tons, s)


def meches(t: Image.Image, liste: list, tons: tuple) -> None:  # Des mèches ombrées, chacune avec son reflet.
    d = ImageDraw.Draw(t)
    for forme, brillant in liste:
        volume(t, forme, tons, 6, reflets=False)
        d = ImageDraw.Draw(t)
        d.line(brillant, fill=tons[4] + (255,), width=2)
        d.line([(x + 3, y + 1) for x, y in brillant[:-1]], fill=_melange(tons[4], (255, 255, 220), 0.4), width=1)


def goutte(d, x: float, y: float) -> None:                    # Une goutte de sueur.
    d.polygon([(x, y - 6), (x + 3, y), (x, y + 3), (x - 3, y)], fill=(196, 232, 250, 255), outline=(70, 110, 150, 255))
    d.point((x - 1, y - 1), fill=(255, 255, 255, 255))


def _oeil(t, cx: int, cy: int, l: int, o: dict) -> None:
    """Un grand œil. o : ouvert (0 à 1), iris, regard (dx, dy), pupille, haut_int (sourcil, côté nez), cote, peau, poil."""
    k = l / 60
    d = ImageDraw.Draw(t)
    peau = o["peau"]
    ouv, cote = o["ouvert"], o["cote"]                        # cote : -1 œil à gauche de l'image, 1 à droite.
    haut, bas = 17 * k * ouv, 12 * k
    pts_haut = [(cx - 30 * k + 60 * k * i / 12, cy - haut * math.sin(math.pi * i / 12) ** 0.8) for i in range(13)]
    pts_bas = [(cx + 30 * k - 60 * k * i / 12, cy + bas * min(1, ouv + 0.25) * math.sin(math.pi * i / 12)) for i in range(13)]
    d.line([(x, y - 6 * k) for x, y in pts_haut[1:12]], fill=peau[2] + (255,), width=max(2, round(5 * k)))   # L'ombre de l'arcade.
    masque = Image.new("L", t.size)
    ImageDraw.Draw(masque).polygon(pts_haut + pts_bas, fill=255)
    globe = Image.new("RGBA", t.size)
    g = ImageDraw.Draw(globe)
    g.rectangle([cx - 32 * k, cy - 20 * k, cx + 32 * k, cy + 16 * k], fill=(240, 236, 234, 255))
    g.rectangle([cx - 32 * k, cy - 20 * k, cx + 32 * k, cy - haut + 6 * k], fill=(180, 170, 196, 255))     # Ombre de la paupière.
    g.rectangle([cx + 18 * k, cy - 20 * k, cx + 32 * k, cy + 16 * k], fill=(196, 206, 236, 255))           # Le coin bleuté.
    ix, iy, r = cx + o["regard"][0] * k, cy + o["regard"][1] * k, o.get("rayon", 13) * k
    iris = o["iris"]
    g.ellipse([ix - r, iy - r, ix + r, iy + r], fill=teinte(iris, -60), outline=(24, 30, 60, 255))
    g.ellipse([ix - r + 2 * k, iy - r + 3 * k, ix + r - 2 * k, iy + r - 2 * k], fill=iris + (255,))
    g.ellipse([ix - r + 4 * k, iy + 2 * k, ix + r - 4 * k, iy + r - 2 * k], fill=teinte(iris, 46))
    p = o.get("pupille", 5) * k
    g.ellipse([ix - p, iy - p, ix + p, iy + p], fill=(24, 16, 30, 255))
    g.rectangle([ix - 7 * k, iy - 7 * k, ix - 3 * k, iy - 4 * k], fill=(255, 236, 200, 255))   # L'éclat de la torche...
    g.rectangle([ix + 4 * k, iy + 4 * k, ix + 6 * k, iy + 6 * k], fill=(190, 220, 255, 255))   # ... et le bleu.
    t.paste(globe, (0, 0), masque)
    d.line(pts_haut, fill=peau[0] + (255,), width=max(2, round(4 * k)))                         # La paupière et les cils.
    bout = pts_haut[0] if cote < 0 else pts_haut[-1]
    d.line([bout, (bout[0] + cote * 6 * k, bout[1] - 3 * k)], fill=peau[0] + (255,), width=max(1, round(3 * k)))
    d.line(pts_bas[2:11], fill=peau[1] + (255,), width=1)
    d.line([(x, y - 7 * k) for x, y in pts_haut[2:11]], fill=peau[1] + (255,), width=1)         # Le pli.
    d.line([(x, y + 4 * k) for x, y in pts_bas[3:10]], fill=peau[2] + (255,), width=1)          # Le cerne.
    interieur, exterieur = cx - cote * 27 * k, cx + cote * 30 * k                               # Le sourcil.
    yi, ye = cy - (29 + o["haut_int"]) * k, cy - 27 * k
    d.polygon([(interieur, yi - 3 * k), (cx, (yi + ye) / 2 - 7 * k), (exterieur, ye), (cx, (yi + ye) / 2 - 2 * k), (interieur, yi + 3 * k)], fill=o["poil"] + (255,))


def bande_yeux(qui: str) -> Image.Image:
    """Le gros plan des yeux : une bande en travers de l'écran, du noir autour."""
    fiche = {
        "kael": dict(peau=PEAU_CLAIRE, iris=(70, 106, 201), poil=(172, 93, 31), ouvert=1.0, pupille=3.2, haut_int=9, regard=(0, -2)),
        "heros": dict(peau=PEAU_AMBRE, iris=(70, 160, 200), poil=(16, 20, 20), ouvert=0.82, pupille=5, haut_int=-7, regard=(0, 0)),
    }[qui]
    peau = fiche["peau"]
    t = toile_vide((8, 6, 12, 255))
    bande = toile_vide(peau[3] + (255,))
    for y in range(46, 135):                                  # Quatre tons : torche à gauche, lueur bleue à droite.
        for x in range(L):
            v = x + (y - 90) * 0.35 + (x * 7 + y * 3) % 4 * 2  # Un léger tramé entre les tons.
            if v < 52:
                c = _melange(peau[4], CHAUD, 0.22)
            elif v < 112:
                c = _melange(peau[3], CHAUD, 0.08)
            elif v < 232:
                c = peau[3] + (255,)
            elif v < 280:
                c = _melange(peau[2], FROID, 0.12)
            else:
                c = _melange(peau[1], FROID, 0.38)
            bande.putpixel((x, y), c)
    volume(bande, [(154, 62), (162, 62), (170, 108), (164, 118), (150, 118), (146, 110), (153, 104)], peau, 6, contour=False, reflets=False)   # Le nez.
    for cx, cote in ((96, -1), (222, 1)):
        _oeil(bande, cx, 96, 66, dict(fiche, cote=cote))
    d = ImageDraw.Draw(bande)
    if qui == "kael":                                         # Sa mèche blonde lisse, qui balaie vers la droite.
        d.line([(66, 56), (92, 48), (150, 52), (206, 60), (256, 84), (292, 126)], fill=peau[2] + (255,), width=7)   # Son ombre.
        meches(bande, [
            ([(-4, 40), (86, 40), (48, 54), (24, 74), (14, 100), (8, 134), (-4, 134)], [(52, 46), (22, 66), (8, 104)]),
            ([(70, 40), (326, 40), (326, 134), (304, 134), (300, 112), (268, 80), (222, 62), (160, 52), (112, 52)], [(100, 46), (190, 48), (262, 68), (304, 108)]),
            ([(110, 40), (250, 40), (298, 84), (306, 122), (262, 72), (204, 54)], [(140, 44), (232, 52), (290, 90)]),
        ], OR_CHEVEUX)
        d = ImageDraw.Draw(bande)
        for x, y in ((44, 92), (58, 118), (276, 116)):
            goutte(d, x, y)
        d.line([(200, 66), (222, 70), (250, 79)], fill=PEAU_CLAIRE[0] + (255,), width=4)        # L'autre sourcil, sous la mèche.
    else:                                                     # La boule noire et lisse de ses cheveux, comme sur son sprite.
        forme = [(-4, 40), (324, 40), (324, 100), (304, 66), (270, 56), (200, 53), (120, 53), (50, 56), (18, 66), (-4, 100)]
        d.line([(18, 70), (50, 60), (120, 57), (200, 57), (270, 60), (306, 70)], fill=peau[2] + (255,), width=5)
        volume(bande, forme, NOIR_CHEVEUX, 8)
        d = ImageDraw.Draw(bande)
        h = random.Random(5)
        for _ in range(70):
            x, y = h.randint(6, 210), h.randint(46, 51)
            d.point((x, y), fill=NOIR_CHEVEUX[4] + (255,))
        d.line([(252, 114), (262, 121)], fill=(150, 58, 50, 255), width=2)      # Une égratignure.
    t.paste(bande.crop((0, 46, L, 135)), (0, 46))
    d = ImageDraw.Draw(t)
    for y in (43, 135):
        d.rectangle([0, y, L, y + 2], fill=(214, 172, 92, 255))
    return t


def barreaux_devant(t: Image.Image, xs: tuple, large: int = 13, traverse: int = None) -> None:
    """De gros barreaux de fer au premier plan (dans le gros plan)."""
    d = ImageDraw.Draw(t)
    for x in xs:
        d.rectangle([x, 0, x + large, H], fill=(52, 44, 62, 255), outline=(22, 16, 30, 255))
        d.line([(x + 2, 0), (x + 2, H)], fill=(214, 150, 104, 255), width=2)          # Reflet de torche...
        d.line([(x + 4, 0), (x + 4, H)], fill=(122, 104, 116, 255), width=2)
        d.line([(x + large - 2, 0), (x + large - 2, H)], fill=(78, 110, 172, 255), width=2)   # ... et reflet bleu.
    if traverse is not None:
        d.rectangle([0, traverse, L, traverse + large], fill=(56, 48, 66, 255), outline=(22, 16, 30, 255))
        d.line([(0, traverse + 2), (L, traverse + 2)], fill=(188, 148, 128, 255), width=2)
        for x in xs:
            d.ellipse([x + 3, traverse + 3, x + large - 3, traverse + large - 3], fill=(176, 160, 140, 255), outline=TRAIT)


def _fond_mur(graine: int, lumiere: list) -> Image.Image:
    t = toile_vide()
    mur(ImageDraw.Draw(t), 0, 0, L, H, graine)
    return eclairer(t, lumiere, (64, 58, 92))


def buste(t: Image.Image, qui: str, cx: int = 160, cy: int = 96, e: float = 1.0, peur: bool = False) -> None:
    """La tête et les épaules d'un personnage, avec la coiffure, les couleurs et les habits de son sprite."""
    def pts(*liste):                                          # Les points sont écrits pour une tête centrée en (160, 96), échelle 1.
        return [(cx + (x - 160) * e, cy + (y - 96) * e) for x, y in liste]
    s = max(3, round(9 * e))                                  # L'épaisseur des ombres.
    fiche = {
        "brenna": dict(peau=PEAU_CLAIRE, iris=(72, 190, 40), poil=(75, 43, 19), ouvert=0.34, pupille=5, haut_int=8, regard=(-2, 9)),
        "kael": dict(peau=PEAU_CLAIRE, iris=(70, 106, 201), poil=(172, 93, 31), ouvert=1.0, pupille=3.2, haut_int=10, regard=(6, 0)),
        "heros": dict(peau=PEAU_AMBRE, iris=(70, 160, 200), poil=(16, 20, 20), ouvert=0.95, pupille=4.6, haut_int=4, regard=(0, -1)),
    }[qui]
    if peur:                                                  # Terrifié : yeux ronds, pupilles minuscules, regard vers le héros.
        fiche.update(ouvert=1.15, pupille=2.2, rayon=9, haut_int=14, regard=(-5, 0))
    peau = fiche["peau"]
    d = ImageDraw.Draw(t)
    # Ce qui est derrière la tête.
    if qui == "heros":                                        # La grande boule lisse de cheveux noirs.
        masque = Image.new("L", t.size)
        ImageDraw.Draw(masque).ellipse(pts((88, 4), (232, 122)), fill=255)
        volume(t, masque, NOIR_CHEVEUX, s + 5)
    if qui == "kael":                                         # La masse dorée, lisse, et les mèches brunes près de la mâchoire.
        meches(t, [(pts((112, 100), (100, 118), (84, 134), (108, 130), (102, 148), (124, 136), (126, 110)), pts((110, 112), (96, 128))),
                   (pts((208, 100), (222, 118), (238, 130), (216, 130), (222, 146), (198, 136), (196, 110)), pts((210, 112), (224, 126)))],
               ((51, 19, 19), (85, 43, 21), (117, 80, 45), (172, 93, 31), (224, 158, 43)))
        volume(t, pts((100, 112), (96, 80), (102, 50), (118, 30), (140, 20), (164, 18), (190, 24), (212, 40), (224, 64), (228, 96), (224, 116)), OR_CHEVEUX, s + 3)
    if qui == "brenna":                                       # La capuche verte et la cape sur les épaules.
        volume(t, pts((66, 200), (84, 150), (96, 118), (90, 80), (98, 48), (118, 24), (146, 10), (176, 10), (204, 24), (224, 48), (230, 82),
                      (224, 120), (238, 150), (256, 200)), VERT_CAPUCHE, s + 5)
        volume(t, pts((106, 132), (102, 72), (116, 44), (138, 30), (182, 30), (206, 46), (218, 74), (214, 132), (186, 164), (136, 164)), 
               ((9, 19, 29), (5, 20, 24), (7, 28, 30), (8, 42, 30), (10, 57, 29)), s, reflets=False)          # L'intérieur, dans l'ombre.
    # Les habits.
    if qui == "kael":                                         # Cape et manches bleues, plastron de cuir, ceinture : comme son sprite.
        volume(t, pts((70, 210), (88, 168), (120, 150), (200, 150), (232, 168), (250, 210)), BLEU_KAEL, s)
        volume(t, pts((122, 210), (124, 158), (144, 150), (160, 162), (176, 150), (196, 158), (198, 210)), CUIR, s)
    if qui == "heros":
        volume(t, pts((88, 210), (98, 172), (126, 152), (160, 166), (194, 152), (222, 172), (232, 210)), CREME, s)
    if qui == "brenna":
        volume(t, pts((124, 210), (132, 160), (160, 172), (188, 160), (196, 210)), CUIR, s)
    # Le cou et le visage.
    volume(t, pts((142, 130), (178, 130), (180, 164), (160, 170), (140, 164)), (peau[0], peau[1], peau[1], peau[2], peau[2]), s, reflets=False)
    visage_ = pts((110, 72), (120, 50), (140, 38), (160, 36), (180, 38), (200, 50), (210, 72), (211, 100), (206, 120), (192, 138), (176, 150),
                  (160, 154), (144, 150), (128, 138), (114, 120), (109, 100))
    volume(t, visage_, peau, s + 4)
    d = ImageDraw.Draw(t)
    for x in (123, 197):                                      # Le rose des pommettes.
        d.ellipse(pts((x - 9, 108), (x + 9, 116)), fill=_melange(peau[3], (224, 96, 90), 0.22 if qui != "brenna" else 0.42))
    for x, cote in ((136, -1), (184, 1)):
        ox, oy = pts((x, 92))[0]
        _oeil(t, ox, oy, round(40 * e), dict(fiche, cote=cote))
    d = ImageDraw.Draw(t)
    volume(t, pts((158, 96), (162, 96), (167, 115), (162, 120), (154, 119), (152, 115), (158, 112)), peau, max(2, s // 2), contour=False, reflets=False)  # Le nez.
    d = ImageDraw.Draw(t)
    bouche = lambda *l: d.line(pts(*l), fill=peau[0] + (255,), width=max(1, round(2 * e)))
    if qui == "brenna":
        bouche((149, 136), (156, 133), (165, 133), (172, 137))                  # La bouche qui tombe.
        d.line(pts((154, 138), (166, 138)), fill=peau[2] + (255,), width=2)
    elif qui == "kael":
        if peur:                                              # Bouche crispée et tremblante (différente de la panique en O).
            bouche((149, 137), (156, 134), (165, 136), (172, 134))
            d.line(pts((153, 140), (167, 139)), fill=peau[1] + (255,), width=1)
        else:
            volume(t, pts((150, 131), (156, 127), (165, 127), (172, 132), (168, 145), (160, 148), (153, 144)),
                   ((112, 46, 44), (54, 16, 24), (72, 22, 30), (92, 32, 36), (120, 50, 52)), 4, reflets=False)          # Bouche ouverte : il a peur.
            d = ImageDraw.Draw(t)
            d.line(pts((154, 130), (168, 130)), fill=(240, 232, 224, 255), width=max(1, round(3 * e)))
    else:
        bouche((148, 137), (157, 134), (165, 134), (173, 137))                  # Lèvres serrées.
        d.line(pts((153, 141), (168, 141)), fill=peau[1] + (255,), width=1)
    # Les cheveux devant.
    if qui == "kael":                                         # La grande mèche lisse, de la raie vers la droite ; un petit pan à gauche.
        d.line(pts((112, 78), (132, 56), (146, 44), (166, 66), (192, 78), (208, 96)), fill=peau[2] + (255,), width=max(2, round(5 * e)))
        meches(t, [
            (pts((146, 20), (122, 30), (104, 54), (100, 92), (104, 112), (112, 84), (126, 62), (144, 46), (150, 30)), pts((136, 32), (114, 56), (106, 90))),
            (pts((144, 22), (182, 20), (210, 36), (224, 64), (228, 100), (236, 124), (216, 108), (208, 92), (192, 74), (170, 62), (152, 46)),
             pts((156, 30), (188, 40), (212, 68), (222, 108))),
            (pts((148, 34), (176, 44), (200, 66), (214, 98), (192, 76), (168, 64), (156, 50)), pts((158, 44), (184, 60), (204, 86))),
        ], OR_CHEVEUX)
        ImageDraw.Draw(t).line(pts((171, 68 if not peur else 63), (184, 69 if not peur else 68), (197, 74)), fill=PEAU_CLAIRE[0] + (255,), width=max(2, round(3 * e)))
    if qui == "brenna":                                       # La frange brune balayée, puis le bord de la capuche.
        meches(t, [(pts((128, 40), (168, 34), (200, 46), (210, 76), (188, 62), (160, 66), (134, 76), (116, 92), (110, 74), (114, 56)),
                    pts((164, 42), (136, 56), (116, 78))),
                   (pts((160, 36), (196, 44), (212, 66), (212, 96), (198, 70), (176, 52)), pts((172, 42), (198, 60), (208, 84)))], BRUN_CHEVEUX)
        membre(t, pts((110, 134), (100, 104), (100, 70), (114, 44), (138, 28), (182, 28), (206, 44), (220, 70), (220, 104), (210, 134)),
               max(6, round(13 * e)), VERT_CAPUCHE, s)
        volume(t, pts((110, 130), (134, 158), (160, 170), (186, 158), (210, 130), (226, 152), (196, 178), (160, 188), (124, 178), (94, 152)), VERT_CAPUCHE, s)
    if qui == "heros":                                        # Le front : la ligne droite de ses cheveux, comme sur le sprite.
        d.line(pts((112, 70), (128, 60), (160, 57), (192, 60), (208, 70)), fill=peau[2] + (255,), width=max(2, round(5 * e)))
        volume(t, pts((106, 92), (100, 54), (120, 28), (160, 18), (200, 28), (220, 54), (214, 92), (206, 66), (188, 55), (160, 52), (132, 55), (114, 66)),
               NOIR_CHEVEUX, s, contour=False, reflets=False)
        d = ImageDraw.Draw(t)
        h = random.Random(9)
        for _ in range(150):                                  # Le grain de ses cheveux.
            a, r = h.uniform(3.3, 5.6), h.uniform(0.45, 0.93)
            x, y = pts((160 + 74 * r * math.cos(a), 69 + 65 * r * math.sin(a)))[0]
            if y < pts((160, 52))[0][1]:
                d.point((x, y), fill=NOIR_CHEVEUX[4] + (255,))
        d.line(pts((196, 108), (206, 116)), fill=(150, 58, 50, 255), width=2)
        for x in (107, 213):                                  # Les oreilles.
            oreille = Image.new("L", t.size)
            ImageDraw.Draw(oreille).ellipse(pts((x - 7, 88), (x + 7, 112)), fill=255)
            volume(t, oreille, peau, 4)
            ImageDraw.Draw(t).line(pts((x, 94), (x + (2 if x < 160 else -2), 104)), fill=peau[1] + (255,), width=2)
    d = ImageDraw.Draw(t)
    if qui == "kael":
        for x, y in ((118, 80), (204, 112), (128, 126)):
            goutte(d, *pts((x, y))[0])


def visage(qui: str) -> Image.Image:
    """Un grand visage dessiné exprès : brenna (honte), kael (panique), heros (derrière les barreaux)."""
    t = _fond_mur({"brenna": 51, "kael": 52, "heros": 53}[qui], [(40, 60, 150, ORANGE), (300, 150, 110, VERT)])
    buste(t, qui, 160, 92 if qui != "kael" else 90, 1.0)
    return t


def _main_serree(t: Image.Image, x: int, y: int, peau: tuple) -> None:
    """Quatre doigts repliés autour d'un barreau ou d'un manche, avec le pouce."""
    for i in range(4):
        yy = y + i * 9 + 5
        membre(t, [(x + 5, yy), (x + 24 - (i == 3) * 3, yy + 1)], 10, peau, 4)
    membre(t, [(x + 1, y + 38), (x - 4, y + 28), (x + 8, y + 22)], 11, peau, 4)   # Le pouce.


def brenna_baisse() -> Image.Image:
    t = visage("brenna")
    ombre = Image.new("RGBA", t.size)                         # L'ombre de la herse passe sur son visage.
    d = ImageDraw.Draw(ombre)
    for x in range(96, 260, 46):
        d.polygon([(x, 0), (x + 12, 0), (x - 22, H), (x - 34, H)], fill=(20, 12, 48, 78))
    t.alpha_composite(ombre)
    barreaux_devant(t, (30, 272))
    return t


def kael_panique() -> Image.Image:
    t = visage("kael")
    vertige = Image.new("RGBA", t.size)                       # Traits de vertige discrets sur les bords.
    d = ImageDraw.Draw(vertige)
    for y, x in ((32, 10), (70, 22), (108, 10), (144, 24), (44, 286), (92, 278), (134, 288)):
        d.line([(x, y), (x + 22, y)], fill=(214, 204, 198, 82), width=1)
    t.alpha_composite(vertige)
    return t


def disparait() -> Image.Image:
    """Kael, terrifié, recule derrière la herse ; l'ombre le prend à moitié."""
    t = toile_vide()
    d = ImageDraw.Draw(t)
    mur(d, 0, 0, L, H, 9, (78, 64, 90))                       # Le couloir de sortie.
    d.rectangle([214, 24, 300, H], fill=(12, 9, 18, 255))     # Le noir où il s'enfuit.
    t = eclairer(t, [(46, 56, 130, ORANGE), (150, 90, 110, (150, 100, 90))], (68, 60, 102))
    torche(t, 30, 48, 3)
    buste(t, "kael", 176, 92, 0.82, peur=True)                # Penché en arrière, vers l'ombre.
    membre(t, [(122, 182), (112, 150), (120, 126)], 17, BLEU_KAEL, 6)     # Sa main levée devant lui : il recule.
    for x0, y0, x1, y1 in ((114, 116, 106, 102), (120, 114, 116, 96), (126, 116, 127, 98), (130, 119, 137, 105), (114, 124, 102, 120)):
        membre(t, [(x0, y0), (x1, y1)], 7, PEAU_CLAIRE, 3)
    volume(t, [(110, 116), (124, 110), (134, 118), (132, 132), (118, 136), (110, 128)], PEAU_CLAIRE, 6)
    ombre = Image.new("RGBA", t.size)                         # L'ombre qui le mange par la droite.
    d = ImageDraw.Draw(ombre)
    for x in range(168, L):
        d.line([(x, 0), (x, H)], fill=(9, 6, 18, min(246, (x - 168) // 6 * 6 * 4)))
    t.alpha_composite(ombre)
    for x in (8, 88, 250, 312):                               # La herse, entre lui et toi.
        barreaux_devant(t, (x,), 9)
    d = ImageDraw.Draw(t)
    d.rectangle([0, 166, L, 175], fill=(56, 48, 66, 255), outline=(22, 16, 30, 255))
    d.line([(0, 168), (L, 168)], fill=(188, 148, 128, 255), width=2)
    return t


def _bras_barreaux(t: Image.Image, ep_g: tuple, coude_g: tuple, poing_g: tuple, ep_d: tuple, coude_d: tuple, poing_d: tuple, xs: tuple, large: int, y_main_g: int, y_main_d: int, s: int = 5) -> None:
    """Dessine les bras (manches crème + avant-bras/poignets) reliés aux épaules, puis les barreaux et les mains."""
    for ep, coude, poing in ((ep_g, coude_g, poing_g), (ep_d, coude_d, poing_d)):
        membre(t, [ep, coude, poing], 14 + s, PEAU_AMBRE, s)               # Avant-bras et poignet.
        membre(t, [ep, coude], 20 + s, CREME, s + 1)                       # Manche courte reliée à l'épaule.
    barreaux_devant(t, xs, large)
    _main_serree(t, xs[0] - 8, y_main_g, PEAU_AMBRE)
    _main_serree(t, xs[1] - 8, y_main_d, PEAU_AMBRE)


def heros_barreaux() -> Image.Image:
    """« Ton choix » : le héros derrière les barreaux, avant-bras et manches bien visibles."""
    t = _fond_mur(53, [(40, 60, 150, ORANGE), (300, 150, 110, VERT)])       # Fond de mur éclairé comme visage("heros").
    buste(t, "heros", 160, 88, 0.88)                                        # Visage un peu réduit et relevé au-dessus des boutons.
    _bras_barreaux(t, (108, 148), (74, 134), (62, 108),                     # Bras gauche : épaule, coude écarté, poignet sous la main.
                   (212, 148), (246, 134), (258, 108),                      # Bras droit : épaule, coude écarté, poignet sous la main.
                   (56, 264), 14, 86, 92)                                   # Barreaux et mains écartés pour dégager les avant-bras.
    return t


def levier() -> Image.Image:
    """Gros plan : la main de Kael abaisse le levier, la chaîne se dévide."""
    t = _fond_mur(61, [(50, 40, 150, ORANGE), (290, 160, 90, VERT)])
    d = ImageDraw.Draw(t)
    for i in range(11):                                       # La chaîne.
        x, y = 258, 2 + i * 13
        d.ellipse([x - 6, y, x + 6, y + 18], outline=(30, 22, 38, 255), width=5)
        d.ellipse([x - 5, y + 1, x + 5, y + 17], outline=(166, 154, 164, 255), width=2)
        d.arc([x - 5, y + 1, x + 5, y + 17], 100, 260, fill=(232, 180, 130, 255), width=1)
    volume(t, [(100, 116), (220, 116), (226, 126), (226, 166), (218, 170), (102, 170), (94, 162), (94, 124)],
           ((20, 14, 30), (40, 32, 50), (58, 48, 68), (86, 76, 92), (132, 114, 128)), 9)          # Le socle.
    d = ImageDraw.Draw(t)
    d.rectangle([140, 122, 180, 150], fill=(16, 12, 22, 255))
    for x in (106, 212):
        for y in (126, 158):
            d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=(190, 160, 104, 255), outline=(60, 40, 30, 255))
            d.point((x - 1, y - 2), fill=(255, 236, 190, 255))
    trainee = Image.new("RGBA", t.size)                       # La traînée du geste : trois filets qui s'effacent.
    g = ImageDraw.Draw(trainee)
    for rayon, large in ((92, 3), (74, 2), (56, 1)):
        for i in range(10):
            g.arc([160 - rayon, 140 - rayon, 160 + rayon, 140 + rayon], 232 + i * 5, 237 + i * 5, fill=(255, 232, 196, 12 + i * 17), width=large)
    t.alpha_composite(trainee)
    membre(t, [(160, 140), (199, 58)], 11, ((20, 14, 30), (58, 50, 70), (98, 88, 108), (146, 134, 148), (220, 208, 208)), 4)   # Le levier.
    # Le bras de Kael : manche bleue et plastron de cuir, main nue, comme sur son sprite.
    volume(t, [(214, 42), (246, 34), (296, 30), (330, 24), (330, 92), (296, 86), (256, 82), (218, 78)], BLEU_KAEL, 11)
    d = ImageDraw.Draw(t)
    for pli in ([(244, 40), (254, 56), (250, 76)], [(268, 34), (276, 54)]):
        d.line(pli, fill=BLEU_KAEL[1] + (255,), width=2)
    volume(t, [(210, 41), (222, 40), (226, 80), (214, 82)], ((24, 7, 22), (40, 30, 65), (50, 45, 106), (50, 45, 106), (70, 106, 201)), 4)   # Le poignet.
    volume(t, [(188, 42), (214, 44), (218, 78), (198, 88), (184, 74)], PEAU_CLAIRE, 8)             # Le dos de la main.
    for i in range(4):                                        # Les doigts autour de la poignée.
        y = 46 + i * 11
        membre(t, [(200, y), (180, y + 1), (176, y + 5)], 11, PEAU_CLAIRE, 4)
    membre(t, [(210, 80), (200, 92), (190, 90)], 12, PEAU_CLAIRE, 4)                               # Le pouce.
    poussiere(t, 126, 104, 70, 26, 36, nuages=False)
    return t


def main_tendue() -> Image.Image:
    """Il tombe : sa main reste tendue vers la herse, de plus en plus loin."""
    t = toile_vide((9, 9, 22, 255))
    d = ImageDraw.Draw(t)
    for i in range(34):                                       # Les parois qui filent vers le haut.
        a = math.radians(i * 360 / 34 + 4)
        c, s = math.cos(a), math.sin(a)
        d.polygon([(160 + 70 * c, 46 + 44 * s), (160 + 260 * math.cos(a - 0.05), 46 + 200 * math.sin(a - 0.05)),
                   (160 + 260 * math.cos(a + 0.05), 46 + 200 * math.sin(a + 0.05))], fill=teinte((64, 56, 86), (i % 3) * 16))
    d.rectangle([134, 26, 186, 62], fill=(244, 170, 90, 255), outline=(90, 62, 60, 255), width=3)    # La herse, petite, là-haut.
    for x in range(143, 186, 10):
        d.line([(x, 28), (x, 60)], fill=(40, 24, 28, 255), width=2)
    d.line([(136, 44), (184, 44)], fill=(40, 24, 28, 255), width=2)
    volume(t, [(120, 190), (142, 134), (180, 134), (212, 190)], CREME, 12)                      # La manche.
    d = ImageDraw.Draw(t)
    d.line([(150, 140), (140, 178)], fill=CREME[1] + (255,), width=3)
    d.line([(168, 146), (178, 178)], fill=CREME[2] + (255,), width=3)
    for (x0, y0), (x1, y1), g in (((150, 108), (136, 70), 12), ((161, 104), (156, 60), 13), ((172, 106), (177, 64), 12), ((181, 112), (194, 80), 11), ((144, 126), (117, 105), 13)):
        membre(t, [(x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2), (x1, y1)], g, PEAU_AMBRE, 5)
    volume(t, [(142, 138), (138, 114), (148, 100), (182, 102), (188, 118), (180, 140)], PEAU_AMBRE, 11, contour=False)    # La paume.
    d = ImageDraw.Draw(t)
    d.line([(150, 118), (164, 126), (174, 124)], fill=PEAU_AMBRE[2] + (255,), width=2)          # Les lignes de la main.
    d.line([(152, 132), (170, 134)], fill=PEAU_AMBRE[2] + (255,), width=1)
    h = random.Random(71)
    for _ in range(14):
        x, y, r = h.randint(20, 300), h.randint(10, 160), h.randint(2, 6)
        if not 110 < x < 210:
            d.polygon([(x - r, y), (x, y - r), (x + r, y), (x, y + r)], fill=(132, 118, 134, 255), outline=TRAIT)
    for _ in range(50):
        x, y = h.randint(0, L), h.randint(60, H)
        if not 108 < x < 212:
            d.line([(x, y), (x, y + h.randint(8, 24))], fill=(124, 160, 184, 255))
    return eclairer(t, [(160, 44, 80, ORANGE), (160, 120, 90, (150, 140, 160)), (30, 180, 130, VERT), (290, 180, 130, VERT)], (112, 110, 150))


def poing_grille() -> Image.Image:
    """Vue par les yeux du héros : ses deux mains sur la herse, les autres s'en vont."""
    t = salle()
    arche(t, 160, lambda c: (poser(c, "brenna", "bas", 0, 141, 99), poser(c, "tomas", "bas", 0, 186, 98), poser(c, "kael", "bas", 0, 164, 101)))
    lum = eclairer(t, [(160, 66, 90, ORANGE_DOUX), (82, 48, 70, ORANGE), (238, 48, 70, ORANGE)], (74, 68, 104))
    lum = zoom(lum, 160, 70, 2)
    barreaux_devant(lum, (26, 96, 210, 280), 14, 140)
    for x, bas in ((103, 62), (217, 258)):                    # Ses avant-bras montent du bas de l'écran.
        membre(lum, [(bas, 196), (x, 126)], 22, PEAU_AMBRE, 9)
        membre(lum, [(bas, 196), (bas + (x - bas) * 0.45, 196 - 70 * 0.45)], 31, CREME, 10)       # La manche courte.
    _main_serree(lum, 90, 86, PEAU_AMBRE)
    _main_serree(lum, 204, 92, PEAU_AMBRE)
    return lum


def heros_en_chute(t: Image.Image) -> None:
    """Le héros ENTIER, dessiné exprès : corps incliné de trois-quarts, un bras tendu vers le haut, jambes souples et décalées."""
    # Jambes souples et décalées (jamais écartées en grenouille).
    for jambe, pied in (([(168, 94), (186, 114), (178, 138)], [(178, 138), (186, 146)]),
                        ([(156, 98), (150, 122), (160, 148)], [(160, 148), (152, 155)])):
        membre(t, jambe, 13, PANTALON, 5)
        membre(t, pied, 12, BOTTE, 5)
    # Bras arrière pour l'équilibre, puis bras avant tendu vers le haut vers la herse.
    for bras, main, doigts in (([(148, 72), (126, 78), (112, 64)], (109, 61), ((101, 56), (105, 50), (112, 51), (117, 56))),
                               ([(166, 64), (162, 42), (156, 22)], (155, 18), ((148, 10), (153, 8), (159, 9), (164, 14)))):
        membre(t, bras, 10, PEAU_AMBRE, 4)
        membre(t, bras[:2], 13, CREME, 5)                                  # La manche courte.
        for bout in doigts:
            membre(t, [main, bout], 5, PEAU_AMBRE, 2)
        membre(t, [main, main], 12, PEAU_AMBRE, 4)
    volume(t, [(144, 68), (166, 62), (178, 72), (174, 100), (158, 104), (146, 96)], CREME, 8)      # Le buste incliné.
    d = ImageDraw.Draw(t)
    d.line([(148, 95), (174, 98)], fill=CUIR[2] + (255,), width=4)         # La ceinture.
    membre(t, [(154, 58), (158, 68)], 9, PEAU_AMBRE, 4)                    # Le cou.
    d = ImageDraw.Draw(t)
    d.line([(148, 68), (158, 76), (168, 66)], fill=CREME[1] + (255,), width=2)     # Le col.
    for pli in ([(149, 76), (156, 88), (153, 94)], [(171, 74), (167, 89)]):        # Les plis de la chemise.
        d.line(pli, fill=CREME[2] + (255,), width=2)
    for x, y, rx, ry, tons, s in ((150, 44, 22, 20, NOIR_CHEVEUX, 8), (153, 52, 14, 14, PEAU_AMBRE, 6)):
        masque = Image.new("L", t.size)
        ImageDraw.Draw(masque).ellipse([x - rx, y - ry, x + rx, y + ry], fill=255)
        volume(t, masque, tons, s)
    volume(t, [(136, 48), (138, 34), (148, 28), (162, 28), (170, 35), (172, 48), (164, 42), (154, 40), (144, 42)], NOIR_CHEVEUX, 3, contour=False, reflets=False)
    d = ImageDraw.Draw(t)
    h = random.Random(3)
    for _ in range(36):
        d.point((h.randint(138, 168), h.randint(25, 35)), fill=NOIR_CHEVEUX[4] + (255,))
    for x in (148, 160):                                                   # Les yeux levés vers la lumière.
        d.ellipse([x - 4, 46, x + 3, 54], fill=(248, 244, 240, 255), outline=PEAU_AMBRE[0] + (255,))
        d.ellipse([x - 2, 47, x + 1, 51], fill=(40, 110, 180, 255))
        d.point((x - 1, 48), fill=(255, 255, 255, 255))
        d.line([(x - 4, 44), (x + 3, 42)] if x < 155 else [(x - 4, 42), (x + 3, 44)], fill=NOIR_CHEVEUX[2] + (255,))
    d.ellipse([151, 58, 158, 64], fill=(86, 30, 34, 255), outline=PEAU_AMBRE[0] + (255,))           # La bouche ouverte : un cri.
    d.point((154, 56), fill=PEAU_AMBRE[1] + (255,))


# ================================================================== 5. NOUVELLES VUES POUR B ET C
def b_levier() -> Image.Image:
    """B : main de Kael vue de face, très serrée sur le levier, bras jusqu'au bord."""
    t = _fond_mur(63, [(50, 40, 150, ORANGE), (280, 150, 90, VERT)])        # Fond de mur éclairé.
    volume(t, [(112, 128), (208, 128), (216, 136), (216, 170),              # Socle avec chanfreins et relief, comme levier().
               (208, 174), (112, 174), (104, 168), (104, 136)],
           ((20, 14, 30), (40, 32, 50), (58, 48, 68), (86, 76, 92), (132, 114, 128)), 8)
    d = ImageDraw.Draw(t)                                                   # Outil de dessin pour la fente et les rivets.
    d.rectangle([148, 134, 172, 156], fill=(16, 12, 22, 255))               # Fente sombre où pivote le levier.
    for rx in (118, 202):                                                   # Deux colonnes de rivets aux coins du socle.
        for ry in (138, 164):                                               # Deux lignes de rivets.
            d.ellipse([rx - 4, ry - 4, rx + 4, ry + 4], fill=(190, 160, 104, 255), outline=(60, 40, 30, 255))   # Rivet doré.
            d.point((rx - 1, ry - 2), fill=(255, 236, 190, 255))            # Reflet sur le haut du rivet.
    membre(t, [(160, 142), (160, 36)], 13, ((20, 14, 30), (58, 50, 70), (98, 88, 108), (146, 134, 148), (220, 208, 208)), 4)   # Manche du levier.
    volume(t, [(172, 82), (218, 104), (278, 132), (332, 152),               # Manche bleue de Kael qui continue jusqu'au bord droit.
               (332, 194), (266, 174), (204, 136), (168, 104)], BLEU_KAEL, 9)
    d = ImageDraw.Draw(t)                                                   # Plis du tissu sur l'avant-bras.
    for pli in ([(218, 114), (212, 132)], [(254, 132), (246, 154)]):        # Deux plis sombres dans la manche.
        d.line(pli, fill=BLEU_KAEL[1] + (255,), width=2)                    # Trait de pli.
    volume(t, [(168, 80), (180, 82), (176, 108), (164, 104)],               # Poignet sombre au bout de la manche.
           ((24, 7, 22), (40, 30, 65), (50, 45, 106), (50, 45, 106), (70, 106, 201)), 4)
    volume(t, [(142, 62), (176, 60), (182, 104), (146, 106)], PEAU_CLAIRE, 7)                     # Poing fermé de face.
    for i in range(4):                                                                            # Quatre phalanges très serrées.
        yy = 66 + i * 10
        membre(t, [(144, yy), (168, yy + 1)], 10, PEAU_CLAIRE, 4)
    membre(t, [(174, 96), (156, 86), (144, 88)], 11, PEAU_CLAIRE, 4)                              # Pouce verrouillé par-dessus.
    tremble = Image.new("RGBA", t.size)                                                           # Traits fins de tremblement.
    d = ImageDraw.Draw(tremble)
    for dx in (-12, -8, 8, 12):
        for y0 in (52, 74, 96):
            d.line([(160 + dx * 2, y0), (160 + dx * 2, y0 + 14)], fill=(236, 224, 212, 120), width=1)
    t.alpha_composite(tremble)
    return t


def b_herse() -> Image.Image:
    """B : la herse encadrée des deux côtés par le porche, Kael de dos à droite."""
    t = toile_vide((16, 12, 22, 255))                                       # Toile de fond sombre.
    salle_fond = salle()                                                    # La crypte au-delà de la grille.
    poser(salle_fond, "heros_run", "haut", 3, 140, 134)                     # Le héros qui court vers la herse.
    monstre(salle_fond, "squelette", "droite", 2, 78, 140)                  # Squelette à gauche.
    monstre(salle_fond, "araignee", "gauche", 3, 210, 146)                  # Araignée à droite.
    salle_fond = eclairer(salle_fond, lumieres_salle([(140, 120, 60, (110, 86, 70))]), (72, 64, 96))   # Éclairage de la crypte.
    t.paste(salle_fond, (0, 0))                                             # Colle la crypte sur la toile.
    cx, demi = 152, 105                                                     # Centre et demi-largeur du porche (x0=47, x1=257).
    herse(t, cx, 150, l=demi * 2, haut=6, gros=4, pas=22, travers=34)       # Grille de fer centrée dans le porche.
    d = ImageDraw.Draw(t)                                                   # Dessin des murs et du porche qui encadre la herse.
    mur(d, 0, 0, cx - demi, H, 12, (62, 54, 78))                            # Mur du couloir à gauche du porche.
    mur(d, cx + demi, 0, L, H, 14, (62, 54, 78))                            # Mur du couloir à droite du porche.
    mur(d, cx - demi, 0, cx + demi, 32, 15, (62, 54, 78))                   # Bandeau de mur au-dessus du cintre.
    for a in range(180, 360, 12):                                           # Pierres de la voûte du porche au-dessus de la herse.
        c1, s1 = math.cos(math.radians(a)), math.sin(math.radians(a))       # Angle de début du claveau.
        c2, s2 = math.cos(math.radians(a + 11)), math.sin(math.radians(a + 11))   # Angle de fin du claveau.
        d.polygon([(cx + demi * c1, 95 + 89 * s1), (cx + (demi + 13) * c1, 95 + 102 * s1),   # Claveau trapézoïdal en pierre.
                   (cx + (demi + 13) * c2, 95 + 102 * s2), (cx + demi * c2, 95 + 89 * s2)],
                  fill=teinte((122, 110, 124), (a // 12) % 3 * 10), outline=TRAIT)
    for x0 in (cx - demi - 13, cx + demi):                                  # Montants en pierre de chaque côté de la herse.
        for y in range(95, H, 15):                                          # Assises de pierres jusqu'en bas.
            d.rectangle([x0, y, x0 + 13, min(H, y + 14)],                   # Pierre du montant avec bordure sombre.
                        fill=teinte((116, 104, 118), (y // 15) % 2 * 12), outline=TRAIT)
    torche(t, 22, 58, 2)                                                    # Torche accrochée sur le mur gauche.
    # Silhouettes de dos des 4 compagnons (plus petites et plus sombres que Kael), sans cacher le héros au centre.
    sombre = lambda pal: tuple(_melange(c, (14, 10, 22), 0.42)[:3] for c in pal)   # Assombrit une palette (RVB) pour le second plan.
    marine_sombre = sombre(((14, 18, 36), (24, 34, 62), (38, 52, 88), (56, 74, 114), (78, 98, 138)))   # Tunique marine sombre.
    beige_sombre = sombre(((46, 36, 28), (82, 66, 52), (118, 98, 78), (152, 130, 104), (186, 164, 134)))   # Tunique beige sombre.
    panier_sombre = sombre(((36, 22, 12), (68, 44, 24), (104, 70, 38), (138, 96, 54), (168, 122, 74)))   # Panier de porteur.
    # 1. Brenna à gauche (cx=66) : cape et capuche verte pointue vue de dos.
    volume(t, [(36, 182), (44, 132), (56, 116), (76, 116), (88, 132), (96, 182)], sombre(VERT_CAPUCHE), 5)   # Épaules et cape verte.
    volume(t, [(50, 118), (48, 94), (56, 76), (66, 70), (76, 76), (84, 94), (82, 118)], sombre(VERT_CAPUCHE), 5)   # Capuche verte de dos.
    # 2. Tomas à gauche (cx=104) : plus loin, armure cuir et cheveux châtains.
    volume(t, [(82, 182), (88, 136), (98, 124), (110, 124), (120, 136), (126, 182)], marine_sombre, 4)   # Épaules tunique marine.
    volume(t, [(91, 182), (93, 128), (115, 128), (117, 182)], sombre(CUIR), 4)   # Plastron de cuir dans le dos.
    volume(t, [(93, 114), (94, 96), (104, 90), (114, 96), (115, 114), (104, 122)], sombre(BRUN_CHEVEUX), 4)   # Tête châtain de dos.
    # 3. Garin à droite (cx=186) : tunique beige, grand panier dans le dos, cheveux blonds.
    volume(t, [(164, 182), (170, 134), (180, 122), (192, 122), (202, 134), (208, 182)], beige_sombre, 4)   # Épaules beige sombre.
    volume(t, [(172, 174), (174, 128), (198, 128), (200, 174)], panier_sombre, 4)   # Panier de porteur sur le dos.
    volume(t, [(176, 112), (177, 94), (186, 88), (195, 94), (196, 112), (186, 120)], sombre(OR_CHEVEUX), 4)   # Cheveux blonds de Garin.
    # 4. Elen à droite entre Garin et Kael (cx=216) : plus petite, bob châtain et panier.
    volume(t, [(198, 182), (202, 142), (210, 132), (222, 132), (230, 142), (234, 182)], marine_sombre, 4)   # Épaules plus petites.
    volume(t, [(205, 176), (207, 136), (225, 136), (227, 176)], panier_sombre, 4)   # Petit panier de porteuse.
    volume(t, [(207, 122), (208, 106), (216, 100), (224, 106), (225, 122), (216, 128)], sombre(BRUN_CHEVEUX), 4)   # Carré châtain d'Elen.
    # Kael vu de dos à droite : épaules bleues avec plis, nuque claire et mèches blondes.
    volume(t, [(200, 182), (212, 126), (236, 112), (260, 110),              # Épaules et cape bleues arrondies, coupées en bas.
               (286, 114), (308, 128), (318, 182)], BLEU_KAEL, 9)
    d = ImageDraw.Draw(t)                                                   # Plis de la cape bleue sur le dos.
    for pli in ([(238, 122), (232, 154), (226, 180)], [(278, 124), (284, 156), (290, 180)]):   # Deux plis tombants.
        d.line(pli, fill=BLEU_KAEL[1] + (255,), width=2)                    # Ombre du pli.
    d.line([(238, 116), (258, 122), (280, 116)], fill=BLEU_KAEL[4] + (255,), width=2)   # Reflet sur le haut des épaules.
    volume(t, [(247, 94), (271, 94), (273, 116), (259, 121), (245, 116)],   # Nuque couleur peau claire entre le col et les cheveux.
           (PEAU_CLAIRE[0], PEAU_CLAIRE[1], PEAU_CLAIRE[1], PEAU_CLAIRE[2], PEAU_CLAIRE[2]), 4, reflets=False)
    for ox in (234, 284):                                                   # Oreilles qui dépassent légèrement de chaque côté.
        oreille = Image.new("L", t.size)                                    # Masque de l'oreille.
        ImageDraw.Draw(oreille).ellipse([ox - 4, 72, ox + 4, 86], fill=255) # Forme ovale de l'oreille.
        volume(t, oreille, PEAU_CLAIRE, 3)                                  # Volume de l'oreille.
    volume(t, [(232, 86), (234, 62), (244, 48), (260, 44), (276, 48),       # Masse ronde des cheveux blonds de Kael.
               (286, 62), (288, 86), (276, 102), (260, 106), (244, 102)], OR_CHEVEUX, 7)
    meches(t, [                                                             # Mèches blondes superposées de dos vers la nuque.
        ([(242, 90), (236, 104), (246, 108), (254, 96)], [(244, 92), (242, 104)]),   # Mèche inférieure gauche.
        ([(276, 90), (284, 104), (274, 108), (264, 96)], [(274, 92), (278, 104)]),   # Mèche inférieure droite.
    ], ((51, 19, 19), (85, 43, 21), (117, 80, 45), (172, 93, 31), (224, 158, 43)))   # Tons plus foncés près de la nuque.
    meches(t, [                                                             # Grandes mèches dorées principales.
        ([(258, 44), (240, 54), (232, 76), (238, 96), (250, 86), (258, 66)], [(254, 52), (242, 68), (238, 86)]),   # Mèche gauche.
        ([(258, 44), (278, 52), (286, 74), (280, 96), (268, 86), (260, 64)], [(262, 52), (276, 68), (280, 86)]),   # Mèche droite.
        ([(252, 54), (260, 50), (268, 56), (270, 88), (260, 104), (250, 88)], [(260, 58), (260, 88)]),             # Mèche centrale.
    ], OR_CHEVEUX)                                                          # Palette or de Kael.
    return eclairer(t, [(24, 60, 120, ORANGE), (150, 90, 120, (120, 96, 86)), (260, 120, 90, ORANGE_DOUX)], (82, 74, 108))


def b_choix() -> Image.Image:
    """B : « Ton choix » cadré serré sur les yeux du héros, avant-bras et manches visibles."""
    t = _fond_mur(55, [(40, 60, 150, ORANGE), (300, 150, 110, VERT)])       # Fond de mur éclairé.
    buste(t, "heros", 160, 96, 1.12)                                        # Gros plan sur les yeux sans cacher les avant-bras.
    _bras_barreaux(t, (102, 152), (64, 134), (52, 106),                     # Bras gauche : épaule, coude écarté, poignet sous la main.
                   (218, 152), (256, 134), (268, 106),                      # Bras droit : épaule, coude écarté, poignet sous la main.
                   (44, 276), 17, 84, 88, 6)                                # Barreaux et mains écartés au-dessus des boutons.
    return t


def heros_de_dos(t: Image.Image, cx: int = 44, cy: int = 114, e: float = 0.95, bras: bool = False) -> None:
    """Le héros vu de dos au premier plan gauche : coiffure crépue, nuque, épaules arrondies et bras relié."""
    def p(dx: float, dy: float) -> tuple:                                   # Transforme un décalage relatif au centre en pixels.
        return (cx + dx * e, cy + dy * e)                                   # Coordonnée mise à l'échelle.
    s = max(3, round(8 * e))                                                # Épaisseur des ombres du volume.
    if bras:                                                                # Bras droit tendu vers l'avant (prêt à dégainer).
        membre(t, [p(24, 30), p(48, 22), p(66, 10)], round(11 * e), PEAU_AMBRE, max(3, s // 2))   # Avant-bras et poignet.
        membre(t, [p(20, 32), p(44, 24)], round(15 * e), CREME, max(3, s // 2))                   # Manche crème reliée à l'épaule.
    ep_pts = [p(-44, 76), p(-40, 44), p(-30, 26), p(-14, 18),               # Contour gauche et haut de l'épaule arrondie.
              p(14, 18), p(30, 26), p(40, 44), p(44, 76)]                   # Contour droit coupé par le bas du cadre.
    volume(t, ep_pts, CREME, s)                                             # Dos de la chemise crème avec volume et ombre.
    d = ImageDraw.Draw(t)                                                   # Dessin des plis et du col.
    for pli in ([p(-22, 32), p(-14, 52), p(-10, 72)], [p(20, 32), p(12, 52), p(8, 72)]):   # Deux plis des omoplates.
        d.line(pli, fill=CREME[1] + (255,), width=max(1, round(2 * e)))     # Trait d'ombre du pli.
    d.arc([p(-16, 14), p(16, 26)], 0, 180, fill=CREME[1] + (255,), width=max(2, round(2 * e)))   # Bord du col sur la nuque.
    volume(t, [p(-10, 4), p(10, 4), p(12, 20), p(0, 24), p(-12, 20)],       # Nuque couleur peau ambrée entre col et cheveux.
           (PEAU_AMBRE[0], PEAU_AMBRE[1], PEAU_AMBRE[1], PEAU_AMBRE[2], PEAU_AMBRE[2]), max(2, s // 2), reflets=False)
    for sx in (-24, 24):                                                    # Petites oreilles visibles de dos.
        oreille = Image.new("L", t.size)                                    # Masque de l'oreille.
        ImageDraw.Draw(oreille).ellipse([p(sx - 4, -18), p(sx + 4, -4)], fill=255)   # Ovale de l'oreille.
        volume(t, oreille, PEAU_AMBRE, 3)                                   # Peint l'oreille avec ombre.
    rx, ry = 26 * e, 25 * e                                                 # Rayons de la coiffure ronde.
    tx, ty = p(0, -14)                                                      # Centre du crâne.
    masque = Image.new("L", t.size)                                         # Masque ovale pour la boule de cheveux.
    ImageDraw.Draw(masque).ellipse([tx - rx, ty - ry, tx + rx, ty + ry], fill=255)   # Cercle de la coiffure.
    volume(t, masque, NOIR_CHEVEUX, s + 2)                                  # Boule noire avec dégradé et contour.
    d = ImageDraw.Draw(t)                                                   # Dessin du grain crépu comme dans buste("heros").
    h = random.Random(9)                                                    # Même graine fixe que buste("heros").
    for _ in range(130):                                                    # Petits reflets crépus répartis sur la tête.
        a, r = h.uniform(0, 2 * math.pi), h.uniform(0.15, 0.86)             # Angle et rayon aléatoires dans la boule.
        gx, gy = tx + rx * r * math.cos(a), ty + ry * r * math.sin(a)       # Position du point brillant.
        d.point((gx, gy), fill=NOIR_CHEVEUX[4] + (255,))                    # Touche gris-bleu du grain.


def c_nid() -> Image.Image:
    """C : le nid qui s'ouvre, vu par-dessus l'épaule du héros."""
    t = nid()                                                               # La brèche et les monstres en face.
    heros_de_dos(t, 44, 114, 0.95, bras=True)                               # Héros de dos au premier plan gauche, bras prêt.
    return t


def c_levier() -> Image.Image:
    """C : Kael au loin, la main sur le levier, vu à travers toute la salle par le héros."""
    t = salle(porche=True, x_porche=216)                                    # La grande salle et le porche au fond.
    poser(t, "kael", "gauche", 1, 256, 108)                                 # Kael au fond près du mur du porche.
    d = ImageDraw.Draw(t)                                                   # Dessin du levier au mur.
    d.line([(266, 86), (274, 72)], fill=(180, 170, 180, 255), width=2)      # Manche du levier.
    d.rectangle([270, 84, 278, 92], fill=(80, 72, 90, 255), outline=TRAIT)  # Socle du levier.
    monstre(t, "squelette", "gauche", 3, 146, 138)                          # Squelette au milieu de la salle.
    monstre(t, "araignee", "droite", 2, 106, 154)                           # Araignée plus près.
    lum = eclairer(t, lumieres_salle([(258, 86, 68, ORANGE)]), (70, 62, 98))   # Éclairage de la salle.
    heros_de_dos(lum, 40, 118, 0.90, bras=False)                            # Héros de dos au premier plan gauche.
    return lum


def c_regard() -> Image.Image:
    """C : Kael derrière les barreaux, qui fuit le regard du héros."""
    t = _fond_mur(57, [(46, 60, 140, ORANGE), (280, 150, 100, VERT)])
    buste(t, "kael", 174, 96, 0.95, peur=True)                                                    # Décalé, tendu, il détourne la tête.
    d = ImageDraw.Draw(t)
    d.rectangle([144, 76, 206, 98], fill=PEAU_CLAIRE[3] + (255,))                                 # Couvre les yeux pour les redessiner fuyants.
    for ox in (154, 192):
        d.ellipse([ox - 10, 80, ox + 10, 94], fill=(246, 244, 242, 255), outline=PEAU_CLAIRE[0] + (255,))
        d.ellipse([ox + 2, 83, ox + 8, 91], fill=(70, 106, 201, 255))                             # Iris tourné vers la droite (fuit le regard).
        d.point((ox + 5, 86), fill=(255, 255, 255, 255))
        d.line([(ox - 9, 76), (ox + 9, 79)], fill=OR_CHEVEUX[2] + (255,), width=2)
    barreaux_devant(t, (44, 130, 232, 296), 12)
    return t


def c_brenna() -> Image.Image:
    """C : Brenna vue à travers la grille, un peu en retrait dans le couloir."""
    t = _fond_mur(59, [(54, 56, 130, ORANGE), (270, 140, 100, VERT)])
    buste(t, "brenna", 172, 98, 0.84)                                                             # Plus loin derrière la grille, tête basse.
    barreaux_devant(t, (34, 114, 206, 286), 13, 144)
    return t


def b_dallage() -> Image.Image:
    """B : très gros plan incliné du héros qui bascule, yeux écarquillés, éclats devant et barreaux derrière."""
    fond = toile_vide((14, 11, 20, 255), L + 80, H + 80)                    # Grande toile pour incliner sans couper les bords.
    df = ImageDraw.Draw(fond)                                               # Outil de dessin sur le fond.
    mur(df, 0, 0, L + 80, H + 80, 63, (64, 56, 80))                         # Mur de crypte incliné en arrière-plan.
    df.rectangle([90, 24, 310, 156], fill=(12, 10, 18, 255))                # Ouverture sombre du porche qui s'éloigne.
    herse(fond, 200, 134, l=132, haut=16, gros=3, pas=18, travers=26)       # Barreaux de la herse qui s'éloignent derrière lui.
    fond = eclairer(fond, [(200, 210, 150, VERT), (200, 50, 110, (128, 98, 88))], (66, 60, 92))   # Lueur verte du gouffre en bas.
    t = fond.rotate(-11, resample=Image.NEAREST, center=(200, 130)).crop((40, 40, 40 + L, 40 + H))   # Décor penché.
    perso = toile_vide((0, 0, 0, 0), L + 80, H + 80)                        # Calque séparé pour le visage du héros.
    buste(perso, "heros", 200, 136, 1.32, peur=True)                        # Très gros plan, yeux grands ouverts de peur.
    perso = perso.rotate(-16, resample=Image.NEAREST, center=(200, 130)).crop((40, 40, 40 + L, 40 + H))   # Héros qui bascule.
    t.alpha_composite(perso)                                                # Colle le héros devant la herse qui s'éloigne.
    d = ImageDraw.Draw(t)                                                   # Éclats de dalle qui volent devant lui.
    eclats = [                                                              # Polygones de pierre autour du cadre sans cacher ses yeux.
        ([(16, 136), (48, 122), (62, 148), (34, 166)], (98, 88, 104)),      # Gros éclat en bas à gauche.
        ([(262, 128), (304, 118), (312, 152), (276, 162)], (92, 82, 98)),   # Gros éclat en bas à droite.
        ([(22, 34), (44, 24), (50, 44), (28, 50)], (108, 96, 112)),         # Petit éclat en haut à gauche.
        ([(274, 28), (298, 40), (286, 58), (266, 46)], (104, 94, 108)),     # Petit éclat en haut à droite.
        ([(86, 154), (108, 146), (114, 168), (92, 174)], (86, 78, 94)),     # Éclat devant son épaule gauche.
        ([(216, 152), (240, 146), (244, 168), (222, 172)], (88, 80, 96)),   # Éclat devant son épaule droite.
    ]
    for pts, base in eclats:                                                # Dessine chaque éclat de dalle avec son relief.
        d.polygon([(x + 2, y + 4) for x, y in pts], fill=(24, 38, 36, 255), outline=TRAIT)   # Tranche ombrée teintée du gouffre.
        d.polygon(pts, fill=base + (255,), outline=TRAIT)                   # Face cassée de la pierre.
        d.line([pts[0], pts[1]], fill=teinte(base, 26), width=2)            # Arête claire de l'éclat.
    return t


def c_dallage() -> Image.Image:
    """C : vue d'en haut, deux bottes sur une grande dalle qui se casse, fissures brisées et lueur verte."""
    t = toile_vide((8, 14, 18, 255))                                        # Fond sombre du gouffre sous les dalles.
    d = ImageDraw.Draw(t)                                                   # Outil de dessin.
    sol(d, 0, 19, H)                                                        # Dallage vu d'en haut sur tout l'écran.
    h = random.Random(29)                                                   # Graine fixe pour les fissures irrégulières.
    def fissure(x0: float, y0: float, x1: float, y1: float, large: int, lueur: bool = True) -> None:
        pts = [(x0, y0)]                                                    # Point de départ de la fente.
        n = 5                                                               # Nombre de cassures sur le trajet.
        for i in range(1, n):                                               # Ajoute des brisures en zigzag (jamais droit).
            f = i / n                                                       # Progression le long du segment.
            pts.append((x0 + (x1 - x0) * f + h.randint(-10, 10),            # Décalage aléatoire en X.
                        y0 + (y1 - y0) * f + h.randint(-8, 8)))             # Décalage aléatoire en Y.
        pts.append((x1, y1))                                                # Point d'arrivée de la fente.
        d.line(pts, fill=(10, 18, 22, 255), width=large + 2)                # Bord sombre de la fissure.
        if lueur:                                                           # Lueur verte qui monte du gouffre.
            d.line(pts, fill=(44, 178, 128, 255), width=max(1, large - 1))  # Halo vert dans la fente.
            d.line(pts, fill=(156, 255, 206, 255), width=1)                 # Cœur vert clair au fond.
    for x0, y0, x1, y1, g in ((110, 62, 54, 18, 3), (212, 60, 274, 22, 3),   # Fissures brisées qui partent vers les bords.
                              (102, 126, 38, 166, 3), (218, 124, 286, 168, 3),
                              (158, 48, 144, 4, 2), (164, 142, 180, 178, 3)):
        fissure(x0, y0, x1, y1, g)                                          # Trace chaque fissure irrégulière.
    dalles_bascule = [                                                      # Dalles voisines qui basculent vers le centre.
        ([(64, 34), (128, 24), (132, 66), (72, 74)], (92, 82, 96)),         # Dalle haut-gauche inclinée.
        ([(190, 22), (256, 36), (246, 76), (186, 66)], (98, 86, 100)),      # Dalle haut-droite inclinée.
        ([(58, 104), (114, 108), (104, 154), (48, 142)], (86, 76, 92)),     # Dalle bas-gauche qui s'affaisse.
        ([(206, 108), (266, 102), (274, 146), (214, 154)], (90, 80, 94)),   # Dalle bas-droite qui s'affaisse.
    ]
    for pts, base in dalles_bascule:                                        # Dessine chaque dalle basculante avec épaisseur.
        epais = [(x, y + 7) for x, y in pts]                                # Tranche sombre dessous pour montrer l'inclinaison.
        d.polygon(epais, fill=(36, 30, 44, 255), outline=TRAIT)             # Côté ombré de la dalle.
        d.polygon(pts, fill=base + (255,), outline=TRAIT)                   # Face supérieure de la dalle.
        d.line([pts[0], pts[1]], fill=teinte(base, 26), width=2)            # Arête haute éclairée.
    # Grande dalle centrale qui se casse en deux morceaux sous les pieds.
    morceau_g = [(98, 54), (158, 50), (154, 138), (94, 130)]                # Moitié gauche de la grande dalle.
    morceau_d = [(164, 52), (224, 58), (220, 134), (160, 138)]              # Moitié droite qui bascule de l'autre côté.
    for pts, base in ((morceau_g, (112, 100, 108)), (morceau_d, (104, 92, 102))):
        d.polygon([(x, y + 8) for x, y in pts], fill=(24, 38, 36, 255), outline=TRAIT)   # Tranche teintée de vert dessous.
        d.polygon(pts, fill=base + (255,), outline=TRAIT)                   # Surface de la grande dalle.
        d.line([pts[0], pts[1]], fill=teinte(base, 24), width=2)            # Reflet sur le bord avant.
    fissure(158, 48, 160, 144, 5)                                           # Grande cassure verte entre les deux bottes.
    fissure(112, 92, 152, 102, 2)                                           # Fente secondaire sous la botte gauche.
    fissure(168, 88, 212, 98, 2)                                            # Fente secondaire sous la botte droite.
    # Une araignée et un squelette qui glissent dans les fissures de chaque côté.
    for sorte, sx, sy, angle in (("araignee", 74, 70, -24), ("squelette", 246, 66, 22)):
        calque_m = toile_vide((0, 0, 0, 0))                                 # Calque transparent pour incliner le monstre.
        monstre(calque_m, sorte, "bas", 2, sx, sy)                          # Dessine le vrai sprite du jeu.
        penche_m = calque_m.rotate(angle, resample=Image.NEAREST, center=(sx, sy - 16))   # Incline vers la fente.
        t.alpha_composite(penche_m)                                         # Pose la bête qui glisse dans la faille.
    fond, t = t, toile_vide((0, 0, 0, 0))                                   # Les bottes sont dessinées sur un calque à part.
    for x, sens in ((134, -1), (186, 1)):                                   # Deux vraies bottes vues d'en haut.
        pied = [(x - 9, 74), (x + 9, 74), (x + 12, 104), (x + 10, 114),     # Semelle et empeigne fuselée jusqu'au bout rond.
                (x + 3, 118), (x - 3, 118), (x - 10, 114), (x - 12, 104)]
        volume(t, pied, BOTTE, 4)                                           # Volume cuir de la botte.
        bout = Image.new("L", t.size)                                       # Masque pour arrondir le bout de la botte.
        ImageDraw.Draw(bout).ellipse([x - 10, 103, x + 10, 119], fill=255)  # Bout rond devant.
        volume(t, bout, BOTTE, 4)                                           # Peint le bout rond avec reflet.
        d = ImageDraw.Draw(t)                                               # Dessin des lacets sur le cou-de-pied.
        for ly in (82, 87, 92, 97):                                         # Quatre rangs de lacets croisés.
            d.line([(x - 5, ly), (x + 5, ly + 2)], fill=(184, 152, 116, 255), width=1)   # Lacet clair.
            d.line([(x + 5, ly), (x - 5, ly + 2)], fill=(154, 124, 92, 255), width=1)    # Lacet croisé.
        volume(t, [(x - 10, 58), (x + 10, 58), (x + 11, 77), (x - 11, 77)], PANTALON, 4)   # Bas du pantalon au-dessus de la botte.
        d = ImageDraw.Draw(t)                                               # Pli au bas du pantalon.
        d.line([(x - 7, 73), (x + 7, 73)], fill=PANTALON[1] + (255,), width=1)   # Ombre de l'ourlet.
    bottes = t.crop((0, 50, L, 127)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)   # Bouts vers le haut : le héros regarde ses propres pieds.
    fond.alpha_composite(bottes, (0, 50))                                   # Les bottes posées sur la dalle.
    # Jambes du pantalon du bas de l'image jusqu'aux bottes, en perspective (plus larges vers nous).
    jambes = toile_vide((0, 0, 0, 0))                                       # Calque pour les deux jambes en perspective.
    volume(jambes, [(124, 114), (144, 114), (142, H), (92, H)], PANTALON, 5)   # Jambe gauche qui s'élargit vers le bas.
    volume(jambes, [(176, 114), (196, 114), (228, H), (178, H)], PANTALON, 5)   # Jambe droite qui s'élargit vers le bas.
    dj = ImageDraw.Draw(jambes)                                             # Plis du tissu sur les cuisses et genoux.
    dj.line([(128, 128), (118, 154), (112, H)], fill=PANTALON[1] + (255,), width=2)   # Pli d'ombre jambe gauche.
    dj.line([(192, 128), (202, 154), (208, H)], fill=PANTALON[1] + (255,), width=2)   # Pli d'ombre jambe droite.
    fond.alpha_composite(jambes)                                            # Ajoute les jambes sous la caméra du héros.
    t = fond                                                                # L'image complète.
    return eclairer(t, [(160, 106, 96, VERT), (160, 78, 120, (124, 106, 96))], (92, 86, 116))


def c_chute() -> Image.Image:
    """C : chute en contre-plongée, parois rocheuses du puits qui convergent vers la herse, grandes mains."""
    t = toile_vide((9, 9, 22, 255))                                         # Fond nuit du puits.
    d = ImageDraw.Draw(t)                                                   # Outil de dessin.
    for y in range(H):                                                      # Dégradé du noir en haut vers le vert abyssal en bas.
        k = (y / H) ** 2                                                    # Courbe douce vers le bas.
        d.line([(0, y), (L, y)], fill=(int(9 + 14 * k), int(9 + 58 * k), int(22 + 54 * k), 255))   # Ligne du dégradé.
    h = random.Random(37)                                                   # Graine fixe pour les rochers du puits.
    for largeur_bas, largeur_haut, base in ((132, 34, (52, 46, 74)),        # Trois profondeurs de parois qui convergent vers la herse.
                                            (104, 24, (76, 66, 94)),
                                            (72, 14, (104, 92, 114))):
        for cote in (-1, 1):                                                # Paroi gauche puis paroi droite.
            bord = 0 if cote < 0 else L                                     # Bord extérieur de l'image.
            pts = [(bord, -4)]                                              # Coin supérieur extérieur.
            for y in range(-4, H + 18, 14):                                 # Descend du haut vers le bas en s'écartant.
                k = max(0.0, min(1.0, y / H))                               # 0 tout en haut (près de la herse), 1 en bas.
                prof = largeur_haut + (largeur_bas - largeur_haut) * k      # La paroi s'élargit vers le bas (contre-plongée).
                pts.append((bord - cote * (prof + h.randint(-10, 10)), y))  # Arête rocheuse irrégulière.
            pts.append((bord, H + 4))                                       # Coin inférieur extérieur.
            d.polygon(pts, fill=base + (255,))                              # Remplit la paroi rocheuse.
            d.line(pts[1:-1], fill=teinte(base, 32), width=1)               # Arête éclairée de la roche.
            for _ in range(24):                                             # Fentes horizontales sur la paroi.
                ry = h.randint(10, H - 10)                                  # Hauteur de la fente.
                prof = largeur_haut + (largeur_bas - largeur_haut) * (ry / H)   # Largeur disponible à cette hauteur.
                rx = bord - cote * h.randint(6, max(10, int(prof) - 8))     # Position X sur le rocher.
                d.line([(rx, ry), (rx + h.randint(5, 12), ry + h.randint(-2, 2))], fill=teinte(base, -20), width=2)   # Crevasse.
    racine(d, [(0, 174), (42, 140), (76, 102), (104, 62), (132, 28)], 6, 12, 45)    # Racine lumineuse gauche qui converge.
    racine(d, [(320, 170), (278, 136), (244, 98), (216, 60), (188, 28)], 6, 12, 46) # Racine lumineuse droite qui converge.
    for _ in range(36):                                                     # Traits de vitesse qui convergent vers le haut.
        x, y = h.randint(96, 224), h.randint(24, 145)                       # Position dans le vide central.
        d.line([(x, y), (x + (160 - x) // 8, y - h.randint(10, 22))], fill=(120, 140, 178, 255))   # Filet d'air.
    for x, y, r in ((120, 52, 4), (202, 58, 5), (108, 92, 4), (214, 96, 4)):    # Cailloux qui tombent dans le puits.
        d.polygon([(x - r, y), (x - r // 2, y - r), (x + r, y - r // 3), (x + r // 2, y + r)], fill=(128, 116, 132, 255), outline=TRAIT)
    d.rectangle([144, 16, 176, 38], fill=(244, 170, 90, 255), outline=(90, 62, 60, 255), width=2)   # Herse éclairée tout en haut.
    for x in range(150, 176, 6):                                            # Barreaux verticaux de la herse.
        d.line([(x, 18), (x, 36)], fill=(40, 24, 28, 255), width=1)         # Barreau sombre.
    d.line([(146, 27), (174, 27)], fill=(40, 24, 28, 255), width=1)         # Traverse de la herse.
    for cote, cx in ((-1, 86), (1, 234)):                                   # Deux grandes mains tendues depuis les manches blanches.
        volume(t, [(cx + cote * 48, 186), (cx + cote * 16, 136),            # Manche blanche (chemise crème) jusqu'au poignet.
                   (cx - cote * 10, 144), (cx + cote * 16, 186)], CREME, 7)
        membre(t, [(cx + cote * 4, 140), (cx, 124)], 18, PEAU_AMBRE, 5)     # Poignet épais qui sort de la manche.
        volume(t, [(cx - 16, 102), (cx + 16, 102), (cx + 18, 128),          # Grande paume ouverte tendue vers la herse.
                   (cx + 8, 136), (cx - 8, 136), (cx - 18, 128)], PEAU_AMBRE, 6)
        pouce_x = cx - cote * 20                                            # Pouce écarté vers l'intérieur.
        membre(t, [(cx - cote * 12, 120), (pouce_x, 108), (pouce_x - cote * 4, 96)], 8, PEAU_AMBRE, 3)
        for dx, dy in ((-16, -24), (-6, -32), (6, -30), (16, -22)):         # Quatre doigts longs et bien séparés.
            membre(t, [(cx + dx // 2, 104), (cx + dx, 104 + dy)], 7, PEAU_AMBRE, 3)
    poussiere(t, 95, 28, 130, 120, 90, 7, (170, 210, 200), False)           # Poussière lumineuse en suspension.
    return eclairer(t, [(160, 28, 76, ORANGE), (160, 120, 100, (145, 138, 160)), (36, 175, 110, VERT), (284, 175, 110, VERT)], (118, 116, 152))


# ================================================================== 6. LE CHOIX DU JOUEUR (fenêtre parchemin)
def _police(taille: int):                                     # Une police lisible.
    for nom in ("georgiab.ttf", "arialbd.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(nom, taille)
        except OSError:
            continue
    return ImageFont.load_default()


def avec_choix(grand: Image.Image) -> Image.Image:            # Les deux choix, sur l'image déjà agrandie.
    d = ImageDraw.Draw(grand)
    police = _police(38)
    for i, texte in enumerate(("Crier vers Tomas et Brenna", "Encaisser en silence")):
        x = 24 + i * 626
        d.rounded_rectangle([x, 616, x + 606, 704], 14, fill=(232, 213, 170, 255), outline=(120, 84, 34, 255), width=6)
        d.rounded_rectangle([x + 10, 626, x + 596, 694], 8, outline=(196, 152, 78, 255), width=2)
        d.text((x + 315, 660), texte, font=police, fill=(52, 32, 20, 255), anchor="mm")
    d.polygon([(44, 646), (44, 674), (66, 660)], fill=(150, 58, 40, 255))        # La flèche de sélection.
    return grand


# ================================================================== 6. FABRICATION
IMAGES_CLES = {                                               # Nom du fichier : la fonction qui le dessine.
    "effondrement": effondrement, "nid": nid, "panique": kael_panique, "fuite": fuite, "levier": levier,
    "herse": claquement, "yeux_kael": lambda: bande_yeux("kael"), "yeux_heros": lambda: bande_yeux("heros"),
    "brenna": brenna_baisse, "choix": heros_barreaux, "disparait": disparait, "vagues": vagues, "dallage": dallage,
    "chute": chute, "main": main_tendue, "pov": poing_grille,
    "b_levier": b_levier, "b_herse": b_herse, "b_choix": b_choix, "b_dallage": b_dallage,
    "c_nid": c_nid, "c_levier": c_levier, "c_regard": c_regard, "c_brenna": c_brenna, "c_dallage": c_dallage, "c_chute": c_chute,
}


def fabriquer() -> None:
    SORTIE.mkdir(parents=True, exist_ok=True)
    for nom, dessin in IMAGES_CLES.items():
        grand = dessin().resize((L * 4, H * 4), Image.NEAREST)    # Agrandi 4 fois, sans flou.
        if nom in ("choix", "b_choix"):
            grand = avec_choix(grand)
        grand.convert("RGB").save(SORTIE / f"{nom}.png", optimize=True)


if __name__ == "__main__":
    fabriquer()
    print("Images fabriquées :", SORTIE, len(IMAGES_CLES))
