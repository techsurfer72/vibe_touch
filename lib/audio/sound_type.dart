/// ASMR 声音类型
/// 预留扩展接口，后期可添加更多声音
enum SoundType {
  /// 雨声
  rain('rain', '雨声', '🌧️'),
  
  /// 风声 (预留)
  wind('wind', '风声', '💨'),
  
  /// 海浪 (预留)
  waves('waves', '海浪', '🌊'),
  
  /// 火焰 (预留)
  fire('fire', '火焰', '🔥'),
  
  /// 白噪音 (预留)
  whitenoise('whitenoise', '白噪音', '📻');

  final String id;
  final String displayName;
  final String emoji;

  const SoundType(this.id, this.displayName, this.emoji);

  /// 获取该类型所有可用的强度级别
  int get intensityLevels {
    switch (this) {
      case SoundType.rain:
        return 3; // 小雨、中雨、大雨
      default:
        return 1;
    }
  }

  /// 是否已实现
  bool get isImplemented => switch (this) {
    SoundType.rain => true,
    _ => false,
  };

  /// 获取强度描述
  String getIntensityLabel(int level) {
    switch (this) {
      case SoundType.rain:
        return switch (level) {
          0 => '小雨',
          1 => '中雨',
          2 => '大雨',
          _ => '未知',
        };
      default:
        return '默认';
    }
  }
}
