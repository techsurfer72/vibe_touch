#!/usr/bin/env python3
"""
生成大音量测试音调音频文件
"""

import wave
import struct
import os
import math
import random

def generate_loud_tone(filename, frequency, duration_seconds=10, amplitude=0.9, sample_rate=44100):
    """生成大音量正弦波音调 WAV 文件，然后转换为 M4A"""
    n_channels = 1  # 单声道
    sample_width = 2  # 16-bit
    n_frames = int(sample_rate * duration_seconds)
    
    # 生成正弦波数据
    samples = []
    for i in range(n_frames):
        t = i / sample_rate
        # 主频率
        sample = amplitude * math.sin(2 * math.pi * frequency * t)
        # 添加谐波使声音更丰富
        sample += (amplitude * 0.3) * math.sin(2 * math.pi * frequency * 2 * t)
        # 添加一些随机变化
        sample += (amplitude * 0.1) * (random.random() * 2 - 1)
        
        # 添加淡入淡出避免爆音
        fade_samples = int(sample_rate * 0.1)  # 0.1秒淡入淡出
        if i < fade_samples:
            sample *= (i / fade_samples)
        elif i > n_frames - fade_samples:
            sample *= ((n_frames - i) / fade_samples)
        
        # 限制幅度防止削波
        sample = max(-0.99, min(0.99, sample))
        samples.append(int(sample * 32767))
    
    # 写入临时 WAV 文件
    wav_path = filename.replace('.m4a', '.wav')
    with wave.open(wav_path, 'wb') as wav:
        wav.setnchannels(n_channels)
        wav.setsampwidth(sample_width)
        wav.setframerate(sample_rate)
        wav.writeframes(struct.pack('<' + 'h' * len(samples), *samples))
    
    # 转换为 M4A
    m4a_path = filename
    os.system(f'afconvert -f mp4f -d aac "{wav_path}" "{m4a_path}" 2>/dev/null')
    os.remove(wav_path)
    
    print(f"Generated: {m4a_path} ({frequency}Hz, {duration_seconds}s, amplitude={amplitude})")

# 确保目录存在
assets_dir = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
os.makedirs(assets_dir, exist_ok=True)

# 生成三个不同频率的大音量音调
print("Generating loud test tones...")

generate_loud_tone(
    os.path.join(assets_dir, 'rain_light.m4a'),
    frequency=1000,  # 高频，容易听到
    amplitude=0.8,
    duration_seconds=10
)

generate_loud_tone(
    os.path.join(assets_dir, 'rain_medium.m4a'),
    frequency=600,  # 中频
    amplitude=0.8,
    duration_seconds=10
)

generate_loud_tone(
    os.path.join(assets_dir, 'rain_heavy.m4a'),
    frequency=300,  # 低频
    amplitude=0.8,
    duration_seconds=10
)

print("\n✅ 大音量测试音频生成完成！")
print("请在应用内点击播放按钮测试。")
