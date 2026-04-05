#!/usr/bin/env python3
"""
生成静音测试音频文件
用于在没有实际音频资源时进行开发测试

使用方法:
    python scripts/generate_silent_audio.py

依赖:
    pip install pydub
    # 同时需要安装 ffmpeg
"""

import os
from pathlib import Path

try:
    from pydub import AudioSegment
    from pydub.generators import Sine
except ImportError:
    print("请先安装 pydub: pip install pydub")
    print("同时需要安装 ffmpeg")
    exit(1)


def generate_silence(duration_ms: int, output_path: str):
    """生成静音音频"""
    silence = AudioSegment.silent(duration=duration_ms)
    silence.export(output_path, format="mp3", tags={
        'artist': 'Vibe Touch',
        'title': 'Test Silence',
    })
    print(f"生成: {output_path}")


def generate_test_tone(duration_ms: int, frequency: float, output_path: str):
    """生成测试音调 (用于区分不同强度)"""
    # 生成正弦波
    tone = Sine(frequency).to_audio_segment(duration=duration_ms)
    # 降低音量使其不会刺耳
    tone = tone - 20  # -20dB
    tone.export(output_path, format="mp3", tags={
        'artist': 'Vibe Touch',
        'title': f'Test Tone {frequency}Hz',
    })
    print(f"生成: {output_path} ({frequency}Hz)")


def main():
    # 确保输出目录存在
    assets_dir = Path(__file__).parent.parent / "assets" / "audio"
    assets_dir.mkdir(parents=True, exist_ok=True)
    
    # 生成雨声测试文件 (使用不同频率的低频噪音模拟不同强度的雨声)
    print("生成雨声测试文件...")
    
    # 小雨 - 高频轻微
    generate_test_tone(
        duration_ms=10000,  # 10秒
        frequency=800,
        output_path=str(assets_dir / "rain_light.mp3")
    )
    
    # 中雨 - 中频
    generate_test_tone(
        duration_ms=10000,
        frequency=400,
        output_path=str(assets_dir / "rain_medium.mp3")
    )
    
    # 大雨 - 低频沉重
    generate_test_tone(
        duration_ms=10000,
        frequency=200,
        output_path=str(assets_dir / "rain_heavy.mp3")
    )
    
    print("\n测试音频生成完成!")
    print("注意: 这些是测试用的正弦波音调，实际使用请替换为真实的雨声录音。")


if __name__ == "__main__":
    main()
