// The "back to top" button. Material's own button shows only while scrolling up, appears and
// disappears at once and jumps to the top, so it is hidden (layout/topButton.css) and replaced with
// one that is there whenever the page has been scrolled, fades in and out and scrolls smoothly.
(function (K) {
  'use strict';

  var SHOWN_AFTER = 400;
  var button = null;

  function ensure() {
    if (button && button.isConnected) { return; }
    button = document.createElement('button');
    button.type = 'button';
    button.className = 'katsa-top';
    button.setAttribute('aria-label', 'Back to top');
    button.innerHTML = '<span aria-hidden="true">↑</span> Back to top';
    button.addEventListener('click', function () {
      window.scrollTo({ top: 0, behavior: K.reduced ? 'auto' : 'smooth' });
    });
    document.body.appendChild(button);
  }

  function update() {
    ensure();
    button.classList.toggle('katsa-top--shown', window.pageYOffset > SHOWN_AFTER);
  }

  window.addEventListener('scroll', update, { passive: true });
  K.onPage(update);
  update();
})(window.Katsa);
