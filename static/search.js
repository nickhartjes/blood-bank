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
  // then by key so the order is stable.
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
      return a.entry.key < b.entry.key ? -1 : a.entry.key > b.entry.key ? 1 : 0;
    });
    return hits.map(function (h) { return h.entry; });
  }

  if (typeof module === "object" && module.exports) {
    module.exports = { rank: rank, termScore: termScore };
    return;
  }

  // ---- browser -------------------------------------------------------------------------

  function show(list, results, query) {
    while (list.firstChild) list.removeChild(list.firstChild);
    if (query.trim() === "") return;
    if (results.length === 0) {
      var none = document.createElement("li");
      none.textContent = "No packages match \u201c" + query.trim() + "\u201d.";
      list.appendChild(none);
      return;
    }
    results.slice(0, MAX_RESULTS).forEach(function (e) {
      var li = document.createElement("li");
      var a = document.createElement("a");
      a.href = e.url;
      a.textContent = e.name;
      li.appendChild(a);
      var where = document.createElement("span");
      where.className = "where";
      where.textContent = " " + e.location;
      li.appendChild(where);
      if (e.description) {
        li.appendChild(document.createElement("br"));
        var d = document.createElement("span");
        d.className = "description";
        d.textContent = e.description;
        li.appendChild(d);
      }
      list.appendChild(li);
    });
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
    var q = new URLSearchParams(window.location.search).get("q");
    if (q) { input.value = q; update(); }
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
