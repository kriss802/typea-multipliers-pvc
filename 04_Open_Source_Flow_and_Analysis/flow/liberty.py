"""Minimal Liberty (.lib) reader: groups, simple/complex attributes, NLDM tables, interpolation."""
import re, os, pickle, bisect

_TOK = re.compile(r'\s+|/\*.*?\*/|//[^\n]*|"(?:[^"\\]|\\.)*"|[(){}:;,]|\\|[^\s(){}:;,"\\]+', re.S)


class Group:
    __slots__ = ('kind', 'args', 'attrs', 'groups')

    def __init__(self, kind, args):
        self.kind, self.args, self.attrs, self.groups = kind, args, {}, []

    def sub(self, kind):
        return [g for g in self.groups if g.kind == kind]

    def first(self, kind):
        for g in self.groups:
            if g.kind == kind:
                return g
        return None


def _tokens(text):
    out = []
    for m in _TOK.finditer(text):
        t = m.group(0)
        if t[0].isspace() or t == '\\' or t.startswith('/*') or t.startswith('//'):
            continue
        out.append(t)
    return out


def _unq(t):
    return t[1:-1] if len(t) >= 2 and t[0] == '"' and t[-1] == '"' else t


def _parse(toks):
    root = Group('root', [])
    stack = [root]
    i, n = 0, len(toks)
    while i < n:
        t = toks[i]
        grp = stack[-1]
        if t == '}':
            stack.pop(); i += 1
            if i < n and toks[i] == ';':
                i += 1
            continue
        if t == ';':
            i += 1; continue
        nt = toks[i + 1]
        if nt == ':':
            j = i + 2; vals = []
            while toks[j] != ';' and toks[j] != '}':
                vals.append(_unq(toks[j])); j += 1
            grp.attrs[t] = ' '.join(vals)
            i = j + 1 if toks[j] == ';' else j
        elif nt == '(':
            j = i + 2; args = []
            while toks[j] != ')':
                if toks[j] != ',':
                    args.append(_unq(toks[j]))
                j += 1
            j += 1
            if j < n and toks[j] == '{':
                g = Group(t, args); grp.groups.append(g); stack.append(g); i = j + 1
            else:
                grp.attrs.setdefault(t, args)
                i = j + 1 if j < n and toks[j] == ';' else j
        else:
            raise ValueError(f'parse error near token {i}: {toks[i:i+6]}')
    return root


def load(path):
    cache = path + '.pkl'
    if os.path.exists(cache) and os.path.getmtime(cache) > os.path.getmtime(path):
        with open(cache, 'rb') as f:
            return pickle.load(f)
    with open(path, encoding='utf8', errors='replace') as f:
        root = _parse(_tokens(f.read()))
    lib = Library(root.groups[0])
    with open(cache, 'wb') as f:
        pickle.dump(lib, f)
    return lib


def _floats(s):
    return [float(x) for x in s.replace('\\', ' ').split(',') if x.strip()]


class Table:
    """NLDM look-up table addressed by named variables (input_net_transition, total_output_net_capacitance, ...)."""

    def __init__(self, g, templates):
        tmpl = templates.get(g.args[0] if g.args else 'scalar')
        self.vars = []
        if tmpl is not None:
            for k in ('variable_1', 'variable_2'):
                if k in tmpl.attrs:
                    self.vars.append(tmpl.attrs[k])
        idx = []
        for k in ('index_1', 'index_2'):
            if k in g.attrs:
                idx.append(_floats(g.attrs[k][0]))
            elif tmpl is not None and k in tmpl.attrs:
                idx.append(_floats(tmpl.attrs[k][0]))
        rows = [_floats(r) for r in g.attrs.get('values', ['0'])]
        self.idx = idx[:len(self.vars)] if self.vars else []
        if len(self.idx) == 2:
            self.val = rows
        elif len(self.idx) == 1:
            self.val = rows[0] if len(rows) == 1 else [r[0] for r in rows]
        else:
            self.val = rows[0][0]

    @staticmethod
    def _seg(axis, x):
        if len(axis) == 1:
            return 0, 0, 0.0
        k = bisect.bisect_left(axis, x)
        k = min(max(k, 1), len(axis) - 1)
        x0, x1 = axis[k - 1], axis[k]
        return k - 1, k, (x - x0) / (x1 - x0)

    def __call__(self, **kw):
        if not self.idx:
            return self.val
        xs = [kw[v] for v in self.vars]
        if len(self.idx) == 1:
            a, b, t = self._seg(self.idx[0], xs[0])
            return self.val[a] + t * (self.val[b] - self.val[a])
        a, b, t = self._seg(self.idx[0], xs[0])
        c, d, u = self._seg(self.idx[1], xs[1])
        v = self.val
        lo = v[a][c] + u * (v[a][d] - v[a][c])
        hi = v[b][c] + u * (v[b][d] - v[b][c])
        return lo + t * (hi - lo)


class Arc:
    def __init__(self, g, templates):
        self.related = g.attrs.get('related_pin', '')
        self.sense = g.attrs.get('timing_sense', 'non_unate')
        self.type = g.attrs.get('timing_type', 'combinational')
        self.t = {}
        for k in ('cell_rise', 'cell_fall', 'rise_transition', 'fall_transition',
                  'rise_constraint', 'fall_constraint'):
            sg = g.first(k)
            if sg is not None:
                self.t[k] = Table(sg, templates)


class Pin:
    def __init__(self, g, templates):
        self.name = g.args[0]
        self.dir = g.attrs.get('direction', 'input')
        self.cap = max(float(g.attrs.get('capacitance', 0) or 0),
                       float(g.attrs.get('rise_capacitance', 0) or 0),
                       float(g.attrs.get('fall_capacitance', 0) or 0))
        self.function = g.attrs.get('function')
        self.clock = g.attrs.get('clock', 'false') == 'true'
        self.arcs = [Arc(t, templates) for t in g.sub('timing')]
        self.power = []   # (related_pin or '', rise_tbl, fall_tbl)
        for p in g.sub('internal_power'):
            r, f = p.first('rise_power'), p.first('fall_power')
            self.power.append((p.attrs.get('related_pin', ''),
                               Table(r, templates) if r else None,
                               Table(f, templates) if f else None))


class Cell:
    def __init__(self, g, templates):
        self.name = g.args[0]
        self.area = float(g.attrs.get('area', 0))
        self.leak = float(g.attrs.get('cell_leakage_power', 0))
        self.pins = {}
        for pg in g.sub('pin'):
            p = Pin(pg, templates)
            self.pins[p.name] = p
        self.ff = g.first('ff')
        self.ff_vars = tuple(self.ff.args) if self.ff else None
        self.next_state = self.ff.attrs.get('next_state') if self.ff else None
        self.is_seq = self.ff is not None or g.first('latch') is not None


class Library:
    def __init__(self, g):
        self.attrs = dict(g.attrs)
        templates = {}
        for k in ('lu_table_template', 'power_lut_template'):
            for t in g.sub(k):
                templates[t.args[0]] = t
        self.voltage = float(g.attrs.get('nom_voltage', 1.0))
        self.cells = {c.args[0]: Cell(c, templates) for c in g.sub('cell')}
