// What a click on a link means, shared by every script that reacts to links (window.Katsa).
(function (K) {
  'use strict';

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
})(window.Katsa);
