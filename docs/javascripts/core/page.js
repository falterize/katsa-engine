// The namespace of the site scripts (window.Katsa) and the one place that knows when a page is shown.
// Loaded first.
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
})();
