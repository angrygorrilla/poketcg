; Roguelike mode: 11 battles in a row, starting from a starter deck. The third loss ends the run.
;
; The run has its own card collection, decks and saved duel. While the mode is open they are in SRAM0,
; where the rest of the game expects them, and the story's are kept in sRunStoryBlock (see RunOpen).

MainMenu_Roguelike::
	ld a, MUSIC_STOP
	call PlaySong
	farcall LoadConsolePaletteData
	ld a, MUSIC_PC_MAIN_MENU
	ld [wDefaultSong], a
	call PlayDefaultSong
	call RunOpen
	xor a
	ld [wRunShownBattle], a
	ld a, [wRunState]
	or a ; RUN_STATE_NONE
	jr nz, .resume
	call RunStart
	jr c, .close
.resume
	call RunResumeBattle
	call RunHub
.close
	call RunClose
	farcall WhiteOutDMGPals
	call DoFrameIfLCDEnabled
	ld a, MUSIC_STOP
	call PlaySong
	xor a ; go back to the start menu without the opening
	ld [wLastSelectedStartMenuItem], a
	scf
	ret

; ---- save data

; each entry is a part of SRAM0 that the run and the story both have
MACRO run_block_part
	dw \1, \2
ENDM

RunBlockParts:
	run_block_part sCardCollection,        CARD_COLLECTION_SIZE
	run_block_part sBuiltDecks,            sBuiltDecksEnd - sBuiltDecks
	run_block_part sCurrentlySelectedDeck, 1
	run_block_part sCurrentDuel,           SAVE_DUEL_SIZE
	dw NULL

; copies the parts of SRAM0 to the block at de (in SRAM3)
RunCopyToBlock:
	ld hl, RunBlockParts
.loop_parts
	call .GetPart
	ret z
	push hl
	ld l, c
	ld h, b
	ld_de_var wRunCopyDest
	ld_var_var wRunCopyCount, wRunCopySize
.loop_bytes
	xor a ; BANK("SRAM0")
	call BankswitchSRAM
	ld c, [hl]
	inc hl
	ld a, BANK(sRunBlock)
	call BankswitchSRAM
	ld a, c
	ld [de], a
	inc de
	call RunDecrementCopyCount
	jr nz, .loop_bytes
	ld_var_de wRunCopyDest
	pop hl
	jr .loop_parts

; input:
;	hl = position in RunBlockParts
;	de = position in the block
; output:
;	bc = address of this part in SRAM0
;	wRunCopySize = size
;	wRunCopyDest = position in the block
;	z set if there are no more parts
.GetPart
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jp z, RunCloseSRAM
	ld a, [hli]
	ld [wRunCopySize + 0], a
	ld a, [hli]
	ld [wRunCopySize + 1], a
	ld_var_de wRunCopyDest
	or 1 ; nz
	ret

; copies the block at de (in SRAM3) to its parts in SRAM0
RunCopyFromBlock:
	ld hl, RunBlockParts
.loop_parts
	call RunCopyToBlock.GetPart
	ret z
	push hl
	ld l, c
	ld h, b
	ld_de_var wRunCopyDest
	ld_var_var wRunCopyCount, wRunCopySize
.loop_bytes
	ld a, BANK(sRunBlock)
	call BankswitchSRAM
	ld a, [de]
	inc de
	ld c, a
	xor a ; BANK("SRAM0")
	call BankswitchSRAM
	ld [hl], c
	inc hl
	call RunDecrementCopyCount
	jr nz, .loop_bytes
	pop hl
	jr .loop_parts

; decrements wRunCopyCount. returns z set if it's 0
RunDecrementCopyCount:
	push hl
	push bc
	ld hl, wRunCopyCount
	ld a, [hli]
	ld b, [hl]
	ld c, a
	dec bc
	ld [hl], b
	dec hl
	ld [hl], c
	ld a, b
	or c
	pop bc
	pop hl
	ret

; back to SRAM0, disabled. returns z set
RunCloseSRAM:
	xor a ; BANK("SRAM0")
	call BankswitchSRAM
	call DisableSRAM
	ret

; a = RUN_PHASE_* constant
RunSetPhase:
	push af
	ld a, BANK(sRunPhase)
	call BankswitchSRAM
	pop af
	ld [sRunPhase], a
	jr RunCloseSRAM

; erases the run data if it was never initialized
RunInitSaveData:
	ld a, BANK(sRunMagic)
	call BankswitchSRAM
	ld hl, sRunMagic
	ld a, [hli]
	cp $52
	jr nz, .init
	ld a, [hl]
	cp $47
	jr z, RunCloseSRAM
.init
	ld hl, sRunMagic
	ld bc, sRunBlock - sRunMagic
	xor a
	call FillMemoryWithA
	ld a, $52
	ld [sRunMagic + 0], a
	ld a, $47
	ld [sRunMagic + 1], a
	jr RunCloseSRAM

; keeps the story's cards aside and puts the run's in SRAM0.
; whenever the power is cut, sRunPhase tells RunRestoreStory what to do
RunOpen:
	call RunInitSaveData
	ld de, sRunStoryBlock
	call RunCopyToBlock
	ld a, RUN_PHASE_OPENING
	call RunSetPhase
	ld de, sRunBlock
	call RunCopyFromBlock
	ld a, RUN_PHASE_OPEN
	call RunSetPhase
	ld a, TRUE
	ld [wRunActive], a
; load the state of the run
	ld a, BANK(sRunData)
	call BankswitchSRAM
	ld hl, sRunVersion
	ld a, [hl]
	cp RUN_DATA_VERSION
	jr z, .version_ok
	ld [hl], RUN_DATA_VERSION
	cp RUN_DATA_OLD_VERSION
	ld hl, sRunData + RUN_DATA_OLD_SIZE
	ld bc, MAX_RUN_DATA_SIZE - RUN_DATA_OLD_SIZE
	jr z, .clear
	ld hl, sRunData
	ld bc, MAX_RUN_DATA_SIZE
.clear
	xor a ; RUN_STATE_NONE
	call FillMemoryWithA
.version_ok
	ld hl, sRunData
	ld de, wRunData
	ld bc, wRunDataEnd - wRunData
	call CopyDataHLtoDE
	; runs from before Shadow Rayquaza ex have another final boss
	ld a, [wRunInBattle]
	or a
	jr nz, .keep_final_boss
	ld a, SHADOW_RAYQUAZA_DECK_ID
	ld [wRunOpponents + NUM_RUN_BATTLES - 1], a
.keep_final_boss
	jp RunCloseSRAM

; if the game was turned off during a run, saves the run and restores the story's cards.
; it must run before anything uses the story's save data
RunRestoreStory::
	call RunInitSaveData
	ld a, BANK(sRunPhase)
	call BankswitchSRAM
	ld a, [sRunPhase]
	ld b, a
	call RunCloseSRAM
	ld a, b
	or a ; RUN_PHASE_STORY
	ret z
	cp RUN_PHASE_OPEN
	jr nz, RunClose.restore
;	fallthrough

; saves the run's cards and puts the story's back in SRAM0
RunClose:
	ld de, sRunBlock
	call RunCopyToBlock
	ld a, RUN_PHASE_CLOSING
	call RunSetPhase
.restore
	ld de, sRunStoryBlock
	call RunCopyFromBlock
	xor a ; FALSE
	ld [wRunActive], a
	; a = RUN_PHASE_STORY
	jp RunSetPhase

; saves the state of the run
RunSave:
	push hl
	push de
	push bc
	ld a, BANK(sRunData)
	call BankswitchSRAM
	ld hl, wRunData
	ld de, sRunData
	ld bc, wRunDataEnd - wRunData
	call CopyDataHLtoDE
	call RunCloseSRAM
	pop bc
	pop de
	pop hl
	ret

; ---- text and menus

; prints text hl at x = d, y = e
RunPrint:
	call InitTextPrinting
	jp PrintTextNoDelay

; clears the screen to print text and menus
RunClearScreen:
	call ResetDoFrameFunction ; left over from a duel
	call EnableAndClearSpriteAnimations
	call Set_OBJ_8x8
	call DisableLCD
	farcall InitMenuScreen
	lb de, $30, $bf
	call SetupText
	ld a, $4
	ld [wTextBoxFrameType], a
	ld a, 1 ; SINGLE_SPACED
	ld [wLineSeparation], a
	ret

; shows the card in wLoadedCard1
RunOpenCardPage:
	; like in a duel: the text can't use the tiles of the card's picture
	lb de, $38, $9f
	call SetupText
	bank1call OpenCardPage_FromHand
	ret

; shows a message in a text box at the bottom, and waits for a button
RunMessage:
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	jp PrintScrollableText_NoTextBoxLabel

; draws the menu of parameters hl and waits for a choice
; output:
;	a = chosen item, or $ff if B was pressed
RunMenu:
	; copy the parameters where InitAndPrintMenu can read them, since it's in another bank
	ld de, wStartMenuParams
	ld bc, RUN_MENU_PARAMS_SIZE
	call CopyDataHLtoDE
	ld hl, wStartMenuParams
	xor a
	farcall InitAndPrintMenu
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	call HandleMenuInput
	jr nc, .wait_input
	ldh a, [hCurMenuItem]
	ret

; loads the opponent of the current battle:
; wNPCDuelDeckID, wOpponentName, wOpponentPortrait, wDuelTheme
RunLoadOpponent:
	call RunMakeBossAugments
	ld a, [wRunBattle]
	ld c, a
	ld b, 0
	ld hl, wRunOpponents
	add hl, bc
	ld a, [hl]
	ld [wNPCDuelDeckID], a
	farcall _GetChallengeMachineDuelConfigurations
	ld a, [wDuelTheme]
	or a ; MUSIC_STOP
	ret nz
	; Ronald has a different song for each duel in the story
	ld a, MUSIC_DUEL_THEME_2
	ld [wDuelTheme], a
	ret

; loads the opponent of the current battle, with their name in wTxRam2 and the name of their deck in wTxRam2_b
RunLoadOpponentText:
	call RunLoadOpponent
	farcall GetOpponentDeckName
	ld_var_var wTxRam2, wOpponentName
	ret

; returns hl = text for the deck selection screen, which says who the next opponent is
RunGetDeckSelectionText::
	call RunLoadOpponentText
	ldtx hl, RunSelectDeckText
	ret

; returns hl = the current battle in RunBattles
RunGetBattle:
	ld a, [wRunBattle]
	add a ; *2
	ld c, a
	add a ; *4
	add c ; *6
	ld c, a
	ld b, 0
	ld hl, RunBattles
	add hl, bc
	ret

; ---- start of a run

; asks for the starter deck and sets up a new run. returns carry if the player cancelled
RunStart:
	ld a, [wHasSaveData]
	or a
	jr nz, .has_name
	farcall DisplayPlayerNamingScreen
.has_name
	call RunClearScreen
	call .PrintRecord
	farcall FlashWhiteScreen
	ldtx hl, RunIntroText
	call RunMessage
	call RunChooseStarter
	ret c
	push af

; no cards at all
	call EnableSRAM
	ld hl, sCardCollection
	ld bc, CARD_COLLECTION_SIZE
	ld a, CARD_NOT_OWNED
	call FillMemoryWithA
	ld hl, sBuiltDecks
	ld bc, sBuiltDecksEnd - sBuiltDecks
	xor a
	call FillMemoryWithA
	ld [sCurrentlySelectedDeck], a
	call DisableSRAM
	bank1call ClearSavedDuel

; the starter deck, its extra cards and basic Energy
	pop af
	call RunAddStarter
	call EnableSRAM
	ld hl, .BasicEnergy
.loop_energy
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .energy_done
	push hl
	ld hl, sCardCollection
	add hl, de
	ld a, [hl]
	and CARD_COUNT_MASK
	add NUM_RUN_BASIC_ENERGY
	ld [hl], a
	pop hl
	jr .loop_energy
.energy_done
	call DisableSRAM

	ld hl, wRunData
	ld bc, wRunDataEnd - wRunData
	xor a
	call FillMemoryWithA
	call RunPickOpponents
	call RunPickGoal
	; the goal about Trainers allows 1 more than the starter deck has
	call RunCountDeck
	ld a, [wRunDeckTrainers]
	inc a
	ld [wRunMaxTrainers], a
	ld a, RUN_RARE_CHANCE_BASE
	ld [wRunRareChance], a
	ld a, RUN_STATE_LADDER
	ld [wRunState], a
	; RunHub gives these one by one, like the ones from a battle
	ld a, NUM_RUN_START_PACKS
	ld [wRunRewardPacks], a
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	call RunSave
	call RunClearScreen
	farcall FlashWhiteScreen
	ldtx hl, RunStartPacksText
	call RunMessage
	or a
	ret

; prints how many runs were won and the best result, if there is any
.PrintRecord
	ld a, BANK(sRunsWon)
	call BankswitchSRAM
	ld a, [sRunsWon]
	ld [wTxRam3 + 0], a
	ld a, [sRunBestBattle]
	ld [wTxRam3_b + 0], a
	ld b, a
	call RunCloseSRAM
	xor a
	ld [wTxRam3 + 1], a
	ld [wTxRam3_b + 1], a
	lb de, 5, 2
	ldtx hl, RunTitleText
	push bc
	call RunPrint
	pop bc
	ld a, b
	or a
	ret z ; no runs yet
	lb de, 2, 6
	ldtx hl, RunRecordText
	call RunPrint
	; runs from before there were scores don't have one
	call RunLoadBestScore
	or a
	ret z
	call RunGetPoints
	ld_var_hl wTxRam3
	lb de, 2, 8
	ldtx hl, RunBestScoreText
	jp RunPrint

.BasicEnergy
	dw GRASS_ENERGY
	dw FIRE_ENERGY
	dw WATER_ENERGY
	dw LIGHTNING_ENERGY
	dw FIGHTING_ENERGY
	dw PSYCHIC_ENERGY
	dw NULL

; picks a random opponent for each battle, all different.
; the first ones are weak to the main type of the starter deck
RunPickOpponents:
	call RunGetMainType
	ld c, 0
	ld hl, RunBattles
	ld de, wRunOpponents
.loop_battles
	push hl
	inc hl ; prizes
	ld a, c
	cp NUM_RUN_WEAK_OPPONENTS
	jr nc, .got_pool
	; hl = entry of the main type in RunWeakOpponents
	ld a, [wRunMainType]
	ld l, a
	add a
	add l ; * 3
	add LOW(RunWeakOpponents)
	ld l, a
	ld a, HIGH(RunWeakOpponents)
	adc 0
	ld h, a
.got_pool
	ld a, [hli]
	ld b, a ; size of the pool
	ld a, [hli]
	ld h, [hl]
	ld l, a
.pick
	ld a, b
	call Random
	push hl
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [hl]
	pop hl
	call .IsPicked
	jr c, .pick
	ld [de], a
	inc de
	pop hl
	ld a, RUN_BATTLE_SIZE
	add l
	ld l, a
	jr nc, .no_carry_2
	inc h
.no_carry_2
	inc c
	ld a, c
	cp NUM_RUN_BATTLES
	jr c, .loop_battles
	ret

; returns carry if deck a is one of the first c opponents
.IsPicked
	push hl
	push bc
	ld hl, wRunOpponents
	inc c
	jr .next
.loop_picked
	cp [hl]
	scf
	jr z, .done
	inc hl
.next
	dec c
	jr nz, .loop_picked
	or a
.done
	pop bc
	pop hl
	ret

; finds the type that most of the Pokemon in the starter deck have. Colorless doesn't count,
; since almost nothing is weak to it
; output:
;	wRunMainType = TYPE_PKMN_* constant
RunGetMainType:
	bank1call LoadPlayerDeck
	ld hl, wRunTypeCounts
	ld bc, NUM_TYPES
	xor a
	call FillMemoryWithA
	ld hl, wPlayerDeck
	ld b, DECK_SIZE
.loop_cards
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	call GetCardType
	jr c, .next_card
	cp NUM_TYPES
	jr nc, .next_card ; not a Pokemon
	cp TYPE_PKMN_COLORLESS
	jr z, .next_card
	push hl
	ld hl, wRunTypeCounts
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	inc [hl]
	pop hl
.next_card
	dec b
	jr nz, .loop_cards

	ld hl, wRunTypeCounts
	lb bc, 0, 0 ; highest count, type
.loop_types
	ld a, [hli]
	cp b
	jr c, .next_type
	jr z, .next_type
	ld b, a
	ld a, c
	ld [wRunMainType], a
.next_type
	inc c
	ld a, c
	cp NUM_TYPES
	jr c, .loop_types
	ret

INCLUDE "data/roguelike_battles.asm"

; ---- between battles

RunHub:
	call RunGiveRewards
	ld a, [wRunState]
	cp RUN_STATE_WON
	jp z, RunVictory
	ld a, [wRunLosses]
	cp MAX_RUN_LOSSES
	jp nc, RunOver
	call RunShop
	call RunNewBattleIntro
	call RunDrawHub
	ld hl, .MenuParams
	call RunMenu
	cp $ff
	jr z, .quit
	ld hl, .MenuFunctions
	call JumpToFunctionInTable
	jr nc, RunHub
	ret

.quit
	call .Quit
	jr nc, RunHub
	ret

.MenuParams
	db  0, 10 ; menu coords
	db 20, 8 ; menu text box dimensions

	db  2, 11 ; text alignment for InitTextPrinting
	tx RunMenuText
	db $ff

	db 1, 11 ; cursor x, cursor y
	db 1 ; y displacement between items
	db 6 ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

; return carry to leave the hub
.MenuFunctions
	dw RunBattle
	dw RunShowGoal
	dw RunShowAugments
	dw RunEditDecks
	dw .Quit
	dw .GiveUp

; the run is always saved, so there's nothing else to do
.Quit
	call RunCoverMenu
	ldtx hl, RunQuitText
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	call YesOrNoMenuWithText_SetCursorToYes
	ccf
	ret

.GiveUp
	call RunCoverMenu
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ldtx hl, RunGiveUpText
	call YesOrNoMenuWithText
	ccf
	ret nc
	ld a, MAX_RUN_LOSSES
	ld [wRunLosses], a
	call RunSave
	or a
	ret

; erases the top of the menu, which is above the text boxes of messages
RunCoverMenu:
	xor a ; SYM_SPACE
	lb de, 0, 10
	lb bc, 20, 2
	lb hl, 0, 0
	jp FillRectangle

; shows the ladder, the losses, the next opponent and the goal
RunDrawHub:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 10
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunTitleText
	call RunPrint
	call RunGetScore
	call RunGetPoints
	ld_var_hl wTxRam3
	lb de, 11, 0
	ldtx hl, RunHubScoreText
	call RunPrint

	ld a, [wRunBattle]
	inc a
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	call RunGetBattle
	ld de, RUN_BATTLE_FLAGS
	add hl, de
	ld a, [hl]
	ldtx hl, RunBattleNumberText
	bit RUN_BATTLE_BOSS_F, a
	jr z, .got_text
	ldtx hl, RunBossNumberText
	bit RUN_BATTLE_FINAL_F, a
	jr z, .got_text
	ldtx hl, RunFinalBossText
.got_text
	lb de, 2, 1
	call RunPrint
	; there are no more shops after the last one
	ld a, [wRunBattle]
	cp NUM_RUN_BATTLES - 1
	jr nc, .no_coins
	lb de, 14, 1
	call RunPrintCoins
.no_coins

	lb de, 3, 2
	ldtx hl, RunLadderText
	call RunPrint
	ld c, 0
.loop_battles_done
	ld a, [wRunBattle]
	cp c
	jr z, .current
	push bc
	call RunGetLostBattleBit
	ld a, [hl]
	and e
	push af
	call RunGetLadderCoords
	pop af
	ld d, b
	ld e, c
	ldtx hl, RunWonIconText
	jr z, .got_icon
	ldtx hl, RunLostIconText
.got_icon
	call RunPrint
	pop bc
	inc c
	jr .loop_battles_done
.current
	call RunGetLadderCoords
	ld a, SYM_CURSOR_U
	call WriteByteToBGMap0

	call RunLoadOpponentText
	lb de, 2, 4
	ldtx hl, RunOpponentText
	call RunPrint
	ld_var_var wTxRam2, wTxRam2_b
	lb de, 2, 5
	ldtx hl, RunOpponentDeckText
	call RunPrint

	ld a, [wRunLosses]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	lb de, 2, 6
	ldtx hl, RunLossesText
	ld a, [wRunBattle]
	cp RUN_FIRST_FATAL_BATTLE
	jr c, .got_losses_text
	ldtx hl, RunFatalBattleText
.got_losses_text
	call RunPrint

	call RunLoadGoalText
	lb de, 2, 7
	ldtx hl, RunGoalText
	call RunPrint
	lb de, 2, 8
;	fallthrough

; for goals about the deck, prints whether it meets them at d, e
RunPrintDeckGoal:
	call RunGetGoal
	bit RUN_GOAL_DECK_F, [hl]
	ret z
	push de
	call RunIsDeckReady
	pop de
	ret c
	push de
	call RunCheckDeckGoal
	pop de
	ldtx hl, RunDeckMeetsGoalText
	jr c, .got_deck_text
	ldtx hl, RunDeckMissesGoalText
.got_deck_text
	jp RunPrint

; input:
;	c = battle
; output:
;	b, c = coordinates of its mark below RunLadderText, where there is a space after each boss
RunGetLadderCoords:
	ld a, c
	add 3
	ld b, a
	ld a, c
	cp 4
	jr c, .got_x
	inc b
	cp 8
	jr c, .got_x
	inc b
	cp 10
	jr c, .got_x
	inc b
.got_x
	ld c, 3
	ret

; explains the current goal and its reward
RunShowGoal:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 11
	call DrawRegularTextBox
	call RunLoadGoalText
	lb de, 2, 2
	ldtx hl, RunGoalText
	call RunPrint
	ld a, [wRunGoal]
	or a ; RUN_GOAL_NONE
	jr z, .no_reward
	lb de, 2, 5
	call RunPrintGoalReward
	ld a, [wRunRareChance]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	lb de, 2, 9
	ldtx hl, RunRareChanceText
	call RunPrint
.no_reward
	farcall FlashWhiteScreen
	call RunLoadGoalDescription
	call RunMessage
	or a
	ret

; prints the rewards for meeting the current goal at d, e
RunPrintGoalReward:
	push de
	call RunGetGoal
	ld a, [hl]
	push af
	call RunGetBattle
	ld de, RUN_BATTLE_FLAGS
	add hl, de
	pop bc
	ld c, b ; flags of the goal
	pop de
	bit RUN_BATTLE_BOSS_F, [hl]
	jr nz, .boss
	bit RUN_GOAL_HARD_F, c
	ldtx hl, RunGoalRewardText
	jr z, .got_reward
	ldtx hl, RunHardGoalRewardText
	jr .got_reward
.boss
	bit RUN_GOAL_HARD_F, c
	ldtx hl, RunBossGoalRewardText
	jr z, .got_reward
	ldtx hl, RunBossHardGoalRewardText
.got_reward
	jp RunPrint

; output:
;	hl = text ID of the description of the current goal
;	wTxRam3 = number that it may use
RunLoadGoalDescription:
	call RunGetBattle
	ld a, [hl] ; Prize cards
	add RUN_QUICK_WIN_TURNS
	ld b, a
	ld a, [wRunGoal]
	cp RUN_GOAL_FEW_TRAINERS
	jr nz, .got_number
	call RunGetMaxTrainers
	ld b, a
.got_number
	ld a, b
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	call RunGetGoal
	inc hl
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

RunEditDecks:
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	call Set_OBJ_8x16
	farcall SetDefaultPalettes
	farcall DeckSelectionMenu
	call Set_OBJ_8x8
	or a
	ret

; ---- battles

RunBattle:
	call RunIsDeckReady
	jr nc, .deck_ready
	call RunCoverMenu
	ldtx hl, RunNoDeckText
	call RunMessage
	or a
	ret

.deck_ready
	; show what a boss has before the battle
	call RunShowBossAugments
	jr z, .start
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ldtx hl, RunStartBossText
	call YesOrNoMenuWithText_SetCursorToYes
	ccf
	ret nc
.start
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	call RunLoadOpponent
	call RunGetBattle
	ld a, [hli]
	ld [wNPCDuelPrizes], a
	ld bc, RUN_BATTLE_THEME - 1
	add hl, bc
	ld a, [hl]
	ld [wMatchStartTheme], a
	xor a
	ld [wSongOverride], a
	ld [wDuelType], a ; not a link duel
	bank1call ClearSavedDuel
	call RunCheckDeckGoal
	ld a, FALSE
	jr nc, .got_goal
	inc a ; TRUE
.got_goal
	ld [wRunGoalMet], a
	ld a, TRUE
	ld [wRunInBattle], a
	call RunSave
	call RunOpponentIntro
	bank1call StartDuel_VSAIOpp
	call RunRecordResult
	or a
	ret

; returns carry if the selected deck is empty
RunIsDeckReady:
	call EnableSRAM
	ld a, [sCurrentlySelectedDeck]
	ld l, a
	ld h, DECK_STRUCT_SIZE
	call HtimesL
	ld de, sDeck1Cards
	add hl, de
	call IsPackedDeckEmpty
	jp DisableSRAM

; if the game was turned off during a battle, continues it
RunResumeBattle:
	ld a, [wRunInBattle]
	or a
	ret z
	bank1call ValidateSavedNonLinkDuelData
	jr c, .no_duel ; it was turned off before the first turn
	call RunClearScreen
	farcall FlashWhiteScreen
	ldtx hl, RunBattleContinuesText
	call RunMessage
	xor a
	ld [wSongOverride], a
	call RunMakeBossAugments
	bank1call TryContinueDuel
	jr c, .no_duel
	jr RunRecordResult

.no_duel
	xor a ; FALSE
	ld [wRunInBattle], a
	jp RunSave

; records the result of the battle that just finished, in wDuelResult
RunRecordResult:
	ld a, [wRunGoal]
	ld [wRunMission], a ; not met, or RUN_GOAL_NONE
	ld a, [wDuelResult]
	or a ; DUEL_WIN
	jr z, .won
	ld hl, wRunLosses
	inc [hl]
	ld a, [wRunBattle]
	cp RUN_FIRST_FATAL_BATTLE
	jr c, .not_fatal
	ld [hl], MAX_RUN_LOSSES
.not_fatal
	ld a, [hl]
	cp MAX_RUN_LOSSES
	jp nc, .save
	call RunOpenShopAfterBoss
; the run goes on with the next battle, with booster packs but no Trainer
	ld a, [wRunBattle]
	ld c, a
	call RunGetLostBattleBit
	ld a, [hl]
	or e
	ld [hl], a
	ld hl, wRunBattle
	inc [hl]
	ld a, TRUE
	ld [wRunAnnounceLoss], a
	ld a, NUM_RUN_LOSS_COINS
	ld [wRunRewardCoins], a
	call .AddPacks
	call RunPickGoal
	jp .save
.won
	call RunCheckGoal
	ld hl, wRunMission
	ld a, [hl]
	or a ; RUN_GOAL_NONE
	jr z, .got_mission
	ld a, [wRunGoalMet]
	or a
	jr z, .got_mission
	set RUN_MISSION_MET_F, [hl]
.got_mission
	call RunOpenShopAfterBoss
	ld hl, wRunWins
	inc [hl]
	ld a, [wRunBattle]
	inc a
	ld [wRunBattle], a
	cp NUM_RUN_BATTLES
	jr c, .rewards
	; no more battles, so there's no use for rewards
	ld a, RUN_STATE_WON
	ld [wRunState], a
	jr .save
.rewards
	ld a, NUM_RUN_COINS
	ld [wRunRewardCoins], a
	call .AddPacks
	; a staple Trainer: choose 1 of 3 after a boss, or a random one
	call RunGetBattle
	ld bc, RUN_BATTLE_FLAGS - RUN_BATTLE_SIZE ; the battle that was just won
	add hl, bc
	bit RUN_BATTLE_BOSS_F, [hl]
	jr z, .random_staple
	; the offers are picked after the goal, which raises the chance of rare ones
	ld a, TRUE
	ld [wRunRewardOffers], a
	ld a, TRUE
	ld [wRunRewardAugment], a
	ld a, RUN_SHOP_COINS_BOSS
	call RunAddCoins
	jr .goal
.random_staple
	ld a, RUN_SHOP_COINS_WIN
	call RunAddCoins
	ld hl, wRunRewardTrainers
	inc [hl]
.goal
	ld a, [wRunGoalMet]
	or a
	jr z, .next_goal
	ld a, RUN_SHOP_COINS_GOAL
	call RunAddCoins
	ld b, RUN_RARE_CHANCE_GOAL
	call RunRaiseRareChance
	ld a, [wRunGoal]
	ld [wRunRewardGoal], a
	call RunAddGoalScore
	; one of RunSpecialPacks for a boss, or a normal booster pack
	ld hl, wRunRewardPacks
	ld a, [wRunRewardOffers] ; TRUE if it was a boss
	or a
	jr z, .got_pack_type
	ld hl, wRunRewardSpecialPacks
.got_pack_type
	inc [hl]
	call RunGetGoal
	bit RUN_GOAL_HARD_F, [hl]
	jr z, .next_goal
	ld hl, wRunRewardTrainers
	inc [hl]
.next_goal
	ld a, [wRunRewardOffers]
	or a
	call nz, RunPickOffers
	call RunPickGoal
.save
	xor a ; FALSE
	ld [wRunInBattle], a
	call RunSave
	bank1call ClearSavedDuel
	ret

; booster packs that don't depend on the coins
.AddPacks
	ld hl, wRunRewardPacks
	ld a, [hl]
	add NUM_RUN_BATTLE_PACKS
	ld [hl], a
	ret

; input:
;	c = battle
; output:
;	hl, e = byte and bit of wRunLostBattles
RunGetLostBattleBit:
	push bc
	ld hl, wRunLostBattles
	ld a, c
	cp 8
	jr c, .got_byte
	inc hl
	sub 8
.got_byte
	ld b, a
	inc b
	ld a, $80
.loop_shift
	rlca
	dec b
	jr nz, .loop_shift
	ld e, a
	pop bc
	ret

; ---- rewards

; gives every reward that hasn't been given yet.
; each one is crossed off before it's given, so turning the game off can't repeat it
RunGiveRewards:
	ld a, [wRunMission]
	or a
	call nz, RunAnnounceMission
	ld a, [wRunAnnounceLoss]
	or a
	call nz, RunAnnounceLoss
	ld a, [wRunRewardGoal]
	or a ; RUN_GOAL_NONE
	call nz, RunAnnounceGoal
.packs
	xor a
	ld [wAnotherBoosterPack], a
.loop_packs
	ld hl, wRunRewardSpecialPacks
	ld a, [hl]
	or a
	jr z, .random_pack
	dec [hl]
	call RunPickSpecialPack
	ld a, [wRunSpecialPack]
	or a
	jr nz, .boss_pack
	; there are none left, so give a normal one
	ld hl, wRunRewardPacks
	inc [hl]
	call RunSave
.random_pack
	ld a, [wRunRewardPacks]
	or a
	jr z, .staples
	; if the sets were already offered, the game was turned off before choosing
	ld a, [wRunPackOffers]
	or a
	jr nz, .choose_pack
	call RunTryPickSpecialPack
	ld a, [wRunSpecialPack]
	or a
	jr nz, .special_pack
	call RunPickPackOffers
	call RunSave
.choose_pack
	call RunChoosePack
	push af
	xor a
	ld hl, wRunPackOffers
	ld bc, NUM_RUN_PACK_OFFERS
	call FillMemoryWithA
	call RunUsePack
	pop af
	jr .got_pack
.boss_pack
	call RunSave
	jr .open_special_pack
.special_pack
	call RunUsePack
.open_special_pack
	call RunGetSpecialPack
	ld a, [hl] ; RUN_SPECIAL_PACK_BOOSTER
.got_pack
	ld b, a
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ld a, b
	farcall GiveBoosterPack
	xor a
	ld [wRunSpecialPack], a
	ld a, TRUE
	ld [wAnotherBoosterPack], a
	jr .loop_packs

.staples
; after the packs that are sure, flip coins for more
	ld a, [wRunRewardCoins]
	or a
	jr z, .trainers
	call RunFlipCoins
	jr .packs
.trainers
	ld a, [wRunRewardTrainers]
	or a
	jr z, .choice
	dec a
	ld [wRunRewardTrainers], a
	ld hl, wRunRewardOffers
	call RunPickStaple
	jr c, .extra_pack
	call RunUpdateRareChance
	push af
	call RunSave
	pop af
	call RunGiveStaple
	jr .staples

.extra_pack
; there's no use for more staples, so give a booster pack instead
	ld hl, wRunRewardPacks
	inc [hl]
	call RunSave
	jp .loop_packs

.choice
	ld a, [wRunRewardOffers]
	or a
	jp z, RunGiveAugment
	call RunChooseStaple
	call RunUpdateRareChance
	push af
	xor a
	ld hl, wRunRewardOffers
	ld bc, NUM_RUN_OFFERS
	call FillMemoryWithA
	call RunSave
	pop af
	call RunGiveStaple
	jp RunGiveAugment

; adds a staple Trainer to the collection and shows it
; input:
;	a = position in RunStaples, plus 1
RunGiveStaple:
	call RunGetStaple
	push de
	call AddCardToCollection
	call RunClearScreen
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	pop de
	farcall _ShowPromotionalCardScreen
	ret

; the Trainers that are in most decks. all of them are rare in booster packs during a run.
; the ones that draw or search for cards, and Rare Candy, are the rare staples
RunStaples:
	dw SWITCH
	dw POTION
	dw STRENGTH_CHARM
	dw POKEMON_REVERSAL
	dw ORAN_BERRY
	dw ENERGY_REMOVAL_2
	dw ENERGY_RESTORE
DEF NUM_RUN_COMMON_STAPLES EQU (@ - RunStaples) / 2
	dw PROFESSOR_BIRCH
	dw TV_REPORTER
	dw STEVENS_ADVICE
	dw RARE_CANDY
	dw ENERGY_SEARCH
	dw POKE_BALL
	dw ELMS_TRAINING_METHOD
	dw COPYCAT
DEF NUM_RUN_STAPLES EQU (@ - RunStaples) / 2

; adds b to the chance of a rare staple, up to 100
RunRaiseRareChance:
	ld a, [wRunRareChance]
	add b
	cp 100
	jr c, .got_chance
	ld a, 100
.got_chance
	ld [wRunRareChance], a
	ret

; updates the chance of a rare staple after getting staple a (position in RunStaples, plus 1).
; doesn't change a
RunUpdateRareChance:
	push af
	cp NUM_RUN_COMMON_STAPLES + 1
	jr nc, .rare
	ld b, RUN_RARE_CHANCE_COMMON
	call RunRaiseRareChance
	pop af
	ret
.rare
	ld a, RUN_RARE_CHANCE_BASE
	ld [wRunRareChance], a
	pop af
	ret

; input:
;	a = position in RunStaples, plus 1
; output:
;	de = card ID
RunGetStaple:
	push hl
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, RunStaples
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	pop hl
	ret

; input:
;	de = card ID
;	b = its rarity
; output:
;	b = its rarity in booster packs during a run
RunGetCardRarity::
	push hl
	push bc
	ld hl, RunStaples
	ld c, NUM_RUN_STAPLES
.loop_staples
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next_staple
	cp d
	jr z, .staple
.next_staple
	dec c
	jr nz, .loop_staples
	pop bc
	pop hl
	ret
.staple
	pop bc
	pop hl
	ld b, STAR
	ret

; picks the staples to choose from after a boss, all different
RunPickOffers:
	ld hl, wRunRewardOffers
	ld c, NUM_RUN_OFFERS
	push hl
	xor a
.loop_clear
	ld [hli], a
	dec c
	jr nz, .loop_clear
	pop hl
	ld c, NUM_RUN_OFFERS
.loop_offers
	call RunPickStaple
	jr c, .none_left
	ld [hli], a
	dec c
	jr nz, .loop_offers
	ret
.none_left
	ld a, [wRunRewardOffers]
	or a
	ret nz ; there are fewer than 3, but at least 1
	ld hl, wRunRewardPacks
	inc [hl]
	ret

; picks a random staple Trainer that isn't one of the offers,
; and that the player owns fewer than MAX_NUM_SAME_NAME_CARDS of.
; it's a rare one with a chance of wRunRareChance, or if there are no others left
; output:
;	a = position in RunStaples, plus 1
;	carry set if there is none
RunPickStaple:
	ld a, 100
	call Random
	push hl
	ld hl, wRunRareChance
	cp [hl]
	pop hl
	jr nc, .common_first
	call .PickRare
	ret nc
	jr .PickCommon
.common_first
	call .PickCommon
	ret nc
.PickRare
	ld a, NUM_RUN_COMMON_STAPLES + 1
	ld [wRunFirstStaple], a
	ld a, NUM_RUN_STAPLES
	jr .Pick
.PickCommon
	ld a, 1
	ld [wRunFirstStaple], a
	ld a, NUM_RUN_COMMON_STAPLES
.Pick
	ld [wRunLastStaple], a
	push hl
	push de
	push bc
	; count them
	ld b, 0
	ld c, a
.loop_count
	call .CanPick
	jr nc, .next_count
	inc b
.next_count
	call .PreviousStaple
	jr nc, .loop_count
	ld a, b
	or a
	scf
	jr z, .done
	call Random
	ld b, a
	ld a, [wRunLastStaple]
	ld c, a
.loop_find
	call .CanPick
	jr nc, .next_find
	ld a, b
	or a
	jr z, .found
	dec b
.next_find
	dec c
	jr .loop_find
.found
	ld a, c
	or a
.done
	pop bc
	pop de
	pop hl
	ret

; decrements c. returns carry if it was the first one of the range
.PreviousStaple
	dec c
	ld a, [wRunFirstStaple]
	dec a
	cp c
	ccf
	ret

; returns carry if the staple in position c (plus 1) can be picked
.CanPick
	push bc
	ld hl, wRunRewardOffers
	ld b, NUM_RUN_OFFERS
.loop_offers
	ld a, [hli]
	cp c
	jr z, .no
	dec b
	jr nz, .loop_offers
	ld a, c
	call RunGetStaple
	call GetCardCountInCollectionAndDecks
	cp MAX_NUM_SAME_NAME_CARDS
	pop bc
	ret
.no
	pop bc
	or a
	ret

; asks the player to choose one of the offers
; output:
;	a = position in RunStaples, plus 1
RunChooseStaple:
	xor a
.redraw
	push af
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 9
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunStapleTitleText
	call RunPrint
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	lb de, 1, 14
	ldtx hl, RunChooseStapleText
	call RunPrint
	ld hl, wRunRewardOffers
	lb bc, NUM_RUN_OFFERS, 0 ; most offers, number of offers
.loop_print
	ld a, [hli]
	or a
	jr z, .printed
	push hl
	push bc
	call .LoadCard
	pop bc
	push bc
	ld a, c
	add a
	add 2
	ld e, a
	ld d, 3
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call RunPrint
	pop bc
	pop hl
	inc c
	dec b
	jr nz, .loop_print
.printed
	pop af
	push bc
	ld hl, .MenuParams
	call InitializeMenuParameters
	pop bc
	ld a, c
	ld [wNumMenuItems], a
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	call HandleMenuInput
	jr nc, .wait_input
	ldh a, [hCurMenuItem]
	cp $ff
	ld a, [wCurMenuItem]
	jr z, .redraw ; one has to be chosen
	push af
	call .GetOffer
	call .LoadCard
	call RunOpenCardPage
	call RunClearScreen
	farcall FlashWhiteScreen
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ld_var_var wTxRam2, wLoadedCard1Name
	ldtx hl, RunTakeStapleText
	call YesOrNoMenuWithText_SetCursorToYes
	pop bc ; b = chosen offer
	ld a, b
	jp c, .redraw
.GetOffer
	ld c, a
	ld b, 0
	ld hl, wRunRewardOffers
	add hl, bc
	ld a, [hl]
	ret

.LoadCard
	call RunGetStaple
	jp LoadCardDataToBuffer1_FromCardID

.MenuParams
	db 1, 2 ; cursor x, cursor y
	db 2 ; y displacement between items
	db NUM_RUN_OFFERS ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

; flips coins to add 1 booster pack for each heads
RunFlipCoins:
	xor a
	ld [wLineSeparation], a ; DOUBLE_SPACED
	ld [wDuelType], a ; not a link duel
	ld a, PLAYER_TURN
	ldh [hWhoseTurn], a
	ld a, DUELIST_TYPE_PLAYER
	ld [wPlayerDuelistType], a
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call SetupDuel
	ldtx de, RunFlipCoinsText
	ld a, [wRunRewardCoins]
	call TossCoinATimes
	ld b, a
	ld a, [wRunRewardPacks]
	add b
	ld [wRunRewardPacks], a
	xor a
	ld [wRunRewardCoins], a
	call RunSave

	ld a, b
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunNoPacksText
	ld a, b
	or a
	jr z, .got_text
	ldtx hl, RunOnePackText
	dec a
	jr z, .got_text
	ldtx hl, RunPacksText
.got_text
	push hl
	call RunClearScreen
	farcall FlashWhiteScreen
	pop hl
	jp RunMessage

; crosses off a booster pack before it's opened
RunUsePack:
	ld hl, wRunRewardPacks
	dec [hl]
	jp RunSave

; picks the sets to choose from, all different
RunPickPackOffers:
	ld hl, wRunPackOffers
	ld c, 0
.loop_offers
	ld a, NUM_RUN_PACKS
	call Random
	inc a
	; is it already one of the first c offers?
	push hl
	push bc
	ld hl, wRunPackOffers
	inc c
	jr .next
.loop_check
	cp [hl]
	jr z, .checked
	inc hl
.next
	dec c
	jr nz, .loop_check
	ld b, a
	or a ; nz, since it's at least 1
	ld a, b
.checked
	pop bc
	pop hl
	jr z, .loop_offers
	ld [hli], a
	inc c
	ld a, c
	cp NUM_RUN_PACK_OFFERS
	jr c, .loop_offers
	ret

; asks the player to choose the set of the next booster pack
; output:
;	a = BOOSTER_* constant
RunChoosePack:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 9
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunPackTitleText
	call RunPrint
	ld a, [wRunRewardPacks]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	lb de, 2, 10
	ldtx hl, RunPacksLeftText
	call RunPrint
	ld c, 0
.loop_print
	push bc
	ld a, c
	call .GetOffer
	inc hl
	ld a, c
	add a
	add 2
	ld e, a
	ld d, 3
	call .PrintFromHL
	pop bc
	inc c
	ld a, c
	cp NUM_RUN_PACK_OFFERS
	jr c, .loop_print
	xor a
.restart_menu
	push af
	ld hl, .MenuParams
	call InitializeMenuParameters
	pop af
	call .PrintDescription
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	ld a, [wCurMenuItem]
	push af
	call HandleMenuInput
	pop bc ; b = item before the input
	jr c, .pressed
	ld a, [wCurMenuItem]
	cp b
	call nz, .PrintDescription
	jr .wait_input
.pressed
	ldh a, [hCurMenuItem]
	cp $ff
	ld a, [wCurMenuItem]
	jr z, .restart_menu ; one has to be chosen
	call .GetOffer
	ld a, [hl]
	ret

; prints what is in the set of offer a
.PrintDescription
	push af
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	call .GetOffer
	inc hl
	inc hl
	inc hl
	lb de, 1, 14
.PrintFromHL
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp RunPrint

; returns hl = offer a in RunPacks. doesn't change c
.GetOffer
	push bc
	ld c, a
	ld b, 0
	ld hl, wRunPackOffers
	add hl, bc
	ld a, [hl]
	dec a
	ld c, a
	add a ; *2
	add a ; *4
	add c ; *5
	ld c, a
	ld hl, RunPacks
	add hl, bc
	pop bc
	ret

.MenuParams
	db 1, 2 ; cursor x, cursor y
	db 2 ; y displacement between items
	db NUM_RUN_PACK_OFFERS ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

; there's a small chance that any booster pack is one of RunSpecialPacks
; output:
;	wRunSpecialPack = position in RunSpecialPacks, plus 1, or 0 for a normal booster pack
RunTryPickSpecialPack:
	xor a
	ld [wRunSpecialPack], a
	ld a, 100
	call Random
	cp RUN_SPECIAL_PACK_CHANCE
	ret nc
;	fallthrough

; picks one of RunSpecialPacks that wasn't given yet in this run
; output:
;	wRunSpecialPack = position in RunSpecialPacks, plus 1, or 0 if there are none left
RunPickSpecialPack:
	xor a
	ld [wRunSpecialPack], a
	; count the ones that are left
	lb bc, 0, NUM_RUN_SPECIAL_PACKS
.loop_count
	call .IsGiven
	jr nz, .next_count
	inc b
.next_count
	dec c
	jr nz, .loop_count
	ld a, b
	or a
	ret z
	call Random
	ld b, a
	ld c, NUM_RUN_SPECIAL_PACKS
.loop_find
	call .IsGiven
	jr nz, .next_find
	ld a, b
	or a
	jr z, .found
	dec b
.next_find
	dec c
	jr .loop_find
.found
	ld a, c
	ld [wRunSpecialPack], a
	call .IsGiven ; for hl and e
	ld a, [hl]
	or e
	ld [hl], a
	ret

; input:
;	c = position in RunSpecialPacks, plus 1
; output:
;	hl, e = byte and bit of wRunSpecialPacksGiven
;	nz if it was given
.IsGiven
	push bc
	dec c
	ld hl, wRunSpecialPacksGiven
	ld a, c
	cp 8
	jr c, .got_byte
	inc hl
	sub 8
.got_byte
	ld b, a
	inc b
	ld a, $80
.loop_shift
	rlca
	dec b
	jr nz, .loop_shift
	ld e, a
	pop bc
	and [hl]
	ret

; returns hl = the booster pack being opened in RunSpecialPacks
RunGetSpecialPack:
	ld a, [wRunSpecialPack]
	dec a
	ld hl, RunSpecialPacks
	ld bc, RUN_SPECIAL_PACK_SIZE
.loop
	or a
	ret z
	add hl, bc
	dec a
	jr .loop

; loads the name of the booster pack being opened in wTxRam2
RunGetSpecialPackName::
	push hl
	push bc
	call RunGetSpecialPack
	inc hl
	ld a, [hli]
	ld [wTxRam2 + 0], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	pop bc
	pop hl
	ret

; puts the cards of the booster pack being opened in wBoosterCardsDrawn, which has the cards of a normal one.
; an evolution line replaces all of them. a Basic Pokemon goes first, and replaces 3 of the commons
RunFillSpecialPack::
	push hl
	push de
	push bc
	call RunGetSpecialPack
	inc hl
	inc hl
	inc hl
	push hl
	inc hl
	inc hl
	ld a, [hli]
	or [hl]
	pop hl
	jr nz, .line

; Basic Pokemon: move the rare and the uncommons down over the first commons
	push hl
	ld hl, wBoosterCardsDrawn + 4 * 2 - 1
	ld de, wBoosterCardsDrawn + (4 + 3) * 2 - 1
	ld b, 4 * 2
.loop_move
	ld a, [hld]
	ld [de], a
	dec de
	dec b
	jr nz, .loop_move
	pop hl
	ld de, wBoosterCardsDrawn
	ld b, 3
	call .PutCards
	jr .done

.line
	ld de, wBoosterCardsDrawn
	ld b, 4
	call .PutCards
	ld b, 3
	call .PutCards
	ld b, 3
	call .PutCards
.done
	pop bc
	pop de
	pop hl
	ret

; puts b copies of the card ID at hl in de, and advances both
.PutCards
	ld a, [hli]
	ld c, a
.loop_copies
	ld a, c
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
	dec b
	jr nz, .loop_copies
	inc hl
	ret

INCLUDE "data/roguelike_packs.asm"

; returns hl = set a in RunPacks. doesn't change bc
RunGetPack:
	push bc
	ld c, a
	add a ; *2
	add a ; *4
	add c ; *5
	ld c, a
	ld b, 0
	ld hl, RunPacks
	add hl, bc
	pop bc
	ret

; ---- goals

INCLUDE "data/roguelike_goals.asm"

; returns hl = goal of the current battle in RunGoals
RunGetGoal:
	ld a, [wRunGoal]
;	fallthrough

; returns hl = goal a in RunGoals
RunGetGoalData:
	push bc
	ld c, a
	add a ; *2
	add a ; *4
	add c ; *5
	ld c, a
	ld b, 0
	ld hl, RunGoals
	add hl, bc
	pop bc
	ret

; loads the name of the current goal in wTxRam2
RunLoadGoalText:
	call RunGetGoal
RunLoadGoalText_FromHL:
	inc hl
	ld a, [hli]
	ld [wTxRam2 + 0], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	ret

; picks a random goal for the current battle, different from the last one
RunPickGoal:
	ld a, [wRunBattle]
	cp NUM_RUN_BATTLES - 1
	ld b, RUN_GOAL_NONE ; there are no rewards after the last battle
	jr nc, .got_goal
.pick
	ld a, NUM_RUN_GOALS
	call Random
	inc a
	ld b, a
	ld a, [wRunGoal]
	cp b
	jr z, .pick
	ld a, [wRunBattle]
	or a
	jr nz, .not_first
	ld a, b
	cp NUM_RUN_FIRST_GOALS + 1
	jr nc, .pick
	jr .got_goal
.not_first
	ld c, a
	ld a, b
	cp RUN_GOAL_ONLY_EX
	jr z, .only_ex
	cp RUN_GOAL_DRAW_IT_ALL
	jr nz, .got_goal
	ld a, c
	cp RUN_DRAW_IT_ALL_MAX_BATTLE + 1
	jr nc, .pick
	jr .got_goal
.only_ex
	ld a, c
	cp RUN_ONLY_EX_MIN_BATTLE
	jr c, .pick
.got_goal
	ld a, b
	ld [wRunGoal], a
	xor a ; FALSE
	ld [wRunGoalMet], a
	ret

RunAnnounceMission:
	call RunMissionOutro
	xor a ; RUN_GOAL_NONE
	ld [wRunMission], a
	jp RunSave

RunAnnounceLoss:
	call RunClearScreen
	farcall FlashWhiteScreen
	ld a, [wRunLosses]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunLostBattleText
	call RunMessage
	xor a ; FALSE
	ld [wRunAnnounceLoss], a
	jp RunSave

RunAnnounceGoal:
	call RunClearScreen
	farcall FlashWhiteScreen
	ld a, [wRunRewardGoal]
	call RunGetGoalData
	push hl
	call RunLoadGoalText_FromHL
	pop hl
	ld c, [hl]
	ld a, [wRunRewardSpecialPacks]
	or a
	jr nz, .boss
	bit RUN_GOAL_HARD_F, c
	ldtx hl, RunGoalMetText
	jr z, .got_text
	ldtx hl, RunHardGoalMetText
	jr .got_text
.boss
	bit RUN_GOAL_HARD_F, c
	ldtx hl, RunBossGoalMetText
	jr z, .got_text
	ldtx hl, RunBossHardGoalMetText
.got_text
	call RunMessage
	xor a ; RUN_GOAL_NONE
	ld [wRunRewardGoal], a
	jp RunSave

; returns carry if the current goal is about the deck, and the selected deck meets it
RunCheckDeckGoal:
	call RunGetGoal
	bit RUN_GOAL_DECK_F, [hl]
	jr z, .no
	call RunCountDeck
	ld a, [wRunGoal]
	cp RUN_GOAL_FEW_EVOLUTIONS
	jr z, .few_evolutions
	cp RUN_GOAL_FEW_TRAINERS
	jr z, .few_trainers
	cp RUN_GOAL_ONE_TYPE
	jr z, .one_type
; only ex
	ld a, [wRunDeckNotEx]
	cp 1
	ret
.few_evolutions
	ld a, [wRunDeckEvolutions]
	cp RUN_MAX_EVOLUTIONS + 1
	ret
.few_trainers
	call RunGetMaxTrainers
	ld b, a
	inc b
	ld a, [wRunDeckTrainers]
	cp b
	ret
.one_type
	ld a, [wRunDeckOtherTypes]
	cp 1
	ret
.no
	or a
	ret

; output:
;	a = most Trainer cards that the deck can have for RUN_GOAL_FEW_TRAINERS
RunGetMaxTrainers:
	ld a, [wRunMaxTrainers]
	or a
	ret nz
	ld a, RUN_MAX_TRAINERS ; the run started before this was saved
	ret

; counts what the deck goals need, in the selected deck
RunCountDeck:
	bank1call LoadPlayerDeck
	xor a
	ld [wRunDeckEvolutions], a
	ld [wRunDeckTrainers], a
	ld [wRunDeckNotEx], a
	ld [wRunDeckOtherTypes], a
	dec a ; no type yet
	ld [wRunDeckType], a
	ld hl, wPlayerDeck
	ld b, DECK_SIZE
.loop_cards
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .next_card
	push hl
	push bc
	call .CountCard
	pop bc
	pop hl
.next_card
	dec b
	jr nz, .loop_cards
	ret

.CountCard
	push de
	call LoadCardDataToBuffer1_FromCardID
	pop de
	ld a, [wLoadedCard1Type]
	cp TYPE_TRAINER
	ld hl, wRunDeckTrainers
	jr z, .increment
	cp TYPE_ENERGY
	ret nc
; Pokemon
	ld c, a
	ld hl, wRunDeckType
	ld a, [hl]
	cp $ff
	jr nz, .not_first
	ld [hl], c
.not_first
	ld a, [hl]
	cp c
	ld hl, wRunDeckOtherTypes
	call nz, .increment
	ld a, [wLoadedCard1Stage]
	or a ; BASIC
	ld hl, wRunDeckEvolutions
	call nz, .increment
	bank1call IsPokemonExCardID
	ret c
	ld hl, wRunDeckNotEx
.increment
	inc [hl]
	ret

; after a battle that was won, sets wRunGoalMet if its goal was about the battle and it was met.
; the duel's variables must still be there
RunCheckGoal:
	call RunGetGoal
	bit RUN_GOAL_DECK_F, [hl]
	ret nz ; already checked
	ld a, [wRunGoal]
	cp RUN_GOAL_FULL_BENCH
	jr z, .full_bench
	cp RUN_GOAL_DRAW_IT_ALL
	jr z, .draw_it_all
; the others can't be met in a Sudden Death match, since it starts over
	call RunGetBattle
	ld a, [wDuelInitialPrizes]
	cp [hl]
	ret nz
	ld a, [wRunGoal]
	cp RUN_GOAL_QUICK_WIN
	jr z, .quick_win
	cp RUN_GOAL_NO_KNOCK_OUTS
	ret nz

; no Knock Outs: the opponent still has all their Prize cards
	ld b, [hl]
	ld a, [wOpponentPrizes]
.loop_prizes
	or a
	jr z, .counted
	ld c, a
	dec c
	and c ; clears the lowest bit
	dec b
	jr .loop_prizes
.counted
	ld a, b
	or a
	ret nz
	jr .met

.quick_win
; wDuelTurns counts both players' turns
	ld a, [hl]
	add RUN_QUICK_WIN_TURNS
	add a
	ld b, a
	ld a, [wDuelTurns]
	cp b
	ret nc
	jr .met

.full_bench
	ld a, [wPlayerNumberOfPokemonInPlayArea]
	cp MAX_PLAY_AREA_POKEMON
	ret nz
	jr .met

.draw_it_all
	ld a, [wPlayerNumberOfCardsNotInDeck]
	cp DECK_SIZE
	ret nz
.met
	ld a, TRUE
	ld [wRunGoalMet], a
	ret

; at the end of each turn of a duel: if the goal is to draw the whole deck
; and the player's deck is empty, the player wins
RunCheckEmptyDeck::
	ld a, [wRunActive]
	or a
	ret z
	ld a, [wRunGoal]
	cp RUN_GOAL_DRAW_IT_ALL
	ret nz
	ld a, [wDuelFinished]
	or a
	ret nz
	ld a, [wPlayerNumberOfCardsNotInDeck]
	cp DECK_SIZE
	ret nz
	ldtx hl, RunDeckIsEmptyText
	call DrawWideTextBox_WaitForInput
	ldh a, [hWhoseTurn]
	cp PLAYER_TURN
	ld a, TURN_PLAYER_WON
	jr z, .got_result
	ld a, TURN_PLAYER_LOST ; the opponent
.got_result
	ld [wDuelFinished], a
	ret

; ---- end of the run

RunVictory:
	call RunClearScreen
	farcall FlashWhiteScreen
	call PauseSong
	ld a, MUSIC_MEDAL
	call PlaySong
	; one of wRunLosses may have been taken back
	ld a, [wRunWins]
	ld b, a
	ld a, NUM_RUN_BATTLES
	sub b
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunVictoryText
	call RunMessage
	call WaitForSongToFinish
	call ResumeSong
	call RunShowScore
	ld a, BANK(sRunsWon)
	call BankswitchSRAM
	ld hl, sRunsWon
	inc [hl]
	jr nz, RunEnd
	dec [hl] ; no more than 255
	jr RunEnd

RunOver:
	call RunClearScreen
	farcall FlashWhiteScreen
	ld a, [wRunWins]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunOverText
	call RunMessage
	call RunShowScore
;	fallthrough

; erases the run, and returns carry
RunEnd:
	ld a, BANK(sRunBestBattle)
	call BankswitchSRAM
	ld hl, sRunBestBattle
	ld a, [wRunWins]
	cp [hl]
	jr c, .not_best
	ld [hl], a
.not_best
	call RunCloseSRAM
	xor a ; RUN_STATE_NONE
	ld [wRunState], a
	call RunSave
	scf
	ret
