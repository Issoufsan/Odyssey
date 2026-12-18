# Chasse aux bugs — Zone « Pousser / porter » (`2026-12-18`)

**Vérifié :**
- Code lu : `jeu/essai/bac_a_sable_pousser.gd`, `jeu/monde/objet_mobile.gd`, `jeu/personnages/pousser_porter.gd`, `jeu/monde/ombres.gd`, `jeu/monde/rune_remise.gd`, `jeu/monde/bouton_sol.gd`.
- Comportements conformes au guide : poussée case par case, blocage mur et mare (même les berges à 1 coin d'eau), suivi d'ombre en glissade (`Ombres._maj_mobiles`), prise/tirage `F`, énigme bouton + barrière + rune de remise + pomme, portage `E` (vitesse réduite `80.0`, pose `"porter"`, refus porte/villageoise/sortie), gros rocher (« Trop lourd… »), remise à zéro `R`, nuit/pluie (`meteo = "village"`, `RuneBarriere` unshaded).
- Tests : `outils\tests_court.bat test_pousser_porter` → `RÉSULTAT : 24 tests, 24 réussis, 0 échoués.`

**Points relevés (aucun bug bloquant 🔴/🟠, 3 détails mineurs 🟢) :**

1. 🟢 **Tirage depuis une berge de mare (`jeu/personnages/pousser_porter.gd:263-268`)**
   - Ce qui est faux : Si le héros se tient sur une case de berge (1 coin d'eau : marchable pour lui, mais refusée aux caisses par `ObjetMobile.case_libre_pour_objet` ligne 55) et tire une caisse vers lui, `tirer()` fait reculer le héros (`tenter_pas`) avant d'appeler `objet.glisser()` qui échoue : le héros recule seul et lâche la caisse.
   - Preuve : `pousser_porter.gd:260-268` ne vérifie que `est_libre(derriere, heros)` et `sortie_a(derriere)`, pas si la case quittée par le héros accepte l'objet.
   - Correction proposée : Vérifier `ObjetMobile.case_libre_pour_objet(heros.zone, heros.case, heros)` avant `heros.tenter_pas(direction)` dans `tirer()`.

2. 🟢 **Ordre d'affichage en posant vers le haut (`jeu/personnages/pousser_porter.gd:375-376`)**
   - Ce qui est faux : Quand le héros regarde vers le haut (`Vector2i.UP`) et pose un objet, `porte.z_index = -1` est appliqué dès le début du geste (`t = 0.0`, alors que l'objet est encore au-dessus de la tête), contrairement au soulèvement (`avancer`, lignes 86-88) qui attend la mi-geste (`t >= 0.5`).
   - Preuve : `commencer_pose()` met `porte.z_index = -1` immédiatement (ligne 376) au lieu d'attendre `t >= 0.5` dans `avancer()`.
   - Correction proposée : Déplacer `if heros.regard == Vector2i.UP: porte.z_index = -1` dans `avancer()` au palier `geste == "poser" and t >= 0.5`.

3. 🟢 **Décalage de 2 px en fin de soulèvement latéral (`jeu/personnages/pousser_porter.gd:359` vs `105`)**
   - Ce qui est faux : En soulevant un objet face à gauche ou droite, `_geste_arrivee` vaut `Vector2(-16, -30)`, puis à l'image suivant la fin du geste `place_portee()` ajoute `heros.regard.x * 2.0`, créant un petit saut de 2 pixels.
   - Preuve : `_geste_arrivee = Vector2(-Decor.CASE / 2.0, HAUT_PORTE)` (ligne 359) vs `Vector2(-Decor.CASE / 2.0 + heros.regard.x * 2.0, HAUT_PORTE + foulee)` (ligne 105).
   - Correction proposée : Ajouter `heros.regard.x * 2.0` à `_geste_arrivee.x` dans `commencer_soulever()`.
