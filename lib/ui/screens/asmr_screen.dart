import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../audio/sound_type.dart';
import '../../models/sound_config.dart';
import '../../providers/asmr_provider.dart';
import '../widgets/audio_info_panel.dart';
import '../widgets/sound_control_panel.dart';
import '../widgets/touch_visualizer.dart';

/// ASMR 主屏幕
class ASMRScreen extends StatelessWidget {
  const ASMRScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ASMRProvider(),
      child: const _ASMRScreenContent(),
    );
  }
}

class _ASMRScreenContent extends StatefulWidget {
  const _ASMRScreenContent();

  @override
  State<_ASMRScreenContent> createState() => _ASMRScreenContentState();
}

class _ASMRScreenContentState extends State<_ASMRScreenContent> {
  @override
  void initState() {
    super.initState();
    // 在帧绘制完成后初始化
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ASMRProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Consumer<ASMRProvider>(
        builder: (context, provider, child) {
          final state = provider.state;
          final trackpadInfo = provider.trackpadInfo;
          
          return SafeArea(
            child: Column(
              children: [
                // 顶部标题栏
                _buildHeader(context, provider),
                
                // 主内容区域
                Expanded(
                  child: Row(
                    children: [
                      // 左侧：触摸可视化区域
                      Expanded(
                        flex: 3,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TouchVisualizer(
                              width: trackpadInfo.width * 1.2,
                              height: trackpadInfo.height * 1.2,
                              activeTouches: provider.touchService.activeTouches,
                              primaryTouch: provider.primaryTouch,
                              currentPressure: state.currentPressure,
                              showSpatialIndicator: true,
                              stereoBalance: provider.primaryTouch?.stereoBalance ?? 0.0,
                            ),
                            const SizedBox(height: 16),
                            // 音频提示
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.info_outline, color: Colors.orange[300], size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    '当前使用静音测试音频，请替换为真实雨声',
                                    style: TextStyle(color: Colors.orange[300], fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // 右侧：控制面板
                      Expanded(
                        flex: 2,
                        child: Container(
                          margin: const EdgeInsets.only(right: 24, top: 16, bottom: 16),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                // 音频信息面板
                                AudioInfoPanel(
                                  isPlaying: state.isPlaying,
                                  hasTouch: provider.hasTouch,
                                  primaryTouch: provider.primaryTouch,
                                  currentPressure: state.currentPressure,
                                  activeTouchCount: state.activeTouchCount,
                                  enableTouchResponse: state.enableTouchResponse,
                                  soundConfigs: provider.audioService.soundConfigs,
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // 场景选择器
                                SceneSelector(
                                  currentScene: state.currentScene,
                                  availableScenes: ScenePreset.all,
                                  onSceneSelected: provider.loadScene,
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // 声音控制面板
                                SoundControlPanel(
                                  soundConfigs: provider.audioService.soundConfigs,
                                  onToggle: provider.toggleSound,
                                  onVolumeChange: provider.setVolume,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 底部状态栏
                _buildFooter(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ASMRProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[400]!, Colors.purple[400]!],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.spa,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          
          // 标题
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vibe Touch',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'ASMR 空间音频体验',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          
          const Spacer(),
          
          // 触摸响应开关
          Container(
            decoration: BoxDecoration(
              color: provider.state.enableTouchResponse 
                  ? Colors.green.withOpacity(0.1) 
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: provider.state.enableTouchResponse 
                    ? Colors.green.withOpacity(0.3) 
                    : Colors.red.withOpacity(0.3),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: provider.toggleTouchResponse,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        provider.state.enableTouchResponse 
                            ? Icons.fingerprint 
                            : Icons.fingerprint_outlined,
                        color: provider.state.enableTouchResponse 
                            ? Colors.green[300] 
                            : Colors.red[300],
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        provider.state.enableTouchResponse ? '触摸响应开启' : '触摸响应关闭',
                        style: TextStyle(
                          color: provider.state.enableTouchResponse 
                              ? Colors.green[300] 
                              : Colors.red[300],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // 播放控制按钮
          _buildPlayButton(provider),
        ],
      ),
    );
  }

  Widget _buildPlayButton(ASMRProvider provider) {
    final isPlaying = provider.state.isPlaying;
    
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPlaying 
              ? [Colors.orange[400]!, Colors.red[400]!]
              : [Colors.green[400]!, Colors.teal[400]!],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (isPlaying ? Colors.orange : Colors.green).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: provider.togglePlay,
          borderRadius: BorderRadius.circular(12),
          child: Icon(
            isPlaying ? Icons.pause : Icons.play_arrow,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, ASMRProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // 状态指示
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: provider.isInitialized 
                      ? Colors.green 
                      : Colors.orange,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (provider.isInitialized ? Colors.green : Colors.orange)
                          .withOpacity(0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                provider.isInitialized ? '系统就绪' : '初始化中...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          
          const Spacer(),
          
          // 帮助提示
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.white.withOpacity(0.4),
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                '触摸触摸板控制音频位置和强度',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
