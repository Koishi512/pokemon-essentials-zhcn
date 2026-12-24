#===============================================================================
# Drowses the target.
#===============================================================================
class Battle::Move::DrowseTarget < Battle::Move
  def canMagicCoat?; return true; end

  def pbFailsAgainstTarget?(user, target, show_message)
    return false if damagingMove?
    return !target.pbCanDrowse?(user, show_message, self)
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.pbDrowse
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbDrowse if target.pbCanDrowse?(user, false, self)
  end
end

#===============================================================================
# Frostbites the target.
#===============================================================================
class Battle::Move::FrostbiteTarget < Battle::Move
  def canMagicCoat?; return true; end

  def pbFailsAgainstTarget?(user, target, show_message)
    return false if damagingMove?
    return !target.pbCanFrostbite?(user, show_message, self)
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.pbFrostbite(user)
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    target.pbFrostbite(user) if target.pbCanFrostbite?(user, false, self)
  end
end

#===============================================================================
# Spike splinters left behind by this attack continue to damage the target for 
# several turns. (Splinters)
#===============================================================================
class Battle::Move::StartSplintersTarget < Battle::Move
  def canMagicCoat?; return true; end

  def initialize(battle, move)
    super
    @splinter_turns = 3
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    return false if damagingMove?
    if target.effects[PBEffects::Splinters] > 0
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.effects[PBEffects::Splinters] = @splinter_turns
    target.effects[PBEffects::SplintersType] = @type
    @battle.pbDisplay(_INTL("Jagged splinters dug into {1}!", target.pbThis(true)))
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    return if target.effects[PBEffects::Splinters] > 0
    target.effects[PBEffects::Splinters] = @splinter_turns
    target.effects[PBEffects::SplintersType] = @type
    @battle.pbDisplay(_INTL("Jagged splinters dug into {1}!", target.pbThis(true)))
  end
end

#===============================================================================
# Spike splinters left behind by this attack continue to damage the target for 
# several turns. (Pin Missile)
#===============================================================================
class StartSplintersTarget4Turns < Battle::Move::StartSplintersTarget
  def initialize(battle, move)
    super
    @splinter_turns = 4
  end
end

#===============================================================================
# Make it Rain
#===============================================================================
# Overwrites the stats drop
#-------------------------------------------------------------------------------
class Battle::Move::AddMoneyGainedFromBattleLowerUserSpAtk1 < Battle::Move::StatDownMove
  def initialize(battle, move)
    super
    qty = Settings::CHAMPIONS_MECHANICS ? 2 : 1
    @statDown = [:SPECIAL_ATTACK, qty]
  end
end

#===============================================================================
# Toxic Thread
#===============================================================================
# Overwrites the stats drop
#-------------------------------------------------------------------------------
class Battle::Move::PoisonTargetLowerTargetSpeed1 < Battle::Move
  attr_reader :statDown

  def initialize(battle, move)
    super
    qty = Settings::CHAMPIONS_MECHANICS ? 2 : 1
    @statDown = [:SPEED, qty]
  end
end

#===============================================================================
# Judgment
#===============================================================================
# Adds Legend Plate functionality.
#-------------------------------------------------------------------------------
class Battle::Move::TypeDependsOnUserPlate < Battle::Move
  def pbOnStartUse(user, targets)
    if user.hasLegendPlateJudgment? && !targets.empty?
      target = nil
      targets.each do |b|
        next if !b || b.fainted? || b.effects[PBEffects::Commanding] >= 0
        target = b
      end
      newType   = @battle.pbGetBestTypeJudgment(user, target, self, user.legendPlateType)
      newForm   = GameData::Type.get(newType).icon_position
      typeName  = GameData::Type.get(newType).name
      @calcType = newType
      if user.form != newForm
        @battle.visuals.pbArceusTransform(user.index, newType)
        user.pbChangeForm(newForm,
        _INTL("{1} transformed into the {2} type!", user.pbThis, typeName))
      end
    end
  end

  alias gen9pack_pbBaseType pbBaseType
  def pbBaseType(user)
    if user.hasLegendPlateJudgment?
      return user.legendPlateType
    else
      return gen9pack_pbBaseType(user)
    end
  end
end

#===============================================================================
# Hidden Power
#===============================================================================
# Added Tooglable PLA Hidden Power.
#-------------------------------------------------------------------------------
class Battle::Move::TypeDependsOnUserIVs < Battle::Move
  def pbOnStartUse(user, targets)
    if Settings::HIDDEN_POWER_USE_PLA_MECHANICS && user.hasHiddenPowerUnown? && !targets.empty?
      target = nil
      targets.each do |b|
        next if !b || b.fainted? || b.effects[PBEffects::Commanding] >= 0
        target = b
      end
      newType   = @battle.pbGetBestTypeJudgment(user, target, self, user.legendPlateType)
      @calcType = newType
    end
  end

  def pbBaseType(user)
    if Settings::HIDDEN_POWER_USE_PLA_MECHANICS
      return user.legendPlateType
    else
      hp = pbHiddenPower(user.pokemon)
      return hp[0]
    end
  end

  def pbBasePower(base_power, user, target)
    return 50 if Settings::HIDDEN_POWER_USE_PLA_MECHANICS
    return super if Settings::MECHANICS_GENERATION >= 6
    hp = pbHiddenPower(user.pokemon)
    return hp[1]
  end
end

#===============================================================================
# Dark Void
#===============================================================================
class Battle::Move::SleepTargetIfUserDarkrai < Battle::Move::SleepTarget
  def canMagicCoat?; return !damagingMove?; end

  def healingMove?; return damagingMove?; end

  def pbBasePower(base_power, user, target)
    if target.asleep? &&
       (target.effects[PBEffects::Substitute] == 0 || ignoresSubstitute?(user))
      base_power *= 2
    end
    return base_power
  end

  def pbEffectAgainstTarget(user, target)
    return super if !damagingMove?
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost / 2.0).round
    user.pbRecoverHPFromDrain(hpGain, target)
  end
end

#===============================================================================
# Water Shuriken
#===============================================================================
class Battle::Move::HitTwoToFiveTimesOrThreeForAshGreninja < Battle::Move::HitTwoToFiveTimes
  def pbNumHits(user, targets)
    return 1 if user.isSpecies?(:GRENINJA) && [3,4].include?(user.form) # Mega Greninja
    return 3 if user.isSpecies?(:GRENINJA) && user.form == 2            # Ash-Greninja
    return super
  end

  def pbBasePower(base_power, user, target)
    return 75 if user.isSpecies?(:GRENINJA) && [3,4].include?(user.form)  # Mega Greninja
    return 20 if user.isSpecies?(:GRENINJA) && user.form == 2             # Ash-Greninja
    return super
  end
end