; more effect functions, for when the main bank is full.
; list them in effect_commands.asm with far_effect instead of dbw.
; functions in the main effect functions bank can't be called from here.

; return carry if every Pokemon in the turn holder's play area has a Pokemon Tool
Tool_PlayAreaCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld d, a
	ld e, PLAY_AREA_ARENA
.loop
	bank1call GetAttachedTool
	jr nc, .can_attach
	inc e
	dec d
	jr nz, .loop
	ldtx hl, AllPokemonHaveToolText
	scf
	ret
.can_attach
	or a
	ret

; choose a Pokemon without a Pokemon Tool. return carry if the player cancels
Tool_PlayerSelection:
	ldtx hl, ChoosePokemonToAttachToolToText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ld e, a
	bank1call GetAttachedTool
	ret nc
	ldtx hl, AlreadyHasToolText
	call DrawWideTextBox_WaitForInput
	jr .select

Tool_AttachEffect:
	ldh a, [hTemp_ffa0]
	ld e, a
	ldh a, [hTempCardIndex_ff9f]
	call PutHandCardInPlayArea
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	ret nz
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ff9d], a
	bank1call SetupPlayAreaScreen
	bank1call PrintPlayAreaCardList_EnableLCD
	bank1call InitAndPrintPlayAreaCardInformationAndLocation_WithTextBox
	ret
