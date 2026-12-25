#===============================================================================
# 使目标陷入瞌睡。
#===============================================================================
Battle::AI::Handlers::MoveFailureAgainstTargetCheck.add("DrowseTarget",
  proc { |move, user, target, ai, battle|
    next move.statusMove? && !target.battler.pbCanDrowse?(user.battler, false, move.move)
  }
)
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("DrowseTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    next useless_score if target.effects[PBEffects::Yawn] > 0   # 目标反正都会陷入睡眠
    # 若睡眠会立即被解除，则不修改评分
    next useless_score if target.has_active_item?([:CHESTOBERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    if target.battler.pbCanDrowse?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # 追加效果会被无效化
      score += add_effect
      # 固有优先度
      score += 15
      # 若使用者或队友拥有在目标睡眠时更强的招式/特性，则优先选择
      ai.each_same_side_battler(user.side) do |b, i|
        score += 5 if b.has_move_with_function?("DoublePowerIfTargetAsleepCureTarget",
                                                "DoublePowerIfTargetStatusProblem",
                                                "HealUserByHalfOfDamageDoneIfTargetAsleep",
                                                "StartDamageTargetEachTurnIfTargetAsleep")
        score += 10 if b.has_active_ability?(:BADDREAMS)
      end
      # 若目标能从睡眠异常状态中获益，则不要优先选择
      # 注：目标的毅力/飞毛腿会因其陷入睡眠而受益，
      #       但目标（通常）无法加以利用，
      #       因此不考虑这些特性。
      score -= 10 if target.has_active_ability?(:EARLYBIRD)
      score -= 8 if target.has_active_ability?(:MARVELSCALE)
      # 若目标拥有可在睡眠时使用的招式，则不要优先选择
      score -= 8 if target.check_for_move { |m| m.usableWhenAsleep? }
      # 若目标能治愈自身（或被队友治愈），则不要优先选择
      if target.has_active_ability?(:SHEDSKIN)
        score -= 8
      elsif target.has_active_ability?(:HYDRATION) &&
            [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
        score -= 15
      end
      ai.each_same_side_battler(target.side) do |b, i|
        score -= 8 if i != target.index && b.has_active_ability?(:HEALER)
      end
    end
    next score
  }
)

#===============================================================================
# 使目标陷入冻伤。
#===============================================================================
Battle::AI::Handlers::MoveFailureAgainstTargetCheck.add("FrostbiteTarget",
  proc { |move, user, target, ai, battle|
    next move.statusMove? && !target.battler.pbCanFrostbite?(user.battler, false, move.move)
  }
)
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("FrostbiteTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    # 若冰冻会立即被解除，则不修改评分
    next useless_score if target.has_active_item?([:ASPEARBERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    if target.battler.pbCanFrostbite?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # 追加效果会被无效化
      score += add_effect
      # 固有优先度
      score += 15
      # 若使用者或队友拥有在目标冰冻时更强的招式/特性，则优先选择
      ai.each_same_side_battler(user.side) do |b, i|
        score += 5 if b.has_move_with_function?("DoublePowerIfTargetStatusProblem")
      end
      # 若目标能从冰冻异常状态中获益，则不要优先选择
      # 注：目标的毅力/飞毛腿会因其陷入冰冻而受益，
      #       但目标无法加以利用，因此
      #       不考虑这些特性。
      score -= 8 if target.has_active_ability?(:MARVELSCALE)
      # 若目标拥有可解冻的招式，则不要优先选择
      score -= 15 if target.check_for_move { |m| m.thawsUser? }
      # 若目标能治愈自身（或被队友治愈），则不要优先选择
      if target.has_active_ability?(:SHEDSKIN)
        score -= 8
      elsif target.has_active_ability?(:HYDRATION) &&
            [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
        score -= 15
      end
      ai.each_same_side_battler(target.side) do |b, i|
        score -= 8 if i != target.index && b.has_active_ability?(:HEALER)
      end
    end
    next score
  }
)

#===============================================================================
# 尖刺碎片
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("StartSplintersTarget",
  proc { |score, move, user, target, ai, battle|
    next score if move.move.addlEffect > 0 && !target.battler.affectedByAdditionalEffects?
    if target.effects[PBEffects::SplintersType]
      battlerTypes = target.pbTypes(true)
      # 当前效果
      splinterType = target.effects[PBEffects::SplintersType] || :QMARKS
      effectiveness = [1, Effectiveness.calculate(splinterType, *battlerTypes)].max
      cur_val = effectiveness.to_f / Effectiveness::NORMAL_EFFECTIVE
      # 本招式
      effectiveness = [1, Effectiveness.calculate(move.pbType(user), *battlerTypes)].max
      new_val = effectiveness.to_f / Effectiveness::NORMAL_EFFECTIVE
      score += 8 if new_val > cur_val
    else
      score += 8
    end
    next score
  }
)

Battle::AI::Handlers::MoveEffectAgainstTargetScore.copy("StartSplintersTarget", "StartSplintersTarget4Turns")
#===============================================================================
# 制裁光砾
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("TypeDependsOnUserPlate",
proc { |score, move, user, target, ai, battle|
    # 若使用者携带传说石板，则优先选择
    score += 20 if user.battler.hasLegendPlateJudgment?
    next score
  }
)

#===============================================================================
# 清醒巴掌
#===============================================================================
# 将瞌睡视为睡眠
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("DoublePowerIfTargetAsleepCureTarget",
  proc { |score, move, user, target, ai, battle|
    if (target.status == :SLEEP && target.statusCount > 1) || # 会治愈异常状态
       target.status == :DROWSY
      if target.wants_status_problem?(target.status)
        score += 15
      else
        score -= 10
      end
    end
    next score
  }
)

#===============================================================================
# 冷冻干燥
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("FreezeTargetSuperEffectiveAgainstWater",
  proc { |score, move, user, target, ai, battle|
    next score if move.effect_chance <= 0
    freeze_score = Battle::AI::Handlers.apply_move_effect_against_target_score("FreezeTarget",
       0, move, user, target, ai, battle)
    score += freeze_score if freeze_score != Battle::AI::MOVE_USELESS_SCORE
    next score
  }
)

#===============================================================================
# 暗黑洞
#===============================================================================
Battle::AI::Handlers::MoveBasePower.copy("DoublePowerIfTargetHPLessThanHalf",
                                         "SleepTargetIfUserDarkrai")

Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("SleepTargetIfUserDarkrai",
  proc { |score, move, user, target, ai, battle|
    if move.damagingMove?
      rough_dmg = move.rough_damage
      if [:SLEEP, :DROWSY].include?(target.status)
        rough_dmg *= 2
        score += 15
      end
      if user.battler.canHeal?
        score += 5 if user.has_active_item?(:BIGROOT)
        if ai.trainer.has_skill_flag?("HPAware")
          # 计算将回复多少HP
          heal_amt = rough_dmg / 2
          heal_amt *= 1.3 if user.has_active_item?(:BIGROOT)
          heal_amt = [heal_amt, user.totalhp - user.hp].min
          if heal_amt > user.totalhp * 0.3   # 仅当回复量可观时才修改评分
            if user.hp < user.totalhp * 0.5
              score += 20 * (user.totalhp - user.hp) / user.totalhp   # +10 to +20
            end
            score += 20 * heal_amt / user.totalhp   # +6 to +20
          end
        end
      end
    end
    sleep_score = Battle::AI::Handlers.apply_move_effect_against_target_score("SleepTarget",
       0, move, user, target, ai, battle)
    score += sleep_score if sleep_score != Battle::AI::MOVE_USELESS_SCORE
    next score
  }
)

#===============================================================================
# 重写以提高中毒激升的评分
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("PoisonTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    next useless_score if target.has_active_ability?(:POISONHEAL)
    # 若中毒会立即被解除，则不修改评分
    next useless_score if target.has_active_item?([:PECHABERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    next score if move.move.addlEffect > 0 && !target.battler.affectedByAdditionalEffects?
    if target.battler.pbCanPoison?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # 追加效果会被无效化
      # 固有优先度
      poison_score = 8
      poison_score = 8 * target.hp / target.totalhp if ai.trainer.has_skill_flag?("HPAware")
      if user.has_active_ability?(:POISONPUPPETEER)
        poison_score = Battle::AI::Handlers.apply_move_effect_against_target_score("ConfuseTarget",
           poison_score, move, user, target, ai, battle)
      end
      # 若使用者或队友拥有在目标中毒时更强的招式/特性，则优先选择
      ai.each_same_side_battler(user.side) do |b, i|
        poison_score += 4 if b.has_move_with_function?("DoublePowerIfTargetPoisoned",
                                                       "DoublePowerIfTargetStatusProblem")
        poison_score += 5 if b.has_active_ability?(:MERCILESS)
      end
      # 若目标能从中毒异常状态中获益，则不要优先选择
      poison_score -= 5 if target.has_active_ability?([:GUTS, :MARVELSCALE, :QUICKFEET, :TOXICBOOST])
      poison_score -= 5 if target.has_active_ability?(:TOXICBOOST) && Settings::CHAMPIONS_MECHANICS
      poison_score -= 15 if target.has_active_ability?(:POISONHEAL)
      poison_score -= 15 if target.has_active_ability?(:SYNCHRONIZE) &&
                            user.battler.pbCanPoisonSynchronize?(target.battler)
      poison_score -= 4 if target.has_move_with_function?("DoublePowerIfUserPoisonedBurnedParalyzed",
                                                          "CureUserBurnPoisonParalysis")
      poison_score -= 8 if target.check_for_move do |m|
        m.function_code == "GiveUserStatusToTarget" && user.battler.pbCanPoison?(target.battler, false, m)
      end
      # 若目标不会受到毒的伤害，则不要优先选择
      poison_score -= 10 if !target.battler.takesIndirectDamage?
      # 若目标能治愈自身（或被队友治愈），则不要优先选择
      if target.has_active_ability?(:SHEDSKIN)
        poison_score -= 5
      elsif target.has_active_ability?(:HYDRATION) &&
            [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
        poison_score -= 8
      end
      ai.each_same_side_battler(target.side) do |b, i|
        poison_score -= 5 if i != target.index && b.has_active_ability?(:HEALER)
      end
      poison_score = (poison_score > 0) ? [poison_score + add_effect, 0].max : [poison_score - add_effect, 0].min
      score += poison_score
    end
    next score
  }
)