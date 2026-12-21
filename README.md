# Pokémon TCG Quickstart

A ROM hack of *Pokémon Trading Card Game* (Game Boy Color, US version) that cuts the
tutorial and adds 12 new cards. It is built on the [pret/poketcg][pret] disassembly.

This is an unofficial fan project, not affiliated with Nintendo, Creatures or The Pokémon Company.
**No ROM is provided here, and please don't upload one.**

**▶ [Open the patcher](https://angrygorrilla.github.io/poketcg/)** to make the game in your browser, at normal or fast speed.

## What's different

**No tutorial.** You walk into the lab, pick a starter deck and you're free to go. The rules
lecture and the forced practice duel are gone. Sam still offers both if you talk to him.

**12 new cards**, found in booster packs and listed at the end of each set in the Card Album.

| Card | Type | HP | Attacks | Set | Rarity |
|---|---|---|---|---|---|
| Scyther Lv17 | Grass | 50 | Razor Edge (GC): 20, +10 on heads | Evolution | ◆ |
| Onix Lv25 | Fighting | 90 | Stone Grip (FF): 20, may paralyze · Cave-in (FFFC): 50 | Evolution | ◆ |
| Drowzee Lv18 | Psychic | 50 | Drowsy Haze (P): 10, may cause sleep · Dream Nibble (PPC): 20, heal 10 | Evolution | ● |
| Growlithe Lv12 | Fire | 60 | Fetch Stick (C): draw a card · Flame Dash (RRC): 30 | Mystery | ◆ |
| Eevee Lv15 | Colorless | 50 | Curious Sniff (C): draw a card · Playful Pounce (CC): 20 | Mystery | ● |
| Lapras Lv27 | Water | 80 | Sea Lullaby (W): sleep · Tidal Wave (WWC): 40 | Laboratory | ★ |
| Voltorb Lv16 | Lightning | 50 | Static Spark (L): 10, may paralyze | Laboratory | ● |
| Snorlax Lv35 | Colorless | 100 | Contagious Yawn (CC): sleep · Belly Flop (CCCC): 40 | Laboratory | ★ |

| Trainer | Effect | Set | Rarity |
|---|---|---|---|
| Field Medic | Remove 1 damage counter from each of your damaged Pokémon | Evolution | ◆ |
| Care Package | Draw until you have 5 cards in hand | Mystery | ◆ |
| Lucky Coins | Flip 3 coins; draw a card for each heads | Mystery | ● |
| Fresh Start | Shuffle your hand into your deck, then draw 5 cards | Laboratory | ● |

![Art for the four new Trainer cards](docs/new-trainers.png)

The Trainers have new art. The Pokémon reuse art already in the game.

## Speed-up (this branch)

The same cards as the `hoenn` branch, with less waiting:

- **Text** prints at least twice as fast at every Message Speed setting. New games start on the fastest
  setting, which is instant. Holding B skips the delay at any speed.
- **Walking** is 2x, or 4x while holding B (it was 2x). Other characters walk at 2x, and trips across the
  world map are 3x.
- **Duel animations**, screen shakes and flashes are 2x. Pauses such as the opponent's thinking time are
  much shorter. In new games, holding B also skips shuffling and drawing animations.
- **Screen fades** take half as long, and fanfares can be cut short with A or B.

Music, the title screen, the credits and characters standing still keep their normal speed. Saves from the
`hoenn` branch work; pick the last Message Speed in the Config menu for instant text.

## Hoenn cards

The start of a third-generation version. So far, 61 cards are replaced with cards from EX Ruby & Sapphire and EX Sandstorm,
and there is a new Metal type with its own Energy card:

| Replaced | With |
|---|---|
| Bulbasaur, Ivysaur, both Venusaur | Treecko, Grovyle, both Sceptile |
| Charmander, Charmeleon, Charizard | Torchic, Combusken, Blaziken |
| Squirtle, Wartortle, Blastoise | Mudkip, Marshtomp, Swampert |
| Abra, Kadabra, Alakazam | Ralts, Kirlia, Gardevoir |
| Spearow, Fearow | Poochyena, Mightyena |
| Caterpie, Metapod, Butterfree | Wurmple, Silcoon, Beautifly |
| Paras, Parasect | Shroomish, Breloom |
| Pidgey, Pidgeotto, Pidgeot Lv40 | Slakoth, Vigoroth, Slaking |
| Pidgeot Lv38 | Nosepass (decks use Slaking instead) |
| Both Meowth, Persian | Both Skitty, Delcatty |
| Clefairy, Clefable | Zigzagoon, Linoone |
| Mankey, Primeape | Makuhita, Hariyama |
| Sandshrew, Sandslash | Phanpy, Donphan |
| Ponyta, Rapidash | Numel, Camerupt |
| Horsea, Seadra | Wailmer, Wailord |
| Geodude, Graveler, Golem | Aron, Lairon, Aggron (Metal) |
| Weedle, Kakuna, Beedrill | Seedot, Nuzleaf, Shiftry |
| Poliwag, Poliwhirl, Poliwrath | Lotad, Lombre, Ludicolo |
| Both Magnemite, both Magneton | Both Electrike, both Manectric |
| Seel, Dewgong | Wingull, Pelipper |
| Doduo, Dodrio | Taillow, Swellow |
| Both Slowpoke, Slowbro | Both Duskull, Dusclops |
| Both Tangela | Volbeat, Illumise |
| Tauros, Pinsir | Zangoose, Seviper |
| (new card) | Metal Energy |

**Metal type:** it has its own icon, deck builder tab and printer label. Metal Energy comes from booster
packs: always in Evolution packs of the Fighting kind, and sometimes wherever packs give random Energy.
The Mudkip & Friends starter deck includes 2. Opponents whose decks have the Aron line now run Metal
Energy in place of some or all of their Fighting Energy, and attach and use it.

Starter decks, opponents' decks, mail and books are updated to match, and computer opponents
can use Water Call, Firestarter, Psy Shadow and Energy Draw. They don't use Swellow's Drive Off.

**The art is a placeholder** (a type symbol, with one dot per evolution stage). To replace it, save a
64x48, 4-color indexed PNG over the file of the same name in `src/gfx/cards/`.

Differences from the printed cards:

- Metal Energy is a basic Energy with no extra effect. In the printed set it was a Special Energy that
  also reduced damage to Metal Pokémon.
- Aggron has no Mega Punch, because a card can only have two attacks or powers.
- Effects that let a player pick a type (Conversion and Shift) only offer the original six.
- Duskull and Dusclops have no Weakness, because theirs is Darkness.
- Volbeat, Illumise and Zangoose have their two attacks but not their Poké-Bodies.
- Shiftry's Feint Attack ignores Weakness and Resistance, but not other effects.
- Random Curse puts all 5 damage counters on the one Defending Pokémon.
- Judgement does 200 damage on two heads, so an effect that prevents damage also stops it.
- Seviper's Extra Poison only does its 20 damage, because there are no Pokémon-ex.
- Surprise picks the card at random and shows it to both players.
- Swellow's Drive Off always brings out the first Benched Pokémon in link duels.
- Darkness Pokémon are Colorless, because the game has no Darkness type.
- There is no Burned condition, so Sceptile's Lizard Poison tops out at Asleep and Poisoned.
- Psy Shadow can't be used on a Pokémon with 20 HP or less, so it never Knocks Out your own Pokémon.
- Energy Burst counts Energy cards, so Double Colorless Energy counts once.
- Swift ignores Weakness and Resistance, but not other effects.
- Numel's Burn Off does 20 damage on heads instead of causing Burned.
- Beautifly has no Withering Dust, because a card can only have two attacks or powers.
- Poké-Bodies and Poké-Powers are both shown as Pokémon Powers, so Muk's Toxic Gas stops both.
- Max Energy Source counts Energy cards too.
- Hariyama and the others with more than one printing use just one or two of them.
- The printed cards have no levels, so the levels are made up (the game needs them).

### Known limits

- Computer opponents don't have the new cards in their decks, and the AI has no logic for
  playing the new Trainers.
- Don't link, trade or Card Pop! with an unmodified game. It doesn't know the new cards.

## Play

**Easiest way:** [open the patcher](https://angrygorrilla.github.io/poketcg/) in your browser and choose your own
original US ROM. The patching happens on your device, with nothing to install or upload. There are two versions
with the same cards:

- [Normal speed](https://angrygorrilla.github.io/poketcg/TCG_Hoenn_Patcher.html) (the `hoenn` branch)
- [Fast](https://angrygorrilla.github.io/poketcg/TCG_Hoenn_Fast_Patcher.html) (the `speedup` branch)
- [Test build: bigger cards](https://angrygorrilla.github.io/poketcg/TCG_BigCards_Test_Patcher.html) (the `bigcards` branch, work in progress)

The site rebuilds itself: each push to `hoenn`, `speedup` or `bigcards` runs the
[Patchers workflow](.github/workflows/patchers.yml). It builds the original game from the untouched `master`
branch (checked against the SHA-1 below), builds all three versions, makes each patcher with
`tools/make_patcher.py`, checks every patch rebuilds its version exactly, and publishes the pages to the
`gh-pages` branch. No game file is stored or uploaded at any point.

Or use a separate patching tool:

1. Get the `.bps` patch for this hack.
2. Apply it to your own copy of the US ROM with a BPS patcher such as Flips or Rom Patcher JS.
   The original's SHA-1 must be `0f8670a583255cff3e5b7ca71b5d7454d928fc48`.

## Build

Install [RGBDS][rgbds] 1.0.4, `make` and a C compiler, then run:

```
make
```

This produces `poketcg_quickstart.gbc`. To make a patch you can share:

```
make bps BASEROM=path/to/original.gbc
```

## Add your own cards

See [docs/ADDING_CARDS.md](docs/ADDING_CARDS.md).

## Credits

Disassembly by [pret][pret] and its contributors.

[pret]: https://github.com/pret/poketcg
[rgbds]: https://github.com/gbdev/rgbds/releases/tag/v1.0.4
