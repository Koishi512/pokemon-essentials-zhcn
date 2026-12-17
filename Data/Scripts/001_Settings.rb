#==============================================================================#
#                              Pokémon Essentials                              #
#                                  Version 22                                  #
#                https://github.com/Maruno17/pokemon-essentials                #
#==============================================================================#

module Settings
  # 你的游戏版本。需遵循MAJOR.MINOR.PATCH格式。
  GAME_VERSION = "1.0.0"

  # 战斗系统遵循的世代。用于整个对战脚本，以及其他一些用于战斗内外的设置
  # （当然，你可以更改这些设置以适应你的游戏）。
  # 请注意，这并不完美。Essentials并不能准确地复制每一个世代的机制。
  # 它被认为是足够好的。只有第5世代及之后的版本才得到合理支持。
  MECHANICS_GENERATION = 9

  # 玩家可用的保存槽选项。是以下之一：
  #   * :one       = 经典保存。只有一个保存文件，保存时会被替换。
  #   * :adventure = 每个冒险（即开始新游戏）都有自己的单个保存槽。
  #                  允许玩家保存多个冒险，但每个冒险在保存时都表现得像经典一样。
  #   * :multiple  = 无限数量的保存槽始终可用。玩家可以随时选择保存到空的保存槽，或者覆盖现有的保存槽。
  SAVE_SLOTS = :multiple

  #-----------------------------------------------------------------------------
  # 致谢
  #-----------------------------------------------------------------------------

  # 你的游戏的致谢名单，以数组形式呈现。
  # 你可以通过在 _INTL() 中包装某些行来允许它们被翻译。 空白行只是 ""。
  # 要将一行分成两列，可以在其中放置 "<s>"。插件致谢和
  # Essentials 引擎致谢会自动添加到这些致谢的末尾。
  # 这里的一切都只是示例！用你的致谢替换它们。
  def self.game_credits
    return [
      _INTL("游戏作者："),
      "Maruno",
      "",
      _INTL("也有以下人参与："),
      "A. Lee Uss<s>Anne O'Nymus",
      "Ecksam Pell<s>Jane Doe",
      "Joe Dan<s>Nick Nayme",
      "Sue Donnim<s>",
      "",
      _INTL("特别感谢："),
      "Ignoring deadlines"
    ]
  end

  #-----------------------------------------------------------------------------
  # 玩家和NPC
  #-----------------------------------------------------------------------------

  # 玩家可拥有的零花钱的最大数量。
  MAX_MONEY            = 9_999_999
  # 玩家可拥有的游戏厅代币的最大数量。
  MAX_COINS            = 99_999
  # 玩家可拥有的战斗点数的最大数量。
  MAX_BATTLE_POINTS    = 9_999
  # 玩家可拥有的火山灰的最大数量。
  MAX_SOOT             = 9_999
  # 玩家姓名的最大长度（以字符为单位）。
  MAX_PLAYER_NAME_SIZE = 12
  # 包含训练家类型和游戏变量编号的数组集合。如果变量未设置为0，
  # 则所有该训练家类型的训练家都将被命名为该变量中的内容。
  RIVAL_NAMES = [
    [:RIVAL1,   12],
    [:RIVAL2,   12],
    [:CHAMPION, 12]
  ]

  #-----------------------------------------------------------------------------
  # 主世界
  #-----------------------------------------------------------------------------

  # 室外地图是否会根据时间不同改变色调。
  TIME_SHADING               = true
  # 玩家和事件的倒影是否会水平波动。
  ANIMATE_REFLECTIONS        = true
  # 种植的树果按照第四世代及之后的机制生长（true），还是按照第三世代及之前的机制生长（false）。
  NEW_BERRY_PLANT_MECHANICS  = (MECHANICS_GENERATION >= 4)
  # 钓鱼会自动钓上宝可梦，还是需要进行反应测试（false）。
  FISHING_AUTO_HOOK          = false
  # 玩家开始钓鱼时运行的公共事件的ID（运行而不是显示抛竿动画）。
  FISHING_BEGIN_COMMON_EVENT = -1
  # 玩家停止钓鱼时运行的公共事件的ID（运行而不是显示收竿动画）。
  FISHING_END_COMMON_EVENT   = -1
  # 在狩猎地带里最多允许行走的步数（0=无穷）。
  SAFARI_STEPS               = 600
  # 捕虫大会持续的秒数（0=无穷）。
  BUG_CONTEST_TIME           = 20 * 60   # 20 分钟
  # 在野外行走时，中毒的宝可梦是否会失去HP。
  POISON_IN_FIELD            = (MECHANICS_GENERATION <= 4)
  # 在野外行走时，中毒的宝可梦会倒下
  # (true)，还是在中毒后存活并保留1点HP (false)。
  POISON_FAINT_IN_FIELD      = (MECHANICS_GENERATION <= 3)

  #-----------------------------------------------------------------------------
  # 在主世界使用招式
  #-----------------------------------------------------------------------------
  # 使用秘传招式时，你需要至少一定数量的道馆徽章（true），还是需要特定的道馆徽章（false）。 
  # 需要的数量/特定的道馆徽章定义如下。
  FIELD_MOVES_COUNT_BADGES = true
  # 依据FIELD_MOVES_COUNT_BADGES，使用秘传招式需要的道馆徽章数，或需要的特定道馆徽章。
  # 记住，道馆徽章的编号是从0开始的。道馆徽章1是第二个道馆徽章，依此类推。
  #   例：需要第2枚道馆徽章时，填写false和1；
  #       需要至少2枚道馆徽章时，填写true和2。
  BADGE_FOR_CUT       = 1
  BADGE_FOR_FLASH     = 2
  BADGE_FOR_ROCKSMASH = 3
  BADGE_FOR_SURF      = 4
  BADGE_FOR_FLY       = 5
  BADGE_FOR_STRENGTH  = 6
  BADGE_FOR_DIVE      = 7
  BADGE_FOR_WATERFALL = 8

  #-----------------------------------------------------------------------------
  # 宝可梦
  #-----------------------------------------------------------------------------

  # 宝可梦可达到的最大等级。
  MAXIMUM_LEVEL                            = 100
  # 新孵化的宝可梦的等级。
  EGG_LEVEL                                = 1
  # 新产生的宝可梦为异色的概率（65536分之x）。
  SHINY_POKEMON_CHANCE                     = (MECHANICS_GENERATION >= 6) ? 16 : 8
  # 是否允许超异色（会显示不同的异色动画）。
  SUPER_SHINY                              = (MECHANICS_GENERATION == 8)
  # 拥有"Legendary"，"Mythical"或"Ultra Beast"标签的宝可梦是否至少有3个完美个体值。
  LEGENDARIES_HAVE_SOME_PERFECT_IVS        = (MECHANICS_GENERATION >= 6)
  # 野生宝可梦/孵化的蛋感染宝可病毒的概率（65536分之x）。
  POKERUS_CHANCE                           = 3
  # 计算宝可梦的能力值时，个体值和努力值是否视为0。
  # 个体值和努力值仍然存在，仍会正常用于觉醒力量和其他装饰性内容。
  DISABLE_IVS_AND_EVS                      = false
  # 招式回忆是否会教授宝可梦孵化时掌握的蛋招式和曾通过招式记录掌握的招式。
  # 宝可梦升级招式中小于等于宝可梦等级的招式也可以回忆。
  MOVE_RELEARNER_CAN_TEACH_MORE_MOVES      = (MECHANICS_GENERATION >= 6)
  # 招式回忆会教授宝可梦升级时掌握的所有招式（true），还是只教授通常在/低于
  # 宝可梦当前等级时掌握的招式（false）。
  MOVE_RELEARNER_CAN_TEACH_ANY_LEVEL_MOVES = (MECHANICS_GENERATION == 7)

  #-----------------------------------------------------------------------------
  # 宝可梦培养与培育屋。
  #-----------------------------------------------------------------------------

  # 玩家每走一步时，培育屋中的宝可梦是否会获得经验值。
  # 对培育屋应当为true，对宝可梦寄放屋应当为false，
  # 两者在Essentials中使用相同的代码。
  DAY_CARE_POKEMON_GAIN_EXP_FROM_WALKING     = (MECHANICS_GENERATION <= 6)
  # 培育屋中的两只宝可梦为同一物种时，它们是否可以互相学习蛋招式。
  DAY_CARE_POKEMON_CAN_SHARE_EGG_MOVES       = (MECHANICS_GENERATION >= 8)
  # 是否允许培育出的宝可梦从其父亲那里继承TM/TR/HM招式。
  # 它永远不能从其母亲那里继承TM/TR/HM招式。
  BREEDING_CAN_INHERIT_MACHINE_MOVES         = (MECHANICS_GENERATION <= 5)
  # 是否允许培育出的宝可梦从其母亲那里继承蛋招式。它总是可以从其父亲那里继承蛋招式。
  BREEDING_CAN_INHERIT_EGG_MOVES_FROM_MOTHER = (MECHANICS_GENERATION >= 6)

  #-----------------------------------------------------------------------------
  # 游走宝可梦。
  #-----------------------------------------------------------------------------

  # 用于游走宝可梦的地图编号。每个地图都有可通往的其他地图数组。
  ROAMING_AREAS = {
    5  => [   21, 28, 31, 39, 41, 44, 47, 66, 69],
    21 => [5,     28, 31, 39, 41, 44, 47, 66, 69],
    28 => [5, 21,     31, 39, 41, 44, 47, 66, 69],
    31 => [5, 21, 28,     39, 41, 44, 47, 66, 69],
    39 => [5, 21, 28, 31,     41, 44, 47, 66, 69],
    41 => [5, 21, 28, 31, 39,     44, 47, 66, 69],
    44 => [5, 21, 28, 31, 39, 41,     47, 66, 69],
    47 => [5, 21, 28, 31, 39, 41, 44,     66, 69],
    66 => [5, 21, 28, 31, 39, 41, 44, 47,     69],
    69 => [5, 21, 28, 31, 39, 41, 44, 47, 66    ]
  }
  # 一组哈希，每个哈希包含一个游走宝可梦的详细信息。每个哈希中的信息如下：
  #   * :species - 宝可梦的物种符号。
  #   * :level - 宝可梦的等级。
  #   * :icon - 游走宝可梦在城镇地图上的图标在Graphics/UI/Town Map/中的名称。
  #   * :game_switch - 当此值为nil或小于等于0，或对应的游戏开关为ON时，宝可梦会游走。可选择。
  #   * :encounter_type - 以下之一：
  #       :all     = 草丛，洞穴中行走，冲浪，钓鱼（默认）
  #       :land    = 草丛，洞穴中行走
  #       :water   = 冲浪，钓鱼
  #       :surfing = 冲浪
  #       :fishing = 钓鱼
  #   * :bgm - 本相遇播放的BGM。可选择。
  #   * :areas - 决定该宝可梦游走的地图ID哈希。用于替代上面的ROAMING_AREAS。可选择。
  ROAMING_SPECIES = [
    {
      :species        => :LATIAS,
      :level          => 30,
      :icon           => "pin_latias",
      :game_switch    => 53,
      :encounter_type => :all,
      :bgm            => :roamer_battle
    },
    {
      :species        => :LATIOS,
      :level          => 30,
      :icon           => "pin_latios",
      :game_switch    => 53,
      :encounter_type => :all,
      :bgm            => :roamer_battle
    },
    {
      :species        => :KYOGRE,
      :level          => 40,
      :game_switch    => 54,
      :encounter_type => :surfing,
      :areas          => {
        2  => [   21, 31    ],
        21 => [2,     31, 69],
        31 => [2, 21,     69],
        69 => [   21, 31    ]
      }
    },
    {
      :species        => :ENTEI,
      :level          => 40,
      :icon           => "pin_entei",
      :game_switch    => 55,
      :encounter_type => :land
    }
  ]

  #-----------------------------------------------------------------------------
  # 队伍和宝可梦寄放系统。
  #-----------------------------------------------------------------------------

  # 队伍中可以容纳的宝可梦的最大数量。
  MAX_PARTY_SIZE      = 6
  # 宝可梦寄放系统盒子的数量。
  NUM_STORAGE_BOXES   = 40
  # 将宝可梦放入宝可梦寄放系统时是否会治愈它。
  # 如果为false，则它们会在宝可梦中心使用“恢复全部：整个队伍”事件命令来治愈。
  HEAL_STORED_POKEMON = (MECHANICS_GENERATION <= 7)

  #-----------------------------------------------------------------------------
  # 道具。
  #-----------------------------------------------------------------------------

  # 各种回复HP的道具回复HP的量根据第七世代之后(true)还是之前(false)的机制来决定。
  REBALANCED_HEALING_ITEM_AMOUNTS      = (MECHANICS_GENERATION >= 7)
  # 基础点数道具能让宝可梦的基础点数达到最大值（true），还是不能让宝可梦的基础点数超过100（false）。
  NO_VITAMIN_EV_CAP                    = (MECHANICS_GENERATION >= 8)
  # 愤怒馒头是作为万灵药（true）还是伤药（false）使用。
  RAGE_CANDY_BAR_CURES_STATUS_PROBLEMS = (MECHANICS_GENERATION >= 7)
  # 黑色/白色玻璃哨是分别提高/降低野生宝可梦的等级（true），
  # 还是分别降低/提高野生宝可梦的出现率（false）。
  FLUTES_CHANGE_WILD_ENCOUNTER_LEVELS  = (MECHANICS_GENERATION >= 6)
  # 若宝可梦已达到最高等级但可通过升级进化，是否仍能对其使用神奇糖果
  # （若能使用，则会触发该进化）。
  RARE_CANDY_USABLE_AT_MAX_LEVEL       = (MECHANICS_GENERATION >= 8)
  # 玩家是否可以一次选择对一只宝可梦使用多个道具。这适用于改变经验值的道具
  # （神奇糖果、经验糖果）以及改变基础点数的道具（营养饮料、羽毛、降低基础点数的树果）。
  USE_MULTIPLE_STAT_ITEMS_AT_ONCE      = (MECHANICS_GENERATION >= 8)
  # 若通过TM/HM/TR教授的招式替换了另一个招式，此设置决定
  # 机器教授的招式是否保留被替换招式的PP（true），还是
  # 机器教授的招式拥有满PP（false）。
  TAUGHT_MACHINES_KEEP_OLD_PP          = (MECHANICS_GENERATION == 5)
  # 一次性从友好商店购买任意种类精灵球每10个时，是否额外获得1个纪念球（true），
  # 还是购买10个以上普通精灵球时额外获得1个纪念球（false）。
  MORE_BONUS_PREMIER_BALLS             = (MECHANICS_GENERATION >= 8)
  # 道具在友好商店的默认出售价格为其购买价格除以这个数值。
  ITEM_SELL_PRICE_DIVISOR              = (MECHANICS_GENERATION >= 9) ? 4 : 2

  #-----------------------------------------------------------------------------
  # 宝可梦图鉴。
  #-----------------------------------------------------------------------------

  # 地区图鉴列表的名称，顺序与PBS文件“regional_dexes.txt”中定义的顺序一致。
  # 全国图鉴（必须）添加到该名称数组的末尾。
  # 每一项可以只是一个名称，也可以是包含名称和编号的数组。
  # 若存在编号，该编号为town_map.txt中定义的地图编号。
  # 若没有编号，将使用玩家当前所在地区的编号。
  # 该地区编号决定查看该图鉴列表时，在“分布”页面显示哪张城镇地图。
  def self.pokedex_names
    return [
      [_INTL("关都图鉴"), 0],
      [_INTL("城都图鉴"), 1],
      _INTL("全国图鉴")
    ]
  end
  # 一个编号数组，其中每个编号对应一个图鉴列表的编号（顺序与上述相同，但全国图鉴为-1）。
  # 此处包含的所有图鉴列表的编号都将从0开始，而不是从1开始（例如合众图鉴中的比克提尼）。
  DEXES_WITH_OFFSETS                        = []
  # 除在战斗中捕获新宝可梦后以外，新获得的宝可梦从蛋中孵化、进化以及通过交换获得时，
  # 是否也会显示其宝可梦图鉴条目。
  SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN = (MECHANICS_GENERATION >= 7)

  #-----------------------------------------------------------------------------
  # 电话联系人的再次对战。
  #-----------------------------------------------------------------------------

  # Phone.rematches_enabled的默认值，决定登记在电话中的训练家是否可以准备好再次对战。
  # 若为false，将Phone.rematches_enabled设为true即可在任意时刻启用再次对战。
  PHONE_REMATCHES_POSSIBLE_FROM_BEGINNING = false

  #-----------------------------------------------------------------------------
  # 战斗开始。
  #-----------------------------------------------------------------------------

  # 除虫喷雾是使用队伍中第一只宝可梦的等级，不论其HP状况（true），
  # 还是使用队伍中第一只未濒死的宝可梦的等级（false）。
  REPEL_COUNTS_FAINTED_POKEMON             = (MECHANICS_GENERATION >= 6)
  # 是否让更多特性影响野生宝可梦是否出现、出现哪只宝可梦等。
  MORE_ABILITIES_AFFECT_WILD_ENCOUNTERS    = (MECHANICS_GENERATION >= 8)
  # 若玩家此前已击败/捕获大量同种宝可梦，野生异色宝可梦是否更可能出现。
  HIGHER_SHINY_CHANCES_WITH_NUMBER_BATTLED = (MECHANICS_GENERATION == 8)
  # 主世界天气是否可以设定战斗中的默认场地效果。
  # 雷暴天气会设置电气场地，雾天会设置薄雾场地。
  OVERWORLD_WEATHER_SETS_BATTLE_TERRAIN    = (MECHANICS_GENERATION >= 8)

  #-----------------------------------------------------------------------------
  # 游戏开关。
  #-----------------------------------------------------------------------------

  # 玩家全灭时被设为ON的游戏开关。
  STARTING_OVER_SWITCH      = 1
  # 玩家在宝可梦中心首次见过宝可病毒后，会被设为ON的游戏开关
  # （之后无需再次告知）。
  SEEN_POKERUS_SWITCH       = 2
  # 当该游戏开关为ON时，所有生成的野生宝可梦都会变为异色。
  SHINY_WILD_POKEMON_SWITCH = 31
  # 当该游戏开关为ON时，所有生成的宝可梦都会被视为命中注定的相遇。
  FATEFUL_ENCOUNTER_SWITCH  = 32
  # 当该游戏开关为ON时，会禁用宝可梦盒子链接的效果，
  # 并使玩家无法通过队伍界面使用它访问宝可梦寄放系统。
  DISABLE_BOX_LINK_SWITCH   = 35

  #-----------------------------------------------------------------------------
  # 主世界动画ID。
  #-----------------------------------------------------------------------------

  # 当玩家或事件开始踏入草丛和深草丛格时，这些格是否播放动画（通过改变其图块ID）。
  # 这些动画会使用图块集中草丛/深草丛图块右侧的额外图块
  # （分别需要1个和3个额外图块）。
  ANIMATE_GRASS_TILES_WHEN_ENTERED = true
  # 玩家踩上草丛时播放的动画ID（草丛沙沙作响）。
  GRASS_ANIMATION_ID               = 1
  # 玩家跳过台阶后落在地面上时播放的动画ID（显示尘土冲击效果）。
  DUST_ANIMATION_ID                = 2
  # 玩家完成踏入静水水面的一步时播放的动画ID（显示水波纹效果）。
  WATER_RIPPLE_ANIMATION_ID        = 8
  # 训练家注意到玩家时播放的动画ID（感叹号气泡）。
  EXCLAMATION_ANIMATION_ID         = 3
  # 使用宝可追踪器使一片草丛沙沙作响时播放的动画ID。
  RUSTLE_NORMAL_ANIMATION_ID       = 1
  # 使用宝可追踪器使一片草丛剧烈晃动时播放的动画ID。（较稀有的种类）
  RUSTLE_VIGOROUS_ANIMATION_ID     = 5
  # 使用宝可追踪器使一片草丛晃动并闪光时播放的动画ID。（异色遭遇）
  RUSTLE_SHINY_ANIMATION_ID        = 6
  # 当玩家在地图上时，树果树成长一个阶段时播放的动画ID（仅适用于新的植物成长机制）。
  PLANT_SPARKLE_ANIMATION_ID       = 7

  #-----------------------------------------------------------------------------
  # 文件。
  #-----------------------------------------------------------------------------

  AUDIO_BGM_FILES = {
    :surfing            => "Surfing",
    :cycling            => "Bicycle",
    :wild_battle        => "Battle wild",
    :wild_battle_win    => "Battle victory",
    :trainer_battle     => "Battle trainer",
    :trainer_battle_win => "Battle victory",
    :roamer_battle      => "Battle roaming"
  }
  AUDIO_ME_FILES = {
    :capture_success  => "Battle capture success",
    :get_pokemon      => "Pkmn get",
    :get_item         => "Item get",
    :get_berry_item   => "Berry get",
    :get_machine_item => "Machine get",
    :get_key_item     => "Key item get"
  }
  AUDIO_BGS_FILES = {}
  AUDIO_SE_FILES = {
    :jump                             => "Player jump",
    :bump_into_wall                   => "Player bump",
    :start_cycling                    => "Bicycle",
    :step_poison_damage               => "Poison step",
    :water_berry_plant                => "Water berry plant",
    :cut_tree                         => "Cut",
    :fly_to_map                       => "Fly",
    :headbutt_tree                    => "Headbutt",
    :push_boulder                     => "Strength push",
    :smash_rock                       => "Rock Smash",
    :sweet_scent                      => "Sweet Scent",
    :take_screenshot                  => "Screenshot",
    :ui_cursor                        => "GUI sel cursor",
    :ui_confirm                       => "GUI sel decision",
    :ui_cancel                        => "GUI sel cancel",
    :ui_buzzer                        => "GUI sel buzzer",
    :ui_open                          => "GUI menu open",
    :ui_close                         => "GUI menu close",
    :use_item_in_party                => "Use item in party",
    :use_repel                        => "Repel",
    :use_itemfinder                   => "Itemfinder",
    :use_machine_item                 => "PC access",
    :gain_exp_from_item               => "Pkmn level up",
    :level_up                         => "Pkmn level up",
    :learn_move_suspense              => "Battle ball drop",
    :learn_move                       => "Pkmn move learnt",
    :battle_lineup_ball               => "Battle lineup ball",
    :battle_ability_bar_appear        => "Battle ability",
    :battle_super_effective_hit       => "Battle damage super",
    :battle_normal_effective_hit      => "Battle damage normal",
    :battle_not_very_effective_hit    => "Battle damage weak",
    :battle_poke_ball_throw           => "Battle throw",
    :battle_poke_ball_critical_throw  => "Battle critical catch throw",
    :battle_poke_ball_hits_target     => "Battle ball hit",
    :battle_poke_ball_opens           => "Battle recall",
    :battle_poke_ball_absorbs_pokemon => "Battle jump to ball",
    :battle_poke_ball_hits_ground     => "Battle ball drop",
    :battle_poke_ball_shake           => "Battle ball shake",
    :battle_catch_success             => "Battle catch click",
    :battle_poke_ball_deflected       => "Battle ball drop",
    :battle_gain_exp                  => "Pkmn exp gain",
    :battle_exp_filled                => "Pkmn exp full",
    :battle_faint                     => "Pkmn faint",
    :battle_flee                      => "Battle flee"
  }

  #-----------------------------------------------------------------------------
  # 语言。
  #-----------------------------------------------------------------------------

  # 游戏中可用语言的数组。每一项都是一个数组，包含游戏中显示的语言名称，
  # 以及该语言的文件名前缀片段。某种语言将使用Data文件夹中名为
  # messages_FRAGMENT_core.dat和messages_FRAGMENT_game.dat的语言数据文件（如果存在）。
  # 注意：部分消息或代码会根据所选语言而有所不同。这些内容取决于此处定义的
  #       语言显示名称。参见：
  #       - def self.more_possessive_messages?
  #       - def self.whitespace_separates_words?
  LANGUAGES = [
#    ["English", "english"],
#    ["Français", "francais"],
#    ["Deutsch", "deutsch"],
#    ["中文", "chinese"],
#    ["日本語", "japanese"],
#    ["한국어", "korean"]
  ]

  #-----------------------------------------------------------------------------
  # 屏幕尺寸与缩放。
  #-----------------------------------------------------------------------------

  # 默认屏幕宽度（缩放比例为1.0时）。还应同时编辑mkxp.json中的
  # 属性"defScreenW"以保持一致。
  SCREEN_WIDTH  = 512
  # 默认屏幕高度（缩放比例为1.0时）。还应同时编辑mkxp.json中的
  # 属性"defScreenH"以保持一致。
  SCREEN_HEIGHT = 384
  # 默认屏幕缩放比例。可选值为0.5、1.0、1.5和2.0。
  SCREEN_SCALE  = 1.0

  #-----------------------------------------------------------------------------
  # 调试辅助选项。
  #-----------------------------------------------------------------------------

  # 游戏是否在每次启动时（处于调试模式）询问你是否要完整编译。
  # 届时无需按住Ctrl/Shift即可编译任何内容。
  PROMPT_TO_COMPILE    = false
  # 游戏是否跳过开场标志画面和标题画面，直接进入“继续/新游戏”画面。
  # 仅在调试模式下生效。
  SKIP_TITLE_SCREEN    = true
  # 游戏是否跳过“继续/新游戏”画面，直接进入已保存的游戏（如果有），
  # 或开始新游戏（如果没有）。仅在调试模式下生效。
  SKIP_CONTINUE_SCREEN = false
end

#===============================================================================
# 请勿编辑以下内容！
#===============================================================================
module Essentials
  VERSION = "22"
  ERROR_TEXT = ""
  MKXPZ_VERSION = "2.4.2/3c7c47c"
end
