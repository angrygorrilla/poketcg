; attack slots 3 and 4 of Pokemon cards.
; a card's CARD_DATA_EXTRA_ATTACKS byte is its index in this table (0 = none).
; each entry has NUM_EXTRA_ATTACK_SLOTS attacks, in the same format as in data/cards.asm;
; unused slots are all 0.

MACRO no_attack
	ds ATTACK_DATA_LENGTH, 0
ENDM

	const_def 1
	const EXTRA_ATTACKS_AGGRON ; 1

ExtraAttackPointers::
	dw NULL
	dw AggronExtraAttacks

AggronExtraAttacks:
	; attack 3
	energy METAL, 2, COLORLESS, 3 ; energies
	tx DoubleLariatName ; name
	tx DoubleLariatDescription ; description
	dw NONE ; description (cont)
	db 70 ; damage
	db DAMAGE_X ; category
	dw AggronDoubleLariatEffectCommands ; effect commands
	db NONE ; flags 1
	db NONE ; flags 2
	db NONE ; flags 3
	db 0
	db ATK_ANIM_BIG_HIT ; animation

	; attack 4
	no_attack
