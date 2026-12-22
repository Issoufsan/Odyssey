# horaires_valcreux.gd : les EMPLOIS DU TEMPS des habitants du village de Valcreux (voir horaire.gd).
# Ils sont rangés ici, à un seul endroit, parce que DEUX cartes s'en servent :
#   - Valcreux (valcreux.gd) : le villageois marche, travaille, rentre chez lui et dort ;
#   - les intérieurs (boulangerie, forge, auberge...) : l'habitant n'y est montré QUE quand son horaire
#     le met dans ce bâtiment, réveillé (étape « entrer ») : il n'est jamais à deux endroits à la fois.
#
# Format d'une étape : [heure, lieu, action] (voir horaire.gd)
#   - lieu = une case Vector2i(x, y) de Valcreux, ou le NOM d'une maison de Valcreux (ex : "Boulangerie") ;
#   - action = "aller" (il y reste), "flaner" (il se promène autour), "entrer" (il entre, réveillé), "dormir".
#
# ATTENTION aux PNJ qui ont le même dessin (Odile et Léna, Tessa et Sana, Hugo et Joren, Anselme et Roland) :
# ils ne sont jamais dehors en même temps (sinon on verrait des jumeaux sur la place).

class_name HorairesValcreux  # Utilisable partout sous le nom « HorairesValcreux ».
extends RefCounted  # Un simple rangement de données (rien à dessiner).

# ------------------------------------------------------------------ LES LIEUX DU VILLAGE (en cases)
const PLACE_ENFANTS := Vector2i(35, 22)         # L'est de la place, bien dégagé autour de la fontaine : les enfants y jouent.
const PLACE_ADULTES := Vector2i(29, 21)         # L'ouest de la place, près de la fontaine : on y discute à midi.
const ETAL_LEGUMES := Vector2i(32, 24)          # Devant le petit étal sud du marché : Bram y vend ses légumes.
const MARCHE := Vector2i(37, 21)                # Devant le petit étal nord-est du marché : Mira y tient son stand.
const BANC := Vector2i(22, 23)                  # À côté du banc ouest de la place : le vieux Roland s'y repose.
const DEVANT_BOULANGERIE := Vector2i(25, 17)    # Devant la boulangerie : Odile y installe ses paniers.
const FORGE_DEHORS := Vector2i(33, 36)          # La forge en plein air, devant la rue des artisans : Joren surveille le feu.
const MOUTONS := Vector2i(40, 56)               # Devant le portail de l'enclos à moutons, près de l'étable : Bram, l'après-midi.
const GRAND_RUE := Vector2i(56, 22)             # La grand-rue, devant la chapelle et chez Mira : Léna y cherche son chapeau.
const CHEMIN_NORD := Vector2i(30, 10)           # Le chemin du nord (vers la Lisière) : Sana y traîne.
const CIMETIERE := Vector2i(53, 9)              # Entre les tombes, derrière la chapelle : Frère Anselme.

# ------------------------------------------------------------------ LES EMPLOIS DU TEMPS

# MÈRE ODILE, la boulangère : levée à 5 h pour cuire le pain ; à 6 h, elle installe ses paniers devant la boutique ;
# ensuite elle vend dans sa boulangerie toute la journée (elle habite au-dessus) et se couche tôt.
const ODILE := [
	[0.0, "Boulangerie", "dormir"],             # La nuit : elle dort (à l'étage de la boulangerie).
	[5.0, "Boulangerie", "entrer"],             # 5 h : elle allume le four (on la trouve dans la boulangerie).
	[6.0, DEVANT_BOULANGERIE, "aller"],         # 6 h : elle sort installer les paniers de pain.
	[7.5, "Boulangerie", "entrer"],             # 7 h 30 : elle vend dans sa boutique.
	[20.0, "Boulangerie", "dormir"],            # 20 h : au lit (demain, elle se lève à 5 h).
]

# BRUNN, le forgeron : à la forge toute la journée ; il mange à l'auberge à midi et y boit un verre le soir.
const BRUNN := [
	[0.0, "Forge", "dormir"],                   # La nuit : il dort (il habite la forge).
	[6.5, "Forge", "entrer"],                   # 6 h 30 : au travail, dans la forge.
	[12.0, "Auberge", "entrer"],                # Midi : il mange à l'auberge.
	[13.0, "Forge", "entrer"],                  # 13 h : retour à l'enclume.
	[19.0, "Auberge", "entrer"],                # 19 h : un verre à l'auberge avec les autres.
	[21.0, "Forge", "dormir"],                  # 21 h : au lit.
]

# JOREN, l'apprenti forgeron : il surveille le feu de la forge dehors ; le soir, il traîne sur la place.
const JOREN := [
	[0.0, "MaisonJoren", "dormir"],             # La nuit : il dort chez ses parents.
	[6.5, FORGE_DEHORS, "aller"],               # 6 h 30 : il allume et surveille le feu.
	[12.0, "MaisonJoren", "entrer"],            # Midi : il rentre manger.
	[13.0, FORGE_DEHORS, "aller"],              # 13 h : retour au feu.
	[18.5, PLACE_ENFANTS, "flaner"],            # 18 h 30 : un tour sur la place.
	[20.5, "MaisonJoren", "dormir"],            # 20 h 30 : au lit.
]

# HUGO, l'aubergiste : il ouvre l'auberge à 7 h et ferme tard, vers 23 h 30 (il ne sort pas : il a trop à faire).
const HUGO := [
	[0.0, "Auberge", "dormir"],                 # La nuit : il dort (à l'étage de l'auberge).
	[7.0, "Auberge", "entrer"],                 # 7 h : l'auberge ouvre.
	[23.5, "Auberge", "dormir"],                # 23 h 30 : il ferme et va se coucher.
]

# TESSA, la marchande de l'échoppe : elle tient sa boutique de 8 h à 20 h (elle habite derrière).
const TESSA := [
	[0.0, "Echoppe", "dormir"],                 # La nuit : elle dort.
	[8.0, "Echoppe", "entrer"],                 # 8 h : la boutique ouvre.
	[20.0, "Echoppe", "dormir"],                # 20 h : au lit.
]

# FRÈRE ANSELME, le prêtre : prière à l'aube dans la chapelle ; l'après-midi, il se recueille au cimetière.
const ANSELME := [
	[0.0, "Chapelle", "dormir"],                # La nuit : il dort (une petite chambre derrière l'autel).
	[6.0, "Chapelle", "entrer"],                # 6 h : la prière de l'aube.
	[13.5, CIMETIERE, "aller"],                 # 13 h 30 : il se recueille sur les tombes.
	[15.0, "Chapelle", "entrer"],               # 15 h : retour à la chapelle.
	[21.0, "Chapelle", "dormir"],               # 21 h : au lit.
]

# MAÎTRE ALDREN, le père adoptif du héros : chez lui le matin ; l'après-midi, il va voir le doyen (il l'a dit).
const ALDREN := [
	[0.0, "MaisonAldren", "dormir"],            # La nuit : il dort.
	[7.0, "MaisonAldren", "entrer"],            # 7 h : levé, chez lui (il attend que le héros se réveille).
	[15.0, "MaisonDoyen", "entrer"],            # 15 h : il passe voir le doyen (sa maison est au sud de la place).
	[17.0, "MaisonAldren", "entrer"],           # 17 h : retour à la maison.
	[21.5, "MaisonAldren", "dormir"],           # 21 h 30 : au lit.
]

# BRAM, le maraîcher bavard : il vend ses légumes le matin, garde les moutons l'après-midi, et finit à l'auberge.
const BRAM := [
	[0.0, "MaisonBram", "dormir"],              # La nuit : il dort.
	[6.0, ETAL_LEGUMES, "aller"],               # 6 h : il installe ses légumes.
	[12.0, PLACE_ADULTES, "flaner"],            # Midi : il bavarde sur la place.
	[13.0, MOUTONS, "aller"],                   # 13 h : il surveille les moutons.
	[18.0, "Auberge", "entrer"],                # 18 h : à l'auberge.
	[21.0, "MaisonBram", "dormir"],             # 21 h : au lit.
]

# MIRA, la marchande du marché : elle tient le grand étal ; à midi, une pause sur la place.
const MIRA := [
	[0.0, "MaisonMira", "dormir"],              # La nuit : elle dort.
	[7.5, MARCHE, "aller"],                     # 7 h 30 : le marché ouvre.
	[12.5, PLACE_ADULTES, "flaner"],            # 12 h 30 : pause sur la place.
	[13.5, MARCHE, "aller"],                    # 13 h 30 : retour à l'étal.
	[18.0, PLACE_ADULTES, "flaner"],            # 18 h : elle range et bavarde un peu.
	[20.0, "MaisonMira", "entrer"],             # 20 h : elle rentre (réveillée).
	[22.0, "MaisonMira", "dormir"],             # 22 h : au lit.
]

# LÉNA, la jeune fille qui a perdu son chapeau : elle le cherche dans la grand-rue, puis joue sur la place.
const LENA := [
	[0.0, "MaisonLena", "dormir"],              # La nuit : elle dort.
	[8.0, GRAND_RUE, "flaner"],                 # 8 h : elle cherche son chapeau dans la grand-rue.
	[11.0, PLACE_ENFANTS, "flaner"],            # 11 h : elle joue sur la place.
	[17.0, GRAND_RUE, "flaner"],                # 17 h : elle cherche encore son chapeau.
	[20.0, "MaisonLena", "entrer"],             # 20 h : elle rentre.
	[21.0, "MaisonLena", "dormir"],             # 21 h : au lit.
]

# SANA, la petite-fille de la mère Ysolde : elle joue sur la place et traîne vers le chemin du Bois.
const SANA := [
	[0.0, "MaisonSana", "dormir"],              # La nuit : elle dort.
	[8.0, PLACE_ENFANTS, "flaner"],             # 8 h : elle joue sur la place.
	[12.0, "MaisonSana", "entrer"],             # Midi : elle rentre manger.
	[13.0, CHEMIN_NORD, "flaner"],              # 13 h : elle regarde le chemin du Bois (sans y aller !).
	[16.0, PLACE_ENFANTS, "flaner"],            # 16 h : de nouveau sur la place.
	[19.0, "MaisonSana", "entrer"],             # 19 h : sa mère l'appelle.
	[20.5, "MaisonSana", "dormir"],             # 20 h 30 : au lit.
]

# ROLAND, le vieux grincheux : sur son banc le matin, la sieste après midi, de nouveau le banc, puis l'auberge.
const ROLAND := [
	[0.0, "MaisonRoland", "dormir"],            # La nuit : il dort.
	[7.0, BANC, "aller"],                       # 7 h : sur son banc, il regarde passer les gens.
	[12.0, "MaisonRoland", "entrer"],           # Midi : repas et sieste.
	[15.5, BANC, "aller"],                      # 15 h 30 : retour sur le banc.
	[18.5, "Auberge", "entrer"],                # 18 h 30 : à l'auberge.
	[21.0, "MaisonRoland", "dormir"],           # 21 h : au lit.
]
