; the battles of a run (see engine/roguelike.asm)
MACRO run_battle
	db \1 ; number of Prize cards
	db \2.end - \2 ; size of the pool
	dw \2 ; opponents that can be picked
	db \3 ; song for the introduction of the opponent
	db \4 ; RUN_BATTLE_* flags
ENDM

DEF RUN_BATTLE_THEME EQU 4
DEF RUN_BATTLE_FLAGS EQU 5
DEF RUN_BATTLE_SIZE  EQU 6

RunBattles:
	table_width RUN_BATTLE_SIZE
	run_battle PRIZES_2, RunOpponents_Early,       MUSIC_MATCH_START_1, 0
	run_battle PRIZES_3, RunOpponents_Early,       MUSIC_MATCH_START_1, 0
	run_battle PRIZES_3, RunOpponents_Early,       MUSIC_MATCH_START_1, 0
	run_battle PRIZES_4, RunOpponents_FirstBoss,   MUSIC_MATCH_START_2, RUN_BATTLE_BOSS
	run_battle PRIZES_4, RunOpponents_Middle,      MUSIC_MATCH_START_1, 0
	run_battle PRIZES_4, RunOpponents_Middle,      MUSIC_MATCH_START_1, 0
	run_battle PRIZES_4, RunOpponents_Middle,      MUSIC_MATCH_START_1, 0
	run_battle PRIZES_5, RunOpponents_SecondBoss,  MUSIC_MATCH_START_2, RUN_BATTLE_BOSS
	run_battle PRIZES_5, RunOpponents_Late,        MUSIC_MATCH_START_1, 0
	run_battle PRIZES_6, RunOpponents_ThirdBoss,   MUSIC_MATCH_START_2, RUN_BATTLE_BOSS
	run_battle PRIZES_6, RunOpponents_FinalBoss,   MUSIC_MATCH_START_3, RUN_BATTLE_FINAL
	assert_table_length NUM_RUN_BATTLES

RunOpponents_Early:
	db EXCAVATION_DECK_ID
	db WATERFRONT_POKEMON_DECK_ID
	db LONELY_FRIENDS_DECK_ID
	db PIKACHU_DECK_ID
	db ETCETERA_DECK_ID
	db FLOWER_GARDEN_DECK_ID
	db GHOST_DECK_ID
	db NAP_TIME_DECK_ID
	db FLYIN_POKEMON_DECK_ID
	db LOVELY_NIDORAN_DECK_ID
	db ANGER_DECK_ID
	db MUSCLES_FOR_BRAINS_DECK_ID
.end

RunOpponents_Middle:
	db HEATED_BATTLE_DECK_ID
	db LOVE_TO_BATTLE_DECK_ID
	db BLISTERING_POKEMON_DECK_ID
	db HARD_POKEMON_DECK_ID
	db SOUND_OF_THE_WAVES_DECK_ID
	db BOOM_BOOM_SELFDESTRUCT_DECK_ID
	db POWER_GENERATOR_DECK_ID
	db KALEIDOSCOPE_DECK_ID
	db STRANGE_POWER_DECK_ID
	db POISON_DECK_ID
	db FLAMETHROWER_DECK_ID
	db RESHUFFLE_DECK_ID
.end

RunOpponents_FirstBoss:
	db FIRST_STRIKE_DECK_ID
	db ROCK_CRUSHER_DECK_ID
	db STRANGE_PSYSHOCK_DECK_ID
	db WONDERS_OF_SCIENCE_DECK_ID
.end

RunOpponents_SecondBoss:
	db GO_GO_RAIN_DANCE_DECK_ID
	db ZAPPING_SELFDESTRUCT_DECK_ID
	db FLOWER_POWER_DECK_ID
	db FIRE_CHARGE_DECK_ID
.end

RunOpponents_Late:
	db POWERFUL_RONALD_DECK_ID
	db INVINCIBLE_RONALD_DECK_ID
	db LIGHTNING_AND_FIRE_DECK_ID
	db WATER_AND_FIGHTING_DECK_ID
	db GRASS_AND_PSYCHIC_DECK_ID
.end

RunOpponents_ThirdBoss:
RunOpponents_FinalBoss:
	db LEGENDARY_MOLTRES_DECK_ID
	db LEGENDARY_ZAPDOS_DECK_ID
	db LEGENDARY_ARTICUNO_DECK_ID
	db LEGENDARY_DRAGONITE_DECK_ID
RunOpponents_ThirdBoss.end
	db LEGENDARY_RONALD_DECK_ID
RunOpponents_FinalBoss.end
