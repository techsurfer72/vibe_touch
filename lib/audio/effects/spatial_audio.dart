/// 空间音频效果
/// 
/// 预留接口用于实现更复杂的空间音频处理
/// 目前使用基础的立体声平衡来模拟空间效果
/// 
/// 未来可扩展：
/// - HRTF (头部相关传输函数) 处理
/// - 3D 音频定位
/// - 多声道环绕声

class SpatialAudioConfig {
  /// 水平角度 (-180 到 180 度)
  final double azimuth;
  
  /// 垂直角度 (-90 到 90 度)
  final double elevation;
  
  /// 距离 (0.0 近, 1.0 远)
  final double distance;
  
  /// 混响强度
  final double reverbAmount;

  const SpatialAudioConfig({
    this.azimuth = 0.0,
    this.elevation = 0.0,
    this.distance = 0.5,
    this.reverbAmount = 0.3,
  });

  /// 从触摸位置创建空间音频配置
  factory SpatialAudioConfig.fromTouchPosition({
    required double normalizedX,
    required double normalizedY,
    double baseReverb = 0.3,
  }) {
    // X 位置映射到水平角度
    final azimuth = (normalizedX * 2 - 1) * 60; // -60 到 60 度
    
    // Y 位置映射到垂直角度和距离
    final elevation = (normalizedY - 0.5) * 30; // -15 到 15 度
    final distance = 1.0 - normalizedY; // 底部近，顶部远
    
    // 距离影响混响
    final reverb = baseReverb + distance * 0.3;
    
    return SpatialAudioConfig(
      azimuth: azimuth,
      elevation: elevation,
      distance: distance,
      reverbAmount: reverb.clamp(0.0, 1.0),
    );
  }

  /// 获取立体声增益
  /// 返回 [左声道增益, 右声道增益]
  List<double> getStereoGains() {
    // 简单的声像定律 (sine law)
    final angleRad = (azimuth.clamp(-90.0, 90.0)) * 3.14159 / 180;
    final leftGain = (3.14159 / 2 - angleRad).cos() * (1.0 - distance * 0.3);
    final rightGain = (3.14159 / 2 + angleRad).cos() * (1.0 - distance * 0.3);
    
    return [leftGain.clamp(0.0, 1.0), rightGain.clamp(0.0, 1.0)];
  }

  SpatialAudioConfig copyWith({
    double? azimuth,
    double? elevation,
    double? distance,
    double? reverbAmount,
  }) {
    return SpatialAudioConfig(
      azimuth: azimuth ?? this.azimuth,
      elevation: elevation ?? this.elevation,
      distance: distance ?? this.distance,
      reverbAmount: reverbAmount ?? this.reverbAmount,
    );
  }
}
