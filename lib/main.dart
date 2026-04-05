import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TrackpadHeatmapApp());
}

class TrackpadHeatmapApp extends StatelessWidget {
  const TrackpadHeatmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trackpad Pressure Heatmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TrackpadHeatmapScreen(),
    );
  }
}

class TouchPoint {
  final double x;
  final double y;
  final double pressure;
  final DateTime timestamp;

  TouchPoint({
    required this.x,
    required this.y,
    required this.pressure,
    required this.timestamp,
  });
}

class TrackpadHeatmapScreen extends StatefulWidget {
  const TrackpadHeatmapScreen({super.key});

  @override
  State<TrackpadHeatmapScreen> createState() => _TrackpadHeatmapScreenState();
}

class _TrackpadHeatmapScreenState extends State<TrackpadHeatmapScreen> {
  static const MethodChannel _methodChannel = MethodChannel('trackpad_pressure');
  static const EventChannel _eventChannel = EventChannel('trackpad_pressure_stream');

  // 触摸板尺寸 120mm x 80mm，像素尺寸 450x300 (3:2 比例)
  double _trackpadWidth = 450;
  double _trackpadHeight = 300;
  double _physicalWidth = 120;
  double _physicalHeight = 80;
  bool _supportsPressure = false;
  bool _isTracking = false;
  
  final List<TouchPoint> _touchPoints = [];
  final Map<int, TouchPoint> _activeTouches = {};
  double _maxPressure = 0.0;
  
  // 实时状态显示
  String _lastEventType = '-';
  double _currentPressure = 0.0;
  int _activeTouchCount = 0;

  @override
  void initState() {
    super.initState();
    _initTrackpad();
  }

  Future<void> _initTrackpad() async {
    try {
      final info = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>('getTrackpadInfo');
      if (info != null) {
        setState(() {
          _trackpadWidth = info['width']?.toDouble() ?? 450;
          _trackpadHeight = info['height']?.toDouble() ?? 300;
          _physicalWidth = info['physicalWidth']?.toDouble() ?? 120;
          _physicalHeight = info['physicalHeight']?.toDouble() ?? 80;
          _supportsPressure = info['supportsPressure'] ?? false;
        });
        await _startTracking();
      }
    } catch (e) {
      debugPrint('Error initializing trackpad: $e');
    }
  }

  Future<void> _startTracking() async {
    try {
      await _methodChannel.invokeMethod('startTracking');
      setState(() => _isTracking = true);
      
      _eventChannel.receiveBroadcastStream().listen(
        (event) => _handlePressureEvent(event as Map<dynamic, dynamic>),
        onError: (error) => debugPrint('Stream error: $error'),
      );
    } catch (e) {
      debugPrint('Error starting tracking: $e');
    }
  }

  Future<void> _stopTracking() async {
    try {
      await _methodChannel.invokeMethod('stopTracking');
      setState(() => _isTracking = false);
    } catch (e) {
      debugPrint('Error stopping tracking: $e');
    }
  }

  void _handlePressureEvent(Map<dynamic, dynamic> event) {
    final pressure = (event['pressure'] as num?)?.toDouble() ?? 0.0;
    final touchCount = (event['touchCount'] as num?)?.toInt() ?? 0;
    
    // 调试输出
    if (pressure > 0 || touchCount > 0) {
      debugPrint('[Flutter] Pressure: ${(pressure * 100).toStringAsFixed(2)}%, Touches: $touchCount');
    }
    
    // 更新实时状态
    _currentPressure = pressure;
    _activeTouchCount = touchCount;
    
    // 从触摸数据获取位置
    final touches = event['touches'] as List<dynamic>?;
    
    if (touches != null) {
      setState(() {
        // 更新活跃触摸点
        final updatedIds = <int>{};
        
        for (final touch in touches) {
          final id = touch['id'] as int? ?? 0;
          // 接收归一化坐标 (0-1)
          final nx = (touch['nx'] as num?)?.toDouble() ?? 0.5;
          final ny = (touch['ny'] as num?)?.toDouble() ?? 0.5;
          final touchPressure = (touch['pressure'] as num?)?.toDouble() ?? pressure;
          
          updatedIds.add(id);
          
          // 归一化坐标转换为像素坐标
          // nx: 0.0(左) ~ 1.0(右)
          // ny: 0.0(底) ~ 1.0(顶)
          final x = nx * _trackpadWidth;
          final y = ny * _trackpadHeight;
          
          final point = TouchPoint(
            x: x,
            y: y,
            pressure: touchPressure,
            timestamp: DateTime.now(),
          );
          
          _activeTouches[id] = point;
          
          // 只在有压力时添加到轨迹
          if (touchPressure > 0.01) {
            _touchPoints.add(point);
          }
          
          if (touchPressure > _maxPressure) {
            _maxPressure = touchPressure;
          }
        }
        
        // 移除不在更新列表中的触摸点
        _activeTouches.removeWhere((id, _) => !updatedIds.contains(id));
        
        // 清理旧数据（保持最近2秒）
        final cutoff = DateTime.now().subtract(const Duration(seconds: 2));
        _touchPoints.removeWhere((p) => p.timestamp.isBefore(cutoff));
      });
    }
    
    // 如果没有触摸数据，清空活跃触摸
    if (touchCount == 0) {
      setState(() {
        _activeTouches.clear();
      });
    }
  }

  Color _getHeatmapColor(double pressure) {
    // 热力图颜色映射：蓝色 -> 绿色 -> 黄色 -> 红色
    if (pressure < 0.25) {
      // 蓝色到青色
      return Color.lerp(
        Colors.blue.withOpacity(0.3),
        Colors.cyan.withOpacity(0.5),
        pressure * 4,
      )!;
    } else if (pressure < 0.5) {
      // 青色到绿色
      return Color.lerp(
        Colors.cyan.withOpacity(0.5),
        Colors.green.withOpacity(0.6),
        (pressure - 0.25) * 4,
      )!;
    } else if (pressure < 0.75) {
      // 绿色到黄色
      return Color.lerp(
        Colors.green.withOpacity(0.6),
        Colors.yellow.withOpacity(0.8),
        (pressure - 0.5) * 4,
      )!;
    } else {
      // 黄色到红色
      return Color.lerp(
        Colors.yellow.withOpacity(0.8),
        Colors.red.withOpacity(1.0),
        (pressure - 0.75) * 4,
      )!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 信息面板 - 更紧凑
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_physicalWidth.toStringAsFixed(0)}x${_physicalHeight.toStringAsFixed(0)}mm',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_trackpadWidth.toStringAsFixed(0)}x${_trackpadHeight.toStringAsFixed(0)}px',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatusItem('Pressure', '${(_currentPressure * 100).toStringAsFixed(1)}%'),
                        const SizedBox(width: 16),
                        _buildStatusItem('Touches', '$_activeTouchCount'),
                        const SizedBox(width: 16),
                        _buildStatusItem('Max', '${(_maxPressure * 100).toStringAsFixed(1)}%'),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _isTracking ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _isTracking ? '● LIVE' : '○ STOP',
                            style: TextStyle(
                              color: _isTracking ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 清除按钮
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _touchPoints.clear();
                              _activeTouches.clear();
                              _maxPressure = 0.0;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.clear,
                                  size: 12,
                                  color: Colors.grey[700],
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'Clear',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildPressureBar(),
                  ],
                ),
              ),
              
              // 触摸板热力图画布 - 固定尺寸匹配实体触摸板
              Container(
                margin: const EdgeInsets.all(12),
                width: _trackpadWidth,
                height: _trackpadHeight,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CustomPaint(
                    size: Size(_trackpadWidth, _trackpadHeight),
                    painter: HeatmapPainter(
                      touchPoints: _touchPoints,
                      activeTouches: _activeTouches,
                      getColor: _getHeatmapColor,
                    ),
                  ),
                ),
              ),
              
              // 图例
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildLegendItem('Light', Colors.blue.withOpacity(0.5)),
                    _buildLegendItem('Medium', Colors.green.withOpacity(0.6)),
                    _buildLegendItem('Heavy', Colors.yellow.withOpacity(0.8)),
                    _buildLegendItem('Max', Colors.red),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 构建压力值条形图 - 根据当前压力值动态显示颜色
  Widget _buildPressureBar() {
    final pressure = _currentPressure.clamp(0.0, 1.0);
    
    // 根据当前压力值动态生成渐变色
    // 只有当压力达到对应阈值时才显示更深颜色
    List<Color> colors;
    List<double> stops;
    
    if (pressure < 0.01) {
      // 无压力时显示透明
      colors = [Colors.transparent];
      stops = [0.0];
    } else if (pressure <= 0.33) {
      // 低压：蓝色到青色
      colors = [
        Colors.blue,
        Colors.cyan.withOpacity(0.8),
      ];
      stops = [0.0, 1.0];
    } else if (pressure <= 0.66) {
      // 中压：蓝色 -> 绿色
      colors = [
        Colors.blue,
        Colors.green,
      ];
      stops = [0.0, 1.0];
    } else if (pressure <= 0.85) {
      // 高压：蓝色 -> 绿色 -> 黄色
      colors = [
        Colors.blue,
        Colors.green,
        Colors.yellow,
      ];
      stops = [0.0, 0.5, 1.0];
    } else {
      // 最大压力：显示完整颜色范围，包括红色
      colors = [
        Colors.blue,
        Colors.green,
        Colors.yellow,
        Colors.red,
      ];
      stops = [0.0, 0.33, 0.66, 1.0];
    }
    
    return Container(
      width: 200,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[400]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: pressure,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                stops: stops,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }
}

class HeatmapPainter extends CustomPainter {
  final List<TouchPoint> touchPoints;
  final Map<int, TouchPoint> activeTouches;
  final Color Function(double) getColor;

  HeatmapPainter({
    required this.touchPoints,
    required this.activeTouches,
    required this.getColor,
  });
  
  @override
  bool shouldRepaint(covariant HeatmapPainter oldDelegate) {
    // 总是重绘以确保实时更新
    return true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制历史轨迹（渐隐效果）
    final now = DateTime.now();
    for (final point in touchPoints) {
      final age = now.difference(point.timestamp).inMilliseconds;
      final opacity = 1.0 - (age / 2000).clamp(0.0, 0.9);
      
      // point.x 和 point.y 已经是像素坐标
      final pos = Offset(point.x, point.y);
      final paint = Paint()
        ..color = getColor(point.pressure).withOpacity(opacity * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      
      canvas.drawCircle(
        pos,
        20 + point.pressure * 15,
        paint,
      );
    }

    // 绘制当前活跃触摸点
    for (final entry in activeTouches.entries) {
      final point = entry.value;
      // point.x 和 point.y 已经是像素坐标
      final pos = Offset(point.x, point.y);
      
      // 外发光
      final glowPaint = Paint()
        ..color = getColor(point.pressure).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
      
      canvas.drawCircle(
        pos,
        30 + point.pressure * 20,
        glowPaint,
      );
      
      // 核心点
      final corePaint = Paint()
        ..color = getColor(point.pressure)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
      canvas.drawCircle(
        pos,
        15 + point.pressure * 10,
        corePaint,
      );
      
      // 中心白点
      final centerPaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      
      canvas.drawCircle(
        pos,
        4,
        centerPaint,
      );
    }
  }
}
