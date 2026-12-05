# elements.gd : les ÉLÉMENTS du combat (7 pour commencer), un par Primordial, et leur tableau de forces et faiblesses.
# (PROPOSITION, modifiable : le même tableau est écrit dans bible/01_monde.md, partie « Les éléments ».)
# Une attaque d'un élément FORT contre l'élément de la cible fait ×2 (« Super efficace ! »),
# une attaque FAIBLE contre elle fait ×0,5 (« Ce n'est pas très efficace... »), sinon ×1.

class_name Elements  # Utilisable partout sous le nom « Elements ».
extends RefCounted   # Une simple boîte à outils (rien à afficher).

const NEUTRE := "Neutre"     # Pas d'élément : toujours ×1 (coup d'épée, morsure...).
const FEU := "Feu"           # Ishkar : flamme, volonté, passion.
const EAU := "Eau"           # Vaëlis : eaux, mémoire.
const PLANTE := "Plante"     # Sylve : vie, croissance, forêts.
const TERRE := "Terre"       # Korrun : pierre, forge, endurance.
const FOUDRE := "Foudre"     # Zéphyrine : vents, orages, liberté.
const LUMIERE := "Lumière"   # Aurel : lumière, ordre, loi.
const TENEBRES := "Ténèbres" # Nyxa : nuit, rêves, mort douce.
# Décision de l'utilisateur (2026-12-06) : des noms SIMPLES comme Pokémon ; on commence avec ces 7, on en ajoutera d'autres plus tard.

const LISTE := [FEU, EAU, PLANTE, TERRE, FOUDRE, LUMIERE, TENEBRES]   # Les 7 éléments, dans l'ordre.

# Le Primordial de chaque élément (pour la bible et les textes).
const PRIMORDIAL := {
	FEU: "Ishkar", EAU: "Vaëlis", PLANTE: "Sylve", TERRE: "Korrun",
	FOUDRE: "Zéphyrine", LUMIERE: "Aurel", TENEBRES: "Nyxa",
}

# La couleur de chaque élément (celle de son Primordial, dans la bible).
const COULEUR := {
	NEUTRE: Color(0.85, 0.85, 0.8),     # Gris clair.
	FEU: Color(1.0, 0.55, 0.2),         # Orange.
	EAU: Color(0.3, 0.5, 1.0),          # Bleu profond.
	PLANTE: Color(0.4, 0.85, 0.35),     # Vert.
	TERRE: Color(0.75, 0.45, 0.3),      # Brun-rouge.
	FOUDRE: Color(1.0, 0.9, 0.3),       # Jaune éclair.
	LUMIERE: Color(1.0, 0.95, 0.75),    # Blanc-or.
	TENEBRES: Color(0.7, 0.45, 0.95),   # Violet.
}

# L'icône de chaque élément (petites images 34 × 34 déjà dans le projet).
const ICONES := "res://assets/graphismes/lpc/objets/icones/rpg/"
const ICONE := {
	NEUTRE: ICONES + "S_Sword01.png",      # Une épée.
	FEU: ICONES + "S_Fire01.png",          # Une flamme.
	EAU: ICONES + "S_Water01.png",         # Une vague.
	PLANTE: ICONES + "I_Leaf.png",         # Une feuille.
	TERRE: ICONES + "S_Earth01.png",       # Un rocher.
	FOUDRE: ICONES + "S_Thunder01.png",    # Un éclair.
	LUMIERE: ICONES + "S_Holy01.png",      # Un éclat sacré.
	TENEBRES: ICONES + "S_Shadow01.png",   # Une ombre.
}

# Le TABLEAU : pour chaque élément qui ATTAQUE, les éléments contre lesquels il fait ×2...
const FORT_CONTRE := {
	FEU: [PLANTE],               # Le feu brûle les plantes.
	EAU: [FEU, TERRE],           # L'eau éteint le feu et emporte la terre.
	PLANTE: [EAU, TERRE],        # Les plantes boivent l'eau et poussent dans la terre.
	TERRE: [FEU, FOUDRE],        # La terre étouffe le feu et absorbe la foudre.
	FOUDRE: [EAU],               # La foudre traverse l'eau.
	LUMIERE: [TENEBRES],         # La lumière chasse les ténèbres...
	TENEBRES: [LUMIERE],         # ... et les ténèbres avalent la lumière (fortes l'une contre l'autre).
}

# ... et ceux contre lesquels il ne fait que ×0,5.
const FAIBLE_CONTRE := {
	FEU: [EAU, TERRE, FEU],             # Le feu s'éteint dans l'eau, ne brûle pas la terre, ni le feu.
	EAU: [PLANTE, EAU],                 # Les plantes boivent l'eau ; eau contre eau ne fait rien.
	PLANTE: [FEU, PLANTE],              # Les plantes brûlent ; plante contre plante.
	TERRE: [PLANTE],                    # Les racines tiennent la terre.
	FOUDRE: [TERRE, FOUDRE],            # La terre absorbe la foudre ; foudre contre foudre.
	LUMIERE: [LUMIERE],                 # Lumière contre lumière.
	TENEBRES: [TENEBRES],               # Ténèbres contre ténèbres.
}

const FORT := 2.0     # Multiplicateur « super efficace ».
const FAIBLE := 0.5   # Multiplicateur « pas très efficace ».


# Le multiplicateur d'une attaque d'élément "attaque" contre une cible d'élément "defense" : 2, 1 ou 0,5.
static func multiplicateur(attaque: String, defense: String) -> float:
	if attaque == NEUTRE or defense == NEUTRE:          # Sans élément : toujours normal.
		return 1.0
	if defense in FORT_CONTRE.get(attaque, []):         # L'attaque est forte contre cette cible :
		return FORT                                     #   ×2.
	if defense in FAIBLE_CONTRE.get(attaque, []):       # L'attaque est faible contre cette cible :
		return FAIBLE                                   #   ×0,5.
	return 1.0                                          # Sinon : normal.


# Le petit texte affiché après le coup, selon le multiplicateur ("" = rien à dire).
static func texte_efficacite(mult: float) -> String:
	if mult > 1.0:
		return "Super efficace !"                       # ×2.
	if mult < 1.0:
		return "Pas très efficace..."                   # ×0,5.
	return ""                                           # ×1 : on ne dit rien.


# Les éléments qui font ×2 contre un élément (ses FAIBLESSES) : utile pour l'aide du combat.
static func faiblesses(defense: String) -> Array:
	var liste := []                                     # La liste à remplir.
	for e in LISTE:                                     # Pour chaque élément qui pourrait attaquer...
		if multiplicateur(e, defense) > 1.0:            # ... s'il fait ×2 contre "defense",
			liste.append(e)                             # ... c'est une faiblesse.
	return liste
