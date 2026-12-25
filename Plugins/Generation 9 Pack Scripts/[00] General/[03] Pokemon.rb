class Pokemon
  # 添加联系绳与通信交换进化道具的别名方法
  alias gen9pack_check_evolution_on_use_item check_evolution_on_use_item
  def check_evolution_on_use_item(item_used)
    # 联系绳
    if item_used == :LINKINGCORD
      ret = check_evolution_internal do |pkmn, new_sp, method, param|
        success = false
        success = GameData::Evolution.get(method).call_on_trade(pkmn, param, nil) if method != :TradeItem
        next (success) ? new_sp : nil
      end
    end
    return ret if ret
    # 通信交换进化道具
    if Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY && GameData::Item.get(item_used).is_TradeEvolutionItem?
      ret = check_evolution_internal do |pkmn, new_sp, method, param|
        next (method == :TradeItem && param == item_used) ?  new_sp : nil
      end
    end
    return ret if ret
    return gen9pack_check_evolution_on_use_item(item_used)
  end
end

#-------------------------------------------------------------------------------
# 谢米 - 天空形态。
#-------------------------------------------------------------------------------
MultipleForms.register(:SHAYMIN, {
  "getForm" => proc { |pkmn|
    next 0 if pkmn.fainted? || [:FROZEN, :FROSTBITE].include?(pkmn.status) || PBDayNight.isNight?
  }
})

class UI::PokedexEntryVisuals < UI::BaseVisuals
  alias gen9pack_refresh_sprite_species refresh_sprite_species
  def refresh_sprite_species
    gen9pack_refresh_sprite_species
    if @sprites[:back_form]
      @sprites[:back_form].zoom_x = @sprites[:back_form].zoom_y = 2.0 / 3
    end
  end
end