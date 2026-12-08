// The living background of the site: a full-page canvas behind the content. Its colours and its
// shapes follow the category being read (the chapter of the page, or the section of Home that is
// on screen), and everything drifts with the scroll and the pointer. Nothing here is needed to
// read the documentation: without JavaScript the plain theme background remains.
(function (K) {
  'use strict';

  // Colours are the logo's: crimson, pink, magenta, violet, plus white for the reference.
  var THEMES = {
    default: { colors: ['#ff2d55', '#d946ef', '#8b5cf6'], shape: 'mix' },
    'First steps': { colors: ['#ff3b5c', '#ff7a9c', '#c026d3'], shape: 'prism' },
    'Scenes and nodes': { colors: ['#ff2d75', '#e879f9', '#7c3aed'], shape: 'tree' },
    'User interface': { colors: ['#ff4fa3', '#f472b6', '#a855f7'], shape: 'panel' },
    Rendering: { colors: ['#d946ef', '#8b5cf6', '#ff2d75'], shape: 'cube' },
    'Models and animation': { colors: ['#ff3d3d', '#ff5c8a', '#b91c6b'], shape: 'bones' },
    Physics: { colors: ['#7c3aed', '#c026d3', '#ff3d71'], shape: 'atom' },
    'Particles and audio': { colors: ['#ff2e93', '#ffb3d9', '#7c3aed'], shape: 'dots' },
    Input: { colors: ['#ef4444', '#f43f5e', '#a21caf'], shape: 'diamond' },
    Multiplayer: { colors: ['#a855f7', '#ec4899', '#f43f5e'], shape: 'graph' },
    'Tools and workflow': { colors: ['#e11d48', '#9333ea', '#f0abfc'], shape: 'hex' },
    'Node reference': { colors: ['#f5d0fe', '#f472b6', '#7c3aed'], shape: 'tree' },
    'API reference': { colors: ['#e5e7eb', '#f472b6', '#8b5cf6'], shape: 'panel' },
    Reference: { colors: ['#e5e7eb', '#f472b6', '#7c3aed'], shape: 'square' },
  };
  var CYCLE = Object.keys(THEMES).filter(function (k) { return k !== 'default'; });
  var TAU = Math.PI * 2;

  var root = document.documentElement;
  var sheet;
  var canvas, ctx, width, height, ratio;
  var themeName = 'default';
  var colors = [[255, 45, 85], [217, 70, 239], [139, 92, 246]];
  var target = colors;
  var shapes = [];
  var scrollY = 0;
  var pointer = { x: 0, y: 0, sx: 0, sy: 0 };
  var still = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function rgb(hex) {
    var n = parseInt(hex.slice(1), 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
  }

  function css(c, a) {
    return 'rgba(' + (c[0] | 0) + ',' + (c[1] | 0) + ',' + (c[2] | 0) + ',' + a + ')';
  }

  // The colour variables of a scheme are defined on <body>, not on <html>, so the page colour that
  // shows behind the transparent body is copied to <html> whenever the scheme changes.
  var painted = '';

  function paintPage() {
    var scheme = document.body.getAttribute('data-md-color-scheme') || '';
    if (scheme === painted) { return; }
    painted = scheme;
    var bg = getComputedStyle(document.body).getPropertyValue('--md-default-bg-color').trim();
    document.documentElement.style.background = bg || (scheme === 'default' ? '#faf6f8' : '#0b070c');
  }

  // Instant navigation can rewrite <html> and <head>; keep what the background needs in place.
  function ensure() {
    if (!root.classList.contains('katsa-live')) { root.classList.add('katsa-live'); }
    if (!sheet.isConnected) { document.head.appendChild(sheet); }
    if (!canvas.isConnected) { document.body.insertBefore(canvas, document.body.firstChild); }
    painted = '';
  }

  function dark() {
    return document.body.getAttribute('data-md-color-scheme') !== 'default';
  }

  // Which category is on screen --------------------------------------------------------------

  function chapterOfPage() {
    var found = null;
    var labels = document.querySelectorAll(
      '.md-nav--primary .md-nav__item--active.md-nav__item--nested > .md-nav__link .md-ellipsis, ' +
      '.md-nav--primary .md-nav__item--active.md-nav__item--nested > label .md-ellipsis');
    for (var i = 0; i < labels.length; i++) {
      var text = labels[i].textContent.trim();
      if (THEMES[text]) { found = text; }
    }
    if (found) { return found; }
    var tab = document.querySelector('.md-tabs__item--active .md-tabs__link');
    var tabs = { 'Getting started': 'First steps', 'Engine guides': 'Rendering', Reference: 'Reference' };
    return tab && tabs[tab.textContent.trim()] || 'default';
  }

  var sections = [];

  function collectSections() {
    sections = [];
    var heads = document.querySelectorAll('.md-content h2, .md-content h3');
    for (var i = 0; i < heads.length; i++) {
      var text = heads[i].textContent.replace(String.fromCharCode(182), '').trim();
      sections.push({ el: heads[i], theme: THEMES[text] ? text : CYCLE[(i * 3 + 1) % CYCLE.length] });
    }
  }

  function currentTheme() {
    var home = document.querySelector('.hero');
    if (!home) { return chapterOfPage(); }
    var mark = window.innerHeight * 0.45;
    var name = 'default';
    for (var i = 0; i < sections.length; i++) {
      if (sections[i].el.getBoundingClientRect().top < mark) { name = sections[i].theme; }
    }
    return name;
  }

  // Shapes -----------------------------------------------------------------------------------

  var KINDS = {
    prism: function (c, s) { poly(c, s, 3, 0); },
    cube: function (c, s) { cube(c, s); },
    panel: function (c, s) { round(c, s); },
    bones: function (c, s) { bones(c, s); },
    atom: function (c, s, t) { atom(c, s, t); },
    dots: function (c, s) { dots(c, s); },
    diamond: function (c, s) { poly(c, s, 4, Math.PI / 4); },
    graph: function (c, s, t) { graph(c, s, t); },
    hex: function (c, s) { poly(c, s, 6, 0); },
    square: function (c, s) { poly(c, s, 4, 0); },
    tree: function (c, s) { tree(c, s); },
  };
  var MIX = ['prism', 'cube', 'panel', 'atom', 'hex', 'graph', 'diamond', 'dots'];

  function poly(c, s, n, offset) {
    ctx.beginPath();
    for (var i = 0; i <= n; i++) {
      var a = offset + (i / n) * TAU;
      ctx[i ? 'lineTo' : 'moveTo'](Math.cos(a) * s, Math.sin(a) * s);
    }
    ctx.stroke();
  }

  function cube(c, s) {
    var h = s * 0.8, o = s * 0.45;
    ctx.strokeRect(-h, -h + o, h * 1.5, h * 1.5);
    ctx.strokeRect(-h + o, -h, h * 1.5, h * 1.5);
    ctx.beginPath();
    var p = [[-h, -h + o, -h + o, -h], [h * 0.5, -h + o, h * 0.5 + o, -h],
             [-h, h * 0.5 + o, -h + o, h * 0.5], [h * 0.5, h * 0.5 + o, h * 0.5 + o, h * 0.5]];
    for (var i = 0; i < p.length; i++) { ctx.moveTo(p[i][0], p[i][1]); ctx.lineTo(p[i][2], p[i][3]); }
    ctx.stroke();
  }

  function round(c, s) {
    var w = s * 1.5, h = s, r = s * 0.28;
    ctx.beginPath();
    ctx.moveTo(-w + r, -h);
    ctx.arcTo(w, -h, w, h, r); ctx.arcTo(w, h, -w, h, r);
    ctx.arcTo(-w, h, -w, -h, r); ctx.arcTo(-w, -h, w, -h, r);
    ctx.closePath(); ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(-w * 0.6, -h * 0.2); ctx.lineTo(w * 0.6, -h * 0.2);
    ctx.moveTo(-w * 0.6, h * 0.3); ctx.lineTo(w * 0.2, h * 0.3);
    ctx.stroke();
  }

  function bones(c, s) {
    var pts = [[-s, s * 0.8], [-s * 0.2, s * 0.1], [s * 0.4, -s * 0.2], [s, -s * 0.9]];
    ctx.beginPath();
    for (var i = 0; i < pts.length; i++) { ctx[i ? 'lineTo' : 'moveTo'](pts[i][0], pts[i][1]); }
    ctx.stroke();
    for (var j = 0; j < pts.length; j++) {
      ctx.beginPath(); ctx.arc(pts[j][0], pts[j][1], s * 0.1, 0, TAU); ctx.stroke();
    }
  }

  function atom(c, s, t) {
    for (var i = 0; i < 3; i++) {
      ctx.save(); ctx.rotate((i * Math.PI) / 3);
      ctx.beginPath(); ctx.ellipse(0, 0, s, s * 0.38, 0, 0, TAU); ctx.stroke();
      ctx.restore();
    }
    ctx.beginPath(); ctx.arc(Math.cos(t * 2) * s, Math.sin(t * 2) * s * 0.38, s * 0.08, 0, TAU);
    ctx.fill();
  }

  function dots(c, s) {
    for (var i = 0; i < 7; i++) {
      var a = i * 2.4, r = s * (0.15 + i * 0.13);
      ctx.beginPath(); ctx.arc(Math.cos(a) * r, Math.sin(a) * r, s * 0.07, 0, TAU); ctx.fill();
    }
  }

  function graph(c, s, t) {
    var pts = [[0, -s], [s, -s * 0.2], [s * 0.6, s * 0.8], [-s * 0.7, s * 0.7], [-s, -s * 0.3]];
    ctx.beginPath();
    for (var i = 0; i < pts.length; i++) {
      ctx.moveTo(0, 0); ctx.lineTo(pts[i][0], pts[i][1]);
    }
    ctx.stroke();
    for (var j = 0; j < pts.length; j++) {
      ctx.beginPath(); ctx.arc(pts[j][0], pts[j][1], s * (0.1 + 0.03 * Math.sin(t * 3 + j)), 0, TAU); ctx.fill();
    }
  }

  function tree(c, s) {
    ctx.beginPath();
    ctx.moveTo(0, -s); ctx.lineTo(-s * 0.7, 0); ctx.moveTo(0, -s); ctx.lineTo(s * 0.7, 0);
    ctx.moveTo(-s * 0.7, 0); ctx.lineTo(-s, s); ctx.moveTo(-s * 0.7, 0); ctx.lineTo(-s * 0.4, s);
    ctx.moveTo(s * 0.7, 0); ctx.lineTo(s * 0.5, s); ctx.stroke();
    var n = [[0, -s], [-s * 0.7, 0], [s * 0.7, 0], [-s, s], [-s * 0.4, s], [s * 0.5, s]];
    for (var i = 0; i < n.length; i++) {
      ctx.beginPath(); ctx.arc(n[i][0], n[i][1], s * 0.09, 0, TAU); ctx.fill();
    }
  }

  function makeShape(kind, index) {
    // Most shapes sit in the side margins; a few drift in the middle, very faint.
    var edge = Math.random() < 0.75;
    var x = edge ? (Math.random() < 0.5 ? Math.random() * 0.14 : 0.86 + Math.random() * 0.14) : Math.random();
    return {
      kind: kind === 'mix' ? MIX[index % MIX.length] : kind,
      x: x,
      y: Math.random() * 2.2,
      depth: 0.15 + Math.random() * 0.6,
      size: 22 + Math.random() * 46,
      spin: (Math.random() - 0.5) * 0.4,
      angle: Math.random() * TAU,
      color: index % 3,
      alpha: 0,
      goal: edge ? 0.34 : 0.12,
      phase: Math.random() * TAU,
    };
  }

  function retheme(name) {
    themeName = name;
    var theme = THEMES[name] || THEMES.default;
    target = theme.colors.map(rgb);
    for (var i = 0; i < shapes.length; i++) { shapes[i].goal = 0; }
    var count = width < 900 ? 8 : 22;
    for (var j = 0; j < count; j++) { shapes.push(makeShape(theme.shape, j)); }
  }

  // Frame ------------------------------------------------------------------------------------

  function mix(a, b, k) {
    for (var i = 0; i < 3; i++) { a[i] += (b[i] - a[i]) * k; }
  }

  function drawGrid(t, isDark) {
    var horizon = height * 0.58, lines = 14;
    ctx.lineWidth = 1;
    ctx.strokeStyle = css(colors[0], isDark ? 0.16 : 0.12);
    var shift = ((scrollY * 0.0016 + t * 0.05) % 1);
    for (var i = 0; i < lines; i++) {
      var k = Math.pow((i + shift) / lines, 2.2);
      var y = horizon + (height - horizon) * k;
      ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
    }
    for (var j = -12; j <= 12; j++) {
      ctx.beginPath();
      ctx.moveTo(width / 2 + j * 14, horizon);
      ctx.lineTo(width / 2 + j * width * 0.12, height);
      ctx.stroke();
    }
  }

  // The background is drawn 30 times a second, not 60: three screen-sized gradients per frame
  // compete with the page for the graphics card, and when the card falls behind while the page is
  // being scrolled fast, the page itself (bars, text) is what flashes or goes missing.
  var FRAME_MS = 32;
  var lastDraw = 0;
  // What the shapes follow is not the scroll position itself but a smoothed copy of it, so wheel
  // steps (which jump by a hundred pixels at once) become a glide. While that copy is still
  // catching up the background is drawn at the full display rate; at rest it drops to 30 a second.
  var shownY = null;
  // The animation's own time: it advances only when a frame is drawn, so a pause (an open picture,
  // a hidden tab) leaves the shapes where they were instead of letting them jump on resuming.
  var clock = 0;
  // How fast time runs: it eases down to 0 while a picture is open and back to 1 after, so the
  // shapes slow to a stop and pick up again gradually.
  var speed = 1;

  function frame(now) {
    var paused = document.documentElement.classList.contains('katsa-lightbox');
    // Once it has eased to a stop behind an open picture nothing needs drawing.
    if (paused && speed < 0.003) { lastDraw = now; speed = 0; requestAnimationFrame(frame); return; }
    var moving = shownY !== null && Math.abs(window.pageYOffset - shownY) > 0.4;
    if (now - lastDraw < (moving ? 0 : FRAME_MS) && !still) { requestAnimationFrame(frame); return; }
    var dt = Math.min((now - lastDraw) / 1000, 0.1);
    lastDraw = now;
    speed += ((paused ? 0 : 1) - speed) * (1 - Math.exp(-dt * 3));
    clock += dt * speed;
    var t = clock;
    if (!canvas.isConnected || !sheet.isConnected || !root.classList.contains('katsa-live')) { ensure(); }
    paintPage();
    // The browser puts a reloaded page back where it was after this script has started, and that
    // does not always raise a scroll event, so the position is read on every frame.
    if (shownY === null || still) { shownY = window.pageYOffset; }
    else { shownY += (window.pageYOffset - shownY) * (1 - Math.exp(-dt * 12)); }
    scrollY = shownY;
    var isDark = dark();
    pointer.sx += (pointer.x - pointer.sx) * 0.05;
    pointer.sy += (pointer.y - pointer.sy) * 0.05;
    for (var c = 0; c < 3; c++) { mix(colors[c], target[c], 0.04); }

    ctx.clearRect(0, 0, width, height);
    var glow = isDark ? 0.34 : 0.2;
    var orbs = [[0.12, 0.25, 0.42], [0.9, 0.2, 0.38], [0.65, 0.95, 0.4]];
    for (var i = 0; i < orbs.length; i++) {
      var o = orbs[i];
      var x = (o[0] + Math.sin(t * 0.13 + i * 2) * 0.06 - scrollY * 0.00001 * (i + 1)) * width + pointer.sx * 18 * (i + 1);
      var y = (o[1] + Math.cos(t * 0.11 + i) * 0.07) * height + pointer.sy * 14 * (i + 1);
      var r = o[2] * Math.max(width, height) * 0.62;
      var g = ctx.createRadialGradient(x, y, 0, x, y, r);
      g.addColorStop(0, css(colors[i], glow));
      g.addColorStop(1, css(colors[i], 0));
      ctx.fillStyle = g;
      ctx.fillRect(0, 0, width, height);
    }
    drawGrid(t, isDark);

    ctx.lineWidth = 1.4;
    for (var s = shapes.length - 1; s >= 0; s--) {
      var sh = shapes[s];
      sh.alpha += (sh.goal - sh.alpha) * (1 - Math.exp(-dt * 2.4));
      if (sh.goal === 0 && sh.alpha < 0.01) { shapes.splice(s, 1); continue; }
      sh.angle += sh.spin * 0.72 * dt * speed;
      var px = sh.x * width + Math.sin(t * 0.3 + sh.phase) * 14 + pointer.sx * 30 * sh.depth;
      var py = ((sh.y * height - scrollY * sh.depth * 0.5) % (height * 2.2) + height * 2.2) % (height * 2.2) - height * 0.6;
      var col = colors[sh.color];
      ctx.save();
      ctx.translate(px, py); ctx.rotate(sh.angle);
      ctx.strokeStyle = css(col, sh.alpha * (isDark ? 1 : 0.8));
      ctx.fillStyle = css(col, sh.alpha * 0.9);
      KINDS[sh.kind](col, sh.size, t + sh.phase);
      ctx.restore();
    }
    if (!still) { requestAnimationFrame(frame); }
  }

  // Setup ------------------------------------------------------------------------------------

  function resize() {
    ratio = Math.min(window.devicePixelRatio || 1, 1.5);
    width = window.innerWidth; height = window.innerHeight;
    canvas.width = width * ratio; canvas.height = height * ratio;
    canvas.style.width = width + 'px'; canvas.style.height = height + 'px';
    ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  }

  function update() {
    scrollY = window.pageYOffset;
    var name = currentTheme();
    if (name !== themeName) { retheme(name); }
  }

  // The rules the canvas needs live here, not in the stylesheet: a cached older stylesheet must not
  // leave the canvas as a block above the page.
  var STYLE = '.katsa-live body,.katsa-live .md-container,.katsa-live .md-main{background:transparent}';
  var CANVAS = 'position:fixed;top:0;left:0;z-index:-1;pointer-events:none;';

  // Instant navigation swaps the page without reloading, so the canvas, its loop and its shapes
  // stay; only the sections and the theme are read again.
  function onPage() {
    ensure();
    scrollY = window.pageYOffset;
    collectSections();
    update();
  }

  function start() {
    sheet = document.createElement('style');
    sheet.textContent = STYLE;
    document.head.appendChild(sheet);
    canvas = document.createElement('canvas');
    canvas.className = 'katsa-ambient';
    canvas.style.cssText = CANVAS;
    canvas.setAttribute('aria-hidden', 'true');
    document.body.insertBefore(canvas, document.body.firstChild);
    ctx = canvas.getContext('2d');
    colors = colors.map(function (c) { return c.slice(); });
    resize();
    collectSections();
    var first = currentTheme();
    target = (THEMES[first] || THEMES.default).colors.map(rgb);
    colors = target.map(function (c) { return c.slice(); });
    themeName = '';
    retheme(first);
    window.addEventListener('resize', resize);
    window.addEventListener('scroll', update, { passive: true });
    window.addEventListener('load', update);
    window.addEventListener('pageshow', update);
    window.addEventListener('pointermove', function (e) {
      pointer.x = e.clientX / width - 0.5; pointer.y = e.clientY / height - 0.5;
    }, { passive: true });
    document.documentElement.classList.add('katsa-live');
    K.onPage(onPage);
    requestAnimationFrame(frame);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start);
  } else {
    start();
  }
})(window.Katsa);
