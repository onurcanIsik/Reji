import 'package:equatable/equatable.dart';

import '../../../core/failure.dart';
import '../../../core/models/video_brief.dart';

class NewVideoState extends Equatable {
  const NewVideoState({
    this.path,
    this.app,
    this.failure,
    this.output = VideoOutput.reel,
    this.language = VideoLanguage.both,
    this.narration = Narration.voice,
    this.note = '',
  });

  final String? path;
  final AppProject? app;
  final Failure? failure;
  final VideoOutput output;
  final VideoLanguage language;
  final Narration narration;
  final String note;

  /// Null until a project is recognized.
  VideoBrief? get brief => switch (app) {
    final app? => VideoBrief(
      app: app,
      output: output,
      language: language,
      narration: narration,
      note: note.trim(),
    ),
    null => null,
  };

  NewVideoState withProject(String path, {AppProject? app, Failure? failure}) =>
      NewVideoState(
        path: path,
        app: app,
        failure: failure,
        output: output,
        language: language,
        narration: narration,
        note: note,
      );

  NewVideoState copyWith({
    VideoOutput? output,
    VideoLanguage? language,
    Narration? narration,
    String? note,
  }) => NewVideoState(
    path: path,
    app: app,
    failure: failure,
    output: output ?? this.output,
    language: language ?? this.language,
    narration: narration ?? this.narration,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    path,
    app,
    failure,
    output,
    language,
    narration,
    note,
  ];
}
