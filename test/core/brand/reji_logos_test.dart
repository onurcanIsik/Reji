import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/brand/reji_logos.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final path in RejiLogos.all) {
    test('$path is bundled', () async {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
    });
  }
}
