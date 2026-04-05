#!/usr/bin/env python3
"""
生成测试音调音频文件
生成不同频率的正弦波来模拟不同强度的雨声
"""

import wave
import struct
import os
import math

def generate_tone(filename, frequency, duration_seconds=10, amplitude=0.3, sample_rate=44100):
    """生成正弦波音调 WAV 文件"""
    n_channels = 1  # 单声道
    sample_width = 2  # 16-bit
    n_frames = int(sample_rate * duration_seconds)
    
    # 生成正弦波数据
    samples = []
    for i in range(n_frames):
        t = i / sample_rate
        # 添加一些变化使声音更像雨声
        sample = amplitude * math.sin(2 * math.pi * frequency * t)
        # 添加一些随机噪声模拟雨滴
        sample += (amplitude * 0.1) * (math.sin(2 * math.pi * frequency * 2.5 * t) * 0.5)
        # 添加淡入淡出
        if i < sample_rate * 0.5:  # 淡入 0.5秒
            sample *= (i / (sample_rate * 0.5))
        elif i > n_frames - sample_rate * 0.5:  # 淡出 0.5秒
            sample *= ((n_frames - i) / (sample_rate * 0.5))
        samples.append(int(sample * 32767))
    
    # 写入 WAV 文件
    with wave.open(filename, 'wb') as wav:
        wav.setnchannels(n_channels)
        wav.setsampwidth(sample_width)
        wav.setframerate(sample_rate)
        wav.writeframes(struct.pack('<' + 'h' * len(samples), *samples))
    
    print(f"Generated: {filename} ({frequency}Hz, {duration_seconds}s)")

# 确保目录存在
assets_dir = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
os.makedirs(assets_dir, exist_ok=True)

# 生成三个不同频率的音调来模拟不同强度的雨声
# 小雨 - 高频轻微
generate_tone(
    os.path.join(assets_dir, 'rain_light.wav'),
    frequency=800,  # 高频
    amplitude=0.2,
    duration_seconds=10
)

# 中雨 - 中频
generate_tone(
    os.path.join(assets_dir, 'rain_medium.wav'),
    frequency=400,  # 中频
    amplitude=0.4,
    duration_seconds=10
)

# 大雨 - 低频沉重
generate_tone(
    os.path.join(assets_dir, 'rain_heavy.wav'),
    frequency=150,  # 低频
    amplitude=0.6,
    duration_seconds=10
)

print("\n✅ 测试音频生成完成！")
print("这些是有声音的正弦波音调，用于测试音频播放功能。")
print("请替换为真实的雨声录音以获得最佳体验。")
