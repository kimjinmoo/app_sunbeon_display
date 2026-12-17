import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sunbeon_display/app.dart';

void main() {
  testWidgets('DisplayBoardScreen renders initial scaffold', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SunbeonDisplayApp()));
    await tester.pumpAndSettle();

    expect(find.text('순번 안내 전광판'), findsOneWidget);
    expect(find.text('현재 호출 번호'), findsOneWidget);
    expect(find.text('000'), findsOneWidget);
  });
}
