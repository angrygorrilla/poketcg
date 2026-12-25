EffectCommands::
; Each attack has a two-byte effect pointer (attack's 7th param) that points to one of these structures.
; Similarly, trainer cards have a two-byte pointer (7th param) to one of these structures, which determines the card's function.
; Energy cards also point to one of these, but their data is just $00.
;	db EFFECTCMDTYPE_* ($01 - $0a)
;	dw Function
;	...
;	db $00

; Commands are associated to a time or a scope (EFFECTCMDTYPE_*) that determines when their function is executed during the turn.
; - EFFECTCMDTYPE_INITIAL_EFFECT_1: Executed right after attack or trainer card is used. Bypasses Smokescreen and Sand Attack effects.
; - EFFECTCMDTYPE_INITIAL_EFFECT_2: Executed right after attack, Pokemon Power, or trainer card is used.
; - EFFECTCMDTYPE_DISCARD_ENERGY: For attacks or trainer cards that require putting one or more attached energy cards into the discard pile.
; - EFFECTCMDTYPE_REQUIRE_SELECTION: For attacks, Pokemon Powers, or trainer cards requiring the user to select a card (from e.g. play area screen or card list).
; - EFFECTCMDTYPE_BEFORE_DAMAGE: Effect command of an attack executed prior to the damage step. For trainer card or Pokemon Power, usually the main effect.
; - EFFECTCMDTYPE_AFTER_DAMAGE: Effect command executed after the damage step.
; - EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN: For attacks that may result in the defending Pokemon being switched out. Called only for AI-executed attacks.
; - EFFECTCMDTYPE_PKMN_POWER_TRIGGER: Pokemon Power effects that trigger the moment the Pokemon card is played.
; - EFFECTCMDTYPE_AI: Used for AI scoring.
; - EFFECTCMDTYPE_AI_SELECTION: When AI is required to select a card

; Attacks that have an EFFECTCMDTYPE_REQUIRE_SELECTION also must have either an EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN or an
; EFFECTCMDTYPE_AI_SELECTION (for anything not involving switching the defending Pokemon), to handle selections involving the AI.

; Similar attack effects of different Pokemon cards all point to a different command list,
; even though in some cases their commands and function pointers match.

; Function name examples
;	PoisonEffect                     ; generic effect shared by multiple attacks.
;	Paralysis50PercentEffect         ;
;	NuzleafStiffenEffect              ; unique effect from an attack known by multiple cards.
;	SilcoonStiffenEffect             ;
;	AcidEffect                       ; unique effect from an attack known by a single card
;	FoulOdorEffect                   ;
;	SpitPoison_Poison50PercentEffect ; unique effect made of more than one command.
;	SpitPoison_AIEffect              ;

EkansSpitPoisonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpitPoison_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, SpitPoison_AIEffect
	db  $00

EkansWrapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ArbokTerrorStrikeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TerrorStrike_SwitchDefendingPokemon
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, TerrorStrike_50PercentSelectSwitchPokemon
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, TerrorStrike_50PercentSelectSwitchPokemon
	db  $00

ArbokPoisonFangEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	dbw EFFECTCMDTYPE_AI, PoisonFang_AIEffect
	db  $00

WeepinbellPoisonPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, WeepinbellPoisonPowder_AIEffect
	db  $00

VictreebelLureEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, VictreebelLure_AssertPokemonInBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, VictreebelLure_SwitchDefendingPokemon
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, VictreebelLure_SelectSwitchPokemon
	dbw EFFECTCMDTYPE_AI_SELECTION, VictreebelLure_GetBenchPokemonWithLowestHP
	db  $00

VictreebelAcidEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AcidEffect
	db  $00

GloomPoisonPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	dbw EFFECTCMDTYPE_AI, GloomPoisonPowder_AIEffect
	db  $00

GloomFoulOdorEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FoulOdorEffect
	db  $00

GolbatLeechLifeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GolbatLeechLifeEffect
	db  $00

VenonatStunSporeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

VenonatLeechLifeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, VenonatLeechLifeEffect
	db  $00

ScytherSwordsDanceEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SwordsDanceEffect
	db  $00

ZubatSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ZubatSupersonicEffect
	db  $00

ZubatLeechLifeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ZubatLeechLifeEffect
	db  $00

ExeggcuteHypnosisEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

ExeggcuteLeechSeedEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ExeggcuteLeechSeedEffect
	db  $00

KoffingFoulGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FoulGas_PoisonOrConfusionEffect
	dbw EFFECTCMDTYPE_AI, FoulGas_AIEffect
	db  $00

OddishStunSporeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

OddishSproutEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Sprout_CheckDeckAndPlayArea
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Sprout_PutInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Sprout_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Sprout_AISelectEffect
	db  $00

ExeggutorTeleportEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Teleport_CheckBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Teleport_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Teleport_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Teleport_AISelectEffect
	db  $00

ExeggutorBigEggsplosionEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BigEggsplosion_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, BigEggsplosion_AIEffect
	db  $00

NidokingThrashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Thrash_ModifierEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Thrash_RecoilEffect
	dbw EFFECTCMDTYPE_AI, Thrash_AIEffect
	db  $00

NidokingToxicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Toxic_DoublePoisonEffect
	dbw EFFECTCMDTYPE_AI, Toxic_AIEffect
	db  $00

NidoqueenBoyfriendsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BoyfriendsEffect
	db  $00

NidoranFFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranFFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidoranFFurySwipes_AIEffect
	db  $00

NidoranFCallForFamilyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, NidoranFCallForFamily_CheckDeckAndPlayArea
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, NidoranFCallForFamily_PutInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, NidoranFCallForFamily_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, NidoranFCallForFamily_AISelectEffect
	db  $00

NidoranMHornHazardEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, HornHazard_AIEffect
	db  $00

NidorinaSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidorinaSupersonicEffect
	db  $00

NidorinaDoubleKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidorinaDoubleKick_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidorinaDoubleKick_AIEffect
	db  $00

NidorinoDoubleKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidorinoDoubleKick_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidorinoDoubleKick_AIEffect
	db  $00

SceptileEnergyTransEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, EnergyTrans_CheckPlayArea
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyTrans_TransferEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EnergyTrans_AIEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyTrans_PrintProcedure
	db  $00

GrimerNastyGooEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

GrimerMinimizeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GrimerMinimizeEffect
	db  $00

MukToxicGasEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ToxicGasEffect
	db  $00

MukSludgeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, Sludge_AIEffect
	db  $00

BellsproutCallForFamilyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BellsproutCallForFamily_CheckDeckAndPlayArea
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BellsproutCallForFamily_PutInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, BellsproutCallForFamily_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, BellsproutCallForFamily_AISelectEffect
	db  $00

WeezingSmogEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, WeezingSmog_AIEffect
	db  $00

WeezingSelfdestructEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, WeezingSelfdestructEffect
	db  $00

VenomothShiftEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Shift_OncePerTurnCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Shift_ChangeColorEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Shift_PlayerSelectEffect
	db  $00

VenomothVenomPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VenomPowder_PoisonConfusion50PercentEffect
	dbw EFFECTCMDTYPE_AI, VenomPowder_AIEffect
	db  $00

VileplumeHealEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Heal_OncePerTurnCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Heal_RemoveDamageEffect
	db  $00

VileplumePetalDanceEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PetalDance_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, PetalDance_AIEffect
	db  $00

OmastarWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OmastarWaterGunEffect
	dbw EFFECTCMDTYPE_AI, OmastarWaterGunEffect
	db  $00

OmastarSpikeCannonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OmastarSpikeCannon_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, OmastarSpikeCannon_AIEffect
	db  $00

OmanyteWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OmanyteWaterGunEffect
	dbw EFFECTCMDTYPE_AI, OmanyteWaterGunEffect
	db  $00

GyaradosBubblebeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

KinglerFlailEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KinglerFlail_HPCheck
	dbw EFFECTCMDTYPE_AI, KinglerFlail_AIEffect
	db  $00

KrabbyCallForFamilyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, KrabbyCallForFamily_CheckDeckAndPlayArea
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, KrabbyCallForFamily_PutInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, KrabbyCallForFamily_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, KrabbyCallForFamily_AISelectEffect
	db  $00

MagikarpFlailEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MagikarpFlail_HPCheck
	dbw EFFECTCMDTYPE_AI, MagikarpFlail_AIEffect
	db  $00

PsyduckHeadacheEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HeadacheEffect
	db  $00

PsyduckFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsyduckFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, PsyduckFurySwipes_AIEffect
	db  $00

GolduckPsyshockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

GolduckHyperBeamEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GolduckHyperBeam_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, GolduckHyperBeam_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GolduckHyperBeam_AISelectEffect
	db  $00

ShellderSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ShellderSupersonicEffect
	db  $00

ShellderHideInShellEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HideInShellEffect
	db  $00

VaporeonQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VaporeonQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, VaporeonQuickAttack_AIEffect
	db  $00

VaporeonWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VaporeonWaterGunEffect
	dbw EFFECTCMDTYPE_AI, VaporeonWaterGunEffect
	db  $00

StarmieRecoverEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, StarmieRecover_CheckEnergyHP
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, StarmieRecover_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, StarmieRecover_HealEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, StarmieRecover_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, StarmieRecover_AISelectEffect
	db  $00

StarmieStarFreezeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

TentacruelSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TentacruelSupersonicEffect
	db  $00

TentacruelJellyfishStingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	dbw EFFECTCMDTYPE_AI, JellyfishSting_AIEffect
	db  $00

CloysterClampEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ClampEffect
	db  $00

CloysterSpikeCannonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CloysterSpikeCannon_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, CloysterSpikeCannon_AIEffect
	db  $00

ArticunoFreezeDryEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ArticunoBlizzardEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Blizzard_BenchDamage50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Blizzard_BenchDamageEffect
	db  $00

TentacoolCowardiceEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Cowardice_CheckUseAndBench
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Cowardice_ReturnToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Cowardice_PlayerSelectEffect
	db  $00

LaprasWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LaprasWaterGunEffect
	dbw EFFECTCMDTYPE_AI, LaprasWaterGunEffect
	db  $00

LaprasConfuseRayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

ArticunoQuickfreezeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Quickfreeze_InitialEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, Quickfreeze_Paralysis50PercentEffect
	db  $00

ArticunoIceBreathEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, IceBreath_ZeroDamage
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, IceBreath_RandomPokemonDamageEffect
	db  $00

VaporeonFocusEnergyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FocusEnergyEffect
	db  $00

ArcanineFlamethrowerEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ArcanineFlamethrower_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, ArcanineFlamethrower_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, ArcanineFlamethrower_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ArcanineFlamethrower_AISelectEffect
	db  $00

ArcanineTakeDownEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TakeDownEffect
	db  $00

ArcanineQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ArcanineQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, ArcanineQuickAttack_AIEffect
	db  $00

ArcanineFlamesOfRageEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FlamesOfRage_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, FlamesOfRage_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlamesOfRage_DamageBoostEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, FlamesOfRage_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FlamesOfRage_AISelectEffect
	dbw EFFECTCMDTYPE_AI, FlamesOfRage_AIEffect
	db  $00

NinetalesLureEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, NinetalesLure_CheckBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, NinetalesLure_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, NinetalesLure_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, NinetalesLure_AISelectEffect
	db  $00

NinetalesFireBlastEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FireBlast_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, FireBlast_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, FireBlast_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FireBlast_AISelectEffect
	db  $00

MoltresWildfireEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Wildfire_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Wildfire_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Wildfire_DiscardDeckEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, Wildfire_DiscardEnergyEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Wildfire_AISelectEffect
	db  $00

MoltresLv35DiveBombEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MoltresLv35DiveBomb_Success50PercentEffect
	dbw EFFECTCMDTYPE_AI, MoltresLv35DiveBomb_AIEffect
	db  $00

FlareonQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlareonQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, FlareonQuickAttack_AIEffect
	db  $00

FlareonFlamethrowerEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FlareonFlamethrower_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, FlareonFlamethrower_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, FlareonFlamethrower_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FlareonFlamethrower_AISelectEffect
	db  $00

MagmarFlamethrowerEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MagmarFlamethrower_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MagmarFlamethrower_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, MagmarFlamethrower_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MagmarFlamethrower_AISelectEffect
	db  $00

MagmarSmokescreenEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MagmarSmokescreenEffect
	db  $00

MagmarSmogEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, MagmarSmog_AIEffect
	db  $00

VulpixConfuseRayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

FlareonRageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlareonRage_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, FlareonRage_AIEffect
	db  $00

NinetalesMixUpEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MixUpEffect
	db  $00

NinetalesDancingEmbersEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DancingEmbers_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DancingEmbers_AIEffect
	db  $00

MoltresFiregiverEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Firegiver_InitialEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, Firegiver_AddToHandEffect
	db  $00

MoltresLv37DiveBombEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MoltresLv37DiveBomb_Success50PercentEffect
	dbw EFFECTCMDTYPE_AI, MoltresLv37DiveBomb_AIEffect
	db  $00

GengarCurseEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Curse_CheckDamageAndBench
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Curse_TransferDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Curse_PlayerSelectEffect
	db  $00

GengarDarkMindEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GengarDarkMind_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, GengarDarkMind_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GengarDarkMind_AISelectEffect
	db  $00

GastlySleepingGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepingGasEffect
	db  $00

GastlyDestinyBondEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DestinyBond_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DestinyBond_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DestinyBond_DestinyBondEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, DestinyBond_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DestinyBond_AISelectEffect
	db  $00

GastlyLickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

GastlyEnergyConversionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyConversion_CheckEnergy
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EnergyConversion_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyConversion_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, EnergyConversion_AISelectEffect
	db  $00

HaunterHypnosisEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

HaunterDreamEaterEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DreamEaterEffect
	db  $00

HaunterTransparencyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TransparencyEffect
	db  $00

HaunterNightmareEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

HypnoProphecyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Prophecy_CheckDeck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Prophecy_ReorderDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Prophecy_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Prophecy_AISelectEffect
	db  $00

HypnoDarkMindEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, HypnoDarkMind_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, HypnoDarkMind_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, HypnoDarkMind_AISelectEffect
	db  $00

DrowzeeConfuseRayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

MrMimeInvisibleWallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, InvisibleWallEffect
	db  $00

MrMimeMeditateEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MrMimeMeditate_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, MrMimeMeditate_AIEffect
	db  $00

MewPsywaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsywaveEffect
	db  $00

MewDevolutionBeamEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DevolutionBeam_CheckPlayArea
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DevolutionBeam_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DevolutionBeam_LoadAnimation
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DevolutionBeam_DevolveEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DevolutionBeam_AISelectEffect
	db  $00

MewNeutralizingShieldEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, NeutralizingShieldEffect
	db  $00

MewPsyshockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

MewtwoPsychicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Psychic_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Psychic_AIEffect
	db  $00

MewtwoBarrierEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Barrier_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Barrier_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Barrier_BarrierEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, Barrier_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Barrier_AISelectEffect
	db  $00

MewtwoAltEnergyAbsorptionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MewtwoAltEnergyAbsorption_CheckDiscardPile
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MewtwoAltEnergyAbsorption_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MewtwoAltEnergyAbsorption_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MewtwoAltEnergyAbsorption_AISelectEffect
	db  $00

MewtwoEnergyAbsorptionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MewtwoEnergyAbsorption_CheckDiscardPile
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MewtwoEnergyAbsorption_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MewtwoEnergyAbsorption_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MewtwoEnergyAbsorption_AISelectEffect
	db  $00

JynxDoubleslapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, JynxDoubleslap_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, JynxDoubleslap_AIEffect
	db  $00

JynxMeditateEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, JynxMeditate_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, JynxMeditate_AIEffect
	db  $00

MewMysteryAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MysteryAttack_RandomEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MysteryAttack_RecoverEffect
	dbw EFFECTCMDTYPE_AI, MysteryAttack_AIEffect
	db  $00

OnixHardenEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OnixHardenEffect
	db  $00

MachampStrikesBackEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, StrikesBackEffect
	db  $00

KabutoKabutoArmorEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, KabutoArmorEffect
	db  $00

KabutopsAbsorbEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, AbsorbEffect
	db  $00

CuboneSnivelEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SnivelEffect
	db  $00

CuboneRageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CuboneRage_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, CuboneRage_AIEffect
	db  $00

MarowakBonemerangEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Bonemerang_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, Bonemerang_AIEffect
	db  $00

MarowakCallforFriendEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MarowakCallForFamily_CheckDeckAndPlayArea
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MarowakCallForFamily_PutInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MarowakCallForFamily_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MarowakCallForFamily_AISelectEffect
	db  $00

MachokeKarateChopEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KarateChop_DamageSubtractionEffect
	dbw EFFECTCMDTYPE_AI, KarateChop_AIEffect
	db  $00

MachokeSubmissionEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SubmissionEffect
	db  $00

RhydonRamEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Ram_RecoilSwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Ram_SelectSwitchEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, Ram_SelectSwitchEffect
	db  $00

RhyhornLeerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LeerEffect
	db  $00

HitmonleeStretchKickEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, StretchKick_CheckBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, StretchKick_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, StretchKick_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, StretchKick_AISelectEffect
	db  $00

DugtrioEarthquakeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EarthquakeEffect
	db  $00

MarowakBoneAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BoneAttackEffect
	db  $00

MarowakWailEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Wail_BenchCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Wail_FillBenchEffect
	db  $00

ElectabuzzThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ElectabuzzThunderpunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Thunderpunch_ModifierEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Thunderpunch_RecoilEffect
	dbw EFFECTCMDTYPE_AI, Thunderpunch_AIEffect
	db  $00

ElectabuzzLightScreenEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LightScreenEffect
	db  $00

ElectabuzzQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectabuzzQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, ElectabuzzQuickAttack_AIEffect
	db  $00

ZapdosThunderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ZapdosThunder_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ZapdosThunder_RecoilEffect
	db  $00

ZapdosThunderboltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderboltEffect
	db  $00

ZapdosThunderstormEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderstormEffect
	db  $00

JolteonQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, JolteonQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, JolteonQuickAttack_AIEffect
	db  $00

JolteonPinMissileEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PinMissile_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, PinMissile_AIEffect
	db  $00

FlyingPikachuThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

FlyingPikachuFlyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fly_Success50PercentEffect
	dbw EFFECTCMDTYPE_AI, Fly_AIEffect
	db  $00

PikachuThunderJoltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderJolt_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderJolt_RecoilEffect
	db  $00

PikachuSparkEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Spark_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Spark_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Spark_AISelectEffect
	db  $00

PikachuLv16GrowlEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PikachuLv16GrowlEffect
	db  $00

PikachuLv16ThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

PikachuAltLv16GrowlEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PikachuAltLv16GrowlEffect
	db  $00

PikachuAltLv16ThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ElectrodeChainLightningEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ChainLightningEffect
	db  $00

RaichuAgilityEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RaichuAgilityEffect
	db  $00

RaichuThunderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RaichuThunder_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RaichuThunder_RecoilEffect
	db  $00

RaichuGigashockEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Gigashock_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Gigashock_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Gigashock_AISelectEffect
	db  $00

ZapdosPealOfThunderEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PealOfThunder_InitialEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, PealOfThunder_RandomlyDamageEffect
	db  $00

ZapdosBigThunderEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BigThunderEffect
	db  $00

ElectrodeSonicboomEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectrodeSonicboom_UnaffectedByColorEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ElectrodeSonicboom_NullEffect
	dbw EFFECTCMDTYPE_AI, ElectrodeSonicboom_UnaffectedByColorEffect
	db  $00

ElectrodeEnergySpikeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySpike_DeckCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EnergySpike_AttachEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergySpike_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, EnergySpike_AISelectEffect
	db  $00

JolteonDoubleKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, JolteonDoubleKick_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, JolteonDoubleKick_AIEffect
	db  $00

JolteonStunNeedleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

EeveeTailWagEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TailWagEffect
	db  $00

EeveeQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EeveeQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, EeveeQuickAttack_AIEffect
	db  $00

DragoniteStepInEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, StepIn_BenchCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, StepIn_SwitchEffect
	db  $00

DragoniteLv45SlamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragoniteLv45Slam_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DragoniteLv45Slam_AIEffect
	db  $00

SnorlaxThickSkinnedEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThickSkinnedEffect
	db  $00

SnorlaxBodySlamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

FarfetchdLeekSlapEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, LeekSlap_OncePerDuelCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LeekSlap_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, LeekSlap_SetUsedThisDuelFlag
	dbw EFFECTCMDTYPE_AI, LeekSlap_AIEffect
	db  $00

KangaskhanFetchEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FetchEffect
	db  $00

KangaskhanCometPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CometPunch_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, CometPunch_AIEffect
	db  $00

DragonairSlamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragonairSlam_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DragonairSlam_AIEffect
	db  $00

DragonairHyperBeamEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DragonairHyperBeam_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DragonairHyperBeam_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DragonairHyperBeam_AISelectEffect
	db  $00

WigglytuffLullabyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

WigglytuffDoTheWaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoTheWaveEffect
	dbw EFFECTCMDTYPE_AI, DoTheWaveEffect
	db  $00

JigglypuffLullabyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

JigglypuffFirstAidEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FirstAid_DamageCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FirstAid_HealEffect
	db  $00

JigglypuffDoubleEdgeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, JigglypuffDoubleEdgeEffect
	db  $00

LickitungTongueWrapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

LickitungSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LickitungSupersonicEffect
	db  $00

PorygonConversion1EffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Conversion1_WeaknessCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Conversion1_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Conversion1_ChangeWeaknessEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Conversion1_AISelectEffect
	db  $00

PorygonConversion2EffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Conversion2_ResistanceCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Conversion2_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Conversion2_ChangeResistanceEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Conversion2_AISelectEffect
	db  $00

ChanseyScrunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ScrunchEffect
	db  $00

ChanseyDoubleEdgeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ChanseyDoubleEdgeEffect
	db  $00

RaticateSuperFangEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SuperFang_HalfHPEffect
	dbw EFFECTCMDTYPE_AI, SuperFang_AIEffect
	db  $00

TrainerCardAsPokemonEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, TrainerCardAsPokemon_BenchCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TrainerCardAsPokemon_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, TrainerCardAsPokemon_PlayerSelectSwitch
	db  $00

DragoniteHealingWindEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, HealingWind_InitialEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, HealingWind_PlayAreaHealEffect
	db  $00

DragoniteLv41SlamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragoniteLv41Slam_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DragoniteLv41Slam_AIEffect
	db  $00

DittoMorphEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MorphEffect
	db  $00

JigglypuffFriendshipSongEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FriendshipSong_BenchCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FriendshipSong_AddToBench50PercentEffect
	db  $00

JigglypuffExpandEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ExpandEffect
	db  $00

DoubleColorlessEnergyEffectCommands:
	db  $00

PsychicEnergyEffectCommands:
	db  $00

FightingEnergyEffectCommands:
	db  $00

LightningEnergyEffectCommands:
	db  $00

WaterEnergyEffectCommands:
	db  $00

FireEnergyEffectCommands:
	db  $00

GrassEnergyEffectCommands:
	db  $00

EnergySwitchEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySwitch_Check
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, EnergySwitch_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, EnergySwitch_MoveEnergyEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, EnergySwitch_AISelection
	db  $00

MagneticStormEffectCommands:
	db  $00

EnergyRemoval2EffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyRemoval_EnergyCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, EnergyRemoval_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyRemoval2_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, EnergyRemoval_AISelection
	db  $00

EnergyRestoreEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyRestore_DiscardPileCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyRestore_AddToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyRestore_PlayerSelection
	db  $00

EnergySearchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergySearch_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergySearch_PlayerSelection
	db  $00

StevensAdviceEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, StevensAdvice_HandDeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, StevensAdvice_DrawEffect
	db  $00

PotionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Potion_DamageCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Potion_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Potion_HealEffect
	db  $00

LanettesNetSearchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, LanettesNetSearch_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, LanettesNetSearch_AISelection
	db  $00

DualBallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, DualBall_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, DualBall_AISelection
	db  $00

LumBerryEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Tool_PlayAreaCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, Tool_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Tool_AttachEffect
	db  $00

FossilEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Fossil_BenchCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fossil_PlaceInPlayAreaEffect
	db  $00

DoubleFullHealEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FullHeal_StatusCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FullHeal_ClearStatusEffect
	db  $00

CopycatEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, CopycatEffect
	db  $00

OracleEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Oracle_ReorderDeckEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Oracle_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Oracle_AISelection
	db  $00

MrBrineysCompassionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ScoopUp_BenchCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, MrBriney_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ReturnPokemonAndCardsToHandEffect
	db  $00

StrengthCharmEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Tool_PlayAreaCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, Tool_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Tool_AttachEffect
	db  $00

SwitchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Switch_BenchCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Switch_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Switch_SwitchEffect
	db  $00

PokemonNurseEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, PokemonNurse_DamageCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, PokemonNurse_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, PokemonNurse_HealDiscardEnergyEffect
	db  $00

FriendBallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, FriendBall_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, FriendBall_AISelection
	db  $00

RareCandyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, RareCandy_HandPlayAreaCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, RareCandy_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RareCandy_EvolveEffect
	db  $00

SuperScoopUpEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ScoopUp_BenchCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, ScoopUp_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SuperScoopUp_ReturnToHandEffect
	db  $00

ElmsTrainingMethodEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergySearch_AddToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, ElmsTrainingMethod_PlayerSelection
	db  $00

PokenavEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Pokenav_ReorderDeckEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Pokenav_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Pokenav_AISelection
	db  $00

TvReporterEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, TvReporter_DrawDiscardEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, TvReporter_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, TvReporter_AISelection
	db  $00

DesertShamanEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DesertShamanEffect
	db  $00

UndergroundExpeditionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, UndergroundExpedition_AddToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, UndergroundExpedition_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, UndergroundExpedition_AISelection
	db  $00

PokeBallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PokeBall_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PokeBall_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, PokeBall_PlayerSelection
	db  $00

TownVolunteersEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, TownVolunteers_DiscardPileCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, TownVolunteers_ReturnToDeckEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, TownVolunteers_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, TownVolunteers_AISelection
	db  $00

CrystalShardEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Tool_PlayAreaCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, Tool_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Tool_AttachEffect
	db  $00

WallysTrainingEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, WallysTraining_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, WallysTraining_EvolveEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, WallysTraining_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, WallysTraining_AISelection
	db  $00

WarpPointEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, WarpPoint_BenchCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, WarpPoint_SwitchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, WarpPoint_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, WarpPoint_AISelection
	db  $00

LadyOutingEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergySearch_DeckCheck
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, LadyOuting_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, LadyOuting_AISelection
	db  $00

PokemonReversalEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, GustOfWind_BenchCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, GustOfWind_PlayerSelection
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PokemonReversal_SwitchEffect
	db  $00

; ---- effects for cards added by this hack ----

ScytherRazorEdgeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ZangooseStomp_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, ZangooseStomp_AIEffect
	db  $00

GrowlitheFetchStickEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FetchEffect
	db  $00

LaprasSeaLullabyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

VoltorbStaticSparkEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

OnixStoneGripEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

DrowzeeDrowsyHazeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Sleep50PercentEffect
	db  $00

DrowzeeDreamNibbleEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TreeckoLeechSeedEffect
	db  $00

EeveeCuriousSniffEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FetchEffect
	db  $00

SnorlaxContagiousYawnEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

OranBerryEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Tool_PlayAreaCheck
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, Tool_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Tool_AttachEffect
	db  $00

ProfessorBirchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ProfessorBirch_HandDeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ProfessorBirchEffect
	db  $00

; a Stadium has no effect when played, only while it is in play
DesertRuinsEffectCommands:
	db  $00

ProfessorOaksResearchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ProfessorOaksResearchEffect
	db  $00

; ---- Hoenn cards ----

GrovylePoisonBreathEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	db  $00

GrovyleSwiftEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectrodeSonicboom_UnaffectedByColorEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ElectrodeSonicboom_NullEffect
	dbw EFFECTCMDTYPE_AI, ElectrodeSonicboom_UnaffectedByColorEffect
	db  $00

SceptileLizardPoisonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LizardPoisonEffect
	db  $00

SceptileTailRapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TailRap_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, TailRap_AIEffect
	db  $00

TorchicFireworksEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fireworks_CoinEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Fireworks_DiscardEffect
	db  $00

CombuskenDoubleKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragoniteLv45Slam_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DragoniteLv45Slam_AIEffect
	db  $00

BlazikenFirestarterEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Firestarter_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Firestarter_AttachEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Firestarter_PlayerSelectEffect
	db  $00

BlazikenFireStreamEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CombuskenFlamethrower_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, CombuskenFlamethrower_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FireStream_BenchDamageEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, CombuskenFlamethrower_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, CombuskenFlamethrower_AISelectEffect
	db  $00

MudkipFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranFFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidoranFFurySwipes_AIEffect
	db  $00

MarshtompBubbleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

SwampertWaterCallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, WaterCall_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WaterCall_AttachEffect
	db  $00

SwampertHypnoSplashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

RaltsHypnoblastEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

KirliaDazzleDanceEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

KirliaLifeDrainEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LifeDrainEffect
	dbw EFFECTCMDTYPE_AI, LifeDrain_AIEffect
	db  $00

GardevoirPsyShadowEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PsyShadow_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsyShadow_AttachEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, PsyShadow_PlayerSelectEffect
	db  $00

GardevoirEnergyBurstEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyBurst_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, EnergyBurst_AIEffect
	db  $00

PoochyenaShadowBindEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ShadowBindEffect
	db  $00

MightyenaAmbushEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Ambush_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Ambush_AIEffect
	db  $00

WurmpleSignsOfEvolutionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SignsOfEvolution_DeckCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SignsOfEvolution_AddToHandEffect
	db  $00

WurmplePoisonBarbEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	db  $00

SilcoonHardCocoonEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, TransparencyEffect
	db  $00

SilcoonGooeyThreadEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ShadowBindEffect
	db  $00

BeautiflyStunSporeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

BeautiflyParallelGainEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FieldMedicEffect
	db  $00

ShroomishSleepPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

BreloomBattleBlastEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BattleBlastEffect
	dbw EFFECTCMDTYPE_AI, BattleBlastEffect
	db  $00

SlakothClawEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, HornHazard_AIEffect
	db  $00

SlakothSlackOffEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SlackOff_CheckDamage
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SlackOffEffect
	db  $00

VigorothFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TripleCoin20_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, TripleCoin20_AIEffect
	db  $00

VigorothRageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CuboneRage_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, CuboneRage_AIEffect
	db  $00

SlakingLazyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, TransparencyEffect
	db  $00

SlakingCriticalMoveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DiscardBasicEnergy_Check1
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DiscardBasicEnergy_PlayerSelect1
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, LoafAroundEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, DiscardBasicEnergy_Discard1
	dbw EFFECTCMDTYPE_AI_SELECTION, DiscardBasicEnergy_AISelect
	db  $00

NosepassInvisibleHandEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, InvisibleHand_Check
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SearchDeck_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SearchDeck_PlayerSelect1
	dbw EFFECTCMDTYPE_AI_SELECTION, SearchDeck_AISelect1
	db  $00

NosepassRepulsionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Repulsion_CheckBench
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Repulsion_CoinEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Repulsion_ReturnEffect
	db  $00

SkittyMinorErrandEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SearchDeck_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SearchDeck_PlayerSelect2Energy
	dbw EFFECTCMDTYPE_AI_SELECTION, SearchDeck_AISelect2Energy
	db  $00

SkittyLullabyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepEffect
	db  $00

SkittyLungeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, Lunge_AIEffect
	db  $00

DelcattyEnergyDrawEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, EnergyDraw_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyDraw_DiscardDrawEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyDraw_PlayerSelectEffect
	db  $00

DelcattyMaxEnergySourceEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MaxEnergySourceEffect
	dbw EFFECTCMDTYPE_AI, MaxEnergySource_AIEffect
	db  $00

ZigzagoonFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranFFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidoranFFurySwipes_AIEffect
	db  $00

LinooneSeekOutEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SearchDeck_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SearchDeck_PlayerSelect2
	dbw EFFECTCMDTYPE_AI_SELECTION, SearchDeck_AISelect2
	db  $00

LinooneContinuousHeadbuttEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ContinuousHeadbutt_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, ContinuousHeadbutt_AIEffect
	db  $00

MakuhitaFlingEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FlingSwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FlingSelectEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, FlingSelectEffect
	db  $00

HariyamaShoveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

HariyamaSlapDownEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SlapDown_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SlapDown_AIEffect
	db  $00

PhanpyTremblerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ClampEffect
	db  $00

DonphanRendEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Rend_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Rend_AIEffect
	db  $00

DonphanDoubleSpinEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleSpin_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DoubleSpin_AIEffect
	db  $00

WailmerRestEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, WailmerRestEffect
	db  $00

WailmerWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WailmerWaterGunEffect
	dbw EFFECTCMDTYPE_AI, WailmerWaterGunEffect
	db  $00

WailordTakeDownEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, WailordTakeDown_RecoilEffect
	db  $00

NumelBurnOffEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Burn50PercentEffect
	db  $00

CameruptLavaBurnEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GengarDarkMind_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, GengarDarkMind_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GengarDarkMind_AISelectEffect
	db  $00

CameruptFireSpinEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DiscardBasicEnergy_Check2
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DiscardBasicEnergy_PlayerSelect2
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, DiscardBasicEnergy_Discard2
	dbw EFFECTCMDTYPE_AI_SELECTION, DiscardBasicEnergy_AISelect
	db  $00

AronDoubleStabEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleStab_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DoubleStab_AIEffect
	db  $00

LaironMagnitudeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, LaironMagnitudeEffect
	db  $00

LaironOneTwoStrikeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OneTwoStrike_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, OneTwoStrike_AIEffect
	db  $00

AggronRetaliateEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Retaliate_DamageEffect
	dbw EFFECTCMDTYPE_AI, Retaliate_AIEffect
	db  $00

AggronDoubleLariatEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleLariat_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DoubleLariat_AIEffect
	db  $00

MetalEnergyEffectCommands:
	db  $00

DarknessEnergyEffectCommands:
	db  $00

SeedotSurpriseAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, HornHazard_AIEffect
	db  $00

NuzleafSteadyPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SteadyPunch_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SteadyPunch_AIEffect
	db  $00

ShiftryFeintAttackEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FeintAttack_DamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FeintAttack_AISelectEffect
	db  $00

LotadBlotEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Blot_HealEffect
	db  $00

LombreSurpriseEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SurpriseEffect
	db  $00

LombreFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TripleCoin20_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, TripleCoin20_AIEffect
	db  $00

LudicoloRainDishEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, TransparencyEffect
	db  $00

LudicoloHydroPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HydroPunchEffect
	dbw EFFECTCMDTYPE_AI, HydroPunchEffect
	db  $00

WingullSurpriseAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, Expect0To20_AIEffect
	db  $00

PelipperWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PelipperWaterGunEffect
	dbw EFFECTCMDTYPE_AI, PelipperWaterGunEffect
	db  $00

ElectrikeSuperThunderWaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ElectrikeChargeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Charge_CheckDiscardPile
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Charge_AttachEffect
	db  $00

ManectricThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Paralysis50PercentEffect
	db  $00

ManectricGigashockEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Gigashock_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Gigashock2_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Gigashock2_AISelectEffect
	db  $00

ManectricAttractCurrentEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EnergySpike_AttachEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, AttractCurrent_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, AttractCurrent_AISelectEffect
	db  $00

SwellowDriveOffEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DriveOff_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DriveOff_SwitchEffect
	db  $00

VolbeatToxicVibrationEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ToxicVibrationEffect
	db  $00

IllumiseChaoticNoiseEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ChaoticNoiseEffect
	db  $00

ZangooseTargetSlashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TargetSlash_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, TargetSlash_AIEffect
	db  $00

ZangooseSuperSlashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SuperSlash_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SuperSlash_AIEffect
	db  $00

SeviperExtraPoisonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ExtraPoison_StatusEffect
	db  $00

SeviperDeadlyPoisonEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DeadlyPoison_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DeadlyPoison_PoisonEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DeadlyPoison_AISelectEffect
	db  $00

DuskullDarkMindEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GengarDarkMind_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, GengarDarkMind_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GengarDarkMind_AISelectEffect
	db  $00

DuskullSurpriseEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SurpriseEffect
	db  $00

DuskullConfuseRayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

DusclopsJudgementEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Judgement_KnockOutEffect
	dbw EFFECTCMDTYPE_AI, Judgement_AIEffect
	db  $00

ElectrikeThunderJoltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderJolt_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderJolt_RecoilEffect
	db  $00

ManectricThunderJoltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderJolt_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderJolt_RecoilEffect
	db  $00

VolbeatPesterEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Pester_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Pester_AIEffect
	db  $00

IllumisePesterEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Pester_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Pester_AIEffect
	db  $00

DuskullHauntEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectrodeSonicboom_UnaffectedByColorEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ElectrodeSonicboom_NullEffect
	dbw EFFECTCMDTYPE_AI, ElectrodeSonicboom_UnaffectedByColorEffect
	db  $00

DusclopsRandomCurseEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectrodeSonicboom_UnaffectedByColorEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ElectrodeSonicboom_NullEffect
	dbw EFFECTCMDTYPE_AI, ElectrodeSonicboom_UnaffectedByColorEffect
	db  $00

BeautiflyWitheringDustEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThickSkinnedEffect
	db  $00

ZangoosePoisonResistanceEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThickSkinnedEffect
	db  $00

IllumiseGlowingScreenEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThickSkinnedEffect
	db  $00

VolbeatUpliftingGlowEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThickSkinnedEffect
	db  $00

AmnesiaEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Amnesia_CheckAttacks
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PlayerPickAttackForAmnesia
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ApplyAmnesiaToAttack
	dbw EFFECTCMDTYPE_AI_SELECTION, Amnesia_AISelectEffect
	db  $00

ChanseyExHealingEggEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, HealingEgg_HealEffect
	db  $00

ChanseyExDoubleEdgeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ChanseyExDoubleEdgeEffect
	db  $00

ElectabuzzExQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectabuzzQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, ElectabuzzExQuickAttack_AIEffect
	db  $00

HitmonchanExSteadyPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SteadyPunch_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, HitmonchanExSteadyPunch_AIEffect
	db  $00

HitmonchanExSkyUppercutEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SkyUppercut_IgnoreResistanceEffect
	dbw EFFECTCMDTYPE_AI, SkyUppercut_AIEffect
	db  $00

LaprasExEnergyBallEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyBall_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, EnergyBall_AIEffect
	db  $00

LaprasExConfuseRayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ConfusionEffect
	db  $00

SneaselExDoubleScratchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleScratch_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DoubleScratch_AIEffect
	db  $00

SneaselExBeatUpEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BeatUp_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, BeatUp_AIEffect
	db  $00

AggronExRendEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Rend30_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Rend30_AIEffect
	db  $00

AggronExMetalSurgeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MetalSurge_BenchDamageEffect
	db  $00

GardevoirExFeedbackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Feedback_DamageEffect
	dbw EFFECTCMDTYPE_AI, Feedback_AIEffect
	db  $00

GardevoirExPsystormEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Psystorm_DamageEffect
	dbw EFFECTCMDTYPE_AI, Psystorm_AIEffect
	db  $00

RaichuExDazzleBlastEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Confusion50PercentEffect
	db  $00

MagmarExSuperSingeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BurnEffect
	db  $00

KoffingDoubleEdgeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Recoil10Effect
	db  $00

WeezingConfusionGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ConfusionEffect
	db  $00

WeezingPoisonSmogEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FireStream_BenchDamageEffect
	db  $00

ArcanineBurnUpEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BurnUp_DiscardEffect
	db  $00

GolduckChaosFlashEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, ChaosFlash_Check
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ChaosFlash_ConfuseEffect
	db  $00

GolduckSpecialBlowEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpecialBlow_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SpecialBlow_AIEffect
	db  $00

SeakingWaterArrowEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WaterArrow_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, WaterArrow_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, WaterArrow_AISelectEffect
	dbw EFFECTCMDTYPE_AI, WaterArrow_AIEffect
	db  $00

ElectabuzzThunderSpearEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderSpear_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderSpear_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FeintAttack_AISelectEffect
	dbw EFFECTCMDTYPE_AI, ThunderSpear_AIEffect
	db  $00

ElectabuzzPlasmaEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Plasma_AttachEffect
	db  $00

EeveeSignsOfEvolutionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EeveeSignsOfEvolution_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, EeveeSignsOfEvolution_AISelection
	db  $00

JolteonLightningStrikeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, LightningStrike_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LightningStrike_DamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, LightningStrike_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, LightningStrike_AISelectEffect
	dbw EFFECTCMDTYPE_AI, LightningStrike_AIEffect
	db  $00

VaporeonAquaSonicEffectCommands:
	db  $00

TeamAssemblyEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckDeckAndBenchSpace
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PutChosenCardsOnBenchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, TeamAssembly_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, TeamAssembly_AISelection
	db  $00

LileepInfluenceEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckDeckAndBenchSpace
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PutChosenCardsOnBenchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Influence_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Influence_AISelection
	db  $00

AnorithFastEvolutionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, FastEvolution_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, FastEvolution_AISelection
	db  $00

OmastarPullDownEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckOpponentHasEvolvedPokemon
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PullDown_DevolveEffect
	db  $00

LileepTimeSpiralEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckOpponentHasEvolvedPokemon
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, TimeSpiral_PlayerSelection
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, TimeSpiral_DevolveEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, TimeSpiral_AISelection
	db  $00

OmastarHydrocannonEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Hydrocannon_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, Hydrocannon_AIEffect
	db  $00

KabutopsExHydrocutterEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Hydrocutter_MultiplierEffect
	far_effect EFFECTCMDTYPE_AI, Hydrocutter_AIEffect
	db  $00

SpiralDrainEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, SpiralDrain_HealEffect
	db  $00

CradilyLurePoisonEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, LurePoison_SwitchAndPoisonEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, LurePoison_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, LurePoison_AISelection
	db  $00

HariyamaSuperSlapPushEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Damage20Effect
	dbw EFFECTCMDTYPE_AI, Damage20_AIEffect
	db  $00

HariyamaMegaThrowEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MegaThrow_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, MegaThrow_AIEffect
	db  $00

DiscardFromHandEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, DiscardRandomCardFromHandEffect
	db  $00

CantRetreatEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, CantRetreatEffect
	db  $00

PelipperStockpileEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, StockpileEffect
	db  $00

PelipperSpitUpEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, SpitUp_DamageEffect
	far_effect EFFECTCMDTYPE_AI, SpitUp_AIEffect
	db  $00

PelipperSwallowEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Swallow_DamageEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Swallow_HealEffect
	far_effect EFFECTCMDTYPE_AI, Swallow_AIEffect
	db  $00

SharpedoDarkSlashEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, DarkSlash_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DarkSlash_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, DarkSlash_DiscardEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, DarkSlash_AISelection
	db  $00

CombuskenLungeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	far_effect EFFECTCMDTYPE_AI, Lunge50_AIEffect
	db  $00

DelcattyEnergyCallEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, EnergyCall_AttachEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyCall_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, EnergyCall_AISelection
	db  $00

DelcattyCannonballEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Cannonball_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, Cannonball_AIEffect
	db  $00

KirliaRemovalBeamEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GolduckHyperBeam_DiscardEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, RemovalBeam_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, RemovalBeam_AISelection
	db  $00

AronTearyEyesEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, TearyEyesEffect
	db  $00

LinkBlastEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, LinkBlast_DamageEffect
	far_effect EFFECTCMDTYPE_AI, LinkBlast_AIEffect
	db  $00

SkittyPlusEnergyEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, PlusEnergy_CheckHand
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, PlusEnergy_PlayerSelection
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PlusEnergy_AttachEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, PlusEnergy_AISelection
	db  $00

PoisonBreath50EffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poison50PercentEffect
	db  $00

QuilavaBurningClawEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, BurningClaw_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, BurningClaw_BurnEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, DarkSlash_DiscardEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, BurningClaw_AISelection
	db  $00

TyphlosionExRingOfFireEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, RingOfFireEffect
	db  $00

TyphlosionExSplitBlastEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, DiscardAnyEnergy_PlayerSelection
	far_effect EFFECTCMDTYPE_DISCARD_ENERGY, DarkSlash_DiscardEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, DiscardAnyEnergy_AISelection
	db  $00

BaltoyRapidSpinEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, RapidSpin_SwitchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, RapidSpin_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, RapidSpin_AISelection
	far_effect EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, RapidSpin_OpponentSelection
	db  $00

ShroomishGrowthSpurtEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, GrowthSpurt_CheckHand
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, GrowthSpurt_AttachEffect
	db  $00

NuzleafRazorWindEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornHazard_NoDamage50PercentEffect
	far_effect EFFECTCMDTYPE_AI, RazorWind60_AIEffect
	db  $00

ShiftryFanAwayEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, FanAway_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, FanAway_ReturnEnergyEffect
	db  $00

ShiftryLightTouchThrowEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, LightTouchThrow_DamageEffect
	far_effect EFFECTCMDTYPE_AI, LightTouchThrow_AIEffect
	db  $00

XatuHealingWindEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, XatuHealingWind_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, XatuHealingWind_HealEffect
	db  $00

XatuPsyimpactEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Psyimpact_DamageCountersEffect
	far_effect EFFECTCMDTYPE_AI, Psyimpact_AIEffect
	db  $00

SandslashSandSwirlEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, SandSwirlEffect
	dbw EFFECTCMDTYPE_AI, Damage20_AIEffect
	db  $00

FearowRendEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, FearowRend_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, FearowRend_AIEffect
	db  $00

EspeonEnergyCrushEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyCrush_DamageEffect
	far_effect EFFECTCMDTYPE_AI, EnergyCrush_AIEffect
	db  $00

DelcattyUltraEnergySourceEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, UltraEnergySource_DamageEffect
	far_effect EFFECTCMDTYPE_AI, UltraEnergySource_AIEffect
	db  $00

KirliaLinkBlastEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, LinkBlast30_DamageEffect
	far_effect EFFECTCMDTYPE_AI, LinkBlast30_AIEffect
	db  $00

VigorothFocusedSlashEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, FocusedSlash_DamageEffect
	far_effect EFFECTCMDTYPE_AI, FocusedSlash_AIEffect
	db  $00

AronSteelHeadbuttEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, SteelHeadbutt_DamageEffect
	far_effect EFFECTCMDTYPE_AI, SteelHeadbutt_AIEffect
	db  $00

MarillDoubleBubbleEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleBubble_DamageEffect
	far_effect EFFECTCMDTYPE_AI, DoubleBubble_AIEffect
	db  $00

AzumarillMaxBubblesEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MaxBubbles_DamageEffect
	far_effect EFFECTCMDTYPE_AI, MaxBubbles_AIEffect
	db  $00

RaltsPsychicBoomEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, PsychicBoom_DamageEffect
	far_effect EFFECTCMDTYPE_AI, PsychicBoom_AIEffect
	db  $00

WailordExDwindlingWaveEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DwindlingWave_DamageEffect
	far_effect EFFECTCMDTYPE_AI, DwindlingWave_AIEffect
	db  $00

SteelixSpinningTailEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Damage20Effect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MetalSurge_BenchDamageEffect
	dbw EFFECTCMDTYPE_AI, Damage20_AIEffect
	db  $00

SlakothLazyPunchEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, LoafAroundEffect
	db  $00

LinooneSniffOutEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, SniffOut_CheckDiscardPile
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, EnergyRestore_AddToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, SniffOut_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, SniffOut_AISelection
	db  $00

SkittyEnergyCatchEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyRestore_DiscardPileCheck
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, EnergyRestore_AddToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyCatch_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, EnergyCatch_AISelection
	db  $00

DunsparceStrikeAndRunEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, StrikeAndRunEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, StrikeAndRun_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, StrikeAndRun_AISelection
	db  $00

AzumarillDrizzleEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Drizzle_CheckHand
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Drizzle_AttachEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Drizzle_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Drizzle_AISelection
	db  $00

WailordExSuperDeepDiveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Teleport_CheckBench
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, SuperDeepDiveEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Teleport_PlayerSelectEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, RapidSpin_AISelection
	db  $00

LunarEclipseEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, LunarEclipse_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, LunarEclipse_ChangeTypeEffect
	db  $00

SolarEclipseEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, SolarEclipse_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, SolarEclipse_ChangeTypeEffect
	db  $00

CosmicDrawEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CosmicDraw_Check
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, CosmicDraw_DrawEffect
	db  $00

MawileScamEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckOpponentHasHand
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Scam_ShuffleEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Scam_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Scam_AISelection
	db  $00

MawileMetalHookEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MetalHook_SwitchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, LurePoison_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, LurePoison_AISelection
	db  $00

SableyeSupernaturalEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckOpponentHasHand
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, SupernaturalEffect
	db  $00

SableyeDarkBindEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, DarkBind_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DarkBind_ParalyzeEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, DarkSlash_DiscardEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, DarkBind_AISelection
	db  $00

DoubleScratch20EffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleScratch20_DamageEffect
	far_effect EFFECTCMDTYPE_AI, DoubleScratch20_AIEffect
	db  $00

WobbuffetFlipOverEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, FlipOver_RecoilEffect
	db  $00

BabyEvolutionEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, BabyEvolution_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, BabyEvolution_EvolveEffect
	db  $00

PichuEnergyRetrievalEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyRestore_DiscardPileCheck
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, EnergyRetrieval_AttachEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyRetrieval_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, EnergyRetrieval_AISelection
	db  $00

AzurillJumpCatchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, JumpCatch_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, JumpCatch_AISelection
	db  $00

ElekidGatherEnergyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, GatherEnergy_AttachEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, GatherEnergy_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, GatherEnergy_AISelection
	db  $00

WynautAlluringSmileEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, AlluringSmile_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, AlluringSmile_AISelection
	db  $00

BlazikenExBlazeKickEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, BlazeKickEffect
	far_effect EFFECTCMDTYPE_AI, BlazeKick_AIEffect
	db  $00

BlazikenExVolcanicAshEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, VolcanicAsh_ArenaDamageEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, VolcanicAsh_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, VolcanicAsh_AISelection
	far_effect EFFECTCMDTYPE_DISCARD_ENERGY, VolcanicAsh_DiscardEffect
	far_effect EFFECTCMDTYPE_AI, VolcanicAsh_AIEffect
	db  $00

SwampertExHyperPumpEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, HyperPump_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, HyperPump_AIEffect
	db  $00

SwampertExCrushingWaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderSpear_ArenaDamageEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, CrushingWave_AfterDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FeintAttack_AISelectEffect
	dbw EFFECTCMDTYPE_AI, ThunderSpear_AIEffect
	db  $00

SceptileExGreenHealEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, GreenHeal_HealEffect
	db  $00

SceptileExPoisonRingEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonRingEffect
	db  $00

SceptileExSlashingStrikeEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, SlashingStrike_Check
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, StockpileEffect
	db  $00

SuicuneExEnergyFlipEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyFlip_BenchCheck
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, EnergyFlip_DamageMoveEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyFlip_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, EnergyFlip_AISelection
	db  $00

SuicuneExReverseStreamEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, ReverseStream_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, ReverseStream_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, ReverseStream_ReturnEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, ReverseStream_AISelection
	db  $00

RayquazaExSpiralGrowthEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyRestore_DiscardPileCheck
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, SpiralGrowthEffect
	db  $00

RayquazaExDragonBurstEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, DragonBurst_PlayerSelection
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DragonBurst_DamageEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, DragonBurst_DiscardEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, DragonBurst_AISelection
	far_effect EFFECTCMDTYPE_AI, DragonBurst_AIEffect
	db  $00

RandomSparkEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, RandomSpark_ArenaDamageEffect
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, RandomSpark_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FeintAttack_PlayerSelectEffect
	far_effect EFFECTCMDTYPE_AI_SELECTION, RandomSpark_AISelection
	far_effect EFFECTCMDTYPE_AI, RandomSpark_AIEffect
	db  $00

MagnetonMagneticFieldEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, MagneticField_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MagneticFieldEffect
	db  $00

MagnetonMagneticForceEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MagneticForce_DamageEffect
	far_effect EFFECTCMDTYPE_AI, MagneticForce_AIEffect
	db  $00

BellossomHealDanceEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, HealDance_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, HealDance_HealEffect
	db  $00

BellossomMiraclePowderEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MiraclePowder_StatusEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, MiraclePowder_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, MiraclePowder_AISelection
	db  $00

AquaManectricPowerShiftEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, PowerShift_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, PowerShift_MoveEffect
	db  $00

AquaManectricThundersparkEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Thunderspark_BenchDamageEffect
	db  $00

MagmaGroudonPulverizeEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Pulverize_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, Pulverize_AIEffect
	db  $00

MagmaZangooseCallForFamilyEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckDeckAndBenchSpace
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PutChosenCardsOnBenchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, MagmaCallForFamily_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, MagmaCallForFamily_AISelection
	db  $00

MagmaZangooseTeamPlayEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, TeamPlay_DamageEffect
	far_effect EFFECTCMDTYPE_AI, TeamPlay_AIEffect
	db  $00

MagmaBaltoyPsymistEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, Psymist_DamageCountersEffect
	db  $00

MagmaBaltoyPainAmplifierEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, PainAmplifier_DamageCountersEffect
	db  $00

MagmaClaydolMagmaSwitchEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, MagmaSwitch_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, MagmaSwitch_MoveEffect
	db  $00

MagmaClaydolDarkHandEffectCommands:
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, DarkHand_DamageBoostEffect
	far_effect EFFECTCMDTYPE_AI, DarkHand_AIEffect
	db  $00

MagmaCameruptOverheatEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_2, Overheat_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Overheat_AttachEffect
	db  $00

MagmaCameruptFlameBallEffectCommands:
	far_effect EFFECTCMDTYPE_AFTER_DAMAGE, FlameBall_MoveEnergyEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, FlameBall_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, FlameBall_AISelection
	db  $00

MaxieEffectCommands:
	far_effect EFFECTCMDTYPE_INITIAL_EFFECT_1, Maxie_Check
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, Maxie_PutOnBenchEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, Maxie_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, Maxie_AISelection
	db  $00

TeamMagmaBallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, TeamMagmaBall_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, TeamMagmaBall_AISelection
	db  $00

TeamMagmaConspiratorEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CheckIfDeckIsEmpty
	far_effect EFFECTCMDTYPE_BEFORE_DAMAGE, AddChosenDeckCardsToHandEffect
	far_effect EFFECTCMDTYPE_REQUIRE_SELECTION, TeamMagmaConspirator_PlayerSelection
	far_effect EFFECTCMDTYPE_AI_SELECTION, TeamMagmaConspirator_AISelection
	db  $00
