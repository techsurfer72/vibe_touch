import 'dart:async';

import 'package:flutter/foundation.dart';

import '../audio/audio_engine.dart';
import '../audio/sound_type.dart';
import '../models/sound_config.dart';
import '../models/touch_data.dart';

/// ASMR 音频服务状态
enum ASMRAudioState {
  idle,
  initializing,
  ready,
  playing,
  paused,
  error,
}

/// ASMR 音频服务
/// 管理所有 ASMR 声音的播放和触摸响应
class ASMRAudioService extends ChangeNotifier {
  // 音频引擎管理器
  final AudioEngineManager _engineManager = AudioEngineManager();
  
  // 当前激活的声音配置
  final Map<SoundType, SoundConfig> _soundConfigs = {};
  
  // 服务状态
  ASMRAudioState _state = ASMRAudioState.idle;
  
  // 当前场景
  ScenePreset? _currentScene;
  
  // 是否启用触摸响应
  bool _enableTouchResponse = true;
  
  // 最后一次触摸数据
  TouchData? _lastTouchData;

  // Getters
  ASMRAudioState get state => _state;
  bool get isReady => _state == ASMRAudioState.ready || _state == ASMRAudioState.playing;
  bool get isPlaying => _state == ASMRAudioState.playing;
  Map<SoundType, SoundConfig> get soundConfigs => Map.unmodifiable(_soundConfigs);
  ScenePreset? get currentScene => _currentScene;
  bool get enableTouchResponse => _enableTouchResponse;
  TouchData? get lastTouchData => _lastTouchData;

  /// 初始化服务
  Future<void> initialize() async {
    if (_state != ASMRAudioState.idle) return;
    
    _state = ASMRAudioState.initializing;
    notifyListeners();
    
    try {
      // 初始化音频引擎管理器
      await _engineManager.initializeAll();
      
      _state = ASMRAudioState.ready;
      notifyListeners();
    } catch (e) {
      debugPrint('[ASMRAudioService] Initialization error: $e');
      _state = ASMRAudioState.error;
      notifyListeners();
    }
  }

  /// 加载场景
  Future<void> loadScene(ScenePreset scene) async {
    debugPrint('[ASMRAudioService] Loading scene: ${scene.name}');
    _currentScene = scene;
    
    // 停止当前播放
    await stopAll();
    
    // 清除旧配置
    _soundConfigs.clear();
    
    // 加载新场景的声音配置
    for (final config in scene.sounds) {
      debugPrint('[ASMRAudioService] Configuring sound: ${config.type}');
      _soundConfigs[config.type] = config;
      
      // 初始化对应类型的音频引擎
      final engine = _engineManager.getEngine(config.type);
      await engine.initialize();
      
      // 加载音频资源
      final assets = config.audioAssets;
      debugPrint('[ASMRAudioService] Available assets: $assets');
      if (assets.isNotEmpty) {
        // 加载中等强度作为默认
        final defaultAsset = assets.length > 1 ? assets[1] : assets[0];
        try {
          debugPrint('[ASMRAudioService] Loading asset: $defaultAsset');
          await engine.loadAudio(defaultAsset);
          debugPrint('[ASMRAudioService] Asset loaded successfully');
        } catch (e) {
          debugPrint('[ASMRAudioService] Failed to load audio: $defaultAsset');
          debugPrint('[ASMRAudioService] Error: $e');
          debugPrint('[ASMRAudioService] Please add audio files to assets/audio/');
        }
      }
    }
    
    notifyListeners();
  }

  /// 播放当前场景
  Future<void> play() async {
    debugPrint('[ASMRAudioService] play() called, state: $_state');
    if (_state == ASMRAudioState.error) {
      debugPrint('[ASMRAudioService] State was error, reinitializing...');
      await initialize();
    }
    
    debugPrint('[ASMRAudioService] Playing ${ _soundConfigs.length} sound configs');
    for (final entry in _soundConfigs.entries) {
      final type = entry.key;
      final config = entry.value;
      
      if (config.isEnabled) {
        debugPrint('[ASMRAudioService] Playing sound: $type');
        final engine = _engineManager.getEngine(type);
        debugPrint('[ASMRAudioService] Engine state: ${engine.state}');
        // 只有在音频加载成功时才播放
        if (engine.state != AudioPlaybackState.error) {
          try {
            debugPrint('[ASMRAudioService] Starting direct playback for $type');
            await engine.play();
            debugPrint('[ASMRAudioService] Direct playback started for $type');
          } catch (e) {
            debugPrint('[ASMRAudioService] Failed to play audio for $type: $e');
          }
        } else {
          debugPrint('[ASMRAudioService] Engine is in error state, skipping');
        }
      } else {
        debugPrint('[ASMRAudioService] Sound $type is disabled');
      }
    }
    
    _state = ASMRAudioState.playing;
    notifyListeners();
  }

  /// 暂停当前场景
  Future<void> pause() async {
    for (final entry in _soundConfigs.entries) {
      final type = entry.key;
      final config = entry.value;
      
      final engine = _engineManager.getEngine(type);
      await engine.fadeOut(durationMs: config.fadeDurationMs);
    }
    
    _state = ASMRAudioState.paused;
    notifyListeners();
  }

  /// 停止所有声音
  Future<void> stopAll() async {
    await _engineManager.stopAll();
    _state = ASMRAudioState.ready;
    notifyListeners();
  }

  /// 处理触摸更新
  /// 根据触摸数据调整音频效果
  void onTouchUpdate(MultiTouchData touchData) {
    if (!_enableTouchResponse) return;
    if (_state != ASMRAudioState.playing) return;
    
    // 使用主触摸点或中心点
    final touch = touchData.primaryTouch ?? touchData.centerTouch;
    if (touch == null) return;
    
    _lastTouchData = touch;
    
    // 更新每个启用的声音
    for (final entry in _soundConfigs.entries) {
      final type = entry.key;
      final config = entry.value;
      
      if (!config.isEnabled) continue;
      
      final engine = _engineManager.getEngine(type);
      engine.updateFromTouch(
        touch,
        enableSpatial: config.enableSpatialAudio,
        enablePressure: config.enablePressureResponse,
      );
    }
    
    notifyListeners();
  }

  /// 更新声音配置
  void updateSoundConfig(SoundType type, SoundConfig config) {
    _soundConfigs[type] = config;
    notifyListeners();
  }

  /// 切换声音启用状态
  Future<void> toggleSound(SoundType type) async {
    final config = _soundConfigs[type];
    if (config == null) return;
    
    final newConfig = config.copyWith(isEnabled: !config.isEnabled);
    _soundConfigs[type] = newConfig;
    
    final engine = _engineManager.getEngine(type);
    
    if (newConfig.isEnabled) {
      // 启用声音
      if (engine.state == AudioPlaybackState.idle) {
        final assets = newConfig.audioAssets;
        if (assets.isNotEmpty) {
          await engine.loadAudio(assets[0]);
        }
      }
      await engine.fadeIn();
    } else {
      // 禁用声音
      await engine.fadeOut();
    }
    
    notifyListeners();
  }

  /// 设置基础音量
  Future<void> setBaseVolume(SoundType type, double volume) async {
    final config = _soundConfigs[type];
    if (config == null) return;
    
    _soundConfigs[type] = config.copyWith(baseVolume: volume);
    
    final engine = _engineManager.getEngine(type);
    await engine.setBaseVolume(volume);
    
    notifyListeners();
  }

  /// 设置触摸响应开关
  void setTouchResponse(bool enabled) {
    _enableTouchResponse = enabled;
    notifyListeners();
  }

  /// 切换触摸响应
  void toggleTouchResponse() {
    _enableTouchResponse = !_enableTouchResponse;
    notifyListeners();
  }

  /// 获取指定类型的音频引擎状态
  AudioPlaybackState? getEngineState(SoundType type) {
    return _engineManager.getEngine(type).state;
  }

  /// 获取指定类型的当前效果
  AudioEffects? getCurrentEffects(SoundType type) {
    return _engineManager.getEngine(type).currentEffects;
  }

  @override
  void dispose() {
    _engineManager.disposeAll();
    super.dispose();
  }
}
