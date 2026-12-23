import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/settings/repo/settings_provider.dart';
import 'package:reji/features/settings/repo/settings_repo.dart';
import 'package:reji/features/settings/view/settings_view.dart';

import '../../helpers/fake_studio.dart';
import '../../helpers/test_storage.dart';

class _FixedFolderRepo extends SettingsRepo {
  _FixedFolderRepo(super.storage);

  @override
  Future<String?> pickFolder() async => '/Users/me/Desktop/Videolar';
}

void main() {
  testWidgets('copies the command and changes settings', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(980, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          settingsRepoProvider.overrideWithValue(
            _FixedFolderRepo(memoryStorage()),
          ),
        ],
        child: MaterialApp(
          theme: buildRejiTheme(),
          home: const Scaffold(body: SettingsView()),
        ),
      ),
    );

    await tester.tap(find.text('Kopyala'));
    await tester.pumpAndSettle();
    expect(copied, SettingsRepo.mcpCommand);
    expect(find.text('Kopyalandı'), findsOneWidget);

    final review = find.byType(Switch).last;
    expect(tester.widget<Switch>(review).value, isFalse);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(review).value, isTrue);

    await tester.tap(find.text('Değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('~/Desktop/Videolar'), findsOneWidget);
  });

  test('matches the version in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: ${SettingsRepo.version}+'));
  });
}
