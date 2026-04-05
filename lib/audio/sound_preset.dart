/// 声音预设参数
/// 定义不同触摸状态下的声音特性
class SoundPreset {
  /// 预设名称
  final String name;
  
  /// 基础音量
  final double baseVolume;
  
  /// 音量随压力变化系数
  final double pressureVolumeFactor;
  
  /// 最小播放速度
  final double minSpeed;
  
  /// 最大播放速度
  final double maxSpeed;
  
  /// 低音强度
  final double bassLevel;
  
  /// 混响强度
  final double reverbLevel;

  const SoundPreset({
    required this.name,
    required this.baseVolume,
    this.pressureVolumeFactor = 0.7,
    this.minSpeed = 0.8,
    this.maxSpeed = 1.2,
    this.bassLevel = 0.3,
    this.reverbLevel = 0.3,
  });

  /// 轻柔预设 - 适合轻触
  static const gentle = SoundPreset(
    name: 'gentle',
    baseVolume: 0.4,
    pressureVolumeFactor: 0.5,
    minSpeed: 0.7,
    maxSpeed: 1.0,
    bassLevel: 0.1,
    reverbLevel: 0.5,
  );

  /// 自然预设 - 默认
  static const natural = SoundPreset(
    name: 'natural',
    baseVolume: 0.6,
    pressureVolumeFactor: 0.7,
    minSpeed: 0.9,
    maxSpeed: 1.1,
    bassLevel: 0.3,
    reverbLevel: 0.3,
  );

  /// 强烈预设 - 适合重压
  static const intense = SoundPreset(
    name: 'intense',
    baseVolume: 0.8,
    pressureVolumeFactor: 0.9,
    minSpeed: 1.0,
    maxSpeed: 1.3,
    bassLevel: 0.6,
    reverbLevel: 0.2,
  );

  /// 根据压力自动选择预设
  static SoundPreset forPressure(double pressure) {
    if (pressure < 0.33) return gentle;
    if (pressure < 0.66) return natural;
    return intense;
  }
}

/// 雨声特定预设
class RainPresets {
  /// 小雨 - 轻柔细密
  static const light = SoundPreset(
    name: 'rain_light',
    baseVolume: 0.35,
    pressureVolumeFactor: 0.6,
    minSpeed: 0.85,
    maxSpeed: 1.0,
    bassLevel: 0.15,
    reverbLevel: 0.4,
  );

  /// 中雨 - 自然舒适
  static const medium = SoundPreset(
    name: 'rain_medium',
    baseVolume: 0.55,
    pressureVolumeFactor: 0.75,
    minSpeed: 0.9,
    maxSpeed: 1.1,
    bassLevel: 0.35,
    reverbLevel: 0.3,
  );

  /// 大雨 - 强烈沉浸
  static const heavy = SoundPreset(
    name: 'rain_heavy',
    baseVolume: 0.75,
    pressureVolumeFactor: 0.85,
    minSpeed: 1.0,
    maxSpeed: 1.2,
    bassLevel: 0.55,
    reverbLevel: 0.25,
  );

  /// 根据压力获取雨声预设
  static SoundPreset forPressure(double pressure) {
    if (pressure < 0.3) return light;
    if (pressure < 0.7) return medium;
    return heavy;
  }
}
