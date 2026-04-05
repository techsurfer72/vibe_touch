import 'package:flutter/material.dart';
import 'package:audio_session/audio_session.dart';

import 'ui/screens/asmr_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 配置音频会话
  await _configureAudioSession();
  
  runApp(const VibeTouchApp());
}

/// 配置音频会话，优化音频体验
Future<void> _configureAudioSession() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration(
    avAudioSessionCategory: AVAudioSessionCategory.ambient,
    avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
    androidAudioAttributes: AndroidAudioAttributes(
      contentType: AndroidAudioContentType.music,
      flags: AndroidAudioFlags.none,
      usage: AndroidAudioUsage.media,
    ),
    androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
    androidWillPauseWhenDucked: true,
  ));
}

class VibeTouchApp extends StatelessWidget {
  const VibeTouchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vibe Touch - ASMR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B8DD6),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
        fontFamily: '.SF Pro Text',
      ),
      home: const ASMRScreen(),
    );
  }
}
