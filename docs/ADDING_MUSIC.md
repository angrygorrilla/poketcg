# Adding music

`tools/tcgmusic.py` converts songs between [Furnace](https://github.com/tildearrow/furnace) (a free Game Boy music
editor) and the game. It needs Python 3.8 or later and Furnace 0.6.8.3.

```
python tools/tcgmusic.py to-game "My Song.fur" --slot Unused14 --furnace path/to/furnace
python tools/tcgmusic.py to-furnace DuelTheme1
python tools/tcgmusic.py slots
python tools/tcgmusic.py restore DuelTheme1
```

- `to-game` writes `src/audio/music/<name>.asm` and points a song slot at it. Build as usual afterwards.
- `to-furnace` opens one of the game's songs (or `all`) in Furnace.
- `slots` lists the slots. Unused14, Unused1b and Unused1e are empty.
- `restore` gives a slot its original song back.

Start from `src/audio/furnace/starter.fur`. It has instruments that match the game's sounds, and the right tempo
(60.235 Hz). Use only the Game Boy chip. Hardware pitch sweep does not carry over.

To hear a song in a new slot, play its constant from `music_constants.asm`, for example `MUSIC_UNUSED_13`, which holds
the demo tune. Nothing in the game plays it yet.

## Where songs go

Banks `Audio 1` and `Audio 2` have about 300 bytes free each, so added songs go in `Audio 4`, which has about 12 KB.
Each music bank needs its own copy of the driver at the same addresses. If you change the code in `music1.asm`,
make the same change in `music2.asm` and `music3.asm`.

New waves and drums go in `music3_waves.asm` and `music3_drums.asm`, which the tool rewrites. The originals are not changed.

## Scores

`tools/music/Make scores.bat` makes MuseScore scores of the game's songs or your own, with chord names.
`tools/music/Score to game.bat` goes the other way: it turns a score into a song for the game, and a Furnace file.
See [Music tools](../tools/music/README.md).
