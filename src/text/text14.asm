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
