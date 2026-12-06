// The one row anatomy of the list pages (automation, background jobs, skills,
// the phone app list and action log).

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../settings/index/spot_anchor.dart' show anchorSpot;
import '../settings/index/spots.dart' show SettingSpot;
import '../theme/theme.dart';
import 'app_sheet.dart' show groupTitleStyle;
import 'expand_reveal.dart';
import 'overview_card.dart' show OverviewChevron;

/// 列表页的行:
///
/// ```
/// │ ◌  主标题(一行)                 元信息 › │
/// │    副标题(一行)                          │
/// ```
///
/// - 左边 32 宽的图形位:默认 20 号线性图标、次要色,**不带底色**;也可以
///   放状态点、头像这类自定义图形([leading]);
/// - 单行最低 52、两行最低 64;左右可见内容离卡片边都是 16;
/// - 右侧放元信息文字([meta])或任意组件([trailing]),最后是可选的 ›。
class ListPageRow extends StatelessWidget {
  const ListPageRow({
    super.key,
    this.icon,
    this.leading,
    this.leadingWidth = glyphSlot,
    this.title,
    this.spot,
    this.titleStyle,
    this.titleNote,
    this.titleMaxLines = 1,
    this.subtitle,
    this.subtitleColor,
    this.subtitleMaxLines = 1,
    this.badge,
    this.value,
    this.meta,
    this.metaColor,
    this.trailing,
    this.trailingSemanticLabel,
    this.onTap,
    this.chevron,
    this.danger = false,
    this.iconColor,
  }) : assert(title != null || spot != null);

  final IconData? icon;

  /// Custom glyph (status dot, avatar); wins over [icon].
  final Widget? leading;

  /// Width of the glyph slot: 32, or 40 for app-style icons (plugins).
  final double leadingWidth;

  /// Defaults to [spot]'s title.
  final String? title;

  /// The row in the settings index (its anchor and, unless [title] says
  /// otherwise, its title).
  final SettingSpot? spot;

  /// Replaces the title style (monospace command lines).
  final TextStyle? titleStyle;

  /// A few words after the title, in the tertiary colour and cut first when
  /// the line is short (a search result's matching synonym).
  final String? titleNote;
  final int titleMaxLines;
  final String? subtitle;
  final Color? subtitleColor;
  final int subtitleMaxLines;

  /// Small widget right after the title (a tag).
  final Widget? badge;

  /// Right-aligned current value (a setting, a fact): body size, secondary
  /// colour.
  final String? value;

  /// Right-aligned secondary text (a time, a count): small, tertiary.
  final String? meta;
  final Color? metaColor;
  final Widget? trailing;

  /// Names a separate trailing control without merging it with the row action.
  final String? trailingSemanticLabel;
  final VoidCallback? onTap;

  /// Defaults to "has [onTap] and no [trailing]".
  final bool? chevron;
  final bool danger;
  final Color? iconColor;

  static const glyphSlot = 26.0;
  static const gap = 11.0;
  static const horizontal = 16.0;

  /// Right padding of a row ending in a switch or chevron: the scaled switch's
  /// track and the chevron's ink both end [horizontal] in, like a value or a capsule.
  static const trailingPad = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final colors = DshColors.of(context);
    final showChevron = chevron ?? (onTap != null && trailing == null);
    final two = subtitle != null && subtitle!.isNotEmpty;
    Widget? glyph = leading;
    if (glyph == null && icon != null) {
      final accent = iconColor ?? (danger ? colors.danger : null);
      final fg = accent ?? scheme.onSurfaceVariant;
      final fill = accent != null
          ? accent.withValues(alpha: dark ? 0.16 : 0.10)
          : (dark ? Colors.white.withValues(alpha: 0.075) : scheme.onSurface.withValues(alpha: 0.05));
      final rim = accent != null
          ? accent.withValues(alpha: 0.20)
          : (dark ? Colors.white.withValues(alpha: 0.09) : scheme.onSurface.withValues(alpha: 0.065));
      glyph = DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: RoundedSuperellipseBorder(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: rim, width: 0.5),
          ),
        ),
        child: SizedBox.square(
          dimension: glyphSlot,
          child: Icon(icon, size: 14.5, color: fg),
        ),
      );
    }
    final resolvedTitle = title ?? spot!.title(context.l10n);
    final resolvedTitleStyle =
        titleStyle ??
        theme.textTheme.bodyLarge?.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          height: 1.34,
          color: danger ? colors.danger : scheme.onSurface,
        );
    final note = titleNote;
    final titleText = note == null || note.isEmpty
        ? Text(resolvedTitle, maxLines: titleMaxLines, overflow: TextOverflow.ellipsis, style: resolvedTitleStyle)
        : Text.rich(
            TextSpan(
              text: resolvedTitle,
              children: [
                TextSpan(
                  text: ' · $note',
                  style: TextStyle(color: colors.textTertiary),
                ),
              ],
            ),
            maxLines: titleMaxLines,
            overflow: TextOverflow.ellipsis,
            style: resolvedTitleStyle,
          );
    Widget row(double maxValueWidth) => InkWell(
      onTap: onTap,
      splashFactory: rowSplash(context),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: two ? 54 : 44),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            6,
            showChevron || trailing is Switch ? trailingPad : horizontal,
            6,
          ),
          child: Row(
            children: [
              if (glyph != null) ...[
                SizedBox(
                  width: leadingWidth,
                  child: Center(child: glyph),
                ),
                const SizedBox(width: gap),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (badge case final badge?)
                      Row(
                        children: [
                          Flexible(child: titleText),
                          const SizedBox(width: 8),
                          badge,
                        ],
                      )
                    else
                      titleText,
                    if (two) ...[
                      const SizedBox(height: 1.5),
                      Text(
                        subtitle!,
                        maxLines: subtitleMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          color: subtitleColor ?? colors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (value case final value? when value.isNotEmpty) ...[
                const SizedBox(width: 10),
                // At most 45% of the row: a long value wraps instead of
                // squeezing the title; a short one hugs the right edge.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxValueWidth),
                  child: Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppType.tabular(
                      theme.textTheme.bodyMedium!.copyWith(fontSize: 12.5, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
              if (meta case final meta? when meta.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text(
                  meta,
                  style: AppType.tabular(
                    theme.textTheme.bodySmall!.copyWith(fontSize: 11.5, color: metaColor ?? colors.textTertiary),
                  ),
                ),
              ],
              if (trailing case final trailing?) ...[
                const SizedBox(width: 10),
                if (trailing is Switch)
                  SizedBox(
                    height: 32,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      child: SwitchTheme(
                        data: SwitchTheme.of(context).copyWith(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
                        child: trailingSemanticLabel == null
                            ? trailing
                            : Semantics(label: trailingSemanticLabel, child: trailing),
                      ),
                    ),
                  )
                else
                  SwitchTheme(
                    data: SwitchTheme.of(context).copyWith(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: trailingSemanticLabel == null
                        ? trailing
                        : Semantics(label: trailingSemanticLabel, child: trailing),
                  ),
              ],
              if (showChevron) ...[const SizedBox(width: 4), const OverviewChevron()],
            ],
          ),
        ),
      ),
    );
    // Only rows with a value need their width (a LayoutBuilder can't report
    // intrinsics, which dialogs ask for).
    if (value == null || value!.isEmpty) return anchorSpot(spot, row(double.infinity));
    return anchorSpot(spot, LayoutBuilder(builder: (context, c) => row(c.maxWidth * 0.45)));
  }
}

/// A card of [ListPageRow]s: card-tier glass, radius 20, rows touching (no
/// dividers), 4 above and below.
class ListPageCard extends StatelessWidget {
  const ListPageCard({
    super.key,
    required this.children,
    this.title,
    this.spot,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 0),
  });

  final List<Widget> children;

  /// The card as one place in the settings index (a group of choices): its
  /// rows are where a search result lands.
  final SettingSpot? spot;

  /// Small faint group title above the card.
  final String? title;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final themeStyle = DshThemeStyle.of(context);
    final radius = themeStyle.pack == null
        ? const BorderRadius.all(Radius.circular(14))
        : themeStyle.scaledBorderRadius(14);
    final shape = themeStyle.pack == null
        ? const RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(14)))
        : themeStyle.shapeFor(radius);
    final dividerColor = dark
        ? Colors.white.withValues(alpha: 0.065)
        : theme.colorScheme.onSurface.withValues(alpha: 0.06);
    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title case final title?)
            Padding(
              // Like SheetGroup: 8 in from the card, on the page's 24 column.
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: Semantics(header: true, child: Text(title, style: groupTitleStyle(context))),
            ),
          GlassSurface(
            tier: GlassTier.card,
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.antiAlias,
              shape: shape,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: anchorSpot(
                  spot,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (index, child) in children.indexed) ...[
                        if (index > 0 &&
                            child is! ExpandReveal &&
                            child is! Divider &&
                            child is! SizedBox &&
                            children[index - 1] is! ExpandReveal &&
                            children[index - 1] is! Divider)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: SizedBox(height: 0.5, child: ColoredBox(color: dividerColor)),
                          ),
                        child,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
