; booster packs of a run that aren't random (see RunFillSpecialPack in engine/roguelike.asm).
; to pick them, the computer played about 20 duels with each of 10 evolution lines and 13 Basic Pokemon

; 4 of the Basic, 3 of the Stage 1 and 3 of the Stage 2
MACRO run_pack_line
	db BOOSTER_EVOLUTION_NEUTRAL ; for the picture
	tx \1 ; name
	dw \2, \3, \4
ENDM

; 3 of a Basic Pokemon, and 7 cards of a normal booster pack
MACRO run_pack_basic
	db BOOSTER_COLOSSEUM_NEUTRAL
	tx \1 ; name
	dw \2, NULL, NULL
ENDM

DEF RUN_SPECIAL_PACK_SIZE EQU 9

RunSpecialPacks:
	table_width RUN_SPECIAL_PACK_SIZE
	run_pack_line RunBlazikenPackName,   TORCHIC,    COMBUSKEN,     BLAZIKEN
	run_pack_line RunGardevoirPackName,  RALTS,      KIRLIA_LV30,   GARDEVOIR
	run_pack_line RunSceptilePackName,   TREECKO,    GROVYLE,       SCEPTILE_LV64
	run_pack_line RunMachampPackName,    MACHOP,     MACHOKE,       MACHAMP
	run_pack_line RunWalreinPackName,    SPHEAL,     SEALEO,        WALREIN
	run_pack_line RunSalamencePackName,  BAGON_LV12, SHELGON_LV34,  SALAMENCE_LV60
	run_pack_basic RunElectabuzzPackName, ELECTABUZZ_EX
	run_pack_basic RunScytherPackName,    SCYTHER_EX
	run_pack_basic RunHitmonchanPackName, HITMONCHAN_EX
	run_pack_basic RunLaprasPackName,     LAPRAS_EX
DEF NUM_RUN_SPECIAL_PACKS EQU 10
	assert_table_length NUM_RUN_SPECIAL_PACKS
