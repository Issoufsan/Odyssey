# choix_maquettes_1512.py : la 3e série de maquettes (15/12), d'après les réponses d'Issouf du 15/12 :
# combat (les deux aspects inversés, la dernière), fenêtre du Système améliorée, icônes des points de force du sac.
# Appelé par fabriquer_choix.py.

import choix_maquettes_1412 as m          # Les blocs de la 1re série (cases, fiches, écran plein...).
import choix_maquettes_1412b as m2        # La 2e série (les points de force).
import fabriquer_choix as f               # Les blocs communs.
from PIL import Image, ImageDraw

OR, OR2, CASE, BORD, NOIR, VERT = m.OR, m.OR2, m.CASE, m.BORD, m.NOIR, m.VERT
PALE = "#cfc6b2"                          # Le texte secondaire, assez clair pour être lu.
ICONES = ("A_Armour02", "A_Armor04", "C_Elm04", "S_Magic02", "S_Holy01", "S_Buff11", "I_Book", "W_Staff05",
          "C_Elm03", "I_Amethist", "A_Armour03", "S_Shadow15", "E_Metal03", "I_Crystal01")   # Icônes du jeu en plus.


# ------------------------------------------------------------------ LES IMAGES
# Un bouclier dessiné pixel par pixel (34 x 34, comme les autres icônes : le jeu n'en a pas).
def _bouclier(fond: str, clair: str, motif: str, dessin: str = "croix") -> Image.Image:
    im = Image.new("RGBA", (34, 34), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    forme = lambda r: [(5 + r, 4 + r), (28 - r, 4 + r), (28 - r, 17), (25 - r, 23 - r // 2), (17, 30 - r), (16, 30 - r), (8 + r, 23 - r // 2), (5 + r, 17)]
    d.polygon(forme(0), fill="#1a1210")                                  # Le contour sombre.
    d.polygon(forme(1), fill="#e8c46a")                                  # Le bord doré.
    d.polygon(forme(4), fill=fond)                                       # Le champ.
    d.polygon([(9, 8), (16, 8), (16, 25), (11, 20), (9, 16)], fill=clair)   # La moitié éclairée.
    if dessin == "croix":
        d.rectangle((15, 8, 18, 25), fill=motif)                         # La croix.
        d.rectangle((9, 13, 24, 16), fill=motif)
    elif dessin == "etoile":                                             # Une étoile à 4 branches (16/12).
        d.polygon([(16, 9), (18, 14), (23, 16), (18, 18), (16, 23), (14, 18), (9, 16), (14, 14)], fill=motif)
    elif dessin == "chevron":                                            # Deux chevrons.
        for y in (10, 16):
            d.polygon([(10, y + 4), (16, y), (17, y), (23, y + 4), (23, y + 7), (17, y + 3), (16, y + 3), (10, y + 7)], fill=motif)
    elif dessin == "clou":                                               # Un bouton de métal au milieu.
        d.ellipse((12, 11, 21, 20), fill="#1a1210")
        d.ellipse((13, 12, 20, 19), fill=motif)
        d.rectangle((14, 13, 16, 14), fill="#ffffff")
    return im


def images() -> None:
    for n in ICONES:
        Image.open(f.ICONES_JEU / f"{n}.png").save(f.NOUVEAU / f"{n}.png")
    _bouclier("#2f5da8", "#4a7fd0", "#f4e6b8").save(f.NOUVEAU / "bouclier_bleu.png")
    _bouclier("#7a4a26", "#9c6636", "#d9dde6").save(f.NOUVEAU / "bouclier_bois.png")
    for dessin in ("etoile", "chevron", "clou"):                         # La retouche du 16/12 : sans la croix.
        _bouclier("#2f5da8", "#4a7fd0", "#f4e6b8", dessin).save(f.NOUVEAU / f"bouclier_{dessin}.png")
    tas_de_caisses()
    f._capture(f.RACINE / "captures" / "photos" / "heros.png", "photo_systeme.png")   # La fenêtre d'aujourd'hui, pour comparer.


# Le tas de caisses (#38, 15/12) : 3 idées avec les vrais dessins du jeu, à côté du héros, agrandies 4 fois.
def tas_de_caisses() -> None:
    decors = f.RACINE / "assets/graphismes/lpc"
    ferme = Image.open(decors / "divers/ferme_magie_interface/submission_daneeklu/submission_daneeklu/tilesets/farming_fishing.png").convert("RGBA")
    base = Image.open(decors / "decors/Atlas/base_out_atlas.png").convert("RGBA")
    bac, tonneaux, tonneau = ferme.crop((160, 262, 192, 298)), base.crop((608, 514, 656, 575)), base.crop((578, 458, 606, 496))   # Les découpes du jeu.
    heros = Image.open(f.NOUVEAU / "heros_face.png").convert("RGBA")
    heros = heros.resize((heros.width // 2, heros.height // 2), Image.NEAREST)   # L'image du site est agrandie 2 fois : vraie taille.
    heros = heros.crop(heros.getbbox())
    SOL = 84                                   # La ligne du sol, en pixels.
    for nom, objets in {"A": [(bac, 70), (bac, 101)], "B": [(tonneaux, 78)], "C": [(bac, 62), (bac, 93), (tonneau, 127)]}.items():
        image = Image.new("RGBA", (176, 100), (46, 128, 48, 255))   # L'herbe du jeu.
        ImageDraw.Draw(image).rectangle((0, 70, 176, 100), fill=(190, 144, 78, 255))   # Le chemin.
        for dessin, x in [(heros, 18)] + objets:
            image.alpha_composite(dessin, (x, SOL - dessin.height))   # Tout est posé sur la même ligne.
        image.resize((704, 400), Image.NEAREST).save(f.NOUVEAU / f"tas_{nom}.png")


# ------------------------------------------------------------------ 1. COMBAT : le losange d'abord, les cases du bandeau ensuite
TEINTES = {"Z": "#e0703a", "Q": "#e6cf5a", "D": "#c9d3e6", "S": "#6fb2ee"}   # Une couleur par sorte d'action (2e idée).


def combat(style: str) -> str:
    couleur = style == "B"
    places = {"Z": (1, 0), "Q": (0, 1), "D": (2, 1), "S": (1, 2)}        # Z en haut, Q à gauche, D à droite, S en bas.
    losange = ""
    for touche, nom, icone in m.TYPES:                                   # 1er menu : les 4 sortes d'action, en losange.
        px, py = places[touche]
        choisi, teinte = touche == "D", TEINTES[touche] if couleur else OR2
        bord = teinte if choisi or couleur else "#5c5040"
        losange += (f'<div style="position:absolute;left:{14 + px * 95}px;top:{396 + py * 45}px;width:120px;height:41px;display:flex;align-items:center;gap:5px;padding:0 7px;'
                    f'background:{"linear-gradient(#4a3a22,#2a2016)" if choisi else "linear-gradient(#241c30,#15101e)"};border:2px solid {bord};border-radius:8px;{f"box-shadow:0 0 10px {teinte}88" if choisi else ""}">'
                    f'<b style="color:{teinte};font-size:15px">{touche}</b>{m._ic(icone, 22)}<b style="font-size:15px;color:{"#fff" if choisi else PALE}">{nom}</b></div>')
    cases = ""
    for k, (touche, nom, degats, precision, cout) in enumerate(m.COUPS):  # 2e menu : les attaques, avec l'aspect des cases du bandeau.
        choisi = k == 0
        cases += (f'<div style="display:grid;grid-template-columns:20px 1fr 62px 50px;align-items:center;height:31px;margin-bottom:3px;padding:0 10px;font-size:18px;border-radius:5px;'
                  f'{f"background:linear-gradient(90deg,#4a3a22,#231b2c);box-shadow:inset 3px 0 0 {OR2};color:#fff" if choisi else f"background:#1a1424;color:{PALE}"}">'
                  f'<b style="color:{OR2}">{touche}</b><b>{nom}</b><span>{degats} dég.</span><span style="color:#9cc4ff;text-align:right">{cout}</span></div>')
    detail = (f'<b style="font-size:21px;color:{OR2}">Coup d\'épée</b><div style="font-size:17px;line-height:1.4;margin-top:2px">Un coup simple et sûr.<br>Dégâts <b>8</b> · Précision <b>95 %</b></div>'
              f'<div style="font-size:14px;color:{PALE};margin-top:12px;white-space:nowrap">E : valider · A : retour · Tab : objets</div>')
    coin = lambda x: f'<div style="position:absolute;left:{x}px;top:378px;width:14px;height:14px;transform:rotate(45deg);background:{OR2};border:2px solid #3a2a12"></div>'   # Un losange doré aux séparations.
    trait = lambda x: f'<div style="position:absolute;left:{x}px;top:394px;width:2px;height:136px;background:linear-gradient({OR},transparent)"></div>'
    bandeau = (f'<div style="position:absolute;left:0;right:0;top:384px;bottom:0;background:linear-gradient(#1d1628,#0c0912);border-top:3px solid {OR};box-shadow:0 -1px 0 #3a2a12,inset 0 3px 0 #3a2a12"></div>')
    menu = (bandeau + losange + trait(334) + coin(328) + f'<div style="position:absolute;left:350px;top:394px;width:330px">{cases}</div>'
            + trait(696) + coin(690) + f'<div style="position:absolute;left:716px;top:394px;width:232px">{detail}</div>')
    return f.ecran_photo("nouveau/combat_scene.png", m._fiches() + menu)


# ------------------------------------------------------------------ 2. LA FENÊTRE DU SYSTÈME (celle du jeu, améliorée ; sans le héros)
STATS = (("Force", 7, "W_Sword001", "Dégâts des coups : +1 par point."), ("Agilité", 5, "A_Shoes01", "Agir plus tôt, esquiver, coups critiques."),
         ("Endurance", 5, "S_Holy01", "Défense ; +10 PV tous les 3 points."), ("Esprit", 5, "S_Magic02", "Dégâts et défense des éléments ; PM."))
TOTAUX = (("Vie", "60"), ("PM", "10"), ("Coups", "+7"), ("Sorts", "+5"), ("Défense", "5"), ("Éléments", "5"), ("Vitesse", "5"), ("Critique", "2 %"))


def systeme(style: str) -> str:
    bleu = style == "C"                                                  # C : la lumière bleue du Système ; A et B : sombre et doré.
    accent, fond, case, bord = ("#9fd0ff", "linear-gradient(#0e1a30,#0a1020)", "#14233f", "#35548a") if bleu else (OR2, "#120f1a", CASE, BORD)
    cadre = f"border:2px solid {accent};box-shadow:0 0 18px #4a90e066,inset 0 0 30px #2a5aa044" if bleu else f"border:3px solid {OR}"
    onglets = "".join(f'<div style="padding:4px 20px;font-size:17px;border:2px solid {accent if n == "Héros" else "#5a4c34"};border-bottom:0;border-radius:8px 8px 0 0;background:{"#0e1a30" if bleu and n == "Héros" else "#15111a"};color:{accent if n == "Héros" else PALE}">{n} ({t})</div>'
                      for n, t in (("Sac", "I"), ("Héros", "C"), ("Journal", "J")))
    nom = "Fenêtre du Système" if style == "A" else "Système"            # Le titre, entre deux runes, toujours bien visible.
    titre = (f'<div style="display:flex;align-items:center;gap:18px;justify-content:center"><div style="flex:1;height:2px;background:linear-gradient(90deg,transparent,{accent})"></div>'
             f'<b style="font-size:33px;line-height:1;color:{accent};{"text-shadow:0 0 12px #4a90e0" if bleu else ""}">ᛟ&nbsp; {nom} &nbsp;ᛟ</b><div style="flex:1;height:2px;background:linear-gradient(90deg,{accent},transparent)"></div></div>')
    niveau = (f'<div style="display:flex;align-items:center;gap:16px;margin:12px 0 10px;font-size:20px"><b style="color:{accent}">Niveau 1</b>'
              f'<div style="flex:1;height:14px;background:#0a0810;border:1px solid {bord};border-radius:7px;overflow:hidden"><div style="width:60%;height:100%;background:{accent}"></div></div><span>XP 12 / 20</span>'
              f'<b style="padding:4px 12px;border-radius:6px;background:{accent};color:#120f1a">2 points à répartir</b></div>')
    large = style != "B"                                                 # B : deux parties, donc des lignes plus courtes.
    bouton = lambda t: f'<span style="display:inline-flex;width:32px;height:32px;align-items:center;justify-content:center;border:2px solid {bord};border-radius:6px;background:#0d0b13;font-size:21px">{t}</span>'
    lignes = "".join(f'<div style="display:grid;grid-template-columns:40px 112px 40px 78px{" 1fr" if large else ""};gap:8px;align-items:center;height:{57 if large else 58}px;margin-bottom:7px;padding:0 14px;background:{case};border:2px solid {accent if k == 0 else bord};border-radius:7px">'
                     f'{m._ic(i, 32)}<b style="font-size:21px;color:{accent}">{n}</b><b style="font-size:25px">{v}</b><span style="display:flex;gap:8px">{bouton("−")}{bouton("+")}</span>'
                     + (f'<span style="font-size:17px;color:{PALE}">{t}</span>' if large else "") + "</div>" for k, (n, v, i, t) in enumerate(STATS))
    if large:                                                            # Les totaux : 8 petites plaques, toutes de la même taille.
        bas = '<div style="display:grid;grid-template-columns:repeat(8,1fr);gap:7px;margin-top:10px">' + "".join(
            f'<div style="text-align:center;background:#0d0b13;border:1px solid {bord};border-radius:6px;padding:5px 0"><div style="font-size:14px;color:{PALE}">{n}</div><b style="font-size:20px">{v}</b></div>' for n, v in TOTAUX) + "</div>"
        corps = lignes + bas
    else:                                                                # À droite : les totaux, et ce que fait le point choisi.
        droite = "".join(f'<div style="display:flex;justify-content:space-between;font-size:19px;height:29px;border-bottom:1px solid {bord}"><span style="color:{PALE}">{n}</span><b>{v}</b></div>' for n, v in TOTAUX)
        corps = (f'<div style="display:grid;grid-template-columns:374px 1fr;gap:22px"><div>{lignes}</div><div><div style="background:{case};border:2px solid {bord};border-radius:7px;padding:8px 16px">{droite}</div></div></div>'
                 f'<div style="margin-top:6px;font-size:19px"><b style="color:{accent}">Force :</b> dégâts des coups, +1 par point.</div>')
    aide = f'<div style="position:absolute;left:24px;right:24px;bottom:10px;display:flex;justify-content:space-between;font-size:16px;color:{PALE}"><span>↑ ↓ : choisir · ← → : enlever, ajouter</span><span>E : valider · Tab : fermer</span></div>'
    return f.ecran_photo("nouveau/photo_place.png", f'<div style="position:absolute;left:0;right:0;top:0;height:40px;display:flex;gap:6px;justify-content:center;align-items:flex-end">{onglets}</div>'
                         f'<div style="position:absolute;left:12px;right:12px;top:39px;bottom:10px;background:{fond};color:#f0eadc;{cadre};border-radius:10px;padding:16px 24px">{titre}{niveau}{corps}{aide}</div>', voile=.5)


# ------------------------------------------------------------------ 3. LES ICÔNES DES POINTS DE FORCE (la plaque A du sac, 3 séries)
SERIES = {"A": ("bouclier_bleu", "A_Armour02", "S_Magic02"), "B": ("bouclier_bois", "A_Armor04", "I_Book"), "C": ("C_Elm04", "A_Armour01", "W_Staff05"),
          "A2": ("bouclier_etoile", "C_Elm03", "I_Amethist"), "B2": ("bouclier_chevron", "A_Armour03", "S_Shadow15"), "C2": ("bouclier_clou", "E_Metal03", "I_Crystal01")}   # La retouche du 16/12.


def icones(serie: str) -> tuple:
    noms = ("W_Sword001",) + SERIES[serie]                               # L'épée ne change pas : elle lui plaît.
    avant = m2.STATS
    m2.STATS = tuple((n, a, b, i) for (n, a, b, _), i in zip(avant, noms))   # Le même écran du sac, avec ces icônes.
    try:
        ecran = m2.sac("A")
    finally:
        m2.STATS = avant
    gros = "".join(f'<div style="text-align:center;font-size:16px">{m._ic(i, 68)}<div>{n}</div></div>' for (n, *_), i in zip(avant, noms))   # En grand, pour bien juger.
    return ecran, f'<div style="display:flex;gap:34px;flex-wrap:wrap;margin:12px 0 0">{gros}</div>'


# ------------------------------------------------------------------ LES PAGES
def pages() -> list:
    lisible = lambda h: h.replace('<div class="jeu">', '<div class="jeu" style="font-family:Inter,system-ui,sans-serif">')   # Chiffres lisibles : la police du texte.
    p = lambda lettre, titre, texte, maquette: f.proposition(lettre, titre, texte, lisible(maquette))
    ic = lambda s: "".join(reversed(icones(s)))                          # Les icônes en grand, puis le sac.
    def entier(lettre, titre, texte, serie):                             # Les icônes en grand AU-DESSUS du cadre : l'écran du sac reste entier.
        ecran, gros = icones(serie)
        return dict(f.proposition(lettre, titre, texte, gros + '<div class="cadre" style="margin-top:12px"><div class="echelle">' + lisible(ecran) + '</div></div>'), libre=True)
    tas = lambda l, titre, texte: dict(f.proposition(l, titre, texte, f'<img src="images/nouveau/tas_{l}.png" alt="{titre}" style="width:100%;max-width:704px;image-rendering:pixelated;border-radius:8px">'), libre=True)
    photo = lambda n, alt: f'<img src="images/nouveau/objets_combat_{n}.png" alt="{alt}" style="width:100%;max-width:960px;border-radius:8px;margin-bottom:10px">'
    sans = '<p>Quand tu n\'as plus de potion, le menu s\'ouvre quand même :</p>' + photo("vide", "Aucune potion : la ligne est grisée")
    return [
        {"id": "sac_icones2", "nom": "Sac : les icônes retouchées", "titre": "Les icônes des points de force, retouchées",
         "intro": "Ton choix A, corrigé : le bouclier n'a plus de croix, et l'Armure et l'Esprit ont de nouvelles images. Tu peux mélanger, par exemple : « Défense A, Armure B, Esprit C ».",
         "choisir": [entier("A", "Étoile, casque d'acier, améthyste", "Trois formes très différentes : on les reconnaît vite, même en petit.", "A2"),
                     entier("B", "Chevrons, cuirasse dorée, livre magique", "Plus « chevalier et mage ».", "B2"),
                     entier("C", "Bouton de métal, plaques d'acier, cristaux", "Le plus sobre.", "C2")]},
        {"id": "objets_combat", "nom": "Combat : les objets (Tab)", "titre": "Les objets en combat, avec la touche Tab (#42)",
         "intro": "Images faites sur le vrai écran de combat ; rien n'est encore codé. À gauche, la liste des objets (Z et S pour choisir) ; au milieu, ce que l'objet apporte, avec la vie gagnée en vert ; à droite, les détails. "
                  "Une seule chose change entre A et B : peut-on manger pendant un combat ?",
         "choisir": [dict(f.proposition("A", "Seulement les potions", "Comme aujourd'hui : en combat, on ne peut que boire une potion.", photo("A", "Liste avec la potion seule") + sans), libre=True),
                     dict(f.proposition("B", "Les potions et la nourriture", "Idée ajoutée par Claude : le pain, le gâteau ou la pomme du sac servent aussi en combat (un objet = un tour). Au-delà de 4 objets, la liste défile.", photo("B", "Liste avec potion, gâteau, pain et pomme") + sans), libre=True)]},
        {"id": "tas_caisses", "nom": "Le tas de caisses", "titre": "Le tas de caisses (#38)",
         "intro": "Tu as raison : la caisse du haut n'a pas l'air posée sur les autres. C'est un bac ouvert, avec des pieds, donc il ne s'empile pas bien. Je propose de ne plus l'empiler. "
                  "Ce tas est à Valcreux, à l'échoppe, au moulin et au bac à sable de la boutique.",
         "choisir": [tas("A", "Deux bacs côte à côte", "Les mêmes, sans celui du haut. Le plus simple."),
                     tas("B", "Un tas de tonneaux", "Un vrai tas, déjà dessiné comme ça : il paraît naturel."),
                     tas("C", "Deux bacs et un tonneau", "Plus varié, tout est posé au sol. Prend 3 cases au lieu de 2.")]},
        {"id": "combat_v4", "nom": "Combat : la dernière maquette", "titre": "L'écran de combat : le losange, puis les cases",
         "intro": "Les deux aspects sont inversés, comme tu l'as demandé : le premier menu (sorts, arme...) est en losange, les attaques sont en cases. Le placement est le même dans les deux idées.",
         "choisir": [p("A", "Sombre et doré", "Comme les autres menus du jeu : seul ce qui est choisi est éclairé.", combat("A")),
                     p("B", "Une couleur par action", "Le même, avec une couleur pour chaque sorte d'action : on la reconnaît sans lire.", combat("B"))]},
        {"id": "menus_style3", "nom": "Fenêtre du Système", "titre": "La fenêtre du Système, améliorée",
         "intro": "Je suis parti de la fenêtre du jeu. Dans les 3 idées : le titre est bien visible, le héros n'est plus affiché, tout est aligné et rien ne bouge. "
                  "Le titre est « Fenêtre du Système » dans la A, « Système » dans la B et la C : dis-moi aussi lequel tu préfères.",
         "choisir": [p("A", "La même, bien rangée", "Les mêmes lignes qu'aujourd'hui avec une icône, et les totaux dans des plaques en bas.", systeme("A")),
                     p("B", "En deux parties", "Les points à gauche, ce qu'ils donnent à droite. L'explication du point choisi est en bas.", systeme("B")),
                     p("C", "La lumière du Système", "Rangée comme la A, mais en bleu : seule cette fenêtre aurait cette couleur, car le Système est magique. Le sac et le journal resteraient dorés.", systeme("C"))]},
        {"id": "sac_icones", "nom": "Sac : les icônes", "titre": "Le sac : les icônes des points de force",
         "intro": "L'épée reste. Tu peux mélanger, par exemple : « Défense A, Armure B, Esprit C ».",
         "choisir": [p("A", "Bouclier bleu, armure d'acier, étoile", "Le bouclier est dessiné pour le jeu, qui n'en avait pas.", ic("A")),
                     p("B", "Bouclier de bois, cuirasse, livre", "Plus simple, plus « village ».", ic("B")),
                     p("C", "Casque, veste de cuir, bâton", "Seulement des icônes déjà dans le jeu.", ic("C"))]},
    ]
