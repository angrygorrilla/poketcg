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

; the pools are ordered by how often the computer won with each deck against the starter decks,
; when it played both sides (about 12 duels with 4 Prize cards for each deck)

; the first battles are against one of these instead, in the order of TYPE_PKMN_*: trainers with mostly Pokemon that are weak to
; the main type of the starter deck
MACRO run_weak_opponents
	db \1.end - \1 ; size of the pool
	dw \1
ENDM

RunWeakOpponents:
	table_width 3
	run_weak_opponents RunOpponents_WeakToFire
	run_weak_opponents RunOpponents_WeakToGrass
	run_weak_opponents RunOpponents_WeakToLightning
	run_weak_opponents RunOpponents_WeakToWater
	run_weak_opponents RunOpponents_WeakToFighting
	run_weak_opponents RunOpponents_WeakToPsychic
	run_weak_opponents RunOpponents_Early ; no starter deck is mostly Metal
	run_weak_opponents RunOpponents_WeakToDarkness
	run_weak_opponents RunOpponents_Early ; Colorless isn't used
	assert_table_length NUM_TYPES

RunOpponents_WeakToFire:
	db FLOWER_GARDEN_DECK_ID ; 100% of its Pokemon
	db ETCETERA_DECK_ID      ; 88%
	db POISON_DECK_ID        ; 61%
.end

RunOpponents_WeakToGrass:
	db EXCAVATION_DECK_ID     ; 57%
	db LOVE_TO_BATTLE_DECK_ID ; 55%
.end

RunOpponents_WeakToLightning:
	db WATERFRONT_POKEMON_DECK_ID ; 100%
	db SOUND_OF_THE_WAVES_DECK_ID ; 100%
	db LONELY_FRIENDS_DECK_ID     ; 66%
.end

RunOpponents_WeakToWater:
	db FLAMETHROWER_DECK_ID       ; 77%
	db BLISTERING_POKEMON_DECK_ID ; 57%
.end

RunOpponents_WeakToFighting:
	db PIKACHU_DECK_ID         ; 100%
	db POWER_GENERATOR_DECK_ID ; 100%
	db FLYIN_POKEMON_DECK_ID   ; 73%
.end

RunOpponents_WeakToPsychic:
	db NAP_TIME_DECK_ID       ; 100%
	db STRANGE_POWER_DECK_ID  ; 76%
	db LOVELY_NIDORAN_DECK_ID ; 55%
.end

; few cards are weak to it
RunOpponents_WeakToDarkness:
	db GHOST_DECK_ID            ; 43%
	db STRANGE_PSYSHOCK_DECK_ID ; 36%
.end

; 17% to 54%
RunOpponents_Early:
	db NAP_TIME_DECK_ID
	db RESHUFFLE_DECK_ID
	db FLOWER_GARDEN_DECK_ID
	db IM_RONALD_DECK_ID
	db GHOST_DECK_ID
	db FLYIN_POKEMON_DECK_ID
	db POISON_DECK_ID
	db LOVELY_NIDORAN_DECK_ID
	db BLISTERING_POKEMON_DECK_ID
	db HEATED_BATTLE_DECK_ID
	db EXCAVATION_DECK_ID
	db LONELY_FRIENDS_DECK_ID
.end

; 54% to 77%
RunOpponents_Middle:
	db HARD_POKEMON_DECK_ID
	db PIKACHU_DECK_ID
	db POWER_GENERATOR_DECK_ID
	db MUSCLES_FOR_BRAINS_DECK_ID
	db LOVE_TO_BATTLE_DECK_ID
	db SOUND_OF_THE_WAVES_DECK_ID
	db WATERFRONT_POKEMON_DECK_ID
	db ETCETERA_DECK_ID
	db KALEIDOSCOPE_DECK_ID
	db ANGER_DECK_ID
	db BOOM_BOOM_SELFDESTRUCT_DECK_ID
	db FLAMETHROWER_DECK_ID
	db STRANGE_POWER_DECK_ID
.end

; 38% to 69%
RunOpponents_FirstBoss:
	db ROCK_CRUSHER_DECK_ID
	db FLOWER_POWER_DECK_ID
	db STRANGE_PSYSHOCK_DECK_ID
	db FIRST_STRIKE_DECK_ID
.end

; 69% to 75%
RunOpponents_SecondBoss:
	db GO_GO_RAIN_DANCE_DECK_ID
	db ZAPPING_SELFDESTRUCT_DECK_ID
	db FIRE_CHARGE_DECK_ID
	db WONDERS_OF_SCIENCE_DECK_ID
.end

; 69% to 85%
RunOpponents_Late:
	db LIGHTNING_AND_FIRE_DECK_ID
	db GRASS_AND_PSYCHIC_DECK_ID
	db INVINCIBLE_RONALD_DECK_ID
	db WATER_AND_FIGHTING_DECK_ID
.end

; 38% to 69%: the computer doesn't play these tournament decks as well
RunOpponents_ThirdBoss:
	db LEGENDARY_ARTICUNO_DECK_ID
	db LEGENDARY_MOLTRES_DECK_ID
	db LEGENDARY_ZAPDOS_DECK_ID
	db LEGENDARY_DRAGONITE_DECK_ID
.end

; see engine/roguelike_boss.asm
RunOpponents_FinalBoss:
	db SHADOW_RAYQUAZA_DECK_ID
.end
