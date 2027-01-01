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
