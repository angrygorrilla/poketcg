; moved here from text1.asm to make room for the new text offsets
IfHeadPlus10IfTails10ToYourselfText:
	text "If Heads, + 10 damage!"
	line "If Tails, +10 damage to yourself!"
	done

DamageToOppBenchIfHeadsDamageToYoursIfTailsText:
	text "10 damage to opponent's Bench if"
	line "Heads, damage to yours if Tails."
	done

IfHeadsChangeOpponentsActivePokemonText:
	text "If Heads, change opponent's"
	line "Active Pokémon."
	done

IfHeadsHealIsSuccessfulText:
	text "If Heads,"
	line "Heal is successful."
	done

IfTailsDamageToYourselfTooText:
	text "If Tails, <RAMNUM> damage"
	line "to yourself, too."
	done

SuccessCheckIfHeadsAttackIsSuccessfulText:
	text "Success check!!!"
	line "If Heads, Attack is successful!"
	done

TrainerCardSuccessCheckText:
	text "Trainer card success check!"
	line "If Heads, you're successful!"
	done

CardCheckIfHeads8CardsIfTails1CardText:
	text "Card check!"
	line "If Heads, 8 cards! If Tails, 1 card!"
	done

IfHeadsNoDamageNextTurnText:
	text "If Heads, you will not receive"
	line "damage during opponent's next turn!"
	done

UnusedText00f2: ; Unused
	text "Damage check"
	done

DamageCheckIfHeadsPlusDamageText:
	text "Damage check!"
	line "If Heads, +<RAMNUM> damage!!"
	done

DamageCheckIfHeadsXDamageText:
	text "Damage check!"
	line "If Heads, x <RAMNUM> damage!!"
	done

; ---- text added by this hack ----

RazorEdgeName:
	text "Razor Edge"
	done

FetchStickName:
	text "Fetch Stick"
	done

FlameDashName:
	text "Flame Dash"
	done

SeaLullabyName:
	text "Sea Lullaby"
	done

TidalWaveName:
	text "Tidal Wave"
	done

StaticSparkName:
	text "Static Spark"
	done

StoneGripName:
	text "Stone Grip"
	done

CaveInName:
	text "Cave-in"
	done

DrowsyHazeName:
	text "Drowsy Haze"
	done

DreamNibbleName:
	text "Dream Nibble"
	done

CuriousSniffName:
	text "Curious Sniff"
	done

PlayfulPounceName:
	text "Playful Pounce"
	done

ContagiousYawnName:
	text "Contagious Yawn"
	done

BellyFlopName:
	text "Belly Flop"
	done

RazorEdgeDescription:
	text "Flip a coin. If heads, this attack"
	line "does 20 damage plus 10 more damage;"
	line "if tails, this attack does 20 damage."
	done

DrawACardDescription:
	text "Draw a card."
	done

DreamNibbleDescription:
	text "If this attack damages the"
	line "Defending Pokémon, remove 1 damage"
	line "counter from this Pokémon."
	done

FieldMedicName:
	text "Field Medic"
	done

FieldMedicDescription:
	text "Remove 1 damage counter from each"
	line "of your Pokémon that has any."
	done

CarePackageName:
	text "Care Package"
	done

CarePackageDescription:
	text "Draw cards until you have 5 cards"
	line "in your hand."
	done

LuckyCoinsName:
	text "Lucky Coins"
	done

LuckyCoinsDescription:
	text "Flip 3 coins. For each heads,"
	line "draw a card."
	done

FreshStartName:
	text "Fresh Start"
	done

FreshStartDescription:
	text "Shuffle your hand into your deck,"
	line "then draw 5 cards."
	done

LuckyCoinsTossText:
	text "Card check!"
	line "Draw 1 card for each Heads!"
	done

TooManyCardsInHandText:
	text "You already have 5 or more"
	line "cards in your hand."
	done

MasonQuickStartText:
	text "Hello, <RAMNAME>!"
	line "You're ready to duel, I see."
	line "Let's get you a deck right away!"
	line "Now, <RAMNAME>, what kind"
	line "of Deck do you want?"
	done

TailSlapName:
	text "Tail Slap"
	done

WoodGeckoName:
	text "Wood Gecko"
	done

PoisonBreathName:
	text "Poison Breath"
	done

SwiftName:
	text "Swift"
	done

LizardPoisonName:
	text "Lizard Poison"
	done

LizardPoisonDescription:
	text "With 1 Energy attached to Sceptile,"
	line "the Defending Pokémon is now Asleep."
	line "With 2, it is now Poisoned instead."
	line "With 3 or more, it is now both"
	line "Asleep and Poisoned."
	done

TailRapName:
	text "Tail Rap"
	done

TailRapDescription:
	text "Flip 2 coins. This attack does 50"
	line "damage times the number of heads."
	done

FireworksName:
	text "Fireworks"
	done

FireworksDescription:
	text "Flip a coin. If tails, discard 1"
	line "<FIRE> Energy card attached to Torchic."
	done

ChickName:
	text "Chick"
	done

CombuskensDoubleKickDescription:
	text "Flip 2 coins. This attack does 40"
	line "damage times the number of heads."
	done

YoungFowlName:
	text "Young Fowl"
	done

FirestarterName:
	text "Firestarter"
	done

FirestarterDescription:
	text "Once during your turn (before your"
	line "attack), you may attach 1 <FIRE> Energy"
	line "card from your discard pile to 1 of"
	line "your Benched Pokémon. This power"
	line "can't be used if Blaziken is Asleep,"
	line "Confused, or Paralyzed."
	done

FireStreamName:
	text "Fire Stream"
	done

FireStreamDescription:
	text "Discard 1 <FIRE> Energy card attached to"
	line "Blaziken in order to use this"
	line "attack. Does 10 damage to each of"
	line "your opponent's Benched Pokémon."
	line "(Don't apply Weakness and Resistance"
	line "for Benched Pokémon.)"
	done

BlazeName:
	text "Blaze"
	done

MudkipsFurySwipesDescription:
	text "Flip 3 coins. This attack does 10"
	line "damage times the number of heads."
	done

MudFishName:
	text "Mud Fish"
	done

WaterCallName:
	text "Water Call"
	done

WaterCallDescription:
	text "Once during your turn (before your"
	line "attack), you may attach 1 <WATER> Energy"
	line "card from your hand to your Active"
	line "Pokémon. This power can't be used"
	line "if Swampert is Asleep, Confused, or"
	line "Paralyzed."
	done

HypnoSplashName:
	text "Hypno Splash"
	done

HypnoblastName:
	text "Hypnoblast"
	done

FeelingName:
	text "Feeling"
	done

DazzleDanceName:
	text "Dazzle Dance"
	done

LifeDrainName:
	text "Life Drain"
	done

LifeDrainDescription:
	text "Flip a coin. If heads, the Defending"
	line "Pokémon's remaining HP becomes 10."
	line "If tails, this attack does nothing."
	line "(Don't apply Weakness and Resistance"
	line "for this attack.)"
	done

EmotionName:
	text "Emotion"
	done

PsyShadowName:
	text "Psy Shadow"
	done

PsyShadowDescription:
	text "Once during your turn (before your"
	line "attack), you may attach 1 <PSYCHIC> Energy"
	line "card from your deck to 1 of your"
	line "Pokémon with more than 20 HP left."
	line "Put 2 damage counters on it. Then"
	line "shuffle your deck."
	done

PsyShadowDescriptionCont:
	text "This power can't be used if"
	line "Gardevoir is Asleep, Confused, or"
	line "Paralyzed."
	done

EnergyBurstName:
	text "Energy Burst"
	done

EnergyBurstDescription:
	text "Does 10 damage times the number of"
	line "Energy cards attached to Gardevoir"
	line "and the Defending Pokémon."
	done

EmbraceName:
	text "Embrace"
	done

ShadowBindName:
	text "Shadow Bind"
	done

ShadowBindDescription:
	text "The Defending Pokémon can't retreat"
	line "during your opponent's next turn."
	done

AmbushName:
	text "Ambush"
	done

AmbushDescription:
	text "Flip a coin. If heads, this attack"
	line "does 30 damage plus 30 more damage;"
	line "if tails, this attack does 30 damage."
	done

FireworksCheckText:
	text "Fireworks check! If Tails,"
	line "discard 1 <FIRE> Energy card."
	done

LifeDrainCheckText:
	text "Life Drain check! If Heads,"
	line "only 10 HP will remain!"
	done

NoWaterEnergyInHandText:
	text "There are no <WATER> Energy cards"
	line "in your hand."
	done

NoFireEnergyInDiscardPileText:
	text "There are no <FIRE> Energy cards"
	line "in your discard pile."
	done

NoPsychicEnergyInDeckText:
	text "There are no <PSYCHIC> Energy cards"
	line "in your deck."
	done

SignsOfEvolutionName:
	text "Signs of Evolution"
	done

SignsOfEvolutionDescription:
	text "Search your deck for a Silcoon card"
	line "and a Beautifly card and put them"
	line "into your hand. Shuffle your deck"
	line "afterward."
	done

PoisonBarbName:
	text "Poison Barb"
	done

HardCocoonName:
	text "Hard Cocoon"
	done

HardCocoonDescription:
	text "Whenever Silcoon would be damaged by"
	line "your opponent's attack, flip a coin."
	line "If heads, reduce that damage by 30."
	done

GooeyThreadName:
	text "Gooey Thread"
	done

ParallelGainName:
	text "Parallel Gain"
	done

ParallelGainDescription:
	text "Remove 1 damage counter from each of"
	line "your Pokémon, including Beautifly."
	done

SleepPowderName:
	text "Sleep Powder"
	done

BattleBlastName:
	text "Battle Blast"
	done

BattleBlastDescription:
	text "Does 40 damage plus 10 more damage"
	line "for each <FIGHTING> Energy attached to"
	line "Breloom."
	done

ClawName:
	text "Claw"
	done

TailsNoDamageDescription:
	text "Flip a coin. If tails, this attack"
	line "does nothing."
	done

SlackOffName:
	text "Slack Off"
	done

SlackOffDescription:
	text "Remove all damage counters from"
	line "Slakoth. Slakoth can't attack during"
	line "your next turn."
	done

SlackerName:
	text "Slacker"
	done

VigorothsFurySwipesDescription:
	text "Flip 3 coins. This attack does 20"
	line "damage times the number of heads."
	done

VigorothsRageDescription:
	text "Does 20 damage plus 10 more damage"
	line "for each damage counter on Vigoroth."
	done

WildMonkeyName:
	text "Wild Monkey"
	done

LazyName:
	text "Lazy"
	done

LazyDescription:
	text "As long as Slaking is your Active"
	line "Pokémon, your opponent can't choose"
	line "to use any Pokémon Powers."
	done

CriticalMoveName:
	text "Critical Move"
	done

CriticalMoveDescription:
	text "Discard 1 basic Energy card attached"
	line "to Slaking in order to use this"
	line "attack. Slaking can't attack during"
	line "your next turn."
	done

InvisibleHandName:
	text "Invisible Hand"
	done

InvisibleHandDescription:
	text "Use only if the Defending Pokémon is"
	line "an Evolved Pokémon. Search your deck"
	line "for any 1 card and put it into your"
	line "hand. Shuffle your deck afterward."
	done

RepulsionName:
	text "Repulsion"
	done

RepulsionDescription:
	text "Flip a coin. If heads, return the"
	line "Defending Pokémon and all cards"
	line "attached to it to your opponent's"
	line "hand. Can't be used if your opponent"
	line "has no Benched Pokémon."
	done

CompassName:
	text "Compass"
	done

NosepassName:
	text "Nosepass"
	done

MinorErrandRunningName:
	text "Minor Errand-Running"
	done

MinorErrandDescription:
	text "Search your deck for up to 2 basic"
	line "Energy cards and put them into your"
	line "hand. Shuffle your deck afterward."
	done

KittenName:
	text "Kitten"
	done

LungeName:
	text "Lunge"
	done

EnergyDrawName:
	text "Energy Draw"
	done

EnergyDrawDescription:
	text "Once during your turn (before your"
	line "attack), you may discard 1 Energy"
	line "card from your hand. Then draw 3"
	line "cards. This power can't be used if"
	line "Delcatty is Asleep, Confused, or"
	line "Paralyzed."
	done

MaxEnergySourceName:
	text "Max Energy Source"
	done

MaxEnergySourceDescription:
	text "Does 10 damage times the number of"
	line "Energy cards attached to Delcatty."
	done

PrimName:
	text "Prim"
	done

TinyRaccoonName:
	text "Tiny Raccoon"
	done

SeekOutName:
	text "Seek Out"
	done

SeekOutDescription:
	text "Search your deck for up to 2 cards"
	line "and put them into your hand. Shuffle"
	line "your deck afterward."
	done

ContinuousHeadbuttName:
	text "Continuous Headbutt"
	done

ContinuousHeadbuttDescription:
	text "Flip a coin until you get tails."
	line "This attack does 40 damage times the"
	line "number of heads."
	done

RushingName:
	text "Rushing"
	done

FlingName:
	text "Fling"
	done

FlingDescription:
	text "If your opponent has any Benched"
	line "Pokémon, he or she chooses 1 of them"
	line "and switches it with the Defending"
	line "Pokémon."
	done

GutsName:
	text "Guts"
	done

ShoveName:
	text "Shove"
	done

SlapDownName:
	text "Slap Down"
	done

SlapDownDescription:
	text "Flip 2 coins. This attack does 40"
	line "damage plus 10 more damage for each"
	line "heads."
	done

ArmThrustName:
	text "Arm Thrust"
	done

StampedeName:
	text "Stampede"
	done

TremblerName:
	text "Trembler"
	done

TremblerDescription:
	text "Flip a coin. If heads, the Defending"
	line "Pokémon is now Paralyzed. If tails,"
	line "this attack does nothing (not even"
	line "damage)."
	done

LongNoseName:
	text "Long Nose"
	done

RendName:
	text "Rend"
	done

RendDescription:
	text "If the Defending Pokémon has any"
	line "damage counters on it, this attack"
	line "does 20 damage plus 20 more damage."
	done

DoubleSpinName:
	text "Double Spin"
	done

DoubleSpinDescription:
	text "Flip 2 coins. This attack does 60"
	line "damage times the number of heads."
	done

ArmorName:
	text "Armor"
	done

RestName:
	text "Rest"
	done

RestDescription:
	text "Remove 4 damage counters and all"
	line "other conditions from Wailmer."
	line "Wailmer is now Asleep."
	done

WailmersWaterGunDescription:
	text "Does 20 damage plus 10 more damage"
	line "for each <WATER> Energy attached to"
	line "Wailmer but not used to pay for this"
	line "attack. You can't add more than 20"
	line "damage in this way."
	done

BallWhaleName:
	text "Ball Whale"
	done

WailordsTakeDownDescription:
	text "Wailord does 20 damage to itself."
	done

FloatWhaleName:
	text "Float Whale"
	done

BurnOffName:
	text "Burn Off"
	done

NumbName:
	text "Numb"
	done

LavaBurnName:
	text "Lava Burn"
	done

LavaBurnDescription:
	text "If your opponent has any Benched"
	line "Pokémon, choose 1 of them and this"
	line "attack does 10 damage to it. (Don't"
	line "apply Weakness and Resistance for"
	line "Benched Pokémon.)"
	done

FireSpinName:
	text "Fire Spin"
	done

CameruptsFireSpinDescription:
	text "Discard 2 basic Energy cards"
	line "attached to Camerupt in order to use"
	line "this attack."
	done

EruptionName:
	text "Eruption"
	done

NoEvolutionCardsInDeckText:
	text "There are no Silcoon or"
	line "Beautifly cards in your deck."
	done

DefendingPokemonIsNotEvolvedText:
	text "The Defending Pokémon is not"
	line "an Evolved Pokémon."
	done

RepulsionCheckText:
	text "Repulsion check! If Heads,"
	line "return the Defending Pokémon!"
	done

UnableToAttackDueToLoafingText:
	text "Unable to Attack. This Pokémon"
	line "is loafing around this turn."
	done

UnableDueToLazyText:
	text "Unable to use it due to the"
	line "effect of Slaking's Lazy."
	done

HardCocoonCheckText:
	text "Hard Cocoon check! If Heads,"
	line "reduce the damage by 30!"
	done

FlipUntilTailsText:
	text "Flip until Tails appears."
	line "40 damage for each Heads!"
	done

NoEnergyCardsInHandText:
	text "There are no Energy cards"
	line "in your hand."
	done

RolloutName:
	text "Rollout"
	done

DoubleStabName:
	text "Double Stab"
	done

DoubleStabDescription:
	text "Flip 2 coins. This attack does 20"
	line "damage times the number of heads."
	done

IronArmorName:
	text "Iron Armor"
	done

MagnitudeName:
	text "Magnitude"
	done

LaironsMagnitudeDescription:
	text "Does 10 damage to each Pokémon on"
	line "each player's Bench. (Don't apply"
	line "Weakness and Resistance for Benched"
	line "Pokémon.)"
	done

OneTwoStrikeName:
	text "One-Two Strike"
	done

OneTwoStrikeDescription:
	text "Flip 2 coins. This attack does 30"
	line "damage plus 20 more damage for each"
	line "heads."
	done

RetaliateName:
	text "Retaliate"
	done

RetaliateDescription:
	text "Flip a coin. If heads, this attack"
	line "does 10 damage times the number of"
	line "damage counters on Aggron. If tails,"
	line "this attack does nothing."
	done

DoubleLariatName:
	text "Double Lariat"
	done

DoubleLariatDescription:
	text "Flip 2 coins. This attack does 70"
	line "damage times the number of heads."
	done

MetalEnergyName:
	text "Metal Energy"
	done

MetalEnergyDescription:
	text "Provides 1 <METAL> Energy."
	done

MetalPokemonText:
	text "Metal Pokémon"
	done

MetalSymbolText:
	textfw "<METAL>"
	done
