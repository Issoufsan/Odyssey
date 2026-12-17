# choix_objets_ch1_1712.py : maquettes du 17/12 pour « Armes et objets du chapitre 1 » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "objets_ch1"                                       # Dossier cible des icônes et du fond copiés pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture du jeu utilisée comme fond.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur le jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).
ROUGE = "#e05a5a"                                                            # Rouge quand un prix dépasse les pièces du joueur.

COULEURS_RARETE = {                                                          # Couleurs des 4 raretés du Chapitre 1.
	"Commune": "#9a948c",                                                    # Gris doux pour les objets communs.
	"Atypique": "#9ee88c",                                                   # Vert clair pour les objets atypiques.
	"Rare": "#5299f2",                                                       # Bleu vif pour les objets rares.
	"Épique": "#b06ce8",                                                     # Violet pour les objets épiques.
	"Clé": "#f2cc73",                                                        # Or pour les objets clés de l'histoire.
	"Matériau": "#c7a87b",                                                   # Bronze clair pour les matériaux de forge.
}

CATALOGUE = (                                                                # Les 60 objets du Chapitre 1 rangés par catégorie.
	("Armes — Héros (7)", (
		("Épée en bois d'entraînement", "W_Epee_Bois", "0 pièce", "Commune", "Prologue (maison d'Aldren)", "Lame en chêne polie qui sent l'huile de lin.", False),
		("Lame de milice émoussée", "W_Sword001", "45 pièces", "Commune", "Boutique de Valcreux / Crypte", "Épée de fer simple des recrues du Val d'Aube.", True),
		("Dague de Fenouil", "W_Dagger001", "75 pièces", "Atypique", "Vendue par Fenouil (Vieille Route)", "Dague courte et nerveuse pour frapper vite.", True),
		("Hachette des Terres Basses", "W_Axe001", "Trouvée", "Atypique", "Coffre caché (Crypte des Racines)", "Hache lourde utile pour fendre caisses et tonneaux.", True),
		("Kaze, la lame du vent", "W_Sword015", "180 pièces", "Rare", "Forgée chez Ulric (Hautegarde)", "Lame fine et courbée qui donne de l'Agilité.", True),
		("Brise-Roche, lance de Pierrelune", "W_Spear005", "Butin", "Rare", "Boss de la Mine Chantante (Acte II)", "Lance bleu pâle redoutable contre la Terre.", True),
		("Épée d'Aldren", "W_Sword005", "Quête", "Épique", "Quête d'Aldren (Valcreux, Acte IV)", "Vieille épée reforgée et enchantée de Feu par Brunn.", True),
	)),
	("Armes — Lysa (4)", (
		("Arc court de cuir usé", "W_Bow01", "Départ", "Commune", "Équipement de départ de Lysa", "Arc souple et silencieux sous la pluie.", True),
		("Arc de brume des canaux", "W_Bow04", "Butin", "Atypique", "Reine des Rats (Puits aux Rats)", "Arc en bois pâle dont les pointes brillent.", True),
		("Tsukikage, arc d'ombre lunaire", "W_Bow08", "210 pièces", "Rare", "Boutique secrète de la Mèche", "Arc noir mat discret pour les tirs à distance.", True),
		("Arc du Faucon d'Aube", "W_Bow12", "Butin", "Épique", "Armurerie du camp de Gorn (Acte III)", "Arc militaire de Foudre qui peut sonner l'ennemi.", True),
	)),
	("Armes — Jin (4)", (
		("Bandages de cuir du routard", "W_Fist001", "Départ", "Commune", "Équipement de départ de Jin", "Bandes de cuir serrées autour des phalanges.", True),
		("Gantelets de fer de Hautegarde", "W_Fist002", "95 pièces", "Atypique", "Forge d'Ulric (Hautegarde)", "Poings renforcés d'acier pour briser une garde.", True),
		("Homura, les poings de braise", "W_Fist004", "190 pièces", "Rare", "Forge de Pierrelune (avec minerai)", "Gantelets chauds cerclés de cuivre, élément Feu.", True),
		("Tetsuken, les poings de granit", "W_Fist005", "Trouvée", "Épique", "Coffre caché (Carrière de Pierrelune)", "Énormes gantelets de roche polie très stables.", True),
	)),
	("Armes — Sept (3)", (
		("Branche luminescente de Crypte", "W_Staff01", "Départ", "Commune", "Équipement de départ de Sept", "Tige souple dont les feuilles sentent les Brèches.", True),
		("Konoha, le bâton de sève", "W_Staff03", "Quête", "Atypique", "Offert par Bertille au Relais", "Bâton sculpté qui renforce les soins de Sept.", True),
		("Hikari, la baguette de rosée", "W_Staff06", "Trouvée", "Rare", "Autel de la Mine Chantante", "Bâton fin orné d'un cristal blanc de Lumière.", True),
	)),
	("Armures et Accessoires (10)", (
		("Veste de Valcreux", "A_Clothing01", "Départ", "Commune", "Tenue de départ du héros", "Veste en toile épaisse, défense légère.", True),
		("Cuirasse de cuir du novice", "A_Armour01", "80 pièces", "Atypique", "Boutique d'Ulric (Hautegarde)", "Armure souple frappée du blason de la Guilde.", True),
		("Cotte de mailles des carriers", "A_Armour02", "220 pièces", "Rare", "Boutique de Pierrelune (Acte II)", "Cotte lourde de mineur à défense élevée.", True),
		("Manteau de l'Arpenteur aguerri", "A_Armor04", "Récompense", "Épique", "Promotion Rang D (Hautegarde)", "Manteau renforcé : Défense et PV max.", True),
		("Cape de fourrure blanche", "A_Clothing02", "Quête", "Épique", "Quête Le loup blanc (si tuée)", "Cape épaisse qui protège du froid.", True),
		("Amulette de laine", "Ac_Necklace01", "Quête", "Atypique", "Quête Les moutons qui comptent", "Talisman doux donnant un peu d'Endurance.", True),
		("Bouclier de Mathurin", "E_Metal03", "Quête", "Rare", "Quête La lettre jamais envoyée", "Vieux bouclier cabossé qui renforce la parade.", True),
		("Bandeau de course de Jin", "C_Hat01", "Cadeau", "Atypique", "Offert par Jin à Hautegarde", "Foulard rouge vif qui augmente la Vitesse.", True),
		("Bague de cuivre de Bertille", "Ac_Ring01", "Cadeau", "Atypique", "Aide au Relais du Vieux Pont", "Anneau porte-bonheur qui rend 1 PV hors combat.", True),
		("Charme d'éther pur", "Ac_Necklace03", "Trouvé", "Rare", "Brèche de la Carrière (Acte II)", "Pierre bleue translucide : +4 PM max.", True),
	)),
	("Objets clés de l'histoire (10)", (
		("Herbes et fleurs médicinales", "I_Leaf", "Quête", "Clé", "Forêt calme de Valcreux", "Remèdes cueillis à l'aube pour Maître Aldren.", True),
		("Bourse de Bertille", "I_Chest01", "Quête", "Clé", "Relais du Vieux Pont (Acte I)", "Récupérée sur Jin, scelle votre amitié.", True),
		("Médaillon de Rang E", "Ac_Medal01", "Histoire", "Clé", "Guilde des Arpenteurs (Garance)", "Ouvre l'accès aux contrats d'Arpenteur.", True),
		("Carte en parchemin du Val", "I_Map", "Histoire", "Clé", "Guilde des Arpenteurs (Garance)", "Carte qui révèle les lieux déjà visités.", True),
		("Message clandestin de la Mèche", "I_Scroll", "Quête", "Clé", "Bas quartier de Hautegarde", "Pli codé à porter jusqu'au Relais sans fouille.", True),
		("Carreaux et armures suspects", "A_Armour03", "Histoire", "Clé", "Route de Pierrelune (Acte II)", "Preuve du matériel neuf livré aux brigands.", True),
		("Documents des intermédiaires", "I_Book", "Histoire", "Clé", "Camp de Gorn (Acte III)", "Lettres codées sur le réseau qui finance Gorn.", True),
		("Lettre d'urgence d'Aldren", "I_Scroll02", "Histoire", "Clé", "Guilde (Promotion Rang D)", "Avertit des fouilles de l'Église à Valcreux.", True),
		("Épée Scellée", "W_Sword020", "Histoire", "Clé", "Derniers mots d'Aldren (Acte IV)", "Lame supérieure au Légendaire, encore scellée.", True),
		("Relique Légendaire scellée", "Ac_Medal04", "Butin", "Clé", "Général de la Brèche Rouge", "Gagnée si le joueur choisit de poursuivre.", True),
	)),
	("Consommables (12)", (
		("Pain chaud de Mère Odile", "I_C_Bread", "10 pièces", "Commune", "Boulangerie de Valcreux", "Rend 20 PV. Sent si bon qu'il calme les gobelins.", True),
		("Soupe de Bertille", "I_C_Carrot", "25 pièces", "Commune", "Relais du Vieux Pont", "Rend 45 PV et restaure l'endurance.", True),
		("Potion de soin d'Anselme", "P_Red01", "30 pièces", "Commune", "Chapelle de Valcreux / Boutiques", "Rend 35 PV en combat. Remède amer aux herbes.", True),
		("Eau de source de Pierrelune", "I_Water", "35 pièces", "Atypique", "Boutique de Pierrelune / Coffres", "Rend 8 PM. Eau fraîche puisée sous la roche.", True),
		("Infusion de feuilles", "P_Green01", "Camp", "Atypique", "Préparée par Sept au camp", "Rend 12 PM. Brille doucement dans le noir.", True),
		("Ragoût ultra-épicé de Jin", "I_C_RedPepper", "40 pièces", "Atypique", "Offert par Jin / Auberge", "Rend 30 PV et booste l'attaque pendant 2 tours.", True),
		("Ration sèche d'éclaireur", "I_C_Meat", "20 pièces", "Commune", "Donnée par Lysa / Guilde", "Rend 25 PV et remplit la jauge d'endurance.", True),
		("Tarte aux pommes d'automne", "I_C_Pie", "65 pièces", "Rare", "Valcreux / Hautegarde", "Rend 50 PV à tout le groupe d'un coup.", True),
		("Antidote des marais", "I_Antidote", "25 pièces", "Commune", "Hautegarde / Fenouil", "Soigne le poison et le venin des canaux.", True),
		("Fiole de courage liquide", "P_Orange01", "45 pièces", "Atypique", "Boutique de Hautegarde", "Augmente la Défense pendant 3 tours.", True),
		("Fausse dent de dragon", "I_Fang", "15 pièces", "Commune", "Vendue par Fenouil", "Sucre durci : rend 15 PV et 4 PM.", True),
		("Graine d'endurance dorée", "I_C_Nut", "Coffre", "Épique", "Coffre secret très caché", "Augmente définitivement la jauge d'endurance.", True),
	)),
	("Matériaux et Minerais (10)", (
		("Bois de chêne de Valcreux", "E_Wood01", "Récolte", "Matériau", "Forêt de Valcreux", "Sert aux manches d'armes, arcs et forge.", True),
		("Pierre brute de Pierrelune", "I_Rock01", "Récolte", "Matériau", "Carrière de Pierrelune", "Renforce les lames lourdes et la forge.", True),
		("Minerai de fer du Val", "I_Rock03", "Récolte", "Matériau", "Crypte, collines, Mine Chantante", "Base chez Ulric et Brunn pour améliorer.", True),
		("Cuir de charognard", "I_WolfFur", "Butin", "Matériau", "Charognards et loups", "Sert aux armures souples et gantelets.", True),
		("Poudre de cristal chantant", "I_Crystal01", "Récolte", "Matériau", "Veines de la Mine Chantante", "Sert à enchanter une arme chez Ulric.", True),
		("Charbon ardent", "I_Coal", "Butin", "Matériau", "Gobelins pyromanes / Camp de Gorn", "Sert aux enchantements de type Feu.", True),
		("Goutte de rosée figée", "I_Sapphire", "Récolte", "Matériau", "Relais du Vieux Pont (pluie)", "Sert aux enchantements Eau et potions de PM.", True),
		("Racine luminescente", "I_C_Mushroom", "Récolte", "Matériau", "Crypte des Racines, forêts", "Sert aux enchantements Plante ou Lumière.", True),
		("Écaille d'ombre des canaux", "I_SolidShell", "Butin", "Matériau", "Puits aux Rats (Acte I)", "Sert aux enchantements de type Ombre.", True),
		("Gemme brute du Val d'Aube", "I_Amethist", "Butin", "Matériau", "Coffres rares, boss, Guilde", "Sert aux améliorations Rare et Épique.", True),
	)),
)

ARTICLES_BOUTIQUE = (                                                        # Exemples affichés dans la boutique (joueur a 85 pièces).
	("Pain chaud de Mère Odile", "I_C_Bread", 10, "Commune", "Rend 20 PV", "Boulangerie de Valcreux"),
	("Potion de soin d'Anselme", "P_Red01", 30, "Commune", "Rend 35 PV en combat", "Chapelle / Boutiques"),
	("Lame de milice émoussée", "W_Sword001", 45, "Commune", "Force +3 · Neutre", "Boutique de Valcreux"),
	("Cuirasse de cuir du novice", "A_Armour01", 80, "Atypique", "Défense +4 · Guilde", "Boutique d'Ulric"),
	("Kaze, la lame du vent", "W_Sword015", 180, "Rare", "Force +6 · Agilité +2", "Forgée chez Ulric"),
	("Cotte de mailles des carriers", "A_Armour02", 220, "Rare", "Défense +7 · Mine", "Boutique de Pierrelune"),
)


# Copie les icônes utilisées et le fond du jeu dans images/objets_ch1/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture du jeu existe dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond du jeu vers le site des choix.
	icones = {"I_GoldCoin"}                                                  # Ajoute toujours l'icône de pièce dorée.
	for _, objets in CATALOGUE:                                              # Parcourt chaque catégorie du catalogue.
		for _, ic, *_ in objets:                                             # Récupère le nom d'icône de chaque objet.
			icones.add(ic)                                                   # Ajoute l'icône à la liste à copier.
	for nom in sorted(icones):                                               # Copie chaque icône une seule fois depuis rpg/.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que le fichier existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers images/objets_ch1/.


# Renvoie une balise image pixelisée vers une icône copiée dans images/objets_ch1/.
def _icone(nom: str, taille: int = 32) -> str:
	return (                                                                 # Image sans flou de mise à l'échelle.
		f'<img src="images/objets_ch1/{nom}.png" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le prix accompagné de la petite pièce dorée, en rouge si trop cher.
def _prix_piece(prix: int, bourse: int = 85, taille_txt: int = 14) -> str:
	trop_cher = prix > bourse                                                # Compare le prix aux pièces du joueur.
	coul = ROUGE if trop_cher else OR                                        # Rouge si trop cher, or sinon.
	return (                                                                 # Aligne la pièce dorée et le montant.
		f'<span style="display:inline-flex;align-items:center;gap:4px;'
		f'font-size:{taille_txt}px;font-weight:700;color:{coul}">'
		f'{_icone("I_GoldCoin", 16)}{prix}</span>'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/objets_ch1/fond_jeu.png" alt="Décor du jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière la fenêtre.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine l'en-tête commun de la boutique façon Minecraft (titre + bourse du joueur).
def _entete_boutique(sous_titre: str) -> str:
	return (                                                                 # Bandeau haut avec titre doré et bourse en pièces.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<div><b style="font-size:17px;color:{OR}">Boutique du Val d\'Aube</b> '
		f'<span style="font-size:12px;color:{TEXTE_PALE}">· {sous_titre}</span></div>'
		f'<div style="display:flex;align-items:center;gap:6px;padding:4px 10px;'
		f'background:{CASE};border:1px solid {BORD_OR};border-radius:6px;font-size:14px;color:{OR}">'
		f'{_icone("I_GoldCoin", 18)}<b>85 pièces</b></div></div>'
	)


# Dessine la barre du bas façon Minecraft (raccourcis et rappel rouge si trop cher).
def _pied_boutique(aide: str) -> str:
	return (                                                                 # Bandeau bas discret avec les touches du jeu.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'font-size:12px;color:{TEXTE_PALE};padding-top:6px;border-top:1px solid {BORD}">'
		f'<span>{aide}</span>'
		f'<span style="color:{ROUGE}">Prix rouge = pas assez de pièces</span></div>'
	)


# Dessine la proposition A : boutique en grille de cartes (style Minecraft).
def _maquette_a() -> str:
	cartes = []                                                              # Construit les 6 cartes d'exemple en grille 3 x 2.
	for i, (nom, ic, prix, rar, effet, lieu) in enumerate(ARTICLES_BOUTIQUE):   # Parcourt les 6 articles d'exemple.
		actif = i == 2                                                       # Sélectionne la Lame de milice pour l'exemple.
		c_rar = COULEURS_RARETE[rar]                                         # Couleur de la rareté de l'objet.
		bg = CASE_VIVE if actif else CASE                                    # Fond plus vif sur la carte active.
		bd = OR if actif else c_rar                                          # Bord doré si actif, sinon couleur de rareté.
		cartes.append(                                                       # Carte compacte : icône, nom, effet, prix en pièce.
			f'<div style="background:{bg};border:2px solid {bd};border-radius:6px;padding:9px 10px;'
			f'display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
			f'<div style="display:flex;align-items:center;gap:8px">'
			f'<div style="width:40px;height:40px;background:{NOIR};border:1px solid {c_rar};border-radius:5px;'
			f'display:flex;align-items:center;justify-content:center">{_icone(ic, 30)}</div>'
			f'<div style="min-width:0"><div style="font-size:13px;font-weight:700;color:{TEXTE};line-height:1.2">{nom}</div>'
			f'<div style="font-size:11px;color:{c_rar}">{rar}</div></div></div>'
			f'<div style="font-size:12px;color:{TEXTE_PALE}">{effet}</div>'
			f'<div style="display:flex;justify-content:space-between;align-items:center">'
			f'<span style="font-size:11px;color:{TEXTE_PALE}">{lieu}</span>'
			f'{_prix_piece(prix)}</div></div>'
		)
	fenetre = (                                                              # Fenêtre centrée aux couleurs StyleMenu.
		f'<div style="position:absolute;left:42px;right:42px;top:28px;bottom:28px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete_boutique("A : En cartes (grille)")}'
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px;flex:1">{"".join(cartes)}</div>'
		f'{_pied_boutique("Flèches : choisir · E : acheter · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène A complète.


# Dessine la proposition B : liste en lignes à gauche et fiche détaillée à droite.
def _maquette_b() -> str:
	lignes = []                                                              # Construit les 6 lignes de la colonne gauche.
	for i, (nom, ic, prix, rar, _, _) in enumerate(ARTICLES_BOUTIQUE):       # Parcourt les 6 articles d'exemple.
		actif = i == 4                                                       # Sélectionne « Kaze » (trop cher : prix rouge).
		c_rar = COULEURS_RARETE[rar]                                         # Couleur de rareté de l'objet.
		lignes.append(                                                       # Ligne compacte avec icône, nom et prix à droite.
			f'<div style="display:flex;align-items:center;gap:8px;padding:6px 10px;border-radius:6px;'
			f'background:{CASE_VIVE if actif else CASE};border:1px solid {OR if actif else BORD}">'
			f'{_icone(ic, 26)}'
			f'<span style="font-size:13px;font-weight:{"700" if actif else "400"};'
			f'color:{OR if actif else TEXTE};flex:1">{nom}</span>'
			f'<span style="font-size:11px;color:{c_rar};margin-right:6px">{rar}</span>'
			f'{_prix_piece(prix, 85, 13)}</div>'
		)
	fiche = (                                                                # Fiche de droite pour l'objet sélectionné (Kaze).
		f'<div style="background:{CASE};border:2px solid #5299f2;border-radius:6px;padding:14px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:10px">'
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<div style="display:flex;align-items:center;gap:12px">'
		f'<div style="width:56px;height:56px;background:{NOIR};border:2px solid #5299f2;border-radius:6px;'
		f'display:flex;align-items:center;justify-content:center">{_icone("W_Sword015", 42)}</div>'
		f'<div><b style="font-size:16px;color:{TEXTE}">Kaze, la lame du vent</b>'
		f'<div style="font-size:12px;color:#5299f2">Rare · Épée · Héros</div></div></div>'
		f'<div style="font-size:13px;color:{VERT}">Force +6 · Agilité +2</div>'
		f'<div style="font-size:13px;color:{TEXTE_PALE};line-height:1.4">'
		f'Une lame fine et courbée qui fend l\'air sans un bruit.</div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE}">Où : Forgée chez Ulric (Hautegarde)</div></div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-top:8px;border-top:1px solid {BORD}">'
		f'{_prix_piece(180, 85, 16)}'
		f'<span style="padding:6px 12px;border-radius:5px;background:{NOIR};border:1px solid {ROUGE};'
		f'color:{ROUGE};font-size:12px;font-weight:700">Pas assez de pièces</span></div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée avec deux colonnes (liste + fiche).
		f'<div style="position:absolute;left:42px;right:42px;top:28px;bottom:28px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete_boutique("B : En lignes (liste + fiche)")}'
		f'<div style="display:grid;grid-template-columns:1.25fr 1fr;gap:12px;flex:1;min-height:0">'
		f'<div style="display:flex;flex-direction:column;gap:6px;justify-content:center">{"".join(lignes)}</div>'
		f'{fiche}</div>'
		f'{_pied_boutique("↑ ↓ : choisir · E : acheter · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène B complète.


# Dessine la proposition C : grande vignette vitrine avec barre de cases Minecraft en bas.
def _maquette_c() -> str:
	vitrine = (                                                              # Grande vignette centrée mettant l'objet en valeur.
		f'<div style="flex:1;display:flex;align-items:center;justify-content:center;gap:18px">'
		f'<div style="padding:10px 14px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'font-size:20px;color:{OR}">◀</div>'
		f'<div style="width:540px;background:{CASE};border:2px solid #9ee88c;border-radius:8px;padding:16px 20px;'
		f'display:grid;grid-template-columns:108px 1fr;gap:16px;align-items:center">'
		f'<div style="width:104px;height:104px;background:{NOIR};border:2px solid #9ee88c;border-radius:8px;'
		f'display:flex;align-items:center;justify-content:center">{_icone("A_Armour01", 76)}</div>'
		f'<div style="display:flex;flex-direction:column;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:18px;color:{TEXTE}">Cuirasse de cuir du novice</b>'
		f'<span style="font-size:12px;color:#9ee88c;font-weight:700">Atypique</span></div>'
		f'<div style="font-size:13px;color:{VERT}">Défense +4 · Armure du Héros</div>'
		f'<div style="font-size:13px;color:{TEXTE_PALE};line-height:1.4">'
		f'Une armure souple estampillée du blason de la Guilde des Arpenteurs.</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px">'
		f'{_prix_piece(80, 85, 16)}'
		f'<span style="padding:6px 14px;border-radius:5px;background:{CASE_VIVE};border:2px solid {OR};'
		f'color:{OR};font-size:13px;font-weight:700">Acheter (E)</span></div></div></div>'
		f'<div style="padding:10px 14px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'font-size:20px;color:{OR}">▶</div></div>'
	)
	cases = "".join(                                                         # Barre de cases façon Minecraft en bas de la vitrine.
		f'<div style="width:52px;height:52px;background:{CASE_VIVE if i == 3 else CASE};'
		f'border:2px solid {OR if i == 3 else BORD};border-radius:6px;display:flex;flex-direction:column;'
		f'align-items:center;justify-content:center;position:relative">'
		f'{_icone(ic, 28)}'
		f'<span style="font-size:10px;font-weight:700;color:{ROUGE if prix > 85 else OR}">{prix}</span></div>'
		for i, (_, ic, prix, _, _, _) in enumerate(ARTICLES_BOUTIQUE)
	)
	fenetre = (                                                              # Fenêtre centrée avec grande vignette + barre de cases.
		f'<div style="position:absolute;left:42px;right:42px;top:28px;bottom:28px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete_boutique("C : Grande vignette (vitrine)")}'
		f'{vitrine}'
		f'<div style="display:flex;justify-content:center;gap:8px">{cases}</div>'
		f'{_pied_boutique("◀ ▶ : objet suivant · E : acheter · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène C complète.


# Construit une carte du catalogue pour un objet proposé du Chapitre 1.
def _carte_catalogue(objet: tuple) -> str:
	nom, ic, prix, rar, lieu, desc, propose = objet                          # Dépaquette les champs de l'objet.
	c_rar = COULEURS_RARETE.get(rar, TEXTE_PALE)                             # Couleur associée à la rareté.
	badge = "proposé" if propose else "base bible"                           # Indique si l'objet vient des propositions.
	prix_txt = html.escape(prix)                                             # Protège le texte du prix.
	if "pièce" in prix:                                                      # Ajoute l'icône de pièce dorée si c'est un achat.
		prix_html = (                                                        # Affiche la pièce dorée devant le montant.
			f'<span style="display:inline-flex;align-items:center;gap:4px;color:{OR};font-weight:700">'
			f'{_icone("I_GoldCoin", 14)}{prix_txt}</span>'
		)
	else:                                                                    # Sinon affiche simplement la provenance ou le statut.
		prix_html = f'<span style="color:{TEXTE_PALE}">{prix_txt}</span>'   # Texte sobre pour butin, quête ou départ.
	return (                                                                 # Carte HTML claire pour que Issouf garde ou retire.
		f'<div style="background:{CASE};border:1px solid {c_rar};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<div style="width:42px;height:42px;background:{NOIR};border:1px solid {c_rar};border-radius:6px;'
		f'display:flex;align-items:center;justify-content:center">{_icone(ic, 32)}</div>'
		f'<div style="min-width:0;flex:1">'
		f'<div style="font-size:14px;font-weight:700;color:{TEXTE};line-height:1.25">{html.escape(nom)}</div>'
		f'<div style="font-size:12px;color:{c_rar}">{html.escape(rar)} · {badge}</div></div></div>'
		f'<div style="font-size:13px;color:{TEXTE_PALE};line-height:1.35">{html.escape(desc)}</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;'
		f'font-size:12px;padding-top:6px;border-top:1px solid {BORD}">'
		f'<span style="color:{TEXTE_PALE}">{html.escape(lieu)}</span>{prix_html}</div></div>'
	)


# Construit tout le catalogue rangé par catégorie pour que Issouf garde ou retire chaque objet.
def _catalogue_html(ouvert: bool = False) -> str:
	sections = []                                                            # Liste des blocs par catégorie.
	for titre_cat, objets in CATALOGUE:                                      # Parcourt chaque catégorie du Chapitre 1.
		cartes = "".join(_carte_catalogue(o) for o in objets)                # Construit toutes les cartes de la catégorie.
		sections.append(                                                     # Titre de catégorie suivi d'une grille souple.
			f'<h4 style="margin:14px 0 8px;font-size:15px;color:{OR}">{html.escape(titre_cat)}</h4>'
			f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:10px">'
			f'{cartes}</div>'
		)
	etat = " open" if ouvert else ""                                         # Ouvre d'office sur la proposition A.
	return (                                                                 # Bloc dépliable sous l'écran 960 x 540.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Catalogue des 60 objets du Chapitre 1 par catégorie (dis ceux que tu gardes ou retires)</summary>'
		f'{"".join(sections)}</details>'
	)


# Assemble la maquette 960 x 540 puis le catalogue des 60 objets proposés.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _catalogue_html(ouvert=ouvert)                            # Place le catalogue juste en dessous.


# Renvoie la page « Armes et objets du chapitre 1 » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "objets_ch1",                                                  # Clé unique de la page dans le site des choix.
		"nom": "Armes et objets du chapitre 1",                              # Nom court dans la liste du site.
		"titre": "Armes et objets du chapitre 1",                            # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du double choix pour Issouf.
			"Voici les 60 armes, armures, objets clés, consommables et matériaux du Chapitre 1 "
			"(avec une icône du jeu qui ressemble) pour que tu dises lesquels garder ou retirer. "
			"Et en haut, 3 façons (A, B, C) de présenter un objet dans la boutique façon Minecraft "
			"(icône de pièce, prix en rouge si trop cher) ou dans le sac — tu peux aussi les mélanger."
		),
		"choisir": [                                                         # Les trois façons de présenter un objet.
			p(
				"A",
				"En cartes (grille)",
				"Ce qui est bien : on voit 6 objets d'un coup avec leur rareté, un petit texte et le prix. "
				"Ce qui est moins bien : la description reste courte sur chaque carte.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"En lignes (liste + fiche)",
				"Ce qui est bien : liste compacte à gauche, et à droite toute la description, l'endroit où on le trouve et les stats. "
				"Ce qui est moins bien : on ne voit les détails que d'un objet à la fois.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"En grande vignette (vitrine)",
				"Ce qui est bien : très lisible, grande icône bien mise en valeur et barre de cases façon Minecraft en bas. "
				"Ce qui est moins bien : demande de défiler un objet après l'autre.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
