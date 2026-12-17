# animations.py : les ANIMATIONS communes aux 3 sites (Odyssey, Choix, Équipe ; demande d'Issouf du 09/12 : « il manque
# du dynamisme »). Un seul bloc (style + script) ajouté en bas de chaque page par son fabricant : corrigé une fois, partout.
#   - les blocs apparaissent en glissant quand on arrive dessus (aussi ceux ajoutés plus tard par le script de la page) ;
#   - une partie dépliée s'ouvre en douceur ;
#   - les nombres (points, chiffres) défilent jusqu'à leur valeur ;
#   - les cartes se soulèvent un peu sous la souris ; le podium monte.
#   - « réduire les animations » demandé par l'ordinateur (accessibilité) : rien ne bouge.

BLOC = r"""
<style id="animations-communes">
@media (prefers-reduced-motion: no-preference){
  .anim-entree{opacity:0;transform:translateY(14px);transition:opacity .45s ease,transform .45s cubic-bezier(.2,.7,.3,1);transition-delay:var(--retard,0ms)}
  .anim-entree.anim-vu{opacity:1;transform:none}
  article,.badge-carte,.marche-p,.chiffres>*,details>summary{transition:transform .18s ease,box-shadow .18s ease,background-color .18s ease}
  article:hover,.badge-carte:hover,.chiffres>*:hover{transform:translateY(-3px);box-shadow:0 8px 22px rgba(0,0,0,.35)}
  details>summary:active{transform:scale(.99)}
  .marche-p.anim-vu{animation:anim-monte .7s cubic-bezier(.2,.8,.3,1.2) both;transform-origin:bottom}
  @keyframes anim-monte{from{transform:scaleY(0);opacity:0}to{transform:none;opacity:1}}
  button,.opt,a{transition:transform .15s ease,filter .15s ease}
  button:hover,.opt:hover{filter:brightness(1.12)}button:active,.opt:active{transform:scale(.96)}
}
</style>
<script id="animations-communes-js">
(() => {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches || !("IntersectionObserver" in window)) return;   // Accessibilité.
  // Ce qui apparaît en glissant (jamais l'en-tête, qui se cache déjà tout seul).
  const CIBLES = "h2, article, details, .chiffres > *, table.stack tbody tr, .marche-p, .badge-carte, .reprise, .etapes > li, pre";
  const vus = new WeakSet();                                    // Déjà préparés (une seule fois chacun).
  const ecran = new IntersectionObserver(entrees => {
    let n = 0;                                                  // Ceux qui arrivent ensemble : l'un après l'autre.
    for (const e of entrees) {
      if (!e.isIntersecting) continue;
      e.target.style.setProperty("--retard", Math.min(n++ * 45, 360) + "ms");
      e.target.classList.add("anim-vu");
      ecran.unobserve(e.target);                                // Une fois vu, il reste là.
      compter(e.target);
    }
  }, {threshold: 0.08});
  // Prépare les nouveaux blocs (au départ, et chaque fois que la page en ajoute).
  function preparer(racine) {
    racine.querySelectorAll?.(CIBLES).forEach(el => {
      if (vus.has(el) || el.closest("header, nav, .onglets, #pages")) return;
      if (el.parentElement && el.parentElement.closest(".anim-entree:not(.anim-vu)")) return;   // Son parent glisse déjà.
      vus.add(el);
      el.classList.add("anim-entree");                          // Caché, puis il glisse en place quand on le voit.
      ecran.observe(el);
    });
  }
  // Les nombres défilent jusqu'à leur valeur (seulement un nombre entier seul : « 15 », pas « 2 h 05 »).
  function compter(racine) {
    const els = [racine, ...racine.querySelectorAll("td.pts, .chiffres b, .marche-p small")];
    for (const el of els) {
      if (!el.matches || !el.matches("td.pts, .chiffres b, .marche-p small") || el.dataset.compte) continue;
      const m = /^(\D*)(\d{1,5})(\D*)$/.exec(el.textContent.trim());
      if (!m || +m[2] < 2) continue;
      el.dataset.compte = "1";
      const fin = +m[2], debut = performance.now(), duree = 700;
      const pas = t => {
        const k = Math.min(1, (t - debut) / duree), v = Math.round(fin * (1 - Math.pow(1 - k, 3)));
        el.textContent = m[1] + v + m[3];
        if (k < 1) requestAnimationFrame(pas);
      };
      requestAnimationFrame(pas);
    }
  }
  // Une partie dépliée s'ouvre en douceur (son contenu glisse et apparaît).
  document.addEventListener("toggle", ev => {
    const d = ev.target;
    if (!(d instanceof HTMLDetailsElement) || !d.open) return;
    for (const enfant of d.children) {
      if (enfant.tagName === "SUMMARY") continue;
      enfant.animate([{opacity: 0, transform: "translateY(-6px)"}, {opacity: 1, transform: "none"}], {duration: 260, easing: "ease-out"});
    }
  }, true);
  const lancer = () => {
    preparer(document);
    new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(n => n.nodeType === 1 && (vus.has(n) || preparer(n.parentElement || n)))))
      .observe(document.body, {childList: true, subtree: true});
  };
  document.readyState === "loading" ? addEventListener("DOMContentLoaded", lancer) : lancer();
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
