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
      # 冰雹天气下为冰属性宝可梦增加防御评分
      if b.has_type?(:ICE) && (weather == :Hail && Settings::RAISE_ICE_TYPE_DEFENSE_ON_HAIL)
        ret += (b.opposes?(move_user)) ? -10 : 10
      end
    end
  end
end

################################################################################
# 
# Battle::AI::AIBattler 类的修改。
# 
################################################################################
class Battle::AI::AIBattler
  # 添加瞌睡和冻伤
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

  # 添加第9世代的道具评分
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

  # 大快朵颐、茶会、虫咬/啄食和投掷可以消耗道具。
  # 添加冻伤和瞌睡
  alias gen9pack_get_score_change_for_consuming_item get_score_change_for_consuming_item
  def get_score_change_for_consuming_item(item, try_preserving_item = false)
    ret = 0
    case item
    when :ASPEARBERRY, :CHESTOBERRY
      # 治愈异常状态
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
# Battle::AI::AIMove 类的修改。
# 
################################################################################
# 修改以添加多种影响伤害计算的新效果。
#  -应用各种“灾厄”特性的效果。
#  -消除招式“水蒸气”在晴天时本应受到的伤害降低效果。
#  -下雪天气时提高冰属性宝可梦的防御（第9世代版本）。
#  -使用者处于冻伤状态时，特殊招式造成的伤害减半。
#  -目标处于瞌睡状态时，受到的伤害增加。
#  -目标仍处于巨剑突击效果造成的易受攻击状态时，受到的伤害翻倍。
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

  # 改变伤害的异常状态。
  alias gen9pack_rough_damage_modifiers_status_conditions rough_damage_modifiers_status_conditions
  def rough_damage_modifiers_status_conditions(user, target, calc_type, base_dmg, multipliers, is_critical)
    gen9pack_rough_damage_modifiers_status_conditions(user, target, calc_type, base_dmg, multipliers, is_critical)
    # 瞌睡（目标受到的伤害变为1.33倍）
    if @ai.trainer.high_skill? && target.status == :DROWSY
      multipliers[:final_damage_multiplier] *= 4 / 3.0
    end
    # 冻伤（特殊招式伤害减半）
    if @ai.trainer.high_skill? && move.specialMove?(type) && user.status == :FROSTBITE
      multipliers[:final_damage_multiplier] /= 2
    end
  end
end

################################################################################
# 
# Battle::AI 处理器
# 
################################################################################
# ShouldSwitch
#-------------------------------------------------------------------------------
# 将冻伤和瞌睡添加为可通过替换下场治愈的特性所处理的异常状态， 
# 使用OnSwitchOut的AbilityEffects处理器。
#===============================================================================
Battle::AI::Handlers::ShouldSwitch.add(:cure_drowsy_or_frostbite_by_switching_out,
  proc { |battler, reserves, ai, battle|
    next false if !battler.ability_active?
    # 若入场伤害会在再次出场时击倒战斗者，
    # 则不要尝试治愈异常状态或回复少量HP。
    entry_hazard_damage = ai.calculate_entry_hazard_damage(battler.pokemon, battler.side)
    next false if entry_hazard_damage >= battler.hp
    # 检查特定特性
    single_status_cure = {
      :INSOMNIA        => :DROWSY,
      :MAGMAARMOR      => :FROSTBITE,
      :VITALSPIRIT     => :DROWSY,
    }[battler.ability_id]
    if battler.ability == :NATURALCURE || (single_status_cure && single_status_cure == battler.status)
      # 治愈异常状态
      next false if battler.wants_status_problem?(battler.status)
      next false if entry_hazard_damage >= battler.totalhp / 4
      if ai.pbAIRandom(100) < 70
        PBDebug.log_ai("#{battler.name} wants to switch to cure its status problem with #{battler.ability.name}")
        next true
      end
    elsif battler.ability == :REGENERATOR
      # 若战斗者之后再次上场会损失更多HP，则不值得回复
      next false if entry_hazard_damage >= battler.totalhp / 3
      # 若HP已经很高，则不值得回复HP
      next false if battler.hp >= battler.totalhp / 2
      # 若对手HP较低且可以被击倒，则不必回复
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
# 若使用者处于冻伤状态，优先选择能解冻使用者的招式。
#===============================================================================
Battle::AI::Handlers::GeneralMoveScore.add(:thawing_move_when_frostbite,
  proc { |score, move, user, ai, battle|
    if ai.trainer.medium_skill? && user.status == :FROSTBITE
      old_score = score
      if move.move.thawsUser?
        score += 20
        PBDebug.log_score_change(score - old_score, "move will thaw the user")
      elsif user.check_for_move { |m| m.thawsUser? }
        score -= 20   # 若使用者会其他能解冻的招式，则不要优先选择此招式
        PBDebug.log_score_change(score - old_score, "user knows another move will thaw it")
      end
    end
    next score
  }
)

#===============================================================================
# 若使用者处于瞌睡状态，优先选择能使使用者受到电击的招式。
#===============================================================================
Battle::AI::Handlers::GeneralMoveScore.add(:electrocuting_move_when_drowsy,
  proc { |score, move, user, ai, battle|
    # 注：睡眠的宝可梦无法使用招式
    drowsy_statuses = [:DROWSY]
    drowsy_statuses.push(:SLEEP) if Settings::ELECTROCUTE_MOVES_CURE_TARGET_SLEEP
    if ai.trainer.medium_skill? && drowsy_statuses.include?(user.status)
      old_score = score
      if move.move.electrocutesUser?
        score += 20
        PBDebug.log_score_change(score - old_score, "move will electrocute the user")
      elsif user.check_for_move { |m| m.electrocutesUser? }
        score -= 20   # 若使用者会其他能造成电击的招式，则不要优先选择此招式
        PBDebug.log_score_change(score - old_score, "user knows another move will electrocute it")
      end
    end
    next score
  }
)

#===============================================================================
# GeneralMoveAgainstTargetScore
#===============================================================================
# 若目标处于冻伤状态，不要优先选择能治愈其冻伤的招式。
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
# 若目标处于瞌睡或睡眠状态，不要优先选择能使其受到电击的招式。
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