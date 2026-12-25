class Battle
  #=============================================================================
  # 添加卡娜莉玩偶效果
  #=============================================================================
  alias gen9pack_pbGainExpOne pbGainExpOne
  def pbGainExpOne(idxParty, defeatedBattler, numPartic, expShare, expAll, showMessages = true)
    if [:REDCANARIPLUSHLV3, :REDCANARIPLUSHLV2, :REDCANARIPLUSHLV1].none?{ |plush| $bag.has?(plush) }
      gen9pack_pbGainExpOne(idxParty, defeatedBattler, numPartic, expShare, expAll, showMessages)
    else
      pkmn = pbParty(0)[idxParty]   # 从被打倒的战斗者处获得经验的宝可梦
      growth_rate = pkmn.growth_rate
      # 若获得经验者的经验值已满，则无需计算
      if pkmn.exp >= growth_rate.maximum_exp
        pkmn.calc_stats   # 以确保新获得的努力值仍能生效
        return
      end
      isPartic    = defeatedBattler.participants.include?(idxParty)
      hasExpShare = expShare.include?(idxParty)
      level = defeatedBattler.level
      # 经验值的主要计算
      exp = 0
      a = level * defeatedBattler.pokemon.base_exp
      if expShare.length > 0 && (isPartic || hasExpShare)
        if numPartic == 0   # 没有参与者，所有经验值归学习装置持有者
          exp = a / ((Settings::SPLIT_EXP_BETWEEN_GAINERS) ? expShare.length : 1)
        elsif Settings::SPLIT_EXP_BETWEEN_GAINERS   # 由参与战斗和/或学习装置获得的经验
          exp = a / (2 * numPartic) if isPartic
          exp += a / (2 * expShare.length) if hasExpShare
        else   # 由参与战斗和/或学习装置获得的经验（经验不分配）
          exp = (isPartic) ? a : a / 2
        end
      elsif isPartic   # 参与了战斗，且无人携带学习装置
        exp = a / ((Settings::SPLIT_EXP_BETWEEN_GAINERS) ? numPartic : 1)
      elsif expAll   # 未参与战斗，因学习装置全体而获得经验
        # 注：学习装置全体的作用类似第6世代及以后的学习装置，而非第1世代的
        #       学习装置全体，即经验不会在所有获得经验的宝可梦之间分配。
        exp = a / 2
      end
      return if exp <= 0
      # 宝可梦从训练家对战中获得的经验更多
      exp = (exp * 1.5).floor if Settings::MORE_EXP_FROM_TRAINER_POKEMON && trainerBattle?
      # 宝可梦达到或超过进化等级时获得的经验更多
      if Settings::MORE_EXP_AT_EVOLUTION_LEVEL_OR_HIGHER
        pkmn.species_data.evolutions&.each do |evo|
          evo_data = GameData::Evolution.try_get(evo[1])
          next if !evo_data || evo_data.level_up_proc.nil? || evo_data.any_level_up
          next if pkmn.level < evo[2]
          exp = (exp * 1.2).floor
          break
        end
      end
      # 根据获得经验者的等级调整所获经验（或不做调整）
      if Settings::SCALED_EXP_FORMULA
        exp /= 5
        levelAdjust = ((2 * level) + 10.0) / (pkmn.level + level + 10.0)
        levelAdjust **= 5
        levelAdjust = Math.sqrt(levelAdjust)
        exp *= levelAdjust
        exp = exp.floor
        exp += 1 if isPartic || hasExpShare
      else
        exp /= 7
      end
      # 外来宝可梦获得的经验更多
      isOutsider = pkmn.owner.id != pbPlayer.id ||
                  (pkmn.owner.language != 0 && pkmn.owner.language != pbPlayer.language)
      if isOutsider
        if pkmn.owner.language != 0 && pkmn.owner.language != pbPlayer.language
          exp = (exp * 1.7).floor
        else
          exp = (exp * 1.5).floor
        end
      end
      # 经验护符会增加获得的经验
      exp_mult = 1
      exp_mult = 1.05     if $bag.has?(:REDCANARIPLUSHLV1)
      exp_mult = 1.10     if $bag.has?(:REDCANARIPLUSHLV2)
      exp_mult = 1.15     if $bag.has?(:REDCANARIPLUSHLV3)
      exp_mult = 3.0 / 2  if $bag.has?(:EXPCHARM)

      exp = (exp * exp_mult).to_i
      # 根据宝可梦的携带道具修正经验获取
      i = Battle::ItemEffects.triggerExpGainModifier(pkmn.item, pkmn, exp)
      if i < 0
        i = Battle::ItemEffects.triggerExpGainModifier(initialItem(0, idxParty), pkmn, exp)
      end
      exp = i if i >= 0
      # 亲密度高时提升获得的经验
      if Settings::AFFECTION_EFFECTS && @internalBattle && pkmn.affection_level >= 4 && !pkmn.mega?
        exp = exp * 6 / 5
        isOutsider = true   # 用于显示“较多经验值”消息
      end
      # 确保经验值不超过上限
      expFinal = growth_rate.add_exp(pkmn.exp, exp)
      expGained = expFinal - pkmn.exp
      return if expGained <= 0
      # “获得经验值”消息
      if showMessages
        if isOutsider
          pbDisplayPaused(_INTL("{1}获得了较为多的{2}经验值！", pkmn.name, expGained))
        else
          pbDisplayPaused(_INTL("{1}获得了{2}经验值！", pkmn.name, expGained))
        end
      end
      curLevel = pkmn.level
      newLevel = growth_rate.level_from_exp(expFinal)
      if newLevel < curLevel
        debugInfo = "Levels: #{curLevel}->#{newLevel} | Exp: #{pkmn.exp}->#{expFinal} | gain: #{expGained}"
        raise _INTL("{1}的新等级低于当前等级，这不应该发生。", pkmn.name) + "\n[#{debugInfo}]"
      end
      # 给予经验值
      if pkmn.shadowPokemon?
        if pkmn.heartStage <= 3
          pkmn.exp += expGained
          $stats.total_exp_gained += expGained
        end
        return
      end
      $stats.total_exp_gained += expGained
      tempExp1 = pkmn.exp
      battler = pbFindBattler(idxParty)
      loop do   # 依次处理提升的每一级……
        # 经验条动画
        levelMinExp = growth_rate.minimum_exp_for_level(curLevel)
        levelMaxExp = growth_rate.minimum_exp_for_level(curLevel + 1)
        tempExp2 = (levelMaxExp < expFinal) ? levelMaxExp : expFinal
        pkmn.exp = tempExp2
        @visuals.pbEXPBar(battler, levelMinExp, levelMaxExp, tempExp1, tempExp2)
        tempExp1 = tempExp2
        curLevel += 1
        if curLevel > newLevel
          # 现在已获得全部经验，结束动画
          pkmn.calc_stats
          battler&.pbUpdate(false)
          @visuals.pbRefreshOne(battler.index) if battler
          break
        end
        # 升级
        pbCommonAnimation("LevelUp", battler) if battler
        oldTotalHP = pkmn.totalhp
        oldAttack  = pkmn.attack
        oldDefense = pkmn.defense
        oldSpAtk   = pkmn.spatk
        oldSpDef   = pkmn.spdef
        oldSpeed   = pkmn.speed
        battler.pokemon.changeHappiness("levelup") if battler&.pokemon
        pkmn.calc_stats
        battler&.pbUpdate(false)
        @visuals.pbRefreshOne(battler.index) if battler
        pbDisplayPaused(_INTL("{1}上升到了等级{2}！", pkmn.name, curLevel) + "\\se[Pkmn level up]\\wtnp[30]")
        @visuals.pbLevelUp(pkmn, battler, oldTotalHP, oldAttack, oldDefense,
                          oldSpAtk, oldSpDef, oldSpeed)
        # 学会该等级可学的所有招式
        moveList = pkmn.getMoveList
        moveList.each { |m| pbLearnMove(idxParty, m[1]) if m[0] == curLevel }
      end
    end
  end

  #=============================================================================
  # 添加卡娜莉玩偶效果
  #=============================================================================
  alias gen9pack_pbGainMoney pbGainMoney
  def pbGainMoney
    return if !@internalBattle || !@moneyGain
    if [:GOLDCANARIPLUSHLV3, :GOLDCANARIPLUSHLV2, :GOLDCANARIPLUSHLV1].none?{ |plush| $bag.has?(plush) }
      gen9pack_pbGainMoney
    else
      plush_mult = 1
      # 卡娜莉玩偶倍率修正
      plush_mult = 1.15 if $bag.has?(:GOLDCANARIPLUSHLV1)
      plush_mult = 1.3  if $bag.has?(:GOLDCANARIPLUSHLV2)
      plush_mult = 1.5  if $bag.has?(:GOLDCANARIPLUSHLV3)
      # 对手训练家给予的奖金
      if trainerBattle?
        tMoney = 0
        @opponent.each_with_index do |t, i|
          tMoney += pbMaxLevelInTeam(1, i) * t.base_money
        end
        tMoney *= 2 if @field.effects[PBEffects::AmuletCoin]
        tMoney *= 2 if @field.effects[PBEffects::HappyHour]
        tMoney *= plush_mult
        oldMoney = pbPlayer.money
        pbPlayer.money += tMoney
        moneyGained = pbPlayer.money - oldMoney
        if moneyGained > 0
          $stats.battle_money_gained += moneyGained
          pbDisplayPaused(_INTL("作为奖金，你得到了${1}！", moneyGained.to_s_formatted))
        end
      end
      # 捡起聚宝功散落的金钱
      if @field.effects[PBEffects::PayDay] > 0
        @field.effects[PBEffects::PayDay] *= 2 if @field.effects[PBEffects::AmuletCoin]
        @field.effects[PBEffects::PayDay] *= 2 if @field.effects[PBEffects::HappyHour]
        oldMoney = pbPlayer.money
        pbPlayer.money += @field.effects[PBEffects::PayDay]
        moneyGained = pbPlayer.money - oldMoney
        if moneyGained > 0
          $stats.battle_money_gained += moneyGained
          pbDisplayPaused(_INTL("你捡到了${1}！", moneyGained.to_s_formatted))
        end
      end
    end
  end

  #=============================================================================
  # 计算投出的精灵球会摇晃多少次（4 = 捕获）
  #=============================================================================
  alias gen9pack_pbCaptureCalc pbCaptureCalc
  def pbCaptureCalc(pkmn, battler, catch_rate, ball)
    return 4 if $DEBUG && Input.press?(Input::CTRL)
    # 若未提供捕获率则获取捕获率
    catch_rate = pkmn.species_data.catch_rate if !catch_rate
    
    # 卡娜莉玩偶提高捕获率
    catch_rate_mult = 1
    catch_rate_mult = 1.10 if $bag.has?(:BLUECANARIPLUSHLV1)
    catch_rate_mult = 1.20 if $bag.has?(:BLUECANARIPLUSHLV2)
    catch_rate_mult = 1.35 if $bag.has?(:BLUECANARIPLUSHLV3)
    catch_rate = (catch_rate * catch_rate_mult).to_i

    return gen9pack_pbCaptureCalc(pkmn, battler, catch_rate, ball)
  end
end