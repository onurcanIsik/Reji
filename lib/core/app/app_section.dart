import '../constants/app_strings.dart';

enum AppSection {
  projects(AppStrings.projects),
  apps(AppStrings.apps),
  settings(AppStrings.settings);

  const AppSection(this.label);

  final String label;
}
