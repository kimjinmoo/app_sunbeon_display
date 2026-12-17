import 'package:material_ui/material_ui.dart';

/// Placeholder display board settings screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('전광판 설정')),
      body: const Center(child: Text('화면 테마 · 사운드/TTS · 공지 티커 · 창구 필터 설정 준비')),
    );
  }
}
