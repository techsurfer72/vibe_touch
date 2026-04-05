import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/touch_data.dart';

/// 触摸板信息服务
class TrackpadInfo {
  final double width;
  final double height;
  final double physicalWidth;
  final double physicalHeight;
  final bool supportsPressure;

  const TrackpadInfo({
    required this.width,
    required this.height,
    required this.physicalWidth,
    required this.physicalHeight,
    required this.supportsPressure,
  });

  factory TrackpadInfo.fromMap(Map<dynamic, dynamic> map) {
    return TrackpadInfo(
      width: map['width']?.toDouble() ?? 450,
      height: map['height']?.toDouble() ?? 300,
      physicalWidth: map['physicalWidth']?.toDouble() ?? 120,
      physicalHeight: map['physicalHeight']?.toDouble() ?? 80,
      supportsPressure: map['supportsPressure'] ?? false,
    );
  }

  /// 默认触摸板尺寸 (120mm x 80mm)
  static const TrackpadInfo defaultInfo = TrackpadInfo(
    width: 450,
    height: 300,
    physicalWidth: 120,
    physicalHeight: 80,
    supportsPressure: true,
  );
}

/// 触摸数据服务
/// 封装与 native 层的通信，提供触摸数据流
class TouchService extends ChangeNotifier {
  static const MethodChannel _methodChannel = MethodChannel('trackpad_pressure');
  static const EventChannel _eventChannel = EventChannel('trackpad_pressure_stream');

  // 触摸板信息
  TrackpadInfo _trackpadInfo = TrackpadInfo.defaultInfo;
  
  // 当前触摸状态
  final Map<int, TouchData> _activeTouches = {};
  
  // 多点触摸数据
  MultiTouchData _multiTouchData = MultiTouchData.empty();
  
  // 是否正在追踪
  bool _isTracking = false;
  
  // 订阅
  StreamSubscription? _eventSubscription;

  // Getters
  TrackpadInfo get trackpadInfo => _trackpadInfo;
  Map<int, TouchData> get activeTouches => Map.unmodifiable(_activeTouches);
  MultiTouchData get multiTouchData => _multiTouchData;
  bool get isTracking => _isTracking;
  bool get hasTouch => _activeTouches.isNotEmpty;
  
  /// 主触摸点 (第一个触摸点)
  TouchData? get primaryTouch => _activeTouches.isNotEmpty 
      ? _activeTouches.values.first 
      : null;

  /// 初始化触摸服务
  Future<void> initialize() async {
    await _fetchTrackpadInfo();
    await startTracking();
  }

  /// 获取触摸板信息
  Future<void> _fetchTrackpadInfo() async {
    try {
      final info = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>('getTrackpadInfo');
      if (info != null) {
        _trackpadInfo = TrackpadInfo.fromMap(info);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[TouchService] Error fetching trackpad info: $e');
    }
  }

  /// 开始追踪触摸事件
  Future<void> startTracking() async {
    if (_isTracking) return;
    
    try {
      await _methodChannel.invokeMethod('startTracking');
      _isTracking = true;
      
      _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
        _handlePressureEvent,
        onError: (error) => debugPrint('[TouchService] Stream error: $error'),
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('[TouchService] Error starting tracking: $e');
    }
  }

  /// 停止追踪触摸事件
  Future<void> stopTracking() async {
    if (!_isTracking) return;
    
    try {
      await _methodChannel.invokeMethod('stopTracking');
      _isTracking = false;
      
      await _eventSubscription?.cancel();
      _eventSubscription = null;
      
      _activeTouches.clear();
      _multiTouchData = MultiTouchData.empty();
      
      notifyListeners();
    } catch (e) {
      debugPrint('[TouchService] Error stopping tracking: $e');
    }
  }

  /// 处理压力事件
  void _handlePressureEvent(dynamic event) {
    final data = event as Map<dynamic, dynamic>;
    
    final pressure = (data['pressure'] as num?)?.toDouble() ?? 0.0;
    final touchCount = (data['touchCount'] as num?)?.toInt() ?? 0;
    final touches = data['touches'] as List<dynamic>?;
    
    if (touches != null && touches.isNotEmpty) {
      final updatedIds = <int>{};
      
      for (final touch in touches) {
        final id = touch['id'] as int? ?? 0;
        final nx = (touch['nx'] as num?)?.toDouble() ?? 0.5;
        final ny = (touch['ny'] as num?)?.toDouble() ?? 0.5;
        final touchPressure = (touch['pressure'] as num?)?.toDouble() ?? pressure;
        
        updatedIds.add(id);
        
        // 转换归一化坐标为像素坐标
        final x = nx * _trackpadInfo.width;
        final y = ny * _trackpadInfo.height;
        
        _activeTouches[id] = TouchData.fromNative(
          id: id,
          nx: nx,
          ny: ny,
          x: x,
          y: y,
          pressure: touchPressure,
        );
      }
      
      // 移除不在更新列表中的触摸点
      _activeTouches.removeWhere((id, _) => !updatedIds.contains(id));
    } else if (touchCount == 0) {
      // 无触摸时清空
      _activeTouches.clear();
    }
    
    // 更新多点触摸数据
    _multiTouchData = MultiTouchData(
      touches: Map.from(_activeTouches),
      primaryTouch: _activeTouches.isNotEmpty ? _activeTouches.values.first : null,
      averagePressure: _calculateAveragePressure(),
    );
    
    notifyListeners();
  }

  /// 计算平均压力
  double _calculateAveragePressure() {
    if (_activeTouches.isEmpty) return 0.0;
    
    double sum = 0;
    for (final touch in _activeTouches.values) {
      sum += touch.pressure;
    }
    return sum / _activeTouches.length;
  }

  /// 获取指定 ID 的触摸数据
  TouchData? getTouch(int id) => _activeTouches[id];

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
