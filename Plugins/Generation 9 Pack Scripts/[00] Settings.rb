module Settings
  #=============================================================================
  # Hailstorm
  #=============================================================================
  # Raise Ice-type defense by 50% on hail
  #-----------------------------------------------------------------------------
  # Note: In Snowstorm/Hail, the odds of inflicting the Frostbite 
  # status is doubled if a move is capable of inflicting Frostbite. Pokemon with
  # the Drowsy status are also twice as likely to be unable to act each turn.
  #-----------------------------------------------------------------------------
  RAISE_ICE_TYPE_DEFENSE_ON_HAIL = false
  
  #=============================================================================
  # Status Settings (Drowsy/Frostbite)
  #=============================================================================
  # When true, effects that would normally check for or inflict Sleep/Freeze
  # will call the Drowsy/Frostbite statuses instead. If false, they will be
  # treated as separate status conditions.
  #-----------------------------------------------------------------------------
  SLEEP_EFFECTS_CAUSE_DROWSY     = false
  FREEZE_EFFECTS_CAUSE_FROSTBITE = false
  #-----------------------------------------------------------------------------
  # When true, Sleep/Drowsy can be cured by getting hit from electrocute moves.
  # (Spark, Volt Tackle, and Wild Charge)
  #-----------------------------------------------------------------------------
  ELECTROCUTE_MOVES_CURE_TARGET_SLEEP = false
  
  #=============================================================================
  # Hidden Power Move Settings
  #=============================================================================
  # When true, hidden move type determined similar to Judgement with Legend Plate.
  #-----------------------------------------------------------------------------
  HIDDEN_POWER_USE_PLA_MECHANICS = false

  #=============================================================================
  # TradeItem Evolution
  #=============================================================================
  # When true, held item that used to evolve Pokemon through trade can be used 
  # directly without trade to evolve the Pokemon. (PLA)
  #-----------------------------------------------------------------------------
  TRADE_ITEM_CAN_BE_USED_DIRECTLY = true

  #=============================================================================
  # Champions Settings
  #=============================================================================
  # When true, makes status, abilities, and moves function like in Pokemon Champions.
  #-----------------------------------------------------------------------------
  # Updated Effects:
  # -Freeze last up to 3 turns and 25% chance getting thaws.
  # -12.5% Fully Paralysis chances.
  # -Sleep last up to 2 turn, 1/3 chance to wake up at the 2nd turn.
  # -Healer ability 50% chance cures allies status condition
  # -Unseen Fist and Piercing Drill makes a quarter of damage from contact moves againts protections
  # -Unselectable Fake Out and First Impression after the first turn of the pokemon on the field
  # -0% chances of frozen by Freeze-Dry
  # -Toxic Thread lowers speed stat by 2 stages
  # -Salt Cure inflicted 1/16 or 1/8 (water and/or steel-type) of its maximum HP at the end of each turn
  # -Fainted Pokemon keep their mega and primal form
  # -Pokemon with Stalwart ability ignores the effects of targets' subtitutes
  # -Toxic Boost ability boosts attack by 2 times while poisoned
  #-----------------------------------------------------------------------------
  CHAMPIONS_MECHANICS = true
end