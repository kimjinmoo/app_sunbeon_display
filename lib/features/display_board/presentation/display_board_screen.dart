import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Placeholder main display board screen for Phase 0 scaffold.
class DisplayBoardScreen extends StatelessWidget {
  const DisplayBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('순번 안내 전광판', style: AppTypography.headerTitle),
        actions: <Widget>[
          IconButton(
            tooltip: '연결 관리',
            onPressed: () => context.push('/connection'),
            icon: const Icon(Icons.link_rounded),
          ),
          IconButton(
            tooltip: '설정',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Text('현재 호출 번호', style: AppTypography.headerTitle),
                      const SizedBox(height: 16),
                      Text(
                        '000',
                        style: AppTypography.heroCallNumber.copyWith(
                          color: AppColors.callHighlight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '관리자 허브 연결 대기 중',
                        style: AppTypography.heroCounterGuide,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('현재 000번까지 발권', style: AppTypography.statusMetric),
                    Text('대기 0팀', style: AppTypography.statusMetric),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
