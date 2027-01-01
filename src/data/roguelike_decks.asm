; the decks that a run can start with (see engine/roguelike_decks.asm)

; score, in units of RUN_SCORE_UNIT, that unlocks a deck
MACRO run_starter
	db (\1) / RUN_SCORE_UNIT
	tx \2 ; name
	tx \3 ; description
	dw \4 ; function that adds its cards to wPlayerDeck, or NULL if it's a starter deck of the story
	dw \5 ; its argument
ENDM

RunStarters:
	table_width RUN_STARTER_SIZE
	run_starter    0, TorchicAndFriendsDeckName, RunTorchicStarterDescription,   NULL,           NULL
	run_starter    0, MudkipAndFriendsDeckName,  RunMudkipStarterDescription,    NULL,           NULL
	run_starter    0, TreeckoAndFriendsDeckName, RunTreeckoStarterDescription,   NULL,           NULL
	run_starter  500, RunVoltRushName,           RunVoltRushDescription,         RunAddDeckList, RunVoltRushDeck
	run_starter 1000, RunFossilHuntersName,      RunFossilHuntersDescription,    RunAddDeckList, RunFossilHuntersDeck
	run_starter 1500, RunNightPackName,          RunNightPackDescription,        RunAddDeckList, RunNightPackDeck
	run_starter 2000, RunDragonsDenName,         RunDragonsDenDescription,       RunAddDeckList, RunDragonsDenDeck
	run_starter 2500, RunWildStartName,          RunWildStartDescription,        RunAddWildDeck, NULL
	assert_table_length NUM_RUN_STARTERS

; a deck is a list of 60 cards, followed by the extra cards that come with it
MACRO run_deck_start
	DEF run_deck_cards = 0
ENDM

MACRO run_card
	db \2
	dw \1
	DEF run_deck_cards += \2
ENDM

MACRO run_deck_extra
	ASSERT run_deck_cards == DECK_SIZE
ENDM

MACRO run_deck_end
	ASSERT run_deck_cards == DECK_SIZE + NUM_RUN_EXTRA_CARDS
	db 0
ENDM

; cards that Wild Start always has, other than Pokemon and Energy
RunWildTrainers:
	run_deck_start
	run_card PROFESSOR_BIRCH,            2
	run_card TV_REPORTER,                2
	run_card SWITCH,                     1
	run_card POTION,                     2
	run_card ENERGY_SEARCH,              2
	run_card STRENGTH_CHARM,             1
	run_card POKE_BALL,                  1
	run_card DOUBLE_FULL_HEAL,           1
	db 0

; its extra cards end with as many of these as needed
RunWildExtraTrainers:
	dw ORAN_BERRY, POKE_BALL, SWITCH, POTION, ENERGY_SEARCH

MACRO run_wild_type
	dw \1 ; Energy
	dw RunWildLines.\2
	db (RunWildLines.\3 - RunWildLines.\2) / RUN_WILD_LINE_SIZE
ENDM

RunWildTypes:
	table_width RUN_WILD_TYPE_SIZE
	run_wild_type GRASS_ENERGY,     Grass,     Fire
	run_wild_type FIRE_ENERGY,      Fire,      Water
	run_wild_type WATER_ENERGY,     Water,     Lightning
	run_wild_type LIGHTNING_ENERGY, Lightning, Fighting
	run_wild_type FIGHTING_ENERGY,  Fighting,  Psychic
	run_wild_type PSYCHIC_ENERGY,   Psychic,   Colorless
	assert_table_length NUM_RUN_WILD_TYPES
	run_wild_type NULL,             Colorless, End

; which of the types in wRunWildTypes each line has, in order. the first two are the types of the deck,
; and the last one is Colorless
RunWildDeckOrder:
	db 0, 1, NUM_RUN_WILD_TYPES, 1, 0, 1, 0, 1
RunWildExtraOrder:
	db 2, 3, NUM_RUN_WILD_TYPES, 2, 3

; ---- lists

RunVoltRushDeck:
	run_deck_start
	run_card LIGHTNING_ENERGY,           17
	run_card FIGHTING_ENERGY,            7
	run_card ELECTRIKE_LV13,             3
	run_card MANECTRIC_LV28,             2
	run_card PIKACHU_LV12,               3
	run_card RAICHU,                     1
	run_card MAGNEMITE,                  2
	run_card MAGNETON_LV32,              1
	run_card VOLTORB,                    2
	run_card ELECTRODE,                  1
	run_card CHINCHOU_LV14,              2
	run_card LANTURN,                    1
	run_card MAKUHITA,                   2
	run_card HARIYAMA,                   1
	run_card ELECTABUZZ_LV35,            1
	run_card SKITTY_LV14,                2
	run_card PROFESSOR_BIRCH,            2
	run_card TV_REPORTER,                2
	run_card SWITCH,                     1
	run_card POTION,                     2
	run_card ENERGY_SEARCH,              2
	run_card STRENGTH_CHARM,             1
	run_card POKE_BALL,                  1
	run_card DOUBLE_FULL_HEAL,           1
	run_deck_extra
	run_card MAREEP,                     2
	run_card FLAAFFY,                    1
	run_card ELEKID,                     1
	run_card EEVEE,                      2
	run_card JOLTEON_LV29,               1
	run_card TORCHIC,                    2
	run_card COMBUSKEN,                  1
	run_card MUDKIP,                     2
	run_card MARSHTOMP,                  1
	run_card NATU,                       1
	run_card XATU,                       1
	run_card TAILLOW,                    2
	run_card SWELLOW,                    1
	run_card ORAN_BERRY,                 1
	run_card POKE_BALL,                  1
	run_deck_end

RunFossilHuntersDeck:
	run_deck_start
	run_card FIGHTING_ENERGY,            12
	run_card GRASS_ENERGY,               7
	run_card WATER_ENERGY,               3
	run_card CLAW_FOSSIL,                3
	run_card ROOT_FOSSIL,                3
	run_card MYSTERIOUS_FOSSIL,          2
	run_card ANORITH_LV24,               2
	run_card ANORITH_LV26,               1
	run_card ARMALDO,                    1
	run_card LILEEP_LV24,                2
	run_card LILEEP_LV22,                1
	run_card CRADILY,                    1
	run_card OMANYTE,                    1
	run_card OMASTAR,                    1
	run_card KABUTO,                     1
	run_card SANDSHREW,                  3
	run_card SANDSLASH,                  1
	run_card GEODUDE_LV15,               2
	run_card GRAVELER_LV29,              1
	run_card PROFESSOR_BIRCH,            2
	run_card TV_REPORTER,                2
	run_card SWITCH,                     1
	run_card POTION,                     2
	run_card ENERGY_SEARCH,              2
	run_card STRENGTH_CHARM,             1
	run_card POKE_BALL,                  1
	run_card DOUBLE_FULL_HEAL,           1
	run_deck_extra
	run_card MYSTERIOUS_FOSSIL,          2
	run_card OMANYTE,                    1
	run_card KABUTO,                     1
	run_card RELICANTH,                  1
	run_card CUBONE,                     2
	run_card RHYHORN,                    2
	run_card RHYDON,                     1
	run_card CORSOLA,                    1
	run_card SHROOMISH,                  2
	run_card BRELOOM,                    1
	run_card GROWLITHE,                  2
	run_card ARCANINE_LV45,              1
	run_card NATU,                       1
	run_card ORAN_BERRY,                 1
	run_card POKE_BALL,                  1
	run_deck_end

RunNightPackDeck:
	run_deck_start
	run_card DARKNESS_ENERGY,            4
	run_card FIGHTING_ENERGY,            10
	run_card FIRE_ENERGY,                9
	run_card POOCHYENA_LV14,             3
	run_card MIGHTYENA,                  2
	run_card TEAM_MAGMAS_POOCHYENA_LV15, 3
	run_card TEAM_MAGMAS_MIGHTYENA_LV38, 1
	run_card TEAM_MAGMAS_MIGHTYENA_LV32, 1
	run_card HOUNDOUR,                   3
	run_card HOUNDOOM,                   2
	run_card MURKROW,                    2
	run_card SABLEYE,                    1
	run_card ABSOL_LV31,                 1
	run_card EEVEE,                      2
	run_card UMBREON,                    1
	run_card MAKUHITA,                   2
	run_card HARIYAMA,                   1
	run_card PROFESSOR_BIRCH,            2
	run_card TV_REPORTER,                2
	run_card SWITCH,                     1
	run_card POTION,                     2
	run_card ENERGY_SEARCH,              2
	run_card STRENGTH_CHARM,             1
	run_card POKE_BALL,                  1
	run_card DOUBLE_FULL_HEAL,           1
	run_deck_extra
	run_card MAGMA_ENERGY,               2
	run_card MURKROW,                    1
	run_card ABSOL_LV35,                 1
	run_card DUSKULL_LV9,                2
	run_card DUSCLOPS,                   1
	run_card SHUPPET_LV15,               2
	run_card BANETTE,                    1
	run_card EKANS,                      2
	run_card ARBOK,                      1
	run_card CARVANHA,                   2
	run_card SHARPEDO,                   1
	run_card SKITTY_LV14,                1
	run_card GRIMER,                     1
	run_card ORAN_BERRY,                 1
	run_card POKE_BALL,                  1
	run_deck_end

RunDragonsDenDeck:
	run_deck_start
	run_card FIRE_ENERGY,                13
	run_card LIGHTNING_ENERGY,           10
	run_card BAGON_LV12,                 3
	run_card BAGON_LV17,                 1
	run_card SHELGON_LV34,               2
	run_card SALAMENCE_LV60,             1
	run_card TRAPINCH,                   3
	run_card VIBRAVA_LV35,               2
	run_card FLYGON_LV57,                1
	run_card DRATINI_LV15,               2
	run_card DRAGONAIR,                  1
	run_card SWABLU,                     2
	run_card ALTARIA,                    1
	run_card PIKACHU_LV12,               2
	run_card GROWLITHE,                  2
	run_card ARCANINE_LV45,              1
	run_card SKITTY_LV14,                1
	run_card PROFESSOR_BIRCH,            2
	run_card TV_REPORTER,                2
	run_card SWITCH,                     1
	run_card POTION,                     2
	run_card ENERGY_SEARCH,              2
	run_card STRENGTH_CHARM,             1
	run_card POKE_BALL,                  1
	run_card DOUBLE_FULL_HEAL,           1
	run_deck_extra
	run_card SALAMENCE_LV54,             1
	run_card VIBRAVA_LV38,               1
	run_card RAINBOW_ENERGY,             1
	run_card HORSEA_LV17,                2
	run_card SEADRA_LV32,                1
	run_card MAGIKARP,                   2
	run_card GYARADOS,                   1
	run_card TREECKO,                    2
	run_card GROVYLE,                    1
	run_card MAKUHITA,                   2
	run_card HARIYAMA,                   1
	run_card ZIGZAGOON,                  2
	run_card LINOONE,                    1
	run_card ORAN_BERRY,                 1
	run_card POKE_BALL,                  1
	run_deck_end

; the lines of Basic, Stage 1 and Stage 2 cards that Wild Start picks from.
; their attacks only need their own type and Colorless, and a Pokemon without an Evolution is a good one
RunWildLines:
	table_width 2 * 3
.Grass
	dw TREECKO, GROVYLE_LV27, SCEPTILE_LV64
	dw WURMPLE_LV13, SILCOON, BEAUTIFLY
	dw SEEDOT, NUZLEAF_LV26, SHIFTRY_LV45
	dw EKANS, ARBOK, NULL
	dw SHROOMISH, BRELOOM, NULL
	dw KOFFING, WEEZING, NULL
	dw SEVIPER, NULL, NULL
	dw CACNEA_LV12, CACTURNE, NULL
	dw ODDISH_LV12, GLOOM, BELLOSSOM
	dw ZUBAT, GOLBAT, CROBAT
	dw TEAM_AQUAS_SEVIPER, NULL, NULL
	dw NINCADA_LV14, NINJASK_LV30, NULL
	dw GULPIN, SWALOT, NULL
	dw SURSKIT, MASQUERAIN, NULL
	dw HERACROSS, NULL, NULL
	dw PINSIR, NULL, NULL
	dw TROPIUS, NULL, NULL
.Fire
	dw TORCHIC, COMBUSKEN_LV29, BLAZIKEN_LV50
	dw GROWLITHE, ARCANINE_LV45, NULL
	dw NUMEL_LV13, CAMERUPT, NULL
	dw CYNDAQUIL_LV14, QUILAVA, NULL
	dw TEAM_MAGMAS_NUMEL, TEAM_MAGMAS_CAMERUPT, NULL
	dw VULPIX, NINETALES, NULL
	dw TEAM_MAGMAS_HOUNDOUR_LV13, TEAM_MAGMAS_HOUNDOOM_LV34, NULL
	dw TEAM_MAGMAS_TORKOAL, NULL, NULL
	dw CHARMANDER, CHARMELEON, CHARIZARD
.Water
	dw MUDKIP, MARSHTOMP, SWAMPERT
	dw LOTAD, LOMBRE_LV24, LUDICOLO
	dw WINGULL, PELIPPER, NULL
	dw WAILMER_LV22, WAILORD, NULL
	dw GOLDEEN, SEAKING, NULL
	dw CARVANHA, SHARPEDO, NULL
	dw MARILL, AZUMARILL, NULL
	dw CLAMPERL, HUNTAIL, NULL
	dw FEEBAS, MILOTIC, NULL
	dw SPHEAL, SEALEO, WALREIN
	dw MAGIKARP, GYARADOS, NULL
	dw HORSEA_LV14, SEADRA_LV32, NULL
	dw TEAM_AQUAS_CARVANHA_LV19, TEAM_AQUAS_SHARPEDO_LV36, NULL
	dw TEAM_AQUAS_CORPHISH_LV12, TEAM_AQUAS_CRAWDAUNT_LV34, NULL
	dw TEAM_AQUAS_SPHEAL_LV16, TEAM_AQUAS_SEALEO_LV32, TEAM_AQUAS_WALREIN
	dw SNORUNT_LV12, GLALIE, NULL
	dw CORPHISH_LV14, CRAWDAUNT_LV42, NULL
	dw CORSOLA, NULL, NULL
	dw TENTACOOL, TENTACRUEL, NULL
	dw RELICANTH, NULL, NULL
.Lightning
	dw PIKACHU_LV12, RAICHU, NULL
	dw ELECTRIKE_LV15, MANECTRIC_LV35, NULL
	dw ELECTABUZZ_LV35, NULL, NULL
	dw MAGNEMITE_LV11, MAGNETON_LV32, NULL
	dw TEAM_AQUAS_ELECTRIKE_LV12, TEAM_AQUAS_MANECTRIC_LV32, NULL
	dw CHINCHOU_LV12, LANTURN, NULL
	dw MAREEP, FLAAFFY, NULL
	dw TEAM_AQUAS_CHINCHOU, TEAM_AQUAS_LANTURN, NULL
	dw VOLTORB, ELECTRODE, NULL
.Fighting
	dw PHANPY, DONPHAN, NULL
	dw MAKUHITA_LV14, HARIYAMA, NULL
	dw ONIX, NULL, NULL
	dw SANDSHREW, SANDSLASH, NULL
	dw MEDITITE_LV13, MEDICHAM_LV32, NULL
	dw GEODUDE_LV15, GRAVELER_LV29, GOLEM
	dw GROUDON, NULL, NULL
	dw TEAM_MAGMAS_RHYHORN_LV19, TEAM_MAGMAS_RHYDON_LV36, NULL
	dw TEAM_MAGMAS_ARON_LV13, TEAM_MAGMAS_LAIRON_LV30, TEAM_MAGMAS_AGGRON
	dw MACHOP, MACHOKE, MACHAMP
	dw RHYHORN, RHYDON, NULL
.Psychic
	dw RALTS_LV14, KIRLIA_LV30, GARDEVOIR
	dw DUSKULL_LV9, DUSCLOPS, NULL
	dw BALTOY_LV11, CLAYDOL_LV36, NULL
	dw NATU, XATU, NULL
	dw WOBBUFFET, NULL, NULL
	dw TEAM_MAGMAS_BALTOY, TEAM_MAGMAS_CLAYDOL, NULL
	dw SHUPPET_LV12, BANETTE, NULL
	dw SPOINK_LV14, GRUMPIG, NULL
	dw CHIMECHO, NULL, NULL
.Colorless
	dw SLAKOTH, VIGOROTH, SLAKING
	dw ZIGZAGOON, LINOONE, NULL
	dw SKITTY_LV15, DELCATTY_LV31, NULL
	dw TAILLOW, SWELLOW, NULL
	dw ZANGOOSE, NULL, NULL
	dw SPEAROW, FEAROW, NULL
	dw KECLEON, NULL, NULL
	dw TEAM_MAGMAS_ZANGOOSE, NULL, NULL
	dw WHISMUR, LOUDRED, EXPLOUD
	dw SENTRET, FURRET, NULL
	dw SPINDA, NULL, NULL
	dw DODUO, DODRIO, NULL
.End
DEF NUM_RUN_WILD_LINES EQU 87
	assert_table_length NUM_RUN_WILD_LINES
