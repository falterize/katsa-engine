// Page changes with a motion: the page being left slides to the side and blurs out, then the new
// one arrives from the other side (the entrance is in site.css). Navigation itself is Material's
// instant loading; this only holds the click back for a moment so the exit can play.
(function () {
  'use strict';

  var DELAY = 260;
  var passing = false;
  var reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var root = document.documentElement;

  function leaving(link, event) {
    if (reduced || passing || event.defaultPrevented || event.button !== 0) { return false; }
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) { return false; }
    if (link.target && link.target !== '_self') { return false; }
    if (link.hasAttribute('download') || link.origin !== location.origin) { return false; }
    // A link to a spot on the same page only scrolls.
    return !(link.pathname === location.pathname && link.search === location.search);
  }

  document.addEventListener('click', function (event) {
    var link = event.target.closest && event.target.closest('a[href]');
    if (!link || !leaving(link, event)) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    root.classList.add('katsa-leaving');
    setTimeout(function () {
      passing = true;
      link.click();
      passing = false;
      // Without instant loading the browser reloads; with it the class goes when the page arrives.
      setTimeout(done, 1500);
    }, DELAY);
  }, true);

  function done() {
    root.classList.remove('katsa-leaving');
  }

  window.addEventListener('pageshow', done);
  if (window.document$) { window.document$.subscribe(done); }
})();
