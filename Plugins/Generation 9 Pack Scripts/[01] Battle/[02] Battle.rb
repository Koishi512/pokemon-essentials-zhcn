class Battle
  #-----------------------------------------------------------------------------
  # Aliased to add end of round damage from Frostbite.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEORStatusProblemDamage pbEORStatusProblemDamage
  def pbEORStatusProblemDamage(priority)
    gen9pack_pbEORStatusProblemDamage(priority)
    # Damage from frostbite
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
  # Aliased to add splinters and overwrite Salt Cure effect damage.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEOREffectDamage pbEOREffectDamage
  def pbEOREffectDamage(priority)
    old_saltcure = Array.new(maxBattlerIndex, false)
    priority.each do |battler|
      old_saltcure[battler.index] = battler.effects[PBEffects::SaltCure]
      battler.effects[PBEffects::SaltCure] = false
    end
    gen9pack_pbEOREffectDamage(priority)
    # Splinters
    priority.each do |battler|
      next if battler.effects[PBEffects::Splinters] == 0 || !battler.takesIndirectDamage?
      pbCommonAnimation("Splinters", battler)
      battlerTypes = battler.pbTypes(true)
      splinterType = battler.effects[PBEffects::SplintersType] || :QMARKS
      effectiveness = [1, Effectiveness.calculate(splinterType, *battlerTypes)].max
      damage = ((((2.0 * battler.level / 5) + 2).floor * 25 * battler.attack / battler.defense).floor / 50).floor + 2
      damage *= effectiveness.to_f / Effectiveness::NORMAL_EFFECTIVE
      battler.pbTakeEffectDamage(damage) { |hp_lost|
        pbDisplay(_INTL("{1} is hurt by the jagged splinters!", battler.pbThis))
      }
    end
    # Salt Cure
    priority.each do |battler|
      next if !old_saltcure[battler.index] || !battler.takesIndirectDamage?
      battler.effects[PBEffects::SaltCure] = old_saltcure[battler.index]
      pbCommonAnimation("SaltCure", battler)
      fraction = (battler.pbHasType?(:STEEL) || battler.pbHasType?(:WATER)) ? 4 : 8
      fraction = (battler.pbHasType?(:STEEL) || battler.pbHasType?(:WATER)) ? 8 : 16 if Settings::CHAMPIONS_MECHANICS
      battler.pbTakeEffectDamage(battler.totalhp / fraction) do |hp_lost|
        pbDisplay(_INTL("{1} is hurt by Salt Cure!", battler.pbThis))
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Counts down the remaining turns of the Splinter effect until its reset.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEOREndBattlerEffects pbEOREndBattlerEffects
  def pbEOREndBattlerEffects(priority)
    gen9pack_pbEOREndBattlerEffects(priority)
    pbEORCountDownBattlerEffect(priority, PBEffects::Splinters) { |battler|
      pbDisplay(_INTL("{1} shook off its splinters!", battler.pbThis))
      battler.effects[PBEffects::SplintersType] = nil
    }
  end

  #-----------------------------------------------------------------------------
  # Resets rage hit counter on switch out.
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
  # Electrocutes User flag.
  #-----------------------------------------------------------------------------
  def electrocutesUser?; return @flags.any? { |f| f[/^ElectrocutesUser$/i] }; end

  #-----------------------------------------------------------------------------
  # Aliased to add Stalwart ability.
  #-----------------------------------------------------------------------------
  alias gen9pack_ignoresSubstitute? ignoresSubstitute?
  def ignoresSubstitute?(user)
    return true if Settings::CHAMPIONS_MECHANICS && user&.hasActiveAbility?(:STALWART)
    return gen9pack_ignoresSubstitute?(user)
  end

  #-----------------------------------------------------------------------------
  # Aliased to add type displays for certain moves that change type.
  #-----------------------------------------------------------------------------  
  alias gen9pack_display_type display_type
  def display_type(battler)
    # Moves
    case @function_code
    when "TypeDependsOnUserIVs",                      # Hidden Power
         "TypeDependsOnUserOgerponForm",              # Ivy Cudgel
         "TypeDependsOnUserTaurosFormRemoveScreens"   # Raging Bull
      return pbBaseType(battler) if Settings::SHOW_MODIFIED_MOVE_PROPERTIES
    end
    # Abilities
    return pbBaseType(battler) if Settings::SHOW_MODIFIED_MOVE_PROPERTIES &&
                                  battler&.hasActiveAbility?([:AERILATE, :GALVANIZE, :PIXILATE,
                                                              :REFRIGERATE, :LIQUIDVOICE, :NORMALIZE,
                                                              :DRAGONIZE])
    return gen9pack_display_type(battler)
  end

  #-----------------------------------------------------------------------------
  # Aliased to add Water Shuriken.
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
  # Aliased to add a variety of new effects that affect damage calculation.
  #  -Increases the Defense of Ice-types during Snowstorm.
  #  -Increases the Defense of Ice-types during Hail when RAISE_ICE_TYPE_DEFENSE_ON_HAIL is true.
  #  -Halves the damage dealt by special attacks if the user has the Frostbite status.
  #  -Increases damage taken if the targer has the Drowsy status.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCalcDamageMultipliers pbCalcDamageMultipliers
  def pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
    # Snowstorm / Hailstorm
    if user.effectiveWeather == :Snowstorm || 
      (user.effectiveWeather == :Hail && Settings::RAISE_ICE_TYPE_DEFENSE_ON_HAIL)
      if target.pbHasType?(:ICE) && (physicalMove? || @function_code == "UseTargetDefenseInsteadOfTargetSpDef")
        multipliers[:defense_multiplier] *= 1.5
      end
    end
    # Frostbite
    if user.status == :FROSTBITE && specialMove?
      multipliers[:final_damage_multiplier] /= 2
    end
    # Drowsy
    if target.status == :DROWSY
      multipliers[:final_damage_multiplier] *= 4 / 3.0
    end
    gen9pack_pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
  end

  #-----------------------------------------------------------------------------
  # Aliased to add Moves that may cause Frostbite have an increased chance to do so in Hail/Snow.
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