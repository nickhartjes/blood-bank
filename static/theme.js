// Blood Bank: applies the visitor's chosen theme before the page paints. Loaded without
// `defer` in <head>, so the page never shows the other theme first. site.js draws the switch.
(function () {
  "use strict";
  try {
    var t = localStorage.getItem("theme");
    if (t === "light" || t === "dark") document.documentElement.setAttribute("data-theme", t);
  } catch (e) { /* storage blocked: follow the system setting */ }
})();
