################################################################################
# 
# Battle::Battler class changes.
# 
################################################################################
class Battle::Battler
  #-----------------------------------------------------------------------------
  # Sleep
  #-----------------------------------------------------------------------------
  def pbSleepDuration(duration = -1)
    duration = 2 + @battle.pbRandom(3) if duration <= 0
    duration = 3 if Settings::CHAMPIONS_MECHANICS
    duration = (duration / 2).floor if hasActiveAbility?(:EARLYBIRD)
    return duration
  end

  #-----------------------------------------------------------------------------
  # Freeze
  #-----------------------------------------------------------------------------
  def pbFreeze(user = nil, msg = nil)
    duration = Settings::CHAMPIONS_MECHANICS ? 3 : 0
    pbInflictStatus(:FROZEN, duration, msg, user)
  end

  #-----------------------------------------------------------------------------
  # Drowsy utilities. 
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
  # Frostbite utilities. 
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
  # Aliased to check for Drowsy/Frostbite. 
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
  # Aliased to check for Drowsy/Frostbite immunities.
  # -Effects that make a battler immune to Sleep also make them immune to Drowsy.
  # =Effects that make a battler immune to Freeze also make them immune to Frostbite.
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
      # General immunities.
      #-------------------------------------------------------------------------
      # Already have that status problem
      if self.status == newStatus && !ignoreStatus
        if showMessages
          @battle.pbDisplay(_INTL("{1} is already drowsy!", pbThis))      if newStatus == :DROWSY
          @battle.pbDisplay(_INTL("{1} is already frostbitten!", pbThis)) if newStatus == :FROSTBITE
        end
        return false
      end
      # Trying to replace a status problem with another one
      if self.status != :NONE && !ignoreStatus && !(self_inflicted && move)   # Rest can replace a status problem
        @battle.pbDisplay(_INTL("It doesn't affect {1}...", pbThis(true))) if showMessages
        return false
      end
      # Trying to inflict a status problem on a Pokémon behind a substitute
      if @effects[PBEffects::Substitute] > 0 && !(move && move.ignoresSubstitute?(user)) &&
        !self_inflicted
        @battle.pbDisplay(_INTL("It doesn't affect {1}...", pbThis(true))) if showMessages
        return false
      end
      # Weather immunity
      if newStatus == :FROSTBITE && [:Sun, :HarshSun].include?(effectiveWeather)
        @battle.pbDisplay(_INTL("It doesn't affect {1}...", pbThis(true))) if showMessages
        return false
      end
      # Terrains immunity
      if affectedByTerrain? && @battle.field.terrain == :Electric && newStatus == :DROWSY
        @battle.pbDisplay(_INTL("{1} surrounds itself with electrified terrain!", pbThis)) if showMessages
        return false
      end
      # Uproar immunity
      if newStatus == :DROWSY && !(hasActiveAbility?(:SOUNDPROOF) && !beingMoldBroken?)
        @battle.allBattlers(true).each do |b|
          next if b.effects[PBEffects::Uproar] == 0
          @battle.pbDisplay(_INTL("But the uproar kept {1} awake!", pbThis(true))) if showMessages
          return false
        end
      end
      # Type immunities
      hasImmuneType = false
      hasImmuneType |= pbHasType?(:ICE) if newStatus == :FROSTBITE
      if hasImmuneType
        @battle.pbDisplay(_INTL("It doesn't affect {1}...", pbThis(true))) if showMessages
        return false
      end
      #-------------------------------------------------------------------------
      # Ability immunities. 
      # Abilities that block Sleep also block Drowsiness.
      # Abilities that block Freeze also block Frostbites.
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
            when :SLEEP  then msg = _INTL("{1} stays alert!", pbThis)
            when :FROZEN then msg = _INTL("{1} cannot be frostbitten!", pbThis)
            end
          elsif immAlly
            case originalStatus
            when :SLEEP  then msg = _INTL("{1} stays alert because of {2}'s {3}!", pbThis, immAlly.pbThis(true), immAlly.abilityName)
            when :FROZEN then msg = _INTL("{1} cannot be frostbitten because of {2}'s {3}!", pbThis, immAlly.pbThis(true), immAlly.abilityName)
            end
          else
            case originalStatus
            when :SLEEP  then msg = _INTL("{1}'s {2} prevents drowsiness!", pbThis, abilityName)
            when :FROZEN then msg = _INTL("{1}'s {2} prevents frostbites!", pbThis, abilityName)
            end
          end
          @battle.pbDisplay(msg)
          @battle.pbHideAbilitySplash(immAlly || self)
        end
        return false
      end
      # Safeguard immunity
      if pbOwnSide.effects[PBEffects::Safeguard] > 0 && !self_inflicted && move &&
        !(user && user.hasActiveAbility?(:INFILTRATOR))
        @battle.pbDisplay(_INTL("{1}'s team is protected by Safeguard!", pbThis)) if showMessages
        return false
      end
      return true
    else
      return gen9pack_pbCanInflictStatus?(originalStatus, user, showMessages, move, ignoreStatus)
    end
  end

  #-----------------------------------------------------------------------------
  # Aliased for inflicting the Drowsy/Frostbite status conditions.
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
      # Show animation
      anim_name = GameData::Status.get(newStatus).animation
      anim_name = GameData::Status.get(oldStatus).animation if !anim_name
      @battle.pbCommonAnimation(anim_name, self) if anim_name
      # Show message
      if msg && !msg.empty?
        @battle.pbDisplay(msg)
      else
        case newStatus
        when :DROWSY
          @battle.pbDisplay(_INTL("{1} grew drowsy!\nIt may be too sleepy to move!", pbThis))
        when :FROSTBITE
          @battle.pbDisplay(_INTL("{1} was frostbitten!", pbThis))
        end
      end
      # Form change check
      pbCheckFormOnStatusChange
      # Poison Puppeteer
      if user&.abilityActive?
        Battle::AbilityEffects.triggerOnDealingStatus(user.ability, user, self, newStatus)
      end
      # Synchronize
      if abilityActive?
        Battle::AbilityEffects.triggerOnStatusInflicted(self.ability, self, user, newStatus)
      end
      # Status cures
      pbItemStatusCureCheck
      pbAbilityStatusCureCheck
    else
      gen9pack_pbInflictStatus(newStatus, newStatusCount, msg, user)
    end
  end
  
  #-----------------------------------------------------------------------------
  # Generalised status displays.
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
      @battle.pbDisplay(_INTL("{1} is fast asleep.", pbThis))
    when :POISON
      @battle.pbDisplay(_INTL("{1} was hurt by poison!", pbThis))
    when :BURN
      @battle.pbDisplay(_INTL("{1} was hurt by its burn!", pbThis))
    when :PARALYSIS
      @battle.pbDisplay(_INTL("{1} is paralyzed! It can't move!", pbThis))
    when :FROZEN
      @battle.pbDisplay(_INTL("{1} is frozen solid!", pbThis))
    when :DROWSY
      @battle.pbDisplay(_INTL("{1} is too drowsy to move!", pbThis))
	  PBDebug.log("[Status continues] #{pbThis}'s drowsy count is #{@statusCount}")
    when :FROSTBITE
      @battle.pbDisplay(_INTL("{1} was hurt by its frostbite!", pbThis))
    end
    PBDebug.log("[Status continues] #{pbOfThis} sleep count is #{@statusCount}") if self.status == :SLEEP
  end

  #-----------------------------------------------------------------------------
  # Aliased for curing the Drowsy/Frostbite status conditions.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCureStatus pbCureStatus
  def pbCureStatus(showMessages = true)
    if [:DROWSY, :FROSTBITE].include?(self.status)
      oldStatus = status
      self.status = :NONE
      if showMessages
        case oldStatus
        when :DROWSY    then @battle.pbDisplay(_INTL("{1} became alert again.", pbThis))
        when :FROSTBITE then @battle.pbDisplay(_INTL("{1}'s frostbite was healed.", pbThis))
        end
      end
      PBDebug.log("[Status change] #{pbThis}'s status was cured") if !showMessages
    else
      gen9pack_pbCureStatus(showMessages)
    end
  end


  #-----------------------------------------------------------------------------
  # Aliased so the Frostbite status also reverts Shaymin's form.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCheckFormOnStatusChange pbCheckFormOnStatusChange
  def pbCheckFormOnStatusChange
    return if fainted? || @effects[PBEffects::Transform]
    if isSpecies?(:SHAYMIN) && frostbite?
      pbChangeForm(0, _INTL("{1} transformed!", pbThis))
    end
    gen9pack_pbCheckFormOnStatusChange
  end
end