// Blood Bank search (SITE-13). Runs in the browser with no server: it loads search-index.json
// once, on first use, and ranks entries by how well they match, then by quality score.
// Node loads the same file to test `rank` (site-tests/search.test.cjs).
(function () {
  "use strict";

  var MAX_RESULTS = 30;

  function norm(s) {
    return String(s || "").toLowerCase();
  }

  function terms(query) {
    return norm(query).split(/\s+/).filter(function (t) { return t.length > 0; });
  }

  // How well one term matches one entry; 0 means not at all.
  function termScore(e, t) {
    var name = norm(e.name);
    var best = 0;
    if (name === t) best = 100;
    else if (name.indexOf(t) === 0) best = 70;
    else if (name.indexOf(t) >= 0) best = 50;
    var tags = e.tags || [];
    for (var i = 0; i < tags.length; i++) {
      var tag = norm(tags[i]);
      if (tag === t) best = Math.max(best, 40);
      else if (tag.indexOf(t) >= 0) best = Math.max(best, 25);
    }
    // A repo's packages: its entry is found by the name of any of them (SITE-24).
    var pkgs = e.packages || [];
    for (var k = 0; k < pkgs.length; k++) {
      var p = norm(pkgs[k]);
      if (p === t) best = Math.max(best, 90);
      else if (p.indexOf(t) === 0) best = Math.max(best, 60);
      else if (p.indexOf(t) >= 0) best = Math.max(best, 45);
    }
    if (norm(e.location).indexOf(t) >= 0) best = Math.max(best, 30);
    if (norm(e.description).indexOf(t) >= 0) best = Math.max(best, 20);
    if (norm(e.excerpt).indexOf(t) >= 0) best = Math.max(best, 10);
    return best;
  }

  // The entries matching every term of the query, best match first, then by quality score,
  // then by stars (SITE-32), then by key so the order is stable.
  function rank(entries, query) {
    var ts = terms(query);
    if (ts.length === 0) return [];
    var hits = [];
    for (var i = 0; i < entries.length; i++) {
      var e = entries[i];
      var total = 0;
      var all = true;
      for (var j = 0; j < ts.length; j++) {
        var s = termScore(e, ts[j]);
        if (s === 0) { all = false; break; }
        total += s;
      }
      if (all) hits.push({ entry: e, match: total });
    }
    hits.sort(function (a, b) {
      if (a.match !== b.match) return b.match - a.match;
      if (a.entry.score !== b.entry.score) return b.entry.score - a.entry.score;
      if ((a.entry.stars || 0) !== (b.entry.stars || 0)) return (b.entry.stars || 0) - (a.entry.stars || 0);
      return a.entry.key < b.entry.key ? -1 : a.entry.key > b.entry.key ? 1 : 0;
    });
    return hits.map(function (h) { return h.entry; });
  }

  if (typeof module === "object" && module.exports) {
    module.exports = { rank: rank, termScore: termScore, matchedPackage: matchedPackage, categoryLink: categoryLink };
    return;
  }

  // ---- browser -------------------------------------------------------------------------

  // Text with every query term wrapped in <mark>, built from text nodes only (never HTML).
  function marked(text, query) {
    var frag = document.createDocumentFragment();
    var ts = terms(query);
    var lower = norm(text);
    var i = 0;
    while (i < text.length) {
      var at = -1, len = 0;
      for (var k = 0; k < ts.length; k++) {
        var j = lower.indexOf(ts[k], i);
        if (j >= 0 && (at < 0 || j < at || (j === at && ts[k].length > len))) { at = j; len = ts[k].length; }
      }
      if (at < 0) { frag.appendChild(document.createTextNode(text.slice(i))); break; }
      if (at > i) frag.appendChild(document.createTextNode(text.slice(i, at)));
      var m = document.createElement("mark");
      m.textContent = text.slice(at, at + len);
      frag.appendChild(m);
      i = at + len;
    }
    return frag;
  }

  // The package name that explains a hit when the entry's own name doesn't: an exact match
  // first, else the first that contains a term. Null when the name already matches.
  function matchedPackage(e, query) {
    var ts = terms(query);
    var name = norm(e.name);
    var pkgs = e.packages || [];
    for (var i = 0; i < ts.length; i++) if (name.indexOf(ts[i]) >= 0) return null;
    for (var j = 0; j < pkgs.length; j++) for (var k = 0; k < ts.length; k++) if (norm(pkgs[j]) === ts[k]) return pkgs[j];
    for (var m = 0; m < pkgs.length; m++) for (var q = 0; q < ts.length; q++) if (norm(pkgs[m]).indexOf(ts[q]) >= 0) return pkgs[m];
    return null;
  }

  // The category a result links to (SITE-40), or null when the index has none.
  function categoryLink(e) {
    return e.category && e.category_url ? { text: e.category, href: e.category_url } : null;
  }

  function show(list, results, query) {
    while (list.firstChild) list.removeChild(list.firstChild);
    if (query.trim() === "") return;
    if (results.length === 0) {
      var none = document.createElement("li");
      none.className = "empty";
      none.textContent = "Nothing matches \u201c" + query.trim() + "\u201d. Try a shorter word, or browse the categories below.";
      list.appendChild(none);
      return;
    }
    results.slice(0, MAX_RESULTS).forEach(function (e) {
      var li = document.createElement("li");
      var a = document.createElement("a");
      a.href = e.url;
      a.appendChild(marked(e.name, query));
      li.appendChild(a);
      var where = document.createElement("span");
      where.className = "where";
      where.appendChild(marked(e.location, query));
      li.appendChild(document.createTextNode(" "));
      li.appendChild(where);
      if (e.kind) {
        var k = document.createElement("span");
        k.className = "kind";
        k.textContent = e.kind;
        li.appendChild(document.createTextNode(" "));
        li.appendChild(k);
      }
      if (e.first_party) {
        var b = document.createElement("span");
        b.className = "badge";
        b.textContent = "first-party";
        li.appendChild(document.createTextNode(" "));
        li.appendChild(b);
      }
      var pkg = matchedPackage(e, query);
      if (pkg) {
        var has = document.createElement("span");
        has.className = "where";
        has.appendChild(document.createTextNode("has "));
        has.appendChild(marked(pkg, query));
        li.appendChild(document.createTextNode(" "));
        li.appendChild(has);
      }
      if (e.packages && e.packages.length > 1) {
        var c = document.createElement("span");
        c.className = "count";
        c.textContent = e.packages.length + " packages";
        li.appendChild(document.createTextNode(" "));
        li.appendChild(c);
      }
      if (e.stars > 0) {
        var st = document.createElement("span");
        st.className = "stars";
        st.textContent = e.stars === 1 ? "1 star" : e.stars + " stars";
        li.appendChild(document.createTextNode(" "));
        li.appendChild(st);
      }
      var cat = categoryLink(e);
      if (cat) {
        var ca = document.createElement("a");
        ca.className = "cat";
        ca.href = cat.href;
        ca.textContent = cat.text;
        li.appendChild(document.createTextNode(" "));
        li.appendChild(ca);
      }
      if (e.description) {
        var d = document.createElement("span");
        d.className = "description";
        d.appendChild(marked(e.description, query));
        li.appendChild(document.createTextNode(" "));
        li.appendChild(d);
      }
      list.appendChild(li);
    });
    if (results.length > MAX_RESULTS) {
      var more = document.createElement("li");
      more.className = "more";
      more.textContent = MAX_RESULTS + " of " + results.length + " shown. Add a word to narrow it.";
      list.appendChild(more);
    }
  }

  function init() {
    var input = document.getElementById("search");
    var list = document.getElementById("results");
    if (!input || !list) return;
    var entries = null;
    var loading = null;

    function load() {
      if (!loading) {
        loading = fetch(input.getAttribute("data-index"))
          .then(function (r) { if (!r.ok) throw new Error("HTTP " + r.status); return r.json(); })
          .then(function (data) { entries = data; return data; });
      }
      return loading;
    }

    function update() {
      var q = input.value;
      load().then(function () {
        if (input.value === q) show(list, rank(entries, q), q);
      }, function () {
        while (list.firstChild) list.removeChild(list.firstChild);
        var li = document.createElement("li");
        li.textContent = "Search could not load its index. Try reloading the page.";
        list.appendChild(li);
        loading = null;
      });
    }

    input.addEventListener("input", update);
    // "/" jumps to the search box from anywhere on the page, as on most package sites.
    var slash = document.querySelector(".slash");
    if (slash) slash.hidden = false;
    document.addEventListener("keydown", function (ev) {
      if (ev.key !== "/" || ev.ctrlKey || ev.metaKey || ev.altKey) return;
      var t = ev.target;
      if (t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName))) return;
      ev.preventDefault();
      input.focus();
    });
    input.addEventListener("keydown", function (ev) { if (ev.key === "Escape") { input.value = ""; update(); } });
    var q = new URLSearchParams(window.location.search).get("q");
    if (q) { input.value = q; update(); }
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
