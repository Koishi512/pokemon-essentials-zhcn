class Battle::Battler
  alias gen9pack_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    gen9pack_pbInitEffects(batonPass)
    @effects[PBEffects::Splinters]       = 0
    @effects[PBEffects::SplintersType]   = nil
  end

  #-----------------------------------------------------------------------------
  # -Aliased to keep the mega form from reset
  #-----------------------------------------------------------------------------
  alias gen9pack_pbFaint pbFaint
  def pbFaint(showMessage = true)
    if Settings::CHAMPIONS_MECHANICS
      @isMegaBefore = mega?
      @isPrimalBefore = primal?
    end
    gen9pack_pbFaint(showMessage)
  end
  
  #-----------------------------------------------------------------------------
  # -Aliased to intercept the mega form reset, because in Champions the fainted pokemon keep their form.
  #-----------------------------------------------------------------------------
  alias champions_pbAbilitiesOnFainting pbAbilitiesOnFainting
  def pbAbilitiesOnFainting
    if Settings::CHAMPIONS_MECHANICS && !@isMegaBefore.nil? && !@isPrimalBefore.nil?
      @pokemon.makeMega   if @isMegaBefore
      @pokemon.makePrimal if @isPrimalBefore
      @isMegaBefore = nil
      @isPrimalBefore = nil
    end
    champions_pbAbilitiesOnFainting
  end
  
  #-----------------------------------------------------------------------------
  # Aliased to reset Judgement type
  #-----------------------------------------------------------------------------
  alias gen9pack_pbContinualAbilityChecks pbContinualAbilityChecks
  def pbContinualAbilityChecks(onSwitchIn = false)
    gen9pack_pbContinualAbilityChecks(onSwitchIn)
    plateType = pbGetJudgmentType(@legendPlateType)
    @legendPlateType = plateType
  end
  
  #-----------------------------------------------------------------------------
  # - Aliased so Gigaton Hammer/Blood Moon can't be selected consecutively.
  # - Fake Out and First Impression can't be selected after the first turn.
  # - Spit Up can't be selected if the user not have any stockpiles
  # - Burn Up can't be selected if the user is not Fire-type
  # - Double Shock can't be selected if the user is not Electric-type
  # - Last Resort can't be selected if the user hasn't used all other moves
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCanChooseMove? pbCanChooseMove?
  def pbCanChooseMove?(move, commandPhase, showMessages = true, specialUsage = false)
    # Gigaton Hammer, Blood Moon
    if @effects[PBEffects::GigatonHammer] && !@effects[PBEffects::Instructed] && !specialUsage &&
       @lastMoveUsed && move.id == @lastMoveUsed && move.id != @battle.struggle.id
      if showMessages
        msg = _INTL("{1} can't be used twice in a row!", move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Fake Out and First Impression
    if @turnCount > (commandPhase ? 0 : 1) && 
       ["FlinchTargetFailsIfNotUserFirstTurn", "FailsIfNotUserFirstTurn"].include?(move.function_code)
      if showMessages
        msg = _INTL("{1} can't use {2} in the later turn!", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Spit Up
    if move.function_code == "PowerDependsOnUserStockpile" && @effects[PBEffects::Stockpile] == 0
      if showMessages
        msg = _INTL("This move can't be used!", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Burn Up
    if move.function_code == "UserLosesFireType" && !pbHasType?(:FIRE)
      if showMessages
        msg = _INTL("This move can't be used!", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Double Shock
    if move.function_code == "UserLosesElectricType" && !pbHasType?(:ELECTRIC)
      if showMessages
        msg = _INTL("This move can't be used!", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # Last Resort
    if move.function_code == "FailsIfUserHasUnusedMove"
      hasThisMove = false
      hasOtherMoves = false
      hasUnusedMoves = false
      self.eachMove do |m|
        hasThisMove    = true if m.id == @id
        hasOtherMoves  = true if m.id != @id
        hasUnusedMoves = true if m.id != @id && !@movesUsed.include?(m.id)
      end
      if !hasThisMove || !hasOtherMoves || hasUnusedMoves
        if showMessages
          msg = _INTL("This move can't be used!", pbOfThis, move.name)
          (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
        end
        return false
      end
    end
    return gen9pack_pbCanChooseMove?(move, commandPhase, showMessages, specialUsage)
  end

  #-----------------------------------------------------------------------------
  # Aliased to prevent the use of moves due to being Drowsy and champions statuses update.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbTryUseMove pbTryUseMove
  def pbTryUseMove(*args)
    choice, move, specialUsage, skipStatusFailureChecks = args[0], args[1], args[2], args[3]
    if !pbCanChooseMove?(move, false, true, specialUsage)
      @lastMoveFailed = true
      return false
    end
    # Check whether it's possible for self to do anything at all
    if @effects[PBEffects::SkyDrop] >= 0   # Intentionally no message here
      PBDebug.log("[Move failed] #{pbThis} can't use #{move.name} because of being Sky Dropped")
      return false
    end
    if @effects[PBEffects::HyperBeam] > 0   # Intentionally before Truant
      PBDebug.log("[Move failed] #{pbThis} is recharging after using #{move.name}")
      @battle.pbDisplay(_INTL("{1} must recharge!", pbThis))
      @effects[PBEffects::Truant] = !@effects[PBEffects::Truant] if hasActiveAbility?(:TRUANT)
      return false
    end
    if choice[1] == -2   # Battle Palace
      PBDebug.log("[Move failed] #{pbThis} can't act in the Battle Palace somehow")
      @battle.pbDisplay(_INTL("{1} appears incapable of using its power!", pbThis))
      return false
    end
    # Skip checking all applied effects that could make self fail doing something
    return true if skipStatusFailureChecks
    
    # Update Champions
    # Check Sleep and Frozen before the alias
    if Settings::CHAMPIONS_MECHANICS
      # Check status problems and continue their effects/cure them
      case @status
      when :SLEEP
        self.statusCount -= 1
        if @statusCount <= 0
          pbCureStatus
        elsif @statusCount == 1 && @battle.pbRandom(100) < (100/3.0)
          pbCureStatus
        else
          pbContinueStatus
          if !move.usableWhenAsleep?   # Snore/Sleep Talk
            PBDebug.log("[Move failed] #{pbThis} is asleep")
            @lastMoveFailed = true
            return false
          end
        end
      when :FROZEN
        self.statusCount -= 1
        if @statusCount <= 0
          pbCureStatus
        elsif !move.thawsUser?
          if @battle.pbRandom(100) < 25
            pbCureStatus
          else
            pbContinueStatus
            PBDebug.log("[Move failed] #{pbThis} is frozen")
            @lastMoveFailed = true
            return false
          end
        end
      end
    end
    # Check for Drowsy
    if @status == :DROWSY
      self.statusCount -= 1
      if @statusCount <= 0
        pbCureStatus
      else
        if !args[1].electrocutesUser?
          chance = (effectiveWeather == :Hail) ? 66 : 33
          if @battle.pbRandom(100) < chance
            pbContinueStatus
            PBDebug.log("[Move failed] #{pbThis} is drowsy")
            @lastMoveFailed = true
            return false
          end
        end
      end
    end
    # Set the status to nil to skip the sleep and frozen check
    # Set infatuation to 0 to skip the process
    oldStatus = @status
    oldAttract = @effects[PBEffects::Attract]
    @status = nil if Settings::CHAMPIONS_MECHANICS && [:SLEEP, :FROZEN, :PARALYSIS].include?(@status)
    @effects[PBEffects::Attract] = -1 if oldAttract >= 0
    ret = gen9pack_pbTryUseMove(*args)
    return false if !ret
    # Update Champions
    # Paralysis check
    if Settings::CHAMPIONS_MECHANICS
      # Restore the old status
      @status = oldStatus
      if @status == :PARALYSIS && @battle.pbRandom(100) < 12.5
        pbContinueStatus
        PBDebug.log("[Move failed] #{pbThis} is paralyzed")
        @lastMoveFailed = true
        return false
      end
    end
    # Infatuation check
    if oldAttract >= 0
      # Restore the old infatuate counter
      @effects[PBEffects::Attract] = oldAttract
      @battle.pbCommonAnimation("Attract", self)
      if Translation.more_possessive_messages?
        @battle.pbDisplay(_INTL("{1} is in love with {2}!", pbThis,
                                @battle.battlers[@effects[PBEffects::Attract]].pbOfThis(true)))
      else
        @battle.pbDisplay(_INTL("{1} is in love with {2}!", pbThis,
                                @battle.battlers[@effects[PBEffects::Attract]].pbThis(true)))
      end
      if @battle.pbRandom(100) < 50
        @battle.pbDisplay(_INTL("{1} is immobilized by love!", pbThis))
        PBDebug.log("[Move failed] #{pbThis} is immobilized by love")
        @lastMoveFailed = true
        return false
      end
    end
    return true
  end

  # true=failure, false=continue
  alias gen9pack_pbSuccessCheckAgainstTarget_TargetProtected? pbSuccessCheckAgainstTarget_TargetProtected?
  def pbSuccessCheckAgainstTarget_TargetProtected?(move, user, target, targets, typeMod, show_message)
    # Crafty Shield
    if target.pbOwnSide.effects[PBEffects::CraftyShield] && user.index != target.index &&
       move.statusMove? && !move.pbTarget(user).targets_all
      if show_message
        @battle.pbCommonAnimation("CraftyShield", target)
        @battle.pbDisplay(_INTL("Crafty Shield protected {1}!", target.pbThis(true)))
      end
      target.damageState.protected = true
      @battle.successStates[user.index].protected = true
      return true
    end
    if !Settings::CHAMPIONS_MECHANICS
      return gen9pack_pbSuccessCheckAgainstTarget_TargetProtected?(move, user, target, targets, typeMod, show_message)
    else
      bypass_protection = user.canMakeContactThroughProtection? && 
                          move.pbContactMove?(user)
      # Wide Guard
      if target.pbOwnSide.effects[PBEffects::WideGuard] && user.index != target.index &&
          move.pbTarget(user).num_targets > 1 &&
          (Settings::MECHANICS_GENERATION >= 7 || move.damagingMove?)
        if show_message
          @battle.pbCommonAnimation("WideGuard", target)
          @battle.pbDisplay(_INTL("Wide Guard protected {1}!", target.pbThis(true)))
        end
        target.damageState.protected = true
        @battle.successStates[user.index].protected = true
        return !bypass_protection
      end
      if move.canProtectAgainst?
        # Quick Guard
        if target.pbOwnSide.effects[PBEffects::QuickGuard] &&
            @battle.choices[user.index][4] > 0   # Move priority saved from pbCalculatePriority
          if show_message
            @battle.pbCommonAnimation("QuickGuard", target)
            @battle.pbDisplay(_INTL("Quick Guard protected {1}!", target.pbThis(true)))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # Mat Block
        if target.pbOwnSide.effects[PBEffects::MatBlock] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("KingsShield", target)
            @battle.pbDisplay(_INTL("{1} was blocked by the kicked-up mat!", move.name))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # Protect
        if target.effects[PBEffects::Protect]
          if show_message
            @battle.pbCommonAnimation("Protect", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # King's Shield
        if target.effects[PBEffects::KingsShield] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("KingsShield", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:ATTACK, target)
            user.pbLowerStatStage(:ATTACK, (Settings::MECHANICS_GENERATION >= 8) ? 1 : 2, target)
          end
          return !bypass_protection
        end
        # Obstruct
        if target.effects[PBEffects::Obstruct] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("Obstruct", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:DEFENSE, target)
            user.pbLowerStatStage(:DEFENSE, 2, target)
          end
          return !bypass_protection
        end
        # Silk Trap
        if target.effects[PBEffects::SilkTrap] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("SilkTrap", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:SPEED, target)
            user.pbLowerStatStage(:SPEED, 1, target)
          end
          return !bypass_protection
        end
        # Spiky Shield
        if target.effects[PBEffects::SpikyShield]
          if show_message
            @battle.pbCommonAnimation("SpikyShield", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? && user.takesIndirectDamage?
            @battle.visuals.pbDamageAnimation(user)
            user.pbReduceHP(user.totalhp / 8, false)
            @battle.pbDisplay(_INTL("{1} was hurt!", user.pbThis))
            user.pbItemHPHealCheck
          end
          return !bypass_protection
        end
        # Baneful Bunker
        if target.effects[PBEffects::BanefulBunker]
          if show_message
            @battle.pbCommonAnimation("BanefulBunker", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanPoison?(target, false)
            user.pbPoison(target)
          end
          return !bypass_protection
        end
        # Burning Bulwark
        if target.effects[PBEffects::BurningBulwark]
          if show_message
            @battle.pbCommonAnimation("BurningBulwark", target)
            @battle.pbDisplay(_INTL("{1} protected itself!", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanBurn?(target, false)
            user.pbBurn(target)
          end
          return !bypass_protection
        end
      end
    end
    return false
  end
  
  # Aliased to add Drowsy/Frostbite
  alias gen9pack_pbUseMove_CureUserStatus pbUseMove_CureUserStatus
  def pbUseMove_CureUserStatus(move)
    gen9pack_pbUseMove_CureUserStatus(move)
    # Self-awaking due to the move
    if @status == :DROWSY && move.electrocutesUser?
      pbCureStatus(false)
      @battle.pbDisplay(_INTL("{1}'s {2} caused it to snap fully awake!", pbThis, move.name))
    end
    # Self-thawings due to the move
    if @status == :FROSTBITE && move.thawsUser?
      pbCureStatus(false)
      @battle.pbDisplay(_INTL("{1}'s {2} healed its frostbite!", pbThis, move.name))
    end
  end

  # Effects after all hits (i.e. at end of move usage).
  #-----------------------------------------------------------------------------
  # -Moves that cause electrocution heals Drowsiness.
  # -Moves that cause thawing heals Frostbite.
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEffectsAfterMove pbEffectsAfterMove
  def pbEffectsAfterMove(user, targets, move, numHits)
    if move.damagingMove?
      # Awake or Warm up targets
      targets.each do |b|
        next if b.damageState.unaffected || b.damageState.substitute
        b.pbCureStatus if [:DROWSY, :SLEEP].include?(b.status) && move.electrocutesUser? && 
                          Settings::ELECTROCUTE_MOVES_CURE_TARGET_SLEEP
        b.pbCureStatus if b.status == :FROSTBITE && move.thawsUser?  
      end
    end
    gen9pack_pbEffectsAfterMove(user, targets, move, numHits)
  end
end