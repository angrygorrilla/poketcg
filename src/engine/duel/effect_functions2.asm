; more effect functions, for when the main bank is full.
; list them in effect_commands.asm with far_effect instead of dbw.
; functions in the main effect functions bank can't be called from here.

; return carry if every Pokemon in the turn holder's play area has a Pokemon Tool
Tool_PlayAreaCheck:
	call SwapTurn
	call IsPrimalLockActive
	call SwapTurn
	ldtx hl, CantPlayToolsDueToPrimalLockText
	ret c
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
	farcall DrawCardsFromDeck
	ret

; both players shuffle their hands into their decks and draw 4 cards
DesertShamanEffect:
	farcall DiscardPlayedCardAndShuffleHandIntoDeck
	ld c, 4
	farcall DrawCardsFromDeck
	call SwapTurn
	farcall ShuffleHandIntoDeck
	ld c, 4
	farcall DrawCardsFromDeck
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

; ---- choosing cards from a list
; X_PlayerSelection and X_AISelection set up the same list and filter, so the computer
; always follows the same rules. the chosen cards go to hTempList, which ends in $ff.

; set up a choice of cards from wDuelTempList: filter, text, title, and optional or not
MACRO? card_choice
	ld hl, \1
	ldtx de, \2
	ldtx bc, \3
	ld a, \4
	call SetUpCardChoice
ENDM

SetUpCardChoice:
	ld [wCardChoiceOptional], a
	ld a, l
	ld [wCardFilter + 0], a
	ld a, h
	ld [wCardFilter + 1], a
	ld a, e
	ld [wCardChoiceText + 0], a
	ld a, d
	ld [wCardChoiceText + 1], a
	ld a, c
	ld [wCardListTitle + 0], a
	ld a, b
	ld [wCardListTitle + 1], a
	xor a
	ld [wNumChosenCards], a
	ld a, $ff
	ldh [hTempList], a
	ret

; return carry if the card with deck index a passes the filter. preserves all but af
PassesCardFilter:
	push hl
	push de
	push bc
	ld hl, wCardFilter
	ld c, [hl]
	inc hl
	ld h, [hl]
	ld l, c
	call .jump
	pop bc
	pop de
	pop hl
	ret
.jump
	jp hl

; return carry if any card in wDuelTempList passes the filter
AnyCardPassesFilter:
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	ret z ; nc
	call PassesCardFilter
	jr nc, .loop
	ret

; move the card with deck index a from wDuelTempList to the end of hTempList
AddChosenCard:
	push hl
	push de
	push bc
	push af
	call RemoveCardFromDuelTempList
	pop af
	ld hl, wNumChosenCards
	ld e, [hl]
	inc [hl]
	ld d, 0
	ld hl, hTempList
	add hl, de
	ld [hli], a
	ld [hl], $ff
	pop bc
	pop de
	pop hl
	ret

; let the player choose up to c cards. see card_choice.
; if there's nothing to choose they can still look at the list, and leave with B
ChooseCards:
	ld a, [wDuelTempList]
	cp $ff
	jr z, .done
.next_card
	push bc
	ld a, [wNumChosenCards]
	or a
	jr z, .show_list
	call AnyCardPassesFilter
	jr nc, .pop_done
.show_list
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ld hl, wCardListTitle
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, wCardChoiceText
	ld a, [hli]
	ld h, [hl]
	ld l, a
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList
	jr c, .cancel
	ldh a, [hTempCardIndex_ff98]
	call PassesCardFilter
	jr nc, .invalid
	ldh a, [hTempCardIndex_ff98]
	call AddChosenCard
	pop bc
	dec c
	jr nz, .next_card
.done
	or a
	ret
.invalid
	farcall PlaySFX_InvalidChoice
	jr .read_input
.cancel
	ld a, [wCardChoiceOptional]
	or a
	jr nz, .pop_done
	call AnyCardPassesFilter
	jr c, .read_input
.pop_done
	pop bc
	or a
	ret

; choose the first cards that pass the filter, up to c
AIChooseCards:
	ld hl, wDuelTempList
.loop
	ld a, [hl]
	cp $ff
	ret z
	call PassesCardFilter
	jr nc, .next
	ld a, [hl]
	call AddChosenCard
	dec c
	ret z
	jr .loop ; the list moved up by one
.next
	inc hl
	jr .loop

AnyCardFilter:
	scf
	ret

; the filters below load the card in buffer 2
PokemonFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY ; carry if Pokemon
	ret

BasicPokemonFilter:
	call PokemonFilter
	ret nc
	ld a, [wLoadedCard2Stage]
	cp BASIC + 1 ; carry if Basic
	ret

BasicEnergyFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	ccf
	ret nc
	cp TYPE_ENERGY_FIRST_SPECIAL ; carry if basic Energy
	ret

PokemonOrEnergyFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	ret

PokemonOrBasicEnergyFilter:
	push af
	call BasicEnergyFilter
	pop bc
	ret c
	ld a, b
	jr PokemonFilter

; a type that hasn't been chosen yet
NewBasicEnergyFilter:
	call BasicEnergyFilter
	ret nc
	jr CheckNewType

NewBasicPokemonFilter:
	call BasicPokemonFilter
	ret nc
;	fallthrough

; return carry if no card in hTempList has the type of the card in buffer 2
CheckNewType:
	ld a, [wLoadedCard2Type]
	ld b, a
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	scf
	ret z
	call GetCardIDFromDeckIndex
	call GetCardType
	cp b
	jr nz, .loop
	or a
	ret

; a Pokemon of the same type as one of the opponent's Pokemon in play
OpponentsTypeFilter:
	call PokemonFilter
	ret nc
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
	call SwapTurn
.loop
	ld a, b
	call GetPlayAreaCardColor
	ld hl, wLoadedCard2Type
	cp [hl]
	jr z, .found
	call TranslateColorToWR
	ld e, a
	ld a, [hl]
	call TranslateColorToWR_Single
	and e
	jr nz, .found
	inc b
	dec c
	jr nz, .loop
	call SwapTurn
	or a
	ret
.found
	call SwapTurn
	scf
	ret

; an Evolution card that evolves from one of the turn holder's Pokemon in play
EvolvesFromAnyFilter:
	ld d, a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld e, PLAY_AREA_ARENA
.loop
	push de
	push bc
	call CheckEvolvesFrom
	pop bc
	pop de
	ret c
	inc e
	dec c
	jr nz, .loop
	or a
	ret

EvolvesFromActiveFilter:
	ld d, a
	ld e, PLAY_AREA_ARENA
;	fallthrough

; return carry if card with deck index d evolves from the turn holder's Pokemon at e
CheckEvolvesFrom:
	push de
	ld a, DUELVARS_ARENA_CARD
	add e
	call GetTurnDuelistVariable
	call LoadCardDataToBuffer1_FromDeckIndex
	pop de
	ld a, d
	call PokemonFilter
	ret nc
	ld a, [wLoadedCard2Stage]
	or a
	ret z
	ld hl, wLoadedCard2PreEvoName
	ld a, [wLoadedCard1Name + 0]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wLoadedCard1Name + 1]
	cp [hl]
	scf
	ret z
.no
	or a
	ret

; put the first c cards of the list at hl in wDuelTempList, starting at de
CopyCardsToList:
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, CopyCardsToList
	ld a, $ff
	ld [de], a
	ret

; return in a and c the number of cards left in the deck, but at most c.
; hl = pointer to the top card
GetCardsAtTopOfDeck:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	ld b, a
	ld a, DECK_SIZE
	sub b
	cp c
	jr nc, .got_number
	ld c, a
.got_number
	ld a, b
	add DUELVARS_DECK_CARDS
	ld l, a
	ld a, c
	ret

; return carry if the turn holder is a player on this Game Boy
IsPlayerTurn2:
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr z, .player
	or a
	ret
.player
	scf
	ret

; add the cards in hTempList from the deck to the hand, show them to the player
; if the opponent chose them, and shuffle the deck
AddChosenDeckCardsToHandEffect:
	ld hl, hTempList
	ld de, wDuelTempList
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	jr .loop
.done
	call ShowCardsToPlayer
	jp ShuffleDeckAfterSearch

; if it's the opponent's turn, show the cards in wDuelTempList, if any
ShowCardsToPlayer:
	call IsPlayerTurn2
	ret c
	ld a, [wDuelTempList]
	cp $ff
	ret z
	bank1call DisplayCardListDetails
	ret

; ---- Lady Outing: up to 3 different types of basic Energy

LadyOuting_SetUp:
	call CreateDeckCardList
	card_choice NewBasicEnergyFilter, ChooseUpTo3EnergyText, DuelistDeckText, TRUE
	ld c, 3
	ret

LadyOuting_PlayerSelection:
	call LadyOuting_SetUp
	jp ChooseCards

LadyOuting_AISelection:
	call LadyOuting_SetUp
	jp AIChooseCards

; ---- Lanette's Net Search: up to 3 different types of Basic Pokemon

LanettesNetSearch_SetUp:
	call CreateDeckCardList
	card_choice NewBasicPokemonFilter, ChooseUpTo3BasicPokemonText, DuelistDeckText, TRUE
	ld c, 3
	ret

LanettesNetSearch_PlayerSelection:
	call LanettesNetSearch_SetUp
	jp ChooseCards

LanettesNetSearch_AISelection:
	call LanettesNetSearch_SetUp
	jp AIChooseCards

; ---- Dual Ball: a Basic Pokemon for each heads

DualBall_SetUp:
	push af
	call CreateDeckCardList
	card_choice BasicPokemonFilter, ChooseABasicPokemonText, DuelistDeckText, TRUE
	pop af
	ld c, a
	or a
	ret

DualBall_PlayerSelection:
	ldtx de, DualBallCoinText
	ld a, 2
	farcall Serial_TossCoinATimes
	call DualBall_SetUp
	ret z ; no heads
	jp ChooseCards

DualBall_AISelection:
	ldtx de, DualBallCoinText
	ld a, 2
	call TossCoinATimes
	call DualBall_SetUp
	ret z
	jp AIChooseCards

; ---- Friend Ball: a Pokemon with the type of one of the opponent's Pokemon

FriendBall_PlayerSelection:
	call CreateDeckCardList
	card_choice OpponentsTypeFilter, ChooseOpponentsTypeText, DuelistDeckText, TRUE
	ld c, 1
	jp ChooseCards

FriendBall_AISelection:
	call CreateDeckCardList
	card_choice .Filter, ChooseOpponentsTypeText, DuelistDeckText, TRUE
	ld c, 1
	jp AIChooseCards

; the computer only wants Pokemon that it can play
.Filter
	push af
	call OpponentsTypeFilter
	pop bc
	ret nc
	ld a, [wLoadedCard2Stage]
	cp BASIC + 1
	ret c
	ld a, b
	jp EvolvesFromAnyFilter

; ---- Wally's Training: evolve the arena Pokemon with a card from the deck

WallysTraining_Check:
	farcall EnergySearch_DeckCheck
	ldtx hl, NoCardsLeftInTheDeckText
	ret

WallysTraining_SetUp:
	call CreateDeckCardList
	card_choice EvolvesFromActiveFilter, ChooseEvolutionCardText, DuelistDeckText, TRUE
	ld c, 1
	ret

WallysTraining_PlayerSelection:
	call WallysTraining_SetUp
	jp ChooseCards

WallysTraining_AISelection:
	call WallysTraining_SetUp
	jp AIChooseCards

WallysTraining_EvolveEffect:
	ldh a, [hTempList]
	cp $ff
	jr z, .done
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ffa1], a
	inc a ; TRUE
	ld [wEvolvedFromDeck], a
	farcall RareCandy_EvolveEffect
	xor a
	ld [wEvolvedFromDeck], a
.done
	jp ShuffleDeckAfterSearch

; ---- TV Reporter: draw 3 cards, then discard 1

; the 3 cards are only drawn by the effect, but the player already sees them here
; because nothing can be chosen after that in a link duel
TvReporter_SetUp:
	call CreateHandCardList
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromDuelTempList
	; find the end of the list
	ld de, wDuelTempList
.find_end
	ld a, [de]
	cp $ff
	jr z, .found_end
	inc de
	jr .find_end
.found_end
	push de
	ld c, 3
	call GetCardsAtTopOfDeck
	pop de
	call CopyCardsToList
	card_choice AnyCardFilter, DrewCardsDiscardOneText, DuelistHandText, FALSE
	ld c, 1
	ret

TvReporter_PlayerSelection:
	call TvReporter_SetUp
	jp ChooseCards

TvReporter_AISelection:
	call TvReporter_SetUp
	ld hl, wDuelTempList
	farcall FindDuplicateCards
	jp nc, AddChosenCard
	ld c, 1
	jp AIChooseCards

TvReporter_DrawDiscardEffect:
	ld c, 3
	farcall DrawCardsFromDeck
	ldh a, [hTempList]
	cp $ff
	ret z
	call RemoveCardFromHand
	call PutCardInDiscardPile
	call IsPlayerTurn2
	ret c
	ldh a, [hTempList]
	ldtx hl, WasDiscardedText
	bank1call DisplayCardDetailScreen
	ret

; ---- Steven's Advice: draw a card for each of the opponent's Pokemon

StevensAdvice_HandDeckCheck:
	call GetHandSizeWithSupporter
	ldtx hl, TooManyCardsInHandText
	cp 7 + 1
	ccf
	ret c
	farcall EnergySearch_DeckCheck
	ldtx hl, NoCardsLeftInTheDeckText
	ret

StevensAdvice_DrawEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	farcall DrawNCardsEffect
	ret

; ---- Underground Expedition: 2 of the 4 cards at the bottom of the deck

UndergroundExpedition_SetUp:
	ld c, 4
	call GetCardsAtTopOfDeck
	; the bottom cards are the last ones of the deck
	ld a, DUELVARS_DECK_CARDS + DECK_SIZE
	sub c
	ld l, a
	ld de, wDuelTempList
	call CopyCardsToList
	card_choice AnyCardFilter, Choose2CardsForHandText, DuelistDeckText, FALSE
	ld c, 2
	ret

UndergroundExpedition_PlayerSelection:
	call UndergroundExpedition_SetUp
	call ChooseCards
	; choose the order of the other 2, if there are 2
	ld a, [wDuelTempList]
	cp $ff
	ret z
	ld a, [wDuelTempList + 1]
	cp $ff
	ret z
	ldtx hl, ChooseBottomCardText
	ld a, l
	ld [wCardChoiceText + 0], a
	ld a, h
	ld [wCardChoiceText + 1], a
	ld c, 1
	jp ChooseCards

UndergroundExpedition_AISelection:
	call UndergroundExpedition_SetUp
	; Pokemon and Energy cards first
	ld hl, PokemonOrEnergyFilter
	call SetCardFilter
	call AIChooseCards
	ld a, [wNumChosenCards]
	ld c, a
	ld a, 2
	sub c
	ret z
	ld c, a
	ld hl, AnyCardFilter
	call SetCardFilter
	jp AIChooseCards

SetCardFilter:
	ld a, l
	ld [wCardFilter + 0], a
	ld a, h
	ld [wCardFilter + 1], a
	ret

UndergroundExpedition_AddToHandEffect:
	ld hl, hTempList
	ld c, 2
.loop
	ld a, [hli]
	cp $ff
	ret z
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	dec c
	jr nz, .loop
	ld a, [hl]
	cp $ff
	ret z
	; card a goes to the bottom, below the other one
	ld b, a
	ldh a, [hWhoseTurn]
	ld h, a
	ld l, DUELVARS_DECK_CARDS + DECK_SIZE - 2
	ld a, [hli]
	cp b
	ret nz ; it's already there
	ld a, [hl]
	ld [hl], b
	dec l
	ld [hl], a
	ret

; ---- PokeNav: one of the 3 cards at the top of the deck, and the order of the others

; hTempList: the card to take (or $fe if none), then the others from the top down
Pokenav_SetUp:
	ld c, 3
	call GetCardsAtTopOfDeck
	ld de, wDuelTempList
	call CopyCardsToList
	card_choice PokemonOrEnergyFilter, ChoosePokemonOrEnergyText, DuelistDeckText, FALSE
	ld c, 1
	ret

; if no card was taken, fill its place in hTempList
Pokenav_FillFirstPlace:
	ld a, [wNumChosenCards]
	or a
	ret nz
	inc a
	ld [wNumChosenCards], a
	ld a, $fe
	ldh [hTempList + 0], a
	ld a, $ff
	ldh [hTempList + 1], a
	ret

Pokenav_PlayerSelection:
	call Pokenav_SetUp
	call ChooseCards
	call Pokenav_FillFirstPlace
	ld hl, AnyCardFilter
	call SetCardFilter
	ldtx hl, ChooseCardForTopText
	ld a, l
	ld [wCardChoiceText + 0], a
	ld a, h
	ld [wCardChoiceText + 1], a
.order
	ld a, [wDuelTempList]
	cp $ff
	ret z
	ld a, [wDuelTempList + 1]
	cp $ff
	jr z, .last_card
	ld c, 1
	call ChooseCards
	jr .order
.last_card
	ld a, [wDuelTempList]
	call AddChosenCard
	or a
	ret

Pokenav_AISelection:
	call Pokenav_SetUp
	call AIChooseCards
	call Pokenav_FillFirstPlace
	ld hl, AnyCardFilter
	call SetCardFilter
	ld c, 3
	jp AIChooseCards

Pokenav_ReorderDeckEffect:
	ldh a, [hTempList]
	ld [wDuelTempList + 0], a
	cp $fe
	jr z, .others
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	ld a, $ff
	ld [wDuelTempList + 1], a
	call ShowCardsToPlayer
.others
	ld hl, hTempList + 1
;	fallthrough

; put the cards of the list at hl on top of the deck. the first one ends up at the top
PutCardsOnTopOfDeck:
	ld c, 0
.take
	ld a, [hli]
	cp $ff
	jr z, .taken
	call SearchCardInDeckAndAddToHand
	inc c
	jr .take
.taken
	dec hl
	ld a, c
	or a
	ret z
.put_back
	dec hl
	ld a, [hl]
	call ReturnCardToDeck
	dec c
	jr nz, .put_back
	ret

; ---- Oracle: put 2 cards of the deck on top of it

Oracle_PlayerSelection:
	call CreateDeckCardList
	card_choice AnyCardFilter, Choose2CardsForTopText, DuelistDeckText, FALSE
	ld c, 2
	jp ChooseCards

; an Evolution card that it can use, then a basic Energy
Oracle_AISelection:
	call CreateDeckCardList
	card_choice EvolvesFromAnyFilter, Choose2CardsForTopText, DuelistDeckText, FALSE
	ld c, 1
	call AIChooseCards
	ld hl, BasicEnergyFilter
	call SetCardFilter
	ld c, 1
	jp AIChooseCards

Oracle_ReorderDeckEffect:
	; shuffling before taking them out is the same as shuffling the rest
	call ShuffleDeckAfterSearch
	ld hl, hTempList
	jr PutCardsOnTopOfDeck

; ---- Town Volunteers: 5 Pokemon and basic Energy from the discard pile to the deck

TownVolunteers_SetUp:
	call CreateDiscardPileCardList
	card_choice PokemonOrBasicEnergyFilter, Choose5PokemonOrEnergyText, PlayerDiscardPileText, FALSE
	ld c, 5
	ret

TownVolunteers_DiscardPileCheck:
	call TownVolunteers_SetUp
	call AnyCardPassesFilter
	ccf
	ldtx hl, NoPokemonOrEnergyInDiscardPileText
	ret

TownVolunteers_PlayerSelection:
	call TownVolunteers_SetUp
	jp ChooseCards

TownVolunteers_AISelection:
	call TownVolunteers_SetUp
	jp AIChooseCards

TownVolunteers_ReturnToDeckEffect:
	ld hl, hTempList
	ld de, wDuelTempList
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call MoveDiscardPileCardToHand
	call ReturnCardToDeck
	jr .loop
.done
	call ShowCardsToPlayer
	jp ShuffleDeckAfterSearch

; ---- Mr. Briney's Compassion: return a Pokemon that isn't an ex to the hand

MrBriney_PlayerSelection:
	farcall ScoopUp_PlayerSelection
	ret c
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	bank1call IsPokemonExCardID
	ret nc
	ldtx hl, CantChoosePokemonExText
	call DrawWideTextBox_WaitForInput
	jr MrBriney_PlayerSelection

; ---- Warp Point: the opponent switches, then the turn holder

; return carry if there are no Benched Pokemon at all
WarpPoint_BenchCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	or b
	cp 2 ; 1 | 1 = 1
	ldtx hl, EffectNoPokemonOnTheBenchText
	ret

; output:
;	[hTemp_ffa0] = the turn holder's choice, or $ff if they have no Bench
;	[hTempPlayAreaLocation_ffa1] = the opponent's choice, or $ff
WarpPoint_PlayerSelection:
	call WarpPoint_OpponentSelection
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	jr c, .done
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select ; must choose
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
.done
	or a
	ret

WarpPoint_AISelection:
	call WarpPoint_OpponentSelection
	ld a, [wAITrainerCardParameter]
	ldh [hTemp_ffa0], a
	ret

WarpPoint_OpponentSelection:
	ld a, $ff
	ldh [hTempPlayAreaLocation_ffa1], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ret c
	ldh a, [hTempCardIndex_ff9f]
	push af
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr z, .player_or_link
	cp DUELIST_TYPE_LINK_OPP
	jr z, .player_or_link
	call SwapTurn
	bank1call AIDoAction_ForcedSwitch
	call SwapTurn
	jr .done
.player_or_link
	farcall DuelistSelectForcedSwitch
.done
	pop af
	ldh [hTempCardIndex_ff9f], a
	; the computer's decision overwrote the effect commands of Warp Point
	call LoadNonPokemonCardEffectCommands
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

WarpPoint_SwitchEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	jr z, .turn_holder
	ld e, a
	call SwapTurn
	call SwapArenaWithBenchPokemon
	call SwapTurn
.turn_holder
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .done
	ld e, a
	call SwapArenaWithBenchPokemon
.done
	call ClearDamageReductionSubstatus2
	xor a
	ld [wDuelDisplayedScreen], a
	ret

; ---- Energy Switch: move a basic Energy to another Pokemon

; return carry if there's a single Pokemon, or no basic Energy attached
EnergySwitch_Check:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret c
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	bit CARD_LOCATION_PLAY_AREA_F, [hl]
	jr z, .next
	ld a, l
	push hl
	call BasicEnergyFilter
	pop hl
	ccf
	ret nc
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ldtx hl, NoBasicEnergyAttachedText
	scf
	ret

; output:
;	[hTemp_ffa0] = where it comes from
;	[hTempPlayAreaLocation_ffa1] = deck index of the Energy card
;	[hPlayAreaEffectTarget] = where it goes
EnergySwitch_PlayerSelection:
	ldtx hl, ChooseEnergyToMoveText
	call DrawWideTextBox_WaitForInput
.choose_energy
	farcall HandlePokemonAndEnergySelectionScreen
	ret c
	ldh a, [hTempPlayAreaLocation_ffa1]
	call BasicEnergyFilter
	jr c, .choose_target
	ldtx hl, OnlyBasicEnergyText
	call DrawWideTextBox_WaitForInput
	jr .choose_energy
.choose_target
	call EmptyScreen
	ldtx hl, ChoosePokemonToMoveEnergyToText
	call DrawWideTextBox_WaitForInput
.read_input
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ldh a, [hTemp_ffa0]
	cp b
	jr z, .read_input ; it has to be another Pokemon
	ld a, b
	ldh [hPlayAreaEffectTarget], a
	or a
	ret

; AIDecide_EnergySwitch already chose the card. it goes to the arena Pokemon
EnergySwitch_AISelection:
	ld a, [wAITrainerCardParameter]
	ldh [hTempPlayAreaLocation_ffa1], a
	call GetTurnDuelistVariable
	and $ff ^ CARD_LOCATION_PLAY_AREA
	ldh [hTemp_ffa0], a
	xor a ; PLAY_AREA_ARENA
	ldh [hPlayAreaEffectTarget], a
	ret

EnergySwitch_MoveEnergyEffect:
	ldh a, [hPlayAreaEffectTarget]
	ld e, a
	ldh a, [hTempPlayAreaLocation_ffa1]
	call AddCardToHand
	call PutHandCardInPlayArea
	call IsPlayerTurn2
	ret c
	ldh a, [hPlayAreaEffectTarget]
	farcall DrawPlayAreaScreenToShowChanges
	ret

; ---- Stadiums and Special Energy that change the rules of the duel

; Low Pressure System: Grass and Lightning Pokemon have 10 more HP. each Pokemon that has them
; is marked with HP_BONUS_F in its flags, so that its HP only changes when that changes.
; called whenever a card that matters enters or leaves play. preserves all registers.
UpdateHPBonuses::
	push af
	push bc
	push de
	push hl
	call HandlePrimalLock
	bank1call GetStadiumCardID
	cp16 LOW_PRESSURE_SYSTEM
	ld b, 0
	jr nz, .got_stadium
	inc b
.got_stadium
	call .UpdateTurnHolder
	call SwapTurn
	call .UpdateTurnHolder
	call SwapTurn
	pop hl
	pop de
	pop bc
	pop af
	ret

; b = 1 if Low Pressure System is in play
.UpdateTurnHolder
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	or a
	ret z ; no Pokemon yet, during the duel setup
	push af
	farcall DiscardDoubleRainbowEnergy
	pop af
	ld d, a
	ld e, PLAY_AREA_ARENA
.loop
	ld c, 0 ; 1 if it should have the bonus
	ld a, b
	or a
	jr z, .got_bonus
	ld a, e
	call GetPlayAreaCardColor
	call TranslateColorToWR ; Kecleon can have several types
	and WR_GRASS | WR_LIGHTNING
	jr z, .got_bonus
	inc c
.got_bonus
	ld a, DUELVARS_ARENA_CARD_HP
	add e
	call GetTurnDuelistVariable
	or a
	jr z, .next ; Knocked Out
	push de
	ld d, a ; HP
	push hl
	ld a, DUELVARS_ARENA_CARD_FLAGS
	add e
	ld l, a
	ld a, c
	or a
	jr z, .no_bonus
	bit HP_BONUS_F, [hl]
	set HP_BONUS_F, [hl]
	ld a, d
	jr nz, .set_hp
	add 10
	jr .set_hp
.no_bonus
	bit HP_BONUS_F, [hl]
	res HP_BONUS_F, [hl]
	ld a, d
	jr z, .set_hp
	sub 10
.set_hp
	pop hl
	ld [hl], a
	pop de
.next
	inc e
	dec d
	jr nz, .loop
	ret

; High Pressure System: Fire and Water Pokemon pay 1 less to retreat.
; a = Retreat Cost of the turn holder's Pokemon at [hTempPlayAreaLocation_ff9d]
ApplyHighPressureSystem::
	or a
	ret z
	push hl
	push de
	push bc
	ld c, a
	call .IsLevitating
	jr c, .free
	bank1call GetStadiumCardID
	cp16 HIGH_PRESSURE_SYSTEM
	jr nz, .done
	ldh a, [hTempPlayAreaLocation_ff9d]
	call GetPlayAreaCardColor
	call TranslateColorToWR
	and WR_FIRE | WR_WATER
	jr z, .done
	dec c
.done
	ld a, c
.got_cost
	pop bc
	pop de
	pop hl
	ret
.free
	xor a
	jr .got_cost

; Beldum's Levitate: carry if the Pokemon in wLoadedCard1 is that Beldum, with any Energy attached
.IsLevitating
	cp16_var wLoadedCard1ID, BELDUM_LV14
	jr nz, .not_levitating
	call IsToxicGasActive
	ccf
	ret nc
	ldh a, [hTempPlayAreaLocation_ff9d]
	or CARD_LOCATION_PLAY_AREA
	ld b, a
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop_cards
	ld a, [hl]
	cp b
	jr nz, .next_card
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_TRAINER
	jr nc, .next_card
	cp TYPE_ENERGY
	ccf
	ret c
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards
.not_levitating
	or a
	ret

; Magnetic Storm: return carry if the attacker (the opponent of the turn holder) is
; Psychic or Fighting, so that the turn holder's Resistance doesn't matter
IsResistanceIgnored::
	; Vaporeon's Aqua Sonic
	ld a, [wLoadedAttackEffectCommands + 0]
	cp LOW(VaporeonAquaSonicEffectCommands)
	jr nz, .check_stadium
	ld a, [wLoadedAttackEffectCommands + 1]
	cp HIGH(VaporeonAquaSonicEffectCommands)
	scf
	ret z
.check_stadium
	push de
	bank1call GetStadiumCardID
	cp16 MAGNETIC_STORM
	pop de
	jr nz, .no
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	call TranslateColorToWR
	and WR_PSYCHIC | WR_FIGHTING
	scf
	ret nz
.no
	or a
	ret

; return carry if the Energy card that the player chose, [hTempCardIndex_ff98], can't be
; attached to the Pokemon at [hTempPlayAreaLocation_ff9d], with the reason in hl
CheckCantAttachEnergy::
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ldh a, [hTempCardIndex_ff98]
;	fallthrough

; same, for the card with deck index a and the turn holder's Pokemon at b (PLAY_AREA_*).
; preserves bc
CheckEnergyCantBeAttachedTo:
	call GetCardIDFromDeckIndex
	cp16 MAGMA_ENERGY
	jr z, .magma_energy
	cp16 DOUBLE_RAINBOW_ENERGY
	jr z, .double_rainbow
	cp16 BOOST_ENERGY
	jr nz, .can_attach
	ld a, b
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	or a ; cp BASIC
	jr nz, .can_attach
	ldtx hl, OnlyToEvolvedPokemonText
	scf
	ret
.double_rainbow
	ldtx hl, OnlyToEvolvedNotExText
	push hl
	ld a, b
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	or a ; cp BASIC
	scf
	jr z, .got_result
	ld a, b
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	push bc
	call CheckPokemonExCardID
	pop bc
.got_result
	pop hl
	ret
.magma_energy
	ld a, b
	call IsTeamMagmaPokemon
	ldtx hl, OnlyToTeamMagmaPokemonText
	ccf
	ret
.can_attach
	or a
	ret

; Warp Energy: when the player attaches it from the hand to the arena Pokemon, choose the
; Benched Pokemon that replaces it.
; input: [hTemp_ffa0] = the Energy card, [hTempPlayAreaLocation_ffa1] = where it was attached
; output: [hWarpEnergyTarget] = PLAY_AREA_*, or $ff if there's no switch
WarpEnergy_PlayerSelection::
	ld a, $ff
	ldh [hWarpEnergyTarget], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a ; cp PLAY_AREA_ARENA
	ret nz
	ldh a, [hTemp_ffa0]
	call GetCardIDFromDeckIndex
	cp16 WARP_ENERGY
	ret nz
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	ret c
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hWarpEnergyTarget], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempPlayAreaLocation_ff9d], a
	ldh a, [hTemp_ffa0]
	ldh [hTempCardIndex_ff98], a
	ret

; ---- Eevee's Signs of Evolution: up to 3 cards that evolve from Eevee

EeveeSignsOfEvolution_PlayerSelection:
	call EeveeSignsOfEvolution_SetUp
	jp ChooseCards

EeveeSignsOfEvolution_AISelection:
	call EeveeSignsOfEvolution_SetUp
	jp AIChooseCards

EeveeSignsOfEvolution_SetUp:
	call CreateDeckCardList
	card_choice EvolvesFromEeveeFilter, ChooseUpTo3EeveeEvolutionsText, DuelistDeckText, TRUE
	ld c, 3
	ret

EvolvesFromEeveeFilter:
	call PokemonFilter
	ret nc
	ld a, [wLoadedCard2PreEvoName + 0]
	cp LOW(EeveeName_)
	jr nz, .no
	ld a, [wLoadedCard2PreEvoName + 1]
	cp HIGH(EeveeName_)
	scf
	ret z
.no
	or a
	ret

; ---- Poke-Bodies

; Fire Veil: if the Defending Pokemon has it and was just damaged by an attack,
; the Attacking Pokemon (the turn holder's) is now Burned
HandleFireVeil::
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z
	ld_de_var wTempNonTurnDuelistCardID
	cp16 GROWLITHE
	jr z, .fire_veil
	cp16 ARCANINE_LV45
	ret nz
.fire_veil
	call IsToxicGasActive
	ret c
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	or a
	ret z ; Knocked Out
	ld l, DUELVARS_ARENA_CARD_STATUS
	bit BURNED_F, [hl]
	ret nz
	set BURNED_F, [hl]
	ld l, DUELVARS_ARENA_CARD
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, wLoadedCard2Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	bank1call DrawDuelHUDs
	ldtx hl, IsNowBurnedByFireVeilText
	jp DrawWideTextBox_WaitForInput

; ---- Primal Lock, Primal Veil and Super Suction Cups

; return carry if the turn holder has Aerodactyl ex in play and its Primal Lock is on
IsPrimalLockActive:
	ld de, AERODACTYL_EX
	call CountTurnDuelistPokemonWithID
	ret nc
	call IsToxicGasActive
	ccf
	ret

; discard the Pokemon Tools attached to the Pokemon of the opponent of Aerodactyl ex
HandlePrimalLock:
	call .TurnHolder
	call SwapTurn
	call .TurnHolder
	jp SwapTurn

.TurnHolder
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	or a
	ret z ; no Pokemon yet, during the duel setup
	push af
	call SwapTurn
	call IsPrimalLockActive
	call SwapTurn
	pop de ; d = number of Pokemon in play. doesn't change carry
	ret nc
	ld e, PLAY_AREA_ARENA
.loop
	bank1call GetAttachedTool
	jr nc, .next
	push de
	call PutCardInDiscardPile
	pop de
.next
	inc e
	dec d
	jr nz, .loop
	ret

; return carry, with a message in hl, if any player's Active Pokemon is Armaldo
; and its Primal Veil is on
IsPrimalVeilActive::
	push de
	ld de, ARMALDO
	call IsActivePokemon
	jr c, .found
	call SwapTurn
	call IsActivePokemon
	call SwapTurn
.found
	pop de
	ret nc
	call IsToxicGasActive
	ccf
	ldtx hl, CantPlaySupportersDueToPrimalVeilText
	ret

; return carry, with a message in hl, if the opponent's Active Pokemon is Cradily
; and its Super Suction Cups are on
IsSuperSuctionCupsActive::
	push de
	ld de, CRADILY
	call SwapTurn
	call IsActivePokemon
	call SwapTurn
	pop de
	ret nc
	call IsToxicGasActive
	ccf
	ldtx hl, UnableToRetreatDueToSuperSuctionCupsText
	ret

; return carry if the turn holder's Active Pokemon has the ID de. preserves de
IsActivePokemon:
	push bc
	push de
	ld b, d
	ld c, e
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	call CompareDEtoBC
	pop de
	pop bc
	scf
	ret z
	ccf
	ret

; ---- Pokemon-ex

; returns carry if card ID de is a Pokemon-ex. preserves all other registers
CheckPokemonExCardID::
	push hl
	push bc
	ld hl, PokemonExCardIDs
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .done ; nc
	call CompareDEtoBC
	jr nz, .loop
	scf
.done
	pop bc
	pop hl
	ret

PokemonExCardIDs:
	dw CHANSEY_EX
	dw MUK_EX
	dw ELECTABUZZ_EX
	dw HITMONCHAN_EX
	dw LAPRAS_EX
	dw MEWTWO_EX
	dw SCYTHER_EX
	dw SNEASEL_EX
	dw AGGRON_EX
	dw GARDEVOIR_EX
	dw RAICHU_EX
	dw MAGMAR_EX
	dw KABUTOPS_EX
	dw AERODACTYL_EX
	dw TYPHLOSION_EX
	dw WAILORD_EX
	dw BLAZIKEN_EX
	dw SWAMPERT_EX
	dw SCEPTILE_EX
	dw SUICUNE_EX
	dw RAYQUAZA_EX
	dw 0 ; end

; ---- Team Assembly and Influence: put Pokemon from the deck onto the Bench

ShuffleDeckAfterSearch:
	farcall ShuffleCardsInDeck
	ret

CheckDeckAndBenchSpace:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE
	ccf
	ldtx hl, NoCardsLeftInTheDeckText
	ret c
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON
	ccf
	ldtx hl, NoSpaceOnTheBenchText
	ret

; output: c = number of free spaces on the Bench
GetBenchSpace:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld a, MAX_PLAY_AREA_POKEMON
	sub [hl]
	ld c, a
	ret

TeamAssembly_SetUp:
	call CreateDeckCardList
	card_choice TeamAssemblyFilter, ChoosePokemonForTheBenchText, DuelistDeckText, TRUE
	jr GetBenchSpace

TeamAssembly_PlayerSelection:
	call TeamAssembly_SetUp
	jp ChooseCards

; the computer keeps one space free
TeamAssembly_AISelection:
	call TeamAssembly_SetUp
	dec c
	jp nz, AIChooseCards
	inc c
	jp AIChooseCards

TeamAssemblyFilter:
	call BasicPokemonFilter
	ret c
	ld hl, .IDs
	jr LoadedCard2IDFilter

.IDs
	dw OMANYTE
	dw KABUTO
	dw 0 ; end

Influence_SetUp:
	call CreateDeckCardList
	card_choice InfluenceFilter, ChooseUpTo2FossilPokemonText, DuelistDeckText, TRUE
	call GetBenchSpace
	cp 2
	ret c
	ld c, 2
	ret

Influence_PlayerSelection:
	call Influence_SetUp
	jp ChooseCards

Influence_AISelection:
	call Influence_SetUp
	jp AIChooseCards

InfluenceFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, .IDs
	jr LoadedCard2IDFilter

.IDs
	dw OMANYTE
	dw KABUTO
	dw LILEEP_LV22
	dw LILEEP_LV24
	dw ANORITH_LV24
	dw ANORITH_LV26
	dw 0 ; end

; return carry if the ID of the card in buffer 2 is in the list at hl
LoadedCard2IDFilter:
	ld a, [wLoadedCard2ID + 0]
	ld e, a
	ld a, [wLoadedCard2ID + 1]
	ld d, a
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	ret z ; nc
	call CompareDEtoBC
	jr nz, .loop
	scf
	ret

; put the Pokemon in hTempList from the deck onto the Bench, as Basic Pokemon even if
; they aren't, and shuffle the deck
PutChosenCardsOnBenchEffect:
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	push hl
	push af
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	ld [hl], BASIC
	call IsPlayerTurn2
	jr c, .skip_show_card
	pop af
	push af
	ldtx hl, PlacedOnTheBenchText
	bank1call DisplayCardDetailScreen
.skip_show_card
	pop af
	pop hl
	jr .loop
.done
	jp ShuffleDeckAfterSearch

; ---- Anorith's Fast Evolution: any Evolution card

FastEvolution_SetUp:
	call CreateDeckCardList
	card_choice EvolutionCardFilter, ChooseEvolutionCardText, DuelistDeckText, TRUE
	ld c, 1
	ret

FastEvolution_PlayerSelection:
	call FastEvolution_SetUp
	jp ChooseCards

; the computer looks for a card that evolves one of its Pokemon first
FastEvolution_AISelection:
	call FastEvolution_SetUp
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .any
	push hl
	push af
	call .EvolvesAnyPokemon
	pop bc
	pop hl
	jr nc, .loop
	ld a, b
	jp AddChosenCard
.any
	ld c, 1
	jp AIChooseCards

.EvolvesAnyPokemon
	push af
	call EvolutionCardFilter
	pop bc
	ret nc
	ld d, b
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld e, PLAY_AREA_ARENA
.loop_play_area
	push bc
	push de
	call CheckIfCanEvolveInto
	pop de
	pop bc
	ccf
	ret c
	inc e
	dec c
	jr nz, .loop_play_area
	ret ; nc

EvolutionCardFilter:
	call PokemonFilter
	ret nc
	ld a, [wLoadedCard2Stage]
	cp STAGE1
	ccf
	ret

; ---- Pull Down and Time Spiral: remove the highest Stage card of Evolved Pokemon

CheckOpponentHasEvolvedPokemon:
	call SwapTurn
	farcall CheckIfTurnDuelistHasEvolvedCards
	call SwapTurn
	ldtx hl, ThereAreNoStage1PokemonText
	ret

; remove the highest Stage card of the turn holder's Pokemon at PLAY_AREA_* a.
; output: e = deck index of that card, which still has to be put somewhere.
;         carry if the Pokemon isn't Evolved or can't be affected
DevolvePokemon:
	ldh [hTempPlayAreaLocation_ff9d], a
	or a ; cp PLAY_AREA_ARENA
	jr nz, .can_affect
	farcall HandleNoDamageOrEffect
	ret c
.can_affect
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	or a ; cp BASIC
	scf
	ret z
	bank1call GetCardOneStageBelow
	ld a, d
	cp $ff
	scf
	ret z
	farcall PrintDevolvedCardNameAndLevelText
	ld a, d
	farcall UpdateDevolvedCardHPAndStage
	farcall ResetDevolvedCardStatus
; a Pokemon put into play by Team Assembly or Influence is a Basic Pokemon again
	push de
	ld a, CARD_LOCATION_DISCARD_PILE
	call .MoveRemovedCard ; so that it isn't counted
	bank1call GetCardOneStageBelow
	jr c, .got_stage
	ld a, d
	cp $ff
	jr nz, .got_stage
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	ld [hl], BASIC
.got_stage
	pop de
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
	ret

.MoveRemovedCard
	ld b, a
	ld a, e
	call GetTurnDuelistVariable
	ld [hl], b
	ret

PullDown_DevolveEffect:
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop
	push bc
	ld a, b
	call DevolvePokemon
	jr c, .next
	ld a, e
	call AddCardToHand
	ldh a, [hTempPlayAreaLocation_ff9d]
	call PrintPlayAreaCardKnockedOutIfNoHP
.next
	pop bc
	inc b
	dec c
	jr nz, .loop
	jp SwapTurn

; choose an Evolved Pokemon of the opponent. return carry if cancelled
TimeSpiral_PlayerSelection:
	ldtx hl, ChooseEvolvedPokemonText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	farcall HandleEvolvedCardSelection
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

TimeSpiral_AISelection:
	call SwapTurn
	farcall FindFirstNonBasicCardInPlayArea
	call SwapTurn
	ldh [hTemp_ffa0], a
	ret

TimeSpiral_DevolveEffect:
	ldtx de, TimeSpiralCoinText
	ld a, 1
	farcall TossCoinATimes_BankB
	or a
	ret z ; tails
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call DevolvePokemon
	jr c, .done
	ld a, e
	call ReturnCardToDeck
	ldh a, [hTempPlayAreaLocation_ff9d]
	call PrintPlayAreaCardKnockedOutIfNoHP
	call ShuffleDeckAfterSearch
.done
	jp SwapTurn

; ---- damage and healing

Hydrocannon_AIEffect:
	call Hydrocannon_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

; +20 for each Water Energy that isn't needed to pay the cost (2 Colorless), up to +40
Hydrocannon_DamageBoostEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	sub 2
	ret c
	ld b, a ; Energy left after paying
	ld a, [wAttachedEnergies + WATER]
	cp b
	jr c, .got_amount
	ld a, b
.got_amount
	cp 2
	jr c, .not_capped
	ld a, 2
.not_capped
	add a
	call ATimes10
	jp AddToDamage

Hydrocutter_GetNumberOfCoins:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	cp 3
	ret c
	ld a, 3
	ret

Hydrocutter_AIEffect:
	call Hydrocutter_GetNumberOfCoins
	add a
	add a
	call ATimes10
	ld e, a ; maximum
	ld d, 0
	srl a ; average
	farcall SetExpectedAIDamage
	ret

Hydrocutter_MultiplierEffect:
	ld hl, 40
	call LoadTxRam3
	call Hydrocutter_GetNumberOfCoins
	ldtx de, DamageCheckIfHeadsXDamageText
	farcall TossCoinATimes_BankB
	add a
	add a
	call ATimes10
	farcall SetDefiniteDamage
	ret

SpiralDrain_HealEffect:
	ld de, 20
	farcall ApplyAndAnimateHPRecovery
	ret

; ---- Cradily's Lure Poison

; output: [hTemp_ffa0] = Benched Pokemon to switch the Defending Pokemon with, or $ff
LurePoison_PlayerSelection:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ccf
	ret nc ; no Benched Pokemon
	ldtx hl, MaySwitchDefendingPokemonText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	call SwapTurn
	ccf
	ret nc ; B was pressed: don't switch
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	or a
	ret

; bring out the Benched Pokemon with the least HP if it has less than the Active one
LurePoison_AISelection:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ret c
	farcall AIFindTargetForBenchAttack
	ld b, a
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	ld c, a
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp c
	ret c
	ret z
	ld a, b
	ldh [hTemp_ffa0], a
	ret

LurePoison_SwitchAndPoisonEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .poison
	ld e, a
	push de
	farcall HandleNoDamageOrEffect
	pop de
	ret c
	call SwapTurn
	call SwapArenaWithBenchPokemon
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld_var_de wTempNonTurnDuelistCardID
	call SwapTurn
	xor a
	ld [wNoDamageOrEffect], a ; that was about the other Pokemon
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
.poison
	farcall PoisonEffect
	ret

; ---- the rest of EX Ruby & Sapphire

MegaThrow_AIEffect:
	call MegaThrow_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

; +40 against a Pokemon-ex
MegaThrow_DamageBoostEffect:
	ld_de_var wTempNonTurnDuelistCardID
	call CheckPokemonExCardID
	ret nc
	ld a, 40
	jp AddToDamage

CantRetreatEffect:
	ld a, SUBSTATUS2_ACID
	farcall ApplySubstatus2ToDefendingCard
	ret

TearyEyesEffect:
	ld a, SUBSTATUS1_REDUCE_BY_10
	farcall ApplySubstatus1ToAttackingCard
	ret

; on heads, discard a card at random from the opponent's hand
DiscardRandomCardFromHandEffect:
	ldtx de, IfHeadsDiscardFromHandText
	ld a, 1
	farcall TossCoinATimes_BankB
	or a
	ret z ; tails
	call SwapTurn
	call CreateHandCardList
	jr c, .done ; no cards in hand
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	call Random
	ld e, a
	ld d, 0
	ld hl, wDuelTempList
	add hl, de
	ld a, [hl]
	push af
	call RemoveCardFromHand
	call PutCardInDiscardPile
	pop af
	ldtx hl, WasDiscardedText
	bank1call DisplayCardDetailScreen
.done
	jp SwapTurn

; ---- Pelipper: Stockpile makes Spit Up and Swallow do 40 more damage next turn

StockpileEffect:
	ld a, SUBSTATUS1_NEXT_TURN_STOCKPILE
	farcall ApplySubstatus1ToAttackingCard
	ret

SpitUp_AIEffect:
	call SpitUp_DamageEffect
	farcall SetDefiniteAIDamage
	ret

Swallow_AIEffect:
	call Swallow_DamageEffect
	farcall SetDefiniteAIDamage
	ret

SpitUp_DamageEffect:
Swallow_DamageEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetTurnDuelistVariable
	bit SUBSTATUS3_STOCKPILE_F, [hl]
	ret z
	ld a, 40
	jp AddToDamage

Swallow_HealEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	ld d, [hl]
	ld e, a
	or d
	ret z
	farcall ApplyAndAnimateHPRecovery
	ret

; ---- Sharpedo's Dark Slash

; output: [hTemp_ffa0] = a Darkness Energy attached to the turn holder's Active Pokemon, or $ff.
;         carry if there's none
DarkSlash_FindEnergy:
	ld b, CARD_LOCATION_ARENA
	ld de, DARKNESS_ENERGY
	farcall FindCardOrRainbowEnergyInLocation
	jr nc, .found
	ld a, $ff
.found
	ldh [hTemp_ffa0], a
	ret

DarkSlash_PlayerSelection:
	call DarkSlash_FindEnergy
	ccf
	ret nc ; no Darkness Energy
	ldtx hl, DiscardDarknessEnergyText
	call YesOrNoMenuWithText
	ret nc ; Yes
	ld a, $ff
	ldh [hTemp_ffa0], a
	or a
	ret

; only discard to Knock Out the Defending Pokemon
DarkSlash_AISelection:
	call DarkSlash_FindEnergy
	ret c
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 40 + 1
	jr c, .dont_discard
	cp 70 + 1
	ret c
.dont_discard
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

DarkSlash_DamageBoostEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	ld a, 30
	jp AddToDamage

DarkSlash_DiscardEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	jp PutCardInDiscardPile

Lunge50_AIEffect:
	ld a, 50 / 2
	lb de, 0, 50
	farcall SetExpectedAIDamage
	ret

; ---- Delcatty

EnergyCall_SetUp:
	farcall CreateEnergyCardListFromDiscardPile_AllEnergy
	jr nc, .got_list
	ld a, $ff
	ldh [hTempList], a
	scf
	ret
.got_list
	card_choice AnyCardFilter, ChooseEnergyToAttachText, DuelistDiscardPileText, FALSE
	ld c, 1
	or a
	ret

EnergyCall_PlayerSelection:
	call EnergyCall_SetUp
	ccf
	ret nc ; no Energy in the discard pile
	jp ChooseCards

EnergyCall_AISelection:
	call EnergyCall_SetUp
	ret c
	jp AIChooseCards

EnergyCall_AttachEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	ldh a, [hTempList]
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	ret

Cannonball_AIEffect:
	call Cannonball_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

; +10 for each Energy that isn't needed to pay the cost (2 Colorless)
Cannonball_DamageBoostEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	sub 2
	ret c
	call ATimes10
	jp AddToDamage

; ---- Kirlia's Removal Beam. output: [hTemp_ffa0] = Energy to discard, or $ff

RemovalBeam_PlayerSelection:
	call RemovalBeam_TossCoin
	ret nc
	farcall GolduckHyperBeam_PlayerSelectEffect
	ret

RemovalBeam_AISelection:
	call RemovalBeam_TossCoin
	ret nc
	farcall GolduckHyperBeam_AISelectEffect
	ret

; return carry if heads
RemovalBeam_TossCoin:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ldtx de, IfHeadsDiscardEnergyText
	ld a, 1
	farcall Serial_TossCoinATimes
	cp 1
	ccf
	ret

; ---- Link Blast

LinkBlast_AIEffect:
	call LinkBlast_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 10 damage (30 for Kirlia) if the amounts of Energy of the two Active Pokemon are different
LinkBlast_DamageEffect:
	ld a, 10
	jr LinkBlast_Damage

LinkBlast30_AIEffect:
	call LinkBlast30_DamageEffect
	farcall SetDefiniteAIDamage
	ret

LinkBlast30_DamageEffect:
	ld a, 30
;	fallthrough

LinkBlast_Damage:
	push af
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	push af
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call SwapTurn
	pop af
	ld hl, wTotalAttachedEnergies
	cp [hl]
	jr z, .same_amount
	pop af
	farcall SetDefiniteDamage
	ret
.same_amount
	pop af
	ret

; ---- Skitty's Plus Energy

PlusEnergy_SetUp:
	call CreateHandCardList
	card_choice BasicEnergyFilter, ChooseBasicEnergyText, DuelistHandText, TRUE
	ld c, 1
	ret

; return carry if there's no basic Energy in hand
PlusEnergy_CheckHand::
	call CreateHandCardList
	ldtx hl, NoBasicEnergyInHandText
	ret c
	call PlusEnergy_SetUp
	call AnyCardPassesFilter
	ldtx hl, NoBasicEnergyInHandText
	ccf
	ret

; output: [hTemp_ffa0] = Energy, [hTempPlayAreaLocation_ffa1] = Pokemon. carry if cancelled
PlusEnergy_PlayerSelection:
	call PlusEnergy_SetUp
	call ChooseCards
	ldh a, [hTemp_ffa0]
	cp $ff
	scf
	ret z
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret

PlusEnergy_AISelection:
	ld a, [wSelectedAttack]
	push af
	farcall AIProcessButDontPlayEnergy_SkipEvolution
	ldh a, [hTempPlayAreaLocation_ff9d]
	jr c, .got_pokemon
	xor a ; PLAY_AREA_ARENA
.got_pokemon
	ld b, a
	pop af
	ld [wSelectedAttack], a
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ld a, b
	push af
	call PlusEnergy_SetUp
	call AIChooseCards
	pop af
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

PlusEnergy_AttachEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	ld b, a
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ld a, b
	call PutHandCardInPlayArea
	ldh a, [hTemp_ffa0]
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	ret

; ---- Poke-Bodies

; a Pokemon got an Energy card from the hand: Natural Cure removes its Special Conditions,
; and Natural Remedy 1 damage counter
; input: a = deck index of the Energy, [hTempPlayAreaLocation_ff9d] = the Pokemon
HandleNaturalCureAndRemedy::
	call UpdateHPBonuses ; Kecleon's type may be different
	farcall HandleIslandCave
	call GetCardIDFromDeckIndex
	ld b, d
	ld c, e ; bc = ID of the Energy
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld hl, .Pokemon
.loop
	ld a, [hli]
	or [hl]
	ret z ; end of the list
	dec hl
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next
	cp d
	jr nz, .next
	ld a, [hli]
	cp c
	ret nz ; another type of Energy
	ld a, [hl]
	cp b
	ret nz
	call IsToxicGasActive
	ret c
	cp16 SWAMPERT_LV46
	jr z, .natural_remedy
	ldh a, [hTempPlayAreaLocation_ff9d]
	or a ; cp PLAY_AREA_ARENA
	ret nz
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	or a
	ret z
	ld [hl], NO_STATUS
	ldtx hl, NaturalCureText
.print
	push hl
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	pop hl
	jp DrawWideTextBox_WaitForInput
.next
	inc hl
	inc hl
	jr .loop

.natural_remedy
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	ret z ; not damaged
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add 10
	ld [hl], a
	ldtx hl, NaturalRemedyText
	jr .print

.Pokemon ; and the type of Energy it needs
	dw COMBUSKEN_LV29, FIRE_ENERGY
	dw GROVYLE_LV27, GRASS_ENERGY
	dw MARSHTOMP_LV28, WATER_ENERGY
	dw SWAMPERT_LV46, WATER_ENERGY
	dw 0 ; end

; ---- EX Sandstorm

; ---- Quilava's Burning Claw. [hTemp_ffa0] = Fire Energy to discard, or $ff

; return carry if there's no Fire Energy attached
BurningClaw_FindEnergy:
	ld b, CARD_LOCATION_ARENA
	ld de, FIRE_ENERGY
	farcall FindCardOrRainbowEnergyInLocation
	jr nc, .found
	ld a, $ff
.found
	ldh [hTemp_ffa0], a
	ret

BurningClaw_PlayerSelection:
	call BurningClaw_FindEnergy
	ccf
	ret nc
	ldtx hl, DiscardFireEnergyToBurnText
	call YesOrNoMenuWithText
	ret nc ; Yes
	ld a, $ff
	ldh [hTemp_ffa0], a
	or a
	ret

; discard if there's Energy to spare, and the Defending Pokemon will still
; be there and isn't Burned yet
BurningClaw_AISelection:
	call BurningClaw_FindEnergy
	ret c
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and BURNED
	jr nz, .dont_discard
	ld l, DUELVARS_ARENA_CARD_HP
	ld a, [hl]
	cp 40 + 1
	jr c, .dont_discard
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	cp 3 + 1
	ret nc
.dont_discard
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

BurningClaw_BurnEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	farcall BurnEffect
	ret

; ---- Typhlosion ex

RingOfFireEffect:
	farcall BurnEffect
	jp CantRetreatEffect

; choose 1 Energy card attached to the Active Pokemon to discard
DiscardAnyEnergy_SetUp:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	card_choice AnyCardFilter, ChooseEnergyToDiscardText, EnergyCardsText, FALSE
	ld c, 1
	ret

DiscardAnyEnergy_PlayerSelection:
	call DiscardAnyEnergy_SetUp
	call ChooseCards
	or a
	ret

DiscardAnyEnergy_AISelection:
	call DiscardAnyEnergy_SetUp
	jp AIChooseCards

; ---- Baltoy's Rapid Spin
; [hTemp_ffa0] = the turn holder's choice, [hTempPlayAreaLocation_ffa1] = the opponent's.
; $ff if that player has no Bench

RapidSpin_PlayerSelection:
	call RapidSpin_OpponentSelection
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	ccf
	ret nc
	farcall Teleport_PlayerSelectEffect
	or a
	ret

RapidSpin_AISelection:
	ld a, [wSelectedAttack]
	push af
	farcall AIDecideBenchPokemonToSwitchTo
	jr nc, .got_pokemon
	ld a, $ff ; no Bench
.got_pokemon
	ldh [hTemp_ffa0], a
	pop af
	ld [wSelectedAttack], a
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ret

RapidSpin_OpponentSelection:
	ldh a, [hTemp_ffa0]
	push af
	ld a, $ff
	ldh [hTempPlayAreaLocation_ffa1], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	jr c, .done
	farcall DuelistSelectForcedSwitch
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
.done
	pop af
	ldh [hTemp_ffa0], a
	or a
	ret

RapidSpin_SwitchEffect:
	; Strikes Back and similar Bodies hit Baltoy, not the Pokemon that replaces it
	; (bank1call because it calls a bank 1 function directly)
	bank1call HandleStrikesBack_AgainstResidualAttack
	xor a
	ld [wDealtDamage], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	farcall HandleSwitchDefendingPokemonEffect
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	or a
	ret z ; Baltoy was Knocked Out
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	ld e, a
	call SwapArenaWithBenchPokemon
	xor a
	ld [wDuelDisplayedScreen], a
	ret

; ---- Shroomish's Growth Spurt

; return carry if there's no Grass Energy card in hand
; output: a = its deck index
GrowthSpurt_CheckHand::
	call CreateHandCardList
	jr c, .none
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .none
	ld b, a
	call GetCardIDFromDeckIndex
	cp16 GRASS_ENERGY
	jr nz, .loop
	ld a, b
	or a
	ret
.none
	ldtx hl, NoGrassEnergyInHandText
	scf
	ret

GrowthSpurt_AttachEffect:
	call GrowthSpurt_CheckHand
	ret c
	push af
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	ret

RazorWind60_AIEffect:
	ld a, 60 / 2
	lb de, 0, 60
	farcall SetExpectedAIDamage
	ret

; ---- Shiftry

; [hPlayAreaEffectTarget] = the Energy card to return
FanAway_Check:
	farcall OncePerTurnPower_Check
	ret c
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	ldtx hl, NoEnergyOnDefendingPokemonText
	ret

FanAway_ReturnEnergyEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ldtx de, IfHeadsReturnEnergyText
	call TossCoin
	ldh [hAIPkmnPowerEffectParam], a
	ret nc
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .got_energy
; player
	ldh a, [hTemp_ffa0]
	push af
	farcall GolduckHyperBeam_PlayerSelectEffect
	ldh a, [hTemp_ffa0]
	ldh [hPlayAreaEffectTarget], a
	ld b, a
	pop af
	ldh [hTemp_ffa0], a
	ld a, b
	call SerialSend8Bytes
	jr .got_energy
.link_opp
	call SerialRecv8Bytes
	ldh [hPlayAreaEffectTarget], a
.got_energy
	ldh a, [hPlayAreaEffectTarget]
	call SwapTurn
	call AddCardToHand
	call SwapTurn
	ldtx hl, WasReturnedToHandText
	bank1call DisplayCardDetailScreen
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

LightTouchThrow_AIEffect:
	call LightTouchThrow_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 80 minus 10 for each Energy attached to the Defending Pokemon
LightTouchThrow_DamageEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call SwapTurn
	ld a, [wTotalAttachedEnergies]
	cp 8
	jr c, .got_energy
	ld a, 8
.got_energy
	call ATimes10
	ld b, a
	ld a, 80
	sub b
	farcall SetDefiniteDamage
	ret

; ---- Xatu

XatuHealingWind_Check:
	farcall OncePerTurnPower_Check
	ret c
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret nz
	ldtx hl, NoDamageCountersOnActiveText
	scf
	ret

XatuHealingWind_HealEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add 10
	ld [hl], a
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	ldtx hl, HealingWindHealText
	call DrawWideTextBox_WaitForInput
	call ExchangeRNG
	ret

Psyimpact_AIEffect:
	ld a, 10
	lb de, 10, 10
	farcall SetExpectedAIDamage
	ret

Psyimpact_DamageCountersEffect:
	ld c, FALSE
	jr PutDamageCounterOnOpponentsPokemon

PainAmplifier_DamageCountersEffect:
	ld c, TRUE
;	fallthrough

; 1 damage counter on each of the opponent's Pokemon, or if c = TRUE, only on those
; that already have some.
PutDamageCounterOnOpponentsPokemon:
	push bc
	farcall HandleNoDamageOrEffect
	pop bc
	ld e, PLAY_AREA_ARENA
	jr nc, .start
	inc e ; the Active Pokemon is protected
.start
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld d, a
.loop
	ld a, e
	cp d
	jr nc, .done
	push de
	push bc
	ld a, c
	or a ; FALSE
	jr z, .put_counter
	push de
	call GetCardDamageAndMaxHP
	pop de
	or a
	jr z, .next
.put_counter
	call PutDamageCounterOnPokemon
.next
	pop bc
	pop de
	inc e
	jr .loop
.done
	jp SwapTurn

; put 1 damage counter on the turn holder's Pokemon at e (PLAY_AREA_*).
; these are damage counters, not damage, so nothing modifies them
PutDamageCounterOnPokemon:
	ld c, 1
; same, with c damage counters
PutDamageCountersOnPokemon:
	push bc
	call .TryPutCounters
	pop bc
	ret

.TryPutCounters
	ld a, ATK_ANIM_BENCH_HIT
	ld [wLoadedAttackAnimation], a
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	or a
	ret z ; already Knocked Out
	push hl
	ld a, e
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ld b, e
	call GetCardIDFromDeckIndex
	ld_var_de wTempNonTurnDuelistCardID
	pop hl
	; Protective Dust also works on the Bench
	cp16 DUSTOX
	jr nz, .put_counter
	call IsToxicGasActive
	ret nc
.put_counter
	push hl
	ld hl, sp+4 ; the saved bc
	ld a, [hl]
	pop hl
	call ATimes10
	ld e, a
	ld d, 0
	ld c, 0
	push hl
	bank1call PlayAttackAnimation_DealAttackDamageSimple
	pop hl
	jp PrintKnockedOutIfHLZero

SandSwirlEffect:
	farcall Damage20Effect
	jp CantRetreatEffect

FearowRend_AIEffect:
	call FearowRend_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

FearowRend_DamageBoostEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	call SwapTurn
	or a
	ret z
	ld a, 20
	jp AddToDamage

; ---- Poke-Bodies that react to damage

; for damage done to a Pokemon in the play area by an attack's effect.
; the turn holder is the player with the damaged Pokemon.
; output: a = damage to do back, also in [wStrikeBackDamage], or 0
GetStrikeBackDamage_PlayArea::
	ld a, [wTempPlayAreaLocation_cceb]
	or a ; cp PLAY_AREA_ARENA
	jr nz, .bench
	; if the attack isn't RESIDUAL, the Active Pokemon strikes back after it
	ld a, [wLoadedAttackCategory]
	and RESIDUAL
	jr z, .none
	call SwapTurn
	call GetStrikeBackDamage
	jp SwapTurn
.bench
	; nothing strikes back from the Bench
.none
	xor a
	ld [wStrikeBackDamage], a
	ret

; the same for the Active Pokemon, after an attack. the turn holder is the attacker.
; this is also where Poison Payback happens
GetStrikeBackDamage::
	call HandlePoisonPayback
;	fallthrough

GetStrikeBackDamageAmount:
	push hl
	push de
	push bc
	ld_de_var wTempNonTurnDuelistCardID
	ld hl, .StrikeBackCards
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .got_damage
	call CompareDEtoBC
	ld a, [hli]
	jr nz, .loop
.got_damage
	ld [wStrikeBackDamage], a
	pop bc
	pop de
	pop hl
	ret

.StrikeBackCards
	dwb CLAW_FOSSIL, 10
	dwb CARVANHA, 10
	dwb SHARPEDO, 20
	dw 0 ; end

; Poison Payback (Cacnea and Cacturne): the Attacking Pokemon is now Poisoned.
; turn holder = attacker. preserves all registers except af
HandlePoisonPayback:
	push hl
	push de
	push bc
	call .Handle
	pop bc
	pop de
	pop hl
	ret

.Handle
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z
	ld_de_var wTempNonTurnDuelistCardID
	cp16 CACNEA_LV12
	jr z, .has_body
	cp16 CACTURNE
	ret nz
.has_body
	call IsToxicGasActive
	ret c
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	or a
	ret z ; the attacker was Knocked Out
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 ZANGOOSE ; Poison Resistance
	ret z
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	bit POISONED_F, a
	ret nz
	and CNF_SLP_PRZ | BURNED
	or POISONED
	ld [hl], a
	ldtx hl, PoisonPaybackText
	jp DrawWideTextBox_WaitForInput

; ---- EX Sandstorm, part 2

EnergyCrush_AIEffect:
	call EnergyCrush_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; +10 for each Energy attached to all of the opponent's Pokemon
EnergyCrush_DamageEffect:
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld d, a
	lb bc, 0, PLAY_AREA_ARENA ; b = total
.loop
	push bc
	push de
	ld e, c
	call GetPlayAreaCardAttachedEnergies
	pop de
	pop bc
	ld a, [wTotalAttachedEnergies]
	add b
	ld b, a
	inc c
	dec d
	jr nz, .loop
	call SwapTurn
	ld a, b
	cp 23
	jr c, .got_energy
	ld a, 23 ; the most that fits in a byte
.got_energy
	or a
	ret z
	call ATimes10
	jp AddToDamage

UltraEnergySource_AIEffect:
	call UltraEnergySource_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 10 times the basic Energy cards attached to both Active Pokemon
UltraEnergySource_DamageEffect:
	ld c, 0
	call .Count
	call SwapTurn
	call .Count
	call SwapTurn
	ld a, c
	jr SetDamageToTensOfA

.Count
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next
	ld a, l
	push hl
	push bc
	call BasicEnergyFilter
	pop bc
	pop hl
	jr nc, .next
	inc c
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ret

PsychicBoom_AIEffect:
	call PsychicBoom_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 10 times the Energy attached to the Defending Pokemon
PsychicBoom_DamageEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call SwapTurn
	ld a, [wTotalAttachedEnergies]
;	fallthrough

; a * 10, up to 250
SetDamageToTensOfA:
	cp 25
	jr c, .got_number
	ld a, 25
.got_number
	call ATimes10
	farcall SetDefiniteDamage
	ret

FocusedSlash_AIEffect:
	call FocusedSlash_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; +50 if Vigoroth used Focus Energy last turn (it uses the same flag as Stockpile)
FocusedSlash_DamageEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetTurnDuelistVariable
	bit SUBSTATUS3_STOCKPILE_F, [hl]
	ret z
	ld a, 50
	jp AddToDamage

SteelHeadbutt_AIEffect:
	ld a, 30
	lb de, 20, 40
	farcall SetExpectedAIDamage
	ret

SteelHeadbutt_DamageEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call TossCoin
	ret nc
	ld a, 20
	jp AddToDamage

DoubleBubble_AIEffect:
	ld a, 10
	lb de, 0, 20
	farcall SetExpectedAIDamage
	ret

; if either coin is heads, the Defending Pokemon is also Paralyzed
DoubleBubble_DamageEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 2
	call TossCoinATimes
	push af
	call SetDamageToTensOfA
	pop af
	or a
	ret z
	farcall ParalysisEffect
	ret

MaxBubbles_AIEffect:
	call MaxBubbles_CountEnergy
	; a coin is worth 15 on average
	cp 8 + 1
	jr c, .got_energy
	ld a, 8
.got_energy
	ld b, a
	call ATimes10
	ld c, a
	add c
	add c
	ld e, a ; maximum, 30 for each
	srl a
	ld d, 0
	farcall SetExpectedAIDamage
	ret

MaxBubbles_CountEnergy:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	ret

; 30 times the number of heads, with a coin for each Energy
MaxBubbles_DamageEffect:
	ld hl, 30
	call LoadTxRam3
	call MaxBubbles_CountEnergy
	ldtx de, DamageCheckIfHeadsXDamageText
	call TossCoinATimes
	ld l, a
	ld h, 30
	call HtimesL
	ld a, l
	ld [wDamage + 0], a
	ld a, h
	ld [wDamage + 1], a
	ret

DwindlingWave_AIEffect:
	call DwindlingWave_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 100 minus 10 for each damage counter on Wailord ex
DwindlingWave_DamageEffect:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ld b, a
	ld a, 100
	sub b
	jr nc, .got_damage
	xor a
.got_damage
	farcall SetDefiniteDamage
	ret

; ---- cards from the discard pile

SniffOut_CheckDiscardPile::
	call CreateDiscardPileCardList
	ldtx hl, ThereAreNoCardsInTheDiscardPileText
	ret

SniffOut_SetUp:
	call CreateDiscardPileCardList
	card_choice AnyCardFilter, ChooseCardForHandText, DuelistDiscardPileText, FALSE
	ld c, 1
	ret

SniffOut_PlayerSelection:
	call SniffOut_SetUp
	jp ChooseCards

SniffOut_AISelection:
	call SniffOut_SetUp
	; a Trainer card if there's one
	ld a, LOW(.TrainerFilter)
	ld [wCardFilter + 0], a
	ld a, HIGH(.TrainerFilter)
	ld [wCardFilter + 1], a
	call AIChooseCards
	ldh a, [hTempList]
	cp $ff
	ret nz
	call SniffOut_SetUp
	jp AIChooseCards

.TrainerFilter
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	ccf
	ret

EnergyCatch_SetUp:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	card_choice AnyCardFilter, ChooseBasicEnergyText, DuelistDiscardPileText, FALSE
	ld c, 1
	ret

EnergyCatch_PlayerSelection:
	call EnergyCatch_SetUp
	jp ChooseCards

EnergyCatch_AISelection:
	call EnergyCatch_SetUp
	jp AIChooseCards

; ---- Dunsparce's Strike and Run

StrikeAndRun_SetUp:
	call CreateDeckCardList
	card_choice BasicPokemonFilter, ChooseUpTo3BasicText, DuelistDeckText, TRUE
	call GetBenchSpace
	ld a, c
	cp 3
	ret c
	ld c, 3
	ret

StrikeAndRun_PlayerSelection:
	call StrikeAndRun_SetUp
	ld a, c
	or a
	ret z ; the Bench is full
	jp ChooseCards

; the computer keeps one space free
StrikeAndRun_AISelection:
	call StrikeAndRun_SetUp
	call GetBenchSpace
	dec c
	jr z, .none
	bit 7, c
	jr nz, .none
	ld a, c
	cp 3
	jr c, .got_number
	ld c, 3
.got_number
	jp AIChooseCards
.none
	ld a, $ff
	ldh [hTempList], a
	ret

StrikeAndRunEffect:
	call PutChosenCardsOnBenchEffect
; choose whether to switch. [hTemp_ffa0] = the Benched Pokemon, or $ff
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	ret c ; no Bench
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .ai
; player
	bank1call DrawDuelMainScene
	ldtx hl, SwitchDunsparceText
	call YesOrNoMenuWithText
	jr c, .send ; No
	farcall Teleport_PlayerSelectEffect
.send
	ldh a, [hTemp_ffa0]
	call SerialSend8Bytes
	jr .switch
.link_opp
	call SerialRecv8Bytes
	ldh [hTemp_ffa0], a
	jr .switch
.ai
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	farcall CheckIfDefendingPokemonCanKnockOut
	call c, RapidSpin_AISelection
.switch
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	farcall Teleport_SwitchEffect
	ret

; ---- Azumarill's Drizzle

WaterEnergyFilter:
	call GetCardIDFromDeckIndex
	cp16 WATER_ENERGY
	jr z, .yes
	or a
	ret
.yes
	scf
	ret

Drizzle_SetUp:
	call CreateHandCardList
	card_choice WaterEnergyFilter, ChooseWaterEnergyToAttachText, DuelistHandText, TRUE
	ld c, 7 ; as many as fit in hTempList
	ret

; return carry if there's no Water Energy card in hand
Drizzle_CheckHand::
	call CreateHandCardList
	jr c, .none
	call Drizzle_SetUp
	call AnyCardPassesFilter
	ccf
.none
	ldtx hl, NoWaterEnergyInHandText
	ret

Drizzle_PlayerSelection:
	call Drizzle_SetUp
	jp ChooseCards

Drizzle_AISelection:
	call Drizzle_SetUp
	jp AIChooseCards

Drizzle_AttachEffect:
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	ret z
	push hl
	push af
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	pop hl
	jr .loop

; ---- Wailord ex's Super Deep Dive

SuperDeepDiveEffect:
	ldh a, [hTemp_ffa0]
	push af
	ld de, 30
	farcall ApplyAndAnimateHPRecovery
	pop af
	ldh [hTemp_ffa0], a
	cp $ff
	ret z
	farcall Teleport_SwitchEffect
	ret

; ---- EX Sandstorm, part 3

; ---- types that change

; color of a Pokemon without a changed type.
; input: a = PLAY_AREA_*. preserves all registers except af
GetRegularCardColor::
	push hl
	push de
	push bc
	ld c, a
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 KECLEON
	jr z, .kecleon
.printed_type
	push de
	call GetSecondType
	pop de
	call GetCardType
	cp TYPE_TRAINER
	jr nz, .done
	ld a, COLORLESS
.done
	pop bc
	pop de
	pop hl
	ret

; Energy Variation: every type of basic Energy attached to it.
; output: a = the first of them, [wMultiTypeWR] = all of them
.kecleon
	call IsToxicGasActive
	jr c, .printed_type
	ld a, c
	or CARD_LOCATION_PLAY_AREA
	ld c, a
	lb de, COLORLESS, 0 ; first type, all types
	ldh a, [hWhoseTurn]
	ld h, a
	ld l, DUELVARS_CARD_LOCATIONS
.loop
	ld a, [hl]
	cp c
	jr nz, .next
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	cp TYPE_ENERGY
	jr c, .next
	cp TYPE_ENERGY_FIRST_SPECIAL
	jr nc, .next
	sub TYPE_ENERGY
	cp d
	jr nc, .got_first
	ld d, a
.got_first
	push hl
	add LOW(InvertedPowersOf2)
	ld l, a
	ld a, HIGH(InvertedPowersOf2)
	adc 0
	ld h, a
	ld a, [hl]
	pop hl
	or e
	ld e, a
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ld a, e
	ld [wMultiTypeWR], a
	ld a, d
	jr .done

LunarEclipse_Check:
	ld de, SOLROCK
	ldtx hl, SolrockNotInPlayText
	jr Eclipse_Check

SolarEclipse_Check:
	ld de, LUNATONE
	ldtx hl, LunatoneNotInPlayText
;	fallthrough

; return carry if the Power can't be used. de = the Pokemon that must be in play
Eclipse_Check:
	push hl
	push de
	farcall OncePerTurnPower_Check
	pop de
	jr c, .cant_use
	call CountPokemonWithIDInBothPlayAreas
	pop hl
	ccf
	ret
.cant_use
	pop de
	ret

LunarEclipse_ChangeTypeEffect:
	ld b, DARKNESS
	ldtx hl, LunarEclipseText
	jr Eclipse_ChangeTypeEffect

SolarEclipse_ChangeTypeEffect:
	ld b, FIRE
	ldtx hl, SolarEclipseText
;	fallthrough

; the type is back to normal at the end of the turn: see ClearEclipses
Eclipse_ChangeTypeEffect:
	push hl
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	ld l, a
	ld a, b
	or HAS_CHANGED_COLOR
	ld [hl], a
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	pop hl
	jp DrawWideTextBox_WaitForInput

; at the end of the turn
ClearEclipses::
; Addictive Pollen ends with the turn too
	ldh a, [hWhoseTurn]
	ld hl, wAddictivePollen
	cp [hl]
	jr nz, .not_pollen
	ld [hl], 0
.not_pollen
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	or a
	ret z
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop
	ld a, b
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 LUNATONE
	jr z, .clear
	cp16 SOLROCK
	jr nz, .next
.clear
	ld a, b
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	call GetTurnDuelistVariable
	ld [hl], 0
.next
	inc b
	dec c
	jr nz, .loop
	ret

CosmicDraw_Check:
	call CheckOpponentHasEvolvedPokemon
	ldtx hl, NoEvolvedPokemonText
	ret

CosmicDraw_DrawEffect:
	ld a, 3
	farcall DrawNCardsEffect
	ret

; ---- protection. see HandleNoDamageOrEffectSubstatus

HandleNoDamageOrEffectSubstatus_::
	xor a
	ld [wNoDamageOrEffect], a
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	call GetTurnDuelistVariable
	ld e, NO_DAMAGE_OR_EFFECT_FLY
	ldtx hl, NoDamageOrEffectDueToFlyText
	cp SUBSTATUS1_FLY
	jr z, .no_damage_or_effect
	ld e, NO_DAMAGE_OR_EFFECT_BARRIER
	ldtx hl, NoDamageOrEffectDueToBarrierText
	cp SUBSTATUS1_BARRIER
	jr z, .no_damage_or_effect
	ld e, NO_DAMAGE_OR_EFFECT_AGILITY
	ldtx hl, NoDamageOrEffectDueToAgilityText
	cp SUBSTATUS1_AGILITY
	jr z, .no_damage_or_effect
	call IsToxicGasActive
	ccf
	ret nc
	; Dustox's Protective Dust only prevents effects
	cp16_var wTempNonTurnDuelistCardID, DUSTOX
	jr nz, .pkmn_power
	ld a, NO_EFFECT_PROTECTIVE_DUST
	ld [wNoDamageOrEffect], a
	or a
	ret
.pkmn_power
	ld_de_var wTempNonTurnDuelistCardID
	cp16 WOBBUFFET
	jr z, .safeguard
	or a
	ret
.no_damage_or_effect
	ld a, e
	ld [wNoDamageOrEffect], a
	scf
	ret
.safeguard
	ld a, [wIsDamageToSelf]
	or a
	ret nz
	; prevent everything from the attacks of Pokemon-ex
	ld_de_var wTempTurnDuelistCardID
	call CheckPokemonExCardID
	ret nc
	ld e, NO_DAMAGE_OR_EFFECT_SAFEGUARD
	ldtx hl, NoDamageOrEffectDueToSafeguardText
	jr .no_damage_or_effect

; the Safeguard and Neutralizing Shield part, for a Pokemon in the play area
; that's being damaged. return carry if that's prevented
HandlePlayAreaNoDamage::
	ld a, [wNoDamageOrEffect]
	push af
	call HandleNoDamageOrEffectSubstatus_.pkmn_power
	jr c, .prevented
	pop af
	or a
	ret
.prevented
	ld a, [wTempPlayAreaLocation_cceb]
	or a ; cp PLAY_AREA_ARENA
	jr z, .arena
	pop af
	ld [wNoDamageOrEffect], a ; the Active Pokemon isn't protected
	scf
	ret
.arena
	pop af
	scf
	ret

; ---- Mawile

; return carry if the opponent has no cards in hand
CheckOpponentHasHand::
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	ldtx hl, OpponentHasNoHandText
	cp 1
	ret

SupporterFilter:
	call LoadCardDataToBuffer1_FromDeckIndex
	bank1call GetLoadedCard1TrainerKind
	cp TRAINER_SUPPORTER
	jr z, .yes
	or a
	ret
.yes
	scf
	ret

; the turn holder is the one with the hand
OpponentsSupporter_SetUp:
	call CreateHandCardList
	card_choice SupporterFilter, ChooseSupporterText, DuelistHandText, TRUE
	ld c, 1
	ret

Scam_PlayerSelection:
	call SwapTurn
	call OpponentsSupporter_SetUp
	call ChooseCards
	jp SwapTurn

Scam_AISelection:
	call SwapTurn
	call OpponentsSupporter_SetUp
	call AIChooseCards
	jp SwapTurn

Scam_ShuffleEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	call SwapTurn
	call RemoveCardFromHand
	call ReturnCardToDeck
	ldh a, [hTempList]
	ldtx hl, WasShuffledIntoTheDeckText
	bank1call DisplayCardDetailScreen
	call ShuffleDeckAfterSearch
	ld a, 1
	farcall DrawNCardsEffect
	jp SwapTurn

MetalHook_SwitchEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	ld e, a
	push de
	farcall HandleNoDamageOrEffect
	pop de
	ret c
	call SwapTurn
	call SwapArenaWithBenchPokemon
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld_var_de wTempNonTurnDuelistCardID
	call HandleNoDamageOrEffectSubstatus_ ; for the new Pokemon
	call SwapTurn
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	ret

; ---- Sableye

DarkBind_PlayerSelection:
	call DarkSlash_FindEnergy
	ccf
	ret nc
	ldtx hl, DiscardDarknessEnergyToParalyzeText
	call YesOrNoMenuWithText
	ret nc ; Yes
	ld a, $ff
	ldh [hTemp_ffa0], a
	or a
	ret

; discard unless the Defending Pokemon is Knocked Out or can't attack anyway
DarkBind_AISelection:
	call DarkSlash_FindEnergy
	ret c
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and CNF_SLP_PRZ
	cp PARALYZED
	jr z, .dont_discard
	ld l, DUELVARS_ARENA_CARD_HP
	ld a, [hl]
	cp 20 + 1
	ret nc
.dont_discard
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

DarkBind_ParalyzeEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	farcall ParalysisEffect
	ret

; use the effect of a Supporter in the opponent's hand.
; both the choice of the card and its own choices are sent in link duels
SupernaturalEffect:
	ld hl, wLoadedAttackEffectCommands
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld a, TRUE
	ld [wUsingSupernatural], a
	call .UseSupporter
	xor a
	ld [wUsingSupernatural], a
	pop hl
	ld a, l
	ld [wLoadedAttackEffectCommands + 0], a
	ld a, h
	ld [wLoadedAttackEffectCommands + 1], a
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
	ret

.UseSupporter
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .ai

.player
	call SwapTurn
	call OpponentsSupporter_SetUp
	call ChooseCards
	call SwapTurn
	ldh a, [hTempList]
	ld [wSupernaturalCard], a
	cp $ff
	jr z, .player_chose
	call .LoadEffect
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr nc, .can_use
	call DrawWideTextBox_WaitForInput
	jr .player
.can_use
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_2
	call TryExecuteEffectCommandFunction
	jr c, .player
.player_chose
	ld a, [wSupernaturalCard]
	call SerialSend8Bytes
	cp $ff
	ret z
	ld a, EFFECTCMDTYPE_REQUIRE_SELECTION
	call TryExecuteEffectCommandFunction
	call SendTempList
	jr .execute

.link_opp
	call SerialRecv8Bytes
	ld [wSupernaturalCard], a
	cp $ff
	ret z
	call .LoadEffect
	call RecvTempList
	jr .show_card

.ai
	call Supernatural_AIChooseCard
	ld [wSupernaturalCard], a
	cp $ff
	ret z
	ld a, EFFECTCMDTYPE_AI_SELECTION
	call TryExecuteEffectCommandFunction
.show_card
	ld a, [wSupernaturalCard]
	call SwapTurn
	ldtx hl, UsedTheEffectOfText
	bank1call DisplayCardDetailScreen
	call SwapTurn
.execute
	ld a, EFFECTCMDTYPE_BEFORE_DAMAGE
	jp TryExecuteEffectCommandFunction

; load the effect commands of the opponent's card with deck index a
.LoadEffect
	call SwapTurn
	call LoadCardDataToBuffer1_FromDeckIndex
	call SwapTurn
	ld a, [wLoadedCard1EffectCommands + 0]
	ld [wLoadedAttackEffectCommands + 0], a
	ld a, [wLoadedCard1EffectCommands + 1]
	ld [wLoadedAttackEffectCommands + 1], a
	ret

; output: a = the best Supporter that the computer can use now, or $ff.
;         its effect commands are loaded
Supernatural_AIChooseCard:
	ld hl, .Supporters
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .none
	push hl
	call SwapTurn
	call .FindInHand
	call SwapTurn
	jr nc, .next
	push af
	call SupernaturalEffect.LoadEffect
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr c, .cant_use
	pop af
	pop hl
	ret
.cant_use
	pop af
.next
	pop hl
	jr .loop
.none
	ld a, $ff
	ret

; carry and a = deck index if card ID de is in the turn holder's hand
.FindInHand
	push de
	call CreateHandCardList
	pop bc
	ld hl, wDuelTempList
.find_loop
	ld a, [hli]
	cp $ff
	ret z ; nc
	push af
	call GetCardIDFromDeckIndex
	call CompareDEtoBC
	jr z, .found
	pop af
	jr .find_loop
.found
	pop af
	scf
	ret

.Supporters
	dw STEVENS_ADVICE
	dw PROFESSOR_BIRCH
	dw TV_REPORTER
	dw LANETTES_NET_SEARCH
	dw UNDERGROUND_EXPEDITION
	dw LADY_OUTING
	dw 0 ; end

; a = cards in the turn holder's hand, counting a Supporter that's being used
; even if Supernatural is using it from the opponent's hand
GetHandSizeWithSupporter::
	push hl
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	ld h, a
	ld a, [wUsingSupernatural] ; TRUE = 1
	add h
	pop hl
	ret

DoubleScratch20_AIEffect:
	ld a, 20
	lb de, 0, 40
	farcall SetExpectedAIDamage
	ret

DoubleScratch20_DamageEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 2
	call TossCoinATimes
	add a
	call ATimes10
	farcall SetDefiniteDamage
	ret

; 10 damage to itself, without Weakness and Resistance
FlipOver_RecoilEffect:
	ld_de_var wTempTurnDuelistCardID
	ld_var_de wTempNonTurnDuelistCardID ; for the Knocked Out text
	ld a, ATK_ANIM_RECOIL_HIT
	ld [wLoadedAttackAnimation], a
	ld de, 10
	lb bc, PLAY_AREA_ARENA, 0
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	push hl
	bank1call ResetAttackAnimationIsPlaying
	pop hl
	push hl
	bank1call PlayAttackAnimation_DealAttackDamageSimple
	pop hl
	jp PrintKnockedOutIfHLZero

; ---- Baby Evolution

; output: carry if the card in buffer 2 is a Baby Pokemon,
;         and hl = name of the Pokemon it evolves into
GetBabyEvolutionName:
	push de
	push bc
	ld a, [wLoadedCard2ID + 0]
	ld e, a
	ld a, [wLoadedCard2ID + 1]
	ld d, a
	ld hl, .Babies
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .done ; nc
	call CompareDEtoBC
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	jr nz, .loop
	ld l, c
	ld h, b
	scf
.done
	pop bc
	pop de
	ret

.Babies
	dw PICHU
	tx PikachuName
	dw AZURILL
	tx MarillName
	dw ELEKID
	tx ElectabuzzName
	dw WYNAUT
	tx WobbuffetName
	dw 0 ; end

; carry if the card in buffer 2 is a Baby Pokemon. preserves all but af
IsBabyPokemon::
	push hl
	call GetBabyEvolutionName
	pop hl
	ret

BabyEvolutionFilter:
	call PokemonFilter
	ret nc
	ld hl, wBabyEvolutionName
	ld a, [wLoadedCard2Name + 0]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wLoadedCard2Name + 1]
	cp [hl]
	scf
	ret z
.no
	or a
	ret

; input: a = PLAY_AREA_* of the Baby Pokemon
BabyEvolution_SetUp:
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call LoadCardDataToBuffer2_FromDeckIndex
	call GetBabyEvolutionName
	ld a, l
	ld [wBabyEvolutionName + 0], a
	ld a, h
	ld [wBabyEvolutionName + 1], a
	call CreateHandCardList
	card_choice BabyEvolutionFilter, ChooseEvolutionCardText, DuelistHandText, FALSE
	ld c, 1
	ret

; this Power also works with a Special Condition
BabyEvolution_Check:
	ld a, PLAY_AREA_BENCH_1 ; so that it doesn't look at the Special Conditions
	call CheckIsIncapableOfUsingPkmnPower
	ret c
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	or a
	jr z, .none
	ldh a, [hTempPlayAreaLocation_ff9d]
	call BabyEvolution_SetUp
	call AnyCardPassesFilter
	jr nc, .none
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	or a
	ret
.none
	ldtx hl, NoEvolutionInHandText
	scf
	ret

; input: a = PLAY_AREA_*. output: a = deck index of the evolution to use
BabyEvolution_AIChooseCard::
	call BabyEvolution_SetUp
	call AIChooseCards
	ldh a, [hTempList]
	ret

BabyEvolution_EvolveEffect:
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .ai
; player
	ldh a, [hTemp_ffa0]
	push af
	call BabyEvolution_SetUp
	call ChooseCards
	pop af
	ld b, a
	ldh a, [hTempList]
	call SerialSend8Bytes
	jr .got_card
.link_opp
	call SerialRecv8Bytes
	push af
	ldh a, [hTemp_ffa0]
	ld b, a
	pop af
	jr .got_card
.ai
	ldh a, [hTemp_ffa0]
	ld b, a
	ldh a, [hPlayAreaEffectTarget]
.got_card
	; a = card, b = play area location
	ldh [hTemp_ffa0], a
	ld a, b
	ldh [hTempPlayAreaLocation_ffa1], a
	push bc
	farcall RareCandy_EvolveEffect
	pop bc
; remove all damage counters
	ld e, b
	push bc
	call GetCardDamageAndMaxHP
	pop bc
	ld c, a
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add c
	ld [hl], a
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

; ---- attacks of the Baby Pokemon

; choose which of your Pokemon gets the Energy. output: b = PLAY_AREA_*
ChoosePokemonForEnergy:
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select ; must choose
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ret

; b = the Pokemon that the computer would attach Energy to
AIChoosePokemonForEnergy:
	ld a, [wSelectedAttack]
	push af
	farcall AIProcessButDontPlayEnergy_SkipEvolution
	ldh a, [hTempPlayAreaLocation_ff9d]
	jr c, .got_pokemon
	xor a ; PLAY_AREA_ARENA
.got_pokemon
	ld b, a
	pop af
	ld [wSelectedAttack], a
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ret

EnergyRetrieval_SetUp:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	card_choice AnyCardFilter, ChooseUpTo2EnergyText, DuelistDiscardPileText, TRUE
	ld c, 2
	ret

; output: hTempList = up to 2 Energy cards and $ff, [hTempList + 3] = the Pokemon
EnergyRetrieval_PlayerSelection:
	call EnergyRetrieval_SetUp
	call ChooseCards
	ldh a, [hTempList]
	cp $ff
	ret z
	call ChoosePokemonForEnergy
	ld a, b
	ldh [hTempList + 3], a
	ret

; the computer doesn't Knock Out its own Pokemon with this
EnergyRetrieval_AISelection:
	call AIChoosePokemonForEnergy
	push bc
	call EnergyRetrieval_SetUp
	pop bc
	push bc
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	ld c, 2
	cp 20 + 1
	jr nc, .choose
	dec c
	cp 10 + 1
	jr c, .done
.choose
	call AIChooseCards
.done
	pop bc
	ld a, b
	ldh [hTempList + 3], a
	ret

EnergyRetrieval_AttachEffect:
	ld c, 0
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .attached
	push hl
	push bc
	push af
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ldh a, [hTempList + 3]
	ld e, a
	pop af
	push af
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	pop bc
	pop hl
	inc c
	jr .loop
.attached
	ld a, c
	or a
	ret z
	call ATimes10
	push af
	call UpdateHPBonuses
	ld a, ATK_ANIM_BENCH_HIT
	ld [wLoadedAttackAnimation], a
	ldh a, [hTempList + 3]
	ld b, a
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld_var_de wTempNonTurnDuelistCardID
	pop af
	ld e, a
	ld d, 0
	ld c, 0
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	push hl
	bank1call PlayAttackAnimation_DealAttackDamageSimple
	pop hl
	jp PrintKnockedOutIfHLZero

GatherEnergy_SetUp:
	call CreateDeckCardList
	card_choice BasicEnergyFilter, ChooseBasicEnergyText, DuelistDeckText, TRUE
	ld c, 1
	ret

GatherEnergy_PlayerSelection:
	call GatherEnergy_SetUp
	call ChooseCards
	ldh a, [hTempList]
	cp $ff
	ret z
	call ChoosePokemonForEnergy
	ld a, b
	ldh [hTempList + 3], a
	ret

GatherEnergy_AISelection:
	call AIChoosePokemonForEnergy
	push bc
	call GatherEnergy_SetUp
	call AIChooseCards
	pop bc
	ld a, b
	ldh [hTempList + 3], a
	ret

GatherEnergy_AttachEffect:
	ldh a, [hTempList]
	cp $ff
	jp z, ShuffleDeckAfterSearch
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	ldh a, [hTempList + 3]
	ld e, a
	ldh a, [hTempList]
	call PutHandCardInPlayArea
	ldh a, [hTempList]
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	call UpdateHPBonuses
	jp ShuffleDeckAfterSearch

TrainerCardFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	ccf
	ret

JumpCatch_SetUp:
	call CreateDeckCardList
	card_choice TrainerCardFilter, ChooseTrainerCardText, DuelistDeckText, TRUE
	ld c, 1
	ret

JumpCatch_PlayerSelection:
	call JumpCatch_SetUp
	jp ChooseCards

JumpCatch_AISelection:
	call JumpCatch_SetUp
	jp AIChooseCards

AlluringSmile_SetUp:
	call CreateDeckCardList
	card_choice PokemonFilter, ChoosePokemonForHandText, DuelistDeckText, TRUE
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	ld c, a
	cp 7
	ret c
	ld c, 7 ; as many as fit in hTempList
	ret

AlluringSmile_PlayerSelection:
	call AlluringSmile_SetUp
	jp ChooseCards

AlluringSmile_AISelection:
	call AlluringSmile_SetUp
	jp AIChooseCards

; ---- cards from later sets

; Pokemon with two types: [wMultiTypeWR] = both. input: de = card ID
GetSecondType:
	ld hl, .DualTypes
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	ret z
	call CompareDEtoBC
	ld a, [hli]
	jr nz, .loop
	ld [wMultiTypeWR], a
	ret

.DualTypes
	dwb TEAM_AQUAS_MANECTRIC, WR_LIGHTNING | WR_DARKNESS
	dwb TEAM_AQUAS_KYOGRE, WR_WATER | WR_DARKNESS
	dwb METAGROSS, WR_PSYCHIC | WR_METAL
	dwb TEAM_MAGMAS_GROUDON,  WR_FIGHTING | WR_DARKNESS
	dwb TEAM_MAGMAS_CLAYDOL,  WR_PSYCHIC | WR_DARKNESS
	dw 0 ; end

; for choices made while an attack or Power is taking effect:
; send the 8 bytes of hTempList in a link duel
SendTempList:
	ld hl, hTempList + 7
	ld a, [hld]
	ld b, a
	ld a, [hld]
	ld c, a
	ld a, [hld]
	ld d, a
	ld a, [hld]
	ld e, a
	push de
	ld a, [hld]
	ld d, a
	ld a, [hld]
	ld e, a
	push de
	ld a, [hld]
	ld l, [hl]
	ld h, a
	pop de ; bytes 2 and 3
	push hl
	ld l, e
	ld h, d
	pop af ; bytes 0 and 1
	pop de ; bytes 4 and 5
	call SerialSend8Bytes
	ret

RecvTempList:
	call SerialRecv8Bytes
	push bc
	push de
	push hl
	push af
	ld hl, hTempList
	ld b, 4
.recv_loop
	pop de
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	dec b
	jr nz, .recv_loop
	ret

; z if the turn holder is the opponent in a link duel, else nz,
; with carry if it's the computer
CheckWhoChooses:
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	ret z ; also nc
	and DUELIST_TYPE_AI_OPP
	jr nz, .computer
	inc a ; nz
	or a
	ret
.computer
	or a
	scf
	ret

; for attacks that do c damage to a Pokemon of your choice: go for a Benched Pokemon
; only if that would Knock it Out and the Defending Pokemon would survive.
; output: [hTemp_ffa0] = PLAY_AREA_*
AIChooseTarget:
	xor a ; PLAY_AREA_ARENA
	ldh [hTemp_ffa0], a
	inc c
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp c
	ret c
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ret c
	push bc
	farcall AIFindTargetForBenchAttack
	pop bc
	ld b, a
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp c
	ret nc
	ld a, b
	ldh [hTemp_ffa0], a
	ret

RandomSpark_ArenaDamageEffect:
	ld a, 10
	farcall DamageIfArenaPokemonChosen
	ret

RandomSpark_BenchDamageEffect:
	ld de, 10
	farcall DamageIfBenchedPokemonChosen
	ret

RandomSpark_AIEffect:
	ld a, 10
	farcall SetDefiniteDamage
	farcall SetDefiniteAIDamage
	ret

RandomSpark_AISelection:
	ld c, 10
	jp AIChooseTarget

VolcanicAsh_ArenaDamageEffect:
	ld a, 100
	farcall DamageIfArenaPokemonChosen
	ret

VolcanicAsh_BenchDamageEffect:
	ld de, 100
	farcall DamageIfBenchedPokemonChosen
	ret

VolcanicAsh_AIEffect:
	ld a, 100
	farcall SetDefiniteDamage
	farcall SetDefiniteAIDamage
	ret

VolcanicAsh_AISelection:
	ld c, 100
	jp AIChooseTarget

; the first 2 Energy cards that provide Fire
VolcanicAsh_DiscardEffect:
	ld a, TYPE_ENERGY_FIRE
	farcall CreateListOfEnergyAttachedToArena
	ld hl, wDuelTempList
	ld c, 2
.loop
	ld a, [hli]
	cp $ff
	ret z
	call PutCardInDiscardPile
	dec c
	jr nz, .loop
	ret

BlazeKick_AIEffect:
	ld a, 40
	lb de, 30, 50
	farcall SetExpectedAIDamage
	ret

BlazeKickEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, BlazeKickCoinText
	call TossCoin
	jr nc, .tails
	ld a, 20
	jp AddToDamage
.tails
	farcall BurnEffect
	ret

HyperPump_AIEffect:
	call HyperPump_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

; +20 for each basic Energy that isn't needed to pay the cost (1 Colorless), up to 4
HyperPump_DamageBoostEffect:
	call CountBasicEnergyOnArenaCard
	ld e, PLAY_AREA_ARENA
	push bc
	call GetPlayAreaCardAttachedEnergies
	pop bc
	ld a, [wTotalAttachedEnergies]
	or a
	ret z
	dec a
	cp c
	jr nc, .got_number
	ld c, a ; one of the basic Energy cards pays the cost
.got_number
	ld a, c
	cp 4
	jr c, .got_boost
	ld a, 4
.got_boost
	or a
	ret z
	add a
	call ATimes10
	jp AddToDamage

; output: c = basic Energy cards attached to the turn holder's Active Pokemon
CountBasicEnergyOnArenaCard:
	ld c, 0
	jp UltraEnergySource_DamageEffect.Count

; damage to a Benched Pokemon, then on heads the opponent discards an Energy from the target
CrushingWave_AfterDamageEffect:
	farcall ThunderSpear_BenchDamageEffect
	ldh a, [hTemp_ffa0]
	or a ; cp PLAY_AREA_ARENA
	jr nz, .can_affect
	farcall HandleNoDamageOrEffect
	ret c
.can_affect
	ldtx de, CrushingWaveCoinText
	call TossCoin
	ret nc
;	fallthrough

; the opponent of the turn holder discards an Energy card from their Pokemon at [hTemp_ffa0]
OpponentDiscardsEnergy:
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call CreateArenaOrBenchEnergyCardList
	jr c, .done ; no Energy
	ld a, DUELVARS_DUELIST_TYPE
	call GetTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr nz, .first_card
	ld a, [wDuelType]
	cp DUELTYPE_LINK
	jr z, .first_card
; the player chooses
	ldtx hl, ChooseEnergyToDiscardText
	call DrawWideTextBox_WaitForInput
	ldh a, [hTemp_ffa0]
	bank1call DisplayEnergyDiscardScreen
.loop_input
	bank1call HandleEnergyDiscardMenuInput
	jr c, .loop_input
	ldh a, [hTempCardIndex_ff98]
	jr .discard
; so that nothing has to be sent in link duels
.first_card
	ld a, [wDuelTempList]
.discard
	push af
	call PutCardInDiscardPile
	pop af
	ldtx hl, WasDiscardedText
	bank1call DisplayCardDetailScreen
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
.done
	jp SwapTurn

; ---- Sceptile ex

GreenHeal_HealEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop
	push bc
	call GreenHeal_GetAmount
	pop bc
	or a
	jr z, .next
	ld e, a
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add e
	ld [hl], a
.next
	inc b
	dec c
	jr nz, .loop
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	ldtx hl, GreenHealText
	jp DrawWideTextBox_WaitForInput

; output: a = damage that Green Heal can remove from the Pokemon at b (PLAY_AREA_*)
GreenHeal_GetAmount:
	ld e, b
	push bc
	call GetPlayAreaCardAttachedEnergies
	pop bc
	ld a, [wAttachedEnergies + GRASS]
	or a
	ret z
	ld e, b
	call GetCardDamageAndMaxHP
	cp 40
	ret c
	ld a, 40
	ret

; carry if Green Heal would remove at least 6 damage counters
GreenHeal_AICheck::
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	lb de, 0, 0
	ld b, PLAY_AREA_ARENA
.loop
	push bc
	push de
	call GreenHeal_GetAmount
	pop de
	pop bc
	add d
	ld d, a
	inc b
	dec c
	jr nz, .loop
	ld a, d
	cp 60
	ccf
	ret

PoisonRingEffect:
	farcall PoisonEffect
	jp CantRetreatEffect

; Sceptile ex can't use it two turns in a row (it uses the same flag as Stockpile)
SlashingStrike_Check:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetTurnDuelistVariable
	bit SUBSTATUS3_STOCKPILE_F, [hl]
	ret z
	ldtx hl, SlashingStrikeNotNowText
	scf
	ret

; ---- Suicune ex

EnergyFlip_BenchCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret

; output: [hTempList + 0] = the Benched Pokemon, 1 = Energy card or $ff, 2 = where it goes
EnergyFlip_PlayerSelection:
	ldtx hl, ChooseBenchedPokemonToDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
.select_bench
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select_bench
	ldh a, [hTempPlayAreaLocation_ff9d]
	push af
	call CreateArenaOrBenchEnergyCardList
	ld a, $ff
	jr c, .no_energy
	card_choice AnyCardFilter, ChooseEnergyToMoveShortText, EnergyCardsText, TRUE
	ld c, 1
	call ChooseCards
	ldh a, [hTempList]
	cp $ff
	jr z, .no_energy
	pop bc ; b = the Benched Pokemon
	push bc
	push af
	call ChooseAnotherPokemonForEnergy
	pop af
	ld c, b
	jr .got_choices
.no_energy
	ld c, 0
.got_choices
	pop hl ; h = the Benched Pokemon
	ldh [hTempList + 1], a
	ld a, h
	ldh [hTempList + 0], a
	ld a, c
	ldh [hTempList + 2], a
	or a
	jp SwapTurn

; b = PLAY_AREA_* that can't be chosen. output: b = the choice
ChooseAnotherPokemonForEnergy:
	push bc
	call EmptyScreen
	ldtx hl, ChoosePokemonToMoveEnergyToText
	call DrawWideTextBox_WaitForInput
	pop bc
.select
	push bc
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	pop bc
	jr c, .select
	ldh a, [hTempPlayAreaLocation_ff9d]
	cp b
	jr z, .select
	ld b, a
	ret

; the computer only does the damage
EnergyFlip_AISelection:
	farcall AIFindTargetForBenchAttack
	ldh [hTempList + 0], a
	ld a, $ff
	ldh [hTempList + 1], a
	ret

EnergyFlip_DamageMoveEffect:
	ld de, 10
	farcall DamageIfBenchedPokemonChosen
	ldh a, [hTempList + 1]
	cp $ff
	ret z
	ld b, a
	ldh a, [hTempList + 2]
	ld e, a
	ld a, b
	call SwapTurn
	call AddCardToHand
	call PutHandCardInPlayArea
	call SwapTurn
	jp UpdateHPBonuses

; [hTemp_ffa0] = TRUE to return the Energy
ReverseStream_PlayerSelection:
	call CountBasicEnergyOnArenaCard
	xor a ; FALSE
	ldh [hTemp_ffa0], a
	or c
	ret z ; no basic Energy
	ldtx hl, ReturnBasicEnergyText
	call YesOrNoMenuWithText
	ccf
	ret nc ; No
	ld a, TRUE
	ldh [hTemp_ffa0], a
	or a
	ret

; only to Knock Out the Defending Pokemon
ReverseStream_AISelection:
	xor a ; FALSE
	ldh [hTemp_ffa0], a
	call CountBasicEnergyOnArenaCard
	ld a, c
	call ATimes10
	ld c, a
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 50 + 1
	ret c
	sub 50
	dec a
	cp c
	ret nc
	ld a, TRUE
	ldh [hTemp_ffa0], a
	ret

ReverseStream_DamageBoostEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	call CountBasicEnergyOnArenaCard
	ld a, c
	call ATimes10
	jp AddToDamage

ReverseStream_ReturnEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jp z, UpdateHPBonuses
	ld c, a
	push hl
	push bc
	call BasicEnergyFilter
	pop bc
	pop hl
	jr nc, .loop
	ld a, c
	call AddCardToHand
	jr .loop

; ---- Rayquaza ex

SpiralGrowthEffect:
	ld c, 0
.loop_coins
	push bc
	ldtx de, SpiralGrowthCoinText
	xor a
	call TossCoinATimes
	pop bc
	jr nc, .tails
	inc c
	jr .loop_coins
.tails
	ld a, c
	or a
	ret z
	cp 7
	jr c, .got_number
	ld c, 7 ; as many as fit in hTempList
.got_number
	push bc
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	card_choice AnyCardFilter, ChooseBasicEnergyText, DuelistDiscardPileText, FALSE
	pop bc
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	call ChooseCards
	call SendTempList
	jr .attach
.link_opp
	call RecvTempList
	jr .attach
.computer
	; the types that Dragon Burst needs first
	push bc
	ld hl, FireOrLightningEnergyFilter
	call SetCardFilter
	pop bc
	call AIChooseCards
	ld a, [wNumChosenCards]
	or a
	jr nz, .attach
	ld hl, AnyCardFilter
	call SetCardFilter
	ld c, 1
	call AIChooseCards
.attach
	ld hl, hTempList
.loop_attach
	ld a, [hli]
	cp $ff
	jp z, UpdateHPBonuses
	push hl
	push af
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	pop hl
	jr .loop_attach

FireOrLightningEnergyFilter:
	call GetCardIDFromDeckIndex
	cp16 FIRE_ENERGY
	jr z, .yes
	cp16 LIGHTNING_ENERGY
	jr z, .yes
	or a
	ret
.yes
	scf
	ret

; output: b = Energy cards that provide Fire, c = Lightning
DragonBurst_CountEnergy:
	ld a, TYPE_ENERGY_FIRE
	farcall CreateListOfEnergyAttachedToArena
	push af
	ld a, TYPE_ENERGY_LIGHTNING
	farcall CreateListOfEnergyAttachedToArena
	ld c, a
	pop af
	ld b, a
	ret

; [hTemp_ffa0] = type of Energy to discard (TYPE_ENERGY_*)
DragonBurst_PlayerSelection:
	ldtx hl, DragonBurstTypeText
	call YesOrNoMenuWithText
	ld a, TYPE_ENERGY_FIRE
	jr nc, .got_type
	ld a, TYPE_ENERGY_LIGHTNING
.got_type
	ldh [hTemp_ffa0], a
	or a
	ret

DragonBurst_AISelection:
	call DragonBurst_CountEnergy
	ld a, b
	cp c
	ld a, TYPE_ENERGY_FIRE
	jr nc, .got_type
	ld a, TYPE_ENERGY_LIGHTNING
.got_type
	ldh [hTemp_ffa0], a
	ret

DragonBurst_AIEffect:
	call DragonBurst_CountEnergy
	ld a, b
	cp c
	jr nc, .got_number
	ld a, c
.got_number
	call DragonBurst_SetDamage
	farcall SetDefiniteAIDamage
	ret

DragonBurst_DamageEffect:
	ldh a, [hTemp_ffa0]
	farcall CreateListOfEnergyAttachedToArena
;	fallthrough

; 40 * a, up to 240
DragonBurst_SetDamage:
	cp 6
	jr c, .got_number
	ld a, 6
.got_number
	add a
	add a
	call ATimes10
	farcall SetDefiniteDamage
	ret

DragonBurst_DiscardEffect:
	ldh a, [hTemp_ffa0]
	farcall DiscardAllEnergyOfType
	jp UpdateHPBonuses

; ---- Magneton

MagneticField_Check:
	farcall OncePerTurnPower_Check
	ret c
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	ldtx hl, NotEnoughCardsInHandText
	cp 1
	ret c
	jp EnergyRestore_DiscardPileCheck

; hTempList = card from the hand, then up to 2 Energy cards, and $ff.
; the list of Energy is made first, so the discarded card can't come back
MagneticFieldEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	call CreateHandCardList
	card_choice AnyCardFilter, ChooseCardToDiscardText, DuelistHandText, FALSE
	ld c, 1
	call ChooseCards
	ldh a, [hTempList]
	push af
	call .SetUpEnergy
	call ChooseCards
	pop af
	call .InsertCard
	call SendTempList
	jr .execute
.link_opp
	call RecvTempList
	jr .execute
.computer
	call MagneticField_AIChooseCard
	push af
	call .SetUpEnergy
	call AIChooseCards
	pop af
	call .InsertCard
.execute
	ldh a, [hTempList]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	; the Energy cards are the rest of the list
	ld hl, hTempList + 1
	ld de, hTempList
	ld b, 3
.shift
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .shift
	call EnergyRestore_AddToHandEffect
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

.SetUpEnergy
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	card_choice AnyCardFilter, ChooseUpTo2EnergyText, DuelistDiscardPileText, TRUE
	ld c, 2
	ret

; put a in front of the list of up to 2 cards
.InsertCard
	ld b, a
	ldh a, [hTempList + 0]
	ld c, a
	ldh a, [hTempList + 1]
	ld d, a
	ld a, b
	ldh [hTempList + 0], a
	ld a, c
	ldh [hTempList + 1], a
	cp $ff
	ret z
	ld a, d
	ldh [hTempList + 2], a
	ld a, $ff
	ldh [hTempList + 3], a
	ret

; output: a = card in hand that the computer can do without: a duplicate, or else
;         the first one if it has at least 4. carry if none
MagneticField_AIChooseCard::
	call CreateHandCardList
	ret c
	ld hl, wDuelTempList
	farcall FindDuplicateCards
	ret nc
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	cp 4
	ret c
	call CreateHandCardList
	ld a, [wDuelTempList]
	or a
	ret

MagneticForce_AIEffect:
	call MagneticForce_DamageEffect
	farcall SetDefiniteAIDamage
	ret

; 10 times the Energy attached to all of the turn holder's Pokemon
MagneticForce_DamageEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld d, a
	lb bc, 0, PLAY_AREA_ARENA ; b = total
.loop
	push bc
	push de
	ld e, c
	call GetPlayAreaCardAttachedEnergies
	pop de
	pop bc
	ld a, [wTotalAttachedEnergies]
	add b
	ld b, a
	inc c
	dec d
	jr nz, .loop
	ld a, b
	jp SetDamageToTensOfA

; ---- Bellossom

HealDance_Check:
	farcall OncePerTurnPower_Check
	ret c
	; only one Heal Dance each turn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop
	ld a, b
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 BELLOSSOM
	jr nz, .next
	ld a, b
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	bit USED_PKMN_POWER_THIS_TURN_F, a
	jr nz, .already_used
.next
	inc b
	dec c
	jr nz, .loop
	farcall CheckIfPlayAreaHasAnyDamage
	ldtx hl, NoPokemonWithDamageCountersText
	ret
.already_used
	ldtx hl, OnlyOncePerTurnText
	scf
	ret

HealDance_HealEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .got_target
	ldtx hl, ChoosePokemonToHealText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInPlayArea
.select
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hPlayAreaEffectTarget], a
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	jr z, .select ; not damaged
	ldh a, [hPlayAreaEffectTarget]
	call SerialSend8Bytes
	jr .got_target
.link_opp
	call SerialRecv8Bytes
	ldh [hPlayAreaEffectTarget], a
.got_target
	ldh a, [hPlayAreaEffectTarget]
	ld e, a
	call GetCardDamageAndMaxHP
	cp 20
	jr c, .got_amount
	ld a, 20
.got_amount
	ld c, a
	ldh a, [hPlayAreaEffectTarget]
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add c
	ld [hl], a
	ldh a, [hPlayAreaEffectTarget]
	farcall DrawPlayAreaScreenToShowChanges
	call ExchangeRNG
	ret

; [hTemp_ffa0] = number in the list of Special Conditions, or $ff
MiraclePowder_PlayerSelection:
	call MiraclePowder_TossCoin
	ret nc
	call EmptyScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 3, 1
	ldtx hl, SpecialConditionListText
	call InitTextPrinting_ProcessTextFromID
	ldtx hl, ChooseSpecialConditionText
	call DrawWideTextBox_PrintText
	ld hl, .menu_params
	xor a
	call InitializeMenuParameters
	call EnableLCD
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp MENU_CANCEL
	jr z, .loop_input ; must choose
	ldh [hTemp_ffa0], a
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	or a
	ret

.menu_params
	db 1, 1 ; cursor x, cursor y
	db 2 ; y displacement between items
	db 5 ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

; Paralyzed, or Poisoned if it already is
MiraclePowder_AISelection:
	call MiraclePowder_TossCoin
	ret nc
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and CNF_SLP_PRZ
	cp PARALYZED
	ld a, 3 ; Paralyzed
	jr nz, .got_condition
	inc a ; Poisoned
.got_condition
	ldh [hTemp_ffa0], a
	ret

; return carry if heads
MiraclePowder_TossCoin:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ldtx de, MiraclePowderCoinText
	ld a, 1
	farcall Serial_TossCoinATimes
	cp 1
	ccf
	ret

MiraclePowder_StatusEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr z, .asleep
	dec a
	jr z, .burned
	dec a
	jr z, .confused
	dec a
	jr z, .paralyzed
	dec a
	ret nz ; tails
	farcall PoisonEffect
	ret
.asleep
	farcall SleepEffect
	ret
.burned
	farcall BurnEffect
	ret
.confused
	farcall ConfusionEffect
	ret
.paralyzed
	farcall ParalysisEffect
	ret

; ---- Team Aqua's Manectric

; return carry if the Pokemon at a (PLAY_AREA_*) has Team Aqua in its name
IsTeamAquaPokemon:
	push hl
	ld hl, TeamAquaIDs
	call IsPokemonInIDList
	pop hl
	ret

TeamAquaIDs:
	dw TEAM_AQUAS_ELECTRIKE
	dw TEAM_AQUAS_MANECTRIC
	dw TEAM_AQUAS_KYOGRE
	dw TEAM_AQUAS_SEVIPER
	dw TEAM_AQUAS_ELECTRIKE_LV12
	dw TEAM_AQUAS_MANECTRIC_LV32
	dw 0 ; end

; carry if the Pokemon at b is Team Aqua's and has a basic Energy card. preserves bc
PowerShift_CanMoveFrom:
	ld a, b
	call IsTeamAquaPokemon
	ret nc
	push bc
	call PowerShift_SetUp
	call c, .NoEnergy
	call AnyCardPassesFilter
	pop bc
	ret
.NoEnergy
	ld a, $ff
	ld [wDuelTempList], a
	ret

; list the Energy cards of the Pokemon at b. carry if none
PowerShift_SetUp:
	push bc
	card_choice BasicEnergyFilter, ChooseEnergyToMoveShortText, EnergyCardsText, TRUE
	pop bc
	ld a, b
	call CreateArenaOrBenchEnergyCardList
	ld c, 6 ; as many as fit in hTempList, with the $ff and the target
	ret

PowerShift_Check:
	farcall OncePerTurnPower_Check
	ret c
	ldh a, [hTemp_ffa0]
	push af
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	cp 2
	jr c, .cant_use
	ld b, PLAY_AREA_ARENA
.loop
	call PowerShift_CanMoveFrom
	jr c, .can_use
	inc b
	dec c
	jr nz, .loop
.cant_use
	pop af
	ldtx hl, NoTeamAquaEnergyText
	scf
	ret
.can_use
	pop af
	ldh [hTemp_ffa0], a
	or a
	ret

; hTempList = up to 6 Energy cards and $ff, [hTempList + 7] = the Pokemon that gets them
PowerShift_MoveEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	push hl
	call CheckWhoChooses
	jr z, .link_opp
	ld a, $ff
	ldh [hTempList], a
	call nc, .Choose ; the computer doesn't use this Power
	call SendTempList
	jr .move
.link_opp
	call RecvTempList
.move
	pop hl
	ldh a, [hTempList]
	cp $ff
	jr z, .done ; cancelled
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	ld b, a
	ldh a, [hTempList + 7]
	ld e, a
	ld a, b
	push hl
	call AddCardToHand
	call PutHandCardInPlayArea
	pop hl
	jr .loop
.done
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

.Choose
	ldtx hl, ChooseTeamAquaPokemonText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jr c, .cancel
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	call PowerShift_CanMoveFrom
	jr nc, .select
	push bc
	call PowerShift_SetUp
	call ChooseCards
	pop bc
	ldh a, [hTempList]
	cp $ff
	ret z
	call ChooseAnotherPokemonForEnergy
	ld a, b
	ldh [hTempList + 7], a
	ret
.cancel
	ld a, $ff
	ldh [hTempList], a
	ret

Thunderspark_BenchDamageEffect:
	ld a, TRUE
	ld [wIsDamageToSelf], a
	call .DamageBench
	xor a ; FALSE
	ld [wIsDamageToSelf], a
	call SwapTurn
	call .DamageBench
	jp SwapTurn

; 10 damage to each of the turn holder's Benched Pokemon with Energy
.DamageBench
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
	jr .next
.loop
	push bc
	ld a, b
	call CreateArenaOrBenchEnergyCardList
	pop bc
	jr c, .next ; no Energy
	push bc
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	pop bc
.next
	inc b
	dec c
	jr nz, .loop
	ret

; ---- Team Magma

TeamMagmaIDs:
	dw TEAM_MAGMAS_GROUDON
	dw TEAM_MAGMAS_ZANGOOSE
	dw TEAM_MAGMAS_BALTOY
	dw TEAM_MAGMAS_CLAYDOL
	dw TEAM_MAGMAS_NUMEL
	dw TEAM_MAGMAS_CAMERUPT
	dw 0 ; end

; return carry if the turn holder's Pokemon at a (PLAY_AREA_*) has Team Magma in its name.
; preserves all but af
IsTeamMagmaPokemon::
	push hl
	ld hl, TeamMagmaIDs
	call IsPokemonInIDList
	pop hl
	ret

; carry if the turn holder's Pokemon at a (PLAY_AREA_*) is in the list at hl. preserves bc and de
IsPokemonInIDList:
	push de
	push bc
	push hl
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	pop hl
	call LoadedCard2IDFilter.loop
	pop bc
	pop de
	ret

TeamMagmaFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, TeamMagmaIDs
	jp LoadedCard2IDFilter

BasicTeamMagmaFilter:
	call BasicPokemonFilter
	ret nc
	ld hl, TeamMagmaIDs
	jp LoadedCard2IDFilter

; output: a = c = Team Magma Pokemon in play, on both sides
CountTeamMagmaPokemon:
	ld d, FALSE
; same, but Team Aqua if d = TRUE
CountTeamPokemon:
	ld c, 0
	call .CountTurnHolder
	call SwapTurn
	call .CountTurnHolder
	call SwapTurn
	ld a, c
	ret

.CountTurnHolder
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
.loop
	bit 0, d
	ld a, b
	jr nz, .aqua
	dec a
	call IsTeamMagmaPokemon
	jr .got_team
.aqua
	dec a
	call IsTeamAquaPokemon
.got_team
	jr nc, .next
	inc c
.next
	dec b
	jr nz, .loop
	ret

; Team Magma's Groudon: return carry if the turn holder's Active Pokemon can't attack
; because there are at most 3 Team Magma Pokemon in play, with the reason in hl
HandlePowerSaver::
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 TEAM_AQUAS_KYOGRE
	jr z, .kyogre
	cp16 TEAM_MAGMAS_GROUDON
	jr nz, .can_attack
	call IsToxicGasActive
	ccf
	ret nc
	call CountTeamMagmaPokemon
	cp 3 + 1
	ldtx hl, UnableToAttackDueToPowerSaverText
	ret
.kyogre
	call IsToxicGasActive
	ccf
	ret nc
	ld d, TRUE
	call CountTeamPokemon
	cp 3 + 1
	ldtx hl, AquaPowerSaverText
	ret
.can_attack
	or a
	ret

Pulverize_AIEffect:
	call Pulverize_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

Pulverize_DamageBoostEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	call SwapTurn
	cp 20
	ret c
	ld a, 20
	jp AddToDamage

MagmaCallForFamily_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseABasicPokemonText, DuelistDeckText, TRUE
	ld c, 1
	ret

; Basic Pokemon that are Colorless or Team Magma's
.Filter
	call BasicPokemonFilter
	ret nc
	ld a, [wLoadedCard2Type]
	cp TYPE_PKMN_COLORLESS
	scf
	ret z
	ld hl, TeamMagmaIDs
	jp LoadedCard2IDFilter

MagmaCallForFamily_PlayerSelection:
	call MagmaCallForFamily_SetUp
	jp ChooseCards

MagmaCallForFamily_AISelection:
	call MagmaCallForFamily_SetUp
	jp AIChooseCards

TeamPlay_AIEffect:
	call TeamPlay_DamageEffect
	farcall SetDefiniteAIDamage
	ret

TeamPlay_DamageEffect:
	call CountTeamMagmaPokemon
	call ATimes10
	farcall SetDefiniteDamage
	ret

DarkHand_AIEffect:
	call DarkHand_DamageBoostEffect
	farcall SetDefiniteAIDamage
	ret

DarkHand_DamageBoostEffect:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	ld c, a
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	cp c
	ret c
	ret z
	ld a, 20
	jp AddToDamage

; for each heads, choose where the damage counter goes
Psymist_DamageCountersEffect:
	ldtx de, PsymistCoinText
	ld a, 2
	call TossCoinATimes
	or a
	ret z
	ld c, a
.loop
	call .IsAnyPokemonLeft
	ret z ; the first damage counter Knocked Out the last one
	push bc
	call .ChooseTarget ; e = PLAY_AREA_*
	ld a, e
	or a ; cp PLAY_AREA_ARENA
	jr nz, .put_counter
	push de
	farcall HandleNoDamageOrEffect
	pop de
	jr c, .next
.put_counter
	call SwapTurn
	call PutDamageCounterOnPokemon
	call SwapTurn
.next
	pop bc
	dec c
	jr nz, .loop
	ret

; output: nz if at least 1 of the opponent's Pokemon isn't Knocked Out. preserves bc
.IsAnyPokemonLeft
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld d, a
	ld l, DUELVARS_ARENA_CARD_HP
.loop_hp
	ld a, [hli]
	or a
	ret nz
	dec d
	jr nz, .loop_hp
	ret

.ChooseTarget
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	ldtx hl, ChoosePokemonForDamageCounterText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempList], a
	call SendTempList
	jr .got_target
.link_opp
	call RecvTempList
.got_target
	ldh a, [hTempList]
	ld e, a
	ret

; the Pokemon with the least HP left that isn't Knocked Out yet
.computer
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld b, a
	ld c, 255
	ld e, PLAY_AREA_ARENA
.loop_ai
	ld a, b
	add DUELVARS_ARENA_CARD_HP - 1
	call GetNonTurnDuelistVariable
	or a
	jr z, .next_ai
	cp c
	jr z, .found
	jr nc, .next_ai
.found
	ld c, a
	ld e, b
	dec e
.next_ai
	dec b
	jr nz, .loop_ai
	ret

; output: c = how many of the opponent's Pokemon have damage counters
PainAmplifier_AICheck::
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
	ld c, 0
.loop
	ld e, b
	dec e
	push bc
	call GetCardDamageAndMaxHP
	pop bc
	or a
	jr z, .next
	inc c
.next
	dec b
	jr nz, .loop
	jp SwapTurn

; ---- Magma Switch: move any Energy card from a Team Magma Pokemon

; carry if the Pokemon at b is Team Magma's and has an Energy card. preserves bc
MagmaSwitch_CanMoveFrom:
	ld a, b
	call IsTeamMagmaPokemon
	ret nc
	push bc
	ld a, b
	call CreateArenaOrBenchEnergyCardList
	pop bc
	ccf
	ret

MagmaSwitch_Check:
	farcall OncePerTurnPower_Check
	ret c
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	cp 2
	jr c, .cant_use
	ld b, PLAY_AREA_ARENA
.loop
	call MagmaSwitch_CanMoveFrom
	ccf
	ret nc
	inc b
	dec c
	jr nz, .loop
.cant_use
	ldtx hl, NoTeamMagmaEnergyText
	scf
	ret

; hTempList = the Energy card, or $ff if it was cancelled, [hTempList + 1] = the
; Pokemon that gets it
MagmaSwitch_MoveEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	push hl
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	call .Choose
	call SendTempList
	jr .move
.link_opp
	call RecvTempList
	jr .move
.computer
	ldh a, [hPlayAreaEffectTarget]
	ldh [hTempList], a
	xor a ; PLAY_AREA_ARENA
	ldh [hTempList + 1], a
.move
	pop hl
	ldh a, [hTempList]
	cp $ff
	jr z, .done ; cancelled
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	call AddCardToHand
	ldh a, [hTempList + 1]
	ld e, a
	ldh a, [hTempList]
	call PutHandCardInPlayArea
; Magma Energy and Boost Energy may not be able to stay there
	ldh a, [hTempList + 1]
	ld b, a
	ldh a, [hTempList]
	call CheckEnergyCantBeAttachedTo
	jr nc, .done
	ldh a, [hTempList]
	call PutCardInDiscardPile
	ldh a, [hTempList]
	ldtx hl, WasDiscardedText
	bank1call DisplayCardDetailScreen
.done
	call UpdateHPBonuses
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

.Choose
	ldtx hl, ChooseTeamMagmaPokemonText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jr c, .cancel
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	call MagmaSwitch_CanMoveFrom
	jr nc, .select
	push bc
	card_choice AnyCardFilter, ChooseEnergyToMoveShortText, EnergyCardsText, TRUE
	ld c, 1
	call ChooseCards
	pop bc
	ldh a, [hTempList]
	cp $ff
	ret z
	call ChooseAnotherPokemonForEnergy
	ld a, b
	ldh [hTempList + 1], a
	ret
.cancel
	ld a, $ff
	ldh [hTempList], a
	ret

; the same choice as Energy Switch, from a Team Magma Pokemon.
; output: a = card, and carry
MagmaSwitch_AIChooseCard::
	ld a, [wSelectedAttack]
	push af
	farcall AIDecide_EnergySwitch
	ld c, a
	jr nc, .no
	call GetTurnDuelistVariable ; its location
	and CARD_LOCATION_PLAY_AREA ^ %11111
	call IsTeamMagmaPokemon
	jr nc, .no
	pop af
	ld [wSelectedAttack], a
	ld a, c
	scf
	ret
.no
	pop af
	ld [wSelectedAttack], a
	or a
	ret

; ---- Team Magma's Camerupt

; input: c = PLAY_AREA_* of Camerupt. preserves bc
; carry if it has less than 3 Energy and at least 50 HP
Overheat_AICheck::
	ld a, c
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	cp 50
	ccf
	ret nc
	ld e, c
	push bc
	call GetPlayAreaCardAttachedEnergies
	pop bc
	ld a, [wTotalAttachedEnergies]
	cp 3
	ret

Overheat_Check:
	farcall OncePerTurnPower_Check
	ret c
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	ldtx hl, OverheatNotEnoughHPText
	cp 20 + 1
	ret c ; it would be Knocked Out
	jp EnergyRestore_DiscardPileCheck

Overheat_AttachEffect:
	ldh a, [hTemp_ffa0]
	push af
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	call CheckWhoChooses
	jr z, .link_opp
	push af
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	card_choice AnyCardFilter, ChooseBasicEnergyText, DuelistDiscardPileText, FALSE
	ld c, 1
	pop af
	jr c, .computer
	call ChooseCards
	call SendTempList
	jr .attach
.link_opp
	call RecvTempList
	jr .attach
.computer
; Fire Energy if there is any
	ld hl, FireEnergyFilter
	call SetCardFilter
	call AIChooseCards
	ldh a, [hTempList]
	cp $ff
	jr nz, .attach
	ld hl, AnyCardFilter
	call SetCardFilter
	ld c, 1
	call AIChooseCards
.attach
	pop af
	push af
	ld e, a
	ldh a, [hTempList]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call PutHandCardInPlayArea
	pop af
	push af
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	sub 20
	ld [hl], a
	call UpdateHPBonuses
	pop af
	farcall DrawPlayAreaScreenToShowChanges
	ld hl, 20
	call LoadTxRam3
	ldtx hl, OverheatDamageText
	call DrawWideTextBox_WaitForInput
	call ExchangeRNG
	ret

FireEnergyFilter:
	call GetCardIDFromDeckIndex
	cp16 FIRE_ENERGY
	scf
	ret z
	ccf
	ret

; output: hTempList = Fire Energy card or $ff, [hTempList + 1] = the Benched Pokemon
FlameBall_PlayerSelection:
	ld a, $ff
	ldh [hTempList], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	ccf
	ret nc
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ccf
	ret nc
	card_choice FireEnergyFilter, ChooseFireEnergyToMoveText, EnergyCardsText, TRUE
	call AnyCardPassesFilter
	ret nc
	ld c, 1
	call ChooseCards
	ldh a, [hTempList]
	cp $ff
	ret z
	call EmptyScreen
	ldtx hl, ChoosePokemonToMoveEnergyToText
	call DrawWideTextBox_WaitForInput
.select
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempList + 1], a
	or a
	ret

; the computer keeps its Energy
FlameBall_AISelection:
	ld a, $ff
	ldh [hTempList], a
	ret

FlameBall_MoveEnergyEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	ldh a, [hTempList + 1]
	ld e, a
	ldh a, [hTempList]
	call AddCardToHand
	call PutHandCardInPlayArea
	jp UpdateHPBonuses

; ---- Team Magma's Trainers

; list the cards in the hand, except for the Trainer that's being played, and in the
; discard pile. there are at most 60 in all
Maxie_SetUp:
	call CreateHandCardList
	jr c, .got_hand
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromDuelTempList
.got_hand
	ld de, wDuelTempList
.find_end
	ld a, [de]
	cp $ff
	jr z, .found_end
	inc de
	jr .find_end
.found_end
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop
	ld a, [hl]
	cp CARD_LOCATION_DISCARD_PILE
	jr nz, .next
	ld a, l
	ld [de], a
	inc de
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ld a, $ff
	ld [de], a
	card_choice TeamMagmaFilter, ChooseTeamMagmaPokemonShortText, HandAndDiscardPileText, FALSE
	ld c, 1
	ret

Maxie_Check:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON
	ccf
	ldtx hl, NoSpaceOnTheBenchText
	ret c
	call Maxie_SetUp
	call AnyCardPassesFilter
	ldtx hl, NoTeamMagmaPokemonText
	ccf
	ret

Maxie_PlayerSelection:
	call Maxie_SetUp
	jp ChooseCards

; an Evolution card if possible, or else a Basic Pokemon in the discard pile
Maxie_AISelection:
	call Maxie_SetUp
	ld hl, .EvolvedFilter
	call SetCardFilter
	call AIChooseCards
	ldh a, [hTempList]
	cp $ff
	ret nz
	ld hl, .DiscardPileFilter
	call SetCardFilter
	ld c, 1
	jp AIChooseCards

.EvolvedFilter
	call TeamMagmaFilter
	ret nc
	ld a, [wLoadedCard2Stage]
	cp STAGE1
	ccf
	ret

.DiscardPileFilter
	push af
	call TeamMagmaFilter
	pop bc
	ret nc
	ld a, b
	call GetTurnDuelistVariable
	cp CARD_LOCATION_DISCARD_PILE
	scf
	ret z
	ccf
	ret

Maxie_PutOnBenchEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	call GetTurnDuelistVariable
	cp CARD_LOCATION_DISCARD_PILE
	ldh a, [hTempList]
	jr nz, .in_hand
	call MoveDiscardPileCardToHand
	call AddCardToHand
.in_hand
	call PutHandPokemonCardInPlayArea
	ld e, a
	add DUELVARS_ARENA_CARD_STAGE
	call GetTurnDuelistVariable
	ld b, [hl]
	ld [hl], BASIC
	ld a, b
	cp STAGE2
	jr nz, .show
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	sub 20
	ld [hl], a
.show
	ldh a, [hTempList]
	ldtx hl, PlacedOnTheBenchText
	bank1call DisplayCardDetailScreen
	ret

; heads: any Team Magma Pokemon, tails: a Basic one
TeamMagmaBall_SetUp:
	push af
	call CreateDeckCardList
	card_choice TeamMagmaFilter, ChooseTeamMagmaPokemonShortText, DuelistDeckText, TRUE
	pop af
	or a
	ld c, 1
	ret nz
	ld hl, BasicTeamMagmaFilter
	jp SetCardFilter

TeamMagmaBall_PlayerSelection:
	ldtx de, TeamMagmaBallCoinText
	ld a, 1
	farcall Serial_TossCoinATimes
	call TeamMagmaBall_SetUp
	ld c, 1
	jp ChooseCards

TeamMagmaBall_AISelection:
	ldtx de, TeamMagmaBallCoinText
	ld a, 1
	call TossCoinATimes
	call TeamMagmaBall_SetUp
	; look for an Evolution card first
	push bc
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .any
	push hl
	push af
	call PassesCardFilter
	jr nc, .next
	ld a, [wLoadedCard2Stage]
	or a
	jr z, .next
	pop af
	pop hl
	pop bc
	jp AddChosenCard
.next
	pop af
	pop hl
	jr .loop
.any
	pop bc
	ld c, 1
	jp AIChooseCards

TeamMagmaConspirator_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseBasicMagmaOrEnergyText, DuelistDeckText, TRUE
	ld c, 2
	ret

.Filter
	push af
	call BasicEnergyFilter
	pop bc
	ret c
	ld a, b
	jp BasicTeamMagmaFilter

TeamMagmaConspirator_PlayerSelection:
	call TeamMagmaConspirator_SetUp
	jp ChooseCards

; a Pokemon first, then an Energy card
TeamMagmaConspirator_AISelection:
	call TeamMagmaConspirator_SetUp
	ld hl, BasicTeamMagmaFilter
	call SetCardFilter
	ld c, 1
	call AIChooseCards
	ld hl, TeamMagmaConspirator_SetUp.Filter
	call SetCardFilter
	ld a, [wNumChosenCards]
	ld c, 2
	or a
	jr z, .choose
	dec c
	ld hl, BasicEnergyFilter
	call SetCardFilter
.choose
	jp AIChooseCards

; ---- wave 1: tournament decks

TripleSmash_AIEffect:
	ld a, 50
	lb de, 20, 80
	farcall SetExpectedAIDamage
	ret

TripleSmash_DamageEffect:
	ldtx de, SmashCoinText
	ld a, 3
	call TossCoinATimes
	call ATimes10
	add a
	jp AddToDamage

; output: [hTemp_ffa0] = Grass Energy card to discard. carry if there's none
PoisonSpurt_FindEnergy:
	ld b, CARD_LOCATION_ARENA
	ld de, GRASS_ENERGY
	farcall FindCardOrRainbowEnergyInLocation
	ldh [hTemp_ffa0], a
	ldtx hl, NotEnoughEnergyCardsText
	ret

SlimyWater_AIEffect:
	call SlimyWater_DamageEffect
	farcall SetDefiniteAIDamage
	ret

SlimyWater_DamageEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	push af
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetPlayAreaCardRetreatCost
	call SwapTurn
	ld e, a
	pop af
	ldh [hTempPlayAreaLocation_ff9d], a
	ld a, e
	call ATimes10
	jp AddToDamage

NightAttack_DamageCounterEffect:
	ldh a, [hTemp_ffa0]
	ld e, a
	or a ; cp PLAY_AREA_ARENA
	jr nz, .put_counter
	push de
	farcall HandleNoDamageOrEffect
	pop de
	ret c
.put_counter
	call SwapTurn
	call PutDamageCounterOnPokemon
	jp SwapTurn

ShadowCrush_FindEnergy:
	ld b, CARD_LOCATION_ARENA
	ld de, PSYCHIC_ENERGY
	farcall FindCardOrRainbowEnergyInLocation
	jr nc, .found
	ld a, $ff
.found
	ldh [hTemp_ffa0], a
	ret

ShadowCrush_PlayerSelection:
	call ShadowCrush_FindEnergy
	ccf
	ret nc
	ldtx hl, DiscardPsychicEnergyText
	call YesOrNoMenuWithText
	ret nc ; Yes
	ld a, $ff
	ldh [hTemp_ffa0], a
	or a
	ret

; discard if there's Energy to spare, and the Defending Pokemon has some and will still be there
ShadowCrush_AISelection:
	call ShadowCrush_FindEnergy
	ret c
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 10 + 1
	jr c, .dont_discard
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call SwapTurn
	ld a, [wTotalAttachedEnergies]
	or a
	jr z, .dont_discard
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	cp 2
	ret nc
.dont_discard
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

ShadowCrush_DiscardEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	call PutCardInDiscardPile
	farcall HandleNoDamageOrEffect
	ret c
	xor a ; PLAY_AREA_ARENA
	ldh [hTemp_ffa0], a
	jp OpponentDiscardsEnergy

ShadowSteal_AIEffect:
	call ShadowSteal_DamageEffect
	farcall SetDefiniteAIDamage
	ret

ShadowSteal_DamageEffect:
	call SwapTurn
	lb bc, TYPE_ENERGY_FIRST_SPECIAL, TYPE_TRAINER
	call CountCardsInDiscardPile
	call SwapTurn
	cp 12
	jr c, .got_count
	ld a, 12
.got_count
	add a
	call ATimes10
	jp AddToDamage

; input: b = first type, c = last type + 1
; output: a = how many cards in the turn holder's discard pile have a type in that range
CountCardsInDiscardPile:
	push bc
	call CreateDiscardPileCardList
	pop bc
	ld hl, wDuelTempList
	ld d, 0
.loop
	ld a, [hli]
	cp $ff
	ld a, d
	ret z
	dec hl
	ld a, [hli]
	push de
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	cp b
	jr c, .loop
	cp c
	jr nc, .loop
	inc d
	jr .loop

DarknessChant_CountPokemon:
	lb bc, 0, TYPE_ENERGY
	call CountCardsInDiscardPile
	cp 6
	ret c
	ld a, 6
	ret

DarknessChant_AIEffect:
	call DarknessChant_CountPokemon
	call ATimes10
	farcall SetDefiniteDamage
	farcall SetDefiniteAIDamage
	ret

DarknessChant_DamageCountersEffect:
	call DarknessChant_CountPokemon
	or a
	ret z
	ld c, a
	push bc
	farcall HandleNoDamageOrEffect
	pop bc
	ret c
	ld e, PLAY_AREA_ARENA
	call SwapTurn
	call PutDamageCountersOnPokemon
	jp SwapTurn

FlutterTrick_DiscardEffect:
	call CheckOpponentHasHand
	ret c
	ldtx de, FlutterTrickCoinText
	call TossCoin
	ret nc
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	call SwapTurn
	call CreateHandCardList
	card_choice AnyCardFilter, ChooseHandCardToDiscardText, DuelistHandText, FALSE
	ld c, 1
	call ChooseCards
	call SwapTurn
	call SendTempList
	jr .discard
.link_opp
	call RecvTempList
	jr .discard
; a Supporter if there's one, or else any card
.computer
	call SwapTurn
	call OpponentsSupporter_SetUp
	call AIChooseCards
	ldh a, [hTempList]
	cp $ff
	jr nz, .chosen
	call CreateHandCardList
	ld a, [wDuelTempList]
	ldh [hTempList], a
.chosen
	call SwapTurn
.discard
	call SwapTurn
	ldh a, [hTempList]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	ldh a, [hTempList]
	ldtx hl, WasDiscardedText
	bank1call DisplayCardDetailScreen
	xor a
	ld [wDuelDisplayedScreen], a
	jp SwapTurn

TriplePoison_AIEffect:
	ld a, 10
	lb de, 10, 40
	farcall SetExpectedAIDamage
	ret

; the attacking Pokemon stays, and the opponent chooses the new Defending Pokemon
Wail_Selection:
	call RapidSpin_OpponentSelection
	ld a, $ff
	ldh [hTemp_ffa0], a
	or a
	ret

BreakingSound_DamageEffect:
	ld a, 10
	farcall SetDefiniteDamage
	ret

BassControl_ArenaDamageEffect:
	ld a, 30
	farcall DamageIfArenaPokemonChosen
	ret

BassControl_BenchDamageEffect:
	ld de, 30
	farcall DamageIfBenchedPokemonChosen
	ret

BassControl_AIEffect:
	ld a, 30
	farcall SetDefiniteDamage
	farcall SetDefiniteAIDamage
	ret

BassControl_AISelection:
	ld c, 30
	jp AIChooseTarget

PowerHeal_AIEffect:
	call PowerHeal_DamageEffect
	farcall SetDefiniteAIDamage
	ret

PowerHeal_DamageEffect:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	jp AddToDamage

PowerHeal_HealEffect:
	ld de, 10
	farcall ApplyAndAnimateHPRecovery
	ret

Meditate_AIEffect:
	call Meditate_DamageEffect
	farcall SetDefiniteAIDamage
	ret

Meditate_DamageEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	call SwapTurn
	jp AddToDamage

ChakraPoints_AIEffect:
	call ChakraPoints_DamageEffect
	farcall SetDefiniteAIDamage
	ret

ChakraPoints_DamageEffect:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	cp 24
	jr c, .got_count
	ld a, 24
.got_count
	call ATimes10
	jp AddToDamage

LightningStrike90_PlayerSelection:
	ldtx hl, DiscardAllLightning90Text
	call YesOrNoMenuWithText
	ld a, FALSE
	jr c, .got_choice
	inc a ; TRUE
.got_choice
	ldh [hTemp_ffa0], a
	or a
	ret

LightningStrike90_DamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	ld a, 90
	farcall SetDefiniteDamage
	ret

; only discard to Knock Out the Defending Pokemon
LightningStrike90_AISelection:
	xor a ; FALSE
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 50 + 1
	ret c
	cp 90 + 1
	ret nc
	ld a, TRUE
	ldh [hTemp_ffa0], a
	ret

LightningStrike90_AIEffect:
	ld a, 50
	lb de, 50, 90
	farcall SetExpectedAIDamage
	ret

; Lanturn's Energy Grounding: called with the Knocked Out Pokemon still in play.
; the turn holder is the attacking player
HandleEnergyGrounding::
	ld hl, wAttackKnockOuts
	ld a, [hl]
	ld [hl], FALSE
	or a
	ret z
	ld a, [wDuelFinished]
	or a
	ret nz
	call SwapTurn
	call .TryToUse
	jp SwapTurn

.TryToUse
	call IsToxicGasActive
	ret c
	call CheckLazyPower
	ret c
; look for a Lanturn that isn't Knocked Out
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop_lanturn
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	or a
	jr z, .next_lanturn
	ld a, b
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 LANTURN
	jr z, .found
.next_lanturn
	inc b
	dec c
	jr nz, .loop_lanturn
	ret

.found
	push bc
	call .CreateEnergyList
	pop bc
	ld a, [wDuelTempList]
	cp $ff
	ret z ; no basic Energy on them
	push bc
	call .Choose
	pop bc
	ldh a, [hTempList]
	cp $ff
	ret z
	call GetTurnDuelistVariable ; a = DUELVARS_CARD_LOCATIONS + deck index
	ld a, b
	or CARD_LOCATION_PLAY_AREA
	ld [hl], a
	ldh a, [hTempList]
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	xor a
	ld [wDuelDisplayedScreen], a
	ret

.Choose
	card_choice AnyCardFilter, ChooseEnergyForLanturnText, EnergyGroundingName, TRUE
	call CheckWhoChooses
	jr z, .link_opp
	jr c, .computer
	ldtx hl, UseEnergyGroundingText
	call YesOrNoMenuWithText
	jr c, .send
	ld c, 1
	call ChooseCards
.send
	jp SendTempList
.link_opp
	jp RecvTempList
.computer
	ld a, [wDuelTempList]
	ldh [hTempList], a
	ret

; [wDuelTempList] = basic Energy cards attached to the turn holder's Knocked Out Pokemon
.CreateEnergyList
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	call GetTurnDuelistVariable
.loop_cards
	ld a, [hl]
	bit CARD_LOCATION_PLAY_AREA_F, a
	jr z, .next_card
	push hl
	and CARD_LOCATION_PLAY_AREA - 1
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, [hl]
	pop hl
	or a
	jr nz, .next_card
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	cp TYPE_ENERGY
	jr c, .next_card
	cp TYPE_ENERGY_FIRST_SPECIAL
	jr nc, .next_card
	ld a, l
	ld [de], a
	inc de
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards
	ld a, $ff
	ld [de], a
	ret

; ---- wave 1, part 2

; at the end of a Power
FinishPower:
	xor a
	ld [wDuelDisplayedScreen], a
	bank1call DrawDuelMainScene
	call ExchangeRNG
	ret

SetPowerUsed:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	call GetTurnDuelistVariable
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ret

; the same for each player: let the player, the computer (hl = its function) or the other
; Game Boy fill hTempList. input: de = function for the player
ChooseForPower:
	push hl
	push de
	call CheckWhoChooses
	pop de
	pop hl
	jp z, RecvTempList
	jr c, .call_hl
	ld l, e
	ld h, d
	call .call_hl
	jp SendTempList
.call_hl
	jp hl

MagneticCall_Check:
	farcall OncePerTurnPower_Check
	ret c
	jp CheckDeckAndBenchSpace

MagneticCallEffect:
	call SetPowerUsed
	ldtx de, MagneticCallCoinText
	call TossCoin
	jr nc, .done
	ld de, .Player
	ld hl, .Computer
	call ChooseForPower
	call PutChosenCardsOnBenchEffect
.done
	jp FinishPower

.Player
	call .SetUp
	jp ChooseCards
.Computer
	call .SetUp
	jp AIChooseCards
.SetUp
	call CreateDeckCardList
	card_choice .Filter, ChooseMetalPokemonText, DuelistDeckText, TRUE
	ld c, 1
	ret
.Filter
	call BasicPokemonFilter
	ret nc
	ld a, [wLoadedCard2Type]
	cp TYPE_PKMN_METAL
	scf
	ret z
	or a
	ret

; output: a = Metal Energy in the discard pile. carry if there's none
MetalLoad_FindEnergy:
	ld b, CARD_LOCATION_DISCARD_PILE
	ld de, METAL_ENERGY
	farcall FindCardInLocation
	ldtx hl, NoMetalInDiscardText
	ret

MetalLoad_AttachEffect:
	call MetalLoad_FindEnergy
	ret c
	push af
	call MoveDiscardPileCardToHand
	call AddCardToHand
	pop af
	jr AttachToActiveAndShow

; a = Energy card in the hand
AttachToActiveAndShow:
	push af
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	jp UpdateHPBonuses

; a damage counter on itself, which Metal Energy doesn't reduce
MetalCharge_DamageCounterEffect:
	ld e, PLAY_AREA_ARENA
	jp PutDamageCounterOnPokemon

MetalBall_AIEffect:
	ld a, 50
	farcall SetDefiniteDamage
	farcall SetDefiniteAIDamage
	ret

MetalBall_DamageCountersEffect:
	farcall HandleNoDamageOrEffect
	ret c
	lb bc, 0, 5
	ld e, PLAY_AREA_ARENA
	call SwapTurn
	call PutDamageCountersOnPokemon
	jp SwapTurn

MetalJuncture_Check:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckIsIncapableOfUsingPkmnPower
	ret c
; output: a = the first Metal Energy on the Bench. carry if there's none
.FindOnBench
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
.loop
	dec b
	jr z, .none
	call .FindMetalEnergy
	jr nc, .loop
	or a
	ret
.none
	ldtx hl, NoMetalOnBenchText
	scf
	ret

; output: a = Metal Energy attached to the Pokemon at b, and carry. preserves bc
.FindMetalEnergy
	push bc
	ld a, b
	or CARD_LOCATION_PLAY_AREA
	ld b, a
	ld de, METAL_ENERGY
	farcall FindCardInLocation
	pop bc
	ccf
	ret

MetalJunctureEffect:
	ld de, .Player
	ld hl, .Computer
	call ChooseForPower
	ldh a, [hTempList]
	cp $ff
	jr z, .done
	call AddCardToHand
	ldh a, [hTempList]
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
.done
	jp FinishPower

.Player
	ldtx hl, ChooseBenchWithMetalText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
.select
	bank1call OpenPlayAreaScreenForSelection
	ld a, $ff
	jr c, .got_card ; cancelled
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	call MetalJuncture_Check.FindMetalEnergy
	jr nc, .select
	jr .got_card
.Computer
	ldh a, [hPlayAreaEffectTarget]
.got_card
	ldh [hTempList], a
	ret

; if the Active Pokemon is Metagross or a Metal Pokemon with less than 4 Energy.
; output: a = Metal Energy on the Bench, and carry
MetalJuncture_AIChooseCard::
	xor a ; PLAY_AREA_ARENA
	call GetPlayAreaCardColor
	cp METAL
	jr z, .can_use_metal
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	cp16 METAGROSS
	jr nz, .no
.can_use_metal
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	cp 4
	jr nc, .no
	call MetalJuncture_Check.FindOnBench
	ccf
	ret
.no
	or a
	ret

SquaredAttack_AIEffect:
	ld a, 60
	lb de, 0, 120
	farcall SetExpectedAIDamage
	ret

SquaredAttack_DamageEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 4
	call TossCoinATimes
	ld c, a
	add a
	add c
	jp SetDamageToTensOfA

DoubleRazorLeaf_AIEffect:
	ld a, 40
	lb de, 0, 80
	farcall SetExpectedAIDamage
	ret

DoubleRazorLeaf_DamageEffect:
	ld hl, 40
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 2
	call TossCoinATimes
	add a
	add a
	jp SetDamageToTensOfA

Cling_HealEffect:
	ld a, [wDealtDamage]
	or a
	ret z
	ld e, a
	ld d, 0
	farcall ApplyAndAnimateHPRecovery
	ret

MysticWater_AIEffect:
	call MysticWater_DamageEffect
	farcall SetDefiniteAIDamage
	ret

MysticWater_DamageEffect:
	ld c, 0
	call .Count
	call SwapTurn
	call .Count
	call SwapTurn
	ld a, c
	cp 20
	jr c, .got_count
	ld a, 20
.got_count
	call ATimes10
	jp AddToDamage

; add the Psychic Energy attached to the turn holder's Pokemon to c
.Count
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
.loop
	dec b
	ld e, b
	push bc
	call GetPlayAreaCardAttachedEnergies
	pop bc
	ld a, [wAttachedEnergies + PSYCHIC]
	add c
	ld c, a
	ld a, b
	or a
	jr nz, .loop
	ret

; Milotic was played to evolve a Pokemon
HealingShowerEffect:
	ld a, [wEvolvedFromDeck]
	or a
	ldtx hl, HealingShowerHandText
	jp nz, DrawWideTextBox_WaitForInput
	ld de, .Player
	ld hl, .Computer
	call ChooseForPower
	ldh a, [hTempList]
	or a ; FALSE
	ret z
	call .Heal
	call SwapTurn
	call .Heal
	call SwapTurn
	call FinishPower
	ldtx hl, HealingShowerText
	jp DrawWideTextBox_WaitForInput

.Player
	ldtx hl, UseHealingShowerText
	call YesOrNoMenuWithText
	ld a, FALSE
	jr c, .got_choice
	inc a ; TRUE
.got_choice
	ldh [hTempList], a
	ld a, $ff
	ldh [hTempList + 1], a
	ret

; if its Pokemon have more damage than the other player's
.Computer
	call .CountDamage
	push bc
	call SwapTurn
	call .CountDamage
	call SwapTurn
	pop de
	ld a, c
	cp e
	ld a, TRUE
	jr c, .got_choice
	dec a ; FALSE
	jr .got_choice

.CountDamage
	ld c, 0
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
.loop_count
	dec b
	call .GetDamage
	; in units of 10, so that it fits in a byte
	inc a
.loop_tens
	sub 10
	jr c, .counted
	inc c
	jr .loop_tens
.counted
	ld a, b
	or a
	jr nz, .loop_count
	ret

.Heal
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
.loop_heal
	dec b
	call .GetDamage
	ld e, a
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add e
	ld [hl], a
	ld a, b
	or a
	jr nz, .loop_heal
	ret

; a = damage of the Pokemon at b, or 0 if it's a Pokemon-ex. preserves bc
.GetDamage
	push bc
	ld a, b
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	call CheckPokemonExCardID
	pop bc
	ld a, 0
	ret c
	push bc
	ld e, b
	call GetCardDamageAndMaxHP
	pop bc
	ret

DistortedWave_HealEffect:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	cp 30
	jr c, .got_amount
	ld a, 30
.got_amount
	ld e, a
	ld a, DUELVARS_ARENA_CARD_HP
	call GetTurnDuelistVariable
	add e
	ld [hl], a
	jp SwapTurn

FreezingBreathEffect:
	ldtx de, FreezingBreathCoinText
	call TossCoin
	jr nc, InflictSleep
	farcall ParalysisEffect
	ret

InflictSleep:
	farcall SleepEffect
	ret

AquaTripEffect:
	ldtx de, AquaTripCoinText
	call TossCoin
	jr nc, InflictSleep
InflictConfusion:
	farcall ConfusionEffect
	ret

PoisonScentEffect:
	farcall PoisonEffect
	ldtx de, PoisonScentCoinText
	call TossCoin
	jr nc, InflictSleep
	jr InflictConfusion

ThickPoisonEffect:
	farcall PoisonEffect
	ldtx de, ThickPoisonCoinText
	call TossCoin
	ret nc
	jr InflictConfusion

AquaBeamEffect:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call IsTeamMagmaPokemon
	call SwapTurn
	ret nc
	jr InflictConfusion

SuperIcyWind_DamageEffect:
	call BreakingSound_DamageEffect ; 10 damage
	farcall ElectrodeSonicboom_UnaffectedByColorEffect
	ret

SheerColdEffect:
	ldtx de, SheerColdCoinText
	call TossCoin
	ret nc
	ld a, SUBSTATUS2_BONE_ATTACK
	farcall ApplySubstatus2ToDefendingCard
	ret

AddictivePollenEffect:
	ldtx de, AddictivePollenCoinText
	call TossCoin
	ret nc
	call SwapTurn
	ldh a, [hWhoseTurn]
	ld [wAddictivePollen], a
	jp SwapTurn

AquaSmash_AIEffect:
	call AquaSmash_DamageEffect
	farcall SetDefiniteAIDamage
	ret

AquaSmash_DamageEffect:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	or a
	ret z
	ld a, 20
	jp AddToDamage

CrushDraw_Check:
	farcall OncePerTurnPower_Check
	ret c
	jp WallysTraining_Check ; any cards in the deck?

CrushDrawEffect:
	call SetPowerUsed
	ld c, 1
	call GetCardsAtTopOfDeck
	ld a, [hl]
	push af
	ldtx hl, TopCardIsText
	bank1call DisplayCardDetailScreen
	pop af
	call BasicEnergyFilter
	jr nc, .done
	ld de, .Player
	ld hl, .Computer
	call ChooseForPower
	call DrawCardFromDeck
	call AddCardToHand
	push af
	ldh a, [hTempList]
	ld e, a
	pop af
	push af
	call PutHandCardInPlayArea
	pop af
	ldtx hl, WasAttachedText
	bank1call DisplayCardDetailScreen
	call UpdateHPBonuses
.done
	jp FinishPower

.Player
	call ChoosePokemonForEnergy
	jr .got_pokemon
.Computer
	call AIChoosePokemonForEnergy
.got_pokemon
	ld a, b
	ldh [hTempList], a
	ld a, $ff
	ldh [hTempList + 1], a
	ret

AquaCallForFamily_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseABasicPokemonText, DuelistDeckText, TRUE
	ld c, 1
	ret
.Filter
	call BasicPokemonFilter
	ret nc
	ld a, [wLoadedCard2Type]
	cp TYPE_PKMN_GRASS
	scf
	ret z
	ld hl, TeamAquaIDs
	jp LoadedCard2IDFilter

AquaCallForFamily_PlayerSelection:
	call AquaCallForFamily_SetUp
	jp ChooseCards

AquaCallForFamily_AISelection:
	call AquaCallForFamily_SetUp
	jp AIChooseCards

; any Energy card
EnergyFilter:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	ccf
	ret nc
	cp TYPE_TRAINER
	ret

SelfCharge_SetUp:
	call CreateHandCardList
	card_choice .Filter, ChooseEnergyToAttachShortText, DuelistHandText, TRUE
	ld c, 1
	ret
; not Magma or Boost Energy, which can't be on this Pokemon
.Filter
	push af
	call EnergyFilter
	pop bc
	ret nc
	ld a, b
	ld b, PLAY_AREA_ARENA
	call CheckEnergyCantBeAttachedTo
	ccf
	ret

SelfCharge_CheckHand:
	call CreateHandCardList
	ldtx hl, NoBasicEnergyInHandText
	ret c
	call SelfCharge_SetUp
	call AnyCardPassesFilter
	ldtx hl, NoBasicEnergyInHandText
	ccf
	ret

SelfCharge_PlayerSelection:
	call SelfCharge_SetUp
	call ChooseCards
	ldh a, [hTempList]
	cp $ff
	scf
	ret z
	or a
	ret

SelfCharge_AISelection:
	call SelfCharge_SetUp
	jp AIChooseCards

SelfCharge_AttachEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	jp AttachToActiveAndShow

; nz if the Defending Pokemon isn't Confused, and then [hTemp_ffa0] = $ff
ChaosCrush_CheckConfused:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and CNF_SLP_PRZ
	cp CONFUSED
	ret

ChaosCrush_PlayerSelection:
	call ChaosCrush_CheckConfused
	jr nz, .no_carry
	farcall GolduckHyperBeam_PlayerSelectEffect
	ret
.no_carry
	or a
	ret

ChaosCrush_AISelection:
	call ChaosCrush_CheckConfused
	ret nz
	farcall GolduckHyperBeam_AISelectEffect
	ret

SpyEffect:
	call CheckWhoChooses
	ret z
	ret c
	call SwapTurn
	ld c, 3
	call GetCardsAtTopOfDeck
	or a
	jr z, .done
	ld de, wDuelTempList
	call CopyCardsToList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, SpyBText
	ldtx de, TopOfOpponentsDeckText
	bank1call SetCardListHeaderText
.wait
	bank1call DisplayCardList
	jr nc, .wait
	xor a
	ld [wDuelDisplayedScreen], a
.done
	jp SwapTurn

ScavengerHunt_Check:
	farcall OncePerTurnPower_Check
	ret c
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	ldtx hl, Need2CardsInHandText
	cp 2
	ret

; carry if the computer has no Energy in its hand, and can do without 2 cards
ScavengerHunt_AICheck::
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	cp 4
	ccf
	ret nc
	farcall ListEnergyCardsInHand
	ret

ScavengerHuntEffect:
	call SetPowerUsed
	ld de, .PlayerHand
	ld hl, .ComputerHand
	call ChooseForPower
	ldh a, [hTempList]
	call .ReturnCard
	ldh a, [hTempList + 1]
	call .ReturnCard
	ld de, .PlayerDeck
	ld hl, .ComputerDeck
	call ChooseForPower
	call AddChosenDeckCardsToHandEffect
	jp FinishPower

.ReturnCard
	call RemoveCardFromHand
	jp ReturnCardToDeck

.PlayerHand
	call .SetUpHand
	jp ChooseCards
.ComputerHand
	call .SetUpHand
	jp AIChooseCards
.SetUpHand
	call CreateHandCardList
	card_choice AnyCardFilter, Choose2ToReturnText, DuelistHandText, FALSE
	ld c, 2
	ret

.PlayerDeck
	call .SetUpDeck
	jp ChooseCards
.ComputerDeck
	call .SetUpDeck
	jp AIChooseCards
.SetUpDeck
	call CreateDeckCardList
	card_choice EnergyFilter, ChooseEnergyFromDeckText, DuelistDeckText, TRUE
	ld c, 1
	ret

; ---- wave 1: Trainers

TeamAquaConspirator_PlayerSelection:
	call TeamAquaConspirator_SetUp
	jp ChooseCards

TeamAquaConspirator_AISelection:
	call TeamAquaConspirator_SetUp
	jp AIChooseCards

TeamAquaConspirator_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseBasicAquaOrEnergyText, DuelistDeckText, TRUE
	ld c, 2
	ret
.Filter
	push af
	call BasicEnergyFilter
	pop bc
	ret c
	ld a, b
	call BasicPokemonFilter
	ret nc
	ld hl, TeamAquaIDs
	jp LoadedCard2IDFilter

RelicHunter_PlayerSelection:
	call RelicHunter_SetUp
	jp ChooseCards

RelicHunter_AISelection:
	call RelicHunter_SetUp
	jp AIChooseCards

RelicHunter_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseSupporterOrStadiumText, DuelistDeckText, TRUE
	ld c, 2
	ret
.Filter
	call SupporterFilter
	ret c
	bank1call GetLoadedCard1TrainerKind
	cp TRAINER_STADIUM
	scf
	ret z
	or a
	ret

ApricornMaker_PlayerSelection:
	call ApricornMaker_SetUp
	jp ChooseCards

ApricornMaker_AISelection:
	call ApricornMaker_SetUp
	jp AIChooseCards

ApricornMaker_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseBallText, DuelistDeckText, TRUE
	ld c, 2
	ret
.Filter
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, .IDs
	jp LoadedCard2IDFilter
.IDs
	dw POKE_BALL
	dw DUAL_BALL
	dw FRIEND_BALL
	dw TEAM_MAGMA_BALL
	dw MASTER_BALL
	dw FAST_BALL
	dw 0 ; end

TravelingSalesman_PlayerSelection:
	call TravelingSalesman_SetUp
	jp ChooseCards

TravelingSalesman_AISelection:
	call TravelingSalesman_SetUp
	jp AIChooseCards

TravelingSalesman_SetUp:
	call CreateDeckCardList
	card_choice .Filter, ChooseToolCardText, DuelistDeckText, TRUE
	ld c, 2
	ret
.Filter
	call LoadCardDataToBuffer1_FromDeckIndex
	bank1call GetLoadedCard1TrainerKind
	cp TRAINER_TOOL
	scf
	ret z
	or a
	ret

MasterBall_PlayerSelection:
	call MasterBall_SetUp
	jp ChooseCards

MasterBall_AISelection:
	call MasterBall_SetUp
	jp AIChooseCards

MasterBall_SetUp:
	ld c, 7
	call GetCardsAtTopOfDeck
	ld de, wDuelTempList
	call CopyCardsToList
	card_choice PokemonFilter, ChooseAPokemonShortText, Top7CardsText, TRUE
	ld c, 1
	ret

Juggler_SetUp:
	call CreateHandCardList
	card_choice BasicEnergyFilter, ChooseEnergyToThrowText, DuelistHandText, FALSE
	ld c, 1
	ret

; at least 1 card
Juggler_PlayerSelection:
	call Juggler_SetUp
	call ChooseCards
	ld a, TRUE
	ld [wCardChoiceOptional], a
	ld c, 1
	jp ChooseCards

Juggler_AISelection:
	call Juggler_SetUp
	inc c ; 2 cards
	jp AIChooseCards

; output: a = basic Energy cards in the turn holder's hand
Juggler_CountEnergyInHand::
	call Juggler_SetUp
	ld hl, wDuelTempList
	ld c, 0
.loop
	ld a, [hli]
	cp $ff
	ld a, c
	ret z
	dec hl
	ld a, [hli]
	push hl
	push bc
	call BasicEnergyFilter
	pop bc
	pop hl
	jr nc, .loop
	inc c
	jr .loop

JugglerEffect:
	ld hl, hTempList
	ld c, 1
.loop
	ld a, [hli]
	cp $ff
	jr z, .draw
	call RemoveCardFromHand
	call PutCardInDiscardPile
	inc c
	inc c
	jr .loop
.draw
	ld a, c
	cp 1
	ret z
	farcall DrawNCardsEffect
	ret

; [hTempList] = the first Evolution card from the top of the deck, or $ff
FastBall_FindCard:
	ld c, DECK_SIZE
	call GetCardsAtTopOfDeck
	inc c
.loop
	dec c
	ld a, $ff
	jr z, .got_card
	ld a, [hli]
	push af
	push hl
	push bc
	call EvolutionCardFilter
	pop bc
	pop hl
	jr c, .found
	pop af
	jr .loop
.found
	pop af
.got_card
	ldh [hTempList], a
	ld a, $ff
	ldh [hTempList + 1], a
	or a
	ret

FastBallEffect:
	ldh a, [hTempList]
	cp $ff
	jr z, .nothing
	call IsPlayerTurn2
	jr nc, .add_to_hand ; it's shown when it's added to the hand
	ldh a, [hTempList]
	ldtx hl, FastBallFoundText
	bank1call DisplayCardDetailScreen
	jr .add_to_hand
.nothing
	ldtx hl, FastBallNothingText
	call DrawWideTextBox_WaitForInput
.add_to_hand
	jp AddChosenDeckCardsToHandEffect
