# Rapport : Valcreux est-il un village vivant ? (23/12/2026)

Parties jouées avec le robot joueur :
- `vivant_matin` (`01_place_matin.png`, 8 h, maison d'Aldren et pont)
- `vivant_midi_immobile` (`01_marche_midi.png`..`04_champs_midi.png`, 12 h)
- `vivant_soir_nuit_pluie` (`01_marche_soir.png`..`05_pont_nuit_pluie.png`, `son.mp3`, `journal.txt`, `sortie.txt`, 19 h puis 23 h sous la pluie, 15 s immobile)
- `vivant_place_forge` (`01_place_marche.png`..`04_grand_rue.png`, `journal.txt`, 10 h, 15 s immobile sur la place)
- `vivant_champs_sorties` (`01_entree_marche.png`..`03_sortie_sud.png`, `son.mp3`, `journal.txt`, 15 h)
- `vivant_forge_champs` (`01_forge_jour.png`..`03_mare_sud.png`, `son.mp3`, `journal.txt`, 15 h, 10 s immobile)

---

## 1. Tableau comparatif : Village vivant vs Valcreux

| Ce qu'un village vivant a (Stardew Valley, Eastward, Sea of Stars, Minish Cap, Chrono Trigger) | Ce que Valcreux a (image ou seconde observée) | À ajouter |
|---|---|---|
| **Fumée des cheminées, étincelles de forge et vapeur** | Maisons et boulangerie ont des cheminées sans aucune fumée (`03_mare_sud.png`, `04_grand_rue.png`) ; forge extérieure éteinte/grise sans étincelles ni fumée (`03_mare_sud.png` bas centre). | Panaches de fumée en pixels qui montent et se dissipent sur les cheminées allumées et la forge ; braises/étincelles devant la forge. |
| **Végétation et tissus qui bougent avec le vent** (herbes, arbres, linge, enseignes) | Herbes hautes, arbres, corde à linge et enseignes restent figés pendant 15 s d'immobilité (`01_place_marche.png` → `03_artisans_est.png`, `01_place_matin.png`). | Balancement léger (shader ou oscillation pixel-art) sur les herbes hautes, feuillages, linge étendu et enseignes suspendues, accentué par le vent/pluie. |
| **Vie aérienne et insectes** (papillons, oiseaux qui volent, lucioles la nuit) | Des moineaux existent au verger nord (`valcreux.gd:935`), mais sur la place, le potager, le ruisseau et la mare de jour comme de nuit (`02_champs_mare.png`, `03_rue_nuit_pluie.png`), aucun papillon, libellule ni luciole. | Papillons colorés autour des fleurs le jour, libellules sur l'eau, lucioles jaunes près du ruisseau/arbres la nuit. |
| **PNJ qui travaillent, s'assoient, discutent avec gestes et bulles** | Un PNJ reste debout figé devant un banc sans s'asseoir (`01_place_marche.png` → `03_artisans_est.png`) ; deux PNJ près de la fontaine regardent droit devant sans se faire face ni gesticuler (`03_artisans_est.png`, `03_mare_sud.png`). | Animation d'assise sur les bancs, gestes de travail (marteau, balai, arrosoir) et échanges visuels (petites bulles d'icônes/discussion) quand deux PNJ se croisent. |
| **Ambiance sonore riche et localisée** (forge, marché, vent, animaux) | On entend bien les pas sur terre/bois (`00:04–00:10` de `vivant_forge_champs/son.mp3`), le chat (`00:14`, `00:27`), la pluie (`00:22+` de `vivant_soir_nuit_pluie/son.mp3`), mais **aucun** coup de marteau près de la forge (`03_mare_sud.png`), **aucun** brouhaha sur la place du marché, **aucun** vent dans les feuilles. | Sons spatialisés 2D : enclume/feu à la forge, clapotis plus présent à la fontaine/pont, murmure discret sur la place le jour, rafales de vent. |
| **Lumières nocturnes vivantes** (verre des lanternes allumé, halos chauds, reflets) | Les fenêtres brillent bien (`03_rue_nuit_pluie.png`), mais la vitre du lampadaire reste gris foncé éteinte avec un halo décalé à droite (`03_rue_nuit_pluie.png`), et la torche de la forge (`03_mare_sud.png`) reste timide. | Sprite de flamme/ampoule lumineuse dans la lanterne du lampadaire la nuit + halo centré sur la lanterne. |
| **Eau vivante aux bords et obstacles** (écume autour des rochers, piliers du pont, nénuphars) | Le ruisseau a un courant bleu animé (`eau.gdshader`) et de jolis nénuphars (`02_champs_mare.png`), mais aucune écume blanche autour des pierres du gué ni des piliers du pont (`01_place_matin.png`). | Petits traits d'écume animés autour des pierres dans l'eau et sous le pont, plus quelques ronds dans l'eau quand il pleut. |
| **Réactions au passage du héros** (herbes qui s'écartent, oiseaux, portes, animaux) | Le chat miaule au passage (`vivant_forge_champs/journal.txt` 14.7 s et 27.8 s) et les oiseaux ont `PORTEE_ENVOL`, mais les herbes hautes ne frémissent pas quand on les traverse (`02_champs_mare.png`), les portes ne s'ouvrent pas visuellement avant l'entrée (`04_grand_rue.png`). | Frémissement des herbes hautes au passage du héros, porte qui s'entre-bâille avec un son à l'interaction. |
| **Places et rues meublées sans grands vides ni chevauchements** | Grandes zones d'herbe nue derrière/entre maisons (`04_grand_rue.png` haut gauche) et large bande de terre uniforme (`03_mare_sud.png`), tandis que deux étals se retrouvent collés juste derrière les toits des maisons (`03_mare_sud.png` haut). | Dégager les étals des toits, casser la terre uniforme par des pavés/bordures/caisses, et meubler les pelouses nues entre maisons (buissons, caisses, tonneaux, fleurs). |
| **Pluie nuancée et vivante** (éclaboussures visibles, bruit de pluie équilibré, flaques) | La pluie (`03_rue_nuit_pluie.png`) montre des traits fins et quelques flaques existent (`Flaques`), mais le bruit continu `1.ogg` (`00:22+` de `vivant_soir_nuit_pluie/son.mp3`) couvre presque toute l'ambiance et il n'y a pas d'éclaboussures nettes sur les toits/eau. | Baisser légèrement `1.ogg` ou filtrer sous abri, ajouter des ronds d'impact sur l'eau et des gouttières/éclaboussures sur les bords de toit. |

---

## 2. Les 12 ajouts classés du plus visible au moins visible

1. **Fumée des cheminées et étincelles de la forge**
   - **Effort** : petit
   - **Existant dans le projet** : `jeu/monde/maison.gd` pose déjà `Cheminee` (`a_cheminee`, lignes 114 et 282-287) ; `jeu/monde/catalogue_decors.gd` a déjà `"forge"` (ligne 201) et `"brasero"` (ligne 182) ; `assets/graphismes/lpc/nature/feu_de_camp/NewerCampFire.png` et `CampFireFinished.png` existent.
   - **Bloc commun** : `jeu/monde/maison.gd` (petit émetteur pixel-art `CPUParticles2D` au sommet de `Cheminee` quand quelqu'un est réveillé dedans ou le matin/soir) et `jeu/monde/decor.gd` (braises/étincelles sur les types `"forge"` et `"brasero"`).

2. **Balancement au vent des herbes hautes, feuillages, linge et enseignes**
   - **Effort** : petit
   - **Existant dans le projet** : `assets/graphismes/lpc/nature/fleurs_plantes_champignons/herbes_hautes_odyssey.png`, `jeu/monde/eau.gdshader` montre déjà la méthode shader pixel-art sans flou ; `jeu/monde/maison.gd` gère les enseignes ; `jeu/monde/catalogue_decors.gd` gère `"corde_a_linge"` (ligne 185) et les arbres.
   - **Bloc commun** : `jeu/monde/decor.gd` et `jeu/monde/maison.gd` (un petit shader `CanvasItem` de balancement en haut du sprite, modulé par `Meteo`).

3. **Lanternes des lampadaires vraiment allumées la nuit (visuel + halo centré)**
   - **Effort** : petit
   - **Existant dans le projet** : `jeu/monde/lumiere.gd` (`Lumiere`), `jeu/monde/catalogue_decors.gd` (`"lampadaire"`, ligne 176-178), `jeu/monde/maison.gd` (fenêtres allumées la nuit déjà fonctionnelles).
   - **Bloc commun** : `jeu/monde/decor.gd` + `jeu/monde/lumiere.gd` (ajouter un petit sprite émissif jaune chaud superposé à la vitre du lampadaire quand `lumiere.est_allumee()`, et centrer le `PointLight2D` sur la tête de lanterne).

4. **Sons localisés d'ambiance : forge (enclume + feu), place du marché, vent**
   - **Effort** : petit
   - **Existant dans le projet** : **les sons existent déjà !** `assets/sons/ambiances/forge/` (`blacksmithhammer.wav`, `blacksmith_1.wav`..`4.wav`, `forger_0.ogg`, `hjm-smithing_1.ogg`), `assets/sons/ambiances/feu/` (`fire.ogg`, `fire-1_0.ogg`), `assets/sons/ambiances/vent_ignasd/` (`Wind.ogg`, `Wind2.ogg`, `Wind3.ogg`), et `jeu/systemes/sons.gd` gère déjà les ambiances.
   - **Bloc commun** : `jeu/systemes/sons.gd` + `jeu/monde/decor.gd` (jouer un `AudioStreamPlayer2D` discret attaché aux décors `"forge"` / `"brasero"` / `"fontaine"` selon la distance du héros, et une couche vent dans `Meteo`/`Sons`).

5. **Papillons le jour, libellules sur l'eau et lucioles la nuit**
   - **Effort** : moyen
   - **Existant dans le projet** : `jeu/monde/meteo.gd` gère déjà les particules ambiantes (`FEUILLES_MAX`, `Z_FEUILLES`) et connaît les saisons/heures (`Horloge`).
   - **Bloc commun** : `jeu/monde/meteo.gd` ou un petit bloc `jeu/monde/bestioles.gd` instancié par `jeu/monde/zone.gd` (quelques points pixel-art 2×2 ou 4×4 qui papillonnent près des fleurs le jour et luisent près de l'eau/arbres la nuit).

6. **PNJ qui s'assoient sur les bancs et discutent entre eux (gestes + petites bulles)**
   - **Effort** : moyen
   - **Existant dans le projet** : `jeu/personnages/pnj.gd`, `jeu/personnages/horaire.gd`, `jeu/personnages/emotes.gd` (les emotes au-dessus de la tête existent déjà !), `jeu/monde/catalogue_decors.gd` (les bancs existent).
   - **Bloc commun** : `jeu/personnages/pnj.gd` et `jeu/personnages/emotes.gd` (quand un PNJ est à côté d'un banc libre en phase `"aller"`, le tourner dans le sens du banc ; quand deux PNJ sont proches en phase `"flaner"`/`PLACE_ADULTES`, les orienter l'un vers l'autre et afficher périodiquement une emote discrète).

7. **Écume et remous autour des rochers, du pont et ronds de pluie sur l'eau**
   - **Effort** : moyen
   - **Existant dans le projet** : `jeu/monde/eau.gdshader` (déjà appliqué à la couche d'eau) et `assets/graphismes/lpc/nature/eau_cascades/wateranimate2.png`.
   - **Bloc commun** : `jeu/monde/eau.gdshader` (détecter les pixels voisins non-eau/pierres ou ajouter une passe de petits traits d'écume blanche + ronds concentriques quand `Meteo` est sur pluie/orage).

8. **Herbes hautes qui frémissent quand le héros ou un PNJ marche dedans**
   - **Effort** : petit
   - **Existant dans le projet** : `jeu/monde/decor.gd` (détecte déjà les cases et la proximité du héros via `Zone.maj_transparence`), `assets/graphismes/lpc/nature/fleurs_plantes_champignons/herbes_hautes_odyssey.png`.
   - **Bloc commun** : `jeu/monde/decor.gd` (petit `Tween` d'inclinaison/secousse de 0,2 s quand un `Personnage` entre sur la case d'une herbe haute ou fleur).

9. **Animations d'artisanat visibles (forgeron qui frappe l'enclume, balayage/arrosage)**
   - **Effort** : moyen
   - **Existant dans le projet** : `jeu/personnages/apparence.gd` (planches LPC complètes qui incluent les rangées d'action/coup) et `jeu/personnages/pnj.gd`.
   - **Bloc commun** : `jeu/personnages/pnj.gd` (jouer périodiquement l'animation d'action LPC orientée vers l'enclume ou le potager quand le PNJ est à son poste de travail).

10. **Poussière de pas et éclaboussures dans les flaques**
    - **Effort** : petit
    - **Existant dans le projet** : `jeu/personnages/personnage.gd` déclenche déjà les bruits de pas selon le sol (`Dirt Walk`, `Wood Walk`, `FootstepGrass` vus dans `journal.txt`), et `jeu/monde/flaques.gd` gère déjà les flaques après la pluie.
    - **Bloc commun** : `jeu/personnages/personnage.gd` (2-3 pixels de poussière brune sur terre sèche, ou petite éclaboussure bleue quand on marche sur une flaque de `Flaques`).

11. **Oiseaux qui picorent et s'envolent à l'approche (plus visibles dans le village)**
    - **Effort** : petit
    - **Existant dans le projet** : `jeu/monde/animal.gd` implémente déjà `PORTEE_ENVOL` et `envoler()` pour `"oiseau"`, et `assets/graphismes/lpc/animaux/oiseaux_bluecarrot/` + `assets/sons/animaux/oiseaux_isaiah658/` existent déjà !
    - **Bloc commun** : `jeu/monde/animal.gd` (s'assurer que l'envol déclenche un léger battement d'ailes sonore et autoriser quelques moineaux près de la place/fontaine en plus du verger nord).

12. **Panneaux et portes plus expressifs (porte qui s'entre-bâille, enseigne qui oscille)**
    - **Effort** : petit
    - **Existant dans le projet** : `assets/graphismes/lpc/ville/portes_chateau_animees/` et `assets/sons/effets/portes_qubodup/` existent déjà dans le projet ! `jeu/monde/maison.gd` gère les portes et enseignes.
    - **Bloc commun** : `jeu/monde/maison.gd` (son de porte + courte animation d'ouverture avant transition vers l'intérieur).

---

## 3. Rapport de testeur (problèmes observés en jouant)

1. **🔴 Ambiance sonore de la forge et du marché absente** — Sur la place du marché (`vivant_place_forge/journal.txt`, 15 s immobile) et devant la forge (`vivant_forge_champs/01_forge_jour.png`, `03_mare_sud.png`), on n'entend aucun coup de marteau, aucun feu de forge ni aucun murmure de villageois (`son.mp3` ne joue que la musique, les oiseaux, le ruisseau et les miaulements du chat), alors que `assets/sons/ambiances/forge/` et `feu/` existent.
   - Cause : `jeu/systemes/sons.gd` lance des ambiances globales (`13_Birds_loop.ogg`, `stream1.ogg`), mais ni `decor.gd` ni `valcreux.gd` ne posent de sons localisés sur la forge ou le marché.
   - Correction : ajouter un `AudioStreamPlayer2D` optionnel dans `jeu/monde/decor.gd` pour les décors `"forge"`, `"brasero"` et `"fontaine"`.

2. **🔴 Cheminées et forge sans aucune fumée ni étincelles** — Toutes les maisons (`03_mare_sud.png`, `04_grand_rue.png`) et la forge en plein air (`03_mare_sud.png` bas centre) restent totalement statiques sans fumée ni braises.
   - Cause : `jeu/monde/maison.gd:287` pose le sprite `Cheminee` sans émetteur de particules, et `jeu/monde/catalogue_decors.gd:201` définit `"forge"` comme un sprite fixe.
   - Correction : ajouter des particules pixel-art de fumée dans `maison.gd` et d'étincelles dans `decor.gd`.

3. **🔴 Vitres des lampadaires éteintes la nuit et halo décalé** — À 23 h (`vivant_soir_nuit_pluie/03_rue_nuit_pluie.png`), la tête vitrée du lampadaire reste gris foncé éteinte tandis qu'une lueur chaude apparaît sur le chemin à droite.
   - Cause : `jeu/monde/catalogue_decors.gd:178` place une `Lumiere` (`PointLight2D`) sans sprite lumineux sur la lanterne elle-même.
   - Correction : ajouter un petit sprite additif chaud sur la lanterne dans `decor.gd` quand `lumiere.est_allumee()` est vrai.

4. **🟠 Erreur moteur à la sortie de Valcreux (`_arreter_ambiance_orpheline`)** — À la fin de `vivant_soir_nuit_pluie` (`sortie.txt:15`), Godot logue : `ERROR: Error calling deferred method: 'GDScript::_arreter_ambiance_orpheline': Cannot convert argument 2 from Object to Object.` et `12 ObjectDB instances were leaked`.
   - Cause : appel différé dans `jeu/systemes/sons.gd` passant un argument nul ou libéré à `_arreter_ambiance_orpheline`.
   - Correction : vérifier `is_instance_valid()` ou typer correctement les paramètres de `_arreter_ambiance_orpheline` dans `jeu/systemes/sons.gd`.

5. **🟠 Étals du marché collés juste derrière les toits des maisons** — Sur `vivant_forge_champs/03_mare_sud.png` (en haut), deux étals rayés et des sacs se trouvent coincés immédiatement derrière les cheminées/toits de l'échoppe et de la forge, ce qui tasse et rend la rue des artisans confuse.
   - Cause : placement des étals trop proche des toits dans `jeu/cartes/valcreux/valcreux.gd` (`_place_et_rues`).
   - Correction : décaler ces étals vers la place du marché ou libérer 2 cases devant les toits arrière.

6. **🟠 PNJ statiques devant les bancs et en groupe** — Pendant 15 s sur la place (`vivant_place_forge/01_place_marche.png` → `03_artisans_est.png`), le PNJ devant le banc reste debout immobile sans s'asseoir, et les deux PNJ près de la fontaine (`03_artisans_est.png` bas droite, `03_mare_sud.png` haut droite) regardent vers le bas sans se parler ni bouger.
   - Cause : `jeu/personnages/pnj.gd` n'a pas de posture assise ni d'interaction visuelle entre PNJ proches.
   - Correction : ajouter l'orientation/assise sur banc et des bulles d'emotes périodiques entre PNJ voisins dans `pnj.gd`.

7. **🟠 Pluie audio trop forte qui écrase le reste** — Dès `00:22` dans `vivant_soir_nuit_pluie/son.mp3`, `1.ogg` (`-42 dB` en continu) masque presque complètement la musique nocturne (`Night Ambient 2`), les grillons (`11_Crickets_2_loop.ogg`) et le ruisseau.
   - Cause : mixage du flux `1.ogg` dans `jeu/systemes/sons.gd` (`AMBIANCES`).
   - Correction : baisser le volume de base de la pluie de 4 à 6 dB dans `sons.gd`.

8. **🟠 Zones vides d'herbe nue et grande bande de terre uniforme** — Derrière la boulangerie (`vivant_place_forge/04_grand_rue.png` haut gauche) et dans la rue entre l'échoppe et la forge (`vivant_forge_champs/03_mare_sud.png`), de larges surfaces restent vides et plates.
   - Cause : densité de petits décors/textures insuffisante autour des maisons et sur les larges chemins dans `valcreux.gd`.
   - Correction : ajouter caisses, tonneaux, jardinières, touffes d'herbe et quelques dalles/cailloux sur les bords des rues dans `valcreux.gd`.

9. **🟠 Ruisseau sans écume autour des pierres ni du pont** — Sur `01_place_matin.png` et `02_champs_mare.png`, les grosses pierres du gué et les piles du pont coupent l'eau nette sans aucune écume ni remous.
   - Cause : `jeu/monde/eau.gdshader` n'anime que les pixels bleus internes sans traiter les bordures d'obstacles.
   - Correction : ajouter de petits traits d'écume animés autour des pierres et piles dans `eau.gdshader`.

10. **🟠 Aucun insecte ni vie aérienne visible** — Sur `02_champs_mare.png` (fleurs et nénuphars) et `03_rue_nuit_pluie.png` (nuit), aucune abeille, papillon ni luciole ne vole.
    - Cause : aucun système de petites bestioles ambiantes dans `jeu/monde/meteo.gd` ou `zone.gd`.
    - Correction : ajouter un petit gestionnaire de papillons/lucioles dans `meteo.gd`.

11. **🟢 Herbe haute et linge complètement figés** — Pendant 15 s immobile (`01_place_matin.png`, `01_place_marche.png`), ni la corde à linge ni les herbes hautes ne bougent d'un pixel, et les herbes ne réagissent pas quand le héros passe dedans (`02_champs_mare.png`).
    - Cause : sprites statiques dans `jeu/monde/decor.gd`.
    - Correction : ajouter un léger shader de vent et un tween d'écartement au passage dans `decor.gd`.

12. **🟢 Lampadaire juste à la sortie ouest du pont gêne le passage** — En marchant tout droit depuis la maison d'Aldren vers le pont (`vivant_midi_immobile/01_marche_midi.png`) ou en descendant à la sortie est du pont (`vivant_place_forge/01_place_marche.png`), le lampadaire placé au ras du chemin bloque le joueur.
    - Cause : `AUTRES_LAMPES` dans `valcreux.gd:22` pose des lampadaires au bord immédiat du passage.
    - Correction : décaler ces lampadaires d'1 case hors de l'axe naturel de marche.

---

**Note sur 10 : 6 / 10** — Valcreux a déjà de très bonnes bases (ombres selon l'heure, fenêtres qui s'allument la nuit, bruits de pas terre/bois/herbe, chat qui miaule et dort, jolis nénuphars), mais le village paraît encore figé et trop silencieux dès qu'on s'arrête 15 secondes : rien ne fume, rien ne flotte au vent, et les PNJ restent muets et debout.

**Les 3 choses à changer d'abord :**
1. **Fumée des cheminées + braises/étincelles de la forge** (`maison.gd` et `decor.gd`) : impact visuel immédiat partout dans le village.
2. **Sons localisés sur la forge, le marché et le vent** (`sons.gd` + `decor.gd`) en utilisant les fichiers déjà présents dans `assets/sons/ambiances/`.
3. **Balancement au vent des herbes/linge/arbres + vitres de lampadaires allumées la nuit** (`decor.gd` + `lumiere.gd`).
