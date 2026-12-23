import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:file_selector/file_selector.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/new_video_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/video_brief.dart';

class NewVideoRepo {
  const NewVideoRepo();

  static const _platforms = {
    'ios': 'iOS',
    'android': 'Android',
    'macos': 'macOS',
    'windows': 'Windows',
    'linux': 'Linux',
    'web': 'Web',
  };

  static const _iconPaths = [
    'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png',
    'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png',
    'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
  ];

  Future<String?> pickFolder() =>
      getDirectoryPath(confirmButtonText: AppStrings.select);

  Future<Either<Failure, AppProject>> inspect(String path) async {
    try {
      final pubspec = File('$path/pubspec.yaml');
      if (!pubspec.existsSync()) return const Left(_notFlutter);

      final content = pubspec.readAsStringSync();
      final name = RegExp(
        r'^name:\s*([a-z0-9_]+)',
        multiLine: true,
      ).firstMatch(content)?.group(1);
      final usesFlutter = RegExp(
        r'^\s+sdk:\s*flutter\s*$',
        multiLine: true,
      ).hasMatch(content);
      if (name == null || !usesFlutter) return const Left(_notFlutter);

      return Right(
        AppProject(
          path: path,
          name: _displayName(name),
          platforms: [
            for (final MapEntry(:key, :value) in _platforms.entries)
              if (Directory('$path/$key').existsSync()) value,
          ],
          iconPath: _iconPaths
              .map((icon) => '$path/$icon')
              .where((icon) => File(icon).existsSync())
              .firstOrNull,
        ),
      );
    } on FileSystemException {
      return const Left(ProjectFailure(NewVideoStrings.unreadableFolder));
    }
  }

  static const _notFlutter = ProjectFailure(NewVideoStrings.notFlutter);

  String _displayName(String name) => name
      .split('_')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}
