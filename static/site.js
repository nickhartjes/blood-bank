// Blood Bank: the copy button beside an install command. The command stays selectable
// without JavaScript; this only adds the button.
(function () {
  "use strict";

  function init() {
    var rows = document.querySelectorAll(".install-row");
    for (var i = 0; i < rows.length; i++) setUp(rows[i]);
  }

  function setUp(row) {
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

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
