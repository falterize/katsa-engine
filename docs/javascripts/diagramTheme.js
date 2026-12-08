// Diagrams are embedded as <picture> with a dark and a light PNG, which follows the system theme.
// The site has its own light/dark switch, so this keeps the diagram in step with the switch: it
// drops the <source> and points the <img> at the file of the scheme that is active.
(function () {
  function apply() {
    var dark = document.body.getAttribute('data-md-color-scheme') === 'slate';
    var images = document.querySelectorAll('picture > img');
    for (var i = 0; i < images.length; i++) {
      var img = images[i];
      var from = dark ? '-light.png' : '-dark.png';
      var to = dark ? '-dark.png' : '-light.png';
      var src = img.getAttribute('src');
      if (src && src.indexOf(from) !== -1) {
        img.setAttribute('src', src.replace(from, to));
      }
      var sources = img.parentNode.querySelectorAll('source');
      for (var j = 0; j < sources.length; j++) {
        sources[j].parentNode.removeChild(sources[j]);
      }
    }
  }

  // Instant navigation (Material's document$) loads a new page without a reload.
  if (window.document$) {
    window.document$.subscribe(apply);
  }

  document.addEventListener('DOMContentLoaded', function () {
    apply();
    new MutationObserver(apply).observe(document.body, {
      attributes: true,
      attributeFilter: ['data-md-color-scheme'],
    });
  });
})();
