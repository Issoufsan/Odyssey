VERDICT : VALIDÉ

## Ce qui était demandé

| Demandé | Vu (image ou seconde) | Verdict |
|---|---|---|
| 1. Enlever les deux gros plans manga ; approche lente sur Sept, yeux qui s'ouvrent et clignent, recul doux | `planche_02.jpg` (19s–23s), `04_yeux_ouverts.png`, `05_sept_couchee.png` | ✅ |
| 2. Héros naturel : entre, s'arrête/ralentit, sursaute aux fissures et recule en gardant les yeux sur le cocon, se rapproche quand elle ouvre les yeux | `planche_01.jpg` (11s), `planche_02.jpg` (12s–15s, 22s), `01_fissure_flash.png`, `02_fissures_recul.png` | ✅ |
| 3. Lever naturel de Sept : couchée → assise tête baissée → pieds au bord → debout avec aide du héros qui tend la main → marche au sol | `05_sept_couchee.png`, `06_sept_assise.png`, `07_sept_debout_main.png`, `planche_03.jpg` (26s–28s) | ✅ |
| 4. Moins de bulles : aucun `?` ni `!` au-dessus des têtes | `planche_01.jpg` à `planche_05.jpg`, `01` à `10` | ✅ |
| 5. Dialogues vivants (geste main sur « Ma tête... ») et pieds visibles au-dessus de la boîte | `planche_03.jpg` (33s–35s), `planche_04.jpg` (36s–38s), `08_dialogue_ma_tete.png` | ✅ |
| 6. Le VII : elle le voit, marche vers lui, le héros suit, caméra accompagne, réplique devant la pierre | `09_marche_vii.png`, `planche_04.jpg` (40s–47s), `planche_05.jpg` (48s–54s) | ✅ |
| 7. L'éclair des fissures n'éclaircit pas les bandes noires | `01_fissure_flash.png`, `02_fissures_recul.png`, `planche_02.jpg` (15s–16s) | ✅ |
| 8. Rythme fluide et durée ≤ 65 s dialogues compris | `journal.txt` (`scene_sept`) : 4,9 s → 56,9 s = 52 s | ✅ |
| Son et dialogues à l'identique, 0 erreur | `son.mp3` (`scene_sept`) : craquements, ouverture, pas sur pierre, thème émotionnel, blips ; `test_scene_sept` 5/5, `test_cinematique_outils` 11/11, `test_scenes` 13/13 | ✅ |

## Ses goûts (docs/regles/gouts_issouf.md et anciens choix)

| Ses goûts | Respecté ? | Preuve |
|---|---|---|
| Scènes jouées dans le jeu, gestes, caméra et lumière naturalisés | ✅ | `planche_02.jpg`, `04_yeux_ouverts.png`, `06_sept_assise.png`, `07_sept_debout_main.png` |
| Gros plans des yeux retirés de cette scène calme (réservés aux moments de tension) | ✅ | Aucune bande gros plan dans `planche_01.jpg` à `planche_05.jpg`, remplacée par un zoom caméra dans le jeu |
| Personnages jamais immobiles ni coupés, tournés du bon côté, pieds au sol | ✅ | `02_fissures_recul.png`, `planche_03.jpg` (34s–35s : pieds au-dessus de la boîte), `09_marche_vii.png` |
| Textes français sans faute et sans mot anglais, rien d'inventé | ✅ | Dialogues identiques dans `planche_03.jpg` à `planche_05.jpg` |

Ce qui risque de ne pas lui plaire : les limites naturelles des planches LPC (geste « main à la tête » rendu par la pose les deux mains levées sur `08_dialogue_ma_tete.png`, et micro-détails du ralentissement difficilement perceptibles image par image à 1 FPS sur les planches), mais l'ensemble paraît fluide et naturel.
