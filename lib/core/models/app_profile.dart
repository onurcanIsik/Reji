import 'package:equatable/equatable.dart';

import 'timeline.dart';
import 'video_brief.dart';

class AppProfile extends Equatable {
  const AppProfile({
    required this.id,
    required this.project,
    this.font = 'Inter',
    this.sloganTr = '',
    this.sloganEn = '',
    this.media = const [],
  });

  final int id;
  final AppProject project;

  /// For the headlines of the store images.
  final String font;
  final String sloganTr;
  final String sloganEn;

  /// Recordings and pictures of its projects, newest first.
  final List<MediaItem> media;

  String get name => project.name;

  AppProfile copyWith({
    int? id,
    AppProject? project,
    String? font,
    String? sloganTr,
    String? sloganEn,
  }) => AppProfile(
    id: id ?? this.id,
    project: project ?? this.project,
    font: font ?? this.font,
    sloganTr: sloganTr ?? this.sloganTr,
    sloganEn: sloganEn ?? this.sloganEn,
    media: media,
  );

  @override
  List<Object?> get props => [id, project, font, sloganTr, sloganEn, media];
}
