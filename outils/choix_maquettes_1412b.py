# choix_maquettes_1412b.py : la 2e série de maquettes du 14/12 (site des choix), d'après les réponses d'Issouf à la 1re série :
# combat (bandeau puis losange), points de force du sac, style des menus à partir du menu actuel, Valcreux en plus grand, ponts.
# Les plans du village viennent du moteur du jeu : outils/captures/villages.gd → captures/villages/. Appelé par fabriquer_choix.py.

import json

import choix_maquettes_1412 as m          # Les blocs de la 1re série (cases, losange, fiches...).
import fabriquer_choix as f               # Les blocs communs.
from PIL import Image

OR, OR2, CASE, BORD, NOIR, VERT = m.OR, m.OR2, m.CASE, m.BORD, m.NOIR, m.VERT
VILLAGES = f.RACINE / "captures" / "villages"
PLANCHE = f.LPC / "ville"                 # Les vrais dessins de ponts (LPC, déjà dans le projet).


# ------------------------------------------------------------------ LES IMAGES (plans du village et ponts)
def images() -> None:
    for p in "ABC":                                                      # Les plans, assez grands pour zoomer.
        Image.open(VILLAGES / f"plan_{p}.png").convert("RGB").resize((1680, 1280), Image.LANCZOS).save(f.NOUVEAU / f"village_{p}.webp", quality=82)
        x, y = {"A": (40, 31), "B": (42, 33), "C": (27, 32)}[p]          # Ce que le joueur voit, sur la place (écran du jeu = 20 x 11 cases).
        Image.open(VILLAGES / f"plan_{p}.png").convert("RGB").crop((x * 32 - 320, y * 32 - 180, x * 32 + 320, y * 32 + 180)).resize((1280, 720), Image.NEAREST).save(f.NOUVEAU / f"village_vue_{p}.webp", quality=85)
    heros = Image.open(f.NOUVEAU / "heros_face.png").convert("RGBA")
    heros = heros.crop(heros.getbbox())
    heros = heros.resize((round(heros.width * 48 / heros.height), 48), Image.NEAREST)   # La taille du héros dans le jeu.
    actuel = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGBA")
    for lettre in "ABCD":
        carte = (actuel if lettre == "A" else Image.open(VILLAGES / "sans_pont.png").convert("RGBA")).copy()
        avant = None if lettre == "A" else _pont(carte, lettre)
        carte.alpha_composite(heros, (416 - heros.width // 2, 452))      # Le héros au milieu du pont,
        if avant:
            carte.alpha_composite(avant)                                 # ... puis le devant du pont par-dessus.
        carte.convert("RGB").crop((256, 406, 576, 586)).resize((1280, 720), Image.NEAREST).save(f.NOUVEAU / f"pont_{lettre}.png")


# Dessine un pont sur la carte (arrière) et rend l'image du devant (à poser après le héros). Tablier : y 448 à 512, eau : x 368 à 465.
def _pont(carte: Image.Image, lettre: str) -> Image.Image:
    avant = Image.new("RGBA", carte.size, (0, 0, 0, 0))
    if lettre == "B":                                                    # Des planches posées à plat, sans rambarde.
        bois = Image.open(PLANCHE / "ponts_bois_xenodora" / "bridge-wood-square_0.png").convert("RGBA")
        planche = bois.crop((97, 0, 127, 92))                            # Deux planches debout.
        planche = planche.crop(planche.getbbox())
        ombre = Image.new("RGBA", (98, 72), (10, 30, 50, 110))
        carte.alpha_composite(ombre, (368, 452))                         # Son ombre sur l'eau.
        for x in range(344, 488, planche.width):
            carte.alpha_composite(planche.resize((planche.width, 68), Image.NEAREST), (x, 446))
        return avant
    nom = {"C": "stone-bridge_0.png", "D": "stone-bridge2_0.png"}[lettre]
    pierre = Image.open(PLANCHE / "pont_pierre" / nom).convert("RGBA")
    # Une seule arche : le bout gauche (x 24 à 134) puis le bout droit (x 262 à 296), soit 144 px.
    def bande(y0, y1):
        b = Image.new("RGBA", (144, y1 - y0))
        b.paste(pierre.crop((24, y0, 134, y1)), (0, 0))
        b.paste(pierre.crop((262, y0, 296, y1)), (110, 0))
        return b
    x = 416 - 72
    for y in (448, 480):
        carte.alpha_composite(bande(32, 63), (x, y))                     # Les pavés, sur 2 rangées.
        carte.alpha_composite(bande(32, 33), (x, y + 31))
    carte.alpha_composite(bande(0, 32), (x, 418))                        # Le parapet du fond.
    avant.alpha_composite(bande(64, 150), (x, 496))                      # Le parapet de devant et l'arche.
    return avant


# ------------------------------------------------------------------ 1. COMBAT : le bandeau, puis le losange
def combat(style: str) -> str:
    choisie = f"background:#2d2438;color:#fff;outline:2px solid {OR2}"
    petit = "font-size:15px;color:#b8ab8c"
    nom = f'<b style="font-size:20px;color:{OR2}">Coup d\'épée</b>'
    if style == "B":                                                     # Le bandeau tient sur une seule ligne, le losange s'ouvre au-dessus.
        types = "".join(f'<div style="flex:1;display:flex;gap:8px;align-items:center;justify-content:center;height:38px;font-size:19px;border-radius:4px;{choisie if t[0] == "D" else ""}">'
                        f'<span style="color:{OR2}">{t[0]}</span>{m._ic(t[2], 26)}<b>{t[1]}</b></div>' for t in m.TYPES)
        menu = (m._boite(0, 482, 960, 58, f'<div style="display:flex;gap:10px">{types}</div>', NOIR, OR, "border-radius:0")
                + m._losange(402, 306, m.COUPS, "Z", 112, 50)
                + m._boite(770, 372, 176, 96, f'{nom}<div style="font-size:16px">Dégâts <b>8</b><br>Précision <b>95 %</b></div>', NOIR))
        return f.ecran_photo("nouveau/combat_scene.png", m._fiches() + menu)
    types = "".join(f'<div style="display:flex;gap:8px;align-items:center;height:31px;font-size:18px;padding:0 6px;border-radius:4px;{choisie if t[0] == "D" else ""}">'
                    f'<span style="color:{OR2};width:16px">{t[0]}</span>{m._ic(t[2], 24)}<b>{t[1]}</b></div>' for t in m.TYPES)
    if style == "A":                                                     # Tout dans le bandeau : types, losange, détail.
        menu = (m._boite(0, 384, 960, 156, "", NOIR, OR, "border-radius:0")
                + f'<div style="position:absolute;left:14px;top:397px;width:176px">{types}</div>'
                + f'<div style="position:absolute;left:204px;top:396px;width:2px;height:132px;background:{BORD}"></div>'
                + m._losange(222, 393, m.COUPS, "Z", 120, 42)
                + f'<div style="position:absolute;left:606px;top:396px;width:2px;height:132px;background:{BORD}"></div>'
                + f'<div style="position:absolute;left:626px;top:396px;width:320px;font-size:17px;line-height:1.45">{nom}<br>Dégâts <b>8</b> · Précision <b>95 %</b><br>Un coup simple et sûr.<br><span style="{petit}">E : valider · A : retour · Tab : objets</span></div>')
    else:                                                                # Le bandeau à gauche, le losange à droite, le milieu reste vide.
        menu = (m._boite(10, 392, 190, 138, types, NOIR, OR, "padding:5px")
                + m._losange(582, 372, m.COUPS, "Z", 118, 50)
                + m._boite(216, 486, 350, 44, f'<span style="font-size:17px">{nom} · dégâts <b>8</b> · <b>95 %</b></span>', NOIR))
    return f.ecran_photo("nouveau/combat_scene.png", m._fiches() + menu)


# ------------------------------------------------------------------ 2. LE SAC : les points de force (le reste = ton choix A)
STATS = (("Force", 7, 7, "W_Sword001"), ("Défense", 5, 7, "A_Armour01"), ("Armure", 1, 3, "C_Elm01"), ("Esprit", 5, 5, "S_Fire01"))


def sac(style: str) -> str:
    grille = '<div style="display:grid;grid-template-columns:repeat(5,58px);gap:7px">' + "".join(m._case(i, n, k == 0) for k, (i, n) in enumerate(m.OBJETS + (("", ""),) * 18)) + "</div>"
    change = lambda a, b: f'<b style="color:{VERT}">{b} ▲</b>' if b > a else f"<b>{a}</b>"
    heros = m._heros_et_places()
    if style == "A":                                                     # 4 petites plaques : l'icône et le chiffre.
        bas = '<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:7px;margin-top:12px">' + "".join(
            f'<div style="background:{CASE};border:2px solid {BORD};border-radius:6px;text-align:center;padding:5px 0;height:84px">{m._ic(i, 28)}<div style="font-size:22px;line-height:1.1">{change(a, b)}</div><div style="font-size:13px;color:#b8ab8c">{n}</div></div>'
            for n, a, b, i in STATS) + "</div>"
    elif style == "B":                                                   # 4 jauges : le vert montre ce que l'objet ajoute.
        bas = '<div style="margin-top:10px">' + "".join(
            f'<div style="display:grid;grid-template-columns:74px 1fr 46px;gap:8px;align-items:center;height:25px;font-size:17px"><span>{n}</span>'
            f'<div style="height:12px;background:#0c0a12;border:1px solid #000;border-radius:3px;display:flex"><div style="width:{a * 8}%;background:{OR}"></div><div style="width:{(b - a) * 8}%;background:{VERT}"></div></div>{change(a, b)}</div>'
            for n, a, b, _ in STATS) + "</div>"
    else:                                                                # Chaque chiffre est écrit sur la pièce qui le donne ; en bas, deux totaux seulement.
        for piece, bonus in (("C_Elm01", "+1"), ("A_Clothing01", "+2"), ("W_Sword001", "+3"), ("Ac_Ring01", "+1")):
            repere = f'<img src="images/nouveau/{piece}.png" alt="" width="40" height="40" style="image-rendering:pixelated"><b style="position:absolute;right:4px;bottom:0;font-size:15px">'
            heros = heros.replace(repere, repere.replace("<b style=\"", f'<b style="color:{OR2};') + bonus, 1)
        total = lambda n, v, ic: f'<div style="flex:1;display:flex;gap:10px;align-items:center;justify-content:center;background:{CASE};border:2px solid {BORD};border-radius:6px;height:60px">{m._ic(ic, 34)}<span style="font-size:17px">{n}<br><b style="font-size:21px">{v}</b></span></div>'
        bas = f'<div style="display:flex;gap:8px;margin-top:14px">{total("Attaque", 10, "W_Sword001")}{total("Protection", "6 → <span style=color:" + VERT + ">10</span>", "A_Armour01")}</div>'
    fiche = (f'<div style="width:240px;height:410px;background:{CASE};border:2px solid {OR2};border-radius:6px;padding:12px;font-size:17px"><div style="display:flex;gap:10px;align-items:center">{m._ic("A_Armour01", 48)}<b style="font-size:20px;color:#fff">Armure de cuir</b></div>'
             f'<p style="margin:10px 0;color:#d8d2c4">Une veste de cuir épais, cousue de rivets.</p><b style="color:{OR2}">Si tu la portes :</b><br>Défense <b style="color:{VERT}">+2 ▲</b><br>Armure <b style="color:{VERT}">+2 ▲</b>'
             f'<p style="margin:16px 0 0;color:{OR2}">E : équiper<br>Espace : barre rapide</p></div>')
    milieu = f'<div><div style="display:flex;justify-content:space-between;font-size:18px;margin-bottom:8px"><b style="color:{OR2}">Besace 7 / 25</b><span>60 pièces</span></div>{grille}</div>'
    return m._plein("Sac", f'<div style="display:flex;justify-content:space-between"><div style="width:282px">{heros}{bas}</div>{milieu}{fiche}</div>')


# ------------------------------------------------------------------ 3. LE STYLE DES MENUS (à partir du menu actuel)
def menu(style: str) -> str:
    fond, cadre, case, actif, titre = {
        "A": ("#120f1a", f"border:3px solid {OR};border-radius:8px", CASE, f"outline:2px solid {OR2}", OR2),
        "B": ("linear-gradient(#2c1d14,#1c120c)", f"border:4px solid #7a5228;border-radius:4px;box-shadow:inset 0 0 0 3px #1a0f08,inset 0 0 0 5px {OR}", "#3a281a", f"outline:3px solid {OR2}", "#ffd98a"),
        "C": ("rgba(16,24,46,.93)", "border:2px solid #6f8fd0;border-radius:14px", "#1d2a4c", "outline:3px solid #fff;background:#2b3f72", "#a9c6ff")}[style]
    onglets = ""
    for n, t, ic in (("Sac", "I", "A_Clothing01"), ("Héros", "C", "W_Sword001"), ("Journal", "J", "I_Leaf")):
        ouvert = n == "Héros"
        image = m._ic(ic, 24) if style != "A" else ""                    # B et C : une icône par onglet.
        onglets += (f'<div style="display:flex;gap:8px;align-items:center;height:{42 if ouvert else 36}px;padding:0 22px;font-size:{20 if ouvert else 17}px;font-weight:{700 if ouvert else 400};color:{titre if ouvert else "#c8bfa8"};'
                    f'background:{fond if ouvert else "#15111a"};border:2px solid {titre if ouvert else "#5a4c34"};border-bottom:0;border-radius:8px 8px 0 0">{image}{n} <span style="font-size:14px;opacity:.75">{t}</span></div>')
    lignes = "".join(f'<div style="display:grid;grid-template-columns:46px 120px 44px 92px 1fr;align-items:center;height:60px;padding:0 12px;font-size:20px;border-radius:6px;background:{case};margin-bottom:8px;{actif if k == 0 else ""}">'
                     f'{m._ic(i, 32)}<b>{n}</b><b style="font-size:26px;color:{titre}">{v}</b><span style="font-size:24px">− &nbsp;+</span><span style="font-size:17px;color:#d8d2c4">{t}</span></div>'
                     for k, (n, v, t, i) in enumerate((("Force", 7, "Dégâts des coups", "W_Sword001"), ("Agilité", 5, "Agir plus tôt, esquiver", "A_Shoes01"), ("Endurance", 5, "Défense et vie", "A_Armour01"), ("Esprit", 5, "Sorts et PM", "S_Fire01"))))
    gauche = (f'<div style="width:250px;background:{case};border-radius:8px;padding:10px 14px;text-align:center"><div style="height:190px;overflow:hidden;display:flex;justify-content:center;align-items:center"><img src="images/nouveau/heros_face.png" alt="" style="width:270px;image-rendering:pixelated;flex:none"></div>'
              f'<b style="font-size:25px">Héros</b><div style="font-size:18px;margin:2px 0 6px">Niveau 1 · XP 12 / 20</div>{m._barre(60, titre, 12)}<div style="font-size:18px;margin-top:10px">Vie <b>60</b> · PM <b>10</b></div></div>')
    return f.ecran_photo("nouveau/photo_place.png", f'<div style="position:absolute;left:0;right:0;top:0;height:46px;display:flex;gap:6px;justify-content:center;align-items:flex-end">{onglets}</div>'
                         f'<div style="position:absolute;left:12px;right:12px;top:44px;bottom:12px;background:{fond};color:#ece6d8;{cadre};padding:22px 24px"><div style="display:flex;gap:26px">{gauche}<div style="flex:1">'
                         f'<div style="font-size:21px;margin-bottom:12px;color:{titre}"><b>2 points à répartir</b></div>{lignes}</div></div>'
                         f'<div style="position:absolute;left:24px;right:24px;bottom:14px;font-size:17px;color:#c8bfa8">E : valider · ← → : enlever, ajouter · Tab : fermer</div></div>', voile=.35)


# ------------------------------------------------------------------ 4. VALCREUX EN PLUS GRAND (le plan avec les noms, puis la place vue en jeu)
def village(p: str) -> str:
    noms = json.loads((VILLAGES / "noms.json").read_text(encoding="utf-8"))[p]
    etiquettes = ""
    for nom, x, y in noms:
        neuve = nom == "Nouvelle maison"                                 # En plus d'aujourd'hui : en vert.
        nom, y = "Nouvelle" if neuve else nom, y + 5.5 if "→" in nom else y   # (court, et la sortie est sous la route : rien ne se chevauche)
        x = min(max(x, 7), 78)                                           # (jamais coupée au bord)
        etiquettes += (f'<span style="position:absolute;left:{x / 84 * 100:.1f}%;top:{(y + .4) / 64 * 100:.1f}%;transform:translateX(-50%);background:rgba(13,11,19,.86);color:{VERT if neuve else OR2};'
                       f'font:600 clamp(9px,1.25vw,14px)/1.2 Inter,system-ui,sans-serif;padding:2px 6px;border-radius:4px;white-space:nowrap">{nom}</span>')
    return (f'<div style="position:relative;max-width:1240px"><img src="images/nouveau/village_{p}.webp" alt="Le plan {p} de Valcreux, vu de haut" loading="lazy" style="display:block;width:100%;border-radius:8px">{etiquettes}</div>'
            f'<p style="margin:14px 0 6px"><b>Ce que tu verrais en jouant, au milieu de la place :</b></p><img src="images/nouveau/village_vue_{p}.webp" alt="La place du plan {p}, vue en jeu" loading="lazy" style="display:block;width:100%;max-width:960px;border-radius:8px">')


# ------------------------------------------------------------------ LES PAGES
def pages() -> list:
    def p(lettre, titre, texte, maquette):                               # Chiffres bien lisibles : la police du texte, pas la police pixel (5 et 7 s'y confondent).
        return f.proposition(lettre, titre, texte, maquette.replace('<div class="jeu">', '<div class="jeu" style="font-family:Inter,system-ui,sans-serif">'))
    libre = lambda *a: dict(p(*a), libre=True)                           # Une vraie page, pas un écran de jeu réduit.
    pont = lambda l: f.ecran_photo(f"nouveau/pont_{l}.png", "")
    return [
        {"id": "combat_v3", "nom": "Combat : bandeau puis losange", "titre": "L'écran de combat : le bandeau, puis le losange",
         "intro": "Ton choix : d'abord le bandeau (C) pour le type d'attaque, puis le losange (B) pour l'attaque. Sur les images, « Arme » est déjà choisi et le losange vient de s'ouvrir.",
         "choisir": [p("A", "Tout dans le bandeau", "Le losange s'ouvre dans le bandeau, à côté des types. Rien ne cache les combattants, et le détail a sa place fixe.", combat("A")),
                     p("B", "Un bandeau très fin", "Les 4 types sur une seule ligne en bas. Le losange s'ouvre au milieu, entre les combattants : on voit plus de décor, mais il se pose dessus.", combat("B")),
                     p("C", "Un de chaque côté", "Les types en bas à gauche, le losange en bas à droite, le détail en une ligne entre les deux.", combat("C"))]},
        {"id": "sac_force", "nom": "Sac : les points de force", "titre": "Le sac : les points de force",
         "intro": "Les trois colonnes de ton choix A ne changent pas. Seul le bas du héros change. Dans les 3 idées, sa place est fixe : plus rien ne bouge quand tu changes d'objet (#34).",
         "choisir": [p("A", "Quatre plaques", "Une icône et un grand chiffre. Le chiffre devient vert quand l'objet choisi est mieux.", sac("A")),
                     p("B", "Quatre jauges", "Une barre par point ; la partie verte montre ce que l'objet ajoute.", sac("B")),
                     p("C", "Sur chaque pièce", "Le bonus est écrit sur la pièce qui le donne. En bas, seulement deux totaux : attaque et protection.", sac("C"))]},
        {"id": "menus_style2", "nom": "Style des menus, la suite", "titre": "Le style des menus, à partir du menu actuel",
         "intro": "Le même onglet Héros, trois fois. Partout : tout l'écran est utilisé, les textes sont plus gros, et l'aide reste en bas. Le style choisi servira pour le sac, le journal et les coffres.",
         "choisir": [p("A", "Le menu actuel, rangé", "Sombre et doré comme aujourd'hui, avec des lignes bien séparées et des icônes.", menu("A")),
                     p("B", "Bois et or", "Le même doré, sur un fond de bois avec un double cadre : plus « auberge de Valcreux ».", menu("B")),
                     p("C", "Bleu nuit", "Des bords arrondis et un bleu un peu transparent, qui pourra rappeler la fenêtre du Système.", menu("C"))]},
        {"id": "valcreux_plan", "nom": "Le plan de Valcreux", "titre": "Valcreux en plus grand",
         "intro": "Trois plans faits avec le moteur du jeu : 84 cases sur 64, contre 56 sur 44 aujourd'hui (deux fois plus de surface). D'un bord à l'autre : environ 22 secondes en marchant, 13 en courant. "
                  "Tous les lieux d'aujourd'hui sont là, avec 3 maisons en plus (en vert). Les petits objets seront ajoutés après ton choix.",
         "choisir": [libre("A", "Le même village, plus large", "On reconnaît tout : Aldren après le pont, la grand-rue vers l'est. Les rues sont larges, les maisons respirent, et une nouvelle rue s'ouvre au sud.", village("A")),
                     libre("B", "La place au centre", "Quatre routes partent de la place et une rue fait le tour. Le plus facile pour se repérer, mais le plus carré.", village("B")),
                     libre("C", "Les deux rives", "La rivière coupe le village en deux, avec deux ponts : les commerces d'un côté, les maisons de l'autre. Aldren habite à l'écart, au nord-est.", village("C"))]},
        {"id": "ponts", "nom": "Les ponts", "titre": "Les ponts (#36)",
         "intro": "Dans Stardew Valley, par exemple, un petit pont est fait de planches à plat, sans rambarde : c'est l'idée B. Les ponts C et D sont d'autres dessins du même style que notre décor. "
                  "Tu peux aussi mélanger : la pierre au village, les planches dans la nature.",
         "choisir": [p("A", "Le pont d'aujourd'hui", "En bois, avec deux rambardes arrondies.", pont("A")),
                     p("B", "Des planches à plat", "Très simple : le héros n'est jamais caché. Bien pour les petits chemins et la forêt.", pont("B")),
                     p("C", "Pierre claire", "Un parapet de chaque côté et une arche sur l'eau. Bien pour un village.", pont("C")),
                     p("D", "Pierre sombre et briques", "Le même, plus vieux, avec de la mousse. Bien pour une ruine ou près de la Crypte.", pont("D"))]},
    ]
