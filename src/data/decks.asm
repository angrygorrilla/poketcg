DeckPointers::
	table_width 2
	dw UnnamedDeck
	dw UnnamedDeck2
	dw SamsPracticeDeck
	dw PracticePlayerDeck
	dw SamsPracticeDeck
	dw TorchicAndFriendsDeck
	dw TorchicExtraDeck
	dw MudkipAndFriendsDeck
	dw MudkipExtraDeck
	dw TreeckoAndFriendsDeck
	dw TreeckoExtraDeck
	dw LightningAndFireDeck
	dw WaterAndFightingDeck
	dw GrassAndPsychicDeck
	dw LegendaryMoltresDeck
	dw LegendaryZapdosDeck
	dw LegendaryArticunoDeck
	dw LegendaryDragoniteDeck
	dw FirstStrikeDeck
	dw RockCrusherDeck
	dw GoGoRainDanceDeck
	dw ZappingSelfdestructDeck
	dw FlowerPowerDeck
	dw StrangePsyshockDeck
	dw WondersofScienceDeck
	dw FireChargeDeck
	dw ImRonaldDeck
	dw PowerfulRonaldDeck
	dw InvincibleRonaldDeck
	dw LegendaryRonaldDeck
	dw MusclesforBrainsDeck
	dw HeatedBattleDeck
	dw LovetoBattleDeck
	dw ExcavationDeck
	dw BlisteringPokemonDeck
	dw HardPokemonDeck
	dw WaterfrontPokemonDeck
	dw LonelyFriendsDeck
	dw SoundoftheWavesDeck
	dw PikachuDeck
	dw BoomBoomSelfdestructDeck
	dw PowerGeneratorDeck
	dw EtceteraDeck
	dw FlowerGardenDeck
	dw KaleidoscopeDeck
	dw GhostDeck
	dw NapTimeDeck
	dw StrangePowerDeck
	dw FlyinPokemonDeck
	dw LovelyNidoranDeck
	dw PoisonDeck
	dw AngerDeck
	dw FlamethrowerDeck
	dw ReshuffleDeck
	dw ImakuniDeck
	dw NULL
	assert_table_length NUM_VALID_DECKS + 1

UnnamedDeck:
	deck_list_start
	card_item PSYCHIC_ENERGY,         20
	card_item DUSKULL_LV9,            4
	card_item ZIGZAGOON,                4
	card_item MEW_LV8,                 4
	card_item SLAKING,            2
	card_item VIGOROTH,               2
	card_item SLAKOTH,                  4
	card_item MAGNETIC_STORM,            2
	card_item LANETTES_NET_SEARCH,                 2
	card_item STEVENS_ADVICE,           2
	card_item ENERGY_REMOVAL_2,          2
	card_item ENERGY_RESTORE,        2
	card_item ENERGY_SEARCH,           2
	card_item RARE_CANDY,         2
	card_item COPYCAT,  2
	card_item SUPER_SCOOP_UP,                1
	card_item WALLYS_TRAINING,        1
	card_item POTION,                  1
	card_item ENERGY_SWITCH,            1
	deck_list_end

	deck_list_start
	card_item LIGHTNING_ENERGY, 8
	card_item GRASS_ENERGY,     8
	card_item ZAPDOS_LV68,      4
	card_item ELECTRIKE_LV15,   4
	card_item ELECTRODE_LV42,   4
	card_item JOLTEON_LV24,     4
	card_item VOLTORB,          4
	card_item EEVEE,            4
	card_item ILLUMISE,     4
	card_item SCEPTILE_LV64,    4
	card_item TREECKO,        4
	card_item GROVYLE,          4
	card_item RARE_CANDY,  4
	deck_list_end

	deck_list_start
	card_item FIRE_ENERGY,            24
	card_item SLAKING,            4
	card_item TORCHIC,              4
	card_item SLAKOTH,                  4
	card_item GASTLY_LV17,             4
	card_item EEVEE,                   4
	card_item ZANGOOSE,                  4
	card_item ENERGY_SEARCH,           2
	card_item LANETTES_NET_SEARCH,                 2
	card_item DUAL_BALL,             2
	card_item COPYCAT,  2
	card_item RARE_CANDY,         2
	card_item SUPER_SCOOP_UP,                2
	card_item POTION,                  1
	card_item ENERGY_SWITCH,            1
	card_item RARE_CANDY,         4
	; this deck list has 66 cards
	;deck_list_end
	db 0 ; end

	deck_list_start
	card_item PSYCHIC_ENERGY,  4
	card_item FIGHTING_ENERGY, 4
	card_item SEEDOT,          4
	card_item CUBONE,          4
	card_item MAROWAK_LV32,    4
	card_item DRATINI,         4
	card_item DRAGONAIR,       4
	card_item DRAGONITE_LV41,  4
	card_item SKITTY_LV14,     4
	card_item DITTO,           4
	card_item SLAKOTH,          4
	card_item VIGOROTH,       4
	card_item SLAKING,    4
	card_item JIGGLYPUFF_LV13, 4
	card_item RARE_CANDY, 4
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,   10
	card_item LIGHTNING_ENERGY, 12
	card_item GASTLY_LV8,        2
	card_item GASTLY_LV17,       2
	card_item HAUNTER_LV22,      2
	card_item HAUNTER_LV17,      1
	card_item GENGAR,            2
	card_item ELECTABUZZ_LV35,   2
	card_item ELECTABUZZ_LV20,   2
	card_item PIKACHU_LV12,      2
	card_item PIKACHU_LV14,      2
	card_item RAICHU_LV40,       1
	card_item RAICHU_LV45,       2
	card_item ZAPDOS_LV68,       2
	card_item FLYING_PIKACHU,    2
	card_item DRATINI,           4
	card_item DRAGONAIR,         3
	card_item DRAGONITE_LV41,    2
	card_item STEVENS_ADVICE,     1
	card_item RARE_CANDY,   2
	card_item TV_REPORTER,              2
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,   10
	card_item LIGHTNING_ENERGY, 10
	card_item MAKUHITA,            4
	card_item DUSKULL_LV9,      4
	card_item DUSCLOPS,           4
	card_item RALTS,              4
	card_item KIRLIA,           4
	card_item GARDEVOIR,          4
	card_item GASTLY_LV17,       4
	card_item HAUNTER_LV17,      4
	card_item GENGAR,            4
	card_item RARE_CANDY,   4
	deck_list_end

	deck_list_start
	card_item FIRE_ENERGY,     24
	card_item SLAKING,     4
	card_item TORCHIC,       4
	card_item SLAKOTH,           4
	card_item GASTLY_LV17,      4
	card_item HAUNTER_LV17,     4
	card_item RATTATA,          4
	card_item RATICATE,         4
	card_item RARE_CANDY,  4
	card_item SUPER_SCOOP_UP,         2
	card_item POTION,           1
	card_item ENERGY_SWITCH,     1
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,  18
	card_item DARKNESS_ENERGY,  2
	card_item DUSKULL_LV9,     4
	card_item DUSCLOPS,          4
	card_item ZIGZAGOON,         4
	card_item POOCHYENA,          4
	card_item PORYGON,          4
	card_item GASTLY_LV17,      4
	card_item HAUNTER_LV17,     4
	card_item GENGAR,           4
	card_item MEW_LV23,         4
	card_item RARE_CANDY,  4
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY, 22
	card_item DARKNESS_ENERGY, 2
	card_item DUSKULL_LV9,    4
	card_item DUSCLOPS,         4
	card_item ZIGZAGOON,        4
	card_item MEW_LV23,        4
	card_item DROWZEE,         4
	card_item POOCHYENA,         4
	card_item PORYGON,         4
	card_item VENONAT,         4
	card_item VENOMOTH,        4
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,  24
	card_item DUSKULL_LV9,     4
	card_item ZIGZAGOON,         4
	card_item MEW_LV23,         4
	card_item DROWZEE,          4
	card_item HYPNO,            4
	card_item RATTATA,          4
	card_item PORYGON,          4
	card_item RARE_CANDY,  4
	card_item SUPER_SCOOP_UP,         2
	card_item POTION,           1
	card_item ENERGY_SWITCH,     1
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,  24
	card_item MACHAMP,          4
	card_item MACHOKE,          4
	card_item MACHOP,           4
	card_item GASTLY_LV17,      4
	card_item HAUNTER_LV17,     4
	card_item RATTATA,          4
	card_item RARE_CANDY,  4
	card_item LUM_BERRY,         2
	card_item POKEMON_REVERSAL,     2
	card_item SUPER_SCOOP_UP,         2
	card_item POTION,           1
	card_item ENERGY_SWITCH,     1
	deck_list_end

	deck_list_start
	card_item LIGHTNING_ENERGY, 12
	card_item ELECTRODE_LV42,    4
	card_item ELECTABUZZ_LV20,   4
	card_item ELECTRIKE_LV13,    4
	card_item EEVEE,             4
	card_item ZAPDOS_LV40,       4
	card_item JOLTEON_LV29,      4
	card_item FLYING_PIKACHU,    4
	card_item PIKACHU_LV16,      4
	card_item PIKACHU_ALT_LV16,  4
	card_item PIKACHU_LV12,      4
	card_item PIKACHU_LV14,      4
	card_item RAICHU_LV40,       4
	deck_list_end

	deck_list_start
	card_item FIGHTING_ENERGY, 24
	card_item HITMONCHAN,       4
	card_item DIGLETT,          4
	card_item MACHOP,           4
	card_item SKITTY_LV15,      4
	card_item RATTATA,          4
	card_item TAILLOW,            4
	card_item POKENAV,          2
	card_item STRENGTH_CHARM,        2
	card_item LUM_BERRY,         2
	card_item POKEMON_REVERSAL,     2
	card_item SUPER_SCOOP_UP,         2
	card_item POTION,           1
	card_item ENERGY_SWITCH,     1
	deck_list_end

UnnamedDeck2:
	deck_list_start
	card_item FIRE_ENERGY,              4
	card_item GRASS_ENERGY,            20
	card_item KANGASKHAN,               2
	card_item ODDISH,                   4
	card_item GLOOM,                    2
	card_item VILEPLUME,                2
	card_item TREECKO,                4
	card_item GROVYLE,                  3
	card_item TORCHIC,               4
	card_item COMBUSKEN,               3
	card_item BLAZIKEN,                2
	card_item RARE_CANDY,          2
	card_item CHANSEY,                  2
	card_item ENERGY_RESTORE,         2
	card_item STEVENS_ADVICE,            2
	card_item POKEMON_REVERSAL,             2
	card_item DOUBLE_COLORLESS_ENERGY,  2
	; this deck list has 62 cards
	;deck_list_end
	db 0 ; end

	deck_list_start
	card_item FIRE_ENERGY,              4
	card_item GRASS_ENERGY,            20
	card_item KANGASKHAN,               4
	card_item TREECKO,                4
	card_item GROVYLE,                  3
	card_item SCEPTILE_LV67,            2
	card_item TORCHIC,               4
	card_item COMBUSKEN,               3
	card_item BLAZIKEN,                2
	card_item RARE_CANDY,          3
	card_item ELMS_TRAINING_METHOD,           3
	card_item ENERGY_RESTORE,         2
	card_item STEVENS_ADVICE,            2
	card_item POKEMON_REVERSAL,             2
	card_item DOUBLE_COLORLESS_ENERGY,  2
	deck_list_end

	deck_list_start
	card_item PSYCHIC_ENERGY,  4
	card_item FIGHTING_ENERGY, 4
	card_item MEW_LV15,        4
	card_item CUBONE,          4
	card_item MAROWAK_LV32,    4
	card_item DRATINI,         4
	card_item DRAGONAIR,       4
	card_item DRAGONITE_LV41,  4
	card_item SKITTY_LV14,     4
	card_item DITTO,           4
	card_item SLAKOTH,          4
	card_item VIGOROTH,       4
	card_item SLAKING,    4
	card_item JIGGLYPUFF_LV13, 4
	card_item RARE_CANDY, 4
	deck_list_end

	deck_list_start
	card_item GRASS_ENERGY,      24
	card_item ZIGZAGOON,           4
	card_item LINOONE,           4
	card_item WURMPLE,           4
	card_item MYSTERIOUS_FOSSIL,  4
	card_item SCYTHER,            4
	card_item SHROOMISH,              4
	card_item JIGGLYPUFF_LV14,    4
	card_item SEEDOT,             4
	card_item AERODACTYL_EX,         4
	deck_list_end

	deck_list_start
	card_item LIGHTNING_ENERGY, 8
	card_item GRASS_ENERGY,     8
	card_item ZAPDOS_LV68,      4
	card_item ELECTRIKE_LV15,   4
	card_item ELECTRODE_LV35,   4
	card_item JOLTEON_LV24,     4
	card_item VOLTORB,          4
	card_item EEVEE,            4
	card_item ILLUMISE,     4
	card_item SCEPTILE_LV64,    4
	card_item TREECKO,        4
	card_item GROVYLE,          4
	card_item RARE_CANDY,  4
	deck_list_end

	deck_list_start
	card_item FIRE_ENERGY,     24
	card_item FLAREON_LV22,     4
	card_item NINETALES_LV35,   4
	card_item MOLTRES_LV37,     4
	card_item EEVEE,            4
	card_item TORCHIC,       4
	card_item VULPIX,           4
	card_item ARTICUNO_LV37,    4
	card_item VAPOREON_LV29,    4
	card_item RARE_CANDY,  4
	deck_list_end

	deck_list_start
	card_item GRASS_ENERGY,      20
	card_item WURMPLE,           4
	card_item MYSTERIOUS_FOSSIL,  4
	card_item RARE_CANDY,    4
	card_item PSYDUCK,            4
	card_item JIGGLYPUFF_LV14,    4
	card_item SEEDOT,             4
	card_item AERODACTYL_EX,         4
	card_item TREECKO,          4
	card_item GROVYLE,            4
	card_item SCEPTILE_LV67,      4
	deck_list_end

	deck_list_start
	card_item GRASS_ENERGY,    24
	card_item STRENGTH_CHARM,        4
	card_item TV_REPORTER,             4
	card_item POKEMON_NURSE,   4
	card_item WURMPLE,         4
	card_item NIDORANM,         4
	card_item SCYTHER,          4
	card_item SHROOMISH,            4
	card_item JIGGLYPUFF_LV14,  4
	card_item SEEDOT,           4
	deck_list_end

	deck_list_start
	card_item WATER_ENERGY,      24
	card_item SWAMPERT,          4
	card_item MUDKIP,           4
	card_item WAILMER,             4
	card_item PSYDUCK,            4
	card_item LOTAD,            4
	card_item MYSTERIOUS_FOSSIL,  4
	card_item TENTACOOL,          4
	card_item AERODACTYL_EX,         4
	card_item RARE_CANDY,    4
	deck_list_end

	deck_list_start
	card_item WATER_ENERGY,      24
	card_item SWAMPERT,          4
	card_item MARSHTOMP,          4
	card_item MUDKIP,           4
	card_item PSYDUCK,            4
	card_item GOLDUCK,            4
	card_item LOTAD,            4
	card_item MYSTERIOUS_FOSSIL,  4
	card_item AERODACTYL_EX,         4
	card_item POTION,             4
	deck_list_end

	deck_list_start
	card_item GRASS_ENERGY,    24
	card_item SEVIPER,           4
	card_item ZUBAT,            4
	card_item GOLBAT,           4
	card_item TAILLOW,            4
	card_item SWELLOW,           4
	card_item JIGGLYPUFF_LV14,  4
	card_item POKEMON_NURSE,   4
	card_item STRENGTH_CHARM,        3
	card_item STEVENS_ADVICE,    2
	card_item TV_REPORTER,             3
	deck_list_end

	deck_list_start
	card_item LIGHTNING_ENERGY, 12
	card_item ELECTRODE_LV42,    4
	card_item ELECTABUZZ_LV20,   4
	card_item ELECTRIKE_LV13,    4
	card_item EEVEE,             4
	card_item ZAPDOS_LV40,       4
	card_item JOLTEON_LV29,      4
	card_item FLYING_PIKACHU,    4
	card_item PIKACHU_LV16,      4
	card_item PIKACHU_ALT_LV16,  4
	card_item PIKACHU_LV12,      4
	card_item PIKACHU_LV14,      4
	card_item RAICHU_LV40,       4
	deck_list_end

	deck_list_start
	card_item RAICHU_LV45,    4
	card_item MANECTRIC_LV28,  4
	card_item MANECTRIC_LV35,  4
	card_item WATER_ENERGY,  24
	card_item SEAKING,        4
	card_item OMASTAR,        4
	card_item OMANYTE,        4
	card_item MARSHTOMP,      4
	card_item SWAMPERT,      4
	card_item GYARADOS,       4
	card_item KINGLER,        4
	card_item KRABBY,         4
	card_item MAGIKARP,       4
	; this deck list has 72 cards
	;deck_list_end
	db 0 ; end

	dw $4544
	dw $4d52
	dw $4c5b
	dw $4156
	dw $4a51
	dw $4753
	dw $4648
	dw $4e4b
	dw $5e55
	dw $5949

PracticePlayerDeck:
	deck_list_start
	card_item WATER_ENERGY,   2
	card_item PSYCHIC_ENERGY, 1
	card_item SEAKING,        1
	card_item STARYU,         1
	card_item DOUBLE_FULL_HEAL,      1
	card_item GOLDEEN,        1
	card_item WATER_ENERGY,   5
	card_item DROWZEE,        1
	card_item POTION,         1
	card_item SEAKING,        1
	card_item STARMIE,        1
	card_item WATER_ENERGY,   1
	card_item TV_REPORTER,           1
	card_item PSYCHIC_ENERGY, 1
	card_item JYNX,           1
	card_item MUDKIP,       1
	card_item WATER_ENERGY,   1
	card_item MUDKIP,       1
	card_item WATER_ENERGY,   1
	card_item PSYCHIC_ENERGY, 1
	card_item MARSHTOMP,      1
	card_item TV_REPORTER,           1
	card_item WATER_ENERGY,   1
	card_item SWAMPERT,      1
	card_item WATER_ENERGY,   1
	card_item PSYCHIC_ENERGY, 1
	card_item WATER_ENERGY,   1
	card_item PSYCHIC_ENERGY, 1
	card_item RATTATA,        1
	card_item RALTS,           1
	card_item PSYCHIC_ENERGY, 1
	card_item HYPNO,          1
	card_item WATER_ENERGY,   1
	card_item PSYCHIC_ENERGY, 1
	card_item WINGULL,           1
	card_item PSYCHIC_ENERGY, 1
	card_item KIRLIA,        1
	card_item POTION,         1
	card_item PSYCHIC_ENERGY, 1
	card_item DROWZEE,        1
	card_item PSYCHIC_ENERGY, 1
	card_item RATTATA,        1
	card_item GOLDEEN,        1
	card_item WINGULL,           1
	card_item PELIPPER,        1
	card_item GOLDEEN,        1
	card_item STARYU,         1
	card_item LAPRAS,         1
	card_item RALTS,           1
	card_item DROWZEE,        1
	card_item HYPNO,          1
	card_item RATTATA,        1
	card_item RATICATE,       1
	card_item RATICATE,       1
	card_item GARDEVOIR,       1
	deck_list_end
	tx PracticePlayerDeckName

SamsPracticeDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY,        2
	card_item FIGHTING_ENERGY,         2
	card_item MACHOP,                  1
	card_item RATICATE,                1
	card_item MACHAMP,                 1
	card_item FIGHTING_ENERGY,         2
	card_item MACHAMP,                 1
	card_item RATTATA,                 1
	card_item FIGHTING_ENERGY,         2
	card_item MACHOP,                  1
	card_item FIGHTING_ENERGY,         1
	card_item RATICATE,                1
	card_item LIGHTNING_ENERGY,        1
	card_item MACHOP,                  1
	card_item TV_REPORTER,                    1
	card_item FIGHTING_ENERGY,         1
	card_item DIGLETT,                 1
	card_item DUGTRIO,                 1
	card_item FIGHTING_ENERGY,         1
	card_item MACHOKE,                 1
	card_item LIGHTNING_ENERGY,        1
	card_item LIGHTNING_ENERGY,        1
	card_item POKEMON_REVERSAL,            1
	card_item JOLTEON_LV29,            1
	card_item LIGHTNING_ENERGY,        1
	card_item ELECTABUZZ_LV35,         1
	card_item FIGHTING_ENERGY,         1
	card_item HITMONCHAN,              1
	card_item LIGHTNING_ENERGY,        1
	card_item STEVENS_ADVICE,           1
	card_item FIGHTING_ENERGY,         1
	card_item EEVEE,                   1
	card_item FIGHTING_ENERGY,         1
	card_item DOUBLE_COLORLESS_ENERGY, 1
	card_item PIKACHU_LV12,            1
	card_item LIGHTNING_ENERGY,        1
	card_item PIKACHU_LV12,            1
	card_item LIGHTNING_ENERGY,        1
	card_item POTION,                  1
	card_item LIGHTNING_ENERGY,        1
	card_item PIKACHU_LV14,            1
	card_item LIGHTNING_ENERGY,        1
	card_item RAICHU_LV40,             1
	card_item RAICHU_LV45,             1
	card_item LIGHTNING_ENERGY,        1
	card_item JOLTEON_LV29,            1
	card_item DIGLETT,                 1
	card_item MACHOP,                  1
	card_item MACHOKE,                 1
	card_item ONIX,                    1
	card_item RHYHORN,                 1
	card_item RHYHORN,                 1
	card_item RHYDON,                  1
	card_item RATTATA,                 1
	card_item EEVEE,                   1
	card_item EEVEE,                   1
	deck_list_end
	tx SamsPracticeDeckName

TorchicAndFriendsDeck:
	deck_list_start
	card_item FIRE_ENERGY,      10
	card_item LIGHTNING_ENERGY,  8
	card_item FIGHTING_ENERGY,   6
	card_item TORCHIC,        2
	card_item COMBUSKEN,        1
	card_item BLAZIKEN,         1
	card_item GROWLITHE,         2
	card_item ARCANINE_LV45,     1
	card_item NUMEL,            2
	card_item MAGMAR_LV24,       1
	card_item PIKACHU_LV12,      2
	card_item RAICHU_LV40,       1
	card_item ELECTRIKE_LV13,    2
	card_item MANECTRIC_LV28,     1
	card_item ZAPDOS_LV64,       1
	card_item DIGLETT,           2
	card_item DUGTRIO,           1
	card_item MACHOP,            1
	card_item MACHOKE,           1
	card_item RATTATA,           2
	card_item RATICATE,          1
	card_item SKITTY_LV14,       1
	card_item STEVENS_ADVICE,     1
	card_item TV_REPORTER,              2
	card_item SWITCH,            1
	card_item ORACLE,   1
	card_item STRENGTH_CHARM,         1
	card_item POTION,            2
	card_item DOUBLE_FULL_HEAL,         2
	deck_list_end
	tx TorchicAndFriendsDeckName

TorchicExtraDeck:
	deck_list_start
	card_item GRASS_ENERGY,    4
	card_item WATER_ENERGY,    4
	card_item PSYCHIC_ENERGY,  3
	card_item TREECKO,       1
	card_item GROVYLE,         1
	card_item NIDORANF,        2
	card_item WURMPLE,        2
	card_item SILCOON,         1
	card_item NIDORANM,        1
	card_item SEVIPER,          1
	card_item WINGULL,            2
	card_item PELIPPER,         1
	card_item GOLDEEN,         2
	card_item SEAKING,         1
	card_item RALTS,            2
	card_item KIRLIA,         1
	card_item GASTLY_LV8,      1
	card_item GRASS_ENERGY,   30 ; irrelevant
	deck_list_end
	tx TorchicExtraDeckName

MudkipAndFriendsDeck:
	deck_list_start
	card_item WATER_ENERGY,    11
	card_item FIGHTING_ENERGY, 4
	card_item METAL_ENERGY, 2
	card_item PSYCHIC_ENERGY,   8
	card_item MUDKIP,         2
	card_item MARSHTOMP,        1
	card_item SWAMPERT,        1
	card_item WINGULL,             2
	card_item PELIPPER,          1
	card_item STARYU,           1
	card_item STARMIE,          1
	card_item GOLDEEN,          1
	card_item SEAKING,          1
	card_item LAPRAS,           1
	card_item RALTS,             2
	card_item KIRLIA,          1
	card_item GASTLY_LV8,       2
	card_item HAUNTER_LV22,     1
	card_item MACHOP,           1
	card_item MACHOKE,          1
	card_item ARON,          2
	card_item HITMONCHAN,       1
	card_item RATTATA,          2
	card_item RATICATE,         1
	card_item SKITTY_LV14,      1
	card_item STEVENS_ADVICE,    1
	card_item TV_REPORTER,             1
	card_item SWITCH,           1
	card_item POKE_BALL,        1
	card_item SUPER_SCOOP_UP,         1
	card_item DUAL_BALL,      1
	card_item POTION,           1
	card_item DOUBLE_FULL_HEAL,        1
	deck_list_end
	tx MudkipAndFriendsDeckName

MudkipExtraDeck:
	deck_list_start
	card_item GRASS_ENERGY,      3
	card_item FIRE_ENERGY,       4
	card_item LIGHTNING_ENERGY,  4
	card_item NIDORANF,          2
	card_item NIDORANM,          1
	card_item WURMPLE,          1
	card_item SILCOON,           1
	card_item SEEDOT,            1
	card_item NUZLEAF,            1
	card_item SEVIPER,            1
	card_item TORCHIC,        2
	card_item COMBUSKEN,        1
	card_item MAGMAR_LV24,       1
	card_item GROWLITHE,         1
	card_item ARCANINE_LV45,     1
	card_item PIKACHU_LV12,      2
	card_item ELECTRIKE_LV13,    1
	card_item MANECTRIC_LV28,     1
	card_item ELECTABUZZ_LV35,   1
	card_item GRASS_ENERGY,     30 ; irrelevant
	deck_list_end
	tx MudkipExtraDeckName

TreeckoAndFriendsDeck:
	deck_list_start
	card_item GRASS_ENERGY,    11
	card_item FIRE_ENERGY,      3
	card_item WATER_ENERGY,     9
	card_item TREECKO,        2
	card_item GROVYLE,          1
	card_item SCEPTILE_LV67,    1
	card_item WURMPLE,         2
	card_item SILCOON,          1
	card_item NIDORANF,         2
	card_item NIDORANM,         2
	card_item NIDORINO,         1
	card_item ILLUMISE,     1
	card_item FLAREON_LV28,     1
	card_item WINGULL,             1
	card_item PELIPPER,          1
	card_item KRABBY,           2
	card_item KINGLER,          1
	card_item GOLDEEN,          2
	card_item SEAKING,          1
	card_item VAPOREON_LV42,    1
	card_item JIGGLYPUFF_LV14,  1
	card_item SKITTY_LV14,      1
	card_item EEVEE,            2
	card_item KANGASKHAN,       1
	card_item STEVENS_ADVICE,    1
	card_item SWITCH,           1
	card_item POKE_BALL,        1
	card_item STRENGTH_CHARM,        2
	card_item LUM_BERRY,         1
	card_item DOUBLE_FULL_HEAL,        2
	card_item CRYSTAL_SHARD,           1
	deck_list_end
	tx TreeckoAndFriendsDeckName

TreeckoExtraDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY,  4
	card_item PSYCHIC_ENERGY,    4
	card_item FIGHTING_ENERGY,   3
	card_item PIKACHU_LV12,      2
	card_item RAICHU_LV40,       1
	card_item ELECTRIKE_LV13,    1
	card_item ELECTABUZZ_LV35,   1
	card_item RALTS,              2
	card_item KIRLIA,           1
	card_item JYNX,              1
	card_item GASTLY_LV8,        2
	card_item HAUNTER_LV22,      1
	card_item DIGLETT,           1
	card_item DUGTRIO,           1
	card_item HITMONCHAN,        1
	card_item TV_REPORTER,              1
	card_item POTION,            2
	card_item POKEMON_REVERSAL,      1
	card_item GRASS_ENERGY,     30 ; irrelevant
	deck_list_end
	tx TreeckoExtraDeckName

LightningAndFireDeck:
	deck_list_start
	card_item FIRE_ENERGY,             10
	card_item LIGHTNING_ENERGY,        10
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item TORCHIC,               2
	card_item COMBUSKEN,               1
	card_item BLAZIKEN,                1
	card_item GROWLITHE,                2
	card_item ARCANINE_LV45,            1
	card_item NUMEL,                   2
	card_item CAMERUPT,                 1
	card_item MAGMAR_EX, 1
	card_item MAGMAR_LV31,              1
	card_item PIKACHU_LV12,             1
	card_item PIKACHU_LV14,             1
	card_item RAICHU_LV40,              1
	card_item ELECTRIKE_LV13,           2
	card_item MANECTRIC_LV28,            1
	card_item VOLTORB,                  3
	card_item ELECTRODE_LV35,           1
	card_item ELECTRODE_LV42,           1
	card_item RATTATA,                  2
	card_item RATICATE,                 1
	card_item STEVENS_ADVICE,            1
	card_item TV_REPORTER,                     2
	card_item ENERGY_SEARCH,            2
	card_item SWITCH,                   2
	card_item STRENGTH_CHARM,                2
	card_item LUM_BERRY,                 2
	card_item POTION,                   1
	deck_list_end
	tx LightningAndFireDeckName

WaterAndFightingDeck:
	deck_list_start
	card_item WATER_ENERGY,            12
	card_item FIGHTING_ENERGY,         10
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item LOTAD,                  2
	card_item LOMBRE,                1
	card_item LUDICOLO,                1
	card_item WINGULL,                     2
	card_item PELIPPER,                  1
	card_item GOLDEEN,                  2
	card_item SEAKING,                  1
	card_item STARYU,                   2
	card_item STARMIE,                  1
	card_item PHANPY,                2
	card_item DONPHAN,                1
	card_item MACHOP,                   3
	card_item MACHOKE,                  2
	card_item MACHAMP,                  1
	card_item HITMONCHAN_EX, 1
	card_item RHYHORN,                  2
	card_item RHYDON,                   1
	card_item STEVENS_ADVICE,            1
	card_item TV_REPORTER,                     2
	card_item ENERGY_SEARCH,            2
	card_item POTION,                   3
	card_item DOUBLE_FULL_HEAL,                2
	deck_list_end
	tx WaterAndFightingDeckName

GrassAndPsychicDeck:
	deck_list_start
	card_item GRASS_ENERGY,   12
	card_item PSYCHIC_ENERGY, 12
	card_item SEEDOT,          2
	card_item NUZLEAF,          1
	card_item SHIFTRY,        1
	card_item NIDORANF,        2
	card_item NIDORINA,        1
	card_item SHROOMISH,           2
	card_item BRELOOM,        1
	card_item EXEGGCUTE,       2
	card_item EXEGGUTOR,       1
	card_item SEVIPER,          1
	card_item RALTS,            3
	card_item KIRLIA,         2
	card_item DROWZEE,         3
	card_item HYPNO,           2
	card_item JYNX,            1
	card_item FARFETCHD,       1
	card_item ZANGOOSE,          1
	card_item TV_REPORTER,            2
	card_item ENERGY_SEARCH,   2
	card_item POKEMON_REVERSAL,    2
	card_item POTION,          2
	card_item DOUBLE_FULL_HEAL,       2
	; this deck list has 61 cards
	;deck_list_end
	db 0 ; end
	tx GrassAndPsychicDeckName

LegendaryMoltresDeck:
	deck_list_start
	card_item FIRE_ENERGY,            25
	card_item VULPIX,                  4
	card_item NINETALES_LV35,          3
	card_item GROWLITHE,               4
	card_item ARCANINE_LV45,           2
	card_item MAGMAR_LV24,             2
	card_item MAGMAR_LV31,             2
	card_item MOLTRES_LV35,            2
	card_item MOLTRES_LV37,            2
	card_item TV_REPORTER,                    3
	card_item DESERT_SHAMAN,                    2
	card_item ELMS_TRAINING_METHOD,          1
	card_item ENERGY_RESTORE,        1
	card_item LADY_OUTING,  1
	card_item ENERGY_REMOVAL_2,          2
	card_item SWITCH,                  2
	card_item POTION,                  1
	card_item ENERGY_SWITCH,            1
	deck_list_end
	tx LegendaryMoltresDeckName

LegendaryZapdosDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY, 25
	card_item VOLTORB,           4
	card_item ELECTRODE_LV35,    3
	card_item ELECTABUZZ_LV35,   3
	card_item ELECTABUZZ_EX, 1
	card_item JOLTEON_LV29,      2
	card_item ZAPDOS_LV40,       1
	card_item ZAPDOS_LV64,       1
	card_item ZAPDOS_LV68,       2
	card_item EEVEE,             3
	card_item TV_REPORTER,              4
	card_item ENERGY_RESTORE,  2
	card_item SWITCH,            2
	card_item STRENGTH_CHARM,         3
	card_item POTION,            3
	card_item LANETTES_NET_SEARCH,           1
	deck_list_end
	tx LegendaryZapdosDeckName

LegendaryArticunoDeck:
	deck_list_start
	card_item WATER_ENERGY,     25
	card_item WINGULL,              4
	card_item PELIPPER,           3
	card_item LAPRAS,            4
	card_item ARTICUNO_LV37,     2
	card_item ARTICUNO_LV35,     2
	card_item CHANSEY,           2
	card_item CHANSEY_EX, 1
	card_item DITTO,             2
	card_item STEVENS_ADVICE,     2
	card_item ELMS_TRAINING_METHOD,    2
	card_item ENERGY_RESTORE,  3
	card_item SWITCH,            3
	card_item SUPER_SCOOP_UP,          4
	card_item LANETTES_NET_SEARCH,           1
	deck_list_end
	tx LegendaryArticunoDeckName

LegendaryDragoniteDeck:
	deck_list_start
	card_item WATER_ENERGY,            20
	card_item DOUBLE_COLORLESS_ENERGY,  4
	card_item TORCHIC,               3
	card_item COMBUSKEN,               2
	card_item BLAZIKEN,                2
	card_item MAGIKARP,                 3
	card_item GYARADOS,                 2
	card_item LAPRAS,                   1
	card_item LAPRAS_EX, 1
	card_item KANGASKHAN,               2
	card_item DRATINI,                  4
	card_item DRAGONAIR,                3
	card_item DRAGONITE_LV41,           2
	card_item STEVENS_ADVICE,            2
	card_item ELMS_TRAINING_METHOD,           2
	card_item RARE_CANDY,          2
	card_item ENERGY_RESTORE,         1
	card_item LADY_OUTING,   1
	card_item SWITCH,                   2
	card_item LANETTES_NET_SEARCH,                  1
	deck_list_end
	tx LegendaryDragoniteDeckName

FirstStrikeDeck:
	deck_list_start
	card_item FIGHTING_ENERGY, 25
	card_item MACHOP,           4
	card_item MACHOKE,          3
	card_item MACHAMP,          2
	card_item HITMONCHAN,       2
	card_item HITMONLEE,        4
	card_item MAKUHITA,           4
	card_item HARIYAMA,         1
	card_item POTION,           2
	card_item LUM_BERRY,         2
	card_item STRENGTH_CHARM,        2
	card_item SWITCH,           2
	card_item POKEMON_REVERSAL,     3
	card_item TV_REPORTER,             4
	deck_list_end
	tx FirstStrikeDeckName

RockCrusherDeck:
	deck_list_start
	card_item FIGHTING_ENERGY, 20
	card_item METAL_ENERGY, 4
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item DIGLETT,                  4
	card_item DUGTRIO,                  2
	card_item ARON,                  4
	card_item LAIRON,                 3
	card_item AGGRON,                    1
	card_item AGGRON_EX, 1
	card_item ONIX,                     3
	card_item RHYHORN,                  3
	card_item STEVENS_ADVICE,            2
	card_item RARE_CANDY,          1
	card_item ENERGY_REMOVAL_2,           2
	card_item SWITCH,                   2
	card_item ORACLE,          1
	card_item LUM_BERRY,                 2
	card_item ENERGY_SWITCH,             1
	card_item POTION,                   2
	deck_list_end
	tx RockCrusherDeckName

GoGoRainDanceDeck:
	deck_list_start
	card_item WATER_ENERGY,           24
	card_item MUDKIP,                4
	card_item MARSHTOMP,               3
	card_item SWAMPERT,               2
	card_item GOLDEEN,                 4
	card_item SEAKING,                 3
	card_item WAILMER,                  3
	card_item WAILORD,                  2
	card_item LAPRAS,                  2
	card_item STEVENS_ADVICE,           2
	card_item RARE_CANDY,         1
	card_item ENERGY_RESTORE,        1
	card_item LADY_OUTING,  1
	card_item ENERGY_REMOVAL_2,          2
	card_item WARP_POINT,    1
	card_item SWITCH,                  2
	card_item POTION,                  2
	card_item LANETTES_NET_SEARCH,                 1
	deck_list_end
	tx GoGoRainDanceDeckName

ZappingSelfdestructDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY,        24
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item ELECTRIKE_LV13,           4
	card_item MANECTRIC_LV28,            3
	card_item VOLTORB,                  4
	card_item ELECTRODE_LV35,           2
	card_item ELECTABUZZ_LV35,          4
	card_item KANGASKHAN,               2
	card_item ZANGOOSE,                   1
	card_item STEVENS_ADVICE,            1
	card_item TV_REPORTER,                     2
	card_item SWITCH,                   2
	card_item LUM_BERRY,                 4
	card_item POKEMON_REVERSAL,             1
	card_item POTION,                   4
	deck_list_end
	tx ZappingSelfdestructDeckName

FlowerPowerDeck:
	deck_list_start
	card_item GRASS_ENERGY,     18
	card_item PSYCHIC_ENERGY,    4
	card_item TREECKO,         4
	card_item GROVYLE,           3
	card_item SCEPTILE_LV67,     2
	card_item ODDISH,            4
	card_item GLOOM,             3
	card_item VILEPLUME,         2
	card_item EXEGGCUTE,         4
	card_item EXEGGUTOR,         3
	card_item STEVENS_ADVICE,     2
	card_item TV_REPORTER,              3
	card_item RARE_CANDY,   2
	card_item ENERGY_RESTORE,  2
	card_item SWITCH,            2
	card_item POTION,            2
	deck_list_end
	tx FlowerPowerDeckName

StrangePsyshockDeck:
	deck_list_start
	card_item PSYCHIC_ENERGY, 22
	card_item RALTS,            4
	card_item KIRLIA,         3
	card_item GARDEVOIR,        1
	card_item GARDEVOIR_EX, 1
	card_item MR_MIME,         2
	card_item CHANSEY,         3
	card_item KANGASKHAN,      3
	card_item SNORLAX,         2
	card_item STEVENS_ADVICE,   2
	card_item POKEMON_NURSE,  2
	card_item ENERGY_REMOVAL_2,  3
	card_item POKEMON_REVERSAL,    3
	card_item SUPER_SCOOP_UP,        4
	card_item SWITCH,          4
	card_item LANETTES_NET_SEARCH,         1
	deck_list_end
	tx StrangePsyshockDeckName

WondersofScienceDeck:
	deck_list_start
	card_item GRASS_ENERGY,           15
	card_item PSYCHIC_ENERGY,          8
	card_item GRIMER,                  4
	card_item MUK,                     3
	card_item KOFFING,                 4
	card_item WEEZING,                 3
	card_item MEWTWO_LV53,             2
	card_item MEWTWO_ALT_LV60,         1
	card_item MEWTWO_EX, 1
	card_item PORYGON,                 2
	card_item COPYCAT,  1
	card_item STEVENS_ADVICE,           2
	card_item TV_REPORTER,                    2
	card_item ENERGY_SEARCH,           2
	card_item SWITCH,                  2
	card_item ORACLE,         2
	card_item POKENAV,                 2
	card_item UNDERGROUND_EXPEDITION,             2
	card_item DOUBLE_FULL_HEAL,               2
	deck_list_end
	tx WondersofScienceDeckName

FireChargeDeck:
	deck_list_start
	card_item FIRE_ENERGY,             21
	card_item DOUBLE_COLORLESS_ENERGY,  4
	card_item GROWLITHE,                4
	card_item ARCANINE_LV45,            3
	card_item MAGMAR_LV24,              2
	card_item JIGGLYPUFF_LV12,          3
	card_item JIGGLYPUFF_LV14,          1
	card_item WIGGLYTUFF,               1
	card_item CHANSEY,                  2
	card_item ZANGOOSE,                   2
	card_item STEVENS_ADVICE,            1
	card_item TV_REPORTER,                     2
	card_item ENERGY_RESTORE,         2
	card_item POKE_BALL,                1
	card_item ORACLE,          1
	card_item LUM_BERRY,                 2
	card_item POTION,                   3
	card_item DOUBLE_FULL_HEAL,                1
	card_item TOWN_VOLUNTEERS,                  3
	card_item LANETTES_NET_SEARCH,                  1
	deck_list_end
	tx FireChargeDeckName

ImRonaldDeck:
	deck_list_start
	card_item FIRE_ENERGY,       9
	card_item WATER_ENERGY,     10
	card_item FIGHTING_ENERGY,   8
	card_item TORCHIC,        3
	card_item COMBUSKEN,        2
	card_item GROWLITHE,         3
	card_item ARCANINE_LV45,     1
	card_item MUDKIP,          3
	card_item MARSHTOMP,         2
	card_item WINGULL,              2
	card_item PELIPPER,           1
	card_item LAPRAS,            2
	card_item CUBONE,            3
	card_item MAROWAK_LV26,      2
	card_item STEVENS_ADVICE,     1
	card_item ENERGY_RESTORE,  1
	card_item ENERGY_SEARCH,     2
	card_item SWITCH,            1
	card_item STRENGTH_CHARM,         1
	card_item LUM_BERRY,          1
	card_item POKEMON_REVERSAL,      2
	deck_list_end
	tx ImRonaldDeckName

PowerfulRonaldDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY,        7
	card_item FIGHTING_ENERGY,         9
	card_item PSYCHIC_ENERGY,          7
	card_item DOUBLE_COLORLESS_ENERGY, 3
	card_item ELECTABUZZ_LV35,         3
	card_item HITMONLEE,               2
	card_item HITMONCHAN,              2
	card_item MR_MIME,                 1
	card_item JYNX,                    2
	card_item MEWTWO_LV53,             1
	card_item TAILLOW,                   2
	card_item SWELLOW,                  1
	card_item LICKITUNG,               2
	card_item KANGASKHAN,              2
	card_item ZANGOOSE,                  3
	card_item ENERGY_RESTORE,        2
	card_item LADY_OUTING,  1
	card_item ENERGY_SEARCH,           1
	card_item ENERGY_REMOVAL_2,          2
	card_item SWITCH,                  1
	card_item STRENGTH_CHARM,               2
	card_item POKEMON_REVERSAL,            2
	card_item DOUBLE_FULL_HEAL,               1
	card_item LANETTES_NET_SEARCH,                 1
	deck_list_end
	tx PowerfulRonaldDeckName

InvincibleRonaldDeck:
	deck_list_start
	card_item GRASS_ENERGY,            9
	card_item FIRE_ENERGY,             7
	card_item METAL_ENERGY, 4
	card_item DOUBLE_COLORLESS_ENERGY, 4
	card_item GRIMER,                  3
	card_item MUK,                     2
	card_item SCYTHER,                 3
	card_item SCYTHER_EX, 1
	card_item MAGMAR_LV31,             3
	card_item ARON,                 3
	card_item LAIRON,                2
	card_item CHANSEY,                 2
	card_item KANGASKHAN,              2
	card_item STEVENS_ADVICE,           2
	card_item TV_REPORTER,                    2
	card_item ENERGY_RESTORE,        2
	card_item ENERGY_REMOVAL_2,          2
	card_item SUPER_SCOOP_UP,                2
	card_item POKEMON_REVERSAL,            2
	card_item STRENGTH_CHARM,               2
	card_item LANETTES_NET_SEARCH,                 1
	deck_list_end
	tx InvincibleRonaldDeckName

LegendaryRonaldDeck:
	deck_list_start
	card_item FIRE_ENERGY,             20
	card_item DOUBLE_COLORLESS_ENERGY,  4
	card_item FLAREON_LV22,             1
	card_item MOLTRES_LV37,             2
	card_item VAPOREON_LV29,            1
	card_item ARTICUNO_LV37,            1
	card_item JOLTEON_LV24,             1
	card_item ZAPDOS_LV68,              1
	card_item KANGASKHAN,               2
	card_item EEVEE,                    4
	card_item DRATINI,                  4
	card_item DRAGONAIR,                3
	card_item DRAGONITE_LV41,           2
	card_item STEVENS_ADVICE,            1
	card_item TV_REPORTER,                     3
	card_item ELMS_TRAINING_METHOD,           1
	card_item RARE_CANDY,          2
	card_item ENERGY_REMOVAL_2,           3
	card_item SUPER_SCOOP_UP,                 3
	card_item LANETTES_NET_SEARCH,                  1
	deck_list_end
	tx LegendaryRonaldDeckName

MusclesforBrainsDeck:
	deck_list_start
	card_item FIGHTING_ENERGY,         26
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item MAKUHITA,                   1
	card_item HARIYAMA,                 1
	card_item MACHOP,                   3
	card_item MACHOKE,                  2
	card_item MACHAMP,                  2
	card_item HITMONLEE,                2
	card_item HITMONCHAN,               2
	card_item SKITTY_LV15,              3
	card_item DELCATTY,                  2
	card_item LICKITUNG,                1
	card_item KANGASKHAN,               1
	card_item ZANGOOSE,                   2
	card_item TV_REPORTER,                     1
	card_item ENERGY_REMOVAL_2,           1
	card_item STRENGTH_CHARM,                2
	card_item POKEMON_REVERSAL,             2
	card_item POTION,                   1
	card_item ENERGY_SWITCH,             1
	card_item DOUBLE_FULL_HEAL,                1
	card_item CRYSTAL_SHARD,                   1
	deck_list_end
	tx MusclesforBrainsDeckName

HeatedBattleDeck:
	deck_list_start
	card_item FIRE_ENERGY,       8
	card_item LIGHTNING_ENERGY,  4
	card_item FIGHTING_ENERGY,  15
	card_item MAGMAR_LV24,       4
	card_item ELECTABUZZ_LV35,   2
	card_item MAKUHITA,            3
	card_item HARIYAMA,          2
	card_item HITMONLEE,         3
	card_item HITMONCHAN,        3
	card_item KANGASKHAN,        2
	card_item ENERGY_SEARCH,     2
	card_item SUPER_SCOOP_UP,          2
	card_item STRENGTH_CHARM,         3
	card_item LUM_BERRY,          2
	card_item POTION,            3
	card_item DOUBLE_FULL_HEAL,         2
	deck_list_end
	tx HeatedBattleDeckName

LovetoBattleDeck:
	deck_list_start
	card_item FIGHTING_ENERGY, 26
	card_item MAKUHITA,           2
	card_item HARIYAMA,         1
	card_item MACHOP,           4
	card_item MACHOKE,          3
	card_item MACHAMP,          2
	card_item RATTATA,          3
	card_item RATICATE,         2
	card_item TAILLOW,            2
	card_item SWELLOW,           1
	card_item ZANGOOSE,           1
	card_item STRENGTH_CHARM,        4
	card_item LUM_BERRY,         4
	card_item POTION,           3
	card_item DOUBLE_FULL_HEAL,        2
	deck_list_end
	tx LovetoBattleDeckName

ExcavationDeck:
	deck_list_start
	card_item FIGHTING_ENERGY,    15
	card_item WATER_ENERGY,        8
	card_item SHELLDER,            3
	card_item CLOYSTER,            1
	card_item OMANYTE,             3
	card_item OMASTAR,             2
	card_item PHANPY,           4
	card_item DONPHAN,           2
	card_item CUBONE,              3
	card_item MAROWAK_LV32,        1
	card_item HITMONCHAN,          3
	card_item KABUTO,              2
	card_item KABUTOPS_EX,            1
	card_item AERODACTYL_EX,          2
	card_item STEVENS_ADVICE,       2
	card_item TV_REPORTER,                2
	card_item RARE_CANDY,     2
	card_item MYSTERIOUS_FOSSIL,   4
	deck_list_end
	tx ExcavationDeckName

BlisteringPokemonDeck:
	deck_list_start
	card_item FIRE_ENERGY,             4
	card_item FIGHTING_ENERGY,         8
	card_item PSYCHIC_ENERGY,          5
	card_item DOUBLE_COLORLESS_ENERGY, 2
	card_item NUMEL,                  3
	card_item CAMERUPT,                2
	card_item ONIX,                    4
	card_item CUBONE,                  4
	card_item MAROWAK_LV26,            2
	card_item RHYHORN,                 4
	card_item RHYDON,                  2
	card_item JYNX,                    2
	card_item STEVENS_ADVICE,           2
	card_item TV_REPORTER,                    3
	card_item ELMS_TRAINING_METHOD,          2
	card_item ENERGY_RESTORE,        1
	card_item MR_BRINEYS_COMPASSION,                 2
	card_item SWITCH,                  3
	card_item LUM_BERRY,                3
	card_item POKEMON_REVERSAL,            2
	deck_list_end
	tx BlisteringPokemonDeckName

HardPokemonDeck:
	deck_list_start
	card_item FIGHTING_ENERGY, 21
	card_item METAL_ENERGY, 4
	card_item ARON,          4
	card_item LAIRON,         3
	card_item AGGRON,            2
	card_item ONIX,             3
	card_item CUBONE,           3
	card_item MAROWAK_LV26,     2
	card_item RHYHORN,          2
	card_item RHYDON,           1
	card_item SNORLAX,          1
	card_item TV_REPORTER,             3
	card_item POKE_BALL,        2
	card_item LUM_BERRY,         4
	card_item POKEMON_REVERSAL,     3
	card_item POTION,           2
	deck_list_end
	tx HardPokemonDeckName

WaterfrontPokemonDeck:
	deck_list_start
	card_item WATER_ENERGY,     18
	card_item PSYCHIC_ENERGY,    7
	card_item MUDKIP,          2
	card_item MARSHTOMP,         1
	card_item SWAMPERT,         1
	card_item PSYDUCK,           2
	card_item GOLDUCK,           1
	card_item LOTAD,           2
	card_item LOMBRE,         1
	card_item LUDICOLO,         1
	card_item GOLDEEN,           2
	card_item SEAKING,           1
	card_item STARYU,            2
	card_item STARMIE,           1
	card_item DUSKULL_LV18,     2
	card_item DUSCLOPS,           1
	card_item FARFETCHD,         1
	card_item DRATINI,           2
	card_item DRAGONAIR,         1
	card_item TV_REPORTER,              2
	card_item ENERGY_RESTORE,  2
	card_item SWITCH,            2
	card_item POKENAV,           1
	card_item POKEMON_REVERSAL,      1
	card_item POTION,            2
	card_item ENERGY_SWITCH,      1
	deck_list_end
	tx WaterfrontPokemonDeckName

LonelyFriendsDeck:
	deck_list_start
	card_item GRASS_ENERGY,            8
	card_item WATER_ENERGY,            9
	card_item DOUBLE_COLORLESS_ENERGY, 4
	card_item SCYTHER,                 4
	card_item LOTAD,                 4
	card_item OMANYTE,                 2
	card_item OMASTAR,                 1
	card_item AERODACTYL_EX,              1
	card_item JIGGLYPUFF_LV13,         2
	card_item JIGGLYPUFF_LV14,         2
	card_item WIGGLYTUFF,              4
	card_item STEVENS_ADVICE,           2
	card_item TV_REPORTER,                    2
	card_item CLAW_FOSSIL,           4
	card_item MYSTERIOUS_FOSSIL,       4
	card_item SUPER_SCOOP_UP,                2
	card_item POTION,                  4
	card_item ENERGY_SWITCH,            1
	deck_list_end
	tx LonelyFriendsDeckName

SoundoftheWavesDeck:
	deck_list_start
	card_item WATER_ENERGY,   24
	card_item TENTACOOL,       2
	card_item TENTACRUEL,      1
	card_item WINGULL,            3
	card_item PELIPPER,         2
	card_item SHELLDER,        3
	card_item CLOYSTER,        2
	card_item KRABBY,          3
	card_item KINGLER,         2
	card_item WAILMER,          2
	card_item WAILORD,          1
	card_item LAPRAS,          3
	card_item TV_REPORTER,            3
	card_item ELMS_TRAINING_METHOD,  2
	card_item ENERGY_REMOVAL_2,  2
	card_item STRENGTH_CHARM,       3
	card_item DOUBLE_FULL_HEAL,       2
	deck_list_end
	tx SoundoftheWavesDeckName

PikachuDeck:
	deck_list_start
	card_item WATER_ENERGY,             6
	card_item LIGHTNING_ENERGY,        16
	card_item PIKACHU_LV12,             1
	card_item PIKACHU_LV14,             1
	card_item PIKACHU_LV16,             1
	card_item PIKACHU_ALT_LV16,         1
	card_item FLYING_PIKACHU,           4
	card_item SURFING_PIKACHU_LV13,     2
	card_item SURFING_PIKACHU_ALT_LV13,	2
	card_item RAICHU_LV40,              2
	card_item RAICHU_LV45,              1
	card_item RAICHU_EX, 1
	card_item TV_REPORTER,                     4
	card_item SWITCH,                   4
	card_item POKE_BALL,                4
	card_item POTION,                   4
	card_item ENERGY_SWITCH,             2
	card_item DOUBLE_FULL_HEAL,                4
	deck_list_end
	tx PikachuDeckName

BoomBoomSelfdestructDeck:
	deck_list_start
	card_item GRASS_ENERGY,      10
	card_item LIGHTNING_ENERGY, 16
	card_item METAL_ENERGY, 4
	card_item KOFFING,           4
	card_item WEEZING,           3
	card_item ELECTRIKE_LV15,    4
	card_item MANECTRIC_LV28,     2
	card_item MANECTRIC_LV35,     2
	card_item ARON,           4
	card_item LAIRON,          3
	card_item AGGRON,             2
	card_item STEVENS_ADVICE,     2
	card_item ENERGY_SEARCH,     2
	card_item LUM_BERRY,          2
	deck_list_end
	tx BoomBoomSelfdestructDeckName

PowerGeneratorDeck:
	deck_list_start
	card_item LIGHTNING_ENERGY, 26
	card_item PIKACHU_LV12,      2
	card_item PIKACHU_LV14,      1
	card_item RAICHU_LV40,       1
	card_item ELECTRIKE_LV13,    1
	card_item ELECTRIKE_LV15,    1
	card_item MANECTRIC_LV28,     1
	card_item MANECTRIC_LV35,     1
	card_item VOLTORB,           3
	card_item ELECTRODE_LV35,    1
	card_item ELECTRODE_LV42,    1
	card_item ELECTABUZZ_LV20,   1
	card_item ELECTABUZZ_LV35,   1
	card_item JOLTEON_LV29,      3
	card_item ZAPDOS_LV64,       2
	card_item EEVEE,             4
	card_item TV_REPORTER,              2
	card_item ELMS_TRAINING_METHOD,    2
	card_item SWITCH,            2
	card_item LUM_BERRY,          4
	deck_list_end
	tx PowerGeneratorDeckName

EtceteraDeck:
	deck_list_start
	card_item GRASS_ENERGY,     8
	card_item FIRE_ENERGY,      4
	card_item LIGHTNING_ENERGY, 4
	card_item FIGHTING_ENERGY,  4
	card_item PSYCHIC_ENERGY,   4
	card_item WURMPLE,         1
	card_item SEEDOT,           1
	card_item NIDORANF,         2
	card_item ODDISH,           2
	card_item ILLUMISE,     2
	card_item TORCHIC,       2
	card_item MAGMAR_LV31,      1
	card_item PIKACHU_LV12,     2
	card_item ELECTRIKE_LV13,   1
	card_item DIGLETT,          1
	card_item MACHOP,           2
	card_item GASTLY_LV8,       2
	card_item JYNX,             1
	card_item TV_REPORTER,             3
	card_item ENERGY_RESTORE, 2
	card_item ENERGY_SEARCH,    3
	card_item POKE_BALL,        3
	card_item STRENGTH_CHARM,        3
	card_item LUM_BERRY,         2
	deck_list_end
	tx EtceteraDeckName

FlowerGardenDeck:
	deck_list_start
	card_item GRASS_ENERGY,            24
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item TREECKO,                3
	card_item GROVYLE,                  2
	card_item SCEPTILE_LV67,            2
	card_item ODDISH,                   3
	card_item GLOOM,                    2
	card_item VILEPLUME,                2
	card_item BELLSPROUT,               2
	card_item WEEPINBELL,               1
	card_item VICTREEBEL,               1
	card_item VOLBEAT,              2
	card_item ILLUMISE,             1
	card_item LICKITUNG,                2
	card_item ELMS_TRAINING_METHOD,           2
	card_item RARE_CANDY,          3
	card_item ENERGY_SEARCH,            1
	card_item SWITCH,                   2
	card_item POTION,                   2
	card_item DOUBLE_FULL_HEAL,                1
	deck_list_end
	tx FlowerGardenDeckName

KaleidoscopeDeck:
	deck_list_start
	card_item GRASS_ENERGY,            10
	card_item FIRE_ENERGY,              4
	card_item WATER_ENERGY,             4
	card_item LIGHTNING_ENERGY,         4
	card_item DOUBLE_COLORLESS_ENERGY,  3
	card_item VENONAT,                  3
	card_item VENOMOTH,                 2
	card_item FLAREON_LV22,             1
	card_item FLAREON_LV28,             1
	card_item VAPOREON_LV29,            1
	card_item VAPOREON_LV42,            1
	card_item JOLTEON_LV24,             1
	card_item JOLTEON_LV29,             1
	card_item DITTO,                    4
	card_item EEVEE,                    4
	card_item PORYGON,                  4
	card_item TV_REPORTER,                     2
	card_item MR_BRINEYS_COMPASSION,                  2
	card_item ENERGY_SEARCH,            2
	card_item SWITCH,                   4
	card_item POKEMON_REVERSAL,             2
	deck_list_end
	tx KaleidoscopeDeckName

GhostDeck:
	deck_list_start
	card_item PSYCHIC_ENERGY,          15
	card_item GRASS_ENERGY,             6
	card_item DOUBLE_COLORLESS_ENERGY,  3
	card_item ZUBAT,                    4
	card_item GOLBAT,                   3
	card_item GASTLY_LV8,               2
	card_item GASTLY_LV17,              2
	card_item HAUNTER_LV17,             2
	card_item HAUNTER_LV22,             2
	card_item GENGAR,                   4
	card_item SKITTY_LV15,              3
	card_item DITTO,                    3
	card_item STEVENS_ADVICE,            2
	card_item TV_REPORTER,                     1
	card_item RARE_CANDY,          2
	card_item POKEMON_REVERSAL,             1
	card_item POTION,                   2
	card_item DOUBLE_FULL_HEAL,                1
	card_item TOWN_VOLUNTEERS,                  2
	deck_list_end
	tx GhostDeckName

NapTimeDeck:
	deck_list_start
	card_item GRASS_ENERGY,     8
	card_item PSYCHIC_ENERGY,  18
	card_item SHROOMISH,            4
	card_item EXEGGCUTE,        4
	card_item GASTLY_LV8,       4
	card_item HAUNTER_LV17,     2
	card_item HAUNTER_LV22,     2
	card_item JIGGLYPUFF_LV14,  4
	card_item WIGGLYTUFF,       3
	card_item TV_REPORTER,             2
	card_item SWITCH,           2
	card_item STRENGTH_CHARM,        3
	card_item POKEMON_REVERSAL,     2
	card_item POTION,           2
	deck_list_end
	tx NapTimeDeckName

StrangePowerDeck:
	deck_list_start
	card_item PSYCHIC_ENERGY,          25
	card_item DOUBLE_COLORLESS_ENERGY,  1
	card_item DUSKULL_LV9,             3
	card_item DUSCLOPS,                  2
	card_item DROWZEE,                  4
	card_item HYPNO,                    3
	card_item MR_MIME,                  2
	card_item JYNX,                     2
	card_item MEW_LV8,                  1
	card_item MEW_LV23,                 2
	card_item LICKITUNG,                2
	card_item SNORLAX,                  1
	card_item ELMS_TRAINING_METHOD,           2
	card_item ENERGY_RESTORE,         2
	card_item ENERGY_REMOVAL_2,           2
	card_item WARP_POINT,     1
	card_item STRENGTH_CHARM,                2
	card_item DUAL_BALL,              1
	card_item POKEMON_REVERSAL,             1
	card_item DOUBLE_FULL_HEAL,                1
	deck_list_end
	tx StrangePowerDeckName

FlyinPokemonDeck:
	deck_list_start
	card_item GRASS_ENERGY,            10
	card_item SNEASEL_EX, 1
	card_item LIGHTNING_ENERGY,         8
	card_item DARKNESS_ENERGY,          4
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item ZUBAT,                    4
	card_item GOLBAT,                   3
	card_item FLYING_PIKACHU,           2
	card_item SLAKOTH,                   4
	card_item VIGOROTH,                3
	card_item SLAKING,             2
	card_item POOCHYENA,                  4
	card_item MIGHTYENA,                   3
	card_item COPYCAT,   2
	card_item DESERT_SHAMAN,                     2
	card_item TV_REPORTER,                     2
	card_item POTION,                   4
	deck_list_end
	tx FlyinPokemonDeckName

LovelyNidoranDeck:
	deck_list_start
	card_item GRASS_ENERGY,    24
	card_item NIDORANF,         4
	card_item NIDORINA,         2
	card_item NIDOQUEEN,        2
	card_item NIDORANM,         3
	card_item NIDORINO,         2
	card_item NIDOKING,         1
	card_item GRIMER,           2
	card_item MUK,              1
	card_item KOFFING,          2
	card_item WEEZING,          1
	card_item SEVIPER,           1
	card_item SKITTY_LV15,      2
	card_item FARFETCHD,        2
	card_item TAILLOW,            2
	card_item STEVENS_ADVICE,    1
	card_item TV_REPORTER,             2
	card_item RARE_CANDY,  2
	card_item SWITCH,           1
	card_item POKE_BALL,        2
	card_item LANETTES_NET_SEARCH,          1
	deck_list_end
	tx LovelyNidoranDeckName

PoisonDeck:
	deck_list_start
	card_item GRASS_ENERGY,           24
	card_item SEEDOT,                  3
	card_item NUZLEAF,                  2
	card_item SHIFTRY,                1
	card_item EKANS,                   4
	card_item ARBOK,                   3
	card_item NIDORANM,                4
	card_item NIDORINO,                3
	card_item NIDOKING,                2
	card_item KOFFING,                 3
	card_item WEEZING,                 2
	card_item STEVENS_ADVICE,           1
	card_item COPYCAT,  2
	card_item RARE_CANDY,         1
	card_item POTION,                  2
	card_item DOUBLE_FULL_HEAL,               2
	card_item LANETTES_NET_SEARCH,                 1
	deck_list_end
	tx PoisonDeckName

AngerDeck:
	deck_list_start
	card_item FIRE_ENERGY,             10
	card_item FIGHTING_ENERGY,          8
	card_item DOUBLE_COLORLESS_ENERGY,  4
	card_item GROWLITHE,                3
	card_item ARCANINE_LV34,            2
	card_item CUBONE,                   3
	card_item RATTATA,                  3
	card_item RATICATE,                 2
	card_item TAILLOW,                    3
	card_item SWELLOW,                   2
	card_item ZANGOOSE,                   3
	card_item STEVENS_ADVICE,            2
	card_item TV_REPORTER,                     3
	card_item ENERGY_RESTORE,         2
	card_item ORACLE,          2
	card_item STRENGTH_CHARM,                4
	card_item LUM_BERRY,                 2
	card_item POKEMON_REVERSAL,             2
	deck_list_end
	tx AngerDeckName

FlamethrowerDeck:
	deck_list_start
	card_item FIRE_ENERGY,             22
	card_item DOUBLE_COLORLESS_ENERGY,  4
	card_item TORCHIC,               2
	card_item COMBUSKEN,               2
	card_item BLAZIKEN,                1
	card_item VULPIX,                   2
	card_item NINETALES_LV32,           1
	card_item GROWLITHE,                2
	card_item ARCANINE_LV45,            1
	card_item MAGMAR_LV24,              3
	card_item FLAREON_LV28,             2
	card_item EEVEE,                    3
	card_item TV_REPORTER,                     3
	card_item ELMS_TRAINING_METHOD,           1
	card_item ENERGY_RESTORE,         3
	card_item LADY_OUTING,   1
	card_item SWITCH,                   2
	card_item STRENGTH_CHARM,                2
	card_item POKEMON_REVERSAL,             3
	deck_list_end
	tx FlamethrowerDeckName

ReshuffleDeck:
	deck_list_start
	card_item FIRE_ENERGY,             23
	card_item DOUBLE_COLORLESS_ENERGY,  2
	card_item VULPIX,                   4
	card_item NINETALES_LV35,           3
	card_item GROWLITHE,                2
	card_item ARCANINE_LV45,            1
	card_item NUMEL,                   2
	card_item SLAKOTH,                   4
	card_item VIGOROTH,                3
	card_item SLAKING,             2
	card_item JIGGLYPUFF_LV13,          1
	card_item WIGGLYTUFF,               1
	card_item LICKITUNG,                2
	card_item KANGASKHAN,               1
	card_item ZANGOOSE,                   1
	card_item TV_REPORTER,                     2
	card_item ENERGY_RESTORE,         2
	card_item ENERGY_REMOVAL_2,           1
	card_item WARP_POINT,     1
	card_item SWITCH,                   2
	card_item POKEMON_NURSE,           1
	card_item POTION,                   2
	; this deck list has 63 cards
	;deck_list_end
	db 0
	tx ReshuffleDeckName

ImakuniDeck:
	deck_list_start
	card_item WATER_ENERGY,   10
	card_item PSYCHIC_ENERGY, 16
	card_item PSYDUCK,         4
	card_item GOLDUCK,         3
	card_item DUSKULL_LV9,    2
	card_item DUSKULL_LV18,   2
	card_item DUSCLOPS,         3
	card_item DROWZEE,         4
	card_item HYPNO,           3
	card_item FARFETCHD,       4
	card_item MAGNETIC_STORM,    4
	card_item UNDERGROUND_EXPEDITION,     2
	card_item FRIEND_BALL,   2
	card_item LANETTES_NET_SEARCH,         1
	deck_list_end
	tx ImakuniDeckName
