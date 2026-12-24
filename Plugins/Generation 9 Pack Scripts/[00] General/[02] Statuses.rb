################################################################################
# 
# New GameData::Status additions.
# 
################################################################################
#-------------------------------------------------------------------------------
# Drowsy
#-------------------------------------------------------------------------------
# This status has the following effects:
#  -The user has a 33% chance to be unable to act each turn. 66% in Snow/Hail.
#  -The user takes 33% more damage while Drowsy.
#  -Drowziness may end naturally after 2-3 turns.
#  -Drowsiness may end early if a move with the "ElectrocutesUser" flag is used on or by the user.
#  -Is applied/blocked/healed/reduced in duration by the same things that interact with the Sleep status.
#-------------------------------------------------------------------------------
GameData::Status.register({
  :id            => :DROWSY,
  :name          => _INTL("Drowsy"),
  :animation     => "Drowsy",
  :icon_position => 5
})

#-------------------------------------------------------------------------------
# Frostbite
#-------------------------------------------------------------------------------
# This has the following effects:
#  -The user takes damage at the end of each round equal to 1/16th their max HP.
#  -Damage dealt by the user's special attacks is halved.
#  -Frostbite may end early if a move with the "ThawsUser" flag is used on or by the user.
#  -Is applied/blocked/healed by the same things that interact with the Frozen status.
#-------------------------------------------------------------------------------
GameData::Status.register({
  :id            => :FROSTBITE,
  :name          => _INTL("Frostbite"),
  :animation     => "Frostbite",
  :icon_position => 6
})