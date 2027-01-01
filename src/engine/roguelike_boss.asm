; Shadow Rayquaza ex, the final boss. it's the only Pokemon of its deck, and it has 3 stages, which are 3 cards:
; when one is Knocked Out, the player takes 2 Prize cards and it becomes the next one

	assert HIGH(SHADOW_RAYQUAZA_EX) == HIGH(SHADOW_RAYQUAZA_EX_3)

; returns carry if card de is Shadow Rayquaza ex, with a = its stage (0 to 2). only modifies a
RunIsShadowRayquaza:
	ld a, d
	cp HIGH(SHADOW_RAYQUAZA_EX)
	jr nz, .no
	ld a, e
	sub LOW(SHADOW_RAYQUAZA_EX)
	cp 3
	ret
.no
	or a
	ret

; the turn holder shuffled their deck before the first hand. if it has Shadow Rayquaza ex,
; puts it on top, so that they don't need dozens of mulligans to find it
RunPutBossOnTop::
	ld a, [wRunActive]
	or a
	ret z
	ld a, DUELVARS_DECK_CARDS
	call GetTurnDuelistVariable
	ld b, DECK_SIZE
.loop_cards
	ld a, [hl]
	call GetCardIDFromDeckIndex
	call RunIsShadowRayquaza
	jr c, .found
	inc hl
	dec b
	jr nz, .loop_cards
	ret
.found
	ld c, [hl]
	push hl
	ld a, DUELVARS_DECK_CARDS
	call GetTurnDuelistVariable
	ld [hl], c
	pop hl
	ld [hl], a
	ret

; the turn holder's Active Pokemon was Knocked Out. if it's Shadow Rayquaza ex and it has another stage, starts it:
; it has all its HP again, but loses its Energy, which gives the player some time.
; the Special Conditions were already removed.
; returns carry if it did
RunNextBossStage::
	ld a, [wRunActive]
	or a
	ret z
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ld c, a
	call GetCardIDFromDeckIndex
	call RunIsShadowRayquaza
	ret nc
	cp 2
	ret nc ; this was the last one
	ld a, c
	call GetPointerToCardIDInDeck
	inc [hl] ; the next card
	push bc
	call .DiscardEnergy
	pop bc
	ld a, c
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	ld a, [wLoadedCard1HP]
	ld [hl], a
	ld_var_var wTxRam2, wLoadedCard1Name
	ld a, [wLoadedCard1HP]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	bank1call DrawDuelMainScene
	ldtx hl, ShadowRayquazaReturnsText
	call DrawWideTextBox_WaitForInput
	scf
	ret

; discards all the Energy cards attached to the turn holder's Active Pokemon
.DiscardEnergy
	ld c, DECK_SIZE
.loop_cards
	dec c
	ld a, DUELVARS_CARD_LOCATIONS
	add c
	call GetTurnDuelistVariable
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	ld a, c
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY
	jr c, .next_card
	cp TYPE_TRAINER
	jr nc, .next_card
	ld a, c
	push bc
	call PutCardInDiscardPile
	pop bc
.next_card
	ld a, c
	or a
	jr nz, .loop_cards
	ret

; Shadow Veil: when card de would get a Special Condition, flips a coin if it's Shadow Rayquaza ex.
; returns carry if it was heads, which prevents it. preserves bc
RunShadowVeil::
	call RunIsShadowRayquaza
	ret nc
	call IsToxicGasActive
	ccf
	ret nc
	push bc
	ldtx de, ShadowVeilCheckText
	call TossCoin
	pop bc
	ret

; the picture of wLoadedCard1 was loaded: changes its palette if it's Shadow Rayquaza ex,
; which has the picture of Rayquaza ex
RunShadowCardPalette::
	push hl
	push de
	push bc
	ld_de_var wLoadedCard1ID
	call RunIsShadowRayquaza
	jr nc, .done
	add a
	add a
	add a ; * PAL_SIZE
	ld c, a
	ld b, 0
	ld hl, .Palettes
	add hl, bc
	ld de, wCardPalette
	ld bc, PAL_SIZE
	call CopyDataHLtoDE
.done
	pop bc
	pop de
	pop hl
	ret

.Palettes
	rgb 28, 26, 31
	rgb 18, 12, 25
	rgb  9,  5, 16
	rgb  2,  0,  5

	rgb 30, 25, 30
	rgb 22,  8, 20
	rgb 12,  2, 13
	rgb  3,  0,  4

	rgb 31, 25, 24
	rgb 25,  5,  7
	rgb 12,  0,  4
	rgb  2,  0,  1
