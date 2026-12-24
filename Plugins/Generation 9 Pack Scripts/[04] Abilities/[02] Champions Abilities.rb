#===============================================================================
# Unseen Fist
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.add(:UNSEENFIST,
  proc { |ability, user, target, move, mults, power, type|
    if Settings::CHAMPIONS_MECHANICS
      if  target.effects[PBEffects::BurningBulwark]         ||
          target.effects[PBEffects::BanefulBunker]          ||
          target.effects[PBEffects::KingsShield]            ||
          target.effects[PBEffects::Obstruct]               ||
          target.effects[PBEffects::Protect]                ||
          target.effects[PBEffects::SpikyShield]            ||
          target.pbOwnSide.effects[PBEffects::CraftyShield] ||
          target.pbOwnSide.effects[PBEffects::MatBlock]     ||
          target.pbOwnSide.effects[PBEffects::QuickGuard]   ||
          target.pbOwnSide.effects[PBEffects::WideGuard]
        mults[:final_damage_multiplier] *= 0.25 if move.pbContactMove?(user)
      end
    end
  }
)

Battle::AbilityEffects::OnDealingHit.add(:UNSEENFIST,
  proc { |ability, user, target, move, battle|
    next if !Settings::CHAMPIONS_MECHANICS
    next if !move.pbContactMove?(user)
    next if !target.effects[PBEffects::BurningBulwark]         &&
            !target.effects[PBEffects::BanefulBunker]          &&
            !target.effects[PBEffects::KingsShield]            &&
            !target.effects[PBEffects::Obstruct]               &&
            !target.effects[PBEffects::Protect]                &&
            !target.effects[PBEffects::SpikyShield]            &&
            !target.pbOwnSide.effects[PBEffects::CraftyShield] &&
            !target.pbOwnSide.effects[PBEffects::MatBlock]     &&
            !target.pbOwnSide.effects[PBEffects::QuickGuard]   &&
            !target.pbOwnSide.effects[PBEffects::WideGuard]
    battle.pbShowAbilitySplash(user)
    battle.pbDisplay(_INTL("The opposing {1} couldn't fully protect itself and got hurt!", target.pbThis))
    battle.pbHideAbilitySplash(user)
  }
)

#===============================================================================
# Piercing Drill
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.copy(:UNSEENFIST, :PIERCINGDRILL)
Battle::AbilityEffects::OnDealingHit.copy(:UNSEENFIST, :PIERCINGDRILL)

#===============================================================================
# Toxic Boost
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.add(:TOXICBOOST,
  proc { |ability, user, target, move, mults, power, type|
    if user.poisoned? && move.physicalMove?
      mults[:power_multiplier] *= Settings::CHAMPIONS_MECHANICS ? 2.0 : 1.5
    end
  }
)

#===============================================================================
# Special Order
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:SPECIALORDER,
  proc { |ability, battler, battle, switch_in|
    battler.pbRaiseStatStageByAbility(:SPECIAL_ATTACK, 1, battler)
  }
)