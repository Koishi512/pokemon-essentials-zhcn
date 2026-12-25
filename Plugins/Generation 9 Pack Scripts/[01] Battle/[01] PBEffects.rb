################################################################################
# 新增的 PBEffects。
################################################################################
module PBEffects
  Splinters       = 400 # 用于标记战斗者处于尖刺碎片效果影响下。
  SplintersType   = 401 # 用于确定尖刺碎片伤害的属性相性。
end

#-------------------------------------------------------------------------------
# 添加到调试菜单的新效果和数值。
#-------------------------------------------------------------------------------
module Battle::DebugVariables
  BATTLER_EFFECTS[PBEffects::Splinters]       = { name: "尖刺碎片剩余回合数", default: 0 }
  BATTLER_EFFECTS[PBEffects::SplintersType]   = { name: "尖刺碎片伤害属性",   default: nil, type: :type }

  if Settings::CHAMPIONS_MECHANICS
    BATTLER_EFFECTS[PBEffects::FlashFire]     = { name: "引火强化火属性招式",    default: false}
  end
end