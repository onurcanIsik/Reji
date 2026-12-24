import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/l10n/l10n.dart';
import 'package:reji/core/l10n/labels.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';

import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

Map<String, String> _texts(File file) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>).entries)
    if (!key.startsWith('@')) key: value as String,
};

Set<String> _placeholders(String text) => {
  for (final match in RegExp(r'\{(\w+)[},]').allMatches(text)) match.group(1)!,
};

void main() {
  final english = _texts(File('lib/l10n/app_en.arb'));
  final files = Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'));

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final texts = _texts(file);

    test('$name has every text', () {
      expect(texts.keys, unorderedEquals(english.keys));
      expect(texts.values, everyElement(isNotEmpty));
    });

    test('$name uses the same placeholders', () {
      for (final key in english.keys) {
        expect(
          _placeholders(texts[key]!),
          _placeholders(english[key]!),
          reason: key,
        );
      }
    });
  }

  test('writes numbers and lists the way each language does', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(tr.percent(50), '%50');
    expect(en.percent(50), '50%');
    expect(tr.seconds(1.5), '1,5 sn');
    expect(en.seconds(1.5), '1.5 s');
    expect(en.appsProjectCount(1), '1 project');
    expect(en.appsProjectCount(2), '2 projects');

    const app = AppProject(
      path: '',
      name: '',
      platforms: ['iOS', 'macOS', 'Android'],
    );
    expect(app.summary(tr), 'Flutter projesi, iOS, macOS ve Android');
    expect(app.summary(en), 'Flutter project, iOS, macOS and Android');
  });

  Future<void> pump(
    WidgetTester tester,
    StorageService storage, {
    Size size = RejiSize.minContent,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          storageOverride(storage),
          FakeRecorder().asOverride,
        ],
        child: const RejiApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (system, projects) in const [
    ('tr', 'Projeler'),
    ('en', 'Projects'),
    ('de', 'Projects'),
  ]) {
    testWidgets('a Mac in "$system" opens with "$projects"', (tester) async {
      tester.useSystemLanguage(system);
      await pump(tester, memoryStorage());
      expect(find.text(projects), findsWidgets);
      expect(L10n.current.projects, projects);
    });
  }

  testWidgets('no English screen overflows', (tester) async {
    tester.useSystemLanguage('en');
    final storage = await sampleStorage();
    await addSampleEdit(storage);
    await pump(tester, storage);
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Store screenshots'));
    await tap(find.text('New screenshots'));
    await tap(find.text('Cancel'));
    await tap(find.text('Damla lansman'));
    expect(find.text('Add screenshot'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    await tap(find.text('My apps'));
    await tap(find.text('Ritim'));
    await tap(find.text('Projects'));
    await tap(find.text('New video'));
    await tap(find.text('Cancel'));
    await tap(find.text('Damla lansman'));
    await tap(find.text('Properties'));
    await tap(find.text('Export'));
    expect(find.text('Back to editor'), findsOneWidget);
  });

  testWidgets('the chosen language wins over the system and is kept', (
    tester,
  ) async {
    tester.useSystemLanguage('tr');
    final storage = memoryStorage();
    await pump(tester, storage, size: const Size(1200, 1400));
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sistem dili'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(find.text('Interface language'), findsOneWidget);
    expect(L10n.current.localeName, 'en');

    final rows = await (await storage.database).query(
      'settings',
      where: "key = 'language'",
    );
    expect(rows.single['value'], 'en');

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('System language').last);
    await tester.pumpAndSettle();
    expect(find.text('Arayüz dili'), findsOneWidget);
  });
}
