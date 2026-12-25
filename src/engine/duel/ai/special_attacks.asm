; this function handles attacks with the SPECIAL_AI_HANDLING set,
; and makes specific checks in each of these attacks
; to either return a positive score (value above $80)
; or a negative score (value below $80).
; input:
;	hTempPlayAreaLocation_ff9d = location of card with attack.
HandleSpecialAIAttacks:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex

	cp16 NIDORANF
	jp z, .NidoranFCallForFamily
	cp16 ODDISH
	jp z, .CallForFamily
	cp16 BELLSPROUT
	jp z, .CallForFamily
	cp16 EXEGGUTOR
	jp z, .Teleport
	cp16 SCYTHER
	jp z, .SwordsDanceAndFocusEnergy
	cp16 KRABBY
	jp z, .CallForFamily
	cp16 VAPOREON_LV29
	jp z, .SwordsDanceAndFocusEnergy
	cp16 ELECTRODE_LV42
	jp z, .ChainLightning
	cp16 MAROWAK_LV26
	jp z, .CallForFriend
	cp16 MEW_LV23
	jp z, .DevolutionBeam
	cp16 JIGGLYPUFF_LV13
	jp z, .FriendshipSong
	cp16 PORYGON
	jp z, .Conversion
	cp16 MEWTWO_ALT_LV60
	jp z, .EnergyAbsorption
	cp16 MEWTWO_LV60
	jp z, .EnergyAbsorption
	cp16 NINETALES_LV35
	jp z, .MixUp
	cp16 ZAPDOS_LV68
	jp z, .BigThunder
	cp16 KANGASKHAN
	jp z, .Fetch
	cp16 DUGTRIO
	jp z, .Earthquake
	cp16 ELECTRODE_LV35
	jp z, .EnergySpike
	cp16 EEVEE
	jp z, .SignsOfEvolution
	cp16 ANORITH_LV24
	jp z, .SignsOfEvolution
	cp16 OMANYTE
	jp z, .PutPokemonOnBench
	cp16 KABUTO
	jp z, .PutPokemonOnBench
	cp16 LILEEP_LV22
	jp z, .Lileep
	cp16 OMASTAR
	jp z, .Devolve
	cp16 PELIPPER_LV30
	jp z, .Stockpile
	cp16 SKITTY_LV12
	jp z, .PlusEnergy
	cp16 SHROOMISH_LV12
	jp z, .GrowthSpurt
	cp16 VIGOROTH_LV30
	jp z, .FocusEnergy
	cp16 LINOONE_LV26
	jp z, .SniffOut
	cp16 SKITTY_LV16
	jp z, .EnergyCatch
	cp16 DUNSPARCE
	jp z, .StrikeAndRun
	cp16 AZUMARILL
	jp z, .Drizzle
	cp16 WAILORD_EX
	jp z, .SuperDeepDive
	cp16 MAWILE
	jp z, .OpponentsHand
	cp16 SABLEYE
	jp z, .OpponentsHand
	cp16 PICHU
	jp z, .EnergyRetrieval
	cp16 AZURILL
	jp z, .DeckSearch
	cp16 ELEKID
	jp z, .DeckSearch
	cp16 WYNAUT
	jp z, .DeckSearch
	cp16 SCEPTILE_EX
	jp z, .GreenHeal
	cp16 RAYQUAZA_EX
	jp z, .SpiralGrowth
	cp16 TEAM_MAGMAS_NUMEL
	jp z, .Fetch
	cp16 TEAM_MAGMAS_ZANGOOSE
	jp z, .PutPokemonOnBench
	cp16 TEAM_MAGMAS_BALTOY
	jp z, .Baltoy
	cp16 DRAGONAIR
	jp z, .HyperBeam

; return zero score.
.zero_score
	xor a
	ret

; if any of card ID in a is found in deck,
; return a score of $80 + slots available in bench.
.CallForFamily:
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr nc, .zero_score
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_BENCH_POKEMON
	jr nc, .zero_score
	ld b, a
	ld a, MAX_BENCH_POKEMON
	sub b
	add $80
	ret

; if any of NidoranM or NidoranF is found in deck,
; return a score of $80 + slots available in bench.
.NidoranFCallForFamily:
	ld de, NIDORANM
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr c, .found_nidoran
	ld de, NIDORANF
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr nc, .zero_score
.found_nidoran
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON
	jr nc, .zero_score
	ld b, a
	ld a, MAX_PLAY_AREA_POKEMON
	sub b
	add $80
	ret

; checks for certain card IDs of Fighting color in deck.
; if any of them are found, return a score of
; $80 + slots available in bench.
.CallForFriend:
	ld de, MAKUHITA
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr c, .found_fighting_card
	ld de, ONIX
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr c, .found_fighting_card
	ld de, CUBONE
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr c, .found_fighting_card
	ld de, RHYHORN
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	jr c, .found_fighting_card
	jr .zero_score
.found_fighting_card
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_BENCH_POKEMON
	jr nc, .zero_score
	ld b, a
	ld a, MAX_BENCH_POKEMON
	sub b
	add $80
	ret

; if any basic cards are found in deck,
; return a score of $80 + slots available in bench.
.FriendshipSong:
	call CheckIfAnyBasicPokemonInDeck
	jp nc, .zero_score
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON
	jp nc, .zero_score
	ld b, a
	ld a, MAX_PLAY_AREA_POKEMON
	sub b
	add $80
	ret

; if AI decides to retreat, return a score of $80 + 10.
.Teleport:
	call AIDecideWhetherToRetreat
	jp nc, .zero_score
	ld a, $8a
	ret

; tests for the following conditions:
; - player is under No Damage substatus;
; - second attack is unusable;
; - second attack deals no damage;
; if any are true, returns score of $80 + 5.
.SwordsDanceAndFocusEnergy:
	ld a, [wAICannotDamage]
	or a
	jr nz, .swords_dance_focus_energy_success
	ld a, SECOND_ATTACK
	ld [wSelectedAttack], a
	call CheckIfSelectedAttackIsUnusable
	jr c, .swords_dance_focus_energy_success
	ld a, SECOND_ATTACK
	call EstimateDamage_VersusDefendingCard
	ld a, [wDamage]
	or a
	jp nz, .zero_score
.swords_dance_focus_energy_success
	ld a, $85
	ret

; checks player's active card color, then
; loops through own bench looking for a Pokémon
; with that same color.
; if none are found, returns score of $80 + 2.
.ChainLightning:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	ld b, a
	ld a, DUELVARS_BENCH
	call GetTurnDuelistVariable
.loop_chain_lightning_bench
	ld a, [hli]
	cp $ff
	jr z, .chain_lightning_success
	push bc
	call GetCardIDFromDeckIndex
	call GetCardType
	pop bc
	cp b
	jr nz, .loop_chain_lightning_bench
	jp .zero_score
.chain_lightning_success
	ld a, $82
	ret

.DevolutionBeam:
	call LookForCardThatIsKnockedOutOnDevolution
	jp nc, .zero_score
	ld a, $85
	ret

; first checks if card is confused, and if so return 0.
; then checks number of Pokémon in bench that are viable to use:
; - if that number is < 2  and this attack is Conversion 1 OR
; - if that number is >= 2 and this attack is Conversion 2
; then return score of $80 + 2.
; otherwise return score of $80 + 1.
.Conversion:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	and CNF_SLP_PRZ
	cp CONFUSED
	jp z, .zero_score

	ld a, [wSelectedAttack]
	or a
	jr nz, .conversion_2

; conversion 1
	call CountNumberOfSetUpBenchPokemon
	cp 2
	jr c, .low_conversion_score
	ld a, $82
	ret

.conversion_2
	call CountNumberOfSetUpBenchPokemon
	cp 2
	jr nc, .low_conversion_score
	ld a, $82
	ret

.low_conversion_score
	ld a, $81
	ret

; if any Psychic Energy is found in the Discard Pile,
; return a score of $80 + 2.
.EnergyAbsorption:
	ld de, PSYCHIC_ENERGY
	ld a, CARD_LOCATION_DISCARD_PILE
	call LookForCardIDInLocation_Bank5
	jp nc, .zero_score
	ld a, $82
	ret

; if player has cards in hand, AI calls Random:
; - 1/3 chance to encourage attack regardless;
; - 1/3 chance to dismiss attack regardless;
; - 1/3 change to make some checks to player's hand.
; AI tallies number of basic cards in hand, and if this
; number is >= 2, encourage attack.
; otherwise, if it finds an evolution card in hand that
; can evolve a card in player's deck, encourage.
; if encouraged, returns a score of $80 + 3.
.MixUp:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	or a
	ret z

	ld a, 3
	call Random
	or a
	jr z, .encourage_mix_up
	dec a
	ret z
	call SwapTurn
	call CreateHandCardList
	call SwapTurn
	or a
	ret z ; return if no hand cards (again)
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 3
	jr nc, .mix_up_check_play_area

	ld hl, wDuelTempList
	ld b, 0
.loop_mix_up_hand
	ld a, [hli]
	cp $ff
	jr z, .tally_basic_cards
	push bc
	call SwapTurn
	call LoadCardDataToBuffer2_FromDeckIndex
	call SwapTurn
	pop bc
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .loop_mix_up_hand
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop_mix_up_hand
	; is a basic Pokémon card
	inc b
	jr .loop_mix_up_hand
.tally_basic_cards
	ld a, b
	cp 2
	jr nc, .encourage_mix_up

; less than 2 basic cards in hand
.mix_up_check_play_area
	ld a, DUELVARS_ARENA_CARD
	call GetNonTurnDuelistVariable
.loop_mix_up_play_area
	ld a, [hli]
	cp $ff
	jp z, .zero_score
	push hl
	call SwapTurn
	call CheckForEvolutionInList
	call SwapTurn
	pop hl
	jr nc, .loop_mix_up_play_area

.encourage_mix_up
	ld a, $83
	ret

; return score of $80 + 3.
.BigThunder:
	ld a, $83
	ret

; dismiss attack if cards in deck <= 20.
; otherwise return a score of $80 + 0.
.Fetch:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp 41
	jp nc, .zero_score
	ld a, $80
	ret

; dismiss attack if number of own benched cards which would
; be KOd is greater than or equal to the number
; of prize cards left for player.
.Earthquake:
	ld a, DUELVARS_BENCH
	call GetTurnDuelistVariable

	lb de, 0, PLAY_AREA_BENCH_1 - 1
.loop_earthquake
	inc e
	ld a, [hli]
	cp $ff
	jr z, .count_prizes
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	; bug, GetTurnDuelistVariable clobbers hl
	; uncomment the following lines to preserve hl
	; push hl
	call GetTurnDuelistVariable
	; pop hl
	cp 20
	jr nc, .loop_earthquake
	inc d
	jr .loop_earthquake

.count_prizes
	; bug, this is supposed to count the player's prize cards
	; not the opponent's, missing calls to SwapTurn
	push de
	; call SwapTurn
	call CountPrizes
	; call SwapTurn
	pop de
	cp d
	jp c, .zero_score
	jp z, .zero_score
	ld a, $80
	ret

; if there's any lightning energy cards in deck,
; return a score of $80 + 3.
.EnergySpike:
	ld a, CARD_LOCATION_DECK
	ld de, LIGHTNING_ENERGY
	call LookForCardIDInLocation_Bank5
	jp nc, .zero_score
	call AIProcessButDontPlayEnergy_SkipEvolution
	jp nc, .zero_score
	ld a, $83
	ret

; use it unless it was already used last turn, or Spit Up would be a Knock Out
.Stockpile:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetTurnDuelistVariable
	bit SUBSTATUS3_STOCKPILE_F, [hl]
	jp nz, .zero_score
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 30 + 1
	jp c, .zero_score
	ld a, $82
	ret

; the same as Stockpile, but compare with Slash
.FocusEnergy:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetTurnDuelistVariable
	bit SUBSTATUS3_STOCKPILE_F, [hl]
	jp nz, .zero_score
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 40 + 1
	jp c, .zero_score
	ld a, $82
	ret

.SniffOut:
	farcall SniffOut_CheckDiscardPile
	jp c, .zero_score
	ld a, $81
	ret

; only without Energy in hand
.EnergyCatch:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	jp c, .zero_score
	farcall ListEnergyCardsInHand
	jp nc, .zero_score
	ld a, $83
	ret

.StrikeAndRun:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON - 1
	jp nc, .zero_score
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE
	jp nc, .zero_score
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	dec a
	ld a, $84
	ret nz
	ld a, $8c ; no Bench: a Knock Out would lose the duel
	ret

.Drizzle:
	farcall Drizzle_CheckHand
	jp c, .zero_score
	ld a, $83
	ret

; when Dwindling Wave is weak
.SuperDeepDive:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	cp 2
	jp c, .zero_score
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	cp 60
	jp c, .zero_score
	ld a, $84
	ret

; Scam and Supernatural
.OpponentsHand:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	cp 3
	jp c, .zero_score
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE - 10
	jp nc, .zero_score
	ld a, $81
	ret

.EnergyRetrieval:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	jp c, .zero_score
	ld a, $83
	ret

; Jump Catch, Gather Energy and Alluring Smile
.DeckSearch:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE - 5
	jp nc, .zero_score
	ld a, $83
	ret

.GreenHeal:
	farcall GreenHeal_AICheck
	jp nc, .zero_score
	ld a, $8a
	ret

; Psymist, or Pain Amplifier if at least 2 Pokemon have damage counters
.Baltoy:
	ld a, [wSelectedAttack]
	or a ; cp FIRST_ATTACK
	ld a, $82
	ret z
	farcall PainAmplifier_AICheck
	ld a, c
	cp 2
	jp c, .zero_score
	add $82
	ret

.SpiralGrowth:
	farcall CreateEnergyCardListFromDiscardPile_OnlyBasic
	jp c, .zero_score
	ld a, $82
	ret

.GrowthSpurt:
	farcall GrowthSpurt_CheckHand
	jp c, .zero_score
	ld a, $84
	ret

.PlusEnergy:
	farcall PlusEnergy_CheckHand
	jp c, .zero_score
	ld a, $84
	ret

; Influence is the first attack, and Time Spiral the second
.Lileep:
	ld a, [wSelectedAttack]
	or a
	jr nz, .Devolve
	ld hl, .InfluenceIDs
.loop_influence
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jp z, .zero_score ; nothing to look for in the deck
	push hl
	ld a, CARD_LOCATION_DECK
	call LookForCardIDInLocation_Bank5
	pop hl
	jr nc, .loop_influence
	jr .PutPokemonOnBench

.InfluenceIDs
	dw OMANYTE
	dw KABUTO
	dw LILEEP_LV22
	dw LILEEP_LV24
	dw ANORITH_LV24
	dw ANORITH_LV26
	dw 0 ; end

; the emptier the Bench, the better
.PutPokemonOnBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
	ld a, 4
	sub b
	jp c, .zero_score
	jp z, .zero_score
	inc a
	add $80
	ret

; best if it Knocks Out a Pokemon, by taking away the HP of its Evolution card
.Devolve:
	call LookForCardThatIsKnockedOutOnDevolution
	ld a, $86
	ret c
	call SwapTurn
	farcall FindFirstNonBasicCardInPlayArea
	call SwapTurn
	jp nc, .zero_score
	ld a, $82
	ret

; use it if there's no Evolution of this Pokemon in hand but there's one in the deck
.SignsOfEvolution:
	call CreateHandCardList
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	push af
	call CheckForEvolutionInList
	pop bc
	jp c, .zero_score
	ld a, b
	call CheckForEvolutionInDeck
	jp nc, .zero_score
	ld a, $85
	ret

; only incentivize attack if player's active card,
; has any energy cards attached, and if so,
; return a score of $80 + 3.
.HyperBeam:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call CountNumberOfEnergyCardsAttached
	call SwapTurn
	or a
	jr z, .hyper_beam_neutral
	ld a, $83
	ret
.hyper_beam_neutral
	ld a, $80
	ret

; called when second attack is determined by AI to have
; more AI score than the first attack, so that it checks
; whether the first attack is a better alternative.
CheckWhetherToSwitchToFirstAttack:
; this checks whether the first attack is also viable
; (has more than minimum score to be used)
	ld a, [wFirstAttackAIScore]
	cp $50
	jr c, .keep_second_attack

; first attack has more than minimum score to be used,
; check if it can KO, in case it can't
; then the AI keeps second attack as selection.
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	; a = FIRST_ATTACK_OR_PKMN_POWER
	call EstimateDamage_VersusDefendingCard
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	ld hl, wDamage
	sub [hl] ; HP - damage
	jr z, .check_flag
	jr nc, .keep_second_attack ; cannot KO

; first attack can ko, check flags from second attack
; in case its effect is to heal user or nullify/weaken damage
; next turn, keep second attack as the option.
.check_flag
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ld d, a
	ld a, [wAIBestAttack]
	ld e, a
	call CopyAttackDataAndDamage_FromDeckIndex
	ld a, ATTACK_FLAG2_ADDRESS | HEAL_USER_F
	call CheckLoadedAttackFlag
	jr c, .keep_second_attack
	ld a, ATTACK_FLAG2_ADDRESS | NULLIFY_OR_WEAKEN_ATTACK_F
	call CheckLoadedAttackFlag
	jr c, .keep_second_attack
; switch to first attack
	xor a ; FIRST_ATTACK_OR_PKMN_POWER
	ld [wSelectedAttack], a
	ret
.keep_second_attack
	ld a, [wAIBestAttack]
	ld [wSelectedAttack], a
	ret

; returns carry if there are
; any basic Pokémon cards in deck.
CheckIfAnyBasicPokemonInDeck:
	ld e, 0
.loop
	ld a, DUELVARS_CARD_LOCATIONS
	add e
	call GetTurnDuelistVariable
	cp CARD_LOCATION_DECK
	jr nz, .next
	push de
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	pop de
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .next
	ld a, [wLoadedCard2Stage]
	or a
	jr z, .set_carry
.next
	inc e
	ld a, DECK_SIZE
	cp e
	jr nz, .loop
	or a
	ret
.set_carry
	scf
	ret
