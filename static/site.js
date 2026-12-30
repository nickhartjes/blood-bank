// Blood Bank: small enhancements on every page. Without JavaScript each still works: the
// install command stays selectable and lists keep their built order.
(function () {
  "use strict";

  // ---- list order (SITE-34) -------------------------------------------------------------

  var SORTS = ["score", "stars", "updated", "name"];
  var ORDER_TEXT = {
    score: "best score first, then most stars",
    stars: "most stars first, then best score",
    updated: "latest commit first",
    name: "by name, A to Z",
  };

  function byKey(a, b) { return a.key < b.key ? -1 : a.key > b.key ? 1 : 0; }

  // Rows ({key, score, stars, updated, name}) in the chosen order; a copy, stable by key.
  function order(rows, by) {
    var out = rows.slice();
    out.sort(function (a, b) {
      if (by === "stars") {
        if (a.stars !== b.stars) return b.stars - a.stars;
        if (a.score !== b.score) return b.score - a.score;
      } else if (by === "updated") {
        if (a.updated !== b.updated) return b.updated - a.updated;
        if (a.stars !== b.stars) return b.stars - a.stars;
      } else if (by === "name") {
        var x = String(a.name).toLowerCase(), y = String(b.name).toLowerCase();
        if (x !== y) return x < y ? -1 : 1;
      } else {
        if (a.score !== b.score) return b.score - a.score;
        if (a.stars !== b.stars) return b.stars - a.stars;
      }
      return byKey(a, b);
    });
    return out;
  }

  // The order named by `?sort=` in a query string; anything else is the built order.
  function sortParam(search) {
    var m = /(?:^\?|&)sort=([a-z]+)/.exec(search || "");
    return m && SORTS.indexOf(m[1]) >= 0 ? m[1] : "score";
  }

  if (typeof module === "object" && module.exports) {
    module.exports = { order: order, sortParam: sortParam };
    return;
  }

  // ---- browser -------------------------------------------------------------------------

  function setUpSort(control) {
    var band = control.closest(".band");
    var list = band && band.querySelector(".work .listings");
    if (!list) return;
    var items = Array.prototype.slice.call(list.children).map(function (li) {
      return {
        li: li,
        key: li.getAttribute("data-key") || "",
        score: Number(li.getAttribute("data-score")) || 0,
        stars: Number(li.getAttribute("data-stars")) || 0,
        updated: Number(li.getAttribute("data-updated")) || 0,
        name: li.getAttribute("data-name") || "",
      };
    });
    var text = band.querySelector(".rail .order");
    var buttons = control.querySelectorAll("button[data-sort]");

    function apply(by, push) {
      var frag = document.createDocumentFragment();
      order(items, by).forEach(function (it) { frag.appendChild(it.li); });
      list.appendChild(frag);
      for (var i = 0; i < buttons.length; i++) {
        buttons[i].setAttribute("aria-pressed", buttons[i].getAttribute("data-sort") === by ? "true" : "false");
      }
      if (text) text.textContent = ORDER_TEXT[by];
      if (push) {
        var url = new URL(window.location.href);
        if (by === "score") url.searchParams.delete("sort"); else url.searchParams.set("sort", by);
        history.replaceState(null, "", url.pathname + url.search + url.hash);
      }
    }

    for (var i = 0; i < buttons.length; i++) {
      buttons[i].addEventListener("click", function (ev) { apply(ev.currentTarget.getAttribute("data-sort"), true); });
    }
    control.hidden = false;
    var start = sortParam(window.location.search);
    if (start !== "score") apply(start, false);
  }

  // ---- copy button ---------------------------------------------------------------------

  function setUpCopy(row) {
    var button = row.querySelector(".copy");
    var code = row.querySelector("code");
    if (!button || !code || !navigator.clipboard) return;
    button.hidden = false;
    var timer = null;
    button.addEventListener("click", function () {
      navigator.clipboard.writeText(code.textContent).then(function () {
        say(button, "copied");
      }, function () {
        say(button, "select and copy");
      });
    });
    function say(b, text) {
      b.textContent = text;
      b.classList.add("done");
      clearTimeout(timer);
      timer = setTimeout(function () { b.textContent = "copy"; b.classList.remove("done"); }, 1600);
    }
  }

  // ---- theme switch --------------------------------------------------------------------

  function setUpTheme(button) {
    var root = document.documentElement;
    var media = window.matchMedia ? window.matchMedia("(prefers-color-scheme: dark)") : null;
    function current() {
      var t = root.getAttribute("data-theme");
      if (t === "light" || t === "dark") return t;
      return media && media.matches ? "dark" : "light";
    }
    function label() {
      var next = current() === "dark" ? "light" : "dark";
      button.setAttribute("aria-label", "Switch to the " + next + " theme");
      button.setAttribute("data-now", current());
    }
    button.addEventListener("click", function () {
      var next = current() === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      try { localStorage.setItem("theme", next); } catch (e) { /* not kept: still switched */ }
      label();
    });
    if (media && media.addEventListener) media.addEventListener("change", label);
    label();
    button.hidden = false;
  }

  function init() {
    var theme = document.querySelector(".theme");
    if (theme) setUpTheme(theme);
    var rows = document.querySelectorAll(".install-row");
    for (var i = 0; i < rows.length; i++) setUpCopy(rows[i]);
    var sorts = document.querySelectorAll(".sort");
    for (var j = 0; j < sorts.length; j++) setUpSort(sorts[j]);
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
