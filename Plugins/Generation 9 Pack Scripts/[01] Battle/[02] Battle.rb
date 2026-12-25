class Battle
  #-----------------------------------------------------------------------------
  # 添加回合结束时由冻伤造成伤害的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEORStatusProblemDamage pbEORStatusProblemDamage
  def pbEORStatusProblemDamage(priority)
    gen9pack_pbEORStatusProblemDamage(priority)
    # 冻伤的伤害
    priority.each do |battler|
      next if battler.status != :FROSTBITE || !battler.takesIndirectDamage?
      battler.droppedBelowHalfHP = false
      dmg = battler.totalhp / 16
      battler.pbContinueStatus { battler.pbReduceHP(dmg, false) }
      battler.pbItemHPHealCheck
      battler.pbAbilitiesOnDamageTaken
      battler.pbFaint if battler.fainted?
      battler.droppedBelowHalfHP = false
    end
  end

  #-----------------------------------------------------------------------------
  # 添加尖刺碎片效果并覆盖盐腌效果伤害的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEOREffectDamage pbEOREffectDamage
  def pbEOREffectDamage(priority)
    old_saltcure = Array.new(maxBattlerIndex, false)
    priority.each do |battler|
      old_saltcure[battler.index] = battler.effects[PBEffects::SaltCure]
      battler.effects[PBEffects::SaltCure] = false
    end
    gen9pack_pbEOREffectDamage(priority)
    # 尖刺碎片
    priority.each do |battler|
      next if battler.effects[PBEffects::Splinters] == 0 || !battler.takesIndirectDamage?
      pbCommonAnimation("Splinters", battler)
      battlerTypes = battler.pbTypes(true)
      splinterType = battler.effects[PBEffects::SplintersType] || :QMARKS
      effectiveness = [1, Effectiveness.calculate(splinterType, *battlerTypes)].max
      damage = ((((2.0 * battler.level / 5) + 2).floor * 25 * battler.attack / battler.defense).floor / 50).floor + 2
      damage *= effectiveness.to_f / Effectiveness::NORMAL_EFFECTIVE
      battler.pbTakeEffectDamage(damage) { |hp_lost|
        pbDisplay(_INTL("{1}被尖锐的碎片刺伤了！", battler.pbThis))
      }
    end
    # 盐腌
    priority.each do |battler|
      next if !old_saltcure[battler.index] || !battler.takesIndirectDamage?
      battler.effects[PBEffects::SaltCure] = old_saltcure[battler.index]
      pbCommonAnimation("SaltCure", battler)
      fraction = (battler.pbHasType?(:STEEL) || battler.pbHasType?(:WATER)) ? 4 : 8
      fraction = (battler.pbHasType?(:STEEL) || battler.pbHasType?(:WATER)) ? 8 : 16 if Settings::CHAMPIONS_MECHANICS
      battler.pbTakeEffectDamage(battler.totalhp / fraction) do |hp_lost|
        pbDisplay(_INTL("{1}受到了盐腌的伤害！", battler.pbThis))
      end
    end
  end

  #-----------------------------------------------------------------------------
  # 将尖刺碎片效果的剩余回合数递减，直至效果重置。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEOREndBattlerEffects pbEOREndBattlerEffects
  def pbEOREndBattlerEffects(priority)
    gen9pack_pbEOREndBattlerEffects(priority)
    pbEORCountDownBattlerEffect(priority, PBEffects::Splinters) { |battler|
      pbDisplay(_INTL("{1}抖落了身上的尖刺碎片！", battler.pbThis))
      battler.effects[PBEffects::SplintersType] = nil
    }
  end

  #-----------------------------------------------------------------------------
  # 替换下场时重置愤怒之拳的受击次数。
  #-----------------------------------------------------------------------------
  alias champions_pbRecallAndReplace pbRecallAndReplace
  def pbRecallAndReplace(*args)
    idxBattler = args[0]
    @battle.hitsTakenCounts[@battlers[idxBattler].idxOwnSide][@battlers[idxBattler].pokemonIndex] = 0 if Settings::CHAMPIONS_MECHANICS
    champions_pbRecallAndReplace(*args)
  end
end


class Battle::Move
  #-----------------------------------------------------------------------------
  # ElectrocutesUser 标记。
  #-----------------------------------------------------------------------------
  def electrocutesUser?; return @flags.any? { |f| f[/^ElectrocutesUser$/i] }; end

  #-----------------------------------------------------------------------------
  # 添加坚毅特性的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_ignoresSubstitute? ignoresSubstitute?
  def ignoresSubstitute?(user)
    return true if Settings::CHAMPIONS_MECHANICS && user&.hasActiveAbility?(:STALWART)
    return gen9pack_ignoresSubstitute?(user)
  end

  #-----------------------------------------------------------------------------
  # 为某些会改变属性的招式添加属性显示的别名方法。
  #-----------------------------------------------------------------------------  
  alias gen9pack_display_type display_type
  def display_type(battler)
    # 招式
    case @function_code
    when "TypeDependsOnUserIVs",                      # 觉醒力量
         "TypeDependsOnUserOgerponForm",              # 棘藤棒
         "TypeDependsOnUserTaurosFormRemoveScreens"   # 怒牛
      return pbBaseType(battler) if Settings::SHOW_MODIFIED_MOVE_PROPERTIES
    end
    # 特性
    return pbBaseType(battler) if Settings::SHOW_MODIFIED_MOVE_PROPERTIES &&
                                  battler&.hasActiveAbility?([:AERILATE, :GALVANIZE, :PIXILATE,
                                                              :REFRIGERATE, :LIQUIDVOICE, :NORMALIZE,
                                                              :DRAGONIZE])
    return gen9pack_display_type(battler)
  end

  #-----------------------------------------------------------------------------
  # 添加飞水手里剑的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_display_power display_power
  def display_power(battler)
    if Settings::SHOW_MODIFIED_MOVE_PROPERTIES
      case @function_code
      when "HitTwoToFiveTimesOrThreeForAshGreninja"
        return pbBasePower(@power, battler, nil)
      end
    end
    return gen9pack_display_power(battler)
  end
  
  #-----------------------------------------------------------------------------
  # 添加多种影响伤害计算的新效果的别名方法。
  #  -下雪天气时，提高冰属性宝可梦的防御。
  #  -当RAISE_ICE_TYPE_DEFENSE_ON_HAIL为true时，冰雹天气下提高冰属性宝可梦的防御。
  #  -使用者处于冻伤状态时，特殊招式造成的伤害减半。
  #  -目标处于瞌睡状态时，受到的伤害增加。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCalcDamageMultipliers pbCalcDamageMultipliers
  def pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
    # 下雪／冰雹
    if user.effectiveWeather == :Snowstorm || 
      (user.effectiveWeather == :Hail && Settings::RAISE_ICE_TYPE_DEFENSE_ON_HAIL)
      if target.pbHasType?(:ICE) && (physicalMove? || @function_code == "UseTargetDefenseInsteadOfTargetSpDef")
        multipliers[:defense_multiplier] *= 1.5
      end
    end
    # 冻伤
    if user.status == :FROSTBITE && specialMove?
      multipliers[:final_damage_multiplier] /= 2
    end
    # 瞌睡
    if target.status == :DROWSY
      multipliers[:final_damage_multiplier] *= 4 / 3.0
    end
    gen9pack_pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
  end

  #-----------------------------------------------------------------------------
  # 添加提升冰雹/下雪天气下造成冻伤概率的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbAdditionalEffectChance pbAdditionalEffectChance
  def pbAdditionalEffectChance(user, target, effectChance = 0)
    ret = gen9pack_pbAdditionalEffectChance(user, target, effectChance)
    return ret if ret >= 100 || ret == 0
    if @battle.pbWeather == :Hail &&
       (@function_code.include?("FrostbiteTarget") ||
       (Settings::FREEZE_EFFECTS_CAUSE_FROSTBITE && @function_code.include?("FreezeTarget")))
      ret *= 2
    end
    return [ret, 100].min
  end
end