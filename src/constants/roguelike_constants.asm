; Roguelike mode (engine/roguelike.asm)

; change this when wRunData changes, so that a run saved with the old format is dropped instead of misread
DEF RUN_DATA_VERSION EQU 6
; runs of this version only lack the last part of wRunData
DEF RUN_DATA_OLD_VERSION EQU 4
DEF RUN_DATA_OLD_SIZE EQU $3a

DEF NUM_RUN_BATTLES EQU 11
DEF MAX_RUN_LOSSES  EQU 3
DEF RUN_FIRST_FATAL_BATTLE EQU 9 ; from this battle on (0 is the first one), a single loss ends the run
DEF MAX_RUN_DATA_SIZE EQU $60
DEF NUM_RUN_WEAK_OPPONENTS EQU 2 ; how many battles start the run against a deck that is weak to the starter deck
DEF NUM_RUN_BATTLE_PACKS EQU 3 ; booster packs after each battle, won or lost
DEF NUM_RUN_COINS   EQU 5 ; coins flipped for more booster packs after each win
DEF NUM_RUN_LOSS_COINS EQU 3 ; and after each loss
DEF NUM_RUN_OFFERS  EQU 3 ; staple Trainers to choose from after a boss
; chance out of 100 that a booster pack is one of RunSpecialPacks: a whole evolution line,
; or 3 copies of a good Basic Pokemon. each one can only come up once in a run
DEF RUN_SPECIAL_PACK_CHANCE EQU 1

; coins to spend in the shop (engine/roguelike_shop.asm)
DEF RUN_SHOP_COINS_WIN  EQU 2
DEF RUN_SHOP_COINS_BOSS EQU 5 ; instead of the 2
DEF RUN_SHOP_COINS_GOAL EQU 2
DEF NUM_RUN_SHOP_PACKS  EQU 3 ; booster packs for sale each time
DEF NUM_RUN_SHOP_AUGMENTS EQU 1

; kinds of augments (engine/roguelike_augments.asm)
DEF RUN_AUGMENT_TOUGH    EQU 1 ; more HP
DEF RUN_AUGMENT_PIERCING EQU 2 ; its attacks ignore Resistance
DEF RUN_AUGMENT_STUNNING EQU 3 ; its attacks may Paralyze
DEF RUN_AUGMENT_BORROWED EQU 4 ; an attack from another card
DEF RUN_AUGMENT_NIMBLE   EQU 5 ; lower Retreat Cost
DEF RUN_AUGMENT_SHIELDED EQU 8 ; to 15: Resistance to the type that is that many after FIRE
DEF RUN_AUGMENT_DONOR    EQU 16 ; to 19: not an augment, but the card and slot that RUN_AUGMENT_BORROWED is from
DEF RUN_AUGMENT_POWERED  EQU 20 ; to 23: more damage for the attack in that slot
DEF NUM_RUN_AUGMENT_KINDS  EQU 7 ; at most 7, since the offers are bits of wRunRewardAugment
DEF NUM_RUN_AUGMENT_OFFERS EQU 3
DEF NUM_RUN_AUGMENT_TYPES EQU 8
DEF RUN_AUGMENT_HP        EQU 10
DEF RUN_AUGMENT_DAMAGE    EQU 10
DEF NUM_RUN_AUGMENTS      EQU 12 ; entries in wRunAugments. 3 bosses and 3 shops give one each, and some need 2 entries
DEF MAX_RUN_CARD_AUGMENTS EQU 2 ; most on a card

; wRunShopState constants
	const_def
	const RUN_SHOP_CLOSED
	const RUN_SHOP_NEW  ; opens after the rewards, and what's for sale hasn't been picked
	const RUN_SHOP_OPEN

; chance out of 100 that a staple Trainer is one of the rare ones
DEF RUN_RARE_CHANCE_BASE   EQU 10 ; at the start, and after getting a rare one
DEF RUN_RARE_CHANCE_COMMON EQU 10 ; added for each one that isn't rare
DEF RUN_RARE_CHANCE_GOAL   EQU 15 ; added for each goal met
DEF NUM_RUN_PACK_OFFERS EQU 3 ; sets to choose from for each booster pack
DEF NUM_RUN_START_PACKS  EQU 5 ; booster packs to open before the first battle
DEF NUM_RUN_BASIC_ENERGY EQU 20 ; basic Energy of each type added to the starter deck

; size of the save data that the run and the story each have their own copy of (see RunBlockParts):
; card collection, the 4 decks, the selected deck and the saved duel
DEF RUN_BLOCK_SIZE EQU CARD_COLLECTION_SIZE + 4 * DECK_STRUCT_SIZE + 1 + SAVE_DUEL_SIZE

DEF RUN_MENU_PARAMS_SIZE EQU $11 ; same as wStartMenuParams

; wRunState constants
	const_def
	const RUN_STATE_NONE   ; no run in progress
	const RUN_STATE_LADDER ; choosing what to do before the next battle
	const RUN_STATE_WON    ; beat the final boss

; sRunPhase constants: whose cards are in SRAM0
	const_def
	const RUN_PHASE_STORY   ; the story's
	const RUN_PHASE_OPENING ; the run's are being copied there. the story's are all in sRunStoryBlock
	const RUN_PHASE_OPEN    ; the run's
	const RUN_PHASE_CLOSING ; the story's are being copied back. the run's are all in sRunBlock

; goals of a battle (see RunGoals)
	const_def
	const RUN_GOAL_NONE           ; 0
	const RUN_GOAL_FEW_EVOLUTIONS ; 1
	const RUN_GOAL_FEW_TRAINERS   ; 2
	const RUN_GOAL_QUICK_WIN      ; 3
	const RUN_GOAL_FULL_BENCH     ; 4
	const RUN_GOAL_ONE_TYPE       ; 5
	const RUN_GOAL_ONLY_EX        ; 6
	const RUN_GOAL_NO_KNOCK_OUTS  ; 7
	const RUN_GOAL_DRAW_IT_ALL    ; 8
DEF NUM_RUN_GOALS EQU const_value - 1

DEF RUN_MAX_EVOLUTIONS     EQU 6 ; for RUN_GOAL_FEW_EVOLUTIONS
DEF RUN_MAX_TRAINERS       EQU 13 ; for RUN_GOAL_FEW_TRAINERS, in runs without wRunMaxTrainers
DEF RUN_QUICK_WIN_TURNS    EQU 6 ; for RUN_GOAL_QUICK_WIN: this many turns, plus 1 for each Prize card
DEF NUM_RUN_FIRST_GOALS    EQU RUN_GOAL_QUICK_WIN ; the first battle only has goals up to this one, which a starter deck can meet
DEF RUN_DRAW_IT_ALL_MAX_BATTLE EQU 7 ; RUN_GOAL_DRAW_IT_ALL can't come up after this battle, so that the last ones are won normally
DEF RUN_ONLY_EX_MIN_BATTLE EQU 4 ; RUN_GOAL_ONLY_EX can't come up before this battle (0 is the first one)

; flags of a goal in RunGoals
	const_def
	const RUN_GOAL_DECK_F ; depends on the deck, so it's checked before the battle
	const RUN_GOAL_HARD_F ; also gives a staple Trainer

DEF RUN_GOAL_DECK EQU 1 << RUN_GOAL_DECK_F
DEF RUN_GOAL_HARD EQU 1 << RUN_GOAL_HARD_F

; flags of a battle in RunBattles
	const_def
	const RUN_BATTLE_BOSS_F
	const RUN_BATTLE_FINAL_F

DEF RUN_BATTLE_BOSS  EQU 1 << RUN_BATTLE_BOSS_F
DEF RUN_BATTLE_FINAL EQU (1 << RUN_BATTLE_FINAL_F) | RUN_BATTLE_BOSS

; points that make the score of a run. they are kept in units of RUN_SCORE_UNIT, to fit in a byte
DEF RUN_SCORE_UNIT       EQU 50
DEF RUN_SCORE_WIN        EQU 100
DEF RUN_SCORE_BOSS       EQU 250
DEF RUN_SCORE_FINAL_BOSS EQU 500
DEF RUN_SCORE_GOAL       EQU 50
DEF RUN_SCORE_HARD_GOAL  EQU 100

; decks to start a run with
DEF NUM_RUN_STARTERS    EQU 8
DEF NUM_RUN_EXTRA_CARDS EQU 20 ; that come with each of the decks that have to be unlocked
DEF NUM_RUN_WILD_TYPES  EQU 6 ; not counting Colorless
DEF RUN_STARTER_SIZE   EQU 9 ; of an entry in RunStarters
DEF RUN_WILD_TYPE_SIZE EQU 5 ; of an entry in RunWildTypes
DEF RUN_WILD_LINE_SIZE EQU 6 ; of an entry in RunWildLines
DEF RUN_WILD_MIN_POKEMON       EQU 21
DEF RUN_WILD_MIN_EXTRA_POKEMON EQU 15
DEF wRunWildUsed EQUS "wDuelTempList" ; TRUE for each of RunWildLines that was picked

DEF RUN_MISSION_MET_F EQU 7 ; of wRunMission

DEF wRunTypeCounts EQUS "wDuelTempList" ; number of Pokemon of each type in the starter deck
