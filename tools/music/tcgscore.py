#!/usr/bin/env python3
"""Turn the game's songs, or your own Furnace songs, into MuseScore scores with chords and Game Boy sounds.

  python tcgscore.py                        every song in the game
  python tcgscore.py DuelTheme1             one song
  python tcgscore.py "My Song.fur"          a Furnace song

Writes MusicXML files to Scores/MusicXML. If MuseScore 4 is installed, it also makes MuseScore
files in Scores that open with the sounds from "TCG Game Boy.sf2", and puts that file in
MuseScore's SoundFonts folder.

The chords come from the chord program made for the Celtic tunes (folk_chords.npz holds its
trained models). It picks each chord together with where it starts and ends.

Needs NumPy (pip install numpy). Furnace songs also need Furnace.
For your own songs: --time 3/4, --beat 28 (ticks in a quarter note) and --intro 2 (bars
before the repeat) set what the file itself does not say.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from collections import Counter
from fractions import Fraction as F
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(1, str(Path(__file__).resolve().parents[1]))          # tcgmusic.py is in tools/
import tcgmusic as M  # noqa: E402

DIV = 24                                   # MusicXML divisions in a quarter note

# song: (ticks in a quarter note, metre, tick where the repeat starts or None, last tick or None)
SONGS = {
    'cardpop': (32, '4/4', 0, 1536), 'challengehall': (30, '4/4', 120, 2280), 'club1': (20, '6/8', 240, 2160),
    'club2': (24, '4/4', 0, 4224), 'club3': (36, '4/4', 0, 3456), 'credits': (26, '4/4', None, None),
    'deckmachine': (30, '4/4', 0, 1200), 'dueltheme1': (28, '4/4', 0, 7840), 'dueltheme2': (18, '12/8', 216, 6480),
    'dueltheme3': (22, '4/4', 0, 9768), 'hallofhonor': (28, '7/8', 392, 3528), 'imakuni': (30, '4/4', 0, 2880),
    'overworld': (14, '12/8', 336, 3696), 'pausemenu': (28, '4/4', 0, 1792), 'pcmainmenu': (28, '4/4', 0, 896),
    'pokemondome': (28, '4/4', 112, 2352), 'ronald': (26, '4/4', 0, 4992), 'titlescreen': (28, '4/4', None, None),
    'boosterpack': (38, '4/4', None, None), 'matchdraw': (24, '4/4', None, None),
    'matchloss': ([0, 20, 40, 60, 81, 102, 124, 146, 170, 198], '3/4', None, None),
    'matchvictory': ([0, 29, 58, 89, 120, 152], '4/4', None, None), 'medal': (30, '4/4', None, None),
}
SWEEPS = ('matchstart1', 'matchstart2', 'matchstart3')     # fast slides, closer to sound effects than to notes
PARTS = ['Pulse 1', 'Pulse 2', 'Wave', 'Drums']
DRUM = {'bass': ('F', 4, 'normal', 36, 'Kick'), 'snare1': ('C', 5, 'normal', 38, 'Snare 1'),
        'snare2': ('C', 5, 'normal', 40, 'Snare 2'), 'snare3': ('G', 5, 'x', 42, 'Short hat'),
        'snare4': ('G', 5, 'circle-x', 46, 'Long hat'), 'snare5': ('A', 5, 'x', 49, 'Crash')}


# sounds in TCG Game Boy.sf2: name -> (bank, program)
FONT = 'TCG Game Boy'
PULSE = ['12.5%', '25%', '50%', '25%']                     # 75% sounds the same as 25%
WAVE = ['Flute wave', 'Bass saw', 'Soft flute', 'High sine', 'Bass square']
PRESET = {'Pulse 50%': (0, 80), 'Pulse 25%': (0, 81), 'Pulse 12.5%': (0, 82), 'Pluck 50%': (0, 83), 'Pluck 25%': (0, 84),
          'Pluck 12.5%': (0, 85), 'Bass saw': (0, 38), 'Bass square': (0, 39), 'Flute wave': (0, 73), 'Soft flute': (0, 74),
          'High sine': (0, 79), 'TCG drums': (128, 0)}


def main_sound(events, c):
    """the sound a channel uses for most of its notes (a score part can only have one)"""
    if c == 3:
        return 'TCG drums'
    use = Counter()
    for e in events:
        if e['op'] != 'rest' and not e['tie'] and level(e, c) > 4:
            if c == 2:
                use[WAVE[e['wave']] if e['wave'] < len(WAVE) else 'Bass saw'] += e['n']
            else:
                fades = e['env'] & 7 and not e['env'] & 8
                use[('Pluck ' if fades else 'Pulse ') + PULSE[e['duty']]] += e['n']
    return use.most_common(1)[0][0] if use else ('Bass saw' if c == 2 else 'Pulse 50%')


# ---------------------------------------------------------------- notes

class Clock:
    """ticks -> 24ths of a quarter note"""
    def __init__(self, quarter):
        self.beats = quarter if isinstance(quarter, list) else None
        self.q = quarter[-1] - quarter[-2] if self.beats else quarter

    def at(self, t):
        if not self.beats:
            return t * DIV / self.q
        b = self.beats
        for i in range(len(b) - 1):
            if t < b[i + 1]:
                return DIV * (i + (t - b[i]) / (b[i + 1] - b[i]))
        return DIV * (len(b) - 1 + (t - b[-1]) / self.q)


def level(e, c):
    if c == 2:
        return {1: 15, 2: 8, 3: 4, 0: 0}[e['env'] >> 5 & 3]
    return max(e['env'] >> 4, 8 if e['env'] & 8 and e['env'] & 7 else 0)


def unroll(events, loop, stop, end):
    out = list(events)
    if loop is not None:
        body, k = [e for e in events if e['t'] >= loop], 1
        while stop + (k - 1) * (stop - loop) < end and stop > loop:
            out += [dict(e, t=e['t'] + k * (stop - loop)) for e in body]
            k += 1
    return [dict(e, n=min(e['n'], end - e['t'])) for e in out if e['t'] < end]


def melody(events, c, step):
    """driver notes -> [start tick, end tick, midi pitch, [grace pitches]]"""
    out, vol = [], 0
    for e in events:
        if e['op'] == 'rest':
            continue
        p = e['idx'] + (24 if c == 2 else 36)
        a, b, v = e['t'], e['t'] + e['n'], level(e, c)
        last = out[-1] if out else None
        joined = last and last[1] == a and last[2] == p
        if joined and (e['tie'] or v <= vol * .6):       # a tie, or the quiet tail of the same note
            last[1] = b
            continue
        out.append([a, b, p, []])
        vol = v
    done = []
    for n in out:
        g = done[-1] if done else None
        # a very short note a step away that slides into a longer one is an ornament
        if g and g[1] == n[0] and g[1] - g[0] <= step * .62 and abs(g[2] - n[2]) <= 2 and g[2] != n[2] \
                and n[1] - n[0] >= 2 * (g[1] - g[0]) and n[0] % step:
            done[-1] = [g[0], n[1], n[2], g[3] + [g[2]]]
        else:
            done.append(n)
    return done


def snap(notes, clock, compound):
    """put note starts and ends on a readable grid, chosen beat by beat"""
    seg = DIV // 2 if compound else DIV
    grids = (12, 6, 4, 3) if compound else (12, 6, 8, 4, 3)
    pts = sorted({clock.at(t) for n in notes for t in n[:2]})
    slack = 1.35 * DIV / clock.q
    where, by = {}, {}
    for x in pts:
        by.setdefault(int((x + slack / 2) // seg), []).append(x)
    for k, xs in by.items():
        err = lambda g: max(abs(x - k * seg - round((x - k * seg) / g) * g) for x in xs)
        g = next((g for g in grids if err(g) <= slack * .8), min(grids, key=err))
        for x in xs:
            where[x] = k * seg + int(round((x - k * seg) / g) * g)
    out = []
    for a, b, p, gr in notes:
        a, b = where[clock.at(a)], where[clock.at(b)]
        if out and out[-1][1] > a:
            out[-1][1] = a
            if out[-1][0] >= a:
                gone = out.pop()                         # too short to write: keep it as a grace note
                gr = gone[3] + [gone[2]] * (gone[2] != p and isinstance(p, int)) + gr
        if b > a:
            out.append([a, b, p, gr])
    return out


def transcribe(path, tab, setup):
    """read a song file into parts of [start, end, pitch, grace notes], in 24ths of a quarter note"""
    quarter, metre, loop, end = setup
    song = M.play_asm(path, tab)
    num, den = map(int, metre.split('/'))
    bar = DIV * 4 * num // den
    clock = Clock(quarter)
    end = end or max(e for _, _, e in song.values())
    compound = den == 8 and num % 3 == 0
    step = clock.q / 4 if not compound else clock.q / 2
    parts, sounds = {}, {}
    for c, (ev, lp, stop) in sorted(song.items()):
        ev = unroll(ev, lp, stop, end)
        sounds[c] = main_sound(ev, c)
        if c < 3:
            parts[c] = snap(melody(ev, c, step), clock, compound)
        else:
            hits = [[e['t'], e['t'] + e['n'], e['op'], []] for e in ev if e['op'] != 'rest']
            hits = snap(hits, clock, compound)
            beat = DIV * 3 // 2 if compound else DIV
            for h, nxt in zip(hits, hits[1:] + [None]):
                h[1] = min(nxt[0] if nxt else 10 ** 9, (h[0] // beat + 1) * beat)
            parts[c] = hits
    last = max([n[1] for p in parts.values() for n in p] + [round(clock.at(end)) if loop is not None else 1])
    bars = -(-last // bar)
    bpm = M.HZ * 60 / clock.q
    return dict(parts=parts, bar=bar, bars=bars, num=num, den=den, compound=compound, bpm=bpm, sounds=sounds,
                repeat=None if loop is None else round(clock.at(loop)) // bar)


# ---------------------------------------------------------------- key

MAJ = [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88]
MIN = [6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17]


def key_scores(notes, a, b):
    """how well each key signature (-5..6 sharps) fits the notes between a and b"""
    w = [0.0] * 12
    for s, e, p, _ in notes:
        d = min(e, b) - max(s, a)
        if d > 0:
            w[p % 12] += min(d, 2 * DIV)
    tot = sum(w)
    if not tot:
        return {k: 0.0 for k in range(-5, 7)}

    def corr(prof, tonic):
        q = [prof[(i - tonic) % 12] for i in range(12)]
        mw, mq = tot / 12, sum(q) / 12
        num = sum((x - mw) * (y - mq) for x, y in zip(w, q))
        den = (sum((x - mw) ** 2 for x in w) * sum((y - mq) ** 2 for y in q)) ** .5
        return num / den if den else 0.0
    return {k: max(corr(MAJ, k * 7 % 12), corr(MIN, (k * 7 + 9) % 12)) for k in range(-5, 7)}


def keys(t):
    """the key signature of every bar: changes only when several bars clearly want another key"""
    notes = [n for c in (0, 1, 2) for n in t['parts'].get(c, [])]
    bar, score = t['bar'], []
    wide = max(1, round(6 * DIV / bar))
    for b in range(t['bars']):
        score.append(key_scores(notes, (b - wide) * bar, (b + wide + 1) * bar))
    ks, cost = range(-5, 7), 2.2
    best, back = {k: score[0][k] for k in ks}, []
    for s in score[1:]:
        top = max(best, key=best.get)
        new, ptr = {}, {}
        for k in ks:
            stay = best[k] >= best[top] - cost
            ptr[k] = k if stay else top
            new[k] = s[k] + (best[k] if stay else best[top] - cost)
        best = new
        back.append(ptr)
    k = max(best, key=best.get)
    out = [k]
    for ptr in reversed(back):
        k = ptr[k]
        out.append(k)
    return out[::-1]


# ---------------------------------------------------------------- chords (NumPy version of the folk chord program)

class Chords:
    LONGEST, N = 8, 24                     # a chord lasts at most 8 half bars; 12 major and 12 minor chords

    def __init__(self, path):
        import numpy
        self.np = np = numpy
        z = np.load(path)
        self.models = [{k.split('|')[1]: z[k].astype(np.float64) for k in z.files if k.startswith(f'{i}|')}
                       for i in range(int(z['count']))]
        self.shape = np.zeros((24, 12))
        for c in range(12):
            self.shape[c, [c, (c + 4) % 12, (c + 7) % 12]] = 1
            self.shape[c + 12, [c, (c + 3) % 12, (c + 7) % 12]] = 1

    def _lstm(self, m, x, layer, back):
        np, s = self.np, f'_l{layer}' + ('_reverse' if back else '')
        wi, wh, b = m['rnn.weight_ih' + s], m['rnn.weight_hh' + s], m['rnn.bias_ih' + s] + m['rnn.bias_hh' + s]
        h = c = np.zeros(96)
        out = np.zeros((len(x), 96))
        sig = lambda v: 1 / (1 + np.exp(-v))
        for t in (range(len(x) - 1, -1, -1) if back else range(len(x))):
            i, f, g, o = np.split(wi @ x[t] + wh @ h + b, 4)
            c = sig(f) * c + sig(i) * np.tanh(g)
            h = sig(o) * np.tanh(c)
            out[t] = h
        return out

    def scores(self, m, x):
        np = self.np
        h = np.maximum(0, x @ m['inp.0.weight'].T + m['inp.0.bias'])
        for layer in (0, 1):
            h = np.hstack([self._lstm(m, h, layer, False), self._lstm(m, h, layer, True)])
        em = h @ m['em.weight'].T + m['em.bias'] + x[:, :48] @ m['skip.weight'].T + m['skip.bias']
        return em, (h @ m['bd.weight'].T + m['bd.bias'])[:, 0]

    def pick(self, x, extra=0.0):
        """best chords and change points over the whole piece; extra is added to the chord scores"""
        np, ms = self.np, self.models
        got = [self.scores(m, x) for m in ms]
        em, bd = sum(a for a, _ in got) / len(ms) + extra, sum(b for _, b in got) / len(ms)
        tr, st, en, dur = (sum(m[k] for m in ms) / len(ms) for k in ('tr', 'st', 'en', 'dur'))
        tr = tr - 1e4 * np.eye(self.N)
        n = len(x)
        cs = np.vstack([np.zeros(self.N), em.cumsum(0)])
        k = (x[:, 56] > .5).astype(int)
        begin, ends, back = [st], [None], [None]
        for j in range(1, n + 1):
            o = np.stack([begin[j - d] + cs[j] - cs[j - d] + dur[k[j - d], d] + (bd[j - d] if j > d else 0)
                          for d in range(1, min(self.LONGEST, j) + 1)])
            ends.append(o.max(0))
            go = ends[j][:, None] + tr
            begin.append(go.max(0))
            back.append((o.argmax(0) + 1, go.argmax(0)))
        c, j, out = int((ends[n] + en).argmax()), n, [0] * n
        while j > 0:
            d = int(back[j][0][c])
            out[j - d:j] = [c] * d
            j -= d
            if j > 0:
                c = int(back[j][1][c])
        return out


def chord_cells(t):
    """the spots where a chord may change: half bars, or the two sides of a 7/8 bar"""
    bar, cells = t['bar'], []
    half = {(4, 4): [0, 48], (3, 4): [0, 48], (12, 8): [0, 36, 72, 108], (6, 8): [0, 36], (7, 8): [0, 48]}
    cuts = half.get((t['num'], t['den']), [0])
    for b in range(t['bars']):
        for a, z in zip(cuts, cuts[1:] + [bar]):
            cells.append((b, b * bar + a, b * bar + z))
    return cells


def find_chords(t, ks, engine, full=.5, weight=None):
    """-> [(position, root pitch class, is minor)]"""
    np = engine.np
    cells, X, top = chord_cells(t), [], []
    per = max(1, sum(1 for c in cells if c[0] == 0))
    tune = t['parts'].get(t.get('tune', 0)) or next(t['parts'][c] for c in (0, 1, 2) if c in t['parts'])
    every = [n for c in (0, 1, 2) for n in t['parts'].get(c, [])]
    low = t['parts'].get(2, [])
    section = 0
    for i, (b, a, z) in enumerate(cells):
        do = ks[b] * 7 % 12
        v, al, ba = np.zeros(12), np.zeros(12), np.zeros(12)
        on, la, lo = np.zeros(12), np.zeros(12), np.zeros(12)
        inside = [(max(s, a), min(e, z), p) for s, e, p, _ in tune if s < z and e > a]
        for s, e, p in inside:
            v[(p - do) % 12] += (e - s) / (z - a)
        for s, e, p, _ in every:
            if s < z and e > a:
                al[(p - do) % 12] += (min(e, z) - max(s, a)) / (z - a)
        for s, e, p, _ in low:
            if s < z and e > a:
                ba[(p - do) % 12] += (min(e, z) - max(s, a)) / (z - a) * (1.5 if s <= a else 1)
        if inside:
            on[(inside[0][2] - do) % 12] = 1
            la[(inside[-1][2] - do) % 12] = 1
            lo[(min(x[2] for x in inside) - do) % 12] = 1
        if al.sum():
            al = al / al.sum()
        if ba.sum():
            ba = ba / ba.sum()
        ph = np.zeros(8)
        ph[section // 2 % 8] = 1
        k = i % per % 2
        ex = [k == 0, k == 1, i == len(cells) - 1, i == 0, i == len(cells) - 1, 0, len(inside) / 3]
        X.append(np.r_[v, on, la, lo, ph, ex])
        top.append((al, ba))
        section += 1
    X = np.array(X, float)
    al, ba = np.array([a for a, _ in top]), np.array([b for _, b in top])
    w_all, w_root = weight or (15.0, 5.0)
    # the tune program only expects a melody; these songs also state their harmony, so let it count
    extra = .5 * X[:, :12] @ engine.shape.T + w_all * al @ engine.shape.T + w_root * np.hstack([ba, ba])
    loud = al.sum(1) > 0
    picked = engine.pick(X, extra)
    out, prev = [], None
    for (b, a, z), c, ok in zip(cells, picked, loud):
        name = ((c + ks[b] * 7) % 12, c >= 12)
        if ok and name != prev:
            out.append((a, *name))
            prev = name
    return out


# ---------------------------------------------------------------- MusicXML

SHARP = [('C', 0), ('C', 1), ('D', 0), ('D', 1), ('E', 0), ('F', 0), ('F', 1), ('G', 0), ('G', 1), ('A', 0), ('A', 1), ('B', 0)]
FLAT = [('C', 0), ('D', -1), ('D', 0), ('E', -1), ('E', 0), ('F', 0), ('G', -1), ('G', 0), ('A', -1), ('A', 0), ('B', -1), ('B', 0)]


def spell(pc, key, into=None):
    """note name for a pitch class that reads naturally in the key; into = the note a grace note slides up to"""
    names = {SHARP[pc], FLAT[pc]}
    if into:
        below = 'CDEFGAB'['CDEFGAB'.index(into[0]) - 1]
        for n in names:
            if n[0] == below:
                return n
    place = lambda n: 'FCGDAEB'.index(n[0]) - 1 + 7 * n[1]          # position on the circle of fifths
    return min(names, key=lambda n: abs(place(n) - key - 2.5))


TYPES = {144: ('whole', 1), 96: ('whole', 0), 72: ('half', 1), 48: ('half', 0), 36: ('quarter', 1), 24: ('quarter', 0), 18: ('eighth', 1),
         12: ('eighth', 0), 9: ('16th', 1), 6: ('16th', 0), 3: ('32nd', 0)}
TRIPLET = {32: ('half', 0), 16: ('quarter', 0), 8: ('eighth', 0), 4: ('16th', 0), 2: ('32nd', 0)}


def split(a, b, bar, compound, straight):
    """cut a duration where the beats are, into lengths that can be written down"""
    out, beat = [], 36 if compound else 24
    while a < b:
        pos, left = a % bar, b - a
        room = min(left, bar - pos)
        sizes = [s for s in sorted(list(TYPES) + ([] if straight else list(TRIPLET)), reverse=True) if s <= room]
        pick = None
        for s in sizes:
            if s in TRIPLET:
                unit = 24 if s <= 8 else 48 if s == 16 else 96
                if pos % (s if s > 2 else 2) or pos // unit != (pos + s - 1) // unit:
                    continue
                if (room % 3 == 0) and pos % 3 == 0:
                    continue
            elif pos % 3:
                continue
            elif s > beat and (pos % beat or (not compound and s in (48,) and pos % 24) or (compound and s % beat)):
                continue
            elif s <= beat and pos % beat + s > beat and not (not compound and s in (24, 36) and pos % 12 == 0 and bar % 24 == 0):
                continue
            elif s in (18, 9) and pos % (s // 3 * 2) not in (0, s // 3 * 2 // 2 * 0) and pos % beat + s != beat:
                continue
            pick = s
            break
        pick = pick or next((s for s in sizes if s in (3, 2, 4)), room)
        out.append((a, pick))
        a += pick
    return out


def part_xml(t, c, ks, chords):
    notes, bar, comp = t['parts'][c], t['bar'], t['compound']
    drums, out = c == 3, []
    pitched = [n[2] for n in notes if not drums]
    bass = pitched and sorted(pitched)[len(pitched) // 2] < 57
    unit = 12 if comp else 24
    trip = {x // unit for n in notes for x in n[:2] if x % 3}
    seq, pos = [], 0
    for a, b, p, g in notes:
        if a > pos:
            seq.append((pos, a, None, []))
        seq.append((a, b, p, g))
        pos = b
    if pos < t['bars'] * bar:
        seq.append((pos, t['bars'] * bar, None, []))
    bits = [[] for _ in range(t['bars'])]
    for a, b, p, g in seq:
        x, cuts = a, []
        while x < b:                                     # bar lines, then the edges of triplet beats
            z = min(b, (x // bar + 1) * bar)
            edges = [e * unit for e in sorted(trip | {k + 1 for k in trip}) if x < e * unit < z]
            for y in edges + [z]:
                cuts += split(x, y, bar, comp, x // unit not in trip)
                x = y
        for j, (s, n) in enumerate(cuts):
            bits[s // bar].append((s, n, p, g if j == 0 else [], j > 0, j < len(cuts) - 1))
    for b in range(t['bars']):
        o = [f'<measure number="{b + 1}">']
        at = {}
        if b == 0 or ks[b] != ks[b - 1] or b == 0:
            key = '' if drums and b else f'<key><fifths>{0 if drums else ks[b]}</fifths></key>'
            first = '' if b else f'<time><beats>{t["num"]}</beats><beat-type>{t["den"]}</beat-type></time>'
            clef = '' if b else ('<clef><sign>percussion</sign><line>2</line></clef>' if drums else
                                 f'<clef><sign>{"F" if bass else "G"}</sign><line>{4 if bass else 2}</line></clef>')
            if key or first:
                o.append(f'<attributes>{"" if b else f"<divisions>{DIV}</divisions>"}{key}{first}{clef}</attributes>')
        if t['repeat'] == b:
            o.append('<barline location="left"><bar-style>heavy-light</bar-style><repeat direction="forward"/></barline>')
        if b == 0 and c == min(t['parts']):
            unit, dot, n = ('quarter', '<beat-unit-dot/>', t['bpm'] / 1.5) if comp else ('quarter', '', t['bpm'])
            o.append(f'<direction placement="above"><direction-type><metronome><beat-unit>{unit}</beat-unit>{dot}'
                     f'<per-minute>{round(n)}</per-minute></metronome></direction-type><sound tempo="{t["bpm"]:.1f}"/></direction>')
        here = [x for x in chords if x[0] // bar == b] if chords else []
        for s, n, p, g, tied, more in bits[b]:
            for pos, root, minor in [x for x in here if s <= x[0] < s + n]:
                r = spell(root, ks[b])
                off = f'<offset>{pos - s}</offset>' if pos > s else ''
                alter = f'<root-alter>{r[1]}</root-alter>' if r[1] else ''
                o.append(f'<harmony><root><root-step>{r[0]}</root-step>{alter}</root>'
                         f'<kind text="{"m" if minor else ""}">{"minor" if minor else "major"}</kind>{off}</harmony>')
            for q in g:
                r = spell(q % 12, ks[b], spell(p % 12, ks[b]) if p - q == 1 else None)
                o.append(f'<note><grace slash="yes"/>{pitch_xml(q, r)}<voice>1</voice><type>eighth</type></note>')
            if p is None and n == bar and len(bits[b]) == 1:
                o.append(f'<note><rest measure="yes"/><duration>{n}</duration><voice>1</voice></note>')
                continue
            kind, dots = TYPES.get(n) or TRIPLET.get(n) or ('16th', 0)
            three = n in TRIPLET
            x = ['<note>']
            if p is None:
                x.append('<rest/>')
            elif drums:
                d = DRUM.get(p, ('E', 5, 'x', 39, 'Added drum'))
                x.append(f'<unpitched><display-step>{d[0]}</display-step><display-octave>{d[1]}</display-octave></unpitched>')
            else:
                x.append(pitch_xml(p, spell(p % 12, ks[b])))
            x.append(f'<duration>{n}</duration>')
            if p is not None and not drums:
                x.append('<tie type="stop"/>' * tied + '<tie type="start"/>' * more)
            if drums and p is not None:
                x.append(f'<instrument id="P4-I{DRUM.get(p, (0, 0, 0, 39))[3]}"/>')
            x.append(f'<voice>1</voice><type>{kind}</type>' + '<dot/>' * dots)
            if three:
                x.append('<time-modification><actual-notes>3</actual-notes><normal-notes>2</normal-notes></time-modification>')
            if drums and p is not None:
                x.append(f'<stem>up</stem><notehead>{DRUM.get(p, (0, 0, "x"))[2]}</notehead>')
            marks = []
            if p is not None and not drums and (tied or more):
                marks.append('<tied type="stop"/>' * tied + '<tied type="start"/>' * more)
            at[len(o)] = (s, n, three)
            x.append('@@' + ''.join(marks) + '@@')
            x.append('</note>')
            o.append(''.join(x))
        # triplet brackets: one for each group that fills its beat (or two)
        group, size = [], 0
        for i in sorted(at):
            s, n, three = at[i]
            tag = ''
            if three:
                if not group:
                    tag, size = '<tuplet type="start" bracket="yes"/>', 0
                group.append(i)
                size += n
                if size % 24 == 0 or size == 12 and all(at[j][1] <= 8 for j in group) and (comp or (s + n) % 12 == 0):
                    tag += '<tuplet type="stop"/>'
                    group = []
            o[i] = re.sub('@@(.*)@@', lambda m: f'<notations>{m[1]}{tag}</notations>' if m[1] or tag else '', o[i])
        if b == t['bars'] - 1:
            rep = '<repeat direction="backward"/>' if t['repeat'] is not None else ''
            o.append(f'<barline location="right"><bar-style>light-heavy</bar-style>{rep}</barline>')
        out.append('\n'.join(o) + '\n</measure>')
    return '\n'.join(out)


def pitch_xml(p, name):
    octave = (p - name[1]) // 12 - 1
    alter = f'<alter>{name[1]}</alter>' if name[1] else ''
    return f'<pitch><step>{name[0]}</step>{alter}<octave>{octave}</octave></pitch>'


def write_xml(t, title, ks, chords, path, composer=''):
    heads, bodies = [], []
    for c in sorted(t['parts']):
        pid = f'P{c + 1}'
        if c == 3:
            ins = ''.join(f'<score-instrument id="P4-I{d[3]}"><instrument-name>{d[4]}</instrument-name></score-instrument>'
                          for d in DRUM.values())
            ins += '<score-instrument id="P4-I39"><instrument-name>Added drum</instrument-name></score-instrument>'
            ins += ''.join(f'<midi-instrument id="P4-I{n}"><midi-channel>10</midi-channel><midi-unpitched>{n + 1}'
                           f'</midi-unpitched></midi-instrument>' for n in [d[3] for d in DRUM.values()] + [39])
        else:
            prog = PRESET[t['sounds'][c]][1] + 1
            kind = 'synth.tone.sawtooth' if c < 2 else 'pluck.bass.synth'
            ins = (f'<score-instrument id="{pid}-I1"><instrument-name>{t["sounds"][c]}</instrument-name>'
                   f'<instrument-sound>{kind}</instrument-sound></score-instrument>'
                   f'<midi-instrument id="{pid}-I1"><midi-channel>{c + 1}</midi-channel><midi-program>{prog}</midi-program></midi-instrument>')
        heads.append(f'<score-part id="{pid}"><part-name>{PARTS[c]}</part-name>{ins}</score-part>')
        bodies.append(f'<part id="{pid}">\n{part_xml(t, c, ks, chords if c == min(t["parts"]) else None)}\n</part>')
    who = f'<identification><creator type="composer">{escape(composer)}</creator></identification>' if composer else ''
    Path(path).write_text('<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE score-partwise PUBLIC "-//Recordare//DTD MusicXML 3.1 '
                          'Partwise//EN" "http://www.musicxml.org/dtds/partwise.dtd">\n<score-partwise version="3.1">\n'
                          f'<work><work-title>{escape(title)}</work-title></work>{who}\n<part-list>{"".join(heads)}</part-list>\n'
                          + '\n'.join(bodies) + '\n</score-partwise>\n', encoding='utf-8')


# ---------------------------------------------------------------- MuseScore files

def find_musescore(given):
    if given:
        if Path(given).is_file():
            return given
        raise M.Problem(f'There is no MuseScore at {given}.')
    for base in (os.environ.get('ProgramFiles'), os.environ.get('ProgramW6432'), os.environ.get('ProgramFiles(x86)')):
        if base:
            hits = sorted(Path(base).glob('MuseScore*4*/bin/MuseScore4.exe'))
            if hits:
                return str(hits[-1])
    for name in ('MuseScore4', 'mscore4', 'musescore4', 'mscore4portable'):
        if shutil.which(name):
            return shutil.which(name)
    mac = Path('/Applications/MuseScore 4.app/Contents/MacOS/mscore')
    return str(mac) if mac.exists() else None


def documents():
    try:
        import winreg
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r'Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders') as k:
            return Path(os.path.expandvars(winreg.QueryValueEx(k, 'Personal')[0]))
    except (ImportError, OSError):
        return Path.home() / 'Documents'


def install_sounds():
    """copy the sound file to where MuseScore 4 looks for it"""
    src = Path(__file__).resolve().parent / f'{FONT}.sf2'
    if not src.exists():
        print(f'I could not find {FONT}.sf2, so the scores will use MuseScore\'s own sounds.')
        return
    home = documents() / 'MuseScore4'
    dest = home / 'SoundFonts' / src.name
    if dest.exists() and dest.stat().st_size == src.stat().st_size:
        return
    try:
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dest)
        print(f'Added the Game Boy sounds to MuseScore ({dest}).')
    except OSError as e:
        print(f'I could not copy the sounds to {dest.parent} ({e}). Drag {src} onto the MuseScore window instead.')


MARK = b'made by tcgscore'          # MuseScore drops this when it saves, so it shows a score is unedited


def put_in_place(new, dest):
    """move a finished score to its place, keeping any score there that has been edited"""
    if dest.exists():
        try:
            with zipfile.ZipFile(dest) as z:
                edited = z.comment != MARK
        except zipfile.BadZipFile:
            edited = True
        if edited:
            n = 1
            while dest.with_name(f'{dest.stem} (edited {n}).mscz').exists():
                n += 1
            keep = dest.with_name(f'{dest.stem} (edited {n}).mscz')
            os.replace(dest, keep)
            print(f'You had changed {dest.name}, so I kept your version as {keep.name}.')
    os.replace(new, dest)


def choose_sounds(path, sounds):
    """set the mixer of a MuseScore file to the Game Boy sounds"""
    with zipfile.ZipFile(path) as z:
        files = {n: z.read(n) for n in z.namelist()}
    score = next(v for k, v in files.items() if k.endswith('.mscx')).decode('utf-8')
    parts = re.findall(r'<Part id="(\d+)">.*?<Instrument id="([^"]*)"', score, re.S)
    mix = json.loads(files['audiosettings.json'])
    mix['tracks'] = []
    for (part, instrument), name in zip(parts, sounds):
        bank, prog = PRESET[name]
        mix['tracks'].append({
            'partId': part, 'instrumentId': instrument,
            'in': {'resourceMeta': {
                'id': f'{FONT}\\{bank}\\{prog}', 'type': 'fluid_soundfont', 'vendor': 'Fluid', 'hasNativeEditorSupport': False,
                'attributes': {'playbackSetupData': 'undefined', 'soundFontName': FONT, 'presetName': name,
                               'presetBank': str(bank), 'presetProgram': str(prog)}}, 'unitConfiguration': {}},
            'out': {'auxSends': [], 'balance': 0, 'fxChain': {}, 'volumeDb': 0}})
    files['audiosettings.json'] = json.dumps(mix, indent=4).encode('utf-8')
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED) as z:
        z.comment = MARK
        for n, v in files.items():
            z.writestr(n, v)


def make_musescore(exe, made, out):
    """made: [(MusicXML file, sounds)] -> MuseScore files with the right sounds"""
    print('Making MuseScore files...')
    done = 0
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        todo = [(x, tmp / (x.stem + '.mscz'), s) for x, s in made]
        job = tmp / 'job.json'
        job.write_text(json.dumps([{'in': str(x.resolve()), 'out': str(d)} for x, d, _ in todo]), encoding='utf-8')
        try:
            subprocess.run([exe, '-j', str(job)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            print(f'MuseScore did not finish ({e}). You can still open the MusicXML files.')
        for _, d, sounds in todo:
            if d.exists():
                try:
                    choose_sounds(d, sounds)
                    shutil.copyfile(d, out / 'new.tmp')
                    put_in_place(out / 'new.tmp', out / d.name)
                    done += 1
                except OSError as e:
                    print(f'I could not save {d.name}: {e}')
    print(f'{done} of {len(made)} MuseScore files are in {out.resolve()}')


# ---------------------------------------------------------------- command line

def guess_setup(path, tab, a):
    """for songs this file does not know: quarter note = 4 steps at the song's usual speed"""
    song = M.play_asm(path, tab)
    sp = Counter()
    for ev, _, _ in song.values():
        for e in ev:
            sp[e['speed']] += e['n']
    quarter = a.beat or 4 * max((s for s in sp if s > 1), key=sp.get, default=7)
    num, den = map(int, (a.time or '4/4').split('/'))
    loops = [(l, e) for _, l, e in song.values() if l is not None]
    start = max((l for l, _ in loops), default=None)
    if start is not None and a.intro is not None:
        start = round(a.intro * quarter * 4 * num / den)
    return quarter, f'{num}/{den}', start, max((e for _, e in loops), default=None)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('song', nargs='?', default='all')
    ap.add_argument('--repo')
    ap.add_argument('-o', '--out', default=str(Path(__file__).resolve().parent / 'Scores'))
    ap.add_argument('--furnace')
    ap.add_argument('--musescore')
    ap.add_argument('--time')
    ap.add_argument('--beat', type=float)
    ap.add_argument('--intro', type=float)
    a = ap.parse_args(argv)
    repo = M.find_repo(a.repo)
    tab = M.Tables(repo)
    model = Path(__file__).resolve().parent / 'folk_chords.npz'
    if not model.exists():
        raise M.Problem('folk_chords.npz is missing. It has to be in the same folder as this script.')
    try:
        engine = Chords(model)
    except ImportError:
        raise M.Problem('This needs NumPy. Run: pip install numpy')
    exe = find_musescore(a.musescore)
    top = Path(a.out)
    out = top / 'MusicXML'
    out.mkdir(parents=True, exist_ok=True)
    made = []
    folder = repo / 'src/audio/music'
    jobs = []
    if a.song.lower().endswith(('.fur', '.vgm')):
        src = Path(a.song)
        if not src.exists():
            raise M.Problem(f'I cannot find {src}.')
        writes, total, loop = M.read_song(src, a.furnace)
        song = M.compile_song(tab, writes, total, loop, M.camel(src.stem), custom=True)
        tmp = out / (src.stem + '.tmp.asm')
        tmp.write_text(song['text'], encoding='utf-8')
        jobs.append((tmp, src.stem, True))
    else:
        files = sorted(folder.glob('*.asm')) if a.song.lower() == 'all' else [folder / f'{a.song.lower()}.asm']
        if not files[0].exists():
            raise M.Problem(f'There is no {files[0].name}. Songs: ' + ', '.join(f.stem for f in sorted(folder.glob('*.asm'))))
        for f in files:
            m = re.search(r'^Music_(\w+?)_Ch\d', f.read_text(encoding='utf-8'), re.M)
            name = re.sub(r'(?<=[a-z])(?=[A-Z0-9])|(?<=[A-Z])(?=[A-Z][a-z])', ' ', m[1] if m else f.stem)
            jobs.append((f, name.replace(' Of ', ' of ').replace('Tcg ', 'TCG '), False))
    for f, title, mine in jobs:
        if f.stem in SWEEPS:
            print(f'{title}: skipped. It is a fast slide rather than notes.')
            continue
        known = SONGS.get(f.stem) if not (mine or a.time or a.beat or a.intro) else None
        try:
            t = transcribe(f, tab, known or guess_setup(f, tab, a))
        finally:
            if mine:
                f.unlink()
        ks = keys(t)
        chords = find_chords(t, ks, engine)
        write_xml(t, title, ks, chords, out / f'{title}.musicxml')
        made.append((out / f'{title}.musicxml', [t['sounds'][c] for c in sorted(t['parts'])]))
        print(f'{title}: {t["bars"]} bars of {t["num"]}/{t["den"]}, {len(chords)} chords')
    if exe:
        install_sounds()
        make_musescore(exe, made, top)
    else:
        print(f'The scores are in {out.resolve()}. I did not find MuseScore 4, so there are no MuseScore files. '
              'If you have it, add --musescore "path to MuseScore4.exe".')


if __name__ == '__main__':
    try:
        main()
    except M.Problem as e:
        sys.exit(f'Error: {e}')
