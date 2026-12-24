"""Turns a script of the Godot version into JavaScript, so that a story is written only once.

    python3 gd2js.py ../../scripts/story/ch4_story.gd            the whole class, on the screen
    from gd2js import Script; Script(path).value('GAMES')         a constant as plain data

It knows the part of GDScript that the stories speak: classes with variables, constants and functions, if / elif / else,
match, for, while, await, one-line lambdas, dictionaries, vectors and formatted text. Whatever it does not know stops it
with the number of the line, so nothing is lost in silence. What it writes leans on a few helpers of ponte.js: _c (methods
of lists, dictionaries and texts), _in, _it, _fmt, _add, _mul, V3, V2."""
import json
import re
import sys

KEY = {'if', 'elif', 'else', 'for', 'while', 'match', 'return', 'pass', 'break', 'continue', 'var', 'const', 'func', 'static', 'await', 'and', 'or', 'not', 'in', 'is', 'as', 'true', 'false', 'null', 'self', 'signal', 'class_name', 'extends', 'class', 'enum'}
OPS = ['**=', '<<=', '>>=', '...', '->', ':=', '==', '!=', '<=', '>=', '+=', '-=', '*=', '/=', '%=', '&&', '||', '**', '<<', '>>', '+', '-', '*', '/', '%', '=', '<', '>', '(', ')', '[', ']', '{', '}', ',', ':', '.', '&', '|', '^', '~', '!', '$', '@', ';']


class Tok:
    __slots__ = ('k', 'v', 'line')

    def __init__(s, k, v, line):
        s.k, s.v, s.line = k, v, line

    def __repr__(s):
        return '%s:%r@%d' % (s.k, s.v, s.line)


def tokens(src):
    out, i, n, line, depth, ind, fresh = [], 0, len(src), 1, 0, [0], True
    while i < n:
        if fresh and depth == 0:
            j, w = i, 0
            while j < n and src[j] in ' \t':
                w += 4 if src[j] == '\t' else 1
                j += 1
            if j < n and src[j] in '\n#':                    # an empty line, or only a comment
                while j < n and src[j] != '\n':
                    j += 1
                i, line = j + 1, line + 1
                continue
            i, fresh = j, False
            if w > ind[-1]:
                ind.append(w)
                out.append(Tok('indent', '', line))
            while w < ind[-1]:
                ind.pop()
                out.append(Tok('dedent', '', line))
            continue
        c = src[i]
        if c in ' \t':
            i += 1
        elif c == '#':
            while i < n and src[i] != '\n':
                i += 1
        elif c == '\\' and src[i + 1] == '\n':
            i, line = i + 2, line + 1
        elif c == '\n':
            if depth == 0 and out and out[-1].k not in ('nl', 'indent'):
                out.append(Tok('nl', '', line))
                fresh = True
            i, line = i + 1, line + 1
            if depth == 0:
                fresh = True
        elif c in '"\'' or c in '&^' and src[i + 1] == '"':
            if c in '&^':
                i += 1
                c = src[i]
            j, s = i + 1, ''
            while src[j] != c:
                if src[j] == '\\':
                    s += {'n': '\n', 't': '\t'}.get(src[j + 1], src[j + 1])
                    j += 2
                else:
                    s += src[j]
                    j += 1
            out.append(Tok('str', s, line))
            i = j + 1
        elif c.isdigit() or c == '.' and src[i + 1].isdigit():
            m = re.match(r'0x[0-9a-fA-F]+|\d*\.?\d*(?:e[+-]?\d+)?', src[i:])
            out.append(Tok('num', m.group(0), line))
            i += len(m.group(0))
        elif c.isalpha() or c == '_':
            m = re.match(r'\w+', src[i:])
            w = m.group(0)
            out.append(Tok('key' if w in KEY else 'id', w, line))
            i += len(w)
        else:
            for o in OPS:
                if src.startswith(o, i):
                    break
            else:
                raise SyntaxError('line %d: %r' % (line, c))
            depth += (o in '([{') - (o in ')]}')
            out.append(Tok('op', o, line))
            i += len(o)
    if out and out[-1].k != 'nl':
        out.append(Tok('nl', '', line))
    out += [Tok('dedent', '', line)] * (len(ind) - 1) + [Tok('end', '', line)]
    return out


# ---------- expressions ----------
BIN = {'or': 2, '||': 2, 'and': 3, '&&': 3, 'in': 5, '==': 6, '!=': 6, '<': 6, '>': 6, '<=': 6, '>=': 6, '|': 7, '^': 8, '&': 9, '<<': 10, '>>': 10, '+': 11, '-': 11, '*': 12, '/': 12, '%': 12, '**': 14, 'is': 15}


class Parser:
    def __init__(s, toks):
        s.t, s.i = toks, 0

    def at(s, v, k=None):
        q = s.t[s.i]
        return q.v == v and q.k in ((k,) if k else ('op', 'key'))

    def take(s, v=None, k=None):
        q = s.t[s.i]
        if v is not None and not (q.v == v and q.k != 'str') or k and q.k != k:
            raise SyntaxError('line %d: expected %s, found %r' % (q.line, v or k, q))
        s.i += 1
        return q

    def maybe(s, v):
        if s.at(v):
            s.i += 1
            return True
        return False

    def expr(s):
        e = s.tern()
        while s.at('as'):
            s.take()
            s.type()
        return e

    def tern(s):
        e = s.binary(2)
        if s.at('if'):
            s.take()
            c = s.binary(2)
            s.take('else')
            return ('tern', c, e, s.tern())
        return e

    def binary(s, least):
        if s.at('not') or s.at('!'):
            s.take()
            e = ('not', s.binary(5))                         # tighter than "and", looser than a comparison
        else:
            e = s.unary()
        while True:
            q = s.t[s.i]
            op = q.v if q.k in ('op', 'key') else None
            if op == 'not' and s.t[s.i + 1].v == 'in' and 5 >= least:
                s.i += 2
                e = ('not', ('bin', 'in', e, s.binary(6)))
                continue
            p = BIN.get(op)
            if p is None or p < least:
                return e
            s.take()
            if op == 'is':
                neg = s.maybe('not')
                e = ('is', e, s.type())
                e = ('not', e) if neg else e
            else:
                e = ('bin', {'&&': 'and', '||': 'or'}.get(op, op), e, s.binary(p + 1))

    def unary(s):
        if s.at('-') or s.at('+') or s.at('~'):
            o = s.take().v
            return ('un', o, s.binary(13))
        if s.at('await'):
            s.take()
            return ('await', s.unary())
        return s.post(s.atom())

    def post(s, e):
        while True:
            if s.at('.'):
                s.take()
                e = ('dot', e, s.t[s.i].v)
                s.i += 1
            elif s.at('('):
                e = ('call', e, s.args(')'))
            elif s.at('['):
                s.take()
                k = s.expr()
                s.take(']')
                e = ('idx', e, k)
            else:
                return e

    def args(s, end):
        s.i += 1
        out = []
        while not s.at(end):
            out.append(s.expr())
            if not s.maybe(','):
                break
        s.take(end)
        return out

    def atom(s):
        q = s.t[s.i]
        if q.k == 'str':
            s.i += 1
            return ('str', q.v)
        if q.k == 'num':
            s.i += 1
            return ('num', q.v)
        if q.k == 'id':
            s.i += 1
            return ('id', q.v)
        if q.v in ('true', 'false', 'null', 'self'):
            s.i += 1
            return ('lit', q.v)
        if q.v == '(':
            s.i += 1
            e = s.expr()
            s.take(')')
            return ('par', e)
        if q.v == '[':
            return ('list', s.args(']'))
        if q.v == '{':
            s.i += 1
            out = []
            while not s.at('}'):
                k = s.expr()
                if s.maybe('='):
                    k = ('str', k[1])
                else:
                    s.take(':')
                out.append((k, s.expr()))
                if not s.maybe(','):
                    break
            s.take('}')
            return ('dict', out)
        if q.v == 'func':
            s.i += 1
            if s.t[s.i].k == 'id':
                s.i += 1
            ps = s.params()
            if s.maybe('->'):
                s.type()
            s.take(':')
            if s.t[s.i].k == 'nl':
                raise SyntaxError('line %d: a lambda of several lines' % q.line)
            st = s.simple()
            return ('lam', ps, st)
        raise SyntaxError('line %d: %r' % (q.line, q))

    def type(s):
        w = s.take().v
        while s.maybe('.'):
            w += '.' + s.take().v
        if s.maybe('['):
            s.type()
            while s.maybe(','):
                s.type()
            s.take(']')
        return w

    def params(s):
        s.take('(')
        out = []
        while not s.at(')'):
            name, d, ty = s.take(k='id').v, None, None
            if s.maybe(':'):
                if not s.at('='):
                    ty = s.type()
            elif s.maybe(':='):
                d = s.expr()
            if s.maybe('='):
                d = s.expr()
            out.append((name, d, ty))
            if not s.maybe(','):
                break
        s.take(')')
        return out

    # ---------- statements ----------
    def simple(s):
        q = s.t[s.i]
        if q.k == 'key':
            if q.v in ('pass', 'break', 'continue'):
                s.i += 1
                return (q.v, q.line)
            if q.v == 'return':
                s.i += 1
                return ('return', q.line, None if s.t[s.i].k in ('nl', 'end') or s.at(')') or s.at(',') else s.expr())
            if q.v in ('var', 'const'):
                return s.var()
        e = s.expr()
        for o in ('=', '+=', '-=', '*=', '/=', '%=', ':='):
            if s.at(o):
                s.take()
                return ('set', q.line, o, e, s.expr())
        return ('do', q.line, e)

    def var(s):
        q = s.take()
        name, ty, v = s.take(k='id').v, None, None
        if s.maybe(':='):
            v = s.expr()
        elif s.maybe(':'):
            ty = s.type()
        if s.maybe('='):
            v = s.expr()
        return ('var', q.line, name, ty, v, q.v)

    def block(s):
        s.take(':')
        if s.t[s.i].k != 'nl':                               # on the same line
            st = s.simple()
            s.take(k='nl')
            return [st]
        s.take(k='nl')
        s.take(k='indent')
        out = []
        while s.t[s.i].k != 'dedent':
            out.append(s.stmt())
        s.take(k='dedent')
        return out

    def stmt(s):
        q = s.t[s.i]
        if q.k == 'key':
            if q.v == 'if':
                s.i += 1
                arms, other = [(s.expr(), s.block())], None
                while s.at('elif'):
                    s.i += 1
                    c = s.expr()
                    arms.append((c, s.block()))
                if s.at('else'):
                    s.i += 1
                    other = s.block()
                return ('if', q.line, arms, other)
            if q.v == 'while':
                s.i += 1
                c = s.expr()
                return ('while', q.line, c, s.block())
            if q.v == 'for':
                s.i += 1
                name = s.take(k='id').v
                if s.maybe(':'):
                    s.type()
                s.take('in')
                c = s.expr()
                return ('for', q.line, name, c, s.block())
            if q.v == 'match':
                s.i += 1
                c = s.expr()
                s.take(':')
                s.take(k='nl')
                s.take(k='indent')
                arms = []
                while s.t[s.i].k != 'dedent':
                    ps = [s.expr()]
                    while s.maybe(','):
                        ps.append(s.expr())
                    arms.append((ps, s.block()))
                s.take(k='dedent')
                return ('match', q.line, c, arms)
        st = s.simple()
        s.take(k='nl')
        return st

    def file(s):
        out = dict(name=None, consts={}, vars=[], funcs={}, statics=set(), signals=[])
        while s.t[s.i].k != 'end':
            q = s.t[s.i]
            if q.v == 'class_name':
                s.i += 1
                out['name'] = s.take(k='id').v
                s.take(k='nl')
            elif q.v == 'extends':
                s.i += 1
                s.type()
                s.take(k='nl')
            elif q.v == 'signal':
                s.i += 1
                out['signals'].append(s.take(k='id').v)
                if s.at('('):
                    s.params()
                s.take(k='nl')
            elif q.v == 'const':
                v = s.var()
                out['consts'][v[2]] = v
                s.take(k='nl')
            elif q.v == 'var':
                v = s.var()
                if s.at(':'):                                # a setter: what it does is for whoever uses it to say
                    s.block()
                else:
                    s.take(k='nl')
                out['vars'].append(v)
            elif q.v == 'class':                             # a class inside the class: not needed here
                s.i += 2
                s.take(':')
                s.take(k='nl')
                s.take(k='indent')
                d = 1
                while d:
                    d += {'indent': 1, 'dedent': -1}.get(s.t[s.i].k, 0)
                    s.i += 1
            elif q.v == 'static' and s.t[s.i + 1].v == 'var':
                s.i += 1
                out['vars'].append(s.var())
                s.take(k='nl')
            elif q.v in ('func', 'static'):
                st = s.maybe('static')
                s.take('func')
                name = s.take(k='id').v
                ps = s.params()
                if s.maybe('->'):
                    s.type()
                out['funcs'][name] = (ps, s.block())
                if st:
                    out['statics'].add(name)
            else:
                raise SyntaxError('line %d: %r' % (q.line, q))
        return out


# ---------- JavaScript ----------
VEC = {'Vector3': 'V3', 'Vector2': 'V2', 'Vector4': 'V4'}
NAMES = {'is_instance_valid': '_ok', 'str': 'String', 'int': 'Math.trunc', 'bool': '!!', 'float': 'Number', 'maxi': 'Math.max', 'mini': 'Math.min', 'maxf': 'Math.max', 'minf': 'Math.min', 'absf': 'Math.abs', 'absi': 'Math.abs', 'clampi': '_clamp', 'clampf': '_clamp', 'atan2': 'Math.atan2', 'sin': 'Math.sin', 'cos': 'Math.cos',
         'sqrt': 'Math.sqrt', 'floori': 'Math.floor', 'roundf': 'Math.round', 'roundi': 'Math.round', 'PI': 'Math.PI', 'TAU': 'TAU', 'INF': 'Infinity', 'fmod': '_fmod', 'fposmod': '_fposmod', 'range': '_range', 'pow': 'Math.pow', 'signi': 'Math.sign', 'signf': 'Math.sign', 'exp': 'Math.exp', 'lerpf': '_lerp'}
SAFE = re.compile(r'^[A-Za-z_]\w*$')
WORDS_JS = {'new', 'this', 'delete', 'typeof', 'void', 'with', 'default', 'case', 'switch', 'function', 'export', 'import', 'super', 'let', 'try', 'catch', 'throw', 'yield', 'enum'}


def js_str(v):
    return json.dumps(v, ensure_ascii=False)


def only_these(src, names):
    """the source without the other functions, which may speak a GDScript that this one does not understand (line numbers stay)"""
    out, keep = [], True
    for q in src.split('\n'):
        if q[:1] not in ('\t', ' ', '#', ''):
            m = re.match(r'(?:static )?func (\w+)', q)
            keep = not m or m.group(1) in names
        out.append(q if keep or not q.strip() else '')
    return '\n'.join(out)


class Script:
    def __init__(s, path, only=None):
        s.path = path
        src = open(path, encoding='utf8').read()
        s.names = {m.group(2): bool(m.group(1)) for m in re.finditer(r'^(static )?func (\w+)', src, re.M)}
        s.c = Parser(tokens(only_these(src, only) if only is not None else src)).file()
        s.name = s.c['name']
        s.vars = {v[2] for v in s.c['vars']}

    # ----- a constant as data -----
    def value(s, name):
        return s.data(s.c['consts'][name][4])

    def data(s, e):
        k = e[0]
        if k == 'str':
            return e[1]
        if k == 'num':
            v = float(int(e[1], 16) if e[1].startswith('0x') else e[1])
            return int(v) if v == int(v) else v
        if k == 'lit':
            return {'true': True, 'false': False, 'null': None}[e[1]]
        if k == 'list':
            return [s.data(q) for q in e[1]]
        if k == 'dict':
            return {(q if isinstance(q, str) else str(q)): s.data(b) for q, b in ((s.data(a), b) for a, b in e[1])}
        if k == 'par':
            return s.data(e[1])
        if k == 'un':
            return -s.data(e[2]) if e[1] == '-' else s.data(e[2])
        if k == 'id' and e[1] in s.c['consts']:
            return s.value(e[1])
        if k == 'id' and e[1] in ('PI', 'TAU'):
            return 3.141592653589793 * (2 if e[1] == 'TAU' else 1)
        if k == 'call' and e[1][0] == 'id' and e[1][1] in ('Vector2', 'Vector3', 'Vector4', 'Rect2'):
            return [s.data(q) for q in e[2]]
        if k == 'call' and e[1][0] == 'id' and e[1][1] == 'Color':
            return s.data(e[2][0])
        if k == 'bin':
            a, b = s.data(e[2]), s.data(e[3])
            return {'*': lambda: a * b, '/': lambda: a / b, '+': lambda: a + b, '-': lambda: a - b}[e[1]]()
        raise SyntaxError('%s: not plain data: %r' % (s.path, e))

    # ----- the class -----
    def js(s, skip=(), only=None, base=None, vars_=True):
        c, out = s.c, []
        for n, v in c['consts'].items():
            if n not in skip and (only is None or n in only):
                out.append('const %s=%s;' % (n, s.ex(v[4], set())))
        out.append('class %s%s{' % (s.name, ' extends ' + base if base else ''))
        if vars_:
            out.append('constructor(){ %s%s }' % ('super(); ' if base else '', ' '.join('this.%s=%s;' % (v[2], s.ex(v[4], set()) if v[4] else s.blank(v[3])) for v in c['vars'])))
        for n, (ps, body) in c['funcs'].items():
            if n in skip or only is not None and n not in only:
                continue
            loc = {p[0] for p in ps}
            b = s.body(body, loc)
            out.append('%s%s%s(%s){%s}' % ('static ' if n in c['statics'] else '', 'async ' if re.search(r'\bawait\b', re.sub(r'"(?:[^"\\]|\\.)*"', '', b)) else '', n, ', '.join(p[0] + ('=' + s.ex(p[1], loc) if p[1] else '') for p in ps), b))
        out.append('}')
        ks = [n for n in c['consts'] if n not in skip and (only is None or n in only)]
        if ks:
            out.append('Object.assign(%s,{%s});' % (s.name, ','.join(ks)))
        return 'const %s=(()=>{\n%s\nreturn %s; })();\n' % (s.name, '\n'.join(out), s.name)

    @staticmethod
    def blank(ty):
        return {'int': '0', 'float': '0', 'bool': 'false', 'String': '""', 'Dictionary': '{}', 'Array': '[]'}.get(ty, 'null')

    def body(s, b, loc):
        loc = set(loc)
        return ' '.join(s.st(q, loc) for q in b)

    def st(s, q, loc):
        k = q[0]
        if k == 'pass':
            return ''
        if k in ('break', 'continue'):
            return k + ';'
        if k == 'return':
            return 'return%s;' % (' ' + s.ex(q[2], loc) if q[2] else '')
        if k == 'var':
            v = s.ex(q[4], loc) if q[4] else s.blank(q[3])
            loc.add(q[2])
            return 'let %s=%s;' % (q[2], v)
        if k == 'set':
            a, v = s.ex(q[3], loc), s.ex(q[4], loc)
            if q[2] == '+=' and s.vec(q[4]):
                return '%s=_add(%s,%s);' % (a, a, v)
            return '%s%s%s;' % (a, q[2].replace(':=', '='), v)
        if k == 'do':
            return s.ex(q[2], loc) + ';'
        if k == 'if':
            out = 'else '.join('if(%s){%s} ' % (s.ex(c, loc), s.body(b, loc)) for c, b in q[2])
            return out + ('else{%s}' % s.body(q[3], loc) if q[3] is not None else '')
        if k == 'while':
            return 'while(%s){%s}' % (s.ex(q[2], loc), s.body(q[3], loc))
        if k == 'for':
            it = s.ex(q[3], loc)
            return 'for(let %s of _it(%s)){%s}' % (q[2], it, s.body(q[4], loc | {q[2]}))
        if k == 'match':
            s.n = getattr(s, 'n', 0) + 1
            t, out, other = '$%d' % s.n, [], ''
            for ps, b in q[3]:
                if ps == [('id', '_')]:
                    other = 'else{%s}' % s.body(b, loc)
                    continue
                for p in ps:
                    if p[0] not in ('str', 'num', 'lit', 'dot', 'un'):
                        raise SyntaxError('%s line %d: pattern %r' % (s.path, q[1], p))
                c = '||'.join('%s===%s' % (t, s.ex(p, loc)) for p in ps) if len(ps) < 3 else '[%s].includes(%s)' % (','.join(s.ex(p, loc) for p in ps), t)
                out.append('if(%s){%s} ' % (c, s.body(b, loc)))
            return '{ const %s=%s; %s%s }' % (t, s.ex(q[2], loc), 'else '.join(out), other if out else other[4:])
        raise SyntaxError('%s: %r' % (s.path, q))

    def vec(s, e):
        k = e[0]
        return k == 'call' and e[1][0] == 'id' and e[1][1] in VEC or k == 'par' and s.vec(e[1]) or k == 'bin' and e[1] in '+-*/' and (s.vec(e[2]) or s.vec(e[3]))

    def text(s, e):
        return e[0] == 'str' or e[0] == 'par' and s.text(e[1]) or e[0] == 'call' and e[1][0] == 'dot' and e[1][1] == ('id', 'I18n') and e[1][2] == 't' or e[0] == 'tern' and s.text(e[2])

    def ex(s, e, loc):
        k = e[0]
        X = lambda q: s.ex(q, loc)
        if k == 'str':
            return js_str(e[1])
        if k == 'num':
            v = e[1]
            if '.' in v and 'e' not in v:
                v = v.rstrip('0').rstrip('.') or '0'
                v = v[1:] if v.startswith('0.') else v
            return v
        if k == 'lit':
            return {'self': 'this'}.get(e[1], e[1])
        if k == 'par':
            return '(' + X(e[1]) + ')'
        if k == 'id':
            n = e[1]
            if n in loc:
                return n + '_' if n in WORDS_JS else n
            if n in s.vars:
                return 'this.' + n
            if n in s.names:
                return (s.name + '.' if s.names[n] else 'this.') + n
            if n in s.c['consts'] or n not in NAMES:
                return VEC.get(n, n)
            return NAMES[n]
        if k == 'list':
            return '[' + ','.join(X(q) for q in e[1]) + ']'
        if k == 'dict':
            return '{' + ','.join('%s:%s' % (a[1] if a[0] == 'str' and SAFE.match(a[1]) else js_str(a[1]) if a[0] == 'str' else a[1] if a[0] == 'num' else '[%s]' % X(a), X(b)) for a, b in e[1]) + '}'
        if k == 'tern':
            return '(%s?%s:%s)' % (X(e[1]), X(e[2]), X(e[3]))
        if k == 'not':
            return '!' + s.wrap(e[1], loc)
        if k == 'un':
            return ('_mul(%s,-1)' % X(e[2])) if s.vec(e[2]) else e[1] + s.wrap(e[2], loc)
        if k == 'await':
            return 'await ' + X(e[1])
        if k == 'is':
            return '_is(%s,%s)' % (X(e[1]), js_str(e[2]))
        if k == 'bin':
            o, a, b = e[1], e[2], e[3]
            if o == 'in':
                return '_in(%s,%s)' % (X(a), X(b))
            if o in '+-' and (s.vec(a) or s.vec(b)):
                return '_%s(%s,%s)' % ('add' if o == '+' else 'sub', X(a), X(b))
            if o in '*/' and (s.vec(a) or s.vec(b)):
                return '_mul(%s,%s)' % (X(a), X(b) if o == '*' else '1/(%s)' % X(b))
            if o == '%' and s.text(a):
                return '_fmt(%s,%s)' % (X(a), X(b))
            nul = ('lit', 'null') in (a, b)
            j = {'and': '&&', 'or': '||', '==': '==' if nul else '===', '!=': '!=' if nul else '!=='}.get(o, o)
            return '%s%s%s' % (s.wrap(a, loc, o), j, s.wrap(b, loc, o))
        if k == 'idx':
            return '%s[%s]' % (s.head(e[1], loc), X(e[2]))
        if k == 'dot':
            if e[1] == ('lit', 'self'):
                return 'this.' + e[2]
            if e[1][0] == 'id' and e[1][1] in ('Vector3', 'Vector2'):
                return '%s.%s()' % (VEC[e[1][1]], e[2])
            return '%s.%s' % (s.head(e[1], loc), e[2])
        if k == 'call':
            f, a = e[1], e[2]
            if f[0] == 'id' and f[1] == 'int' and f[1] not in loc:
                return '_int(%s)' % X(a[0])
            if f[0] == 'dot' and not (f[1][0] == 'id' and f[1][1] in ('Vector3', 'Vector2')) and f[1] != ('lit', 'self'):
                if f[2] in ('size', 'has', 'get', 'is_empty', 'append', 'join', 'substr', 'begins_with', 'ends_with', 'keys', 'values', 'erase', 'merge', 'bind', 'find', 'duplicate', 'clear', 'pick_random', 'shuffle', 'call', 'emit', 'contains', 'count', 'replace'):
                    return '_c(%s)' % ','.join([s.ex(f[1], loc), js_str(f[2])] + [X(q) for q in a])
            return '%s(%s)' % (s.head(f, loc), ','.join(X(q) for q in a))
        if k == 'lam':
            l2 = loc | {p[0] for p in e[1]}
            return '((%s)=>{ %s })' % (','.join(p[0] for p in e[1]), s.st(e[2], l2))
        raise SyntaxError('%s: %r' % (s.path, e))

    def head(s, e, loc):
        t = s.ex(e, loc)
        return '(' + t + ')' if e[0] in ('dict', 'num', 'lam', 'await') else t

    def wrap(s, e, loc, op=None):
        t = s.ex(e, loc)
        if e[0] == 'bin' and e[1] not in ('in',) and not (op and BIN.get(e[1], 0) > BIN.get(op, 0)) and not (op == e[1] and op in ('and', 'or', '+', '*')) or e[0] == 'await' and op is None or e[0] == 'not' and op:
            return t if t.startswith(('_add(', '_sub(', '_mul(', '_fmt(')) else '(' + t + ')'
        return t


if __name__ == '__main__':
    print(Script(sys.argv[1]).js())
