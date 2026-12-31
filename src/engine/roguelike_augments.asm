; augments: permanent improvements to a Pokemon card for the rest of the run. each one applies to every
; copy of the card that the player has, and never to the opponent's.
; they're in wRunAugments as 2 bytes each: the low byte of the card ID, and
; RUN_AUGMENT_* constant * 2 + the high bit of the card ID. the first one that is 0 ends the list

; changes the data of a card that was just loaded, if it's the player's
; input:
;	hl = wLoadedCard1 or wLoadedCard2
RunApplyAugments::
	ld a, [wRunInBattle]
	or a
	jr z, .player ; only the player's cards are shown outside of battles
	; in a duel, cards are always loaded during their owner's turn when their HP or Resistance matters
	ldh a, [hWhoseTurn]
	cp PLAYER_TURN
	ret nz
.player
	ld a, [wRunAugments + 1]
	or a
	ret z ; there are none
	push hl
	ld de, wLoadedCard1ID - wLoadedCard1
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	ld bc, wRunAugments
.loop_augments
	call RunReadAugment
	ret z
	call c, .Apply
	ld a, c
	cp LOW(wRunAugments + NUM_RUN_AUGMENTS * 2)
	jr nz, .loop_augments
	ret

; a = RUN_AUGMENT_* constant
.Apply
	push hl
	push bc
	cp RUN_AUGMENT_SHIELDED
	jr nc, .shielded
; RUN_AUGMENT_TOUGH
	ld bc, wLoadedCard1HP - wLoadedCard1
	add hl, bc
	ld a, [hl]
	add RUN_AUGMENT_HP
	jr c, .done ; HP is a single byte
	cp MAX_HP + 1
	jr nc, .done
	ld [hl], a
	jr .done
.shielded
	sub RUN_AUGMENT_SHIELDED
	call RunGetTypeWR
	ld bc, wLoadedCard1Resistance - wLoadedCard1 ; not CARD_DATA_RESISTANCE, since there are more attacks here
	add hl, bc
	or [hl]
	ld [hl], a
.done
	pop bc
	pop hl
	ret

; input:
;	a = type (FIRE to DARKNESS)
; output:
;	a = its WR_* constant
RunGetTypeWR:
	push bc
	ld b, a
	inc b
	ld a, 1
.loop_shift
	rrca
	dec b
	jr nz, .loop_shift
	pop bc
	ret

; reads the augment at bc
; input:
;	de = card ID
; output:
;	a = RUN_AUGMENT_* constant
;	bc = the next one
;	z set if the list ended
;	carry set if it's for the card
RunReadAugment:
	push hl
	ld a, [bc]
	inc bc
	ld l, a
	ld a, [bc]
	inc bc
	or a
	jr z, .end
	srl a ; carry = high bit of the card ID
	ld h, a
	sbc a
	and 1
	cp d
	jr nz, .other_card
	ld a, l
	cp e
	jr nz, .other_card
	ld a, h
	pop hl
	or a ; nz
	scf
	ret
.other_card
	ld a, h
	or a ; nz and nc
.end
	pop hl
	ret

; returns a = how many augments card de has
RunCountAugments:
	push hl
	push bc
	ld bc, wRunAugments
	ld l, 0
.loop
	call RunReadAugment
	jr z, .done
	jr nc, .next
	inc l
.next
	ld a, c
	cp LOW(wRunAugments + NUM_RUN_AUGMENTS * 2)
	jr nz, .loop
.done
	ld a, l
	pop bc
	pop hl
	ret

; if there's an augment to give, asks the player for its kind and the card to put it on
RunGiveAugment:
	ld a, [wRunRewardAugment]
	or a
	ret z
	; is there room for it?
	ld a, [wRunAugments + NUM_RUN_AUGMENTS * 2 - 1]
	or a
	jp nz, .done
.choose_kind
	call RunChooseAugment
.choose_card
	call RunChooseAugmentCard
	jr c, .choose_kind
	ld de, wLoadedCard1ID
	ld a, [de]
	inc de
	ld c, a
	ld a, [de]
	ld d, a
	ld e, c
	ld_var_de wRunAugmentCard
	call RunCountAugments
	cp MAX_RUN_CARD_AUGMENTS
	jr c, .has_room
	ldtx hl, RunAugmentFullText
	call .CardMessage
	jr .choose_card
.has_room
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_TOUGH
	jr z, .confirm
	call RunChooseAugmentType
	jr c, .choose_card
.confirm
	call RunClearScreen
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	call .LoadCard
	ldtx hl, RunConfirmToughText
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_TOUGH
	jr z, .got_confirm_text
	ldtx hl, RunConfirmShieldedText
.got_confirm_text
	call YesOrNoMenuWithText_SetCursorToYes
	jr c, .choose_kind

; add it to the end of the list
	ld hl, wRunAugments
.loop_find
	inc hl
	ld a, [hli]
	or a
	jr nz, .loop_find
	dec hl
	dec hl
	ld_de_var wRunAugmentCard
	ld [hl], e
	inc hl
	ld a, [wRunAugmentKind]
	add a
	or d
	ld [hl], a
	xor a ; FALSE
	ld [wRunRewardAugment], a
	call RunSave

	ldtx hl, RunAugmentDoneText
	call .CardMessage
	call .LoadCard
	jp RunOpenCardPage

.done
	xor a ; FALSE
	ld [wRunRewardAugment], a
	jp RunSave

; shows message hl with the name of the card
.CardMessage
	push hl
	call RunClearScreen
	call .LoadCard
	farcall FlashWhiteScreen
	pop hl
	jp RunMessage

.LoadCard
	ld_de_var wRunAugmentCard
	call LoadCardDataToBuffer1_FromCardID
	ld_var_var wTxRam2, wLoadedCard1Name
	ret

; asks for the kind of augment
; output:
;	wRunAugmentKind = RUN_AUGMENT_* constant
RunChooseAugment:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunAugmentTitleText
	call RunPrint
	lb de, 2, 6
	ldtx hl, RunAugmentHelpText
	call RunPrint
	lb de, 2, 2
	ldtx hl, RunAugmentKindsText
	ld a, NUM_RUN_AUGMENT_KINDS
	call RunListMenu
	jr c, RunChooseAugment ; one has to be chosen
	inc a
	cp RUN_AUGMENT_TOUGH
	jr z, .got_kind
	ld a, RUN_AUGMENT_SHIELDED
.got_kind
	ld [wRunAugmentKind], a
	ret

; asks for the type of the new Resistance
; output:
;	wRunAugmentKind = RUN_AUGMENT_SHIELDED + the type
;	carry set if B was pressed
RunChooseAugmentType:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunAugmentTypeTitleText
	call RunPrint
	lb de, 2, 2
	ldtx hl, RunAugmentTypesText
	ld a, NUM_RUN_AUGMENT_TYPES
	call RunListMenu
	ret c
	push af
	call RunGiveAugment.LoadCard
	pop af
	push af
	call RunGetTypeWR
	ld hl, wLoadedCard1Resistance
	and [hl]
	jr z, .new_resistance
	pop af
	call RunCoverMenu
	ldtx hl, RunAlreadyResistsText
	call RunMessage
	jr RunChooseAugmentType
.new_resistance
	pop af
	push af
	; for the question
	add a
	ld c, a
	ld b, 0
	ld hl, .TypeNames
	add hl, bc
	ld a, [hli]
	ld [wTxRam2_b + 0], a
	ld a, [hl]
	ld [wTxRam2_b + 1], a
	pop af
	add RUN_AUGMENT_SHIELDED
	ld [wRunAugmentKind], a
	or a
	ret

; in the order of RunAugmentTypesText
.TypeNames
	table_width 2
	tx RunTypeFireText
	tx RunTypeGrassText
	tx RunTypeLightningText
	tx RunTypeWaterText
	tx RunTypeFightingText
	tx RunTypePsychicText
	tx RunTypeMetalText
	tx RunTypeDarknessText
	assert_table_length NUM_RUN_AUGMENT_TYPES

; prints list hl of a items at d, e, one per line, and waits for a choice
; output:
;	a = chosen item
;	carry set if B was pressed
RunListMenu:
	push af
	push de
	call RunPrint
	pop de
	ld hl, wStartMenuParams
	ld a, d
	dec a
	ld [hli], a ; cursor x
	ld a, e
	ld [hli], a ; cursor y
	ld a, 1
	ld [hli], a ; y displacement between items
	pop af
	ld [hli], a ; number of items
	ld a, SYM_CURSOR_R
	ld [hli], a
	ld a, SYM_SPACE
	ld [hli], a
	xor a ; NULL
	ld [hli], a
	ld [hl], a
	ld hl, wStartMenuParams
	call InitializeMenuParameters
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	call HandleMenuInput
	jr nc, .wait_input
	ldh a, [hCurMenuItem]
	cp $ff
	scf
	ret z
	or a
	ret

; asks for a Pokemon in the selected deck
; output:
;	wLoadedCard1 = the card
;	carry set if B was pressed
RunChooseAugmentCard:
	ld a, PLAYER_TURN
	ldh [hWhoseTurn], a
	; the list screen checks where the cards are, like when opening a booster pack
	ld h, a
	ld l, 0
	xor a
.loop_clear
	ld [hli], a
	ld a, l
	cp DECK_SIZE
	ld a, 0
	jr c, .loop_clear
	call .MakeList
	lb de, $38, $9f
	call SetupText
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, RunAugmentChooseCardText
	ldtx de, RunAugmentDeckText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ret c
	call LoadCardDataToBuffer1_FromDeckIndex
	or a
	ret

; puts each different Pokemon of the deck in wDuelTempList once
.MakeList
	bank1call LoadPlayerDeck
	ld hl, wDuelTempList
	ld [hl], $ff
	ld c, 0
.loop_deck
	ld a, c
	call GetCardIDFromDeckIndex
	ld a, d
	or e
	jr z, .next_card
	call GetCardType
	jr c, .next_card
	cp TYPE_ENERGY
	jr nc, .next_card
	; is it already in the list?
	ld hl, wDuelTempList
.loop_list
	ld a, [hl]
	cp $ff
	jr z, .add
	push de
	call GetCardIDFromDeckIndex
	ld b, d
	ld a, e
	pop de
	inc hl
	cp e
	jr nz, .loop_list
	ld a, b
	cp d
	jr nz, .loop_list
	jr .next_card
.add
	ld a, c
	ld [hli], a
	ld [hl], $ff
.next_card
	inc c
	ld a, c
	cp DECK_SIZE
	jr c, .loop_deck
	ret
