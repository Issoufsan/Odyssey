# choix_victoire_1612.py : 3 maquettes (A, B, C) de la fenêtre de victoire des combats, pour le site des choix d'Issouf.

import glob                                                              # Chercher les calques de sprites dans assets/.
import fabriquer_choix as f                                              # Outils et chemins communs du site des choix.
from PIL import Image                                                    # Découper et assembler les images pixel art.

DOSSIER = f.IMAGES / "victoire"                                          # Dossier de sortie des images de cette page.
OR, OR2, PALE = f.OR, f.OR2, "#cfc6b2"                                   # Couleurs dorées et texte clair du jeu.
NOIR = "#0d0b13"                                                         # Fond sombre des panneaux de combat.
POLICE_LISIBLE = "Inter,system-ui,sans-serif"                            # Police lisible pour les chiffres et les textes.


# Assemble les calques LPC d'un personnage et découpe la direction voulue (2 = face, 3 = droite).
def _sprite_perso(motif_calques: str, rangee: int) -> Image.Image:
	calques = sorted(glob.glob(str(f.LPC / motif_calques)))              # Liste triée des calques PNG du personnage.
	planche = Image.open(calques[0]).convert("RGBA")                     # Premier calque (ombre / corps).
	for chemin in calques[1:]:                                           # Superposition des autres calques (tenue, tête...).
		planche.alpha_composite(Image.open(chemin).convert("RGBA"))
	return planche.crop((0, rangee * 64, 64, (rangee + 1) * 64))         # Première vignette de la rangée choisie (64 x 64).


# Prépare toutes les vraies images du jeu dans f.IMAGES / 'victoire'.
def images() -> None:
	DOSSIER.mkdir(parents=True, exist_ok=True)                           # Crée le dossier images/victoire si besoin.
	heros_face = _sprite_perso("personnages/hero1/standard/idle/*.png", 2)   # Portrait du héros de face.
	heros_droite = _sprite_perso("personnages/hero1/standard/idle/*.png", 3) # Héros tourné vers la droite.
	lysa_face = _sprite_perso("personnages/pnj/lysa/standard/walk/*.png", 2) # Portrait de Lysa de face.
	lysa_droite = _sprite_perso("personnages/pnj/lysa/standard/walk/*.png", 3) # Lysa tournée vers la droite.
	heros_face.save(DOSSIER / "heros_face.png")                          # Sauvegarde du portrait du héros.
	lysa_face.save(DOSSIER / "lysa_face.png")                            # Sauvegarde du portrait de Lysa.
	scene = f._fond_prairie_propre()                                     # Fond prairie du jeu (640 x 360), sans interface.
	f._ombre(scene, 204, 212, 70, 14)                                    # Ombre sous les pieds du héros (haut de l'herbe).
	f._ombre(scene, 124, 206, 70, 14)                                    # Ombre sous les pieds de Lysa.
	scene.alpha_composite(heros_droite.resize((128, 128), Image.NEAREST), (140, 88))   # Héros x2, au-dessus du bandeau bas.
	scene.alpha_composite(lysa_droite.resize((128, 128), Image.NEAREST), (60, 82))     # Lysa x2, derrière le héros et un peu plus haut (comme en combat).
	scene.convert("RGB").resize((1280, 720), Image.NEAREST).save(DOSSIER / "scene_victoire.png")   # Scène nette en 1280 x 720.
	icones = (("piece", "I_GoldCoin.png"), ("potion_soin", "P_Red01.png"), ("pain", "I_C_Bread.png"))   # Icônes RPG du jeu.
	for nom_sortie, nom_fichier in icones:                               # Copie chaque icône d'objet dans images/victoire.
		Image.open(f.ICONES_JEU / nom_fichier).convert("RGBA").save(DOSSIER / f"{nom_sortie}.png")


# Renvoie une balise <img> pixelisée vers une image du dossier victoire.
def _img(nom: str, taille: int, classe: str = "") -> str:
	cls = f' class="{classe}"' if classe else ""                         # Classe CSS optionnelle préfixée .victoire-.
	return f'<img{cls} src="images/victoire/{nom}.png" alt="" width="{taille}" height="{taille}" style="image-rendering:pixelated">'


# Barre d'XP montrant la part avant (en clair) et la part après (en doré ou bleu).
def _barre_xp(avant: int, apres: int, couleur: str, fond: str = "#1a1424", bord: str = "#4d3e28") -> str:
	gain = max(0, apres - avant)                                         # Largeur de la part gagnée sur ce combat.
	return (f'<div class="victoire-barre" style="background:{fond};border-color:{bord}">'
	        f'<div class="victoire-barre-avant" style="width:{avant}%"></div>'
	        f'<div class="victoire-barre-gain" style="left:{avant}%;width:{gain}%;background:{couleur}"></div></div>')


# Styles CSS préfixés .victoire- (animations barre XP, apparition ligne par ligne, mise en page sans débordement).
STYLES = f"""<style>
.victoire-jeu{{font-family:{POLICE_LISIBLE}}}
.victoire-jeu *{{min-width:0;box-sizing:border-box}}
.victoire-barre{{position:relative;height:12px;border:1px solid #4d3e28;border-radius:6px;overflow:hidden}}
.victoire-barre-avant{{position:absolute;left:0;top:0;bottom:0;background:#6e634e}}
.victoire-barre-gain{{position:absolute;top:0;bottom:0}}
.victoire-badge{{display:inline-block;padding:2px 8px;border-radius:5px;background:{OR2};color:#16100a;font-weight:700;font-size:13px;white-space:nowrap}}
.victoire-touche{{font-size:15px;color:{PALE};white-space:nowrap}}
.victoire-bandeau{{position:absolute;left:0;right:0;top:324px;bottom:0;background:linear-gradient(#1d1628,#0c0912);border-top:3px solid {OR};box-shadow:0 -1px 0 #3a2a12,inset 0 3px 0 #3a2a12;padding:14px 22px;display:grid;grid-template-columns:1.25fr 1fr;gap:20px}}
.victoire-col-gauche{{display:flex;flex-direction:column;justify-content:space-between;padding-right:18px;border-right:2px solid #5c4824}}
.victoire-col-droite{{display:flex;flex-direction:column;justify-content:space-between}}
.victoire-titre-or{{font-size:24px;font-weight:800;color:{OR2};letter-spacing:1px}}
.victoire-ligne-perso{{background:#161120;border:1px solid #4a3b24;border-radius:7px;padding:7px 10px}}
.victoire-ligne-haut{{display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:15px;margin-bottom:4px}}
.victoire-butin-liste{{display:flex;flex-wrap:wrap;gap:8px}}
.victoire-case-objet{{display:flex;align-items:center;gap:8px;background:#161120;border:1px solid #4a3b24;border-radius:7px;padding:6px 10px;font-size:15px}}
.victoire-modale{{position:absolute;left:42px;right:42px;top:24px;bottom:24px;background:rgba(15,12,22,.94);border:3px solid {OR};border-radius:12px;padding:18px 24px;display:flex;flex-direction:column;justify-content:space-between}}
.victoire-fiches{{display:grid;grid-template-columns:1fr 1fr;gap:16px}}
.victoire-fiche{{background:#191426;border:2px solid #5a4829;border-radius:9px;padding:12px 14px;display:flex;gap:12px;align-items:center}}
.victoire-fiche-up{{border-color:{OR2};box-shadow:0 0 12px rgba(242,204,115,.22)}}
.victoire-portrait{{width:72px;height:72px;flex:none;background:#100c18;border:2px solid #4a3b24;border-radius:8px;display:flex;align-items:center;justify-content:center;overflow:hidden}}
.victoire-portrait img{{width:76px;height:76px;object-fit:contain}}
.victoire-anim-heros{{animation:victoireXpHeros 1.4s ease-out forwards}}
.victoire-anim-lysa{{animation:victoireXpLysa 1.4s ease-out forwards}}
@keyframes victoireXpHeros{{0%{{width:0}}100%{{width:30%}}}}
@keyframes victoireXpLysa{{0%{{width:0}}100%{{width:47%}}}}
.victoire-cases-bas{{display:grid;grid-template-columns:repeat(3,1fr);gap:12px}}
.victoire-case-grande{{background:#191426;border:2px solid #4a3b24;border-radius:8px;padding:10px 12px;display:flex;align-items:center;gap:10px}}
.victoire-sys{{position:absolute;left:60px;right:60px;top:24px;bottom:24px;background:linear-gradient(#0e1a30,#0a1020);border:2px solid #9fd0ff;box-shadow:0 0 18px #4a90e066,inset 0 0 30px #2a5aa044;border-radius:10px;padding:18px 26px;display:flex;flex-direction:column;justify-content:space-between;color:#f0eadc}}
.victoire-sys-titre{{display:flex;align-items:center;gap:16px;justify-content:center;font-size:28px;font-weight:800;color:#9fd0ff;text-shadow:0 0 10px #4a90e0}}
.victoire-sys-trait{{flex:1;height:2px;background:linear-gradient(90deg,transparent,#9fd0ff)}}
.victoire-sys-trait-d{{flex:1;height:2px;background:linear-gradient(90deg,#9fd0ff,transparent)}}
.victoire-sys-grille{{display:grid;grid-template-columns:1fr 1fr;gap:16px}}
.victoire-sys-bloc{{background:#14233f;border:1px solid #35548a;border-radius:8px;padding:11px 14px}}
.victoire-sys-ligne{{display:flex;align-items:center;gap:10px;padding:6px 10px;background:#0e1a30;border:1px solid #35548a;border-radius:6px;margin-bottom:7px;opacity:0;animation:victoireLigne .45s ease-out forwards}}
.victoire-sys-l1{{animation-delay:.15s}}
.victoire-sys-l2{{animation-delay:.55s}}
.victoire-sys-l3{{animation-delay:.95s}}
@keyframes victoireLigne{{0%{{opacity:0;transform:translateX(-10px)}}100%{{opacity:1;transform:translateX(0)}}}}
</style>"""


# Applique la classe .victoire-jeu sur le conteneur .jeu de la maquette.
def _envelopper(html_ecran: str) -> str:
	return STYLES + html_ecran.replace('<div class="jeu">', '<div class="jeu victoire-jeu">')


# Maquette A : bandeau en bas dans le style du nouvel écran de combat, héros et Lysa visibles au-dessus.
def _maquette_a() -> str:
	heros = (f'<div class="victoire-ligne-perso"><div class="victoire-ligne-haut">'
	         f'<span><b>Héros</b> · Nv 2 → <b style="color:{OR2}">Nv 3</b></span>'
	         f'<span class="victoire-badge">Niveau supérieur ! +3 points (touche C)</span></div>'
	         + _barre_xp(70, 100, OR2) +
	         f'<div style="display:flex;justify-content:space-between;font-size:13px;color:{PALE};margin-top:3px">'
	         f'<span>Avant : 42 / 60 XP</span><span style="color:{OR2}">+28 XP · Niveau 3 atteint</span></div></div>')
	lysa = (f'<div class="victoire-ligne-perso"><div class="victoire-ligne-haut">'
	        f'<span><b>Lysa</b> · Nv 2</span><span style="color:{OR2};font-weight:700">+28 XP</span></div>'
	        + _barre_xp(30, 77, "#6fb2ee") +
	        f'<div style="display:flex;justify-content:space-between;font-size:13px;color:{PALE};margin-top:3px">'
	        f'<span>Avant : 18 / 60 XP</span><span>Après : 46 / 60 XP</span></div></div>')
	gauche = (f'<div class="victoire-col-gauche"><div style="display:flex;justify-content:space-between;align-items:center">'
	          f'<span class="victoire-titre-or">ᛟ VICTOIRE ! ᛟ</span><span style="font-size:15px;color:{OR2}">+28 XP chacun</span></div>'
	          f'<div style="display:flex;flex-direction:column;gap:7px">{heros}{lysa}</div></div>')
	butin = (f'<div class="victoire-butin-liste">'
	         f'<div class="victoire-case-objet">{_img("piece", 26)}<div><b style="color:{OR2}">+14</b> pièces</div></div>'
	         f'<div class="victoire-case-objet">{_img("potion_soin", 26)}<div>Potion de soin <b>×1</b></div></div>'
	         f'<div class="victoire-case-objet">{_img("pain", 26)}<div>Pain <b>×1</b></div></div></div>')
	droite = (f'<div class="victoire-col-droite"><div><div style="font-size:16px;font-weight:700;color:{OR2};margin-bottom:8px">Butin gagné</div>{butin}</div>'
	          f'<div style="display:flex;justify-content:flex-end"><span class="victoire-touche">E : continuer</span></div></div>')
	bandeau = f'<div class="victoire-bandeau">{gauche}{droite}</div>'
	return _envelopper(f.ecran_photo("victoire/scene_victoire.png", bandeau))


# Maquette B : une fiche par personnage (portrait, barre d'XP animée en CSS, Niveau supérieur) et butin en cases dessous.
def _maquette_b() -> str:
	entete = (f'<div style="display:flex;justify-content:space-between;align-items:center">'
	          f'<span class="victoire-titre-or" style="font-size:28px">ᛟ VICTOIRE ! ᛟ</span>'
	          f'<span style="font-size:17px;color:{OR2};font-weight:700">+28 XP pour le groupe</span></div>')
	barre_h = (f'<div class="victoire-barre" style="background:#100c18">'
	           f'<div class="victoire-barre-avant" style="width:70%"></div>'
	           f'<div class="victoire-barre-gain victoire-anim-heros" style="left:70%;background:{OR2}"></div></div>')
	fiche_h = (f'<div class="victoire-fiche victoire-fiche-up"><div class="victoire-portrait">{_img("heros_face", 64)}</div>'
	           f'<div style="flex:1"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
	           f'<b style="font-size:19px">Héros</b><span style="color:{OR2};font-weight:700">Nv 2 → 3</span></div>'
	           f'<div style="margin-bottom:5px"><span class="victoire-badge">Niveau supérieur ! +3 points (touche C)</span></div>'
	           + barre_h +
	           f'<div style="display:flex;justify-content:space-between;font-size:13px;color:{PALE};margin-top:4px">'
	           f'<span>Avant : 42 / 60</span><span style="color:{OR2}">+28 XP → Nv 3</span></div></div></div>')
	barre_l = (f'<div class="victoire-barre" style="background:#100c18">'
	           f'<div class="victoire-barre-avant" style="width:30%"></div>'
	           f'<div class="victoire-barre-gain victoire-anim-lysa" style="left:30%;background:#6fb2ee"></div></div>')
	fiche_l = (f'<div class="victoire-fiche"><div class="victoire-portrait">{_img("lysa_face", 64)}</div>'
	           f'<div style="flex:1"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
	           f'<b style="font-size:19px">Lysa</b><span style="color:{PALE};font-weight:700">Nv 2</span></div>'
	           f'<div style="font-size:14px;color:#9cc4ff;font-weight:700;margin-bottom:5px">+28 XP gagnés</div>'
	           + barre_l +
	           f'<div style="display:flex;justify-content:space-between;font-size:13px;color:{PALE};margin-top:4px">'
	           f'<span>Avant : 18 / 60</span><span>Après : 46 / 60 XP</span></div></div></div>')
	cases = (f'<div><div style="font-size:16px;font-weight:700;color:{OR2};margin-bottom:8px">Butin</div>'
	         f'<div class="victoire-cases-bas">'
	         f'<div class="victoire-case-grande">{_img("piece", 36)}<div><b style="font-size:18px;color:{OR2}">+14 pièces</b><div style="font-size:13px;color:{PALE}">Bourse</div></div></div>'
	         f'<div class="victoire-case-grande">{_img("potion_soin", 36)}<div><b style="font-size:17px">Potion de soin</b><div style="font-size:13px;color:{PALE}">Quantité : ×1</div></div></div>'
	         f'<div class="victoire-case-grande">{_img("pain", 36)}<div><b style="font-size:17px">Pain</b><div style="font-size:13px;color:{PALE}">Quantité : ×1</div></div></div>'
	         f'</div></div>')
	pied = '<div style="display:flex;justify-content:flex-end"><span class="victoire-touche">E : continuer</span></div>'
	modale = f'<div class="victoire-modale">{entete}<div class="victoire-fiches">{fiche_h}{fiche_l}</div>{cases}{pied}</div>'
	return _envelopper(f.ecran_photo("victoire/scene_victoire.png", modale, voile=0.48))


# Maquette C : fenêtre du Système bleue, avec le butin qui apparaît ligne par ligne.
def _maquette_c() -> str:
	titre = ('<div class="victoire-sys-titre"><div class="victoire-sys-trait"></div>'
	         '<span>ᛟ&nbsp; Système · Victoire &nbsp;ᛟ</span><div class="victoire-sys-trait-d"></div></div>')
	xp_heros = (f'<div style="margin-bottom:12px"><div style="display:flex;justify-content:space-between;font-size:16px;margin-bottom:4px">'
	            f'<b>Héros · Nv 2 → <span style="color:#9fd0ff">Nv 3</span></b><span style="color:#9fd0ff;font-weight:700">+28 XP</span></div>'
	            + _barre_xp(70, 100, "#9fd0ff", fond="#0a1020", bord="#35548a") +
	            f'<div style="display:flex;justify-content:space-between;font-size:13px;color:#b8d4f4;margin-top:4px">'
	            f'<span>Avant : 42 / 60 XP</span><span>Niveau 3 atteint, reste 10 XP</span></div>'
	            f'<div style="margin-top:6px"><span class="victoire-badge" style="background:#9fd0ff;color:#0a1020">Niveau supérieur ! +3 points (touche C)</span></div></div>')
	xp_lysa = (f'<div><div style="display:flex;justify-content:space-between;font-size:16px;margin-bottom:4px">'
	           f'<b>Lysa · Nv 2</b><span style="color:#9fd0ff;font-weight:700">+28 XP</span></div>'
	           + _barre_xp(30, 77, "#6fb2ee", fond="#0a1020", bord="#35548a") +
	           f'<div style="display:flex;justify-content:space-between;font-size:13px;color:#b8d4f4;margin-top:4px">'
	           f'<span>Avant : 18 / 60 XP</span><span>Après : 46 / 60 XP</span></div></div>')
	bloc_xp = f'<div class="victoire-sys-bloc"><div style="font-size:17px;font-weight:700;color:#9fd0ff;margin-bottom:10px">Expérience (+28 XP)</div>{xp_heros}{xp_lysa}</div>'
	lignes_butin = (f'<div class="victoire-sys-ligne victoire-sys-l1">{_img("piece", 32)}<div style="flex:1"><b>Pièces d\'or</b></div><b style="color:#9fd0ff">+14</b></div>'
	                f'<div class="victoire-sys-ligne victoire-sys-l2">{_img("potion_soin", 32)}<div style="flex:1"><b>Potion de soin</b></div><b>×1</b></div>'
	                f'<div class="victoire-sys-ligne victoire-sys-l3">{_img("pain", 32)}<div style="flex:1"><b>Pain</b></div><b>×1</b></div>')
	bloc_butin = f'<div class="victoire-sys-bloc"><div style="font-size:17px;font-weight:700;color:#9fd0ff;margin-bottom:10px">Butin récupéré</div>{lignes_butin}</div>'
	corps = f'<div class="victoire-sys-grille">{bloc_xp}{bloc_butin}</div>'
	pied = '<div style="display:flex;justify-content:space-between;font-size:15px;color:#b8d4f4"><span>Les points de niveau se répartissent avec C</span><span class="victoire-touche" style="color:#fff">E : continuer</span></div>'
	fenetre = f'<div class="victoire-sys">{titre}{corps}{pied}</div>'
	return _envelopper(f.ecran_photo("victoire/scene_victoire.png", fenetre, voile=0.52))


# Renvoie la page unique des 3 propositions de fenêtre de victoire.
def pages() -> list:
	return [{
		"id": "victoire",
		"nom": "Combat : la victoire",
		"titre": "La fenêtre de victoire",
		"intro": "Trois idées pour la fenêtre de fin de combat (avec les mêmes gains : Héros niveau 2, Lysa niveau 2, 28 XP, 14 pièces, 1 potion de soin et 1 pain). Idée ajoutée par Claude : Lysa gagne aussi de l'XP. Aujourd'hui, seul le héros en gagne : dis-moi oui ou non dans ta remarque.",
		"choisir": [
			f.proposition("A", "Bandeau en bas", "Même style sombre et doré que le combat : le bandeau reste en bas et les personnages restent visibles au-dessus.", _maquette_a()),
			f.proposition("B", "Une fiche par personnage", "Chacun sa fiche avec son portrait et sa barre d'XP qui se remplit, puis le butin en cases juste dessous.", _maquette_b()),
			f.proposition("C", "Fenêtre du Système bleue", "Une fenêtre bleue du Système, avec les gains d'XP à gauche et le butin qui apparaît ligne par ligne à droite.", _maquette_c()),
		],
	}]
