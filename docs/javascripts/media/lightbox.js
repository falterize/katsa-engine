// Pictures of the text open big: the clicked picture flies to the middle of the window and grows to
// fit it, the page behind darkens and a close button fades in. Clicking anywhere, the button or
// Escape flies it back. The flight is a transform from the picture's own place (FLIP), so it follows
// the real position and size whatever the page layout is.
(function (K) {
  'use strict';

  var MARGIN = 0.92;
  var MAX_SCALE = 3;
  var CLOSE_MS = 340;
  var current = null;

  function zoomable(img) {
    if (!img.closest('.md-typeset') || img.closest('a, .headerlink, .twemoji')) { return false; }
    var box = img.getBoundingClientRect();
    return box.width >= 48 && box.height >= 48;
  }

  function fit(img) {
    var naturalW = img.naturalWidth || img.width;
    var naturalH = img.naturalHeight || img.height;
    var scale = Math.min(
      window.innerWidth * MARGIN / naturalW,
      window.innerHeight * MARGIN / naturalH,
      MAX_SCALE);
    return { w: naturalW * scale, h: naturalH * scale };
  }

  // The transform that puts the enlarged picture exactly over the original one.
  function from(box, size, left, top) {
    return 'translate(' + (box.left - left) + 'px,' + (box.top - top) + 'px) scale(' +
      (box.width / size.w) + ',' + (box.height / size.h) + ')';
  }

  function open(img) {
    if (current) { return; }
    var box = img.getBoundingClientRect();
    var size = fit(img);
    var left = (window.innerWidth - size.w) / 2;
    var top = (window.innerHeight - size.h) / 2;

    var overlay = document.createElement('div');
    overlay.className = 'katsa-zoom';
    var clone = document.createElement('img');
    clone.className = 'katsa-zoom__image';
    clone.src = img.currentSrc || img.src;
    clone.alt = img.alt;
    clone.style.cssText = 'left:' + left + 'px;top:' + top + 'px;width:' + size.w + 'px;height:' + size.h +
      'px;transform:' + from(box, size, left, top);
    var button = document.createElement('button');
    button.type = 'button';
    button.className = 'katsa-zoom__close';
    button.setAttribute('aria-label', 'Close');
    button.textContent = String.fromCharCode(0x2715);
    overlay.appendChild(clone);
    overlay.appendChild(button);
    document.body.appendChild(overlay);
    img.style.visibility = 'hidden';

    current = { img: img, overlay: overlay, clone: clone, size: size, left: left, top: top, closing: false };
    overlay.getBoundingClientRect();
    overlay.classList.add('katsa-zoom--open');
    clone.style.transform = 'none';
    button.focus({ preventScroll: true });
  }

  function finish(state) {
    state.img.style.visibility = '';
    state.overlay.remove();
    if (current === state) { current = null; }
  }

  function close(instant) {
    var state = current;
    if (!state || state.closing) { return; }
    state.closing = true;
    if (instant || K.reduced) { finish(state); return; }
    // The picture may have moved if the window was resized while it was open.
    var box = state.img.getBoundingClientRect();
    state.overlay.classList.remove('katsa-zoom--open');
    state.clone.style.transform = from(box, state.size, state.left, state.top);
    setTimeout(function () { finish(state); }, CLOSE_MS);
  }

  document.addEventListener('mouseover', function (event) {
    var img = event.target;
    if (img.tagName === 'IMG' && zoomable(img)) { img.classList.add('katsa-zoomable'); }
  });

  document.addEventListener('click', function (event) {
    if (current) {
      close(false);
      return;
    }
    var img = event.target;
    var plain = event.button === 0 && !(event.metaKey || event.ctrlKey || event.shiftKey || event.altKey);
    if (plain && img.tagName === 'IMG' && zoomable(img)) { open(img); }
  });

  // The page stays where it is while a picture is open, without touching the page's layout (hiding
  // its scrollbar would reflow the text).
  function freeze(event) {
    if (current) { event.preventDefault(); }
  }

  var SCROLL_KEYS = [' ', 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', 'Home', 'End'];

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape') { close(false); }
    else if (current && SCROLL_KEYS.indexOf(event.key) !== -1) { event.preventDefault(); }
  });
  document.addEventListener('wheel', freeze, { passive: false });
  document.addEventListener('touchmove', freeze, { passive: false });
  window.addEventListener('resize', function () { close(true); });
  K.onPage(function () { close(true); });
})(window.Katsa);
