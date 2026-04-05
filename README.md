# Vibe Touch - ASMR

<p align="center">
  一款基于 MacBook 触摸板的 ASMR 空间音频体验应用
</p>

<p align="center">
  <a href="README_CN.md">中文</a> | English
</p>

---

## ✨ 功能特性

- 🎵 **空间音频** - 触摸位置控制声音的立体声平衡和空间定位
- 💪 **压力感应** - 压力大小控制音量、音色和播放速度
- 🌧️ **雨声场景** - 沉浸式雨夜体验，轻触小雨，重压大雨
- 🎛️ **可扩展架构** - 预留风声、海浪、火焰等声音类型接口
- 🔥 **实时可视化** - 触摸位置和音频效果实时显示

## 📂 项目架构

```
lib/
├── main.dart                    # 应用入口
├── models/                      # 数据模型层
│   ├── touch_data.dart         # 触摸数据模型
│   └── sound_config.dart       # 声音配置模型
├── audio/                       # 音频引擎层
│   ├── audio_engine.dart       # 音频引擎核心
│   ├── sound_type.dart         # 声音类型定义
│   ├── sound_preset.dart       # 声音预设
│   └── effects/                # 音效处理
├── services/                    # 服务层
│   ├── touch_service.dart      # 触摸数据服务
│   └── asmr_audio_service.dart # ASMR 音频服务
├── providers/                   # 状态管理层
│   └── asmr_provider.dart      # ASMR 状态管理
└── ui/                          # UI 层
    ├── screens/
    │   └── asmr_screen.dart    # 主界面
    └── widgets/
        ├── touch_visualizer.dart    # 触摸可视化
        ├── sound_control_panel.dart # 声音控制面板
        └── audio_info_panel.dart    # 音频信息面板
```

## 📋 系统要求

- macOS 10.14+
- Flutter 3.0+
- Xcode 14+
- MacBook 或 Magic Trackpad 2 (支持 Force Touch)

## 🚀 快速开始

```bash
# 设置 Flutter 环境
export PATH="/Users/Shared/env/flutter/bin:$PATH"

# 进入项目目录
cd vibe_touch

# 获取依赖
flutter pub get

# 生成测试音频 (可选)
python scripts/generate_silent_audio.py

# 运行 macOS 应用
flutter run -d macos
```

## 🎵 添加音频资源

### 雨声资源
将以下音频文件放入 `assets/audio/` 目录：

- `rain_light.mp3` - 小雨声 (轻柔、高频)
- `rain_medium.mp3` - 中雨声 (自然、中频)
- `rain_heavy.mp3` - 大雨声 (强烈、低频)

### 音频规格
- **格式**: MP3 (44.1kHz, 192kbps+)
- **时长**: 30-60秒循环片段
- **特性**: 无缝循环，无明显节奏

## 🎮 使用说明

### 基本操作
1. **轻触触摸板左侧** - 声音偏向左声道，小雨声
2. **轻触触摸板右侧** - 声音偏向右声道，小雨声
3. **重压触摸板** - 增加音量，切换到大雨声，加快播放速度
4. **上下移动** - 调整声音的空间深度（近/远）

### 控制面板
- **播放按钮** - 开始/暂停播放
- **触摸响应开关** - 开启/关闭触摸控制
- **音量滑块** - 调整各声音类型的基础音量
- **场景选择** - 切换不同的 ASMR 场景

## 🔌 Native 接口

### MethodChannel: `trackpad_pressure`

| 方法 | 描述 |
|------|------|
| `getTrackpadInfo()` | 获取触摸板信息 (尺寸、压力支持) |
| `startTracking()` | 开始监听压力事件 |
| `stopTracking()` | 停止监听 |

### EventChannel: `trackpad_pressure_stream`

实时压力数据流，包含以下字段：

| 字段 | 类型 | 描述 |
|------|------|------|
| `pressure` | double | 压力值 (0.0 - 1.0) |
| `stage` | int | 按压阶段 (0-2) |
| `x`, `y` | double | 触摸位置坐标 |
| `touches` | array | 多点触摸数组 |
| `nx`, `ny` | double | 归一化坐标 (0-1) |

## 🔧 扩展新声音类型

1. 在 `lib/audio/sound_type.dart` 添加新的枚举值
2. 在 `lib/audio/sound_preset.dart` 添加预设参数
3. 在 `lib/models/sound_config.dart` 添加音频资源路径
4. 添加音频文件到 `assets/audio/`
5. 在 `pubspec.yaml` 注册资源文件

示例：
```dart
// lib/audio/sound_type.dart
enum SoundType {
  rain('rain', '雨声', '🌧️'),
  wind('wind', '风声', '💨'),  // 新增
  // ...
}
```

## ⚠️ 注意事项

1. **辅助功能权限**: 需要在系统设置中允许应用访问辅助功能以获取全局触摸事件
2. **设备兼容性**: 压力数据仅在支持 Force Touch 的设备上可用
3. **音频资源**: 首次运行需要准备音频文件，或使用脚本生成测试音频

## 📄 许可证

MIT License

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

<p align="center">
  Made with ❤️ for macOS Force Touch
</p>
