import 'package:flutter/foundation.dart';

import '../audio/sound_type.dart';
import '../models/sound_config.dart';
import '../models/touch_data.dart';
import '../services/asmr_audio_service.dart';
import '../services/touch_service.dart';

/// ASMR 应用状态
class ASMRState {
  /// 是否已初始化
  final bool isInitialized;
  
  /// 是否正在播放
  final bool isPlaying;
  
  /// 当前场景
  final ScenePreset? currentScene;
  
  /// 活跃触摸点数量
  final int activeTouchCount;
  
  /// 当前压力值
  final double currentPressure;
  
  /// 触摸位置 (归一化)
  final double touchX;
  final double touchY;
  
  /// 是否启用触摸响应
  final bool enableTouchResponse;
  
  /// 启用的声音类型
  final List<SoundType> enabledSounds;

  const ASMRState({
    this.isInitialized = false,
    this.isPlaying = false,
    this.currentScene,
    this.activeTouchCount = 0,
    this.currentPressure = 0.0,
    this.touchX = 0.5,
    this.touchY = 0.5,
    this.enableTouchResponse = true,
    this.enabledSounds = const [],
  });

  ASMRState copyWith({
    bool? isInitialized,
    bool? isPlaying,
    ScenePreset? currentScene,
    int? activeTouchCount,
    double? currentPressure,
    double? touchX,
    double? touchY,
    bool? enableTouchResponse,
    List<SoundType>? enabledSounds,
  }) {
    return ASMRState(
      isInitialized: isInitialized ?? this.isInitialized,
      isPlaying: isPlaying ?? this.isPlaying,
      currentScene: currentScene ?? this.currentScene,
      activeTouchCount: activeTouchCount ?? this.activeTouchCount,
      currentPressure: currentPressure ?? this.currentPressure,
      touchX: touchX ?? this.touchX,
      touchY: touchY ?? this.touchY,
      enableTouchResponse: enableTouchResponse ?? this.enableTouchResponse,
      enabledSounds: enabledSounds ?? this.enabledSounds,
    );
  }
}

/// ASMR Provider - 应用状态管理
/// 协调 TouchService 和 ASMRAudioService
class ASMRProvider extends ChangeNotifier {
  // 服务
  final TouchService _touchService = TouchService();
  final ASMRAudioService _audioService = ASMRAudioService();

  // 状态
  ASMRState _state = const ASMRState();

  // Getters
  ASMRState get state => _state;
  TouchService get touchService => _touchService;
  ASMRAudioService get audioService => _audioService;

  // 便捷访问
  bool get isInitialized => _state.isInitialized;
  bool get isPlaying => _state.isPlaying;
  ScenePreset? get currentScene => _state.currentScene;
  bool get hasTouch => _touchService.hasTouch;
  MultiTouchData get multiTouchData => _touchService.multiTouchData;
  TouchData? get primaryTouch => _touchService.primaryTouch;
  TrackpadInfo get trackpadInfo => _touchService.trackpadInfo;

  /// 初始化应用
  Future<void> initialize() async {
    // 初始化触摸服务
    await _touchService.initialize();
    
    // 监听触摸变化
    _touchService.addListener(_onTouchChanged);
    
    // 初始化音频服务
    await _audioService.initialize();
    
    // 监听音频服务变化
    _audioService.addListener(_onAudioChanged);
    
    // 加载默认场景
    await loadScene(ScenePreset.rainyNight);
    
    _state = _state.copyWith(isInitialized: true);
    notifyListeners();
  }

  /// 触摸数据变化回调
  void _onTouchChanged() {
    // 更新状态
    final touchData = _touchService.multiTouchData;
    final primaryTouch = _touchService.primaryTouch;
    
    _state = _state.copyWith(
      activeTouchCount: touchData.count,
      currentPressure: touchData.averagePressure,
      touchX: primaryTouch?.normalizedX ?? 0.5,
      touchY: primaryTouch?.normalizedY ?? 0.5,
    );
    
    // 将触摸数据传递给音频服务
    _audioService.onTouchUpdate(touchData);
    
    notifyListeners();
  }

  /// 音频状态变化回调
  void _onAudioChanged() {
    _state = _state.copyWith(
      isPlaying: _audioService.isPlaying,
      currentScene: _audioService.currentScene,
    );
    notifyListeners();
  }

  /// 加载场景
  Future<void> loadScene(ScenePreset scene) async {
    await _audioService.loadScene(scene);
    _state = _state.copyWith(currentScene: scene);
    notifyListeners();
  }

  /// 开始播放
  Future<void> play() async {
    await _audioService.play();
  }

  /// 暂停播放
  Future<void> pause() async {
    await _audioService.pause();
  }

  /// 切换播放/暂停
  Future<void> togglePlay() async {
    if (_state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// 切换触摸响应
  void toggleTouchResponse() {
    _audioService.toggleTouchResponse();
    _state = _state.copyWith(enableTouchResponse: _audioService.enableTouchResponse);
    notifyListeners();
  }

  /// 设置触摸响应
  void setTouchResponse(bool enabled) {
    _audioService.setTouchResponse(enabled);
    _state = _state.copyWith(enableTouchResponse: enabled);
    notifyListeners();
  }

  /// 切换声音
  Future<void> toggleSound(SoundType type) async {
    await _audioService.toggleSound(type);
    notifyListeners();
  }

  /// 设置音量
  Future<void> setVolume(SoundType type, double volume) async {
    await _audioService.setBaseVolume(type, volume);
    notifyListeners();
  }

  /// 获取指定类型的当前效果
  AudioEffects? getCurrentEffects(SoundType type) {
    return _audioService.getCurrentEffects(type);
  }

  /// 获取指定类型的配置
  SoundConfig? getSoundConfig(SoundType type) {
    return _audioService.soundConfigs[type];
  }

  @override
  void dispose() {
    _touchService.removeListener(_onTouchChanged);
    _audioService.removeListener(_onAudioChanged);
    _touchService.dispose();
    _audioService.dispose();
    super.dispose();
  }
}
