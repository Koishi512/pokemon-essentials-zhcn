################################################################################
# 宝可梦调试命令修改。
################################################################################


#-------------------------------------------------------------------------------
# 允许在队伍中设置宝可梦瞌睡状态的持续回合数。
#-------------------------------------------------------------------------------
MenuHandlers.add(:pokemon_debug_menu, :set_status, {
  "name"   => _INTL("设置状态"),
  "parent" => :hp_status_menu,
  "effect" => proc { |pkmn, party_index, setting_up_battle, screen|
    if pkmn.egg?
      screen.show_message(_INTL("{1} 是蛋。", pkmn.name))
      next false
    elsif pkmn.hp <= 0
      screen.show_message(_INTL("{1} 已失去战斗能力，无法更改异常状态。", pkmn.name))
      next false
    end
    commands = {:NONE => _INTL("[治愈]")}
    GameData::Status.each do |s|
      commands[s.id] = _INTL("设置{1}", s.name) if s.id != :NONE
    end
    cmd = commands.keys.first
    loop do
      msg = _INTL("当前状态：{1}", GameData::Status.get(pkmn.status).name)
      if [:SLEEP, :DROWSY].include?(pkmn.status) || (pkmn.status == :FROZEN && Settings::CHAMPIONS_MECHANICS)
        msg = _INTL("当前状态：{1}（剩余{2}回合）", GameData::Status.get(pkmn.status).name, pkmn.statusCount)
      end
      cmd = screen.show_menu(msg, commands, commands.keys.index(cmd))
      break if cmd.nil?
      case cmd
      when :NONE   # 治愈
        pkmn.heal_status
        screen.refresh
      else   # 赋予异常状态
        count = 0
        cancel = false
        if [:SLEEP, :DROWSY].include?(cmd) || (pkmn.status == :FROZEN && Settings::CHAMPIONS_MECHANICS)
          params = ChooseNumberParams.new
          params.setRange(0, 9)
          params.setDefaultValue(3)
          msg = _INTL("设置宝可梦的睡眠回合数（0-9）。")
          msg = _INTL("设置宝可梦的冰冻回合数（0-9）。") if pkmn.status == :FROZEN
          count = screen.choose_number("\\se[]" + msg, params)
          cancel = true if count <= 0
        end
        if !cancel
          pkmn.status      = cmd
          pkmn.statusCount = count
          screen.refresh
        end
      end
    end
    next false
  }
})

#-------------------------------------------------------------------------------
# 允许在对战中设置宝可梦瞌睡状态的持续回合数。
#-------------------------------------------------------------------------------
MenuHandlers.add(:battle_pokemon_debug_menu, :set_status, {
  "name"   => _INTL("设置状态"),
  "parent" => :hp_status_menu,
  "usage"  => :both,
  "effect" => proc { |pkmn, battler, battle|
    if pkmn.egg?
      pbMessage("\\ts[]" + _INTL("{1} 是蛋。", pkmn.name))
      next
    elsif pkmn.hp <= 0
      pbMessage("\\ts[]" + _INTL("{1} 已失去战斗能力，无法更改异常状态。", pkmn.name))
      next
    end
    cmd = 0
    commands = [_INTL("[治愈]")]
    ids = [:NONE]
    GameData::Status.each do |s|
      next if s.id == :NONE
      commands.push(_INTL("设置{1}", s.name))
      ids.push(s.id)
    end
    loop do
      msg = _INTL("当前状态：{1}", GameData::Status.get(pkmn.status).name)
      if [:SLEEP, :DROWSY].include?(pkmn.status) || (pkmn.status == :FROZEN && Settings::CHAMPIONS_MECHANICS)
        msg += " " + _INTL("（剩余{1}回合）", pkmn.statusCount)
      elsif pkmn.status == :POISON && pkmn.statusCount > 0
        if battler
          msg += " " + _INTL("（剧毒，计数：{1}）", battler.effects[PBEffects::Toxic])
        else
          msg += " " + _INTL("（剧毒）")
        end
      end
      cmd = pbMessage("\\ts[]" + msg, commands, -1, nil, cmd)
      break if cmd < 0
      case cmd
      when 0   # 治愈
        if battler
          battler.status = :NONE
        else
          pkmn.heal_status
        end
      else   # 赋予异常状态
        pkmn_name = (battler) ? battler.pbThis(true) : pkmn.name
        case ids[cmd]
        when :SLEEP, :DROWSY
          params = ChooseNumberParams.new
          params.setRange(0, 99)
          params.setDefaultValue((pkmn.status == :SLEEP) ? pkmn.statusCount : 3)
          params.setCancelValue(-1)
          status = ids[cmd] == :DROWSY ? _INTL("瞌睡") : _INTL("睡眠")
          count = pbMessageChooseNumber("\\ts[]" + _INTL("设置{1}的{2}回合数（0-99）。", pkmn_name, status), params)
          next if count < 0
          (battler || pkmn).statusCount = count
        when :FROZEN
          if Settings::CHAMPIONS_MECHANICS
            params = ChooseNumberParams.new
            params.setRange(0, 99)
            params.setDefaultValue((pkmn.status == :FROZEN) ? pkmn.statusCount : 3)
            params.setCancelValue(-1)
            count = pbMessageChooseNumber("\\ts[]" + _INTL("设置{1}的冰冻回合数（0-99）。", pkmn_name), params)
            next if count < 0
            (battler || pkmn).statusCount = count
          end
        when :POISON
          if pbConfirmMessage("\\ts[]" + _INTL("要让{1}陷入剧毒状态吗？", pkmn_name))
            if battler
              params = ChooseNumberParams.new
              params.setRange(0, 16)
              params.setDefaultValue(battler.effects[PBEffects::Toxic])
              params.setCancelValue(-1)
              count = pbMessageChooseNumber(
                "\\ts[]" + _INTL("设置{1}的剧毒计数（0-16）。", pkmn_name), params
              )
              next if count < 0
              battler.statusCount = 1
              battler.effects[PBEffects::Toxic] = count
            else
              pkmn.statusCount = 1
            end
          else
            (battler || pkmn).statusCount = 0
          end
        end
        (battler || pkmn).status = ids[cmd]
      end
    end
  }
})

#===============================================================================
#
#===============================================================================
class Battle::DebugSetEffects
  def update_input_for_type(effect, variable_data)
    if Input.trigger?(Input::USE)
      pbPlayDecisionSE
      new_value = pbChooseTypeList(@variables[effect])
      if new_value && new_value != @variables[effect]
        @variables[effect] = new_value
        return true
      end
    elsif Input.trigger?(Input::ACTION) && @variables[effect]
      pbPlayDecisionSE
      @variables[effect] = nil
      return true
    end
    return false
  end

  
  def update
    loop do
      Graphics.update
      Input.update
      @window.update
      if Input.trigger?(Input::BACK)
        pbPlayCancelSE
        break
      end
      index = @window.index
      effect = @variables_data.keys[index]
      variable_data = @variables_data[effect]
      if variable_data[:default] == false
        @window.refresh if update_input_for_boolean(effect, variable_data)
      elsif [0, 1, -2].include?(variable_data[:default])
        @window.refresh if update_input_for_integer(effect, variable_data[:default], variable_data)
      elsif variable_data[:default] == -1
        @window.refresh if update_input_for_battler_index(effect, variable_data)
      elsif variable_data[:default].nil?
        case variable_data[:type]
        when :move
          @window.refresh if update_input_for_move(effect, variable_data)
        when :item
          @window.refresh if update_input_for_item(effect, variable_data)
        when :type
          @window.refresh if update_input_for_type(effect, variable_data)
        else
          raise "Unknown kind of variable!"
        end
      else
        raise "Unknown kind of variable!"
      end
    end
  end
end