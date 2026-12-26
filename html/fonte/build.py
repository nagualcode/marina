# Marina — puts the modules, the letters, the band and the book of translations into one page: ../index.html
# python3 build.py      (needs Python 3 with fonttools and brotli, and npm the first time)
import base64, glob, re, io, os, sys, json
import gerar
from fontTools import subset
from fontTools.ttLib import TTFont
os.chdir(os.path.dirname(os.path.abspath(__file__)))
# the letters: M PLUS Rounded 1c, fetched once from npm into a folder that git does not see (or MPLUS=/path/to/package/)
FD=os.environ.get('MPLUS','.fontes/package/')
if not os.path.exists(FD+'700.css'):
    import subprocess, tarfile
    os.makedirs('.fontes',exist_ok=True); name=subprocess.run(['npm','pack','--silent','@fontsource/m-plus-rounded-1c@5.3.1'],cwd='.fontes',capture_output=True,text=True,check=True).stdout.split()[-1]; tarfile.open('.fontes/'+name).extractall('.fontes',filter='data')
SRC=['aparelho.js','i18n.js','core.js','r3.js','mould3.js','land3.js','items3.js','audio.js','world.js','ch2world.js','ch3world.js','ch4world.js','ch5world.js','prop3.js','ch2props3.js','city3.js','monum3.js','ch3props3.js','bahia3.js','ch4props3.js','urb3.js','ch5props3.js','people3.js','fauna3.js','ch2people3.js','ch3people3.js','ch4people3.js','ch5people3.js','trecos.js','fx3.js','amb3.js','story.js','ch2story.js','ch3story.js','ch4story.js','ch5story.js','stage.js','minis3.js','ch2minis3.js','ch3minis3.js','art3d.js','ch3sky3.js','estatuas.js','raia.js','ponte.js','cap45.js','piloto.js','ui.js','mapa.js','livro.js','pace.js','game.js']
b64=lambda b:base64.b64encode(b).decode()
# the band: tables, levels measured against the recordings of the app (volume.json, from tools/html/volume.py) and samples
BD=json.load(open('banda.json')); BD['cal']=json.load(open('volume.json')) if os.path.exists('volume.json') else {}
js='\n'.join(open(f,encoding='utf8').read() for f in SRC).replace('/*GERADO*/',gerar.texto()).replace('/*BANDA*/null',json.dumps(BD,separators=(',',':'))); shell=open('shell.html',encoding='utf8').read(); assert '</script' not in js
# two things the sources say in the plainest way and the page does without making anything new at every turn: both sides of whatever has two, and a rod from a point to another
js='// both sides of whatever has two sides\nconst PM=[-1,1];\n'+re.sub(r'\.cap\(\.\.\.(\w+),\.\.\.(\w+),',r'.pipe(\1,\2,',re.sub(r'(?<= of )\[-1,1\](?=\))','PM',js))
D={}
for f in sorted(os.listdir('lang')) if os.path.isdir('lang') else []:
    if f.endswith('.json') and f[0]!='_':
        for k,v in json.load(open('lang/'+f,encoding='utf8')).items():
            assert len(v)==3,(f,k); v[1]=re.sub(r' ([!?:;»])','\u00a0\\1',v[1]).replace('« ','«\u00a0'); D[k]=v # French keeps its thin spaces together
# what the Godot version says in chapters 4 and 5 comes with its own translations: only what the page really says
said=set()
for m in re.finditer(r'"((?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*)\'',js+shell):
    t=m.group(1) if m.group(1) is not None else m.group(2)
    try: said.add(json.loads('"'+(t if m.group(1) is not None else t.replace("\\'","'").replace('"','\\"'))+'"'))
    except ValueError: said.add(t)
GD=json.load(open('../../data/i18n/translations.json',encoding='utf8')); new=[k for k in GD if k in said and k not in D]
for k in new: v=GD[k]; v=[v['en'],v['fr'],v['ja']] if isinstance(v,dict) else list(v); v[1]=re.sub(r' ([!?:;»])','\u00a0\\1',v[1]).replace('« ','«\u00a0'); D[k]=v
print('texts of the page',len(D)-len(new),'and of the other version',len(new))
dic=json.dumps(D,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')
faces=['@font-face{font-family:"M PLUS Rounded 1c";font-weight:100 900;font-display:swap;src:url(data:font/woff2;base64,%s) format("woff2");unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+2074,U+20AC,U+2122,U+2190-2199,U+2212,U+2215,U+25A0-25FF,U+2600-26FF}'%b64(open(FD+'files/m-plus-rounded-1c-latin-800-normal.woff2','rb').read())]
# the Japanese letters that the game really uses, in one file
CJK=lambda c:0x3000<=ord(c)<=0x9fff or 0xff00<=ord(c)<=0xffef
chars=sorted(set(c for c in js+shell+dic if CJK(c)))
if chars:
    blocks=re.findall(r'@font-face\s*{([^}]*)}',open(FD+'700.css').read())
    def covers(rng,cp):
        for part in rng.split(','):
            part=part.strip().replace('U+',''); a,b=(part.split('-')+[part])[:2] if '-' in part else (part,part)
            if int(a,16)<=cp<=int(b,16): return True
        return False
    need={}
    for c in chars:
        for bl in blocks:
            m=re.search(r'unicode-range:\s*([^;]*)',bl); u=re.search(r'url\(\./files/([^)]*\.woff2)\)',bl)
            if m and u and covers(m.group(1),ord(c)): need.setdefault(u.group(1),[]).append(c); break
        else: print('no glyph for',c,hex(ord(c)))
    from fontTools.merge import Merger
    tmp=[]
    for n,(fn,cs) in enumerate(need.items()):
        f=TTFont(FD+'files/'+fn); f.flavor=None; o=subset.Options(); o.layout_features=[]; o.notdef_outline=True; o.name_IDs=[]; o.hinting=False; s=subset.Subsetter(o); s.populate(text=''.join(cs)); s.subset(f)
        for t in ('GSUB','GPOS','GDEF','DSIG','vhea','vmtx','VORG','BASE'):
            if t in f: del f[t]
        p='/tmp/cjk_%d.ttf'%n; f.save(p); tmp.append(p)
    f=Merger().merge(tmp) if len(tmp)>1 else TTFont(tmp[0]); f.flavor='woff2'; bio=io.BytesIO(); f.save(bio)
    faces.append('@font-face{font-family:"M PLUS Rounded 1c";font-weight:100 900;font-display:swap;src:url(data:font/woff2;base64,%s) format("woff2");unicode-range:U+3000-9FFF,U+FF00-FFEF}'%b64(bio.getvalue())); print('cjk',len(chars),'glyphs',len(bio.getvalue())//1024,'KB')
scores='\n'.join(open('../../tools/musica/partituras/%s.js'%f,encoding='utf8').read() for f in ('capitulos_1_e_2','capitulo_3','capitulo_4','capitulo_5')); assert '</script' not in scores
html=shell.replace('<!--PARTITURAS-->',scores).replace('<!--SONS-->',b64(open('banda.bin','rb').read())).replace('/*LOGO*/',b64(open('fotos/logo.webp','rb').read())).replace('<!--FOTOS-->',''.join('<img id="foto_%s" src="data:image/webp;base64,%s" alt="">'%(os.path.basename(f)[:-5],b64(open(f,'rb').read())) for f in sorted(glob.glob('fotos/*.webp')) if 'logo' not in f)).replace('/*FONTS*/','\n'.join(faces)).replace('<!--DICT-->',dic).replace('<!--SCRIPTS-->','<script>\n"use strict";\n{\n'+js+'\n}\n</script>')
open('../index.html','w',encoding='utf8').write(html); print('bytes',len(html.encode('utf8')),'texts',len(D))
