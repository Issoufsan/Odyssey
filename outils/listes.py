# listes.py : améliore les listes déroulantes (<select>) sur les 3 sites.  # En-tête du module.
#   - 8 options ou plus : ajoute un champ de recherche au-dessus.           # Résumé fonction 1.
#   - 2 ou 3 options (non multiple) : remplace par des boutons cliquables.  # Résumé fonction 2.
#   - data-pas-liste : laisse le <select> tel quel.                         # Résumé exception.

BLOC = r"""
<style id="listes-communes">
/* Style sombre commun pour la recherche et les boutons de listes. */
.liste-cachee{display:none!important}                                     /* Cache le select remplacé par des boutons. */
.liste-cherche{display:block;width:100%;max-width:320px;box-sizing:border-box;margin-bottom:6px;padding:7px 10px;background:#1d1a14;color:#eadfc8;border:1px solid #5a4a2a;border-radius:6px;font-size:15px;min-height:36px;font-family:inherit} /* Champ de recherche sombre et lisible sur mobile. */
.liste-cherche::placeholder{color:#a89878}                                /* Couleur douce pour le texte indicatif. */
.liste-cherche:focus{outline:none;border-color:#f2cc73}                   /* Bordure or quand le champ est actif. */
.liste-boutons{display:inline-flex;flex-wrap:wrap;gap:6px;vertical-align:middle} /* Rangée souple de boutons. */
.liste-bouton{background:#1d1a14;color:#eadfc8;border:1px solid #5a4a2a;border-radius:6px;padding:7px 12px;font-size:14px;min-height:36px;line-height:1.2;cursor:pointer;font-family:inherit} /* Bouton sombre tactile. */
.liste-bouton:hover:not(:disabled){border-color:#f2cc73}                  /* Survol discret en or. */
.liste-bouton.actif{background:#f2cc73;color:#1d1a14;border-color:#f2cc73;font-weight:700} /* Option choisie en or. */
.liste-bouton:disabled{opacity:.45;cursor:not-allowed}                    /* Style grisé si l'option est désactivée. */
</style>
<script id="listes-communes-js">
(() => {                                                                  // Isole le script pour éviter tout conflit.
  const norm = t => (t || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); // Enlève accents et majuscules.
  function monterRecherche(select) {                                      // Ajoute un champ de recherche au-dessus du select.
    const champ = document.createElement("input");                        // Crée le champ texte.
    champ.type = "search";                                                // Type recherche avec croix d'effacement.
    champ.className = "liste-cherche";                                    // Applique le style sombre.
    champ.placeholder = "🔍 Chercher…";                                   // Texte indicatif demandé.
    champ.setAttribute("aria-label", "Chercher dans la liste");           // Libellé pour l'accessibilité.
    const filtrer = () => {                                               // Fonction qui filtre les options.
      const q = norm(champ.value.trim());                                 // Texte cherché normalisé.
      for (const opt of select.options) {                                 // Parcourt chaque option du select.
        const garder = !q || opt.selected || opt.value === "" || norm(opt.textContent).includes(q); // Garde si vide, choisie ou correspondante.
        opt.hidden = !garder;                                             // Cache l'option via l'attribut hidden.
        opt.style.display = garder ? "" : "none";                         // Cache aussi via CSS pour compatibilité.
      }                                                                   // Fin de boucle sur les options.
    };                                                                    // Fin de filtrer.
    champ.addEventListener("input", filtrer);                             // Filtre à chaque frappe au clavier.
    select.addEventListener("change", filtrer);                           // Garde l'option choisie visible si elle change.
    select.parentNode.insertBefore(champ, select);                        // Place le champ juste au-dessus du select.
  }                                                                       // Fin de monterRecherche.
  function monterBoutons(select) {                                        // Remplace le select (2-3 options) par des boutons.
    select.classList.add("liste-cachee");                                 // Cache le select d'origine.
    const rangee = document.createElement("div");                         // Crée le conteneur des boutons.
    rangee.className = "liste-boutons";                                   // Applique la classe de rangée.
    rangee.setAttribute("role", "group");                                 // Indique un groupe de boutons.
    const synchroniser = () => {                                          // Met à jour l'état actif des boutons.
      for (const btn of rangee.children) {                                // Parcourt les boutons affichés.
        const actif = btn.dataset.valeur === select.value;                // Vérifie si ce bouton est celui choisi.
        btn.classList.toggle("actif", actif);                             // Colore en or si choisi.
        btn.setAttribute("aria-pressed", actif ? "true" : "false");       // Met à jour l'état d'accessibilité.
      }                                                                   // Fin de boucle sur les boutons.
    };                                                                    // Fin de synchroniser.
    const reconstruire = () => {                                          // Reconstruit les boutons d'après les options.
      rangee.innerHTML = "";                                              // Vide les anciens boutons.
      for (const opt of select.options) {                                 // Crée un bouton par option du select.
        const btn = document.createElement("button");                     // Crée l'élément bouton.
        btn.type = "button";                                              // Évite de soumettre un formulaire.
        btn.className = "liste-bouton";                                   // Applique le style sombre du bouton.
        btn.textContent = opt.textContent;                                // Copie le texte de l'option.
        btn.dataset.valeur = opt.value;                                   // Mémorise la valeur de l'option.
        btn.disabled = opt.disabled;                                      // Copie l'état désactivé éventuel.
        btn.addEventListener("click", () => {                             // Réagit au clic sur le bouton.
          if (select.value === opt.value) return;                         // Ne fait rien si déjà choisi.
          select.value = opt.value;                                       // Met à jour la valeur du select.
          select.dispatchEvent(new Event("change", {bubbles: true}));     // Prévient les écouteurs de la page.
        });                                                               // Fin du clic.
        rangee.appendChild(btn);                                          // Ajoute le bouton à la rangée.
      }                                                                   // Fin de boucle sur les options.
      synchroniser();                                                     // Met en or le bouton correspondant à select.value.
    };                                                                    // Fin de reconstruire.
    select.parentNode.insertBefore(rangee, select.nextSibling);           // Insère la rangée juste après le select.
    reconstruire();                                                       // Crée les boutons initiaux.
    select.addEventListener("change", reconstruire);                      // Relit les options et la valeur à chaque change.
    new MutationObserver(reconstruire).observe(select, {childList: true, subtree: true, attributes: true, characterData: true}); // Suit les changements d'options.
  }                                                                       // Fin de monterBoutons.
  function traiter(select) {                                              // Prépare un select s'il est éligible.
    if (!select || select.dataset.liste || select.hasAttribute("data-pas-liste")) return; // Ignore si déjà traité ou exclu.
    select.dataset.liste = "1";                                           // Marque le select comme traité.
    const nb = select.options.length;                                     // Compte le nombre d'options.
    if (nb >= 8) monterRecherche(select);                                 // Ajoute la recherche si 8 options ou plus.
    else if ((nb === 2 || nb === 3) && !select.multiple) monterBoutons(select); // Sinon boutons si 2 ou 3 options simples.
  }                                                                       // Fin de traiter.
  function preparer(racine) {                                             // Cherche les select dans une zone du DOM.
    if (!racine) return;                                                  // Sécurité si le nœud est nul.
    if (racine.matches && racine.matches("select")) traiter(racine);      // Traite la racine si c'est un select.
    racine.querySelectorAll && racine.querySelectorAll("select").forEach(traiter); // Traite tous les select enfants.
  }                                                                       // Fin de preparer.
  const lancer = () => {                                                  // Démarre le traitement au chargement.
    preparer(document.body);                                              // Traite les select déjà présents dans la page.
    new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(n => n.nodeType === 1 && preparer(n)))) // Observe les ajouts dans le DOM.
      .observe(document.body, {childList: true, subtree: true});          // Surveille tout document.body.
  };                                                                      // Fin de lancer.
  document.readyState === "loading" ? addEventListener("DOMContentLoaded", lancer) : lancer(); // Lance dès que le DOM est prêt.
})();                                                                     // Exécute immédiatement le script.
</script>
"""


def ajouter_listes(page: str) -> str:                                     # Ajoute le bloc listes avant </body> une seule fois.
    if 'id="listes-communes"' in page or "</body>" not in page:           # N'ajoute rien si déjà présent ou sans </body>.
        return page                                                       # Retourne la page inchangée.
    i = page.rfind("</body>")                                             # Cherche la dernière balise fermante </body>.
    return page[:i] + BLOC + page[i:]                                     # Insère le bloc juste avant </body>.
