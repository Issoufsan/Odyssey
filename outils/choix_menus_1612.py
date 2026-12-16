# choix_menus_1612.py : maquettes (étape 4) des onglets Héros et Équipe du grand menu, pour le site des choix d'Issouf.

import glob                                                              # Chercher les calques de sprites dans assets/.
import fabriquer_choix as f                                              # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image                                                    # Découper et assembler les images pixel art.

DOSSIER = f.IMAGES / "menus_1612"                                        # Dossier de sortie des images de ces deux pages.
OR, OR2, CASE, BORD = f.OR, f.OR2, f.CASE, f.BORD                        # Couleurs dorées, fond de case et bordure du sac.
NOIR = "#120f1a"                                                         # Fond sombre principal du grand menu.
PALE = "#9a90ac"                                                         # Texte pâle pour les emplacements vides et la place libre.
CLAIR = "#ece6d8"                                                        # Texte clair principal sur fond sombre.
VERT = "#9de88c"                                                         # Couleur des bonus positifs sur les fiches et plaques.
POLICE = "Inter,system-ui,sans-serif"                                    # Police lisible pour les chiffres et les textes.

EMPLACEMENTS_GAUCHE = (                                                  # Quatre emplacements du côté gauche (noms de equipement.gd).
	("Tête", "C_Elm01"),
	("Corps", "A_Clothing01"),
	("Jambes", "A_Clothing02"),
	("Pieds", "A_Shoes01"),
)
EMPLACEMENTS_DROITE_HEROS = (                                            # Quatre emplacements du côté droit pour le héros.
	("Arme", "W_Sword001"),
	("Main gauche", ""),
	("Bague", "Ac_Ring01"),
	("Collier", ""),
)
EMPLACEMENTS_DROITE_LYSA = (                                             # Quatre emplacements du côté droit pour Lysa.
	("Arme", "W_Bow01"),
	("Main gauche", ""),
	("Bague", ""),
	("Collier", "Ac_Necklace03"),
)
PLAQUES_HEROS = (                                                        # Quatre plaques de points de force du héros.
	("Force", 7, "W_Sword001"),
	("Défense", 5, "A_Armour01"),
	("Armure", 1, "C_Elm01"),
	("Esprit", 5, "S_Fire01"),
)
PLAQUES_LYSA = (                                                         # Quatre plaques de points de force de Lysa.
	("Force", 4, "W_Sword001"),
	("Défense", 4, "A_Armour01"),
	("Armure", 1, "C_Elm01"),
	("Esprit", 8, "S_Fire01"),
)
ICONES = (                                                               # Icônes d'objets copiées depuis assets/.
	"C_Elm01", "A_Clothing01", "A_Clothing02", "A_Shoes01",
	"W_Sword001", "Ac_Ring01", "A_Armour01", "Ac_Necklace03",
	"S_Fire01", "W_Bow01",
)


# Assemble les calques LPC d'un personnage et découpe sa pose de face (rangée 2, 64 x 64).
def _sprite_face(motif_calques: str) -> Image.Image:
	calques = sorted(glob.glob(str(f.LPC / motif_calques)))              # Liste triée des calques PNG du personnage.
	planche = Image.open(calques[0]).convert("RGBA")                     # Premier calque (ombre ou corps).
	for chemin in calques[1:]:                                           # Superpose chaque calque suivant dans l'ordre.
		planche.alpha_composite(Image.open(chemin).convert("RGBA"))
	return planche.crop((0, 128, 64, 192))                               # Vignette de face (3e rangée : y = 128 à 192).


# Prépare toutes les vraies images du jeu depuis assets/ dans f.IMAGES / 'menus_1612'.
def images() -> None:
	DOSSIER.mkdir(parents=True, exist_ok=True)                           # Crée le dossier images/menus_1612 si besoin.
	heros = _sprite_face("personnages/hero1/standard/idle/*.png")        # Portrait du héros de face (64 x 64).
	lysa = _sprite_face("personnages/pnj/lysa/standard/walk/*.png")      # Portrait de Lysa de face (64 x 64).
	heros.resize((256, 256), Image.NEAREST).save(DOSSIER / "heros_face.png")   # Héros agrandi net en pixel art.
	lysa.resize((256, 256), Image.NEAREST).save(DOSSIER / "lysa_face.png")     # Lysa agrandie nette en pixel art.
	fond = f._fond_prairie_propre()                                      # Fond prairie du jeu fabriqué depuis assets/.
	fond.convert("RGB").resize((1280, 720), Image.NEAREST).save(DOSSIER / "fond_menu.png")   # Fond 16/9 net derrière le menu.
	for nom in ICONES:                                                   # Copie chaque icône d'objet depuis assets/.
		Image.open(f.ICONES_JEU / f"{nom}.png").convert("RGBA").save(DOSSIER / f"{nom}.png")


# Renvoie une balise <img> pixelisée vers une image du dossier menus_1612.
def _img(nom: str, taille: int, classe: str = "") -> str:
	cls = f' class="{classe}"' if classe else ""                         # Classe CSS optionnelle préfixée .menus16-.
	return (f'<img{cls} src="images/menus_1612/{nom}.png" alt="" '
	        f'width="{taille}" height="{taille}" style="image-rendering:pixelated">')


# Styles CSS préfixés .menus16- pour garder une mise en page nette et sans débordement.
STYLES = f"""<style>
.menus16-jeu{{font-family:{POLICE};color:{CLAIR}}}
.menus16-jeu *{{min-width:0;box-sizing:border-box}}
.menus16-onglets{{position:absolute;left:0;right:0;top:0;height:42px;display:flex;justify-content:center;gap:6px;align-items:flex-end;padding:0 10px}}
.menus16-onglet{{padding:6px 20px;border-radius:8px 8px 0 0;font-size:17px;border:2px solid #6b5a33;border-bottom:0;background:#1a1418;color:#b8ab8c;white-space:nowrap}}
.menus16-onglet-actif{{border-color:{OR};background:{NOIR};color:{OR2};font-weight:700;padding-top:8px}}
.menus16-panneau{{position:absolute;left:10px;right:10px;top:40px;bottom:10px;background:{NOIR};border:3px solid {OR};border-radius:8px;padding:14px 16px;overflow:hidden}}
.menus16-col-3a{{display:grid;grid-template-columns:210px 1fr 240px;gap:14px;height:100%}}
.menus16-col-3b{{display:grid;grid-template-columns:350px 1fr 240px;gap:14px;height:100%}}
.menus16-col-eq{{display:grid;grid-template-columns:220px 1fr 232px;gap:14px;height:100%}}
.menus16-cartes{{display:grid;grid-template-columns:repeat(3,1fr);gap:14px;height:100%}}
.menus16-bloc{{background:{CASE};border:2px solid {BORD};border-radius:8px;padding:12px}}
.menus16-fiche{{background:{CASE};border:2px solid {OR2};border-radius:8px;padding:12px;display:flex;flex-direction:column;justify-content:space-between}}
.menus16-case{{width:56px;height:56px;position:relative;background:{CASE};border:2px solid {BORD};border-radius:6px;display:flex;align-items:center;justify-content:center;padding:3px;flex:none}}
.menus16-colonne{{display:flex;flex-direction:column;gap:8px}}
.menus16-colonne .menus16-case{{flex:1;width:72px;height:auto}}
.menus16-mini-vide{{font-size:9px}}
.menus16-case-active{{border-color:{OR2};box-shadow:0 0 8px rgba(242,204,115,.3)}}
.menus16-case-mini{{width:44px;height:44px;position:relative;background:#15111d;border:2px solid {BORD};border-radius:5px;display:flex;align-items:center;justify-content:center;padding:2px}}
.menus16-vide{{font-size:11px;line-height:1.1;color:{PALE};text-align:center;overflow-wrap:normal}}
.menus16-perso-cadre{{flex:1;background:{CASE};border:2px solid {BORD};border-radius:8px;display:flex;align-items:center;justify-content:center;overflow:hidden;min-height:220px}}
.menus16-plaques{{display:grid;grid-template-columns:repeat(4,1fr);gap:8px}}
.menus16-plaque{{background:{CASE};border:2px solid {BORD};border-radius:6px;text-align:center;padding:6px 4px;height:82px;display:flex;flex-direction:column;align-items:center;justify-content:center}}
.menus16-plaque-2x2{{display:grid;grid-template-columns:repeat(2,1fr);gap:10px}}
.menus16-barre{{height:10px;background:#2a1c22;border:1px solid #000;border-radius:4px;overflow:hidden}}
.menus16-barre-val{{height:100%;background:{OR}}}
.menus16-bouton{{display:block;width:100%;text-align:center;padding:8px 10px;border-radius:6px;background:linear-gradient(#c9a84c,#9b7828);color:#140f08;font-weight:800;font-size:14px;border:2px solid {OR2}}}
.menus16-membre{{display:flex;align-items:center;gap:10px;padding:8px 10px;border-radius:7px;background:#161120;border:2px solid {BORD}}}
.menus16-membre-actif{{background:#251d33;border-color:{OR2};box-shadow:0 0 10px rgba(242,204,115,.2)}}
.menus16-membre-vide{{background:#14101a;border:2px dashed #3a3147;color:{PALE};justify-content:center;height:66px;font-size:14px}}
.menus16-carte{{background:{CASE};border:2px solid {BORD};border-radius:8px;padding:12px;display:flex;flex-direction:column;justify-content:space-between;position:relative}}
.menus16-carte-active{{background:#241c32;border-color:{OR2};box-shadow:0 0 14px rgba(242,204,115,.25)}}
.menus16-carte-vide{{background:#14101a;border:2px dashed #3a3147;border-radius:8px;display:flex;align-items:center;justify-content:center;color:{PALE};font-size:16px}}
.menus16-chef{{display:inline-flex;align-items:center;gap:4px;padding:2px 8px;border-radius:5px;background:{OR2};color:#16100a;font-weight:800;font-size:12px;white-space:nowrap}}
</style>"""


# Enveloppe l'écran du jeu avec le fond prairie, la bande d'onglets en haut et le panneau doré.
def _cadre_menu(onglet_actif: str, contenu: str) -> str:
	onglets = ""                                                         # Chaîne HTML des quatre onglets demandés.
	for nom in ("Sac", "Héros", "Équipe", "Journal"):                    # Ordre exact des onglets en haut du grand menu.
		cls = "menus16-onglet menus16-onglet-actif" if nom == onglet_actif else "menus16-onglet"
		onglets += f'<div class="{cls}">{nom}</div>'
	bande = f'<div class="menus16-onglets">{onglets}</div>'              # Bande supérieure centrée sur le panneau.
	panneau = f'<div class="menus16-panneau">{contenu}</div>'            # Grand panneau sombre à bord doré (format 16/9).
	ecran = f.ecran_photo("menus_1612/fond_menu.png", bande + panneau, voile=0.52)
	return STYLES + ecran.replace('<div class="jeu">', '<div class="jeu menus16-jeu">')


# Dessine une case d'équipement (icône de l'objet porté ou nom de l'emplacement en pâle).
def _case_equipement(nom: str, icone: str, active: bool = False, mini: bool = False) -> str:
	base = "menus16-case-mini" if mini else "menus16-case"               # Taille normale (56 px) ou petite case (44 px).
	cls = f"{base} menus16-case-active" if active else base              # Bord doré vif sur l'emplacement sélectionné.
	taille = 30 if mini else 50                                          # Taille de l'icône pixel art dans la case.
	dedans = _img(icone, taille) if icone else f'<span class="menus16-vide{" menus16-mini-vide" if mini else ""}">{nom}</span>'
	return f'<div class="{cls}">{dedans}</div>'


# Dessine le personnage entouré de ses 4 emplacements à gauche et 4 emplacements à droite.
def _bloc_equipement(portrait: str, droite: tuple, cible: str, largeur_perso: int = 190) -> str:
	col_g = '<div class="menus16-colonne">' + "".join(
		_case_equipement(n, i, n == cible) for n, i in EMPLACEMENTS_GAUCHE
	) + "</div>"
	col_d = '<div class="menus16-colonne">' + "".join(
		_case_equipement(n, i, n == cible) for n, i in droite
	) + "</div>"
	perso = (f'<div class="menus16-perso-cadre">'
	         f'<img src="images/menus_1612/{portrait}.png" alt="" width="{largeur_perso}" height="{largeur_perso}" '
	         f'style="image-rendering:pixelated;flex:none"></div>')
	return f'<div style="display:flex;gap:8px;align-items:stretch;flex:1">{col_g}{perso}{col_d}</div>'


# Dessine une barre de progression (XP ou vie) avec son pourcentage.
def _barre(part: int, couleur: str = OR) -> str:
	return f'<div class="menus16-barre"><div class="menus16-barre-val" style="width:{part}%;background:{couleur}"></div></div>'


# Dessine les quatre plaques de points de force (modèle choisi dans sac_force).
def _plaques(donnees: tuple, grille_2x2: bool = False) -> str:
	cls = "menus16-plaque-2x2" if grille_2x2 else "menus16-plaques"      # En ligne de 4 ou en grille 2 x 2.
	cartes = "".join(
		f'<div class="menus16-plaque">{_img(ic, 28)}'
		f'<div style="font-size:21px;font-weight:800;line-height:1.15;color:{CLAIR}">{val}</div>'
		f'<div style="font-size:12px;color:#b8ab8c">{nom}</div></div>'
		for nom, val, ic in donnees
	)
	return f'<div class="{cls}">{cartes}</div>'


# Dessine la fiche fixe de l'objet choisi à droite (rien ne bouge quand on change d'objet).
def _fiche_objet(icone: str, nom: str, emplacement: str, desc: str, bonus: str, touches: str) -> str:
	entete = (f'<div style="display:flex;gap:10px;align-items:center">{_img(icone, 46)}'
	          f'<div><b style="font-size:18px;color:#fff">{nom}</b>'
	          f'<div style="font-size:13px;color:{OR2}">{emplacement}</div></div></div>')
	corps = (f'<div>{entete}<p style="margin:12px 0;font-size:15px;line-height:1.4;color:#d8d2c4">{desc}</p>'
	         f'<div style="background:#14101c;border:1px solid {BORD};border-radius:6px;padding:8px 10px;font-size:15px">'
	         f'<div style="color:{OR2};font-weight:700;margin-bottom:3px">Bonus</div>'
	         f'<b style="color:{VERT}">{bonus}</b></div></div>')
	pied = f'<div style="font-size:14px;color:{OR2};line-height:1.5;border-top:1px solid {BORD};padding-top:8px">{touches}</div>'
	return f'<div class="menus16-fiche">{corps}{pied}</div>'


# Onglet Héros · Proposition A : héros au milieu, 4 emplacements de chaque côté, 4 plaques dessous, fiche à droite.
def _heros_a() -> str:
	gauche = (f'<div class="menus16-bloc" style="display:flex;flex-direction:column;justify-content:space-between">'
	          f'<div><div style="font-size:22px;font-weight:800;color:{OR2}">Héros</div>'
	          f'<div style="font-size:15px;margin:2px 0 8px">Niveau <b>1</b> · XP <b>12 / 20</b></div>'
	          + _barre(60) +
	          f'<div style="margin-top:14px;font-size:15px;line-height:1.7">'
	          f'<div style="display:flex;justify-content:space-between"><span>Vie</span><b>60 / 60</b></div>'
	          + _barre(100, "#d64545") +
	          f'<div style="display:flex;justify-content:space-between;margin-top:8px"><span>PM</span><b>10 / 10</b></div>'
	          + _barre(100, "#4682dc") +
	          f'</div></div>'
	          f'<div style="font-size:13px;color:{PALE};border-top:1px solid {BORD};padding-top:8px">'
	          f'ZQSD : emplacement<br>Échap : fermer</div></div>')
	milieu = (f'<div style="display:flex;flex-direction:column;gap:10px">'
	          + _bloc_equipement("heros_face", EMPLACEMENTS_DROITE_HEROS, "Arme", 300)
	          + _plaques(PLAQUES_HEROS) +
	          f'</div>')
	droite = _fiche_objet("W_Sword001", "Épée en bois", "Emplacement : Arme",
	                      "Une lame d'entraînement légère, idéale pour débuter.",
	                      "Force +3", "E : retirer dans le sac<br>Tab : onglet suivant")
	return _cadre_menu("Héros", f'<div class="menus16-col-3a">{gauche}{milieu}{droite}</div>')


# Onglet Héros · Proposition B : héros et ses 8 emplacements à gauche, niveau et plaques au milieu, fiche à droite.
def _heros_b() -> str:
	gauche = (f'<div style="display:flex;flex-direction:column;gap:10px">'
	          + _bloc_equipement("heros_face", EMPLACEMENTS_DROITE_HEROS, "Arme", 230) +
	          f'<div class="menus16-bloc" style="padding:10px 12px;font-size:14px;color:{PALE}">'
	          f'ZQSD : choisir un emplacement · E : équiper / retirer</div></div>')
	milieu = (f'<div class="menus16-bloc" style="display:flex;flex-direction:column;justify-content:space-between">'
	          f'<div><div style="display:flex;justify-content:space-between;align-items:center">'
	          f'<b style="font-size:22px;color:{OR2}">Héros</b><span style="font-size:16px;font-weight:700">Niveau 1</span></div>'
	          f'<div style="font-size:14px;margin:4px 0 6px;color:#cfc6b2">XP <b>12 / 20</b></div>'
	          + _barre(60) +
	          f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px;font-size:15px">'
	          f'<div>Vie <b>60 / 60</b>{_barre(100, "#d64545")}</div>'
	          f'<div>PM <b>10 / 10</b>{_barre(100, "#4682dc")}</div></div></div>'
	          + _plaques(PLAQUES_HEROS, grille_2x2=True) +
	          f'</div>')
	droite = _fiche_objet("W_Sword001", "Épée en bois", "Emplacement : Arme",
	                      "Une lame d'entraînement légère, idéale pour débuter.",
	                      "Force +3", "E : retirer dans le sac<br>Tab : onglet suivant")
	return _cadre_menu("Héros", f'<div class="menus16-col-3b">{gauche}{milieu}{droite}</div>')


# Onglet Équipe · Proposition A : liste des personnages à gauche, vue Héros au milieu, fiche objet à droite.
def _equipe_a() -> str:
	heros_ligne = (f'<div class="menus16-membre">'
	               f'<div style="width:46px;height:46px;background:#100c18;border-radius:6px;display:flex;align-items:center;justify-content:center;overflow:hidden">'
	               f'{_img("heros_face", 52)}</div>'
	               f'<div style="flex:1"><div style="display:flex;justify-content:space-between;align-items:center">'
	               f'<b>Héros</b><span class="menus16-chef">★ Chef</span></div>'
	               f'<div style="font-size:13px;color:#cfc6b2">Nv 1 · Vie 60 / 60</div></div></div>')
	lysa_ligne = (f'<div class="menus16-membre menus16-membre-actif">'
	              f'<div style="width:46px;height:46px;background:#100c18;border-radius:6px;display:flex;align-items:center;justify-content:center;overflow:hidden">'
	              f'{_img("lysa_face", 52)}</div>'
	              f'<div style="flex:1"><div style="display:flex;justify-content:space-between;align-items:center">'
	              f'<b style="color:{OR2}">Lysa</b><span style="font-size:13px">Nv 1</span></div>'
	              f'<div style="font-size:13px;color:#cfc6b2">Vie 48 / 48</div></div></div>')
	vide_ligne = '<div class="menus16-membre menus16-membre-vide">Place libre</div>'
	gauche = (f'<div style="display:flex;flex-direction:column;justify-content:space-between">'
	          f'<div style="display:flex;flex-direction:column;gap:10px">'
	          f'<div style="font-size:15px;font-weight:700;color:{OR2}">Équipe (2 / 3)</div>'
	          f'{heros_ligne}{lysa_ligne}{vide_ligne}</div>'
	          f'<div class="menus16-bouton">Choisir comme chef</div></div>')
	milieu = (f'<div style="display:flex;flex-direction:column;gap:10px">'
	          + _bloc_equipement("lysa_face", EMPLACEMENTS_DROITE_LYSA, "Arme", 300)
	          + _plaques(PLAQUES_LYSA) +
	          f'</div>')
	droite = _fiche_objet("W_Bow01", "Arc simple", "Emplacement : Arme",
	                      "L'arc de Lysa : elle touche de loin.",
	                      "Force +3", "E : retirer dans le sac<br>Tab : onglet suivant")
	return _cadre_menu("Équipe", f'<div class="menus16-col-3a">{gauche}{milieu}{droite}</div>')


# Dessine une carte de personnage complète pour la proposition B de l'onglet Équipe.
def _carte_equipe(nom: str, portrait: str, nv: int, vie: str, pm: str, plaques: tuple, droite: tuple,
                  chef: bool = False, choisie: bool = False) -> str:
	cls = "menus16-carte menus16-carte-active" if choisie else "menus16-carte"
	badge = '<span class="menus16-chef">★ Chef</span>' if chef else '<span style="font-size:13px;color:#b8ab8c">Membre</span>'
	haut = (f'<div style="display:flex;gap:10px;align-items:center">'
	        f'<div style="width:68px;height:68px;background:#100c18;border:2px solid {OR2 if choisie else BORD};'
	        f'border-radius:8px;display:flex;align-items:center;justify-content:center;overflow:hidden;flex:none">'
	        f'{_img(portrait, 74)}</div>'
	        f'<div style="flex:1"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
	        f'<b style="font-size:20px;color:{OR2 if choisie else "#fff"}">{nom}</b>{badge}</div>'
	        f'<div style="font-size:14px;color:#cfc6b2;margin-bottom:4px">Niveau <b>{nv}</b> · Vie <b>{vie}</b></div>'
	        + _barre(100, "#d64545") +
	        f'<div style="font-size:13px;color:#9cc4ff;margin-top:4px">PM <b>{pm}</b></div></div></div>')
	stats = " · ".join(f'{n[:3]} <b>{v}</b>' for n, v, _ in plaques)     # Résumé court des 4 points de force.
	grille = ('<div style="display:grid;grid-template-columns:repeat(4,44px);gap:6px;justify-content:center">'
	          + "".join(_case_equipement(n, i, mini=True) for n, i in EMPLACEMENTS_GAUCHE + droite)
	          + "</div>")
	bas = ('<div class="menus16-bouton">Choisir comme chef</div>'
	       if not chef else f'<div style="text-align:center;font-size:14px;color:{OR2};font-weight:700;padding:8px 0">Chef actuel du groupe</div>')
	return (f'<div class="{cls}">{haut}'
	        f'<div style="text-align:center;font-size:13px;color:#cfc6b2;padding:6px 0;border-top:1px solid {BORD};border-bottom:1px solid {BORD}">{stats}</div>'
	        f'{grille}{bas}</div>')


# Onglet Équipe · Proposition B : personnages côte à côte en cartes, carte choisie éclairée, place vide grisée.
def _equipe_b() -> str:
	carte_heros = _carte_equipe("Héros", "heros_face", 1, "60 / 60", "10 / 10", PLAQUES_HEROS, EMPLACEMENTS_DROITE_HEROS, chef=True, choisie=False)
	carte_lysa = _carte_equipe("Lysa", "lysa_face", 1, "48 / 48", "22 / 22", PLAQUES_LYSA, EMPLACEMENTS_DROITE_LYSA, chef=False, choisie=True)
	carte_vide = '<div class="menus16-carte-vide">Place libre</div>'
	return _cadre_menu("Équipe", f'<div class="menus16-cartes">{carte_heros}{carte_lysa}{carte_vide}</div>')


# Renvoie les deux pages de maquettes (Héros et Équipe) pour le site des choix d'Issouf.
def pages() -> list:
	p = f.proposition
	return [
		{
			"id": "menu_heros",
			"nom": "Menu : le héros",
			"titre": "L'onglet Héros",
			"intro": "Deux propositions pour l'onglet Héros en trois colonnes, dans le style sombre et doré du sac, avec la bande d'onglets en haut. Les icônes des quatre points de force ne sont pas les bonnes : elles se choisissent sur la page « Sac : les icônes retouchées ».",
			"choisir": [
				p("A", "Héros au milieu, fiche à droite",
				  "Le héros en grand au milieu avec 4 emplacements à gauche et 4 à droite, les quatre plaques de points de force dessous, la fiche de l'objet choisi toujours à droite, et le niveau à gauche.",
				  _heros_a()),
				p("B", "Héros à gauche, points de force au milieu",
				  "Le héros à gauche avec ses 8 emplacements autour, ses points de force et son niveau au milieu, et la fiche de l'objet choisi toujours à droite.",
				  _heros_b()),
			],
		},
		{
			"id": "menu_equipe",
			"nom": "Menu : l'équipe",
			"titre": "L'onglet Équipe",
			"intro": "Deux propositions pour l'onglet Équipe (Héros, Lysa et une place vide), avec une étoile pour le chef et le bouton « Choisir comme chef ». Idée de Claude : avec la A, l'onglet Héros ne sert plus à rien, car le héros est déjà dans la liste. On pourrait garder un seul onglet « Équipe ». Dis-moi oui ou non dans ta remarque.",
			"choisir": [
				p("A", "Liste à gauche et vue du héros",
				  "La liste des personnages à gauche (Héros, Lysa, une place vide grisée), la même vue que l'onglet Héros au milieu pour celui qui est choisi, et la fiche de l'objet à droite.",
				  _equipe_a()),
				p("B", "Cartes côte à côte",
				  "Les personnages côte à côte en cartes (image, niveau, vie, équipement en petites cases). La carte choisie est éclairée, l'étoile montre le chef, et le bouton « Choisir comme chef » est visible.",
				  _equipe_b()),
			],
		},
	]
