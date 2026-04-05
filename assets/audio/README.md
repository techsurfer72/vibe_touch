# 音频资源说明

## 所需音频文件

### 雨声 (Rain)
- `rain_light.mp3` - 小雨声，轻柔细密
- `rain_medium.mp3` - 中雨声，自然舒适
- `rain_heavy.mp3` - 大雨声，强烈沉浸

## 音频规格建议

- **格式**: MP3 (44.1kHz, 192kbps+)
- **时长**: 30-60秒循环片段
- **特性**: 无缝循环，无明显节奏或旋律
- **来源**: 
  - 自制录音
  - 购买版权音频
  - 免费商用许可音频 (如 freesound.org, zapsplat.com)

## 预留声音类型 (未实现)

### 风声 (Wind)
- `wind_gentle.mp3`
- `wind_strong.mp3`

### 海浪 (Waves)
- `waves_calm.mp3`
- `waves_moderate.mp3`

### 火焰 (Fire)
- `fire_campfire.mp3`
- `fire_fireplace.mp3`

### 白噪音 (White Noise)
- `whitenoise_pure.mp3`
- `whitenoise_pink.mp3`

## 添加新声音的步骤

1. 将音频文件放入 `assets/audio/` 目录
2. 在 `pubspec.yaml` 中添加资源引用
3. 在 `lib/audio/sound_type.dart` 中实现对应 SoundType
4. 在 `lib/audio/sound_preset.dart` 中添加预设参数
5. 更新 `lib/models/sound_config.dart` 中的 `audioAssets`
