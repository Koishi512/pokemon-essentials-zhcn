#===============================================================================
# Insomnia, Vital Spirit
#===============================================================================
# Adds Drowsy as a status that may be healed.
#-------------------------------------------------------------------------------
Battle::AbilityEffects::StatusImmunity.add(:INSOMNIA,
  proc { |ability, battler, status|
    next true if [:SLEEP, :DROWSY].include?(status)
  }
)

Battle::AbilityEffects::StatusImmunity.copy(:INSOMNIA, :SWEETVEIL, :VITALSPIRIT)

Battle::AbilityEffects::OnSwitchOut.add(:INSOMNIA,
  proc { |ability, battler, endOfBattle|
    next if ![:SLEEP, :DROWSY].include?(battler.status)
    PBDebug.log("[Ability triggered] #{battler.pbOfThis} #{battler.abilityName}")
    battler.status = :NONE
  }
)

Battle::AbilityEffects::OnSwitchOut.copy(:INSOMNIA, :VITALSPIRIT)

Battle::AbilityEffects::StatusCure.add(:INSOMNIA,
  proc { |ability, battler|
    next if ![:SLEEP, :DROWSY].include?(battler.status)
    battler.battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(Battle::Visuals::USE_ABILITY_SPLASH)
    if !Battle::Visuals::USE_ABILITY_SPLASH
      case oldStatus
      when :SLEEP  then msg = _INTL("{1} {2} woke it up!", battler.pbOfThis, battler.abilityName)
      when :DROWSY then msg = _INTL("{1} {2} made it alert again!", battler.pbOfThis, battler.abilityName)
      end
      battler.battle.pbDisplay(msg)
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

Battle::AbilityEffects::StatusCure.copy(:INSOMNIA, :VITALSPIRIT)


#===============================================================================
# Magma Armor
#===============================================================================
# Adds Frostbite as a status that may be healed.
#-------------------------------------------------------------------------------
Battle::AbilityEffects::StatusImmunity.add(:MAGMAARMOR,
  proc { |ability, battler, status|
    next true if [:FROZEN, :FROSTBITE].include?(status)
  }
)

Battle::AbilityEffects::StatusCure.add(:MAGMAARMOR,
  proc { |ability, battler|
    next if ![:FROZEN, :FROSTBITE].include?(battler.status)
    battler.battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(Battle::Visuals::USE_ABILITY_SPLASH)
    if !Battle::Visuals::USE_ABILITY_SPLASH
      case oldStatus
      when :FROZEN    then msg = _INTL("{1} {2} defrosted it!", battler.pbOfThis, battler.abilityName)
      when :FROSTBITE then msg = _INTL("{1} {2} healed its frostbite!", battler.pbOfThis, battler.abilityName)
      end
      battler.battle.pbDisplay(msg)
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

Battle::AbilityEffects::OnSwitchOut.add(:MAGMAARMOR,
  proc { |ability, battler, endOfBattle|
    next if ![:FROZEN, :FROSTBITE].include?(battler.status)
    PBDebug.log("[Ability triggered] #{battler.pbOfThis} #{battler.abilityName}")
    battler.status = :NONE
  }
)

#===============================================================================
# Healer
#===============================================================================
# Adds Drowsy/Frostbite as statuses that may be healed.
#-------------------------------------------------------------------------------
Battle::AbilityEffects::EndOfRoundHealing.add(:HEALER,
  proc { |ability, battler, battle|
    chance = Settings::CHAMPIONS_MECHANICS ? 50 : 30
    next if battle.pbRandom(100) >= chance
    showing_splash = false
    battler.allAllies(true).each do |ally|
      next if ally.status == :NONE
      battle.pbShowAbilitySplash(battler) if !showing_splash
      showing_splash = true
      old_status = ally.status
      ally.pbCureStatus(Battle::Visuals::USE_ABILITY_SPLASH)
      next if Battle::Visuals::USE_ABILITY_SPLASH
      case old_status
      when :SLEEP
        battle.pbDisplay(_INTL("{1} {2} woke its partner up!", battler.pbOfThis, battler.abilityName))
      when :POISON
        battle.pbDisplay(_INTL("{1} {2} cured its partner's poison!", battler.pbOfThis, battler.abilityName))
      when :BURN
        battle.pbDisplay(_INTL("{1} {2} healed its partner's burn!", battler.pbOfThis, battler.abilityName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1} {2} cured its partner's paralysis!", battler.pbOfThis, battler.abilityName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1} {2} defrosted its partner!", battler.pbOfThis, battler.abilityName))
      when :DROWSY
        battle.pbDisplay(_INTL("{1} {2} made its partner alert again!", battler.pbOfThis, battler.abilityName))
      when :FROSTBITE
        battle.pbDisplay(_INTL("{1} {2} healed its partner's frostbite!", battler.pbOfThis, battler.abilityName))
      end
    end
    battle.pbHideAbilitySplash(battler) if showing_splash
  }
)

#===============================================================================
# Hydration
#===============================================================================
# Adds Drowsy/Frostbite as statuses that may be healed.
#-------------------------------------------------------------------------------
Battle::AbilityEffects::EndOfRoundHealing.add(:HYDRATION,
  proc { |ability, battler, battle|
    next if battler.status == :NONE
    next if ![:Rain, :HeavyRain].include?(battler.effectiveWeather)
    battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(Battle::Visuals::USE_ABILITY_SPLASH)
    if !Battle::Visuals::USE_ABILITY_SPLASH
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1} {2} woke it up!", battler.pbOfThis, battler.abilityName))
      when :POISON
        battle.pbDisplay(_INTL("{1} {2} cured its poison!", battler.pbOfThis, battler.abilityName))
      when :BURN
        battle.pbDisplay(_INTL("{1} {2} healed its burn!", battler.pbOfThis, battler.abilityName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1} {2} cured its paralysis!", battler.pbOfThis, battler.abilityName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1} {2} defrosted it!", battler.pbOfThis, battler.abilityName))
      when :DROWSY
        battle.pbDisplay(_INTL("{1} {2} made its partner alert again!", battler.pbOfThis, battler.abilityName))
      when :FROSTBITE
        battle.pbDisplay(_INTL("{1} {2} healed its partner's frostbite!", battler.pbOfThis, battler.abilityName))
      end
    end
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# Shed Skin
#===============================================================================
# Adds Drowsy/Frostbite as statuses that may be healed.
#-------------------------------------------------------------------------------
Battle::AbilityEffects::EndOfRoundHealing.add(:SHEDSKIN,
  proc { |ability, battler, battle|
    next if battler.status == :NONE
    next if battle.pbRandom(100) >= 30
    battle.pbShowAbilitySplash(battler)
    oldStatus = battler.status
    battler.pbCureStatus(Battle::Visuals::USE_ABILITY_SPLASH)
    if !Battle::Visuals::USE_ABILITY_SPLASH
      case oldStatus
      when :SLEEP
        battle.pbDisplay(_INTL("{1} {2} woke it up!", battler.pbOfThis, battler.abilityName))
      when :POISON
        battle.pbDisplay(_INTL("{1} {2} cured its poison!", battler.pbOfThis, battler.abilityName))
      when :BURN
        battle.pbDisplay(_INTL("{1} {2} healed its burn!", battler.pbOfThis, battler.abilityName))
      when :PARALYSIS
        battle.pbDisplay(_INTL("{1} {2} cured its paralysis!", battler.pbOfThis, battler.abilityName))
      when :FROZEN
        battle.pbDisplay(_INTL("{1} {2} defrosted it!", battler.pbOfThis, battler.abilityName))
      when :DROWSY
        battle.pbDisplay(_INTL("{1} {2} made its partner alert again!", battler.pbOfThis, battler.abilityName))
      when :FROSTBITE
        battle.pbDisplay(_INTL("{1} {2} healed its partner's frostbite!", battler.pbOfThis, battler.abilityName))
      end
    end
    battle.pbHideAbilitySplash(battler)
  }
)
