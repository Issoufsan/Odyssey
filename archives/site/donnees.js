// Fichier fabriqué par outils/fabriquer_site.py : ne pas modifier à la main (il sera remplacé).
const DONNEES = {
 "fabrique_le": "05/12/2026 à 00:22",
 "version_actuelle": "0.1",
 "versions": [
  {
   "numero": "0.1",
   "nom": "Valcreux vivant",
   "description": "Se promener dans Valcreux complet (village, champs et moulin, lisière), jour/nuit, villageois avec horaires, parler (dialogues simples), entrer dans les bâtiments importants.",
   "etat": "encours"
  },
  {
   "numero": "0.2",
   "nom": "Le réveil",
   "description": "Créateur de personnage, ouverture (le ciel qui se fend), la journée au village (étapes 1 à 3 du prologue).",
   "etat": "afaire"
  },
  {
   "numero": "0.3",
   "nom": "La Crypte",
   "description": "Bois des Murmures, la Crypte, combat de base, piège de Kael, cœur de verre, le Système, Sept, le Gardien (étapes 4 à 9).",
   "etat": "afaire"
  },
  {
   "numero": "0.4",
   "nom": "Le retour",
   "description": "Fin du prologue (étape 10), sauvegarde, journal de quêtes, boutiques, sac qui grandit.",
   "etat": "afaire"
  },
  {
   "numero": "0.5",
   "nom": "La Guilde",
   "description": "Vieille Route, quartier de la Guilde à Hautegarde, rang Fer, Lysa, 1re Brèche en équipe.",
   "etat": "afaire"
  },
  {
   "numero": "1.0",
   "nom": "Version 1",
   "description": "Gorn et ses gobelins (mini-boss), tout est peaufiné (sons, musiques, effets).",
   "etat": "afaire"
  }
 ],
 "etapes": [
  {
   "etat": "afaire",
   "texte": "Suis la conception ### Le jeu ###",
   "section": "🔨 MAINTENANT (prochaine étape) — le monde ouvert",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "1. Bible narrative v1 (`bible/01_monde.md`, `02_personnages.md`, `03_scenario.md`), relue et commentée.",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "2. Graphe interactif : `bible/graphe.html` (ouvrir avec Edge/Chrome), tableaux `bible/tableaux/noeuds.csv` et `liens.csv`.",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "encours",
   "texte": "3. Sons et musiques : recherche de packs gratuits en cours (`recherche/sons.md`).",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "encours",
   "texte": "4. Recherche de packs graphiques LPC en cours (`recherche/graphismes.md`).",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "encours",
   "texte": "5. (ancienne version archivée dans `archives/version_1`) Nouveau moteur — fait : projet, clavier+manette, zoom réglable, déplacement fluide 165 Hz, course (Maj), carte d'essai. Reste : déplacement fluide, cartes avec éditeur, PNJ, dialogues.",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Tests automatiques : `lancer_tests.bat` (double-clic) → 27 tests (dessins, déplacement à 30-240 Hz, collisions, ordre d'affichage, touches AZERTY/manette, zoom, performance). Chaque ancien bug a son test, vérifié en le remettant exprès. **Règle : tous les tests passent avant chaque étape.**",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Passages entre zones (fondu court, écran de chargement pour les longs trajets, le héros ne peut pas bouger pendant) + jour/nuit (1 journée = 24 min réelles, lumière douce, lanternes/fenêtres allumées la nuit, intérieurs à lumière fixe). Touche F1 (test) : +2 heures. Tests : 38.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Maisons (assemblage LPC, portes à la bonne hauteur, toit transparent, fenêtres allumées la nuit). Lumières de nuit, lune, nom du lieu. Tests : 52.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Valcreux (zone 1/3) construite : chemins aux bords naturels, ruisseau et pont, 13 maisons, ~400 décors (forêt, potagers, cimetière, forge, marché, lampadaires), nuit éclairée. Tests : 67 (dont : tout est accessible à pied depuis chez Aldren).",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Interactions : E pour parler aux villageois (boîte de dialogue, texte lettre par lettre, clic souris), lire les panneaux, frapper aux portes fermées ; on entre en marchant dans une porte ouverte ; « E » d'aide au-dessus de ce qu'on peut utiliser. Pont refait (la rambarde de devant passe devant le héros). Chaque sortie a un chemin de retour.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "**Carte de test (« bac à sable »)** : F2 pour y aller, F3 pour revenir à Valcreux. Règle : chaque nouvelle fonction est d'abord testée là (à la main + tests automatiques), puis ajoutée au jeu. Tests : 76.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Suivi du temps passé : `SUIVI_TEMPS.md` (calculé par `outils/suivi_temps.py`).",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "Intérieurs des 6 bâtiments (Aldren, boulangerie, auberge, chapelle, forge, échoppe) : on y entre en marchant dans la porte. Pont aligné avec le chemin. Sauvegarde GitHub privée (Issoufsan/Odyssey).",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "**Captures automatiques** (`lancer_captures.bat`) : photographie tout le jeu (cartes, portes, ponts, sorties, intérieurs, jour et nuit) dans `captures/` ; un agent IA les vérifie avant chaque test du joueur.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "fait",
   "texte": "(2026-12-05) Portes et sorties avec **E** + **bandeau** (nom du lieu / destination avant de partir) ; habitants dans les 6 bâtiments (on leur parle à travers le comptoir) ; objets à regarder ; **lit = dormir** (Oui/Non, réveil à 7 h) ; boîte de dialogue avec choix (clavier + souris) ; pont découpé pixel par pixel ; `CLAUDE.md` (liste de vérification permanente) + `outils/verifier.sh`. Tests : 92.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "encours",
   "texte": "Version 0.1 « Valcreux vivant » en cours : champs/moulin, lisière, villageois avec horaires.",
   "section": "Étapes",
   "sous": true
  },
  {
   "etat": "afaire",
   "texte": "6. Créateur de personnage, dialogues, Système (niveaux, stats, 1res compétences), combat de base — seulement ce que demande la version 1.",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "afaire",
   "texte": "7. **Version 1** : prologue jouable + début du chapitre 1 (voir « OBJECTIF ACTUEL »). Le reste du Val d'Aube après.",
   "section": "Étapes",
   "sous": false
  },
  {
   "etat": "afaire",
   "texte": "Suit la conception du ### jeu, realise un jeu complet, la suite je deciderais ce qu'il faut modifier et changer, que tu as mal fait et des bugs etc",
   "section": "⬜ ENSUITE",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Déplacement case par case, fluide (2 pixels par image, comme les vieux Pokémon).",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Village de Valcreux : 8 habitants avec horaires, métiers, caractères.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Villageois vivants : ils se parlent (bulles), se saluent, s'abritent de la pluie.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Dialogues avec 1 à 6 choix, mémoire (ton prénom, insultes, confidences), rumeurs, témoins, villageois qui viennent te parler.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "2 petites missions : la lettre de Bram, le chapeau de Léna.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Touche E pour interagir, indiquée au-dessus des gens et des objets.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "5 cœurs, pièces, heure et météo en haut à droite.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Sac : 2 armes + 4 objets (touche I).",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "7 armes avec chacune 4 attaques.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Combat au tour par tour : choix de la cible, critiques, effets, butin, animations, transition avec zoom.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Rencontres : péage des gobelins, voleur du champ, meute de loups.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Météo qui change (pluie, orage, brouillard) et cycle jour / nuit.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Effets de caméra (tremblements, zooms).",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Menu de lancement, menu pause, paramètres (dont taille des textes).",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Écrans de chargement amusants.",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  },
  {
   "etat": "fait",
   "texte": "Tableaux modifiables dans Excel (donnees/tableaux/) : objets, armes, ennemis, réglages, météo, villageois...",
   "section": "✅ DÉJÀ FAIT",
   "sous": false
  }
 ],
 "temps": {
  "total_texte": "8 h 50",
  "total_minutes": 530,
  "jours": [
   {
    "jour": "03/12/2026",
    "seances": "11:10–11:29, 11:59–12:56, 13:49–14:13, 15:07–15:33, 16:20–16:26, 17:36–17:39",
    "texte": "2 h 15",
    "minutes": 135
   },
   {
    "jour": "04/12/2026",
    "seances": "11:02–12:26, 13:59–14:24, 19:22–00:08",
    "texte": "6 h 34",
    "minutes": 394
   }
  ]
 },
 "commits": [
  {
   "date": "05/12/2026 00:21",
   "message": "Contrôle automatique : chargement de tous les scripts (utilisé par le hook de Claude Code)"
  },
  {
   "date": "05/12/2026 00:16",
   "message": "Corrections des captures : un seul E, chapelle visible, forgeron, lampadaires (lumière chaude, pas sur les rochers), arrivées"
  },
  {
   "date": "05/12/2026 00:08",
   "message": "Portes et sorties avec E + bandeau, habitants des intérieurs, objets à regarder, dormir, choix dans les dialogues, pont pixel par pixel, CLAUDE.md"
  },
  {
   "date": "04/12/2026 23:43",
   "message": "Corrections des captures : objets superposés interdits (+2 tests), fenêtres de nuit, pièces centrées, charbon, zones provisoires"
  },
  {
   "date": "04/12/2026 23:21",
   "message": "Intérieurs des 6 bâtiments, pont aligné, caméra des petites pièces, captures automatiques"
  },
  {
   "date": "04/12/2026 23:03",
   "message": "Interactions (dialogues, panneaux, portes), carte de test, pont corrigé, retours des sorties, suivi du temps"
  },
  {
   "date": "04/12/2026 22:35",
   "message": "Odyssey : moteur, tests automatiques, passages entre zones, jour/nuit, maisons, décors, Valcreux (zone 1/3)"
  }
 ],
 "tests": {
  "total": 92,
  "reussis": 92,
  "echoues": 0,
  "date": "05/12/2026 00:15",
  "rates": []
 },
 "captures": [
  {
   "nom": "interieur_auberge",
   "miniature": "images/captures/interieur_auberge.jpg",
   "grande": "../captures/interieur_auberge.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "auberge",
   "legende": "Intérieur : Auberge « La Lanterne Basse »"
  },
  {
   "nom": "interieur_bac_a_sable_interieur",
   "miniature": "images/captures/interieur_bac_a_sable_interieur.jpg",
   "grande": "../captures/interieur_bac_a_sable_interieur.png",
   "groupe": "bac_a_sable",
   "moment": "",
   "cle": "bac_a_sable_interieur",
   "legende": "Intérieur : Intérieur de test"
  },
  {
   "nom": "interieur_boulangerie",
   "miniature": "images/captures/interieur_boulangerie.jpg",
   "grande": "../captures/interieur_boulangerie.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "boulangerie",
   "legende": "Intérieur : Boulangerie de Mère Odile"
  },
  {
   "nom": "interieur_chapelle",
   "miniature": "images/captures/interieur_chapelle.jpg",
   "grande": "../captures/interieur_chapelle.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "chapelle",
   "legende": "Intérieur : Chapelle de l'Aube"
  },
  {
   "nom": "interieur_echoppe",
   "miniature": "images/captures/interieur_echoppe.jpg",
   "grande": "../captures/interieur_echoppe.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "echoppe",
   "legende": "Intérieur : Échoppe de Tessa"
  },
  {
   "nom": "interieur_forge",
   "miniature": "images/captures/interieur_forge.jpg",
   "grande": "../captures/interieur_forge.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "forge",
   "legende": "Intérieur : Forge de Brunn"
  },
  {
   "nom": "interieur_maison_aldren",
   "miniature": "images/captures/interieur_maison_aldren.jpg",
   "grande": "../captures/interieur_maison_aldren.png",
   "groupe": "interieurs",
   "moment": "",
   "cle": "maison_aldren",
   "legende": "Intérieur : Chez Maître Aldren"
  },
  {
   "nom": "jour_bac_a_sable_pont",
   "miniature": "images/captures/jour_bac_a_sable_pont.jpg",
   "grande": "../captures/jour_bac_a_sable_pont.png",
   "groupe": "bac_a_sable",
   "moment": "jour",
   "cle": "bac_a_sable_pont",
   "legende": "Sur le pont"
  },
  {
   "nom": "jour_bac_a_sable_porte_12_8",
   "miniature": "images/captures/jour_bac_a_sable_porte_12_8.jpg",
   "grande": "../captures/jour_bac_a_sable_porte_12_8.png",
   "groupe": "bac_a_sable",
   "moment": "jour",
   "cle": "bac_a_sable_porte_12_8",
   "legende": "Devant une porte fermée (12, 8)"
  },
  {
   "nom": "jour_bac_a_sable_porte_6_8",
   "miniature": "images/captures/jour_bac_a_sable_porte_6_8.jpg",
   "grande": "../captures/jour_bac_a_sable_porte_6_8.png",
   "groupe": "bac_a_sable",
   "moment": "jour",
   "cle": "bac_a_sable_porte_6_8",
   "legende": "Devant la porte : Maison ouverte (test)"
  },
  {
   "nom": "jour_bac_a_sable_sortie_VersPrairie",
   "miniature": "images/captures/jour_bac_a_sable_sortie_VersPrairie.jpg",
   "grande": "../captures/jour_bac_a_sable_sortie_VersPrairie.png",
   "groupe": "bac_a_sable",
   "moment": "jour",
   "cle": "bac_a_sable_sortie_VersPrairie",
   "legende": "Sortie vers : La Prairie (test)"
  },
  {
   "nom": "jour_provisoire_champs_sortie_VersValcreux",
   "miniature": "images/captures/jour_provisoire_champs_sortie_VersValcreux.jpg",
   "grande": "../captures/jour_provisoire_champs_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "jour",
   "cle": "provisoire_champs_sortie_VersValcreux",
   "legende": "Champs (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "jour_provisoire_lisiere_sortie_VersValcreux",
   "miniature": "images/captures/jour_provisoire_lisiere_sortie_VersValcreux.jpg",
   "grande": "../captures/jour_provisoire_lisiere_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "jour",
   "cle": "provisoire_lisiere_sortie_VersValcreux",
   "legende": "Lisière (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "jour_provisoire_route_sortie_VersValcreux",
   "miniature": "images/captures/jour_provisoire_route_sortie_VersValcreux.jpg",
   "grande": "../captures/jour_provisoire_route_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "jour",
   "cle": "provisoire_route_sortie_VersValcreux",
   "legende": "Vieille Route (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "jour_valcreux_pont",
   "miniature": "images/captures/jour_valcreux_pont.jpg",
   "grande": "../captures/jour_valcreux_pont.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_pont",
   "legende": "Sur le pont"
  },
  {
   "nom": "jour_valcreux_porte_21_16",
   "miniature": "images/captures/jour_valcreux_porte_21_16.jpg",
   "grande": "../captures/jour_valcreux_porte_21_16.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_21_16",
   "legende": "Devant la porte : Boulangerie de Mère Odile"
  },
  {
   "nom": "jour_valcreux_porte_21_28",
   "miniature": "images/captures/jour_valcreux_porte_21_28.jpg",
   "grande": "../captures/jour_valcreux_porte_21_28.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_21_28",
   "legende": "Devant la porte : Échoppe de Tessa"
  },
  {
   "nom": "jour_valcreux_porte_26_16",
   "miniature": "images/captures/jour_valcreux_porte_26_16.jpg",
   "grande": "../captures/jour_valcreux_porte_26_16.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_26_16",
   "legende": "Devant une porte fermée (26, 16)"
  },
  {
   "nom": "jour_valcreux_porte_27_36",
   "miniature": "images/captures/jour_valcreux_porte_27_36.jpg",
   "grande": "../captures/jour_valcreux_porte_27_36.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_27_36",
   "legende": "Devant une porte fermée (27, 36)"
  },
  {
   "nom": "jour_valcreux_porte_33_28",
   "miniature": "images/captures/jour_valcreux_porte_33_28.jpg",
   "grande": "../captures/jour_valcreux_porte_33_28.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_33_28",
   "legende": "Devant la porte : Forge de Brunn"
  },
  {
   "nom": "jour_valcreux_porte_34_19",
   "miniature": "images/captures/jour_valcreux_porte_34_19.jpg",
   "grande": "../captures/jour_valcreux_porte_34_19.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_34_19",
   "legende": "Devant la porte : Auberge « La Lanterne Basse »"
  },
  {
   "nom": "jour_valcreux_porte_39_28",
   "miniature": "images/captures/jour_valcreux_porte_39_28.jpg",
   "grande": "../captures/jour_valcreux_porte_39_28.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_39_28",
   "legende": "Devant une porte fermée (39, 28)"
  },
  {
   "nom": "jour_valcreux_porte_40_15",
   "miniature": "images/captures/jour_valcreux_porte_40_15.jpg",
   "grande": "../captures/jour_valcreux_porte_40_15.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_40_15",
   "legende": "Devant la porte : Chapelle de l'Aube"
  },
  {
   "nom": "jour_valcreux_porte_45_19",
   "miniature": "images/captures/jour_valcreux_porte_45_19.jpg",
   "grande": "../captures/jour_valcreux_porte_45_19.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_45_19",
   "legende": "Devant une porte fermée (45, 19)"
  },
  {
   "nom": "jour_valcreux_porte_45_28",
   "miniature": "images/captures/jour_valcreux_porte_45_28.jpg",
   "grande": "../captures/jour_valcreux_porte_45_28.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_45_28",
   "legende": "Devant une porte fermée (45, 28)"
  },
  {
   "nom": "jour_valcreux_porte_49_28",
   "miniature": "images/captures/jour_valcreux_porte_49_28.jpg",
   "grande": "../captures/jour_valcreux_porte_49_28.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_49_28",
   "legende": "Devant une porte fermée (49, 28)"
  },
  {
   "nom": "jour_valcreux_porte_51_19",
   "miniature": "images/captures/jour_valcreux_porte_51_19.jpg",
   "grande": "../captures/jour_valcreux_porte_51_19.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_51_19",
   "legende": "Devant une porte fermée (51, 19)"
  },
  {
   "nom": "jour_valcreux_porte_6_15",
   "miniature": "images/captures/jour_valcreux_porte_6_15.jpg",
   "grande": "../captures/jour_valcreux_porte_6_15.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_porte_6_15",
   "legende": "Devant la porte : Chez Maître Aldren"
  },
  {
   "nom": "jour_valcreux_sortie_VersChamps",
   "miniature": "images/captures/jour_valcreux_sortie_VersChamps.jpg",
   "grande": "../captures/jour_valcreux_sortie_VersChamps.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_sortie_VersChamps",
   "legende": "Sortie vers : Champs et moulin"
  },
  {
   "nom": "jour_valcreux_sortie_VersHautegarde",
   "miniature": "images/captures/jour_valcreux_sortie_VersHautegarde.jpg",
   "grande": "../captures/jour_valcreux_sortie_VersHautegarde.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_sortie_VersHautegarde",
   "legende": "Sortie vers : La Vieille Route (vers Hautegarde)"
  },
  {
   "nom": "jour_valcreux_sortie_VersLisiere",
   "miniature": "images/captures/jour_valcreux_sortie_VersLisiere.jpg",
   "grande": "../captures/jour_valcreux_sortie_VersLisiere.png",
   "groupe": "valcreux",
   "moment": "jour",
   "cle": "valcreux_sortie_VersLisiere",
   "legende": "Sortie vers : La Lisière"
  },
  {
   "nom": "nuit_bac_a_sable_pont",
   "miniature": "images/captures/nuit_bac_a_sable_pont.jpg",
   "grande": "../captures/nuit_bac_a_sable_pont.png",
   "groupe": "bac_a_sable",
   "moment": "nuit",
   "cle": "bac_a_sable_pont",
   "legende": "Sur le pont"
  },
  {
   "nom": "nuit_bac_a_sable_porte_12_8",
   "miniature": "images/captures/nuit_bac_a_sable_porte_12_8.jpg",
   "grande": "../captures/nuit_bac_a_sable_porte_12_8.png",
   "groupe": "bac_a_sable",
   "moment": "nuit",
   "cle": "bac_a_sable_porte_12_8",
   "legende": "Devant une porte fermée (12, 8)"
  },
  {
   "nom": "nuit_bac_a_sable_porte_6_8",
   "miniature": "images/captures/nuit_bac_a_sable_porte_6_8.jpg",
   "grande": "../captures/nuit_bac_a_sable_porte_6_8.png",
   "groupe": "bac_a_sable",
   "moment": "nuit",
   "cle": "bac_a_sable_porte_6_8",
   "legende": "Devant la porte : Maison ouverte (test)"
  },
  {
   "nom": "nuit_bac_a_sable_sortie_VersPrairie",
   "miniature": "images/captures/nuit_bac_a_sable_sortie_VersPrairie.jpg",
   "grande": "../captures/nuit_bac_a_sable_sortie_VersPrairie.png",
   "groupe": "bac_a_sable",
   "moment": "nuit",
   "cle": "bac_a_sable_sortie_VersPrairie",
   "legende": "Sortie vers : La Prairie (test)"
  },
  {
   "nom": "nuit_provisoire_champs_sortie_VersValcreux",
   "miniature": "images/captures/nuit_provisoire_champs_sortie_VersValcreux.jpg",
   "grande": "../captures/nuit_provisoire_champs_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "nuit",
   "cle": "provisoire_champs_sortie_VersValcreux",
   "legende": "Champs (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "nuit_provisoire_lisiere_sortie_VersValcreux",
   "miniature": "images/captures/nuit_provisoire_lisiere_sortie_VersValcreux.jpg",
   "grande": "../captures/nuit_provisoire_lisiere_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "nuit",
   "cle": "provisoire_lisiere_sortie_VersValcreux",
   "legende": "Lisière (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "nuit_provisoire_route_sortie_VersValcreux",
   "miniature": "images/captures/nuit_provisoire_route_sortie_VersValcreux.jpg",
   "grande": "../captures/nuit_provisoire_route_sortie_VersValcreux.png",
   "groupe": "provisoire",
   "moment": "nuit",
   "cle": "provisoire_route_sortie_VersValcreux",
   "legende": "Vieille Route (provisoire) — Sortie vers : Valcreux"
  },
  {
   "nom": "nuit_valcreux_pont",
   "miniature": "images/captures/nuit_valcreux_pont.jpg",
   "grande": "../captures/nuit_valcreux_pont.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_pont",
   "legende": "Sur le pont"
  },
  {
   "nom": "nuit_valcreux_porte_21_16",
   "miniature": "images/captures/nuit_valcreux_porte_21_16.jpg",
   "grande": "../captures/nuit_valcreux_porte_21_16.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_21_16",
   "legende": "Devant la porte : Boulangerie de Mère Odile"
  },
  {
   "nom": "nuit_valcreux_porte_21_28",
   "miniature": "images/captures/nuit_valcreux_porte_21_28.jpg",
   "grande": "../captures/nuit_valcreux_porte_21_28.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_21_28",
   "legende": "Devant la porte : Échoppe de Tessa"
  },
  {
   "nom": "nuit_valcreux_porte_26_16",
   "miniature": "images/captures/nuit_valcreux_porte_26_16.jpg",
   "grande": "../captures/nuit_valcreux_porte_26_16.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_26_16",
   "legende": "Devant une porte fermée (26, 16)"
  },
  {
   "nom": "nuit_valcreux_porte_27_36",
   "miniature": "images/captures/nuit_valcreux_porte_27_36.jpg",
   "grande": "../captures/nuit_valcreux_porte_27_36.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_27_36",
   "legende": "Devant une porte fermée (27, 36)"
  },
  {
   "nom": "nuit_valcreux_porte_33_28",
   "miniature": "images/captures/nuit_valcreux_porte_33_28.jpg",
   "grande": "../captures/nuit_valcreux_porte_33_28.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_33_28",
   "legende": "Devant la porte : Forge de Brunn"
  },
  {
   "nom": "nuit_valcreux_porte_34_19",
   "miniature": "images/captures/nuit_valcreux_porte_34_19.jpg",
   "grande": "../captures/nuit_valcreux_porte_34_19.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_34_19",
   "legende": "Devant la porte : Auberge « La Lanterne Basse »"
  },
  {
   "nom": "nuit_valcreux_porte_39_28",
   "miniature": "images/captures/nuit_valcreux_porte_39_28.jpg",
   "grande": "../captures/nuit_valcreux_porte_39_28.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_39_28",
   "legende": "Devant une porte fermée (39, 28)"
  },
  {
   "nom": "nuit_valcreux_porte_40_15",
   "miniature": "images/captures/nuit_valcreux_porte_40_15.jpg",
   "grande": "../captures/nuit_valcreux_porte_40_15.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_40_15",
   "legende": "Devant la porte : Chapelle de l'Aube"
  },
  {
   "nom": "nuit_valcreux_porte_45_19",
   "miniature": "images/captures/nuit_valcreux_porte_45_19.jpg",
   "grande": "../captures/nuit_valcreux_porte_45_19.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_45_19",
   "legende": "Devant une porte fermée (45, 19)"
  },
  {
   "nom": "nuit_valcreux_porte_45_28",
   "miniature": "images/captures/nuit_valcreux_porte_45_28.jpg",
   "grande": "../captures/nuit_valcreux_porte_45_28.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_45_28",
   "legende": "Devant une porte fermée (45, 28)"
  },
  {
   "nom": "nuit_valcreux_porte_49_28",
   "miniature": "images/captures/nuit_valcreux_porte_49_28.jpg",
   "grande": "../captures/nuit_valcreux_porte_49_28.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_49_28",
   "legende": "Devant une porte fermée (49, 28)"
  },
  {
   "nom": "nuit_valcreux_porte_51_19",
   "miniature": "images/captures/nuit_valcreux_porte_51_19.jpg",
   "grande": "../captures/nuit_valcreux_porte_51_19.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_51_19",
   "legende": "Devant une porte fermée (51, 19)"
  },
  {
   "nom": "nuit_valcreux_porte_6_15",
   "miniature": "images/captures/nuit_valcreux_porte_6_15.jpg",
   "grande": "../captures/nuit_valcreux_porte_6_15.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_porte_6_15",
   "legende": "Devant la porte : Chez Maître Aldren"
  },
  {
   "nom": "nuit_valcreux_sortie_VersChamps",
   "miniature": "images/captures/nuit_valcreux_sortie_VersChamps.jpg",
   "grande": "../captures/nuit_valcreux_sortie_VersChamps.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_sortie_VersChamps",
   "legende": "Sortie vers : Champs et moulin"
  },
  {
   "nom": "nuit_valcreux_sortie_VersHautegarde",
   "miniature": "images/captures/nuit_valcreux_sortie_VersHautegarde.jpg",
   "grande": "../captures/nuit_valcreux_sortie_VersHautegarde.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_sortie_VersHautegarde",
   "legende": "Sortie vers : La Vieille Route (vers Hautegarde)"
  },
  {
   "nom": "nuit_valcreux_sortie_VersLisiere",
   "miniature": "images/captures/nuit_valcreux_sortie_VersLisiere.jpg",
   "grande": "../captures/nuit_valcreux_sortie_VersLisiere.png",
   "groupe": "valcreux",
   "moment": "nuit",
   "cle": "valcreux_sortie_VersLisiere",
   "legende": "Sortie vers : La Lisière"
  }
 ],
 "groupes": [
  {
   "id": "valcreux",
   "titre": "🏡 Valcreux (le village)",
   "aide": "Le village de départ, vu dehors."
  },
  {
   "id": "interieurs",
   "titre": "🕯️ Les intérieurs",
   "aide": "Les 6 bâtiments où l'on peut entrer."
  },
  {
   "id": "provisoire",
   "titre": "🚧 Zones provisoires",
   "aide": "Champs, lisière et route : pas encore construites, juste des cartes d'attente."
  },
  {
   "id": "bac_a_sable",
   "titre": "🧪 Bac à sable (carte de test)",
   "aide": "La carte où chaque nouvelle fonction est essayée avant d'aller dans le jeu."
  }
 ],
 "noeuds": [
  {
   "Identifiant": "heros",
   "Nom": "Le héros",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Terne (Sans-Talent) de 17 ans, créé par le joueur, muet. Porteur du Système.",
   "Secret": "non"
  },
  {
   "Identifiant": "heros_vide",
   "Nom": "Vide n° 7",
   "Type": "mystere",
   "Apparition": "Ch. 6",
   "Description": "Le héros est un Vide fabriqué par le Projet Réceptacle pour servir de corps à Séraphin.",
   "Secret": "oui"
  },
  {
   "Identifiant": "systeme",
   "Nom": "Le Système",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Fenêtres bleues : niveaux, stats, compétences, Rituels, Éveils. Sa voix change au fil du jeu.",
   "Secret": "non"
  },
  {
   "Identifiant": "metier",
   "Nom": "Le Métier à Dieux",
   "Type": "mystere",
   "Apparition": "Ch. 5",
   "Description": "La vraie nature du Système : machine d'Ascalon qui récolte l'essence des dieux. Monter de niveau tue les dieux.",
   "Secret": "oui"
  },
  {
   "Identifiant": "sept",
   "Nom": "Sept",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Écho née d'un Éclat de Sylve. Demande son prénom au héros. Sent les Éclats, entend les dieux pleurer.",
   "Secret": "non"
  },
  {
   "Identifiant": "lysa",
   "Nom": "Lysa Corvain",
   "Type": "personnage",
   "Apparition": "Ch. 1",
   "Description": "Archère rieuse. Espionne des Yeux de l'Aube. Trahit au ch. 4, arc de retrouvailles ensuite.",
   "Secret": "non"
  },
  {
   "Identifiant": "mirelle",
   "Nom": "Mirelle Aubépine",
   "Type": "personnage",
   "Apparition": "Ch. 2",
   "Description": "Érudite sarcastique, déchiffre l'ascalonien. Découvre la vérité sur le Système.",
   "Secret": "non"
  },
  {
   "Identifiant": "garrek",
   "Nom": "Garrek Main-de-Cendre",
   "Type": "personnage",
   "Apparition": "Ch. 4",
   "Description": "Varg ancien gladiateur, figure paternelle, cuisinier. Peut se sacrifier au ch. 5.",
   "Secret": "non"
  },
  {
   "Identifiant": "heloise",
   "Nom": "Héloïse de Valtheris",
   "Type": "personnage",
   "Apparition": "Ch. 3",
   "Description": "Princesse exilée pour avoir accusé l'Église. Compagne optionnelle, peut devenir reine.",
   "Secret": "non"
  },
  {
   "Identifiant": "kael",
   "Nom": "Kael Dorran",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Rival prodige. Abandonne le héros dans la Crypte. Devient Champion de l'Aube.",
   "Secret": "non"
  },
  {
   "Identifiant": "aldren",
   "Nom": "Maître Aldren",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Père adoptif, ancien Arpenteur boiteux. Connaît l'origine du héros. Tué fin ch. 1 (sauf quête secrète).",
   "Secret": "non"
  },
  {
   "Identifiant": "corwin",
   "Nom": "Corwin Halde",
   "Type": "personnage",
   "Apparition": "Ch. 1",
   "Description": "Grand-Maître de la Guilde, Arpenteur Astral. Enquête sur l'Église. Assassiné au ch. 3.",
   "Secret": "non"
  },
  {
   "Identifiant": "voyageur",
   "Nom": "Le Voyageur Gris",
   "Type": "personnage",
   "Apparition": "Prologue",
   "Description": "Vieillard conteur qui apparaît dans chaque région.",
   "Secret": "non"
  },
  {
   "Identifiant": "zephyrine_secret",
   "Nom": "Voyageur = Zéphyrine",
   "Type": "mystere",
   "Apparition": "Ch. 6",
   "Description": "Le Voyageur Gris est Zéphyrine, la Primordiale restée à demi consciente.",
   "Secret": "oui"
  },
  {
   "Identifiant": "amaelle",
   "Nom": "Sœur Amaëlle",
   "Type": "personnage",
   "Apparition": "Avant le jeu",
   "Description": "Prêtresse qui a volé le bébé héros pour le sauver. Ses 7 lettres sont cachées dans le monde.",
   "Secret": "non"
  },
  {
   "Identifiant": "seraphin",
   "Nom": "Séraphin",
   "Type": "antagoniste",
   "Apparition": "Ch. 1",
   "Description": "Grand Hiérophante de l'Église de l'Aube. Doux, souriant, aimable avec le héros.",
   "Secret": "non"
  },
  {
   "Identifiant": "ordo",
   "Nom": "Ordo Ascaris",
   "Type": "mystere",
   "Apparition": "Ch. 6",
   "Description": "Séraphin est le dernier Tisseur d'Ascalon, 1 100 ans. Veut devenir le dieu unique.",
   "Secret": "oui"
  },
  {
   "Identifiant": "lira",
   "Nom": "Lira Ascaris",
   "Type": "personnage",
   "Apparition": "Avant le jeu",
   "Description": "Fille d'Ordo, noyée par Vaëlis devenue folle. Origine de la haine d'Ordo envers les dieux.",
   "Secret": "oui"
  },
  {
   "Identifiant": "morvane",
   "Nom": "Morvane, la Reine Pâle",
   "Type": "antagoniste",
   "Apparition": "Ch. 7",
   "Description": "Liche des Terres Brisées. Crainte de tous. Garde le cœur du Métier. Ennemie ou alliée.",
   "Secret": "non"
  },
  {
   "Identifiant": "ilian",
   "Nom": "Ilian Mercaz",
   "Type": "antagoniste",
   "Apparition": "Ch. 3",
   "Description": "« Le Collectionneur », prince-marchand de la Ligue. Trafic d'Éclats et d'esclaves. Veut acheter Sept.",
   "Secret": "non"
  },
  {
   "Identifiant": "gorn",
   "Nom": "Gorn",
   "Type": "antagoniste",
   "Apparition": "Ch. 1",
   "Description": "Chef gobelin comique, puis menace réelle après avoir absorbé un Éclat volé.",
   "Secret": "non"
  },
  {
   "Identifiant": "cendrine",
   "Nom": "Mère Cendrine",
   "Type": "antagoniste",
   "Apparition": "Ch. 3",
   "Description": "Cheffe des Yeux de l'Aube, « mère » de Lysa. Boss au ch. 5.",
   "Secret": "non"
  },
  {
   "Identifiant": "prophete",
   "Nom": "Le Prophète Sans-Voix",
   "Type": "antagoniste",
   "Apparition": "Ch. 2",
   "Description": "Chef des Silencieux, veut ouvrir toutes les Brèches. Reflet inversé du héros.",
   "Secret": "non"
  },
  {
   "Identifiant": "aldemar",
   "Nom": "Roi Aldemar IV",
   "Type": "personnage",
   "Apparition": "Ch. 3",
   "Description": "Roi de Valtheris sous l'influence de l'Église. Meurt au ch. 7.",
   "Secret": "non"
  },
  {
   "Identifiant": "ithriel",
   "Nom": "Doyenne Ithriel",
   "Type": "personnage",
   "Apparition": "Ch. 2",
   "Description": "Cheffe du Concile Sylvan, mémoire de « l'avant ».",
   "Secret": "non"
  },
  {
   "Identifiant": "durgan",
   "Nom": "Thane Durgan Pierrefer",
   "Type": "personnage",
   "Apparition": "Ch. 3",
   "Description": "Chef Korrish face à son frère qui veut vendre les mines.",
   "Secret": "non"
  },
  {
   "Identifiant": "rasha",
   "Nom": "Khane Rasha des Sables",
   "Type": "personnage",
   "Apparition": "Ch. 4",
   "Description": "Unificatrice des clans Vargs contre l'esclavage.",
   "Secret": "non"
  },
  {
   "Identifiant": "aurel",
   "Nom": "Aurel",
   "Type": "dieu",
   "Apparition": "Ch. 7",
   "Description": "Primordial de la Lumière et de l'Ordre. Son cœur est enchaîné sous Aubenor.",
   "Secret": "non"
  },
  {
   "Identifiant": "sylve",
   "Nom": "Sylve",
   "Type": "dieu",
   "Apparition": "Prologue",
   "Description": "Primordiale de la Vie et des forêts. A créé Sept.",
   "Secret": "non"
  },
  {
   "Identifiant": "nyxa",
   "Nom": "Nyxa",
   "Type": "dieu",
   "Apparition": "Ch. 2",
   "Description": "Primordiale de la Nuit et des rêves.",
   "Secret": "non"
  },
  {
   "Identifiant": "korrun",
   "Nom": "Korrun",
   "Type": "dieu",
   "Apparition": "Ch. 3",
   "Description": "Primordial de la Pierre et de la Forge.",
   "Secret": "non"
  },
  {
   "Identifiant": "ishkar",
   "Nom": "Ishkar",
   "Type": "dieu",
   "Apparition": "Ch. 4",
   "Description": "Primordial de la Flamme et de la Volonté.",
   "Secret": "non"
  },
  {
   "Identifiant": "vaelis",
   "Nom": "Vaëlis",
   "Type": "dieu",
   "Apparition": "Ch. 5",
   "Description": "Primordiale des Eaux et de la Mémoire.",
   "Secret": "non"
  },
  {
   "Identifiant": "zephyrine",
   "Nom": "Zéphyrine",
   "Type": "dieu",
   "Apparition": "Ch. 6",
   "Description": "Primordiale des Vents et de la Liberté.",
   "Secret": "non"
  },
  {
   "Identifiant": "eglise",
   "Nom": "Église de l'Aube",
   "Type": "faction",
   "Apparition": "Prologue",
   "Description": "Officiellement : purifier le monde. En vrai : récolter les Éclats pour Séraphin.",
   "Secret": "non"
  },
  {
   "Identifiant": "yeux",
   "Nom": "Les Yeux de l'Aube",
   "Type": "faction",
   "Apparition": "Ch. 1",
   "Description": "Espions et assassins secrets de l'Église.",
   "Secret": "oui"
  },
  {
   "Identifiant": "guilde",
   "Nom": "Guilde des Arpenteurs",
   "Type": "faction",
   "Apparition": "Prologue",
   "Description": "Explore et ferme les Brèches. Rangs Fer à Astral. Divisée.",
   "Secret": "non"
  },
  {
   "Identifiant": "valtheris",
   "Nom": "Royaume de Valtheris",
   "Type": "faction",
   "Apparition": "Prologue",
   "Description": "Royaume humain, capitale Aubenor.",
   "Secret": "non"
  },
  {
   "Identifiant": "concile",
   "Nom": "Concile Sylvan",
   "Type": "faction",
   "Apparition": "Ch. 2",
   "Description": "Peuple des forêts, méfiant.",
   "Secret": "non"
  },
  {
   "Identifiant": "korrish",
   "Nom": "Empire Korrish",
   "Type": "faction",
   "Apparition": "Ch. 3",
   "Description": "Nains des montagnes, guerre civile qui couve.",
   "Secret": "non"
  },
  {
   "Identifiant": "clans",
   "Nom": "Clans de Sahr'Ka",
   "Type": "faction",
   "Apparition": "Ch. 4",
   "Description": "Vargs nomades.",
   "Secret": "non"
  },
  {
   "Identifiant": "ligue",
   "Nom": "Ligue Marchande",
   "Type": "faction",
   "Apparition": "Ch. 3",
   "Description": "Commerce et trafic d'Éclats.",
   "Secret": "non"
  },
  {
   "Identifiant": "cour_pale",
   "Nom": "Cour Pâle",
   "Type": "faction",
   "Apparition": "Ch. 7",
   "Description": "Les serviteurs de Morvane.",
   "Secret": "non"
  },
  {
   "Identifiant": "silencieux",
   "Nom": "Les Silencieux",
   "Type": "faction",
   "Apparition": "Ch. 2",
   "Description": "Culte fanatique des Brèches.",
   "Secret": "non"
  },
  {
   "Identifiant": "meche",
   "Nom": "La Mèche",
   "Type": "faction",
   "Apparition": "Ch. 1",
   "Description": "Réseau clandestin des Ternes (Sans-Talent).",
   "Secret": "non"
  },
  {
   "Identifiant": "r_val",
   "Nom": "Val d'Aube",
   "Type": "region",
   "Apparition": "Prologue",
   "Description": "Plaines, forêts, villages. Région de départ.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_brume",
   "Nom": "Tourbières d'Ombrebrume",
   "Type": "region",
   "Apparition": "Ch. 2",
   "Description": "Marais violets et brumes.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_korrun",
   "Nom": "Monts de Korrun",
   "Type": "region",
   "Apparition": "Ch. 3",
   "Description": "Montagnes, forges, cités souterraines.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_sahrka",
   "Nom": "Désert de Sahr'Ka",
   "Type": "region",
   "Apparition": "Ch. 4",
   "Description": "Dunes rouges, cités de grès, arène.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_cote",
   "Nom": "Côte des Souvenirs",
   "Type": "region",
   "Apparition": "Ch. 5",
   "Description": "Ports, phares, villes englouties.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_archipel",
   "Nom": "Archipel Céleste",
   "Type": "region",
   "Apparition": "Ch. 6",
   "Description": "Îles flottantes.",
   "Secret": "non"
  },
  {
   "Identifiant": "r_brisees",
   "Nom": "Terres Brisées et Aubenor",
   "Type": "region",
   "Apparition": "Ch. 7",
   "Description": "Ruines d'Ascalon et capitale.",
   "Secret": "non"
  },
  {
   "Identifiant": "valcreux",
   "Nom": "Valcreux",
   "Type": "lieu",
   "Apparition": "Prologue",
   "Description": "Village du héros.",
   "Secret": "non"
  },
  {
   "Identifiant": "pierrelune",
   "Nom": "Pierrelune",
   "Type": "lieu",
   "Apparition": "Ch. 1",
   "Description": "Village de carriers.",
   "Secret": "non"
  },
  {
   "Identifiant": "hautegarde",
   "Nom": "Hautegarde",
   "Type": "lieu",
   "Apparition": "Ch. 1",
   "Description": "Ville fortifiée, siège de la Guilde.",
   "Secret": "non"
  },
  {
   "Identifiant": "aubenor",
   "Nom": "Aubenor",
   "Type": "lieu",
   "Apparition": "Ch. 7",
   "Description": "Capitale blanche et dorée, bâtie sur la Cathédrale-Cœur.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_crypte",
   "Nom": "Crypte des Racines",
   "Type": "donjon",
   "Apparition": "Prologue",
   "Description": "Salle secrète du Système et cocon de Sept.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_mine",
   "Nom": "Mine Chantante",
   "Type": "donjon",
   "Apparition": "Ch. 1",
   "Description": "Galeries qui chantent des souvenirs de Sylve.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_breche_rouge",
   "Nom": "Brèche Rouge de Pierrelune",
   "Type": "donjon",
   "Apparition": "Ch. 1",
   "Description": "Rupture de donjon dans le village. Choix sauver / poursuivre.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_sommeil",
   "Nom": "Sommeil Profond",
   "Type": "donjon",
   "Apparition": "Ch. 2",
   "Description": "Donjon de rêve qui change selon tes peurs.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_forge",
   "Nom": "Forge Silencieuse",
   "Type": "donjon",
   "Apparition": "Ch. 3",
   "Description": "La forge éteinte de Korrun.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_arene",
   "Nom": "Arène Éternelle",
   "Type": "donjon",
   "Apparition": "Ch. 4",
   "Description": "Combats d'épreuves.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_archives",
   "Nom": "Archives Englouties",
   "Type": "donjon",
   "Apparition": "Ch. 5",
   "Description": "Bibliothèque d'Ascalon sous la mer.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_bastion",
   "Nom": "Bastion-Gris",
   "Type": "donjon",
   "Apparition": "Ch. 5",
   "Description": "Île-prison de l'Église.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_spirale",
   "Nom": "Spirale des Vents",
   "Type": "donjon",
   "Apparition": "Ch. 6",
   "Description": "Tour verticale.",
   "Secret": "non"
  },
  {
   "Identifiant": "d_cathedrale",
   "Nom": "Cathédrale-Cœur",
   "Type": "donjon",
   "Apparition": "Finale",
   "Description": "Sous Aubenor, le cœur enchaîné d'Aurel.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_gardien",
   "Nom": "Gardien Sans Visage",
   "Type": "boss",
   "Apparition": "Prologue",
   "Description": "Pleure avec une voix de femme en mourant.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_racines",
   "Nom": "Roi des Racines Pourries",
   "Type": "boss",
   "Apparition": "Ch. 1",
   "Description": "Treant infecté, cauchemar de Sylve.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_dame",
   "Nom": "Dame du Sommeil",
   "Type": "boss",
   "Apparition": "Ch. 2",
   "Description": "Fragment de Nyxa. Premier choix « ABSORBER ? ».",
   "Secret": "non"
  },
  {
   "Identifiant": "b_marteau",
   "Nom": "Marteau Sans Bras",
   "Type": "boss",
   "Apparition": "Ch. 3",
   "Description": "Armure animée par la colère de Korrun.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_ishkhan",
   "Nom": "Ishkhan, le Dernier Champion",
   "Type": "boss",
   "Apparition": "Ch. 4",
   "Description": "Guerrier-souvenir qui combat depuis mille ans.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_maree",
   "Nom": "La Marée qui se Souvient",
   "Type": "boss",
   "Apparition": "Ch. 5",
   "Description": "Vaëlis revivant le raz-de-marée.",
   "Secret": "non"
  },
  {
   "Identifiant": "b_roc",
   "Nom": "Le Roc Sans Ailes",
   "Type": "boss",
   "Apparition": "Ch. 6",
   "Description": "Oiseau-dieu enchaîné.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_prologue",
   "Nom": "Prologue : Sans-Talent",
   "Type": "chapitre",
   "Apparition": "Prologue",
   "Description": "La Crypte, le Système, Sept, le prénom.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_1",
   "Nom": "Chapitre 1 : Le Joueur",
   "Type": "chapitre",
   "Apparition": "Ch. 1",
   "Description": "Guilde, Lysa, Séraphin, Brèche Rouge, mort d'Aldren.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_2",
   "Nom": "Chapitre 2 : Ce que rêvent les dieux",
   "Type": "chapitre",
   "Apparition": "Ch. 2",
   "Description": "Mirelle, premier ABSORBER, les Silencieux.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_3",
   "Nom": "Chapitre 3 : La Forge Silencieuse",
   "Type": "chapitre",
   "Apparition": "Ch. 3",
   "Description": "Politique Korrish, Héloïse, mort de Corwin, Kael béni.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_4",
   "Nom": "Chapitre 4 : Sable et Trahison",
   "Type": "chapitre",
   "Apparition": "Ch. 4",
   "Description": "Garrek, Ilian, trahison de Lysa.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_5",
   "Nom": "Chapitre 5 : La Mer des Souvenirs",
   "Type": "chapitre",
   "Apparition": "Ch. 5",
   "Description": "Révélation n° 1, Bastion-Gris, sacrifice de Garrek.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_6",
   "Nom": "Chapitre 6 : Ce que le vent sait",
   "Type": "chapitre",
   "Apparition": "Ch. 6",
   "Description": "Révélation n° 2, duel contre Kael.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_7",
   "Nom": "Chapitre 7 : Les Terres Brisées",
   "Type": "chapitre",
   "Apparition": "Ch. 7",
   "Description": "Morvane, guerre à Aubenor, mort du roi.",
   "Secret": "non"
  },
  {
   "Identifiant": "c_finale",
   "Nom": "Finale : Le Métier à Dieux",
   "Type": "chapitre",
   "Apparition": "Finale",
   "Description": "Séraphin en 3 phases, choix final.",
   "Secret": "non"
  },
  {
   "Identifiant": "f_ascension",
   "Nom": "Fin : Ascension",
   "Type": "fin",
   "Apparition": "Finale",
   "Description": "Faim très haute, Sept absorbée. Le héros devient dieu unique.",
   "Secret": "oui"
  },
  {
   "Identifiant": "f_possession",
   "Nom": "Fin : Possession",
   "Type": "fin",
   "Apparition": "Finale",
   "Description": "Liens faibles. Séraphin prend le corps du héros.",
   "Secret": "oui"
  },
  {
   "Identifiant": "f_rupture",
   "Nom": "Fin : Rupture finale",
   "Type": "fin",
   "Apparition": "Finale",
   "Description": "Le Système est brisé, la magie disparaît.",
   "Secret": "oui"
  },
  {
   "Identifiant": "f_reveil",
   "Nom": "Fin : Réveil",
   "Type": "fin",
   "Apparition": "Finale",
   "Description": "Faim basse, Sept libre, Morvane alliée : les dieux renaissent.",
   "Secret": "oui"
  },
  {
   "Identifiant": "f_huitieme",
   "Nom": "Fin secrète : Le Huitième",
   "Type": "fin",
   "Apparition": "Finale",
   "Description": "Toutes les quêtes, lettres, armes Primordiales : le Métier devient gardien.",
   "Secret": "oui"
  },
  {
   "Identifiant": "q_lettre",
   "Nom": "La lettre jamais envoyée",
   "Type": "quete",
   "Apparition": "Ch. 1",
   "Description": "Un vieux soldat de Pierrelune et son fils.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_loup",
   "Nom": "Le loup blanc",
   "Type": "quete",
   "Apparition": "Ch. 1",
   "Description": "Épargner une louve qui reviendra au ch. 7.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_moine",
   "Nom": "Le moine qui ne veut pas se réveiller",
   "Type": "quete",
   "Apparition": "Ch. 2",
   "Description": "Le réveiller ou le laisser rêver.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_marteau",
   "Nom": "Le marteau du père",
   "Type": "quete",
   "Apparition": "Ch. 3",
   "Description": "Forger la première arme Exotique.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_frere",
   "Nom": "Le frère de l'arène",
   "Type": "quete",
   "Apparition": "Ch. 4",
   "Description": "Quête personnelle de Garrek.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_bouteille",
   "Nom": "La bouteille de 1 000 ans",
   "Type": "quete",
   "Apparition": "Ch. 5",
   "Description": "Dernière lettre de Lira : option unique face à Séraphin.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_meche",
   "Nom": "La Mèche",
   "Type": "quete",
   "Apparition": "Ch. 1",
   "Description": "Aider ou dénoncer le réseau des Ternes.",
   "Secret": "non"
  },
  {
   "Identifiant": "q_lettres",
   "Nom": "Les lettres d'Amaëlle",
   "Type": "quete",
   "Apparition": "Ch. 1",
   "Description": "7 lettres cachées qui racontent le Projet Réceptacle.",
   "Secret": "non"
  }
 ],
 "liens": [
  {
   "De": "heros",
   "Vers": "aldren",
   "Relation": "élevé par",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "sept",
   "Relation": "lien profond",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "systeme",
   "Relation": "porte",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "systeme",
   "Vers": "metier",
   "Relation": "est en réalité",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "heros",
   "Vers": "heros_vide",
   "Relation": "est en réalité",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "seraphin",
   "Vers": "ordo",
   "Relation": "est en réalité",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "voyageur",
   "Vers": "zephyrine_secret",
   "Relation": "est en réalité",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "zephyrine_secret",
   "Vers": "zephyrine",
   "Relation": "=",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "heros",
   "Vers": "lysa",
   "Relation": "amitié / romance",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "mirelle",
   "Relation": "amitié / romance",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "garrek",
   "Relation": "amitié",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "heloise",
   "Relation": "amitié / romance",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "kael",
   "Relation": "rival",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "kael",
   "Vers": "heros",
   "Relation": "abandonne dans la Crypte",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "lysa",
   "Vers": "yeux",
   "Relation": "espionne pour",
   "Apparition": "Ch. 4",
   "Secret": "oui"
  },
  {
   "De": "lysa",
   "Vers": "cendrine",
   "Relation": "« fille » de",
   "Apparition": "Ch. 4",
   "Secret": "oui"
  },
  {
   "De": "lysa",
   "Vers": "sept",
   "Relation": "livre à l'Église",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "cendrine",
   "Vers": "yeux",
   "Relation": "dirige",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "yeux",
   "Vers": "eglise",
   "Relation": "sert",
   "Apparition": "Ch. 3",
   "Secret": "oui"
  },
  {
   "De": "cendrine",
   "Vers": "corwin",
   "Relation": "assassine",
   "Apparition": "Ch. 3",
   "Secret": "oui"
  },
  {
   "De": "cendrine",
   "Vers": "aldren",
   "Relation": "fait tuer",
   "Apparition": "Ch. 1",
   "Secret": "oui"
  },
  {
   "De": "seraphin",
   "Vers": "eglise",
   "Relation": "dirige",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "seraphin",
   "Vers": "kael",
   "Relation": "bénit",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "seraphin",
   "Vers": "heros_vide",
   "Relation": "a créé",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "seraphin",
   "Vers": "aurel",
   "Relation": "enchaîne le cœur de",
   "Apparition": "Ch. 7",
   "Secret": "oui"
  },
  {
   "De": "ordo",
   "Vers": "lira",
   "Relation": "père de",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "vaelis",
   "Vers": "lira",
   "Relation": "a noyée",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "ordo",
   "Vers": "morvane",
   "Relation": "ancien amour / ennemie",
   "Apparition": "Ch. 7",
   "Secret": "oui"
  },
  {
   "De": "morvane",
   "Vers": "cour_pale",
   "Relation": "règne sur",
   "Apparition": "Ch. 7",
   "Secret": "non"
  },
  {
   "De": "morvane",
   "Vers": "metier",
   "Relation": "garde le cœur du",
   "Apparition": "Ch. 7",
   "Secret": "oui"
  },
  {
   "De": "amaelle",
   "Vers": "heros",
   "Relation": "a sauvé",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "amaelle",
   "Vers": "eglise",
   "Relation": "a fui",
   "Apparition": "Ch. 1",
   "Secret": "oui"
  },
  {
   "De": "aldren",
   "Vers": "amaelle",
   "Relation": "a promis de se taire pour",
   "Apparition": "Ch. 1",
   "Secret": "oui"
  },
  {
   "De": "sylve",
   "Vers": "sept",
   "Relation": "a créé",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "sept",
   "Vers": "metier",
   "Relation": "devait garder",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "garrek",
   "Vers": "ilian",
   "Relation": "hait",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "ilian",
   "Vers": "ligue",
   "Relation": "dirige",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "ilian",
   "Vers": "sept",
   "Relation": "veut acheter",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "gorn",
   "Vers": "heros",
   "Relation": "ennemi récurrent",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "prophete",
   "Vers": "silencieux",
   "Relation": "dirige",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "corwin",
   "Vers": "guilde",
   "Relation": "dirige",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "corwin",
   "Vers": "eglise",
   "Relation": "enquête sur",
   "Apparition": "Ch. 1",
   "Secret": "oui"
  },
  {
   "De": "kael",
   "Vers": "guilde",
   "Relation": "membre",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "heros",
   "Vers": "guilde",
   "Relation": "membre (rang Fer)",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "heloise",
   "Vers": "valtheris",
   "Relation": "princesse de",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "aldemar",
   "Vers": "valtheris",
   "Relation": "roi de",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "aldemar",
   "Vers": "heloise",
   "Relation": "a exilé",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "eglise",
   "Vers": "aldemar",
   "Relation": "manipule",
   "Apparition": "Ch. 3",
   "Secret": "oui"
  },
  {
   "De": "ithriel",
   "Vers": "concile",
   "Relation": "dirige",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "durgan",
   "Vers": "korrish",
   "Relation": "dirige",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "rasha",
   "Vers": "clans",
   "Relation": "dirige",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "garrek",
   "Vers": "clans",
   "Relation": "né dans",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "mirelle",
   "Vers": "metier",
   "Relation": "découvre",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "voyageur",
   "Vers": "heros",
   "Relation": "guide",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "sylve",
   "Vers": "r_val",
   "Relation": "liée à",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "nyxa",
   "Vers": "r_brume",
   "Relation": "liée à",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "korrun",
   "Vers": "r_korrun",
   "Relation": "lié à",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "ishkar",
   "Vers": "r_sahrka",
   "Relation": "lié à",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "vaelis",
   "Vers": "r_cote",
   "Relation": "liée à",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "zephyrine",
   "Vers": "r_archipel",
   "Relation": "liée à",
   "Apparition": "Ch. 6",
   "Secret": "non"
  },
  {
   "De": "aurel",
   "Vers": "r_brisees",
   "Relation": "lié à",
   "Apparition": "Ch. 7",
   "Secret": "non"
  },
  {
   "De": "valcreux",
   "Vers": "r_val",
   "Relation": "dans",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "pierrelune",
   "Vers": "r_val",
   "Relation": "dans",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "hautegarde",
   "Vers": "r_val",
   "Relation": "dans",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "aubenor",
   "Vers": "r_brisees",
   "Relation": "dans",
   "Apparition": "Ch. 7",
   "Secret": "non"
  },
  {
   "De": "d_crypte",
   "Vers": "r_val",
   "Relation": "dans",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "d_mine",
   "Vers": "r_val",
   "Relation": "dans",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "d_breche_rouge",
   "Vers": "pierrelune",
   "Relation": "à",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "d_sommeil",
   "Vers": "r_brume",
   "Relation": "dans",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "d_forge",
   "Vers": "r_korrun",
   "Relation": "dans",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "d_arene",
   "Vers": "r_sahrka",
   "Relation": "dans",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "d_archives",
   "Vers": "r_cote",
   "Relation": "dans",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "d_bastion",
   "Vers": "r_cote",
   "Relation": "dans",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "d_spirale",
   "Vers": "r_archipel",
   "Relation": "dans",
   "Apparition": "Ch. 6",
   "Secret": "non"
  },
  {
   "De": "d_cathedrale",
   "Vers": "aubenor",
   "Relation": "sous",
   "Apparition": "Finale",
   "Secret": "non"
  },
  {
   "De": "b_gardien",
   "Vers": "d_crypte",
   "Relation": "boss de",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "b_racines",
   "Vers": "d_breche_rouge",
   "Relation": "boss de",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "b_dame",
   "Vers": "d_sommeil",
   "Relation": "boss de",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "b_dame",
   "Vers": "nyxa",
   "Relation": "fragment de",
   "Apparition": "Ch. 2",
   "Secret": "oui"
  },
  {
   "De": "b_marteau",
   "Vers": "d_forge",
   "Relation": "boss de",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "b_ishkhan",
   "Vers": "d_arene",
   "Relation": "boss de",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "b_maree",
   "Vers": "d_archives",
   "Relation": "boss de",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "b_maree",
   "Vers": "vaelis",
   "Relation": "fragment de",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "b_roc",
   "Vers": "d_spirale",
   "Relation": "boss de",
   "Apparition": "Ch. 6",
   "Secret": "non"
  },
  {
   "De": "b_roc",
   "Vers": "zephyrine",
   "Relation": "fragment de",
   "Apparition": "Ch. 6",
   "Secret": "oui"
  },
  {
   "De": "b_racines",
   "Vers": "sylve",
   "Relation": "cauchemar de",
   "Apparition": "Ch. 1",
   "Secret": "oui"
  },
  {
   "De": "c_prologue",
   "Vers": "c_1",
   "Relation": "suite",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "c_1",
   "Vers": "c_2",
   "Relation": "suite",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "c_2",
   "Vers": "c_3",
   "Relation": "suite",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "c_3",
   "Vers": "c_4",
   "Relation": "suite",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "c_4",
   "Vers": "c_5",
   "Relation": "suite",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "c_5",
   "Vers": "c_6",
   "Relation": "suite",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "c_6",
   "Vers": "c_7",
   "Relation": "suite",
   "Apparition": "Ch. 6",
   "Secret": "non"
  },
  {
   "De": "c_7",
   "Vers": "c_finale",
   "Relation": "suite",
   "Apparition": "Ch. 7",
   "Secret": "non"
  },
  {
   "De": "c_prologue",
   "Vers": "r_val",
   "Relation": "se passe à",
   "Apparition": "Prologue",
   "Secret": "non"
  },
  {
   "De": "c_1",
   "Vers": "r_val",
   "Relation": "se passe à",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "c_2",
   "Vers": "r_brume",
   "Relation": "se passe à",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "c_3",
   "Vers": "r_korrun",
   "Relation": "se passe à",
   "Apparition": "Ch. 3",
   "Secret": "non"
  },
  {
   "De": "c_4",
   "Vers": "r_sahrka",
   "Relation": "se passe à",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "c_5",
   "Vers": "r_cote",
   "Relation": "se passe à",
   "Apparition": "Ch. 5",
   "Secret": "non"
  },
  {
   "De": "c_6",
   "Vers": "r_archipel",
   "Relation": "se passe à",
   "Apparition": "Ch. 6",
   "Secret": "non"
  },
  {
   "De": "c_7",
   "Vers": "r_brisees",
   "Relation": "se passe à",
   "Apparition": "Ch. 7",
   "Secret": "non"
  },
  {
   "De": "c_finale",
   "Vers": "f_ascension",
   "Relation": "peut mener à",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "c_finale",
   "Vers": "f_possession",
   "Relation": "peut mener à",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "c_finale",
   "Vers": "f_rupture",
   "Relation": "peut mener à",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "c_finale",
   "Vers": "f_reveil",
   "Relation": "peut mener à",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "c_finale",
   "Vers": "f_huitieme",
   "Relation": "peut mener à",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "f_ascension",
   "Vers": "sept",
   "Relation": "absorbée",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "f_reveil",
   "Vers": "morvane",
   "Relation": "alliée",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "f_huitieme",
   "Vers": "q_lettres",
   "Relation": "exige",
   "Apparition": "Finale",
   "Secret": "oui"
  },
  {
   "De": "q_lettres",
   "Vers": "amaelle",
   "Relation": "écrites par",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "q_bouteille",
   "Vers": "lira",
   "Relation": "lettre de",
   "Apparition": "Ch. 5",
   "Secret": "oui"
  },
  {
   "De": "q_frere",
   "Vers": "garrek",
   "Relation": "quête de",
   "Apparition": "Ch. 4",
   "Secret": "non"
  },
  {
   "De": "q_meche",
   "Vers": "meche",
   "Relation": "concerne",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "q_loup",
   "Vers": "r_val",
   "Relation": "à",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "q_lettre",
   "Vers": "pierrelune",
   "Relation": "à",
   "Apparition": "Ch. 1",
   "Secret": "non"
  },
  {
   "De": "q_moine",
   "Vers": "r_brume",
   "Relation": "à",
   "Apparition": "Ch. 2",
   "Secret": "non"
  },
  {
   "De": "q_marteau",
   "Vers": "r_korrun",
   "Relation": "à",
   "Apparition": "Ch. 3",
   "Secret": "non"
  }
 ],
 "images_noeuds": {
  "heros": "images/portraits/heros.png",
  "aldren": "images/portraits/aldren.png",
  "valcreux": "images/captures/jour_valcreux_porte_34_19.jpg"
 }
};
