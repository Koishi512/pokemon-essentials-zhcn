################################################################################
# New PBEffects.
################################################################################
module PBEffects
  Splinters       = 400 # Used to flag a battler as under the splinters effect.
  SplintersType   = 401 # Used to determine the type effectiveness of splinters damage.
end

#-------------------------------------------------------------------------------
# New effects and values to be added to the debug menu.
#-------------------------------------------------------------------------------
module Battle::DebugVariables
  BATTLER_EFFECTS[PBEffects::Splinters]       = { name: "Splinters number of rounds remaining", default: 0 }
  BATTLER_EFFECTS[PBEffects::SplintersType]   = { name: "Splinters damage typing",              default: nil, type: :type }

  if Settings::CHAMPIONS_MECHANICS
    BATTLER_EFFECTS[PBEffects::FlashFire]     = { name: "Fire Boost powering up Fire moves",    default: false}
  end
end