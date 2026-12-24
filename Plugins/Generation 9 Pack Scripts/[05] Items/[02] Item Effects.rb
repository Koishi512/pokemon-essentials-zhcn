#===============================================================================
# Awakening, Chesto Berry, Blue Flute
#===============================================================================
# Adds Drowsiness as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::UsableOnPokemon.add(:AWAKENING, proc { |item, pkmn|
  next pkmn.able? && [:SLEEP, :DROWSY].include?(pkmn.status)
})
ItemHandlers::UseOnPokemon.add(:AWAKENING, proc { |item, qty, pkmn, screen|
  if pkmn.fainted? || ![:SLEEP, :DROWSY].include?(pkmn.status)
    screen.show_message(_INTL("It won't have any effect."))
    next false
  end
  pbSEPlay("Use item in party")
  case pkmn.status
  when :SLEEP  then msg = _INTL("{1} woke up.", pkmn.name)
  when :DROWSY then msg = _INTL("{1} became alert again.", pkmn.name)
  end
  pkmn.heal_status
  screen.refresh
  screen.show_message(msg)
  next true
})

ItemHandlers::UsableOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE, :POKEFLUTE)
ItemHandlers::UseOnPokemon.copy(:AWAKENING, :CHESTOBERRY, :BLUEFLUTE, :POKEFLUTE)

#===============================================================================
# Ice Heal, Aspear Berry
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
ItemHandlers::UsableOnPokemon.add(:ICEHEAL, proc { |item, pkmn|
  next pkmn.able? && [:FROZEN, :FROSTBITE].include?(pkmn.status)
})
ItemHandlers::UseOnPokemon.add(:ICEHEAL, proc { |item, qty, pkmn, screen|
  if pkmn.fainted? || ![:FROZEN, :FROSTBITE].include?(pkmn.status)
    screen.show_message(_INTL("It won't have any effect."))
    next false
  end
  pbSEPlay("Use item in party")
  case pkmn.status
  when :FROZEN    then msg = _INTL("{1} was thawed out.", pkmn.name)
  when :FROSTBITE then msg = _INTL("{1}'s frostbite was healed.", pkmn.name)
  end
  pkmn.heal_status
  screen.refresh
  screen.show_message(msg)
  next true
})

ItemHandlers::UsableOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)
ItemHandlers::UseOnPokemon.copy(:ICEHEAL, :ASPEARBERRY)

#===============================================================================
# Meteorite
#===============================================================================
ItemHandlers::UseOnPokemon.add(:METEORITE, proc { |item, qty, pkmn, screen|
  if !pkmn.isSpecies?(:DEOXYS)
    screen.show_message(_INTL("It had no effect."))
    next false
  elsif pkmn.fainted?
    screen.show_message(_INTL("This can't be used on the fainted Pokémon."))
    next false
  end
  choices = [
    _INTL("Normal Forme"),
    _INTL("Attack Forme"),
    _INTL("Defense Forme"),
    _INTL("Speed Forme"),
    _INTL("Cancel")
  ]
  new_form = screen.show_choice_message(_INTL("Which form should {1} change into?", pkmn.name), choices, pkmn.form)
  if new_form == pkmn.form
    screen.show_message(_INTL("It won't have any effect."))
    next false
  elsif new_form > -1 && new_form < choices.length - 1
    pkmn.setForm(new_form) do
      screen.refresh
      screen.show_message(_INTL("{1} transformed!", pkmn.name))
    end
    next true
  end
  next false
})

#===============================================================================
# Gracidea
#===============================================================================
# Can now toggle between Shaymin forms, and fails if the user is Frostbitten.
#-------------------------------------------------------------------------------
ItemHandlers::UseOnPokemon.add(:GRACIDEA, proc { |item, qty, pkmn, screen|
  if !pkmn.isSpecies?(:SHAYMIN) || pkmn.form != 0 ||
     [:FROZEN, :FROSTBITE].include?(pkmn.status) || PBDayNight.isNight?
    screen.show_message(_INTL("It had no effect."))
    next false
  elsif pkmn.fainted?
    screen.show_message(_INTL("This can't be used on the fainted Pokémon."))
    next false
  end
  pkmn.setForm(1) do
    screen.refresh
    screen.show_message(_INTL("{1} changed Forme!", pkmn.name))
  end
  next true
})

#===============================================================================
# Hopo Berry
#===============================================================================
ItemHandlers::UseOnPokemon.copy(:ETHER, :HOPOBERRY)

#===============================================================================
# Canari Bread
#===============================================================================
ItemHandlers::UseOnPokemon.add(:CANARIBREAD, proc { |item, qty, pkmn, screen|
  next pbHPItem(pkmn, 100, screen)
})

ItemHandlers::UsableOnPokemon.copy(:POTION, :CANARIBREAD)



#===============================================================================
# Linking Cord
#===============================================================================
ItemHandlers::UsableOnPokemon.add(:LINKINGCORD, proc { |item, pkmn|
  next true if pkmn.check_evolution_on_use_item(item)
  next false
})

ItemHandlers::UseOnPokemon.add(:LINKINGCORD, proc { |item, qty, pkmn, screen|
  if pkmn.shadowPokemon?
    screen.show_message(_INTL("It won't have any effect."))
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
          :can_use    => _INTL("Can Use"),
          :cannot_use => _INTL("Cannot Use")
        }
        screen.set_able_annotation_proc(use_proc, valid_values, use_annotations)
        screen.refresh
      end
    end
    next true
  end
  screen.show_message(_INTL("It won't have any effect."))
  next false
})

ItemHandlers::UseOpensScreen.add(:LINKINGCORD,
  proc { |item| next true }
)

#===============================================================================
# Others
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
      screen.show_message(_INTL("It won't have any effect."))
      next false
    end
    new_species = pkmn.check_evolution_on_use_item(item)
    if new_species
      pbFadeOutInWithMusic do
        evo_screen = PokemonEvolutionScene.new
        evo_screen.pbStartScreen(pkmn, new_species)
        olditem = pkmn.item # in case deleted
        evo_screen.pbEvolution(false)
        pkmn.item = olditem
        evo_screen.pbEndScreen
        if screen.is_a?(UI::Party)
          use_proc = proc { |pk| next (pk.check_evolution_on_use_item(item)) ? :can_use : :cannot_use }
          valid_values = [:can_use]
          use_annotations = {
            :can_use    => _INTL("Can Use"),
            :cannot_use => _INTL("Cannot Use")
          }
          screen.set_able_annotation_proc(use_proc, valid_values, use_annotations)
          screen.refresh
        end
      end
      next true
    end
    screen.show_message(_INTL("It won't have any effect."))
    next false
  }
)

ItemHandlers::UseOpensScreen.addIf(:evolution_helditems,
  proc { |item| GameData::Item.get(item).is_TradeEvolutionItem? && Settings::TRADE_ITEM_CAN_BE_USED_DIRECTLY },
  proc { |item| next true }
)