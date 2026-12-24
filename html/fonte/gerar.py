"""What the page takes from the Godot version: the stories of chapters 4 and 5, who stands where, what can be touched, the
hints, the challenges, the little things and the pages of the book. Everything is read from where it is written there, so
that a line changed in one version changes in the other too. gerar.texto() gives the JavaScript that goes into ponte.js."""
import json
import os
import re
import sys
from gd2js import Script

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.normpath(os.path.join(HERE, '..', '..'))
S = os.path.join(R, 'scripts')
FOUR = ['barra', 'mercado', 'pelourinho', 'porto', 'raia', 'dunas', 'aeroporto']
FIVE = ['casa', 'quarto', 'rua', 'farmacia', 'praca', 'escola']
GAMES = ['cocos', 'frutas', 'capoeira', 'tambores', 'movel5', 'jam', 'ervas', 'blocos']
THINGS = ['sinal', 'fitas3', 'fitas1', 'torto', 'reto', 'rede', 'estrela', 'corrente', 'agua_viva', 'tronco', 'castelo5', 'tombado5', 'bolo5a', 'bolo5b', 'bateria5', 'volto5', 'carro5a', 'carro5b', 'carro5c', 'van5', 'taxi5', 'onibus5'] + ['item_br_' + k for k in ('urso', 'bola', 'livro', 'boneca', 'dino', 'meia', 'carro', 'pandeiro')]
J = lambda v: json.dumps(v, ensure_ascii=False, separators=(',', ':'))


def lines(s):
    s = s.replace('XF=(w,h)=>w/h*.5/.62', 'XF=(w,h)=>Math.max(1.21,w/h*.5/.62)')       # a tall page is as wide as they were composed for
    """without the comments at the left margin and the empty lines"""
    return '\n'.join(q for q in s.split('\n') if q.strip() and not q.strip().startswith('//'))


def arms(script, func, keep):
    """in the first "match" of a function, only some of its answers stay"""
    ps, body = script.c['funcs'][func]
    m = next(q for q in body if q[0] == 'match')
    script.c['funcs'][func] = (ps, [('match', m[1], m[2], [(p, b) for p, b in m[3] if any(q[0] == 'str' and q[1] in keep for q in p)])])


def texto():
    out = []
    P = Script(S + '/data/ch1_places.gd', [])
    pl, sub, maps = P.value('PLACES'), P.value('SUBTITLES'), P.value('CHAPTER_MAPS')
    places = {k: {q: pl[k][q] for q in ('name', 'entries', 'exits', 'spots')} for k in FOUR + FIVE}
    out.append('const LUGAR=%s,SUBTITLES=%s,MAPAS=%s;' % (J(places), J({k: sub[k] for k in FOUR + FIVE}), J(maps)))
    V = Script(S + '/characters/vinyl_character.gd', [])
    looks, cols = V.value('LOOKS'), V.value('SPEAKER_COLORS')
    out.append('const GENTE=%s;' % J({k: [looks[k]['name'], cols.get(k, '#7a4a54')] for k in looks}))
    B = Script(S + '/ui/title_screen.gd', [])
    out.append('const CAPITULOS=%s;' % J(B.value('CHAPTERS')))
    G = Script(S + '/core/game_state.gd')
    items = G.value('ITEMS')
    order = [k for k in G.value('ITEM_ORDER')]
    of45 = [k for k in order if k in items and order.index(k) >= order.index('cartela')]
    out.append('const COISAS=%s;' % J({k: [items[k]['name'], items[k]['desc']] for k in of45}))
    G.name = 'Estado'
    G.vars = {'flags', 'place', 'chapter'}
    out.append(G.js(only=['ch4_stamps', '_get_hint_ch4', '_get_hint_ch5', 'get_music_for_place'], base='EstadoBase', vars_=False))
    out.append('const CONHECIDOS=%s;' % J(Script(S + '/world/world_scene.gd', []).value('KNOWN')))
    M = Script(S + '/data/moods.gd')
    M.c['consts'] = {}
    ps, b = M.c['funcs']['of']
    M.c['funcs']['of'] = (ps, b[1:])                          # the lines of chapter 1 have their moods written in the page
    M.name = 'Moods'
    out.append(M.js(vars_=False))
    out.append(Script(S + '/story/ch4_story.gd').js())
    out.append(Script(S + '/story/ch5_story.gd').js())
    C = Script(S + '/world/place_cast.gd', ['populate', '_whispers'])
    arms(C, 'populate', FOUR + FIVE)
    C.name = 'ElencoGodot'
    C.vars = {'crabs'}
    out.append(C.js(only=['populate', '_whispers'], base='Elenco', vars_=False))
    O = Script(S + '/ui/minigame_overlay.gd', [])
    g, v = O.value('GAMES'), O.value('VOICES')
    out.append('const JOGOS=%s,VOZES=%s,GROOVE=%s,EIGHTH=%s;' % (J({k: g[k] for k in GAMES}), J({k: v[k] for k in GAMES}), J(O.value('GROOVE')), O.value('EIGHTH')))
    # the little things: the same lines that draw them for the other version
    sys.path.insert(0, os.path.join(R, 'tools', 'art_baker'))
    src = open(os.path.join(R, 'tools', 'art_baker', 'toys.py'), encoding='utf8').read()
    box = {}
    exec(src[src.index('TOYS = {'):src.index('FIVE = [')], box)
    out.append('const TRECO={%s};' % ',\n'.join('%s:(p,t,G)=>{ %s }' % (k, box['TOYS'][k].replace('w.', '')) for k in THINGS))
    # the sets of the challenges, without the ones of the other chapters
    s = open(os.path.join(R, 'tools', 'art_baker', 'sets.js'), encoding='utf8').read()
    head, tail = s[:s.index('  // ---------- the trunk of')], s[s.index('  // ====================== chapter 4'):]
    out.append('const CENAS5=%s;' % lines(head + tail).strip())
    # the pages of the story and of the book
    a = open(os.path.join(R, 'tools', 'art_baker', 'cards.js'), encoding='utf8').read()
    i, j = a.index('    // up the wooden stairs to the attic'), a.index('    // chapter 4. The letter')
    a = re.sub(r'(for\(let k=0;k<12;k\+\+\) )?c\.arc\(\w,0,1\); ?', '', a[:i] + a[j:])       # a real canvas wants the angles too
    out.append('const CARDS4=%s;' % lines(a).strip())
    out.append('const CARDS5=%s;' % lines(open(os.path.join(R, 'tools', 'art_baker', 'cards5.js'), encoding='utf8').read()).strip())
    return '\n'.join(out)


if __name__ == '__main__':
    t = texto()
    open('/tmp/gerado.js', 'w', encoding='utf8').write(t)
    print(len(t))
