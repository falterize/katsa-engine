// The left column stays put when it is used to choose a page: only the highlighted entry moves
// (CSS transitions on the links) and the text changes with the 'content' motion. Material builds
// the sidebar again for every page, which made it jump; here the navigation that was clicked is
// kept, its links are made absolute (they were relative to the page being left) and the entry of
// the page that arrived is marked.
(function (K) {
  'use strict';

  var kept = null;

  function nav() {
    return document.querySelector('.md-sidebar--primary .md-nav--primary');
  }

  function absolutize(list) {
    var links = list.querySelectorAll('a[href]');
    for (var i = 0; i < links.length; i++) { links[i].setAttribute('href', links[i].href); }
  }

  function mark(list) {
    var old = list.querySelectorAll('.md-nav__link--active, .md-nav__item--active');
    for (var i = 0; i < old.length; i++) {
      old[i].classList.remove('md-nav__link--active', 'md-nav__item--active');
    }
    var links = list.querySelectorAll('a.md-nav__link');
    for (var j = 0; j < links.length; j++) {
      if (links[j].pathname !== location.pathname) { continue; }
      links[j].classList.add('md-nav__link--active');
      // Every group above the page is highlighted and opened.
      for (var item = links[j].closest('li'); item; item = item.parentElement && item.parentElement.closest('li')) {
        item.classList.add('md-nav__item--active');
        var toggle = item.querySelector(':scope > input.md-nav__toggle');
        if (toggle) { toggle.checked = true; }
      }
      return;
    }
  }

  K.motion.classify(function (link) {
    return link.closest('.md-sidebar--primary') ? 'content' : null;
  });

  K.motion.before(function (scope) {
    kept = null;
    var list = scope === 'content' && nav();
    if (!list) { return; }
    absolutize(list);
    var wrap = list.closest('.md-sidebar__scrollwrap');
    kept = { node: list, top: wrap ? wrap.scrollTop : 0 };
  });

  K.motion.swapped(function () {
    if (!kept) { return; }
    var fresh = nav();
    if (fresh && fresh !== kept.node) { fresh.replaceWith(kept.node); }
    mark(kept.node);
    var wrap = kept.node.closest('.md-sidebar__scrollwrap');
    if (wrap) { wrap.scrollTop = kept.top; }
    kept = null;
  });
})(window.Katsa);
