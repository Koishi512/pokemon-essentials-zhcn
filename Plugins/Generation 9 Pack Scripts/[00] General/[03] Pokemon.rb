class Pokemon
  # Aliased to add Linking Cord and Trade Item
  alias gen9pack_check_evolution_on_use_item check_evolution_on_use_item
  def check_evolution_on_use_item(item_used)
    # Linking Cord
    if item_used == :LINKINGCORD
      ret = check_evolution_internal do |pkmn, new_sp, method, param|
        success = false
        success = GameData::Evolution.get(method).call_on_trade(pkmn, param, nil) if method != :TradeItem
        next (success) ? new_sp : nil
      end
    end
    return ret if ret
    # Trade Item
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
# Shaymin - Sky Forme.
#-------------------------------------------------------------------------------
MultipleForms.register(:SHAYMIN, {
  "getForm" => proc { |pkmn|
    next 0 if pkmn.fainted? || [:FROZEN, :FROSTBITE].include?(pkmn.status) || PBDayNight.isNight?
  }
})