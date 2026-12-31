; Roguelike mode (engine/roguelike.asm)

DEF NUM_RUN_BATTLES EQU 11
DEF MAX_RUN_LOSSES  EQU 3
DEF NUM_RUN_COINS   EQU 5 ; coins flipped for booster packs after each win
DEF NUM_RUN_OFFERS  EQU 3 ; staple Trainers to choose from after a boss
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

; flags of a battle in RunBattles
	const_def
	const RUN_BATTLE_BOSS_F
	const RUN_BATTLE_FINAL_F

DEF RUN_BATTLE_BOSS  EQU 1 << RUN_BATTLE_BOSS_F
DEF RUN_BATTLE_FINAL EQU (1 << RUN_BATTLE_FINAL_F) | RUN_BATTLE_BOSS
