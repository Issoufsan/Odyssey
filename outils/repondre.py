# repondre.py : la DISCUSSION sous chaque réponse de Claude, commune aux 3 sites (Odyssey, Choix, Équipe ; demande d'Issouf du 10/12).
# Chaque site dessine la réponse de Claude dans un <details class="rep"> et y met :
#   data-doc   = le chemin du document dans la base (« notes/<id> » ou « reponses/<id> ») ;
#   data-suite = la suite de la discussion (JSON : [{qui: "issouf"|"claude", texte, choix, date}]) ;
#   data-choix = les choix proposés par Claude (JSON : ["A", "B"]) : Issouf clique au lieu d'écrire.
# Ce bloc ajoute dessous : la suite de la discussion, les boutons de choix, et « Répondre ».
# Une réponse d'Issouf est AJOUTÉE à « suite » du même document, avec « suite_lu: false » (jamais « lu: false » :
# une décision déjà appliquée ne doit pas être refaite). Claude la lit au début de la séance (/demarrer), ajoute sa réponse
# dans « suite » ({qui: "claude"}), vide « choix_proposes » et remet « suite_lu: true ».
# Tant que Claude n'a pas répondu, Issouf peut MODIFIER ou SUPPRIMER ses derniers messages (14/12, demande n° 1) ; et la ligne repliée
# montre « ⏳ en attente » (n° 2). Un <button data-modif-doc="notes/<id>"> permet aussi de modifier une note pas encore lue.
# Sécurité : rien de ce qui est écrit ici ne lance une commande ; une demande dangereuse se fait seulement dans le chat.

BLOC = r"""
<style id="repondre-commun">
.fil-rep{margin-top:10px;display:flex;flex-direction:column;gap:6px}
.fil-rep .msg{padding:6px 10px;border-radius:8px;font-size:15px;line-height:1.45;white-space:pre-wrap}
.fil-rep .msg.issouf{background:#2a2036;border-left:3px solid #f2cc73}
.fil-rep .msg.claude{background:#1c1726;border-left:3px solid #9de88c}
.fil-rep .msg small{display:block;color:#b9b0a0;font-size:12px}
.fil-rep .choix-rep{display:flex;flex-wrap:wrap;gap:6px}
.fil-rep button{font:600 15px Inter,system-ui,sans-serif;padding:8px 14px;min-height:40px;border-radius:8px;border:2px solid #d9b45c;background:#2a2036;color:#f2cc73;cursor:pointer}
.fil-rep button.plein{background:#d9b45c;color:#120f1a}
.fil-rep textarea{width:100%;min-height:70px;padding:8px;font:15px Inter,system-ui,sans-serif;color:#ece6d8;background:#0c0a12;border:2px solid #3d3350;border-radius:8px}
.fil-rep .etat-rep{font-size:13px;color:#b9b0a0}
.suppr-doc{font:600 13px Inter,system-ui,sans-serif;margin-left:8px;padding:4px 10px;min-height:32px;border-radius:6px;border:2px solid #3d3350;background:transparent;color:#ece6d8;cursor:pointer}
.fil-rep .outils-msg{display:flex;gap:6px;margin-top:6px}
.fil-rep .outils-msg button{font-size:13px;min-height:32px;padding:4px 10px;border-color:#3d3350;color:#ece6d8;background:transparent}
.fil-rep .outils-msg button.sur{border-color:#ff6b5e;color:#ff6b5e}
.att-fil{margin-left:8px;font-size:13px;color:#f2cc73;white-space:nowrap}
.modif-doc textarea{display:block;width:100%;min-height:80px;margin:8px 0;padding:8px;font:15px Inter,system-ui,sans-serif;color:#ece6d8;background:#0c0a12;border:2px solid #3d3350;border-radius:8px}
.suppr-doc.sur{border-color:#ff6b5e;color:#ff6b5e}
.imp-rep{display:inline-block;margin-right:6px;padding:1px 7px;border-radius:10px;font:600 12px/18px Inter,system-ui,sans-serif;background:#2a2036;color:#ece6d8;border:1px solid #3d3350;vertical-align:middle;white-space:nowrap} /* Pastille d'importance (repondre.py). */
.imp-rep.imp-1{border-color:#ff6b5e;color:#ffd0cb} /* Niveau 1 : à décider. */
.imp-rep.imp-2{border-color:#f2a65a;color:#ffe2c2} /* Niveau 2 : important. */
.imp-rep.imp-3{border-color:#3d3350;color:#b9b0a0} /* Niveau 3 : pour info. */
</style>
<script id="repondre-commun-js">
(() => {
  const esc = s => String(s ?? "").replace(/[&<>"']/g, c => ({"&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"}[c]));   // Jamais de HTML venu de la base.
  const lire = (el, nom) => { try { return JSON.parse(el.dataset[nom] || "[]"); } catch (e) { return []; } };   // Un champ JSON du <details>.
  let base = null;                                               // La base (seulement sur claude.ai).
  if (typeof claude !== "undefined" && typeof claude.use === "function") claude.use("db").then(db => { base = db; }).catch(() => {});
  const maintenant = () => new Date().toLocaleString("fr-FR", {day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit"});   // L'heure.
  // Le numéro du 1er message qu'Issouf peut encore changer : ceux écrits APRÈS la dernière réponse de Claude.
  const premierLibre = suite => { let i = suite.length; while (i > 0 && suite[i - 1].qui !== "claude") i--; return i; };
  // Change la discussion : on relit d'abord la base (Claude a pu répondre entre-temps), puis on écrit. « faire » renvoie la nouvelle suite, ou null.
  const changer = async (rep, faire, etat, ok) => {
    if (!base) { etat.textContent = "Envoi impossible ici : réponds dans le chat."; return; }
    etat.textContent = "Envoi…";
    try {
      const doc = base.doc(rep.dataset.doc), lu = await doc.get();
      const suite = faire(((lu.exists && lu.data()) || {}).suite || []);
      if (!suite) { etat.textContent = "Claude a déjà répondu à ce message : écris-en un nouveau."; return; }
      await doc.update({suite, suite_lu: premierLibre(suite) === suite.length});   // Plus aucun message à lire : rien n'attend Claude.
      rep.dataset.suite = JSON.stringify(suite); dessiner(rep, ok);   // Montré tout de suite.
    } catch (e) { etat.textContent = "Envoi impossible : réessaie plus tard."; }
  };
  // Envoie une réponse d'Issouf : ajoutée à la suite du document, « suite_lu » à faux.
  const envoyer = (rep, texte, choix, etat) => {
    changer(rep, suite => suite.concat([{qui: "issouf", texte, choix, date: maintenant()}]), etat, "✓ Envoyé : Claude te répondra à sa prochaine séance.");
  };
  // Retrouve dans la base le message montré à l'écran (même texte, même date), s'il est encore libre ; -1 sinon.
  const retrouver = (suite, m) => suite.findIndex((x, i) => i >= premierLibre(suite) && x.date === m.date && x.texte === m.texte && x.choix === m.choix);
  const IMP = {"1": "🔴 À décider", "2": "🟠 Important", "3": "⚪ Pour info"};   // Libellés des trois niveaux d'importance.
  const scoreImp = el => {                                        // Plus petit niveau d'importance dans l'enfant (Infinity si aucune réponse).
    const reps = el.matches("details.rep") ? [el] : [...el.querySelectorAll("details.rep")];   // Réponse(s) contenue(s) dans l'enfant.
    if (!reps.length) return Infinity;                            // Sans réponse : placé après ceux qui en ont.
    return Math.min(...reps.map(r => parseInt(r.dataset.importance, 10) || 3));   // Le plus petit nombre trouvé (défaut 3).
  };
  window.trierParImportance = conteneur => {                      // Trie les enfants directs du conteneur par importance croissante.
    if (!conteneur || conteneur.children.length < 2) return;      // Rien à trier si vide ou un seul enfant.
    const items = [...conteneur.children].map((el, i) => ({el, i, s: scoreImp(el)}));   // Capture l'ordre initial pour un tri stable.
    items.sort((a, b) => a.s - b.s || a.i - b.i);                 // Plus important d'abord, puis ordre initial.
    if (items.some((x, k) => x.i !== k)) items.forEach(x => conteneur.append(x.el));   // Réordonne seulement si l'ordre change.
  };
  // Dessine la discussion sous la réponse de Claude (refait si la page redessine la réponse).
  const dessiner = (rep, envoye) => {
    rep.querySelector(":scope > .fil-rep")?.remove();
    const fil = document.createElement("div"); fil.className = "fil-rep";
    const suite = lire(rep, "suite"), libre = premierLibre(suite), attend = libre < suite.length;   // attend = Issouf a écrit le dernier.
    const choix = suite.slice(libre).some(m => m.choix) ? [] : lire(rep, "choix");   // Déjà choisi : les boutons s'en vont (supprimer son choix les remet).
    const tete = rep.querySelector(":scope > summary"); tete?.querySelector(".att-fil")?.remove();
    tete?.querySelector(".imp-rep")?.remove();                    // Évite les doublons de pastille d'importance.
    const imp = IMP[rep.dataset.importance];                      // Niveau d'importance lu depuis data-importance.
    if (tete && imp) tete.insertAdjacentHTML("afterbegin", `<span class="imp-rep imp-${esc(rep.dataset.importance)}">${imp}</span>`);   // Pastille au début du summary.
    if (tete && attend) tete.insertAdjacentHTML("beforeend", '<span class="att-fil">⏳ ta réponse attend Claude</span>');   // Visible même replié.
    fil.innerHTML = suite.map((m, i) => `<div class="msg ${m.qui === "claude" ? "claude" : "issouf"}"><small>${m.qui === "claude" ? "💬 Claude" : "Toi"}${m.date ? " · " + esc(m.date) : ""}</small>`
        + `${m.choix ? "Choix : <b>" + esc(m.choix) + "</b>" + (m.texte ? "<br>" : "") : ""}${esc(m.texte)}`
        + `${i >= libre ? `<span class="outils-msg"><button type="button" data-modif-msg="${i}">✏️ Modifier</button><button type="button" data-suppr-msg="${i}">🗑️ Supprimer</button></span>` : ""}</div>`).join("")
      + (choix.length ? `<div class="choix-rep">${choix.map(c => `<button type="button" class="plein" data-choix-rep="${esc(c)}">${esc(c)}</button>`).join("")}</div>` : "")
      + `<button type="button" class="ouvrir-rep">Répondre</button><div class="ecrire-rep" hidden><textarea aria-label="Ta réponse à Claude"></textarea>`
      + `<button type="button" class="envoyer-rep plein">Envoyer</button></div>`
      + `<span class="etat-rep">${envoye || (attend ? "⏳ en attente de Claude" : "")}</span>`;
    rep.append(fil);
  };
  // Les clics : ouvrir la case, envoyer, ou choisir.
  document.addEventListener("click", e => {
    const rep = e.target.closest("details.rep[data-doc]"); if (!rep) return;
    const fil = rep.querySelector(":scope > .fil-rep"), etat = fil?.querySelector(".etat-rep");
    if (e.target.closest(".ouvrir-rep")) { const z = fil.querySelector(".ecrire-rep"); z.hidden = !z.hidden; if (!z.hidden) z.querySelector("textarea").focus(); }
    else if (e.target.closest(".envoyer-rep")) { const t = fil.querySelector("textarea").value.trim(); if (t) envoyer(rep, t, "", etat); else etat.textContent = "Écris quelque chose d'abord."; }
    else if (e.target.closest("[data-suppr-msg]")) {              // Supprimer son message : 2 clics (claude.ai bloque confirm()).
      const b = e.target.closest("[data-suppr-msg]"), m = lire(rep, "suite")[+b.dataset.supprMsg];
      if (!b.classList.contains("sur")) { b.classList.add("sur"); b.textContent = "⚠️ Sûr ? Clique encore"; setTimeout(() => { b.classList.remove("sur"); b.textContent = "🗑️ Supprimer"; }, 4000); return; }
      changer(rep, suite => { const i = retrouver(suite, m); return i < 0 ? null : suite.filter((x, k) => k !== i); }, etat, "✓ Supprimé.");
    } else if (e.target.closest("[data-modif-msg]")) {            // Modifier son message : une case à la place du texte.
      const b = e.target.closest("[data-modif-msg]"), i = b.dataset.modifMsg, m = lire(rep, "suite")[+i], boite = b.closest(".msg");
      boite.innerHTML = `<textarea aria-label="Modifier ta réponse"></textarea><button type="button" class="plein" data-garder-msg="${esc(i)}">Enregistrer</button>`;
      boite.querySelector("textarea").value = m.texte || ""; boite.querySelector("textarea").focus();
    } else if (e.target.closest("[data-garder-msg]")) {           // Enregistrer la modification.
      const b = e.target.closest("[data-garder-msg]"), m = lire(rep, "suite")[+b.dataset.garderMsg], t = b.closest(".msg").querySelector("textarea").value.trim();
      if (!t && !m.choix) { etat.textContent = "Écris quelque chose d'abord."; return; }
      changer(rep, suite => { const i = retrouver(suite, m); if (i < 0) return null; const s = suite.slice(); s[i] = {...s[i], texte: t, date: maintenant()}; return s; }, etat, "✓ Modifié.");
    } else if (e.target.closest("[data-choix-rep]")) envoyer(rep, fil.querySelector("textarea").value.trim(), e.target.closest("[data-choix-rep]").dataset.choixRep, etat);
  });
  // MODIFIER une note déjà envoyée, tant que Claude ne l'a pas lue : la case s'ouvre à côté du bouton.
  document.addEventListener("click", async e => {
    const b = e.target.closest("[data-modif-doc]"); if (!b) return;
    e.preventDefault(); e.stopPropagation();
    if (!base) { b.textContent = "Impossible ici"; return; }
    const doc = base.doc(b.dataset.modifDoc);
    try {
      const lu = await doc.get(), d = lu.exists ? lu.data() : null;
      if (!d || d.lu) { b.textContent = "Claude l'a déjà lue : réponds-lui en dessous"; return; }
      const z = document.createElement("span"); z.className = "modif-doc";   // La case, avec le texte actuel.
      z.innerHTML = '<textarea aria-label="Modifier ta note"></textarea><button type="button" class="suppr-doc">✓ Enregistrer</button>';
      z.querySelector("textarea").value = d.texte || ""; b.replaceWith(z); z.querySelector("textarea").focus();
      z.querySelector("button").addEventListener("click", async () => {
        const t = z.querySelector("textarea").value.trim(), bouton = z.querySelector("button"); if (!t) return;
        bouton.textContent = "Envoi…";
        try {
          const apres = await doc.get();                          // Claude l'a peut-être lue pendant que tu écrivais.
          if (!apres.exists || apres.data().lu) { bouton.textContent = "Trop tard : Claude l'a lue. Copie ton texte et réponds en dessous"; return; }
          await doc.update({texte: t, modifie_le: maintenant()}); bouton.textContent = "✓ Enregistré";
        } catch (x) { bouton.textContent = "Échec : réessaie"; }
      });
    } catch (x) { b.textContent = "Échec : réessaie"; }
  }, true);
  // SUPPRIMER un envoi (10/12, choix d'Issouf : seulement tant que Claude ne l'a pas lu). Chaque site met, à côté de
  // « ⏳ en attente », un <button class="suppr-doc" data-suppr-doc="notes/<id>"> (ou « reponses/<id> »).
  // Confirmation sur le bouton (claude.ai bloque confirm()) : 1er clic = « Sûr ? », 2e clic dans les 4 s = supprimé.
  // La page se redessine seule (la base prévient de la suppression).
  document.addEventListener("click", e => {
    const b = e.target.closest("[data-suppr-doc]"); if (!b) return;
    e.preventDefault(); e.stopPropagation();
    if (!base) { b.textContent = "Impossible ici"; return; }
    if (!b.classList.contains("sur")) {
      b.classList.add("sur"); b.dataset.avant = b.textContent; b.textContent = "⚠️ Sûr ? Clique encore";
      setTimeout(() => { if (b.isConnected && b.classList.contains("sur")) { b.classList.remove("sur"); b.textContent = b.dataset.avant; } }, 4000); return;
    }
    b.disabled = true; b.textContent = "Suppression…";
    base.doc(b.dataset.supprDoc).delete().catch(() => { b.disabled = false; b.classList.remove("sur"); b.textContent = "Échec : réessaie"; });
  }, true);
  // Chaque réponse de Claude qui apparaît (au départ ou redessinée par la page) reçoit sa discussion.
  const preparer = () => document.querySelectorAll("details.rep[data-doc]").forEach(rep => { if (!rep.querySelector(":scope > .fil-rep")) dessiner(rep, false); });
  new MutationObserver(preparer).observe(document.body, {childList: true, subtree: true});
  preparer();
})();
</script>
"""


# Les attributs à mettre sur le <details class="rep"> (en JavaScript, dans le modèle de chaque site) : voir en haut.
def ajouter(page: str) -> str:
    if 'id="repondre-commun"' in page or "</body>" not in page:   # Déjà là, ou pas une page complète.
        return page
    i = page.rfind("</body>")
    return page[:i] + BLOC + page[i:]
