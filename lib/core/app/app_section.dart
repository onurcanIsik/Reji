import '../l10n/l10n.dart';

enum AppSection {
  projects,
  apps,
  settings;

  String label(AppLocalizations l10n) => switch (this) {
    projects => l10n.projects,
    apps => l10n.apps,
    settings => l10n.settings,
  };
}
