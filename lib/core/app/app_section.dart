import '../l10n/l10n.dart';

enum AppSection {
  projects,
  storeShots,
  apps,
  settings;

  String label(AppLocalizations l10n) => switch (this) {
    projects => l10n.projects,
    storeShots => l10n.shotsTitle,
    apps => l10n.apps,
    settings => l10n.settings,
  };
}
