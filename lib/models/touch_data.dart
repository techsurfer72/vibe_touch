/// 触摸点数据模型
/// 包含触摸位置、压力值等信息
class TouchData {
  /// 触摸点唯一标识
  final int id;
  
  /// 归一化 X 坐标 (0.0 - 1.0, 左到右)
  final double normalizedX;
  
  /// 归一化 Y 坐标 (0.0 - 1.0, 底到顶)
  final double normalizedY;
  
  /// 像素坐标 X
  final double x;
  
  /// 像素坐标 Y
  final double y;
  
  /// 压力值 (0.0 - 1.0)
  final double pressure;
  
  /// 触摸阶段 (0=开始, 1=移动, 2=结束)
  final int phase;
  
  /// 时间戳
  final DateTime timestamp;

  const TouchData({
    required this.id,
    required this.normalizedX,
    required this.normalizedY,
    required this.x,
    required this.y,
    required this.pressure,
    required this.phase,
    required this.timestamp,
  });

  /// 从 native 数据创建 TouchData
  factory TouchData.fromNative({
    required int id,
    required double nx,
    required double ny,
    required double x,
    required double y,
    required double pressure,
    int phase = 1,
  }) {
    return TouchData(
      id: id,
      normalizedX: nx.clamp(0.0, 1.0),
      normalizedY: ny.clamp(0.0, 1.0),
      x: x,
      y: y,
      pressure: pressure.clamp(0.0, 1.0),
      phase: phase,
      timestamp: DateTime.now(),
    );
  }

  /// 获取空间音频的左右平衡 (-1.0 左, 0.0 中, 1.0 右)
  double get stereoBalance => (normalizedX * 2 - 1).clamp(-1.0, 1.0);
  
  /// 获取空间音频的前后位置 (0.0 前, 1.0 后)
  double get depthPosition => normalizedY.clamp(0.0, 1.0);
  
  /// 是否有有效压力
  bool get hasPressure => pressure > 0.01;
  
  /// 压力强度级别 (0-3)
  int get pressureLevel {
    if (pressure < 0.25) return 0;
    if (pressure < 0.5) return 1;
    if (pressure < 0.75) return 2;
    return 3;
  }

  TouchData copyWith({
    int? id,
    double? normalizedX,
    double? normalizedY,
    double? x,
    double? y,
    double? pressure,
    int? phase,
    DateTime? timestamp,
  }) {
    return TouchData(
      id: id ?? this.id,
      normalizedX: normalizedX ?? this.normalizedX,
      normalizedY: normalizedY ?? this.normalizedY,
      x: x ?? this.x,
      y: y ?? this.y,
      pressure: pressure ?? this.pressure,
      phase: phase ?? this.phase,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'TouchData(id: $id, pos: (${normalizedX.toStringAsFixed(2)}, ${normalizedY.toStringAsFixed(2)}), '
        'pressure: ${(pressure * 100).toStringAsFixed(1)}%)';
  }
}

/// 多触摸数据
class MultiTouchData {
  /// 所有活跃触摸点
  final Map<int, TouchData> touches;
  
  /// 主触摸点 (通常是最早触摸的手指)
  final TouchData? primaryTouch;
  
  /// 平均压力值
  final double averagePressure;
  
  /// 触摸点数量
  int get count => touches.length;
  
  /// 是否有触摸
  bool get hasTouch => touches.isNotEmpty;

  const MultiTouchData({
    required this.touches,
    this.primaryTouch,
    this.averagePressure = 0.0,
  });

  factory MultiTouchData.empty() {
    return const MultiTouchData(touches: {});
  }

  /// 计算触摸中心点
  TouchData? get centerTouch {
    if (touches.isEmpty) return null;
    
    double sumX = 0, sumY = 0, sumPressure = 0;
    for (final touch in touches.values) {
      sumX += touch.normalizedX;
      sumY += touch.normalizedY;
      sumPressure += touch.pressure;
    }
    
    return TouchData(
      id: -1,
      normalizedX: sumX / touches.length,
      normalizedY: sumY / touches.length,
      x: 0,
      y: 0,
      pressure: sumPressure / touches.length,
      phase: 1,
      timestamp: DateTime.now(),
    );
  }

  @override
  String toString() => 'MultiTouchData(count: $count, avgPressure: ${(averagePressure * 100).toStringAsFixed(1)}%)';
}
