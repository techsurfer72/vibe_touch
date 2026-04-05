import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/sound_config.dart';
import '../models/touch_data.dart';
import 'sound_preset.dart';
import 'sound_type.dart';

/// 音频播放状态
enum AudioPlaybackState {
  idle,
  loading,
  playing,
  paused,
  error,
}

/// 音频引擎 - 管理单个声音的播放和效果
class AudioEngine extends ChangeNotifier {
  final SoundType soundType;
  
  AudioPlayer? _player;
  AudioPlaybackState _state = AudioPlaybackState.idle;
  
  // 当前效果参数
  AudioEffects _currentEffects = const AudioEffects();
  
  // 当前使用的预设
  SoundPreset _currentPreset = SoundPreset.natural;
  
  // 循环模式
  bool _loopMode = true;
  
  // 音频资源索引 (根据强度选择不同音频文件)
  int _intensityIndex = 0;

  AudioEngine({required this.soundType});

  // Getters
  AudioPlaybackState get state => _state;
  AudioEffects get currentEffects => _currentEffects;
  SoundPreset get currentPreset => _currentPreset;
  bool get isPlaying => _state == AudioPlaybackState.playing;
  bool get isReady => _player != null;

  /// 初始化音频引擎
  Future<void> initialize() async {
    if (_player != null) return;
    
    try {
      _state = AudioPlaybackState.loading;
      notifyListeners();
      
      _player = AudioPlayer();
      
      // 设置循环模式
      await _player!.setLoopMode(_loopMode ? LoopMode.all : LoopMode.off);
      
      _state = AudioPlaybackState.idle;
      notifyListeners();
    } catch (e) {
      debugPrint('[AudioEngine] Initialization error: $e');
      _state = AudioPlaybackState.error;
      notifyListeners();
    }
  }

  /// 加载音频资源
  Future<void> loadAudio(String assetPath) async {
    debugPrint('[AudioEngine] Loading audio: $assetPath');
    if (_player == null) await initialize();
    
    try {
      _state = AudioPlaybackState.loading;
      notifyListeners();
      
      await _player!.setAsset(assetPath);
      debugPrint('[AudioEngine] Audio loaded successfully: $assetPath');
      
      // 应用当前效果
      await _applyEffects();
      
      _state = AudioPlaybackState.paused;
      notifyListeners();
    } catch (e) {
      debugPrint('[AudioEngine] Load error: $e');
      _state = AudioPlaybackState.error;
      notifyListeners();
    }
  }

  /// 开始播放
  Future<void> play() async {
    debugPrint('[AudioEngine] Starting playback...');
    if (_player == null) {
      debugPrint('[AudioEngine] Cannot play - player is null');
      return;
    }
    
    try {
      // 确保音量不为0
      if (_player!.volume == 0) {
        await _player!.setVolume(0.7);
      }
      await _player!.play();
      _state = AudioPlaybackState.playing;
      debugPrint('[AudioEngine] Playback started, volume: ${_player!.volume}');
      notifyListeners();
    } catch (e) {
      debugPrint('[AudioEngine] Play error: $e');
    }
  }

  /// 暂停播放
  Future<void> pause() async {
    if (_player == null) return;
    
    try {
      await _player!.pause();
      _state = AudioPlaybackState.paused;
      notifyListeners();
    } catch (e) {
      debugPrint('[AudioEngine] Pause error: $e');
    }
  }

  /// 停止播放
  Future<void> stop() async {
    if (_player == null) return;
    
    try {
      await _player!.stop();
      _state = AudioPlaybackState.idle;
      notifyListeners();
    } catch (e) {
      debugPrint('[AudioEngine] Stop error: $e');
    }
  }

  /// 根据触摸数据更新音频效果
  void updateFromTouch(TouchData touch, {bool enableSpatial = true, bool enablePressure = true}) {
    if (_player == null) return;
    
    // 根据压力选择预设
    _currentPreset = RainPresets.forPressure(touch.pressure);
    
    // 计算音频效果
    double volume = _currentPreset.baseVolume;
    double balance = 0.0;
    double speed = 1.0;
    
    if (enablePressure) {
      // 压力影响音量
      volume = (volume * (0.3 + touch.pressure * _currentPreset.pressureVolumeFactor))
          .clamp(0.0, 1.0);
      
      // 压力影响播放速度
      speed = _currentPreset.minSpeed + 
          touch.pressure * (_currentPreset.maxSpeed - _currentPreset.minSpeed);
    }
    
    if (enableSpatial) {
      // 位置控制立体声平衡
      balance = touch.stereoBalance;
    }
    
    // 更新效果
    _currentEffects = AudioEffects(
      volume: volume,
      balance: balance,
      depth: touch.depthPosition,
      playbackSpeed: speed,
      bassBoost: _currentPreset.bassLevel * touch.pressure,
      trebleBoost: (1.0 - touch.pressure) * 0.3,
      reverb: _currentPreset.reverbLevel,
    );
    
    // 应用效果到播放器
    _applyEffects();
    
    // 根据压力切换音频资源 (轻/中/重)
    _updateIntensityByPressure(touch.pressure);
    
    notifyListeners();
  }

  /// 应用当前效果到音频播放器
  Future<void> _applyEffects() async {
    if (_player == null) return;
    
    try {
      // 设置音量
      await _player!.setVolume(_currentEffects.volume);
      
      // 设置播放速度
      await _player!.setSpeed(_currentEffects.playbackSpeed);
      
      // 设置立体声平衡 (通过音量调整模拟)
      await _applyStereoBalance();
      
    } catch (e) {
      debugPrint('[AudioEngine] Apply effects error: $e');
    }
  }

  /// 应用立体声平衡
  /// just_audio 不直接支持 balance，我们通过调整音量模拟
  Future<void> _applyStereoBalance() async {
    // 这里可以通过自定义 AudioPipeline 实现更复杂的空间音频效果
    // 目前使用基础音量控制
    final balance = _currentEffects.balance;
    
    // 根据 balance 微调音量，创造空间感
    double adjustedVolume = _currentEffects.volume;
    
    // 当声音偏离中心时，稍微降低音量模拟距离感
    if (balance.abs() > 0.5) {
      adjustedVolume *= 0.9;
    }
    
    await _player!.setVolume(adjustedVolume.clamp(0.0, 1.0));
  }

  /// 根据压力更新音频强度
  void _updateIntensityByPressure(double pressure) {
    int newIndex;
    if (pressure < 0.33) {
      newIndex = 0; // 轻
    } else if (pressure < 0.66) {
      newIndex = 1; // 中
    } else {
      newIndex = 2; // 重
    }
    
    // 如果强度级别变化，可以在这里切换音频文件
    // 注意：实际切换音频需要重新加载，可能会产生间隙
    // 生产环境建议使用无缝循环或多轨道叠加
    if (newIndex != _intensityIndex) {
      _intensityIndex = newIndex;
      // _switchIntensityAudio(newIndex);
    }
  }

  /// 设置基础音量
  Future<void> setBaseVolume(double volume) async {
    if (_player == null) return;
    await _player!.setVolume(volume.clamp(0.0, 1.0));
  }

  /// 淡出效果
  Future<void> fadeOut({int durationMs = 1000}) async {
    if (_player == null) return;
    
    final startVolume = _player!.volume;
    final steps = 20;
    final stepDuration = durationMs ~/ steps;
    final volumeStep = startVolume / steps;
    
    for (int i = 0; i < steps; i++) {
      final newVolume = startVolume - (volumeStep * i);
      await _player!.setVolume(math.max(0, newVolume));
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
    
    await pause();
    await _player!.setVolume(startVolume);
  }

  /// 淡入效果
  Future<void> fadeIn({int durationMs = 1000}) async {
    debugPrint('[AudioEngine] fadeIn called, duration: ${durationMs}ms');
    if (_player == null) {
      debugPrint('[AudioEngine] Cannot fadeIn - player is null');
      return;
    }
    
    final targetVolume = _currentEffects.volume;
    debugPrint('[AudioEngine] Target volume: $targetVolume');
    final steps = 20;
    final stepDuration = durationMs ~/ steps;
    final volumeStep = targetVolume / steps;
    
    await _player!.setVolume(0);
    debugPrint('[AudioEngine] Volume set to 0, starting playback...');
    await play();
    
    for (int i = 0; i <= steps; i++) {
      final newVolume = volumeStep * i;
      await _player!.setVolume(math.min(targetVolume, newVolume));
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
    debugPrint('[AudioEngine] fadeIn complete');
  }

  @override
  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
    super.dispose();
  }
}

/// 音频引擎管理器 - 管理多个音频引擎
class AudioEngineManager {
  final Map<SoundType, AudioEngine> _engines = {};

  /// 获取或创建音频引擎
  AudioEngine getEngine(SoundType type) {
    return _engines.putIfAbsent(type, () => AudioEngine(soundType: type));
  }

  /// 初始化所有引擎
  Future<void> initializeAll() async {
    for (final engine in _engines.values) {
      await engine.initialize();
    }
  }

  /// 释放所有资源
  Future<void> disposeAll() async {
    for (final engine in _engines.values) {
      await engine.dispose();
    }
    _engines.clear();
  }

  /// 播放指定类型的声音
  Future<void> play(SoundType type, {String? assetPath}) async {
    final engine = getEngine(type);
    
    if (assetPath != null && !engine.isReady) {
      await engine.loadAudio(assetPath);
    }
    
    await engine.play();
  }

  /// 暂停指定类型的声音
  Future<void> pause(SoundType type) async {
    final engine = _engines[type];
    if (engine != null) {
      await engine.pause();
    }
  }

  /// 停止所有声音
  Future<void> stopAll() async {
    for (final engine in _engines.values) {
      await engine.stop();
    }
  }
}
