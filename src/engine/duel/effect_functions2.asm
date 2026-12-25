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

; return carry if there's no basic Energy card in the discard pile
EnergyRestore_DiscardPileCheck:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	ldtx hl, ThereAreNoBasicEnergyCardsInDiscardPileText
	ret

; flip 3 coins and choose that many basic Energy cards.
; output: hTempList = $ff-terminated list of cards
EnergyRestore_PlayerSelection:
	ldtx de, EnergyRestoreCoinText
	ld a, 3
	farcall Serial_TossCoinATimes
	ld de, hTempList
	or a
	jr z, .done ; all tails
	ld b, a ; how many can be chosen
	push de
	push bc
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	pop bc
	pop de
	; count them
	ld hl, wDuelTempList
	ld c, 0
.count
	ld a, [hli]
	inc c
	cp $ff
	jr nz, .count
	dec c
	ld a, b
	cp c
	jr nc, .take_all
.select_card
	push bc
	push de
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseABasicEnergyCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList
	jr c, .read_input ; must choose
	ldh a, [hTempCardIndex_ff98]
	call RemoveCardFromDuelTempList
	pop de
	pop bc
	ldh a, [hTempCardIndex_ff98]
	ld [de], a
	inc de
	dec b
	jr nz, .select_card
	jr .done
.take_all
	ld hl, wDuelTempList
.take_next
	ld a, [hli]
	cp $ff
	jr z, .done
	ld [de], a
	inc de
	jr .take_next
.done
	ld a, $ff
	ld [de], a
	or a
	ret

EnergyRestore_AddToHandEffect:
	ld hl, hTempList
	ld de, wDuelTempList
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop
.done
	ld a, [wDuelTempList]
	cp $ff
	ret z ; no cards
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	ret z
	bank1call DisplayCardListDetails
	ret

PokemonNurse_DamageCheck:
	farcall CheckIfPlayAreaHasAnyDamage
	ldtx hl, NoPokemonWithDamageCountersText
	ret

; choose a Pokemon with damage counters. return carry if the player cancels
PokemonNurse_PlayerSelection:
	ldtx hl, ChoosePokemonToHealText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	jr z, .select
	or a
	ret

PokemonNurse_HealDiscardEnergyEffect:
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ff9d], a
	ld e, a
	call GetCardDamageAndMaxHP
	ld e, a
	farcall HealPlayAreaCardHP
; discard all Energy cards attached to it
	ldh a, [hTemp_ffa0]
	or CARD_LOCATION_PLAY_AREA
	ld e, a
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	ld a, [hl]
	cp e
	jr nz, .next
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	bit TYPE_ENERGY_F, a
	jr z, .next
	ld a, l
	push de
	call PutCardInDiscardPile
	pop de
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ret

; shuffle the hand into the deck and draw as many cards as the opponent has in hand
CopycatEffect:
	farcall DiscardPlayedCardAndShuffleHandIntoDeck
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	or a
	ret z
	ld c, a
	farcall GamblerEffect.draw_cards
	ret

; both players shuffle their hands into their decks and draw 4 cards
DesertShamanEffect:
	farcall DiscardPlayedCardAndShuffleHandIntoDeck
	ld c, 4
	farcall GamblerEffect.draw_cards
	call SwapTurn
	farcall ShuffleHandIntoDeck
	ld c, 4
	farcall GamblerEffect.draw_cards
	jp SwapTurn

; choose an Evolution card from the deck
; output: [hTemp_ffa0] = the card, or $ff if there's none
ElmsTrainingMethod_PlayerSelection:
	ldtx hl, ChooseEvolutionCardFromDeckText
	call DrawWideTextBox_WaitForInput
	call CreateDeckCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseEvolutionCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList
	jr c, .try_exit ; B was pressed
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	call .IsEvolutionCard
	jr nc, .invalid
	or a
	ret
.invalid
	farcall PlaySFX_InvalidChoice
	jr .read_input
.try_exit
; can only exit if there's no Evolution card
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .none
	call .IsEvolutionCard
	jr nc, .loop
	jr .read_input
.none
	ldh [hTemp_ffa0], a ; $ff
	or a
	ret

; return carry if card with deck index a is an Evolution card
.IsEvolutionCard:
	push hl
	call LoadCardDataToBuffer2_FromDeckIndex
	pop hl
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	ret nc
	ld a, [wLoadedCard2Stage]
	or a
	ret z
	scf
	ret
