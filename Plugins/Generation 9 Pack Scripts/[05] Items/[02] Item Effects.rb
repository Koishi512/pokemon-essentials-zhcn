#===============================================================================
# 解眠药、零余果、蓝色玻璃哨
#===============================================================================
# 添加可被治愈的瞌睡状态。
#-------------------------------------------------------------------------------
ItemHandlers::UsableOnPokemon.add(:AWAKENING, proc { |item, pkmn|
  next pkmn.able? && [:SLEEP, :DROWSY].include?(pkmn.status)
})
ItemHandlers::UseOnPokemon.add(:AWAKENING, proc { |item, qty, pkmn, screen|
  if pkmn.fainted? || ![:SLEEP, :DROWSY].include?(pkmn.status)
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  end
  pbSEPlay("Use item in party")
  case pkmn.status
  when :SLEEP  then msg = _INTL("{1}醒过来了！", pkmn.name)
  when :DROWSY then msg = _INTL("{1}清醒过来了！", pkmn.name)
  end
  pkmn.heal_status
  screen.refresh
  screen.show_message(msg)
  next true
})

ItemHandlers::UsableOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE, :POKEFLUTE)
ItemHandlers::UseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE, :POKEFLUTE)

#===============================================================================
# 解冻药、利木果
#===============================================================================
# 添加可被治愈的冻伤状态。
#-------------------------------------------------------------------------------
ItemHandlers::UsableOnPokemon.add(:ICEHEAL, proc { |item, pkmn|
  next pkmn.able? && [:FROZEN, :FROSTBITE].include?(pkmn.status)
})
ItemHandlers::UseOnPokemon.add(:ICEHEAL, proc { |item, qty, pkmn, screen|
  if pkmn.fainted? || ![:FROZEN, :FROSTBITE].include?(pkmn.status)
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  end
  pbSEPlay("Use item in party")
  case pkmn.status
  when :FROZEN    then msg = _INTL("{1}的冰冻被融化了！", pkmn.name)
  when :FROSTBITE then msg = _INTL("{1}的冻伤治愈了！", pkmn.name)
  end
  pkmn.heal_status
  screen.refresh
  screen.show_message(msg)
  next true
})

ItemHandlers::UsableOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)
ItemHandlers::UseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)

#===============================================================================
# 陨石
#===============================================================================
ItemHandlers::UseOnPokemon.add(:METEORITE, proc { |item, qty, pkmn, screen|
  if !pkmn.isSpecies?(:DEOXYS)
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  elsif pkmn.fainted?
    screen.show_message(_INTL("不能用于昏厥的宝可梦。"))
    next false
  end
  choices = [
    _INTL("普通形态"),
    _INTL("攻击形态"),
    _INTL("防御形态"),
    _INTL("速度形态"),
    _INTL("取消")
  ]
  new_form = screen.show_choice_message(_INTL("要让{1}变成哪种形态？", pkmn.name), choices, pkmn.form)
  if new_form == pkmn.form
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  elsif new_form > -1 && new_form < choices.length - 1
    pkmn.setForm(new_form) do
      screen.refresh
      screen.show_message(_INTL("{1}变成其他样子了！", pkmn.name))
    end
    next true
  end
  next false
})

#===============================================================================
# 葛拉西蒂亚花
#===============================================================================
# 现在可在谢米的形态之间切换，若使用者处于冻伤状态则使用失败。
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:GRACIDEA, proc { |item, qty, pkmn, screen|
  if !pkmn.isSpecies?(:SHAYMIN) || pkmn.form != 0 ||
     [:FROZEN, :FROSTBITE].include?(pkmn.status) || PBDayNight.isNight?
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  elsif pkmn.fainted?
    screen.show_message(_INTL("不能用于昏厥的宝可梦。"))
    next false
  end
  pkmn.setForm(1) do
    screen.refresh
    screen.show_message(_INTL("{1}的形态改变了！", pkmn.name))
  end
  next true
})

#===============================================================================
# 花啤果
#===============================================================================
ItemHandlers::UseOnPokemon.copy(:ETHER, :HOPOBERRY)

#===============================================================================
# 卡娜莉面包
#===============================================================================
ItemHandlers::UseOnPokemon.add(:CANARIBREAD, proc { |item, qty, pkmn, screen|
  next pbHPItem(pkmn, 100, screen)
})

ItemHandlers::UsableOnPokemon.copy(:POTION, :CANARIBREAD)



#===============================================================================
# 联系绳
#===============================================================================
ItemHandlers::UsableOnPokemon.add(:LINKINGCORD, proc { |item, pkmn|
  next true if pkmn.check_evolution_on_use_item(item)
  next false
})

ItemHandlers::UseOnPokemon.add(:LINKINGCORD, proc { |item, qty, pkmn, screen|
  if pkmn.shadowPokemon?
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  end
  new_species = pkmn.check_evolution_on_use_item(item)
  if new_species
    pbFadeOutInWithMusic do
      evo_screen = PokemonEvolutionScene.new
      evo_screen.pbStartScreen(pkmn, new_species)
      evo_screen.pbEvolution(false)
      evo_screen.pbEndScreen
      if screen.is_a?(UI::Party)
        use_proc = proc { |pk| 
          next (pk.check_evolution_on_use_item(item)) ? :can_use : :cannot_use }
        valid_values = [:can_use]
        use_annotations = {
          :can_use    => _INTL("能使用！"),
          :cannot_use => _INTL("不能使用")
        }
        screen.set_able_annotation_proc(use_proc, valid_values, use_annotations)
        screen.refresh
      end
    end
    next true
  end
  screen.show_message(_INTL("即便使用也无效果哦。"))
  next false
})

ItemHandlers::UseOpensScreen.add(:LINKINGCORD,
  proc { |item| next true }
)

#===============================================================================
# 其他
#===============================================================================
ItemHandlers::UsableOnPokemon.addIf(:evolution_helditems,
  proc { |item| GameData::Item.get(item).is_TradeEvolutionItem? && Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY },
  proc { |item, pkmn|
    next true if pkmn.check_evolution_on_use_item(item)
    next false
  }
)

ItemHandlers::UseOnPokemon.addIf(:evolution_helditems,
  proc { |item| GameData::Item.get(item).is_TradeEvolutionItem? && Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY },
  proc { |item, qty, pkmn, screen|
    if pkmn.shadowPokemon?
      screen.show_message(_INTL("即便使用也无效果哦。"))
      next false
    end
    new_species = pkmn.check_evolution_on_use_item(item)
    if new_species
      pbFadeOutInWithMusic do
        evo_screen = PokemonEvolutionScene.new
        evo_screen.pbStartScreen(pkmn, new_species)
        olditem = pkmn.item # 以防道具被删除
        evo_screen.pbEvolution(false)
        pkmn.item = olditem
        evo_screen.pbEndScreen
        if screen.is_a?(UI::Party)
          use_proc = proc { |pk| next (pk.check_evolution_on_use_item(item)) ? :can_use : :cannot_use }
          valid_values = [:can_use]
          use_annotations = {
            :can_use    => _INTL("能使用！"),
            :cannot_use => _INTL("不能使用")
          }
          screen.set_able_annotation_proc(use_proc, valid_values, use_annotations)
          screen.refresh
        end
      end
      next true
    end
    screen.show_message(_INTL("即便使用也无效果哦。"))
    next false
  }
)

ItemHandlers::UseOpensScreen.addIf(:evolution_helditems,
  proc { |item| GameData::Item.get(item).is_TradeEvolutionItem? && Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY },
  proc { |item| next true }
)