# catalogue_apparence.gd : TOUT ce que le créateur de personnage propose.
#   - les CATÉGORIES (Corps, Peau, Coiffure, Haut...), rangées en onglets ;
#   - pour chacune, ses OPTIONS : soit des calques LPC à empiler, soit une palette de couleurs.
#
# Les images viennent de assets/graphismes/lpc/personnages/createur/ (téléchargées par
# outils/telecharger_calques_lpc.py, crédits dans ce dossier et dans CREDITS.md).
# Elles sont dessinées dans des couleurs « de base » ; le shader palette.gdshader les recolore.
#
# Un calque s'écrit [chemin, profondeur, matière] :
#   - chemin : le dossier de l'image, où "<c>" devient male/female (haut du corps)
#     et "<j>" devient male/thin (jambes et pieds), selon le corps choisi ;
#   - profondeur : l'ordre d'empilement (petit = dessous). Ce sont les nombres du générateur LPC
#     (0 ombre, 10 corps, 20 jambes, 35 haut, 100 tête, 120 cheveux...) ;
#   - matière : quelle couleur choisie le recolore ("peau", "cheveux", "haut"... ou "" = couleurs d'origine).

class_name CatalogueApparence   # Utilisable partout sous le nom "CatalogueApparence".
extends RefCounted              # Un simple objet de données (pas un nœud).

const DOSSIER := "res://assets/graphismes/lpc/personnages/createur/"   # Où sont les images.

# Les couleurs « de base » dans lesquelles les images sont dessinées (une liste par matière).
const BASE_PEAU := [Color("#271920"), Color("#99423c"), Color("#cc8665"), Color("#e4a47c"), Color("#f9d5ba"), Color("#faece7")]
const BASE_CHEVEUX := [Color("#260d14"), Color("#6a1108"), Color("#a42600"), Color("#bf4000"), Color("#e55600"), Color("#ff8a00")]
const BASE_TISSU := [Color("#281820"), Color("#4d4a5d"), Color("#958080"), Color("#c4b59f"), Color("#e5e6c7"), Color("#ffffff")]
const TISSUS_SOBRES := 13     # Les 13 premières couleurs de tissu sont sobres (le tirage au hasard les préfère).
const CHEVEUX_NATURELS := 16  # Les 16 premières couleurs de cheveux sont naturelles.
const YEUX_NATURELS := 6      # Les 6 premières couleurs d'yeux sont naturelles.
const BASE_YEUX := [Color("#2a3c49"), Color("#5686ae"), Color("#57cee4")]   # (Les yeux sont dessinés dans la tête.)

# Pour chaque matière : la catégorie qui choisit sa couleur, et ses couleurs de base.
const MATIERES := {
	"peau": ["peau", BASE_PEAU],
	"yeux": ["yeux", BASE_YEUX],
	"cheveux": ["couleur_cheveux", BASE_CHEVEUX],
	"haut": ["couleur_haut", BASE_TISSU],
	"dessus": ["couleur_dessus", BASE_TISSU],
	"bas": ["couleur_bas", BASE_TISSU],
	"chaussures": ["couleur_chaussures", BASE_TISSU],
	"accessoire": ["couleur_accessoire", BASE_TISSU],
}

# ------------------------------------------------------------------ LES PALETTES (couleurs « Universal LPC »)

const PEAUX := [   # 7 tons de peau (du plus clair au plus foncé).
	{"nom": "Claire", "couleurs": [Color("#271920"), Color("#99423c"), Color("#cc8665"), Color("#e4a47c"), Color("#f9d5ba"), Color("#faece7")]},
	{"nom": "Ambrée", "couleurs": [Color("#281716"), Color("#9e3e37"), Color("#d28144"), Color("#ea9f54"), Color("#fdd082"), Color("#fbe7a4")]},
	{"nom": "Olive", "couleurs": [Color("#271920"), Color("#442725"), Color("#7f4c31"), Color("#ae6b3f"), Color("#d38b59"), Color("#e4a47c")]},
	{"nom": "Mate", "couleurs": [Color("#271920"), Color("#503734"), Color("#785946"), Color("#936849"), Color("#ba8454"), Color("#c7935f")]},
	{"nom": "Bronzée", "couleurs": [Color("#1a1213"), Color("#442725"), Color("#644133"), Color("#7f4c31"), Color("#ae6b3f"), Color("#d38b59")]},
	{"nom": "Brune", "couleurs": [Color("#120e10"), Color("#412b29"), Color("#5f4539"), Color("#76513a"), Color("#9c663e"), Color("#b8773f")]},
	{"nom": "Foncée", "couleurs": [Color("#000000"), Color("#1a1213"), Color("#2e1f1c"), Color("#442725"), Color("#603429"), Color("#7f4c31")]},
]

const YEUX := [    # 8 couleurs d'yeux (les 6 premières sont « naturelles »).
	{"nom": "Bleus", "couleurs": [Color("#2a3c49"), Color("#5686ae"), Color("#57cee4")]},
	{"nom": "Verts", "couleurs": [Color("#2b4b29"), Color("#53b351"), Color("#84ec50")]},
	{"nom": "Marron", "couleurs": [Color("#232017"), Color("#544c2e"), Color("#7e4e20")]},
	{"nom": "Gris", "couleurs": [Color("#3d3c37"), Color("#8b8979"), Color("#ada18f")]},
	{"nom": "Ambre", "couleurs": [Color("#a45227"), Color("#be734b"), Color("#ea9b71")]},
	{"nom": "Dorés", "couleurs": [Color("#b69953"), Color("#d9bf46"), Color("#fedf47")]},
	{"nom": "Violets", "couleurs": [Color("#710862"), Color("#b90da0"), Color("#eba0e0")]},
	{"nom": "Rouges", "couleurs": [Color("#532421"), Color("#cb4a39"), Color("#ff3d62")]},
]

const CHEVEUX := [ # 20 couleurs de cheveux (les 16 premières sont « naturelles »).
	{"nom": "Noirs", "couleurs": [Color("#000000"), Color("#080a0a"), Color("#101414"), Color("#1c2222"), Color("#31313e"), Color("#4a5057")]},
	{"nom": "Corbeau", "couleurs": [Color("#010107"), Color("#040b18"), Color("#061421"), Color("#071f2a"), Color("#0d384d"), Color("#1a5369")]},
	{"nom": "Brun foncé", "couleurs": [Color("#050100"), Color("#160701"), Color("#290e02"), Color("#421603"), Color("#5f1f04"), Color("#792806")]},
	{"nom": "Châtains", "couleurs": [Color("#200c0d"), Color("#3a130e"), Color("#63200b"), Color("#81310a"), Color("#b6550e"), Color("#d28102")]},
	{"nom": "Brun clair", "couleurs": [Color("#1a0e04"), Color("#301b07"), Color("#60350f"), Color("#7d4513"), Color("#ae682a"), Color("#c88d58")]},
	{"nom": "Sable", "couleurs": [Color("#1c0e06"), Color("#633e2c"), Color("#99622d"), Color("#bf9d5a"), Color("#eddc7e"), Color("#f6f6c2")]},
	{"nom": "Blonds", "couleurs": [Color("#331313"), Color("#552b15"), Color("#ac5d1f"), Color("#e09e2b"), Color("#fccf56"), Color("#ffe67d")]},
	{"nom": "Dorés", "couleurs": [Color("#5c0d00"), Color("#902900"), Color("#e47100"), Color("#ffa913"), Color("#ffe453"), Color("#eefe7e")]},
	{"nom": "Platine", "couleurs": [Color("#1c0e06"), Color("#7d5d5d"), Color("#a87d52"), Color("#c0ab81"), Color("#eddf95"), Color("#f6f6f3")]},
	{"nom": "Roux", "couleurs": [Color("#300500"), Color("#6a1a00"), Color("#9c3b01"), Color("#cc6901"), Color("#faa301"), Color("#ffe01e")]},
	{"nom": "Auburn", "couleurs": [Color("#260d14"), Color("#3e111a"), Color("#73171e"), Color("#9e1f1f"), Color("#c7341b"), Color("#e74716")]},
	{"nom": "Carotte", "couleurs": [Color("#5a1500"), Color("#8a2000"), Color("#ac2800"), Color("#ec673e"), Color("#f68764"), Color("#ffb39c")]},
	{"nom": "Cuivrés", "couleurs": [Color("#300700"), Color("#6a2800"), Color("#9c5900"), Color("#cca000"), Color("#faf080"), Color("#f6f6c2")]},
	{"nom": "Gris", "couleurs": [Color("#0e0e0e"), Color("#292929"), Color("#4b4b4b"), Color("#777777"), Color("#aaaaaa"), Color("#d9d9d9")]},
	{"nom": "Cendrés", "couleurs": [Color("#2d061b"), Color("#642442"), Color("#935065"), Color("#c18f8a"), Color("#eddf95"), Color("#fff1c1")]},
	{"nom": "Blancs", "couleurs": [Color("#1d1d21"), Color("#484e57"), Color("#8b9498"), Color("#b8bbbc"), Color("#d8dcdc"), Color("#ffffff")]},
	{"nom": "Bleu nuit", "couleurs": [Color("#180716"), Color("#20102b"), Color("#281e41"), Color("#322d6a"), Color("#3c49ad"), Color("#466ac9")]},
	{"nom": "Violets", "couleurs": [Color("#13112d"), Color("#2b225a"), Color("#402e82"), Color("#7141b2"), Color("#a966dd"), Color("#d085ed")]},
	{"nom": "Verts", "couleurs": [Color("#000400"), Color("#001400"), Color("#002d00"), Color("#005000"), Color("#007c00"), Color("#00a700")]},
	{"nom": "Roses", "couleurs": [Color("#30051f"), Color("#6a1e4b"), Color("#9c4373"), Color("#cc789d"), Color("#fabbc6"), Color("#fae1e5")]},
]

const TISSUS := [  # 24 couleurs de tissu (les 13 premières sont sobres, les autres plus vives).
	{"nom": "Blanc", "couleurs": [Color("#281820"), Color("#4d4a5d"), Color("#958080"), Color("#c4b59f"), Color("#e5e6c7"), Color("#ffffff")]},
	{"nom": "Beige", "couleurs": [Color("#3e2613"), Color("#684415"), Color("#986a20"), Color("#b78c41"), Color("#b7996a"), Color("#cfc587")]},
	{"nom": "Brun", "couleurs": [Color("#1d131e"), Color("#411e05"), Color("#4b2b13"), Color("#62351c"), Color("#744b30"), Color("#996b4a")]},
	{"nom": "Cuir", "couleurs": [Color("#2b1c1d"), Color("#311210"), Color("#4b2b13"), Color("#704325"), Color("#75502d"), Color("#9a6f37")]},
	{"nom": "Noyer", "couleurs": [Color("#1d0f0e"), Color("#3e2613"), Color("#62351c"), Color("#744b30"), Color("#996b4a"), Color("#a17c50")]},
	{"nom": "Gris", "couleurs": [Color("#0e0e18"), Color("#201e2b"), Color("#373340"), Color("#585561"), Color("#797580"), Color("#a2a0a4")]},
	{"nom": "Ardoise", "couleurs": [Color("#1d131e"), Color("#31313e"), Color("#4a5057"), Color("#818b8b"), Color("#b3afa1"), Color("#e5e6c7")]},
	{"nom": "Charbon", "couleurs": [Color("#000000"), Color("#130d14"), Color("#1c2222"), Color("#2a3034"), Color("#4a5057"), Color("#6e7675")]},
	{"nom": "Bordeaux", "couleurs": [Color("#1d131e"), Color("#400b1f"), Color("#551c22"), Color("#682121"), Color("#832121"), Color("#ae424a")]},
	{"nom": "Forêt", "couleurs": [Color("#09131d"), Color("#07391d"), Color("#0b1f25"), Color("#0b2b28"), Color("#134507"), Color("#1b5502")]},
	{"nom": "Marine", "couleurs": [Color("#180716"), Color("#20102b"), Color("#281e41"), Color("#322d6a"), Color("#3c49ad"), Color("#466ac9")]},
	{"nom": "Bleu-gris", "couleurs": [Color("#11150b"), Color("#0b2b28"), Color("#2e403a"), Color("#315b49"), Color("#557e85"), Color("#79979d")]},
	{"nom": "Noir", "couleurs": [Color("#000000"), Color("#101414"), Color("#1c2222"), Color("#22282a"), Color("#2a3034"), Color("#4a5057")]},
	{"nom": "Rouge", "couleurs": [Color("#1d131e"), Color("#400b1f"), Color("#651117"), Color("#82171c"), Color("#ab1e1e"), Color("#cd2429")]},
	{"nom": "Rose ancien", "couleurs": [Color("#1d131e"), Color("#301723"), Color("#562323"), Color("#77372b"), Color("#8a3d28"), Color("#b05f3c")]},
	{"nom": "Vert", "couleurs": [Color("#101820"), Color("#192832"), Color("#0b5c2f"), Color("#214437"), Color("#2f8136"), Color("#64a42c")]},
	{"nom": "Sarcelle", "couleurs": [Color("#180716"), Color("#1b2b47"), Color("#0e4e72"), Color("#156c99"), Color("#0098b2"), Color("#00cfdf")]},
	{"nom": "Bleu", "couleurs": [Color("#180716"), Color("#281e41"), Color("#322d6a"), Color("#3c49ad"), Color("#466ac9"), Color("#61a0ef")]},
	{"nom": "Violet", "couleurs": [Color("#180716"), Color("#13112d"), Color("#261044"), Color("#411357"), Color("#621e78"), Color("#813089")]},
	{"nom": "Orange", "couleurs": [Color("#301723"), Color("#5f1d1b"), Color("#9c3f23"), Color("#d75b1a"), Color("#ef7e19"), Color("#ffa749")]},
	{"nom": "Jaune", "couleurs": [Color("#301723"), Color("#5f2f25"), Color("#ba5b23"), Color("#d99431"), Color("#f3c03f"), Color("#ffe360")]},
	{"nom": "Ciel", "couleurs": [Color("#1a0d18"), Color("#313148"), Color("#586b90"), Color("#9fbbcb"), Color("#c6eefd"), Color("#ffffff")]},
	{"nom": "Lavande", "couleurs": [Color("#13112d"), Color("#2b225a"), Color("#402e82"), Color("#7141b2"), Color("#a966dd"), Color("#d085ed")]},
	{"nom": "Rose", "couleurs": [Color("#1d131e"), Color("#54242e"), Color("#6c3536"), Color("#ae424a"), Color("#c36072"), Color("#e08080")]},
]

# ------------------------------------------------------------------ LES OPTIONS À CALQUES

const CORPS := [   # Le corps : il choisit aussi la tête et la forme des vêtements.
	{"nom": "Masculin", "valeur": "masculin"},
	{"nom": "Féminin", "valeur": "feminin"},
]

const NEZ := [     # Le nez (dessiné par-dessus celui de la tête).
	{"nom": "Normal", "calques": []},
	{"nom": "Petit", "calques": [["head/nose/button/adult", 105, "peau"]]},
	{"nom": "Droit", "calques": [["head/nose/straight/adult", 105, "peau"]]},
	{"nom": "Grand", "calques": [["head/nose/large/adult", 105, "peau"]]},
	{"nom": "Fort", "calques": [["head/nose/big/adult", 105, "peau"]]},
]

const COIFFURES := [   # 38 coiffures (avec « Chauve »). Certaines ont 2 calques : devant la tête (120) et derrière le corps (9).
	{"nom": "Chauve", "calques": []},
	{"nom": "Courts", "calques": [["hair/plain/adult", 120, "cheveux"]]},
	{"nom": "Frange", "calques": [["hair/bangs/adult", 120, "cheveux"]]},
	{"nom": "Ébouriffés", "calques": [["hair/messy1/adult", 120, "cheveux"]]},
	{"nom": "Ébouriffés 2", "calques": [["hair/messy2/adult", 120, "cheveux"]]},
	{"nom": "Raie sur le côté", "calques": [["hair/parted/adult", 120, "cheveux"]]},
	{"nom": "Mèche", "calques": [["hair/swoop/adult", 120, "cheveux"]]},
	{"nom": "Rideau", "calques": [["hair/curtains/adult", 120, "cheveux"]]},
	{"nom": "Page", "calques": [["hair/page/adult", 120, "cheveux"]]},
	{"nom": "Lutin", "calques": [["hair/pixie/adult", 120, "cheveux"]]},
	{"nom": "Bol", "calques": [["hair/mop/adult", 120, "cheveux"]]},
	{"nom": "Au saut du lit", "calques": [["hair/bedhead/adult", 120, "cheveux"]]},
	{"nom": "Négligés", "calques": [["hair/unkempt/adult", 120, "cheveux"]]},
	{"nom": "Hérissés", "calques": [["hair/spiked/adult", 120, "cheveux"]]},
	{"nom": "Mi-hérissés", "calques": [["hair/halfmessy/adult", 120, "cheveux"]]},
	{"nom": "Rasés", "calques": [["hair/buzzcut/adult", 120, "cheveux"]]},
	{"nom": "Dégarnis", "calques": [["hair/balding/adult", 120, "cheveux"]]},
	{"nom": "Afro", "calques": [["hair/afro/adult", 120, "cheveux"]]},
	{"nom": "Tresses collées", "calques": [["hair/cornrows/adult", 120, "cheveux"]]},
	{"nom": "Naturels", "calques": [["hair/natural/adult", 120, "cheveux"]]},
	{"nom": "Locks courtes", "calques": [["hair/dreadlocks_short/adult", 120, "cheveux"]]},
	{"nom": "Locks longues", "calques": [["hair/dreadlocks_long/adult", 120, "cheveux"]]},
	{"nom": "Bouclés courts", "calques": [["hair/curly_short/adult", 120, "cheveux"]]},
	{"nom": "Bouclés longs", "calques": [["hair/curly_long/adult", 120, "cheveux"]]},
	{"nom": "Carré", "calques": [["hair/bob/adult", 120, "cheveux"]]},
	{"nom": "Carré à raie", "calques": [["hair/bob_side_part/adult", 120, "cheveux"]]},
	{"nom": "Queue de cheval", "calques": [["hair/ponytail/adult/fg", 120, "cheveux"], ["hair/ponytail/adult/bg", 9, "cheveux"]]},
	{"nom": "Queue haute", "calques": [["hair/high_ponytail/adult/fg", 120, "cheveux"], ["hair/high_ponytail/adult/bg", 9, "cheveux"]]},
	{"nom": "Tresse", "calques": [["hair/braid/adult/fg", 120, "cheveux"], ["hair/braid/adult/bg", 9, "cheveux"]]},
	{"nom": "Attachés longs", "calques": [["hair/long_tied/adult/fg", 120, "cheveux"], ["hair/long_tied/adult/bg", 9, "cheveux"]]},
	{"nom": "Chignon", "calques": [["hair/bangs_bun/adult", 120, "cheveux"]]},
	{"nom": "Couettes", "calques": [["hair/pigtails/adult", 120, "cheveux"]]},
	{"nom": "Longs", "calques": [["hair/long/adult", 120, "cheveux"]]},
	{"nom": "Longs et lisses", "calques": [["hair/long_straight/adult", 120, "cheveux"]]},
	{"nom": "Longs en bataille", "calques": [["hair/long_messy/adult", 120, "cheveux"]]},
	{"nom": "Lâchés", "calques": [["hair/loose/adult", 120, "cheveux"]]},
	{"nom": "Ondulés", "calques": [["hair/wavy/adult/fg", 120, "cheveux"], ["hair/wavy/adult/bg", 9, "cheveux"]]},
	{"nom": "Très longs", "calques": [["hair/xlong/adult/fg", 120, "cheveux"], ["hair/xlong/adult/bg", 9, "cheveux"]]},
]

const SOURCILS := [    # Les sourcils (de la couleur des cheveux).
	{"nom": "Aucun", "calques": []},
	{"nom": "Fins", "calques": [["eyes/eyebrows/thin/adult", 106, "cheveux"]]},
	{"nom": "Épais", "calques": [["eyes/eyebrows/thick/adult", 106, "cheveux"]]},
]

const BARBES := [      # Barbe et moustache (de la couleur des cheveux), corps masculin.
	{"nom": "Aucune", "calques": []},
	{"nom": "Mal rasée", "calques": [["beards/beard/5oclock_shadow", 111, "cheveux"]], "corps": "masculin"},
	{"nom": "Courte", "calques": [["beards/beard/trimmed", 110, "cheveux"]], "corps": "masculin"},
	{"nom": "Moyenne", "calques": [["beards/beard/medium", 110, "cheveux"]], "corps": "masculin"},
	{"nom": "Longue", "calques": [["beards/beard/basic", 110, "cheveux"]], "corps": "masculin"},
	{"nom": "Moustache", "calques": [["beards/mustache/basic", 111, "cheveux"]], "corps": "masculin"},
	{"nom": "Moustache en chevron", "calques": [["beards/mustache/chevron", 111, "cheveux"]], "corps": "masculin"},
]

const HAUTS := [       # Le haut (chemise, t-shirt...).
	{"nom": "T-shirt", "calques": [["torso/clothes/shortsleeve/tshirt/<c>", 35, "haut"]]},
	{"nom": "T-shirt col en V", "calques": [["torso/clothes/shortsleeve/tshirt_vneck/<c>", 35, "haut"]]},
	{"nom": "T-shirt boutonné", "calques": [["torso/clothes/shortsleeve/tshirt_buttoned/<c>", 35, "haut"]]},
	{"nom": "Manches courtes", "calques": [["torso/clothes/shortsleeve/shortsleeve/<c>", 35, "haut"]]},
	{"nom": "Manches longues", "calques": [["torso/clothes/longsleeve/longsleeve/<c>", 35, "haut"]]},
	{"nom": "Chemise", "calques": [["torso/clothes/longsleeve/longsleeve2/<c>", 35, "haut"]]},
	{"nom": "Chemise boutonnée", "calques": [["torso/clothes/longsleeve/longsleeve2_buttoned/<c>", 35, "haut"]]},
	{"nom": "Chemise col en V", "calques": [["torso/clothes/longsleeve/longsleeve2_vneck/<c>", 35, "haut"]]},
	{"nom": "Cardigan", "calques": [["torso/clothes/longsleeve/longsleeve2_cardigan/<c>", 35, "haut"]]},
	{"nom": "Sans manches", "calques": [["torso/clothes/sleeveless/sleeveless2/<c>", 35, "haut"]]},
	{"nom": "Sans manches col en V", "calques": [["torso/clothes/sleeveless/sleeveless2_vneck/<c>", 35, "haut"]]},
]

const DESSUS := [      # Ce qu'on porte par-dessus le haut.
	{"nom": "Aucun", "calques": []},
	{"nom": "Gilet", "calques": [["torso/clothes/vest/male/white", 45, "dessus"]], "corps": "masculin"},
	{"nom": "Gilet ouvert", "calques": [["torso/clothes/vest_open/male/white", 45, "dessus"]], "corps": "masculin"},
	{"nom": "Bretelles", "calques": [["torso/aprons/suspenders/<c>/white", 38, "dessus"]]},
	{"nom": "Armure de cuir", "calques": [["torso/armour/leather/<c>", 60, ""]]},
	{"nom": "Cotte de mailles", "calques": [["torso/chainmail/<c>", 50, ""]]},
]

const BAS := [         # Le bas (pantalon, jupe...).
	{"nom": "Pantalon", "calques": [["legs/pants/<j>", 20, "bas"]]},
	{"nom": "Pantalon ample", "calques": [["legs/pants2/<j>", 20, "bas"]]},
	{"nom": "Pantalon bouffant", "calques": [["legs/pantaloons/<j>", 20, "bas"]]},
	{"nom": "Pantalon à revers", "calques": [["legs/cuffed/<j>", 20, "bas"]]},
	{"nom": "Short", "calques": [["legs/shorts/shorts/<j>", 20, "bas"]]},
	{"nom": "Collant", "calques": [["legs/leggings/<j>", 20, "bas"]]},
	{"nom": "Chausses", "calques": [["legs/hose/<j>", 20, "bas"]]},
	{"nom": "Jupe", "calques": [["legs/skirts/plain/<j>", 20, "bas"]]},
	{"nom": "Jupe droite", "calques": [["legs/skirts/straight/thin", 20, "bas"]], "corps": "feminin"},
]

const CHAUSSURES := [  # Les chaussures (les bottes passent par-dessus le pantalon : 25).
	{"nom": "Chaussures", "calques": [["feet/shoes/basic/<j>", 15, "chaussures"]]},
	{"nom": "Chaussons de cuir", "calques": [["feet/shoes/ghillies/<j>", 15, "chaussures"]]},
	{"nom": "Sandales", "calques": [["feet/sandals/<j>", 15, "chaussures"]]},
	{"nom": "Bottes", "calques": [["feet/boots/basic/<j>", 25, "chaussures"]]},
	{"nom": "Bottes repliées", "calques": [["feet/boots/fold/<j>", 25, "chaussures"]]},
	{"nom": "Bottes à revers", "calques": [["feet/boots/rimmed/<j>", 25, "chaussures"]]},
	{"nom": "Pieds nus", "calques": []},
]

const CEINTURES := [   # La ceinture.
	{"nom": "Aucune", "calques": []},
	{"nom": "Ceinture de cuir", "calques": [["torso/waist/belt_leather/<c>", 70, ""]]},
	{"nom": "Double ceinture", "calques": [["torso/waist/belt_double/<c>", 70, ""]]},
	{"nom": "Écharpe", "calques": [["torso/waist/sash/<c>", 65, "accessoire"]]},
]

const COUS := [        # Autour du cou.
	{"nom": "Rien", "calques": []},
	{"nom": "Foulard", "calques": [["neck/scarf", 90, "accessoire"]]},
	{"nom": "Collier", "calques": [["neck/necklace/simple/<c>", 80, ""]]},
]

const TETES := [       # Sur la tête (par-dessus les cheveux ; une capuche les cache, sinon ils passent au travers).
	{"nom": "Rien", "calques": []},
	{"nom": "Bandana", "calques": [["hat/cloth/bandana/adult", 121, "accessoire"]]},
	{"nom": "Bandeau", "calques": [["hat/headband/tied/adult", 125, "accessoire"]]},
	{"nom": "Capuche", "calques": [["hat/cloth/hood/adult", 130, "accessoire"]], "cache_cheveux": true},   # (cheveux rentrés dedans)
	{"nom": "Capuche de toile", "calques": [["hat/cloth/hood_sack/adult", 130, "accessoire"]], "cache_cheveux": true},
	{"nom": "Casquette", "calques": [["hat/cloth/leather_cap/adult/white", 130, "accessoire"]]},
]

const CAPES := [       # La cape (2 calques : devant, et derrière le corps).
	{"nom": "Aucune", "calques": []},
	{"nom": "Cape", "calques": [["cape/solid/fg", 85, "accessoire"], ["cape/solid/bg", 5, "accessoire"]]},
	{"nom": "Cape usée", "calques": [["cape/tattered/fg", 85, "accessoire"], ["cape/tattered/bg", 5, "accessoire"]]},
]

const VISAGES := [     # Sur le visage.
	{"nom": "Rien", "calques": []},
	{"nom": "Lunettes rondes", "calques": [["facial/glasses/round/adult", 115, ""]]},
	{"nom": "Cache-œil", "calques": [["facial/patches/eyepatch/left/adult/white", 115, "accessoire"]]},
]

# Les calques toujours présents : ombre, corps, tête, visage (recolorés avec la peau ; yeux dans la tête).
const CALQUES_FIXES := [
	["shadow/adult", 0, ""],
	["body/bodies/<c>", 10, "peau"],
	["head/heads/human/<c>", 100, "peau+yeux"],
	["head/faces/<c>/neutral", 101, "peau+yeux"],
]

# ------------------------------------------------------------------ LES CATÉGORIES, dans l'ordre de l'écran

const ONGLETS := ["Corps", "Cheveux", "Tenue", "Accessoires"]   # Les onglets du créateur.

const CATEGORIES := [
	{"id": "corps", "nom": "Corps", "onglet": "Corps", "options": CORPS},
	{"id": "peau", "nom": "Peau", "onglet": "Corps", "options": PEAUX},
	{"id": "yeux", "nom": "Yeux", "onglet": "Corps", "options": YEUX},
	{"id": "nez", "nom": "Nez", "onglet": "Corps", "options": NEZ},
	{"id": "coiffure", "nom": "Coiffure", "onglet": "Cheveux", "options": COIFFURES},
	{"id": "couleur_cheveux", "nom": "Couleur", "onglet": "Cheveux", "options": CHEVEUX},
	{"id": "sourcils", "nom": "Sourcils", "onglet": "Cheveux", "options": SOURCILS},
	{"id": "barbe", "nom": "Barbe", "onglet": "Cheveux", "options": BARBES},
	{"id": "haut", "nom": "Haut", "onglet": "Tenue", "options": HAUTS},
	{"id": "couleur_haut", "nom": "Couleur du haut", "onglet": "Tenue", "options": TISSUS},
	{"id": "dessus", "nom": "Par-dessus", "onglet": "Tenue", "options": DESSUS},
	{"id": "couleur_dessus", "nom": "Couleur du par-dessus", "onglet": "Tenue", "options": TISSUS},
	{"id": "bas", "nom": "Bas", "onglet": "Tenue", "options": BAS},
	{"id": "couleur_bas", "nom": "Couleur du bas", "onglet": "Tenue", "options": TISSUS},
	{"id": "chaussures", "nom": "Chaussures", "onglet": "Tenue", "options": CHAUSSURES},
	{"id": "couleur_chaussures", "nom": "Couleur des chaussures", "onglet": "Tenue", "options": TISSUS},
	{"id": "ceinture", "nom": "Ceinture", "onglet": "Accessoires", "options": CEINTURES},
	{"id": "cou", "nom": "Cou", "onglet": "Accessoires", "options": COUS},
	{"id": "tete", "nom": "Tête", "onglet": "Accessoires", "options": TETES},
	{"id": "cape", "nom": "Cape", "onglet": "Accessoires", "options": CAPES},
	{"id": "visage", "nom": "Visage", "onglet": "Accessoires", "options": VISAGES},
	{"id": "couleur_accessoire", "nom": "Couleur des accessoires", "onglet": "Accessoires", "options": TISSUS},
]


# La catégorie qui porte cet identifiant (ex : "coiffure"), ou un dictionnaire vide.
static func categorie(id: String) -> Dictionary:
	for c in CATEGORIES:
		if c["id"] == id:
			return c
	return {}


# Les catégories d'un onglet, dans l'ordre.
static func categories_de(onglet: String) -> Array:
	return CATEGORIES.filter(func(c): return c["onglet"] == onglet)


# Vrai si l'option convient à ce corps ("masculin" ou "feminin").
static func option_permise(option: Dictionary, corps: String) -> bool:
	return not option.has("corps") or option["corps"] == corps


# Le vrai dossier d'un calque pour un corps : "<c>" → male/female, "<j>" → male/thin.
static func chemin_pour(chemin: String, corps: String) -> String:
	var haut := "male" if corps == "masculin" else "female"      # Haut du corps (torse, tête).
	var jambes := "male" if corps == "masculin" else "thin"      # Jambes et pieds (le corps féminin est « fin »).
	return DOSSIER + chemin.replace("<c>", haut).replace("<j>", jambes)
