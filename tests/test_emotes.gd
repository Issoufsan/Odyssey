# test_emotes.gd : les ÉMOTES (bulles d'émotion) et les MARQUEURS DE QUÊTE (voir emotes.gd, marqueur_quete.gd, pnj.gd).
# On vérifie : le marqueur s'affiche et change ; il se cache pendant un dialogue et une scène animée ;
# il est dessiné au-dessus des toits ; les émotes de vie sont rares (fréquence limitée) et jamais plus de 3 à l'écran ;
# les « Z » sortent de la maison d'un dormeur la nuit (et pas le jour) ; « ! » quand le héros court tout près ;
# et la petite quête de démonstration (Aldren → Léna → épouvantail → cœur).

extends TestBase                                            # La base des tests (verifier, egal...).

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"  # Le dessin du héros.

var _sauve := []                                            # L'horloge d'avant le test (rendue à la fin).


# Note l'horloge et l'arrête, remet les émotes à zéro.
func _preparer(heure := 12.0) -> void:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]   # On note l'horloge...
	Horloge.en_pause = true                                 # ... on l'arrête...
	Horloge.regler(heure)                                   # ... à l'heure voulue.
	Emotes.reinitialiser()                                  # Les marqueurs et souvenirs du début.


# Rend l'horloge d'avant le test, et remet les émotes à zéro.
func _remettre() -> void:
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]
	Emotes.reinitialiser()


# Un villageois immobile, sans traitement automatique (le test appelle lui-même ses fonctions).
func _pnj(zone: Zone, nom: String, c: Vector2i) -> Pnj:
	var p := Pnj.new()
	p.nom_affiche = nom
	p.se_promene = false
	ajouter(zone, p, c)                                     # (process arrêté : c'est le test qui fait avancer le temps)
	return p


# Les bulles posées sur ce nœud (ou ses enfants directs).
func _bulles(n: Node) -> Array:
	return n.get_children().filter(func(b): return b is BulleEmote and not b.is_queued_for_deletion())


# Le monde, avec le héros dans une carte d'essai.
func _monde(case := Vector2i(1, 11)) -> Monde:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_pousser.tscn", case, Vector2i.RIGHT, HEROS)
	await arbre().process_frame
	await arbre().process_frame
	return monde


# Le marqueur s'affiche selon pnj.marqueur ("mission", "rendre", "plus_tard"), et disparaît avec "".
func test_marqueur_affichage() -> void:
	_preparer()
	var z := creer_zone()
	var p := _pnj(z, "Testeur", Vector2i(5, 5))
	await arbre().process_frame                             # (le marqueur est posé sur la carte à l'image suivante)
	var m := p.marqueur_noeud
	verifier(m != null and m.get_parent() == z, "Le marqueur doit être posé sur la carte (pas dans le villageois)")
	if m == null:
		_remettre()
		return
	m._process(0.016)
	verifier(not m.visible, "Sans marqueur, rien ne doit se voir")
	for etat in ["mission", "rendre", "plus_tard"]:
		p.marqueur = etat                                   # L'API : pnj.marqueur = "mission"...
		m._process(0.016)
		egal(m.etat, etat, "Le marqueur n'a pas suivi pnj.marqueur")
		verifier(m.visible, "Le marqueur « %s » doit se voir" % etat)
		verifier(m.position.y < p.position.y - 30, "Le marqueur doit flotter au-dessus de la tête")
	egal(m._signe(), "!", "« plus tard » : un « ! » (gris)")
	p.marqueur = "rendre"
	m._process(0.016)
	egal(m._signe(), "?", "« rendre » : un « ? »")
	p.marqueur = ""
	m._process(0.016)
	verifier(not m.visible, "pnj.marqueur = \"\" doit cacher le marqueur")
	_remettre()


# STYLE A des bulles (choisi le 10/12) : chaque émote ET chaque marqueur de quête est un dessin dans une bulle blanche
# à bord sombre, avec sa pointe (1 pixel sombre) qui touche la tête ; le symbole est tout entier dans le blanc ;
# les marqueurs gardent leurs couleurs (« ! » et « ? » dorés, « ! » gris).
func _verifier_bulle(rects: Array, largeur: int, hauteur: int, nom: String, couleur_attendue: Color) -> void:
	var interieur := Rect2(BulleEmote.coin_interieur(largeur, hauteur), Vector2(largeur, hauteur))   # Le blanc de la bulle.
	var fond_blanc := false                                 # Le blanc de la bulle est-il dessiné ?
	var pointe := false                                     # La pointe (1 pixel sombre juste au-dessus de la tête) ?
	var icone := 0                                          # Combien de pixels du symbole.
	var bonne_couleur := false                              # Le symbole a-t-il sa couleur ?
	for r in rects:
		var rect: Rect2 = r[0]
		var couleur: Color = r[1]
		if couleur == BulleEmote.FOND and rect.size.x >= largeur - 2:
			fond_blanc = true
		elif couleur == BulleEmote.CONTOUR and rect == Rect2(0, -2, 1, 1):
			pointe = true
		elif couleur != BulleEmote.CONTOUR and couleur != BulleEmote.FOND and couleur != BulleEmote.OMBRE_FOND:
			icone += 1                                      # Un pixel du symbole : il doit être dans le blanc.
			verifier(interieur.encloses(rect), "%s : un pixel du symbole sort de la bulle (%s)" % [nom, rect.position])
			bonne_couleur = bonne_couleur or couleur == couleur_attendue
	verifier(fond_blanc, "%s : pas de bulle blanche" % nom)
	verifier(pointe, "%s : la bulle n'a pas sa pointe vers la tête" % nom)
	verifier(icone > 0, "%s : la bulle est vide" % nom)
	verifier(bonne_couleur, "%s : le symbole n'a pas sa couleur" % nom)


func test_bulles_style_a() -> void:
	_preparer()
	for symbole in BulleEmote.DESSINS:                      # Chaque émote (« ! », « ? », cœur, colère, sueur...).
		var b := BulleEmote.new(symbole)
		_verifier_bulle(b.pixels(), BulleEmote.LARGEUR_INTERIEUR, BulleEmote.HAUTEUR_INTERIEUR, "Émote " + symbole, BulleEmote.COULEURS[symbole][0])
		b.free()
	var z := creer_zone()
	var p := _pnj(z, "Testeur", Vector2i(5, 5))
	await arbre().process_frame                             # (le marqueur est posé sur la carte à l'image suivante)
	var m := p.marqueur_noeud
	for etat in ["mission", "rendre", "plus_tard"]:         # Chaque marqueur de quête, avec sa couleur.
		p.marqueur = etat
		m._process(0.016)
		var couleur: Color = (MarqueurQuete.GRIS if etat == "plus_tard" else MarqueurQuete.OR)[0]
		_verifier_bulle(m.pixels(), MarqueurQuete.LARGEUR_BULLE, MarqueurQuete.HAUTEUR_BULLE, "Marqueur " + etat, couleur)
	_remettre()


# Le marqueur se cache pendant un dialogue et pendant une scène animée, puis revient.
func test_marqueur_cache_en_dialogue_et_scene() -> void:
	_preparer()
	var monde: Monde = await _monde()
	var messager := _pnj(monde.zone, "Messager", Vector2i(5, 5))
	messager.marqueur = "mission"                           # Il a un « ! » doré.
	await arbre().process_frame
	var m := messager.marqueur_noeud
	m._process(0.016)
	verifier(m.visible, "Le « ! » du Messager doit se voir")
	monde.dialogue.ouvrir(["Bonjour."], "Quelqu'un")        # Un dialogue s'ouvre...
	m._process(0.016)
	verifier(not m.visible, "Le marqueur doit se cacher pendant un dialogue")
	monde.dialogue.fermer()
	m._process(0.016)
	verifier(m.visible, "Le marqueur doit revenir après le dialogue")
	monde.en_scene = true                                   # Une scène animée...
	m._process(0.016)
	verifier(not m.visible, "Le marqueur doit se cacher pendant une scène animée")
	monde.en_scene = false
	m._process(0.016)
	verifier(m.visible, "Le marqueur doit revenir après la scène")
	_remettre()


# Ordre de dessin : marqueurs et bulles passent AU-DESSUS des toits (on voit le « ! » du Messager, caché derrière l'atelier).
func test_marqueur_au_dessus_des_toits() -> void:
	_preparer()
	var zone := creer_zone(20, 20)
	var atelier := Maison.new()
	atelier.name = "Atelier"
	atelier.largeur = 5
	atelier.porte_colonne = 2
	atelier.position = Vector2(5, 8) * Personnage.TAILLE_CASE
	zone.add_child(atelier)
	var messager := _pnj(zone, "Messager", Vector2i(7, 5))
	messager.marqueur = "mission"
	await arbre().process_frame
	var m := messager.marqueur_noeud
	verifier(Pnj.cache_par_une_maison(zone, messager.case), "Le Messager doit être caché derrière l'atelier (sinon le test ne prouve rien)")
	verifier(not m.z_as_relative, "Le z_index du marqueur doit compter pour toute la carte")
	verifier(m.z_index > atelier.z_index, "Le marqueur doit être dessiné au-dessus du toit")
	var plus_haut := -1000                                  # Le plus grand z_index des objets de la carte (maisons, décors, villageois).
	for n in zone.get_children():
		if n is CanvasItem and not n is MarqueurQuete and not n is BulleEmote:
			plus_haut = maxi(plus_haut, n.z_index)
	verifier(m.z_index > plus_haut, "Le marqueur doit passer devant tous les objets de la carte (%d <= %d)" % [m.z_index, plus_haut])
	var b := Emotes.bulle_sur(messager, "!")
	verifier(b != null and not b.z_as_relative and b.z_index > plus_haut, "Les bulles aussi doivent passer au-dessus des toits")
	_remettre()


# Les émotes de vie sont RARES : un villageois qui chante toutes les 10 s en moyenne en montre ~12 en 2 minutes, pas plus.
func test_emotes_frequence_limitee() -> void:
	_preparer()
	Emotes.ecart_min = 0.0                                  # (Seul son rythme à lui compte ici.)
	var z := creer_zone()
	var p := _pnj(z, "Chanteur", Vector2i(5, 5))
	p.emotes_caractere.assign(["♪"])
	p.intervalle_emotes = 10.0
	p._avant_emote = 0.0
	var nombre := 0                                         # Combien de bulles en 2 minutes.
	for i in 1200:                                          # 2 minutes, par pas de 0,1 s.
		p.vivre_emotes(0.1)
		for b in _bulles(p):                                # Une nouvelle bulle : on la compte et on la retire.
			nombre += 1
			b.remove_from_group("bulles_emote")
			b.free()
	verifier(nombre >= 5 and nombre <= 22, "Un villageois réglé sur 10 s doit montrer 5 à 22 émotes en 2 minutes (%d)" % nombre)
	p.emotes_caractere.clear()                              # Sans caractère : aucune émote.
	nombre = 0
	for i in 600:
		p.vivre_emotes(0.1)
		nombre += _bulles(p).size()
	egal(nombre, 0, "Un villageois sans émote de caractère ne doit rien montrer")
	_remettre()


# Jamais plus de 3 bulles à l'écran, même avec 6 villageois très bavards ; et une seule bulle à la fois (écart).
func test_max_bulles_a_l_ecran() -> void:
	_preparer()
	Emotes.ecart_min = 0.0                                  # (On teste ici le maximum à l'écran.)
	var z := creer_zone()
	var gens: Array[Pnj] = []
	for i in 6:                                             # 6 chanteurs, tous à l'écran.
		var p := _pnj(z, "Chanteur %d" % i, Vector2i(2 + i * 2, 5))
		p.emotes_caractere.assign(["♪"])
		p.intervalle_emotes = 0.5
		p._avant_emote = 0.0
		gens.append(p)
	for pas in 50:                                          # 5 secondes.
		for p in gens:
			p.vivre_emotes(0.1)
	var visibles := Emotes.bulles_a_l_ecran(z)
	verifier(visibles <= Emotes.MAX_A_L_ECRAN, "Au plus 3 bulles à l'écran (%d)" % visibles)
	verifier(visibles >= 1, "Il devrait y avoir au moins une bulle (sinon le test ne prouve rien)")
	for b in arbre().get_nodes_in_group("bulles_emote"):    # On range les bulles.
		b.free()
	Emotes.ecart_min = 1.5                                  # L'écart normal : les bulles arrivent une par une.
	for pas in 5:                                           # 0,5 seconde (les bulles n'ont pas le temps de vieillir).
		for p in gens:
			p._avant_emote = 0.0
			p.vivre_emotes(0.1)
	egal(arbre().get_nodes_in_group("bulles_emote").size(), 1, "Avec l'écart minimum, une seule nouvelle bulle à la fois")
	_remettre()


# La nuit, un villageois qui dort dans sa maison fait sortir des « Z » de sa porte ; le jour, il travaille (pas de « Z »).
func test_zzz_la_nuit() -> void:
	_preparer(23.0)                                         # 23 h : tout le monde dort.
	var zone := creer_zone(20, 20)
	var maison := Maison.new()
	maison.name = "MaisonDormeur"
	maison.largeur = 5
	maison.porte_colonne = 2
	maison.position = Vector2(5, 8) * Personnage.TAILLE_CASE
	zone.add_child(maison)
	var horaire := [[0.0, "MaisonDormeur", "dormir"], [7.0, Vector2i(10, 13), "aller"], [21.0, "MaisonDormeur", "dormir"]]
	var p := Pnj.new()
	p.nom_affiche = "Bûcheron"
	p.horaire = horaire.duplicate(true)
	p.dossier_apparence = "res://assets/graphismes/lpc/personnages/pnj/homme/standard"
	p.position = Vector2(10, 13) * Personnage.TAILLE_CASE
	zone.add_child(p)
	p.set_process(false)
	verifier(p.dort and p.dedans != null, "À 23 h, il doit dormir dans sa maison")
	egal(p.emote_de_vie(), "💤", "Un dormeur doit montrer des « Z »")
	for b in arbre().get_nodes_in_group("bulles_emote"):
		b.free()
	p._avant_emote = 0.0
	p.vivre_emotes(0.1)
	var zzz := _bulles(zone).filter(func(b): return b.symbole == "💤")
	egal(zzz.size(), 1, "Une bulle « Z » doit sortir de sa maison")
	if zzz.size() == 1:
		verifier(absf(zzz[0].position.x - p.position.x) < 1.0, "La bulle « Z » doit être au-dessus de sa porte")
	Horloge.regler(12.0)                                    # Midi : il se lève et va travailler.
	p._vivre_selon_horaire(0.1)                             # (il sort de chez lui)
	verifier(p.dedans == null and not p.dort, "À midi, il doit être sorti")
	egal(p.emote_de_vie(), "", "Le jour, au travail, pas de « Z »")
	_remettre()


# « ! » quand le héros passe en COURANT tout près (comme dans Pokémon) ; pas en marchant, pas de loin.
func test_surpris_si_on_court_pres() -> void:
	_preparer()
	var z := creer_zone()
	var p := _pnj(z, "Passant", Vector2i(5, 5))
	var heros := ajouter(z, Heros.new(), Vector2i(6, 6), HEROS) as Heros
	heros.en_mouvement = true                               # Le héros MARCHE à côté :
	heros.vitesse = Heros.VITESSE_MARCHE
	p.vivre_emotes(0.1)
	egal(_bulles(p).size(), 0, "Pas de surprise si le héros marche")
	heros.vitesse = Heros.VITESSE_COURSE                    # Il COURT à côté :
	p.vivre_emotes(0.1)
	var bulles := _bulles(p)
	egal(bulles.size(), 1, "Le héros qui court tout près doit surprendre le villageois")
	if bulles.size() == 1:
		egal(bulles[0].symbole, "!", "La surprise : un « ! »")
	verifier(p.regard == Vector2i.RIGHT or p.regard == Vector2i.DOWN, "Surpris, il doit se tourner vers le héros")
	for b in bulles:
		b.free()
	p.vivre_emotes(0.1)                                     # Encore : pas deux fois de suite.
	egal(_bulles(p).size(), 0, "Pas deux surprises de suite")
	var loin := _pnj(z, "Loin", Vector2i(15, 12))           # Un villageois LOIN du héros qui court :
	loin.vivre_emotes(0.1)
	egal(_bulles(loin).size(), 0, "Pas de surprise si le héros court loin")
	_remettre()


# Si « ! » ne peut pas s'afficher (bulle déjà là), le délai de surprise ne doit pas être consommé pour rien.
func test_surprise_pas_bloquee_si_bulle_deja_la() -> void:
	_preparer()
	var z := creer_zone()
	var p := _pnj(z, "Occupe", Vector2i(5, 5))
	var heros := ajouter(z, Heros.new(), Vector2i(6, 6), HEROS) as Heros
	heros.en_mouvement = true                               # Le héros court tout près.
	heros.vitesse = Heros.VITESSE_COURSE
	var deja := p.emote("♪", 1.0)                           # Une bulle est déjà affichée sur le PNJ :
	p.vivre_emotes(0.1)                                     # « ! » ne peut pas s'afficher.
	deja.free()                                             # La bulle disparaît...
	p.vivre_emotes(0.1)                                     # ... il doit pouvoir être surpris tout de suite après.
	var bulles := _bulles(p)
	egal(bulles.size(), 1, "La surprise ne doit pas être bloquée si « ! » n'a pas pu s'afficher")
	if bulles.size() == 1:
		egal(bulles[0].symbole, "!", "La surprise affichée ensuite doit être « ! »")
	_remettre()


# La quête de démonstration : Aldren (« ! » doré) → Léna (« ! » gris puis doré) → l'épouvantail → Léna (« ? » doré) → cœur.
func test_quete_demo_marqueurs() -> void:
	_preparer()
	egal(Emotes.marqueur_de("Maître Aldren"), "mission", "Au début, Aldren a un « ! » doré")
	egal(Emotes.marqueur_de("Léna"), "plus_tard", "Au début, Léna a un « ! » gris")
	verifier(not Emotes.paroles("Maître Aldren").is_empty(), "Aldren doit parler de la mission")
	Emotes.apres_discussion("Maître Aldren")                 # On a parlé à Aldren :
	egal(Emotes.marqueur_de("Maître Aldren"), "", "Après lui avoir parlé, le « ! » d'Aldren disparaît")
	egal(Emotes.marqueur_de("Léna"), "mission", "Puis Léna a un « ! » doré")
	Emotes.apres_discussion("Léna")
	egal(Emotes.marqueur_de("Léna"), "", "Après avoir parlé à Léna, son « ! » disparaît")
	var z := creer_zone()                                   # On regarde l'épouvantail (un décor avec le souvenir « chapeau ») :
	var epouvantail := Decor.poser(z, "epouvantail", Vector2i(3, 3), 0, true)
	epouvantail.souvenir = "chapeau"
	epouvantail.texte()
	egal(Emotes.marqueur_de("Léna"), "rendre", "Après avoir vu le chapeau, Léna a un « ? » doré")
	egal(Emotes.apres_discussion("Léna"), "♥", "Léna remercie avec un cœur")
	egal(Emotes.marqueur_de("Léna"), "", "La quête finie : plus de marqueur")
	verifier(Emotes.souvenirs.get("chapeau_rendu", false), "La quête doit être notée comme finie")
	# Le villageois : ses répliques de quête, puis la quête avance à la fin de la discussion.
	Emotes.reinitialiser()
	var aldren := _pnj(z, "Maître Aldren", Vector2i(8, 8))
	egal(aldren.repliques_pour(null), Emotes.PAROLES_MARQUEUR["Maître Aldren"]["mission"], "Aldren doit dire ses répliques de mission")
	aldren.fin_de_discussion()
	egal(aldren.marqueur, "", "Après la discussion, le marqueur d'Aldren doit disparaître")
	_remettre()
