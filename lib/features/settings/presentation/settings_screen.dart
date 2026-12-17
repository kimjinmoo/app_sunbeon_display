import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../display_board/presentation/display_board_view_model.dart';

/// Display board settings screen for store title, announcement, and theme.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _announcementCtrl;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _announcementCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _announcementCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    if (!_initialized) {
      _titleCtrl.text = ui.storeTitle;
      _announcementCtrl.text = ui.announcement;
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('순번표시하기 설정')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: SwitchListTile.adaptive(
              title: const Text('어두운 전광판 테마 (고대비 Dark)'),
              value: ui.isDarkMode,
              onChanged: (v) => ref
                  .read(displayBoardViewModelProvider.notifier)
                  .updateSettings(isDarkMode: v),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: '상단 매장/안내 타이틀',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _announcementCtrl,
                    decoration: const InputDecoration(
                      labelText: '하단 안내 문구',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(displayBoardViewModelProvider.notifier)
                          .updateSettings(
                            storeTitle: _titleCtrl.text.trim(),
                            announcement: _announcementCtrl.text.trim(),
                          );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('전광판 설정을 저장했습니다.')),
                      );
                    },
                    child: const Text('저장'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
