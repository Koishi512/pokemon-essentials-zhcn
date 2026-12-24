module GameData
  class Item
    def is_TradeEvolutionItem?
      items = [
        :KINGSROCK, :METALCOAT, :DRAGONSCALE, :UPGRADE, :DEEPSEATOOTH, :DEEPSEASCALE, :PROTECTOR,
        :ELECTIRIZER, :MAGMARIZER, :DUBIOUSDISC, :REAPERCLOTH, :PRISMSCALE, :SACHET, :WHIPPEDCREAM
      ]
      return items.include?(@id)
    end
  end
end

# pbUseItem
alias gen9pack_pbUseItem pbUseItem
def pbUseItem(bag, item, bag_screen = nil)
  item_data = GameData::Item.get(item)
  if item_data.is_TradeEvolutionItem? && Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY
    if $player.pokemon_count == 0
      pbMessage(_INTL("There is no Pokémon."))
      return 0
    end
    ret = false
    pbFadeOutIn do
      party_screen = UI::Party.new($player.party, mode: :use_item)
      use_proc = proc { |pkmn| next (pkmn.check_evolution_on_use_item(item)) ? :can_use : :cannot_use }
      valid_values = [:can_use]
      use_annotations = {
        :can_use    => _INTL("Can Use"),
        :cannot_use => _INTL("Cannot Use")
      }
      party_screen.set_able_annotation_proc(use_proc, valid_values, use_annotations)
      party_screen.choose_pokemon do |pkmn, party_index|
        next true if party_index < 0
        next false if !pbCanPokemonHaveItemUsedOnIt?(pkmn, item)
        qty = 1
        max_at_once = ItemHandlers.triggerUseOnPokemonMaximum(item, pkmn)
        max_at_once = [max_at_once, bag.quantity(item)].min
        if max_at_once > 1
          pbPlayDecisionSE
          qty = party_screen.choose_number(
            _INTL("How many {1} do you want to use?", GameData::Item.get(item).portion_name_plural), max_at_once
          )
          party_screen.set_help_text("")
        end
        next false if qty <= 0
        ret = ItemHandlers.triggerUseOnPokemon(item, qty, pkmn, party_screen)
        if ret && item_data.consumed_after_use?
          bag.remove(item, qty)
          if !bag.has?(item)
            party_screen.show_message(_INTL("You used your last {1}.", item_data.portion_name))
            next true
          end
        end
        next false
      end
      bag_screen&.refresh
    end
    return (ret) ? 1 : 0
  else
    return gen9pack_pbUseItem(bag, item, bag_screen)
  end
end 