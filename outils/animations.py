# animations.py : les ANIMATIONS communes aux 3 sites (Odyssey, Choix, Équipe ; 17/12 : délai retiré, demande d'Issouf).
# Un seul bloc (style + script) ajouté en bas de chaque page par son fabricant : corrigé une fois, partout.
#   - tout s'affiche tout de suite (pas d'apparition en glissant ni de défilement des nombres) ;
#   - une partie dépliée s'ouvre en douceur ;
#   - les cartes se soulèvent un peu sous la souris, les boutons s'enfoncent au clic ;
#   - « réduire les animations » demandé par l'ordinateur (accessibilité) : rien ne bouge.

BLOC = r"""
<style id="animations-communes">
@media (prefers-reduced-motion: no-preference){
  article,.badge-carte,.marche-p,.chiffres>*,details>summary{transition:transform .18s ease,box-shadow .18s ease,background-color .18s ease}
  article:hover,.badge-carte:hover,.chiffres>*:hover{transform:translateY(-3px);box-shadow:0 8px 22px rgba(0,0,0,.35)}
  details>summary:active{transform:scale(.99)}
  button,.opt,a{transition:transform .15s ease,filter .15s ease}
  button:hover,.opt:hover{filter:brightness(1.12)}button:active,.opt:active{transform:scale(.96)}
}
</style>
<script id="animations-communes-js">
(() => {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;   // Accessibilité : ne rien animer si l'utilisateur le demande.
  // Une partie dépliée s'ouvre en douceur (son contenu glisse et apparaît).
  document.addEventListener("toggle", ev => {
    const d = ev.target;
    if (!(d instanceof HTMLDetailsElement) || !d.open) return;
    for (const enfant of d.children) {
      if (enfant.tagName === "SUMMARY") continue;
      enfant.animate([{opacity: 0, transform: "translateY(-6px)"}, {opacity: 1, transform: "none"}], {duration: 260, easing: "ease-out"});
    }
  }, true);
})();
</script>
"""


# Ajoute le bloc d'animations en bas d'une page (avant </body>), une seule fois.
def animer(page: str) -> str:
    from repondre import ajouter                                 # La discussion sous les réponses de Claude (3 sites, 10/12).
    page = ajouter(page)
    from listes import ajouter_listes; page = ajouter_listes(page) # Améliore les listes déroulantes (<select>) sur les 3 sites.
    if 'id="animations-communes"' in page or "</body>" not in page:
        return page
    i = page.rfind("</body>")
    return page[:i] + BLOC + page[i:]
