"""Turn a MuseScore or MusicXML score into a song for the game, and into a Furnace file.

  python score2game.py "My Song.mscz"                       writes My Song.asm and My Song.fur to Songs
  python score2game.py "My Song.mscz" --like DuelTheme1     with the sounds that song uses most
  python score2game.py "My Song.mscz" --slot Unused14       and puts it in the game

Notes, rhythm, tempo, repeats, ties, slurs, staccato, dynamics and grace notes come from the score.
See README.md in this folder for how to choose sounds.
"""
import argparse
import json
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from fractions import Fraction as F
from functools import reduce
from math import gcd
from pathlib import Path

sys.path.insert(1, str(Path(__file__).resolve().parents[1]))          # tcgmusic.py is in tools/
import tcgmusic as M  # noqa: E402
import tcgscore as S  # noqa: E402

STEP = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
LOW = (36, 36, 24)                                       # MIDI pitch of each channel's first note
CHANNEL = ['Pulse 1', 'Pulse 2', 'Wave', 'Drums']
# volume out of 15 for the pulse channels. The wave channel only has loud, half and quarter.
DYNAMIC = {'pppp': 2, 'ppp': 2, 'pp': 3, 'p': 5, 'mp': 7, 'mf': 9, 'f': 11, 'sf': 11, 'sfz': 12, 'fz': 11, 'ff': 13, 'fff': 15, 'ffff': 15}
# General MIDI drums -> the game's six
GM = {35: 'bass', 36: 'bass', 37: 'snare1', 38: 'snare1', 39: 'snare1', 40: 'snare2', 42: 'snare3', 44: 'snare3', 46: 'snare4',
      49: 'snare5', 57: 'snare5', 55: 'snare5', 52: 'snare5', 51: 'snare3', 53: 'snare3', 59: 'snare3', 54: 'snare3', 69: 'snare3',
      70: 'snare3', 41: 'bass', 43: 'bass', 45: 'snare2', 47: 'snare2', 48: 'snare2', 50: 'snare2'}
ORDER = ['bass', 'snare1', 'snare2', 'snare5', 'snare4', 'snare3']   # which drum wins when two land together
COMMAND = re.compile(r'^(duty|volume_envelope|vibrato_type|vibrato_delay|wave|cutoff|echo|frequency_offset)\s+'
                     r'(-?\d+|\$[0-9a-f]+)(?:\s*,\s*(-?\d+))?$', re.I)


def sound(name, c):
    """settings for one of the named sounds"""
    if c == 2:
        w = S.WAVE.index(name) if name in S.WAVE else 1
        return dict(wave=w, volume_envelope=(2, 0), vibrato_type=0, vibrato_delay=0, cutoff=8, echo=0, frequency_offset=0)
    pluck = name.startswith('Pluck')
    duty = next((i for i, d in enumerate(S.PULSE) if name.endswith(' ' + d)), 2)
    return dict(duty=duty, volume_envelope=(9, 4) if pluck else (10 if c == 0 else 8, 0), vibrato_type=0 if pluck else 8,
                vibrato_delay=0 if pluck else 20, cutoff=8, frequency_offset=0)


def sound_named(text, c):
    for n in S.PRESET:
        if n != 'TCG drums' and n.lower() in text.lower() and (n in S.WAVE) == (c == 2):
            return n


def like(song, tab, repo):
    """the settings each channel of a song uses most"""
    path = repo / 'src/audio/music' / f'{song.lower()}.asm'
    if not path.exists():
        raise M.Problem(f'There is no song called {song}.')
    out = {}
    for c, (ev, _, _) in M.play_asm(path, tab).items():
        use = Counter()
        for e in ev:
            if c < 3 and e['op'] != 'rest' and not e['tie'] and S.level(e, c) > 4:
                use[e['duty'], e['wave'], e['env'], e['vib'], e['cut'], e['echo']] += e['n']
        if use:
            (duty, wave, env, vib, cut, echo), _ = use.most_common(1)[0]
            fade = env & 7
            d = dict(volume_envelope=(env >> 4, -fade if env & 8 else fade), vibrato_type=vib[0], vibrato_delay=vib[1],
                     cutoff=cut, frequency_offset=0)
            d.update(dict(wave=wave, echo=echo) if c == 2 else dict(duty=duty))
            out[c] = d
    return out


# ---------------------------------------------------------------- reading the score

def open_score(path, exe):
    """-> (MusicXML root, the Game Boy sounds picked in MuseScore's mixer, in part order)"""
    kind, mixer = path.suffix.lower(), []
    if kind in ('.mscz', '.mscx'):
        exe = S.find_musescore(exe)
        if not exe:
            raise M.Problem('Opening a MuseScore file needs MuseScore 4, which I did not find. Export the score as '
                            'MusicXML and use that, or add --musescore "path to MuseScore4.exe".')
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / 'score.musicxml'
            try:
                subprocess.run([exe, '-o', str(out), str(path.resolve())], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=180)
            except (OSError, subprocess.TimeoutExpired) as e:
                raise M.Problem(f'MuseScore could not export the score: {e}')
            if not out.exists():
                raise M.Problem('MuseScore could not export the score.')
            root = ET.fromstring(out.read_bytes())
        if kind == '.mscz':
            with zipfile.ZipFile(path) as z:
                score = next(z.read(n) for n in z.namelist() if n.endswith('.mscx')).decode('utf-8')
                mix = json.loads(z.read('audiosettings.json')) if 'audiosettings.json' in z.namelist() else {}
            pick = {str(t.get('partId')): t['in']['resourceMeta'].get('attributes', {}) for t in mix.get('tracks', [])
                    if t.get('in', {}).get('resourceMeta')}
            for pid in re.findall(r'<Part id="(\d+)">', score):
                a = pick.get(pid, {})
                mixer.append(a.get('presetName') if a.get('soundFontName') == S.FONT else None)
        return root, mixer
    if kind == '.mxl':
        with zipfile.ZipFile(path) as z:
            names = [n for n in z.namelist() if n.endswith(('.xml', '.musicxml')) and not n.startswith('META-INF')]
            return ET.fromstring(z.read(names[0])), mixer
    return ET.fromstring(path.read_bytes()), mixer


def play_order(parts):
    """the bars in the order they are played, and where the song goes back to at the end"""
    n = max(len(p) for p in parts)
    fwd, back, volta = [False] * n, [0] * n, [None] * n
    for p in parts:
        on = None
        for i, m in enumerate(p):
            for b in m.findall('barline'):
                e, r = b.find('ending'), b.find('repeat')
                if e is not None and e.get('type') == 'start':
                    on = {int(x) for x in re.findall(r'\d+', e.get('number', '1'))}
                if r is not None:
                    if r.get('direction') == 'forward':
                        fwd[i] = True
                    else:
                        back[i] = int(r.get('times') or 2)
            volta[i] = volta[i] or on
            if any(e.get('type') != 'start' for e in m.findall('barline/ending')):
                on = None
    order, i, start, turn, came = [], 0, 0, 1, 0
    while i < n:
        if fwd[i] and i != start:
            start, turn, came = i, 1, len(order)
        if i == start and turn == 1:
            came = len(order)
        if volta[i] and turn not in volta[i]:
            i += 1
            continue
        order.append(i)
        if back[i] and i == n - 1:
            return order, came
        if back[i] and turn < max([back[i]] + [max(v) for v in volta[i:] if v][:1]):
            turn += 1
            i = start
            continue
        if back[i] or turn > 1 and volta[i] and (i + 1 == n or not volta[i + 1]):
            start, turn = i + 1, 1
        i += 1
    return order, None


class Score:
    """notes of every line of music, with repeats written out, in quarter notes"""
    def __init__(self, root, mixer):
        self.warn, self.tempo, self.parts = Counter(), {}, []
        if root.tag != 'score-partwise':
            raise M.Problem('This is not a MusicXML score I can read (it has to be "score-partwise").')
        heads = {h.get('id'): h for h in root.iter('score-part')}
        raw = [(heads[p.get('id')], p.findall('measure')) for p in root.findall('part')]
        if not raw:
            raise M.Problem('The score has no parts.')
        order, loop = play_order([m for _, m in raw])
        got = [self.read(h, m) for h, m in raw]
        bars = [max(per[i][0] for _, per in got if i < len(per)) for i in range(max(len(m) for _, m in raw))]
        at, pos = [], F(0)
        for i in order:
            at.append(pos)
            pos += bars[i]
        self.end, self.loop = pos, None if loop is None else at[loop]
        for info, per in got:
            notes, marks = [], []
            for a, i in zip(at, order):
                if i < len(per):
                    notes += [dict(n, at=n['at'] + a) for n in per[i][1]]
                    marks += [(x + a, w) for x, w in per[i][2]]
                    for x, bpm in per[i][3]:
                        self.tempo[x + a] = bpm
            self.parts.append(dict(info, notes=notes, marks=marks))
        for p, m in zip(self.parts, mixer):
            p['mixer'] = m

    def read(self, head, measures):
        div, shift, slurs, per = 1, 0, {}, []
        drumkey = {m.get('id'): int(m.findtext('midi-unpitched')) - 1 for m in head.findall('midi-instrument')
                   if m.findtext('midi-unpitched')}
        words = ' / '.join([head.findtext('part-name') or ''] + [x.text or '' for x in head.iter('instrument-name')])
        info = dict(name=head.findtext('part-name') or head.get('id'), words=words, drums=bool(drumkey) or any(
            x.text == '10' for x in head.iter('midi-channel')), mixer=None)
        beats = F(4)
        for m in measures:
            pos, far, notes, marks, tempo, grace, last = F(0), F(0), [], [], [], {}, None
            for x in m:
                if x.tag == 'attributes':
                    div = int(float(x.findtext('divisions') or div))
                    t = x.find('time')
                    if t is not None and t.findtext('beats', '').isdigit():
                        beats = F(4 * int(t.findtext('beats')), int(t.findtext('beat-type')))
                    t = x.find('transpose')
                    if t is not None:
                        shift = int(float(t.findtext('chromatic') or 0)) + 12 * int(t.findtext('octave-change') or 0)
                elif x.tag in ('backup', 'forward'):
                    pos += F(x.findtext('duration')) / div * (1 if x.tag == 'forward' else -1)
                elif x.tag in ('direction', 'sound'):
                    here = pos + F(x.findtext('offset') or 0) / div
                    s = x if x.tag == 'sound' else x.find('sound')
                    if s is not None and s.get('tempo'):
                        tempo.append((here, float(s.get('tempo'))))
                    elif x.find('.//metronome/per-minute') is not None:
                        unit = {'whole': 4, 'half': 2, 'quarter': 1, 'eighth': .5, '16th': .25}.get(x.findtext('.//metronome/beat-unit'), 1)
                        num = re.search(r'[\d.]+', x.findtext('.//metronome/per-minute'))
                        if num:
                            tempo.append((here, float(num[0]) * unit * (1.5 if x.find('.//beat-unit-dot') is not None else 1)))
                    if s is not None and any(s.get(k) for k in ('dacapo', 'dalsegno', 'tocoda')):
                        self.warn['D.C., D.S. and coda jumps are not followed. Use repeat barlines'] += 1
                    marks += [(here, ('text', w.text.strip())) for w in x.iter('words') if w.text]
                    marks += [(here, ('dynamic', d.tag)) for y in x.iter('dynamics') for d in y if d.tag in DYNAMIC]
                elif x.tag == 'note':
                    voice = (x.findtext('staff') or '1', x.findtext('voice') or '1')
                    dur = F(x.findtext('duration') or 0) / div
                    start = last if x.find('chord') is not None else pos
                    if x.find('grace') is None and x.find('chord') is None:
                        last, pos = pos, pos + dur
                    far = max(far, pos)
                    if x.find('rest') is not None or x.find('cue') is not None:
                        continue
                    pitch, un = x.find('pitch'), x.find('unpitched')
                    if info['drums'] or un is not None:
                        info['drums'] = True
                        ins = x.find('instrument')
                        key = drumkey.get(ins.get('id')) if ins is not None else None
                        src, pre = (un, 'display-') if un is not None else (pitch, '')
                        spot = (src.findtext(pre + 'step'), int(src.findtext(pre + 'octave') or 4)) if src is not None else ('C', 5)
                        heads = {(v[0], v[1], v[2]): k for k, v in S.DRUM.items()}
                        p = GM.get(key) or heads.get(spot + (x.findtext('notehead') or 'normal',)) or (
                            'bass' if spot[1] < 5 else 'snare1' if spot == ('C', 5) else 'snare3')
                    else:
                        p = (STEP[pitch.findtext('step')] + int(float(pitch.findtext('alter') or 0)) + 12 * int(pitch.findtext('octave')) + 12
                             + shift)
                    if x.find('grace') is not None:
                        grace.setdefault(voice, []).append(p)
                        continue
                    for s in x.iter('slur'):
                        k = (voice, s.get('number', '1'))
                        if s.get('type') == 'start':
                            slurs[k] = 'new'
                    marks_on = {a.tag for y in x.iter('articulations') for a in y}
                    notes.append(dict(at=start, n=dur, p=p, voice=voice, held=any(t.get('type') == 'stop' for t in x.findall('tie')),
                                      slur=any(k[0] == voice and v == 'on' for k, v in slurs.items()),
                                      grace=grace.pop(voice, []), art=marks_on))
                    for s in x.iter('slur'):
                        k = (voice, s.get('number', '1'))
                        if s.get('type') == 'stop':
                            slurs.pop(k, None)
                    for k in slurs:
                        if k[0] == voice:
                            slurs[k] = 'on'
            per.append((far or beats, notes, marks, tempo))
        return info, per


def lines(part):
    """a part's voices, and the lower notes of its chords, as single lines of music"""
    voices = {}
    for n in part['notes']:
        voices.setdefault(n['voice'], []).append(n)
    out = []
    for v in sorted(voices, key=lambda v: (int(v[0]), v[1])):
        by = {}
        for n in voices[v]:
            by.setdefault(n['at'], []).append(n)
        rows = {}
        for at in sorted(by):
            stack = sorted(by[at], key=lambda n: -n['p'])
            for k, n in enumerate(stack):
                rows.setdefault(k, []).append(n)
        out += [(k, rows[k]) for k in sorted(rows)]
    return out


def middle(notes):
    ps = sorted(n['p'] for n in notes)
    return ps[len(ps) // 2]


def assign(score):
    """-> {channel: (part, notes)}"""
    got, first, extra = {}, [], []
    for p in score.parts:
        if not p['notes']:
            continue
        if p['drums']:
            if 3 in got:
                got[3][1].extend(p['notes'])
            else:
                got[3] = (p, list(p['notes']))
            continue
        for k, r in lines(p):
            (extra if k else first).append((p, r))
    for c, name in enumerate([r'(pulse|square)\s*(wave\s*)?(channel\s*)?1', r'(pulse|square)\s*(wave\s*)?(channel\s*)?2', r'^wave\b']):
        hit = next((x for x in first if re.search(name, x[0]['name'], re.I)), None)
        if hit:
            got[c] = hit
            first.remove(hit)
    if 2 not in got and first:
        low = min(first, key=lambda x: middle(x[1]))
        free = sum(c not in got for c in (0, 1))
        if len(first) > free or middle(low[1]) < 55 and (len(first) > 1 or got.keys() & {0, 1}):
            got[2] = low
            first.remove(low)
    for pool in (first, extra):
        for x in pool:
            c = next((c for c in (0, 1) if c not in got), None)
            if c is not None:
                got[c] = x
            elif pool is first:
                score.warn[f'the game only has two pulse channels and a wave channel, so "{x[0]["name"]}" was left out'] += 1
            else:
                score.warn['there is no room for some of the chord notes, so they were left out'] += len(x[1])
    return got


# ---------------------------------------------------------------- score time -> game ticks

class Clock:
    def __init__(self, score, beat):
        marks = sorted(score.tempo.items())
        if not marks or marks[0][0] > 0:
            marks.insert(0, (F(0), marks[0][1] if marks else 120.0))
        marks = [m for i, m in enumerate(marks) if i == 0 or m[1] != marks[i - 1][1]]
        ends = [a for a, _ in marks[1:]] + [score.end]
        self.seg, tick, self.said = [], 0, []
        for (a, bpm), b in zip(marks, ends):
            use = Counter(x.denominator for p in score.parts for n in p['notes'] for x in (n['at'],) if a <= x < b)
            need = reduce(lambda x, y: x * y // gcd(x, y), [d for d, k in use.items() if k > .03 * sum(use.values())], 1)
            q = beat or self.quarter(M.HZ * 60 / bpm, need)
            self.seg.append((a, tick, q))
            self.said.append((bpm, M.HZ * 60 / q, q))
            tick += round((b - a) * q)
        self.end = tick

    @staticmethod
    def quarter(want, need):
        """ticks in a quarter note: close to the tempo, and even for the shortest common notes if possible"""
        near = [q for q in range(1, 256) if abs(q - want) <= .04 * want] or [max(1, min(255, round(want)))]
        for d in (need, 4, 1):
            fit = [q for q in near if q % d == 0]
            if fit and (d == 1 or d <= need):
                return min(fit, key=lambda q: abs(q - want))

    def at(self, x):
        a, t, q = [s for s in self.seg if s[0] <= x][-1]
        return t + int((x - a) * q + F(1, 2))

    def q_at(self, x):
        return [s for s in self.seg if s[0] <= x][-1][2]


# ---------------------------------------------------------------- writing the channels

def text(v):
    return f'{v[0]}, {v[1]}' if isinstance(v, tuple) else str(v)


def write_tonal(c, part, notes, now, score, clock, tab):
    loop = None if score.loop is None else clock.at(score.loop)
    merged = []
    for n in notes:
        if merged and n['held'] and merged[-1]['p'] == n['p'] and merged[-1]['at'] + merged[-1]['n'] == n['at']:
            merged[-1]['n'] += n['n']
        else:
            merged.append(dict(n))
    top, moved = LOW[c] + len(tab.pitch) - 1, 0
    marks, now, loud = sorted(part['marks'], key=lambda m: m[0]), dict(now), None
    items, t, k, opened = [], 0, 0, loop is None

    def until(b):                                        # silence up to tick b, with the repeat mark in the right place
        nonlocal t, opened
        if not opened and t <= loop <= b:
            if loop > t:
                items.append(('rest', loop - t))
            items.append(('loop',))
            t, opened = loop, True
        if b > t:
            items.append(('rest', b - t))
            t = b
    for i, n in enumerate(merged):
        while k < len(marks) and marks[k][0] <= n['at']:
            kind, v = marks[k][1]
            k += 1
            if kind == 'dynamic':
                loud = DYNAMIC[v]
                continue
            name, cmd = sound_named(v, c), COMMAND.match(v)
            if name:
                now = sound(name, c)
            elif cmd:
                key, num = cmd[1].lower(), lambda s: int(s.replace('$', '0x'), 0)
                if key in now:
                    now[key] = (num(cmd[2]), int(cmd[3] or 0)) if key == 'volume_envelope' else num(cmd[2])
                    loud = None if key == 'volume_envelope' else loud
        a, b = clock.at(n['at']), clock.at(n['at'] + n['n'])
        if i + 1 < len(merged):
            b = min(b, clock.at(merged[i + 1]['at']))
        if b <= a:
            score.warn['some notes are too short for the game to play, so they were left out'] += 1
            continue
        until(a)
        cfg = dict(now)
        v, fade = cfg['volume_envelope']
        if loud is not None:
            v = loud if c < 2 else 2 if loud >= 9 else 4 if loud >= 5 else 6
        if 'accent' in n['art'] or 'strong-accent' in n['art']:
            v = min(15, v + 3) if c < 2 else 2
        cfg['volume_envelope'] = (v, fade)
        cut = cfg.pop('cutoff')
        cut = 2 if 'staccatissimo' in n['art'] else 4 if 'staccato' in n['art'] else 8 if 'tenuto' in n['art'] else cut
        if c == 2 and cut < 8 and n['art'] & {'staccato', 'staccatissimo'}:
            cfg['echo'] = 0
        pitches, g = [n['p']], n['grace'][-4:]
        if g:
            each = max(1, min(round(clock.q_at(n['at']) / 12), (b - a) // (2 * len(g))))
            if (b - a) > each * len(g):
                pitches = g + pitches
        last = merged[i - 1] if i else None
        tied = bool(n['slur'] and last and clock.at(last['at'] + last['n']) >= a)
        if not tied:
            items.extend(('set', key, text(val)) for key, val in cfg.items())
            items.append(('set', 'stereo_panning', 'TRUE, TRUE'))
        for j, p in enumerate(pitches):
            e = b if j == len(pitches) - 1 else t + each
            while p < LOW[c]:
                p, moved = p + 12, moved + 1
            while p > top:
                p, moved = p - 12, moved + 1
            if not opened and t < loop < e:                  # a note held over the start of the repeat is played again there
                items.append(('note', c, p - LOW[c], loop - t, tied, 8))
                items.append(('loop',))
                items.extend(('set', key, text(val)) for key, val in cfg.items())
                items.append(('set', 'stereo_panning', 'TRUE, TRUE'))
                t, tied, opened = loop, False, True
            use = cut if j == len(pitches) - 1 and (e - t) * cut // 8 > 0 else 8
            if i + 1 < len(merged) and merged[i + 1]['slur']:
                use = 8
            while use < 8 and e - t > 255:
                items.append(('note', c, p - LOW[c], 192, tied, 8))
                t, tied = t + 192, True
            items.append(('note', c, p - LOW[c], e - t, tied, use))
            t, tied = e, True
    until(clock.end)
    if moved:
        score.warn[f'{CHANNEL[c]} has notes outside the game\'s range, which were moved by octaves'] += moved
    return items


def write_drums(notes, score, clock):
    loop, by = None if score.loop is None else clock.at(score.loop), {}
    for n in notes:
        if not n['held']:
            by.setdefault(clock.at(n['at']), []).append(n['p'])
    lost = sum(len(set(v)) - 1 for v in by.values())
    if lost:
        score.warn['two drums cannot sound together, so the kick, snare or crash was kept'] += lost
    ticks = sorted(set(by) | {0, clock.end} | ({loop} if loop is not None else set()))
    items = []
    for a, b in zip(ticks, ticks[1:]):
        if a == loop:
            items.append(('loop',))
        items.append(('drum', min(by[a], key=ORDER.index), b - a) if a in by else ('rest', b - a))
    return items


def convert(path, tab, repo, label, a):
    root, mixer = open_score(path, a.musescore)
    score = Score(root, mixer)
    got = assign(score)
    if not got:
        raise M.Problem('The score has no notes.')
    if a.loop and score.loop is None:
        score.loop = F(0)
    clock = Clock(score, a.beat)
    style = like(a.like, tab, repo) if a.like else {}
    texts, size, said = [], 0, []
    for c in sorted(got):
        part, notes = got[c]
        if c == 3:
            items = write_drums(notes, score, clock)
            said.append((c, part['name'], ''))
        else:
            name = part['mixer'] if sound_named(part['mixer'] or '', c) else sound_named(part['words'], c)
            pick = name or ('Pulse 50%', 'Pulse 25%', 'Bass saw')[c]
            now = style.get(c) or sound(pick, c)
            items = write_tonal(c, part, notes, now, score, clock, tab)
            said.append((c, part['name'], f'the sound from {a.like}' if c in style else pick))
        if score.loop is None:
            while items and items[-1][0] == 'rest':
                items.pop()
        t, n = M.write_channel(c, items, score.loop is not None, label, tab)
        texts.append(t)
        size += n
    return dict(text='\n'.join(texts), size=size, channels=sorted(got), warn=score.warn, total=clock.end,
                loop=score.loop, said=said, tempo=clock.said)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('score')
    ap.add_argument('--like', metavar='SONG', help="use the sounds of one of the game's songs")
    ap.add_argument('--slot', help='put the song in this slot of the game')
    ap.add_argument('--name')
    ap.add_argument('--loop', action='store_true', help='repeat the whole song when the score has no repeat at the end')
    ap.add_argument('--beat', type=int, help='ticks in a quarter note, instead of the nearest to the tempo')
    ap.add_argument('--repo')
    ap.add_argument('--musescore')
    ap.add_argument('-o', '--out', default=str(Path(__file__).resolve().parent / 'Songs'))
    a = ap.parse_args(argv)
    src, repo = Path(a.score), M.find_repo(a.repo)
    if not src.exists():
        raise M.Problem(f'I cannot find {src}.')
    tab, label = M.Tables(repo), M.camel(a.name or src.stem)
    song = convert(src, tab, repo, label, a)
    song['file'] = f'; {src.stem}, converted from a score by score2game.py\n; {song["size"]} bytes\n\n{song["text"]}'
    print(f'{label}: {song["total"] / M.HZ:.0f} seconds, {song["size"]} bytes, {"plays once" if song["loop"] is None else "loops"}')
    for c, name, kind in song['said']:
        print(f'  {CHANNEL[c]}: {name}' + (f', {kind}' if kind else ''))
    for want, real, q in song['tempo'][:6]:
        print(f'  Tempo: {want:.0f} in the score, {real:.1f} in the game ({q} ticks a beat)')
    for w, n in song['warn'].items():
        print(f'  Note: {w}' + (f' ({n})' if n > 1 else '') + '.')
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    asm = out / f'{src.stem}.asm'
    asm.write_text(song['file'], encoding='utf-8')
    M.to_furnace(asm, tab, src.stem, out / f'{src.stem}.fur')
    print(f'Wrote {asm.name} and {src.stem}.fur to {out.resolve()}')
    if a.slot:
        M.forget_unused(repo, tab, {label.lower()})
        const, orig, left = M.install(repo, a.slot, label, song, tab)
        print(f'Installed in the {orig} slot. Use {const} in the code to play it. {left} bytes left for more songs.')


if __name__ == '__main__':
    try:
        main()
    except M.Problem as e:
        sys.exit(f'Error: {e}')
