// Page changes with a motion. The region that is being replaced slides away and blurs, then the new
// one arrives from the other side. The motion itself is CSS (layout/motion.css, keyed by two attributes on
// <html>: data-katsa-scope = which part moves, data-katsa-phase = out or in); this script holds a
// click back for the exit and tells the other scripts what happens:
//   scope 'page'    the whole area under the header moves (tabs, links in the text, back/forward)
//   scope 'content' only the text and the table of contents move (see navigation/sidebar.js)
// States: idle -> leaving (exit plays) -> loading (page requested) -> idle (after the entrance).
(function (K) {
  'use strict';

  var EXIT = 110;
  var ENTER = 260;
  var LOADING_LIMIT = 3000;
  var root = document.documentElement;
  var state = 'idle';
  var scope = 'page';
  var pending = null;
  var passing = false;
  var timer = 0;
  var classifiers = [];
  var beforeHooks = [];
  var swapHooks = [];

  function show(phase) {
    root.setAttribute('data-katsa-scope', scope);
    if (phase) { root.setAttribute('data-katsa-phase', phase); } else { root.removeAttribute('data-katsa-phase'); }
  }

  function classify(link) {
    for (var i = 0; i < classifiers.length; i++) {
      var found = classifiers[i](link);
      if (found) { return found; }
    }
    return 'page';
  }

  function go() {
    var link = pending;
    pending = null;
    state = 'loading';
    beforeHooks.forEach(function (hook) { hook(scope, link); });
    clearTimeout(timer);
    timer = setTimeout(settle, LOADING_LIMIT);
    passing = true;
    link.click();
    passing = false;
  }

  function settle() {
    clearTimeout(timer);
    pending = null;
    state = 'idle';
    scope = 'page';
    show(null);
  }

  // A page has been swapped in (or the first one is shown): play the entrance.
  function arrived() {
    if (state === 'leaving') { clearTimeout(timer); pending = null; state = 'idle'; scope = 'page'; }
    var mine = state === 'loading';
    if (mine) { swapHooks.forEach(function (hook) { hook(scope); }); } else { scope = 'page'; }
    if (K.reduced) { settle(); return; }
    show('in');
    clearTimeout(timer);
    timer = setTimeout(settle, ENTER);
  }

  document.addEventListener('click', function (event) {
    var link = K.linkOf(event);
    if (K.reduced || passing || !link || !K.ordinary(link, event) || K.samePage(link)) { return; }
    event.preventDefault();
    event.stopImmediatePropagation();
    // The latest click wins; a click during the exit never restarts it.
    pending = link;
    if (state === 'idle') {
      state = 'leaving';
      scope = classify(link);
      show('out');
      timer = setTimeout(go, EXIT);
    } else if (state === 'loading') {
      go();
    }
  }, true);

  window.addEventListener('pageshow', settle);
  K.onPage(arrived);

  K.motion = {
    // fn(link) returns 'page' or 'content' for links it knows about, else nothing.
    classify: function (fn) { classifiers.push(fn); },
    // fn(scope, link) runs just before the page is requested.
    before: function (fn) { beforeHooks.push(fn); },
    // fn(scope) runs when the requested page has been swapped in, before the entrance plays.
    swapped: function (fn) { swapHooks.push(fn); },
  };
})(window.Katsa);
