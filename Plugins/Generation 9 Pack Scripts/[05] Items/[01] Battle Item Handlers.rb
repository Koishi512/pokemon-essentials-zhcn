################################################################################
# 新增道具是否可失去的判定。
################################################################################
module GameData
  class Item
    alias gen9pack_unlosable? unlosable?
    def unlosable?(species, ability)
      combos = {
        :ARCEUS   => [:BLANKPLATE, :LEGENDPLATE]
      }
      return true if combos[species]&.include?(@id)
      return gen9pack_unlosable?(species, ability)
    end
  end
end

#===============================================================================
# 利木果
#===============================================================================
# 添加可被治愈的冻伤状态。
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:ASPEARBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if ![:FROZEN, :FROSTBITE].include?(battler.status)
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbOfThis} #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    case battler.status
    when :FROZEN    then msg = _INTL("{1}{2}治愈了冰冻状态！", battler.pbOfThis, itemName)
    when :FROSTBITE then msg = _INTL("{1}{2}治愈了冻伤状态！", battler.pbOfThis, itemName)
    end
    battler.pbCureStatus(forced)
    battle.pbDisplay(msg) if !forced
    next true
  }
)

#===============================================================================
# 零余果
#===============================================================================
# 添加可被治愈的瞌睡状态。
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:CHESTOBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if ![:SLEEP, :DROWSY].include?(battler.status)
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbOfThis} #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    case battler.status
    when :SLEEP  then msg = _INTL("{1}{2}让自己醒过来了！", battler.pbOfThis, itemName)
    when :DROWSY then msg = _INTL("{1}{2}让自己清醒过来了！", battler.pbOfThis, itemName)
    end
    battler.pbCureStatus(forced)
    battle.pbDisplay(msg) if !forced
    next true
  }
)

#===============================================================================
# 木子果
#===============================================================================
# 添加可被治愈的瞌睡/冻伤状态。
#-------------------------------------------------------------------------------
Battle::ItemEffects::StatusCure.add(:LUMBERRY,
  proc { |item, battler, battle, forced|
    next false if !forced && !battler.canConsumeBerry?
    next false if battler.status == :NONE &&
                  battler.effects[PBEffects::Confusion] == 0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbOfThis} #{itemName}") if forced
    battle.pbCommonAnimation("EatBerry", battler) if !forced
    oldStatus = battler.status
    oldConfusion = (battler.effects[PBEffects::Confusion] > 0)
    battler.pbCureStatus(forced)
    battler.pbCureConfusion
    if forced
      battle.pbDisplay(_INTL("{1}的混乱解除了！", battler.pbThis)) if oldConfusion
    else
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1}{2}让自己醒过来了！", battler.pbOfThis, itemName))
      when :POISON
        battle.pbDisplay(_INTL("{1}{2}治愈了中毒状态！", battler.pbOfThis, itemName))
      when :BURN
        battle.pbDisplay(_INTL("{1}{2}治愈了烧伤状态！", battler.pbOfThis, itemName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1}{2}治愈了麻痹状态！", battler.pbOfThis, itemName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1}{2}治愈了冰冻状态！", battler.pbOfThis, itemName))
      when :DROWSY
        battle.pbDisplay(_INTL("{1}{2}让自己清醒过来了！", battler.pbOfThis, itemName))
      when :FROSTBITE
        battle.pbDisplay(_INTL("{1}{2}治愈了冻伤状态！", battler.pbOfThis, itemName))
      end
      if oldConfusion
        battle.pbDisplay(_INTL("{1}{2}摆脱了混乱状态！", battler.pbOfThis, itemName))
      end
    end
    next true
  }
)

#===============================================================================
# 空白石板
#===============================================================================
Battle::ItemEffects::DamageCalcFromUser.copy(:SILKSCARF, :BLANKPLATE)

#===============================================================================
# 花啤果
#===============================================================================
Battle::ItemEffects::OnEndOfUsingMove.copy(:LEPPABERRY, :HOPOBERRY)

################################################################################
# 新增精灵球处理器。
################################################################################
Battle::PokeBallEffects::ModifyCatchRate.add(:HISUIANPOKEBALL, proc { |ball, catchRate, battle, battler|
  next catchRate * 0.75
})

Battle::PokeBallEffects::ModifyCatchRate.add(:HISUIANGREATBALL, proc { |ball, catchRate, battle, battler|
  next catchRate * 1.5
})

Battle::PokeBallEffects::ModifyCatchRate.add(:HISUIANULTRABALL, proc { |ball, catchRate, battle, battler|
  next catchRate * 2.25
})

Battle::PokeBallEffects::ModifyCatchRate.add(:HISUIANHEAVYBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= 1.25 if baseSpeed <= 50
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:LEADENBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= ((baseSpeed <= 50) ? 2 : 1.25)
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:GIGATONBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= ((baseSpeed <= 50) ? 2.75 : 2)
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:FEATHERBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= 1.25 if battler.airborne? || baseSpeed >= 100
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:WINGBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= ((battler.airborne? || baseSpeed >= 100) ? 2 : 1.25)
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:JETBALL, proc { |ball, catchRate, battle, battler|
  baseStats = battler.pokemon.baseStats
  baseSpeed = baseStats[:SPEED]
  catchRate *= ((battler.airborne? || baseSpeed >= 100) ? 2.75 : 2)
  next catchRate
})

Battle::PokeBallEffects::ModifyCatchRate.add(:STRANGEBALL, proc { |ball, catchRate, battle, battler|
  next catchRate
})

Battle::PokeBallEffects::IsUnconditional.add(:ORIGINBALL, proc { |ball, battle, battler|
  next [:DIALGA, :PALKIA, :GIRATINA].include?(battler.species) && battler.form == 1
})
