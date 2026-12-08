"""Writes site/index.html: the address of the whole site, which opens the right language.

Every language is a site of its own in its own folder (site/eng, site/rus, ...), so the root only
has to send the visitor to one of them: the language they chose before (the key the language
selector writes), else the first language of the system that the site has, else the first one in
docs/translations/languages.json. Run after `mkdocs build`.
"""

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Katsa</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="1; url=%(first)s/">
<script>
(function () {
  var sites = %(sites)s;
  var stored = null;
  try { stored = localStorage.getItem('katsa.language'); } catch (error) { /* private mode */ }
  var tags = [stored].concat(navigator.languages || [navigator.language || '']);
  var folder = '%(first)s';
  for (var i = 0; i < tags.length; i++) {
    var code = String(tags[i] || '').toLowerCase().split('-')[0];
    if (sites[code]) { folder = sites[code]; break; }
  }
  location.replace(folder + '/' + location.search + location.hash);
})();
</script>
</head>
<body>
%(links)s
</body>
</html>
"""


def main():
    with open(os.path.join(ROOT, 'docs', 'translations', 'languages.json'), encoding='utf-8') as handle:
        entries = json.load(handle)
    folders = {entry['code']: entry.get('folder', entry['code']) for entry in entries}
    links = ' | '.join('<a href="%s/">%s</a>' % (folders[e['code']], e['name']) for e in entries)
    page = PAGE % {
        'first': folders[entries[0]['code']],
        'sites': json.dumps(folders),
        'links': links,
    }
    with open(os.path.join(ROOT, 'site', 'index.html'), 'w', encoding='utf-8') as handle:
        handle.write(page)
    print('wrote site/index.html')


if __name__ == '__main__':
    main()
