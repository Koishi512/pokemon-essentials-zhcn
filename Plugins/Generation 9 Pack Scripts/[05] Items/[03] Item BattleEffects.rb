#===============================================================================
# 解眠药、零余果、蓝色玻璃哨
#===============================================================================
# 添加可被治愈的瞌睡状态。
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:AWAKENING, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  next pbBattleItemCanCureStatus?(:SLEEP, pokemon, visuals, showMessages) ||
       pbBattleItemCanCureStatus?(:DROWSY, pokemon, visuals, showMessages)
})

ItemHandlers::CanUseInBattle.copy(:AWAKENING, :CHESTOBERRY)

ItemHandlers::CanUseInBattle.add(:BLUEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  if battler&.hasActiveAbility?(:SOUNDPROOF)
    visuals.pbDisplay(_INTL("即便使用也无效果哦。")) if showMessages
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
  when :SLEEP  then visuals.pbDisplay(_INTL("{1}醒过来了！", name))
  when :DROWSY then visuals.pbDisplay(_INTL("{1}清醒过来了！", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE)

#===============================================================================
# 宝可梦之笛
#===============================================================================
# 添加可被治愈的瞌睡状态。
#-------------------------------------------------------------------------------
ItemHandlers::CanUseInBattle.add(:POKEFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, visuals, showMessages|
  if battle.allBattlers.none? { |b| [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF) }
    visuals.pbDisplay(_INTL("即便使用也无效果哦。")) if showMessages
    next false
  end
  next true
})

ItemHandlers::UseInBattle.add(:POKEFLUTE, proc { |item, battler, battle|
  battle.allBattlers.each do |b|
    b.pbCureStatus(false) if [:SLEEP, :DROWSY].include?(b.status) && !b.hasActiveAbility?(:SOUNDPROOF)
  end
  battle.pbDisplay(_INTL("所有的宝可梦都被旋律唤醒了！"))
})

#===============================================================================
# 解冻药、利木果
#===============================================================================
# 添加可被治愈的冻伤状态。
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
  when :FROZEN    then scene.pbDisplay(_INTL("{1}的冰冻被融化了！", name))
  when :FROSTBITE then scene.pbDisplay(_INTL("{1}的冻伤治愈了！", name))
  end
})

ItemHandlers::BattleUseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)

#===============================================================================
# 花啤果
#===============================================================================
ItemHandlers::CanUseInBattle.copy(:ETHER, :LEPPABERRY, :HOPOBERRY)
ItemHandlers::BattleUseOnPokemon.copy(:ETHER, :LEPPABERRY, :HOPOBERRY)

#===============================================================================
# 卡娜莉面包
#===============================================================================
ItemHandlers::CanUseInBattle.copy(:POTION, :CANARIBREAD)

ItemHandlers::BattleUseOnPokemon.add(:CANARIBREAD, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 100, scene)
})