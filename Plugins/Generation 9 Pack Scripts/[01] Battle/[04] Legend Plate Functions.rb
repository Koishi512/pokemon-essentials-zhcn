################################################################################
# 
# Battle 类的新增内容。
# 
################################################################################


class Battle
  #-----------------------------------------------------------------------------
  # 属性计算
  #-----------------------------------------------------------------------------
  # 用于阿尔宙斯携带传说石板使出招式“制裁光砾”时。
  # 针对招式目标计算最适合变化的属性。
  # 若有多种强度相同的属性，则随机选择一种。 
  # 如果check_type已是最适合使用的属性之一，则不会改变属性。
  # 如果目标没有属性（例如纯火属性宝可梦使用了燃尽），
  # 且目标没有会影响所选属性的特性、道具或效果，
  # 则将选择一般属性。
  #-----------------------------------------------------------------------------
  # 计算属性时会考虑以下因素：
  #   -属性相性。
  #   -目标的第三属性（如有）。（森林咒术、万圣夜）
  #   -基于属性的免疫（如有）。（会考虑标靶/识破/奇迹之眼）
  #   -与属性相关的特性免疫。（飘浮、储水等）
  #   -与属性相关的特性威力修正。（耐热、厚脂肪等）
  #   -与属性相关的道具免疫。（气球、黑色铁球等）
  #   -与属性相关的使用者效果威力修正。（充电）
  #   -与属性相关的目标效果免疫。（电磁飘浮、击落等）
  #   -与属性相关的场地威力修正。（玩泥巴、玩水）
  #   -与属性相关的天气和场地威力修正。
  #-----------------------------------------------------------------------------
  #   *注：不考虑对手的减伤树果。
  #-----------------------------------------------------------------------------
  def pbGetBestTypeJudgment(user, target, move = nil, check_type = nil)
    return :NORMAL if !target
    all_types = []
    effective_types = Hash.new { |key, value| key[value] = [] }
    target_types = target.pbTypes(true)
    move = Move.from_pokemon_move(self, Pokemon::Move.new(:JUDGMENT)) if !move
    GameData::Type.each do |type_data|
      next if type_data.pseudo_type
      type = type_data.id
      all_types.push(type)
      next if pbTargetHasTypeImmunity?(user, target, move, type, target_types)
      multipliers = {
        :power_multiplier  => 1.0,
        :attack_multiplier       => 1.0,
        :defense_multiplier      => 1.0,
        :final_damage_multiplier => 1.0
      }
      pbCalcTypeMultsJudgment(user, target, move, type, target_types, multipliers)
      baseMult = [multipliers[:power_multiplier].round,        1].max
      atkMult  = [multipliers[:attack_multiplier].round,       1].max
      defMult  = [multipliers[:defense_multiplier].round,      1].max
      dmgMult  = [multipliers[:final_damage_multiplier].round, 1].max
      strength = ((baseMult * atkMult / defMult) * dmgMult).floor
      effective_types[strength] << type
    end
    best_types = (effective_types.empty?) ? all_types : effective_types.sort.last[1]
    bestType = pbCalcOptimalType(user, target, move, best_types, target_types, check_type)
    return bestType
  end
  
  #-----------------------------------------------------------------------------
  # 检查目标是否因属性、特性或效果而对给定属性免疫。
  #-----------------------------------------------------------------------------
  def pbTargetHasTypeImmunity?(user, target, move, type, target_types)
    return true if type == :FIRE  && target.effectiveWeather == :HeavyRain
    return true if type == :WATER && target.effectiveWeather == :HarshSun
    return true if move.pbCalcTypeMod(type, user, target) == Effectiveness::INEFFECTIVE
    if target.abilityActive? && !@moldBreaker
      return true if Battle::AbilityEffects.triggerMoveImmunity(
        target.ability, user, target, move, type, self, false)
    end
    return false
  end
  
  #-----------------------------------------------------------------------------
  # 计算对目标使用给定属性时的相性。
  #-----------------------------------------------------------------------------
  def pbCalcTypeMultsJudgment(user, target, move, type, target_types, multipliers)
    if (pbCheckGlobalAbility(:DARKAURA)  && type == :DARK) ||
       (pbCheckGlobalAbility(:FAIRYAURA) && type == :FAIRY)
      if pbCheckGlobalAbility(:AURABREAK)
        multipliers[:power_multiplier] *= 2 / 3.0
      else
        multipliers[:power_multiplier] *= 4 / 3.0
      end
    end
    if target.abilityActive? && !@moldBreaker
      Battle::AbilityEffects.triggerDamageCalcFromTarget(
        target.ability, user, target, move, multipliers, move.power, type
      )
      Battle::AbilityEffects.triggerDamageCalcFromTargetNonIgnorable(
        target.ability, user, target, move, multipliers, move.power, type
      )
    end
    type_calc = move.pbCalcTypeMod(type, user, target)
    if type_calc > Effectiveness::INEFFECTIVE
      multipliers[:final_damage_multiplier] *= type_calc
    end
    case type
    when :FIRE
      multipliers[:power_multiplier] /= 3 if @field.effects[PBEffects::WaterSportField] > 0
    when :ELECTRIC
      multipliers[:power_multiplier] *= 2 if user.effects[PBEffects::Charge] > 0
      multipliers[:power_multiplier] /= 3 if @field.effects[PBEffects::MudSportField] > 0
    end
    if user.affectedByTerrain?
      case @field.terrain
      when :Electric then multipliers[:power_multiplier] *= 1.3 if type == :ELECTRIC
      when :Grassy   then multipliers[:power_multiplier] *= 1.3 if type == :GRASS
      when :Psychic  then multipliers[:power_multiplier] *= 1.3 if type == :PSYCHIC
      when :Misty    then multipliers[:power_multiplier] /= 2   if type == :DRAGON
      end
    end
    case user.effectiveWeather
    when :Sun, :HarshSun
      multipliers[:final_damage_multiplier] *= 1.5 if type == :FIRE
      multipliers[:final_damage_multiplier] /= 2   if type == :WATER
    when :Rain, :HeavyRain
      multipliers[:final_damage_multiplier] *= 1.5 if type == :WATER
      multipliers[:final_damage_multiplier] /= 2   if type == :FIRE
    end
  end
  
  #-----------------------------------------------------------------------------
  # 从最有效的属性列表中确定最佳选择。
  #-----------------------------------------------------------------------------
  # -若只有一种属性最有效，则返回该属性。
  # -若有多种有效属性，则返回在对抗目标第一属性时
  #  防御效果最佳的属性。
  # -若仍然存在多种有效属性，则从剩余属性中返回
  #  对抗目标第二属性时防御效果最佳的属性。
  # -若仍然存在多种有效属性，则优先选择上次使用的属性
  #  （如果该属性在剩余属性之中）。
  # -否则，随机选择一个有效属性。
  #-----------------------------------------------------------------------------
  def pbCalcOptimalType(user, target, move, effective_types, target_types, check_type)
    return effective_types[0] if effective_types.length == 1
    target_types.each do |target_type|
      effectiveness = Hash.new { |key, value| key[value] = [] }
      effective_types.each do |type|
        strength = move.pbCalcTypeModSingle(target_type, type, user, target)
        effectiveness[strength] << type
      end
      effective_types = effectiveness.sort.first[1].clone
      break if effective_types.length == 1
    end
    return check_type if effective_types.include?(check_type)
    return effective_types.sample
  end
end


################################################################################
# 
# Battle::Battler 类的新增内容。
# 
################################################################################


class Battle::Battler
  attr_accessor :legendPlateType # 存储在携带传说石板时制裁光砾显示的默认属性。

  alias legendplate_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    legendplate_pbInitEffects(batonPass)
    @legendPlateType = nil
  end

  #-----------------------------------------------------------------------------
  # 属性设置器。
  #-----------------------------------------------------------------------------
  # 将理想属性保存到使用者的@legendPlateType属性中。
  # 该属性会在整场战斗中持续重置，以便根据战斗的每个阶段
  # 保持更新为当前最优的属性。
  #-----------------------------------------------------------------------------
  # *注：只有玩家的宝可梦会持续计算该属性，
  # 以便更新战斗窗口中显示的属性图标。对手无需此计算，
  # 因此在实际使出招式之前只会返回:NORMAL。
  #-----------------------------------------------------------------------------
  def pbGetJudgmentType(check_type = nil)
    if pbOwnedByPlayer? && (hasLegendPlateJudgment? || hasHiddenPowerUnown?)
      target = nil
      @battle.pbGetOpposingIndicesInOrder(@index).each do |i|
        battler = @battle.battlers[i]
        next if !battler || battler.fainted? || battler.effects[PBEffects::Commanding] >= 0
        target = battler
        break
      end
      return @battle.pbGetBestTypeJudgment(self, target, nil, check_type) || :NORMAL
    end
    return :NORMAL
  end
  
  #-----------------------------------------------------------------------------
  # 用于简化检查宝可梦是否满足使用传说石板的条件。
  #-----------------------------------------------------------------------------
  def hasLegendPlateJudgment?
    return isSpecies?(:ARCEUS) && 
           hasActiveAbility?(:MULTITYPE) && 
           hasActiveItem?(:LEGENDPLATE) &&
           pbHasMove?(:JUDGMENT)
  end

  def hasHiddenPowerUnown?
    return isSpecies?(:UNOWN) && 
           pbHasMove?(:HIDDENPOWER)
  end
end


################################################################################
# 
# 形态变化动画。
# 
################################################################################


#-------------------------------------------------------------------------------
# 在使用传说石板时，调用阿尔宙斯的变身动画。
#-------------------------------------------------------------------------------
class Battle::Visuals
  def pbArceusTransform(index, type = :NORMAL)
    @animations.push(Animation::ArceusTransform.new(@sprites, @viewport, index, type))
    while inPartyAnimation?
      pbUpdate
    end
  end
end

#-------------------------------------------------------------------------------
# 阿尔宙斯石板变身动画
#-------------------------------------------------------------------------------
class Battle::Visuals::Animation::ArceusTransform < Battle::Visuals::Animation
  PLATE_BURST_VARIANCES = {
    :NORMAL   => [Tone.new(0, 0, 0),          Tone.new(0, 0, -192),       Tone.new(0, 0, -96),        Tone.new(0, -128, -248)], 
    :FIGHTING => [Tone.new(-12, -116, -192),  Tone.new(-12, -116, -192),  Tone.new(-10, -50, -96),    Tone.new(-30, -128, -248)],
    :FLYING   => [Tone.new(0, 0, 0),          Tone.new(-30, -22, 0),      Tone.new(-10, -10, 0),      Tone.new(-70, -70, 0)],
    :POISON   => [Tone.new(-60, -200, 0),     Tone.new(-30, -100, 0),     Tone.new(-20, -30, 0),      Tone.new(-60, -200, 0)],
    :GROUND   => [Tone.new(-10, -13, -36),    Tone.new(-10, -30, -70),    Tone.new(-10, -13, -36),    Tone.new(-15, -55, -120)],
    :ROCK     => [Tone.new(-25, -55, -120),   Tone.new(-20, -30, -70),    Tone.new(-20, -13, -36),    Tone.new(-25, -55, -120)],
    :BUG      => [Tone.new(-45, -26, -58),    Tone.new(-30, -8, -65),     Tone.new(-16, -8, -29),     Tone.new(-45, -26, -58)],
    :GHOST    => [Tone.new(-60, -200, 0),     Tone.new(-30, -100, 0),     Tone.new(-20, -30, 0),      Tone.new(-60, -200, 0)],
    :STEEL    => [Tone.new(0, 0, 0),          Tone.new(-40, -40, -40),    Tone.new(-10, -10, -10),    Tone.new(-128, -128, -128)], 
    :QMARKS   => [Tone.new(-60, -200, 0),     Tone.new(-30, -8, -65),     Tone.new(-16, -8, -29),     Tone.new(-45, -26, -58)],
    :FIRE     => [Tone.new(0, -128, -248),    Tone.new(0, -29, -80),      Tone.new(0, -30, -96),      Tone.new(0, -128, -248)],
    :WATER    => [Tone.new(-192, -96, 0),     Tone.new(-128, -64, 0),     Tone.new(-96, -48, 0),      Tone.new(-192, -96, 0)],
    :GRASS    => [Tone.new(-160, 0, -160),    Tone.new(-128, 0, -128),    Tone.new(-80, 0, -80),      Tone.new(-160, 0, -160)],
    :ELECTRIC => [Tone.new(0, 0, -192),       Tone.new(0, 0, -192),       Tone.new(0, -64, -144),     Tone.new(0, -128, -248)],
    :PSYCHIC  => [Tone.new(-6, -35, 0),       Tone.new(-6, -35, 0),       Tone.new(0, -20, 0),        Tone.new(-14, -100, 0)],
    :ICE      => [Tone.new(0, 0, 0),          Tone.new(-184, -40, 0),     Tone.new(-184, -40, 0),     Tone.new(-192, -128, -32)],
    :DRAGON   => [Tone.new(-26, -29, -24),    Tone.new(-30, -22, 0),      Tone.new(-26, -29, -24),    Tone.new(-50, -70, -40)],
    :DARK     => [Tone.new(-248, -248, -248), Tone.new(-248, -248, -248), Tone.new(-248, -248, -248), Tone.new(-248, -248, -248)],
    :FAIRY    => [Tone.new(0, -55, -32),      Tone.new(0, -25, 0),        Tone.new(0, -10, 0),        Tone.new(0, -55, -32)],
  }

  def initialize(sprites, viewport, index, type)
    @index = index
    @type  = type
    super(sprites, viewport)
  end

  def createProcesses
    batSprite = @sprites["pokemon_#{@index}"]
    ballPos = Battle::Visuals.pbBattlerPosition(@index, batSprite.sideSize)
    delay = 0
    battlerX = batSprite.x
    battlerY = batSprite.y-100
    effectZ = batSprite.z + 10
    num_particles = 15
    num_rays = 10
    glare_fade_duration = 8   # 生命周期/持续时间以1/20秒为单位
    particle_lifetime = 15
    particle_fade_duration = 8
    ray_lifetime = 13
    ray_fade_duration = 5
    ray_min_radius = 24   # 光线从距离中心多远的位置开始
    variances = PLATE_BURST_VARIANCES[@type] || PLATE_BURST_VARIANCES[:NORMAL]
    # 设置石板
    plate = addNewSprite(battlerX, battlerY+40, "Graphics/Battle animations/Arceus_Plate", PictureOrigin::CENTER)
    plate.setZ(0, effectZ)
    plate.setZoom(0, 100)
    plate.setTone(0, variances[3])
    plate.setVisible(0, false)
    plate.setOpacity(0, 0)
    plate.setVisible(delay, true)
    plate.moveOpacity(delay, 10, 255)
    plate.moveXY(delay, 10, battlerX, battlerY)
    delay = delay + 10
    plate.moveTone(delay, glare_fade_duration / 2, variances[1])
    plate.moveOpacity(delay + glare_fade_duration + 3, glare_fade_duration, 0)
    plate.setVisible(delay + 19, false) 
    # 设置战斗者
    battler = addSprite(batSprite, nil)
    battler.setXY(0, battlerX, batSprite.y)
    # battler.setXY(0, battlerX - 8, batSprite.y + 18)
    battler.setZoom(0, 100)
    col = variances[3]
    col.red += 255
    col.green += 255
    col.blue += 255
    battler.setTone(delay + 6, col)
    battler.moveTone(delay + glare_fade_duration + 3, glare_fade_duration, Tone.new(0,0,0,0))
    # 设置眩光粒子
    glare1 = addNewSprite(battlerX, battlerY, "Graphics/Battle animations/glow 1", PictureOrigin::CENTER)
    glare2 = addNewSprite(battlerX, battlerY, "Graphics/Battle animations/glow 1", PictureOrigin::CENTER)
    [glare1, glare2].each_with_index do |particle, num|
      particle.setZ(0, effectZ + num)
      particle.setZoom(0, 0)
      particle.setTone(0, variances[2 - (2 * num)])
      particle.setVisible(0, false)
    end
    [glare1, glare2].each_with_index do |particle, num|
      particle.moveTone(delay + glare_fade_duration + 3, glare_fade_duration / 2, variances[1 - num])
    end
    # 播放眩光粒子动画
    [glare1, glare2].each { |p| p.setVisible(delay, true) }
    glare1.moveZoom(delay, glare_fade_duration, 250)
    glare1.moveOpacity(delay + glare_fade_duration + 3, glare_fade_duration, 0)
    glare2.moveZoom(delay, glare_fade_duration, 150)
    glare2.moveOpacity(delay + glare_fade_duration + 3, glare_fade_duration - 2, 0)
    [glare1, glare2].each { |p| p.setVisible(delay + 19, false) }
    # 光线
    num_rays.times do |i|
      # 设置光线
      angle = rand(360)
      radian = (angle + 90) * Math::PI / 180
      start_zoom = rand(50...100)
      ray = addNewSprite(battlerX + ray_min_radius * Math.cos(radian),
                         battlerY - ray_min_radius * Math.sin(radian),
                         "Graphics/Battle animations/ray [bottom]", PictureOrigin::BOTTOM)
      ray.setZ(0, 100)
      ray.setZoomXY(0, 200, start_zoom)
      ray.setTone(0, variances[0])
      ray.setOpacity(0, 0)
      ray.setVisible(0, false)
      ray.setAngle(0, angle)
      # 播放光线动画
      start = delay + i / 2
      ray.setVisible(start, true)
      ray.moveZoomXY(start, ray_lifetime, 200, start_zoom * 6)
      ray.moveOpacity(start, 2, 255)   # 快速淡入
      ray.moveOpacity(start + ray_lifetime - ray_fade_duration, ray_fade_duration, 0)   # 淡出
      ray.moveTone(start + ray_lifetime - ray_fade_duration, ray_fade_duration, variances[1])
      ray.setVisible(start + ray_lifetime, false)
    end
    # 粒子
    num_particles.times do |i|
      # 设置粒子
      particle1 = addNewSprite(battlerX, battlerY, "Graphics/Battle animations/glow 1 [bottom]", PictureOrigin::CENTER)
      particle2 = addNewSprite(battlerX, battlerY, "Graphics/Battle animations/glow 1 [bottom]", PictureOrigin::CENTER)
      [particle1, particle2].each_with_index do |particle, num|
        particle.setZ(0, 110 + num)
        particle.setZoom(0, (80 - (num * 20)))
        particle.setTone(0, variances[2 - (2 * num)])
        particle.setVisible(0, false)
      end
      # 播放粒子动画
      start = delay + i / 4
      max_radius = rand(256...384)
      angle = rand(360)
      radian = angle * Math::PI / 180
      [particle1, particle2].each_with_index do |particle, num|
        particle.setVisible(start, true)
        particle.moveDelta(start, particle_lifetime, max_radius * Math.cos(radian), max_radius * Math.sin(radian))
        particle.moveZoom(start, particle_lifetime, 10)
        particle.moveTone(start + particle_lifetime - particle_fade_duration,
                           particle_fade_duration / 2, variances[3 - (3 * num)])
        particle.moveOpacity(start + particle_lifetime - particle_fade_duration,
                             particle_fade_duration,
                             0)   # 在末尾淡出
        particle.setVisible(start + particle_lifetime, false)
      end
    end
  end
end