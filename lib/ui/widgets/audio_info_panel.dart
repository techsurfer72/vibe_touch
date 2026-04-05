import 'package:flutter/material.dart';

import '../../../audio/sound_type.dart';
import '../../../models/sound_config.dart';
import '../../../models/touch_data.dart';

/// 音频信息面板
/// 显示当前音频效果参数和触摸状态
class AudioInfoPanel extends StatelessWidget {
  final bool isPlaying;
  final bool hasTouch;
  final TouchData? primaryTouch;
  final double currentPressure;
  final int activeTouchCount;
  final bool enableTouchResponse;
  final Map<SoundType, SoundConfig> soundConfigs;
  final SoundType? currentSoundType;

  const AudioInfoPanel({
    super.key,
    required this.isPlaying,
    required this.hasTouch,
    this.primaryTouch,
    required this.currentPressure,
    required this.activeTouchCount,
    required this.enableTouchResponse,
    required this.soundConfigs,
    this.currentSoundType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900]?.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Row(
            children: [
              Icon(
                isPlaying ? Icons.graphic_eq : Icons.music_off,
                color: isPlaying ? Colors.green[300] : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '音频状态',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // 触摸响应状态
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: enableTouchResponse 
                      ? Colors.green.withOpacity(0.2) 
                      : Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  enableTouchResponse ? '触摸响应: 开启' : '触摸响应: 关闭',
                  style: TextStyle(
                    color: enableTouchResponse 
                        ? Colors.green[300] 
                        : Colors.red[300],
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // 触摸状态
          _buildSectionTitle('触摸状态'),
          const SizedBox(height: 8),
          _buildInfoGrid([
            _InfoItem(
              label: '触摸点',
              value: '$activeTouchCount',
              icon: Icons.touch_app,
              color: hasTouch ? Colors.blue : Colors.grey,
            ),
            _InfoItem(
              label: '压力值',
              value: hasTouch 
                  ? '${(currentPressure * 100).toStringAsFixed(1)}%' 
                  : '-',
              icon: Icons.speed,
              color: _getPressureColor(currentPressure),
            ),
            _InfoItem(
              label: '位置 X',
              value: hasTouch 
                  ? '${(primaryTouch?.normalizedX ?? 0).toStringAsFixed(2)}' 
                  : '-',
              icon: Icons.swap_horiz,
            ),
            _InfoItem(
              label: '位置 Y',
              value: hasTouch 
                  ? '${(primaryTouch?.normalizedY ?? 0).toStringAsFixed(2)}' 
                  : '-',
              icon: Icons.swap_vert,
            ),
          ]),
          
          const SizedBox(height: 16),
          
          // 音频效果
          _buildSectionTitle('音频效果'),
          const SizedBox(height: 8),
          if (hasTouch && enableTouchResponse && isPlaying)
            _buildAudioEffects()
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  isPlaying 
                      ? (enableTouchResponse 
                          ? '触摸触摸板以控制音频' 
                          : '触摸响应已禁用')
                      : '音频未播放',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white.withOpacity(0.6),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildInfoGrid(List<_InfoItem> items) {
    // 使用 Wrap 实现自适应布局，窗口小时换行显示
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) => SizedBox(
        width: 70,
        child: _buildInfoItem(item),
      )).toList(),
    );
  }

  Widget _buildInfoItem(_InfoItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(item.icon, color: item.color ?? Colors.grey[600], size: 16),
          const SizedBox(height: 6),
          Text(
            item.value,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioEffects() {
    if (primaryTouch == null) return const SizedBox.shrink();
    
    final balance = primaryTouch!.stereoBalance;
    final depth = primaryTouch!.depthPosition;
    final pressure = primaryTouch!.pressure;
    
    return Column(
      children: [
        // 立体声平衡
        _buildEffectBar(
          label: '立体声平衡',
          value: balance > 0 ? 'R ${(balance * 100).toStringAsFixed(0)}%' 
                            : 'L ${((-balance) * 100).toStringAsFixed(0)}%',
          progress: (balance + 1) / 2, // 转换到 0-1
          leftLabel: 'L',
          rightLabel: 'R',
          color: Colors.blue,
        ),
        const SizedBox(height: 10),
        
        // 空间深度
        _buildEffectBar(
          label: '空间深度',
          value: depth < 0.3 ? '近' : depth < 0.7 ? '中' : '远',
          progress: depth,
          leftLabel: '近',
          rightLabel: '远',
          color: Colors.purple,
        ),
        const SizedBox(height: 10),
        
        // 播放速度 (由压力控制)
        _buildEffectBar(
          label: '播放速度',
          value: '${(0.8 + pressure * 0.4).toStringAsFixed(2)}x',
          progress: ((0.8 + pressure * 0.4) - 0.5) / 1.5, // 归一化到 0-1
          leftLabel: '慢',
          rightLabel: '快',
          color: Colors.orange,
        ),
      ],
    );
  }

  Widget _buildEffectBar({
    required String label,
    required String value,
    required double progress,
    required String leftLabel,
    required String rightLabel,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: color.withOpacity(0.9),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            // 背景条
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            // 进度条
            Container(
              height: 6,
              width: (progress * 100).clamp(0.0, 100.0).toDouble() * 1, // 简化为百分比
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.6),
                    color,
                  ],
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            // 中心指示
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 2,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              leftLabel,
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 9,
              ),
            ),
            Text(
              rightLabel,
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getPressureColor(double pressure) {
    if (pressure < 0.25) return Colors.blue;
    if (pressure < 0.5) return Colors.green;
    if (pressure < 0.75) return Colors.orange;
    return Colors.red;
  }
}

class _InfoItem {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });
}
