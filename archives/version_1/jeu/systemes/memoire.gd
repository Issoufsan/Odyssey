# memoire.gd : la mémoire du monde. Les PNJ se souviennent de ce que le héros a fait et dit.
# Chargé automatiquement au lancement (autoload "Memoire").
#
# Deux sortes de souvenirs :
#   - la RELATION de chaque PNJ avec le héros : un nombre (négatif = il ne t'aime pas, positif = il t'apprécie) ;
#   - les FAITS : des petites notes, par exemple "bram:rencontre" (on a déjà parlé à Bram),
#     "insulte:bram" (le héros a insulté Bram), "mission_lettre:acceptee"...
# Les dialogues (donnees/villageois.json) lisent et écrivent ces faits pour changer ce que disent les PNJ.

extends Node  # Un simple "Node" : ce script ne dessine rien, il retient.

const RELATION_MIN := -10  # Pire relation possible (il te déteste).
const RELATION_MAX := 10   # Meilleure relation possible (il t'adore).

var relations := {}  # PNJ -> relation (ex : "bram" -> 3).
var faits := {}      # Fait -> valeur (ex : "insulte:bram" -> le jour où c'est arrivé).


# Renvoie la relation d'un PNJ avec le héros (0 si on ne s'est jamais parlé).
func relation(pnj: String) -> int:
	return relations.get(pnj, 0)


# Change la relation d'un PNJ (ex : +1 quand on le salue, -2 quand on l'insulte), sans dépasser les limites.
func changer_relation(pnj: String, ecart: int) -> void:
	relations[pnj] = clampi(relation(pnj) + ecart, RELATION_MIN, RELATION_MAX)


# Note un fait. Par défaut, on retient le jour où il est arrivé (utile pour "hier, tu m'as...").
func noter(fait: String, valeur = null) -> void:
	faits[fait] = valeur if valeur != null else Horloge.jour


# Oublie un fait.
func oublier(fait: String) -> void:
	faits.erase(fait)


# Vrai si le fait est connu.
func sait(fait: String) -> bool:
	return faits.has(fait)


# Renvoie la valeur d'un fait (ou "defaut" s'il est inconnu).
func valeur(fait: String, defaut = null):
	return faits.get(fait, defaut)


# Vérifie une liste de conditions écrites dans les fichiers de données.
# Chaque condition est un fait : "mission_lettre:acceptee" (doit être connu)
# ou "!mission_lettre:acceptee" (avec un "!" devant : ne doit PAS être connu).
func conditions_remplies(conditions: Array) -> bool:
	for condition in conditions:
		var texte: String = condition
		if texte.begins_with("!"):            # Condition "ne doit pas être connu" :
			if sait(texte.substr(1)):         # si on le sait quand même,
				return false                  # c'est raté.
		elif not sait(texte):                 # Condition "doit être connu", et on ne le sait pas :
			return false                      # c'est raté.
	return true                               # Toutes les conditions sont bonnes.


# Renvoie tous les faits qui commencent par un préfixe (ex : "insulte:" -> ["insulte:bram", ...]).
func faits_commencant_par(prefixe: String) -> Array:
	return faits.keys().filter(func(f): return f.begins_with(prefixe))


# ---------------------------------------------------------------------------
# CE QUE CHAQUE PNJ SAIT (les rumeurs)
# Comme dans un vrai village, les nouvelles circulent : si tu insultes Bram,
# Bram le sait, ceux qui étaient à côté aussi, puis ils le racontent aux autres en discutant.
# Une rumeur est un fait qui commence par "rumeur:" (ex : "rumeur:insulte:bram", "rumeur:nom").
# On note qui sait quoi sous la forme "bram~rumeur:nom" -> qui le lui a appris.
# ---------------------------------------------------------------------------

# Le PNJ apprend une rumeur. "source" = qui la lui a racontée ("" = il l'a vu ou entendu lui-même).
func apprendre(pnj: String, rumeur: String, source: String = "") -> void:
	if not connait(pnj, rumeur):              # On ne retient que la première source.
		faits[pnj + "~" + rumeur] = source


# Vrai si le PNJ connaît cette rumeur.
# Avec une "*" à la fin, n'importe quelle rumeur qui commence pareil suffit
# (ex : "rumeur:insulte:*" = il sait que le héros a insulté quelqu'un, peu importe qui).
func connait(pnj: String, rumeur: String) -> bool:
	if rumeur.ends_with("*"):
		return not faits_commencant_par(pnj + "~" + rumeur.trim_suffix("*")).is_empty()
	return faits.has(pnj + "~" + rumeur)


# Renvoie qui a appris la rumeur au PNJ ("" s'il l'a vécue lui-même).
func source(pnj: String, rumeur: String) -> String:
	return faits.get(pnj + "~" + rumeur, "")


# Renvoie la liste des rumeurs que connaît un PNJ.
func rumeurs_de(pnj: String) -> Array:
	var resultat := []
	for fait in faits_commencant_par(pnj + "~"):          # Tous les "bram~..." :
		resultat.append(fait.substr(pnj.length() + 1))    # on garde ce qui est après le "~".
	return resultat


# Le prénom du héros, s'il l'a donné à quelqu'un (sinon "").
func nom_du_heros() -> String:
	return valeur("joueur:nom", "")
