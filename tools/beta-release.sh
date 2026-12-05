#!/bin/bash
# Schaltet die Beta (beta/) als neue Live-Version auf sgunihub.ch.
# Aufruf: cd ~/Projects/sg-unihub && bash tools/beta-release.sh
set -e
cd "$(dirname "$0")/.."
VER=$(grep -o 'Interactive · v[0-9.]*' beta/index.html | head -1 | sed 's/.*· //')
echo "Beta-Version: $VER"
python3 - <<'PY'
import datetime
for f, robots in [('index.html','index, follow'), ('arriving.html','index, follow, max-image-preview:large')]:
    s = open('beta/'+f, encoding='utf-8').read()
    old = '<meta name="robots" content="noindex, nofollow">'
    assert s.count(old) == 1, f+': noindex nicht gefunden'
    s = s.replace(old, '<meta name="robots" content="'+robots+'">')
    open(f, 'w', encoding='utf-8').write(s)
m = open('sitemap.xml', encoding='utf-8').read()
import re
m = re.sub(r'<lastmod>[0-9-]+</lastmod>', '<lastmod>'+datetime.date.today().isoformat()+'</lastmod>', m, count=2)
open('sitemap.xml', 'w', encoding='utf-8').write(m)
PY
cp beta/woche.json woche.json
cp beta/jsqr.js jsqr.js
cp beta/sw.js sw.js
mkdir -p lernen
sed 's#https://sgunihub.ch/beta/#https://sgunihub.ch/#g' beta/lernen/index.html > lernen/index.html
cp beta/og-lernfreunde.jpg og-lernfreunde.jpg
# alte Einladungslinks aus der Beta (sgunihub.ch/beta/lernen/#f=...) fuehren ab jetzt auf die Live-Seite
sed -i.bak "s#'\.\./' + #'/' + #g" beta/lernen/index.html && rm -f beta/lernen/index.html.bak
grep -q 'noindex' index.html arriving.html && { echo "Fehler: noindex noch drin"; exit 1; }
git add index.html arriving.html woche.json jsqr.js sw.js lernen/index.html beta/lernen/index.html og-lernfreunde.jpg sitemap.xml
git commit -q -m "$VER: neues Dashboard live (Beta uebernommen)"
echo "Fertig. Jetzt noch: git push"
