"""Opens the studio (the HTML game in a headless browser) and hands over what it draws as numpy arrays."""
import base64, json, os, time
import numpy as np
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'out')
CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')


def un(b, t=np.float32):
    return np.frombuffer(base64.b64decode(b), t).copy()


class Studio:
    def __init__(self, page_html, w=600, h=900):
        self.pw = sync_playwright().start()
        self.b = self.pw.chromium.launch(executable_path=CHROME, args=[
            '--no-sandbox', '--autoplay-policy=no-user-gesture-required', '--disable-background-networking',
            '--disable-component-update', '--disable-sync', '--no-first-run'])
        ctx = self.b.new_context(viewport={'width': w, 'height': h}, device_scale_factor=1, locale='pt-BR')
        ctx.add_init_script("window.__noq=1; window.__speed=1e-9; window.sl=ms=>new Promise(r=>setTimeout(r,ms));"
                            "try{ localStorage.setItem('marina.lang','pt'); }catch(e){}")
        self.pg = ctx.new_page()
        self.errs = []
        self.pg.on('pageerror', lambda e: self.errs.append(str(e)))
        self.pg.goto('file://' + page_html)
        self.pg.wait_for_function('window.__G&&window.__G.G&&window.__G.G.S')
        self.pg.add_script_tag(path=os.path.join(HERE, 'studio.js'))
        self.pg.evaluate('window.__norender=1')
        raw = self.pg.evaluate('BK.shapes()')
        self.shapes = []
        for s in raw:
            self.shapes.append(dict(key=s['key'], kind=s['kind'], low=s['low'], P=un(s['P']).reshape(-1, 4),
                                    N=un(s['N']).reshape(-1, 3), I=un(s['I'], np.uint32)))
        self.id = {s['key']: i for i, s in enumerate(self.shapes)}

    def js(self, code, arg=None):
        r = self.pg.evaluate(code, arg) if arg is not None else self.pg.evaluate(code)
        return r

    def tape(self, r):
        """Unpacks what the recorder wrote: solids (n,26), sprites (m,13), words."""
        r = dict(r)
        r['p'] = un(r['p']).reshape(-1, 26)
        r['s'] = un(r['s']).reshape(-1, 13)
        return r

    def state(self, ch, F=None, inv=None):
        self.pg.evaluate('a=>BK.state(a[0],a[1],a[2])', [ch, F or {}, inv or {}])

    def go(self, key, entry='mapa'):
        self.pg.evaluate('a=>{ BK.go(a[0],a[1]); }', [key, entry])

    def close(self):
        self.b.close()
        self.pw.stop()


class Pack:
    """One file of numbers and one of names: what the Godot side reads."""

    def __init__(self):
        self.parts, self.at = [], 0

    def add(self, a):
        a = np.ascontiguousarray(a)
        kind = {'float32': 'f', 'uint32': 'i', 'int32': 'i', 'uint8': 'b', 'float16': 'h'}[a.dtype.name]
        b = a.tobytes()
        r = {'at': self.at, 'n': int(a.size), 'k': kind}
        pad = (-len(b)) % 4
        self.parts.append(b + b'\0' * pad)
        self.at += len(b) + pad
        return r

    def save(self, name, info):
        os.makedirs(OUT, exist_ok=True)
        with open(os.path.join(OUT, name + '.bin'), 'wb') as f:
            f.write(b''.join(self.parts))
        with open(os.path.join(OUT, name + '.json'), 'w', encoding='utf8') as f:
            json.dump(info, f, ensure_ascii=False, separators=(',', ':'))
        return self.at
