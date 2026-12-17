#===============================================================================
#
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # 用户界面。
  #-----------------------------------------------------------------------------

  # 战斗开始时，背景图像会与双方底座以及训练家/宝可梦一起向旁边移动。
  # 若此项为true，背景将不会移动（底座/训练家/宝可梦仍会移动）。
  DISABLE_SLIDING_BACKGROUND          = false
  # 战斗中“战斗”菜单内招式名称的主色，是否采用该招式属性对应的
  # cursor_fight.png中坐标(10,34)处像素的颜色（true），
  # 还是采用默认的黑色（false）。
  BATTLE_MOVE_NAME_COLOR_FROM_GRAPHIC = true
  # 战斗中选中的宝可梦（无论是因为正在为其选择指令还是将其作为目标）的
  # 数据框是否稍微上下浮动。
  BOB_BATTLE_DATA_BOX_IF_SELECTED     = true
  # 战斗中选中的宝可梦（正在为其选择指令时）的精灵图是否稍微上下浮动。
  BOB_BATTLER_SPRITE_IF_SELECTED      = true
  # 战斗中作为目标的宝可梦的精灵图是否闪烁显示/隐藏。
  FLASH_BATTLER_SPRITE_IF_TARGETED    = true
  # “呼叫”战斗指令是否替换“逃跑”/“取消”战斗指令。若为false，
  # 在可能的情况下两者都会显示。“呼叫”仅对暗影宝可梦可用。
  CALL_REPLACES_RUN                   = false
  # 指令界面是否会隐藏无用指令的按钮（例如不允许逃跑时的“逃跑”，
  # 或应用了“disableBag”战斗规则时的“背包”）。
  HIDE_USELESS_BATTLE_COMMANDS        = true

  #-----------------------------------------------------------------------------
  # 行动顺序与不听话。
  #-----------------------------------------------------------------------------

  # 宝可梦超级进化后是否重新计算行动顺序。
  RECALCULATE_TURN_ORDER_AFTER_MEGA_EVOLUTION = (MECHANICS_GENERATION >= 7)
  # 宝可梦的速度能力值发生变化后是否重新计算行动顺序。
  RECALCULATE_TURN_ORDER_AFTER_SPEED_CHANGES  = (MECHANICS_GENERATION >= 8)
  # 若宝可梦等级相对于玩家拥有的道馆徽章数量过高，
  # 任何宝可梦（无论是玩家原本拥有的还是别人的）是否都可能不听从玩家的指令。
  ANY_HIGH_LEVEL_POKEMON_CAN_DISOBEY          = false
  # 若宝可梦等级相对于玩家拥有的道馆徽章数量过高，
  # 别人的宝可梦是否可能不听从玩家的指令。
  FOREIGN_HIGH_LEVEL_POKEMON_CAN_DISOBEY      = true

  #-----------------------------------------------------------------------------
  # 超级进化。
  #-----------------------------------------------------------------------------

  # 当该游戏开关为ON时，战斗中所有宝可梦即使原本可以超级进化，也无法超级进化。
  NO_MEGA_EVOLUTION = 34

  #-----------------------------------------------------------------------------
  # 招式使用计算。
  #-----------------------------------------------------------------------------

  # 招式的物理/特殊分类是像较新的世代那样取决于招式本身（true），
  # 还是像较旧的世代那样取决于其属性（false）。
  MOVE_CATEGORY_PER_MOVE           = (MECHANICS_GENERATION >= 4)
  # 对于4倍和0.25倍属性克制，是否有专门的“效果绝佳！”/“效果不好……”消息（true），
  # 还是这些克制倍率使用更宽泛的“效果绝佳！”/“效果不好……”消息（false）。
  MORE_TYPE_EFFECTIVENESS_MESSAGES = (MECHANICS_GENERATION >= 9)
  # 击中要害是造成1.5倍伤害且有4个等级（true），还是像第5世代那样造成2倍伤害
  # 且有5个等级（false）。还决定击中要害率是否可以被变身/自我暗示复制。
  NEW_CRITICAL_HIT_RATE_MECHANICS  = (MECHANICS_GENERATION >= 6)
  # 是否有若干与宝可梦属性相关的效果生效：
  #   * 电属性宝可梦免疫麻痹。
  #   * 幽灵属性宝可梦免疫无法逃走。
  #   * 草属性宝可梦免疫粉末类招式及孢子特性。
  #   * 毒属性宝可梦使用剧毒时不会落空。
  MORE_TYPE_EFFECTS                = (MECHANICS_GENERATION >= 6)
  # 使玩家的宝可梦除HP外的每项能力在战斗中提升1.1倍所需的最少道馆徽章数量。
  NUM_BADGES_BOOST_ATTACK          = (MECHANICS_GENERATION >= 4) ? 999 : 1
  NUM_BADGES_BOOST_DEFENSE         = (MECHANICS_GENERATION >= 4) ? 999 : 5
  NUM_BADGES_BOOST_SPECIAL_ATTACK  = (MECHANICS_GENERATION >= 4) ? 999 : 7
  NUM_BADGES_BOOST_SPECIAL_DEFENSE = (MECHANICS_GENERATION >= 4) ? 999 : 7
  NUM_BADGES_BOOST_SPEED           = (MECHANICS_GENERATION >= 4) ? 999 : 3

  #-----------------------------------------------------------------------------
  # 招式、特性与道具效果。
  #-----------------------------------------------------------------------------

  # 战斗的默认天气或默认场地是否可以（false）或不可以（true）被
  # 引发其他天气的特性或招式覆盖。
  # 这不适用于原始天气（大晴天、大雨、强风），它们可以替换默认天气。
  DEFAULT_WEATHER_AND_TERRAIN_CANNOT_BE_REPLACED = (MECHANICS_GENERATION >= 9)
  # 战斗中的冰雹天气是否改为由第9世代及之后的下雪替代。
  # 影响降雪特性引发的天气，以及主世界正在下冰雹时的默认战斗天气。
  USE_SNOWSTORM_WEATHER_INSTEAD_OF_HAIL          = (MECHANICS_GENERATION >= 9)
  # 由特性引起的天气是持续5回合（true）还是永远持续（false）。
  FIXED_DURATION_WEATHER_FROM_ABILITY            = (MECHANICS_GENERATION >= 6)
  # 玩家的宝可梦使用渴望/小偷从野生宝可梦身上偷到的携带道具，
  # 是直接放入玩家的背包（true），还是最终由使用了渴望/小偷的宝可梦携带（false）。
  STOLEN_HELD_ITEMS_GO_INTO_BAG                  = (MECHANICS_GENERATION >= 9)
  # X道具（X攻击等）是提升2个能力等级（true）还是1个（false）。
  X_STAT_ITEMS_RAISE_BY_TWO_STAGES               = (MECHANICS_GENERATION >= 7)
  # 部分精灵球的捕获率倍率是采用第7世代及之后的数值（true），
  # 还是采用更早世代的数值（false）。
  NEW_POKE_BALL_CATCH_RATES                      = (MECHANICS_GENERATION >= 7)
  # 心之水滴是使超能力属性和龙属性招式的威力提高20%（true），
  # 还是使携带者的特攻和特防提高50%（false）。
  SOUL_DEW_POWERS_UP_TYPES                       = (MECHANICS_GENERATION >= 7)
  # 甲贺忍蛙的战斗羁绊特性在击倒目标时，是使它变为小智版甲贺忍蛙（false），
  # 还是提升其攻击/特攻/速度（true）。无论哪种，每场战斗只发生一次。
  GRENINJA_BATTLE_BOND_RAISES_STATS              = (MECHANICS_GENERATION >= 9)

  #-----------------------------------------------------------------------------
  # 友好度。
  #-----------------------------------------------------------------------------

  # 高亲密度的宝可梦是否会从战斗中获得更多经验值、
  # 有几率自行避免/治愈负面效果、抵抗濒死等。
  AFFECTION_EFFECTS        = false
  # 宝可梦的亲密度是否被限制在179，并且只能通过提升亲密度的树果
  # 进一步提高。默认与AFFECTION_EFFECTS相关联，因为友好度效果只会在
  # 亲密度高于179时才开始生效。还会将亲密度进化的阈值降低到160。
  APPLY_HAPPINESS_SOFT_CAP = AFFECTION_EFFECTS

  #-----------------------------------------------------------------------------
  # 捕获宝可梦。
  #-----------------------------------------------------------------------------

  # 等级低于13的野生宝可梦是否更容易被捕获。
  CATCH_RATE_BONUS_FOR_LOW_LEVEL                      = (MECHANICS_GENERATION >= 8)
  # 若玩家的道馆徽章数量少于该值，捕获任何等级高于玩家宝可梦的野生宝可梦的几率
  # 将除以10。0表示此惩罚从不生效。注意，此设置不应与
  # CATCH_RATE_PENALTY_IF_POKEMON_WILL_NOT_OBEY设置同时使用。
  NUM_BADGES_TO_NOT_MAKE_HIGHER_LEVEL_CAPTURES_HARDER = (MECHANICS_GENERATION == 8) ? 8 : 0
  # 若为true，因等级原因本会不听从玩家的野生宝可梦（但若在最大听话等级的5级以内除外）
  # 将更难被捕获。注意，此设置不应与
  # NUM_BADGES_TO_NOT_MAKE_HIGHER_LEVEL_CAPTURES_HARDER设置同时使用。
  CATCH_RATE_PENALTY_IF_POKEMON_WILL_NOT_OBEY         = (MECHANICS_GENERATION >= 9)
  # 是否启用会心捕捉机制。注意，其计算基于600种以上的宝可梦总数
  # （即需要捕获这么多物种才能达到最高的2.5倍会心捕捉几率），
  # 而你的游戏中物种数量可能更少。
  ENABLE_CRITICAL_CAPTURES                            = (MECHANICS_GENERATION >= 5)
  # 若队伍已满，捕获新宝可梦后是否会询问玩家要如何处理它。
  # 若为true，玩家可以在选项界面中切换是否询问此问题。
  NEW_CAPTURE_CAN_REPLACE_PARTY_MEMBER                = (MECHANICS_GENERATION >= 7)

  #-----------------------------------------------------------------------------
  # 经验值与基础点数获得。
  #-----------------------------------------------------------------------------

  # 击败宝可梦获得的经验值是否应根据获得经验者的等级进行缩放。
  SCALED_EXP_FORMULA                    = (MECHANICS_GENERATION == 5 || MECHANICS_GENERATION >= 7)
  # 击败宝可梦获得的经验值是在每只参与者之间平均分配（true），
  # 还是每只参与者都获得同样多的经验值（false）。这也适用于通过
  # 学习装置（携带物品版）获得的经验值分配给所有携带学习装置的宝可梦。
  SPLIT_EXP_BETWEEN_GAINERS             = (MECHANICS_GENERATION <= 5)
  # 若宝可梦属于其他训练家，击败它获得的经验值是否乘以1.5。
  MORE_EXP_FROM_TRAINER_POKEMON         = (MECHANICS_GENERATION <= 6)
  # 若宝可梦在某个特定等级或以上通过升级进化，且其等级已达到或超过该等级，
  # 击败它获得的经验值是否乘以1.2。
  MORE_EXP_AT_EVOLUTION_LEVEL_OR_HIGHER = (MECHANICS_GENERATION >= 6)
  # 携带力量类道具的宝可梦在对应能力上获得8点（true）还是4点（false）基础点数。
  MORE_EVS_FROM_POWER_ITEMS             = (MECHANICS_GENERATION >= 7)
  # 捕获宝可梦是否获得经验值。
  GAIN_EXP_FOR_CAPTURE                  = (MECHANICS_GENERATION >= 6)

  #-----------------------------------------------------------------------------
  # 战斗结束。
  #-----------------------------------------------------------------------------

  # 训练家战斗中，“逃跑”指令是允许玩家以失败告终来结束战斗（true），
  # 还是没有任何效果（false）。
  CAN_FORFEIT_TRAINER_BATTLES         = (MECHANICS_GENERATION >= 9)
  # 当该游戏开关为ON时，玩家在输掉战斗时不会损失金钱
  # （击败训练家时仍可获得金钱）。
  NO_MONEY_LOSS                       = 33
  # 已被消耗的携带道具（树果除外）是否会在战斗结束时恢复。
  RESTORE_HELD_ITEMS_AFTER_BATTLE     = (MECHANICS_GENERATION >= 9)
  # 队伍中的宝可梦是否在所有战斗结束后都检查能否进化，无论战斗结果如何（true），
  # 还是只在玩家获胜后检查（false）。
  CHECK_EVOLUTION_AFTER_ALL_BATTLES   = (MECHANICS_GENERATION >= 6)
  # 濒死的宝可梦在战斗后是否可以尝试进化。
  CHECK_EVOLUTION_FOR_FAINTED_POKEMON = true

  #-----------------------------------------------------------------------------
  # 人工智能（AI）。
  #-----------------------------------------------------------------------------

  # 拥有“Legendary”“Mythical”或“UltraBeast”标记的野生宝可梦
  # （如pokemon.txt中所定义）是否拥有更聪明的AI。它们的技能等级设为32，
  # 这是一个中等的技能等级。
  SMARTER_WILD_LEGENDARY_POKEMON = true
end
