#!/usr/bin/env python3
"""Convert music between Furnace (.fur) and the Pokemon TCG Game Boy disassembly (poketcg).

  python tcgmusic.py to-game "My Song.fur" --slot Unused13 --repo path/to/poketcg
  python tcgmusic.py to-furnace DuelTheme1 --repo path/to/poketcg
  python tcgmusic.py slots --repo path/to/poketcg
  python tcgmusic.py restore DuelTheme1 --repo path/to/poketcg

to-game      writes src/audio/music/<name>.asm and hooks it up to a song slot. Songs go in a
             third music bank that the tool adds, so none of the original music is changed.
             Without --slot it only writes the .asm file, next to the .fur file.
to-furnace   opens one of the game's songs (or "all") as a .fur file.
slots        lists the song slots and what is in them.
restore      points a slot back at the original song.

to-game reads what Furnace would send to the sound chip, so effects, macros and slides all
carry over. It needs furnace.exe: put this file next to it, or pass --furnace. You can also
pass a .vgm file exported from Furnace. No Python packages are needed.
"""
import argparse
import gzip
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from collections import Counter, defaultdict
from functools import lru_cache
from math import gcd
from pathlib import Path

HZ = 16384 / 68 / 4                       # the game's music timer, 60.235 Hz
BANK_ROOM = 0x4000 - 0x1052               # free space in a music bank after the driver and tables
SEMI = ['C_', 'C#', 'D_', 'D#', 'E_', 'F_', 'F#', 'G_', 'G#', 'A_', 'A#', 'B_']
DRUMS = {'bass': 0, 'snare1': 2, 'snare2': 4, 'snare3': 6, 'snare4': 8, 'snare5': 11}


class Problem(Exception):
    pass


# ---------------------------------------------------------------- tables read from the repo

class Tables:
    def __init__(self, repo):
        a = Path(repo) / 'src' / 'audio'
        if not (a / 'music1.asm').exists():
            raise Problem(f'{repo} does not look like a poketcg repo (no src/audio/music1.asm).')
        num = lambda s: [int(x.strip().lstrip('$'), 16) for x in s.split(',')]
        pick = lambda own, orig: (a / own if (a / own).exists() else a / orig).read_text(encoding='utf-8')
        t = pick('music3_waves.asm', 'wave_instruments.asm')
        self.own_waves, self.own_drums = len(re.findall(r'^\tdn ', (a / 'wave_instruments.asm').read_text(encoding='utf-8'), re.M)), 12
        self.waves = [num(r.split(';')[0]) for r in re.findall(r'^\tdn (.+)', t, re.M)]
        t = (a / 'vibrato_types.asm').read_text(encoding='utf-8')
        self.vib = []
        for body in re.findall(r'^\.vibrato_type_\w+\n((?:\tdb .+\n?)+)', t, re.M):
            v = [x for l in re.findall(r'\tdb ([^;\n]+)', body) for x in num(l)]
            k = v.index(0x80)
            self.vib.append(([x - 256 * (x > 127) for x in v[:k]], None if v[k + 1] == 0x80 else v[k + 1]))
        t = pick('music3_drums.asm', 'noise_instruments.asm')
        order = re.findall(r'\tdw \.(\w+)', t)
        self.drums = {}                                # the game's six by name, added ones by table position
        for name, i in [*DRUMS.items(), *((i, i) for i in range(12, len(order)))]:
            body = re.search(r'^\.' + order[i] + r'\n((?:\tdb .+\n?)+)', t, re.M)[1]
            b = [x for l in re.findall(r'\tdb ([^;\n]+)', body) for x in num(l)]
            self.drums[name] = (b[1], b[2], b[3], b[4:b.index(0xff, 4)])
        t = (a / 'music1.asm').read_text(encoding='utf-8')
        self.pitch = [int(x, 16) for x in re.findall(r'^\tdw \$(\w{4}) ; \S+ \d', t, re.M)]

    def added_bytes(self):
        return 18 * (len(self.waves) - self.own_waves) + sum(
            7 + len(d[3]) for k, d in self.drums.items() if isinstance(k, int))

    def save_added(self, repo):
        """write the added bank's own wave and drum tables"""
        a = Path(repo) / 'src/audio'
        hx = lambda v: ','.join(f'${x:x}' if x < 16 else f'${x:02x}' for x in v)
        t = (a / 'wave_instruments.asm').read_text(encoding='utf-8').rstrip('\n') + '\n'
        new = range(self.own_waves, len(self.waves))
        head, tail = t.split('\n\n', 1)
        t = head + ''.join(f'\n\tdw .wave{i}' for i in new) + '\n\n' + tail
        t += ''.join(f'\n.wave{i}\n\tdn {hx(self.waves[i])}\n' for i in new)
        eol_write(a / 'music3_waves.asm', t, a / 'wave_instruments.asm')
        t = (a / 'noise_instruments.asm').read_text(encoding='utf-8').rstrip('\n') + '\n'
        new = sorted(k for k in self.drums if isinstance(k, int))
        head, tail = t.split('\n\n', 1)
        t = head + ''.join(f'\n\tdw .added{i}' for i in new) + '\n\n' + tail
        for i in new:
            n41, env, n44, polys = self.drums[i]
            b = [0x88, n41, env, n44] + list(polys) + [0xff]
            t += f'\n.added{i}\n' + ''.join(f'\tdb {hx(b[k:k + 18])}\n' for k in range(0, len(b), 18))
        eol_write(a / 'music3_drums.asm', t, a / 'noise_instruments.asm')

    def vib_offsets(self, kind, delay, n):
        """register offset on each of the n ticks after a note starts"""
        return _vib(tuple((tuple(v), nx) for v, nx in self.vib), kind, delay, n)


@lru_cache(maxsize=200000)
def _vib(tab, kind, delay, n):
    out = [0] * min(n, delay - 1)
    k, pos = kind, 0
    while len(out) < n:
        vals, nxt = tab[k]
        if pos >= len(vals):
            pos = 0
            if nxt is not None:
                k = nxt
            continue
        out.append(vals[pos])
        pos += 1
    return tuple(out)


# ---------------------------------------------------------------- sound chip state, tick by tick

def quiet(env):
    return env & 0xf0 == 0 and (env & 0x0f in (0, 8) or not env & 8)


def noise_period(r):
    return (((r & 7) * 16 or 8) << (r >> 4), r >> 3 & 1)


def chip_states(writes, nticks):
    """writes: [(tick, register, value)] -> four lists with one tuple per tick.

    pulse: (trigger, env, duty, freq)   wave: (trigger, level, freq, 32 samples)
    noise: (trigger, env, NR43, cut off by the length counter)         None when silent
    """
    by = defaultdict(list)
    for t, r, v in writes:
        by[t].append((r & 0xff, v))
    reg = defaultdict(int)
    on, env, cut = [False] * 4, [0] * 4, [None] * 4
    out, pan, sweep, soft = [[], [], [], []], [], False, 0
    for t in range(nticks):
        trig = [False] * 4
        for r, v in by[t]:
            reg[r] = v
            if r == 0x10 and v & 0x70 and v & 7:
                sweep = True
            if r in (0x14, 0x19, 0x1e, 0x23) and v & 0x80:
                c = (r - 0x14) // 5
                if c == 2:
                    on[2] = bool(reg[0x1a] & 0x80)
                else:
                    env[c] = reg[r - 2]
                    on[c] = not quiet(env[c])
                    cut[c] = None
                    if v & 0x40:
                        cut[c] = t + max(1, round((64 - (reg[r - 3] & 63)) / 256 * HZ))
                trig[c] = on[c]
            elif r in (0x12, 0x17) and on[(r - 0x12) // 5]:
                # a volume change without restarting the note ("software envelope")
                c = (r - 0x12) // 5
                later = any(q == r + 2 and w & 0x80 for q, w in by[t])
                if v & 0xf0 and v & 0x0f == 8 and v >> 4 != env[c] >> 4 and not later:
                    env[c], trig[c] = v & 0xf0, True
                    soft += 1
            elif r == 0x1a and not v & 0x80:
                on[2] = on[2] and any(q == 0x1a and w & 0x80 for q, w in by[t])
        for c in (0, 1):
            if cut[c] is not None and t >= cut[c]:
                on[c] = False
            b = 0x10 + c * 5
            out[c].append((trig[c], env[c], reg[b + 1] >> 6, (reg[b + 4] & 7) << 8 | reg[b + 3]) if on[c] else None)
        lev = reg[0x1c] >> 5 & 3
        if on[2] and lev:
            ram = tuple(n for i in range(0x30, 0x40) for n in (reg[i] >> 4, reg[i] & 15))
            out[2].append((trig[2], lev, (reg[0x1e] & 7) << 8 | reg[0x1d], ram))
        else:
            out[2].append(None)
        out[3].append((trig[3], env[3], reg[0x22], cut[3] is not None and t >= cut[3]) if on[3] else None)
        pan.append(reg[0x25] if 0x25 in reg else 0xff)
    return out, pan, sweep, soft


# ---------------------------------------------------------------- reading Furnace songs

def find_furnace(given):
    here = Path(__file__).resolve().parent
    names = ['furnace.exe', 'furnace']
    tries = [Path(given)] if given else []
    for d in (here, here / 'Furnace', here.parent / 'Furnace', here.parent, Path.cwd(), Path.cwd() / 'Furnace',
              Path.home() / 'Music/TCG Game Boy Music/Furnace'):
        tries += [d / n for n in names]
    for t in tries:
        if t.is_file():
            return str(t)
    w = shutil.which('furnace')
    if w and not given:
        return w
    raise Problem('I could not find furnace.exe. Put this script next to it, or add --furnace "path\\to\\furnace.exe".')


def fur_info(path):
    raw = Path(path).read_bytes()
    if raw[:2] in (b'\x78\x9c', b'\x78\xda', b'\x78\x01', b'\x78\x5e'):
        raw = zlib.decompress(raw)
    if raw[:16] != b'-Furnace module-':
        raise Problem(f'{path} is not a Furnace song.')
    p = struct.unpack_from('<I', raw, 20)[0] + 8
    hz = struct.unpack_from('<f', raw, p + 4)[0]
    chips = [c for c in raw[p + 24:p + 56] if c]
    if chips != [4]:
        raise Problem('The song must use one Game Boy chip and nothing else.')
    return hz


def read_song(path, furnace=None):
    """-> (writes, total ticks, loop start tick or None)"""
    path = Path(path)
    hz = HZ
    if path.suffix.lower() == '.fur':
        hz = fur_info(path)
        if not 55 < hz < 65:
            raise Problem(f'The song runs at {hz:g} Hz. The game plays music at about 60 Hz, so set the '
                          'base tempo (Hz) to 60.235 in Furnace and adjust the speed to match.')
        exe = find_furnace(furnace)
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / 'song.vgm'
            r = subprocess.run([exe, '-loglevel', 'error', '-vgmout', str(out), str(path.resolve())],
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=300)
            if not out.exists():
                raise Problem('Furnace could not export the song:\n' + r.stdout.decode(errors='replace')[-800:])
            data = out.read_bytes()
    else:
        data = path.read_bytes()
    if data[:2] == b'\x1f\x8b':
        data = gzip.decompress(data)
    if data[:4] != b'Vgm ':
        raise Problem(f'{path} is not a .fur or .vgm file.')
    p = 0x34 + struct.unpack_from('<I', data, 0x34)[0]
    lo = struct.unpack_from('<I', data, 0x1c)[0]
    loop_at = lo + 0x1c if lo else None
    t, w, loop_t, end = 0, [], None, len(data)
    while p < end:
        if p == loop_at:
            loop_t = t
        c = data[p]
        if c == 0xb3:
            r = data[p + 1]
            if r < 0x80:
                w.append((t, 0x10 + r, data[p + 2]))
            p += 3
        elif c == 0x61:
            t += struct.unpack_from('<H', data, p + 1)[0]
            p += 3
        elif c in (0x62, 0x63):
            t += 735 if c == 0x62 else 882
            p += 1
        elif 0x70 <= c < 0x80:
            t += c - 0x6f
            p += 1
        elif c == 0x66:
            break
        elif c == 0x67:
            p += 7 + struct.unpack_from('<I', data, p + 3)[0]
        else:
            p += 1 if c < 0x30 else 2 if c < 0x40 else 3 if c < 0xc0 else 4 if c < 0xe0 else 5
    if path.suffix.lower() != '.fur':       # a bare .vgm does not say its tick rate; 60 and 60.235 are the usual ones
        err = lambda h: sum(abs(x * h / 44100 - round(x * h / 44100)) for x, _, _ in w)
        hz = min((HZ, 60.0), key=err)
    tk = lambda x: round(x * hz / 44100)
    return [(tk(a), r, v) for a, r, v in w], tk(t), None if loop_t is None else tk(loop_t)


# ---------------------------------------------------------------- chip states -> game commands

class Encoder:
    def __init__(self, tab, notes, custom=False):
        self.t, self.warn, self.custom = tab, notes, custom
        self.cands = {2: [None], 0: [None], 1: [None]}

    # -- pitch -------------------------------------------------------------
    def near(self, reg):
        """(table index, offset) of the closest note; offset is 0 when it is just rounding"""
        i = min(range(len(self.t.pitch)), key=lambda k: abs(self.t.pitch[k] - reg))
        d = reg - self.t.pitch[i]
        return i, 0 if abs(d) <= 1 else d

    def pieces(self, fr, cand):
        """split a note into stretches of constant pitch once the vibrato is taken out"""
        off = self.t.vib_offsets(cand[0], cand[1], len(fr)) if cand else (0,) * len(fr)
        out = []
        for k, (f, o) in enumerate(zip(fr, off)):
            if out and out[-1][1] == f - o:
                continue
            out.append((k, f - o))
        return out

    def exact_vib(self, fr):
        key = tuple(f - fr[0] for f in fr)
        return self._exact(key)

    @lru_cache(maxsize=None)
    def _exact(self, key):
        best, n = (len(self.pieces(key, None)), None), len(key)
        for kind in range(1, len(self.t.vib)):
            for d in range(1, min(n, 120) + 1):
                if d + 1 < n or n < 4:
                    p = len(self.pieces(key, (kind, d)))
                    if p < best[0]:
                        best = (p, (kind, d))
        return best[1]

    def rough_vib(self, fr):
        """closest game vibrato for a Furnace vibrato that is not one of the game's own"""
        mid = Counter(fr).most_common(1)[0][0]
        dev = [f - mid for f in fr]
        if max(dev) <= 0 or min(dev) >= 0:
            return None
        first = next(k for k, d in enumerate(dev) if d)
        size = sum(d * d for d in dev)
        best = (size * .6, None)
        for kind in range(1, len(self.t.vib)):
            for d in range(max(1, first - 6), first + 8):
                e = sum((a - b) ** 2 for a, b in zip(dev, self.t.vib_offsets(kind, d, len(fr))))
                if e < best[0]:
                    best = (e, (kind, d))
        return best[1] and (best[1], mid, (best[0] / len(fr)) ** .5)

    # -- one channel -------------------------------------------------------
    def spans(self, st, start, loop):
        """group ticks into notes: [first tick, last tick + 1, states or None]"""
        out = []
        for t in range(start, len(st)):
            s = st[t]
            new = not out or t == loop or (s is None) != (out[-1][2] is None) or (s and s[0])
            if new:
                out.append([t, t + 1, None if s is None else [s], bool(s and not s[0])])
            else:
                out[-1][1] = t + 1
                if s:
                    out[-1][2].append(s)
        return out

    def tonal(self, c, st, pan, loop):
        """-> list of (tick, command tuple) items; notes as ('note', index, length, tied)"""
        spans = self.spans(st, 0, loop)
        notes = []
        for a, b, s, cont in spans:
            if s is None:
                notes.append(dict(a=a, b=b, rest=True))
                continue
            fr = [x[3] if c < 2 else x[2] for x in s]
            n = dict(a=a, b=b, rest=False, fr=fr, s=s, tied=cont)
            if len(self.pieces(fr, None)) > 1:
                v = self.exact_vib(fr)
                if v and v not in self.cands[c]:
                    self.cands[c].append(v)
                if len(self.pieces(fr, v)) > max(3, len(fr) // 4):
                    r = self.rough_vib(fr)
                    if r:
                        v, mid, fit = r
                        n['fr'] = [mid + o for o in self.t.vib_offsets(v[0], v[1], len(fr))]
                        if v not in self.cands[c]:
                            self.cands[c].append(v)
                        if fit > 2:                    # average error in pitch register steps
                            self.warn['some vibrato was matched to the closest one the game has'] += 1
            notes.append(n)
        # pick vibrato settings that hold for as many notes in a row as possible
        live, run = None, []
        def settle():
            for m in run:
                m['vib'] = live[0]
        for n in notes:
            if n['a'] == loop and run:
                settle()
                live, run = None, []
            if n['rest']:
                continue
            cost = {v: len(self.pieces(n['fr'], v)) for v in self.cands[c]}
            lo = min(cost.values())
            ok = [v for v in self.cands[c] if cost[v] == lo]
            both = [v for v in live if v in ok] if live is not None else ok
            if not both:
                settle()
                run, both = [], ok
            live = both
            run.append(n)
        if run:
            settle()
        items = []
        for n in notes:
            if n['a'] == loop:
                items.append(('loop',))
            if n['rest']:
                items.append(('rest', n['b'] - n['a']))
                continue
            (self.pulse_note if c < 2 else self.wave_note)(c, n, items, pan)
        return items

    def set_pan(self, items, pan, c, t):
        p = pan[t] >> c & 0x11
        items.append(('set', 'stereo_panning', ', '.join('TRUE' if p & m else 'FALSE' for m in (0x10, 1)), 2))

    def set_vib(self, items, v):
        if v is None:
            items.append(('set', 'vibrato_delay', '0', 2))
        else:
            items.append(('set', 'vibrato_type', str(v[0]), 2))
            items.append(('set', 'vibrato_delay', str(v[1]), 2))

    def put_pitch(self, items, reg):
        i, off = self.near(reg)
        # the driver treats negative offsets as one's complement, hence the extra -1
        items.append(('set', 'frequency_offset', str(off if off >= 0 else off - 1), 2))
        return i

    def pulse_note(self, c, n, items, pan):
        s, a = n['s'], n['a']
        cuts = {k: reg for k, reg in self.pieces(n['fr'], n['vib'])}
        marks = sorted(set(cuts) | {k for k in range(1, len(s)) if s[k][2] != s[k - 1][2] or
                                    (pan[a + k] ^ pan[a + k - 1]) >> c & 0x11})
        self.set_vib(items, n['vib'])
        env = s[0][1]
        pace = -(env & 7) if env & 8 and env & 7 else env & 7
        items.append(('set', 'volume_envelope', f'{env >> 4}, {pace}', 2))
        reg = None
        for j, k in enumerate(marks):
            reg = cuts.get(k, reg)
            self.set_pan(items, pan, c, a + k)
            items.append(('set', 'duty', str(s[k][2]), 2))
            i = self.put_pitch(items, reg)
            end = marks[j + 1] if j + 1 < len(marks) else len(s)
            items.append(('note', c, i, end - k, bool(j) or n['tied'], 8))

    def wave_note(self, c, n, items, pan):
        s, a = n['s'], n['a']
        cuts = {k: reg for k, reg in self.pieces(n['fr'], n['vib'])}
        self.set_vib(items, n['vib'])
        # stretches of constant level; the first drop can use the driver's own echo
        lev = [k for k in range(len(s)) if k == 0 or s[k][1] != s[k - 1][1] or s[k][3] != s[k - 1][3]]
        tied, x = n['tied'], 0
        while x < len(lev):
            k0 = lev[x]
            k1 = lev[x + 1] if x + 1 < len(lev) else len(s)
            k2 = lev[x + 2] if x + 2 < len(lev) else len(s)
            marks = sorted({k0} | {k for k in cuts if k0 < k < k1})
            plan = None
            if k1 < len(s) and s[k1][3] == s[k0][3] and not any(k1 <= k < k2 for k in cuts):
                plan = self.echo_plan(marks[-1], k1, k2)
            items.append(('set', 'wave', str(self.wave_id(s[k0][3])), 2))
            items.append(('set', 'volume_envelope', f'{2 * s[k0][1]}, 0', 2))
            pts = marks + ([plan[0]] if plan and plan[0] not in marks else [])
            stop = k2 if plan else k1
            reg = None
            for j, k in enumerate(pts):
                reg = cuts[max(q for q in cuts if q <= k)]
                self.set_pan(items, pan, c, a + k)
                i = self.put_pitch(items, reg)
                end = pts[j + 1] if j + 1 < len(pts) else stop
                cutoff = 8
                if plan and j == len(pts) - 1:
                    cutoff = plan[1]
                    items.append(('set', 'echo', str(s[k1][1] << 5), 2))
                items.append(('note', c, i, end - k, bool(j) or tied, cutoff))
            tied = False
            x += 2 if plan else 1

    def echo_plan(self, first, drop, end):
        """find (start of the last piece, cutoff) so the driver lowers the volume on tick `drop`"""
        for lead in range(0, drop - first):
            total = end - first - lead
            if total > 255:
                continue
            want = drop - first - lead
            for cut in range(1, 8):
                if total * cut // 8 == want and 0 < want < total and self.whole(total):
                    return first + lead, cut
        return None

    def whole(self, n):
        """can n ticks be one note command? (length 1-16 times the speed)"""
        return n <= 255 and (n <= 16 or any(n % l == 0 for l in range(2, 17)))

    def wave_id(self, ram):
        for inv in (False, True):
            r = tuple(15 - x for x in ram) if inv else ram
            for i, w in enumerate(self.t.waves):
                w = tuple(w)
                if any(r[j:] + r[:j] == w for j in range(32)):
                    return i
        if self.custom and len(self.t.waves) < 250:
            self.t.waves.append(list(ram))
            return len(self.t.waves) - 1

        def dist(w):
            return min(sum(abs(ram[(k + j) % 32] - w[k]) for k in range(32)) for j in range(32))
        best = min(range(len(self.t.waves)), key=lambda i: dist(self.t.waves[i]))
        self.warn[f'a wave shape the game does not have was replaced with wave {best}'] += 1
        return best

    def drum_for(self, env, regs):
        """name or table position of a drum, adding it to the song's own drums if that is allowed"""
        seq = [noise_period(x) for x in regs]

        def score(d):
            _, e, _, polys = self.t.drums[d]
            p = [noise_period(x) for x in polys]
            m = min(len(p), len(seq))
            diff = sum(x != y for x, y in zip(p[:m], seq[:m]))
            miss = max(0, len(seq) - len(p))
            near = sum(abs(x[0].bit_length() - y[0].bit_length()) for x, y in zip(p[:m], seq[:m])) / m
            return diff / m + near + (env != e) * (.2 + abs((env >> 4) - (e >> 4)) / 15) + miss / 20
        best = min(self.t.drums, key=score)
        if score(best) > 0:
            if self.custom and len(self.t.drums) < 6 + 60:
                best = 12 + sum(isinstance(k, int) for k in self.t.drums)
                self.t.drums[best] = (0, env, 0x80, list(regs))
            else:
                self.warn['a drum the game does not have was replaced with the closest one'] += 1
        return best

    def noise(self, st, pan, loop):
        items, c, hits = [], 3, []
        for a, b, s, cont in self.spans(st, 0, loop):
            if s is None or cont:
                hits.append((a, b, None))
                continue
            env, regs = s[0][1], [x[2] for x in s if not x[3]]
            if env & 7 and not env & 8:                # only as long as the fade lasts
                regs = regs[:int((env >> 4) * (env & 7) / 64 * HZ) + 2]
            hits.append((a, b, (env, tuple(regs[:240]))))
        names = {h: self.drum_for(*h) for h in sorted({h for _, _, h in hits if h}, key=lambda h: -len(h[1]))}
        for a, b, h in hits:
            if a == loop:
                items.append(('loop',))
            if h is None:
                items.append(('rest', b - a))
                continue
            self.set_pan(items, pan, c, a)
            items.append(('drum', names[h], b - a))
        # a drum goes quiet by itself, so fold the silence after it into the drum's own length
        out = []
        for it in items:
            if it[0] == 'rest' and out and out[-1][0] == 'drum' and out[-1][2] >= len(self.t.drums[out[-1][1]][3]):
                out[-1] = ('drum', out[-1][1], out[-1][2] + it[1])
            elif it[0] == 'rest' and out and out[-1][0] == 'rest':
                out[-1] = ('rest', out[-1][1] + it[1])
            else:
                out.append(it)
        return out


def chunks(n, s):
    """n ticks as [(speed, length)], using speed s where it fits"""
    top = min(16, 255 // s)
    out = []
    q, r = divmod(n, s)
    if r and n <= 16:
        return [(1, n)]
    while q:
        k = min(q, top)
        out.append((s, k))
        q -= k
    while r:
        out.append((1, min(r, 16)))
        r -= min(r, 16)
    return out


def single(n, s):
    if n % s == 0 and n // s <= min(16, 255 // s):
        return (s, n // s)
    if n <= 16:
        return (1, n)
    for l in range(16, 0, -1):
        if n % l == 0:
            return (n // l, l)


def emit(items, speed, drums=None):
    """items -> [(text, size in bytes)], dropping settings that are already in force"""
    out, state = [], {}

    def setv(k, v, size=2):
        if state.get(k) != v:
            state[k] = v
            out.append((f'{k} {v}', size))

    def octave(c, idx):
        o = idx if c == 2 else idx + 1
        if state.get('oct') == o:
            return
        if state.get('oct') is not None and o == state['oct'] + 1 and not 1 <= o <= 6:
            out.append(('inc_octave', 1))
        elif state.get('oct') is not None and o == state['oct'] - 1 and not 1 <= o <= 6:
            out.append(('dec_octave', 1))
        else:
            near = max(1, min(6, o))
            out.append((f'octave {near}', 1))
            out.extend([('inc_octave', 1)] * (o - near) + [('dec_octave', 1)] * (near - o))
        state['oct'] = o

    for it in items:
        if it[0] == 'loop':
            out.append(('MainLoop', 1))
            state.clear()
        elif it[0] == 'set':
            setv(it[1], it[2])
        elif it[0] == 'rest':
            for s, l in chunks(it[1], speed):
                setv('speed', s)
                out.append((f'rest {l}', 1))
        elif it[0] == 'drum':
            need, parts = len(drums[it[1]][3]), chunks(it[2], speed)
            octave(3, it[1] // 12 if isinstance(it[1], int) else 0)
            word = f'note {SEMI[it[1] % 12]},' if isinstance(it[1], int) else it[1]
            if parts[0][0] * parts[0][1] < min(need, it[2]):
                big = min(it[2], 255)
                while big > 1 and single(big, speed) is None or single(big, speed)[0] * single(big, speed)[1] != big:
                    big -= 1
                parts = [single(big, speed)] + (chunks(it[2] - big, speed) if it[2] > big else [])
            for j, (s, l) in enumerate(parts):
                setv('speed', s)
                out.append((f'{word} {l}' if j == 0 else f'rest {l}', 1))
        elif it[0] == 'note':
            _, c, i, n, tied, cutoff = it
            parts = chunks(n, speed) if cutoff == 8 else [single(n, speed)]
            setv('cutoff', cutoff)
            octave(c, i // 12)
            for s, l in parts:
                setv('speed', s)
                if tied:
                    out.append(('tie', 1))
                out.append((f'note {SEMI[i % 12]}, {l}', 1))
                tied = True
    for x, _ in out:
        if x.startswith(('note', 'rest', 'bass', 'snare')) and not 1 <= int(x.split()[-1]) <= 16:
            raise AssertionError(f'bad length: {x}')
    return out


def squeeze(tok, label):
    """replace repeated phrases with music_call and back-to-back repeats with Loop"""
    size = {}
    for a, b in tok:
        size[a] = b
    main, subs = [a for a, _ in tok], []
    size.update({'EndLoop': 1, 'music_ret': 1})
    bytes_of = lambda s: sum(size[x] for x in s)
    barrier = lambda x: x.startswith(('music_call', 'MainLoop', 'EndMainLoop', 'music_end'))
    while len(subs) < 60:
        n, best = len(main), (6, None)
        pre = [0]
        for x in main:
            pre.append(pre[-1] + size[x])
        run = [0] * (n + 1)                            # distance to the next barrier
        for i in range(n - 1, -1, -1):
            run[i] = 0 if barrier(main[i]) else run[i + 1] + 1
        for w in sorted({int(4 * 1.15 ** k) for k in range(40)} & set(range(4, max(5, n // 2 + 1))), reverse=True):
            seen = defaultdict(list)
            for i in range(n - w + 1):
                if run[i] >= w:
                    at = seen[hash(tuple(main[i:i + w]))]
                    if not at or i >= at[-1] + w:
                        at.append(i)
            for at in seen.values():
                k = len(at)
                if k > 1:
                    b = pre[at[0] + w] - pre[at[0]]
                    gain = k * b - (k * 3 + b + 1)
                    if gain > best[0]:
                        best = (gain, (at, w))
        if not best[1]:
            break
        at, w = best[1]
        while True:                                    # grow the phrase while every copy still agrees
            e = [i + w for i in at]
            if e[-1] >= n or any(barrier(main[x]) for x in e) or len({main[x] for x in e}) > 1 or \
                    any(y - x < w + 1 for x, y in zip(at, at[1:])):
                break
            w += 1
        body = main[at[0]:at[0] + w]
        if any(main[i:i + w] != body for i in at):
            break
        name = f'{label}_Part{len(subs) + 1}'
        call = f'music_call {name}'
        size[call] = 3
        subs.append((name, body))
        new, i, at = [], 0, set(at)
        while i < n:
            if i in at:
                new.append(call)
                i += w
            else:
                new.append(main[i])
                i += 1
        main = new

    def loops(s):
        out, i = [], 0
        while i < len(s):
            best = (2, None)
            for w in range(1, min(160, (len(s) - i) // 2) + 1):
                if s[i] != s[i + w] or s[i:i + w] != s[i + w:i + 2 * w]:
                    continue
                if any(x in ('MainLoop', 'EndMainLoop', 'music_end') for x in s[i:i + w]):
                    break
                k = 2
                while k < 255 and s[i + k * w:i + (k + 1) * w] == s[i:i + w]:
                    k += 1
                gain = (k - 1) * bytes_of(s[i:i + w]) - 3
                if gain > best[0]:
                    best = (gain, (w, k))
            if best[1]:
                w, k = best[1]
                size[f'Loop {k}'] = 2
                out += [f'Loop {k}'] + s[i:i + w] + ['EndLoop']
                i += w * k
            else:
                out.append(s[i])
                i += 1
        return out

    main = loops(main)
    subs = [(n, loops(b) + ['music_ret']) for n, b in subs]
    return main, subs, bytes_of(main) + sum(bytes_of(b) for _, b in subs)


def trim_loop(states, pan, loop, total):
    """start the loop as early as the sound allows"""
    if loop is None:
        return None, total
    per = total - loop
    same = lambda t: pan[t] == pan[t + per] and all(ch[t] == ch[t + per] for ch in states)
    while loop > 0 and same(loop - 1):
        loop -= 1
    return loop, loop + per


def write_channel(c, items, loops, label, tab):
    """one channel's items -> (text, size in bytes)"""
    end = [('EndMainLoop', 1)] if loops else [('music_end', 1)]
    raw = {s: emit(items, s, tab.drums) + end for s in range(1, 33)}
    tries = sorted(raw, key=lambda s: sum(b for _, b in raw[s]))[:3]
    name = f'Music_{label}_Ch{c + 1}'
    main, subs, n = min((squeeze(raw[s], name) for s in tries), key=lambda r: r[2])
    blocks = [f'{name}::\n'] + [f'{k}:\n' for k, _ in subs]
    bodies = [main] + [b for _, b in subs]
    return '\n'.join(h + ''.join(f'\t{x}\n' for x in b) for h, b in zip(blocks, bodies)), n


def compile_song(tab, writes, total, loop, label, custom=False):
    warn = Counter()
    states, pan, sweep, soft = chip_states(writes, total)
    loop, total = trim_loop(states, pan, loop, total)
    states, pan = [s[:total] for s in states], pan[:total]
    if sweep:
        warn['hardware pitch sweep is not something the game can do, so it was left out'] += 1
    if soft:
        warn['volume steps inside a note restart the note in the game'] += soft
    enc = Encoder(tab, warn, custom)
    used, text, size = [], [], 0
    for c in range(4):
        if not any(states[c]):
            continue
        items = enc.noise(states[3], pan, loop) if c == 3 else enc.tonal(c, states[c], pan, loop)
        if loop == 0 and items[0] != ('loop',):
            items.insert(0, ('loop',))
        if loop is None:
            while items and items[-1][0] == 'rest':
                items.pop()
        part, n = write_channel(c, items, loop is not None, label, tab)
        size += n
        used.append(c)
        text.append(part)
    if not used:
        raise Problem('The song is empty.')
    return dict(text='\n'.join(text), size=size, channels=used, warn=warn, loop=loop, total=total)


# ---------------------------------------------------------------- putting a song in the repo

def eol_write(path, text, like=None):
    nl = '\r\n' if like and b'\r\n' in Path(like).read_bytes()[:4000] else '\n'
    Path(path).write_bytes(text.replace('\r\n', '\n').replace('\n', nl).encode())


def slot_names(repo):
    t = (Path(repo) / 'src/audio/music1_headers.asm').read_text(encoding='utf-8')
    consts = re.findall(r'^\tconst (MUSIC_\w+)', (Path(repo) / 'src/constants/music_constants.asm').read_text(encoding='utf-8'), re.M)
    rows = re.findall(r'^\tdb BANK\(Music_(\w+)\)(?:[ \t]*; was (\w+))?', t, re.M)
    return [(was or now, now if was else None, k) for (now, was), k in zip(rows, consts)]


def slot_index(slots, name):
    plain = lambda s: s.lower().replace('_', '').replace(' ', '')
    for i, (orig, _, const) in enumerate(slots):
        if plain(name) in (plain(orig), plain(const), plain(const[6:])):
            return i
    raise Problem(f'There is no song slot called {name}. Run "slots" to see them.')


def forget_unused(repo, tab, skip):
    """drop added waves and drums at the end of the tables that no remaining song uses"""
    wave, drum = tab.own_waves, 12
    m = Path(repo) / 'src/audio/music3.asm'
    for f in re.findall(r'^INCLUDE "(audio/music/[^"]+)"', m.read_text(encoding='utf-8'), re.M) if m.exists() else []:
        if Path(f).stem not in skip:
            for c, (ev, _, _) in play_asm(Path(repo) / 'src' / f, tab).items():
                if c == 2:
                    wave = max([wave] + [e['wave'] + 1 for e in ev])
                elif c == 3:
                    drum = max([drum] + [e['op'] + 1 for e in ev if isinstance(e['op'], int)])
    del tab.waves[wave:]
    for k in [k for k in tab.drums if isinstance(k, int) and k >= drum]:
        del tab.drums[k]


def make_bank(repo):
    """third copy of the music driver; every bank that holds songs needs one at the same addresses"""
    a = Path(repo) / 'src/audio'
    if (a / 'music3.asm').exists():
        return
    t = (a / 'music2.asm').read_text(encoding='utf-8')
    t = re.sub(r'^INCLUDE "audio/music/.*\n?', '', t, flags=re.M)
    t = re.sub(r'\bMusic2_', 'Music3_', t)
    t = re.sub(r'^(\w+)_2::', r'\1_3::', t, flags=re.M)
    t = t.replace('NumberOfSongs2', 'NumberOfSongs3').replace('SongBanks2', 'SongBanks3')
    t = t.replace('SongHeaderPointers2', 'SongHeaderPointers3').replace('music2_headers', 'music3_headers')
    t = t.replace('audio/wave_instruments.asm', 'audio/music3_waves.asm')
    t = t.replace('audio/noise_instruments.asm', 'audio/music3_drums.asm')
    eol_write(a / 'music3.asm', '; Copy of the music driver for the bank that holds added songs.\n'
              '; Made by tcgmusic.py. The code must stay identical to music1.asm and music2.asm.\n\n'
              + t.rstrip() + '\n', a / 'music2.asm')
    h = (a / 'music2_headers.asm').read_text(encoding='utf-8')
    h = h[:h.index('SongHeaderPointers2')].replace('NumberOfSongs2', 'NumberOfSongs3').replace('SongBanks2', 'SongBanks3')
    n = len(slot_names(repo))
    h += 'SongHeaderPointers3:\n\ttable_width 2\n' + '\tdw NULL\n' * n + '\tassert_table_length NUM_SONGS\n'
    eol_write(a / 'music3_headers.asm', h, a / 'music2_headers.asm')
    m = Path(repo) / 'src/audio.asm'
    eol_write(m, m.read_text(encoding='utf-8').rstrip() + '\n\nSECTION "Audio 4", ROMX[$4000]\nINCLUDE "audio/music3.asm"\n', m)


def sub_line(text, pattern, new, n):
    """replace the n-th line matching pattern"""
    hits = list(re.finditer(pattern, text, re.M))
    m = hits[n]
    return text[:m.start()] + new + text[m.end():]


def point_slot(repo, index, label, was):
    a = Path(repo) / 'src/audio'
    for k in (1, 2, 3):
        p = a / f'music{k}_headers.asm'
        if p.exists():
            line = f'\tdb BANK(Music_{label})' + (f' ; was {was}' if was else '')
            eol_write(p, sub_line(p.read_text(encoding='utf-8'), r'^\tdb BANK\(.*$', line, index), p)


def added_size(repo, skip=None):
    total = 0
    if not (Path(repo) / 'src/audio/music3.asm').exists():
        return 0
    for f in re.findall(r'^INCLUDE "(audio/music/[^"]+)"', (Path(repo) / 'src/audio/music3.asm').read_text(encoding='utf-8'), re.M):
        t = (Path(repo) / 'src' / f).read_text(encoding='utf-8')
        if Path(f).stem != skip:
            m = re.search(r'^; (\d+) bytes', t, re.M)
            total += int(m[1]) if m else 0
    return total


def drop_song(repo, label):
    a = Path(repo) / 'src/audio'
    h, m = a / 'music3_headers.asm', a / 'music3.asm'
    t = h.read_text(encoding='utf-8')
    t = re.sub(r'^\tdw Music_' + label + '$', '\tdw NULL', t, flags=re.M)
    t = re.sub(r'\nMusic_' + label + r':\n(?:\t.*\n)+', '', t)
    eol_write(h, t, h)
    eol_write(m, re.sub(r'^INCLUDE "audio/music/' + label.lower() + r'\.asm"\n', '', m.read_text(encoding='utf-8'), flags=re.M), m)


def install(repo, slot, label, song, tab):
    slots = slot_names(repo)
    i = slot_index(slots, slot)
    orig, now, const = slots[i]
    if orig == 'Stop':
        raise Problem('The Stop slot means "no music" and has to stay as it is.')
    for s in slots:
        if s[0].lower() == label.lower():
            raise Problem(f'{label} is the name of one of the game\'s own songs. Pick another with --name.')
    a = Path(repo) / 'src/audio'
    spare = BANK_ROOM - added_size(repo, label.lower()) - tab.added_bytes()
    if song['size'] + 9 > spare:
        raise Problem(f'The song needs {song["size"]} bytes and only {max(0, spare)} are left in the added music bank. '
                      'Shorter songs, fewer slides and --game-sounds all save space.')
    make_bank(repo)
    tab.save_added(repo)
    others = [s for s in slots if s[1] == label and s[0] != orig]
    if now and now != label and not [s for s in slots if s[1] == now and s[0] != orig]:
        drop_song(repo, now)
    eol_write(a / 'music' / f'{label.lower()}.asm', song['file'], a / 'music1.asm')
    h, m = a / 'music3_headers.asm', a / 'music3.asm'
    if not others:
        drop_song(repo, label)
    t = h.read_text(encoding='utf-8')
    t = re.sub(r'\nMusic_' + label + r':\n(?:\t.*\n)+', '', t)
    head, tail = t.split('SongHeaderPointers3:')
    tail = sub_line(tail, r'^\tdw .*$', f'\tdw Music_{label}', i)
    mask = sum(1 << c for c in song['channels'])
    tail = tail.rstrip('\n') + f'\n\nMusic_{label}:\n\tdb %{mask:04b}\n' + ''.join(
        f'\tdw Music_{label}_Ch{c + 1}\n' for c in song['channels'])
    eol_write(h, head + 'SongHeaderPointers3:' + tail, h)
    t, inc = m.read_text(encoding='utf-8'), f'INCLUDE "audio/music/{label.lower()}.asm"'
    if inc not in t:
        eol_write(m, t.rstrip('\n') + ('\n' if 'INCLUDE "audio/music/' in t else '\n\n') + inc + '\n', m)
    point_slot(repo, i, label, orig)
    return const, orig, spare - song['size'] - 9


def restore(repo, slot):
    slots = slot_names(repo)
    i = slot_index(slots, slot)
    orig, now, _ = slots[i]
    if not now:
        raise Problem(f'{orig} already has its original song.')
    point_slot(repo, i, orig, None)
    if [s for s in slots if s[1] == now and s[0] != orig]:
        h = Path(repo) / 'src/audio/music3_headers.asm'
        head, tail = h.read_text(encoding='utf-8').split('SongHeaderPointers3:')
        eol_write(h, head + 'SongHeaderPointers3:' + sub_line(tail, r'^\tdw .*$', '\tdw NULL', i), h)
    else:
        drop_song(repo, now)
    return orig, now


# ---------------------------------------------------------------- game songs -> Furnace

def play_asm(path, tab):
    """run a song file the way the driver does -> {channel: (events, loop start, end)}"""
    lines = [l.split(';')[0].rstrip() for l in Path(path).read_text(encoding='utf-8').split('\n')]
    lab, scope = {}, ''
    for i, l in enumerate(lines):
        m = re.match(r'^(\.?\w+):{0,2}$', l)
        if m and not l.startswith('\t'):
            scope = m[1] if m[1][0] != '.' else scope
            lab[m[1]] = lab[(scope if m[1][0] == '.' else '') + m[1]] = i
    out = {}
    for name, i in list(lab.items()):
        m = re.match(r'(Music_\w+?)_Ch([1-4])$', name)
        if not m:
            continue
        c, pc, t, stack, ev = int(m[2]) - 1, i, 0, [], []
        st = dict(oct=0, speed=1, env=0, duty=0, wave=0, cut=8, echo=8, vib=(0, 0), foff=0, pan=0x11)
        # without a MainLoop command the driver goes back to the top of the channel
        mainloop, loop_ev, loop_pc, tie, steps, passes, mark = 0, 0, i, False, 0, [], 0
        val = lambda x: {'TRUE': 1, 'FALSE': 0}.get(x, None) if x in ('TRUE', 'FALSE') else int(x.replace('$', '0x'), 0)
        while True:
            steps += 1
            if steps > 200000 or pc >= len(lines):
                raise Problem(f'{name} never ends.')
            l, pc = lines[pc].strip(), pc + 1
            if not l or l.endswith(':'):
                continue
            op, _, arg = l.partition(' ')
            args = [x.strip() for x in arg.split(',')] if arg else []
            if op in ('note', 'rest') or op in DRUMS:
                n = val(args[-1]) * st['speed']
                e = dict(t=t, n=n, op=op, tie=tie, **st)
                if op == 'note' and c == 3:
                    e['op'] = 12 * st['oct'] + SEMI.index(args[0])
                elif op == 'note':
                    e['idx'] = 12 * st['oct'] + SEMI.index(args[0])
                    nxt = next((x.strip() for x in lines[pc:] if x.strip()), '')
                    if nxt == 'tie':                   # the driver ignores the cutoff right before a tie
                        e['cut'] = 8
                ev.append(e)
                t, tie = t + n, False
            elif op == 'speed':
                st['speed'] = val(args[0])
            elif op == 'octave':
                st['oct'] = val(args[0]) - (c != 2)
            elif op in ('inc_octave', 'dec_octave'):
                st['oct'] += 1 if op[0] == 'i' else -1
            elif op == 'tie':
                tie = True
            elif op == 'stereo_panning':
                st['pan'] = val(args[0]) << 4 | val(args[1])
            elif op == 'MainLoop':
                mainloop = t
                if not passes:
                    loop_ev, loop_pc = len(ev), pc
            elif op == 'EndMainLoop':
                passes.append((mark, len(ev), t))
                if len(passes) == 1:                   # play the loop twice: settings carry over into it
                    mark, pc, first_loop = len(ev), loop_pc, mainloop
                    continue
                (a, b, t1), (_, d, _) = passes

                def shape(es, t0):                     # only what can be heard
                    return [(e['t'] - t0, e['n'], e['op'], e['pan']) if 'idx' not in e else
                            (e['t'] - t0, e['n'], e['idx'], e['pan'], e['tie'], e['foff'], e['cut'],
                             e['echo'] if c == 2 else e['duty'], None if e['tie'] else e['env'],
                             e['wave'] if c == 2 else 0, e['vib'] if e['vib'][1] else 0) for e in es]
                if shape(ev[loop_ev:b], first_loop) == shape(ev[b:d], t1):
                    out[c] = (ev[:b], first_loop, t1)
                else:
                    out[c] = (ev, t1, t)
                break
            elif op == 'music_end':
                out[c] = (ev, None, t)
                break
            elif op == 'Loop':
                stack.append([pc, val(args[0])])
            elif op == 'EndLoop':
                stack[-1][1] -= 1
                if stack[-1][1]:
                    pc = stack[-1][0]
                else:
                    stack.pop()
            elif op == 'music_call':
                stack.append(pc)
                pc = lab[args[0]]
            elif op == 'music_ret':
                pc = stack.pop()
            elif op == 'volume_envelope':
                v, p = val(args[0]), val(args[1])
                st['env'] = v << 4 | (8 | -p if p < 0 else p)
            elif op in ('duty', 'wave', 'echo'):
                st[op] = val(args[0])
            elif op == 'cutoff':
                st['cut'] = val(args[0])
            elif op == 'vibrato_type':
                st['vib'] = (val(args[0]), st['vib'][1])
            elif op == 'vibrato_delay':
                st['vib'] = (st['vib'][0], val(args[0]))
            elif op == 'frequency_offset':
                v = val(args[0])
                st['foff'] = v if v >= 0 else v + 1
            else:
                raise Problem(f'{Path(path).name}: I do not know the command "{l}".')
    return out


class FurWriter:
    """just enough of the Furnace 0.6.8 file format for one Game Boy song"""
    VER = 232

    def __init__(self, tab):
        self.tab, self.ins, self.keys, self.order = tab, [], {}, {}

    @staticmethod
    def block(i, d):
        return i + struct.pack('<I', len(d)) + d

    def instrument(self, key):
        if key in self.keys:
            return self.keys[key]
        kind, macros, seq, flags = key[0], [], b'', 2
        mac = lambda code, v, loop=255, rel=255, size=0, rl=0: macros.append(
            bytes([code, len(v), loop, rel, 0, size << 6 | rl | 1, 0, 1]) + b''.join(
                struct.pack({0: '<B', 1: '<b', 3: '<i'}[size], x) for x in v))
        length = 64
        if kind == 'drum':
            n41, env, n44, polys = self.tab.drums[key[1]]
            table = [0] + [h << 4 | l for h in range(15, 0, -1) for l in (7, 6, 5, 4)] + list(range(7, -1, -1))
            per = [noise_period(x) for x in table]
            idx = []
            for p in polys:
                at = [i for i in range(1, len(table)) if per[i] == noise_period(p)]
                v = (at[0] - 24) ^ 0x40000000
                idx.append(v - (1 << 32) if v >= 1 << 31 else v)
            mac(2, [0])
            mac(1, idx, size=3)
            seq = struct.pack('<BHBH', 2, len(polys) - 1, 0, 0x4008)
            length = 64 - (n41 & 63) if n44 & 0x40 else 64
            name = f'Added drum {key[1] - 11}' if isinstance(key[1], int) else {'bass': 'Kick'}.get(key[1], f'Snare {key[1][-1]}')
        elif kind == 'pulse':
            _, duty, env, vib = key
            mac(2, [duty])
            pace = env & 7
            shape = '' if not pace else f' swell {pace}' if env & 8 else f' fade {pace}'
            name = f'{("12.5", "25", "50", "75")[duty]}% vol {env >> 4}{shape}'
        else:
            _, wave, env, echo, vib = key
            vol = {1: 15, 2: 11, 3: 7, 0: 0}
            mac(0, [vol[env >> 5 & 3], vol[echo >> 5 & 3]], rel=0, rl=8)
            mac(3, [wave])
            env, flags = 0xf0, 3
            name = f'Wave {wave} vol {vol[key[2] >> 5 & 3] * 100 // 15}% echo {vol[echo >> 5 & 3] * 100 // 15}%'
        if kind != 'drum' and vib:
            vals, nxt = self.tab.vib[vib[0]]
            head, loop = list(vals), 0
            if nxt is not None:
                loop, head = len(head), head + list(self.tab.vib[nxt][0])
            mac(4, [0] * (vib[1] - 1) + head, loop=vib[1] - 1 + loop, size=1)
            name += f' vibrato {vib[0]}/{vib[1]}'
        feat = lambda c, d: c + struct.pack('<H', len(d)) + d
        gb = bytes([(env & 7) << 5 | (env >> 3 & 1) << 4 | env >> 4, length, flags, len(seq) // 3]) + seq
        d = struct.pack('<HH', self.VER, 2) + feat(b'NA', name.encode() + b'\0') + feat(b'GB', gb)
        d += feat(b'MA', b'\x08\0' + b''.join(macros) + b'\xff') + b'EN\0\0'
        self.keys[key] = len(self.ins)
        self.ins.append(self.block(b'INS2', d))
        return self.keys[key]

    def save(self, path, title, chans, npat, patlen, speeds, comment):
        u = struct.pack
        cols = []
        pats = []
        for c in range(4):
            most = max([len(r.get('fx', [])) for r in chans[c].values()] + [1])
            cols.append(most)
            seen = {}
            for p in range(npat):
                d = b''
                for r in range(patlen):
                    e = chans[c].get(p * patlen + r)
                    if not e:
                        d += b'\0'
                        continue
                    fx, m = e.get('fx', []), (1 if 'note' in e else 0) | (2 if 'ins' in e else 0)
                    b2 = sum(3 << 2 * k for k in range(len(fx)))
                    d += bytes([m | (0x20 if fx else 0)]) + (bytes([b2]) if fx else b'')
                    d += (bytes([e['note']]) if 'note' in e else b'') + (bytes([e['ins']]) if 'ins' in e else b'')
                    d += b''.join(bytes(f) for f in fx)
                if d not in seen:
                    seen[d] = len(seen)
                    pats.append((c, seen[d], self.block(b'PATN', u('<BBH', 0, c, seen[d]) + b'\0' + d + b'\xff')))
                self.order.setdefault(c, []).append(seen[d])
        waves = [self.block(b'WAVE', f'Wave {i}'.encode() + b'\0' + u('<III', 32, 0, 15) + b''.join(u('<I', x) for x in w))
                 for i, w in enumerate(self.tab.waves)]
        flag = self.block(b'FLAG', b'chipType=1\ninvertWave=false\n\0')
        adir = self.block(b'ADIR', u('<I', 0))
        bodies = [flag, adir] + self.ins + waves + [b for _, _, b in pats]
        sp = (speeds + [6] * 16)[:16]

        def info(ptr):
            d = bytes([0, speeds[0], speeds[1 % len(speeds)], 1]) + u('<fHH', HZ, patlen, npat)
            d += bytes([4 * len(speeds) % 256, 16 * len(speeds) % 256]) + u('<HHHI', len(self.ins), len(waves), 0, len(pats))
            d += bytes([4]) + bytes(31) + bytes([64] * 32) + bytes(32) + u('<I', ptr[0]) + bytes(124)
            d += title.encode() + b'\0\0' + u('<f', 440.0)
            d += bytes([0, 0, 2, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1])
            d += b''.join(u('<I', x) for x in ptr[2:])
            d += b''.join(bytes(self.order[c]) for c in range(4)) + bytes(cols) + bytes([3] * 4) + bytes(12)
            d += comment.encode() + b'\0' + u('<f', 1.0)
            ext = [0] * 28
            for i, v in {5: 1, 6: 1, 9: 1, 12: 1, 13: 4, 16: 1, 17: 1, 22: 2, 24: 1}.items():
                ext[i] = v
            d += bytes(ext) + u('<HH', 150, 150) + bytes(6) + b'Game Boy\0' + bytes(5)
            d += u('<fffI', 1.0, 0.0, 0.0, 0) + b'\x01' + bytes(8) + bytes([len(speeds)] + sp) + b'\0'
            return self.block(b'INFO', d + u('<I', ptr[1]) * 3)
        pos = 32 + len(info([0] * len(bodies)))
        ptr = []
        for b in bodies:
            ptr.append(pos)
            pos += len(b)
        raw = b'-Furnace module-' + u('<HHI', self.VER, 0, 32) + bytes(8) + info(ptr) + b''.join(bodies)
        Path(path).write_bytes(zlib.compress(raw))


def to_furnace(src, tab, title, out):
    song = play_asm(src, tab)
    if not song:
        raise Problem(f'{src} has no channels I can read.')
    loops = [(l, e - l) for _, l, e in song.values() if l is not None]
    notes = []
    if loops:
        start = max(max(l for l, _ in loops), max([e for _, l, e in song.values() if l is None] + [0]))
        period = 1
        for _, p in loops:
            period = period * p // gcd(period, p)
        if period > 4 * max(p for _, p in loops):
            period = max(p for _, p in loops)
            notes.append('The channels loop at different lengths, so the repeat is approximate.')
        end = start + period
    else:
        start, end = None, max(e for _, _, e in song.values())
    w = FurWriter(tab)
    ev = [dict() for _ in range(4)]                     # tick -> cell
    for c, (notes_in, lp, stop) in song.items():
        seq = list(notes_in)
        if lp is not None:
            body = [e for e in notes_in if e['t'] >= lp]
            k = 1
            while stop + (k - 1) * (stop - lp) < end:
                seq += [dict(e, t=e['t'] + k * (stop - lp)) for e in body]
                k += 1
        legato, pitch, pan, duty, sounding, held, fresh = None, None, None, None, False, False, not start
        for i, e in enumerate(seq):
            t = e['t']
            if t >= end:
                break
            cell, fx = {}, []
            if t >= (start or 0) and not fresh:          # say everything again where the loop comes back in
                fresh, legato, pitch, pan, duty = True, None, None, None, None
            if e['pan'] != pan:
                pan = e['pan']
                fx.append((0x08, (pan >> 4) * 0xf0 | (pan & 1) * 0x0f))
            tied = e['tie'] and held
            held = e['op'] != 'rest'
            if e['op'] == 'rest' or tied and not sounding:  # a tie after a cut note stays silent
                if sounding or t == start:
                    cell['note'] = 180
                sounding = False
            elif e['op'] in tab.drums:
                cell.update(note=108, ins=w.instrument(('drum', e['op'])))
                sounding = True
            else:
                if tied != legato:
                    legato = tied
                    fx.append((0xea, int(legato)))
                if e['foff'] != pitch:
                    pitch = e['foff']
                    fx.append((0xe5, 0x80 + pitch))
                # table index 0 is the C two octaves below middle C in Furnace's numbering
                cell['note'] = e['idx'] + 72 + 12
                vib = e['vib'] if e['vib'][1] and e['vib'][0] else None
                if not tied:
                    echo, j = e['echo'], i                # the echo level in force when this note first drops
                    while seq[j]['cut'] == 8 and j + 1 < len(seq) and seq[j + 1]['tie']:
                        j += 1
                        echo = seq[j]['echo']
                    key = ('pulse', e['duty'], e['env'], vib) if c < 2 else ('wave', e['wave'], e['env'], echo, vib)
                    cell['ins'] = w.instrument(key)
                    duty = e['duty']
                elif c < 2 and e['duty'] != duty:
                    duty = e['duty']
                    fx.append((0x12, duty))
                sounding = True
                q = (e['n'] * e['cut'] >> 3) & 255
                if e['cut'] < 8 and 0 < q < e['n'] and t + q < end:
                    if c == 2 and q > 1:                  # a released instrument takes one tick to drop
                        q -= 1
                    ev[c][t + q] = dict(note=181 if c == 2 else 180)
                    if c < 2:
                        sounding = False
            if fx:
                cell['fx'] = fx
            if cell:
                ev[c][t] = cell
        if lp is None and stop < end and sounding:
            ev[c].setdefault(stop, dict(note=180))
    # rows: a steady grid when the song allows it, otherwise one speed change per row
    ticks = sorted({0, end} | {t for x in ev for t in x} | ({start} if start else set()))
    speeds = Counter(e['speed'] for ch, _, _ in song.values() for e in ch if e['speed'] > 1)
    grid = None
    for s, _ in speeds.most_common(4):
        off = sorted({0} | {t % s for t in ticks})
        if len(off) <= 8 and (start or 0) % s == 0 and end % s == 0:
            grid = [b - a for a, b in zip(off, off[1:] + [s])]
            break
    if grid:
        row, at, r, t = {}, 0, 0, 0
        while t <= end:
            row[t] = r
            t += grid[r % len(grid)]
            r += 1
        speedfx = {}
    else:
        rows, prev, speedfx, row = [], None, {}, {}
        grid = [max(1, min(255, ticks[1] - ticks[0]))]
        r = 0
        for a, b in zip(ticks, ticks[1:]):
            while a < b:
                row[a] = r
                d = min(255, b - a)
                if d != prev:
                    speedfx[r] = prev = d
                a, r = a + d, r + 1
        row[end] = r
    nrows = row[end]
    base = row[start] if start else 0
    # the loop target has to be the first row of a pattern
    limit = (64 * len(grid) if len(grid) <= 4 else 32 * len(grid))
    sizes = [p for p in range(min(limit, 256), 15, -1) if base % p == 0 and p % len(grid) == 0]
    patlen = next((p for p in sizes if p % (16 * len(grid)) == 0), sizes[0] if sizes else None)
    cells = [{row[t]: x for t, x in e.items() if t < end} for e in ev]
    jump_rows = None
    if patlen is None or nrows / patlen > 255:
        patlen = min(256 - 256 % len(grid), max(16, nrows // 200 + 1))
        patlen += -patlen % len(grid)
        if base:                                         # pad: end the intro with a pattern break
            pad = -base % patlen
            cells = [{(r if r < base else r + pad): x for r, x in e.items()} for e in cells]
            speedfx = {(r if r < base else r + pad): x for r, x in speedfx.items()}
            jump_rows = base - 1
            nrows, base = nrows + pad, base + pad
    npat = -(-nrows // patlen)
    if npat > 255:
        raise Problem('This song is too long for one Furnace file.')

    def add(r, f, where=3):
        cells[where].setdefault(r, {}).setdefault('fx', []).append(f)
    for r, d in speedfx.items():
        add(r, (0x0f, d))
    if speedfx and start is not None:                    # the speed must be right again after the jump
        d = [v for k, v in sorted(speedfx.items()) if k <= base][-1]
        if base not in speedfx:
            add(base, (0x0f, d))
    if jump_rows is not None:
        add(jump_rows, (0x0d, 0))
    add(nrows - 1, (0x0b, base // patlen) if start is not None else (0xff, 0))
    w.save(out, title, cells, npat, patlen, grid, 'From the game, converted by tcgmusic.py.')
    return notes


# ---------------------------------------------------------------- command line

def camel(s):
    s = ''.join(w[:1].upper() + w[1:] for w in re.findall(r'[A-Za-z0-9]+', s))
    return s if s and s[0].isalpha() else 'Song' + s


def find_repo(given):
    for p in ([Path(given)] if given else [Path.cwd(), *Path.cwd().parents, *Path(__file__).resolve().parents]):
        if (p / 'src/audio/music1.asm').exists():
            return p
    raise Problem('Tell me where your poketcg repo is with --repo "path\\to\\poketcg".')


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('action', choices=['to-game', 'to-furnace', 'slots', 'restore'])
    ap.add_argument('song', nargs='?')
    ap.add_argument('--repo')
    ap.add_argument('--slot')
    ap.add_argument('--name')
    ap.add_argument('--furnace')
    ap.add_argument('--game-sounds', action='store_true', help='only use the waves and drums the game already has')
    ap.add_argument('-o', '--out')
    a = ap.parse_args(argv)
    repo = find_repo(a.repo)
    if a.action == 'slots':
        for orig, now, const in slot_names(repo):
            if orig != 'Stop':
                print(f'{orig:16}{const:24}{"now plays " + now if now else "empty" if orig.startswith("Unused") else ""}'.rstrip())
        return
    if not a.song:
        raise Problem('Which song?')
    if a.action == 'restore':
        orig, now = restore(repo, a.song)
        print(f'{orig} is back to the original. {now.lower()}.asm is still in src/audio/music if you want it.')
        return
    tab = Tables(repo)
    if a.action == 'to-furnace':
        folder = repo / 'src/audio/music'
        files = sorted(folder.glob('*.asm')) if a.song.lower() == 'all' else [folder / f'{a.song.lower()}.asm']
        if not files[0].exists():
            raise Problem(f'There is no {files[0].name}. Songs: ' + ', '.join(f.stem for f in sorted(folder.glob('*.asm'))))
        out = Path(a.out or '.')
        if len(files) > 1 or out.is_dir() or not out.suffix:
            out.mkdir(parents=True, exist_ok=True)
        for f in files:
            m = re.search(r'^Music_(\w+?)_Ch\d', f.read_text(encoding='utf-8'), re.M)
            title = m[1] if m else f.stem
            dest = out / f'{title}.fur' if out.is_dir() else out
            for n in to_furnace(f, tab, title, dest):
                print(f'{title}: {n}')
            print(f'Wrote {dest}')
        return
    src = Path(a.song)
    if not src.exists():
        raise Problem(f'I cannot find {src}.')
    label = camel(a.name or src.stem)
    writes, total, loop = read_song(src, a.furnace)
    if a.slot:
        slots = slot_names(repo)
        now = slots[slot_index(slots, a.slot)][1]
        alone = now and sum(s[1] == now for s in slots) == 1
        forget_unused(repo, tab, {label.lower()} | ({now.lower()} if alone else set()))
    had = len(tab.waves), len(tab.drums)
    song = compile_song(tab, writes, total, loop, label, bool(a.slot) and not a.game_sounds)
    new = [f'{n} new {w}{"s" * (n > 1)}' for n, w in ((len(tab.waves) - had[0], 'wave'), (len(tab.drums) - had[1], 'drum')) if n]
    song['file'] = (f'; {src.stem}, converted from Furnace by tcgmusic.py\n; {song["size"]} bytes\n\n' + song['text'])
    secs = song['total'] / HZ
    print(f'{label}: {secs:.0f} seconds, {song["size"]} bytes, channels {", ".join(str(c + 1) for c in song["channels"])}, '
          + ('plays once' if song['loop'] is None else 'loops'))
    if new:
        print(f'  Added {" and ".join(new)} to the added bank.')
    for w, n in song['warn'].items():
        print(f'  Note: {w}' + (f' ({n} times)' if n > 1 else '') + '.')
    if a.slot:
        const, orig, left = install(repo, a.slot, label, song, tab)
        print(f'Installed in the {orig} slot. Use {const} in the code to play it. {left} bytes left for more songs.')
    else:
        dest = Path(a.out) if a.out else src.with_suffix('.asm')
        dest.write_text(song['file'], encoding='utf-8')
        print(f'Wrote {dest}. Add --slot to put it in the game.')


if __name__ == '__main__':
    try:
        main()
    except Problem as e:
        sys.exit(f'Error: {e}')
