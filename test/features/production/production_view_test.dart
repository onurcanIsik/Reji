import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/models/project.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/claude/repo/claude_provider.dart';
import 'package:reji/features/edit/view/edit_view.dart';
import 'package:reji/features/production/view/production_view.dart';
import 'package:reji_core/reji_core.dart';

import '../../helpers/fake_claude.dart';
import '../../helpers/fake_recorder.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

void main() {
  testWidgets('stops recording and adds messages', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = RejiSize.minWindow;
    addTearDown(tester.view.reset);
    final storage = await sampleStorage();
    tester.useSystemLanguage('tr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageOverride(storage),
          FakeClaude().asOverride,
          FakeRecorder().asOverride,
        ],
        child: testApp(
          const ProductionView(
            project: Project(
              id: 1,
              title: 'Tanıtım',
              app: 'Damla',
              language: VideoLanguage.tr,
              status: ProjectStatus.recording,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Claude seni bekliyor'), findsOneWidget);

    await tester.tap(find.text('Başlat'));
    await tester.pumpAndSettle();
    expect(find.text('Claude çalışıyor'), findsOneWidget);

    await tester.tap(find.text('Durdur'));
    await tester.pumpAndSettle();
    expect(find.text('Durduruldu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Koyu temayı da çek');
    await tester.tap(find.text('Gönder'));
    await tester.pumpAndSettle();
    expect(find.text('Koyu temayı da çek'), findsOneWidget);
    expect(find.text('sen'), findsOneWidget);
    expect(find.text('Claude çalışıyor'), findsOneWidget);

    final element = tester.element(find.byType(ProductionView));
    final handled = ProviderScope.containerOf(element)
        .read(claudeProvider.notifier)
        .handle(Bridge.callPath, {
          'tool': BridgeTool.addClip,
          'arguments': {
            'project_id': 1,
            'track': 'text',
            'text': 'Merhaba',
            'start': 0,
            'end': 2,
          },
        });
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(EditView), findsOneWidget);
    expect(find.text('Merhaba'), findsNothing);
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect((await handled).$1, 200);
    expect(find.text('Merhaba'), findsWidgets);
  });
}
