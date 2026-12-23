import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/core/widgets/claude_pointer.dart';
import 'package:reji/features/claude/repo/claude_state.dart';
import 'package:reji/features/claude/services/i_claude_service.dart';
import 'package:reji/features/production/widgets/live_work.dart';

void main() {
  ClaudeAction action(
    ClaudeWork work, {
    String target = '',
    String code = '',
    bool isDone = false,
  }) => ClaudeAction(
    id: '$work$target',
    work: work,
    target: target,
    code: code,
    startedAt: DateTime.now(),
    endedAt: isDone ? DateTime.now() : null,
  );

  Future<void> pump(WidgetTester tester, List<ClaudeAction> actions) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildRejiTheme(),
          home: Center(child: LiveWork(actions)),
        ),
      );

  testWidgets('types the code and points at the current work', (tester) async {
    await pump(tester, const []);
    expect(find.text('Sıradaki adımı düşünüyor'), findsOneWidget);

    const code = 'void main() {\n  runApp(const DemoApp());\n}';
    await pump(tester, [
      action(ClaudeWork.edit, target: 'reji_demo.dart', code: code),
    ]);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('reji_demo.dart yazılıyor'), findsOneWidget);
    expect(find.text(code), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text(code), findsOneWidget);
    final writing = tester.getTopLeft(find.byType(ClaudePointer));

    await pump(tester, [
      action(
        ClaudeWork.edit,
        target: 'reji_demo.dart',
        code: code,
        isDone: true,
      ),
      action(ClaudeWork.build),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('reji_demo.dart yazıldı'), findsOneWidget);
    final row = tester.getRect(find.text('App derleniyor'));
    final pointer = tester.getTopLeft(find.byType(ClaudePointer));
    expect(pointer.dy, lessThan(writing.dy));
    expect(pointer.dy, closeTo(row.center.dy, 10));
  });
}
