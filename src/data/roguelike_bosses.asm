; augments of the bosses (see RunMakeBossAugments in engine/roguelike_augments.asm)

; battle (0 is the first one) and its list
RunBossAugments:
	dbw 3, .FirstBoss
	dbw 7, .SecondBoss
	dbw 9, .ThirdBoss
	db $ff

; which card of RunBossCards (0 or 1), and RUN_AUGMENT_* constant.
; the ones with the same card go together, and RUN_AUGMENT_TOUGH goes first
.FirstBoss
	db 0, RUN_AUGMENT_TOUGH
	db $ff

.SecondBoss
	db 0, RUN_AUGMENT_TOUGH
	db 0, RUN_AUGMENT_TOUGH
	db 0, RUN_AUGMENT_SHIELDED ; the type is in RunBossCards
	db $ff

.ThirdBoss
	db 0, RUN_AUGMENT_TOUGH
	db 0, RUN_AUGMENT_TOUGH
	db 0, RUN_AUGMENT_TOUGH
	db 0, RUN_AUGMENT_PIERCING
	db 1, RUN_AUGMENT_TOUGH
	db 1, RUN_AUGMENT_TOUGH
	db 1, RUN_AUGMENT_TOUGH
	db 1, RUN_AUGMENT_STUNNING
	db $ff

; the Pokemon of each boss that get augments (strong ones that the computer often has in play), and the type for RUN_AUGMENT_SHIELDED, which is a Weakness of the first one
MACRO run_boss_cards
	db \1_DECK_ID
	dw \2, \3
	db \4
ENDM

DEF RUN_BOSS_CARDS_SIZE EQU 6

RunBossCards:
	run_boss_cards ROCK_CRUSHER,         ONIX,          ARMALDO,              WATER
	run_boss_cards FLOWER_POWER,         SCEPTILE_LV67, GROVYLE_LV27,         FIRE
	run_boss_cards STRANGE_PSYSHOCK,     MEWTWO_EX,     WOBBUFFET,            PSYCHIC
	run_boss_cards FIRST_STRIKE,         HITMONCHAN_EX, HARIYAMA_LV36,        PSYCHIC
	run_boss_cards GO_GO_RAIN_DANCE,     WAILORD_EX,    LUDICOLO,             LIGHTNING
	run_boss_cards ZAPPING_SELFDESTRUCT, ELECTABUZZ_EX, MANECTRIC_LV35,       FIGHTING
	run_boss_cards FIRE_CHARGE,          CAMERUPT,      TYPHLOSION_EX,        WATER
	run_boss_cards WONDERS_OF_SCIENCE,   WEEZING,       DUSTOX,               PSYCHIC
	run_boss_cards LEGENDARY_ARTICUNO,   SWAMPERT_EX,   SWAMPERT,             GRASS
	run_boss_cards LEGENDARY_MOLTRES,    BLAZIKEN_EX,   BLAZIKEN,             WATER
	run_boss_cards LEGENDARY_ZAPDOS,     GARDEVOIR_EX,  GARDEVOIR,            PSYCHIC
	run_boss_cards LEGENDARY_DRAGONITE,  TEAM_MAGMAS_GROUDON, TEAM_MAGMAS_ZANGOOSE, GRASS
	db $ff
