import 'package:equatable/equatable.dart';

enum VideoOutput { reel, storeShots, both }

enum VideoLanguage {
  tr('TR'),
  en('EN'),
  both('TR + EN');

  const VideoLanguage(this.label);

  final String label;
}

enum Narration { voice, textOnly }

class AppProject extends Equatable {
  const AppProject({
    required this.path,
    required this.name,
    required this.platforms,
    this.iconPath,
  });

  final String path;
  final String name;
  final List<String> platforms;
  final String? iconPath;

  @override
  List<Object?> get props => [path, name, platforms, iconPath];
}

class VideoBrief extends Equatable {
  const VideoBrief({
    required this.app,
    required this.output,
    required this.language,
    required this.narration,
    required this.note,
  });

  final AppProject app;
  final VideoOutput output;
  final VideoLanguage language;
  final Narration narration;
  final String note;

  @override
  List<Object?> get props => [app, output, language, narration, note];
}
