# Rapport — Carte complète de l'histoire (outil de développement, intérieurs, secrets et catégories)

Date : 2026-12-19  
Fichiers modifiés :
- [carte.json](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/odyssey_donnees/carte.json)
- [suivi_carte.js](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/suivi_carte.js)
- [suivi_carte.css](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/suivi_carte.css)
- [tester_carte.js](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/tester_carte.js)

---

## 1. Résumé des évolutions

1. **`carte.json` complet (55 lieux)** : ajout de toutes les zones réelles du jeu (`jeu/cartes/**/*.gd`), de tous les intérieurs (`jeu/cartes/valcreux/interieurs/*.gd` et intérieurs de la bible), de tous les coffres/cachettes/secrets (`bible/ch1_lieux.md`, `bible/ch1_secrets_minijeux.md`, `valcreux.gd`, `champs.gd`, `lisiere.gd`), et des lieux prévus de la bible.
2. **Nouveaux champs par lieu** : `lieu_parent`, `etat_jeu` (`fait` / `prevu` / `secret`), `visible_joueur` (booléen).
3. **Catégories et `types_visibles`** :
   - Ajout des types `lieu_dit` (« Lieu-dit / petit lieu ») et `interieur` (« Intérieur ») dans `TYPES_LIEUX`.
   - Réglages `types_visibles` enregistrés avec la carte et annulables (`enregistrerAnnulation`) dans le panneau **Catégories & mode jeu** du menu.
   - Par défaut : **visibles** = `capitale`, `ville`, `village`, `foret`, `montagne`, `riviere`, `route`, `pont`, `camp`, `donjon`, `marais` ; **exclus** = `lieu_dit`, `interieur`, `secret`, `source`, `champs`, `inconnu`.
4. **Éditeur vs Mode jeu (parchemin)** :
   - **Éditeur** : affiche tout (secrets avec étoile dorée `★`, intérieurs en petites pastilles rattachées par pointillés au parent en zoom proche, filtre & légende `fait / prévu / secret`). Déplacer un parent ou une région entraîne ses intérieurs et secrets (`lieu_parent`).
   - **Mode jeu (parchemin)** : n'affiche que les lieux avec `visible_joueur === true` **ET** dont le type est coché dans `types_visibles`.

---

## 2. Liste des lieux par état (55 lieux)

### A. Lieux faits dans le jeu (`etat_jeu: "fait"` — 13 lieux)
- **Zones extérieures** : `Valcreux`, `Champs et moulin`, `L'Étang du moulin`, `La Lisière`
- **Intérieurs (`valcreux/interieurs/*.gd`)** : `Auberge « La Lanterne Basse »`, `Boulangerie de Mère Odile`, `Chapelle de l'Aube`, `Échoppe de Tessa`, `Forge de Brunn`, `Chez Maître Aldren`, `Moulin de Bertrand`, `Ferme des Gaudin`, `Cabane de la mère Ysolde`

### B. Lieux prévus (`etat_jeu: "prevu"` — 19 lieux)
- **Zones / Donjons / Routes** : `Fermes isolées` *(incertain : panneau barrière est dans `champs.gd`)*, `Bois des Murmures` *(sortie nord prévue dans `lisiere.gd`)*, `Les Terres Basses`, `La Crypte des Racines`, `La Vieille Route`, `Les Collines`, `Le Relais du Vieux Pont`, `Hautegarde`, `Le Puits aux Rats`, `Le Camp de Gorn`, `Route de Pierrelune`, `Pierrelune`, `La Mine Chantante`, `La Carrière de Pierrelune`, `La Brèche Rouge` *(événement Acte IV à Valcreux)*
- **Intérieurs prévus de la bible** : `Auberge de Bertille`, `Guilde des Arpenteurs`, `Basilique de l'Aube`, `Taverne de pierre`

### C. Lieux secrets, coffres et cachettes (`etat_jeu: "secret"` — 23 lieux)
- `Tas de bûches d'Aldren (souvenir)`, `Vieux panneau de la cave d'Aldren`, `Cachette derrière la boulangerie`, `Coffre derrière le moulin`, `Arbre creux / pelle de Willem`, `La Clairière cachée (Oratoire de Sylve)`, `Sac abandonné des Terres Basses`, `Coffre glouton des Terres Basses`, `Alcôve des racines (Crypte)`, `Coffre du muret (Vieille Route)`, `Poteries de la Vieille Route`, `Stèle du « Guerrier sans ennemis »`, `Passage sous le Vieux Pont`, `L'Autel Brisé du Gué`, `Coffre des entrepôts du marché`, `Boutique secrète de la Mèche`, `Fissure du Puits aux Rats`, `La Cachette du Passeur`, `Faux fond du bureau de Kuroba`, `La Source Chaude des Hauts`, `Coffre du balcon du treuil`, `Recoin derrière l'autel chantant`, `Fosse ouest de la Carrière`

---

## 3. Lieux sans nom clair repérés (catégorie « Lieu-dit / petit lieu », exclus du parchemin par défaut)

| ID | Nom | Raison du classement en `lieu_dit` |
|---|---|---|
| `champs_moulin` | **Champs et moulin** | Zone agricole sans nom propre pour le joueur (`champs.gd`) |
| `etang_moulin` | **L'Étang du moulin** | Petit lieu-dit / point d'eau interne à `champs_moulin` |
| `fermes_isolees` | **Fermes isolées** | Mentionnée sur la barrière est de `champs.gd`, pas un village nommé |
| `breche_rouge` | **La Brèche Rouge** | Événement / cicatrice Acte IV rattaché à `valcreux`, pas un lieu permanent initial |

---

## 4. Tableau complet : Lieu → Catégorie → Visible dans le parchemin (par défaut)

| Lieu | Catégorie | État | Parent | Visible dans le parchemin |
|---|---|---|---|---|
| Valcreux | Village | `fait` | — | **oui** |
| Auberge « La Lanterne Basse » | Intérieur | `fait` | `valcreux` | non |
| Boulangerie de Mère Odile | Intérieur | `fait` | `valcreux` | non |
| Chapelle de l'Aube | Intérieur | `fait` | `valcreux` | non |
| Échoppe de Tessa | Intérieur | `fait` | `valcreux` | non |
| Forge de Brunn | Intérieur | `fait` | `valcreux` | non |
| Chez Maître Aldren | Intérieur | `fait` | `valcreux` | non |
| Tas de bûches d'Aldren (souvenir) | Lieu secret | `secret` | `maison_aldren` | non |
| Vieux panneau de la cave d'Aldren | Lieu secret | `secret` | `maison_aldren` | non |
| Cachette derrière la boulangerie | Lieu secret | `secret` | `boulangerie_odile` | non |
| Champs et moulin | Lieu-dit / petit lieu | `fait` | — | non |
| Moulin de Bertrand | Intérieur | `fait` | `champs_moulin` | non |
| L'Étang du moulin | Lieu-dit / petit lieu | `fait` | `champs_moulin` | non |
| Ferme des Gaudin | Intérieur | `fait` | `champs_moulin` | non |
| Coffre derrière le moulin | Lieu secret | `secret` | `champs_moulin` | non |
| Fermes isolées | Lieu-dit / petit lieu | `prevu` | — | non |
| La Lisière | Forêt | `fait` | — | **oui** |
| Cabane de la mère Ysolde | Intérieur | `fait` | `foret_valcreux` | non |
| Arbre creux / pelle de Willem | Lieu secret | `secret` | `foret_valcreux` | non |
| La Clairière cachée (Oratoire de Sylve) | Lieu secret | `secret` | `foret_valcreux` | non |
| Bois des Murmures | Forêt | `prevu` | — | **oui** |
| Les Terres Basses | Marais | `prevu` | — | **oui** |
| Sac abandonné des Terres Basses | Lieu secret | `secret` | `terres_basses` | non |
| Coffre glouton des Terres Basses | Lieu secret | `secret` | `terres_basses` | non |
| La Crypte des Racines | Donjon / Mine / Crypte | `prevu` | — | **oui** |
| Alcôve des racines (Crypte) | Lieu secret | `secret` | `crypte_racines` | non |
| La Vieille Route | Route | `prevu` | — | **oui** |
| Coffre du muret (Vieille Route) | Lieu secret | `secret` | `vieille_route` | non |
| Poteries de la Vieille Route | Lieu secret | `secret` | `vieille_route` | non |
| Les Collines | Montagne / Collines | `prevu` | — | **oui** |
| Stèle du « Guerrier sans ennemis » | Lieu secret | `secret` | `les_collines` | non |
| Le Relais du Vieux Pont | Pont / Relais | `prevu` | — | **oui** |
| Auberge de Bertille | Intérieur | `prevu` | `relais_vieux_pont` | non |
| Passage sous le Vieux Pont | Lieu secret | `secret` | `relais_vieux_pont` | non |
| L'Autel Brisé du Gué | Lieu secret | `secret` | `relais_vieux_pont` | non |
| Hautegarde | Capitale | `prevu` | — | **oui** |
| Guilde des Arpenteurs | Intérieur | `prevu` | `hautegarde` | non |
| Basilique de l'Aube | Intérieur | `prevu` | `hautegarde` | non |
| Coffre des entrepôts du marché | Lieu secret | `secret` | `hautegarde` | non |
| Boutique secrète de la Mèche | Lieu secret | `secret` | `hautegarde` | non |
| Le Puits aux Rats | Donjon / Mine / Crypte | `prevu` | — | **oui** |
| Fissure du Puits aux Rats | Lieu secret | `secret` | `puits_aux_rats` | non |
| La Cachette du Passeur | Lieu secret | `secret` | `hautegarde` | non |
| Le Camp de Gorn | Camp | `prevu` | — | **oui** |
| Faux fond du bureau de Kuroba | Lieu secret | `secret` | `camp_gorn` | non |
| Route de Pierrelune | Route | `prevu` | — | **oui** |
| La Source Chaude des Hauts | Source | `secret` | `route_pierrelune` | non |
| Pierrelune | Village | `prevu` | — | **oui** |
| Taverne de pierre | Intérieur | `prevu` | `pierrelune` | non |
| Coffre du balcon du treuil | Lieu secret | `secret` | `pierrelune` | non |
| La Mine Chantante | Donjon / Mine / Crypte | `prevu` | — | **oui** |
| Recoin derrière l'autel chantant | Lieu secret | `secret` | `mine_chantante` | non |
| La Carrière de Pierrelune | Montagne / Collines | `prevu` | — | **oui** |
| Fosse ouest de la Carrière | Lieu secret | `secret` | `carriere_pierrelune` | non |
| La Brèche Rouge | Lieu-dit / petit lieu | `prevu` | `valcreux` | non |
