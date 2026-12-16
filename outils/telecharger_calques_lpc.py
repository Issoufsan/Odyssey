# telecharger_calques_lpc.py : télécharge les calques LPC du CRÉATEUR DE PERSONNAGE
# depuis le dépôt officiel « Universal LPC Spritesheet Character Generator » (GitHub),
# et écrit la liste des auteurs et des licences (crédits obligatoires).
#
# Utilisation (depuis la racine du projet) :   python outils/telecharger_calques_lpc.py
# Pour ajouter une animation plus tard (combat...) : ajouter son nom dans ANIMATIONS et relancer.
#
# Les images sont rangées dans assets/graphismes/lpc/personnages/createur/,
# avec le MÊME chemin que dans le dépôt (ex : createur/hair/plain/adult/walk.png).
# Elles sont dans les couleurs « de base » du dépôt (peau claire, cheveux orange, tissu blanc) :
# le jeu les recolore lui-même (shader de remplacement de palette, voir jeu/personnages/palette.gdshader).

import json                      # Pour lire les fiches des calques (format JSON).
import os                        # Pour créer les dossiers.
import urllib.request            # Pour télécharger.
from concurrent.futures import ThreadPoolExecutor   # Pour télécharger plusieurs fichiers à la fois.

DEPOT = "https://raw.githubusercontent.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator/master/"
RACINE = os.path.join(os.path.dirname(__file__), "..")                     # La racine du projet.
DESTINATION = os.path.join(RACINE, "assets/graphismes/lpc/personnages/createur")   # Où ranger les images.
ANIMATIONS = ["walk", "slash", "hurt"]   # Les animations à télécharger : marche (carte), coup d'épée et blessure (combat).
# La pose « assis par terre » (sit), seulement pour les habits de Lysa (16/12 ; sa cape et son carquois n'existent pas assis).
ASSIS = ["shadow/adult", "body/bodies/female", "legs/leggings/thin", "feet/boots/rimmed/thin",
         "torso/clothes/longsleeve/longsleeve/female", "torso/armour/leather/female", "head/heads/human/female",
         "head/faces/female/neutral", "eyes/eyebrows/thin/adult", "hat/cloth/hood/adult"]
# Les planches de COMBAT de Lysa (tir à l'arc et chute) : ses habits, plus sa cape et son carquois (16/12).
COMBAT_LYSA = ["cape/solid/bg", "cape/solid/fg", "cape/tattered/bg", "cape/tattered/fg"] + ASSIS
CORPS = ["male", "female"]       # Les deux corps proposés (masculin, féminin).

# Les fiches à télécharger : (chemin de la fiche dans sheet_definitions/, variante de couleur ou None).
# Variante = l'objet n'existe qu'en couleurs toutes faites : on prend la blanche (= les couleurs de base
# du tissu), que le jeu recolore comme les autres.
FICHES = [
    ("body/body", None), ("body/shadow", None),
    ("head/heads/human/heads_human_male", None), ("head/heads/human/heads_human_female", None),
    ("head/faces/face_neutral", None),
    ("head/nose/head_nose_button", None), ("head/nose/head_nose_straight", None),
    ("head/nose/head_nose_large", None), ("head/nose/head_nose_big", None),
    ("head/eyebrows/eyebrows_thin", None), ("head/eyebrows/eyebrows_thick", None),
    ("hair/short/hair_plain", None), ("hair/short/hair_bangs", None), ("hair/short/hair_messy1", None),
    ("hair/short/hair_messy2", None), ("hair/short/hair_parted", None), ("hair/short/hair_swoop", None),
    ("hair/short/hair_curtains", None), ("hair/short/hair_page", None), ("hair/short/hair_pixie", None),
    ("hair/short/hair_mop", None), ("hair/short/hair_bedhead", None), ("hair/short/hair_unkempt", None),
    ("hair/spiky/hair_spiked", None), ("hair/spiky/hair_halfmessy", None),
    ("hair/bald/hair_buzzcut", None), ("hair/bald/hair_balding", None),
    ("hair/afro/hair_afro", None), ("hair/afro/hair_cornrows", None), ("hair/afro/hair_natural", None),
    ("hair/afro/hair_dreadlocks_short", None), ("hair/afro/hair_dreadlocks_long", None),
    ("hair/curly/hair_curly_short", None), ("hair/curly/hair_curly_long", None),
    ("hair/bob/hair_bob", None), ("hair/bob/hair_bob_side_part", None),
    ("hair/braids/hair_ponytail", None), ("hair/braids/hair_high_ponytail", None),
    ("hair/braids/hair_braid", None), ("hair/braids/hair_bangs_bun", None), ("hair/braids/hair_long_tied", None),
    ("hair/long/hair_long", None), ("hair/long/hair_long_straight", None), ("hair/long/hair_long_messy", None),
    ("hair/long/hair_loose", None), ("hair/long/hair_wavy", None), ("hair/xlong/hair_xlong", None),
    ("hair/pigtails/hair_pigtails", None),
    ("hair/beards/beards_5oclock_shadow", None), ("hair/beards/beards_trimmed", None),
    ("hair/beards/beards_medium", None), ("hair/beards/beards_beard", None),
    ("hair/mustaches/beards_mustache", None), ("hair/mustaches/beards_chevron", None),
    ("torso/shirts/shortsleeve/torso_clothes_tshirt", None), ("torso/shirts/shortsleeve/torso_clothes_tshirt_vneck", None),
    ("torso/shirts/shortsleeve/torso_clothes_tshirt_buttoned", None), ("torso/shirts/shortsleeve/torso_clothes_shortsleeve", None),
    ("torso/shirts/longsleeve/torso_clothes_longsleeve", None), ("torso/shirts/longsleeve/torso_clothes_longsleeve2", None),
    ("torso/shirts/longsleeve/torso_clothes_longsleeve2_buttoned", None), ("torso/shirts/longsleeve/torso_clothes_longsleeve2_vneck", None),
    ("torso/shirts/longsleeve/torso_clothes_longsleeve2_cardigan", None),
    ("torso/shirts/sleeveless/torso_clothes_sleeveless2", None), ("torso/shirts/sleeveless/torso_clothes_sleeveless2_vneck", None),
    ("legs/pants/legs_pants", None), ("legs/pants/legs_pants2", None), ("legs/pants/legs_pantaloons", None),
    ("legs/pants/legs_cuffed", None), ("legs/shorts/legs_shorts", None), ("legs/leggings/legs_leggings", None),
    ("legs/leggings/legs_hose", None), ("legs/skirts/legs_skirts_plain", None), ("legs/skirts/legs_skirt_straight", None),
    ("feet/shoes/feet_shoes_basic", None), ("feet/shoes/feet_shoes_ghillies", None), ("feet/feet_sandals", None),
    ("feet/boots/feet_boots_basic", None), ("feet/boots/feet_boots_fold", None), ("feet/boots/feet_boots_rim", None),
    ("torso/vest/torso_clothes_vest", "white"), ("torso/vest/torso_clothes_vest_open", "white"),
    ("torso/aprons/torso_aprons_suspenders", "white"),
    ("torso/armour/torso_armour_leather", None), ("torso/torso_chainmail", None),
    ("torso/waist/belt_leather", None), ("torso/waist/belt_double", None), ("torso/waist/belt_sash", None),
    ("headwear/neck/neck_scarf", None), ("headwear/neck/neck_necklace_simple", None),
    ("headwear/coverings/bandana/hat_bandana", None), ("headwear/coverings/headbands/hat_headband_tied", None),
    ("headwear/coverings/hoods/hat_hood_cloth", None), ("headwear/coverings/hoods/hat_hood_sack_cloth", None),
    ("headwear/hats/caps/hat_cap_leather", "white"),
    ("torso/cape/cape_solid", None), ("torso/cape/cape_tattered", None),
    ("headwear/accessories/glasses/facial_glasses_round", None),
    ("headwear/accessories/eyepatch/facial_eyepatch_left", "white"),
]


# Lit une page du dépôt (texte ou image).
def lire(chemin):
    with urllib.request.urlopen(DEPOT + chemin) as reponse:
        return reponse.read()


# Les dossiers d'images d'une fiche (un par calque et par corps), sans doublon.
def dossiers_de(fiche):
    dossiers = []
    for cle, calque in fiche.items():
        if not cle.startswith("layer_"):
            continue
        for corps in CORPS:
            chemin = calque.get(corps)
            if not chemin:                                   # Ce calque n'existe pas pour ce corps.
                continue
            chemin = chemin.replace("${head}", corps)        # Visage : "head/faces/${head}/..." → male ou female.
            if chemin not in dossiers:
                dossiers.append(chemin)
    return dossiers


def main():
    a_telecharger = []          # (adresse dans le dépôt, fichier local)
    credits = {}                # Fichier crédité → ses auteurs, licences, liens.
    for nom, variante in FICHES:
        fiche = json.loads(lire("sheet_definitions/" + nom + ".json"))
        for dossier in dossiers_de(fiche):
            for animation in ANIMATIONS:
                if variante:                                  # Couleur toute faite : ".../walk/white.png".
                    adresse = "spritesheets/" + dossier + animation + "/" + variante + ".png"
                    local = os.path.join(DESTINATION, dossier, variante, animation + ".png")
                else:                                         # Couleurs de base : ".../walk.png".
                    adresse = "spritesheets/" + dossier + animation + ".png"
                    local = os.path.join(DESTINATION, dossier, animation + ".png")
                a_telecharger.append((adresse, local))
        for c in fiche.get("credits", []):                    # Les crédits de cette fiche.
            credits[c["file"]] = c
    for dossier in ASSIS:                                     # Les planches « assis » de Lysa.
        a_telecharger.append(("spritesheets/" + dossier + "/sit.png", os.path.join(DESTINATION, dossier, "sit.png")))
    for animation in ["shoot", "hurt"]:                       # Les planches de combat de Lysa (le visage n'a pas de « hurt » : MANQUE normal).
        for dossier in COMBAT_LYSA:
            a_telecharger.append(("spritesheets/" + dossier + "/" + animation + ".png", os.path.join(DESTINATION, dossier, animation + ".png")))
        a_telecharger.append(("spritesheets/quiver/" + animation + "/quiver.png", os.path.join(DESTINATION, "quiver", animation + ".png")))
    # Téléchargement (8 à la fois).
    def telecharger(paire):
        adresse, local = paire
        os.makedirs(os.path.dirname(local), exist_ok=True)
        try:
            donnees = lire(adresse)
        except Exception as erreur:
            return "MANQUE " + adresse + " (" + str(erreur) + ")"
        with open(local, "wb") as f:
            f.write(donnees)
        return None
    with ThreadPoolExecutor(8) as groupe:
        for probleme in groupe.map(telecharger, a_telecharger):
            if probleme:
                print(probleme)
    # Les crédits, lisibles, à côté des images.
    lignes = ["# Crédits des calques du créateur de personnage", "",
              "Source : Universal LPC Spritesheet Character Generator", DEPOT.replace("raw.githubusercontent.com", "github.com").replace("/master/", ""), "",
              "Pour chaque fichier : auteurs, licences (au choix parmi celles listées), liens d'origine.", ""]
    for fichier in sorted(credits):
        c = credits[fichier]
        lignes.append("## " + fichier)
        if c.get("notes"):
            lignes.append("- Note : " + c["notes"])
        lignes.append("- Auteurs : " + ", ".join(c.get("authors", [])))
        lignes.append("- Licences : " + ", ".join(c.get("licenses", [])))
        for lien in c.get("urls", []):
            lignes.append("- " + lien)
        lignes.append("")
    with open(os.path.join(DESTINATION, "CREDITS.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lignes))
    print(len(a_telecharger), "images,", len(credits), "entrées de crédits.")


main()
