################################################################################
# 
# Battle::Battler 类的修改。
# 
################################################################################
class Battle::Battler
  #-----------------------------------------------------------------------------
  # 睡眠
  #-----------------------------------------------------------------------------
  def pbSleepDuration(duration = -1)
    duration = 2 + @battle.pbRandom(3) if duration <= 0
    duration = 3 if Settings::CHAMPIONS_MECHANICS
    duration = (duration / 2).floor if hasActiveAbility?(:EARLYBIRD)
    return duration
  end

  #-----------------------------------------------------------------------------
  # 冰冻
  #-----------------------------------------------------------------------------
  def pbFreeze(user = nil, msg = nil)
    duration = Settings::CHAMPIONS_MECHANICS ? 3 : 0
    pbInflictStatus(:FROZEN, duration, msg, user)
  end

  #-----------------------------------------------------------------------------
  # 瞌睡相关方法。 
  #-----------------------------------------------------------------------------
  def drowsy?
    return pbHasStatus?(:DROWSY)
  end

  def pbCanDrowse?(user, showMessages, move = nil, ignoreStatus = false)
    return pbCanInflictStatus?(:DROWSY, user, showMessages, move, ignoreStatus)
  end
  
  # def pbCanDrowseSynchronize?(target)
  #   return pbCanSynchronizeStatus?(:DROWSY, target)
  # end

  def pbDrowse(user = nil, msg = nil)
    pbInflictStatus(:DROWSY, pbSleepDuration + 1, msg, user)
  end

  def pbDrowseSelf(msg = nil, duration = -1)
    pbInflictStatus(:DROWSY, pbSleepDuration(duration) + 1, msg)
  end

  #-----------------------------------------------------------------------------
  # 冻伤相关方法。 
  #-----------------------------------------------------------------------------
  def frostbite?
    return pbHasStatus?(:FROSTBITE)
  end

  def pbCanFrostbite?(user, showMessages, move = nil)
    return pbCanInflictStatus?(:FROSTBITE, user, showMessages, move)
  end

  # def pbCanFrostbiteSynchronize?(target)
  #   return pbCanSynchronizeStatus?(:FROSTBITE, target)
  # end

  def pbFrostbite(user = nil, msg = nil)
    pbInflictStatus(:FROSTBITE, 0, msg, user)
  end

  #-----------------------------------------------------------------------------
  # 添加检查瞌睡/冻伤的别名方法。 
  #-----------------------------------------------------------------------------
  alias gen9pack_pbHasStatus? pbHasStatus?
  def pbHasStatus?(checkStatus)
    ret = gen9pack_pbHasStatus?(checkStatus)
    return ret if ret
    case checkStatus
    when :SLEEP
      return true if @status == :DROWSY && Settings::SLEEP_EFFECTS_CAUSE_DROWSY
    when :FROZEN
      return true if @status == :FROSTBITE && Settings::FREEZE_EFFECTS_CAUSE_FROSTBITE
    end
  end

  #-----------------------------------------------------------------------------
  # 添加检查瞌睡/冻伤免疫的别名方法。
  # -使战斗者免疫睡眠的效果也会使其免疫瞌睡。
  # -使战斗者免疫冰冻的效果也会使其免疫冻伤。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCanInflictStatus? pbCanInflictStatus?
  def pbCanInflictStatus?(newStatus, user, showMessages, move = nil, ignoreStatus = false)
    return false if fainted?
    originalStatus = newStatus
    case newStatus
    when :SLEEP  then newStatus = :DROWSY    if Settings::SLEEP_EFFECTS_CAUSE_DROWSY
    when :FROZEN then newStatus = :FROSTBITE if Settings::FREEZE_EFFECTS_CAUSE_FROSTBITE
    end
    if [:DROWSY, :FROSTBITE].include?(newStatus)
      self_inflicted = (user && user.index == @index)
      #-------------------------------------------------------------------------
      # 通用免疫。
      #-------------------------------------------------------------------------
      # 已经处于该异常状态
      if self.status == newStatus && !ignoreStatus
        if showMessages
          @battle.pbDisplay(_INTL("{1}已经陷入瞌睡状态了。", pbThis))      if newStatus == :DROWSY
          @battle.pbDisplay(_INTL("{1}已经处于冻伤状态了。", pbThis)) if newStatus == :FROSTBITE
        end
        return false
      end
      # 尝试用另一种异常状态替换当前异常状态
      if self.status != :NONE && !ignoreStatus && !(self_inflicted && move)   # 睡觉可以替换异常状态
        @battle.pbDisplay(_INTL("这对{1}，好像没有效果……", pbThis(true))) if showMessages
        return false
      end
      # 尝试对替身后的宝可梦施加异常状态
      if @effects[PBEffects::Substitute] > 0 && !(move && move.ignoresSubstitute?(user)) &&
        !self_inflicted
        @battle.pbDisplay(_INTL("这对{1}，好像没有效果……", pbThis(true))) if showMessages
        return false
      end
      # 天气免疫
      if newStatus == :FROSTBITE && [:Sun, :HarshSun].include?(effectiveWeather)
        @battle.pbDisplay(_INTL("这对{1}，好像没有效果……", pbThis(true))) if showMessages
        return false
      end
      # 场地免疫
      if affectedByTerrain? && @battle.field.terrain == :Electric && newStatus == :DROWSY
        @battle.pbDisplay(_INTL("{1}正受到电气场地的保护！", pbThis)) if showMessages
        return false
      end
      # 吵闹免疫
      if newStatus == :DROWSY && !(hasActiveAbility?(:SOUNDPROOF) && !beingMoldBroken?)
        @battle.allBattlers(true).each do |b|
          next if b.effects[PBEffects::Uproar] == 0
          @battle.pbDisplay(_INTL("但是，{1}被吵得无法入睡！", pbThis(true))) if showMessages
          return false
        end
      end
      # 属性免疫
      hasImmuneType = false
      hasImmuneType |= pbHasType?(:ICE) if newStatus == :FROSTBITE
      if hasImmuneType
        @battle.pbDisplay(_INTL("这对{1}，好像没有效果……", pbThis(true))) if showMessages
        return false
      end
      #-------------------------------------------------------------------------
      # 特性免疫。 
      # 阻挡睡眠的特性也会阻挡瞌睡。
      # 阻挡冰冻的特性也会阻挡冻伤。
      #-------------------------------------------------------------------------
      immuneByAbility = false
      immAlly = nil
      if Battle::AbilityEffects.triggerStatusImmunityNonIgnorable(self.ability, self, originalStatus)
        immuneByAbility = true
      elsif abilityActive? && (self_inflicted || !beingMoldBroken?) &&
            Battle::AbilityEffects.triggerStatusImmunity(self.ability, self, originalStatus)
        immuneByAbility = true
      else
        allAllies.each do |b|
          next if !b.abilityActive? || (!self_inflicted && b.beingMoldBroken?)
          next if !Battle::AbilityEffects.triggerStatusImmunityFromAlly(b.ability, self, originalStatus)
          immuneByAbility = true
          immAlly = b
          break
        end
      end
      if immuneByAbility
        if showMessages
          @battle.pbShowAbilitySplash(immAlly || self)
          msg = ""
          if Battle::Visuals::USE_ABILITY_SPLASH
            case originalStatus
            when :SLEEP  then msg = _INTL("{1}不会睡着！", pbThis)
            when :FROZEN then msg = _INTL("{1}不会被冻伤！", pbThis)
            end
          elsif immAlly
            case originalStatus
            when :SLEEP  then msg = _INTL("因为{2}{3}，{1}不会睡着！", pbThis, immAlly.pbThis(true), immAlly.abilityName)
            when :FROZEN then msg = _INTL("因为{2}{3}，{1}不会被冻伤！", pbThis, immAlly.pbThis(true), immAlly.abilityName)
            end
          else
            case originalStatus
            when :SLEEP  then msg = _INTL("由于{2}，{1}不会陷入瞌睡状态！", pbThis, abilityName)
            when :FROZEN then msg = _INTL("由于{2}，{1}不会被冻伤！", pbThis, abilityName)
            end
          end
          @battle.pbDisplay(msg)
          @battle.pbHideAbilitySplash(immAlly || self)
        end
        return false
      end
      # 神秘之幕免疫
      if pbOwnSide.effects[PBEffects::Safeguard] > 0 && !self_inflicted && move &&
        !(user && user.hasActiveAbility?(:INFILTRATOR))
        @battle.pbDisplay(_INTL("{1}正受到神秘之幕的保护！", pbThis)) if showMessages
        return false
      end
      return true
    else
      return gen9pack_pbCanInflictStatus?(originalStatus, user, showMessages, move, ignoreStatus)
    end
  end

  #-----------------------------------------------------------------------------
  # 添加施加瞌睡/冻伤异常状态的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbInflictStatus pbInflictStatus
  def pbInflictStatus(newStatus, newStatusCount = 0, msg = nil, user = nil)
    oldStatus = newStatus
    case newStatus
    when :SLEEP  then newStatus = :DROWSY    if Settings::SLEEP_EFFECTS_CAUSE_DROWSY
    when :FROZEN then newStatus = :FROSTBITE if Settings::FREEZE_EFFECTS_CAUSE_FROSTBITE
    end
    if [:DROWSY, :FROSTBITE].include?(newStatus)
      self.status      = newStatus
      self.statusCount = newStatusCount
      @effects[PBEffects::Toxic] = 0
      # 播放动画
      anim_name = GameData::Status.get(newStatus).animation
      anim_name = GameData::Status.get(oldStatus).animation if !anim_name
      @battle.pbCommonAnimation(anim_name, self) if anim_name
      # 显示消息
      if msg && !msg.empty?
        @battle.pbDisplay(msg)
      else
        case newStatus
        when :DROWSY
          @battle.pbDisplay(_INTL("{1}打起了瞌睡！\n它可能困得无法行动！", pbThis))
        when :FROSTBITE
          @battle.pbDisplay(_INTL("{1}被冻伤了！", pbThis))
        end
      end
      # 检查形态变化
      pbCheckFormOnStatusChange
      # 毒傀儡
      if user&.abilityActive?
        Battle::AbilityEffects.triggerOnDealingStatus(user.ability, user, self, newStatus)
      end
      # 同步
      if abilityActive?
        Battle::AbilityEffects.triggerOnStatusInflicted(self.ability, self, user, newStatus)
      end
      # 治愈异常状态
      pbItemStatusCureCheck
      pbAbilityStatusCureCheck
    else
      gen9pack_pbInflictStatus(newStatus, newStatusCount, msg, user)
    end
  end
  
  #-----------------------------------------------------------------------------
  # 通用的异常状态显示。
  #-----------------------------------------------------------------------------

  def pbContinueStatus
    if self.status == :POISON && @statusCount > 0
      @battle.pbCommonAnimation("Toxic", self)
    else
      anim_name = GameData::Status.get(self.status).animation
      @battle.pbCommonAnimation(anim_name, self) if anim_name
    end
    yield if block_given?
    case self.status
    when :SLEEP
      @battle.pbDisplay(_INTL("{1}正在呼呼大睡。", pbThis))
    when :POISON
      @battle.pbDisplay(_INTL("{1}受到了毒的伤害！", pbThis))
    when :BURN
      @battle.pbDisplay(_INTL("{1}受到了灼伤的伤害！", pbThis))
    when :PARALYSIS
      @battle.pbDisplay(_INTL("{1}因身体麻痹而无法行动！", pbThis))
    when :FROZEN
      @battle.pbDisplay(_INTL("{1}因冻住了而无法行动！", pbThis))
    when :DROWSY
      @battle.pbDisplay(_INTL("{1}太困了，无法行动！", pbThis))
	  PBDebug.log("[Status continues] #{pbThis}'s drowsy count is #{@statusCount}")
    when :FROSTBITE
      @battle.pbDisplay(_INTL("{1}受到了冻伤的伤害！", pbThis))
    end
    PBDebug.log("[Status continues] #{pbOfThis} sleep count is #{@statusCount}") if self.status == :SLEEP
  end

  #-----------------------------------------------------------------------------
  # 添加治愈瞌睡/冻伤异常状态的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCureStatus pbCureStatus
  def pbCureStatus(showMessages = true)
    if [:DROWSY, :FROSTBITE].include?(self.status)
      oldStatus = status
      self.status = :NONE
      if showMessages
        case oldStatus
        when :DROWSY    then @battle.pbDisplay(_INTL("{1}清醒过来了！", pbThis))
        when :FROSTBITE then @battle.pbDisplay(_INTL("{1}的冻伤治愈了！", pbThis))
        end
      end
      PBDebug.log("[Status change] #{pbThis}'s status was cured") if !showMessages
    else
      gen9pack_pbCureStatus(showMessages)
    end
  end


  #-----------------------------------------------------------------------------
  # 添加使冻伤状态也能让谢米变回原形的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCheckFormOnStatusChange pbCheckFormOnStatusChange
  def pbCheckFormOnStatusChange
    return if fainted? || @effects[PBEffects::Transform]
    if isSpecies?(:SHAYMIN) && frostbite?
      pbChangeForm(0, _INTL("{1}变成其他样子了！", pbThis))
    end
    gen9pack_pbCheckFormOnStatusChange
  end
end