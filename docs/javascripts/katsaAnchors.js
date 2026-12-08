// Links to a heading of the page scroll there smoothly instead of jumping, and the entry of the
// table of contents that was clicked stays highlighted. Without the pin, a short last section could
// never reach the top of the window, so Material would keep highlighting the section above it.
(function (K) {
  'use strict';

  var pinned = '';
  var applying = false;
  var observer = null;

  function entries() {
    return document.querySelectorAll('.md-sidebar--secondary a.md-nav__link');
  }

  function apply() {
    if (!pinned) { return; }
    applying = true;
    var links = entries();
    for (var i = 0; i < links.length; i++) {
      links[i].classList.toggle('md-nav__link--active', links[i].hash === pinned);
    }
    applying = false;
  }

  function release() {
    pinned = '';
  }

  function watch() {
    if (observer) { observer.disconnect(); }
    var side = document.querySelector('.md-sidebar--secondary');
    if (!side) { return; }
    observer = new MutationObserver(function () { if (!applying) { apply(); } });
    observer.observe(side, { subtree: true, attributes: true, attributeFilter: ['class'] });
  }

  document.addEventListener('click', function (event) {
    var link = K.linkOf(event);
    if (!link || !link.hash || !K.samePage(link) || !K.ordinary(link, event)) { return; }
    var target = document.getElementById(decodeURIComponent(link.hash.slice(1)));
    if (!target) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    target.scrollIntoView({ behavior: K.reduced ? 'auto' : 'smooth', block: 'start' });
    history.replaceState(null, '', link.hash);
    pinned = link.hash;
    apply();
  }, true);

  // Reading on by hand hands the highlight back to the scroll position.
  ['wheel', 'touchmove', 'keydown'].forEach(function (name) {
    window.addEventListener(name, release, { passive: true });
  });

  K.onPage(function () { release(); watch(); });
})(window.Katsa);
