// Page changes with a motion: the page being left slides to the side and blurs out, then the new
// one arrives from the other side (the keyframes are in site.css and move the whole area below the
// header). Navigation itself is Material's instant loading; this holds the click back for a moment
// so the exit can play. States: idle -> leaving (exit plays) -> loading (page requested) -> idle.
(function () {
  'use strict';

  var EXIT = 260;
  var LOADING_LIMIT = 3000;
  var state = 'idle';
  var pending = null;
  var passing = false;
  var timer = 0;
  var reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var root = document.documentElement;

  function ordinary(link, event) {
    if (reduced || passing || event.defaultPrevented || event.button !== 0) { return false; }
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) { return false; }
    if (link.target && link.target !== '_self') { return false; }
    if (link.hasAttribute('download') || link.origin !== location.origin) { return false; }
    // A link to a spot on the same page only scrolls.
    return !(link.pathname === location.pathname && link.search === location.search);
  }

  function go() {
    var link = pending;
    pending = null;
    state = 'loading';
    clearTimeout(timer);
    timer = setTimeout(done, LOADING_LIMIT);
    passing = true;
    link.click();
    passing = false;
  }

  function done() {
    clearTimeout(timer);
    state = 'idle';
    pending = null;
    root.classList.remove('katsa-leaving');
  }

  document.addEventListener('click', function (event) {
    var link = event.target.closest && event.target.closest('a[href]');
    if (!link || !ordinary(link, event)) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    // The latest click wins; a click during the exit never restarts it.
    pending = link;
    if (state === 'idle') {
      state = 'leaving';
      root.classList.add('katsa-leaving');
      timer = setTimeout(go, EXIT);
    } else if (state === 'loading') {
      go();
    }
  }, true);

  window.addEventListener('pageshow', done);
  if (window.document$) { window.document$.subscribe(done); }
})();
