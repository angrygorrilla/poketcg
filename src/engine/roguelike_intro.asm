; short animations for a run: one when there's a new battle, one with the opponent before the duel,
; and one after the duel with whether its goal was met.
; the A, B and START buttons skip them

; tiles in VRAM. the text uses the ones from $30 to $7f, and the portraits from $a0 to $c3 and $d0 to $f3
DEF INTRO_TILE_LETTERS EQU $80 ; up to $eb, when there are no portraits
DEF INTRO_TILE_VS      EQU $80 ; 6 * 4 tiles
DEF INTRO_TILE_NEW_GOAL EQU $c0 ; the 7 letters of the screen of a new goal, which has more text
DEF INTRO_TILE_STRIPES EQU $fe

; background palettes. 6 and 7 are for the portraits
DEF INTRO_PAL_GREEN  EQU 2
DEF INTRO_PAL_YELLOW EQU 3
DEF INTRO_PAL_BLUE   EQU 4
DEF INTRO_PAL_RED    EQU 5

; order of the letters in RunIntroLettersGfx
	const_def
	const INTRO_LETTER_B
	const INTRO_LETTER_A
	const INTRO_LETTER_T
	const INTRO_LETTER_L
	const INTRO_LETTER_E
	const INTRO_LETTER_O
	const INTRO_LETTER_S
	const INTRO_LETTER_F
	const INTRO_LETTER_I
	const INTRO_LETTER_N
	const INTRO_LETTER_M
	const INTRO_LETTER_H
	const INTRO_LETTER_C
	const INTRO_LETTER_D
	const INTRO_LETTER_V
	const INTRO_LETTER_W
	const INTRO_LETTER_G
	const INTRO_LETTER_0 ; and then the other digits

DEF INTRO_NUMBER EQU $fd ; number of the battle
DEF INTRO_SPACE  EQU $fe ; half of a letter
DEF INTRO_END    EQU $ff

; row of pixels where the screen is split in two halves that scroll separately
DEF INTRO_SPLIT_Y EQU 72

; ---- new battle

; the first time that the run's menu is opened for each battle: shows the number of the battle,
; and moves along the ladder
RunNewBattleIntro:
	ld a, [wRunBattle]
	inc a
	ld hl, wRunShownBattle
	cp [hl]
	ret z
	ld [hl], a
	call .Animate
	call RunIntroStopScrolling
	ld a, [wRunGoal]
	or a ; RUN_GOAL_NONE
	ret z
	jp RunNewGoalScreen

.Animate
	call RunIntroInit
	call RunIntroLoadLetters
	call RunIntroGetPalette
	lb de, 0, 3
	lb bc, 32, 6
	call RunIntroFillPalette
	ld e, 3
	call RunIntroDrawStripes
	ld e, 8
	call RunIntroDrawStripes

; the ladder, without the result of the last battle
	lb de, 3, 11
	ldtx hl, RunLadderText
	call RunPrint
	ld a, [wRunBattle]
	or a
	jr z, .drawn_ladder
	dec a
	ld b, a ; battles to draw
	ld c, 0
.loop_marks
	ld a, c
	cp b
	jr z, .drawn_ladder
	call .DrawMark
	inc c
	jr .loop_marks
.drawn_ladder
	ld a, [wRunBattle]
	or a
	jr z, .got_cursor
	dec a
.got_cursor
	ld c, a
	call .DrawCursor
	farcall FlashWhiteScreen

; the letters appear one by one
	ld a, SFX_INTRO_ORB_SWOOP
	call PlaySFX
	call .GetBanner
	ld e, 5
.loop_letters
	ld a, [hli]
	cp INTRO_END
	jr z, .all_letters
	cp INTRO_SPACE
	jr z, .space
	cp INTRO_NUMBER
	jr z, .number
	call RunIntroDrawLetter
	ret c
	jr .loop_letters
.space
	inc d
	jr .loop_letters
.number
	ld a, [wRunBattle]
	inc a
	cp 10
	jr c, .last_digit
	sub 10
	push af
	ld a, INTRO_LETTER_0 + 1
	call RunIntroDrawLetter
	pop bc
	ret c
	ld a, b
.last_digit
	add INTRO_LETTER_0
	call RunIntroDrawLetter
	ret c
	jr .loop_letters
.all_letters

	call RunIntroIsBoss
	jr z, .no_shake
	ld a, SFX_BIG_HIT
	call PlaySFX
	farcall FlashWhiteScreen
	call RunIntroShake
	ret c
.no_shake
	ld a, 12
	call RunIntroWait
	ret c

; the result of the last battle
	ld a, [wRunBattle]
	or a
	jr z, .hold
	dec a
	ld c, a
	call .DrawMark
	ld a, SFX_PLACE_PRIZE
	jr z, .got_sfx
	ld a, SFX_DENIED
.got_sfx
	call PlaySFX
	ld a, 18
	call RunIntroWait
	ret c

; move the cursor, which goes over a space after each boss
	call RunGetLadderCoords
	ld d, b
	ld a, [wRunBattle]
	ld c, a
	call RunGetLadderCoords ; b = x of the new battle
.loop_move
	ld e, 13
	ld a, SYM_SPACE
	call .WriteTile
	inc d
	ld a, SYM_CURSOR_U
	call .WriteTile
	ld a, SFX_CURSOR
	call PlaySFX
	ld a, 7
	call RunIntroWait
	ret c
	ld a, d
	cp b
	jr nz, .loop_move
.hold
	call RunLoadOpponentText
	lb de, 3, 15
	ldtx hl, RunOpponentText
	call RunPrint
	ld a, 50
	jp RunIntroWait

; prints whether battle c was won or lost
; output:
;	z set if it was won
.DrawMark
	push bc
	push de
	call RunGetLostBattleBit
	ld a, [hl]
	and e
	push af
	call RunGetLadderCoords
	pop af
	push af
	ld d, b
	ld e, 12
	ldtx hl, RunWonIconText
	jr z, .got_icon
	ldtx hl, RunLostIconText
.got_icon
	call RunPrint
	pop af
	pop de
	pop bc
	ret

; draws the cursor below battle c
.DrawCursor
	call RunGetLadderCoords
	ld d, b
	ld e, 13
	ld a, SYM_CURSOR_U
;	fallthrough

; writes tile a at d, e
.WriteTile
	push bc
	ld b, d
	ld c, e
	call WriteByteToBGMap0
	pop bc
	ret

; output:
;	hl = letters to show
;	d = column where they start
.GetBanner
	call RunIntroIsBoss
	ld hl, .BattleBanner
	ld d, 2
	ret z
	bit RUN_BATTLE_FINAL_F, a
	ld hl, .BossBanner
	ld d, 6
	ret z
	ld hl, .FinalBossBanner
	ld d, 0
	ret

.BattleBanner
	db INTRO_LETTER_B, INTRO_LETTER_A, INTRO_LETTER_T, INTRO_LETTER_T, INTRO_LETTER_L, INTRO_LETTER_E, INTRO_SPACE, INTRO_NUMBER, INTRO_END
.BossBanner
	db INTRO_LETTER_B, INTRO_LETTER_O, INTRO_LETTER_S, INTRO_LETTER_S, INTRO_END
.FinalBossBanner
	db INTRO_LETTER_F, INTRO_LETTER_I, INTRO_LETTER_N, INTRO_LETTER_A, INTRO_LETTER_L, INTRO_SPACE, INTRO_SPACE
	db INTRO_LETTER_B, INTRO_LETTER_O, INTRO_LETTER_S, INTRO_LETTER_S, INTRO_END

; ---- new goal

; says what the goal of the current battle is and what it's worth, and waits for a button
RunNewGoalScreen:
	call RunIntroInit
	lb de, $30, $bf
	call SetupText
; load only the letters that are needed, after the ones of the text
	ld hl, .Letters
	ld de, v0Tiles1 + (INTRO_TILE_NEW_GOAL - $80) * TILE_SIZE
.loop_load
	ld a, [hli]
	cp INTRO_END
	jr z, .loaded
	cp INTRO_SPACE
	jr z, .loop_load
	push hl
	ld l, a
	ld h, 0
	REPT 6 ; 4 tiles each
		add hl, hl
	ENDR
	ASSERT 1 << 6 == 4 * TILE_SIZE
	ld bc, RunIntroLettersGfx
	add hl, bc
	ld bc, 4 * TILE_SIZE
	call CopyDataHLtoDE
	pop hl
	jr .loop_load
.loaded
	call RunIntroGetPalette
	lb de, 0, 0
	lb bc, 32, 6
	call RunIntroFillPalette
	ld e, 0
	call RunIntroDrawStripes
	ld e, 5
	call RunIntroDrawStripes
	call RunLoadGoalText
	lb de, 1, 7
	ldtx hl, RunIntroNameText
	call RunPrint
	call RunLoadGoalDescription
	lb de, 1, 9
	call RunPrint
	lb de, 1, 12
	call RunPrintGoalReward
	lb de, 1, 17
	call RunPrintDeckGoal
	farcall FlashWhiteScreen

; the letters appear one by one. a button shows the rest of them, and then another one leaves
	ld hl, .Letters
	lb de, 2, 2
	ld b, INTRO_TILE_NEW_GOAL
	ld c, 3 ; frames for each
.loop_letters
	ld a, [hli]
	cp INTRO_END
	jr z, .all_letters
	cp INTRO_SPACE
	jr z, .space
	push hl
	push bc
	ld a, b
	lb bc, 2, 2
	lb hl, 1, 2
	call FillRectangle
	pop bc
	pop hl
	ld a, b
	add 4
	ld b, a
	inc d
	ld a, c
	or a
	jr z, .space
	call RunIntroWait
	jr nc, .space
	ld c, 0
.space
	inc d
	jr .loop_letters
.all_letters
	ld a, SFX_PLACE_PRIZE
	call PlaySFX
.loop_wait
	ld a, SYM_CURSOR_D
	call .BlinkCursor
	jr c, .done
	ld a, SYM_SPACE
	call .BlinkCursor
	jr nc, .loop_wait
.done
	ld a, SFX_CONFIRM
	call PlaySFX
	ret

; shows tile a in the corner for a while. returns carry if a button was pressed
.BlinkCursor
	lb bc, 18, 17
	call WriteByteToBGMap0
	ld a, 16
	jp RunIntroWait

.Letters
	db INTRO_LETTER_N, INTRO_LETTER_E, INTRO_LETTER_W, INTRO_SPACE, INTRO_SPACE
	db INTRO_LETTER_G, INTRO_LETTER_O, INTRO_LETTER_A, INTRO_LETTER_L, INTRO_END

; ---- opponent

; shows both duelists before the duel, in place of Duel_Init.
; wOpponentName, wOpponentPortrait and wMatchStartTheme must be loaded
RunOpponentIntro:
	ld a, [wd291]
	push af
	call .Animate
	call RunIntroStopScrolling
	farcall FadeScreenToWhite
	pop af
	ld [wd291], a
	ret

.Animate
	call RunIntroInit
	ld hl, RunIntroVSGfx
	ld de, v0Tiles1 + (INTRO_TILE_VS - $80) * TILE_SIZE
	ld bc, RunIntroVSGfx.End - RunIntroVSGfx
	call CopyDataHLtoDE
	ld a, INTRO_PAL_RED
	ld e, 0
	call .DrawColoredStripes
	ld a, INTRO_PAL_RED
	ld e, 7
	call .DrawColoredStripes
	ld a, INTRO_PAL_BLUE
	ld e, 10
	call .DrawColoredStripes
	ld a, INTRO_PAL_BLUE
	ld e, 17
	call .DrawColoredStripes
	lb bc, 13, 1
	ld a, [wOpponentPortrait]
	call DrawOpponentPortrait
	lb bc, 1, 11
	call DrawPlayerPortrait
	ld a, [wMatchStartTheme]
	call PlaySong

; the opponent comes from the left and the player from the right
	ld a, [.SlideOffsets]
	call .SetOffset
	ld a, TRUE
	ld [wRunIntroSplit], a
	farcall FlashWhiteScreen
	ld hl, .SlideOffsets
.loop_slide
	ld a, [hl]
	call .SetOffset
	call RunIntroFrame
	ret c
	ld a, [hli]
	or a
	jr nz, .loop_slide

; they stop, and it says VS
	xor a
	ld [wRunIntroSplit], a
	ld a, INTRO_PAL_YELLOW
	lb de, 7, 7
	lb bc, 6, 4
	call RunIntroFillPalette
	ld a, INTRO_TILE_VS
	lb hl, 1, 6
	call FillRectangle
	ld a, SFX_BIG_HIT
	call PlaySFX
	farcall FlashWhiteScreen
	call RunIntroShake
	ret c
	call RunIntroIsBoss
	jr z, .not_boss
	ld a, SFX_LIGHTNING
	call PlaySFX
	farcall FlashWhiteScreen
	call RunIntroShake
	ret c
.not_boss
	call .PrintNames
	ld a, 130
	jp RunIntroWait

.PrintNames
	ld a, [wRunBattle]
	inc a
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	lb de, 1, 1
	ldtx hl, RunBattleNumberText
	call RunPrint
	call RunLoadOpponentText
	lb de, 1, 3
	ldtx hl, RunIntroNameText
	call RunPrint
	ld_var_var wTxRam2, wTxRam2_b
	lb de, 1, 4
	ldtx hl, RunIntroDeckText
	call RunPrint

	ld de, wDefaultText
	push de
	call CopyPlayerName
	lb de, 8, 12
	call InitTextPrinting
	pop hl
	call ProcessText
	ld a, [wRunGoal]
	or a ; RUN_GOAL_NONE
	ret z
	call RunLoadGoalText
	lb de, 8, 14
	ldtx hl, RunIntroGoalText
	jp RunPrint

; input:
;	a = INTRO_PAL_* constant
;	e = row
.DrawColoredStripes
	push de
	ld d, 0
	lb bc, 32, 1
	call RunIntroFillPalette
	pop de
	jp RunIntroDrawStripes

; scrolls the duelists a pixels away from their places
.SetOffset
	ldh [hSCX], a
	cpl
	inc a
	ld [wRunIntroBottomSCX], a
	ret

.SlideOffsets
	db 152, 141, 130, 120, 110, 100, 91, 82, 74, 66, 58, 51, 44, 38, 32, 27, 22, 17, 13, 10, 7, 4, 2, 1, 0

; ---- mission

; after a battle: shows whether its goal was met, from wRunMission
RunMissionOutro:
	call .Animate
	jp RunIntroStopScrolling

.Animate
	call RunIntroInit
	call RunIntroLoadLetters
	ld a, INTRO_PAL_BLUE
	lb de, 0, 1
	lb bc, 32, 4
	call RunIntroFillPalette
	call .GetPalette
	lb de, 0, 6
	lb bc, 32, 5
	call RunIntroFillPalette
	ld a, INTRO_PAL_BLUE ; until the result appears
	lb de, 0, 12
	lb bc, 32, 1
	call RunIntroFillPalette
	ld e, 1
	call RunIntroDrawStripes
	ld e, 12
	call RunIntroDrawStripes
	farcall FlashWhiteScreen

	ld hl, .Mission
	lb de, 3, 3
	call RunIntroDrawWord
	ret c
	ld a, 24
	call RunIntroWait
	ret c
	call .GetPalette
	lb de, 0, 12
	lb bc, 32, 1
	call RunIntroFillPalette
	ld a, [wRunMission]
	bit RUN_MISSION_MET_F, a
	jr z, .not_achieved

; achieved
	ld hl, .Achieved
	lb de, 2, 7
	call RunIntroDrawWord
	ret c
	ld a, SFX_POKEMON_EVOLUTION
	call PlaySFX
	farcall FlashWhiteScreen
	call .LoadGoalText ; hl = data of the goal
	call RunGetGoalPoints
	call RunGetPoints
	ld_var_hl wTxRam3
	lb de, 2, 14
	ldtx hl, RunMissionAchievedText
	call RunPrint
; the word shines
	ld c, 5
.loop_shine
	ld a, INTRO_PAL_YELLOW
	call .ColorAchieved
	ret c
	ld a, INTRO_PAL_GREEN
	call .ColorAchieved
	ret c
	dec c
	jr nz, .loop_shine
	ret

.not_achieved
	ld hl, .Not
	lb de, 7, 6
	call .Stamp
	ret c
	ld hl, .Achieved
	lb de, 2, 9
	call .Stamp
	ret c
	call .LoadGoalText
	lb de, 2, 14
	ldtx hl, RunMissionNotAchievedText
	call RunPrint
	ld a, 75
	jp RunIntroWait

; draws a whole word at once, and shakes the screen. returns carry if a button was pressed
.Stamp
	call RunIntroPutWord
	ld a, SFX_SINGLE_HIT
	call PlaySFX
	jp RunIntroShake

; output:
;	hl = data of the goal
;	wTxRam2 = its name
.LoadGoalText
	ld a, [wRunMission]
	res RUN_MISSION_MET_F, a
	call RunGetGoalData
	push hl
	call RunLoadGoalText_FromHL
	pop hl
	ret

; output:
;	a = INTRO_PAL_* constant for the result
.GetPalette
	ld a, [wRunMission]
	bit RUN_MISSION_MET_F, a
	ld a, INTRO_PAL_RED
	ret z
	ld a, INTRO_PAL_GREEN
	ret

; gives palette a to the word, and waits. returns carry if a button was pressed
.ColorAchieved
	push bc
	lb de, 2, 7
	lb bc, 16, 2
	call RunIntroFillPalette
	pop bc
	ld a, 9
	jp RunIntroWait

.Mission
	db INTRO_LETTER_M, INTRO_LETTER_I, INTRO_LETTER_S, INTRO_LETTER_S, INTRO_LETTER_I, INTRO_LETTER_O, INTRO_LETTER_N, INTRO_END
.Not
	db INTRO_LETTER_N, INTRO_LETTER_O, INTRO_LETTER_T, INTRO_END
.Achieved
	db INTRO_LETTER_A, INTRO_LETTER_C, INTRO_LETTER_H, INTRO_LETTER_I, INTRO_LETTER_E, INTRO_LETTER_V, INTRO_LETTER_E, INTRO_LETTER_D, INTRO_END

; ---- used by several

; the screen must be off
RunIntroLoadLetters:
	ld hl, RunIntroLettersGfx
	ld de, v0Tiles1 + (INTRO_TILE_LETTERS - $80) * TILE_SIZE
	ld bc, RunIntroLettersGfx.End - RunIntroLettersGfx
	jp CopyDataHLtoDE

; draws the letters at hl one by one, from d, e. returns carry if a button was pressed
RunIntroDrawWord:
	ld a, [hli]
	cp INTRO_END
	ret z ; no carry
	call RunIntroDrawLetter
	ret c
	jr RunIntroDrawWord

; draws the letters at hl all at once, from d, e
RunIntroPutWord:
	ld a, [hli]
	cp INTRO_END
	ret z
	call RunIntroPutLetter
	jr RunIntroPutWord

; draws letter a at d, e, moves d after it, and waits a little. returns carry if a button was pressed
RunIntroDrawLetter:
	call RunIntroPutLetter
	ld a, 3
	jp RunIntroWait

RunIntroPutLetter:
	push hl
	add a
	add a ; 4 tiles each
	add INTRO_TILE_LETTERS
	lb bc, 2, 2
	lb hl, 1, 2
	call FillRectangle
	inc d
	inc d
	pop hl
	ret


; the next screen starts without scrolling
RunIntroStopScrolling:
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ld [wRunIntroSplit], a
	ret

; output:
;	a = flags of the current battle
;	z set if it isn't a boss
RunIntroIsBoss:
	push hl
	push bc
	call RunGetBattle
	ld bc, RUN_BATTLE_FLAGS
	add hl, bc
	ld a, [hl]
	bit RUN_BATTLE_BOSS_F, a
	pop bc
	pop hl
	ret

; returns a = INTRO_PAL_* constant for the current battle
RunIntroGetPalette:
	call RunIntroIsBoss
	ld a, INTRO_PAL_BLUE
	ret z
	ld a, INTRO_PAL_RED
	ret

; clears the screen, which is turned off, and loads the stripes and palettes
RunIntroInit:
	call RunClearScreen
	lb de, $30, $7f
	call SetupText
	call RunIntroStopScrolling
	ld hl, RunIntroStripesGfx
	ld de, wRunIntroStripes
	ld bc, TILE_SIZE
	call CopyDataHLtoDE
	ld hl, RunIntroStripesGfx
	ld de, v0Tiles1 + (INTRO_TILE_STRIPES - $80) * TILE_SIZE
	ld bc, TILE_SIZE
	call CopyDataHLtoDE
	ld hl, .Palettes
	ld de, wBackgroundPalettesCGB + INTRO_PAL_GREEN palettes
	ld c, 4
.loop_palettes
	; the first color is the one of the background
	ld a, [wBackgroundPalettesCGB + 0]
	ld [de], a
	inc de
	ld a, [wBackgroundPalettesCGB + 1]
	ld [de], a
	inc de
	ld b, 3 * COLOR_SIZE
.loop_colors
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop_colors
	dec c
	jr nz, .loop_palettes
	ret

.Palettes
	rgb 20, 30, 15
	rgb  3, 19,  8
	rgb  1,  5,  3

	rgb 31, 29, 16
	rgb 30, 19,  2
	rgb  6,  3,  1

	rgb 17, 23, 31
	rgb  5, 12, 27
	rgb  2,  3,  8

	rgb 31, 18, 15
	rgb 26,  4,  7
	rgb  7,  1,  2

; draws a row of stripes at row e
RunIntroDrawStripes:
	ld d, 0
	lb bc, 32, 1
	ld a, INTRO_TILE_STRIPES
	lb hl, 0, 0
	jp FillRectangle

; gives palette a to the b x c tiles at d, e. preserves bc and de
RunIntroFillPalette:
	push hl
	push de
	push bc
	call BankswitchVRAM1
	lb hl, 0, 0
	call FillRectangle
	call BankswitchVRAM0
	pop bc
	pop de
	pop hl
	ret

; moves the whole screen from side to side for a moment. returns carry if a button was pressed
RunIntroShake:
	ld hl, .Offsets
.loop
	ld a, [hl]
	ldh [hSCX], a
	call RunIntroFrame
	ret c
	call RunIntroFrame
	ret c
	ld a, [hli]
	or a
	jr nz, .loop
	ret
.Offsets
	db 5, -5, 4, -4, 2, -2, 1, 0

; waits a frames. returns carry if a button was pressed. preserves all other registers
RunIntroWait:
	push bc
	ld b, a
.loop
	call RunIntroFrame
	jr c, .done
	dec b
	jr nz, .loop
	or a
.done
	pop bc
	ret

; waits a frame, and moves the stripes. returns carry if a button was pressed. preserves all other registers.
; the timer interrupt, which plays the music, can take about 30 rows. so that the screen never scrolls late,
; it isn't allowed some time before the next frame and before the middle of the screen
RunIntroFrame:
.wait_screen
	ldh a, [rLY]
	cp LY_VBLANK
	jr nc, .wait_screen
.wait_bottom
	ldh a, [rLY]
	cp LY_VBLANK - 40
	jr c, .wait_bottom
	ldh a, [rIE]
	and ~IE_TIMER
	ldh [rIE], a
	call DoFrame

	push hl
	push de
	push bc
; the stripes are on the first row of the screen, so they can only change while nothing is being drawn
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .copied_stripes
	cp LY_VBLANK + 7
	jr nc, .copied_stripes
	ld hl, wRunIntroStripes
	ld de, v0Tiles1 + (INTRO_TILE_STRIPES - $80) * TILE_SIZE
	REPT TILE_SIZE
		ld a, [hli]
		ld [de], a
		inc e
	ENDR
.copied_stripes
	ldh a, [rIE]
	or IE_TIMER
	ldh [rIE], a
	ld a, [wRunIntroSplit]
	or a
	jr z, .scrolled
; scroll the rest of the screen from its middle
.wait_top
	ldh a, [rLY]
	cp INTRO_SPLIT_Y
	jr nc, .wait_top
.wait_before
	ldh a, [rLY]
	cp INTRO_SPLIT_Y - 35
	jr c, .wait_before
	di
.wait_middle
	ldh a, [rLY]
	cp INTRO_SPLIT_Y
	jr c, .wait_middle
	ld a, [wRunIntroBottomSCX]
	ldh [rSCX], a
	ei
.scrolled
	ld hl, wRunIntroStripes
	ld b, TILE_SIZE
.loop_rotate
	rlc [hl]
	inc hl
	dec b
	jr nz, .loop_rotate
	pop bc
	pop de
	pop hl
	ldh a, [hKeysPressed]
	and PAD_A | PAD_B | PAD_START
	ret z
	scf
	ret

RunIntroLettersGfx:
	INCBIN "gfx/duel/roguelike_letters.2bpp"
.End

RunIntroVSGfx:
	INCBIN "gfx/duel/roguelike_vs.2bpp"
.End

RunIntroStripesGfx:
	INCBIN "gfx/duel/roguelike_stripes.2bpp"
