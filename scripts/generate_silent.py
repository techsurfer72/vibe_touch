#!/usr/bin/env python3
"""生成简单的测试音频文件"""

import wave
import struct
import os

def generate_silence(filename, duration_seconds=5):
    """生成静音 WAV 文件"""
    # 音频参数
    n_channels = 1
    sample_width = 2
    framerate = 44100
    n_frames = int(framerate * duration_seconds)
    
    # 生成静音数据
    data = struct.pack('<' + 'h' * n_frames, *([0] * n_frames))
    
    # 写入 WAV 文件
    with wave.open(filename, 'wb') as wav:
        wav.setnchannels(n_channels)
        wav.setsampwidth(sample_width)
        wav.setframerate(framerate)
        wav.writeframes(data)
    
    print(f"Generated: {filename}")

# 确保目录存在
assets_dir = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
os.makedirs(assets_dir, exist_ok=True)

# 生成三个不同强度的"雨声"（实际上是静音）
# 在实际应用中，应该替换为真实的雨声录音
generate_silence(os.path.join(assets_dir, 'rain_light.wav'), 10)
generate_silence(os.path.join(assets_dir, 'rain_medium.wav'), 10)
generate_silence(os.path.join(assets_dir, 'rain_heavy.wav'), 10)

print("\nNote: Generated silent WAV files as placeholders.")
print("Please replace them with real MP3 rain recordings.")
