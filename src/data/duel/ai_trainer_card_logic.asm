MACRO? ai_trainer_card_logic
	db \1 ; AI_TRAINER_CARD_PHASE_* constant
	dw \2 ; ID of trainer card
	dw \3 ; function for AI decision to play card
	dw \4 ; function for AI playing the card
ENDM

AITrainerCardLogic:
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_07, POTION,                 AIDecide_Potion_Phase07,                 AIPlay_Potion
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_10, POTION,                 AIDecide_Potion_Phase10,                 AIPlay_Potion
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_08, SUPER_POTION,           AIDecide_SuperPotion_Phase08,            AIPlay_SuperPotion
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_11, SUPER_POTION,           AIDecide_SuperPotion_Phase11,            AIPlay_SuperPotion
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_13, DEFENDER,               AIDecide_Defender_Phase13,               AIPlay_Defender
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_14, DEFENDER,               AIDecide_Defender_Phase14,               AIPlay_Defender
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_13, STRENGTH_CHARM,              AIDecide_StrengthCharm_Phase13,              AIPlay_StrengthCharm
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_14, STRENGTH_CHARM,              AIDecide_StrengthCharm_Phase14,              AIPlay_StrengthCharm
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_09, SWITCH,                 AIDecide_Switch,                         AIPlay_Switch
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_07, POKEMON_REVERSAL,           AIDecide_PokemonReversal,                     AIPlay_PokemonReversal
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_10, POKEMON_REVERSAL,           AIDecide_PokemonReversal,                     AIPlay_PokemonReversal
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_04, BILL,                   AIDecide_Bill,                           AIPlay_Bill
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_05, ENERGY_REMOVAL_2,         AIDecide_EnergyRemoval2,                  AIPlay_EnergyRemoval2
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_05, SUPER_ENERGY_REMOVAL,   AIDecide_SuperEnergyRemoval,             AIPlay_SuperEnergyRemoval
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_07, RARE_CANDY,        AIDecide_RareCandy,                 AIPlay_RareCandy
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_15, PROFESSOR_OAK,          AIDecide_ProfessorOak,                   AIPlay_ProfessorOak
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_10, ENERGY_RESTORE,       AIDecide_EnergyRestore,                AIPlay_EnergyRestore
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_11, SUPER_ENERGY_RETRIEVAL, AIDecide_SuperEnergyRetrieval,           AIPlay_SuperEnergyRetrieval
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_06, POKEMON_NURSE,         AIDecide_PokemonNurse,                  AIPlay_PokemonNurse
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_15, COPYCAT, AIDecide_Copycat,           AIPlay_Copycat
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_12, ENERGY_SEARCH,          AIDecide_EnergySearch,                   AIPlay_EnergySearch
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_03, POKEDEX,                AIDecide_Pokedex,                        AIPlay_Pokedex
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_07, DOUBLE_FULL_HEAL,              AIDecide_DoubleFullHeal,                       AIPlay_DoubleFullHeal
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_10, MR_FUJI,                AIDecide_MrFuji,                         AIPlay_MrFuji
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_10, SUPER_SCOOP_UP,               AIDecide_SuperScoopUp,                        AIPlay_SuperScoopUp
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_02, MAINTENANCE,            AIDecide_Maintenance,                    AIPlay_Maintenance
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_03, RECYCLE,                AIDecide_Recycle,                        AIPlay_Recycle
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_15, DESERT_SHAMAN,                   AIDecide_DesertShaman,                           AIPlay_DesertShaman
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_04, ITEM_FINDER,            AIDecide_ItemFinder,                     AIPlay_ItemFinder
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_01, IMAKUNI_CARD,           AIDecide_Imakuni,                        AIPlay_Imakuni
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_01, GAMBLER,                AIDecide_Gambler,                        AIPlay_Gambler
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_05, REVIVE,                 AIDecide_Revive,                         AIPlay_Revive
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_13, POKEMON_FLUTE,          AIDecide_PokemonFlute,                   AIPlay_PokemonFlute
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_05, CLEFAIRY_DOLL,          AIDecide_ClefairyDollOrMysteriousFossil, AIPlay_ClefairyDollOrMysteriousFossil
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_05, MYSTERIOUS_FOSSIL,      AIDecide_ClefairyDollOrMysteriousFossil, AIPlay_ClefairyDollOrMysteriousFossil
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_02, POKE_BALL,              AIDecide_Pokeball,                       AIPlay_Pokeball
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_02, COMPUTER_SEARCH,        AIDecide_ComputerSearch,                 AIPlay_ComputerSearch
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_02, ELMS_TRAINING_METHOD,         AIDecide_ElmsTrainingMethod,                  AIPlay_ElmsTrainingMethod
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_15, PROFESSOR_OAKS_RESEARCH, AIDecide_ProfessorOaksResearch,         AIPlay_ProfessorOak
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_15, PROFESSOR_BIRCH,        AIDecide_ProfessorBirch,                 AIPlay_ProfessorOak
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_13, ORAN_BERRY,             AIDecide_OranBerry,                      AIPlay_Tool
	ai_trainer_card_logic AI_TRAINER_CARD_PHASE_13, DESERT_RUINS,           AIDecide_DesertRuins,                    AIPlay_Bill
	db $ff
