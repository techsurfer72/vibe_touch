import 'package:flutter/material.dart';

import '../../../models/touch_data.dart';

/// 触摸可视化组件
/// 显示触摸位置、压力热力图和音频空间指示
class TouchVisualizer extends StatelessWidget {
  final double width;
  final double height;
  final Map<int, TouchData> activeTouches;
  final TouchData? primaryTouch;
  final double currentPressure;
  
  /// 是否显示空间音频指示
  final bool showSpatialIndicator;
  
  /// 当前立体声平衡 (-1.0 到 1.0)
  final double stereoBalance;

  const TouchVisualizer({
    super.key,
    required this.width,
    required this.height,
    required this.activeTouches,
    this.primaryTouch,
    this.currentPressure = 0.0,
    this.showSpatialIndicator = true,
    this.stereoBalance = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: _getPressureColor(currentPressure).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          size: Size(width, height),
          painter: _TouchPainter(
            activeTouches: activeTouches,
            primaryTouch: primaryTouch,
            pressure: currentPressure,
            showSpatialIndicator: showSpatialIndicator,
            stereoBalance: stereoBalance,
          ),
        ),
      ),
    );
  }

  Color _getPressureColor(double pressure) {
    if (pressure < 0.25) return Colors.blue;
    if (pressure < 0.5) return Colors.green;
    if (pressure < 0.75) return Colors.yellow;
    return Colors.red;
  }
}

class _TouchPainter extends CustomPainter {
  final Map<int, TouchData> activeTouches;
  final TouchData? primaryTouch;
  final double pressure;
  final bool showSpatialIndicator;
  final double stereoBalance;

  _TouchPainter({
    required this.activeTouches,
    this.primaryTouch,
    required this.pressure,
    required this.showSpatialIndicator,
    required this.stereoBalance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制背景网格
    _drawGrid(canvas, size);
    
    // 绘制空间音频指示 (L/R)
    if (showSpatialIndicator) {
      _drawSpatialIndicator(canvas, size);
    }
    
    // 绘制触摸点
    for (final entry in activeTouches.entries) {
      final touch = entry.value;
      final isPrimary = primaryTouch?.id == touch.id;
      
      _drawTouchPoint(canvas, size, touch, isPrimary: isPrimary);
    }
    
    // 绘制压力光环 (主触摸点)
    if (primaryTouch != null) {
      _drawPressureGlow(canvas, size, primaryTouch!);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    // 垂直线
    for (int i = 1; i < 10; i++) {
      final x = size.width * i / 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // 水平线
    for (int i = 1; i < 6; i++) {
      final y = size.height * i / 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // 中心十字
    final centerPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1;
    
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      centerPaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      centerPaint,
    );
  }

  void _drawSpatialIndicator(Canvas canvas, Size size) {
    // 左声道指示
    final leftPaint = Paint()
      ..color = stereoBalance < 0 
          ? Colors.blue.withOpacity((-stereoBalance * 0.5 + 0.2).clamp(0.0, 1.0))
          : Colors.white.withOpacity(0.2);
    
    // 右声道指示
    final rightPaint = Paint()
      ..color = stereoBalance > 0 
          ? Colors.blue.withOpacity((stereoBalance * 0.5 + 0.2).clamp(0.0, 1.0))
          : Colors.white.withOpacity(0.2);

    // 绘制 L/R 标识背景
    final leftRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(15, size.height / 2 - 25, 30, 50),
      const Radius.circular(8),
    );
    final rightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width - 45, size.height / 2 - 25, 30, 50),
      const Radius.circular(8),
    );

    canvas.drawRRect(leftRect, leftPaint..style = PaintingStyle.fill);
    canvas.drawRRect(rightRect, rightPaint..style = PaintingStyle.fill);

    // 绘制文字
    final textStyle = TextStyle(
      color: Colors.white.withOpacity(0.6),
      fontSize: 14,
      fontWeight: FontWeight.bold,
    );

    final leftText = TextPainter(
      text: TextSpan(text: 'L', style: textStyle),
      textDirection: TextDirection.ltr,
    );
    leftText.layout();
    leftText.paint(canvas, Offset(22, size.height / 2 - 8));

    final rightText = TextPainter(
      text: TextSpan(text: 'R', style: textStyle),
      textDirection: TextDirection.ltr,
    );
    rightText.layout();
    rightText.paint(canvas, Offset(size.width - 38, size.height / 2 - 8));
  }

  void _drawTouchPoint(Canvas canvas, Size size, TouchData touch, {bool isPrimary = false}) {
    final pos = Offset(
      touch.normalizedX * size.width,
      touch.normalizedY * size.height, // native 层已翻转
    );

    final color = _getTouchColor(touch.pressure);
    final baseRadius = isPrimary ? 25.0 : 18.0;
    final radius = baseRadius + touch.pressure * 15;

    // 外发光
    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
    
    canvas.drawCircle(pos, radius * 1.5, glowPaint);

    // 主圆圈
    final circlePaint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    
    canvas.drawCircle(pos, radius, circlePaint);

    // 中心白点
    if (isPrimary) {
      final centerPaint = Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      
      canvas.drawCircle(pos, 6, centerPaint);

      // 压力指示环
      final ringPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      canvas.drawCircle(pos, radius + 5, ringPaint);
    }
  }

  void _drawPressureGlow(Canvas canvas, Size size, TouchData touch) {
    final center = Offset(
      touch.normalizedX * size.width,
      touch.normalizedY * size.height,
    );

    // 根据压力创建脉冲效果
    final pulseRadius = 60 + touch.pressure * 40;
    final pulseOpacity = (0.3 - touch.pressure * 0.2).clamp(0.0, 1.0);
    
    final pulsePaint = Paint()
      ..color = _getTouchColor(touch.pressure).withOpacity(pulseOpacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    
    canvas.drawCircle(center, pulseRadius, pulsePaint);
  }

  Color _getTouchColor(double pressure) {
    // 热力图颜色
    if (pressure < 0.25) {
      return Color.lerp(Colors.cyan, Colors.blue, pressure * 4)!;
    } else if (pressure < 0.5) {
      return Color.lerp(Colors.blue, Colors.green, (pressure - 0.25) * 4)!;
    } else if (pressure < 0.75) {
      return Color.lerp(Colors.green, Colors.orange, (pressure - 0.5) * 4)!;
    } else {
      return Color.lerp(Colors.orange, Colors.red, (pressure - 0.75) * 4)!;
    }
  }

  @override
  bool shouldRepaint(covariant _TouchPainter oldDelegate) => true;
}
