// The "back to top" button. Material's own button shows only while scrolling up, appears and
// disappears at once and jumps to the top, so it is hidden (layout/topButton.css) and replaced with
// one that is there whenever the page has been scrolled, fades in and out and scrolls smoothly.
(function (K) {
  'use strict';

  // Shown after about two screens of scrolling, never over the footer, and on a phone only while
  // the page is being scrolled up (reading downwards it would cover the text).
  var SCREENS = 2;
  var PHONE = '(max-width: 768px)';
  var button = null;
  var lastY = 0;
  var rising = false;

  function ensure() {
    if (button && button.isConnected) { return; }
    button = document.createElement('button');
    button.type = 'button';
    button.className = 'katsa-top';
    // The theme's own (hidden) button carries the label in the language of the site.
    var theme = document.querySelector('.md-top');
    var label = (theme && theme.textContent.replace(/\s+/g, ' ').trim()) || 'Back to top';
    button.setAttribute('aria-label', label);
    button.textContent = String.fromCharCode(0x2191) + ' ' + label;
    button.addEventListener('click', function () {
      window.scrollTo({ top: 0, behavior: K.reduced ? 'auto' : 'smooth' });
    });
    document.body.appendChild(button);
  }

  function overFooter() {
    var footer = document.querySelector('.md-footer');
    return !!footer && footer.getBoundingClientRect().top < window.innerHeight;
  }

  function update() {
    ensure();
    var y = window.pageYOffset;
    // A few pixels of jitter do not count as a change of direction.
    if (Math.abs(y - lastY) > 4) { rising = y < lastY; lastY = y; }
    var far = y > window.innerHeight * SCREENS;
    var phone = window.matchMedia(PHONE).matches;
    var wanted = far && !overFooter() && (!phone || rising);
    button.classList.toggle('katsa-top--shown', wanted);
  }

  window.addEventListener('scroll', update, { passive: true });
  window.addEventListener('resize', update, { passive: true });
  K.onPage(function () { lastY = window.pageYOffset; rising = false; update(); });
  update();
})(window.Katsa);
