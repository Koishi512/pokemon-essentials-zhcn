#===============================================================================
#
#===============================================================================
module Settings
  # 战斗中、概要界面和招式回忆界面显示的招式威力/属性/分类等，
  # 是否显示为其计算后的数值（true），还是显示PBS文件moves.txt中的数值（false）。
  # 例如，若此项为true，制裁光砾显示的属性将取决于学会它的宝可梦
  # 所携带的石板。
  SHOW_MODIFIED_MOVE_PROPERTIES = false

  #-----------------------------------------------------------------------------
  # 暂停菜单。
  #-----------------------------------------------------------------------------

  # 若玩家背包中拥有城镇地图道具且没有Pokégear，
  # 暂停菜单中是否会显示“城镇地图”选项。
  SHOW_TOWN_MAP_IN_PAUSE_MENU = true

  #-----------------------------------------------------------------------------
  # 宝可梦图鉴。
  #-----------------------------------------------------------------------------

  # 只要某个物种已被见过，该物种的所有形态是否都会立即可供在图鉴中查看（true），
  # 还是每个形态都需要被单独见过，才会出现在图鉴中（false）。
  POKEDEX_SHOWS_ALL_FORMS       = false
  # 宝可梦图鉴条目的形态页面是否会列出可用形态的异色（已见过）版本。
  SHOW_SHINY_SPRITES_IN_POKEDEX = true

  #-----------------------------------------------------------------------------
  # 宝可梦概要。
  #-----------------------------------------------------------------------------

  # 玩家在查看宝可梦的概要界面时，是否允许为其改名。
  ALLOW_RENAMING_POKEMON_IN_SUMMARY_SCREEN = (MECHANICS_GENERATION >= 9)
  # 玩家在查看宝可梦的概要界面时，是否允许随意让其忘记和回忆招式。
  ALLOW_CHANGING_MOVES_IN_SUMMARY_SCREEN   = (MECHANICS_GENERATION >= 9)

  #-----------------------------------------------------------------------------
  # 城镇地图。
  #-----------------------------------------------------------------------------

  # 一组数组，每个数组包含一张在适当时显示在地区地图上的图像的详细信息。
  # 每个数组的值如下：
  #   * 地区编号。
  #   * 游戏开关；当其为ON时显示该图像（仅非墙面地图）。
  #   * 图像在地图上的X坐标，以格为单位。
  #   * 图像在地图上的Y坐标，以格为单位。
  #   * 图像名称，位于Graphics/UI/Town Map文件夹中。
  #   * 该图像在墙面地图上始终显示（true）还是从不显示（false）。
  REGION_MAP_EXTRAS = [
    [0, 51, 16, 15, "hidden_Berth", false],
    [0, 52, 20, 14, "hidden_Faraday", false]
  ]
  # 玩家查看城镇地图时是否可以使用飞翔。只有玩家通常可以使用飞翔时，此功能才可用。
  CAN_FLY_FROM_TOWN_MAP               = true
  # 在城镇地图中按“使用”是否会将其放大到200%，并在右侧显示一个文本框，
  # 显示所选地点的描述。放大时仍可移动光标。
  ENABLE_TOWN_MAP_ZOOM_IN_FOR_DETAILS = true
  # 城镇地图中的地点是否可以添加标记。
  ENABLE_TOWN_MAP_MARKING             = true

  #-----------------------------------------------------------------------------
  # 道具存储。
  #-----------------------------------------------------------------------------

  # 是否阻止玩家将重要道具、招式学习器或秘传学习器存入道具存储。
  DISABLE_STORING_IMPORTANT_ITEMS = true

  #-----------------------------------------------------------------------------
  # 地点告示牌。
  #-----------------------------------------------------------------------------

  # 地图ID对，当从一对地图中的一个移动到另一个时（反之亦然），不显示地点告示。
  # 适用于分布在多张地图上的单个长路线/城镇。
  #   例如 [4,5,16,17,42,43] 表示地图对 4,5、16,17 和 42,43。
  # 在名称完全相同的地图之间移动时本来就不会显示地点告示，
  # 因此无需在此列出那些地图。
  NO_LOCATION_SIGNS = []
  # 若地图元数据未定义地点告示图像，则使用的地点告示图像文件名。
  # 将其设为nil以使用默认的菜单窗口皮肤。
  DEFAULT_LOCATION_SIGN_GRAPHIC = "Pt default"
  # 将地点告示图像分配给文本样式（编号）。这些样式在LocationWindow类中用于
  # 根据所用的图像适当地显示文本。样式:none保留给“无图像”样式。
  # 文件名也可以改为[文件名, 文本基础颜色, 文本阴影颜色]的数组。
  LOCATION_SIGN_GRAPHIC_STYLES = {
    :dp       => [["DP", Color.new(72, 80, 72), Color.new(144, 160, 160)]],
    :hgss     => [["HGSS cave",    Color.new(232, 232, 232), Color.new(120, 144, 160)],
                  ["HGSS city",    Color.new(56, 64, 72),    Color.new(152, 152, 144)],
                  ["HGSS default", Color.new(48, 64, 72),    Color.new(144, 144, 96)],
                  ["HGSS forest",  Color.new(232, 232, 232), Color.new(120, 176, 144)],
                  ["HGSS lake",    Color.new(40, 48, 56),    Color.new(104, 144, 192)],
                  ["HGSS park",    Color.new(40, 48, 56),    Color.new(120, 136, 152)],
                  ["HGSS route",   Color.new(48, 64, 72),    Color.new(136, 136, 104)],
                  ["HGSS sea",     Color.new(216, 240, 248), Color.new(24, 96, 144)],
                  ["HGSS town",    Color.new(48, 56, 64),    Color.new(144, 120, 80)]],
    :platinum => ["Pt cave", "Pt city", "Pt default", "Pt forest", "Pt lake",
                  "Pt park", "Pt route", "Pt sea", "Pt town"]
  }

  #-----------------------------------------------------------------------------
  # 消息。
  #-----------------------------------------------------------------------------

  # 与训练家通电话时的消息是否根据该训练家的性别显示为蓝色或红色。
  # 注意，这不适用于通话内容位于公共事件中的联系人；如有需要，
  # 必须在他们的公共事件中手动设置颜色。
  COLOR_PHONE_CALL_MESSAGES_BY_CONTACT_GENDER = true
  # 可用的对话窗口皮肤。这些是"Graphics/Windowskins/"中的图像文件。
  SPEECH_WINDOWSKINS = [
    "speech hgss 1",
    "speech hgss 2",
    "speech hgss 3",
    "speech hgss 4",
    "speech hgss 5",
    "speech hgss 6",
    "speech hgss 7",
    "speech hgss 8",
    "speech hgss 9",
    "speech hgss 10",
    "speech hgss 11",
    "speech hgss 12",
    "speech hgss 13",
    "speech hgss 14",
    "speech hgss 15",
    "speech hgss 16",
    "speech hgss 17",
    "speech hgss 18",
    "speech hgss 19",
    "speech hgss 20",
    "speech pl 18"
  ]
  # 可用的菜单窗口皮肤。这些是"Graphics/Windowskins/"中的图像文件。
  MENU_WINDOWSKINS = [
    "choice 1",
    "choice 2",
    "choice 3",
    "choice 4",
    "choice 5",
    "choice 6",
    "choice 7",
    "choice 8",
    "choice 9",
    "choice 10",
    "choice 11",
    "choice 12",
    "choice 13",
    "choice 14",
    "choice 15",
    "choice 16",
    "choice 17",
    "choice 18",
    "choice 19",
    "choice 20",
    "choice 21",
    "choice 22",
    "choice 23",
    "choice 24",
    "choice 25",
    "choice 26",
    "choice 27",
    "choice 28"
  ]
end
