import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/utils/paths.dart';

void main() {
  test('turns Turkish titles into file names', () {
    expect(fileSlug('Mağaza görselleri'), 'magaza-gorselleri');
    expect(fileSlug('İLK IŞIK: 2!'), 'ilk-isik-2');
    expect(fileSlug('***'), '');
  });

  test('shortens the home folder', () {
    expect(displayPath('/Users/me/Movies'), '~/Movies');
    expect(displayPath('/Volumes/Disk'), '/Volumes/Disk');
  });
}
