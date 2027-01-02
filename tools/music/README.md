# Music tools

## Make scores

Double-click `Make scores.bat`. It turns every song in the game into a score with chord names, and puts them in `Scores`:

- `Scores/*.mscz`: MuseScore files that open with the Game Boy sounds. These need MuseScore 4 installed.
- `Scores/MusicXML/*.musicxml`: for any notation program. These don't carry the Game Boy sounds.

To score your own song, drag its `.fur` file onto `Make scores.bat`.

It needs Python 3.8 or later, and installs NumPy if it is missing. Without Windows, run `python tools/music/tcgscore.py`.
Git ignores `Scores`. If you edit a score in MuseScore and run this again, your version is kept as `(edited 1)`.

For your own songs, set what the file doesn't say on the command line:

```
python tools/music/tcgscore.py "My Song.fur" --time 3/4 --beat 36 --intro 2
```

`--beat` is ticks in a quarter note, and `--intro` is the number of bars before the repeat.

## Score to game

Drag a score onto `Score to game.bat`. It can be a MuseScore file (`.mscz`) or MusicXML (`.musicxml`, `.mxl`).
You get two files in `Songs`:

- `.asm`: the song in the game's format.
- `.fur`: the same song for Furnace, to listen to and to fine-tune.

To put it in the game as well, use the command line and build as usual:

```
python tools/music/score2game.py "My Song.mscz" --slot Unused14
```

If you change the `.fur` in Furnace, put that version in the game with `tools/tcgmusic.py to-game` instead.

**Parts.** The game has two pulse channels, one wave channel and one drum channel. Parts called Pulse 1, Pulse 2, Wave
or with a drum staff go to those. Otherwise the lowest part goes to the wave channel and the others to the pulse channels,
from the top down. Each channel plays one note at a time. Lower chord notes go to a free pulse channel, or are left out.

**Repeats.** A repeat barline at the very end makes the song loop from the matching start repeat. Without one the song
plays once; `--loop` makes it loop from the start. Other repeats and first and second endings are written out.

**Sounds.** The first of these that applies is used:

1. Staff text. Write a sound's name, such as `Pluck 25%` or `Flute wave`, where the sound should change.
2. `--like DuelTheme1` uses the settings that song uses most.
3. The Game Boy sound picked for the part in MuseScore's mixer, or in the part's name.

Names: Pulse 50%, Pulse 25%, Pulse 12.5%, Pluck 50%, Pluck 25%, Pluck 12.5%, Bass saw, Bass square, Flute wave, Soft flute,
High sine.

Staff text can also be one of the game's own commands: `duty 1`, `volume_envelope 12, 3`, `vibrato_type 4`,
`vibrato_delay 20`, `wave 2`, `cutoff 6`, `echo 64` or `frequency_offset 1`.

Ties, slurs, staccato, accents, dynamics, grace notes and tempo changes carry over. Hairpins, trills, glissandos,
chord names, D.C. and D.S. don't. Tempos move to the nearest the game can play, which is usually within 4%.

## Sounds

MuseScore doesn't come with these sounds. The tool copies `TCG Game Boy.sf2` to `Documents/MuseScore4/SoundFonts` for you.
If MuseScore is open at the time, restart it. To pick a sound yourself, press F10 for the mixer, click the part's
sound, and choose SoundFonts > TCG Game Boy.

The sounds are made from the game's own waves, vibrato and drums. MuseScore gives each part one sound, so these don't
carry over: tone changes in the middle of a song, fades, and the bass echo. For the exact sound, open the song in
Furnace with `tools/tcgmusic.py to-furnace` (see [Adding music](../../docs/ADDING_MUSIC.md)).

## Chords

`tcgscore.py` picks the chords with the models in `folk_chords.npz`, which were trained on folk tunes. It only knows
plain major and minor chords. Very fast slides become grace notes. The three Match Start sounds are skipped.
