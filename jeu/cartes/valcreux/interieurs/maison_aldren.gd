# maison_aldren.gd : l'intérieur de la maison de Maître Aldren (le vieil explorateur qui recueille le héros).
# Une pièce chaude et un peu en désordre : deux lits (celui du héros et celui d'Aldren), la cheminée,
# la table, les étagères de livres, et partout les souvenirs de ses voyages (épée, bouclier, cartes, cordes).

extends Interieur  # Un intérieur (la base est dans interieur.gd).


func _init() -> void:  # Les réglages de la pièce.
	nom_de_la_zone = "Chez Maître Aldren"     # Le nom affiché en entrant.
	exterieur = false                         # Dedans : lumière fixe.
	lumiere_interieure = Color(0.56, 0.47, 0.40)  # Une pénombre chaude : le feu et les bougies comptent.
	largeur = 12                              # 12 cases de large...
	profondeur = 7                            # ... 7 de profondeur.
	hauteur_mur = 3                           # Un mur de 3 cases de haut.
	porte = 6                                 # La porte, presque au milieu du mur du bas.
	case_dehors = Vector2i(6, 15)             # Devant la maison, dans Valcreux.
	style_mur = Vector2i(24, 20)              # Mur de plâtre et de colombages.
	style_bord = Vector2i(0, 7)               # Dessus des murs en bois clair.
	style_sol = Vector2i(4, 37)               # Vieux plancher cloué.
	motif_sol = Vector2i(2, 2)                # (motif de 2 x 2 tuiles)


func meubler() -> void:  # Les meubles, les objets et les lumières.
	# --- LE COIN DES LITS (à gauche) ---
	poser("lit", 0, 1, 2).action = "dormir"       # Le lit du héros (draps blancs), la tête contre le mur : on peut y dormir.
	poser("petite_table", 1, 0)                   # La table de chevet, entre les deux lits...
	poser_sur("bougie_animee", 1, 0, Vector2(0, -18))    # ... avec sa bougie.
	poser("lit", 2, 1, 1)                         # Le lit d'Aldren (couverture rouge).
	Rangement.poser_coffre(self, ici(0, 3), "coffre_heros", [["tunique", 1], ["gourde", 1], ["pain", 2], ["pieces", 5]], "Tes affaires")   # Le coffre au pied de ton lit (« [E] Ouvrir »).
	accrocher("fenetre", 0, 30)                   # Une fenêtre au-dessus du lit du héros.
	accrocher("epees_murales", 2, 34)             # Au-dessus du lit d'Aldren : sa vieille épée...
	accrocher("bouclier", 3, 36)                  # ... et son bouclier cabossé.
	# --- LA CHEMINÉE (au milieu du mur du fond) ---
	cheminee(5, 0)                                # La cheminée allumée (2 cases).
	accrocher("sacs_suspendus", 4, 40)            # Des herbes et des gourdes qui sèchent près du feu.
	accrocher("sacs_suspendus", 7, 40)            # (de l'autre côté aussi)
	poser("tapis", 5, 2)                          # Un tapis devant le feu.
	poser("chaise", 4, 2, 1)                      # La chaise d'Aldren, tournée vers le feu.
	poser("bois_de_chauffage", 7, 0)              # Les bûches prêtes.
	# --- LES LIVRES ET LES CARTES (à droite) ---
	accrocher("carte_murale", 9, 42)              # Ses vieilles cartes épinglées au mur (sur le plâtre, au-dessus de la bibliothèque).
	var livres := [["livre_val_aube", 1], ["carnet_arpenteur", 1], ["livre_breches", 1], ["contes_lisiere", 1]]   # Ce qu'on y trouve.
	for x in [9, 10]:                             # Deux bibliothèques pareilles, un seul contenu : les deux se fouillent (avant, seulement celle de gauche).
		Rangement.poser_bibliotheque(self, ici(x, 0), "bibliotheque", livres, "Les livres de Maître Aldren")
	poser("placard", 11, 0, 3)                    # ... et un meuble à tiroirs.
	accrocher("cordes", 11, 42)                   # Des cordes d'explorateur, dégagées de la poutre et des cartes.
	# --- LA TABLE (à droite, au milieu) ---
	poser("table_ronde", 8, 4)                    # La table ronde (2 x 2)...
	poser_sur("bougie_animee", 8, 4, Vector2(4, -32))    # ... une bougie à gauche,
	poser_sur("pain", 9, 4, Vector2(0, -26), 1)          # ... une miche de pain à droite (loin de la bougie),
	poser("chaise", 7, 4, 2)                      # ... une chaise de chaque côté.
	poser("chaise", 10, 4, 3)  # Encore une chaise.
	# --- LE BAS DE LA PIÈCE ---
	poser("tonneau_debout", 0, 6)                 # Un tonneau d'eau, près de la porte...
	poser("sacs", 1, 6)                           # ... des sacs de voyage,
	poser("ratelier_lances", 11, 6)               # ... ses vieilles lances, dans le coin,
	poser("commode", 9, 6)                        # ... et une commode.
	poser("tache", 3, 5)                          # Le plancher a vécu.
	poser("tapis_long", 4, 6, 0)                  # Un tapis à l'entrée (on marche dessus).
	# --- LES HABITANTS ET CE QU'ON PEUT FAIRE ---
	textes = {
		"placard": "Les livres de Maître Aldren : récits de voyage, cartes, et un vieux traité sur les Brèches.",
		"carte_murale": "La carte d'Aldren. Des croix rouges marquent des endroits que tu ne connais pas.",
		"epees_murales": "La vieille épée d'Aldren. Il refuse de dire où il l'a eue.",
	}
	var aldren := habitant("Maître Aldren", "aldric", 8, 3, ["Ah, te voilà ! Bien dormi ?", "Je dois passer voir le doyen. Va faire un tour au village...", "... mais ne t'approche pas de la lisière, compris ?"], Vector2i.DOWN, HorairesValcreux.ALDREN, "MaisonAldren")   # Pas là de 15 h à 17 h (chez le doyen), ni quand il dort.
	aldren.repliques_soir.assign(["Te voilà enfin ! Il se fait tard, tu sais.", "Va te coucher, petit. Demain, il y a du travail."])   # Le soir, il dit autre chose.
