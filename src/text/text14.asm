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
