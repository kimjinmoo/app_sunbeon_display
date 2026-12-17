import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_typography.dart';
import '../../display_board/presentation/display_board_view_model.dart';

/// Display board settings screen for store title, display name, counter filter,
/// chime sound, and theme.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _announcementCtrl;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _displayNameCtrl = TextEditingController();
    _announcementCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _displayNameCtrl.dispose();
    _announcementCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    if (!_initialized) {
      _titleCtrl.text = ui.storeTitle;
      _displayNameCtrl.text = ui.displayName;
      _announcementCtrl.text = ui.announcement;
      _initialized = true;
    }

    final counters = ui.snapshot.counters;

    return Scaffold(
      appBar: AppBar(title: const Text('순번표시하기 설정')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile.adaptive(
                  title: const Text('어두운 전광판 테마 (고대비 Dark)'),
                  value: ui.isDarkMode,
                  onChanged: (v) => ref
                      .read(displayBoardViewModelProvider.notifier)
                      .updateSettings(isDarkMode: v),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('순번 호출 알림음'),
                  subtitle: const Text('새 순번이 호출될 때 알림음을 울립니다.'),
                  value: ui.soundEnabled,
                  onChanged: (v) => ref
                      .read(displayBoardViewModelProvider.notifier)
                      .updateSettings(soundEnabled: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    '표시 창구 선택 (1:N 다중 전광판)',
                    style: AppTypography.headerTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '전체 창구 또는 특정 창구 호출만 선택해 표시할 수 있습니다.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('전체 창구'),
                        selected:
                            ui.counterFilterId == null ||
                            ui.counterFilterId!.isEmpty,
                        onSelected: (_) => ref
                            .read(displayBoardViewModelProvider.notifier)
                            .updateSettings(clearCounterFilter: true),
                      ),
                      for (final c in counters)
                        ChoiceChip(
                          label: Text(c.name),
                          selected: ui.counterFilterId == c.id,
                          onSelected: (_) => ref
                              .read(displayBoardViewModelProvider.notifier)
                              .updateSettings(counterFilterId: c.id),
                        ),
                    ],
                  ),
                ],
              ),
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
                    controller: _displayNameCtrl,
                    decoration: const InputDecoration(
                      labelText: '이 전광판 단말 이름 (순번관리하기에 표시)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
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
                            displayName: _displayNameCtrl.text.trim(),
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
