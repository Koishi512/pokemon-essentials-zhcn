#===============================================================================
# 使目标陷入瞌睡。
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
# 使目标陷入冻伤。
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
# 此攻击留下的尖刺碎片会持续对目标造成伤害， 
# 持续数回合。（尖刺碎片）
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
      @battle.pbDisplay(_INTL("但是失败了！")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.effects[PBEffects::Splinters] = @splinter_turns
    target.effects[PBEffects::SplintersType] = @type
    @battle.pbDisplay(_INTL("尖锐的碎片扎进了{1}！", target.pbThis(true)))
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    return if target.effects[PBEffects::Splinters] > 0
    target.effects[PBEffects::Splinters] = @splinter_turns
    target.effects[PBEffects::SplintersType] = @type
    @battle.pbDisplay(_INTL("尖锐的碎片扎进了{1}！", target.pbThis(true)))
  end
end

#===============================================================================
# 此攻击留下的尖刺碎片会持续对目标造成伤害， 
# 持续数回合。（飞弹针）
#===============================================================================
class StartSplintersTarget4Turns < Battle::Move::StartSplintersTarget
  def initialize(battle, move)
    super
    @splinter_turns = 4
  end
end

#===============================================================================
# 淘金潮
#===============================================================================
# 覆盖能力降低效果
#-------------------------------------------------------------------------------
class Battle::Move::AddMoneyGainedFromBattleLowerUserSpAtk1 < Battle::Move::StatDownMove
  def initialize(battle, move)
    super
    qty = Settings::CHAMPIONS_MECHANICS ? 2 : 1
    @statDown = [:SPECIAL_ATTACK, qty]
  end
end

#===============================================================================
# 毒丝
#===============================================================================
# 覆盖能力降低效果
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
# 制裁光砾
#===============================================================================
# 添加传说石板功能。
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
        _INTL("{1}变身成了{2}属性！", user.pbThis, typeName))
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
# 觉醒力量
#===============================================================================
# 添加可切换的《传说阿尔宙斯》觉醒力量机制。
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
# 暗黑洞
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
# 飞水手里剑
#===============================================================================
class Battle::Move::HitTwoToFiveTimesOrThreeForAshGreninja < Battle::Move::HitTwoToFiveTimes
  def pbNumHits(user, targets)
    return 1 if user.isSpecies?(:GRENINJA) && [3,4].include?(user.form) # 超级甲贺忍蛙
    return 3 if user.isSpecies?(:GRENINJA) && user.form == 2            # 小智版甲贺忍蛙
    return super
  end

  def pbBasePower(base_power, user, target)
    return 75 if user.isSpecies?(:GRENINJA) && [3,4].include?(user.form)  # 超级甲贺忍蛙
    return 20 if user.isSpecies?(:GRENINJA) && user.form == 2             # 小智版甲贺忍蛙
    return super
  end
end