# dessiner_sept_reveil.py : fabrique la planche du RÉVEIL de Sept (assets/graphismes/scenes/sept_reveil.png).
# Elle sert seulement à la scène. Tout vient de ses calques LPC de marche (vue de face) : mêmes couleurs, même contour.
# Relancer : python outils/scenes/dessiner_sept_reveil.py [apercu.png]   (l'aperçu agrandi 4 fois est facultatif)

import math                                                   # Courbes des mèches.
import os                                                     # Chemins de fichiers.
import sys                                                    # Argument facultatif : l'aperçu agrandi.
from PIL import Image, ImageDraw                              # Dessin pixel par pixel (aucun flou).

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))          # Dossier du projet.
CALQUES = os.path.join(RACINE, "assets/graphismes/lpc/personnages/pnj/sept/standard/walk")    # Ses calques LPC (jamais modifiés).
SORTIE = os.path.join(RACINE, "assets/graphismes/scenes/sept_reveil.png")                     # La planche fabriquée.

CASE = 96                                                     # Côté d'une case de la planche.
BORD = 16                                                     # Décalage d'une image LPC (64) au milieu d'une case (96).
COLONNES, LIGNES = 8, 5                                       # 40 cases.

CONTOUR = (35, 26, 31, 255)                                   # Contour sombre (celui des calques LPC).
PEAU, PEAU_CLAIR, PEAU_OMBRE = (249, 213, 186, 255), (253, 231, 214, 255), (228, 166, 131, 255)   # Sa peau.
ROBE, ROBE_OMBRE = (228, 228, 201, 255), (194, 182, 163, 255) # Le tissu de sa robe.


def calque(nom):                                              # Une image de face (ligne 2, colonne 0) d'un calque.
    for fichier in sorted(os.listdir(CALQUES)):               # Cherche le fichier qui finit par ce nom.
        if fichier.endswith(" " + nom + ".png"):
            return Image.open(os.path.join(CALQUES, fichier)).convert("RGBA").crop((0, 128, 64, 192))
    raise FileNotFoundError(nom)                              # Calque manquant : on s'arrête net.


def vide():                                                   # Une image LPC vide.
    return Image.new("RGBA", (64, 64))


def empiler(*images):                                         # Superpose des images, de la plus basse à la plus haute.
    resultat = vide()
    for image in images:
        resultat.alpha_composite(image)
    return resultat


def garder(image, x0, y0, x1, y1):                            # Ne garde qu'un rectangle d'un calque.
    resultat = vide()
    resultat.paste(image.crop((x0, y0, x1, y1)), (x0, y0))
    return resultat


OMBRE, CHEVEUX_DOS, CORPS = calque("shadow"), calque("hair_bg"), calque("body")               # Les calques d'origine.
PIEDS, JAMBES, JUPE = calque("feet"), calque("legs"), calque("overskirt")
TORSE, CEINTURE = calque("torso"), calque("sash")
TETE, VISAGE, NEZ, SOURCILS, CHEVEUX = [calque(n) for n in ("head", "face", "nose", "eyebrows", "hair_fg")]

BUSTE = empiler(garder(CORPS, 26, 34, 39, 46), garder(TORSE, 24, 34, 41, 46), garder(CEINTURE, 25, 34, 40, 46))   # Buste SANS les bras.
BAS = empiler(garder(CORPS, 24, 46, 41, 64), PIEDS, JAMBES, JUPE, garder(CEINTURE, 0, 46, 64, 64))                # Hanches, jupe, jambes, pieds.
MARCHE = empiler(OMBRE, CHEVEUX_DOS, CORPS, PIEDS, JAMBES, JUPE, TORSE, CEINTURE, TETE, VISAGE, NEZ, SOURCILS, CHEVEUX)   # Sa vraie image de marche.



def tete(yeux, baisse, menton=0):                             # La tête : yeux 0 fermés, 1 mi-clos, 2 ouverts ; baisse 0 à 2 ; menton 0 doux, 1 presque d'origine.
    crane, face = TETE.copy(), VISAGE.copy()                  # Le crâne porte aussi des yeux : on retouche les deux.
    for y in (33, 34, 35):                                    # Le bas du menton, rouge foncé, ressemblait à un grand sourire.
        for x in range(25, 40):
            if crane.getpixel((x, y)) == (0x99, 0x42, 0x3c, 255):
                crane.putpixel((x, y), (204, 134, 101, 255) if menton == 0 else (178, 100, 80, 255))   # Adouci.
    for image in (crane, face):
        if yeux == 2:                                         # Grands ouverts : rien à retoucher.
            break
        for x in (26, 27, 28, 29, 34, 35, 36, 37):            # Les colonnes des deux yeux.
            haut = 29 if yeux == 1 else 28                    # Mi-clos : le haut de l'œil ; fermé : tout l'œil.
            for y in range(haut, 32 if yeux == 0 else 30):
                image.putpixel((x, y), PEAU)                  # La paupière recouvre.
        for x in (27, 28, 29, 34, 35, 36):                    # Le trait des cils.
            image.putpixel((x, 30), (110, 58, 50, 255))
    visage = vide()                                           # Yeux, nez et sourcils, descendus quand la tête est baissée.
    visage.paste(empiler(face, NEZ, SOURCILS), (0, baisse))
    if menton == 0:                                           # La bouche : un petit trait neutre de 2 pixels.
        visage.putpixel((31, 34 + baisse // 2), (174, 102, 82, 255))
        visage.putpixel((32, 34 + baisse // 2), (174, 102, 82, 255))
    return empiler(crane, visage)


def coller(toile, image, dx, dy):                             # Colle une image LPC dans la case, décalée.
    calque_case = Image.new("RGBA", (CASE, CASE))
    calque_case.paste(image, (BORD + dx, BORD + dy))
    toile.alpha_composite(calque_case)


def etirer(toile, image, haut, bas, vers_haut, vers_bas, dx=0, large=0, penche=0):
    # Recopie les lignes [haut, bas) d'un calque sur [vers_haut, vers_bas) : raccourci par lignes entières (net).
    # large écarte les deux moitiés (jupe étalée) ; penche décale le haut de cette partie (buste penché de côté).
    hauteur = max(1, vers_bas - vers_haut)
    for i in range(hauteur):
        source = haut + int((i + 0.5) * (bas - haut) / hauteur)   # La ligne d'origine la plus proche.
        ligne = image.crop((0, source, 64, source + 1))
        decale = dx + round(penche * (1 - i / hauteur))
        if large:                                             # Jupe plus large : moitiés écartées, milieu répété.
            nouvelle = Image.new("RGBA", (64, 1))
            nouvelle.paste(ligne.crop((0, 0, 32, 1)), (-large, 0))
            nouvelle.paste(ligne.crop((32, 0, 64, 1)), (32 + large, 0))
            for x in range(32 - large, 32 + large):
                nouvelle.putpixel((x, 0), ligne.getpixel((31 + (x & 1), 0)))
            ligne = nouvelle
        coller_ligne = Image.new("RGBA", (CASE, CASE))
        coller_ligne.paste(ligne, (BORD + decale, BORD + vers_haut + i))
        toile.alpha_composite(coller_ligne)


def chevelure(toile, image, dx, dy, rx, ry, debut):          # Des cheveux dont les pointes suivent avec un retard (rx, ry).
    for y in range(64):                                       # On parcourt les lignes d'arrivée : aucun trou.
        meilleur = None
        for source in range(64):
            part = min(1.0, max(0.0, (source - debut) / 18.0))    # 0 près du crâne, 1 aux pointes.
            arrivee = source + round(dy + (ry - dy) * part)
            if arrivee <= y:
                meilleur = (source, part, arrivee)
        if meilleur and y - meilleur[2] <= 1:
            source, part, _ = meilleur
            coller_bande = Image.new("RGBA", (CASE, CASE))
            coller_bande.paste(image.crop((0, source, 64, source + 1)), (BORD + round(dx + (rx - dx) * part), BORD + y))
            toile.alpha_composite(coller_bande)


def eventail(toile, force, dy):                               # Ses longs cheveux étalés autour de la tête, sur le lit de feuilles.
    if force <= 0:
        return
    cx, cy = 32, 26 + dy                                      # Le centre de la tête.
    sombre, moyen, clair, blanc = (72, 78, 87, 255), (139, 148, 152, 255), (184, 187, 188, 255), (255, 255, 255, 255)   # Les gris exacts de ses cheveux.
    large, haut_masse, bas_masse = 9 + 9 * force, cy - 12, cy + 7 + 11 * force   # La masse : large et ronde autour de la tête.
    masque = Image.new("RGBA", (CASE, CASE))
    d = ImageDraw.Draw(masque)
    d.ellipse([BORD + cx - large * 0.8, BORD + haut_masse, BORD + cx + large * 0.8, BORD + bas_masse - 4], fill=moyen)   # Le cœur de la chevelure.
    for cote in (-1, 1):                                      # Trois boucles rondes de chaque côté : un contour souple et vivant.
        for px, py, rx, ry in ((0.62, -3, 0.34, 4), (0.72, 5, 0.38, 5), (0.56, 13, 0.3, 5)):
            x, y = BORD + cx + cote * large * px, BORD + cy + py * force
            d.ellipse([x - large * rx, y - ry, x + large * rx, y + ry], fill=moyen)
    for n, angle in enumerate((-28, -8, 12, 32, 52, 68)):    # Des mèches souples qui partent du haut du crâne vers le bord.
        for cote in (-1, 1):
            bx = cx + cote * large * 0.93 * math.cos(math.radians(angle))              # Le bout de la mèche.
            by = (haut_masse + bas_masse) / 2 + (bas_masse - haut_masse) / 2 * 0.93 * math.sin(math.radians(angle))
            a, m = (cx + cote * 7, haut_masse + 8), (cx + cote * large * 0.75, (haut_masse + 8 + by) / 2 - 1)
            courbe = [(BORD + (1 - u) ** 2 * a[0] + 2 * u * (1 - u) * m[0] + u * u * bx,
                       BORD + (1 - u) ** 2 * a[1] + 2 * u * (1 - u) * m[1] + u * u * by) for u in (i / 24 for i in range(25))]
            d.line(courbe, fill=(sombre, clair)[n % 2], width=1)      # Une mèche sombre, une mèche claire...
            if n == 3:
                d.line(courbe[9:17], fill=blanc, width=1)             # ... avec un éclat au milieu.
    contour = Image.new("RGBA", (CASE, CASE))                 # Un pixel de contour, comme ses vrais cheveux.
    for x in range(1, CASE - 1):
        for y in range(1, CASE - 1):
            if not masque.getpixel((x, y))[3] and any(masque.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                contour.putpixel((x, y), (29, 29, 33, 255))
    toile.alpha_composite(contour)
    toile.alpha_composite(masque)


def membrane(toile, haut):                                    # Le voile du cocon qui la couvre, à demi transparent.
    if haut is None:
        return
    bas = 58                                                  # Le bas ne bouge pas : la membrane glisse vers lui.
    def borne(y):                                             # Rien ne dépasse sous le cocon.
        return BORD + min(bas, y)
    large = 24 - max(0, haut - 41) // 2                       # Elle se resserre en glissant.
    bordure = [(x, haut + round(8 * ((x - 32) / large) ** 2)) for x in range(32 - large, 33 + large, 2)]   # Un bord arrondi.
    dessous = [(32 + large - 7, bas - 2), (38, bas), (26, bas), (32 - large + 7, bas - 2)]
    forme = bordure + dessous
    masque = Image.new("L", (CASE, CASE))                     # La forme du voile.
    ImageDraw.Draw(masque).polygon([(BORD + x, borne(y)) for x, y in forme], fill=255)
    voile = Image.new("RGBA", (CASE, CASE))
    for y in range(CASE):                                     # Fine sur la poitrine (on devine les mains), épaisse sur les jambes.
        rang = y - BORD
        opacite = 165 if rang < haut + 7 else 215 if rang < max(48, haut + 8) else 252
        couleur = (104, 214, 180) if rang < 50 else (78, 192, 158) if rang < 54 else (56, 166, 134)
        for x in range(CASE):
            if masque.getpixel((x, y)):
                voile.putpixel((x, y), couleur + (opacite,))
    d = ImageDraw.Draw(voile)
    for x, y in ((14, 8), (23, 10), (41, 10), (50, 8)):       # Des nervures de feuille qui montent du bas.
        if haut + y < bas - 3:
            d.line([(BORD + 32, borne(bas - 1)), (BORD + x, borne(haut + y))], fill=(150, 240, 210, 255), width=1)
    visibles = [(x, y) for x, y in bordure if y < bas - 6]    # Plus de bord clair une fois glissé tout en bas.
    if len(visibles) > 1:
        d.line([(BORD + x, borne(y)) for x, y in visibles], fill=(214, 255, 240, 255), width=1)         # Le bord clair...
        d.line([(BORD + x, borne(y + 1)) for x, y in visibles], fill=(143, 245, 209, 255), width=1)     # ... épais de 2 pixels.
    d.line([(BORD + x, borne(y)) for x, y in dessous], fill=(30, 110, 88, 255), width=1)    # Le bas, ombré.
    toile.alpha_composite(voile)
    if haut <= 40:                                            # Couchée : ses deux mains, l'une sur l'autre, devinées à travers.
        d = ImageDraw.Draw(toile)
        for x, y, teinte in ((28, haut + 3, (196, 200, 170, 255)), (32, haut + 4, (222, 214, 182, 255))):
            d.ellipse([BORD + x, BORD + y, BORD + x + 6, BORD + y + 3], fill=teinte, outline=(72, 132, 108, 255))
            d.point((BORD + x + 2, BORD + y + 1), fill=(240, 232, 206, 255))   # Un reflet sur les doigts.


def bras(toile, epaule, coude, main):                         # Un bras : manche courte, avant-bras, main, contour.
    masque = Image.new("RGBA", (CASE, CASE))
    d = ImageDraw.Draw(masque)
    pts = [(BORD + p[0], BORD + p[1]) for p in (epaule, coude, main)]
    d.line(pts[:2], fill=PEAU, width=3)                       # Le haut du bras.
    d.line(pts[1:], fill=PEAU, width=3)                       # L'avant-bras.
    mx, my = pts[2]
    d.rectangle([mx - 1, my - 1, mx + 1, my + 1], fill=PEAU)  # La main.
    d.point((mx - 1, my - 1), fill=PEAU_CLAIR)
    d.point((mx + 1, my + 1), fill=PEAU_OMBRE)
    d.point((pts[1][0], pts[1][1] + 1), fill=PEAU_OMBRE)      # Le creux du coude.
    ex, ey = pts[0]                                           # La manche courte à l'épaule.
    fx, fy = round(ex + (pts[1][0] - ex) * 0.5), round(ey + (pts[1][1] - ey) * 0.5)
    d.line([(ex, ey), (fx, fy)], fill=ROBE, width=4)
    d.point((fx, fy + 1), fill=ROBE_OMBRE)
    contour = Image.new("RGBA", (CASE, CASE))                 # Un pixel de contour tout autour.
    for x in range(1, CASE - 1):
        for y in range(1, CASE - 1):
            if not masque.getpixel((x, y))[3] and any(masque.getpixel((x + a, y + b))[3] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                contour.putpixel((x, y), CONTOUR)
    toile.alpha_composite(contour)
    toile.alpha_composite(masque)


# ------------------------------------------------------------------ LES 40 POSES
# Coordonnées d'une image LPC (0 à 63). Debout : tête 0, épaules 37, taille 46, pieds 62.
# g / d = bras à l'écran à gauche / à droite : (coude vers l'extérieur, coude vers le bas, main ext., main bas) depuis l'épaule.
BASE = dict(tx=0, ty=0, ep=37, ta=44, pi=50, large=-2, pen=0, yeux=0, baisse=0, ev=1.0, voile=38,
            g=(3, 2, -6, 4), d=(3, 2, -6, 3), sol=False, marche=0, menton=0)   # Couchée : mains l'une sur l'autre sur le ventre.


def pose(precedente, **changements):                          # Une pose = la précédente, avec quelques changements.
    nouvelle = dict(precedente)
    nouvelle.update(changements)
    return nouvelle


def toutes_les_poses():
    poses = [BASE]
    def p(**c):                                               # Ajoute une pose à la suite.
        poses.append(pose(poses[-1], **c))
    # 0 à 2 : couchée, elle respire (yeux fermés) : la poitrine et le voile se soulèvent d'un pixel.
    p(ep=36, voile=37, g=(3, 2, -6, 5), d=(3, 2, -6, 4))
    p(ep=36, ty=-1)
    # 3 à 8 : les paupières s'ouvrent, deux clignements.
    p(yeux=1, ep=37, ty=0, voile=38, g=(3, 2, -6, 4), d=(3, 2, -6, 3)); p(yeux=2)
    p(yeux=0); p(yeux=2); p(yeux=0); p(yeux=2)
    # 9 à 11 : la main du dessus bouge.
    p(d=(3, 2, -5, 1)); p(d=(3, 2, -4, -1)); p(d=(3, 2, -5, 2))
    # 12 à 14 : la membrane commence à glisser, elle prend appui sur un bras.
    p(d=(4, 5, 0, 8), voile=42)
    p(d=(6, 6, 6, 10), voile=44, tx=-1, yeux=1)
    p(g=(4, 5, 0, 8), d=(7, 6, 9, 12), voile=45, tx=-1)
    # 15 à 20 : la tête part en avant et monte, la membrane descend, les cheveux suivent.
    p(ty=-1, ep=36, voile=47, ev=0.85, baisse=1, pen=-1)
    p(ty=-2, ep=35, voile=49, ev=0.68, g=(4, 6, 3, 10))
    p(ty=-3, ep=34, voile=51, ev=0.5, tx=-2, pen=-2)
    p(ty=-4, ep=33, voile=53, ev=0.32, yeux=0, d=(6, 6, 6, 12))
    p(ty=-5, ep=32, voile=55, ev=0.16, tx=-1, pen=-1, g=(4, 6, 3, 11), d=(5, 6, 4, 12))
    p(ty=-6, ep=31, voile=None, ev=0.0, tx=0, pen=0, pi=52, large=1, g=(4, 6, 2, 12), d=(4, 6, 2, 12))
    # 21 à 22 : assise, tête baissée.
    p(ty=-4, ep=33, baisse=2, large=2, g=(4, 7, 1, 13), d=(4, 7, 1, 13))
    p(ty=-5, ep=32)
    # 23 à 24 : elle relève la tête.
    p(ty=-5, ep=32, baisse=1, yeux=1)
    p(ty=-7, ep=31, baisse=0, yeux=2)
    # 25 à 27 : mains posées à côté d'elle, jambes ramenées.
    p(g=(4, 5, 5, 10), d=(4, 5, 5, 10))
    p(pi=50, large=3, ty=-6, g=(5, 5, 6, 11), d=(5, 5, 6, 11))
    p(pi=51, large=2, baisse=1)
    # 28 à 30 : elle glisse vers le bord et pose les pieds par terre.
    p(ta=45, ep=33, ty=-4, pi=55, large=2)
    p(ta=46, ep=35, ty=-2, pi=59, large=1, g=(5, 5, 6, 9), d=(5, 5, 6, 9))
    p(ta=48, ep=38, ty=1, pi=62, large=1, sol=True)
    # 31 à 33 : penchée en avant, elle prend son élan.
    p(ep=40, ty=4, baisse=1, g=(4, 5, 3, 9), d=(4, 5, 3, 9))
    p(ep=42, ty=6, baisse=2, g=(5, 4, 2, 8), d=(5, 4, 2, 8))
    p(ep=41, ty=5, baisse=1)
    # 34 à 37 : debout, léger déséquilibre.
    p(ta=47, ep=39, ty=3, large=0, baisse=0, g=(5, 4, 7, 7), d=(5, 4, 7, 7))
    p(ta=46, ep=38, ty=1, tx=-1, pen=-1, g=(5, 4, 8, 6), d=(5, 4, 6, 8))
    p(ta=45, ep=36, ty=-1, tx=-2, pen=-2, g=(5, 3, 9, 5), d=(4, 5, 5, 9))
    p(ta=46, ep=37, ty=0, tx=1, pen=1, g=(4, 5, 5, 9), d=(5, 3, 8, 6), menton=1)
    # 38 : ses vrais bras, le corps encore un pixel plus bas.
    p(tx=0, pen=0, marche=1)
    # 39 : sa vraie image de marche (raccord invisible).
    poses.append(None)
    return poses


def dessiner(p, avant, repos=True):                                       # Dessine une pose ; « avant » sert au retard des cheveux.
    toile = Image.new("RGBA", (CASE, CASE))
    if p is None:                                             # Dernière case : exactement l'image de marche.
        coller(toile, MARCHE, 0, 0)
        return toile
    if p["marche"]:                                           # Avant-dernière pose : elle finit de se redresser.
        coller(toile, OMBRE, 0, 0)
        coller(toile, garder(MARCHE, 0, 46, 64, 64), 0, 0)    # Jambes et pieds déjà en place.
        coller(toile, garder(empiler(CHEVEUX_DOS, CORPS, TORSE, CEINTURE, tete(2, 0, 1), CHEVEUX), 0, 0, 64, 51), 0, p["marche"])
        return toile
    if p["sol"]:                                              # Pieds par terre : son ombre.
        coller(toile, OMBRE, 0, 0)
    eventail(toile, p["ev"], p["ty"])
    fin_dos = 31 + round((1 - p["ev"]) * 33)                  # Couchée, ses mèches droites sont étalées dans l'éventail ;
    fin_devant = 37 + round((1 - p["ev"]) * 27)               # elles retombent peu à peu quand elle se redresse.
    chevelure(toile, garder(CHEVEUX_DOS, 0, 0, 64, fin_dos), p["tx"], p["ty"], avant["tx"], min(avant["ty"], p["ty"] + 3), 31)
    etirer(toile, BAS, 46, 62, p["ta"], p["pi"], large=p["large"])
    etirer(toile, BUSTE, 35, 46, p["ep"] - 2, p["ta"], penche=p["pen"])
    etirer(toile, BAS, 46, 48, p["ta"], p["ta"] + 2, large=p["large"])        # La ceinture recouvre la jonction.
    coller(toile, tete(p["yeux"], p["baisse"], p["menton"]), p["tx"], p["ty"])
    chevelure(toile, garder(CHEVEUX, 0, 0, 64, fin_devant), p["tx"], p["ty"], avant["tx"], min(avant["ty"], p["ty"] + 3), 31)
    for cote, signe, x in (("g", -1, 25), ("d", 1, 39)):      # Les bras par-dessus les mèches.
        cx, cy, mx, my = p[cote]
        epaule = (x + p["pen"], p["ep"] + 1)
        bras(toile, epaule, (x + signe * cx + p["pen"], p["ep"] + 1 + cy), (x + signe * mx, p["ep"] + 1 + my))
    if repos and not p["sol"]:                                # Ombre douce sous elle : elle repose sur le lit de feuilles.
        ombre = Image.new("RGBA", (CASE, CASE))
        ombre.paste((8, 30, 28, 110), (0, 3), toile.getchannel("A").point(lambda a: 255 if a else 0))
        ombre.alpha_composite(toile)
        toile = ombre
    membrane(toile, p["voile"])                               # Le voile du cocon passe par-dessus tout.
    return toile


def main():
    poses = toutes_les_poses()
    assert len(poses) == COLONNES * LIGNES, len(poses)        # Autant de poses que de cases.
    planche = Image.new("RGBA", (CASE * COLONNES, CASE * LIGNES))
    for i, p in enumerate(poses):
        avant = poses[max(0, i - 1)]
        planche.paste(dessiner(p, avant), (i % COLONNES * CASE, i // COLONNES * CASE))
    os.makedirs(os.path.dirname(SORTIE), exist_ok=True)
    planche.save(SORTIE)
    if len(sys.argv) > 1:                                     # Aperçu agrandi 4 fois, avec les numéros.
        apercu = Image.new("RGBA", planche.size, (30, 90, 75, 255))
        apercu.alpha_composite(planche)
        apercu = apercu.resize((planche.width * 4, planche.height * 4), Image.NEAREST)
        d = ImageDraw.Draw(apercu)
        for i in range(len(poses)):
            d.text((i % COLONNES * CASE * 4 + 6, i // COLONNES * CASE * 4 + 6), str(i), fill=(255, 255, 0))
        apercu.save(sys.argv[1])
    print("planche :", SORTIE, len(poses), "images")


main()
