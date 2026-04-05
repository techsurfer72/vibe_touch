# Vibe Touch - ASMR 应用架构文档

## 架构概览

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │ ASMRScreen   │  │TouchVisualizer│  │ControlPanel │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    State Management                         │
│                    ┌──────────────┐                         │
│                    │ ASMRProvider │                         │
│                    └──────────────┘                         │
└─────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
┌─────────────────────────────┐  ┌─────────────────────────────┐
│       Service Layer         │  │       Audio Layer           │
│  ┌──────────┐ ┌──────────┐  │  │  ┌──────────┐ ┌──────────┐  │
│  │TouchService│ │ASMRAudio │  │  │  │AudioEngine│ │SoundType │  │
│  │          │ │Service   │  │  │  │          │ │Preset   │  │
│  └──────────┘ └──────────┘  │  │  └──────────┘ └──────────┘  │
└─────────────────────────────┘  └─────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Model Layer                            │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐       │
│  │TouchData │ │SoundConfig│ │AudioEffects│ │ScenePreset│     │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Native Layer                            │
│         ┌──────────────────────────────────┐                │
│         │   TrackpadPressurePlugin (Swift) │                │
│         └──────────────────────────────────┘                │
└─────────────────────────────────────────────────────────────┘
```

## 分层说明

### 1. Model Layer (数据模型层)

**职责**: 定义应用的核心数据结构

| 文件 | 说明 |
|------|------|
| `touch_data.dart` | 触摸点数据、多点触摸数据、触摸事件 |
| `sound_config.dart` | 声音配置、音频效果参数、场景预设 |

**关键概念**:
- `TouchData`: 单个触摸点的完整信息 (位置、压力、时间)
- `MultiTouchData`: 多指触摸的聚合数据
- `AudioEffects`: 音频效果参数 (音量、平衡、深度、速度等)
- `ScenePreset`: 预设的 ASMR 场景配置

### 2. Audio Layer (音频引擎层)

**职责**: 音频播放和效果处理

| 文件 | 说明 |
|------|------|
| `audio_engine.dart` | 音频引擎核心，管理单个声音的播放和效果 |
| `sound_type.dart` | 声音类型枚举 (雨声、风声、海浪等) |
| `sound_preset.dart` | 不同压力级别下的声音预设参数 |
| `effects/spatial_audio.dart` | 空间音频配置 (预留 HRTF 等高级功能) |
| `effects/pressure_effect.dart` | 压力效果处理算法 |

**关键概念**:
- `AudioEngine`: 基于 just_audio 的音频播放器封装
- `SoundType`: 可扩展的声音类型枚举
- `SoundPreset`: 不同触摸压力下的音频参数预设

### 3. Service Layer (服务层)

**职责**: 业务逻辑和外部服务交互

| 文件 | 说明 |
|------|------|
| `touch_service.dart` | 与 native 层通信，提供触摸数据流 |
| `asmr_audio_service.dart` | 管理所有 ASMR 声音的播放和触摸响应 |

**关键概念**:
- `TouchService`: 封装 MethodChannel/EventChannel 通信
- `ASMRAudioService`: 协调触摸数据与音频效果

### 4. State Management (状态管理层)

**职责**: 应用状态管理和跨组件通信

| 文件 | 说明 |
|------|------|
| `asmr_provider.dart` | 应用状态容器，协调 Service 和 UI |

**关键概念**:
- `ASMRState`: 不可变的状态对象
- `ASMRProvider`: ChangeNotifier 状态管理

### 5. UI Layer (UI 层)

**职责**: 用户界面和交互

| 文件 | 说明 |
|------|------|
| `screens/asmr_screen.dart` | 主屏幕，整体布局 |
| `widgets/touch_visualizer.dart` | 触摸可视化 (热力图、空间指示) |
| `widgets/sound_control_panel.dart` | 声音控制和场景选择 |
| `widgets/audio_info_panel.dart` | 音频效果参数显示 |

## 数据流向

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ 触摸板事件   │ ──▶ │ TouchService │ ──▶ │ASMRProvider │
└─────────────┘     └─────────────┘     └─────────────┘
                                               │
                                               ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   扬声器    │ ◀── │ AudioEngine │ ◀── │ASMRAudioSvc │
└─────────────┘     └─────────────┘     └─────────────┘
```

## 触摸到音频的映射

| 触摸参数 | 音频效果 | 说明 |
|----------|----------|------|
| X 位置 (0-1) | 立体声平衡 (-1 到 1) | 左=左声道，右=右声道 |
| Y 位置 (0-1) | 空间深度 (0-1) | 底部=近，顶部=远 |
| 压力 (0-1) | 音量 (0.3-1.0) | 轻触轻音，重压重音 |
| 压力 (0-1) | 播放速度 (0.8-1.2) | 轻触慢速，重压快速 |
| 压力 (0-1) | 低音增强 (0-1) | 重压时低音增强 |
| 压力 (0-1) | 雨声强度 | 轻/中/大雨音频切换 |

## 扩展接口

### 添加新声音类型

```dart
// 1. 在 sound_type.dart 添加枚举
enum SoundType {
  rain('rain', '雨声', '🌧️'),
  wind('wind', '风声', '💨'),  // 新增
}

// 2. 在 sound_preset.dart 添加预设
class WindPresets {
  static const gentle = SoundPreset(...);
}

// 3. 在 sound_config.dart 添加资源路径
List<String> get audioAssets {
  switch (type) {
    case SoundType.wind:
      return ['assets/audio/wind_gentle.mp3'];
  }
}
```

### 添加新音频效果

```dart
// 在 audio_engine.dart 的 updateFromTouch 方法中
void updateFromTouch(TouchData touch) {
  // 添加新的效果计算
  final newEffect = calculateNewEffect(touch);
  _applyEffect(newEffect);
}
```

## 预留功能

| 功能 | 文件 | 说明 |
|------|------|------|
| HRTF 空间音频 | `effects/spatial_audio.dart` | 3D 音频定位 |
| 多轨道混音 | `audio_engine.dart` | 同时播放多种声音 |
| 录音导出 | 待实现 | 录制 ASMR 会话 |
| 自定义场景 | `scene_preset.dart` | 用户自定义场景 |

## 依赖关系

```yaml
dependencies:
  just_audio: ^0.9.36      # 音频播放
  audio_session: ^0.1.18   # 音频会话管理
  provider: ^6.1.1         # 状态管理
```
