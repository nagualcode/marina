# The photographs that the opening shows: the pictures of the book (the same ones of the app, art/pages, photographed from the same drawings by
# tools/photos/paginas.tscn) and the cloth with what lies on it, photographed here from the page itself; and the name of the game.
# python3 fotos.py      (needs Pillow, playwright and Chrome; only when a picture of the book or something on the cloth changes; then build.py)
import base64, glob, io, os
from PIL import Image
from playwright.sync_api import sync_playwright
os.chdir(os.path.dirname(os.path.abspath(__file__))); os.makedirs('fotos',exist_ok=True)
def keep(im,name,wide,q):
    if im.width>wide: im=im.resize((wide,round(im.height*wide/im.width)),Image.LANCZOS)
    im.save('fotos/%s.webp'%name,quality=q,method=6,alpha_quality=90); print(name,im.size,os.path.getsize('fotos/%s.webp'%name)//1024,'KB')
for f in sorted(glob.glob('../../art/pages/*.webp')): keep(Image.open(f).convert('RGB'),os.path.basename(f)[:-5],720,60)
keep(Image.open('../../assets/abertura/logo.png').convert('RGBA'),'logo',640,82)
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get('CHROME','/usr/bin/google-chrome'),args=['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    for name,w,h in (('mesa_l',1200,556),('mesa_p',556,1200)):
        q=b.new_page(viewport={'width':w,'height':h}); q.goto('file://'+os.path.abspath('../index.html')); q.wait_for_function('window.__L&&__L.on&&__G.prepare()',timeout=60000); q.wait_for_timeout(1500)
        d=q.evaluate('([w,h])=>__L.cloth([w,h]).toDataURL("image/png")',[w,h]); keep(Image.open(io.BytesIO(base64.b64decode(d.split(',')[1]))).convert('RGB'),name,round(w*1.17),55); q.close()
    b.close()
