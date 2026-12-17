# attaque.gd : UNE attaque (Coup d'épée, Lame ardente, Morsure...) et ses chiffres.
# Elle a un élément (voir elements.gd), une puissance, une précision, une chance de critique,
# et parfois un effet (ex : empoisonner la cible).

class_name Attaque  # Utilisable partout sous le nom « Attaque ».
extends RefCounted  # De simples données (rien à afficher).

var nom := "Attaque"               # Le nom montré dans le menu (« Lame ardente »).
var element := Elements.NEUTRE     # Son élément (Feu, Plante... ou Neutre).
var puissance := 10                # Sa force de base (ajoutée à la force de l'attaquant).
var precision := 95                # Chance de toucher, en % (100 = touche toujours).
var chance_critique := 10          # Chance de coup critique, en % (dégâts × 1,5).
var effet := ""                    # Un effet en plus : "" (aucun) "poison" ou "brulure".
var chance_effet := 0              # Chance de poser l'effet, en %.
var description := ""              # Une phrase d'aide affichée dans le menu.
var brise_garde := 0               # Combat à deux : boucliers de garde retirés, même sans toucher la faiblesse (Flèche perçante : 1).
var a_tous := false                # Vrai : elle touche tous les ennemis debout à la fois.
var cibles := 1                    # Combien d'ennemis on choisit, un par un (Flèches jumelles : 2).
var speciale := false              # Vrai : elle va dans la case « Spéciale » du losange.
var cout_pm := 0                   # Les PM qu'elle coûte (0 = gratuite ; les sorts du héros : 4, voir progression.gd).


# Fabrique une attaque en une ligne. Exemple : Attaque.creer("Lame ardente", Elements.FEU, 9, 90).
static func creer(n: String, e: String, p: int, prec := 95, crit := 10, eff := "", chance_eff := 0, desc := "") -> Attaque:
	var a := Attaque.new()     # Une nouvelle attaque...
	a.nom = n                  # ... son nom,
	a.element = e              # ... son élément,
	a.puissance = p            # ... sa puissance,
	a.precision = prec         # ... sa précision,
	a.chance_critique = crit   # ... sa chance de critique,
	a.effet = eff              # ... son effet,
	a.chance_effet = chance_eff
	a.description = desc       # ... et sa phrase d'aide.
	return a


# La même attaque, plus puissante (le « gros coup » qu'un ennemi prépare : voir combat.gd).
func renforcee(fois: float) -> Attaque:
	var a := creer(nom, element, roundi(puissance * fois), precision, chance_critique, effet, chance_effet, description)
	a.cout_pm = cout_pm        # (Elle garde son coût.)
	return a
