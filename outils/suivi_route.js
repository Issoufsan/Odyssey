// --- LA ROUTE DU JEU (15/12) : la carte des versions, puis le tableau de bord (maquette A + C choisie par Issouf) ---
// Mis dans la page par fabriquer_suivi.py, à la place de « /*ROUTE*/ » de suivi_modele.html.
// Chaque changement est une « opération » {a, el, titre, dit, …}. La page les rejoue sur les vraies étapes pour montrer le résultat ;
// « Envoyer » les met toutes dans UNE note (cle « route », champ « ops »), et outils/appliquer_projet.py les rejoue de la même façon.
const R = {vue: D.version, type: 'tout', ouverts: new Set(), plis: new Map(), ops: [], docs: null, message: '', barreOuverte: false};   // Version montrée, filtre, lignes ouvertes, listes pliées ou non, changements pas envoyés, notes de la base, barre du bas repliée par défaut.
try { const garde = JSON.parse(localStorage.getItem('odyssey-route') || '[]'); if (Array.isArray(garde)) R.ops = garde; } catch (e) {}   // Pas envoyés la dernière fois : on les retrouve.
const garderOps = () => { try { localStorage.setItem('odyssey-route', JSON.stringify(R.ops)); } catch (e) {} };   // Gardés dans le navigateur.
const FILTRES_TYPE = [['tout', 'Tout'], ['jeu', '🎮 Jeu'], ['sites', '🌐 Sites'], ['orga', '🧰 Orga']];   // Les 4 boutons de filtre par type d'étape.
try { const t = localStorage.getItem('odyssey-route-type'); if (FILTRES_TYPE.some(([k]) => k === t)) R.type = t; } catch (e) {}   // Filtre choisi gardé d'une visite à l'autre.
const enAttente = () => (R.docs || []).filter(n => n.cle === 'route' && !n.lu && Array.isArray(n.ops)).sort((a, b) => (a.quand || 0) - (b.quand || 0));   // Envoyés, pas encore appliqués par Claude.

const rejouer = ops => {   // Les étapes telles qu'elles seront une fois les changements appliqués.
  const L = D.route.etapes.map(e => ({...e, t: titreCourt(e.html), pause: e.etat === 'pause'}));
  const finies = D.route.terminees.filter(e => e.tester).map(e => ({...e, t: titreCourt(e.html)})), vus = new Set();   // Étapes finies à tester ; recommandations déjà traitées.
  const trouver = (liste, o) => liste.find(e => e.cle === o.el) || liste.find(e => e.t === o.titre);   // Par la clé, sinon par le titre.
  const avantPause = () => { const i = L.findIndex(e => e.pause); return i < 0 ? L.length : i; };   // Une nouvelle étape se met avant celles en pause.
  ops.forEach(o => {
    if (o.a === 'prendre' || o.a === 'refuser') vus.add(o.val + '|' + o.texte);
    if (o.a === 'neuf' || o.a === 'prendre') {   // Une nouvelle étape.
      L.splice(avantPause(), 0, {cle: o.el, t: o.texte, html: '<p>' + (o.a === 'neuf' ? 'Ajoutée par toi.' : 'Recommandée par Claude, prise par toi.') + '</p>',
        version: o.val, type: 'jeu', priorite: '', etat: 'afaire', pause: false, accord: false, nouveau: true});
      return;
    }
    const f = trouver(finies, o);
    if (f && (o.a === 'marche' || o.a === 'casse')) { f.avis = o.a; return; }   // Une étape finie, testée.
    const e = trouver(L, o); if (!e) return;   // Étape disparue entre-temps : Claude le verra dans la note.
    if (o.a === 'accord') e.accord = o.val;
    if (o.a === 'version') e.version = o.val;
    if (o.a === 'reprendre') e.pause = false;
    if (o.a === 'marche' || o.a === 'casse') e.avis = o.a;
    if (o.a === 'pause') { e.pause = true; L.push(...L.splice(L.indexOf(e), 1)); }   // En pause : tout en bas.
    if (o.a === 'maintenant') { e.pause = false; e.accord = true; L.unshift(...L.splice(L.indexOf(e), 1)); }   // En premier, avec ton accord.
    if (o.a === 'placer') {   // Juste avant ou juste après une autre étape.
      const but = L.find(x => x.cle === (o.avant || o.apres));
      if (but && but !== e) { L.splice(L.indexOf(e), 1); L.splice(L.indexOf(but) + (o.avant ? 0 : 1), 0, e); }
    }
  });
  return {L, finies, vus};
};
const etatRoute = () => rejouer([...enAttente().flatMap(n => n.ops), ...R.ops]);   // D'abord ce qui est envoyé, puis ce qui ne l'est pas.
const prete = e => (e.accord || e.version === D.version || !e.version) && !(e.pause !== undefined ? e.pause : e.etat === 'pause');   // Prête : version en cours ou accord donné, et pas en pause.

const bt = (a, el, texte, plus = '') => `<button type="button" class="bouton" data-a="${a}" data-el="${esc(el)}" ${plus}>${texte}</button>`;   // Un bouton d'action.
const voisine = (L, e, sens) => {   // L'étape juste au-dessus ou au-dessous, dans la même version.
  let i = L.indexOf(e) + sens;
  while (L[i] && (L[i].version !== e.version || L[i].pause !== e.pause)) i += sens;
  return L[i];
};
const AVIS = {marche: '👍 Ça marche', casse: '🔁 Pas réglé'};   // Ton avis après l'essai.
const boutonsAvis = e => bt('marche', e.cle, AVIS.marche, `aria-pressed="${e.avis === 'marche'}"`) + bt('casse', e.cle, AVIS.casse, `aria-pressed="${e.avis === 'casse'}"`);

const ligneRoute = (e, L) => {   // Une étape : sa ligne repliée, puis ses réglages.
  const rang = L.indexOf(e) + 1, petit = t => ` <span class="type">${t}</span>`;
  return `<details class="el ${e.pause ? 'pause' : e.etat}" data-cle="${esc(e.cle)}" ${R.type !== 'tout' && e.type !== R.type ? 'hidden' : ''} ${R.ouverts.has(e.cle) ? 'open' : ''}>
    <summary><span class="rond ${rang === 1 ? 'ici' : ''} ${prete(e) ? 'ok' : ''}">${rang}</span><span>${esc(e.t)}${petit(TYPES[e.type] || '')}${e.priorite ? petit(PRIORITES[e.priorite] || '') : ''}${e.nouveau ? ' <span class="badge">✨ Nouveau</span>' : ''}${e.etat === 'encours' && rang > 1 ? petit('🔨 commencée') : ''}${e.pause ? petit('⏸️ en pause') : ''}${e.avis ? petit(AVIS[e.avis]) : ''}</span></summary>
    <div class="corps"><div>${e.html}</div>
    <div class="rangee">${e.version === D.version || !e.version ? '<span class="doux">Version en cours : Claude la fait sans demander d\'accord</span>' : bt('accord', e.cle, e.accord ? '✅ Accord donné : Claude peut la faire' : 'Donner mon accord', `aria-pressed="${!!e.accord}"`)}</div>
    <div class="rangee">${bt('haut', e.cle, '⬆ Monter', voisine(L, e, -1) ? '' : 'disabled')}${bt('bas', e.cle, '⬇ Descendre', voisine(L, e, 1) ? '' : 'disabled')}${bt('maintenant', e.cle, '▶ Faire maintenant', rang === 1 && prete(e) ? 'disabled' : '')}${bt(e.pause ? 'reprendre' : 'pause', e.cle, e.pause ? 'Reprendre' : '⏸️ Pause')}</div>
    <div><p class="doux">Version</p><div class="rangee">${D.versions.map(v => bt('version', e.cle, esc(v.num), `data-val="${esc(v.num)}" aria-pressed="${e.version === v.num}"`)).join('')}</div></div>
    ${rang === 1 || e.etat === 'encours' ? `<div><p class="doux">Quand tu l'as testée</p><div class="rangee">${boutonsAvis(e)}</div></div>` : ''}
    <div class="rangee"><input data-mot="${esc(e.cle)}" maxlength="500" aria-label="Un mot pour Claude sur cette étape" placeholder="Un mot pour Claude">${bt('mot', e.cle, 'Ajouter le mot')}</div>
    <div class="notes" data-notes="${esc(e.cle)}"></div></div></details>`;
};

const dessinerCarte = L => {   // La carte : un lieu par version, reliés par un chemin ; le héros est sur la version en cours.
  const V = D.versions, large = document.getElementById('etapes').clientWidth || window.innerWidth;
  const cols = large > 640 ? 4 : 2, h = 156, H = Math.ceil(V.length / cols) * h + 44;   // 4 lieux par rangée, 2 sur téléphone.
  const P = V.map((v, i) => { const r = Math.floor(i / cols), c = r % 2 ? cols - 1 - i % cols : i % cols; return [100 * (c + .5) / cols, r * h + 104 + (i % 2 ? 14 : -10)]; });   // Chaque lieu (en %, en pixels), en serpentin.
  const trace = P.map((p, i) => {   // Le chemin, d'un lieu au suivant.
    if (!i) return `M${p}`;
    const q = P[i - 1], m = (q[0] + p[0]) / 2;
    return Math.abs(q[0] - p[0]) < 1 ? `C${q[0] + 5},${q[1] + 40} ${p[0] + 5},${p[1] - 40} ${p}` : `C${m},${q[1] + 34} ${m},${p[1] - 34} ${p}`;
  }).join('');
  const arbres = Array.from({length: 42}, (_, i) => { const x = (i * 37) % 100, y = (i * 61) % H; return `<circle cx="${x}%" cy="${y}" r="${9 + i % 6}" fill="#25402b"/><circle cx="${x}%" cy="${y - 4}" r="${5 + i % 4}" fill="#3f6a3c"/>`; }).join('');
  const ici = Math.max(0, V.findIndex(v => v.num === D.version)), nb = n => L.filter(e => e.version === n).length;   // La version en cours ; le nombre d'étapes d'une version.
  return `<div class="carte" style="height:${H}px"><svg aria-hidden="true">${arbres}</svg><svg viewBox="0 0 100 ${H}" preserveAspectRatio="none" aria-hidden="true">${[['#6b4f2c', 20], ['#c9a56a', 13]].map(([c, l]) => `<path d="${trace}" fill="none" stroke="${c}" stroke-width="${l}" stroke-linecap="round" vector-effect="non-scaling-stroke"/>`).join('')}</svg>
    ${V.map((v, i) => `<button type="button" class="lieu ${i === ici ? 'ici' : i > ici ? 'loin' : ''}" data-vue="${esc(v.num)}" aria-pressed="${R.vue === v.num}" style="left:${P[i][0]}%;top:${P[i][1]}px">${D.carte[v.num] ? `<img src="${esc(D.carte[v.num])}" alt="">` : ''}<b>${esc(v.num)} ${esc(v.nom)}<br><span class="doux" style="font-size:13px">${nb(v.num) || 'aucune'} étape${nb(v.num) > 1 ? 's' : ''}</span></b></button>`).join('')}
    ${D.carte.heros ? `<img class="heros-carte" src="${esc(D.carte.heros)}" alt="Tu es ici" style="left:${P[ici][0]}%;top:${P[ici][1] - 42}px">` : ''}</div>`;
};

const pliable = (cle, titre, nombre, contenu) => {   // Une liste qui se plie : repliée d'office au-delà de 4 lignes (demande du 16/12).
  const ouvert = R.plis.has(cle) ? R.plis.get(cle) : nombre <= 4;   // Le choix d'Issouf passe avant.
  return `<details class="pli" data-pli="${esc(cle)}" ${ouvert ? 'open' : ''}><summary><h4>${titre} (${nombre})</h4></summary>${contenu}</details>`;
};

const dessinerVersion = (v, S) => {   // Le tableau de bord d'une version : En cours, Prêtes à faire, puis À décider en bas.
  const de = S.L.filter(e => e.version === v.num && (R.type === 'tout' || e.type === R.type));   // Ses étapes, filtrées selon le type choisi.
  const cours = de.filter(e => S.L[0] === e && prete(e)), ok = de.filter(e => prete(e) && !cours.includes(e));   // En cours ou prêtes à faire (hors pause).
  const reste = de.filter(e => !cours.includes(e) && !ok.includes(e));   // Version future sans accord, ou en pause.
  const bloc = (titre, liste, vide, plus = '') => `<section class="${plus}">${pliable(v.num + '|' + titre, titre, liste.length, liste.map(e => ligneRoute(e, S.L)).join('') || `<p class="doux">${vide}</p>`)}</section>`;
  const filtres = `<div class="rangee" role="group" aria-label="Filtrer par type" style="margin:10px 0 12px">${FILTRES_TYPE.map(([k, lib]) => `<button type="button" class="bouton" data-filtre="${k}" aria-pressed="${R.type === k}">${lib}</button>`).join('')}</div>`;   // Rangée des 4 boutons de filtre par type.
  const prevu = (D.route.prevu || []).filter(p => p.version === v.num && !S.vus.has(p.version + '|' + p.texte));   // Ce que Claude recommande, pas encore pris ni laissé.
  return `<div data-version="${esc(v.num)}" ${R.vue === v.num ? '' : 'hidden'}><div class="rangee" style="margin:18px 0 6px"><h3 style="flex:1;margin:0">${esc(v.num)} · ${esc(v.nom)}</h3><span class="doux">${v.num === D.version ? `Tu es ici · ${O.liste.filter(o => o.etat === '✅').length} objectif(s) validé(s) sur ${O.liste.length}` : 'plus tard'}</span></div><p class="doux">${esc(v.quoi)}</p>
    ${filtres}
    <div class="tableau">${bloc('En cours', cours, 'Rien en cours dans cette version.')}${bloc('Prêtes à faire', ok, 'Aucune étape prête dans cette version.')}${bloc('À décider', reste, 'Plus rien à décider.', 'large')}</div>
    ${prevu.length ? `<div style="margin:18px 0 8px">${pliable(v.num + '|prevu', 'Prévu ou recommandé pour la ' + esc(v.num), prevu.length, `<div style="display:grid;gap:8px">${prevu.map(p => `<div class="rangee conseil"><span>${esc(p.texte)}</span>${bt('prendre', p.texte, '+ En faire une étape', `data-val="${esc(v.num)}"`)}${bt('refuser', p.texte, 'Pas maintenant', `data-val="${esc(v.num)}"`)}</div>`).join('')}</div>`)}</div>` : ''}
    <h4 style="margin:18px 0 8px">Tes idées pour la ${esc(v.num)}</h4><div class="rangee"><input data-neuf="${esc(v.num)}" maxlength="300" aria-label="Ton idée pour la version ${esc(v.num)}" placeholder="Écris une idée ou une étape">${bt('idee', '', '💡 Noter l\'idée', `data-val="${esc(v.num)}"`)}${bt('neuf', '', '+ En faire une étape', `data-val="${esc(v.num)}"`)}</div></div>`;
};

const dessinerRoute = () => {   // Redessine toute la route, sans perdre ce qui est en train d'être écrit.
  const zone = document.getElementById('etapes'), S = etatRoute(), n = R.ops.length, actif = zone.contains(document.activeElement) ? document.activeElement : null;
  const ecrits = [...zone.querySelectorAll('input')].map(i => [i.dataset.mot !== undefined ? `[data-mot="${CSS.escape(i.dataset.mot)}"]` : `[data-neuf="${CSS.escape(i.dataset.neuf)}"]`, i.value, i === actif]);   // Les textes pas encore ajoutés.
  const chercher = d => Object.entries(d).filter(([k]) => ['vue', 'a', 'el', 'val'].includes(k)).map(([k, v]) => `[data-${k}="${CSS.escape(v)}"]`).join('');   // Comment retrouver un bouton.
  const retour = actif && actif.matches('button') ? chercher(actif.dataset) : '';   // Le bouton touché garde le clavier.
  const suite = S.L.filter(prete);   // Ce que Claude fera ensuite (étapes prêtes).
  const premiere = suite.length ? (S.L.indexOf(suite[0]) + 1) + '. ' + esc(suite[0].t) : 'aucune étape prête';   // Première étape prête pour la ligne compacte.
  const attente = enAttente().length ? ` · ⏳ ${enAttente().length} envoi(s) en attente` : '';   // Indique les envois en attente même quand la barre est repliée.
  const resume = (n ? `<b>${n} changement(s) à envoyer</b>` : `<b>Prochaine séance :</b> ${premiere}`) + attente;   // Résumé affiché quand la barre est repliée.
  const btnEnvoyer = n ? `<button type="button" class="bouton or" data-a="envoyer" data-el="" ${R.envoi ? 'disabled' : ''}>${R.envoi ? 'Envoi…' : 'Envoyer (' + n + ')'}</button>` : '';   // Bouton d'envoi visible dès qu'il y a un changement.
  const btnDetails = `<button type="button" class="bouton" data-a="details" data-el="" aria-expanded="${R.barreOuverte}">${R.barreOuverte ? '▼' : '▲'} Détails</button>`;   // Bouton pour déplier ou replier la barre.
  const detailsHtml = R.barreOuverte ? `<div class="barre-route-details">`
    + `<p><b>Prochaine séance :</b> ${suite.length ? suite.slice(0, 3).map(e => (S.L.indexOf(e) + 1) + '. ' + esc(e.t)).join(' → ') + (suite.length > 3 ? ' → et ' + (suite.length - 3) + ' autre(s)' : '') : 'aucune étape prête'}</p>`   // Liste des prochaines étapes prêtes.
    + enAttente().map(d => `<p class="doux">⏳ ${d.ops.length} changement(s) envoyé(s) le ${esc(d.date || '?')} : Claude les applique à sa prochaine séance. <button type="button" class="suppr-doc" data-suppr-doc="notes/${esc(d.id)}">🗑️ Supprimer</button></p>`).join('')
    + (n ? `<ul>${R.ops.map(o => `<li>${esc(o.dit)}</li>`).join('')}</ul><div class="rangee">${bt('annuler', '', '↩ Annuler le dernier')}${bt('zero', '', R.sur ? 'Sûr ? Touche encore' : 'Tout annuler')}</div>` : '')
    + `</div>` : '';   // Contenu complet affiché uniquement quand la barre est dépliée.
  zone.innerHTML = dessinerCarte(S.L)
    + (S.finies.length ? `<section class="boite" style="margin-top:14px">${pliable('finies', 'À tester par toi', S.finies.length, S.finies.map(e => `<div class="rangee" style="margin-top:8px"><details style="flex:1 1 260px"><summary style="cursor:pointer;min-height:44px;padding-top:10px">${esc(e.t)}</summary>${e.html}</details>${boutonsAvis(e)}</div>`).join(''))}</section>` : '')
    + D.versions.map(v => dessinerVersion(v, S)).join('')
    + `<div class="barre-route"><div class="barre-route-haut"><span class="barre-route-resume">${resume}</span>${btnEnvoyer}${btnDetails}<span class="etat" role="status">${esc(R.message)}</span></div>${detailsHtml}</div>`;   // Barre collée en bas : une ligne compacte par défaut, dépliable à la demande.
  ecrits.forEach(([s, v, ici]) => { const i = zone.querySelector('input' + s); if (i) { i.value = v; if (ici) i.focus({preventScroll: true}); } });   // Les textes reviennent.
  if (retour) zone.querySelector('button' + retour)?.focus({preventScroll: true});
  if (R.docs) montrerNotes(R.docs);   // Les notes et les réponses de Claude reviennent sous chaque étape.
};

const envoyerRoute = () => {   // Tous les changements dans une seule note ; ils restent ici tant que l'envoi n'est pas vérifié.
  if (!base) { R.message = indispo; dessinerRoute(); return; }
  const ops = R.ops.slice(), quand = Date.now(), date = new Date().toLocaleString('fr-FR', {day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit'});
  const doc = base.doc('notes/route-' + quand);
  R.envoi = true; R.message = ''; dessinerRoute();
  doc.set({page: 'route', cle: 'route', action: 'route', titre: 'La route du jeu : ' + ops.length + ' changement(s)', texte: ops.map(o => o.dit).join(' · '), ops, date, quand, lu: false})
    .then(() => doc.get()).then(d => { if (!d.exists || (d.data().ops || []).length !== ops.length) throw new Error('incomplet'); })   // Relu : tout est bien arrivé ?
    .then(() => { R.ops = []; garderOps(); R.message = '✓ Envoyé : Claude l\'applique à sa prochaine séance.'; })
    .catch(() => { R.message = 'Envoi impossible : tes changements sont gardés ici, réessaie plus tard.'; })
    .finally(() => { R.envoi = false; dessinerRoute(); });
};

document.getElementById('etapes').addEventListener('toggle', ev => {   // Une ligne ouverte le reste au redessin.
  const d = ev.target; if (d.matches('details.pli')) { R.plis.set(d.dataset.pli, d.open); return; }   // Une liste pliée ou dépliée le reste aussi.
  if (!d.matches('details.el')) return;
  if (d.open) R.ouverts.add(d.dataset.cle); else R.ouverts.delete(d.dataset.cle);
}, true);
document.getElementById('etapes').addEventListener('click', ev => {
  const c = ev.target.closest('button[data-vue], button[data-filtre], button[data-a]'); if (!c) return;   // Bouton de carte, de filtre ou d'action.
  if (c.dataset.vue) { R.vue = c.dataset.vue; dessinerRoute(); return; }   // Un lieu de la carte.
  if (c.dataset.filtre) { R.type = c.dataset.filtre; try { localStorage.setItem('odyssey-route-type', R.type); } catch (e) {} dessinerRoute(); return; }   // Change le filtre par type et le garde.
  if (R.envoi) return;   // Pendant l'envoi, on ne change rien.
  const {a, el, val} = c.dataset, S = etatRoute(), e = [...S.L, ...S.finies].find(x => x.cle === el), dernier = R.ops[R.ops.length - 1];
  const ajouter = (dit, champs = {}) => R.ops.push({a, el, titre: e ? e.t : '', dit, ...champs});   // Garde un changement.
  const lire = s => { const z = document.querySelector('#etapes ' + s), t = z.value.trim(); if (t) z.value = ''; else z.focus(); return t; };   // Le texte d'un champ, puis le vide.
  if (a === 'details') { R.barreOuverte = !R.barreOuverte; dessinerRoute(); return; }   // Plie ou déplie la barre du bas.
  R.message = '';
  if (a === 'envoyer') { envoyerRoute(); return; }
  if (a === 'zero' && !R.sur) { R.sur = true; setTimeout(() => { if (R.sur) { R.sur = false; dessinerRoute(); } }, 5000); dessinerRoute(); return; }   // Deux touches (claude.ai bloque les fenêtres de confirmation).
  R.sur = false;
  if (a === 'zero') R.ops = [];
  if (a === 'annuler') R.ops.pop();
  if (a === 'accord') { if (dernier && dernier.a === 'accord' && dernier.el === el) R.ops.pop(); else ajouter((e.accord ? 'Accord retiré : ' : 'Accord donné : ') + e.t, {val: !e.accord}); }   // Touché deux fois : rien n'a changé.
  if (a === 'haut') ajouter('Monter : ' + e.t, {a: 'placer', avant: voisine(S.L, e, -1).cle});
  if (a === 'bas') ajouter('Descendre : ' + e.t, {a: 'placer', apres: voisine(S.L, e, 1).cle});
  if (a === 'maintenant') ajouter('Faire maintenant : ' + e.t);
  if (a === 'pause') ajouter('En pause : ' + e.t);
  if (a === 'reprendre') ajouter('Reprendre : ' + e.t);
  if (a === 'version' && e.version !== val) ajouter('Version ' + val + ' : ' + e.t, {val});
  if ((a === 'marche' || a === 'casse') && e.avis !== a) ajouter((a === 'marche' ? 'Ça marche : ' : 'Pas réglé : ') + e.t);
  if (a === 'mot') { const t = lire(`[data-mot="${CSS.escape(el)}"]`); if (!t) return; ajouter('Mot sur « ' + e.t + ' » : ' + t, {texte: t}); }
  if (a === 'neuf' || a === 'idee') { const t = lire(`[data-neuf="${CSS.escape(val)}"]`); if (!t) return; ajouter((a === 'neuf' ? 'Nouvelle étape' : 'Idée') + ' pour la ' + val + ' : ' + t, {el: 'neuve-' + Date.now(), texte: t, val}); }
  if (a === 'prendre') ajouter('Prise pour la ' + val + ' : ' + el, {el: 'neuve-' + Date.now(), texte: el, val});
  if (a === 'refuser') ajouter('Pas maintenant (' + val + ') : ' + el, {el: '', texte: el, val});
  garderOps(); dessinerRoute();
});

// « Où en est Claude » : la dernière étape finie, celle en cours, la suivante (d'après les fichiers du projet, à la date du site).
{
  const avec = D.route.etapes.filter(prete), finie = D.route.terminees[0], nom = e => e ? e.numero + '. ' + esc(titreCourt(e.html)) : '';   // Étapes prêtes (version en cours ou avec accord, hors pause).
  document.getElementById('ou-claude').innerHTML = [['✅ Finie en dernier', finie ? esc(titreCourt(finie.html)) : 'rien encore'],   // Dernière étape terminée.
    ['🔨 Claude travaille sur', nom(avec[0]) || 'rien : aucune étape prête'], ['⏭️ Ensuite', nom(avec[1]) || 'aucune autre étape prête']]   // Prochaines étapes prêtes pour Claude.
    .map(([t, x]) => `<div><small>${t}</small>${x}</div>`).join('');
}
