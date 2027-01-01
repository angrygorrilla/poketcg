; augments: permanent improvements to a Pokemon card for the rest of the run. each one applies to every
; copy of the card that the player has, and never to the opponent's. bosses have their own (see RunMakeBossAugments).
; they're in wRunAugments as entries of 2 bytes: the low byte of a card ID, and
; RUN_AUGMENT_* constant * 2 + the high bit of the card ID. the first entry that is 0 ends the list.
; RUN_AUGMENT_BORROWED is followed by another entry, for the card that the attack is from,
; with RUN_AUGMENT_DONOR + the slot of the attack

; changes the data of a card that was just loaded, if its owner has an augment for it.
; the opponent only has some in boss battles, in wRunBossAugments
; input:
;	hl = wLoadedCard1 or wLoadedCard2
RunApplyAugments::
	ld a, [wRunShowPrintedCards]
	or a
	ret nz
	ld a, [wRunInBattle]
	or a
	ld a, PLAYER_TURN
	jr z, .got_owner ; only the player's cards are shown outside of battles
	; in a duel, cards are always loaded during their owner's turn when it matters
	ldh a, [hWhoseTurn]
.got_owner
	call RunGetAugmentList
	ret z ; there are none
	push bc
	push hl
	ld de, wLoadedCard1ID - wLoadedCard1
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	pop bc
.loop_augments
	call RunReadAugment
	ret z
	call c, .Apply
	jr .loop_augments

; a = RUN_AUGMENT_* constant
.Apply
	cp RUN_AUGMENT_POWERED
	jr nc, .powered
	cp RUN_AUGMENT_DONOR
	ret nc ; this card gave an attack to another one
	push hl
	push de
	push bc
	cp RUN_AUGMENT_SHIELDED
	jr nc, .shielded
	cp RUN_AUGMENT_BORROWED
	jr z, .borrowed
	cp RUN_AUGMENT_NIMBLE
	jr z, .nimble
	cp RUN_AUGMENT_TOUGH
	jr nz, .done ; only matters when it attacks
	ld bc, wLoadedCard1HP - wLoadedCard1
	add hl, bc
	ld a, [hl]
	add RUN_AUGMENT_HP
	jr c, .done ; HP is a single byte
	cp MAX_HP + 1
	jr nc, .done
	ld [hl], a
	jr .done
.nimble
	ld bc, wLoadedCard1RetreatCost - wLoadedCard1
	add hl, bc
	ld a, [hl]
	or a
	jr z, .done
	dec [hl]
	jr .done
.shielded
	sub RUN_AUGMENT_SHIELDED
	call RunGetTypeWR
	ld bc, wLoadedCard1Resistance - wLoadedCard1 ; not CARD_DATA_RESISTANCE, since there are more attacks here
	add hl, bc
	or [hl]
	ld [hl], a
	jr .done
.borrowed
	push bc
	call RunFindEmptyAttackSlot
	pop bc
	jr c, .done
	; hl = the empty slot
	ld a, [bc]
	ld e, a
	inc bc
	ld a, [bc]
	srl a ; carry = high bit of the card ID
	ld c, a
	ld a, 0
	adc a
	ld d, a
	ld a, c
	sub RUN_AUGMENT_DONOR
	call RunCopyPrintedAttack
.done
	pop bc
	pop de
	pop hl
	ret

; shows more damage. RunLoadAttackBonus takes this away again when the attack is used
.powered
	push hl
	push bc
	sub RUN_AUGMENT_POWERED
	ld bc, wLoadedCard1Atk1 - wLoadedCard1
	add hl, bc
	call GetAttackSlotFromHL
	push hl
	ld bc, wLoadedCard1Atk1Category - wLoadedCard1Atk1
	add hl, bc
	ld a, [hl]
	pop hl
	call RunIsDamageMultiplied
	jr z, .powered_done
	ld bc, wLoadedCard1Atk1Damage - wLoadedCard1Atk1
	add hl, bc
	ld a, [hl]
	add RUN_AUGMENT_DAMAGE
	ld [hl], a
.powered_done
	pop bc
	pop hl
	ret

; returns z if an attack of category a does its damage times something.
; what's shown for those doesn't change, since RUN_AUGMENT_DAMAGE is only added once
RunIsDamageMultiplied:
	and DAMAGE_X
	cp DAMAGE_X
	ret

; input:
;	hl = wLoadedCard1 or wLoadedCard2
; output:
;	hl = its first empty attack slot
;	carry set if there's none
RunFindEmptyAttackSlot:
	ld bc, wLoadedCard1Atk1Name - wLoadedCard1
	add hl, bc
	ld b, NUM_ATTACK_SLOTS
.loop_slots
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .found
	ld a, l
	add ATTACK_DATA_LENGTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .loop_slots
	scf
	ret
.found
	ld bc, wLoadedCard1Atk1 - wLoadedCard1Atk1Name
	add hl, bc
	or a
	ret

; copies an attack from the ROM data of a card
; input:
;	de = card ID
;	a = slot of the attack
;	hl = where to copy it to
RunCopyPrintedAttack:
	push hl
	ld b, a
	call GetCardPointer
	pop de
	ret c
	ld c, a ; bank
	ld a, b
	sub NUM_ATTACK_SLOTS - NUM_EXTRA_ATTACK_SLOTS
	jr nc, .extra_slot
	ld a, b
	ld b, 0
	push bc
	ld bc, CARD_DATA_ATTACK1
	add hl, bc
	or a
	jr z, .got_slot
	ld bc, ATTACK_DATA_LENGTH
	add hl, bc
.got_slot
	pop bc
	ld a, c
	ld bc, ATTACK_DATA_LENGTH
	jp CopyFarDataToDE

; the attack is in ExtraAttackPointers
.extra_slot
	push de
	push af
	ld a, c
	ld bc, CARD_DATA_EXTRA_ATTACKS
	add hl, bc
	ld de, wRunAttackPointer
	ld bc, 1
	call CopyFarDataToDE
	ld a, [wRunAttackPointer]
	ld l, a
	ld h, 0
	add hl, hl
	ld bc, ExtraAttackPointers
	add hl, bc
	ld de, wRunAttackPointer
	ld bc, 2
	ld a, BANK(ExtraAttackPointers)
	call CopyFarDataToDE
	ld hl, wRunAttackPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	or a
	ld bc, ATTACK_DATA_LENGTH
	jr z, .got_extra_slot
	add hl, bc
.got_extra_slot
	pop de
	ld a, BANK(ExtraAttackPointers)
	jp CopyFarDataToDE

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

; input:
;	a = PLAYER_TURN or OPPONENT_TURN
; output:
;	bc = their list of augments
;	z set if it's empty
RunGetAugmentList:
	cp PLAYER_TURN
	ld bc, wRunAugments
	ld a, [wRunAugments + 1]
	jr z, .got_list
	ld bc, wRunBossAugments
	ld a, [wRunBossAugments + 1]
.got_list
	or a
	ret

; reads the entry of a list of augments at bc
; input:
;	de = card ID
; output:
;	a = RUN_AUGMENT_* constant
;	bc = the next one
;	z set if the list ended
;	carry set if it's for the card
RunReadAugment:
	; wRunAugments may be full, without a 0 at the end
	ld a, c
	cp LOW(wRunAugments + NUM_RUN_AUGMENTS * 2)
	jr nz, .not_full
	ld a, b
	cp HIGH(wRunAugments + NUM_RUN_AUGMENTS * 2)
	ret z ; nc
.not_full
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

; input:
;	a = RUN_AUGMENT_* constant
;	de = card ID of the player
; output:
;	carry set if the card has that augment
;	l = how many augments it has
RunCheckAugment:
	ld bc, wRunAugments
;	fallthrough

; same, for the list of augments at bc
RunCheckAugmentInList:
	ld h, a
	ld l, 0
	xor a
	push af ; a = 1 once it's found
.loop
	call RunReadAugment
	jr z, .done
	jr nc, .next
	cp RUN_AUGMENT_POWERED
	jr nc, .count
	cp RUN_AUGMENT_DONOR
	jr nc, .next
.count
	inc l
	cp h
	jr nz, .next
	pop af
	ld a, 1
	push af
.next
	jr .loop
.done
	pop af
	cp 1
	ccf ; carry if a >= 1
	ret

; input:
;	a = RUN_AUGMENT_* constant
;	b = PLAYER_TURN or OPPONENT_TURN
; output:
;	carry set if their Active Pokemon has it
; preserves everything else
RunDoesActiveHaveAugment:
	push hl
	push de
	push bc
	ld e, a
	ldh a, [hWhoseTurn]
	ld d, a
	push de
	ld a, b
	ldh [hWhoseTurn], a
	push bc
	call RunGetAugmentList
	ld l, c
	ld h, b
	pop bc
	jr z, .done ; nc
	push hl
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	pop bc
	cp $ff
	jr z, .done ; nc
	ld l, e
	call GetCardIDFromDeckIndex
	ld a, l
	call RunCheckAugmentInList
.done
	pop de
	ld a, d
	ldh [hWhoseTurn], a ; doesn't change the carry
	pop bc
	pop de
	pop hl
	ret

; returns carry if the turn holder is being attacked by a Pokemon with RUN_AUGMENT_PIERCING.
; preserves everything else
RunIsResistancePierced::
	ld a, [wRunActive]
	or a
	ret z
	push bc
	ldh a, [hWhoseTurn]
	xor PLAYER_TURN ^ OPPONENT_TURN
	ld b, a
	ld a, RUN_AUGMENT_PIERCING
	call RunDoesActiveHaveAugment
	pop bc
	ret

; called when attack [wSelectedAttack] of card [wTempCardID_ccc2] was just copied to wLoadedAttack.
; wRunAttackBonus = its extra damage. it isn't part of wLoadedAttackDamage,
; because some attacks set their own damage. see RunAttackAugments
RunLoadAttackBonus::
	xor a
	ld [wRunAttackBonus], a
	ld a, [wSelectedAttack]
	cp NUM_ATTACK_SLOTS
	ret nc
	push hl
	push de
	push bc
	add RUN_AUGMENT_POWERED
	ld l, a
	ld a, [wRunActive]
	or a
	jr z, .done
	ldh a, [hWhoseTurn]
	call RunGetAugmentList
	jr z, .done
	ld_de_var wTempCardID_ccc2
	ld h, 0
.loop
	call RunReadAugment
	jr z, .got_bonus
	jr nc, .loop
	cp l
	jr nz, .loop
	ld a, h
	add RUN_AUGMENT_DAMAGE
	ld h, a
	jr .loop
.got_bonus
	ld a, h
	ld [wRunAttackBonus], a
	ld a, [wLoadedAttackCategory]
	call RunIsDamageMultiplied
	jr z, .done
	ld a, [wLoadedAttackDamage]
	sub h
	ld [wLoadedAttackDamage], a
.done
	pop bc
	pop de
	pop hl
	ret

; adds wRunAttackBonus to what the computer thinks that an attack does
RunEstimateAttackBonus::
	ld a, [wRunActive]
	or a
	ret z
	ld hl, wDamage
	call .Add
	ld hl, wAIMinDamage
	call .Add
	ld hl, wAIMaxDamage
.Add
	ld a, [hl]
	or a
	ret z
	ld a, [wRunAttackBonus]
	add [hl]
	jr nc, .no_overflow
	ld a, $ff
.no_overflow
	ld [hl], a
	ret

; called before the damage of an attack: adds the extra damage of RUN_AUGMENT_POWERED if it does any,
; and flips a coin to Paralyze if the attacker has RUN_AUGMENT_STUNNING
RunAttackAugments::
	ld a, [wRunActive]
	or a
	ret z
	ld hl, wDamage
	ld a, [hli]
	ld b, a
	ld a, [hld]
	and $ff ^ (1 << UNAFFECTED_BY_WEAKNESS_RESISTANCE_F)
	or b
	jr z, .no_bonus
	ld a, [wRunAttackBonus]
	add b
	ld [hli], a
	jr nc, .no_bonus
	inc [hl]
.no_bonus
	ld a, [wLoadedAttackCategory]
	and RESIDUAL
	ret nz
	ld hl, wDamage
	ld a, [hli]
	or [hl]
	ret z ; no damage
	ldh a, [hWhoseTurn]
	ld b, a
	ld a, RUN_AUGMENT_STUNNING
	call RunDoesActiveHaveAugment
	ret nc
	farcall Paralysis50PercentEffect
	ret

; if there's an augment to give, asks the player for its kind and the card to put it on
RunGiveAugment:
	ld a, [wRunRewardAugment]
	or a
	ret z
	cp TRUE
	call z, RunPickAugmentOffers
.choose_kind
	call RunChooseAugment
	jp c, .skip
.choose_card
	call RunChooseAugmentCard
	jr c, .choose_kind
	ld hl, wLoadedCard1ID
	ld a, [hli]
	ld [wRunAugmentCard + 0], a
	ld a, [hl]
	ld [wRunAugmentCard + 1], a
	ld_de_var wRunAugmentCard
	ld a, [wRunAugmentKind]
	call RunCheckAugment
	ld a, l
	ld hl, RunAugmentMessages.Full
	jp c, .maybe_twice
.check_full
	cp MAX_RUN_CARD_AUGMENTS
	jp nc, .refuse
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_SHIELDED
	jr z, .choose_type
	cp RUN_AUGMENT_POWERED
	jr z, .choose_attack
	cp RUN_AUGMENT_NIMBLE
	jr z, .check_retreat_cost
	cp RUN_AUGMENT_BORROWED
	jr nz, .confirm
	; is there room for another attack?
	ld hl, wLoadedCard1
	call RunFindEmptyAttackSlot
	ld hl, RunAugmentMessages.NoRoom
	jp c, .refuse
.choose_donor
	call RunChooseBorrowedAttack
	jr c, .choose_card
	jr .confirm
.check_retreat_cost
	ld a, [wLoadedCard1RetreatCost]
	or a
	jr nz, .confirm
	ld hl, RunAugmentMessages.NoRetreatCost
	jp .refuse
.choose_attack
	call RunHasAttackToPowerUp
	ld hl, RunAugmentMessages.NoDamage
	jp nc, .refuse
	call RunChooseDonorAttack
	jp c, .choose_card
	ld a, [wRunAugmentSlot]
	add RUN_AUGMENT_POWERED
	ld [wRunAugmentKind], a
	jr .confirm
.choose_type
	call RunChooseAugmentType
	jr c, .choose_card
.confirm
	call RunConfirmAugment
	jp c, .choose_kind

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
	ld a, [wRunAugmentKind]
	ld b, a
	call .AddEntry
	ld a, b
	cp RUN_AUGMENT_BORROWED
	jr nz, .added
	ld_de_var wRunAugmentDonor
	ld a, [wRunAugmentSlot]
	add RUN_AUGMENT_DONOR
	call .AddEntry
.added
	xor a ; FALSE
	ld [wRunRewardAugment], a
	call RunSave
	call RunClearScreen
	ld_de_var wRunAugmentCard
	call LoadCardDataToBuffer1_FromCardID
	ld_var_var wTxRam2, wLoadedCard1Name
	farcall FlashWhiteScreen
	ldtx hl, RunAugmentDoneText
	call RunMessage
	jp RunOpenCardPage

.skip
	xor a ; FALSE
	ld [wRunRewardAugment], a
	jp RunSave

; the same augment again is fine if it adds up, which is only the case of these
.maybe_twice
	ld b, a
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_TOUGH
	jr z, .twice
	cp RUN_AUGMENT_BORROWED
	jr z, .twice
	cp RUN_AUGMENT_NIMBLE
	jr z, .twice
	cp RUN_AUGMENT_POWERED
	jr z, .twice
	ld hl, RunAugmentMessages.Same
.refuse
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld_var_var wTxRam2, wLoadedCard1Name
	call RunClearScreen
	farcall FlashWhiteScreen
	pop hl
	call RunMessage
	jp .choose_card
.twice
	ld a, b
	jp .check_full

; a = RUN_AUGMENT_* constant, de = card ID, hl = where to add it
.AddEntry
	ld [hl], e
	inc hl
	add a
	or d
	ld [hli], a
	ret

RunAugmentMessages:
.Full
	tx RunAugmentFullText
.Same
	tx RunAugmentSameText
.NoRoom
	tx RunAugmentNoRoomText
.NoRetreatCost
	tx RunAugmentNoRetreatCostText
.NoDamage
	tx RunAugmentNoDamageText

; in the order of the bits of wRunRewardAugment
RunAugmentKinds:
	table_width 5
	db RUN_AUGMENT_TOUGH
	tx RunToughName
	tx RunToughDescription
	db RUN_AUGMENT_SHIELDED
	tx RunShieldedName
	tx RunShieldedDescription
	db RUN_AUGMENT_PIERCING
	tx RunPiercingName
	tx RunPiercingDescription
	db RUN_AUGMENT_STUNNING
	tx RunStunningName
	tx RunStunningDescription
	db RUN_AUGMENT_BORROWED
	tx RunBorrowedName
	tx RunBorrowedDescription
	db RUN_AUGMENT_NIMBLE
	tx RunNimbleName
	tx RunNimbleDescription
	db RUN_AUGMENT_POWERED
	tx RunPoweredName
	tx RunPoweredDescription
	assert_table_length NUM_RUN_AUGMENT_KINDS

; picks the kinds to choose from, and saves them so that turning the game off can't change them.
; each one is a bit of wRunRewardAugment, which also gets bit 7
RunPickAugmentOffers:
	ld b, $80
	ld c, NUM_RUN_AUGMENT_OFFERS
.loop_offers
	ld a, NUM_RUN_AUGMENT_KINDS
	call Random
	ld e, a
	inc e
	ld a, $80
.loop_shift
	rlca
	dec e
	jr nz, .loop_shift
	ld e, a
	and b
	jr nz, .loop_offers ; already picked
	ld a, b
	or e
	ld b, a
	dec c
	jr nz, .loop_offers
	ld a, b
	ld [wRunRewardAugment], a
	jp RunSave

; returns hl = entry in RunAugmentKinds of offer a. doesn't change bc
RunGetAugmentOffer:
	push bc
	ld b, a
	ld a, [wRunRewardAugment]
	ld c, a
	ld hl, RunAugmentKinds
.loop_kinds
	srl c
	jr nc, .next
	ld a, b
	or a
	jr z, .found
	dec b
.next
	ld a, 5
	add l
	ld l, a
	jr nc, .loop_kinds
	inc h
	jr .loop_kinds
.found
	pop bc
	ret

; asks for the kind of augment
; output:
;	wRunAugmentKind = RUN_AUGMENT_* constant
;	carry set if the player doesn't want any
RunChooseAugment:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunAugmentTitleText
	call RunPrint
	lb de, 2, 7
	ldtx hl, RunAugmentHelpText
	call RunPrint
	ld c, 0
.loop_print
	push bc
	ld a, c
	call RunGetAugmentOffer
	inc hl
	ld a, c
	add 2
	ld e, a
	ld d, 2
	call .PrintFromHL
	pop bc
	inc c
	ld a, c
	cp NUM_RUN_AUGMENT_OFFERS
	jr c, .loop_print
	lb de, 1, 2
	ld a, NUM_RUN_AUGMENT_OFFERS
	ld hl, .PrintDescription
	call RunListMenu
	jr c, .skip
	call RunGetAugmentOffer
	ld a, [hl]
	ld [wRunAugmentKind], a
	or a
	ret
.skip
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ldtx hl, RunSkipAugmentText
	call YesOrNoMenuWithText
	jr c, RunChooseAugment
	scf
	ret

; describes offer a
.PrintDescription
	push af
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	call RunGetAugmentOffer
	inc hl
	inc hl
	inc hl
	lb de, 1, 14
.PrintFromHL
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp RunPrint

; clears the screen and draws a box for a list, with title hl
RunDrawListBox:
	push hl
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	pop hl
	lb de, 1, 0
	jp RunPrint

; asks for the type of the new Resistance
; output:
;	wRunAugmentKind = RUN_AUGMENT_SHIELDED + the type
;	carry set if B was pressed
RunChooseAugmentType:
	ldtx hl, RunAugmentTypeTitleText
	call RunDrawListBox
	lb de, 2, 2
	ldtx hl, RunAugmentTypesText
	call RunPrint
	lb de, 1, 2
	ld a, NUM_RUN_AUGMENT_TYPES
	ld hl, NULL
	call RunListMenu
	ret c
	push af
	ld_de_var wRunAugmentCard
	call LoadCardDataToBuffer1_FromCardID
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
	add RUN_AUGMENT_SHIELDED
	ld [wRunAugmentKind], a
	or a
	ret

; shows the augment that the player chose, and asks if it's right.
; returns carry if it isn't
RunConfirmAugment:
	ldtx hl, RunAugmentTitleText
	call RunDrawListBox
	ld_de_var wRunAugmentCard
	lb bc, 2, 2
	call RunPrintCardName
	ld a, [wRunAugmentKind]
	lb de, 3, 4
	call RunPrintAugmentEffect
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ldtx hl, RunConfirmAugmentText
	jp YesOrNoMenuWithText_SetCursorToYes

; prints the name of card de at b, c
RunPrintCardName:
	push bc
	call GetCardName
	ld l, e
	ld h, d
	pop de
	ld a, d
	ld d, e
	ld e, d
	ld d, a
	jp RunPrint

; prints what an augment does
; input:
;	a = RUN_AUGMENT_* constant
;	wRunAugmentDonor, wRunAugmentSlot = the attack, for RUN_AUGMENT_BORROWED
;	wRunAugmentCard = the card, for RUN_AUGMENT_POWERED
;	d, e = coordinates
RunPrintAugmentEffect:
	push de
	cp RUN_AUGMENT_POWERED
	jr nc, .powered
	cp RUN_AUGMENT_SHIELDED
	jr nc, .shielded
	cp RUN_AUGMENT_BORROWED
	jr z, .borrowed
	cp RUN_AUGMENT_NIMBLE
	ldtx hl, RunNimbleEffectText
	jr z, .print
	cp RUN_AUGMENT_TOUGH
	ldtx hl, RunToughEffectText
	jr z, .print
	cp RUN_AUGMENT_PIERCING
	ldtx hl, RunPiercingEffectText
	jr z, .print
	ldtx hl, RunStunningEffectText
	jr .print
.powered
	sub RUN_AUGMENT_POWERED
	push af
	ld_de_var wRunAugmentCard
	call LoadCardDataToBuffer1_FromCardID
	pop af
	call GetLoadedCard1AttackSlot
	ld bc, wLoadedCard1Atk1Name - wLoadedCard1Atk1
	add hl, bc
	ld a, [hli]
	ld [wTxRam2 + 0], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	ldtx hl, RunPoweredEffectText
	jr .print
.shielded
	sub RUN_AUGMENT_SHIELDED
	add a
	ld c, a
	ld b, 0
	ld hl, .TypeNames
	add hl, bc
	ld a, [hli]
	ld [wTxRam2 + 0], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	ldtx hl, RunShieldedEffectText
	jr .print
.borrowed
	ld_de_var wRunAugmentDonor
	ld a, [wRunAugmentSlot]
	ld hl, wLoadedAttack
	call RunCopyPrintedAttack
	ld_var_var wTxRam2, wLoadedAttackName
	ldtx hl, RunBorrowedEffectText
.print
	pop de
	jp RunPrint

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

; waits for a choice in a list with one item per line
; input:
;	a = number of items
;	d, e = coordinates of the cursor
;	hl = function that describes item a, called each time that the cursor moves, or NULL
; output:
;	a = chosen item
;	carry set if B was pressed
RunListMenu:
	push hl
	push af
	ld hl, wStartMenuParams
	ld a, d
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
	pop hl
	xor a
	call .Describe
	push hl
	farcall FlashWhiteScreen
	pop hl
.wait_input
	push hl
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	ld a, [wCurMenuItem]
	push af
	call HandleMenuInput
	pop bc ; b = item before the input
	pop hl
	jr c, .pressed
	ld a, [wCurMenuItem]
	cp b
	call nz, .Describe
	jr .wait_input
.pressed
	ldh a, [hCurMenuItem]
	cp $ff
	scf
	ret z
	or a
	ret

.Describe
	push af
	ld a, h
	or l
	jr z, .no_description
	pop af
	push hl
	call .CallHL
	pop hl
	ret
.no_description
	pop af
	ret
.CallHL
	jp hl

; asks for a Pokemon in the selected deck
; output:
;	wLoadedCard1 = the card
;	carry set if B was pressed
RunChooseAugmentCard:
	bank1call LoadPlayerDeck
	ld hl, wDuelTempList
	ld [hl], $ff
	ld c, 0
.loop_deck
	ld a, PLAYER_TURN
	ldh [hWhoseTurn], a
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
	ldtx hl, RunAugmentChooseCardText
	ldtx de, RunAugmentDeckText
;	fallthrough

; asks for one of the cards in wDuelTempList, which are deck indices of wPlayerDeck
; input:
;	hl, de = instructions, title
; output:
;	wLoadedCard1 = the card
;	carry set if B was pressed
RunChooseFromList:
	push hl
	push de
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
	lb de, $38, $9f
	call SetupText
	bank1call InitAndDrawCardListScreenLayout
	pop de
	pop hl
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ret c
	call LoadCardDataToBuffer1_FromDeckIndex
	or a
	ret

; asks for an attack of another Pokemon that the player owns
; output:
;	wRunAugmentDonor, wRunAugmentSlot = the attack
;	carry set if B was pressed
RunChooseBorrowedAttack:
	ldtx hl, RunDonorTypeTitleText
	call RunDrawListBox
	lb de, 2, 2
	ldtx hl, RunDonorTypesText
	call RunPrint
	lb de, 1, 2
	ld a, NUM_TYPES
	ld hl, NULL
	call RunListMenu
	ret c
	; show the cards without their own augments, since only printed attacks can be borrowed
	ld hl, wRunShowPrintedCards
	ld [hl], TRUE
	call .ChooseDonor
	ld a, FALSE
	ld [wRunShowPrintedCards], a
	jr c, RunChooseBorrowedAttack
	or a
	ret

; a = type
.ChooseDonor
	call RunListDonors
	ld a, [wDuelTempList]
	cp $ff
	jr nz, .choose_card
	call RunCoverMenu
	ldtx hl, RunNoDonorsText
	call RunMessage
	scf
	ret
.choose_card
	ldtx hl, RunChooseDonorText
	ldtx de, RunDonorListText
	call RunChooseFromList
	ret c
	ld hl, wLoadedCard1ID
	ld a, [hli]
	ld [wRunAugmentDonor + 0], a
	ld a, [hl]
	ld [wRunAugmentDonor + 1], a
	call RunChooseDonorAttack
	jr c, .choose_card
	ret

; asks for one of the attacks of wLoadedCard1, for RUN_AUGMENT_BORROWED or RUN_AUGMENT_POWERED (wRunAugmentKind)
RunChooseDonorAttack:
	ldtx hl, RunDonorAttackTitleText
	call RunDrawListBox
	lb bc, 0, 0 ; slot, number of attacks
.loop_slots
	push bc
	ld a, b
	call RunCanChooseAttack
	pop bc
	jr nc, .next_slot
	push bc
	; hl = name of the attack
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	add 2
	ld e, a
	ld d, 2
	call RunPrint
	pop bc
	inc c
.next_slot
	inc b
	ld a, b
	cp NUM_ATTACK_SLOTS
	jr c, .loop_slots
	ld a, c
	lb de, 1, 2
	ld hl, .PrintDescription
	call RunListMenu
	ret c
	call .GetSlot
	ld a, b
	ld [wRunAugmentSlot], a
	or a
	ret

; returns b = slot of item a, and hl = name of the attack
.GetSlot
	ld c, a
	ld b, 0
.loop_find
	push bc
	ld a, b
	call RunCanChooseAttack
	pop bc
	jr nc, .next_find
	ld a, c
	or a
	ret z
	dec c
.next_find
	inc b
	jr .loop_find

; shows the damage and the Energy cost of item a
.PrintDescription
	push af
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	call .GetSlot
	ld bc, wLoadedCard1Atk1Damage - wLoadedCard1Atk1Name
	add hl, bc
	ld a, [hl]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ld bc, wLoadedCard1Atk1EnergyCost - wLoadedCard1Atk1Damage
	add hl, bc
	push hl
	lb de, 1, 14
	ldtx hl, RunDonorAttackDescription
	call RunPrint
	pop hl
; print its Energy cost: each byte has the amounts of 2 types
	lb bc, 9, 15
	lb de, SYM_FIRE, ENERGY_COST_LENGTH
.loop_cost
	ld a, [hl]
	swap a
	call .PrintEnergy
	ld a, [hli]
	call .PrintEnergy
	dec e
	jr nz, .loop_cost
	ret

; prints the symbol d as many times as the low nybble of a, at b, c, and goes to the next symbol
.PrintEnergy
	and $0f
	jr z, .next_symbol
	push af
	ld a, d
	call WriteByteToBGMap0
	inc b
	pop af
	dec a
	jr .PrintEnergy
.next_symbol
	inc d
	ret

; returns carry if wLoadedCard1 has an attack for RUN_AUGMENT_POWERED
RunHasAttackToPowerUp:
	ld c, NUM_ATTACK_SLOTS
.loop
	dec c
	push bc
	ld a, c
	call RunCanPowerUpAttack
	pop bc
	ret c
	ld a, c
	or a
	jr nz, .loop
	ret ; nc

; input:
;	a = attack slot of wLoadedCard1
; output:
;	hl = its name
;	carry set if it can be chosen for the augment wRunAugmentKind
RunCanChooseAttack:
	ld b, a
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_POWERED
	ld a, b
	jr nz, RunCanBorrowAttack
;	fallthrough

; same, but carry is set if it does damage
RunCanPowerUpAttack:
	call GetLoadedCard1AttackSlot
	ld bc, wLoadedCard1Atk1Category - wLoadedCard1Atk1
	add hl, bc
	ld a, [hl]
	ld bc, wLoadedCard1Atk1Damage - wLoadedCard1Atk1Category
	add hl, bc
	ld c, [hl]
	push bc
	ld bc, wLoadedCard1Atk1Name - wLoadedCard1Atk1Damage
	add hl, bc
	pop bc
	cp POKEMON_POWER
	ret z ; nc
	ld a, c
	cp 1
	ccf ; carry if a >= 1
	ret

; input:
;	a = attack slot of wLoadedCard1
; output:
;	hl = its name
;	carry set if it can be borrowed
RunCanBorrowAttack:
	call GetLoadedCard1AttackSlot
	ld bc, wLoadedCard1Atk1Name - wLoadedCard1Atk1
	add hl, bc
	ld a, [hli]
	or [hl]
	dec hl
	ret z ; nc
	push hl
	ld bc, wLoadedCard1Atk1Category - wLoadedCard1Atk1Name
	add hl, bc
	ld a, [hl]
	cp POKEMON_POWER
	jr z, .no
	ld bc, wLoadedCard1Atk1EffectCommands - wLoadedCard1Atk1Category
	add hl, bc
	ld a, [hli]
	ld b, [hl]
	ld c, a
	; not if it only makes sense on its own card
	ld hl, .CantBorrow
.loop_commands
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .yes
	ld a, e
	cp c
	jr nz, .loop_commands
	ld a, d
	cp b
	jr nz, .loop_commands
.no
	pop hl
	or a
	ret
.yes
	pop hl
	scf
	ret

.CantBorrow
	dw DittoCopyEffectCommands
	dw KingdraExGeneticMemoryEffectCommands
	dw PelipperStockpileEffectCommands
	dw PelipperSpitUpEffectCommands
	dw NULL

; makes a list of the Pokemon of type a that the player owns and that have an attack to borrow,
; except for the one that gets it. the cards are in wPlayerDeck and their indices in wDuelTempList
RunListDonors:
	ld b, a
	ld c, 0 ; number of cards
	ld de, 1
.loop_cards
	call GetCardType
	jr c, .next_card
	cp b
	jr nz, .next_card
	ld hl, wRunAugmentCard
	ld a, [hli]
	cp e
	jr nz, .not_same
	ld a, [hl]
	cp d
	jr z, .next_card
.not_same
	push de
	push bc
	call GetCardCountInCollectionAndDecks
	pop bc
	pop de
	or a
	jr z, .next_card
	push de
	push bc
	call LoadCardDataToBuffer1_FromCardID
	ld a, NUM_ATTACK_SLOTS
.loop_slots
	dec a
	push af
	call RunCanBorrowAttack
	pop hl
	ld a, h
	jr c, .got_attack
	or a
	jr nz, .loop_slots
.got_attack
	pop bc
	pop de
	jr nc, .next_card
	ld l, c
	ld h, 0
	add hl, hl
	push de
	ld de, wPlayerDeck
	add hl, de
	pop de
	ld a, e
	ld [hli], a
	ld [hl], d
	inc c
	ld a, c
	cp DECK_SIZE
	jr nc, .full
.next_card
	inc de
	ld a, d
	cp HIGH(NUM_CARDS + 1)
	jr nz, .loop_cards
	ld a, e
	cp LOW(NUM_CARDS + 1)
	jr nz, .loop_cards
.full
	ld hl, wDuelTempList
	xor a
.loop_indices
	cp c
	jr z, .done
	ld [hli], a
	inc a
	jr .loop_indices
.done
	ld [hl], $ff
	ret

; makes the list of augments of the opponent, which is empty if they aren't a boss that has some
RunMakeBossAugments:
	xor a
	ld [wRunBossAugments + 1], a
	ld a, [wRunBattle]
	ld b, a
	ld hl, RunBossAugments
.loop_battles
	ld a, [hli]
	cp $ff
	ret z ; not a boss with augments
	cp b
	jr z, .found_battle
	inc hl
	inc hl
	jr .loop_battles
.found_battle
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	; find their deck in RunBossCards
	ld a, [wRunBattle]
	ld c, a
	ld b, 0
	ld hl, wRunOpponents
	add hl, bc
	ld b, [hl]
	ld hl, RunBossCards
.loop_decks
	ld a, [hli]
	cp $ff
	jr z, .no_deck
	cp b
	jr z, .found_deck
	ld a, l
	add RUN_BOSS_CARDS_SIZE - 1
	ld l, a
	jr nc, .loop_decks
	inc h
	jr .loop_decks
.no_deck
	pop hl
	ret

.found_deck
	pop de
	ld bc, wRunBossAugments
; hl = cards, de = augments, bc = where to put them
.loop_augments
	ld a, [de]
	inc de
	cp $ff
	jr z, .done
	push hl
	; a = 0 or 1: which card
	add a
	add l
	ld l, a
	jr nc, .got_card
	inc h
.got_card
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl] ; high byte of the card ID
	pop hl
	push af
	ld a, [de]
	inc de
	cp RUN_AUGMENT_SHIELDED
	jr nz, .got_kind
	push hl
	inc hl
	inc hl
	inc hl
	inc hl
	add [hl] ; the type
	pop hl
.got_kind
	add a
	ld [bc], a
	pop af
	push hl
	ld l, c
	ld h, b
	or [hl]
	ld [hl], a
	pop hl
	inc bc
	jr .loop_augments
.done
	xor a
	ld [bc], a
	inc bc
	ld [bc], a
	ret

INCLUDE "data/roguelike_bosses.asm"

; shows the augments of the boss of the current battle, or what the final boss does
; output:
;	z set if there's nothing to show
RunShowBossAugments:
	ld a, [wRunBattle]
	cp NUM_RUN_BATTLES - 1
	jp z, .final_boss
	ld a, [wRunBossAugments + 1]
	or a
	ret z
	ldtx hl, RunBossAugmentsTitleText
	call RunDrawListBox
	lb de, 2, 2
	ldtx hl, RunBossAugmentsText
	call RunPrint
	ld hl, wRunBossAugments
	ld e, 4 ; y
	lb bc, 0, 0 ; the card of the previous entry
.loop
	push de
	push bc
	call RunShowAugments.ReadEntry
	pop bc
	jr nz, .not_done
	pop de
	or 1 ; nz
	ret
.not_done
	ld [wRunAugmentKind], a
	ld a, d
	cp b
	jr nz, .new_card
	ld a, e
	cp c
	jr z, .same_card
.new_card
	ld b, d
	ld c, e
	pop de
	push bc
	push hl
	push de
	ld a, e
	ld d, b
	ld e, c
	ld b, 2
	ld c, a
	call RunPrintCardName
	pop de
	inc e
	pop hl
	pop bc
	jr .print_effect
.same_card
	pop de
.print_effect
	push bc
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_TOUGH
	jr z, .tough
	push hl
	push de
	ld d, 3
	call RunPrintAugmentEffect
	pop de
	pop hl
	jr .next
; all of these are together: add them up
.tough
	ld c, RUN_AUGMENT_HP
	dec hl
	ld a, [hli]
	ld b, a ; this kind, and the high bit of the card ID
.loop_tough
	inc hl
	ld a, [hl]
	dec hl
	cp b
	jr nz, .print_tough
	inc hl
	inc hl
	ld a, c
	add RUN_AUGMENT_HP
	ld c, a
	jr .loop_tough
.print_tough
	push hl
	push de
	ld a, c
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ld d, 3
	ldtx hl, RunBossHPEffectText
	call RunPrint
	pop de
	pop hl
.next
	inc e
	pop bc
	jr .loop

.final_boss
	ldtx hl, RunFinalBossTitleText
	call RunDrawListBox
	lb de, 2, 2
	ldtx hl, RunFinalBossInfoText
	call RunPrint
	or 1 ; nz
	ret

; shows every augment of the run
RunShowAugments:
	call RunShowBossAugments
	jr z, .no_boss
	farcall FlashWhiteScreen
	call .WaitInput
.no_boss
	ld a, [wRunAugments + 1]
	or a
	jr nz, .show
	call RunDrawHub
	farcall FlashWhiteScreen
	call RunCoverMenu
	ldtx hl, RunNoAugmentsText
	call RunMessage
	or a
	ret
.show
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 18
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunAugmentsTitleText
	call RunPrint
	ld hl, wRunAugments
	ld e, 2 ; y
.loop
	; de = card ID, a = RUN_AUGMENT_* constant
	push de
	call .ReadEntry
	pop bc
	jr z, .done
	ld [wRunAugmentKind], a
	ld_var_de wRunAugmentCard
	ld b, 2
	push bc
	push hl
	call RunPrintCardName
	pop hl
	ld a, [wRunAugmentKind]
	cp RUN_AUGMENT_BORROWED
	jr nz, .print_effect
	call .ReadEntry
	sub RUN_AUGMENT_DONOR
	ld [wRunAugmentSlot], a
	ld_var_de wRunAugmentDonor
.print_effect
	pop de
	push hl
	push de
	ld d, 3
	inc e
	ld a, [wRunAugmentKind]
	call RunPrintAugmentEffect
	pop de
	pop hl
	inc e
	inc e
	ld a, l
	cp LOW(wRunAugments + NUM_RUN_AUGMENTS * 2)
	jr nz, .loop
.done
	farcall FlashWhiteScreen
.WaitInput
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	ldh a, [hKeysPressed]
	and PAD_A | PAD_B
	jr z, .WaitInput
	or a
	ret

; returns de = card ID, a = RUN_AUGMENT_* constant, and z set if the list ended
.ReadEntry
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	srl a
	push af
	ld a, d
	and 1
	ld d, a
	pop af
	or a
	ret
