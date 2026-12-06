// The drawer's status filters (全部 / 运行中 / 待确认 /
// 未读) as quiet capsules, and the list's options key.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../state/drawer_view_state.dart';
import '../../../state/session_attention_state.dart';
import '../../common/read_list_status.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';

/// One row of filter capsules, the first one's edge on the drawer's 10 line.
/// Scrolls sideways when a large text size needs it. Hidden while the list is
/// empty and nothing is filtered.
class DrawerFilterBar extends ConsumerWidget {
  const DrawerFilterBar({super.key});

  /// Gap between capsules.
  static const gap = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(drawerFilterProvider);
    final scope = ref.watch(drawerScopeProvider);
    if (scope == null || (scope.sessions.isEmpty && filter == DrawerFilter.all)) {
      return const SizedBox(width: double.infinity);
    }
    late final listed = {for (final s in scope.sessions) s.sessionId};
    final pending = scope.readOnly
        ? 0
        : ref.watch(pendingInteractionsProvider).keys.where((id) => listed.contains(id)).length;
    final unread = scope.readOnly ? 0 : ref.watch(unreadSessionIdsProvider).where((id) => listed.contains(id)).length;
    String label(DrawerFilter f) => switch (f) {
      _ when f == filter && scope.readOnly => readListHeading(f.label, scope.status),
      DrawerFilter.pending when pending > 0 => '${f.label} $pending',
      DrawerFilter.unread when unread > 0 => '${f.label} $unread',
      _ => f.label,
    };
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    // Unified recessed segmented tab track (Raycast / Linear / iOS precision).
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: dark ? const Color(0xFF151923) : const Color(0xFFEEEFF5),
          shape: RoundedSuperellipseBorder(
            borderRadius: const BorderRadius.all(Radius.circular(9.5)),
            side: BorderSide(
              color: dark ? Colors.white.withValues(alpha: 0.06) : scheme.onSurface.withValues(alpha: 0.05),
              width: 0.5,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Row(
            children: [
              for (final f in DrawerFilter.values)
                Expanded(
                  child: Semantics(
                    label: l10n.shellFilterLabel(label(f)),
                    selected: f == filter,
                    excludeSemantics: true,
                    button: true,
                    onTap: () => ref.read(drawerFilterProvider.notifier).set(f),
                    child: Material(
                      type: MaterialType.transparency,
                      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(7.5)),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => ref.read(drawerFilterProvider.notifier).set(f),
                        customBorder: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(7.5)),
                        child: AnimatedContainer(
                          duration: AppMotion.of(context, AppMotion.quick),
                          curve: AppMotion.std,
                          height: 26,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: ShapeDecoration(
                            color: f == filter
                                ? (dark ? const Color(0xFF242A3A) : const Color(0xFFFFFFFF))
                                : Colors.transparent,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: const BorderRadius.all(Radius.circular(7.5)),
                              side: f == filter
                                  ? BorderSide(
                                      color: dark
                                          ? Colors.white.withValues(alpha: 0.09)
                                          : scheme.onSurface.withValues(alpha: 0.06),
                                      width: 0.5,
                                    )
                                  : BorderSide.none,
                            ),
                            shadows: f == filter
                                ? [
                                    BoxShadow(
                                      color: scheme.shadow.withValues(alpha: dark ? 0.22 : 0.055),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ]
                                : const [],
                          ),
                          child: Text(
                            label(f),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 11.5,
                              fontWeight: f == filter ? FontWeight.w600 : FontWeight.w500,
                              color: f == filter ? scheme.onSurface : DshColors.of(context).textTertiary,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 「对话列表」 options: a round key at the end of the workspace row, its
/// visible circle ending on the 10 line.
class DrawerViewButton extends StatelessWidget {
  const DrawerViewButton({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Visible squircle and tap target (compact, aligned with the workspace row).
  static const size = 30.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const shape = RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(8.5)));
    return Tooltip(
      message: l10n.shellChatList,
      child: Semantics(
        button: true,
        label: l10n.shellChatList,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: SizedBox.square(
              dimension: size,
              child: Icon(AppIcons.more, size: 16, color: DshColors.of(context).textTertiary),
            ),
          ),
        ),
      ),
    );
  }
}
