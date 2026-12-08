// Headings of the page: links to them scroll there smoothly instead of jumping, and the table of
// contents is highlighted by this script alone. Material highlights an entry only by a diff of its
// own state, so an entry that was highlighted by hand (a click on a short last section, which can
// never reach the top of the window) stayed lit after reading on. Here one rule picks the entry on
// every scroll (and the column's own scroll position is never touched: when a long list gets its
// scrollbar at the end of the page, moving it was what made the list jump): the clicked one until the reader scrolls by hand, then the last heading that has
// passed the reading line (the last entry at the very end of the page).
(function (K) {
  'use strict';

  var pinned = '';
  var painting = false;
  var queued = false;
  var observer = null;

  function entries() {
    var all = document.querySelectorAll('.md-sidebar--secondary a.md-nav__link');
    return Array.prototype.filter.call(all, function (link) { return link.hash; });
  }

  function heading(link) {
    return document.getElementById(decodeURIComponent(link.hash.slice(1)));
  }

  function current(list) {
    var chosen = list[0];
    if (pinned) {
      return list.filter(function (link) { return link.hash === pinned; })[0] || chosen;
    }
    var end = window.innerHeight + window.pageYOffset >= document.documentElement.scrollHeight - 2;
    if (end) { return list[list.length - 1]; }
    var line = Math.min(160, window.innerHeight * 0.3);
    list.forEach(function (link) {
      var target = heading(link);
      if (target && target.getBoundingClientRect().top <= line) { chosen = link; }
    });
    return chosen;
  }

  function paint() {
    queued = false;
    var list = entries();
    if (!list.length) { return; }
    var now = current(list);
    var index = list.indexOf(now);
    painting = true;
    list.forEach(function (link, i) {
      link.classList.toggle('md-nav__link--active', link === now);
      link.classList.toggle('md-nav__link--passed', i < index);
    });
    painting = false;
  }

  function schedule() {
    if (queued) { return; }
    queued = true;
    requestAnimationFrame(paint);
  }

  function release() {
    if (!pinned) { return; }
    pinned = '';
    schedule();
  }

  function watch() {
    if (observer) { observer.disconnect(); }
    var side = document.querySelector('.md-sidebar--secondary');
    if (!side) { return; }
    observer = new MutationObserver(function () { if (!painting) { schedule(); } });
    observer.observe(side, { subtree: true, attributes: true, attributeFilter: ['class'] });
  }

  // A target inside a closed <details>, or a heading that introduces one, opens it, so a link or a
  // table-of-contents entry never lands on a collapsed block. Returns whether anything was opened.
  function reveal(target) {
    var opened = false;
    for (var node = target.parentElement; node; node = node.parentElement) {
      if (node.tagName === 'DETAILS' && !node.open) { node.open = true; opened = true; }
    }
    if (/^H[1-6]$/.test(target.tagName)) {
      var next = target.nextElementSibling;
      while (next && next.tagName === 'A' && !next.textContent) { next = next.nextElementSibling; }
      if (next && next.tagName === 'DETAILS' && !next.open) { next.open = true; opened = true; }
    }
    return opened;
  }

  function landOnHash() {
    if (!location.hash) { return; }
    var target = document.getElementById(decodeURIComponent(location.hash.slice(1)));
    if (target && reveal(target)) { target.scrollIntoView({ block: 'start' }); }
  }

  window.addEventListener('hashchange', landOnHash);

  document.addEventListener('click', function (event) {
    var link = K.linkOf(event);
    if (!link || !link.hash || !K.samePage(link) || !K.ordinary(link, event)) { return; }
    var target = document.getElementById(decodeURIComponent(link.hash.slice(1)));
    if (!target) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    reveal(target);
    target.scrollIntoView({ behavior: K.reduced ? 'auto' : 'smooth', block: 'start' });
    history.replaceState(null, '', link.hash);
    pinned = link.hash;
    schedule();
  }, true);

  // Reading on by hand hands the highlight back to the scroll position.
  ['wheel', 'touchmove', 'keydown'].forEach(function (name) {
    window.addEventListener(name, release, { passive: true });
  });
  window.addEventListener('scroll', schedule, { passive: true });
  window.addEventListener('resize', schedule);

  function start() { pinned = ''; watch(); schedule(); landOnHash(); }

  // The first page may have been announced before this script loaded.
  K.onPage(start);
  start();
})(window.Katsa);
