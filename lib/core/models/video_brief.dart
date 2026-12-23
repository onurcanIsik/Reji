import 'package:equatable/equatable.dart';

import '../constants/model_strings.dart';

enum VideoOutput {
  reel(ModelStrings.reel),
  storeShots(ModelStrings.storeShots),
  both(ModelStrings.reelAndShots);

  const VideoOutput(this.label);

  final String label;
}

enum VideoLanguage {
  tr(ModelStrings.turkishCode),
  en(ModelStrings.englishCode),
  both(ModelStrings.bothLanguages);

  const VideoLanguage(this.label);

  final String label;
}

enum Narration {
  voice(ModelStrings.voice),
  textOnly(ModelStrings.textOnly);

  const Narration(this.label);

  final String label;
}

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

  String get summary => ModelStrings.flutterProjectOn(platforms);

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
