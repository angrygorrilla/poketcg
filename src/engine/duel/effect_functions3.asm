; more effect functions, used with far_effect3. The functions that choose cards with a filter
; have to be in effect_functions2.asm

; ---- Ditto's Prismatic Body: basic Energy provides every type, 1 at a time

; input: a = CARD_LOCATION_*. carry if it's a Ditto of the turn holder and Toxic Gas isn't active.
; preserves all registers but af
IsPrismaticBodyAtLocation::
	bit CARD_LOCATION_PLAY_AREA_F, a
	ret z ; also nc
	push hl
	push de
	and CARD_LOCATION_PLAY_AREA - 1
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	inc a ; cp -1
	jr z, .no
	dec a
	call GetCardIDFromDeckIndex
	cp16 DITTO
	jr nz, .no
	call IsToxicGasActive
	ccf
	jr .done
.no
	or a
.done
	pop de
	pop hl
	ret

; the first step of AddAnyTypeEnergies: count basic Energy on Ditto as Energy of any type
; input: e = CARD_LOCATION_* of the Pokemon
ApplyPrismaticBody::
	ld a, e
	call IsPrismaticBodyAtLocation
	ret nc
	ld hl, wAttachedEnergies
	lb bc, 0, TYPE_ENERGY_FIRST_SPECIAL - TYPE_ENERGY
.loop
	ld a, [hl]
	add b
	ld b, a
	xor a
	ld [hli], a
	dec c
	jr nz, .loop
	ld hl, wAttachedAnyTypeEnergies
	ld a, [hl]
	add b
	ld [hl], a
	ld hl, wTotalAttachedEnergies
	ld a, [hl]
	sub b
	ld [hl], a ; it's added again as any type
	ret

; input: b = CARD_LOCATION_*
; output: a = basic Energy card there, if it's on Ditto. carry if not found
FindBasicEnergyOnDitto::
	ld a, b
	call IsPrismaticBodyAtLocation
	ccf
	ret c
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	ld a, [hl]
	cp b
	jr nz, .next
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY
	jr c, .next
	cp TYPE_ENERGY_FIRST_SPECIAL
	jr nc, .next
	ld a, l
	or a
	ret
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	scf
	ret

; ---- Ditto's Copy: the chosen attack replaces Copy in wLoadedAttack, and is used in its place

; input: b = attack slot. [wAttachedEnergies] = Energy of the Pokemon that copies
; output: d = the Defending Pokemon's deck index, e = the slot.
;         carry if Ditto doesn't have the Energy, or it's not an attack, or it's Copy
; preserves bc
Copy_CanUseSlot:
	push bc
	ld a, DUELVARS_ARENA_CARD
	call GetNonTurnDuelistVariable
	ld d, a
	ld e, b
	push de
	call SwapTurn
	bank1call CheckIfEnoughEnergiesForGivenAttack
	call SwapTurn
	pop de
	jr c, .done
	push de
	ld a, e
	call GetLoadedCard1AttackSlot
	ld bc, CARD_DATA_ATTACK1_EFFECT_COMMANDS - CARD_DATA_ATTACK1
	add hl, bc
	pop de
	ld a, [hli]
	cp LOW(DittoCopyEffectCommands)
	jr nz, .can_use
	ld a, [hl]
	cp HIGH(DittoCopyEffectCommands)
	scf
	jr z, .done
.can_use
	or a
.done
	pop bc
	ret

; load the Defending Pokemon's attack e (deck index d) into wLoadedAttack
Copy_LoadAttack:
	call SwapTurn
	call CopyAttackDataAndDamage_FromDeckIndex
	jp SwapTurn

; return carry if there's no attack that can be copied
Copy_Check:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld b, 0
.loop
	call Copy_CanUseSlot
	ret nc
	inc b
	ld a, b
	cp NUM_ATTACK_SLOTS
	jr c, .loop
	ldtx hl, CantCopyAttackText
	scf
	ret

Copy_PlayerSelection:
	ldtx hl, ChooseAttackToCopyText
	call DrawWideTextBox_WaitForInput
	farcall HandleDefendingPokemonAttackSelection
	ret c ; cancelled
	push de
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	pop de
	ld b, e
	call Copy_CanUseSlot
	ldtx hl, CantCopyAttackText
	jr c, .cant_use
	ld hl, wMetronomeSelectedAttack
	ld [hl], d
	inc hl
	ld [hl], e
	call Copy_LoadAttack
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr c, .cant_use
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_2
	call TryExecuteEffectCommandFunction
	ret c

; the other Game Boy loads the same attack
	call SendAttackDataToLinkOpponent
	ld a, OPPACTION_USE_METRONOME_ATTACK
	call SetOppAction_SerialSendDuelData
	ld hl, wMetronomeSelectedAttack
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld c, 0 ; the copied attack's own cost counts
	call SerialSend8Bytes
	ldh a, [hTempCardIndex_ff9f]
	ld [wPlayerAttackingCardIndex], a
	ld a, [wSelectedAttack]
	ld [wPlayerAttackingAttackIndex], a
	ld_var_var wPlayerAttackingCardID, wTempCardID_ccc2
	or a
	ret

.cant_use
	call DrawWideTextBox_WaitForInput
	scf
	ret

; [wMetronomeSelectedAttack] = the usable attack that does the most damage.
; carry if there's none, and then it's $ff. changes wLoadedAttack
Copy_FindBestAttack:
	ld a, $ff
	ld [wMetronomeSelectedAttack], a
	lb bc, 0, 0 ; c = most damage + 1
.loop
	call Copy_CanUseSlot
	jr c, .next
	push bc
	push de
	call Copy_LoadAttack
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr c, .cant_use
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld a, EFFECTCMDTYPE_AI
	call TryExecuteEffectCommandFunction
	or a
.cant_use
	pop de
	pop bc
	jr c, .next
	ld a, [wAIMaxDamage]
	inc a
	cp c
	jr c, .next
	jr z, .next
	ld c, a
	ld hl, wMetronomeSelectedAttack
	ld [hl], d
	inc hl
	ld [hl], e
.next
	inc b
	ld a, b
	cp NUM_ATTACK_SLOTS
	jr c, .loop
	ld a, c
	cp 1 ; carry if none
	ret

; load the attack that Copy_FindBestAttack found
Copy_LoadBestAttack:
	ld hl, wMetronomeSelectedAttack
	ld d, [hl]
	inc hl
	ld e, [hl]
	jp Copy_LoadAttack

; the computer's estimate is that of the copied attack
Copy_AIEffect:
	ldh a, [hTempCardIndex_ff9f]
	ld d, a
	ld a, [wSelectedAttack]
	ld e, a
	push de
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	call Copy_FindBestAttack
	jr c, .none
	call Copy_LoadBestAttack
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld a, EFFECTCMDTYPE_AI
	call TryExecuteEffectCommandFunction
	pop de
	jr Copy_RestoreAttacker
.none
	pop de
	jp CopyAttackDataAndDamage_FromDeckIndex

Copy_RestoreAttacker:
	ld a, d
	ldh [hTempCardIndex_ff9f], a
	ld a, e
	ld [wSelectedAttack], a
	ret

; choose the attack, and what that attack asks for
Copy_AISelection:
	ldh a, [hTempCardIndex_ff9f]
	ld d, a
	ld a, [wSelectedAttack]
	ld e, a
	push de
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call Copy_FindBestAttack
	jr c, .done
	call Copy_LoadBestAttack
	ld a, EFFECTCMDTYPE_AI_SELECTION
	call TryExecuteEffectCommandFunction
.done
	pop de
	jr Copy_RestoreAttacker

; if the computer is about to use Copy, load the attack that it chose instead
Copy_AILoadAttack::
	ld hl, wLoadedAttackEffectCommands
	ld a, [hli]
	cp LOW(DittoCopyEffectCommands)
	ret nz
	ld a, [hl]
	cp HIGH(DittoCopyEffectCommands)
	ret nz
	ld a, [wMetronomeSelectedAttack]
	cp $ff
	ret z
	ldh a, [hTempCardIndex_ff9f]
	ld d, a
	ld a, [wSelectedAttack]
	ld e, a
	push de
	call Copy_LoadBestAttack
	pop de
	jr Copy_RestoreAttacker

; ---- Double Rainbow Energy

; the damage done to the opponent's Pokemon (de) is 10 less for each Double Rainbow Energy
; attached to the turn holder's Pokemon at b (CARD_LOCATION_*). preserves bc
ApplyDoubleRainbowPenalty::
	push bc
	push hl
	push de
	ldh a, [hWhoseTurn]
	ld h, a
	ld de, DOUBLE_RAINBOW_ENERGY
	call CountCardIDInLocation
	pop de
	call ATimes10
	ld c, a
	ld a, e
	sub c
	ld e, a
	ld a, d
	sbc 0
	ld d, a
	bit 7, d
	jr z, .done
	ld de, 0
.done
	pop hl
	pop bc
	ret

; discard the turn holder's Double Rainbow Energy if it's on a Pokemon that it can't be attached to.
; preserves bc, de and hl
DiscardDoubleRainbowEnergy::
	push bc
	push de
	push hl
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	bit CARD_LOCATION_PLAY_AREA_F, [hl]
	jr z, .next
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 DOUBLE_RAINBOW_ENERGY
	jr nz, .next
	ld a, [hl]
	and CARD_LOCATION_PLAY_AREA - 1
	ld b, a
	ld a, l
	push hl
	farcall CheckEnergyCantBeAttachedTo
	pop hl
	jr nc, .next
	ld a, l
	push hl
	call PutCardInDiscardPile
	pop hl
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	pop hl
	pop de
	pop bc
	ret

; ---- Island Cave: an Energy card was attached from the hand to the Pokemon at
; [hTempPlayAreaLocation_ff9d]. preserves af, the deck index of the Energy card
HandleIslandCave::
	push af
	ldh a, [hTempPlayAreaLocation_ff9d]
	or a ; cp PLAY_AREA_ARENA
	jr nz, .done ; no Special Conditions on the Bench
	bank1call GetStadiumCardID
	cp16 ISLAND_CAVE
	jr nz, .done
	xor a ; PLAY_AREA_ARENA
	call GetPlayAreaCardColor
	call TranslateColorToWR
	and WR_WATER | WR_FIGHTING | WR_METAL
	jr z, .done
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	or a
	jr z, .done
	ld [hl], NO_STATUS
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	ldtx hl, IslandCaveText
	call DrawWideTextBox_WaitForInput
.done
	pop af
	ret
