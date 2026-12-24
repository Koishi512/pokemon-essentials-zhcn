class Battle::AI

  GEN_9_BASE_ITEM_RATINGS = {
    6  => [:LEGENDPLATE],
    5  => [:BLANKPLATE],
    3  => [:HOPOBERRY],
  }

  HP_HEAL_ITEMS[:CANARIBREAD] = 100

  # AI_ChooseMove_GenericEffects
  alias gen9pack_get_score_for_weather get_score_for_weather
  def get_score_for_weather(weather, move_user, starting = false)
    return 0 if @battle.pbCheckGlobalAbility(:AIRLOCK) ||
                @battle.pbCheckGlobalAbility(:CLOUDNINE)
    ret = gen9pack_get_score_for_weather(weather, move_user, starting)
    each_battler do |b, i|
      # +Def for Ice types in Hail
      if b.has_type?(:ICE) && (weather == :Hail && Settings::RAISE_ICE_TYPE_DEFENSE_ON_HAIL)
        ret += (b.opposes?(move_user)) ? -10 : 10
      end
    end
  end
end

################################################################################
# 
# Battle::AI::AIBattler class changes.
# 
################################################################################
class Battle::AI::AIBattler
  # Added Drowsy and Frostbite
  alias gen9pack_wants_status_problem? wants_status_problem?
  def wants_status_problem?(new_status)
    return true if new_status == :NONE
    want_status = false
    if ability_active?
      case ability_id
      when :GUTS
        return true if ![:DROWSY, :FROSTBITE].include?(new_status) &&
                       @ai.stat_raise_worthwhile?(self, :ATTACK, true)
      when :QUICKFEET
        return true if ![:DROWSY, :FROSTBITE].include?(new_status) &&
                       @ai.stat_raise_worthwhile?(self, :SPEED, true)
      end
    end
    return true if new_status == :DROWSY && check_for_move { |m| m.usableWhenAsleep? }
    return gen9pack_wants_status_problem?(new_status) if !want_status
  end

  # Added Gen 9 item ratings
  alias paldea_wants_item? wants_item?
  def wants_item?(item)
    Battle::AI::GEN_9_BASE_ITEM_RATINGS.each_pair do |val, items|
      next if Battle::AI::BASE_ITEM_RATINGS[val] && Battle::AI::BASE_ITEM_RATINGS[val].include?(item)
      Battle::AI::BASE_ITEM_RATINGS[val] = [] if !Battle::AI::BASE_ITEM_RATINGS[val]
      items.each{|itm|
        Battle::AI::BASE_ITEM_RATINGS[val].push(itm)
      }
    end
    return paldea_wants_item?(item)
  end

  # Items can be consumed by Stuff Cheeks, Teatime, Bug Bite/Pluck and Fling.
  # Added Frostbite and Drowsy
  alias gen9pack_get_score_change_for_consuming_item get_score_change_for_consuming_item
  def get_score_change_for_consuming_item(item, try_preserving_item = false)
    ret = 0
    case item
    when :ASPEARBERRY, :CHESTOBERRY
      # Status cure
      cured_status = {
        :ASPEARBERRY => [:FROSTBITE],
        :CHESTOBERRY => [:DROWSY]
      }[item]
      ret += (cured_status && cured_status.include?(status)) ? 6 : -6
    end
    ret += gen9pack_get_score_change_for_consuming_item(item, try_preserving_item)
    ret = 0 if ret < 0 && !try_preserving_item
    return ret
  end
end


################################################################################
# 
# Battle::AI::AIMove class changes.
# 
################################################################################
# Edited to add a variety of new effects that affect damage calculation.
#  -Applies the effects of the various "of Ruin" abilities.
#  -Negates the damage reduction the move Hydro Steam would have in the Sun.
#  -Increases the Defense of Ice-types during Snow weather (Gen 9 version).
#  -Halves the damage dealt by special attacks if the user has the Frostbite status.
#  -Increases damage taken if the targer has the Drowsy status.
#  -Doubles damage taken by a target still vulnerable due to Glaive Rush's effect.
#-----------------------------------------------------------------------------
class Battle::AI::AIMove

  alias gen9pack_rough_damage_modifiers_lingering_effects rough_damage_modifiers_lingering_effects
  def rough_damage_modifiers_lingering_effects(user, target, calc_type, base_dmg, multipliers, is_critical)
    gen9pack_rough_damage_modifiers_lingering_effects(user, target, calc_type, base_dmg, multipliers, is_critical)
    if @ai.trainer.medium_skill?
      weather_type = target.battler.effectiveWeather
      weather_type = :Sun if user.has_active_ability?(:MEGASOL)
      if weather_type == :Snowstorm || (weather_type == :Hail && Settings::RAISE_ICE_TYPE_DEFENSE_ON_HAIL)
        if target.has_type?(:ICE) && 
          (physicalMove?(calc_type) || function_code == "UseTargetDefenseInsteadOfTargetSpDef")
          multipliers[:defense_multiplier] *= 1.5
        end
      end
    end
  end

  # Status conditions that alter damage.
  alias gen9pack_rough_damage_modifiers_status_conditions rough_damage_modifiers_status_conditions
  def rough_damage_modifiers_status_conditions(user, target, calc_type, base_dmg, multipliers, is_critical)
    gen9pack_rough_damage_modifiers_status_conditions(user, target, calc_type, base_dmg, multipliers, is_critical)
    # Drowsy (Target takes 1.33x more damage)
    if @ai.trainer.high_skill? && target.status == :DROWSY
      multipliers[:final_damage_multiplier] *= 4 / 3.0
    end
    # Frostbite (Halves special moves)
    if @ai.trainer.high_skill? && move.specialMove?(type) && user.status == :FROSTBITE
      multipliers[:final_damage_multiplier] /= 2
    end
  end
end

################################################################################
# 
# Battle::AI handlers
# 
################################################################################
# ShouldSwitch
#-------------------------------------------------------------------------------
# Adds Frostbite and Drowsy as a status that could be healed by abilities with 
# an OnSwitchOut AbilityEffects handler.
#===============================================================================
Battle::AI::Handlers::ShouldSwitch.add(:cure_drowsy_or_frostbite_by_switching_out,
  proc { |battler, reserves, ai, battle|
    next false if !battler.ability_active?
    # Don't try to cure a status problem/heal a bit of HP if entry hazards will
    # KO the battler if it switches back in
    entry_hazard_damage = ai.calculate_entry_hazard_damage(battler.pokemon, battler.side)
    next false if entry_hazard_damage >= battler.hp
    # Check specific abilities
    single_status_cure = {
      :INSOMNIA        => :DROWSY,
      :MAGMAARMOR      => :FROSTBITE,
      :VITALSPIRIT     => :DROWSY,
    }[battler.ability_id]
    if battler.ability == :NATURALCURE || (single_status_cure && single_status_cure == battler.status)
      # Cures status problem
      next false if battler.wants_status_problem?(battler.status)
      next false if entry_hazard_damage >= battler.totalhp / 4
      if ai.pbAIRandom(100) < 70
        PBDebug.log_ai("#{battler.name} wants to switch to cure its status problem with #{battler.ability.name}")
        next true
      end
    elsif battler.ability == :REGENERATOR
      # Not worth healing if battler would lose more HP from switching back in later
      next false if entry_hazard_damage >= battler.totalhp / 3
      # Not worth healing HP if already at high HP
      next false if battler.hp >= battler.totalhp / 2
      # Don't bother if a foe is at low HP and could be knocked out instead
      if battler.check_for_move { |m| m.damagingMove? }
        weak_foe = false
        ai.each_foe_battler(battler.side) do |b, i|
          weak_foe = true if b.hp < b.totalhp / 3
          break if weak_foe
        end
        next false if weak_foe
      end
      if ai.pbAIRandom(100) < 70
        PBDebug.log_ai("#{battler.name} wants to switch to heal with #{battler.ability.name}")
        next true
      end
    end
    next false
  }
)

#===============================================================================
# GeneralMoveScore
#===============================================================================
# If user is frostbitten, prefer a move that can thaw the user.
#===============================================================================
Battle::AI::Handlers::GeneralMoveScore.add(:thawing_move_when_frostbite,
  proc { |score, move, user, ai, battle|
    if ai.trainer.medium_skill? && user.status == :FROSTBITE
      old_score = score
      if move.move.thawsUser?
        score += 20
        PBDebug.log_score_change(score - old_score, "move will thaw the user")
      elsif user.check_for_move { |m| m.thawsUser? }
        score -= 20   # Don't prefer this move if user knows another move that thaws
        PBDebug.log_score_change(score - old_score, "user knows another move will thaw it")
      end
    end
    next score
  }
)

#===============================================================================
# If user is drowsy, prefer a move that can electrocute the user.
#===============================================================================
Battle::AI::Handlers::GeneralMoveScore.add(:electrocuting_move_when_drowsy,
  proc { |score, move, user, ai, battle|
    # Note: Sleep Pokemon won't use move
    drowsy_statuses = [:DROWSY]
    drowsy_statuses.push(:SLEEP) if Settings::ELECTROCUTE_MOVES_CURE_TARGET_SLEEP
    if ai.trainer.medium_skill? && drowsy_statuses.include?(user.status)
      old_score = score
      if move.move.electrocutesUser?
        score += 20
        PBDebug.log_score_change(score - old_score, "move will electrocute the user")
      elsif user.check_for_move { |m| m.electrocutesUser? }
        score -= 20   # Don't prefer this move if user knows another move that thaws
        PBDebug.log_score_change(score - old_score, "user knows another move will electrocute it")
      end
    end
    next score
  }
)

#===============================================================================
# GeneralMoveAgainstTargetScore
#===============================================================================
# If target is frostbitten, don't prefer moves that could thaw them.
#===============================================================================
Battle::AI::Handlers::GeneralMoveAgainstTargetScore.add(:thawing_move_against_frostbitten_target,
  proc { |score, move, user, target, ai, battle|
    if ai.trainer.medium_skill? && user.status == :FROSTBITE
      if move.rough_type == :FIRE || (Settings::MECHANICS_GENERATION >= 6 && move.move.thawsUser?)
        old_score = score
        score -= 20
        PBDebug.log_score_change(score - old_score, "thaws the target")
      end
    end
    next score
  }
)

#===============================================================================
# If target is drowsy or sleep, don't prefer moves that could electrocute them.
#===============================================================================
Battle::AI::Handlers::GeneralMoveAgainstTargetScore.add(:electrocuting_move_against_drowsy_target,
  proc { |score, move, user, target, ai, battle|
    next score if !Settings::ELECTROCUTE_MOVES_CURE_TARGET_SLEEP
    if ai.trainer.medium_skill? && [:DROWSY, :SLEEP].include?(user.status)
      if move.move.electrocutesUser? 
        old_score = score
        score -= 20
        PBDebug.log_score_change(score - old_score, "electrocutes the target")
      end
    end
    next score
  }
)