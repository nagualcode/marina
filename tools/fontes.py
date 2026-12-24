#!/usr/bin/env python3
"""Makes assets/fonts/mplus_cjk.ttf again: only the Japanese letters that the game really uses.
Run it whenever a Japanese text brings a new letter (the tests tell):
    npm pack @fontsource/m-plus-rounded-1c && tar xf fontsource-*.tgz
    python3 tools/fontes.py package            (needs: pip install fonttools brotli)"""
import glob, json, os, re, sys, tempfile
from fontTools import subset
from fontTools.merge import Merger
from fontTools.ttLib import TTFont

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
pack = sys.argv[1]
text = open(root + '/data/i18n/translations.json', encoding='utf8').read() + ''.join(open(f, encoding='utf8').read() for f in glob.glob(root + '/scripts/**/*.gd', recursive=True))
latin = TTFont(root + '/assets/fonts/mplus_latin.ttf').getBestCmap()
chars = sorted(c for c in set(text) if ord(c) >= 0x2010 and ord(c) not in latin)


def covers(ranges, cp):
    for part in ranges.replace('U+', '').split(','):
        a, _, b = part.strip().partition('-')
        if int(a, 16) <= cp <= int(b or a, 16):
            return True
    return False


blocks = [(re.search(r'unicode-range:\s*([^;]*)', b), re.search(r'url\(\./files/([^)]*\.woff2)\)', b)) for b in re.findall(r'@font-face\s*{([^}]*)}', open(pack + '/700.css').read())]
need, lost = {}, []
for c in chars:
    for rng, url in blocks:
        if rng and url and covers(rng.group(1), ord(c)):
            need.setdefault(url.group(1), []).append(c)
            break
    else:
        lost.append(c)
if lost:
    print('no drawing for:', ''.join(lost))
tmp, parts = tempfile.mkdtemp(), []
for k, (name, letters) in enumerate(need.items()):
    f = TTFont(pack + '/files/' + name)
    f.flavor = None
    o = subset.Options()
    o.layout_features, o.notdef_outline, o.name_IDs, o.hinting = [], True, [], False
    s = subset.Subsetter(o)
    s.populate(text=''.join(letters))
    s.subset(f)
    for t in ('GSUB', 'GPOS', 'GDEF', 'DSIG', 'vhea', 'vmtx', 'VORG', 'BASE'):
        if t in f:
            del f[t]
    parts.append('%s/%d.ttf' % (tmp, k))
    f.save(parts[-1])
out = Merger().merge(parts) if len(parts) > 1 else TTFont(parts[0])
out.save(root + '/assets/fonts/mplus_cjk.ttf')
print(len(chars) - len(lost), 'letters,', os.path.getsize(root + '/assets/fonts/mplus_cjk.ttf') // 1024, 'KB')
