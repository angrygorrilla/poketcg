; the score of a run, and the starting decks that the best score unlocks

; ---- score

; output:
;	a = score of the current run, in units of RUN_SCORE_UNIT
; it depends on the battles that were won, so it only has to keep the points from goals
RunGetScore:
	push bc
	push de
	push hl
	ld a, [wRunGoalScore]
	ld b, a
	ld c, 0
.loop_battles
	ld a, [wRunBattle]
	cp c
	jr z, .done
	call RunGetLostBattleBit
	ld a, [hl]
	and e
	jr nz, .next_battle
	push bc
	ld hl, RunBattles + RUN_BATTLE_FLAGS
	ld b, 0
	REPT RUN_BATTLE_SIZE
		add hl, bc
	ENDR
	pop bc
	ld a, [hl]
	ld d, RUN_SCORE_FINAL_BOSS / RUN_SCORE_UNIT
	bit RUN_BATTLE_FINAL_F, a
	jr nz, .add
	ld d, RUN_SCORE_BOSS / RUN_SCORE_UNIT
	bit RUN_BATTLE_BOSS_F, a
	jr nz, .add
	ld d, RUN_SCORE_WIN / RUN_SCORE_UNIT
.add
	ld a, b
	add d
	ld b, a
.next_battle
	inc c
	jr .loop_battles
.done
	ld a, b
	pop hl
	pop de
	pop bc
	ret

; adds the points of the goal that was met
RunAddGoalScore:
	call RunGetGoal
	call RunGetGoalPoints
	ld hl, wRunGoalScore
	add [hl]
	ld [hl], a
	ret

; input:
;	hl = data of a goal
; output:
;	a = its points, in units of RUN_SCORE_UNIT
RunGetGoalPoints:
	bit RUN_GOAL_HARD_F, [hl]
	ld a, RUN_SCORE_GOAL / RUN_SCORE_UNIT
	ret z
	ld a, RUN_SCORE_HARD_GOAL / RUN_SCORE_UNIT
	ret

; output:
;	hl = points of a score of a units. preserves bc and de
RunGetPoints:
	push bc
	ld l, a
	ld h, 0
	ld c, l
	ld b, h
	REPT 2 ; 50 = (2 * 2 * 3 * 2 + 1) * 2
		add hl, hl
	ENDR
	ASSERT RUN_SCORE_UNIT == 50
	push hl
	add hl, hl
	pop bc
	add hl, bc ; * 12
	add hl, hl ; * 24
	ld c, a
	ld b, 0
	add hl, bc ; * 25
	add hl, hl ; * 50
	pop bc
	ret

; loads the best score to wRunBestScore, and returns it in a
RunLoadBestScore:
	ld a, BANK(sRunBestScore)
	call BankswitchSRAM
	ld a, [sRunBestScore]
	ld [wRunBestScore], a
	push af
	call RunCloseSRAM
	pop af
	ret

; shows the score of a run that ended, keeps it if it's the best, and announces the decks that it unlocks
RunShowScore:
	call RunLoadBestScore
	call RunClearScreen
	farcall FlashWhiteScreen
	call RunGetScore
	push af
	call RunGetPoints
	ld_var_hl wTxRam3
	pop af
	ld hl, wRunBestScore
	cp [hl]
	jr z, .not_best
	jr c, .not_best
	ld b, a
	ld a, BANK(sRunBestScore)
	call BankswitchSRAM
	ld a, b
	ld [sRunBestScore], a
	call RunCloseSRAM
	push bc
	ldtx hl, RunNewBestScoreText
	call RunMessage
	pop bc
; each deck that needs more than the old best score, and no more than the new one
	ld c, 0
.loop_decks
	ld a, c
	call RunGetStarter
	ld a, [wRunBestScore]
	cp [hl]
	jr nc, .next_deck
	ld a, b
	cp [hl]
	jr c, .next_deck
	push bc
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld_var_hl wTxRam2
	call RunClearScreen
	farcall FlashWhiteScreen
	call PauseSong
	ld a, MUSIC_MEDAL
	call PlaySong
	ldtx hl, RunDeckUnlockedText
	call RunMessage
	call WaitForSongToFinish
	call ResumeSong
	pop bc
.next_deck
	inc c
	ld a, c
	cp NUM_RUN_STARTERS
	jr c, .loop_decks
	ret
.not_best
	ld a, [wRunBestScore]
	call RunGetPoints
	ld_var_hl wTxRam3_b
	ldtx hl, RunScoreText
	jp RunMessage

; ---- choosing a deck

; output:
;	hl = entry of deck a in RunStarters. preserves bc and de
RunGetStarter:
	push bc
	ld c, a
	ld b, 0
	ld hl, RunStarters
	REPT RUN_STARTER_SIZE
		add hl, bc
	ENDR
	pop bc
	ret

; asks for the deck to start a run with
; output:
;	a = position in RunStarters
;	carry set if B was pressed
RunChooseStarter:
	call RunLoadBestScore
.redraw
	ldtx hl, RunStartersTitleText
	call RunDrawListBox
	lb de, 1, 2
	ld a, NUM_RUN_STARTERS
	ld hl, .PrintListAndDescription
	call RunListMenu
	ret c
	ld c, a
	call RunGetStarter
	ld a, [wRunBestScore]
	cp [hl]
	ld a, c
	ret nc
	call PlaySFX_InvalidChoice
	jr .redraw

; prints the list, and describes deck a or how to unlock it.
; the list is printed each time so that its characters are the last ones to be replaced in VRAM,
; since there isn't room for the ones of all the descriptions
.PrintListAndDescription
	push af
	lb de, 1, 0
	ldtx hl, RunStartersTitleText
	call RunPrint
	ld c, 0
.loop_print
	push bc
	ld a, c
	add 2
	ld e, a
	ld a, c
	call RunGetStarter
	push de
	push hl
	inc hl
	ld d, 2
	call RunPrintFromHL
	pop hl
	pop de
	ld a, [wRunBestScore]
	cp [hl]
	jr nc, .unlocked
	ld d, 14
	ldtx hl, RunLockedText
	call RunPrint
.unlocked
	pop bc
	inc c
	ld a, c
	cp NUM_RUN_STARTERS
	jr c, .loop_print
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	call RunGetStarter
	lb de, 1, 14
	ld a, [wRunBestScore]
	cp [hl]
	jr c, .locked
	inc hl
	inc hl
	inc hl
	jr RunPrintFromHL

.locked
	push de
	ld a, [hl]
	call RunGetPoints
	ld_var_hl wTxRam3
	ld a, [wRunBestScore]
	call RunGetPoints
	ld_var_hl wTxRam3_b
	pop de
	ldtx hl, RunLockedDescription
	jp RunPrint

; prints the text whose ID is at hl
RunPrintFromHL:
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp RunPrint

; ---- giving the cards

; fills the first deck and the collection, which are empty, with deck a of RunStarters
RunAddStarter:
	ld c, a
	call RunGetStarter
	inc hl
	push hl ; name
	REPT 4
		inc hl
	ENDR
	ld a, [hli]
	ld b, a
	or [hl]
	jr nz, .not_story_deck
	pop hl
	ld a, c
	farcall _AddStarterDeck
	ret

.not_story_deck
; wPlayerDeck = the 60 cards of the deck, and then the extra ones
	ld a, [hli]
	ld c, b
	ld b, a ; bc = function
	ld a, [hli]
	ld e, a
	ld d, [hl] ; its argument
	ld a, LOW(wPlayerDeck)
	ld [wRunDeckDest + 0], a
	ld a, HIGH(wPlayerDeck)
	ld [wRunDeckDest + 1], a
	xor a
	ld [wRunDeckCount], a
	call .CallBC

	pop hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wDefaultText
	call CopyText
	call EnableSRAM
	ld hl, wDefaultText
	ld de, sDeck1
.loop_name
	ld a, [hli]
	ld [de], a
	inc de
	or a
	jr nz, .loop_name
	ld hl, wPlayerDeck
	ld de, sDeck1 + DECK_NAME_SIZE
	farcall PackDeck

; the collection doesn't count the cards that are in a deck
	ld hl, wPlayerDeck
	ld c, 0
.loop_cards
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld hl, sCardCollection
	add hl, de
	res CARD_NOT_OWNED_F, [hl]
	ld a, c
	cp DECK_SIZE
	jr c, .in_deck
	inc [hl]
.in_deck
	pop hl
	inc c
	ld a, c
	cp DECK_SIZE + NUM_RUN_EXTRA_CARDS
	jr c, .loop_cards
	jp DisableSRAM

.CallBC
	push bc
	ret

; adds a list of cards at de to wPlayerDeck
RunAddDeckList:
	ld a, [de]
	inc de
	or a
	ret z
	ld c, a
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	ld a, c
	call RunAddCopies
	jr RunAddDeckList

; adds a copies of card hl to wPlayerDeck. preserves de
RunAddCopies:
	push de
	ld d, h
	ld e, l
	ld b, a
	ld hl, wRunDeckCount
	add [hl]
	ld [hl], a
	ld hl, wRunDeckDest
	ld a, [hli]
	ld h, [hl]
	ld l, a
.loop_copies
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	dec b
	jr nz, .loop_copies
	ld a, l
	ld [wRunDeckDest + 0], a
	ld a, h
	ld [wRunDeckDest + 1], a
	pop de
	ret

; a random deck: lines of two types and Colorless, always the same Trainers, and Energy of both types.
; its extra cards are lines of two other types
RunAddWildDeck:
; shuffle the types
	ld hl, wRunWildTypes
	xor a
.loop_types
	ld [hli], a
	inc a
	cp NUM_RUN_WILD_TYPES
	jr c, .loop_types
	ld [hl], a ; Colorless is always the last one
	ld c, 0
.loop_shuffle
	ld a, NUM_RUN_WILD_TYPES
	sub c
	call Random
	add c
	ld e, a
	ld d, 0
	ld hl, wRunWildTypes
	push hl
	add hl, de
	pop de
	push hl ; entry to swap with
	ld l, c
	ld h, 0
	add hl, de
	pop de
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	inc c
	ld a, c
	cp 4 ; types that are used
	jr c, .loop_shuffle

	ld hl, wRunWildUsed
	ld bc, NUM_RUN_WILD_LINES
	xor a
	call FillMemoryWithA

	ld hl, RunWildDeckOrder
	ld c, RUN_WILD_MIN_POKEMON
	call .AddLines
	ld de, RunWildTrainers
	call RunAddDeckList
	ld c, 0
.loop_energy
	ld a, c
	call .GetType
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, 1
	push bc
	call RunAddCopies
	pop bc
	ld a, c
	xor 1
	ld c, a
	ld a, [wRunDeckCount]
	cp DECK_SIZE
	jr c, .loop_energy

	ld hl, RunWildExtraOrder
	ld c, DECK_SIZE + RUN_WILD_MIN_EXTRA_POKEMON
	call .AddLines
	ld de, RunWildExtraTrainers
.loop_extra_trainers
	ld a, [wRunDeckCount]
	cp DECK_SIZE + NUM_RUN_EXTRA_CARDS
	ret nc
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	ld a, 1
	call RunAddCopies
	jr .loop_extra_trainers

; adds lines of the types listed at hl, until wPlayerDeck has c cards or more
.AddLines
	ld a, [hli]
	push hl
	push bc
	call .AddLine
	pop bc
	pop hl
	ld a, [wRunDeckCount]
	cp c
	jr c, .AddLines
	ret

; hl = data in RunWildTypes of the type at position a in wRunWildTypes. preserves bc
.GetType
	push bc
	ld c, a
	ld b, 0
	ld hl, wRunWildTypes
	add hl, bc
	ld c, [hl]
	ld hl, RunWildTypes
	REPT RUN_WILD_TYPE_SIZE
		add hl, bc
	ENDR
	pop bc
	ret

; adds 3 of the Basic, 2 of the Stage 1 and 1 of the Stage 2
.AddLine
	call .GetType
	inc hl
	inc hl
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a ; de = first line of this type
	ld b, [hl]
.pick
	ld a, b
	call Random
	push bc
	push de
	ld l, e
	ld h, d
	ld c, a
	ld b, 0
	REPT RUN_WILD_LINE_SIZE
		add hl, bc
	ENDR
	call .CheckIfUsed
	pop de
	pop bc
	jr c, .pick
	ld b, 3
.loop_stages
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z
	push hl
	push bc
	ld h, d
	ld l, e
	ld a, b
	call RunAddCopies
	pop bc
	pop hl
	dec b
	jr nz, .loop_stages
	ret

; returns carry if the line at hl was already picked, or marks it
.CheckIfUsed
	push hl
	ld de, -RunWildLines
	add hl, de
	ld a, l
	ld b, h
	; divide the offset by RUN_WILD_LINE_SIZE
	ld hl, wRunWildUsed - 1
.loop_divide
	inc hl
	sub RUN_WILD_LINE_SIZE
	jr nc, .loop_divide
	dec b
	bit 7, b
	jr z, .loop_divide
	ld a, [hl]
	ld [hl], TRUE
	pop hl
	cp TRUE
	ccf
	ret

INCLUDE "data/roguelike_decks.asm"
