#===============================================================================
# Awakening, Chesto Berry, Blue Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:AWAKENING, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  next pbBattleItemCanCureStatus?(:SLEEP, pokemon, visuals, showMessages) ||
       pbBattleItemCanCureStatus?(:DROWSY, pokemon, visuals, showMessages)
})

ItemHandlers::CanUseInBattle.copy(:AWAKENING, :CHESTOBERRY)

ItemHandlers::CanUseInBattle.add(:BLUEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  if battler&.hasActiveAbility?(:SOUNDPROOF)
    visuals.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next pbBattleItemCanCureStatus?(:SLEEP, pokemon, visuals, showMessages) ||
       pbBattleItemCanCureStatus?(:DROWSY, pokemon, visuals, showMessages)
})

ItemHandlers::BattleUseOnPokemon.add(:AWAKENING, proc { |item, pokemon, battler, choices, visuals|
  oldStatus = pokemon.status
  pokemon.heal_status
  battler&.pbCureStatus(false)
  name = (battler) ? battler.pbThis : pokemon.name
  visuals.pbRefresh
  case oldStatus
  when :SLEEP  then visuals.pbDisplay(_INTL("{1} woke up.", name))
  when :DROWSY then visuals.pbDisplay(_INTL("{1} became alert again.", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE)

#===============================================================================
# Poke Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:POKEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  if battle.allBattlers.none? { |b| [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF) }
    visuals.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})

ItemHandlers::UseInBattle.add(:POKEFLUTE, proc { |item, battler, battle|
  battle.allBattlers.each do |b|
    b.pbCureStatus(false) if [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF)
  end
  battle.pbDisplay(_INTL("All Pokémon were roused by the tune!"))
})

#===============================================================================
# Ice Heal, Aspear Berry
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:ICEHEAL, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  next pbBattleItemCanCureStatus?(:FROZEN, pokemon, visuals, showMessages) ||
       pbBattleItemCanCureStatus?(:FROSTBITE, pokemon, visuals, showMessages)
})

ItemHandlers::CanUseInBattle.copy(:ICEHEAL, :ASPEARBERRY)


ItemHandlers::BattleUseOnPokemon.add(:ICEHEAL, proc { |item, pokemon, battler, choices, visuals|
  oldStatus = pokemon.status
  pokemon.heal_status
  battler&.pbCureStatus(false)
  name = (battler) ? battler.pbThis : pokemon.name
  visuals.pbRefresh
  case oldStatus
  when :FROZEN    then scene.pbDisplay(_INTL("{1} was thawed out.", name))
  when :FROSTBITE then scene.pbDisplay(_INTL("{1}'s frostbite was healed.", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)

#===============================================================================
# Hopo Berry
#===============================================================================
ItemHandlers::CanUseInBattle.copy(:ETHER, :LEPPABERRY, :HOPOBERRY)
ItemHandlers::BattleUseOnPokemon.copy(:ETHER, :LEPPABERRY, :HOPOBERRY)

#===============================================================================
# Canari Bread
#===============================================================================
ItemHandlers::CanUseInBattle.copy(:POTION,:CANARIBREAD)

ItemHandlers::BattleUseOnPokemon.add(:CANARIBREAD, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 100, scene)
})