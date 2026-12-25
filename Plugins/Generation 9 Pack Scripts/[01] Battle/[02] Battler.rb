class Battle::Battler
  alias gen9pack_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    gen9pack_pbInitEffects(batonPass)
    @effects[PBEffects::Splinters]       = 0
    @effects[PBEffects::SplintersType]   = nil
  end

  #-----------------------------------------------------------------------------
  # -添加防止超级进化形态被重置的别名方法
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
  # -添加拦截超级进化形态重置的别名方法，因为在冠军规则下濒死的宝可梦会保留其形态。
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
  # 添加重置制裁光砾属性的别名方法
  #-----------------------------------------------------------------------------
  alias gen9pack_pbContinualAbilityChecks pbContinualAbilityChecks
  def pbContinualAbilityChecks(onSwitchIn = false)
    gen9pack_pbContinualAbilityChecks(onSwitchIn)
    plateType = pbGetJudgmentType(@legendPlateType)
    @legendPlateType = plateType
  end
  
  #-----------------------------------------------------------------------------
  # -添加使巨力锤/血月无法连续选择的别名方法。
  # -击掌奇袭和迎头一击在第一个回合后无法选择。
  # -使用者没有蓄力次数时无法选择喷出。
  # -使用者不是火属性时无法选择燃尽。
  # -使用者不是电属性时无法选择电光双击。
  # -使用者尚未使用过所有其他招式时无法选择珍藏。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbCanChooseMove? pbCanChooseMove?
  def pbCanChooseMove?(move, commandPhase, showMessages = true, specialUsage = false)
    # 巨力锤、血月
    if @effects[PBEffects::GigatonHammer] && !@effects[PBEffects::Instructed] && !specialUsage &&
       @lastMoveUsed && move.id == @lastMoveUsed && move.id != @battle.struggle.id
      if showMessages
        msg = _INTL("{1}无法连续使出！", move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # 击掌奇袭和迎头一击
    if @turnCount > (commandPhase ? 0 : 1) && 
       ["FlinchTargetFailsIfNotUserFirstTurn", "FailsIfNotUserFirstTurn"].include?(move.function_code)
      if showMessages
        msg = _INTL("{1}无法在之后的回合使出{2}！", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # 喷出
    if move.function_code == "PowerDependsOnUserStockpile" && @effects[PBEffects::Stockpile] == 0
      if showMessages
        msg = _INTL("无法使出这个招式！", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # 燃尽
    if move.function_code == "UserLosesFireType" && !pbHasType?(:FIRE)
      if showMessages
        msg = _INTL("无法使出这个招式！", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # 电光双击
    if move.function_code == "UserLosesElectricType" && !pbHasType?(:ELECTRIC)
      if showMessages
        msg = _INTL("无法使出这个招式！", pbOfThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    # 珍藏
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
          msg = _INTL("无法使出这个招式！", pbOfThis, move.name)
          (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
        end
        return false
      end
    end
    return gen9pack_pbCanChooseMove?(move, commandPhase, showMessages, specialUsage)
  end

  #-----------------------------------------------------------------------------
  # 添加阻止因瞌睡而无法使用招式及更新冠军规则异常状态的别名方法。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbTryUseMove pbTryUseMove
  def pbTryUseMove(*args)
    choice, move, specialUsage, skipStatusFailureChecks = args[0], args[1], args[2], args[3]
    if !pbCanChooseMove?(move, false, true, specialUsage)
      @lastMoveFailed = true
      return false
    end
    # 检查自身是否能够进行任何行动
    if @effects[PBEffects::SkyDrop] >= 0   # 此处故意不显示消息
      PBDebug.log("[Move failed] #{pbThis} can't use #{move.name} because of being Sky Dropped")
      return false
    end
    if @effects[PBEffects::HyperBeam] > 0   # 故意放在懒惰之前
      PBDebug.log("[Move failed] #{pbThis} is recharging after using #{move.name}")
      @battle.pbDisplay(_INTL("{1}因攻击的反作用力而无法动弹！", pbThis))
      @effects[PBEffects::Truant] = !@effects[PBEffects::Truant] if hasActiveAbility?(:TRUANT)
      return false
    end
    if choice[1] == -2   # 对战宫殿
      PBDebug.log("[Move failed] #{pbThis} can't act in the Battle Palace somehow")
      @battle.pbDisplay(_INTL("{1}似乎无法使出力量！", pbThis))
      return false
    end
    # 跳过所有会使自身无法行动的效果检查
    return true if skipStatusFailureChecks
    
    # 更新冠军规则相关效果
    # 在调用别名方法前检查睡眠和冰冻
    if Settings::CHAMPIONS_MECHANICS
      # 检查异常状态并继续其效果/治愈
      case @status
      when :SLEEP
        self.statusCount -= 1
        if @statusCount <= 0
          pbCureStatus
        elsif @statusCount == 1 && @battle.pbRandom(100) < (100/3.0)
          pbCureStatus
        else
          pbContinueStatus
          if !move.usableWhenAsleep?   # 打鼾/梦话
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
    # 检查瞌睡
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
    # 将状态设为nil以跳过睡眠和冰冻检查
    # 将着迷计数设为0以跳过该流程
    oldStatus = @status
    oldAttract = @effects[PBEffects::Attract]
    @status = nil if Settings::CHAMPIONS_MECHANICS && [:SLEEP, :FROZEN, :PARALYSIS].include?(@status)
    @effects[PBEffects::Attract] = -1 if oldAttract >= 0
    ret = gen9pack_pbTryUseMove(*args)
    return false if !ret
    # 更新冠军规则相关效果
    # 麻痹检查
    if Settings::CHAMPIONS_MECHANICS
      # 恢复原来的状态
      @status = oldStatus
      if @status == :PARALYSIS && @battle.pbRandom(100) < 12.5
        pbContinueStatus
        PBDebug.log("[Move failed] #{pbThis} is paralyzed")
        @lastMoveFailed = true
        return false
      end
    end
    # 着迷检查
    if oldAttract >= 0
      # 恢复原来的着迷计数
      @effects[PBEffects::Attract] = oldAttract
      @battle.pbCommonAnimation("Attract", self)
      if Translation.more_possessive_messages?
        @battle.pbDisplay(_INTL("{1}对{2}着迷了！", pbThis,
                                @battle.battlers[@effects[PBEffects::Attract]].pbOfThis(true)))
      else
        @battle.pbDisplay(_INTL("{2}让{1}着迷了！", pbThis,
                                @battle.battlers[@effects[PBEffects::Attract]].pbThis(true)))
      end
      if @battle.pbRandom(100) < 50
        @battle.pbDisplay(_INTL("{1}因着迷了而无法使出招式！", pbThis))
        PBDebug.log("[Move failed] #{pbThis} is immobilized by love")
        @lastMoveFailed = true
        return false
      end
    end
    return true
  end

  # true=失败，false=继续
  alias gen9pack_pbSuccessCheckAgainstTarget_TargetProtected? pbSuccessCheckAgainstTarget_TargetProtected?
  def pbSuccessCheckAgainstTarget_TargetProtected?(move, user, target, targets, typeMod, show_message)
    # 戏法防守
    if target.pbOwnSide.effects[PBEffects::CraftyShield] && user.index != target.index &&
       move.statusMove? && !move.pbTarget(user).targets_all
      if show_message
        @battle.pbCommonAnimation("CraftyShield", target)
        @battle.pbDisplay(_INTL("{1}受到了戏法防守的保护！", target.pbThis(true)))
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
      # 广域防守
      if target.pbOwnSide.effects[PBEffects::WideGuard] && user.index != target.index &&
          move.pbTarget(user).num_targets > 1 &&
          (Settings::MECHANICS_GENERATION >= 7 || move.damagingMove?)
        if show_message
          @battle.pbCommonAnimation("WideGuard", target)
          @battle.pbDisplay(_INTL("{1}受到了广域防守的保护！", target.pbThis(true)))
        end
        target.damageState.protected = true
        @battle.successStates[user.index].protected = true
        return !bypass_protection
      end
      if move.canProtectAgainst?
        # 快速防守
        if target.pbOwnSide.effects[PBEffects::QuickGuard] &&
            @battle.choices[user.index][4] > 0   # 由pbCalculatePriority保存的招式优先度
          if show_message
            @battle.pbCommonAnimation("QuickGuard", target)
            @battle.pbDisplay(_INTL("{1}受到了快速防守的保护！", target.pbThis(true)))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # 掀榻榻米
        if target.pbOwnSide.effects[PBEffects::MatBlock] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("KingsShield", target)
            @battle.pbDisplay(_INTL("{1}被掀榻榻米保护住了！", move.name))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # 守住
        if target.effects[PBEffects::Protect]
          if show_message
            @battle.pbCommonAnimation("Protect", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          return !bypass_protection
        end
        # 王者盾牌
        if target.effects[PBEffects::KingsShield] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("KingsShield", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:ATTACK, target)
            user.pbLowerStatStage(:ATTACK, (Settings::MECHANICS_GENERATION >= 8) ? 1 : 2, target)
          end
          return !bypass_protection
        end
        # 拦堵
        if target.effects[PBEffects::Obstruct] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("Obstruct", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:DEFENSE, target)
            user.pbLowerStatStage(:DEFENSE, 2, target)
          end
          return !bypass_protection
        end
        # 线阱
        if target.effects[PBEffects::SilkTrap] && move.damagingMove?
          if show_message
            @battle.pbCommonAnimation("SilkTrap", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanLowerStatStage?(:SPEED, target)
            user.pbLowerStatStage(:SPEED, 1, target)
          end
          return !bypass_protection
        end
        # 尖刺防守
        if target.effects[PBEffects::SpikyShield]
          if show_message
            @battle.pbCommonAnimation("SpikyShield", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? && user.takesIndirectDamage?
            @battle.visuals.pbDamageAnimation(user)
            user.pbReduceHP(user.totalhp / 8, false)
            @battle.pbDisplay(_INTL("{1}受伤了！", user.pbThis))
            user.pbItemHPHealCheck
          end
          return !bypass_protection
        end
        # 碉堡
        if target.effects[PBEffects::BanefulBunker]
          if show_message
            @battle.pbCommonAnimation("BanefulBunker", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
          end
          target.damageState.protected = true
          @battle.successStates[user.index].protected = true
          if move.pbContactMove?(user) && user.affectedByContactEffect? &&
              user.pbCanPoison?(target, false)
            user.pbPoison(target)
          end
          return !bypass_protection
        end
        # 火焰守护
        if target.effects[PBEffects::BurningBulwark]
          if show_message
            @battle.pbCommonAnimation("BurningBulwark", target)
            @battle.pbDisplay(_INTL("{1}在攻击中守护住了自己！", target.pbThis))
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
  
  # 添加瞌睡/冻伤相关处理的别名方法
  alias gen9pack_pbUseMove_CureUserStatus pbUseMove_CureUserStatus
  def pbUseMove_CureUserStatus(move)
    gen9pack_pbUseMove_CureUserStatus(move)
    # 因招式而自行清醒
    if @status == :DROWSY && move.electrocutesUser?
      pbCureStatus(false)
      @battle.pbDisplay(_INTL("{1}因{2}而完全清醒过来了！", pbThis, move.name))
    end
    # 因招式而自行解冻
    if @status == :FROSTBITE && move.thawsUser?
      pbCureStatus(false)
      @battle.pbDisplay(_INTL("{1}因{2}而治愈了冻伤！", pbThis, move.name))
    end
  end

  # 所有攻击命中后的效果（即招式使用结束时）。
  #-----------------------------------------------------------------------------
  # -造成电击的招式会治愈瞌睡。
  # -造成解冻的招式会治愈冻伤。
  #-----------------------------------------------------------------------------
  alias gen9pack_pbEffectsAfterMove pbEffectsAfterMove
  def pbEffectsAfterMove(user, targets, move, numHits)
    if move.damagingMove?
      # 唤醒或温暖目标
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