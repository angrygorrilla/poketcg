# Adding a card

Card IDs are one byte, and this hack uses `$01`–`$f0`. That leaves 14 free (`$f1`–`$fe`).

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
