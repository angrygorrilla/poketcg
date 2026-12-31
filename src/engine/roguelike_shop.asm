; the shop of a run. it opens after each boss battle that doesn't end the run, won or lost,
; and stays open until the player leaves. everything about it is saved in wRunData

; items of the shop, in order. each one's price is in RunShopPrices
	const_def
	const RUN_SHOP_PACK         ; booster pack from a set that the player chooses
	const RUN_SHOP_STAPLE       ; staple Trainer
	const RUN_SHOP_STAPLE_2     ; another one
	const RUN_SHOP_RARE_STAPLE  ; one of the rare ones
	const RUN_SHOP_SPECIAL_PACK ; one of RunSpecialPacks
	const RUN_SHOP_AUGMENT
	const RUN_SHOP_LOSS         ; removes a loss
DEF NUM_RUN_SHOP_ITEMS EQU const_value
	const RUN_SHOP_LEAVE

RunShopPrices:
	table_width 1
	db 3  ; RUN_SHOP_PACK
	db 3  ; RUN_SHOP_STAPLE
	db 3  ; RUN_SHOP_STAPLE_2
	db 6  ; RUN_SHOP_RARE_STAPLE
	db 8  ; RUN_SHOP_SPECIAL_PACK
	db 8  ; RUN_SHOP_AUGMENT
	db 10 ; RUN_SHOP_LOSS
	assert_table_length NUM_RUN_SHOP_ITEMS

; opens the shop if the battle that just ended was against a boss.
; it must be called before wRunBattle moves on
RunOpenShopAfterBoss:
	call RunGetBattle
	ld de, RUN_BATTLE_FLAGS
	add hl, de
	bit RUN_BATTLE_BOSS_F, [hl]
	ret z
	ld a, RUN_SHOP_NEW
	ld [wRunShopState], a
	ret

; adds a to the player's coins
RunAddCoins:
	ld hl, wRunCoins
	add [hl]
	jr nc, .got_coins
	ld a, $ff
.got_coins
	ld [hl], a
	ret

; if the shop is open, lets the player buy things until they leave
RunShop:
	ld a, [wRunShopState]
	or a ; RUN_SHOP_CLOSED
	ret z
	cp RUN_SHOP_NEW
	call z, RunStockShop
	xor a
.redraw
	push af
	call RunDrawShop
	ld hl, .MenuParams
	pop af
	push af
	call InitializeMenuParameters
	pop af
	call RunPrintShopDescription
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	ld a, [wCurMenuItem]
	push af
	call HandleMenuInput
	pop bc ; b = item before the input
	jr c, .pressed
	ld a, [wCurMenuItem]
	cp b
	call nz, RunPrintShopDescription
	jr .wait_input
.pressed
	ldh a, [hCurMenuItem]
	cp $ff
	jr z, .leave
	cp RUN_SHOP_LEAVE
	jr z, .leave
	push af
	ld [wRunShopItem], a
	call RunBuyShopItem
	pop af
	jr .redraw
.leave
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ld a, [wRunBattle]
	cp NUM_RUN_BATTLES - 1
	ldtx hl, RunLeaveShopText
	jr c, .got_leave_text
	ldtx hl, RunLeaveLastShopText
.got_leave_text
	call YesOrNoMenuWithText_SetCursorToYes
	ld a, RUN_SHOP_LEAVE
	jr c, .redraw
	xor a ; RUN_SHOP_CLOSED
	ld [wRunShopState], a
	jp RunSave

.MenuParams
	db 1, 2 ; cursor x, cursor y
	db 1 ; y displacement between items
	db NUM_RUN_SHOP_ITEMS + 1 ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

; picks what's for sale, and saves it so that turning the game off can't change it
RunStockShop:
	ld a, NUM_RUN_SHOP_PACKS
	ld [wRunShopPacks], a
	ld a, NUM_RUN_SHOP_AUGMENTS
	ld [wRunShopAugments], a
	; wRunRewardOffers is empty here. staples that are in it aren't picked again.
	; a = 0 if there are none left
	ld hl, wRunRewardOffers
	call RunPickStaple.PickCommon
	ld [wRunShopStaples + 0], a
	ld [hli], a
	call RunPickStaple.PickCommon
	ld [wRunShopStaples + 1], a
	xor a
	ld [hld], a
	ld [hl], a
	call RunPickStaple.PickRare
	ld [wRunShopStaples + 2], a
	call RunPickSpecialPack
	ld a, [wRunSpecialPack]
	ld [wRunShopSpecialPack], a
	or a
	jr z, .no_special_pack
	; it isn't given until it's bought
	ld c, a
	call RunPickSpecialPack.IsGiven
	ld a, e
	cpl
	and [hl]
	ld [hl], a
	xor a
	ld [wRunSpecialPack], a
.no_special_pack
	ld a, RUN_SHOP_OPEN
	ld [wRunShopState], a
	jp RunSave

; draws everything but the description of the item
RunDrawShop:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunShopTitleText
	call RunPrint
	ld c, 0
.loop_items
	push bc
	call RunGetShopItem
	pop bc
	push bc
	push af
	ld a, c
	add 2
	ld e, a
	ld d, 2
	call RunPrint
	pop af
	pop bc
	jr nc, .next_item
	push bc
	call RunGetShopPrice
	ld a, c
	add 2
	ld e, a
	ld d, 17
	ldtx hl, RunShopPriceText
	call RunPrint
	pop bc
.next_item
	inc c
	ld a, c
	cp NUM_RUN_SHOP_ITEMS
	jr c, .loop_items
	lb de, 2, 2 + RUN_SHOP_LEAVE
	ldtx hl, RunShopLeaveText
	call RunPrint
	lb de, 2, 10
;	fallthrough

; prints the player's coins at d, e
RunPrintCoins:
	ld a, [wRunCoins]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunCoinsText
	jp RunPrint

; input:
;	c = RUN_SHOP_* item
; output:
;	a, wTxRam3 = its price
RunGetShopPrice:
	ld b, 0
	ld hl, RunShopPrices
	add hl, bc
	xor a
	ld [wTxRam3 + 1], a
	ld a, [hl]
	ld [wTxRam3 + 0], a
	ret

; input:
;	c = RUN_SHOP_* item
; output:
;	carry set if it's for sale
;	hl = text with its name, or that it's sold out
;	wLoadedCard1 = the card, if it's a staple Trainer
RunGetShopItem:
	ld a, c
	or a ; RUN_SHOP_PACK
	jr z, .pack
	cp RUN_SHOP_SPECIAL_PACK
	jr c, .staple
	jr z, .special_pack
	cp RUN_SHOP_AUGMENT
	jr z, .augment
; RUN_SHOP_LOSS: once per run, and not when only the final boss is left, since that loss can't be survived
	ld a, [wRunLossTakenBack]
	or a
	jr nz, .sold_out
	ld a, [wRunBattle]
	cp NUM_RUN_BATTLES - 1
	jr nc, .sold_out
	ldtx hl, RunShopLossText
	scf
	ret
.pack
	ld a, [wRunShopPacks]
	or a
	jr z, .sold_out
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunShopPackText
	scf
	ret
.augment
	ld a, [wRunShopAugments]
	or a
	jr z, .sold_out
	ldtx hl, RunShopAugmentText
	scf
	ret
.staple
	call RunGetShopStaple
	ld a, [hl]
	or a
	jr z, .sold_out
	call RunGetStaple
	call LoadCardDataToBuffer1_FromCardID
	ld hl, wLoadedCard1Name
	jr .got_name
.special_pack
	ld a, [wRunShopSpecialPack]
	or a
	jr z, .sold_out
	ld [wRunSpecialPack], a
	call RunGetSpecialPackName
	xor a
	ld [wRunSpecialPack], a
	ld hl, wTxRam2
.got_name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	scf
	ret
.sold_out
	ldtx hl, RunSoldOutText
	or a
	ret

; returns hl = staple of item c in wRunShopStaples
RunGetShopStaple:
	ld b, 0
	ld hl, wRunShopStaples - RUN_SHOP_STAPLE
	add hl, bc
	ret

; returns a = how many copies of the staple of item c the player has
RunCountShopStaple:
	call RunGetShopStaple
	ld a, [hl]
	call RunGetStaple
	jp GetCardCountInCollectionAndDecks

; describes item a in the text box at the bottom
RunPrintShopDescription:
	push af
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	ld c, a
	cp RUN_SHOP_LEAVE
	ldtx hl, RunShopLeaveDescription
	jr z, .print
	push bc
	call RunGetShopItem
	pop bc
	ret nc ; sold out
	ld a, c
	or a ; RUN_SHOP_PACK
	ldtx hl, RunShopPackDescription
	jr z, .print
	cp RUN_SHOP_LOSS
	jr z, .loss
	cp RUN_SHOP_AUGMENT
	ldtx hl, RunShopAugmentDescription
	jr z, .print
	cp RUN_SHOP_SPECIAL_PACK
	jr z, .special_pack
	call RunCountShopStaple
	ldtx hl, RunShopStapleDescription
	jr .print_number
.special_pack
	ld a, [wRunShopSpecialPack]
	ld [wRunSpecialPack], a
	call RunGetSpecialPack
	xor a
	ld [wRunSpecialPack], a
	ld bc, RUN_SPECIAL_PACK_SIZE - 2 ; the Stage 2, or NULL for a Basic Pokemon
	add hl, bc
	ld a, [hli]
	or [hl]
	ldtx hl, RunShopBasicPackDescription
	jr z, .print
	ldtx hl, RunShopLinePackDescription
	jr .print
.loss
	ld a, [wRunLosses]
	ldtx hl, RunShopLossDescription
.print_number
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
.print
	lb de, 1, 14
	jp RunPrint

; the player chose wRunShopItem
RunBuyShopItem:
	call .GetItem
	jp nc, RunMessage ; sold out
	ld a, c
	cp RUN_SHOP_LOSS
	jr z, .loss
	cp RUN_SHOP_PACK
	jr z, .check_coins
	cp RUN_SHOP_SPECIAL_PACK
	jr z, .check_coins
	cp RUN_SHOP_AUGMENT
	jr z, .check_coins

; staple Trainer: show it first
	call RunOpenCardPage
	call RunDrawShop
	farcall FlashWhiteScreen
	call .GetItem
	call RunCountShopStaple
	cp MAX_NUM_SAME_NAME_CARDS
	jr c, .check_coins
	ldtx hl, RunShopEnoughText
	jp RunMessage

.loss
	ld a, [wRunLosses]
	or a
	jr nz, .check_coins
	ldtx hl, RunShopNoLossesText
	jp RunMessage

.check_coins
	ld a, [wRunShopItem]
	ld c, a
	call RunGetShopPrice
	ld b, a
	ld a, [wRunCoins]
	cp b
	ldtx hl, RunShopNeedCoinsText
	jp c, RunMessage

	ld a, c
	or a ; RUN_SHOP_PACK
	jr nz, .get_name
	call RunChooseShopSet
	ret c
	jr .confirm
.get_name
	call .GetItem
	ld a, l
	ld [wTxRam2 + 0], a
	ld a, h
	ld [wTxRam2 + 1], a
.confirm
	ld a, [wRunShopItem]
	ld c, a
	call RunGetShopPrice
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ld a, c
	or a ; RUN_SHOP_PACK
	ldtx hl, RunShopBuyPackText
	jr z, .got_confirm_text
	cp RUN_SHOP_AUGMENT
	ldtx hl, RunShopBuyAugmentText
	jr z, .got_confirm_text
	cp RUN_SHOP_LOSS
	ldtx hl, RunShopBuyLossText
	jr z, .got_confirm_text
	ldtx hl, RunShopBuyText
.got_confirm_text
	call YesOrNoMenuWithText_SetCursorToYes
	ret c

; the coins and the item are crossed off before it's given, so turning the game off can't repeat it
	ld a, [wRunShopItem]
	ld c, a
	call RunGetShopPrice
	ld b, a
	ld a, [wRunCoins]
	sub b
	ld [wRunCoins], a
	xor a
	ld [wAnotherBoosterPack], a
	ld a, c
	or a ; RUN_SHOP_PACK
	jr z, .give_pack
	cp RUN_SHOP_LOSS
	jr z, .give_loss
	cp RUN_SHOP_SPECIAL_PACK
	jr z, .give_special_pack
	cp RUN_SHOP_AUGMENT
	jr z, .give_augment

	call RunGetShopStaple
	ld a, [hl]
	ld [hl], 0
	push af
	call RunSave
	pop af
	jp RunGiveStaple

.give_augment
	ld hl, wRunShopAugments
	dec [hl]
	ld a, TRUE
	ld [wRunRewardAugment], a
	call RunSave
	jp RunGiveAugment

.give_loss
	ld hl, wRunLosses
	dec [hl]
	ld a, TRUE
	ld [wRunLossTakenBack], a
	call RunSave
	call RunDrawShop
	farcall FlashWhiteScreen
	ld a, [wRunLosses]
	ld [wTxRam3 + 0], a
	xor a
	ld [wTxRam3 + 1], a
	ldtx hl, RunShopLossTakenBackText
	jp RunMessage

.give_pack
	ld hl, wRunShopPacks
	dec [hl]
	call RunSave
	ld a, [wRunShopSet]
	jr .open_pack

.give_special_pack
	ld a, [wRunShopSpecialPack]
	ld [wRunSpecialPack], a
	ld c, a
	call RunPickSpecialPack.IsGiven
	ld a, [hl]
	or e
	ld [hl], a
	xor a
	ld [wRunShopSpecialPack], a
	call RunSave
	call RunGetSpecialPack
	ld a, [hl] ; RUN_SPECIAL_PACK_BOOSTER
.open_pack
	ld b, a
	xor a ; DOUBLE_SPACED
	ld [wLineSeparation], a
	ld a, b
	farcall GiveBoosterPack
	xor a
	ld [wRunSpecialPack], a
	ret

; c = the item, and the output of RunGetShopItem for it
.GetItem
	ld a, [wRunShopItem]
	ld c, a
	push bc
	call RunGetShopItem
	pop bc
	ret

; asks for the set of the booster pack to buy
; output:
;	wRunShopSet = BOOSTER_* constant
;	wTxRam2 = its name
;	carry set if B was pressed
RunChooseShopSet:
	call RunClearScreen
	lb de, 0, 0
	lb bc, 20, 12
	call DrawRegularTextBox
	lb de, 1, 0
	ldtx hl, RunShopSetTitleText
	call RunPrint
	ld c, 0
.loop_print
	push bc
	ld a, c
	call RunGetPack
	inc hl
	ld a, c
	add 2
	ld e, a
	ld d, 2
	call .PrintFromHL
	pop bc
	inc c
	ld a, c
	cp NUM_RUN_PACKS
	jr c, .loop_print
	lb de, 2, 10
	call RunPrintCoins
	xor a
	ld hl, .MenuParams
	call InitializeMenuParameters
	xor a
	call .PrintDescription
	farcall FlashWhiteScreen
.wait_input
	call DoFrameIfLCDEnabled
	call UpdateRNGSources
	ld a, [wCurMenuItem]
	push af
	call HandleMenuInput
	pop bc ; b = item before the input
	jr c, .pressed
	ld a, [wCurMenuItem]
	cp b
	call nz, .PrintDescription
	jr .wait_input
.pressed
	ldh a, [hCurMenuItem]
	cp $ff
	scf
	ret z
	call RunGetPack
	ld a, [hli]
	ld [wRunShopSet], a
	ld a, [hli]
	ld [wTxRam2 + 0], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	or a
	ret

; prints what is in set a
.PrintDescription
	push af
	lb de, 0, 12
	lb bc, 20, 6
	call DrawRegularTextBox
	pop af
	call RunGetPack
	inc hl
	inc hl
	inc hl
	lb de, 1, 14
.PrintFromHL
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp RunPrint

.MenuParams
	db 1, 2 ; cursor x, cursor y
	db 1 ; y displacement between items
	db NUM_RUN_PACKS ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0
