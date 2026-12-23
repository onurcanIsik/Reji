import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/claude/repo/claude_provider.dart';
import 'package:reji/features/claude/services/i_claude_service.dart';
import 'package:reji/features/edit/view/edit_view.dart';
import 'package:reji/features/edit/widgets/claude_cursor.dart';
import 'package:reji/features/edit/widgets/timeline_clip_view.dart';
import 'package:reji_core/reji_core.dart';

import '../../helpers/fake_claude.dart';
import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

void main() {
  late StorageService storage;
  late FakeClaude claude;
  final clips = find.byType(TimelineClipView);

  Future<void> pump(WidgetTester tester, {bool isEmpty = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = RejiSize.minWindow;
    addTearDown(tester.view.reset);
    storage = await sampleStorage();
    if (!isEmpty) await addSampleEdit(storage);
    claude = FakeClaude();
    tester.useSystemLanguage('tr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          storageOverride(storage),
          claude.asOverride,
          FakeRecorder().asOverride,
        ],
        child: testApp(const EditView(project: sampleProject)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<(int, Object?)> call(
    WidgetTester tester,
    String tool,
    Map<String, dynamic> arguments,
  ) =>
      ProviderScope.containerOf(tester.element(find.byType(EditView)))
          .read(claudeProvider.notifier)
          .handle(Bridge.callPath, {
            'tool': tool,
            'arguments': {'project_id': 1, ...arguments},
          });

  Future<List<Object?>> saved() async => [
    for (final row in await (await storage.database).query(
      'clips',
      orderBy: 'id',
    ))
      row['id'],
  ];

  Future<void> play(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Offset pointer(WidgetTester tester) => tester.getTopLeft(
    find.descendant(
      of: find.byType(ClaudeCursor),
      matching: find.byType(AnimatedOpacity),
    ),
  );

  testWidgets('splits, deletes and undoes', (tester) async {
    await pump(tester);
    expect(clips, findsNWidgets(3));

    await tester.tap(find.text('sohbet.mp4').last);
    final ruler = tester.getRect(find.byKey(const ValueKey('ruler')));
    await tester.tapAt(ruler.center);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Böl'));
    await tester.pumpAndSettle();
    expect(clips, findsNWidgets(4));
    expect(await saved(), hasLength(5));

    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    expect(clips, findsNWidgets(3));

    await tester.tap(find.byTooltip('Geri al'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Geri al'));
    await tester.pumpAndSettle();
    expect(clips, findsNWidgets(3));
    expect(await saved(), ['t1', 't2', 'v1', 'v2']);
  });

  testWidgets('seeks from the ruler and the transport buttons', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Sona git'));
    await tester.pump();
    expect(find.textContaining('00:15.0 / 00:15.0'), findsOneWidget);

    final ruler = tester.getTopLeft(find.byKey(const ValueKey('ruler')));
    await tester.tapAt(ruler + const Offset(1, 5));
    await tester.pump();
    expect(find.textContaining('00:00.0 /'), findsOneWidget);
  });

  testWidgets('shows details of the tapped clip', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Hook'));
    await tester.pump();
    await tester.tap(find.text('Özellikler'));
    await tester.pump();
    expect(find.text('Yazı, 00:00.6 - 00:04.6'), findsOneWidget);
  });

  testWidgets('shows the texts of the chosen language', (tester) async {
    await pump(tester);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Hook'), findsNothing);
    expect(find.text('Hook in English'), findsOneWidget);
  });

  testWidgets('sends a message about the selected clip', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Hook'));
    await tester.pump();
    await tester.tap(find.text("Hook'u kısalt"));
    await tester.tap(find.text('Gönder'));
    await tester.pumpAndSettle();
    expect(find.textContaining('(Seçili: Hook, 00:00.6'), findsOneWidget);
    expect(claude.requests, hasLength(1));
    expect(find.text('Claude çalışıyor'), findsOneWidget);
    claude.emit(const ClaudeActed('s1', ClaudeWork.shot, target: '01-su'));
    await tester.pumpAndSettle();
    expect(find.text('Mağaza görseli: 01-su'), findsOneWidget);
    claude.emit(const ClaudeActionEnded('s1'));
    await tester.pumpAndSettle();
    expect(find.text('Claude çalışıyor'), findsOneWidget);

    await tester.tap(find.text('Durdur'));
    await tester.pumpAndSettle();
    expect(claude.stopped, 1);
    expect(find.text('Claude çalışıyor'), findsNothing);
  });

  testWidgets('carries a recording to the timeline with the cursor', (
    tester,
  ) async {
    await pump(tester);
    var isDone = false;
    final answer = call(tester, BridgeTool.addClip, {
      'track': 'video',
      'media': 'giris.mp4',
      'start': 15,
      'end': 18,
    }).whenComplete(() => isDone = true);

    await play(tester, 500);
    expect(find.text('Claude: Klip ekliyor'), findsOneWidget);
    expect(clips, findsNWidgets(3));
    final row = tester.getRect(find.text('giris.mp4').first);
    expect(pointer(tester).dy, closeTo(row.center.dy, 20));

    await play(tester, 680);
    final ruler = tester.getRect(find.byKey(const ValueKey('ruler')));
    expect(pointer(tester).dy, greaterThan(ruler.bottom));
    expect(pointer(tester).dx, closeTo(ruler.right - 18, 3));
    expect(isDone, isFalse);

    await play(tester, 1000);
    expect((await answer).$1, 200);
    expect(clips, findsNWidgets(4));
    expect(find.text('Claude: Klip ekliyor'), findsNothing);

    await tester.tap(find.byTooltip('Geri al'));
    await tester.pumpAndSettle();
    expect(clips, findsNWidgets(3));
    expect(await saved(), hasLength(4));
  });

  testWidgets('plays parallel changes one after another', (tester) async {
    await pump(tester, isEmpty: true);
    expect(find.text('Kurgu henüz boş.'), findsOneWidget);
    final answers = [
      for (final (text, start) in [('Bir', 0), ('İki', 2)])
        call(tester, BridgeTool.addClip, {
          'track': 'text',
          'text': text,
          'start': start,
          'end': start + 2,
        }),
    ];
    await play(tester, 1500);
    expect(find.text('İki'), findsNothing);
    expect(find.text('Bir'), findsWidgets);
    await play(tester, 3000);
    expect((await Future.wait(answers)).map((answer) => answer.$1), [200, 200]);
    expect(clips, findsNWidgets(2));
  });

  testWidgets('keeps a clip deleted while Claude was changing it', (
    tester,
  ) async {
    await pump(tester);
    final answer = call(tester, BridgeTool.updateClip, {
      'clip_id': 't1',
      'end': 3,
    });
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Hook'));
    await tester.pump();
    await tester.tap(find.byTooltip('Sil'));
    await play(tester, 2000);
    await answer;
    expect(find.text('Hook'), findsNothing);
    expect(await saved(), ['t2', 'v1', 'v2']);
  });

  testWidgets('finishes when the editor closes during a change', (
    tester,
  ) async {
    await pump(tester);
    final answer = call(tester, BridgeTool.removeClip, {'clip_id': 'v1'});
    await tester.pump(const Duration(milliseconds: 100));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await play(tester, 2000);
    expect((await answer).$1, 200);
  });
}
