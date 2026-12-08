// Language of the site. The theme draws the selector next to the colour toggle from the list of
// languages in the configuration; this script makes a choice open the same page in the other
// language (every language is a site of its own under its own folder), remembers the choice, and
// on the first visit picks the language of the system (the first language of the list otherwise).
(function (K) {
  'use strict';

  var KEY = 'katsa.language';

  // The root of a language is read once from the link the theme wrote, because the links are then
  // rewritten to point at this very page.
  function root(option) {
    if (!option.dataset.root) { option.dataset.root = option.pathname; }
    return option.dataset.root;
  }

  function options() {
    return Array.prototype.slice.call(document.querySelectorAll('.md-select__link[hreflang]'));
  }

  function current() {
    var lang = document.documentElement.lang;
    return options().filter(function (option) { return option.hreflang === lang; })[0];
  }

  // The address of this page in the language of `option`: its root, then the rest of the path.
  function addressIn(option) {
    var here = current();
    var rest = here && location.pathname.indexOf(root(here)) === 0
      ? location.pathname.slice(root(here).length) : '';
    return root(option) + rest + location.search + location.hash;
  }

  function remember(code) {
    try { localStorage.setItem(KEY, code); } catch (error) { /* private mode */ }
  }

  function remembered() {
    try { return localStorage.getItem(KEY); } catch (error) { return null; }
  }

  function preferred(list) {
    var wanted = (navigator.languages || [navigator.language || '']).map(function (tag) {
      return String(tag).toLowerCase().split('-')[0];
    });
    for (var i = 0; i < wanted.length; i++) {
      var match = list.filter(function (option) { return option.hreflang === wanted[i]; })[0];
      if (match) { return match; }
    }
    return list[0];
  }

  function choose() {
    var list = options();
    if (list.length < 2 || remembered()) { return; }
    var option = preferred(list);
    remember(option.hreflang);
    if (option.hreflang !== document.documentElement.lang) { location.replace(addressIn(option)); }
  }

  // Real links, so "open in a new tab" lands on the same page too.
  function relink() {
    options().forEach(function (option) { option.href = addressIn(option); });
  }

  // On the window, not the document: the theme's instant navigation listens on the document and
  // would open the link as written in the menu (the home page of the language) before this runs.
  window.addEventListener('click', function (event) {
    var link = event.target.closest && event.target.closest('.md-select__link[hreflang]');
    if (!link || event.button || event.ctrlKey || event.metaKey || event.shiftKey) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    remember(link.hreflang);
    location.href = addressIn(link);
  }, true);

  ['pointerover', 'focusin', 'pointerdown'].forEach(function (name) {
    window.addEventListener(name, function (event) {
      if (event.target.closest && event.target.closest('.md-select')) { relink(); }
    }, true);
  });
  K.onPage(relink);
  choose();
  relink();
})(window.Katsa);
