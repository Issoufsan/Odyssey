# elements.gd : les 7 ÉLÉMENTS du combat, un par Primordial, et leur tableau de forces et faiblesses.
# (PROPOSITION, modifiable : le même tableau est écrit dans bible/01_monde.md, partie « Les éléments ».)
# Une attaque d'un élément FORT contre l'élément de la cible fait ×2 (« Super efficace ! »),
# une attaque FAIBLE contre elle fait ×0,5 (« Ce n'est pas très efficace... »), sinon ×1.

class_name Elements  # Utilisable partout sous le nom « Elements ».
extends RefCounted   # Une simple boîte à outils (rien à afficher).

const NEUTRE := "Neutre"     # Pas d'élément : toujours ×1 (coup d'épée, morsure...).
const FLAMME := "Flamme"     # Ishkar : flamme, volonté, passion.
const MAREE := "Marée"       # Vaëlis : eaux, mémoire.
const SYLVE := "Sylve"       # Sylve : vie, croissance, forêts.
const ROCHE := "Roche"       # Korrun : pierre, forge, endurance.
const TEMPETE := "Tempête"   # Zéphyrine : vents, liberté, voyage.
const LUMIERE := "Lumière"   # Aurel : lumière, ordre, loi.
const OMBRE := "Ombre"       # Nyxa : nuit, rêves, mort douce.

const LISTE := [FLAMME, MAREE, SYLVE, ROCHE, TEMPETE, LUMIERE, OMBRE]   # Les 7 éléments, dans l'ordre.

# Le Primordial de chaque élément (pour la bible et les textes).
const PRIMORDIAL := {
	FLAMME: "Ishkar", MAREE: "Vaëlis", SYLVE: "Sylve", ROCHE: "Korrun",
	TEMPETE: "Zéphyrine", LUMIERE: "Aurel", OMBRE: "Nyxa",
}

# La couleur de chaque élément (celle de son Primordial, dans la bible).
const COULEUR := {
	NEUTRE: Color(0.85, 0.85, 0.8),     # Gris clair.
	FLAMME: Color(1.0, 0.55, 0.2),      # Orange.
	MAREE: Color(0.3, 0.5, 1.0),        # Bleu profond.
	SYLVE: Color(0.4, 0.85, 0.35),      # Vert.
	ROCHE: Color(0.75, 0.45, 0.3),      # Brun-rouge.
	TEMPETE: Color(0.45, 0.9, 0.95),    # Cyan.
	LUMIERE: Color(1.0, 0.92, 0.55),    # Blanc-or.
	OMBRE: Color(0.7, 0.45, 0.95),      # Violet.
}

# L'icône de chaque élément (petites images 34 × 34 déjà dans le projet).
const ICONES := "res://assets/graphismes/lpc/objets/icones/rpg/"
const ICONE := {
	NEUTRE: ICONES + "S_Sword01.png",      # Une épée.
	FLAMME: ICONES + "S_Fire01.png",       # Une flamme.
	MAREE: ICONES + "S_Water01.png",       # Une vague.
	SYLVE: ICONES + "I_Leaf.png",          # Une feuille.
	ROCHE: ICONES + "S_Earth01.png",       # Un rocher.
	TEMPETE: ICONES + "S_Wind01.png",      # Un tourbillon.
	LUMIERE: ICONES + "S_Holy01.png",      # Un éclat sacré.
	OMBRE: ICONES + "S_Shadow01.png",      # Une ombre.
}

# Le TABLEAU : pour chaque élément qui ATTAQUE, les éléments contre lesquels il fait ×2...
const FORT_CONTRE := {
	FLAMME: [SYLVE],             # Le feu brûle la forêt.
	MAREE: [FLAMME, ROCHE],      # L'eau éteint le feu et use la pierre.
	SYLVE: [MAREE, ROCHE],       # Les plantes boivent l'eau et fendent la pierre.
	ROCHE: [FLAMME, TEMPETE],    # La pierre étouffe le feu et arrête le vent.
	TEMPETE: [SYLVE],            # Le vent arrache les feuilles.
	LUMIERE: [OMBRE],            # La lumière chasse la nuit...
	OMBRE: [LUMIERE],            # ... et la nuit avale la lumière (les deux sont fortes l'une contre l'autre).
}

# ... et ceux contre lesquels il ne fait que ×0,5.
const FAIBLE_CONTRE := {
	FLAMME: [MAREE, ROCHE, FLAMME],     # Le feu s'éteint dans l'eau, ne brûle pas la pierre, ni le feu.
	MAREE: [SYLVE, MAREE],              # Les plantes boivent l'eau ; l'eau contre l'eau ne fait rien.
	SYLVE: [FLAMME, TEMPETE, SYLVE],    # Les plantes brûlent, le vent les plie ; plante contre plante.
	ROCHE: [SYLVE],                     # Les racines s'accrochent à la pierre.
	TEMPETE: [ROCHE],                   # Le vent se brise sur la montagne.
	LUMIERE: [LUMIERE],                 # Lumière contre lumière.
	OMBRE: [OMBRE],                     # Ombre contre ombre.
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
