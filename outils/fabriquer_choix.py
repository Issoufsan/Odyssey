# fabriquer_choix.py : fabrique le SITE DES CHOIX d'Odyssey (une page web, un onglet par sujet).
# Avant de coder ce qui se voit, Claude y montre plusieurs maquettes (A, B, C) ; l'utilisateur choisit.
# Les choix faits restent visibles (onglet « Choix passés »), avec la remarque de l'utilisateur.
# Les maquettes sont dessinées ici en HTML (taille d'écran du jeu : 960 x 540), avec les VRAIS sprites du jeu.
# Lancer : python outils/fabriquer_choix.py   → écrit outils/choix_site/ (index.html + images/), que Claude publie.
# Pour ajouter un choix : écrire ses maquettes (fonctions « maquette_... »), puis l'ajouter dans PAGES plus bas.
import glob                         # Pour trouver les calques du héros.
import html                         # Pour protéger les textes (< > &).
from pathlib import Path            # Les chemins de fichiers.

from PIL import Image               # Pour découper les sprites du jeu.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SORTIE = RACINE / "outils" / "choix_site"            # Le site fabriqué (ignoré par git).
IMAGES = SORTIE / "images"                           # Les sprites découpés.
LIEN_SUIVI = "https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb"   # Le site de suivi.
LPC = RACINE / "assets" / "graphismes" / "lpc"       # Les graphismes du jeu.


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
def sprite_gobelin() -> None:
    planche = Image.open(LPC / "monstres" / "gobelin_complet" / "gobelin_casque_epee.png").convert("RGBA")
    image = planche.crop((0, 65, 65, 130)).resize((260, 260), Image.NEAREST)
    pixels = image.load()
    for x in range(image.width):
        for y in range(image.height):
            r, g, b, a = pixels[x, y]
            if a and r > 200 and b > 200 and g < 80:                         # Rose vif = reste de la planche.
                pixels[x, y] = (0, 0, 0, 0)
    image.transpose(Image.FLIP_LEFT_RIGHT).save(IMAGES / "gobelin.png")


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


# ------------------------------------------------------------------ 4. LE CONTENU DES PAGES

# Une proposition : lettre, titre, explication, maquette, et son état (« choisi », « non retenu » ou à choisir).
# Une ou plusieurs VRAIES captures du jeu côte à côte (dans images/menus/).
def captures(*noms: str, dossier: str = "menus") -> str:
    imgs = "".join(f'<img src="images/{dossier}/{n}" alt="" style="width:{100 // len(noms) - 1}%;image-rendering:pixelated;border:1px solid #3d3350">' for n in noms)
    return f'<div style="display:flex;gap:1%;justify-content:center">{imgs}</div>'


def proposition(lettre: str, titre: str, texte: str, maquette: str, etat: str = "", options: list = None) -> dict:
    return {"lettre": lettre, "titre": titre, "texte": texte, "maquette": maquette, "etat": etat, "options": options or [lettre]}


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
        ("Allure des lieux", "08/12", "Le Bois des Murmures (B) est le modèle : des lieux pleins et serrés, jamais des zones désertes.", "C'est ce genre de scénario qui sont réalisés, pas les zones déserts"),
    ]),
    ("Menus", [
        ("Style des onglets", "08/12", "A : tout en sombre (fond sombre, bord doré), comme le sac.", ""),
    ]),
    ("Personnages", [
        ("Jin", "08/12", "Allure A : cheveux roux hérissés, foulard rouge, gros sac carré.", ""),
        ("Lysa", "08/12", "Allure C : capuche bleue, cape usée ; elle garde la capuche au chapitre 1.", "Lysa C car j'aime pas les autres, elle sera avec la capuche dans le CH1"),
        ("Sept", "08/12", "AB1 : tête de A (cheveux blancs, yeux dorés) + tenue de B (robe blanche et verte).", "Sept : AB, puis AB1 sur le site"),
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
        {"id": "villages", "nom": "Villages", "titre": "Les lieux du chapitre 1 : les forêts",
         "intro": "Ta demande du rapport : « tester les forêts denses, les zones et objets du CH1 ». Voici 3 vraies captures du jeu (décors LPC déjà dans le jeu), une par lieu du prologue. Dis pour chacune si l'allure te va, et ce qu'il faut changer (plus serré, plus sombre, d'autres arbres, des objets...). Plus tard ici : Pierrelune, le relais de la Vieille Route, les maisons détruites après la Brèche.",
         "faits": [
             proposition("✓", "B : le Bois des Murmures, le modèle", "Choisi le 08/12 : « c'est ce genre de lieux qu'il faut réaliser, pas des zones désertes ». Les lieux du CH1 seront aussi pleins et serrés que celui-ci.", captures("foret_murmures.png", dossier="forets"), "choisi"),
             proposition("✗", "A : la Forêt calme, trop vide", "Pas retenue telle quelle : trop clairsemée.", captures("foret_calme.png", dossier="forets"), "non"),
             proposition("✗", "C : les Terres basses, trop vides", "Pas retenues telles quelles : trop désertes.", captures("foret_basses.png", dossier="forets"), "non"),
         ]},
        {"id": "objets", "nom": "Objets", "titre": "Les objets", "bientot": "Les icônes des vêtements et armures (tête, corps, jambes, pieds, bague, collier) pour le grand menu ; les couleurs des raretés."},
        {"id": "personnages", "nom": "Personnages", "titre": "Les personnages",
         "intro": "Préparé par Gemini avec les vrais calques LPC du jeu, d'après la bible. Jin, Lysa et Sept sont choisis. D'autres personnages viendront ici.",
         "choisir": [
         ],
         "faits": [
             proposition("✓", "Jin : A", "Choisi le 08/12.", maquette_perso("jin", {"A": "Cheveux roux hérissés, foulard rouge, gros sac carré : le rival vif et franc."}), "choisi"),
             proposition("✓", "Sept : AB1", "Choisi le 08/12 sur le site : tête de A, tenue de B.", maquette_perso("sept", {"AB1": "Longs cheveux blancs, yeux dorés, robe blanche et verte."}), "choisi"),
             proposition("✓", "Lysa : C", "Choisi le 08/12 : elle garde sa capuche au chapitre 1.", maquette_perso("lysa", {"C": "Cheveux blonds, yeux violets, bustier lavande : douce et curieuse."}), "choisi"),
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
    return (f'<article class="prop{classe}"><header><span class="lettre">{e(p["lettre"])}</span><div><h3>{e(p["titre"])} {pastille}</h3>'
            f'<p>{e(p["texte"])}</p></div></header><div class="cadre"><div class="echelle">{p["maquette"]}</div></div></article>')


# Le cadre où l'utilisateur répond sur le site : un bouton par option, une remarque, « Envoyer » (Claude lit la réponse ensuite).
def cadre_reponse(p: dict) -> str:
    options = [o for x in p["choisir"] for o in x["options"]] + ["Mélange / autre"]
    boutons = "".join(f'<button type="button" class="opt" data-v="{e(o)}">{e(o)}</button>' for o in options)
    return (f'<form class="reponse" data-sujet="{e(p["id"])}"><h2>Ta réponse</h2>'
            f'<div class="opts" role="group" aria-label="Ton choix">{boutons}</div>'
            '<label>Ta remarque, ton mélange, ce qu\'il faut changer<textarea rows="3" placeholder="Ex. : B, mais avec la flèche de C"></textarea></label>'
            '<div class="bas"><button type="submit" class="envoyer">Envoyer à Claude</button><span class="etat" aria-live="polite"></span></div></form>')


def fabriquer() -> None:
    IMAGES.mkdir(parents=True, exist_ok=True)
    sprite_heros(2, "heros.png")
    sprite_heros(3, "heros_droite.png")
    sprite_gobelin()
    (IMAGES / "personnages").mkdir(exist_ok=True)
    for f in (RACINE / "outils" / "choix_personnages").glob("*.png"):
        (IMAGES / "personnages" / f.name).write_bytes(f.read_bytes())   # Les allures faites par Gemini.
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
    corps += f'<section class="vue" id="v-passes"><h2 class="titre">Choix passés</h2><p class="grand">Le détail complet est dans docs/DECISIONS.md.</p>{passes}</section>'
    modele = (Path(__file__).resolve().parent / "choix_modele.html").read_text(encoding="utf-8")
    page = modele.replace("<!--NAV-->", nav).replace("<!--CORPS-->", corps).replace("<!--SUIVI-->", LIEN_SUIVI)
    (SORTIE / "index.html").write_text(page, encoding="utf-8")
    print("Site des choix fabriqué :", SORTIE)


if __name__ == "__main__":
    fabriquer()
