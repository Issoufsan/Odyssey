// app.js : le code du site de suivi d'Odyssey.
// Il lit l'objet DONNEES (fichier donnees.js) et remplit les 4 pages.
"use strict";                                             // Mode strict : JavaScript signale plus d'erreurs.

// ===================================================================
//  Petites aides
// ===================================================================
const $ = sel => document.querySelector(sel);             // Raccourci : trouver un élément.
const $$ = sel => [...document.querySelectorAll(sel)];    // Raccourci : trouver plusieurs éléments.
const echapper = t => String(t ?? "").replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));   // Texte sûr dans le HTML.
const markdown = t => echapper(t)                         // Un tout petit markdown :
  .replace(/\*\*(.+?)\*\*/g, "<b>$1</b>")                 // **gras** → gras,
  .replace(/`(.+?)`/g, "<code>$1</code>");                // `code` → code.
const estOui = t => ["oui", "x", "vrai", "1"].includes(String(t).trim().toLowerCase());   // « oui » dans les tableaux.
const D = DONNEES;                                        // Les données du projet (raccourci).
const ETATS = {                                           // Les 3 états, avec leur nom, icône et couleur.
  fait:    { nom: "Fait",     icone: "✅", couleur: "#4cc38a" },
  encours: { nom: "En cours", icone: "🔨", couleur: "#f0a23c" },
  afaire:  { nom: "À faire",  icone: "⬜", couleur: "#6f6a80" },
};

// ===================================================================
//  Les onglets : #accueil, #images, #histoire, #liens dans l'adresse
// ===================================================================
function montrerPage() {
  const [page, element] = (location.hash || "#accueil").slice(1).split("/");   // « #histoire/heros » → page + élément.
  const existe = $("#page-" + page) ? page : "accueil";   // Page inconnue : accueil.
  $$(".page").forEach(p => p.classList.toggle("visible", p.id === "page-" + existe));   // On montre la bonne page.
  $$(".onglet").forEach(o => o.classList.toggle("actif", o.dataset.page === existe));   // On colore le bon onglet.
  if (existe === "histoire") {                            // Le graphe se dessine quand sa page est visible.
    preparerGraphe();
    if (element && noeudParId[decodeURIComponent(element)]) aller(decodeURIComponent(element));   // Élément demandé dans l'adresse.
  }
}
window.addEventListener("hashchange", montrerPage);       // Quand on clique un onglet.

// ===================================================================
//  Page 1 : Avancement
// ===================================================================
function remplirAccueil() {
  $("#fabrique").textContent = "mis à jour le " + D.fabrique_le;   // Date de fabrication.
  const etapes = D.etapes;                                // Toutes les lignes ✅ 🔨 ⬜.
  const nb = k => etapes.filter(e => e.etat === k).length;   // Combien dans un état.
  const v = D.versions.find(x => x.numero === D.version_actuelle) || { numero: D.version_actuelle, nom: "" };
  const t = D.tests;                                      // Résultat des tests (ou null).
  const pourcent = k => (100 * nb(k) / Math.max(1, etapes.length)).toFixed(1);   // Part d'un état.

  // --- Les 4 grands chiffres.
  const tuiles = [
    { classe: "orange", etiquette: "🎯 Version en cours", grand: v.numero, petit: `« ${v.nom} » — 🔨 en construction` },
    { classe: "", etiquette: "⏱️ Temps passé", grand: D.temps.total_texte, petit: `sur ${D.temps.jours.length} jours de travail` },
    t ? { classe: t.echoues ? "rouge" : "vert", etiquette: "🧪 Tests automatiques", grand: `${t.reussis} / ${t.total}`,
          petit: t.echoues ? `❌ ${t.echoues} test(s) raté(s) :` : `✅ tous réussis (${t.date})` }
      : { classe: "", etiquette: "🧪 Tests automatiques", grand: "—", petit: "Lance lancer_tests.bat pour les voir ici" },
    { classe: "vert", etiquette: "📋 Lignes de la feuille de route", grand: `${nb("fait")} / ${etapes.length}`,
      petit: `faites · ${nb("encours")} en cours · ${nb("afaire")} à faire`,
      barre: `<div class="barre-progres" title="vert = fait, orange = en cours, gris = à faire">
        <span style="width:${pourcent("fait")}%;background:var(--fait)"></span>
        <span style="width:${pourcent("encours")}%;background:var(--encours)"></span>
        <span style="width:${pourcent("afaire")}%;background:var(--afaire)"></span></div>` },
  ];
  $("#tuiles").innerHTML = tuiles.map(x => `<div class="tuile ${x.classe}">
      <div class="etiquette">${x.etiquette}</div><div class="grand">${echapper(x.grand)}</div>
      <div class="petit">${echapper(x.petit)}</div>${x.barre || ""}</div>`).join("");   // On écrit les tuiles.
  if (t && t.echoues) {                                   // Un test raté : on explique pourquoi sous la tuile.
    const details = t.rates.map(r => `<b>${echapper(r.nom)}</b> : ${echapper(r.details.join(" ; "))}`).join("<br>");
    $("#tuiles .rouge .petit").innerHTML += `<br><span style="color:#ffb3ba">${details}</span>`;
  }

  // --- La frise des versions.
  $("#echelle").innerHTML = D.versions.map(x => `<div class="marche ${x.etat}">
      <div class="rond">${echapper(x.numero)}</div>
      <div class="nom">${echapper(x.nom)}</div>
      <div class="etat">${ETATS[x.etat].icone} ${ETATS[x.etat].nom} ${x.etat === "encours" ? '<span class="ici">ON EST ICI</span>' : ""}</div>
      <div class="desc">${echapper(x.description)}</div></div>`).join("");   // Une marche par version.

  // --- Les 3 colonnes : fait / en cours / à faire, rangées par section.
  $("#colonnes").innerHTML = ["encours", "afaire", "fait"].map(etat => {   // En cours d'abord (le plus utile).
    const liste = etapes.filter(e => e.etat === etat);    // Les lignes de cet état.
    let section = null, html = "";                        // On ajoute un titre à chaque nouvelle section.
    for (const e of liste) {
      if (e.section !== section) {                        // Nouvelle section :
        section = e.section;
        const titre = section.replace(/^[✅🔨⬜]\s*/u, "");   // On enlève l'émoji du titre.
        const note = /DÉJÀ FAIT/i.test(section) ? " (dont l'ancienne version du jeu)" : "";
        html += `<div class="section">${echapper(titre)}${note}</div>`;
      }
      html += `<div class="tache ${e.sous ? "sous" : ""}">${markdown(e.texte)}</div>`;   // La ligne elle-même.
    }
    const E = ETATS[etat];
    return `<div class="colonne ${etat}"><h3>${E.icone} ${E.nom} <span style="color:var(--doux);font-size:15px">(${liste.length})</span></h3>
      <div class="${liste.length > 8 ? "liste-longue" : ""}">${html || '<div class="vide">Rien ici.</div>'}</div></div>`;
  }).join("");

  // --- Le temps passé, jour par jour (barres horizontales).
  const max = Math.max(1, ...D.temps.jours.map(j => j.minutes));   // Le plus long jour = barre pleine.
  $("#temps").innerHTML = `<div class="temps-total">Total : <b>${echapper(D.temps.total_texte)}</b></div>` +
    D.temps.jours.map(j => `<div class="ligne-temps" title="Séances : ${echapper(j.seances)}">
      <span class="jour">${echapper(j.jour)}</span>
      <div class="piste"><div class="rempli" style="width:${(100 * j.minutes / max).toFixed(1)}%"></div></div>
      <span class="valeur">${echapper(j.texte)}</span></div>`).join("") +
    `<p class="explication" style="margin-top:12px">Passe la souris sur une barre pour voir les heures de travail. Source : <code>SUIVI_TEMPS.md</code>.</p>`;

  // --- Les derniers changements (git).
  $("#commits").innerHTML = D.commits.length
    ? D.commits.map(c => `<li><span class="date">📅 ${echapper(c.date)}</span> ${echapper(c.message)}</li>`).join("")
    : "<li>Pas d'historique git trouvé.</li>";
}

// ===================================================================
//  Page 2 : Le jeu en images
// ===================================================================
let momentChoisi = "jour";                                // jour / nuit / tous.
let imagesAffichees = [];                                 // Les images visibles (pour les flèches de la visionneuse).
let imageOuverte = -1;                                    // L'image ouverte dans la visionneuse.

function remplirGalerie() {
  imagesAffichees = [];                                   // On recommence la liste.
  $("#galerie").innerHTML = D.groupes.map(g => {          // Un bloc par lieu.
    const images = D.captures
      .filter(c => c.groupe === g.id)                     // Les captures de ce lieu...
      .filter(c => !c.moment || momentChoisi === "tous" || c.moment === momentChoisi)   // ... du bon moment.
      .sort((a, b) => (a.moment === "") - (b.moment === "") || a.cle.localeCompare(b.cle) || a.moment.localeCompare(b.moment));
    if (!images.length) return "";                        // Rien à montrer : pas de bloc.
    return `<div class="groupe"><h2>${echapper(g.titre)} <span style="color:var(--doux);font-size:15px">(${images.length})</span></h2>
      <p class="explication">${echapper(g.aide)}</p><div class="vignettes">${images.map(c => {
        const i = imagesAffichees.push(c) - 1;           // Son numéro dans la liste.
        const badge = c.moment === "jour" ? '<span class="badge jour">☀️ jour</span>'
          : c.moment === "nuit" ? '<span class="badge nuit">🌙 nuit</span>' : '<span class="badge dedans">🏠 dedans</span>';
        return `<div class="vignette" data-i="${i}"><img src="${c.miniature}" alt="${echapper(c.legende)}" loading="lazy">
          <div class="texte">${badge}<span>${echapper(c.legende)}</span></div></div>`;
      }).join("")}</div></div>`;
  }).join("") || '<p class="vide">Pas encore de captures : lance <code>lancer_captures.bat</code>, puis <code>fabriquer_site.bat</code>.</p>';
  $$(".vignette").forEach(v => v.onclick = () => ouvrirImage(+v.dataset.i));   // Clic = agrandir.
}

function ouvrirImage(i) {
  imageOuverte = (i + imagesAffichees.length) % imagesAffichees.length;   // On boucle au début / à la fin.
  const c = imagesAffichees[imageOuverte];
  const img = $("#grandeImage");
  img.onerror = () => { img.onerror = null; img.src = c.miniature; };   // Grande image absente : la miniature.
  img.src = c.grande;                                     // La capture en taille réelle (dossier captures/).
  $("#grandeLegende").textContent = c.legende + (c.moment ? (c.moment === "jour" ? " — ☀️ jour" : " — 🌙 nuit") : "");
  $("#visionneuse").hidden = false;                       // On montre la visionneuse.
}
function fermerImage() { $("#visionneuse").hidden = true; }   // On cache la visionneuse.

// ===================================================================
//  Page 3 : L'histoire (graphe)
// ===================================================================
// Chaque type : nom, couleur, forme de l'icône, émoji.
const TYPES = {
  personnage:  { nom: "Personnages",  couleur: "#5fa8ff", forme: "rond",      emoji: "🧑" },
  antagoniste: { nom: "Antagonistes", couleur: "#ff5d6c", forme: "losange",   emoji: "😈" },
  dieu:        { nom: "Primordiaux",  couleur: "#ffd166", forme: "etoile",    emoji: "✨" },
  faction:     { nom: "Factions",     couleur: "#c084fc", forme: "hexagone",  emoji: "🛡️" },
  region:      { nom: "Régions",      couleur: "#4ade80", forme: "carre",     emoji: "🗺️" },
  lieu:        { nom: "Lieux",        couleur: "#a3e635", forme: "maison",    emoji: "🏘️" },
  donjon:      { nom: "Donjons",      couleur: "#94a3b8", forme: "triangle",  emoji: "🏰" },
  boss:        { nom: "Boss",         couleur: "#f97316", forme: "octogone",  emoji: "💀" },
  chapitre:    { nom: "Chapitres",    couleur: "#e8e4f4", forme: "livre",     emoji: "📖" },
  quete:       { nom: "Quêtes",       couleur: "#2dd4bf", forme: "rond",      emoji: "📜" },
  mystere:     { nom: "Mystères",     couleur: "#f472b6", forme: "eclat",     emoji: "❓" },
  fin:         { nom: "Fins",         couleur: "#fde68a", forme: "drapeau",   emoji: "🏁" },
};
const MOMENTS = ["Avant le jeu", "Prologue", "Ch. 1", "Ch. 2", "Ch. 3", "Ch. 4", "Ch. 5", "Ch. 6", "Ch. 7", "Finale"];   // L'ordre de l'histoire.
const rang = m => Math.max(0, MOMENTS.indexOf(String(m).trim()));   // « Ch. 1 » → 2.

// Les formes des icônes (dessin SVG dans une case de 64 × 64).
function formeSVG(forme) {
  const etoile = (pointes, r1, r2) => {                   // Une étoile à N pointes.
    let p = [];
    for (let i = 0; i < pointes * 2; i++) {
      const r = i % 2 ? r2 : r1, a = Math.PI * i / pointes - Math.PI / 2;
      p.push((32 + r * Math.cos(a)).toFixed(1) + "," + (32 + r * Math.sin(a)).toFixed(1));
    }
    return `<polygon points="${p.join(" ")}"/>`;
  };
  const polygone = (cotes, r, depart) => {                // Un polygone régulier (hexagone, octogone).
    let p = [];                                           // Les coins.
    for (let i = 0; i < cotes; i++) {                     // Chaque coin, tout autour du centre.
      const a = depart + 2 * Math.PI * i / cotes;
      p.push((32 + r * Math.cos(a)).toFixed(1) + "," + (32 + r * Math.sin(a)).toFixed(1));
    }
    return `<polygon points="${p.join(" ")}"/>`;
  };
  switch (forme) {                                        // Chaque forme :
    case "losange":  return `<polygon points="32,2 62,32 32,62 2,32"/>`;
    case "etoile":   return etoile(5, 31, 15);
    case "eclat":    return etoile(8, 31, 20);
    case "hexagone": return polygone(6, 29, 0);
    case "octogone": return polygone(8, 29, Math.PI / 8);
    case "carre":    return `<rect x="5" y="5" width="54" height="54" rx="12"/>`;
    case "maison":   return `<polygon points="32,3 61,28 56,61 8,61 3,28"/>`;
    case "triangle": return `<polygon points="32,3 62,59 2,59"/>`;
    case "livre":    return `<rect x="3" y="10" width="58" height="44" rx="8"/>`;
    case "drapeau":  return `<rect x="6" y="6" width="52" height="52" rx="4"/>`;
    default:         return `<circle cx="32" cy="32" r="29"/>`;   // Rond.
  }
}
const cacheIcones = {};                                   // On ne redessine pas deux fois la même icône.
function icone(type, secret) {
  const cle = type + secret;
  if (cacheIcones[cle]) return cacheIcones[cle];
  const t = TYPES[type] || { couleur: "#888", forme: "rond", emoji: "•" };
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
    <g fill="${t.couleur}" stroke="${secret ? "#ff3b5c" : "#12101a"}" stroke-width="${secret ? 4 : 2.5}" ${secret ? 'stroke-dasharray="6 4"' : ""}>${formeSVG(t.forme)}</g>
    <text x="32" y="35" font-size="32" text-anchor="middle" dominant-baseline="middle" font-family="Segoe UI Emoji, Apple Color Emoji, Noto Color Emoji, sans-serif">${t.emoji}</text></svg>`;
  return cacheIcones[cle] = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg);   // Image utilisable par le graphe.
}

let reseau = null;                                        // Le graphe vis-network.
let noeudsVis = null, liensVis = null;                    // Les données affichées.
let chapitreChoisi = 2;                                   // Par défaut : jusqu'au chapitre 1 (la version 1).
let mode = "cumul";                                       // cumul = tout jusqu'au moment ; seul = ce moment seulement.
let selection = null;                                     // L'élément cliqué.
const typesCaches = new Set();                            // Types masqués par la légende.
const noeudParId = Object.fromEntries(D.noeuds.map(n => [n.Identifiant, n]));   // Retrouver un élément par son identifiant.

function preparerGraphe() {
  if (reseau) return;                                     // Déjà prêt.
  $("#chapitres").innerHTML = MOMENTS.map((m, i) => `<button class="choix" data-i="${i}">${m}</button>`).join("");   // Les boutons des chapitres.
  $$("#chapitres .choix").forEach(b => b.onclick = () => { chapitreChoisi = +b.dataset.i; dessinerGraphe(); });
  $$("[data-mode]").forEach(b => b.onclick = () => { mode = b.dataset.mode; dessinerGraphe(); });
  $("#secrets").onchange = dessinerGraphe;                // Montrer / cacher les secrets.
  $("#recherche").oninput = () => dessinerGraphe(false);  // Chercher (sans faire bouger le graphe).
  $("#recherche").onkeydown = e => { if (e.key === "Enter") allerAuPremier(); };   // Entrée = aller au premier trouvé.
  remplirLegende();
  noeudsVis = new vis.DataSet(); liensVis = new vis.DataSet();   // Données vides au départ.
  reseau = new vis.Network($("#graphe"), { nodes: noeudsVis, edges: liensVis }, {
    physics: { solver: "forceAtlas2Based", forceAtlas2Based: { gravitationalConstant: -140, centralGravity: 0.015, springLength: 130, avoidOverlap: 0.9 },
               stabilization: { iterations: 500, updateInterval: 50 } },
    interaction: { hover: true, tooltipDelay: 300, navigationButtons: false, keyboard: false },
    nodes: { font: { color: "#ece6f6", size: 22, face: "Segoe UI", strokeWidth: 4, strokeColor: "#12101a" },
             widthConstraint: { maximum: 170 } },
    edges: { arrows: { to: { enabled: true, scaleFactor: 0.55 } }, width: 1.6, selectionWidth: 1.5,
             color: { color: "rgba(169,161,194,0.38)", highlight: "#c8a35f", hover: "#e8cf96" },
             smooth: { type: "continuous" }, font: { color: "#e8cf96", size: 17, strokeWidth: 4, strokeColor: "#12101a" } },
  });
  reseau.on("stabilizationIterationsDone", () => {      // Le graphe a fini de se placer :
    reseau.setOptions({ physics: { enabled: false } });   // il arrête de bouger,
    if (selection && noeudsVis.get(selection)) reseau.focus(selection, { scale: 1, animation: false });   // on centre l'élément choisi,
    else reseau.fit({ animation: false });               // sinon on montre tout.
  });
  reseau.on("click", e => choisir(e.nodes[0] || null));   // Clic sur un élément (ou dans le vide).
  $("#zoomPlus").onclick = () => reseau.moveTo({ scale: reseau.getScale() * 1.3, animation: true });   // Zoomer.
  $("#zoomMoins").onclick = () => reseau.moveTo({ scale: reseau.getScale() / 1.3, animation: true });  // Dézoomer.
  $("#recentrer").onclick = () => reseau.fit({ animation: true });   // Tout voir.
  dessinerGraphe();
}

function remplirLegende() {
  $("#legende").innerHTML = Object.entries(TYPES).map(([cle, t]) => {   // Une pastille par type.
    const nb = D.noeuds.filter(n => n.Type === cle).length;
    return `<span class="type ${typesCaches.has(cle) ? "cache" : ""}" data-type="${cle}" style="border-color:${t.couleur}" title="Clique pour cacher / montrer">
      <img src="${icone(cle, false)}" alt="">${t.nom} <span class="nb">${nb}</span></span>`;
  }).join("") + `<span class="type" style="border-color:#ff3b5c;cursor:default"><img src="${icone("personnage", true)}" alt="">bord pointillé = secret</span>
    <span class="explication" style="align-self:center;margin:0;font-size:14px">← clic = cacher / montrer</span>`;
  $$(".type[data-type]").forEach(s => s.onclick = () => {   // Clic : cacher / montrer ce type.
    const k = s.dataset.type;
    typesCaches.has(k) ? typesCaches.delete(k) : typesCaches.add(k);
    remplirLegende(); dessinerGraphe();
  });
}

// Quels éléments et liens montrer, selon le chapitre, le mode, les secrets et les types.
function calculerVisibles() {
  const secrets = $("#secrets").checked;
  const ok = n => n && !typesCaches.has(n.Type) && (secrets || !estOui(n.Secret)) && rang(n.Apparition) <= chapitreChoisi;   // Élément autorisé.
  const lienOk = l => (secrets || !estOui(l.Secret)) && ok(noeudParId[l.De]) && ok(noeudParId[l.Vers]);   // Lien autorisé.
  let principaux, liens;
  if (mode === "cumul") {                                 // Tout jusqu'au moment choisi.
    principaux = new Set(D.noeuds.filter(ok).map(n => n.Identifiant));
    liens = D.liens.filter(l => lienOk(l) && rang(l.Apparition) <= chapitreChoisi);
  } else {                                                // Seulement ce moment.
    principaux = new Set(D.noeuds.filter(n => ok(n) && rang(n.Apparition) === chapitreChoisi).map(n => n.Identifiant));
    liens = D.liens.filter(l => lienOk(l) && (rang(l.Apparition) === chapitreChoisi || (principaux.has(l.De) && principaux.has(l.Vers))));
  }
  const ids = new Set(principaux);                        // Plus les éléments au bout des liens (plus pâles en mode « seul »).
  liens.forEach(l => { ids.add(l.De); ids.add(l.Vers); });
  return { ids, principaux, liens };
}

function dessinerGraphe(bouger = true) {
  $$("#chapitres .choix").forEach(b => b.classList.toggle("actif", +b.dataset.i === chapitreChoisi));   // Bouton du chapitre allumé.
  $$("[data-mode]").forEach(b => b.classList.toggle("actif", b.dataset.mode === mode));                  // Bouton du mode allumé.
  const { ids, principaux, liens } = calculerVisibles();
  const cherche = $("#recherche").value.trim().toLowerCase();   // Le texte cherché.
  const positions = reseau.getPositions();                // On garde la place des éléments déjà là.
  const noeuds = [...ids].map(id => {
    const n = noeudParId[id], t = TYPES[n.Type] || TYPES.personnage;
    const trouve = !cherche || (n.Nom + " " + n.Description).toLowerCase().includes(cherche);
    const pale = !trouve || !principaux.has(id);          // Pâle : pas trouvé, ou juste voisin.
    const image = D.images_noeuds[id];                    // Visage ou photo du jeu ?
    const base = { id, label: n.Nom, title: `${t.emoji} ${n.Nom} — ${n.Apparition}`, opacity: pale ? 0.28 : 1,
                   font: { color: pale ? "#6f6a80" : "#ece6f6", size: n.Type === "chapitre" || n.Type === "region" ? 26 : 22 } };
    if (positions[id]) { base.x = positions[id].x; base.y = positions[id].y; }   // Même place qu'avant.
    if (image) return { ...base, shape: "circularImage", image, size: 34, borderWidth: 4,   // Photo dans un rond de la couleur du type.
      color: { border: estOui(n.Secret) ? "#ff3b5c" : t.couleur, background: "#12101a", highlight: { border: "#fff" } } };
    return { ...base, shape: "image", image: icone(n.Type, estOui(n.Secret)), size: n.Type === "chapitre" || n.Type === "region" ? 32 : 26 };
  });
  const aretes = liens.map(l => ({
    id: l.De + ">" + l.Vers + ">" + l.Relation, from: l.De, to: l.Vers, relation: l.Relation, label: " ",   // L'étiquette n'apparaît qu'en cliquant.
    dashes: estOui(l.Secret), color: estOui(l.Secret) ? { color: "rgba(255,93,108,0.55)", highlight: "#ff8a95" } : undefined,
  }));
  if (bouger) reseau.setOptions({ physics: { enabled: true } });   // Le graphe se replace...
  noeudsVis.clear(); liensVis.clear();                    // ... avec les nouvelles données.
  noeudsVis.add(noeuds); liensVis.add(aretes);
  if (!bouger) reseau.setOptions({ physics: { enabled: false } });
  else reseau.stabilize(500);                             // ... puis s'arrête (voir « stabilizationIterationsDone »).
  $("#compte").textContent = `${principaux.size} éléments · ${liens.length} liens · ${mode === "cumul" ? "jusqu'à" : "seulement"} : ${MOMENTS[chapitreChoisi]}`;
  if (selection && ids.has(selection)) choisir(selection, false); else if (selection) choisir(null);   // On garde la fiche ouverte.
  else afficherFiche(null);
}

function allerAuPremier() {
  const cherche = $("#recherche").value.trim().toLowerCase();
  const n = noeudsVis.get().find(x => noeudParId[x.id].Nom.toLowerCase().includes(cherche));   // Premier nom trouvé.
  if (n) choisir(n.id);
}

// Quand on clique un élément : on le sélectionne, on montre les noms de ses liens et sa fiche.
function choisir(id, centrer = true) {
  selection = id;
  liensVis.update(liensVis.get().map(l => ({ id: l.id, label: id && (l.from === id || l.to === id) ? l.relation : " " })));   // Noms des liens de cet élément.
  if (id && noeudsVis.get(id)) {
    reseau.selectNodes([id]);                             // On l'entoure.
    if (centrer) reseau.focus(id, { scale: Math.max(reseau.getScale(), 1), animation: { duration: 500 } });   // On le centre.
  } else reseau.unselectAll();
  afficherFiche(id);
}

function afficherFiche(id) {
  const n = id && noeudParId[id];
  if (!n) {                                               // Rien de choisi : petit mode d'emploi.
    $("#fiche").innerHTML = `<div class="vide" style="padding-top:6px"><div class="grand">👆</div><p><b>Clique sur un élément du graphe</b><br>pour lire sa fiche ici.</p></div>
      <h4>📖 Comment lire ce graphe</h4><ul>
      <li>Chaque icône est un <b>élément</b> de l'histoire : sa <b>forme, couleur et image</b> disent ce que c'est (voir la légende au-dessus).</li>
      <li>Une <b>flèche</b> relie deux éléments ; clique un élément pour voir le <b>nom de ses liens</b>.</li>
      <li><img class="mini" src="${icone("personnage", true)}" alt=""> Bord <b style="color:#ff6b78">rouge en pointillés</b> = <b>secret</b> (le joueur le découvre plus tard).</li>
      <li>Rond avec un visage ou une photo = <b>déjà dans le jeu</b>.</li></ul>
      <h4>🧭 Comment s'en servir</h4><ul>
      <li>📅 Les boutons <b>Moment de l'histoire</b> choisissent jusqu'où on regarde.</li>
      <li>🎯 <b>Seulement ce moment</b> montre ce qui arrive dans ce chapitre (les voisins restent en pâle).</li>
      <li>🖱️ Molette = zoom ; cliquer-glisser = se déplacer ; on peut tirer un élément.</li>
      <li>🔍 Tape un nom puis <b>Entrée</b> pour le trouver.</li>
      <li>✏️ Pour modifier l'histoire : <code>bible/tableaux/noeuds.csv</code> et <code>liens.csv</code> (Excel), puis <code>fabriquer_site.bat</code>.</li></ul>`;
    return;
  }
  const t = TYPES[n.Type] || TYPES.personnage;
  const image = D.images_noeuds[id] || icone(n.Type, estOui(n.Secret));
  const secrets = $("#secrets").checked;
  const visibles = new Set(noeudsVis.getIds());           // Pour griser les liens vers des éléments cachés.
  const liens = D.liens.filter(l => (l.De === id || l.Vers === id) && (secrets || !estOui(l.Secret)))
    .sort((a, b) => rang(a.Apparition) - rang(b.Apparition));
  $("#fiche").innerHTML = `<div class="tete"><img src="${image}" alt=""><div><h3>${echapper(n.Nom)}</h3>
      <div class="infos"><span class="badge" style="background:${t.couleur};color:#12101a">${t.emoji} ${echapper(t.nom.replace(/s$/, ""))}</span>
      <span class="badge" style="background:#3a3354">📅 ${echapper(n.Apparition)}</span>
      ${estOui(n.Secret) ? '<span class="badge secret">🔒 secret</span>' : ""}</div></div></div>
    <div class="desc">${echapper(n.Description)}</div>
    <h4>🔗 Ses liens (${liens.length})</h4>
    ${liens.map(l => {
      const autre = noeudParId[l.De === id ? l.Vers : l.De];   // L'élément à l'autre bout.
      if (!autre) return "";
      const phrase = l.De === id ? `→ <b>${echapper(l.Relation)}</b> → ${echapper(autre.Nom)}`   // « élevé par → Aldren ».
                                 : `${echapper(autre.Nom)} → <b>${echapper(l.Relation)}</b> → ici`;
      return `<div class="lien-fiche ${visibles.has(autre.Identifiant) ? "" : "absent"}" data-id="${autre.Identifiant}" title="Aller à ${echapper(autre.Nom)}">
        <img src="${D.images_noeuds[autre.Identifiant] || icone(autre.Type, estOui(autre.Secret))}" alt="" style="border-radius:6px"><span>${phrase} <span class="rel">· ${echapper(l.Apparition)}</span>
        ${estOui(l.Secret) ? '<span class="badge secret">secret</span>' : ""}</span></div>`;
    }).join("") || '<p class="explication">Aucun lien.</p>'}
    <p class="explication" style="font-size:13px">Identifiant dans les tableaux : <code>${echapper(id)}</code>. Lien grisé = pas visible à ce moment de l'histoire (clique quand même pour y aller).</p>`;
  $$(".lien-fiche").forEach(d => d.onclick = () => aller(d.dataset.id));   // Clic sur un lien = aller à l'autre élément.
}

// Aller à un élément, même s'il est caché par le filtre (on avance le chapitre si besoin).
function aller(id) {
  const n = noeudParId[id];
  if (!noeudsVis.get(id)) {                               // Pas visible :
    typesCaches.delete(n.Type); remplirLegende();         // on remontre son type,
    if (estOui(n.Secret)) $("#secrets").checked = true;   // ses secrets,
    chapitreChoisi = Math.max(chapitreChoisi, rang(n.Apparition)); mode = "cumul";   // et le bon chapitre.
    selection = id; dessinerGraphe();
  }
  choisir(id);
}

// ===================================================================
//  Page 4 : Liens et fichiers
// ===================================================================
const LIENS_UTILES = [
  { icone: "🗺️", titre: "Feuille de route", chemin: "../FEUILLE_DE_ROUTE.md", texte: "Où écrire tes changements et tes idées : tout ce qu'on veut dans le jeu, rangé par moment (✅ 🔨 ⬜)." },
  { icone: "🌍", titre: "Le monde", chemin: "../bible/01_monde.md", texte: "La bible : Eryndor, son histoire, ses régions, ses factions." },
  { icone: "👥", titre: "Les personnages", chemin: "../bible/02_personnages.md", texte: "Qui est qui : héros, compagnons, rivaux, antagonistes, et leurs relations." },
  { icone: "📜", titre: "Le scénario", chemin: "../bible/03_scenario.md", texte: "L'histoire chapitre par chapitre, du prologue aux fins." },
  { icone: "📊", titre: "Tableaux de l'histoire", chemin: "../bible/tableaux/", texte: "noeuds.csv et liens.csv (à ouvrir avec Excel) : ce qui alimente le graphe de l'onglet « L'histoire »." },
  { icone: "⏱️", titre: "Suivi du temps", chemin: "../SUIVI_TEMPS.md", texte: "Le temps passé sur le projet, jour par jour (calculé automatiquement)." },
  { icone: "✔️", titre: "Liste de vérification", chemin: "../CLAUDE.md", texte: "Les règles permanentes du projet que Claude vérifie à chaque étape." },
  { icone: "📸", titre: "Captures du jeu", chemin: "../captures/", texte: "Les photos du jeu en taille réelle (refaites par lancer_captures.bat)." },
  { icone: "🧪", titre: "Résultat des tests", chemin: "../tests/resultats.txt", texte: "Le détail du dernier lancement de lancer_tests.bat." },
  { icone: "🕸️", titre: "Ancien graphe", chemin: "../bible/graphe.html", texte: "L'ancienne page du graphe (permet aussi de modifier les tableaux)." },
  { icone: "🐙", titre: "Dépôt GitHub (privé)", chemin: "https://github.com/Issoufsan/Odyssey", texte: "La sauvegarde en ligne du projet et tout l'historique des changements." },
];
function remplirLiens() {
  $("#cartes-liens").innerHTML = LIENS_UTILES.map(l => `<a class="carte-lien" href="${l.chemin}" target="_blank">
    <span class="icone">${l.icone}</span><span><b>${echapper(l.titre)}</b><div class="chemin">${echapper(l.chemin.replace("../", "").replace("https://", ""))}</div>
    <p>${echapper(l.texte)}</p></span></a>`).join("");   // Une carte par lien.
}

// ===================================================================
//  Démarrage
// ===================================================================
remplirAccueil();                                         // Page 1.
remplirGalerie();                                         // Page 2.
remplirLiens();                                           // Page 4.
$$("[data-moment]").forEach(b => b.onclick = () => {      // Boutons jour / nuit / les deux.
  momentChoisi = b.dataset.moment;
  $$("[data-moment]").forEach(x => x.classList.toggle("actif", x === b));
  remplirGalerie();
});
$("#visionneuse .fermer").onclick = fermerImage;          // Bouton ✖.
$("#visionneuse .gauche").onclick = () => ouvrirImage(imageOuverte - 1);   // Image précédente.
$("#visionneuse .droite").onclick = () => ouvrirImage(imageOuverte + 1);   // Image suivante.
$("#visionneuse").onclick = e => { if (e.target.id === "visionneuse") fermerImage(); };   // Clic à côté = fermer.
document.addEventListener("keydown", e => {               // Clavier dans la visionneuse.
  if ($("#visionneuse").hidden) return;
  if (e.key === "Escape") fermerImage();
  if (e.key === "ArrowLeft") ouvrirImage(imageOuverte - 1);
  if (e.key === "ArrowRight") ouvrirImage(imageOuverte + 1);
});
montrerPage();                                            // On ouvre la page demandée dans l'adresse.
