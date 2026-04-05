import '../audio/sound_type.dart';

/// 音频效果参数
class AudioEffects {
  /// 音量 (0.0 - 1.0)
  final double volume;
  
  /// 左右平衡 (-1.0 左, 0.0 中, 1.0 右)
  final double balance;
  
  /// 空间深度 (0.0 近, 1.0 远)
  final double depth;
  
  /// 播放速度 (0.5 - 2.0)
  final double playbackSpeed;
  
  /// 低音增强 (0.0 - 1.0)
  final double bassBoost;
  
  /// 高音增强 (0.0 - 1.0)
  final double trebleBoost;
  
  /// 混响强度 (0.0 - 1.0)
  final double reverb;

  const AudioEffects({
    this.volume = 0.7,
    this.balance = 0.0,
    this.depth = 0.5,
    this.playbackSpeed = 1.0,
    this.bassBoost = 0.0,
    this.trebleBoost = 0.0,
    this.reverb = 0.3,
  });

  /// 从触摸数据创建音频效果
  factory AudioEffects.fromTouch({
    required double normalizedX,
    required double normalizedY,
    required double pressure,
    double baseVolume = 0.7,
  }) {
    // 位置控制立体声平衡
    final balance = (normalizedX * 2 - 1).clamp(-1.0, 1.0);
    
    // Y 位置控制深度 (底部=近, 顶部=远)
    final depth = normalizedY.clamp(0.0, 1.0);
    
    // 压力控制音量
    final volume = (baseVolume * (0.3 + pressure * 0.7)).clamp(0.0, 1.0);
    
    // 压力控制播放速度 (轻压慢, 重压快)
    final playbackSpeed = (0.8 + pressure * 0.4).clamp(0.5, 2.0);
    
    // 压力控制低音
    final bassBoost = pressure.clamp(0.0, 1.0);
    
    return AudioEffects(
      volume: volume,
      balance: balance,
      depth: depth,
      playbackSpeed: playbackSpeed,
      bassBoost: bassBoost,
      trebleBoost: (1.0 - pressure) * 0.5,
      reverb: 0.2 + depth * 0.5,
    );
  }

  AudioEffects copyWith({
    double? volume,
    double? balance,
    double? depth,
    double? playbackSpeed,
    double? bassBoost,
    double? trebleBoost,
    double? reverb,
  }) {
    return AudioEffects(
      volume: volume ?? this.volume,
      balance: balance ?? this.balance,
      depth: depth ?? this.depth,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      bassBoost: bassBoost ?? this.bassBoost,
      trebleBoost: trebleBoost ?? this.trebleBoost,
      reverb: reverb ?? this.reverb,
    );
  }

  @override
  String toString() {
    return 'AudioEffects(vol: ${(volume * 100).toStringAsFixed(0)}%, '
        'bal: ${balance.toStringAsFixed(2)}, depth: ${depth.toStringAsFixed(2)})';
  }
}

/// 声音配置
class SoundConfig {
  /// 声音类型
  final SoundType type;
  
  /// 是否启用
  final bool isEnabled;
  
  /// 基础音量
  final double baseVolume;
  
  /// 是否响应触摸位置
  final bool enableSpatialAudio;
  
  /// 是否响应压力
  final bool enablePressureResponse;
  
  /// 自动淡入淡出时间 (毫秒)
  final int fadeDurationMs;
  
  /// 音频效果参数
  final AudioEffects effects;

  const SoundConfig({
    required this.type,
    this.isEnabled = true,
    this.baseVolume = 0.7,
    this.enableSpatialAudio = true,
    this.enablePressureResponse = true,
    this.fadeDurationMs = 500,
    this.effects = const AudioEffects(),
  });

  /// 获取该声音类型的音频资源路径
  List<String> get audioAssets {
    switch (type) {
      case SoundType.rain:
        return [
          'assets/audio/rain_light.m4a',
          'assets/audio/rain_medium.m4a',
          'assets/audio/rain_heavy.m4a',
        ];
      // 预留其他声音类型
      case SoundType.wind:
        return []; // TODO: 添加风声资源
      case SoundType.waves:
        return []; // TODO: 添加海浪资源
      case SoundType.fire:
        return []; // TODO: 添加火焰资源
      case SoundType.whitenoise:
        return []; // TODO: 添加白噪音资源
    }
  }

  SoundConfig copyWith({
    SoundType? type,
    bool? isEnabled,
    double? baseVolume,
    bool? enableSpatialAudio,
    bool? enablePressureResponse,
    int? fadeDurationMs,
    AudioEffects? effects,
  }) {
    return SoundConfig(
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      baseVolume: baseVolume ?? this.baseVolume,
      enableSpatialAudio: enableSpatialAudio ?? this.enableSpatialAudio,
      enablePressureResponse: enablePressureResponse ?? this.enablePressureResponse,
      fadeDurationMs: fadeDurationMs ?? this.fadeDurationMs,
      effects: effects ?? this.effects,
    );
  }

  @override
  String toString() => 'SoundConfig(type: $type, enabled: $isEnabled, vol: $baseVolume)';
}

/// 场景预设
class ScenePreset {
  final String name;
  final String description;
  final List<SoundConfig> sounds;
  final String? iconAsset;

  const ScenePreset({
    required this.name,
    required this.description,
    required this.sounds,
    this.iconAsset,
  });

  /// 雨夜场景
  static ScenePreset get rainyNight => ScenePreset(
    name: '雨夜',
    description: '宁静的雨夜，适合冥想和睡眠',
    sounds: [
      SoundConfig(
        type: SoundType.rain,
        baseVolume: 0.6,
        enableSpatialAudio: true,
        enablePressureResponse: true,
      ),
    ],
  );

  /// 获取所有预设
  static List<ScenePreset> get all => [
    rainyNight,
    // TODO: 添加更多场景
  ];
}
