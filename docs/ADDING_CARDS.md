# Adding a card

Card IDs are one byte, and this hack uses `$01`–`$f1`. That leaves 13 free (`$f2`–`$fe`).

1. **ID:** add a `const` before `NUM_CARDS` in `src/constants/card_constants.asm`.
2. **Data:** in `src/data/cards.asm`, add a `dw` before the final `NULL` in `CardPointers`
   (same order as the IDs), then the card itself. Copying a similar card is easiest.
   Cards that share a `Name` text count together towards the 4-per-deck limit.
3. **Text:** add names and descriptions to `src/text/text14.asm`, and a `textpointer` for each
   at the end of `src/text/text_offsets.asm`. Keep lines to about 36 characters.
4. **Effect:** add a command list to `src/engine/duel/effect_commands.asm`. Reuse functions from
   `effect_functions.asm` where you can: its ROM bank is nearly full.
5. **Album total:** raise the matching `NUM_CARDS_*` in `src/constants/menu_constants.asm`.
   Keep each set under 60 cards.
6. **Art:** add a 64×48 indexed PNG with exactly 4 colors, ordered light to dark, to
   `src/gfx/cards/`. Include its `.2bpp` and `.pal` under `Card Gfx 12` in `src/gfx.asm`.

Boosters pick cards by set and rarity, so a new card appears in packs automatically.

## Where space came from

| Moved | From bank | To bank |
|---|---|---|
| Decks | `$0c` | `$09` |
| The last texts of `text1.asm` | `$0d` | `$1a` (`text14.asm`) |
| New card art | – | `$3c` |

## Third and fourth attacks

Pokémon have room for two attacks or Pokémon Powers in `data/cards.asm`. For a third or fourth:

1. Add an entry to `data/extra_attacks.asm`: a new `EXTRA_ATTACKS_*` constant, a pointer in
   `ExtraAttackPointers`, and the attacks in the same format as in `data/cards.asm`
   (`no_attack` for an unused slot).
2. In the card, replace the `db 0` after the Pokédex number with that constant.

Fill the slots in order: the overview page only switches to its compact one-row-per-attack
layout when slot 3 is used.

## Types

There are 9 types: Fire, Grass, Lightning, Water, Fighting, Psychic, Metal, Darkness and Colorless.
Use `TYPE_PKMN_DARKNESS` / `TYPE_PKMN_METAL` for the card type, `WR_DARKNESS` / `WR_METAL` for
Weakness and Resistance, and `energy DARKNESS, 1, COLORLESS, 2` style costs. Energy card types are
now $10-$18 and Trainers $20 (bits 4 and 5), and an attack's cost is `ENERGY_COST_LENGTH` (5) bytes.

## Pokémon-ex art

A Pokémon-ex card gets its own copy of the art with an "ex" badge in the corner, so it can be told apart
at a glance. Make it with `python3 tools/add_ex_badge.py src/gfx/cards/<regular>.png src/gfx/cards/<name>ex.png`,
add a `<Name>ExCardGfx` entry at the end of `src/gfx.asm`, and point the card's `gfx` line at it.
