import 'package:flutter/material.dart';

import '../../../audio/sound_type.dart';
import '../../../models/sound_config.dart';

/// 声音控制面板
/// 显示和控制当前场景的声音
class SoundControlPanel extends StatelessWidget {
  final Map<SoundType, SoundConfig> soundConfigs;
  final Function(SoundType) onToggle;
  final Function(SoundType, double) onVolumeChange;

  const SoundControlPanel({
    super.key,
    required this.soundConfigs,
    required this.onToggle,
    required this.onVolumeChange,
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
              Icon(Icons.audiotrack, color: Colors.blue[300], size: 20),
              const SizedBox(width: 8),
              Text(
                '声音控制',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // 声音列表
          ...soundConfigs.entries.map((entry) {
            return _SoundControlItem(
              type: entry.key,
              config: entry.value,
              onToggle: () => onToggle(entry.key),
              onVolumeChange: (vol) => onVolumeChange(entry.key, vol),
            );
          }),
          
          // 提示信息
          if (soundConfigs.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '暂无声音',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SoundControlItem extends StatelessWidget {
  final SoundType type;
  final SoundConfig config;
  final VoidCallback onToggle;
  final ValueChanged<double> onVolumeChange;

  const _SoundControlItem({
    required this.type,
    required this.config,
    required this.onToggle,
    required this.onVolumeChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: config.isEnabled 
            ? Colors.blue.withOpacity(0.1) 
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: config.isEnabled 
              ? Colors.blue.withOpacity(0.3) 
              : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 声音类型头部
          Row(
            children: [
              // 图标
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: config.isEnabled 
                      ? Colors.blue.withOpacity(0.2) 
                      : Colors.grey[800],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    type.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // 名称和状态
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.displayName,
                      style: TextStyle(
                        color: config.isEnabled 
                            ? Colors.white 
                            : Colors.white.withOpacity(0.5),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: config.isEnabled 
                                ? Colors.green 
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          config.isEnabled ? '已启用' : '已禁用',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                        if (!type.isImplemented) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '即将推出',
                              style: TextStyle(
                                color: Colors.orange[300],
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // 开关
              Switch(
                value: config.isEnabled,
                onChanged: (_) => onToggle(),
                activeColor: Colors.blue,
                activeTrackColor: Colors.blue.withOpacity(0.3),
              ),
            ],
          ),
          
          // 音量滑块
          if (config.isEnabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  config.baseVolume == 0 
                      ? Icons.volume_off 
                      : config.baseVolume < 0.5 
                          ? Icons.volume_down 
                          : Icons.volume_up,
                  color: Colors.white.withOpacity(0.5),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                      activeTrackColor: Colors.blue,
                      inactiveTrackColor: Colors.white.withOpacity(0.1),
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: config.baseVolume,
                      min: 0,
                      max: 1,
                      onChanged: onVolumeChange,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${(config.baseVolume * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 场景选择器
class SceneSelector extends StatelessWidget {
  final ScenePreset? currentScene;
  final List<ScenePreset> availableScenes;
  final Function(ScenePreset) onSceneSelected;

  const SceneSelector({
    super.key,
    this.currentScene,
    required this.availableScenes,
    required this.onSceneSelected,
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
          Row(
            children: [
              Icon(Icons.landscape, color: Colors.green[300], size: 20),
              const SizedBox(width: 8),
              Text(
                '场景选择',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // 场景列表
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: availableScenes.map((scene) {
              final isSelected = currentScene?.name == scene.name;
              
              return GestureDetector(
                onTap: () => onSceneSelected(scene),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.green.withOpacity(0.2) 
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? Colors.green.withOpacity(0.5) 
                          : Colors.white.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        scene.name,
                        style: TextStyle(
                          color: isSelected 
                              ? Colors.green[300] 
                              : Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scene.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
