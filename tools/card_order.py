#!/usr/bin/env python3
"""Make src/data/card_order.asm: the order in which lists of cards are shown.

    card_order.py          writes the file
    card_order.py --check  fails if the file isn't up to date
    card_order.py --print  lists the cards in order

Energy comes first, then Pokemon in the order of the National Pokedex, then Trainers by name.
An evolution line is always together, at the lowest number in it: Pichu, Pikachu and Raichu are at 25.
All the cards of a Pokemon are together too: Team Aqua's Mightyena and Mightyena, or Lugia and Lugia ex.
Card IDs (card_constants.asm) don't depend on this, so a change here never breaks a save.
"""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "src/data/card_order.asm")

# National Pokedex numbers
DEX = """
1 Bulbasaur 2 Ivysaur 3 Venusaur 4 Charmander 5 Charmeleon 6 Charizard 7 Squirtle 8 Wartortle 9 Blastoise 21 Spearow
22 Fearow 23 Ekans 24 Arbok 25 Pikachu 26 Raichu 27 Sandshrew 28 Sandslash 37 Vulpix 38 Ninetales 39 Jigglypuff
40 Wigglytuff 41 Zubat 42 Golbat 43 Oddish 44 Gloom 45 Vileplume 52 Meowth 53 Persian 54 Psyduck 55 Golduck 58 Growlithe
59 Arcanine 66 Machop 67 Machoke 68 Machamp 72 Tentacool 73 Tentacruel 74 Geodude 75 Graveler 76 Golem 79 Slowpoke
80 Slowbro 81 Magnemite 82 Magneton 84 Doduo 85 Dodrio 88 Grimer 89 Muk 95 Onix 100 Voltorb 101 Electrode 104 Cubone
105 Marowak 106 Hitmonlee 107 Hitmonchan 109 Koffing 110 Weezing 111 Rhyhorn 112 Rhydon 113 Chansey 116 Horsea 117 Seadra
118 Goldeen 119 Seaking 120 Staryu 121 Starmie 123 Scyther 125 Electabuzz 126 Magmar 127 Pinsir 129 Magikarp 130 Gyarados
131 Lapras 132 Ditto 133 Eevee 134 Vaporeon 135 Jolteon 136 Flareon 138 Omanyte 139 Omastar 140 Kabuto 141 Kabutops
142 Aerodactyl 144 Articuno 145 Zapdos 146 Moltres 147 Dratini 148 Dragonair 149 Dragonite 150 Mewtwo 151 Mew
152 Chikorita 153 Bayleef 154 Meganium 155 Cyndaquil 156 Quilava 157 Typhlosion 158 Totodile 159 Croconaw 160 Feraligatr
161 Sentret 162 Furret 169 Crobat 170 Chinchou 171 Lanturn 172 Pichu 173 Cleffa 174 Igglybuff 175 Togepi 176 Togetic
177 Natu 178 Xatu 179 Mareep 180 Flaaffy 181 Ampharos 182 Bellossom 183 Marill 184 Azumarill 196 Espeon 197 Umbreon
198 Murkrow 199 Slowking 202 Wobbuffet 203 Girafarig 204 Pineco 205 Forretress 206 Dunsparce 208 Steelix 212 Scizor
214 Heracross 215 Sneasel 218 Slugma 219 Magcargo 222 Corsola 227 Skarmory 228 Houndour 229 Houndoom 230 Kingdra 231 Phanpy
232 Donphan 236 Tyrogue 237 Hitmontop 238 Smoochum 239 Elekid 240 Magby 241 Miltank 242 Blissey 243 Raikou 244 Entei
245 Suicune 246 Larvitar 247 Pupitar 248 Tyranitar 249 Lugia 250 Ho-Oh 251 Celebi 252 Treecko 253 Grovyle 254 Sceptile
255 Torchic 256 Combusken 257 Blaziken 258 Mudkip 259 Marshtomp 260 Swampert 261 Poochyena 262 Mightyena 263 Zigzagoon
264 Linoone 265 Wurmple 266 Silcoon 267 Beautifly 268 Cascoon 269 Dustox 270 Lotad 271 Lombre 272 Ludicolo 273 Seedot
274 Nuzleaf 275 Shiftry 276 Taillow 277 Swellow 278 Wingull 279 Pelipper 280 Ralts 281 Kirlia 282 Gardevoir 283 Surskit
284 Masquerain 285 Shroomish 286 Breloom 287 Slakoth 288 Vigoroth 289 Slaking 290 Nincada 291 Ninjask 292 Shedinja
293 Whismur 294 Loudred 295 Exploud 296 Makuhita 297 Hariyama 298 Azurill 299 Nosepass 300 Skitty 301 Delcatty 302 Sableye
303 Mawile 304 Aron 305 Lairon 306 Aggron 307 Meditite 308 Medicham 309 Electrike 310 Manectric 311 Plusle 312 Minun
313 Volbeat 314 Illumise 315 Roselia 316 Gulpin 317 Swalot 318 Carvanha 319 Sharpedo 320 Wailmer 321 Wailord 322 Numel
323 Camerupt 324 Torkoal 325 Spoink 326 Grumpig 327 Spinda 328 Trapinch 329 Vibrava 330 Flygon 331 Cacnea 332 Cacturne
333 Swablu 334 Altaria 335 Zangoose 336 Seviper 337 Lunatone 338 Solrock 339 Barboach 340 Whiscash 341 Corphish
342 Crawdaunt 343 Baltoy 344 Claydol 345 Lileep 346 Cradily 347 Anorith 348 Armaldo 349 Feebas 350 Milotic 351 Castform
352 Kecleon 353 Shuppet 354 Banette 355 Duskull 356 Dusclops 357 Tropius 358 Chimecho 359 Absol 360 Wynaut 361 Snorunt
362 Glalie 363 Spheal 364 Sealeo 365 Walrein 366 Clamperl 367 Huntail 368 Gorebyss 369 Relicanth 370 Luvdisc 371 Bagon
372 Shelgon 373 Salamence 374 Beldum 375 Metang 376 Metagross 377 Regirock 378 Regice 379 Registeel 380 Latias 381 Latios
382 Kyogre 383 Groudon 384 Rayquaza 385 Jirachi 386 Deoxys
"""
DEX = {name: int(number) for number, name in re.findall(r"(\d+) (\S+)", DEX)}

# lines that the cards don't show, since a baby is a Basic Pokemon and so is its Evolution
BABIES = {"Pichu": "Pikachu", "Igglybuff": "Jigglypuff", "Elekid": "Electabuzz", "Magby": "Magmar",
          "Azurill": "Marill", "Wynaut": "Wobbuffet"}


def read(*path):
    with open(os.path.join(ROOT, *path), encoding="utf-8") as f:
        return f.read()


def species(name):
    """Team Aqua's Mightyena -> Mightyena"""
    words = name.split()
    if words[-1] == "ex":
        words.pop()
    return words[-1]


def load_cards():
    """(ID, constant, type, name, pre-Evolution's name) of each card, in order of ID"""
    text = {}
    for i in range(1, 30):
        path = os.path.join(ROOT, f"src/text/text{i}.asm")
        if os.path.exists(path):
            text.update(re.findall(r'^(\w+):\n\ttext "([^"]*)"', read(f"src/text/text{i}.asm"), re.M))
    ids = {name: int(number, 16) for name, number in
           re.findall(r"^\tconst (\w+) *; \$([0-9a-f]+)", read("src/constants/card_constants.asm"), re.M)}
    cards = {}
    data = "".join(read(f"src/data/{f}") for f in ("cards.asm", "cards2.asm", "cards3.asm"))
    for block in re.split(r"^(?=\w+:\n\tdb TYPE_)", data, flags=re.M)[1:]:
        const = re.search(r"; sets\n\tdw (\w+)", block)[1]
        name = text[re.search(r"\ttx (\w+) ; name", block)[1]]
        pre = re.search(r"\ttx (\w+) ; pre-evo name", block)
        cards[ids[const]] = (const, re.search(r"db (TYPE_\w+)", block)[1], name, pre and text[pre[1]])
    assert sorted(cards) == list(range(1, len(cards) + 1)), "some card has no data"
    return cards


def count_collectible(cards):
    """the last IDs can be cards that the player can't have, after NUM_CARDS"""
    constants = read("src/constants/card_constants.asm")
    return len(re.findall(r"^\tconst \w+", constants[:constants.index("DEF NUM_CARDS ")], re.M))


def sort_cards(cards):
    collectible = count_collectible(cards)
    parent = dict()
    for _, kind, name, pre in cards.values():
        if "PKMN" not in kind:
            continue
        assert species(name) in DEX, f"no Pokedex number for {name}"
        if pre and species(pre) in DEX:
            parent[species(name)] = species(pre)
    for baby, evolution in BABIES.items():
        parent[evolution] = baby
    # path from the first Pokemon of the line to this one. each step is sorted by number
    def path(mon):
        return (path(parent[mon]) if mon in parent else ()) + (DEX[mon],)
    first = {}
    for mon in DEX:
        line = path(mon)[0]
        first[line] = min(first.get(line, 999), DEX[mon] if mon in parent or mon in parent.values() else line)
    def key(card_id):
        _, kind, name, _ = cards[card_id]
        if card_id > collectible:
            return (3, 0, (), card_id)
        if "PKMN" in kind:
            p = path(species(name))
            return (1, first[p[0]], p, card_id)
        return (0 if "ENERGY" in kind else 2, 0, (), card_id) # these are by ID, which is by name
    return sorted(cards, key=key)


def main():
    cards = load_cards()
    order = sort_cards(cards)
    if "--print" in sys.argv:
        for i in order:
            print(cards[i][2], cards[i][0])
        return
    count = "NUM_ALL_CARDS" if "NUM_ALL_CARDS" in read("src/constants/card_constants.asm") else "NUM_CARDS"
    lines = ["; made by tools/card_order.py", "",
             "; card IDs in the order that lists of cards are shown in: Energy, Pokemon by Pokedex number with each",
             "; evolution line together, and Trainers by name",
             "CardsInOrder:", "\ttable_width 2"]
    collectible = count_collectible(cards)
    lines += [f"\tdw {cards[i][0]}" for i in order[:collectible]]
    lines += [".End ; lists of cards to collect don't have the rest"]
    lines += [f"\tdw {cards[i][0]}" for i in order[collectible:]]
    lines += [f"\tassert_table_length {count}", "", "; position of each card ID in CardsInOrder", "CardOrderPositions:", "\ttable_width 2"]
    position = {card: n for n, card in enumerate(order)}
    lines += [f"\tdw {position[i]:3} ; {cards[i][0]}" for i in sorted(cards)]
    lines += [f"\tassert_table_length {count}", ".End", ""]
    new = "\n".join(lines)
    if "--check" in sys.argv:
        if not os.path.exists(OUT) or read("src/data/card_order.asm") != new:
            sys.exit("src/data/card_order.asm is out of date. Run tools/card_order.py")
        print("card order is up to date")
        return
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(new)
    print(len(order), "cards")


if __name__ == "__main__":
    main()
