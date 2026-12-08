// Pictures of the text open big: the clicked picture flies to the middle of the window and grows to
// fit it, the page behind darkens and a close button fades in. Clicking the open picture zooms in
// further (towards the click) and it can then be dragged to look closer; clicking it again zooms
// back out. The empty space around it, the close button or Escape flies it back. The flight is a transform from the picture's own place (FLIP), so it follows
// the real position and size whatever the page layout is.
(function (K) {
  'use strict';

  var MARGIN = 0.92;
  var MAX_SCALE = 3;
  var CLOSE_MS = 340;
  var ZOOM = 2.5;
  var DRAG_PIXELS = 4;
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
    document.documentElement.classList.add('katsa-lightbox');
    img.style.visibility = 'hidden';

    current = {
      img: img, overlay: overlay, clone: clone, size: size, left: left, top: top, closing: false,
      zoom: 1, px: 0, py: 0, drag: null,
    };
    // The browser would otherwise start dragging the picture itself (to save it or drop it in a tab)
    // and cancel the pointer events that move it here.
    clone.draggable = false;
    clone.addEventListener('dragstart', function (event) { event.preventDefault(); });
    clone.addEventListener('mousedown', function (event) { event.preventDefault(); });
    clone.addEventListener('pointerdown', pressed);
    clone.addEventListener('pointermove', dragged);
    clone.addEventListener('pointerup', released);
    clone.addEventListener('pointercancel', released);
    overlay.getBoundingClientRect();
    overlay.classList.add('katsa-zoom--open');
    clone.style.transform = 'none';
    button.focus({ preventScroll: true });
  }

  // The picture is zoomed about its own centre; (px, py) is how far the centre has been moved.
  function place(state) {
    var scale = state.zoom;
    var x = state.px + (1 - scale) * state.size.w / 2;
    var y = state.py + (1 - scale) * state.size.h / 2;
    state.clone.style.transform = 'translate3d(' + x + 'px,' + y + 'px,0) scale(' + scale + ')';
    state.clone.classList.toggle('katsa-zoom__image--zoomed', scale > 1);
  }

  // The zoomed picture may be dragged until its edge meets the edge of the window, no further.
  function clamp(state) {
    var limitX = Math.max(0, (state.size.w * state.zoom - window.innerWidth) / 2);
    var limitY = Math.max(0, (state.size.h * state.zoom - window.innerHeight) / 2);
    state.px = Math.min(limitX, Math.max(-limitX, state.px));
    state.py = Math.min(limitY, Math.max(-limitY, state.py));
  }

  // Zooming in keeps the clicked point where it is; zooming out centres the picture again.
  function toggle(state, x, y) {
    if (state.zoom === 1) {
      state.zoom = ZOOM;
      state.px = (x - (state.left + state.size.w / 2)) * (1 - ZOOM);
      state.py = (y - (state.top + state.size.h / 2)) * (1 - ZOOM);
      clamp(state);
    } else {
      state.zoom = 1;
      state.px = 0;
      state.py = 0;
    }
    place(state);
  }

  function pressed(event) {
    var state = current;
    if (!state || state.closing || event.button !== 0) { return; }
    state.drag = { x: event.clientX, y: event.clientY, px: state.px, py: state.py, moved: false };
    state.clone.setPointerCapture(event.pointerId);
  }

  function dragged(event) {
    var state = current;
    if (!state || !state.drag || state.zoom === 1) { return; }
    var dx = event.clientX - state.drag.x;
    var dy = event.clientY - state.drag.y;
    if (!state.drag.moved && Math.abs(dx) + Math.abs(dy) < DRAG_PIXELS) { return; }
    state.drag.moved = true;
    state.clone.classList.add('katsa-zoom__image--dragging');
    state.px = state.drag.px + dx;
    state.py = state.drag.py + dy;
    clamp(state);
    // At most one update per frame, however many pointer events arrive.
    if (!state.frame) {
      state.frame = requestAnimationFrame(function () { state.frame = 0; place(state); });
    }
  }

  function released(event) {
    var state = current;
    if (!state || !state.drag) { return; }
    var moved = state.drag.moved;
    state.drag = null;
    if (state.frame) { cancelAnimationFrame(state.frame); state.frame = 0; place(state); }
    state.clone.classList.remove('katsa-zoom__image--dragging');
    if (!moved && event.type === 'pointerup') { toggle(state, event.clientX, event.clientY); }
  }

  function finish(state) {
    state.img.style.visibility = '';
    state.img.style.opacity = '';
    state.img.style.transition = '';
    state.overlay.remove();
    document.documentElement.classList.remove('katsa-lightbox');
    if (current === state) { current = null; }
  }

  function close(instant) {
    var state = current;
    if (!state || state.closing) { return; }
    state.closing = true;
    // The background moves again from the start of the flight back, not when it ends.
    document.documentElement.classList.remove('katsa-lightbox');
    if (instant || K.reduced) { finish(state); return; }
    // The picture may have moved if the window was resized while it was open.
    var box = state.img.getBoundingClientRect();
    // The original comes back underneath while the copy flies onto it and fades out at the end, so
    // its border and shadow fade in instead of appearing when the copy is removed.
    state.img.style.transition = 'none';
    state.img.style.opacity = '0';
    state.img.style.visibility = '';
    state.img.getBoundingClientRect();
    state.img.style.transition = 'opacity ' + CLOSE_MS + 'ms ease';
    state.img.style.opacity = '1';
    state.overlay.classList.add('katsa-zoom--closing');
    state.overlay.classList.remove('katsa-zoom--open');
    state.clone.classList.remove('katsa-zoom__image--zoomed');
    state.clone.style.transform = from(box, state.size, state.left, state.top);
    setTimeout(function () { finish(state); }, CLOSE_MS);
  }

  document.addEventListener('mouseover', function (event) {
    var img = event.target;
    if (img.tagName === 'IMG' && zoomable(img)) { img.classList.add('katsa-zoomable'); }
  });

  document.addEventListener('click', function (event) {
    if (current) {
      // The picture handles its own clicks (zoom); the space around it and the button close.
      if (event.target !== current.clone) { close(false); }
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
