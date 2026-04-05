import '../../models/touch_data.dart';

/// 压力效果处理
/// 
/// 将触摸压力转换为音频效果参数
/// 预留接口用于实现更复杂的压力响应算法

class PressureEffectConfig {
  /// 压力灵敏度 (0.0 - 2.0)
  final double sensitivity;
  
  /// 最小影响阈值
  final double minThreshold;
  
  /// 最大影响上限
  final double maxCap;
  
  /// 响应曲线类型
  final PressureCurve curve;

  const PressureEffectConfig({
    this.sensitivity = 1.0,
    this.minThreshold = 0.05,
    this.maxCap = 1.0,
    this.curve = PressureCurve.linear,
  });

  /// 应用压力效果
  double apply(double rawPressure) {
    // 应用阈值
    if (rawPressure < minThreshold) return 0.0;
    
    // 归一化
    var pressure = (rawPressure - minThreshold) / (1.0 - minThreshold);
    
    // 应用响应曲线
    pressure = _applyCurve(pressure);
    
    // 应用灵敏度
    pressure = pressure * sensitivity;
    
    // 应用上限
    return pressure.clamp(0.0, maxCap);
  }

  double _applyCurve(double value) {
    switch (curve) {
      case PressureCurve.linear:
        return value;
      case PressureCurve.exponential:
        return value * value;
      case PressureCurve.logarithmic:
        return value > 0 ? (value * 10).log() / (10).log() : 0;
      case PressureCurve.sCurve:
        return value * value * (3 - 2 * value);
    }
  }

  /// 从触摸数据计算音量
  double calculateVolume(TouchData touch, double baseVolume) {
    final pressureFactor = apply(touch.pressure);
    return (baseVolume * (0.3 + pressureFactor * 0.7)).clamp(0.0, 1.0);
  }

  /// 从触摸数据计算播放速度
  double calculateSpeed(TouchData touch, double minSpeed, double maxSpeed) {
    final pressureFactor = apply(touch.pressure);
    return minSpeed + pressureFactor * (maxSpeed - minSpeed);
  }

  /// 从触摸数据计算音调变化
  double calculatePitch(TouchData touch) {
    final pressureFactor = apply(touch.pressure);
    // 轻触时音调略高，重压时音调略低
    return 1.0 - pressureFactor * 0.1;
  }

  PressureEffectConfig copyWith({
    double? sensitivity,
    double? minThreshold,
    double? maxCap,
    PressureCurve? curve,
  }) {
    return PressureEffectConfig(
      sensitivity: sensitivity ?? this.sensitivity,
      minThreshold: minThreshold ?? this.minThreshold,
      maxCap: maxCap ?? this.maxCap,
      curve: curve ?? this.curve,
    );
  }
}

/// 压力响应曲线类型
enum PressureCurve {
  linear,      // 线性
  exponential, // 指数 (轻压敏感)
  logarithmic, // 对数 (重压敏感)
  sCurve,      // S 曲线 (中间敏感)
}

/// 压力级别定义
enum PressureLevel {
  none,       // 无压力
  light,      // 轻触 (0.0 - 0.3)
  medium,     // 中等 (0.3 - 0.6)
  heavy,      // 重压 (0.6 - 0.9)
  maximum;    // 最大 (0.9 - 1.0)

  static PressureLevel fromValue(double pressure) {
    if (pressure < 0.05) return PressureLevel.none;
    if (pressure < 0.3) return PressureLevel.light;
    if (pressure < 0.6) return PressureLevel.medium;
    if (pressure < 0.9) return PressureLevel.heavy;
    return PressureLevel.maximum;
  }

  String get displayName => switch (this) {
    PressureLevel.none => '无',
    PressureLevel.light => '轻触',
    PressureLevel.medium => '中等',
    PressureLevel.heavy => '重压',
    PressureLevel.maximum => '最大',
  };
}

/// 扩展方法
extension on double {
  double log() => this <= 0 ? 0 : _log(this);
}

double _log(double x) {
  // 简单的对数近似
  var result = 0.0;
  var value = x;
  while (value > 1) {
    value /= 2.71828;
    result += 1;
  }
  return result;
}
