# Dessine les plans des 2 dernières zones de Valcreux (à valider AVANT de les construire) :
#   plans/champs_moulin_plan.png  et  plans/lisiere_plan.png
# Tout est en CASES (1 case = 32 px dans le jeu). Grille numérotée pour pouvoir dire « case (12, 7) ».
# Lancer : python plans/dessiner_plans_champs_lisiere.py
from PIL import Image, ImageDraw, ImageFont
import random, math, os

ICI = os.path.dirname(os.path.abspath(__file__))       # Le dossier plans/.
C = 24                                                   # Taille d'une case sur l'image (pixels).
M = 30                                                   # Marge pour les numéros de cases.
LEG = 520                                                # Largeur de la légende à droite.
W, H = 40, 30                                            # Taille de chaque zone, en cases.

F = ImageFont.truetype('arial.ttf', 13)
FP = ImageFont.truetype('arial.ttf', 10)
FB = ImageFont.truetype('arialbd.ttf', 13)
FM = ImageFont.truetype('arialbd.ttf', 15)
FT = ImageFont.truetype('arialbd.ttf', 22)

# Couleurs (les mêmes que le plan de Valcreux).
HERBE = (74, 126, 62); HERBE_HAUTE = (52, 98, 46); TERRE = (190, 150, 98); TERRE_BORD = (150, 112, 70)
EAU = (80, 140, 200); EAU_BORD = (60, 110, 170); ARBRE = [(28, 64, 34), (34, 74, 38), (24, 56, 30)]
ARBRE_SOMBRE = [(16, 42, 26), (20, 48, 30), (14, 36, 24)]
ROUGE = (220, 30, 30)


def P(x, y):
    """Case (x, y) -> pixel sur l'image (coin haut-gauche de la case)."""
    return (M + x * C, M + y * C)


def courbe(p0, p1, p2, p3, n=160):
    """Courbe de Bézier (la même que Terrain.courbe dans le jeu), en cases."""
    pts = []
    for i in range(n + 1):
        t = i / n; u = 1 - t
        pts.append(tuple(u**3 * p0[k] + 3 * u * u * t * p1[k] + 3 * u * t * t * p2[k] + t**3 * p3[k] for k in range(2)))
    return pts


class Plan:
    def __init__(self, graine):
        random.seed(graine)
        self.im = Image.new('RGB', (M + W * C + M + LEG, M + H * C + M), (235, 224, 200))
        self.d = ImageDraw.Draw(self.im)
        self.d.rectangle([P(0, 0), P(W, H)], fill=HERBE)
        for _ in range(700):                             # Herbe nuancée.
            x, y = random.uniform(0, W), random.uniform(0, H); r = random.randint(5, 14)
            px, py = P(x, y)
            self.d.ellipse([px - r, py - r, px + r, py + r], fill=random.choice([(66, 114, 56), (74, 126, 62), (80, 132, 66)]))
        self.foret = set()                               # Cases de forêt (bloquées).
        self.numeros = []                                # (n, x, y, texte court) : points d'intérêt.

    # ---------------------------------------------------------------- sol
    def tache(self, centre, rayon, couleur, bord=None):
        (x0, y0), (x1, y1) = P(centre[0] - rayon[0], centre[1] - rayon[1]), P(centre[0] + rayon[0], centre[1] + rayon[1])
        self.d.ellipse([x0, y0, x1, y1], fill=couleur, outline=bord, width=3 if bord else 0)

    def herbe_haute(self, centre, rayon):
        self.tache(centre, rayon, HERBE_HAUTE)
        for _ in range(int(rayon[0] * rayon[1] * 3)):    # Petits traits = herbe haute.
            a = random.uniform(0, 6.28); r = random.uniform(0, 0.9)
            x, y = P(centre[0] + math.cos(a) * rayon[0] * r, centre[1] + math.sin(a) * rayon[1] * r)
            self.d.line([x, y, x - 2, y - 6], fill=(90, 150, 70), width=1); self.d.line([x + 3, y, x + 4, y - 6], fill=(90, 150, 70), width=1)

    def riviere(self, pts, largeur=3.2):
        px = [P(*p) for p in pts]
        self.d.line(px, fill=EAU_BORD, width=int(largeur * C) + 6, joint='curve')
        self.d.line(px, fill=EAU, width=int(largeur * C), joint='curve')
        for p in px[::3]:                                # Ronds aux bouts pour éviter les trous.
            r = largeur * C / 2
        self.d.ellipse([px[0][0] - r, px[0][1] - r, px[0][0] + r, px[0][1] + r], fill=EAU)

    def etang(self, centre, rayon):
        self.tache(centre, (rayon[0] + 0.15, rayon[1] + 0.15), EAU_BORD)
        self.tache(centre, rayon, EAU)

    def chemin(self, pts, largeur=2.2):
        px = [P(*p) for p in pts]
        self.d.line(px, fill=TERRE_BORD, width=int(largeur * C) + 6, joint='curve')
        for p in px:
            r = (largeur * C + 6) / 2
        self.chemins = getattr(self, 'chemins', []) + [(px, largeur)]

    def finir_chemins(self):
        self.finir_taches()
        for px, largeur in getattr(self, 'chemins', []):
            self.d.line(px, fill=TERRE, width=int(largeur * C), joint='curve')
            for p in (px[0], px[-1]):
                r = largeur * C / 2
                self.d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=TERRE)

    def tache_terre(self, centre, rayon):
        self.tache(centre, (rayon[0] + 0.12, rayon[1] + 0.12), TERRE_BORD)
        self.chemins = getattr(self, 'chemins', [])
        self._taches = getattr(self, '_taches', []) + [(centre, rayon)]

    def finir_taches(self):
        for centre, rayon in getattr(self, '_taches', []):
            self.tache(centre, rayon, TERRE)

    # ---------------------------------------------------------------- forêt
    def foret_bords(self, epaisseur, trous, sombre_haut=False, ajouts=()):
        """epaisseur(x, y) -> (nord, sud, ouest, est) en cases. trous = rectangles (x0, y0, x1, y1) laissés libres."""
        arbres = []
        for x in range(W):
            for y in range(H):
                n, s, o, e = epaisseur(x, y)
                dedans = y < n or y >= H - s or x < o or x >= W - e
                if any(a <= x < c and b <= y < dd for a, b, c, dd in ajouts):   # Forêt forcée (ex. pour cacher une clairière).
                    self.foret.add((x, y)); arbres.append((x, y, sombre_haut)); continue
                if not dedans or any(a <= x < c and b <= y < dd for a, b, c, dd in trous):
                    continue
                self.foret.add((x, y))
                arbres.append((x, y, sombre_haut and y < n))
        for x, y in self.foret:                          # Fond sombre sous les arbres.
            self.d.rectangle([P(x, y), P(x + 1, y + 1)], fill=(30, 60, 34))
        for x, y, sombre in sorted(arbres, key=lambda a: a[1]):
            cx, cy = P(x + 0.5 + random.uniform(-0.3, 0.3), y + 0.5 + random.uniform(-0.3, 0.3))
            r = random.randint(int(C * 0.62), int(C * 0.9))
            self.d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=random.choice(ARBRE_SOMBRE if sombre else ARBRE), outline=(12, 30, 18))

    def arbre(self, x, y, r=0.8, couleur=None, fruit=False):
        cx, cy = P(x, y)
        self.d.ellipse([cx - r * C, cy - r * C, cx + r * C, cy + r * C], fill=couleur or random.choice(ARBRE), outline=(12, 30, 18))
        if fruit:
            for _ in range(4):
                fx, fy = cx + random.uniform(-r, r) * C * 0.6, cy + random.uniform(-r, r) * C * 0.6
                self.d.ellipse([fx - 3, fy - 3, fx + 3, fy + 3], fill=(210, 40, 40))

    def buisson(self, x, y):
        cx, cy = P(x, y)
        self.d.ellipse([cx - 9, cy - 8, cx + 9, cy + 8], fill=(48, 100, 44), outline=(20, 50, 24))

    # ---------------------------------------------------------------- objets
    def champ(self, x0, y0, x1, y1, sorte, cloture=True):
        (a, b), (c, d) = P(x0, y0), P(x1, y1)
        a, b, c, d = int(a), int(b), int(c), int(d)
        fond = {'ble': (222, 190, 90), 'mais': (170, 175, 70), 'choux': (120, 90, 55), 'citrouilles': (120, 90, 55), 'potager': (120, 90, 55), 'simples': (110, 85, 55)}[sorte]
        self.d.rectangle([a, b, c, d], fill=fond)
        if sorte in ('ble', 'mais'):                     # Rangées.
            for yy in range(b + 6, d, 8):
                self.d.line([a + 3, yy, c - 3, yy], fill=(190, 150, 50) if sorte == 'ble' else (110, 140, 40), width=3)
        else:                                            # Petits plants.
            col = {'choux': (110, 170, 80), 'citrouilles': (235, 130, 30), 'potager': (90, 160, 70), 'simples': (150, 110, 190)}[sorte]
            for yy in range(b + 8, d - 4, 12):
                for xx in range(a + 8, c - 4, 12):
                    self.d.ellipse([xx - 4, yy - 4, xx + 4, yy + 4], fill=col)
        if cloture:
            self.cloture(x0 - 0.2, y0 - 0.2, x1 + 0.2, y1 + 0.2)

    def cloture(self, x0, y0, x1, y1, ouverture=None):
        (a, b), (c, d) = P(x0, y0), P(x1, y1)
        self.d.rectangle([a, b, c, d], outline=(110, 75, 40), width=3)
        for xx in range(int(a), int(c) + 1, 12):
            self.d.rectangle([xx - 1, b - 2, xx + 1, b + 2], fill=(80, 50, 25)); self.d.rectangle([xx - 1, d - 2, xx + 1, d + 2], fill=(80, 50, 25))
        if ouverture:                                    # Une barrière ouverte (x de début, x de fin, sur le bas).
            o0, o1 = P(ouverture[0], y1)[0], P(ouverture[1], y1)[0]
            self.d.line([o0, d, o1, d], fill=TERRE, width=5)

    def batiment(self, x, y, l, h, entrable, toit=(150, 70, 50), porte=None):
        """(x, y) = coin haut-gauche, l x h cases. La porte est en bas (colonne 'porte' depuis la gauche)."""
        (a, b), (c, d) = P(x, y), P(x + l, y + h)
        self.d.rectangle([a + 4, b + 4, c + 4, d + 4], fill=(30, 40, 25))
        self.d.rectangle([a, b, c, d], fill=toit if entrable else (125, 95, 70), outline=(50, 25, 15), width=2)
        self.d.rectangle([a, d - C, c, d], fill=(225, 205, 160), outline=(50, 25, 15), width=1)
        px = x + (porte if porte is not None else l // 2)
        (pa, pb) = P(px, y + h - 1)
        self.d.rectangle([pa + 5, pb + 4, pa + C - 5, pb + C], fill=(90, 50, 25))

    def roue(self, x, y):
        cx, cy = P(x, y)
        self.d.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], fill=(120, 80, 45), outline=(60, 35, 20), width=3)
        for k in range(8):
            a = k * math.pi / 4
            self.d.line([cx, cy, cx + 20 * math.cos(a), cy + 20 * math.sin(a)], fill=(70, 45, 25), width=3)

    def pont(self, y, x0, x1, couleur=(120, 80, 45)):
        """Pont horizontal sur la rangée y (2 cases de large : y et y+1), de x0 à x1."""
        (a, b), (c, d) = P(x0, y), P(x1, y + 2)
        self.d.rectangle([a, b, c, d], fill=couleur, outline=(70, 45, 25), width=2)
        for xx in range(int(a) + 6, int(c), 8):
            self.d.line([xx, b, xx, d], fill=(90, 60, 32))
        self.d.line([a, b + 2, c, b + 2], fill=(60, 40, 20), width=3); self.d.line([a, d - 2, c, d - 2], fill=(60, 40, 20), width=3)

    def pierres_gue(self, pts):
        for x, y in pts:
            cx, cy = P(x, y)
            self.d.ellipse([cx - 7, cy - 6, cx + 7, cy + 6], fill=(170, 165, 150), outline=(80, 80, 70))

    def objet(self, x, y, forme, couleur, taille=0.35):
        cx, cy = P(x, y); r = taille * C
        if forme == 'rond':
            self.d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=couleur, outline=(0, 0, 0))
        else:
            self.d.rectangle([cx - r, cy - r, cx + r, cy + r], fill=couleur, outline=(0, 0, 0))

    def pnj(self, x, y):
        """Un petit bonhomme bleu = un PNJ (place habituelle de jour)."""
        cx, cy = P(x, y)
        self.d.ellipse([cx - 5, cy - 13, cx + 5, cy - 3], fill=(250, 220, 180), outline=(0, 0, 0))
        self.d.polygon([(cx - 7, cy + 7), (cx + 7, cy + 7), (cx, cy - 4)], fill=(40, 90, 220), outline=(0, 0, 0))

    def numero(self, n, x, y, texte='', cote='d'):
        """Pastille numérotée + étiquette courte sur la carte. cote = d/g/h/b (où écrire le texte)."""
        self.numeros.append((n, x, y, texte, cote))

    def sortie(self, x0, y0, x1, y1, fleche, texte, ouverte=True, cote_texte='d'):
        """Bande rouge sur les cases de sortie + flèche + destination."""
        col = ROUGE if ouverte else (120, 120, 120)
        (a, b), (c, d) = P(x0, y0), P(x1, y1)
        self.d.rectangle([a, b, c, d], fill=col)
        cx, cy = (a + c) / 2, (b + d) / 2
        if fleche is None:                               # Passage fermé : pas de flèche, texte au-dessus.
            tw = self.d.textlength(texte, font=FM)
            self.d.text((c - tw - 4, d + 6), texte, font=FM, fill=(240, 240, 240), stroke_width=3, stroke_fill=col)
            return
        rot = {'haut': 0, 'bas': 180, 'droite': -90, 'gauche': 90}[fleche]
        ox, oy = {'haut': (0, 26), 'bas': (0, -26), 'droite': (-26, 0), 'gauche': (26, 0)}[fleche]
        self.d.regular_polygon((cx + ox, cy + oy, 15), 3, rotation=rot, fill=col, outline=(255, 255, 255))
        tw = self.d.textlength(texte, font=FM)
        tx = {'d': cx + 40, 'g': cx - 40 - tw}[cote_texte]
        ty = cy + oy - 9
        self.d.text((tx, ty), texte, font=FM, fill=(255, 255, 255) if ouverte else (230, 230, 230), stroke_width=3, stroke_fill=col)

    # ---------------------------------------------------------------- finitions
    def grille(self):
        couche = Image.new('RGBA', self.im.size, (0, 0, 0, 0)); g = ImageDraw.Draw(couche)
        for x in range(W + 1):
            g.line([P(x, 0), P(x, H)], fill=(255, 255, 255, 110 if x % 5 == 0 else 38), width=1)
        for y in range(H + 1):
            g.line([P(0, y), P(W, y)], fill=(255, 255, 255, 110 if y % 5 == 0 else 38), width=1)
        self.im.paste(couche, (0, 0), couche); self.d = ImageDraw.Draw(self.im)
        for x in range(W):                               # Numéros de colonnes (haut et bas).
            t = str(x); f = FB if x % 5 == 0 else FP; tw = self.d.textlength(t, font=f)
            for yy in (M - 16, M + H * C + 3):
                self.d.text((M + x * C + C / 2 - tw / 2, yy), t, font=f, fill=(0, 0, 0) if x % 5 == 0 else (90, 80, 70))
        for y in range(H):                               # Numéros de rangées (gauche et droite).
            t = str(y); f = FB if y % 5 == 0 else FP; tw = self.d.textlength(t, font=f)
            for xx in (M - 4 - tw, M + W * C + 4):
                self.d.text((xx, M + y * C + C / 2 - 7), t, font=f, fill=(0, 0, 0) if y % 5 == 0 else (90, 80, 70))

    def pastilles(self):
        for n, x, y, texte, cote in self.numeros:
            cx, cy = P(x, y); t = str(n); tw = self.d.textlength(t, font=FB)
            self.d.ellipse([cx - 10, cy - 10, cx + 10, cy + 10], fill=(255, 240, 200), outline=(0, 0, 0), width=2)
            self.d.text((cx - tw / 2, cy - 8), t, font=FB, fill=(0, 0, 0))
            if texte:
                lw = self.d.textlength(texte, font=FB)
                pos = {'d': (cx + 14, cy - 8), 'g': (cx - 14 - lw, cy - 8), 'h': (cx - lw / 2, cy - 28), 'b': (cx - lw / 2, cy + 12)}[cote]
                self.d.text(pos, texte, font=FB, fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0))

    def legende(self, titre, lignes):
        x0 = M + W * C + M + 14; y = 14
        self.d.text((x0, y), titre, font=FT, fill=(60, 30, 10)); y += 34
        for l in lignes:
            if isinstance(l, tuple):                     # (couleur, texte) = carré de couleur.
                col, txt = l
                if col == 'pnj':
                    self.pnj((x0 + 7 - M) / C, (y + 12 - M) / C)
                else:
                    self.d.rectangle([x0, y + 2, x0 + 14, y + 14], fill=col, outline=(0, 0, 0))
                self.d.text((x0 + 22, y), txt, font=F, fill=(30, 20, 10)); y += 18
            elif l.startswith('#'):                      # Titre de partie.
                y += 6; self.d.text((x0, y), l[1:], font=FM, fill=(110, 40, 10)); y += 20
            else:
                self.d.text((x0, y), l, font=F, fill=(30, 20, 10)); y += 17

    def enregistrer(self, nom):
        self.grille(); self.pastilles()
        self.im.save(os.path.join(ICI, nom)); print('écrit :', nom)


COULEURS = [(HERBE, 'herbe'), (HERBE_HAUTE, 'herbe haute'), (TERRE, 'chemin de terre'), (EAU, 'eau (bloque)'),
            ((30, 60, 34), 'forêt (bloque)'), ((150, 70, 50), 'bâtiment où l\'on ENTRE'), ((125, 95, 70), 'bâtiment fermé'),
            ((222, 190, 90), 'champ (blé / maïs)'), ((120, 90, 55), 'potager, choux, citrouilles'), ('pnj', 'PNJ (place de jour)'),
            (ROUGE, 'SORTIE (E au bord)'), ((120, 120, 120), 'passage fermé en v0.1')]


# ===================================================================== 1. CHAMPS ET MOULIN
def champs():
    p = Plan(11)
    # Le ruisseau de Valcreux continue : il sort de Valcreux vers x = 10 et entre ici en haut, à la même colonne.
    p.riviere(courbe((10, -1), (9.5, 3), (9, 5), (8.5, 7)))
    p.etang((8, 9.2), (4.2, 2.8))                        # L'étang du moulin (la retenue d'eau).
    riv_sud = courbe((10.6, 10.8), (12, 15.5), (4, 22), (6, 31))
    p.riviere(riv_sud)
    p.herbe_haute((3, 27), (3, 2)); p.herbe_haute((35, 25.5), (3, 1.6)); p.herbe_haute((22, 26), (3, 1.3))
    # Forêt sur les bords, sauf : le chemin de Valcreux (haut), la rivière (haut et bas), la barrière (droite).
    def ep(x, y):
        return (1.6 + 0.9 * math.sin(x * 0.7) + 0.6 * math.sin(x * 1.9), 2.0 + 1.0 * math.sin(x * 0.5 + 1),
                1.4 + 0.8 * math.sin(y * 0.6), 2.0 + 1.0 * math.sin(y * 0.55 + 2))
    p.foret_bords(ep, [(16, 0, 24, 4), (6, 0, 13, 6), (4, 27, 9, 30), (35, 20, 40, 24)])
    # Les chemins (courbes douces) : arrivée de Valcreux à la même colonne (x = 19,5).
    p.chemin(courbe((19.5, -1), (19.5, 4), (21, 7), (21, 11)))                   # Valcreux -> carrefour
    p.chemin([(21, 11), (18, 12.3), (15.5, 12.5)])                               # -> porte du moulin
    p.chemin([(20.2, 6.5), (23, 7.6), (24.5, 7.6)], 1.6)                          # -> maison du meunier
    p.chemin(courbe((15.5, 12.5), (13, 13), (13.5, 16.5), (12.8, 16.5)), 1.8)        # moulin -> pont
    p.chemin([(6, 16.5), (2.5, 17.5)], 1.8)                                      # pont -> rive ouest
    p.chemin(courbe((21, 11), (22, 16), (24, 20.5), (28.5, 21.5)))               # carrefour -> cour de la ferme
    p.chemin([(28.5, 21.5), (34, 21.8), (40, 21.8)], 1.8)                        # cour -> barrière (fermée)
    p.chemin([(21, 11), (26, 9.6), (36, 9.6)], 1.4)                              # sentier entre les champs
    p.tache_terre((29, 22.3), (3.2, 1.8))                                        # La cour de la ferme.
    p.finir_chemins()
    # Pont de bois (2 cases de large, le chemin arrive tout droit sur ses rangées 16-17).
    p.pont(15.6, 6.0, 12.8)
    # Rive ouest : verger, ruches, ponton, pierre gravée cachée.
    for (x, y) in [(2.5, 20), (5, 20.5), (2.7, 22.8), (5.3, 23.3), (3.6, 25.2)]:
        p.arbre(x, y, 0.75, fruit=True)
    for x in (2.2, 3.2):
        p.objet(x, 14.6, 'carre', (230, 190, 60), 0.28)                          # ruches
    p.d.rectangle([P(3.6, 8.7), P(5.2, 9.5)], fill=(140, 95, 50), outline=(70, 45, 25), width=2)   # ponton
    for (x, y) in [(2.4, 11.4), (3.4, 11.8), (1.9, 12.4)]:
        p.buisson(x, y)
    p.objet(2.6, 10.6, 'carre', (160, 160, 175), 0.3)                            # pierre gravée (cachée derrière les buissons)
    # Le moulin à eau (entrable) : la roue tourne dans l'eau qui sort de l'étang.
    p.batiment(12.6, 6.5, 6, 5, True, toit=(150, 70, 50), porte=3)
    p.roue(12.3, 10.4)
    # Maison du meunier (fermée, on frappe), jardinet, linge.
    p.batiment(23, 2.6, 5, 4, False, porte=2)
    p.cloture(28.3, 3.3, 30.2, 6.2); p.champ(28.6, 3.6, 29.9, 5.9, 'potager', cloture=False)
    p.objet(17.5, 13.8, 'carre', (230, 220, 190), 0.3); p.objet(18.4, 13.8, 'carre', (230, 220, 190), 0.3)   # sacs de farine
    p.objet(19.6, 4.0, 'carre', (120, 80, 40), 0.32)                             # panneau d'arrivée
    # Les champs (clôturés), entre la maison du meunier et la ferme.
    p.champ(24.5, 11, 30.5, 15.5, 'ble'); p.champ(31.5, 11, 36.5, 15.5, 'mais')
    p.champ(31, 3, 36, 8.2, 'ble')
    p.champ(25, 17, 29, 19, 'choux', cloture=False); p.cloture(24.8, 16.8, 29.2, 19.2)
    p.champ(14.5, 18, 19.5, 21.5, 'citrouilles')
    for (tx, ty, t) in [(33.5, 2.2, 'blé'), (34, 10.2, 'maïs'), (27.5, 10.2, 'blé'), (27, 16.0, 'choux')]:
        tw = p.d.textlength(t, font=FB); p.d.text((P(tx, ty)[0] - tw / 2, P(tx, ty)[1]), t, font=FB, fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0))
    p.objet(27.5, 13.2, 'rond', (200, 170, 110), 0.38)                           # épouvantail (avec le chapeau de Léna)
    # La ferme : maison (entrable), grange (fermée), poulailler, puits, meule, charrette.
    p.batiment(30, 16.5, 5, 4, True, toit=(150, 70, 50), porte=1)
    p.batiment(35.2, 15.5, 2.8, 5, False, porte=1)
    p.cloture(23.2, 22.2, 25.8, 25.2); p.objet(24.5, 23.4, 'carre', (190, 120, 60), 0.4)   # poulailler + enclos
    p.objet(30.8, 24.1, 'rond', (120, 120, 140), 0.38)                           # puits
    p.objet(34.5, 24.4, 'rond', (225, 200, 100), 0.55)                           # meule de foin
    p.objet(27.2, 24.5, 'carre', (140, 95, 50), 0.4)                             # charrette
    p.d.line([P(38.4, 20.6), P(38.4, 23.0)], fill=(90, 55, 25), width=6)          # barrière fermée
    # Lavoir au bord de la rivière, arbre isolé, arbre du pique-nique.
    p.objet(11.4, 21.3, 'carre', (175, 170, 160), 0.45)
    for (x, y) in [(20.5, 15), (16.5, 24.5), (36.8, 11.2)]:
        p.arbre(x, y, 0.85)
    for (x, y) in [(15, 3.8), (13.5, 4.3), (25.5, 20.5), (30, 9.2)]:
        p.buisson(x, y)
    # PNJ (place de jour).
    for (x, y) in [(16, 13.4), (11, 19.8), (31, 22.4), (21, 16.2), (4.4, 8.4)]:
        p.pnj(x, y)
    # Points d'intérêt (numéros = légende).
    p.numero(1, 15.6, 8.4, 'Moulin', 'h')
    p.numero(2, 12.3, 10.4, 'roue', 'g')
    p.numero(3, 25.5, 4.3, 'Maison du meunier', 'b')
    p.numero(4, 8.2, 7.3, 'étang', 'h')
    p.numero(5, 8.7, 15.2, 'pont', 'h')
    p.numero(6, 4.4, 9.1, 'ponton', 'g')
    p.numero(7, 2.6, 10.6, '', 'd')
    p.numero(8, 2.7, 14.6, 'ruches', 'b')
    p.numero(9, 4, 21.8, 'verger', 'd')
    p.numero(10, 27.5, 13.2, 'épouvantail', 'b')
    p.numero(11, 32.5, 18.5, 'Ferme', 'h')
    p.numero(12, 36.6, 18.0, '', 'd')
    p.numero(13, 24.5, 23.4, 'poulailler', 'b')
    p.numero(14, 11.4, 21.3, 'lavoir', 'd')
    p.numero(15, 17, 19.7, 'citrouilles', 'b')
    p.numero(16, 19.6, 4.0, '', 'd')
    p.numero(17, 38.4, 21.8, '', 'd')
    p.numero(18, 34.5, 24.4, '', 'd')
    p.numero(19, 20.5, 15, '', 'd')
    # Sortie : retour vers Valcreux (en haut, mêmes colonnes que la sortie sud de Valcreux).
    p.sortie(17, 0, 23, 0.45, 'haut', 'Valcreux', True, 'd')
    p.sortie(39.55, 20.5, 40, 23, None, 'Fermes (plus tard)', False, 'g')
    p.legende('CHAMPS ET MOULIN  (plan v1)', [
        '40 x 30 cases. Au SUD de Valcreux. Grille : 1 case = 32 px.',
        '#Couleurs', *COULEURS,
        '#Points d\'intérêt',
        '1  Moulin à eau (on ENTRE : meules, sacs, Bertrand)',
        '2  Roue à aubes (tourne, bruit d\'eau)',
        '3  Maison du meunier + potager (fermée, frapper)',
        '4  Étang du moulin (nénuphars, poissons)',
        '5  Pont de bois (2 cases, chemin tout droit)',
        '6  Ponton de pêche (le vieux Tobias)',
        '7  SECRET : pierre gravée de 7 glyphes,',
        '     cachée derrière les buissons (indice Crypte)',
        '8  Ruches (bourdonnement)   9  Verger (pommiers)',
        '10 Épouvantail qui porte le chapeau de Léna',
        '11 Ferme des Gaudin (on ENTRE)  12 Grange (fermée)',
        '13 Poulailler + poules   14 Lavoir (Pia y joue)',
        '15 Champ de citrouilles  16 Panneau « Valcreux »',
        '17 Barrière fermée (fermes isolées : plus tard)',
        '18 Meule de foin   19 Grand chêne (sieste de Gilles)',
        '#Sorties',
        'Haut (x 17-22) -> Valcreux (arrivée case 19, 42)',
        'Arrivée ici depuis Valcreux : case (19, 2)',
    ])
    p.enregistrer('champs_moulin_plan.png')


# ===================================================================== 2. LA LISIÈRE
def lisiere():
    p = Plan(23)
    # Le ruisseau descend du Bois et entre dans Valcreux en haut vers x = 14 : ici il sort en bas à la même colonne.
    riv = courbe((7, -1), (4, 9), (17, 15), (14, 31))
    p.riviere(riv)
    p.herbe_haute((20, 8), (3.2, 2.2)); p.herbe_haute((36, 25), (2.6, 2.0)); p.herbe_haute((9, 25), (2.6, 1.8))
    # Forêt : très épaisse et sombre en haut (le Bois des Murmures), plus claire sur les côtés.
    def ep(x, y):
        return (5.0 + 1.6 * math.sin(x * 0.45) + 0.8 * math.sin(x * 1.4), 1.5 + 0.8 * math.sin(x * 0.6),
                1.6 + 1.0 * math.sin(y * 0.5 + 1), 2.0 + 1.0 * math.sin(y * 0.6))
    p.foret_bords(ep, [(28, 0, 37, 7), (4, 0, 11, 8), (25, 27, 35, 30), (11, 26, 18, 30), (1, 1, 6, 7)], sombre_haut=True,
                  ajouts=[(0, 0, 6, 1), (0, 7, 6, 9), (0, 0, 1, 9)])
    # Arbres en groupes dans la zone de transition (lisière = arbres de plus en plus espacés vers le sud).
    for (x, y) in [(24, 5.5), (25.5, 6.8), (23, 7.2), (37, 6.5), (36, 8), (19.5, 4.6), (22, 3.8), (13, 5.5), (14.5, 6.5),
                   (2.5, 13), (3.5, 14.5), (37.5, 12), (21, 24.5), (22.5, 26), (36.5, 20.5), (9, 21.5)]:
        p.arbre(x, y, random.uniform(0.6, 0.9))
    for (x, y) in [(26, 25), (24, 21), (11.5, 11), (20, 12), (33, 25), (35, 11), (17, 8.5), (8, 17.5), (12, 25.5)]:
        p.buisson(x, y)
    for (x, y) in [(33, 20), (35.5, 22), (31.5, 22.5), (37, 23.5), (34, 23.8)]:
        p.objet(x, y, 'rond', (130, 95, 60), 0.28)                               # souches (arbres coupés)
    # Chemins.
    p.chemin(courbe((30, 31), (30, 25), (27.5, 21), (26.5, 17)))                 # Valcreux -> Vieux Chêne
    p.chemin(courbe((26.5, 17), (26, 12), (31, 8), (31.5, -1)))                  # Vieux Chêne -> Bois des Murmures
    p.chemin(courbe((26.5, 17), (22, 18), (19, 19.8), (16.6, 19.8)), 1.8)       # -> passerelle (rangées 19-20)
    p.chemin([(10.4, 19.8), (8.5, 19.8), (7, 18.8)], 1.6)                          # passerelle -> cabane d'Ysolde
    p.chemin(courbe((28.5, 22), (31, 20.5), (33, 19), (34.5, 18.2)), 1.6)        # -> camp du bûcheron
    p.tache_terre((26, 16.5), (2.4, 1.8))                                        # Petite place du Vieux Chêne.
    p.finir_chemins()
    # Passerelle sur le ruisseau (2 cases, chemin tout droit sur ses rangées).
    p.pont(18.8, 10.4, 16.6)
    # Gué secret : pierres plates en amont, vers la clairière cachée.
    p.pierres_gue([(4.1, 5.0), (5.3, 5.5), (6.5, 5.3), (7.7, 5.8)])
    # Clairière cachée (nord-ouest) : oratoire de Sylve + cercle de champignons.
    p.d.rectangle([P(1.3, 2.3), P(2.7, 3.7)], fill=(160, 160, 150), outline=(0, 0, 0), width=2)
    for k in range(8):
        a = k * math.pi / 4; cx, cy = P(3.2 + 1.0 * math.cos(a), 5.0 + 0.8 * math.sin(a))
        p.d.ellipse([cx - 4, cy - 4, cx + 4, cy + 4], fill=(230, 220, 200), outline=(120, 60, 40))
    # Le Vieux Chêne (grand arbre repère) + panneau.
    p.arbre(22.8, 15.3, 1.6, couleur=(46, 92, 40))
    p.objet(28.3, 15.0, 'carre', (120, 80, 40), 0.32)
    # Poste de garde : barrière en travers du chemin + guérite.
    p.d.line([P(29.6, 4.4), P(33.6, 4.4)], fill=(150, 30, 30), width=7)
    p.d.line([P(29.6, 4.4), P(33.6, 4.4)], fill=(240, 240, 240), width=2)
    p.batiment(34, 2.6, 2, 3, False, porte=0)
    p.objet(28.4, 6.8, 'carre', (150, 150, 165), 0.32)                           # borne aux 7 glyphes
    for k in range(4):                                                           # racines qui traversent le chemin
        y = 1.0 + k * 0.7; p.d.line([P(29.8, y), P(30.8, y + 0.4), P(32.6, y - 0.2)], fill=(95, 65, 35), width=4)
    # Cabane de la mère Ysolde (entrable) + jardin de simples + séchoir.
    p.batiment(4.2, 14.6, 5, 4, True, toit=(150, 70, 50), porte=2)
    p.champ(3.2, 21, 7.5, 24, 'simples'); p.objet(8.6, 21.3, 'rond', (60, 60, 60), 0.32)   # chaudron
    # Camp du bûcheron : cabane (fermée), rondins, billot.
    p.batiment(33, 13.6, 4, 4, False, porte=1)
    p.objet(37.4, 16.5, 'carre', (140, 95, 55), 0.45); p.objet(31.8, 18.6, 'rond', (150, 110, 70), 0.33)
    # Arbre creux (secret) derrière la cabane du bûcheron.
    p.arbre(38, 10.4, 0.85, couleur=(60, 80, 40)); p.d.ellipse([P(37.8, 10.3), P(38.3, 10.9)], fill=(20, 15, 10))
    # Buissons à baies, rochers près de l'eau.
    for (x, y) in [(18.5, 22.5), (20, 23)]:
        p.objet(x, y, 'rond', (60, 70, 160), 0.3)
    for (x, y) in [(16.8, 24.5), (11.2, 14.2)]:
        p.objet(x, y, 'rond', (140, 140, 130), 0.35)
    # PNJ.
    for (x, y) in [(31.6, 5.6), (6.5, 20.0), (32.6, 19.5), (24.5, 17.6)]:
        p.pnj(x, y)
    p.numero(1, 22.8, 15.3, 'Vieux Chêne', 'g')
    p.numero(2, 28.3, 15.0, 'panneau', 'd')
    p.numero(3, 29.2, 4.4, 'barrière', 'g')
    p.numero(4, 35, 3.6, 'guérite', 'd')
    p.numero(5, 28.4, 6.8, 'borne', 'g')
    p.numero(6, 29.6, 2.3, 'racines', 'g')
    p.numero(7, 6.7, 16.0, 'Cabane d\'Ysolde', 'h')
    p.numero(8, 5.3, 22.5, 'simples', 'b')
    p.numero(9, 14.3, 19.8, 'passerelle', 'b')
    p.numero(10, 35, 15.3, 'bûcheron', 'h')
    p.numero(11, 34.5, 21.5, 'souches', 'b')
    p.numero(12, 38, 10.4, '', 'g')
    p.numero(13, 5.9, 5.4, 'gué', 'b')
    p.numero(14, 2, 3, '', 'd')
    p.numero(15, 19.2, 22.7, 'baies', 'b')
    p.numero(16, 20, 8, 'hautes herbes', 'b')
    # Sorties.
    p.sortie(27, 29.55, 33, 30, 'bas', 'Valcreux', True, 'd')
    p.sortie(29, 0, 34, 0.45, 'haut', 'Bois des Murmures', True, 'd')
    p.legende('LA LISIÈRE  (plan v1)', [
        '40 x 30 cases. Au NORD de Valcreux. Grille : 1 case = 32 px.',
        'Plus on monte, plus la forêt est dense et sombre.',
        '#Couleurs', *COULEURS,
        '#Points d\'intérêt',
        '1  Vieux Chêne (arbre géant, repère du carrefour)',
        '2  Panneau : Bois des Murmures / Ysolde / Valcreux',
        '3  Barrière + garde Willem (v0.1 : on ne passe pas)',
        '4  Guérite du garde   5  Borne ancienne aux 7 glyphes',
        '6  Grosses racines sur le chemin (le Bois commence)',
        '7  Cabane de la mère Ysolde, herboriste (on ENTRE)',
        '8  Jardin de simples + chaudron',
        '9  Passerelle de bois (2 cases)',
        '10 Cabane d\'Osric le bûcheron (fermée)',
        '11 Coupe de bois : souches, rondins, billot',
        '12 SECRET : arbre creux (bout de vieille carte)',
        '13 SECRET : gué de pierres plates',
        '14 Clairière cachée : oratoire de Sylve,',
        '     cercle de champignons (lucioles la nuit)',
        '15 Buissons à baies   16 Hautes herbes',
        '#Sorties',
        'Bas (x 27-32) -> Valcreux (arrivée case 30, 2)',
        'Haut (x 29-33) -> Bois des Murmures (v0.3)',
        'Arrivée ici depuis Valcreux : case (30, 27)',
    ])
    p.enregistrer('lisiere_plan.png')


champs()
lisiere()
