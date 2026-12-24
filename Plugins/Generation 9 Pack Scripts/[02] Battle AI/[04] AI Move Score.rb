#===============================================================================
# Drowses the target.
#===============================================================================
Battle::AI::Handlers::MoveFailureAgainstTargetCheck.add("DrowseTarget",
  proc { |move, user, target, ai, battle|
    next move.statusMove? && !target.battler.pbCanDrowse?(user.battler, false, move.move)
  }
)
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("DrowseTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    next useless_score if target.effects[PBEffects::Yawn] > 0   # Target is going to fall asleep anyway
    # No score modifier if the sleep will be removed immediately
    next useless_score if target.has_active_item?([:CHESTOBERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    if target.battler.pbCanDrowse?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # Additional effect will be negated
      score += add_effect
      # Inherent preference
      score += 15
      # Prefer if the user or an ally has a move/ability that is better if the target is asleep
      ai.each_same_side_battler(user.side) do |b, i|
        score += 5 if b.has_move_with_function?("DoublePowerIfTargetAsleepCureTarget",
                                                "DoublePowerIfTargetStatusProblem",
                                                "HealUserByHalfOfDamageDoneIfTargetAsleep",
                                                "StartDamageTargetEachTurnIfTargetAsleep")
        score += 10 if b.has_active_ability?(:BADDREAMS)
      end
      # Don't prefer if target benefits from having the sleep status problem
      # NOTE: The target's Guts/Quick Feet will benefit from the target being
      #       asleep, but the target won't (usually) be able to make use of
      #       them, so they're not worth considering.
      score -= 10 if target.has_active_ability?(:EARLYBIRD)
      score -= 8 if target.has_active_ability?(:MARVELSCALE)
      # Don't prefer if target has a move it can use while asleep
      score -= 8 if target.check_for_move { |m| m.usableWhenAsleep? }
      # Don't prefer if the target can heal itself (or be healed by an ally)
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
# Frostbites the target.
#===============================================================================
Battle::AI::Handlers::MoveFailureAgainstTargetCheck.add("FrostbiteTarget",
  proc { |move, user, target, ai, battle|
    next move.statusMove? && !target.battler.pbCanFrostbite?(user.battler, false, move.move)
  }
)
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("FrostbiteTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    # No score modifier if the freeze will be removed immediately
    next useless_score if target.has_active_item?([:ASPEARBERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    if target.battler.pbCanFrostbite?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # Additional effect will be negated
      score += add_effect
      # Inherent preference
      score += 15
      # Prefer if the user or an ally has a move/ability that is better if the target is frozen
      ai.each_same_side_battler(user.side) do |b, i|
        score += 5 if b.has_move_with_function?("DoublePowerIfTargetStatusProblem")
      end
      # Don't prefer if target benefits from having the frozen status problem
      # NOTE: The target's Guts/Quick Feet will benefit from the target being
      #       frozen, but the target won't be able to make use of them, so
      #       they're not worth considering.
      score -= 8 if target.has_active_ability?(:MARVELSCALE)
      # Don't prefer if the target knows a move that can thaw it
      score -= 15 if target.check_for_move { |m| m.thawsUser? }
      # Don't prefer if the target can heal itself (or be healed by an ally)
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
# Splinters
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("StartSplintersTarget",
  proc { |score, move, user, target, ai, battle|
    next score if move.move.addlEffect > 0 && !target.battler.affectedByAdditionalEffects?
    if target.effects[PBEffects::SplintersType]
      battlerTypes = target.pbTypes(true)
      # Current
      splinterType = target.effects[PBEffects::SplintersType] || :QMARKS
      effectiveness = [1, Effectiveness.calculate(splinterType, *battlerTypes)].max
      cur_val = effectiveness.to_f / Effectiveness::NORMAL_EFFECTIVE
      # This Move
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
# Judgment
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("TypeDependsOnUserPlate",
proc { |score, move, user, target, ai, battle|
    # Prefer if the user has Legend Plate
    score += 20 if user.battler.hasLegendPlateJudgment?
    next score
  }
)

#===============================================================================
# Wake-Up Slap
#===============================================================================
# Add Drowsy as a sleep
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("DoublePowerIfTargetAsleepCureTarget",
  proc { |score, move, user, target, ai, battle|
    if (target.status == :SLEEP && target.statusCount > 1) || # Will cure status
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
# Freeze-Dry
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
# Dark Void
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
          # Consider how much HP will be restored
          heal_amt = rough_dmg / 2
          heal_amt *= 1.3 if user.has_active_item?(:BIGROOT)
          heal_amt = [heal_amt, user.totalhp - user.hp].min
          if heal_amt > user.totalhp * 0.3   # Only modify the score if it'll heal a decent amount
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
# Overwrote to raise Toxic Boost score
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("PoisonTarget",
  proc { |score, move, user, target, ai, battle|
    useless_score = (move.statusMove?) ? Battle::AI::MOVE_USELESS_SCORE : score
    next useless_score if target.has_active_ability?(:POISONHEAL)
    # No score modifier if the poisoning will be removed immediately
    next useless_score if target.has_active_item?([:PECHABERRY, :LUMBERRY])
    next useless_score if target.faster_than?(user) &&
                          target.has_active_ability?(:HYDRATION) &&
                          [:Rain, :HeavyRain].include?(target.battler.effectiveWeather)
    next score if move.move.addlEffect > 0 && !target.battler.affectedByAdditionalEffects?
    if target.battler.pbCanPoison?(user.battler, false, move.move)
      add_effect = move.get_score_change_for_additional_effect(user, target)
      next useless_score if add_effect == -999   # Additional effect will be negated
      # Inherent preference
      poison_score = 8
      poison_score = 8 * target.hp / target.totalhp if ai.trainer.has_skill_flag?("HPAware")
      if user.has_active_ability?(:POISONPUPPETEER)
        poison_score = Battle::AI::Handlers.apply_move_effect_against_target_score("ConfuseTarget",
           poison_score, move, user, target, ai, battle)
      end
      # Prefer if the user or an ally has a move/ability that is better if the target is poisoned
      ai.each_same_side_battler(user.side) do |b, i|
        poison_score += 4 if b.has_move_with_function?("DoublePowerIfTargetPoisoned",
                                                       "DoublePowerIfTargetStatusProblem")
        poison_score += 5 if b.has_active_ability?(:MERCILESS)
      end
      # Don't prefer if target benefits from having the poison status problem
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
      # Don't prefer if the target won't take damage from the poison
      poison_score -= 10 if !target.battler.takesIndirectDamage?
      # Don't prefer if the target can heal itself (or be healed by an ally)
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