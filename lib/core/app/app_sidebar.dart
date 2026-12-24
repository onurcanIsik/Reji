import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/claude/repo/claude_provider.dart';
import '../../features/claude/repo/claude_state.dart';
import '../../features/claude/services/i_claude_service.dart';
import '../brand/reji_logos.dart';
import '../constants/app_names.dart';
import '../l10n/l10n.dart';
import '../theme/reji_theme.dart';
import '../widgets/status_dot.dart';
import 'app_section.dart';
import 'nav_icon.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppSection selected;
  final ValueChanged<AppSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      width: RejiSize.sidebar,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 19, 0, 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                RejiLogos.horizontalOnDark,
                width: 86,
                filterQuality: FilterQuality.medium,
                semanticLabel: AppNames.reji,
              ),
            ),
          ),
          for (final section in AppSection.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _NavRow(
                section: section,
                selected: section == selected,
                onTap: () => onSelected(section),
              ),
            ),
          const Spacer(),
          Divider(height: 1, color: c.line),
          const _ClaudeStatus(),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final AppSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final color = selected ? c.text : c.textSoft;
    final radius = BorderRadius.circular(RejiRadius.control);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.selected : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: RejiSize.navRow,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                spacing: 10,
                children: [
                  NavIcon(section, color: color),
                  Expanded(
                    child: Text(
                      section.label(context.l10n),
                      style: RejiText.bodyStrong.copyWith(color: color),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClaudeStatus extends ConsumerWidget {
  const _ClaudeStatus();

  static String _lastActivity(int minutes, AppLocalizations l10n) =>
      switch (minutes) {
        0 => l10n.activityNow,
        < 60 => l10n.activityMinutes(minutes),
        _ => l10n.activityHours(minutes ~/ 60),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.reji;
    final claude = ref.watch(claudeProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 13, 10, 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: RejiSpace.sm,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: StatusDot(switch (claude) {
              ClaudeState(running: Set(isNotEmpty: true)) => c.working,
              ClaudeState(setup: ClaudeSetup.ready) => c.accent,
              _ => c.idle,
            }),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claude.running.isNotEmpty
                      ? l10n.claudeWorking
                      : switch (claude.setup) {
                          ClaudeSetup.checking => l10n.claudeChecking,
                          ClaudeSetup.ready => l10n.claudeReady,
                          ClaudeSetup.noClaude => l10n.claudeMissing,
                          ClaudeSetup.noBridge => l10n.bridgeMissing,
                        },
                  style: RejiText.bodyStrong,
                ),
                Text(switch (claude) {
                  ClaudeState(isPortTaken: true) => l10n.portTaken,
                  ClaudeState(minutesSinceCall: final minutes?) =>
                    _lastActivity(minutes, l10n),
                  _ => l10n.noActivity,
                }, style: RejiText.caption.copyWith(color: c.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
