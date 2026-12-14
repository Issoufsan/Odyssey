# choix_maquettes_1412.py : les maquettes du 14/12 pour le site des choix (demande d'Issouf : « des maquettes pour tout »).
# Fonds = vraies photos du jeu (outils/captures/photos.gd → captures/photos/). Appelé par fabriquer_choix.py.

import fabriquer_choix as f              # Les blocs communs (couleurs, cases, fiches, écran photo...).
from PIL import Image

OR, OR2, CASE, BORD = f.OR, f.OR2, f.CASE, f.BORD
NOIR = "#0d0b13"                         # Les « cases noires » demandées pour le combat.
PHOTOS = ("village_A", "village_B", "village_C", "lisiere", "chambre_propre", "place")


# Copie les photos du jeu dans le site, et découpe les monstres dont on a besoin.
def images() -> None:
    f.NOUVEAU.mkdir(parents=True, exist_ok=True)
    for n in PHOTOS:
        f._capture(f.RACINE / "captures" / "photos" / f"{n}.png", f"photo_{n}.png")
    f._scene_combat().convert("RGB").resize((1280, 720), Image.NEAREST).save(f.NOUVEAU / "combat_scene.png")   # La prairie, le héros et le loup, sans interface.
    _, loup = f._combattants_jeu()
    loup.save(f.NOUVEAU / "loup.png")
    gelee = Image.open(f.LPC / "monstres" / "monstres_lpc" / "slime.png").convert("RGBA")
    h = gelee.height // 4
    gelee.crop((0, 2 * h, h, 3 * h)).save(f.NOUVEAU / "gelee.png")       # (une image carrée de la 3e rangée : de face)
    for n in ("S_Fire01", "S_Light01", "S_Buff01", "A_Shoes01", "C_Elm01", "A_Clothing02"):
        Image.open(f.ICONES_JEU / f"{n}.png").save(f.NOUVEAU / f"{n}.png")


# Une boîte au bord doré, posée sur l'écran.
def _boite(x, y, l, h, contenu, fond="rgba(13,11,19,.94)", bord=OR, plus="") -> str:
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:{l}px;height:{h}px;background:{fond};border:2px solid {bord};'
            f'border-radius:6px;padding:8px 12px;{plus}">{contenu}</div>')


# Une icône du jeu.
def _ic(nom, t=34) -> str:
    return f'<img src="images/nouveau/{nom}.png" alt="" width="{t}" height="{t}" style="image-rendering:pixelated">'


# Une barre remplie à « part » %.
def _barre(part, couleur, h=10) -> str:
    return f'<div style="height:{h}px;background:#2a1c22;border:1px solid #000;border-radius:3px"><div style="width:{part}%;height:100%;background:{couleur}"></div></div>'


# ------------------------------------------------------------------ 1. L'ÉCRAN DE COMBAT (base C, cases noires de la B, 2e menu à droite)
TYPES = (("Z", "Sorts", "S_Fire01"), ("Q", "Spéciale", "S_Light01"), ("D", "Arme", "W_Sword001"), ("S", "Défense", "S_Buff01"))
COUPS = (("Z", "Coup d'épée", "8", "95 %", "0 PM"), ("Q", "Estoc", "10", "85 %", "0 PM"),
         ("D", "Coup de taille", "12", "80 %", "0 PM"), ("S", "Coup lourd", "16", "65 %", "2 PM"))


# En haut : la fiche du héros, celle du loup, et l'ordre des tours.
def _fiches() -> str:
    ligne = lambda a, b: f'<div style="display:flex;justify-content:space-between;font-size:16px"><span>{a}</span><b>{b}</b></div>'
    titre = lambda n, v: f'<div style="display:flex;justify-content:space-between;font-size:18px"><b style="color:#fff">{n}</b><span style="color:{OR2}">Nv {v}</span></div>'
    heros = titre("Héros", 1) + _barre(75, "#d63a3a", 12) + ligne("PV", "45 / 60") + _barre(100, "#4682dc", 8) + ligne("PM", "10 / 10")
    loup = titre("Loup", 3) + _barre(80, "#d63a3a", 12)
    tours = ""
    for k in range(4):
        h = k % 2 == 0                                                   # Une fois le héros, une fois le loup.
        image = f'<img src="images/nouveau/{"heros_face" if h else "loup"}.png" alt="" style="flex:none;width:{64 if h else 76}px;image-rendering:pixelated;{"margin-top:16px" if h else "margin-left:38px"}">'
        tours += (f'<div style="width:42px;height:42px;background:{"#3c2846" if h else "#502020"};border:2px solid {OR2 if k == 0 else "#000"};'
                  f'display:flex;align-items:center;justify-content:center;overflow:hidden">{image}</div>')
    return _boite(14, 14, 210, 118, heros) + _boite(736, 14, 210, 62, loup) + f'<div style="position:absolute;left:386px;top:14px;display:flex;gap:6px">{tours}</div>'


# Les 4 cases noires en losange (Z haut, Q gauche, D droite, S bas) : l'icône (ou le nom) et la touche.
def _losange(x, y, donnees, choisi, l=60, h=50) -> str:
    places = {"Z": (1, 0), "Q": (0, 1), "D": (2, 1), "S": (1, 2)}
    s = ""
    for d in donnees:
        px, py = places[d[0]]
        corps = _ic(d[2]) if len(d) == 3 else f'<b style="font-size:16px;line-height:1.05;text-align:center">{d[1]}</b>'
        s += (f'<div style="position:absolute;left:{x + px * (l + 4)}px;top:{y + py * (h + 4)}px;width:{l}px;height:{h}px;background:{NOIR};'
              f'border:2px solid {OR2 if d[0] == choisi else "#4a4358"};border-radius:5px;display:flex;align-items:center;justify-content:center;padding-left:12px">'
              f'{corps}<span style="position:absolute;left:4px;top:0;font-size:15px;color:{OR2}">{d[0]}</span></div>')
    return s


def combat(style: str) -> str:
    bas = (f'<div style="position:absolute;right:14px;bottom:10px;padding:4px 10px;background:{NOIR};border-radius:5px;font-size:15px">'
           'E : valider · A : retour · Tab : objets · Échap : fuir</div>')
    choisie = f"background:#2d2438;color:#fff;outline:2px solid {OR2}"
    if style == "A":                                                     # Le 2e menu = une liste lisible, collée à droite du losange.
        lignes = "".join(
            f'<div style="display:grid;grid-template-columns:24px 1fr 76px 58px 54px;align-items:center;height:29px;padding:0 8px;font-size:18px;border-radius:4px;{choisie if k == 0 else ""}">'
            f'<span style="color:{OR2}">{c[0]}</span><b>{c[1]}</b><span>{c[2]} dég.</span><span>{c[3]}</span><span style="color:#96beff">{c[4]}</span></div>' for k, c in enumerate(COUPS))
        menu = _losange(14, 372, TYPES, "D") + _boite(216, 384, 440, 134, lignes, NOIR, OR, "padding:7px")
        bas = bas.replace("E : valider · A : retour · Tab : objets · Échap : fuir", "Tab : objets · Échap : fuir")
    elif style == "B":                                                   # Deux losanges : les types, puis les attaques, mêmes touches.
        menu = (_losange(14, 340, TYPES, "D") + f'<div style="position:absolute;left:210px;top:400px;font-size:26px;color:{OR2}">▶</div>'
                + _losange(242, 340, COUPS, "Z", 104)
                + _boite(590, 398, 340, 92, f'<b style="font-size:20px;color:{OR2}">Coup d\'épée</b><div style="font-size:17px">Dégâts <b>8</b> · Précision <b>95 %</b><br>Coût <b>0 PM</b> · Sans élément</div>', NOIR))
    else:                                                                # Un bandeau noir complet en bas, en 3 parties.
        types = "".join(f'<div style="display:flex;gap:8px;align-items:center;height:29px;font-size:18px;padding:0 6px;border-radius:4px;{choisie if t[0] == "D" else ""}">'
                        f'<span style="color:{OR2};width:16px">{t[0]}</span>{_ic(t[2], 24)}<b>{t[1]}</b></div>' for t in TYPES)
        coups = "".join(f'<div style="display:flex;justify-content:space-between;height:29px;align-items:center;font-size:18px;padding:0 8px;border-radius:4px;{choisie if k == 0 else ""}">'
                        f'<b><span style="color:{OR2}">{c[0]}</span> {c[1]}</b><span>{c[4]}</span></div>' for k, c in enumerate(COUPS))
        detail = (f'<b style="font-size:20px;color:{OR2}">Coup d\'épée</b><br>Dégâts <b>8</b> · Précision <b>95 %</b><br>Un coup simple et sûr.<br>'
                  '<span style="font-size:14px;color:#a89c80">E valider · A retour · Tab objets · Échap fuir</span>')
        trait = f"border-left:2px solid {BORD};padding-left:16px"
        menu = _boite(0, 400, 960, 140, f'<div style="display:grid;grid-template-columns:190px 330px 1fr;gap:18px"><div>{types}</div><div style="{trait}">{coups}</div><div style="{trait};font-size:17px">{detail}</div></div>', NOIR, OR, "border-radius:0")
        bas = ""
    return f.ecran_photo("nouveau/combat_scene.png", _fiches() + menu + bas)


# ------------------------------------------------------------------ 2. LE SAC ET L'ÉQUIPEMENT
PORTES = (("Tête", "C_Elm01"), ("Corps", "A_Clothing01"), ("Jambes", "A_Clothing02"), ("Pieds", "A_Shoes01"),
          ("Arme", "W_Sword001"), ("Main gauche", ""), ("Bague", "Ac_Ring01"), ("Collier", ""))
OBJETS = (("A_Armour01", ""), ("W_Dagger001", ""), ("P_Red01", "3"), ("I_C_Bread", "9"), ("I_C_Mushroom", "2"), ("I_Leaf", "7"), ("Ac_Necklace03", ""))


# L'écran entier d'un menu (tout l'écran sert : plus de petit contenu perdu au milieu).
def _plein(actif, contenu, clair=False) -> str:
    fond, encre = ("#e8d8b0", "#3a2a1a") if clair else ("#120f1a", "#ece6d8")
    onglets = ""
    for n, t in (("Sac", "I"), ("Héros", "C"), ("Journal", "J")):
        ouvert = n == actif
        onglets += (f'<div style="padding:6px 24px;border-radius:8px 8px 0 0;font-size:18px;border:2px solid {OR if ouvert else "#6b5a33"};border-bottom:0;'
                    f'background:{fond if ouvert else "#1a1418"};color:{(encre if clair else OR2) if ouvert else "#b8ab8c"}">{n} ({t})</div>')
    return f.ecran_photo("nouveau/photo_place.png", f'<div style="position:absolute;left:0;right:0;top:0;height:42px;display:flex;justify-content:center;gap:6px;align-items:flex-end">{onglets}</div>'
                         f'<div style="position:absolute;left:10px;right:10px;top:40px;bottom:10px;background:{fond};color:{encre};border:3px solid {"#8a6a3a" if clair else OR};border-radius:8px;padding:16px 18px">{contenu}</div>', voile=.5)


# Une case : l'icône et le nombre, ou le nom de l'emplacement vide.
def _case(ic, n="", choisie=False, clair=False, nom="", t=58) -> str:
    bord = ("#c8323c" if clair else OR2) if choisie else ("#8a6a3a" if clair else BORD)
    dedans = _ic(ic, 40) if ic else f'<span style="font-size:12px;line-height:1;color:{"#6a5230" if clair else "#9a90ac"};text-align:center">{nom}</span>'
    return (f'<div style="width:{t}px;height:{t}px;position:relative;background:{"#d2bd8c" if clair else CASE};border:2px solid {bord};border-radius:5px;'
            f'display:flex;align-items:center;justify-content:center">{dedans}<b style="position:absolute;right:4px;bottom:0;font-size:15px">{n}</b></div>')


# Le héros entre ses 8 emplacements.
def _heros_et_places(clair=False) -> str:
    col = lambda l: '<div style="display:flex;flex-direction:column;gap:8px">' + "".join(_case(i, "", False, clair, n) for n, i in l) + "</div>"
    return (f'<div style="display:flex;gap:8px">{col(PORTES[:4])}<div style="width:150px;background:{"#d2bd8c" if clair else CASE};border-radius:8px;display:flex;align-items:center;justify-content:center;overflow:hidden">'
            f'<img src="images/nouveau/heros_face.png" alt="" style="width:220px;height:220px;image-rendering:pixelated;flex:none"></div>{col(PORTES[4:])}</div>')


VERT, ROUGE = "#9de88c", "#ff8a8a"       # Mieux / moins bien que ce qu'on porte.


def sac(style: str) -> str:
    vides = (("", ""),)
    if style == "A":                                                     # 3 colonnes fixes : héros, sac, fiche (plus de bulle qui cache les cases).
        grille = '<div style="display:grid;grid-template-columns:repeat(5,58px);gap:7px">' + "".join(_case(i, n, k == 0) for k, (i, n) in enumerate(OBJETS + vides * 18)) + "</div>"
        fiche = (f'<div style="width:240px;background:{CASE};border:2px solid {OR2};border-radius:6px;padding:12px;font-size:17px"><div style="display:flex;gap:10px;align-items:center">{_ic("A_Armour01", 48)}<b style="font-size:20px;color:#fff">Armure de cuir</b></div>'
                 f'<p style="margin:8px 0;color:#d8d2c4">Une veste de cuir épais, cousue de rivets.</p><b style="color:{OR2}">Si tu la portes :</b><br>Défense 5 → <b style="color:{VERT}">7 ▲</b><br>Armure 1 → <b style="color:{VERT}">3 ▲</b><br>Vitesse 5 → 5'
                 f'<p style="margin:14px 0 0;color:{OR2}">E : équiper<br>Espace : barre rapide</p></div>')
        rapide = "".join((_case("P_Red01", "3"), _case("I_C_Bread", "9"), _case("", nom="3"), _case("", nom="4")))
        gauche = (f'<div>{_heros_et_places()}<div style="margin-top:12px;font-size:18px">Force <b>7</b> · Défense <b>5</b> · Armure <b>1</b></div>'
                  f'<div style="margin-top:12px;font-size:17px;color:{OR2}">Barre rapide<div style="display:flex;gap:7px;margin-top:4px">{rapide}</div></div></div>')
        milieu = f'<div><div style="display:flex;justify-content:space-between;font-size:18px;margin-bottom:8px"><b style="color:{OR2}">Besace 7 / 25</b><span>60 pièces</span></div>{grille}</div>'
        return _plein("Sac", f'<div style="display:flex;justify-content:space-between">{gauche}{milieu}{fiche}</div>')
    if style == "B":                                                     # Rangé par sortes, avec le NOM des objets.
        filtres = "".join(f'<span style="padding:5px 14px;border-radius:14px;font-size:17px;{"background:" + OR + ";color:#120f1a;font-weight:700" if k == 1 else "background:#2a2236"}">{n}</span>'
                          for k, n in enumerate(("Tout", "Équipement", "Nourriture", "Soins", "Quête")))
        objets = (("A_Armour01", "Armure de cuir", "Défense +2 ▲", VERT, "Corps"), ("W_Dagger001", "Dague", "Force −1 ▼", ROUGE, "Arme"), ("C_Elm01", "Casque de cuir", "porté", OR2, "Tête"),
                  ("W_Sword001", "Épée en bois", "porté", OR2, "Arme"), ("Ac_Ring01", "Anneau", "porté", OR2, "Bague"), ("Ac_Necklace03", "Collier", "Esprit +1 ▲", VERT, "Collier"))
        lignes = "".join(f'<div style="display:flex;align-items:center;gap:12px;height:52px;padding:0 10px;font-size:19px;border-radius:5px;{"background:#2d2438;outline:2px solid " + OR2 if k == 0 else ""}">'
                         f'{_ic(i)}<b style="flex:1">{n}</b><span style="color:{c}">{b}</span><span style="width:64px;color:#a89c80;font-size:16px">{e}</span></div>' for k, (i, n, b, c, e) in enumerate(objets))
        droite = (f'<div>{_heros_et_places()}<div style="margin-top:14px;font-size:19px">Défense 5 → <b style="color:{VERT}">7 ▲</b><br>Armure 1 → <b style="color:{VERT}">3 ▲</b></div>'
                  f'<div style="margin-top:10px;font-size:17px;color:{OR2}">E : équiper · ← → : changer de sorte</div></div>')
        return _plein("Sac", f'<div style="display:flex;gap:8px;margin-bottom:14px">{filtres}<span style="margin-left:auto;font-size:18px">60 pièces</span></div><div style="display:flex;gap:26px"><div style="flex:1">{lignes}</div>{droite}</div>')
    grille = '<div style="display:grid;grid-template-columns:repeat(6,58px);gap:7px">' + "".join(_case(i, n, k == 0, True) for k, (i, n) in enumerate(OBJETS + vides * 17)) + "</div>"
    return _plein("Sac", f'<div style="display:grid;grid-template-columns:1fr 1.15fr;height:100%"><div style="border-right:4px double #8a6a3a"><b style="font-size:24px">Ce que je porte</b><div style="margin-top:10px">{_heros_et_places(True)}</div>'
                  '<div style="margin-top:14px;font-size:19px">Force <b>7</b> · Défense <b>5</b> · Armure <b>1</b></div></div>'
                  f'<div style="padding-left:26px"><b style="font-size:24px">Ma besace</b><span style="float:right;font-size:19px">60 pièces</span><div style="margin-top:10px">{grille}</div>'
                  '<div style="margin-top:12px;font-size:18px;border-top:2px solid #8a6a3a;padding-top:8px"><b>Armure de cuir</b> : Défense +2, Armure +2.<br>Une veste de cuir épais. <b style="color:#a02830">E : la porter</b></div></div></div>', True)


# ------------------------------------------------------------------ 3. L'ONGLET HÉROS (le style de tous les menus)
def heros(style: str) -> str:
    stats = (("Force", 7, "Dégâts des coups", "W_Sword001"), ("Agilité", 5, "Agir plus tôt, esquiver", "A_Shoes01"), ("Endurance", 5, "Défense et vie", "A_Armour01"), ("Esprit", 5, "Sorts et PM", "S_Fire01"))
    clair = style == "B"
    encre = "#8a2a20" if clair else OR2
    if style == "C":                                                     # Cartes d'icônes, très peu de texte.
        cartes = "".join(f'<div style="background:{CASE};border:2px solid {OR2 if k == 0 else BORD};border-radius:8px;padding:12px;text-align:center">{_ic(i, 50)}<div style="font-size:20px"><b>{n}</b></div>'
                         f'<div style="font-size:38px;line-height:1.2;color:{OR2}">{v}</div><div style="font-size:26px">− &nbsp; +</div></div>' for k, (n, v, _, i) in enumerate(stats))
        return _plein("Héros", f'<div style="display:flex;gap:20px;align-items:center;margin-bottom:14px"><img src="images/nouveau/heros_face.png" alt="" style="width:160px;image-rendering:pixelated"><div style="flex:1;font-size:20px"><b style="font-size:28px;color:{OR2}">Héros · Niveau 1</b>'
                      f'<br>XP 12 / 20{_barre(60, OR, 14)}<b style="color:{VERT}">2 points à répartir</b></div></div><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:14px">{cartes}</div><p style="margin:16px 0 0;font-size:19px">Force : +1 dégât par point.</p>')
    lignes = "".join(f'<div style="display:grid;grid-template-columns:130px 44px 90px 1fr;align-items:center;height:62px;padding:0 12px;font-size:21px;border-radius:5px;border:2px solid {encre if k == 0 else "transparent"};margin-bottom:4px">'
                     f'<b>{n}</b><b style="font-size:27px;color:{encre}">{v}</b><span>− &nbsp;+</span><span style="font-size:18px">{t}</span></div>' for k, (n, v, t, _) in enumerate(stats))
    gauche = (f'<div style="width:260px;text-align:center"><img src="images/nouveau/heros_face.png" alt="" style="width:230px;image-rendering:pixelated"><div style="font-size:26px"><b>Héros</b></div><div style="font-size:19px">Niveau 1 · XP 12 / 20</div>'
              f'{_barre(60, "#a02830" if clair else OR, 14)}<div style="font-size:18px;margin-top:12px">Vie 60 · PM 10<br>Critique 2 %</div></div>')
    return _plein("Héros", f'<div style="display:flex;gap:30px">{gauche}<div style="flex:1"><div style="font-size:22px;margin-bottom:10px;color:{encre}"><b>2 points à répartir</b></div>{lignes}<div style="font-size:18px;margin-top:14px">E : valider · ← → : enlever, ajouter</div></div></div>', clair)


# ------------------------------------------------------------------ 4. LE JOURNAL QUAND IL EST VIDE
def journal(style: str) -> str:
    tete = lambda n, t=76: f'<img src="images/nouveau/tete_{n}.png" alt="" style="width:{t}px;image-rendering:pixelated">'
    if style == "A":                                                     # Des rumeurs : où aller chercher une quête.
        rumeurs = "".join(f'<div style="display:flex;gap:16px;align-items:center;background:{CASE};border:2px solid {BORD};border-radius:8px;padding:8px 14px;font-size:20px">{tete(t)}<div><b style="color:{OR2}">{n}</b><br>{x}</div></div>'
                          for t, n, x in (("aldric", "Maître Aldren", "Il t'attend chez lui, de l'autre côté du pont."), ("osric", "Le doyen", "On dit qu'il cherche quelqu'un, près de la place."), ("ysolde", "Mère Ysolde", "Sa cabane est dans la Lisière.")))
        return _plein("Journal", f'<b style="font-size:26px;color:{OR2}">Aucune quête en cours</b><p style="margin:4px 0 14px;font-size:20px">On t\'a parlé de :</p><div style="display:flex;flex-direction:column;gap:12px">{rumeurs}</div>')
    if style == "B":                                                     # Les lieux et leurs compteurs, même à zéro.
        lieux = "".join(f'<div style="display:grid;grid-template-columns:190px 1fr 80px;gap:14px;align-items:center;font-size:22px;height:62px"><b>{n}</b>{_barre(0, OR, 16)}<span>{c}</span></div>' for n, c in (("Valcreux", "0 / 9"), ("Champs", "0 / 10"), ("Lisière", "0 / 8"), ("? ? ?", "")))
        return _plein("Journal", f'<b style="font-size:26px;color:{OR2}">Journal · aucune quête terminée</b><div style="margin-top:14px">{lieux}</div><div style="margin-top:18px;background:{CASE};border-radius:8px;padding:16px;font-size:20px">'
                      'Rien en cours. Cherche un villageois avec une bulle <b style="background:#fff;color:#c98a10;padding:0 9px;border-radius:5px">!</b> au-dessus de la tête.</div>')
    trait = '<div style="border-bottom:2px dotted #8a6a3a;height:46px"></div>'
    return _plein("Journal", f'<div style="display:grid;grid-template-columns:1fr 1fr;height:100%"><div style="border-right:4px double #8a6a3a;padding:20px 24px;text-align:center">{tete("aldric", 190)}<p style="font-size:22px">« Un explorateur note tout. Ce carnet est à toi. »</p><p style="font-size:18px">Maître Aldren</p></div>'
                  f'<div style="padding:20px 24px;font-size:22px"><b style="font-size:28px">Jour 1</b><p>Je n\'ai encore rien écrit.</p><p>Au village, quelqu\'un a peut-être besoin d\'aide.</p>{trait * 3}</div></div>', True)


# ------------------------------------------------------------------ 5. LES ENNEMIS SUR LA CARTE
def ennemis(style: str) -> str:
    loup = lambda x, y, s="": f._img("nouveau/loup.png", x, y, 96, 48, s)
    gelee = lambda x, y, s="": f._img("nouveau/gelee.png", x, y, 72, 72, s)
    h = lambda x, y, s="": f._img("nouveau/heros_face.png", x, y, 96, 96, s)
    if style == "A":                                                     # Chaque ennemi a son caractère.
        c = (h(440, 290) + gelee(190, 300) + f.etiquette("Gelée : lente, elle te suit à peine", 90, 385)
             + loup(620, 290) + loup(740, 350) + loup(700, 235) + f.bulle("!", 655, 235) + f.etiquette("Loups : en meute, ils t'encerclent", 600, 415)
             + f._img("gobelin.png", 620, 20, 120) + f.etiquette("Gobelin : seul, il fuit et prévient les autres", 560, 150))
    elif style == "B":                                                   # Discrétion : on voit ce qu'ils voient.
        cone = '<div style="position:absolute;left:400px;top:210px;width:250px;height:200px;background:rgba(255,80,60,.32);clip-path:polygon(100% 50%,0 0,0 100%)"></div>'
        c = (cone + loup(640, 286) + f.etiquette("Il regarde par là : reste hors du rouge", 420, 420)
             + h(840, 60, "opacity:.6") + f.etiquette("Caché dans les hautes herbes : il ne te voit pas", 540, 20)
             + gelee(190, 300) + f.etiquette("Par derrière : tu joues en premier", 90, 385))
    else:                                                                # Ils réagissent à ta force et à l'heure.
        chef = "filter:brightness(.75) sepia(1) hue-rotate(-50deg) saturate(4);transform:scale(1.5)"
        c = (h(440, 290) + gelee(170, 300) + f.traces(400, 350, 260, 350, 5) + f.etiquette("Plus faible que toi : elle s'enfuit", 90, 385)
             + loup(630, 300) + f.bulle("!", 660, 245) + f.etiquette("Aussi fort que toi : il attaque", 590, 365)
             + loup(660, 70, chef) + f.etiquette("Chef : il ne sort que la nuit", 600, 150))
    return f.ecran_photo("nouveau/photo_lisiere.png", c)


# ------------------------------------------------------------------ 6. LA PLACE DE VALCREUX (vraies images du jeu) ET DORMIR
def village(style: str) -> str:
    return f.ecran_photo(f"nouveau/photo_village_{style}.png", "")


def dormir(style: str) -> str:
    # Un gros plan sur les lits (la photo agrandie 2,2 fois), avec la lumière voulue.
    def chambre(filtre: str, plus: str = "") -> str:
        return (f'<div style="position:absolute;inset:0;overflow:hidden"><img src="images/nouveau/photo_chambre_propre.png" alt="" style="position:absolute;left:-400px;top:-290px;width:2112px;max-width:none;filter:{filtre}"></div>{plus}')
    heros_lit = '<img src="images/nouveau/heros_face.png" alt="" style="position:absolute;left:104px;top:26px;width:120px;image-rendering:pixelated">'
    nuit, aube = "brightness(.35) hue-rotate(200deg)", "brightness(1.2) sepia(.25)"
    zzz = '<b style="position:absolute;left:150px;top:20px;font-size:28px;color:#fff;text-shadow:0 2px 0 #000">z z Z</b>'
    texte = lambda t: f'<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;text-align:center;font-size:20px;color:#fff;background:rgba(8,6,20,.72)"><div>{t}</div></div>'
    reve = ('<img src="images/nouveau/foret_calme.png" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:blur(2px) hue-rotate(60deg) brightness(.7)">'
            + texte("« ... réveille-toi... »").replace("rgba(8,6,20,.72)", "none"))
    ciel = ('<div style="position:absolute;inset:0;background:linear-gradient(90deg,#0d1030,#3a2a60 50%,#e08a50)"></div>' + texte('<b style="font-size:24px">La nuit passe</b>').replace("rgba(8,6,20,.72)", "none"))
    film = {"A": [(chambre("none", heros_lit), "Il s'assoit, enlève ses bottes et se couche"), (chambre(nuit, zzz), "La bougie s'éteint, il dort"), (chambre(aube, heros_lit), "Le jour se lève, il s'étire et se lève")],
            "B": [(chambre(nuit, zzz), "Il s'endort"), (reve, "Certaines nuits : un rêve court, lié à l'histoire"), (chambre(aube, heros_lit), "Il se réveille, reposé ou en sursaut")],
            "C": [(chambre("none", texte("Dormir jusqu'à...<br><b style='font-size:26px'>◄ 7 h 00 ►</b>")), "Tu choisis l'heure du réveil"), (ciel, "Le ciel passe de la nuit au matin"), (chambre(aube, texte("<b style='font-size:26px'>Jour 2</b><br>Vie et PM pleins<br>Beau temps")), "Un petit résumé du matin")]}[style]
    fleche = f'<b style="font-size:26px;color:{OR2}">►</b>'
    return ('<div class="jeu" style="background:#120f1a"><div style="position:absolute;inset:0;display:flex;gap:10px;align-items:center;justify-content:center">' + fleche.join(f._case_film(a, b) for a, b in film) + "</div></div>")


# Les nouvelles pages « À choisir », dans l'ordre conseillé.
def pages() -> list:
    p = f.proposition
    return [
        {"id": "combat_v2", "nom": "Combat : écran, la suite", "titre": "L'écran de combat, d'après ton choix C",
         "intro": "Ta demande : la C, avec les cases noires de la B, le 2e menu à droite et des textes lisibles. Voici 3 façons de placer ce 2e menu.",
         "choisir": [p("A", "Une liste à droite", "Tu choisis un type dans le losange ; ses attaques s'ouvrent en liste à côté, avec les dégâts, la précision et le coût.", combat("A")),
                     p("B", "Deux losanges", "Les attaques sont aussi en losange : les mêmes touches ZQSD, deux fois de suite. Le détail est à droite.", combat("B")),
                     p("C", "Un bandeau en trois parties", "Tout en bas, sur fond noir : le type, l'attaque, le détail. Très lisible, mais il prend plus de place.", combat("C"))]},
        {"id": "sac_v2", "nom": "Sac et équipement", "titre": "Le sac et l'équipement",
         "intro": "Dans les 3 idées, tout l'écran est utilisé, rien ne saute, et tu vois ce qui change avant de porter un objet.",
         "choisir": [p("A", "Trois colonnes", "Le héros à gauche, le sac au milieu, la fiche de l'objet toujours à droite : aucune bulle ne cache les cases.", sac("A")),
                     p("B", "Une liste par sortes", "Équipement, nourriture, soins... avec le nom de chaque objet et une flèche verte (mieux) ou rouge (moins bien).", sac("B")),
                     p("C", "Un carnet en parchemin", "Deux pages : ce que tu portes à gauche, ta besace à droite.", sac("C"))]},
        {"id": "menus_style", "nom": "Style des menus", "titre": "Le style de tous les menus (exemple : l'onglet Héros)",
         "intro": "Le style choisi ici servira pour tous les onglets.",
         "choisir": [p("A", "Sombre et doré, plus grand", "Le style actuel, mais on voit le héros et les textes sont plus gros.", heros("A")),
                     p("B", "Parchemin", "Clair, comme un vieux livre. Il va bien avec la carte en parchemin que tu as choisie.", heros("B")),
                     p("C", "Cartes et icônes", "Une carte par caractéristique, très peu de texte.", heros("C"))]},
        {"id": "journal_vide", "nom": "Journal vide", "titre": "Le journal quand il n'y a pas de quête",
         "intro": "Aujourd'hui, l'onglet est presque vide. Que montrer à la place ?",
         "choisir": [p("A", "Les rumeurs", "Qui pourrait avoir besoin de toi, et où le trouver.", journal("A")),
                     p("B", "Les compteurs par lieu", "Chaque lieu avec son compteur, même à zéro. Dans la suite de ton choix « rangé par lieu ».", journal("B")),
                     p("C", "Le carnet de l'explorateur", "Un mot d'Aldren, et des pages qui se remplissent avec l'histoire.", journal("C"))]},
        {"id": "ennemis", "nom": "Ennemis", "titre": "Les ennemis sur la carte",
         "intro": "Aujourd'hui, ils se promènent, te voient à 5 cases, te poursuivent, et abandonnent si tu cours assez loin. Tu peux mélanger les idées.",
         "choisir": [p("A", "Chacun son caractère", "La gelée est lente, les loups chassent en meute, le gobelin seul s'enfuit et prévient les autres.", ennemis("A")),
                     p("B", "La discrétion", "On voit où ils regardent, on se cache dans les hautes herbes, on attaque par derrière pour jouer en premier.", ennemis("B")),
                     p("C", "Selon ta force et l'heure", "Les plus faibles s'enfuient, les autres attaquent, et des chefs sortent la nuit.", ennemis("C"))]},
        {"id": "place_village", "nom": "Place de Valcreux", "titre": "La place de Valcreux (vraies images du jeu)",
         "intro": "La route du sud est déjà dégagée. Voici 3 façons de ranger toute la place. Les mêmes règles serviront pour les prochains villages : routes libres, marché groupé, un centre qu'on reconnaît.",
         "choisir": [p("A", "La place ouverte", "Le puits au centre, un étal de chaque côté de la route, les bancs au nord. Le plus proche d'aujourd'hui.", village("A")),
                     p("B", "Le puits fleuri", "Des fleurs et des bancs autour du puits, les étals à l'écart sur l'herbe.", village("B")),
                     p("C", "La statue au centre", "La statue et des fleurs au milieu, le marché groupé à l'ouest, le puits près de la forge.", village("C"))]},
        {"id": "dormir", "nom": "Dormir", "titre": "Dormir et se réveiller",
         "intro": "Chaque idée dure quelques secondes, et on peut la passer avec E.",
         "choisir": [p("A", "La petite scène", "On voit le héros se coucher, la nuit passer, puis il s'étire au matin.", dormir("A")),
                     p("B", "Les rêves", "Certaines nuits, un rêve court en lien avec l'histoire.", dormir("B")),
                     p("C", "L'heure et le résumé", "Tu choisis l'heure du réveil, puis tu vois le jour, la météo et ta vie.", dormir("C"))]},
    ]
