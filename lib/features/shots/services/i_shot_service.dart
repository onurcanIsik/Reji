import 'dart:ui' as ui;

import '../../../core/models/shot.dart';
import '../../../core/models/timeline.dart';

/// Pictures, fonts and files for store images. Failures are a
/// `ProgramException`.
abstract interface class IShotService {
  /// What a phone or an image shows. Null when it is missing.
  Future<ui.Image?> pictureOf(
    int projectId,
    ShotLayer layer,
    List<MediaItem> media,
  );

  Future<void> export(
    int projectId,
    Shot shot,
    ShotSize size,
    List<MediaItem> media,
    String output,
  );

  /// Copies a picture that the user picks into the project. Null when the user
  /// changes their mind.
  Future<String?> pickImage(int projectId);

  /// Families that the user added on this Mac, ready to use.
  Future<List<String>> loadFonts();

  /// Returns the family. Null when the user changes their mind.
  Future<String?> pickFont();
}
