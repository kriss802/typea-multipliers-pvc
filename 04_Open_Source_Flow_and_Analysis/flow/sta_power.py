"""NLDM static timing, gate-level simulation and power for a Yosys-mapped netlist (JSON).

Constraints mirror genus_framework/uniform.sdc (Table 1b):
  clock period P, uncertainty 0.05 ns, latency 0, input/output delay 0.30*P,
  driving cell INV_X1 with 0.05 ns input transition, output load 0.005 pF, no wire load, no derate.
"""
import numpy as np

UNC, IN_TRAN, OUT_LOAD_FF, DRIVE_CELL = 0.05, 0.05, 5.0, 'INV_X1'


def _kw(slew, load=0.0, rel=0.0):
    return dict(input_net_transition=slew, total_output_net_capacitance=load,
                constrained_pin_transition=slew, related_pin_transition=rel,
                input_transition_time=slew)


def _compile(expr):
    py = expr.replace('!', ' ~').replace('*', '&').replace('+', '|').strip()
    return compile(py, expr, 'eval')


class Netlist:
    def __init__(self, js, top, lib):
        m = js['modules'][top]
        self.lib = lib
        self.ports = {n: (p['direction'], p['bits']) for n, p in m['ports'].items()}
        self.cells = {}
        for n, c in m['cells'].items():
            if c['type'] not in lib.cells:
                raise ValueError(f'unmapped cell {c["type"]}')
            self.cells[n] = (lib.cells[c['type']], c['connections'])
        self.driver, self.sinks = {}, {}
        for n, (lc, con) in self.cells.items():
            for pin, bits in con.items():
                b = bits[0]
                if lc.pins[pin].dir == 'output':
                    self.driver[b] = (n, pin)
                else:
                    self.sinks.setdefault(b, []).append((n, pin))
        self.pi_bits = {}
        self.po_bits = set()
        for name, (d, bits) in self.ports.items():
            for k, b in enumerate(bits):
                if d == 'input':
                    self.pi_bits[b] = (name, k)
                else:
                    self.po_bits.add(b)
        self.clk_bits = {b for b, (name, _) in self.pi_bits.items() if name == 'clk'}
        # net capacitance (fF): sink pin caps + output load on primary outputs
        self.cap = {}
        for b, sk in self.sinks.items():
            self.cap[b] = sum(self.cells[c][0].pins[p].cap for c, p in sk)
        for b in self.po_bits:
            self.cap[b] = self.cap.get(b, 0.0) + OUT_LOAD_FF
        self._order()

    def _order(self):
        """Topological order; a flip-flop depends on its D net (simulation order)."""
        deps = {}
        for n, (lc, con) in self.cells.items():
            ins = [con[p][0] for p, pin in lc.pins.items() if pin.dir == 'input' and not pin.clock and p in con]
            deps[n] = {self.driver[b][0] for b in ins if b in self.driver}
        order, done = [], set()
        pending = dict(deps)
        while pending:
            ready = [n for n, d in pending.items() if d <= done]
            if not ready:
                raise ValueError('combinational loop')
            for n in sorted(ready):
                order.append(n); done.add(n); del pending[n]
        self.order = order

    @property
    def area(self):
        return sum(lc.area for lc, _ in self.cells.values())

    @property
    def seq_area(self):
        return sum(lc.area for lc, _ in self.cells.values() if lc.is_seq)

    # ------------------------------------------------------------------ timing
    def timing(self, P):
        lib = self.lib
        idly = 0.30 * P
        arr = {}   # bit -> {'r': (t, slew, pred), 'f': ...}
        drv = lib.cells[DRIVE_CELL].pins['ZN'].arcs[0]
        for b, (name, _) in self.pi_bits.items():
            if b in self.clk_bits:
                continue
            c = self.cap.get(b, 0.0)
            k = _kw(IN_TRAN, c)
            arr[b] = {'r': (idly + drv.t['cell_rise'](**k), drv.t['rise_transition'](**k), ('PI', name)),
                      'f': (idly + drv.t['cell_fall'](**k), drv.t['fall_transition'](**k), ('PI', name))}
        ends = []
        for n in self.order:
            lc, con = self.cells[n]
            if lc.is_seq:
                # launch: clock edge at 0, ideal clock
                for pn, pin in lc.pins.items():
                    if pin.dir != 'output' or pn not in con:
                        continue
                    b = con[pn][0]; c = self.cap.get(b, 0.0)
                    a = next(x for x in pin.arcs if x.type.startswith('rising_edge'))
                    k = _kw(0.0, c)
                    arr[b] = {'r': (a.t['cell_rise'](**k), a.t['rise_transition'](**k), (n, pn)),
                              'f': (a.t['cell_fall'](**k), a.t['fall_transition'](**k), (n, pn))}
                # capture: setup check on D
                dpin = lc.pins['D']
                db = con['D'][0]
                if db in arr:
                    su = next(x for x in dpin.arcs if x.type == 'setup_rising')
                    for e, tb in (('r', 'rise_constraint'), ('f', 'fall_constraint')):
                        t, s, _ = arr[db][e]
                        req = P - UNC - su.t[tb](**_kw(s, rel=0.0))
                        ends.append((req - t, t, (n, 'D'), db, e))
                continue
            for pn, pin in lc.pins.items():
                if pin.dir != 'output' or pn not in con:
                    continue
                b = con[pn][0]; c = self.cap.get(b, 0.0)
                best = {}
                for a in pin.arcs:
                    ib = con[a.related][0]
                    if ib not in arr:
                        continue
                    for oe in ('r', 'f'):
                        if a.sense == 'positive_unate':
                            ies = [oe]
                        elif a.sense == 'negative_unate':
                            ies = ['f' if oe == 'r' else 'r']
                        else:
                            ies = ['r', 'f']
                        dt, tt = ('cell_rise', 'rise_transition') if oe == 'r' else ('cell_fall', 'fall_transition')
                        for ie in ies:
                            t0, s0, _ = arr[ib][ie]
                            k = _kw(s0, c)
                            t1 = t0 + a.t[dt](**k)
                            if oe not in best or t1 > best[oe][0]:
                                best[oe] = (t1, a.t[tt](**k), (ib, ie, n))
                if best:
                    arr[b] = best
        for b in self.po_bits:
            if b in arr:
                for e in ('r', 'f'):
                    t = arr[b][e][0]
                    ends.append((P - UNC - 0.30 * P - t, t, ('PO', ''), b, e))
        self.arr = arr
        worst = min(ends)
        # longest combinational data path from a primary input (excluding the external input delay)
        din = [x for x in ends if x[2][1] == 'D']
        crit = max(din, key=lambda x: x[1])
        path = self._trace(crit[3], crit[4])
        return dict(slack=worst[0], data_path=crit[1] - idly, crit_arrival=crit[1],
                    path=path, depth=sum(1 for p in path if p[0] not in ('PI',)))

    def _trace(self, b, e):
        out = []
        while True:
            t, s, pred = self.arr[b][e]
            if pred[0] == 'PI' or (len(pred) == 2 and pred[0] in self.cells):
                out.append((pred[0] if pred[0] == 'PI' else self.cells[pred[0]][0].name, pred[1], round(t, 4)))
                break
            ib, ie, cell = pred
            out.append((self.cells[cell][0].name, cell, round(t, 4)))
            b, e = ib, ie
        return out[::-1]

    # -------------------------------------------------------------- simulation
    def simulate(self, a_seq, b_seq):
        """Zero-delay cycle simulation; returns dict bit -> bool array (one value per clock cycle)."""
        T = len(a_seq)
        val = {'0': np.zeros(T, bool), '1': np.ones(T, bool)}
        for b, (name, k) in self.pi_bits.items():
            if name == 'a':
                val[b] = ((a_seq >> k) & 1).astype(bool)
            elif name == 'b':
                val[b] = ((b_seq >> k) & 1).astype(bool)
            else:
                val[b] = np.zeros(T, bool)
        fns = {}
        for n in self.order:
            lc, con = self.cells[n]
            if lc.is_seq:
                d = val[con['D'][0]]
                q = np.concatenate(([False], d[:-1]))
                if 'Q' in con: val[con['Q'][0]] = q
                if 'QN' in con: val[con['QN'][0]] = ~q
                continue
            env = {p: val[con[p][0]] for p, pin in lc.pins.items() if pin.dir == 'input' and p in con}
            for pn, pin in lc.pins.items():
                if pin.dir == 'output' and pn in con:
                    key = (lc.name, pn)
                    if key not in fns:
                        fns[key] = _compile(pin.function)
                    r = eval(fns[key], {}, env)
                    val[con[pn][0]] = np.broadcast_to(np.asarray(r, bool), (T,)).copy()
        self.val = val
        return val

    def output_word(self, name):
        bits = self.ports[name][1]
        w = np.zeros(len(self.val[bits[0]]), np.int64)
        for k, b in enumerate(bits):
            w |= self.val[b].astype(np.int64) << k
        return w

    # ------------------------------------------------------------------- power
    def power(self, P):
        """Power (W) from the last simulate() activity and the slews of the last timing()."""
        lib, V = self.lib, self.lib.voltage
        f = 1e9 / P
        T = len(next(iter(self.val.values())))
        cyc = T - 1
        rises, falls = {}, {}
        for b, v in self.val.items():
            if isinstance(b, str):
                continue
            dv = v[1:].astype(np.int8) - v[:-1].astype(np.int8)
            rises[b] = int((dv == 1).sum()); falls[b] = int((dv == -1).sum())
        for b in self.clk_bits:
            rises[b] = falls[b] = cyc

        def slew(b):
            if b in self.clk_bits or b not in self.arr:
                return 0.0
            return 0.5 * (self.arr[b]['r'][1] + self.arr[b]['f'][1])

        cat = {'register': [0.0, 0.0, 0.0], 'logic': [0.0, 0.0, 0.0], 'clock': [0.0, 0.0, 0.0]}  # leak, int, sw
        for n, (lc, con) in self.cells.items():
            k = 'register' if lc.is_seq else 'logic'
            cat[k][0] += lc.leak * 1e-9
            e = 0.0  # fJ over the run
            for pn, pin in lc.pins.items():
                if pn not in con or not pin.power:
                    continue
                b = con[pn][0]
                if pin.dir == 'output':
                    c = self.cap.get(b, 0.0)
                    er = ef = 0.0; m = 0
                    for rel, rt, ft in pin.power:
                        s = slew(con[rel][0]) if rel and rel in con else 0.0
                        kw = _kw(s, c)
                        er += rt(**kw) if rt else 0.0
                        ef += ft(**kw) if ft else 0.0
                        m += 1
                    e += (rises.get(b, 0) * er + falls.get(b, 0) * ef) / m
                else:
                    s = slew(b)
                    er = sum(rt(**_kw(s)) for _, rt, _f in pin.power if rt) / len(pin.power)
                    ef = sum(ft(**_kw(s)) for _, _r, ft in pin.power if ft) / len(pin.power)
                    e += rises.get(b, 0) * er + falls.get(b, 0) * ef
            cat[k][1] += e * 1e-15 / cyc * f
        for b, c in self.cap.items():
            if isinstance(b, str):
                continue
            tog = rises.get(b, 0) + falls.get(b, 0)
            psw = 0.5 * c * 1e-15 * V * V * tog / cyc * f
            if b in self.clk_bits:
                cat['clock'][2] += psw
            elif b in self.driver and self.cells[self.driver[b][0]][0].is_seq:
                cat['register'][2] += psw
            else:
                cat['logic'][2] += psw
        leak = sum(v[0] for v in cat.values())
        intl = sum(v[1] for v in cat.values())
        sw = sum(v[2] for v in cat.values())
        return dict(leakage=leak, internal=intl, switching=sw, total=leak + intl + sw,
                    register=sum(cat['register']), logic=sum(cat['logic']), clock=sum(cat['clock']))
