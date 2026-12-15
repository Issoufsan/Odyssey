# choix_route_1412.py : 3 maquettes de la « route » du jeu (demande d'Issouf, 14/12) : remplacer la liste des prochaines étapes
# par un chemin à parcourir, avec assez de boutons pour venir le moins possible dans le chat. Appelé par fabriquer_choix.py.
# Les étapes et les versions sont les vraies (docs/OBJECTIF_V1.md) ; rien n'est envoyé depuis la maquette.

import html
import json
import re

import fabriquer_choix as f              # Les blocs communs.

IMAGES_VERSION = {"0.1": "photo_village_A", "0.2": "photo_chambre_propre", "0.3": "mini_crypte_face", "0.4": "photo_place",
                  "0.5": "lisiere_route", "0.6": "combat_scene", "1.0": "mini_chene"}   # Une vraie image du jeu par version.
# La version proposée pour chaque étape (début de son titre) ; les autres sont dans la 0.1. À corriger par Issouf avec les boutons.
VERSION_DE = {"Personnages": "0.2", "Forêts": "0.3", "Compagnons": "0.5", "Mini-jeu": "0.4"}


# Les vraies données : versions et étapes, en court.
def _donnees() -> dict:
    import fabriquer_suivi as s                                            # Les mêmes lectures que le site Odyssey.
    texte = lambda h: html.unescape(re.sub(r"<[^>]+>", "", h))             # Le texte sans balises.
    etapes = []
    for e in s.lire_route()["etapes"]:
        titre = texte(re.search(r"<strong>(.*?)</strong>", e["html"])[1])  # Le titre en gras.
        pourquoi = re.search(r"</strong> : ([^\n]*?)</(?:p|li)>\s*(?:</ul>)?\s*(?:</li>\s*</ol>)?\s*$", e["html"].split("Priorité")[-1])
        etapes.append({"id": e["numero"], "t": titre, "v": next((v for d, v in VERSION_DE.items() if titre.startswith(d)), "0.1"),
                       "p": e["priorite"], "r": texte(pourquoi[1]) if pourquoi else "", "ok": e["numero"] in (1, 5), "e": ""})
    objectifs = s.lire_objectifs()["liste"]                                # Les objectifs de la version en cours.
    return {"versions": [dict(v, img=IMAGES_VERSION[v["num"]]) for v in s.lire_versions()], "etapes": etapes,
            "valides": sum(o["etat"] == "✅" for o in objectifs), "objectifs": len(objectifs)}


STYLE = """<style>
.rt{font:16px/1.45 Inter,system-ui,sans-serif;color:var(--ink);background:#17131f;border:1px solid var(--bord);border-radius:12px;padding:14px;container-type:inline-size}
.rt *{box-sizing:border-box;min-width:0}.rt p{margin:0;max-width:none}.rt h4{margin:0;font:700 19px/1.2 Inter,system-ui,sans-serif;color:var(--or2)}
.rt button{font:600 15px/1.2 Inter,system-ui,sans-serif;color:var(--ink);background:var(--case2);border:1px solid var(--bord);border-radius:9px;min-height:44px;padding:8px 12px;cursor:pointer}
.rt button:hover{border-color:var(--or)}.rt button:focus-visible,.rt input:focus-visible{outline:3px solid var(--or2);outline-offset:2px}
.rt button[aria-pressed=true]{background:var(--or);border-color:var(--or2);color:#120f1a}.rt button:disabled{opacity:.4;cursor:default}
.rt input{font:16px Inter,system-ui,sans-serif;color:var(--ink);background:#0d0b13;border:1px solid var(--bord);border-radius:9px;min-height:44px;padding:8px 12px;width:100%}
.rt .doux{color:var(--doux);font-size:14px}.rt .rangee{display:flex;flex-wrap:wrap;gap:8px;align-items:center}
.rt .fiche{background:#221b30;border:1px solid var(--or);border-radius:10px;padding:14px;display:grid;gap:12px;margin:10px 0}
.rt .bas{position:sticky;bottom:8px;z-index:3;margin-top:14px;background:#0d0b13;border:1px solid var(--or);border-radius:10px;padding:10px 12px;display:grid;gap:8px}
.rt .bas ul{margin:0;padding-left:18px;font-size:14px;color:var(--doux)}.rt .bas .envoi{background:var(--or);color:#120f1a;border-color:var(--or2)}
.rt .vus summary{cursor:pointer;min-height:32px;font-size:14px}.rt .vus ul{max-height:130px;overflow:auto}
.rt .num{display:grid;place-items:center;flex:none;width:34px;height:34px;border-radius:50%;background:#3d3350;font-weight:800;color:var(--ink)}
.rt .num.ici{background:var(--or);color:#120f1a}.rt .num.ok{box-shadow:0 0 0 3px #9de88c}
.rt .ligne{display:flex;gap:10px;align-items:center;width:100%;text-align:left}.rt .ligne span:nth-child(2){flex:1}
.rt .carte{position:relative;border-radius:10px;overflow:hidden;background:#2f4a31}.rt .carte svg{position:absolute;inset:0;width:100%;height:100%}
.rt .lieu{position:absolute;transform:translate(-50%,-50%);width:124px;padding:0;min-height:0;background:#120f1a;border:3px solid #6b5a3a;overflow:hidden;display:block}
.rt .lieu img{display:block;width:100%;height:62px;object-fit:cover;image-rendering:pixelated}.rt .lieu b{display:block;padding:5px 6px 6px;font-size:13px;line-height:1.2}
.rt .lieu.loin img{filter:grayscale(.8) brightness(.6)}.rt .lieu.ici{border-color:var(--or2)}.rt .lieu[aria-pressed=true]{background:#120f1a;color:var(--or2);border-color:#fff}
.rt .heros{position:absolute;width:56px;height:56px;transform:translate(-50%,-100%);image-rendering:pixelated;object-fit:contain;pointer-events:none;z-index:2}
.rt .borne{display:flex;gap:12px;align-items:center;background:#120f1a;border:2px solid #6b5a3a;border-radius:10px;overflow:hidden;padding-right:12px;margin-left:0}
.rt .borne img{width:128px;height:72px;object-fit:cover;image-rendering:pixelated;flex:none}.rt .borne.loin img{filter:grayscale(.8) brightness(.6)}
.rt .pas{display:grid;grid-template-columns:96px minmax(0,1fr)}.rt .pas>div{padding:5px 0}.rt .pas svg{width:96px;height:100%;min-height:56px;display:block;overflow:visible}
.rt .sentier{position:relative}.rt .sentier .num{position:absolute;top:28px;transform:translate(-50%,-50%)}
.rt .ruban{display:grid;grid-template-columns:repeat(7,minmax(0,1fr));gap:4px;margin-bottom:14px}.rt .ruban button{padding:6px 4px;font-size:13px}
.rt .cols{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px;align-items:start}.rt .cols>section{background:#120f1a;border-radius:10px;padding:10px;display:grid;gap:8px}
@container(max-width:640px){.rt .cols{grid-template-columns:minmax(0,1fr)}.rt .ruban{grid-template-columns:repeat(4,minmax(0,1fr))}.rt .lieu{width:104px}.rt .pas{grid-template-columns:64px minmax(0,1fr)}.rt .pas svg{width:64px}.rt .borne img{width:92px}}
</style>"""

SCRIPT = """<script>{
const DR = __DONNEES__;   // Les vraies versions et étapes.
const ech = t => String(t).replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));   // Texte sans balises.
const ICI = '0.1';        // La version en cours.
const PR = {haute:'🔺 haute', moyenne:'🔸 moyenne', basse:'🔹 basse'};   // Les priorités.
document.querySelectorAll('.rt').forEach(boite => {   // Chaque maquette a sa propre copie : on peut tout essayer.
  if (boite.dataset.pret) return; boite.dataset.pret = 1;   // Déjà construite.
  const forme = boite.dataset.forme;                  // A (carte), B (sentier), C (tableau), AB (carte puis sentier) ou AC (carte puis tableau).
  let avis;                                           // AB : ma réponse à chaque étape recommandée (prise ou non).
  let L, notes, vue, choisi, envoye;                  // Étapes, changements, version ouverte, étape ouverte, déjà envoyé.
  const debut = () => { L = DR.etapes.map(e => ({...e})); notes = []; avis = {}; vue = ICI; choisi = null; envoye = false; };
  debut();
  const rang = e => L.indexOf(e) + 1;                 // Le numéro = la place dans la liste.
  const noter = t => { notes.push(t); envoye = false; };   // Garde un changement à envoyer.
  const num = e => `<span class="num ${rang(e) === 1 ? 'ici' : ''} ${e.ok ? 'ok' : ''}">${rang(e)}</span>`;
  const b = (a, t, plus = '') => `<button type="button" data-a="${a}" ${plus}>${t}</button>`;   // Un bouton d'action.
  const ligne = e => `<button type="button" class="ligne" data-etape="${e.id}" aria-expanded="${choisi === e.id}">${forme.includes('B') ? '' : num(e)}<span>${ech(e.t)}<br><span class="doux">${PR[e.p] || ''}${e.ok ? ' · accord donné' : ''}${e.e ? ' · ' + ech(e.e) : ''}</span></span></button>${choisi === e.id ? fiche(e) : ''}`;
  const fiche = e => `<div class="fiche">
    <p>${ech(e.r || '')}</p>
    <div class="rangee">${b('accord', e.ok ? '✅ Accord donné : Claude peut la faire' : 'Donner mon accord', `aria-pressed="${e.ok}"`)}</div>
    <div class="rangee">${b('haut', '⬆ Monter', rang(e) === 1 ? 'disabled' : '')}${b('bas', '⬇ Descendre', rang(e) === L.length ? 'disabled' : '')}${b('premier', '▶ Faire maintenant')}${b('pause', e.e === 'en pause' ? 'Reprendre' : '⏸ Pause')}</div>
    <div><p class="doux">Version</p><div class="rangee">${DR.versions.map(v => b('v' + v.num, v.num, `aria-pressed="${e.v === v.num}"`)).join('')}</div></div>
    <div><p class="doux">Quand tu l'as testée</p><div class="rangee">${b('marche', '👍 Ça marche')}${b('casse', '🔁 Pas réglé')}</div></div>
    <div class="rangee"><input id="mot-${forme}" aria-label="Un mot pour Claude" placeholder="Un mot pour Claude" style="flex:1 1 180px;width:auto">${b('mot', 'Ajouter le mot')}</div></div>`;
  const tete = v => `<div class="rangee" style="margin:14px 0 8px"><h4 style="flex:1">${v.num} · ${ech(v.nom)}</h4><span class="doux">${v.num === ICI ? DR.valides + ' objectif validé par toi sur ' + DR.objectifs : 'plus tard'}</span></div><p class="doux" style="margin-bottom:10px">${ech(v.quoi)}</p>`;
  const etapesDe = n => L.filter(e => e.v === n);    // Les étapes d'une version.
  const ajout = () => `<div class="rangee" style="margin-top:10px"><input id="neuf-${forme}" aria-label="Nouvelle étape" placeholder="Nouvelle étape ou idée pour la ${vue}" style="flex:1 1 180px;width:auto">${b('neuf', '+ Ajouter')}</div>`;
  const bas = () => { const p = L.filter(e => e.ok && e.e !== 'en pause');   // Le programme de la prochaine séance, toujours visible.
    return `<div class="bas"><p><b>Prochaine séance :</b> ${p.length ? p.slice(0, 3).map(e => rang(e) + '. ' + ech(e.t)).join(' → ') + (p.length > 3 ? ' → et ' + (p.length - 3) + ' autres' : '') : 'aucune étape avec ton accord'}</p>
    ${notes.length ? `<details class="vus"><summary>Voir mes changements (${notes.length})</summary><ul>${notes.map(n => `<li>${ech(n)}</li>`).join('')}</ul></details>` : ''}
    <div class="rangee">${b('envoyer', envoye ? '✓ Envoyé (essai)' : notes.length ? 'Envoyer mes changements (' + notes.length + ')' : 'Rien à envoyer', `class="envoi" ${notes.length && !envoye ? '' : 'disabled'}`)}${b('zero', 'Tout annuler', notes.length ? '' : 'disabled')}</div></div>`; };

  const carte = () => {   // A : la carte, un lieu par version, reliés par un chemin.
    const large = boite.clientWidth - 30, cols = large > 640 ? 4 : 2, rangs = Math.ceil(DR.versions.length / cols), h = 150, H = rangs * h + 40;
    const P = DR.versions.map((v, i) => { const r = Math.floor(i / cols), c = r % 2 ? cols - 1 - i % cols : i % cols; return [large * (c + .5) / cols, r * h + 100 + (i % 2 ? 14 : -10)]; });
    const trace = P.map((p, i) => { if (!i) return `M${p}`; const q = P[i - 1], m = (q[1] + p[1]) / 2; return Math.abs(q[0] - p[0]) < 5 ? `C${q[0] + 46},${q[1] + 40} ${p[0] + 46},${p[1] - 40} ${p}` : `C${(q[0] + p[0]) / 2},${q[1] + 34} ${(q[0] + p[0]) / 2},${p[1] - 34} ${p}`; }).join('');
    const arbres = Array.from({length: Math.round(large / 26)}, (_, i) => { const x = (i * 97) % large, y = (i * 61) % H; return `<circle cx="${x}" cy="${y}" r="${9 + i % 6}" fill="#25402b"/><circle cx="${x - 3}" cy="${y - 4}" r="${5 + i % 4}" fill="#3f6a3c"/>`; }).join('');
    return `<div class="carte" style="height:${H}px"><svg aria-hidden="true">${arbres}<path d="${trace}" fill="none" stroke="#6b4f2c" stroke-width="20" stroke-linecap="round"/><path d="${trace}" fill="none" stroke="#c9a56a" stroke-width="13" stroke-linecap="round"/></svg>
      ${DR.versions.map((v, i) => `<button type="button" class="lieu ${v.num === ICI ? 'ici' : 'loin'}" data-vue="${v.num}" aria-pressed="${vue === v.num}" style="left:${P[i][0]}px;top:${P[i][1]}px"><img src="images/nouveau/${v.img}.png" alt=""><b>${v.num} ${ech(v.nom)}<br><span class="doux" style="font-size:13px">${etapesDe(v.num).length || 'aucune'} étape${etapesDe(v.num).length > 1 ? 's' : ''}</span></b></button>`).join('')}
      <img class="heros" src="images/nouveau/heros_face.png" alt="Tu es ici" style="left:${P[0][0]}px;top:${P[0][1] - 42}px"></div>${forme === 'AB' ? interieur() : forme === 'AC' ? colonnes() + conseils(DR.versions.find(v => v.num === vue)) : `${tete(DR.versions.find(v => v.num === vue))}<div style="display:grid;gap:8px">${etapesDe(vue).map(ligne).join('') || '<p>Aucune étape prévue ici pour l\\'instant.</p>'}</div>${ajout()}`}`; };

  const pas = (e, a, z) => `<div class="pas"><div class="sentier" style="padding:0"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><path d="M${a},0C${a},50 ${z},50 ${z},100" fill="none" stroke="#c9a56a" stroke-width="12" vector-effect="non-scaling-stroke"/></svg><span style="position:absolute;top:0;left:${(a + z) / 2}%">${num(e)}</span></div><div>${ligne(e)}</div></div>`;   // Un pas du sentier.
  const prevu = v => v.num === ICI ? [] : v.quoi.replace(/\\.$/, '').split(/, (?![^(]*\\))/);   // Ce que le projet prévoit déjà pour une version.
  const conseils = v => {   // AB et AC : ce que Claude recommande pour la version ouverte, puis les idées.
    const R = prevu(v).map((t, i) => [t, v.num + '-' + i]).filter(r => !avis[r[1]]);
    return `${R.length ? `<h4 style="margin:18px 0 8px">Prévu ou recommandé pour la ${v.num}</h4><div style="display:grid;gap:8px">${R.map(([t, c]) => `<div class="rangee" style="background:#120f1a;border:1px dashed var(--or);border-radius:9px;padding:8px 12px"><span style="flex:1 1 200px">${ech(t[0].toUpperCase() + t.slice(1))}</span>${b('prendre', '+ Mettre sur le sentier', `data-c="${c}"`)}${b('refuser', 'Pas maintenant', `data-c="${c}"`)}</div>`).join('')}</div>` : ''}
      <h4 style="margin:18px 0 8px">Tes idées pour la ${v.num}</h4><div class="rangee"><input id="neuf-${forme}" aria-label="Ton idée" placeholder="Écris une idée ou une étape" style="flex:1 1 180px;width:auto">${b('idee', '💡 Noter l\\'idée')}${b('neuf', '+ En faire une étape')}</div>`; };
  const interieur = () => {   // AB : la version ouverte = son sentier, ce que Claude recommande, puis les idées.
    const v = DR.versions.find(x => x.num === vue), X = i => 50 + 30 * Math.sin(i * 1.1);
    return `<div class="rangee" style="margin:14px 0 4px"><h4 style="flex:1">${v.num} · ${ech(v.nom)}</h4><span class="doux">${v.num === ICI ? 'Tu es ici · ' + DR.valides + ' objectif validé sur ' + DR.objectifs : 'plus tard'}</span></div>
      <p class="doux" style="margin-bottom:10px">Touche une étape pour la régler.</p>${etapesDe(vue).map((e, i) => pas(e, X(i), X(i + 1))).join('') || '<p>Le sentier est vide : prends une étape recommandée, ou ajoute la tienne.</p>'}
      ${conseils(v)}`; };

  const sentier = () => {   // B : un seul sentier qui descend ; bornes = versions, pas = étapes.
    let k = 0; const X = i => 50 + 30 * Math.sin(i * 1.1);   // La place du sentier, de gauche à droite (en %).
    return '<div class="sentier">' + DR.versions.map(v => `<div class="borne ${v.num === ICI ? '' : 'loin'}"><img src="images/nouveau/${v.img}.png" alt=""><div style="padding:8px 0"><h4>${v.num} · ${ech(v.nom)}</h4><p class="doux">${v.num === ICI ? 'Tu es ici · ' + DR.valides + ' objectif validé sur ' + DR.objectifs : (etapesDe(v.num).length || 'Aucune') + ' étape' + (etapesDe(v.num).length > 1 ? 's' : '') + ' pour l\\'instant'}</p></div></div>`
      + etapesDe(v.num).map(e => { const a = X(k), z = X(++k); return `<div class="pas"><div class="sentier" style="padding:0"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><path d="M${a},0C${a},50 ${z},50 ${z},100" fill="none" stroke="#c9a56a" stroke-width="12" vector-effect="non-scaling-stroke"/></svg><span style="position:absolute;top:0;left:${(a + z) / 2}%">${num(e)}</span></div><div>${ligne(e)}</div></div>`; }).join('')).join('') + '</div>' + ajout(); };

  const tableau = () => `<div class="ruban">${DR.versions.map(v => `<button type="button" data-vue="${v.num}" aria-pressed="${vue === v.num}">${v.num}<br>${ech(v.nom)}</button>`).join('')}</div>${colonnes()}${ajout()}`;   // C : le ruban des versions, puis les colonnes.
  const colonnes = () => {   // C et AC : la version ouverte, en 3 colonnes.
    const de = etapesDe(vue), sec = (t, l, vide) => `<section><h4>${t} (${l.length})</h4>${l.map(ligne).join('') || `<p class="doux">${vide}</p>`}</section>`;
    return `${tete(DR.versions.find(v => v.num === vue))}
      <div class="cols">${sec('En cours', de.filter(e => rang(e) === 1), 'Rien en cours ici.')}${sec('Accord donné', de.filter(e => e.ok && rang(e) > 1), 'Ouvre une étape et donne ton accord : elle passe ici.')}${sec('À décider', de.filter(e => !e.ok && rang(e) > 1), 'Plus rien à décider.')}</div>`; };

  const dessiner = () => { boite.innerHTML = {A: carte, B: sentier, C: tableau, AB: carte, AC: carte}[forme]() + bas(); };   // Redessine tout.
  boite.addEventListener('click', ev => {
    const c = ev.target.closest('button'); if (!c) return;
    if (c.dataset.vue) { vue = c.dataset.vue; choisi = null; }                             // Une version.
    else if (c.dataset.etape) choisi = choisi === +c.dataset.etape ? null : +c.dataset.etape;   // Une étape : s'ouvre ou se ferme.
    else {
      const a = c.dataset.a, e = L.find(x => x.id === choisi), i = L.indexOf(e);           // L'action, et l'étape ouverte.
      const aller = j => { L.splice(i, 1); L.splice(j, 0, e); };                           // Change sa place.
      if (a === 'accord') { e.ok = !e.ok; noter((e.ok ? 'Accord donné : ' : 'Accord retiré : ') + e.t); }
      if (a === 'haut') { aller(i - 1); noter('Monter : ' + e.t); }
      if (a === 'bas') { aller(i + 1); noter('Descendre : ' + e.t); }
      if (a === 'premier') { aller(0); e.ok = true; noter('Faire maintenant : ' + e.t); }
      if (a === 'pause') { e.e = e.e === 'en pause' ? '' : 'en pause'; noter((e.e ? 'En pause : ' : 'Reprendre : ') + e.t); }
      if (a === 'marche') { e.e = 'testée, ça marche'; noter('Ça marche : ' + e.t); }
      if (a === 'casse') { e.e = 'pas réglé'; noter('Pas réglé : ' + e.t); }
      if (/^v\\d/.test(a)) { e.v = a.slice(1); vue = e.v; noter('Version ' + e.v + ' : ' + e.t); }
      if (a === 'mot') { const m = boite.querySelector('#mot-' + forme).value.trim(); if (!m) return; noter('Mot sur « ' + e.t + ' » : ' + m); }
      if (a === 'neuf') { const t = boite.querySelector('#neuf-' + forme).value.trim(); if (!t) return; L.push({id: Date.now(), t, v: vue, p: '', r: 'Ajoutée par toi.', ok: false, e: 'nouvelle'}); noter('Nouvelle étape (' + vue + ') : ' + t); }
      if (a === 'idee') { const t = boite.querySelector('#neuf-' + forme).value.trim(); if (!t) return; noter('Idée pour la ' + vue + ' : ' + t); }
      if (a === 'prendre' || a === 'refuser') {                                            // Une étape recommandée : prise ou laissée.
        const t = prevu(DR.versions.find(v => v.num === vue))[+c.dataset.c.split('-')[1]]; avis[c.dataset.c] = a;
        if (a === 'prendre') L.push({id: Date.now(), t: t[0].toUpperCase() + t.slice(1), v: vue, p: 'moyenne', r: 'Recommandée par Claude, prise par toi.', ok: false, e: ''});
        noter((a === 'prendre' ? 'Prise pour la ' : 'Pas maintenant, ') + vue + ' : ' + t); }
      if (a === 'envoyer') envoye = true;                                                  // Maquette : rien ne part vraiment.
      if (a === 'zero') debut();
    }
    dessiner();
  });
  dessiner();
  boite.closest('details')?.addEventListener('toggle', dessiner);   // La carte a besoin de la vraie largeur : redessinée à l'ouverture.
  if (forme[0] === 'A') { let l = 0; new ResizeObserver(() => { if (boite.clientWidth !== l) { l = boite.clientWidth; dessiner(); } }).observe(boite); }
});
}</script>"""


# Une maquette : la boîte vide que le script remplit (le style une fois au début, le script une fois à la fin).
def route(forme: str) -> str:
    donnees = json.dumps(_donnees(), ensure_ascii=False).replace("</", "<\\/")
    return ((STYLE if forme in ("A", "AB", "AC") else "") + f'<div class="rt" data-forme="{forme}"></div>'
            + (SCRIPT.replace("__DONNEES__", donnees) if forme in ("C", "AB", "AC") else ""))


# La page du site des choix.
def pages() -> list:
    p = lambda *a: dict(f.proposition(*a), libre=True)                     # « libre » : une vraie page, pas un écran de jeu réduit.
    return [{"id": "route_v3", "nom": "La route du jeu : carte + tableau", "titre": "La route du jeu : la carte, puis le tableau de bord",
             "intro": "Ton choix A + C réuni. Tout est cliquable, avec les vraies étapes ; c'est un essai, rien n'est envoyé. "
                      "Les étapes 1 et 5 ont déjà ton accord : elles sont dans les bonnes colonnes.",
             "choisir": [p("AC", "La carte, puis le tableau de bord", "En haut, la carte des versions. Touche un lieu : ses étapes s'ouvrent dessous en trois colonnes (en cours, accord donné, à décider). "
                           "Tu touches une étape pour la régler, tu prends ou laisses ce que Claude recommande, et tu notes tes idées.", route("AC"))]},
            {"id": "route_v2", "nom": "La route du jeu : carte + sentier", "titre": "La route du jeu : la carte, puis le sentier",
             "intro": "Ton choix A + B réuni. Tout est cliquable, avec les vraies étapes ; c'est un essai, rien n'est envoyé. "
                      "La liste « Prévu ou recommandé » vient du plan des versions : dans la vraie page, ce qui est déjà fait n'y sera plus.",
             "choisir": [p("AB", "La carte, puis le sentier", "En haut, la carte des versions. Touche un lieu : son sentier s'ouvre dessous. Tu règles chaque étape (accord, ordre, version, test), "
                           "tu prends ou laisses ce que Claude recommande pour les prochaines versions, et tu notes tes idées.", route("AB"))]},
            {"id": "route", "nom": "La route du jeu", "titre": "La route du jeu (feuille de route du site Odyssey)",
             "intro": "Tout est cliquable, avec les vraies étapes ; c'est un essai, rien n'est envoyé. Dans les 3 idées : tu donnes ton accord d'avance, "
                      "tu changes l'ordre ou la version, tu dis si ça marche, puis tu envoies tout en une fois. Dans le chat, il reste un seul mot à écrire : « demarrer ».",
             "choisir": [p("A", "La carte", "Un lieu par version, reliés par un chemin ; le héros est là où nous en sommes. Touche un lieu pour voir ses étapes.", route("A")),
                         p("B", "Le sentier", "Un seul chemin qui descend : toutes les versions et toutes les étapes à la suite, sans rien ouvrir. Plus long à faire défiler.", route("B")),
                         p("C", "Le tableau de bord", "Les versions en haut, puis trois colonnes : en cours, accord donné, à décider. Le plus rapide pour décider, mais moins « voyage ».", route("C"))]}]
