# assembler_combat_pnj.py : fabrique les planches de COMBAT de Sept et Jin à partir de leur marche (mêmes couleurs).
# Jin : « slash » (sans arme : un coup de poing) et « hurt ». Sept : « spellcast » (elle lance ses sorts de loin) et « hurt ».
# Les planches d'origine viennent du créateur (dépôt LPC officiel) ; celles qui manquent sont téléchargées au même endroit.
# Lancer depuis la racine : python outils/assembler_combat_pnj.py
import os                                      # Chemins et dossiers.
import urllib.request                          # Téléchargement des planches « spellcast ».
from PIL import Image                          # Images PNG.
from assembler_lysa_combat import apprendre_table_couleurs, recolorer_image   # La même recoloration que Lysa.

PNJ = "assets/graphismes/lpc/personnages/pnj/%s/standard"                     # Les planches d'un personnage.
CREATEUR = "assets/graphismes/lpc/personnages/createur"                       # Les planches d'origine...
COMPLEMENTS = "assets/graphismes/lpc/packs_personnages/ulpc_complements"      # ... et leurs compléments.
DEPOT = "https://raw.githubusercontent.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator/master/spritesheets/"

# Calque → (dossier d'origine, couleur toute faite ou None).
CALQUES = {
	"jin": {
		"000 shadow.png": ("shadow/adult", None), "004 backpack_bg.png": ("backpack/basket/bg/square", None),
		"010 body.png": ("body/bodies/male", None), "020 legs.png": ("legs/pants2/male", None),
		"025 feet.png": ("feet/boots/fold/male", None), "035 torso.png": ("torso/clothes/longsleeve/longsleeve2/male", None),
		"045 vest.png": ("torso/clothes/vest_open/male", "white"), "070 belt.png": ("torso/waist/belt_leather/male", None),
		"090 scarf.png": ("neck/scarf", None), "100 head.png": ("head/heads/human/male", None),
		"101 face.png": ("head/faces/male/neutral", None), "105 nose.png": ("head/nose/straight/adult", None),
		"106 eyebrows.png": ("eyes/eyebrows/thick/adult", None), "120 hair.png": ("hair/spiked/adult", None),
		"125 backpack_fg.png": ("backpack/basket/fg/square", None),
	},
	"sept": {
		"000 shadow.png": ("shadow/adult", None), "009 hair_bg.png": ("hair/xlong/adult/bg", None),
		"010 body.png": ("body/bodies/female", None), "015 feet.png": ("feet/shoes/ghillies/thin", None),
		"020 legs.png": ("legs/skirts/plain/thin", None), "022 overskirt.png": ("legs/skirts/overskirt/thin", None),
		"035 torso.png": ("torso/clothes/sleeveless/sleeveless2/female", None), "048 sash.png": ("dress/sash/female", "white"),
		"100 head.png": ("head/heads/human/female", None), "101 face.png": ("head/faces/female/neutral", None),
		"105 nose.png": ("head/nose/button/adult", None), "106 eyebrows.png": ("eyes/eyebrows/thin/adult", None),
		"120 hair_fg.png": ("hair/xlong/adult/fg", None),
	},
}
ANIMATIONS = {"jin": ["slash", "hurt"], "sept": ["spellcast", "hurt"]}        # Ce que chacun joue en combat.


def source(dossier, variante, animation):
	"""Le fichier d'origine (téléchargé s'il manque), ou None s'il n'existe nulle part."""
	fin = (variante + "/" if variante else "") + animation + ".png"          # Rangement local : dossier/couleur/animation.png.
	for racine in (CREATEUR, COMPLEMENTS):                                   # Déjà là ?
		if os.path.exists(os.path.join(racine, dossier, fin)):
			return os.path.join(racine, dossier, fin)
	racine = CREATEUR if os.path.isdir(os.path.join(CREATEUR, dossier)) else COMPLEMENTS   # On le range avec sa marche.
	adresse = DEPOT + dossier + "/" + (animation + "/" + variante if variante else animation) + ".png"   # Son adresse dans le dépôt.
	try:
		donnees = urllib.request.urlopen(adresse, timeout=30).read()
	except Exception as erreur:                                              # (Le visage n'a pas de « hurt » : normal.)
		print("MANQUE", adresse, erreur)
		return None
	chemin = os.path.join(racine, dossier, fin)
	os.makedirs(os.path.dirname(chemin), exist_ok=True)
	with open(chemin, "wb") as f:
		f.write(donnees)
	return chemin


for nom, calques in CALQUES.items():                                         # Sept, puis Jin.
	for animation in ANIMATIONS[nom]:
		sortie = os.path.join(PNJ % nom, animation)                          # Son dossier (walk à côté).
		os.makedirs(sortie, exist_ok=True)
		planche = None                                                       # Tous les calques réunis, pour regarder.
		for fichier, (dossier, variante) in sorted(calques.items()):
			origine = source(dossier, variante, animation)
			if origine is None:
				continue
			table = apprendre_table_couleurs(source(dossier, variante, "walk"), os.path.join(PNJ % nom, "walk", fichier))
			recolorer_image(origine, os.path.join(sortie, fichier), table)   # Mêmes couleurs que sa marche.
			image = Image.open(os.path.join(sortie, fichier)).convert("RGBA")
			planche = image if planche is None else Image.alpha_composite(planche, image)
		ligne = planche.height // 64 - 1                                     # La ligne « vers la droite » (la seule pour hurt).
		vue = planche.crop((0, ligne * 64, planche.width, ligne * 64 + 64))
		os.makedirs("captures", exist_ok=True)
		vue.resize((vue.width * 2, 128), Image.NEAREST).save("captures/%s_%s.png" % (nom, animation))
print("Terminé.")
