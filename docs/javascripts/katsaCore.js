// Shared helpers for the site scripts (window.Katsa). Loaded first; every other script uses it so
// that "a page was swapped in", "an ordinary click on an internal link" and "same page" mean one
// thing everywhere.
(function () {
  'use strict';

  var K = window.Katsa = window.Katsa || {};
  var listeners = [];

  K.reduced = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);

  // Runs fn when a page is shown: Material's instant loading emits document$ for the first page
  // and after every swap, so one subscription covers both.
  K.onPage = function (fn) { listeners.push(fn); };

  if (window.document$) {
    window.document$.subscribe(function () {
      listeners.slice().forEach(function (fn) { fn(); });
    });
  }

  K.linkOf = function (event) {
    return event.target.closest && event.target.closest('a[href]');
  };

  K.samePage = function (link) {
    return link.pathname === location.pathname && link.search === location.search;
  };

  // A plain left click on a link that stays on this site and opens in this tab.
  K.ordinary = function (link, event) {
    if (event.defaultPrevented || event.button !== 0) { return false; }
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) { return false; }
    if (link.target && link.target !== '_self') { return false; }
    return !link.hasAttribute('download') && link.origin === location.origin;
  };
})();
