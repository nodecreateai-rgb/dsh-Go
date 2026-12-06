// 伙伴小屋's fixed place in the conversations drawer: under the search bar, above
// every list and filter, so she is one tap away whichever workspace or host is
// showing, and even with no host at all. It goes by her name, on the list's
// text line, and keeps its right side for what she has in hand: the next thing
// she'll remind you of, else that she's always here.

import 'dart:async';

import 'package:dsh_client/companion.dart' show CompanionTaskStore;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../companion/companion_float.dart';
import '../../companion/companion_memory.dart';
import '../../companion/companion_residency.dart';
import '../../companion/companion_state.dart';
import '../../l10n/l10n.dart';
import '../common/status_dot.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// When her next reminder is due (epoch ms), or null. Only read once she has a
/// pack: the drawer never creates her memory for someone who never met her.
final companionNextReminderProvider = FutureProvider.autoDispose<int?>((ref) async {
  if (await ref.watch(companionPackNameProvider.future) == null) return null;
  final root = '${(await getApplicationSupportDirectory()).path}/companion';
  final memory = await ref.watch(companionMemoryOwnerProvider(root).future);
  // Her memory says when a reminder is added, changed or done.
  memory.addListener(ref.invalidateSelf);
  ref.onDispose(() => memory.removeListener(ref.invalidateSelf));
  final now = DateTime.now().millisecondsSinceEpoch;
  final next = memory.store.nextReminderAt(now);
  // Due passes by itself: look again then.
  if (next != null) {
    final timer = Timer(Duration(milliseconds: next - now + 1000), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return next;
});

class CompanionDrawerRow extends ConsumerWidget {
  const CompanionDrawerRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = DshColors.of(context);
    // What she's called: the name you gave her, else her pack's own.
    final name = ref.watch(companionNameProvider) ?? ref.watch(companionPackNameProvider).value;
    final status = ref.watch(companionResidencyProvider);
    final here = status.available && status.enabled && status.running;
    final reminder = ref.watch(companionNextReminderProvider).value;
    final title = name ?? l10n.companionTitle;
    final note = switch (reminder) {
      final due? => _reminderText(context, DateTime.fromMillisecondsSinceEpoch(due)),
      _ when here => l10n.companionDrawerHere,
      _ => null,
    };
    final shape = RoundedSuperellipseBorder(borderRadius: const BorderRadius.all(Radius.circular(9.5)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 4),
      child: Semantics(
        button: true,
        label: [title, ?note].join(l10n.shellSemanticsSeparator),
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 35),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: const ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3B82F6), Color(0xFF7C3AED)],
                        ),
                        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(7))),
                      ),
                      child: const SizedBox.square(
                        dimension: 22,
                        child: Icon(AppIcons.providers, size: 12.5, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.5,
                          height: 1.3,
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(width: 6),
                      if (reminder != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(AppIcons.reminder, size: 12.5, color: colors.textTertiary),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: StatusDot(tone: StatusTone.ok, size: 5),
                        ),
                      Text(
                        note,
                        maxLines: 1,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          color: colors.textTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(width: 3),
                    Icon(AppIcons.disclosure, size: 12.5, color: colors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 「19:00 提醒你」 today, 「明天 9:00」, then the date.
  static String _reminderText(BuildContext context, DateTime due) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(due), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));
    final days = DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return switch (days) {
      0 => l10n.companionDrawerReminderToday(time),
      1 => l10n.companionDrawerReminderTomorrow(time),
      _ => l10n.companionDrawerReminderLater(l10n.monthDay(due)),
    };
  }
}
